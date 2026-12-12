"""Validate explicit, group-safe train/validation/test image manifests."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path, PurePosixPath
from typing import Any, Sequence


IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}
SPLITS = {"train", "validation", "test"}


class SplitManifestError(ValueError):
    """Raised when a split manifest cannot be used safely for training."""


def _file_sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as image_file:
        for chunk in iter(lambda: image_file.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def load_group_split_manifest(
    data_dir: Path,
    manifest_path: Path,
    class_names: Sequence[str],
    min_train_images: int,
) -> dict[str, Any]:
    root = data_dir.resolve(strict=True)
    if not root.is_dir():
        raise SplitManifestError(f"Dataset root is not a directory: {root}")

    try:
        manifest_bytes = manifest_path.read_bytes()
        payload = json.loads(manifest_bytes)
    except (OSError, json.JSONDecodeError) as error:
        raise SplitManifestError(f"Cannot read split manifest: {error}") from error

    if not isinstance(payload, dict) or payload.get("schema_version") != 1:
        raise SplitManifestError("Split manifest must use schema_version 1.")
    entries = payload.get("records")
    if not isinstance(entries, list) or not entries:
        raise SplitManifestError("Split manifest must contain non-empty records.")

    known_classes = set(class_names)
    class_directories = {
        path.name
        for path in root.iterdir()
        if path.is_dir()
    }
    missing_classes = sorted(known_classes - class_directories)
    unexpected_classes = sorted(class_directories - known_classes)
    if missing_classes or unexpected_classes:
        details = []
        if missing_classes:
            details.append("missing class directories: " + ", ".join(missing_classes))
        if unexpected_classes:
            details.append(
                "unexpected class directories: " + ", ".join(unexpected_classes)
            )
        raise SplitManifestError("; ".join(details))

    available_images: set[str] = set()
    for class_name in class_names:
        class_root = root / class_name
        for path in class_root.rglob("*"):
            if path.is_file() and path.suffix.lower() in IMAGE_EXTENSIONS:
                try:
                    path.resolve(strict=True).relative_to(root)
                except (OSError, ValueError) as error:
                    raise SplitManifestError(
                        f"Image path resolves outside dataset root: {path}"
                    ) from error
                available_images.add(path.relative_to(root).as_posix())

    records: list[dict[str, Any]] = []
    seen_paths: set[str] = set()
    group_splits: dict[str, str] = {}
    image_hashes: dict[str, str] = {}
    counts = {
        split: {class_name: 0 for class_name in class_names}
        for split in SPLITS
    }

    for index, entry in enumerate(entries):
        if not isinstance(entry, dict):
            raise SplitManifestError(f"Record {index} must be an object.")
        relative_name = entry.get("path")
        class_name = entry.get("class_name")
        group_id = entry.get("group_id")
        split = entry.get("split")
        if not all(isinstance(value, str) and value.strip() for value in (
            relative_name,
            class_name,
            group_id,
            split,
        )):
            raise SplitManifestError(
                f"Record {index} requires non-empty path, class_name, "
                "group_id, and split strings."
            )
        if "\\" in relative_name:
            raise SplitManifestError(
                f"Record {index} path must use forward slashes: {relative_name}"
            )
        if class_name not in known_classes:
            raise SplitManifestError(
                f"Record {index} has unknown class: {class_name}"
            )
        raw_parts = relative_name.split("/")
        relative_path = PurePosixPath(relative_name)
        if (
            relative_path.is_absolute()
            or any(part in {"", ".", ".."} for part in raw_parts)
            or relative_path.parts[0] != class_name
        ):
            raise SplitManifestError(
                f"Record {index} has an unsafe path or mismatched class: "
                f"{relative_name}"
            )
        normalized_path = relative_path.as_posix()
        if normalized_path not in available_images:
            raise SplitManifestError(
                f"Record {index} image is missing or unsupported: {normalized_path}"
            )
        if normalized_path in seen_paths:
            raise SplitManifestError(f"Duplicate manifest path: {normalized_path}")
        if split not in SPLITS:
            raise SplitManifestError(
                f"Record {index} has invalid split {split!r}; "
                f"expected one of {sorted(SPLITS)}."
            )

        prior_split = group_splits.setdefault(group_id, split)
        if prior_split != split:
            raise SplitManifestError(
                f"Group {group_id!r} appears in both {prior_split} and {split}."
            )

        image_path = (root / Path(*relative_path.parts)).resolve(strict=True)
        digest = _file_sha256(image_path)
        previous_path = image_hashes.setdefault(digest, normalized_path)
        if previous_path != normalized_path:
            raise SplitManifestError(
                f"Exact duplicate image bytes in {previous_path} and "
                f"{normalized_path}; remove duplicates before training."
            )

        seen_paths.add(normalized_path)
        counts[split][class_name] += 1
        records.append(
            {
                "path": str(image_path),
                "relative_path": normalized_path,
                "class_name": class_name,
                "group_id": group_id,
                "split": split,
                "image_sha256": digest,
            }
        )

    unmapped_images = sorted(available_images - seen_paths)
    if unmapped_images:
        raise SplitManifestError(
            "Images missing from split manifest: "
            + ", ".join(unmapped_images[:10])
        )

    for class_name in class_names:
        if counts["train"][class_name] < min_train_images:
            raise SplitManifestError(
                f"{class_name} has {counts['train'][class_name]} train images; "
                f"minimum is {min_train_images}."
            )
        for split in ("validation", "test"):
            if counts[split][class_name] == 0:
                raise SplitManifestError(
                    f"{class_name} has no images in the {split} split."
                )

    dataset_digest = hashlib.sha256()
    for record in sorted(records, key=lambda item: item["relative_path"]):
        dataset_digest.update(
            "\0".join(
                (
                    record["relative_path"],
                    record["class_name"],
                    record["group_id"],
                    record["split"],
                    record["image_sha256"],
                )
            ).encode("utf-8")
        )
        dataset_digest.update(b"\n")

    return {
        "records": records,
        "counts": counts,
        "manifest_sha256": hashlib.sha256(manifest_bytes).hexdigest(),
        "dataset_sha256": dataset_digest.hexdigest(),
    }
