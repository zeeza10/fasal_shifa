"""Inspect image archives without extracting them or changing source data."""

from __future__ import annotations

import argparse
import hashlib
import io
import json
import statistics
import zipfile
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath
from typing import Any, Iterator

import numpy as np
from PIL import Image, UnidentifiedImageError


IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".bmp", ".webp", ".tif", ".tiff"}
SPLIT_NAMES = {"train", "training", "val", "valid", "validation", "test", "testing"}
MAX_IMAGE_BYTES = 100 * 1024 * 1024
MAX_NESTED_ARCHIVE_BYTES = 1024 * 1024 * 1024
MAX_NESTED_ARCHIVE_DEPTH = 2
PHASH_DISTANCE_LIMIT = 6
MAX_REPORTED_PHASH_PAIRS = 5000

_DCT_32 = np.cos(
    np.pi / 32 * (np.arange(32, dtype=np.float64)[:, None] + 0.5)
    * np.arange(32, dtype=np.float64)[None, :]
)


class _BKTree:
    def __init__(self) -> None:
        self.root: tuple[int, list[int], dict[int, Any]] | None = None

    def add(self, value: int, record_index: int) -> None:
        if self.root is None:
            self.root = (value, [record_index], {})
            return

        node = self.root
        while True:
            distance = (node[0] ^ value).bit_count()
            if distance == 0:
                node[1].append(record_index)
                return
            child = node[2].get(distance)
            if child is None:
                node[2][distance] = (value, [record_index], {})
                return
            node = child

    def query(self, value: int, maximum_distance: int) -> Iterator[tuple[int, int]]:
        if self.root is None:
            return

        pending = [self.root]
        while pending:
            node = pending.pop()
            distance = (node[0] ^ value).bit_count()
            if distance <= maximum_distance:
                for record_index in node[1]:
                    yield record_index, distance
            lower = max(0, distance - maximum_distance)
            upper = distance + maximum_distance
            pending.extend(
                child
                for edge_distance, child in node[2].items()
                if lower <= edge_distance <= upper
            )


def _validated_parts(member_name: str) -> list[str]:
    normalized = member_name.replace("\\", "/")
    path = PurePosixPath(normalized)
    if (
        normalized.startswith("/")
        or not path.parts
        or ":" in path.parts[0]
        or any(part in {"", ".", ".."} for part in path.parts)
    ):
        raise ValueError(f"Unsafe archive member path: {member_name}")
    return list(path.parts)


def _common_root(infos: list[zipfile.ZipInfo]) -> str | None:
    roots = {
        parts[0]
        for info in infos
        if not info.is_dir()
        for parts in [_validated_parts(info.filename)]
    }
    return next(iter(roots)) if len(roots) == 1 else None


def _class_and_split(parts: list[str]) -> tuple[str | None, str | None]:
    split_index = next(
        (index for index, part in enumerate(parts[:-1]) if part.lower() in SPLIT_NAMES),
        None,
    )
    if split_index is not None:
        split_name = parts[split_index].lower()
        class_index = split_index + 1
        return (
            parts[class_index] if class_index < len(parts) - 1 else None,
            split_name,
        )
    return (parts[0] if len(parts) >= 2 else None, None)


def _phash(image: Image.Image) -> int:
    pixels = np.asarray(
        image.convert("L").resize((32, 32), Image.Resampling.LANCZOS),
        dtype=np.float64,
    )
    coefficients = _DCT_32.T @ pixels @ _DCT_32
    low_frequency = coefficients[:8, :8]
    median = float(np.median(low_frequency.reshape(-1)[1:]))
    value = 0
    bit = 0
    for row in range(8):
        for column in range(8):
            if row == 0 and column == 0:
                continue
            if low_frequency[row, column] > median:
                value |= 1 << bit
            bit += 1
    return value


def _inspect_image(data: bytes) -> dict[str, Any]:
    record: dict[str, Any] = {
        "status": "ok",
        "width": None,
        "height": None,
        "format": None,
        "sha256": hashlib.sha256(data).hexdigest(),
        "phash": None,
        "size_bytes": len(data),
        "error": None,
    }
    try:
        with Image.open(io.BytesIO(data)) as image:
            record["width"], record["height"] = image.size
            record["format"] = image.format
            image.load()
            record["phash"] = f"{_phash(image):016x}"
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as error:
        record["status"] = "corrupt"
        record["error"] = f"{type(error).__name__}: {error}"
    except Exception as error:
        record["status"] = "decode_error"
        record["error"] = f"{type(error).__name__}: {error}"
    return record


def _iter_archive(
    archive: zipfile.ZipFile,
    *,
    archive_name: str,
    container_name: str,
    depth: int,
) -> Iterator[dict[str, Any]]:
    infos = archive.infolist()
    root = _common_root(infos)
    for info in infos:
        if info.is_dir():
            continue
        parts = _validated_parts(info.filename)
        extension = PurePosixPath(parts[-1]).suffix.lower()
        if extension == ".zip":
            if depth >= MAX_NESTED_ARCHIVE_DEPTH:
                continue
            if info.file_size > MAX_NESTED_ARCHIVE_BYTES:
                continue
            nested_bytes = archive.read(info)
            with zipfile.ZipFile(io.BytesIO(nested_bytes)) as nested:
                yield from _iter_archive(
                    nested,
                    archive_name=archive_name,
                    container_name=f"{container_name}!{parts[-1]}",
                    depth=depth + 1,
                )
            continue
        if extension not in IMAGE_EXTENSIONS:
            continue

        relative_parts = parts[1:] if root == parts[0] else parts
        class_label, split = _class_and_split(relative_parts)
        augmented = "augmented" in container_name.lower() or (
            class_label is not None and class_label.lower().startswith("aug_")
        )
        member_record: dict[str, Any] = {
            "archive": archive_name,
            "container": container_name,
            "member": info.filename,
            "class_label": class_label,
            "split": split,
            "group_id": None,
            "origin": "augmented" if augmented else "originality_unverified",
            "label_status": (
                "unverified_folder_label" if class_label else "unlabeled"
            ),
            "training_eligibility": (
                "excluded_preaugmented"
                if augmented
                else "blocked_missing_labels"
                if class_label is None
                else "not_assessed"
            ),
            "license_status": "not_verified",
        }
        if augmented:
            member_record.update(
                status="excluded_augmented",
                width=None,
                height=None,
                format=None,
                sha256=None,
                phash=None,
                size_bytes=info.file_size,
                error="Pre-augmented images are not counted as original photos.",
            )
        elif class_label is None:
            member_record.update(
                status="excluded_unlabeled",
                width=None,
                height=None,
                format=None,
                sha256=None,
                phash=None,
                size_bytes=info.file_size,
                error="No class folder or label mapping is present.",
            )
        elif info.file_size > MAX_IMAGE_BYTES:
            member_record.update(
                status="skipped_oversize",
                width=None,
                height=None,
                format=None,
                sha256=None,
                phash=None,
                size_bytes=info.file_size,
                error=f"Image exceeds {MAX_IMAGE_BYTES} byte inspection limit.",
            )
        else:
            member_record.update(_inspect_image(archive.read(info)))
        yield member_record


def _iter_dataset_directory(root: Path) -> Iterator[dict[str, Any]]:
    root = root.resolve(strict=True)
    if not root.is_dir():
        raise ValueError(f"Dataset path is not a directory: {root}")
    for path in sorted(root.rglob("*")):
        if path.is_symlink() or not path.is_file():
            continue
        if path.suffix.lower() not in IMAGE_EXTENSIONS:
            continue
        relative = path.relative_to(root)
        class_label, split = _class_and_split(list(relative.parts))
        record: dict[str, Any] = {
            "archive": root.name,
            "container": "directory",
            "member": relative.as_posix(),
            "class_label": class_label,
            "split": split,
            "group_id": None,
            "origin": "originality_unverified",
            "label_status": (
                "unverified_folder_label" if class_label else "unlabeled"
            ),
            "training_eligibility": (
                "blocked_missing_labels" if class_label is None else "not_assessed"
            ),
            "license_status": "source_provenance_review_required",
        }
        if class_label is None:
            record.update(
                status="excluded_unlabeled",
                width=None,
                height=None,
                format=None,
                sha256=None,
                phash=None,
                size_bytes=path.stat().st_size,
                error="No class folder is present.",
            )
        elif path.stat().st_size > MAX_IMAGE_BYTES:
            record.update(
                status="skipped_oversize",
                width=None,
                height=None,
                format=None,
                sha256=None,
                phash=None,
                size_bytes=path.stat().st_size,
                error=f"Image exceeds {MAX_IMAGE_BYTES} byte inspection limit.",
            )
        else:
            record.update(_inspect_image(path.read_bytes()))
        yield record


def _summarize(records: list[dict[str, Any]]) -> dict[str, Any]:
    group_counts: dict[tuple[str, str, str, str, str], list[dict[str, Any]]] = (
        defaultdict(list)
    )
    exact_hashes: dict[str, list[int]] = defaultdict(list)
    resolution_counts: Counter[str] = Counter()
    for index, record in enumerate(records):
        key = (
            record["archive"],
            record["container"],
            record["split"] or "unassigned",
            record["class_label"] or "unlabeled",
            record["origin"],
        )
        group_counts[key].append(record)
        if record["status"] == "ok" and record["sha256"]:
            exact_hashes[record["sha256"]].append(index)
            resolution_counts[
                f'{record["width"]}x{record["height"]}'
            ] += 1

    exact_groups = [
        indexes for indexes in exact_hashes.values() if len(indexes) > 1
    ]
    cross_class_groups = 0
    cross_split_groups = 0
    cross_source_groups = 0
    for indexes in exact_groups:
        duplicate_records = [records[index] for index in indexes]
        class_labels = {
            record["class_label"]
            for record in duplicate_records
            if record["class_label"] is not None
        }
        split_names = {
            record["split"]
            for record in duplicate_records
            if record["split"] is not None
        }
        sources = {
            (record["archive"], record["container"])
            for record in duplicate_records
        }
        if len(class_labels) > 1:
            cross_class_groups += 1
        if len(split_names) > 1:
            cross_split_groups += 1
        if len(sources) > 1:
            cross_source_groups += 1
    phash_buckets: dict[int, list[int]] = defaultdict(list)
    for index, record in enumerate(records):
        if record["status"] != "ok" or record["phash"] is None:
            continue
        phash_buckets[int(record["phash"], 16)].append(index)

    tree = _BKTree()
    phash_pairs: list[dict[str, Any]] = []
    phash_pair_count = 0
    phash_hashes = sorted(phash_buckets)
    phash_same_hash_groups = [
        {
            "phash": f"{value:016x}",
            "record_indices": indexes[:MAX_REPORTED_PHASH_PAIRS],
            "total_records": len(indexes),
        }
        for value, indexes in phash_buckets.items()
        if len(indexes) > 1
    ]
    for bucket_index, value in enumerate(phash_hashes):
        matches = list(tree.query(value, PHASH_DISTANCE_LIMIT))
        phash_pair_count += len(matches)
        if len(phash_pairs) < MAX_REPORTED_PHASH_PAIRS:
            for earlier_bucket_index, distance in matches:
                if len(phash_pairs) >= MAX_REPORTED_PHASH_PAIRS:
                    break
                earlier_value = phash_hashes[earlier_bucket_index]
                earlier_records = phash_buckets[earlier_value]
                current_records = phash_buckets[value]
                phash_pairs.append(
                    {
                        "left_record": earlier_records[0],
                        "right_record": current_records[0],
                        "left_bucket_size": len(earlier_records),
                        "right_bucket_size": len(current_records),
                        "left_phash": f"{earlier_value:016x}",
                        "right_phash": f"{value:016x}",
                        "hamming_distance": distance,
                    }
                )
        tree.add(value, bucket_index)

    groups = []
    for key, items in sorted(group_counts.items()):
        valid = [item for item in items if item["status"] == "ok"]
        excluded = [
            item
            for item in items
            if item["status"].startswith("excluded_")
        ]
        unique_hash_count = len({item["sha256"] for item in valid})
        groups.append(
            {
                "archive": key[0],
                "container": key[1],
                "split": key[2],
                "class_label": key[3],
                "origin": key[4],
                "image_files": len(items),
                "decoded_images": len(valid),
                "excluded_images": len(excluded),
                "corrupt_or_skipped": len(items) - len(valid) - len(excluded),
                "exact_unique_images": unique_hash_count,
                "exact_duplicate_files": len(valid) - unique_hash_count,
            }
        )

    valid_records = [record for record in records if record["status"] == "ok"]
    excluded_count = sum(
        record["status"].startswith("excluded_") for record in records
    )
    widths = [record["width"] for record in valid_records]
    heights = [record["height"] for record in valid_records]
    return {
        "image_file_count": len(records),
        "decoded_image_count": len(valid_records),
        "corrupt_or_skipped_count": (
            len(records) - len(valid_records) - excluded_count
        ),
        "excluded_count": excluded_count,
        "exact_duplicate_group_count": len(exact_groups),
        "exact_duplicate_file_count": sum(
            len(group) - 1 for group in exact_groups
        ),
        "exact_unique_image_count": (
            len(valid_records)
            - sum(len(group) - 1 for group in exact_groups)
        ),
        "cross_class_duplicate_group_count": cross_class_groups,
        "cross_split_duplicate_group_count": cross_split_groups,
        "cross_source_duplicate_group_count": cross_source_groups,
        "perceptual_candidate_pair_count": phash_pair_count,
        "perceptual_candidate_pairs_reported": len(phash_pairs),
        "perceptual_distance_limit": PHASH_DISTANCE_LIMIT,
        "phash_method": "64-bit DCT pHash; candidates require manual review",
        "perceptual_same_hash_group_count": len(phash_same_hash_groups),
        "perceptual_same_hash_groups": phash_same_hash_groups[:1000],
        "resolution_distribution": dict(resolution_counts.most_common()),
        "resolution_min": [min(widths), min(heights)] if widths else None,
        "resolution_median": [
            statistics.median(widths),
            statistics.median(heights),
        ]
        if widths
        else None,
        "resolution_max": [max(widths), max(heights)] if widths else None,
        "groups": groups,
        "exact_duplicate_groups": [
            indexes for indexes in exact_groups
        ],
        "perceptual_candidate_pairs": phash_pairs,
    }


def inspect_archives(
    archive_paths: list[Path],
    dataset_directories: list[Path] | None = None,
) -> dict[str, Any]:
    records: list[dict[str, Any]] = []
    input_archives = []
    input_directories = []
    for path in archive_paths:
        resolved = path.resolve(strict=True)
        if not zipfile.is_zipfile(resolved):
            raise ValueError(f"Not a ZIP archive: {resolved.name}")
        input_archives.append(
            {"name": resolved.name, "size_bytes": resolved.stat().st_size}
        )
        with zipfile.ZipFile(resolved) as archive:
            records.extend(
                _iter_archive(
                    archive,
                    archive_name=resolved.name,
                    container_name=resolved.name,
                    depth=0,
                )
            )

    for root in dataset_directories or []:
        resolved_root = root.resolve(strict=True)
        if not resolved_root.is_dir():
            raise ValueError(f"Dataset path is not a directory: {resolved_root}")
        input_directories.append({"name": resolved_root.name})
        records.extend(_iter_dataset_directory(resolved_root))

    summary = _summarize(records)
    version_material = [
        (
            record["archive"],
            record["container"],
            record["member"],
            record["sha256"],
            record["status"],
        )
        for record in records
    ]
    version = hashlib.sha256(
        json.dumps(version_material, separators=(",", ":"), ensure_ascii=False)
        .encode("utf-8")
    ).hexdigest()
    return {
        "schema_version": 1,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "dataset_version_sha256": version,
        "license_status": (
            "not_verified; no license attestation was reviewed for these archives"
        ),
        "split_policy": (
            "Existing train/val/test directory names are recorded as supplied. "
            "No new split is generated because source/farm/plant group IDs are "
            "unavailable."
        ),
        "input_archives": input_archives,
        "input_directories": input_directories,
        "summary": summary,
        "records": records,
    }


def render_report(manifest: dict[str, Any]) -> str:
    summary = manifest["summary"]
    lines = [
        "# Uploaded Dataset QC Report",
        "",
        f'- Manifest version: `{manifest["dataset_version_sha256"]}`',
        f'- Images indexed: {summary["image_file_count"]}',
        f'- Successfully decoded: {summary["decoded_image_count"]}',
        f'- Corrupt or skipped: {summary["corrupt_or_skipped_count"]}',
        f'- Excluded as augmented or unlabeled: {summary["excluded_count"]}',
        f'- Exact duplicate groups: {summary["exact_duplicate_group_count"]}',
        f'- Exact duplicate files beyond unique copies: '
        f'{summary["exact_duplicate_file_count"]}',
        f'- Exact-unique decoded images: {summary["exact_unique_image_count"]}',
        f'- Cross-class exact-duplicate groups: '
        f'{summary["cross_class_duplicate_group_count"]}',
        f'- Cross-split exact-duplicate groups: '
        f'{summary["cross_split_duplicate_group_count"]}',
        f'- Cross-source exact-duplicate groups: '
        f'{summary["cross_source_duplicate_group_count"]}',
        f'- Perceptual-hash candidate pairs (manual review required): '
        f'{summary["perceptual_candidate_pair_count"]}',
        f'- Perceptual-hash groups with multiple files: '
        f'{summary["perceptual_same_hash_group_count"]}',
        f'- License status: {manifest["license_status"]}',
        "",
        "| Archive | Container | Split | Class folder | Origin | Files | "
        "Decoded | Exact unique |",
        "| --- | --- | --- | --- | --- | ---: | ---: | ---: |",
    ]
    for group in summary["groups"]:
        lines.append(
            f'| {group["archive"]} | {group["container"]} | '
            f'{group["split"]} | {group["class_label"]} | '
            f'{group["origin"]} | {group["image_files"]} | '
            f'{group["decoded_images"]} | {group["exact_unique_images"]} |'
        )
    lines.extend(
        [
            "",
            "No images were extracted, relabeled, removed, or copied into a "
            "training class. pHash matches are candidates only and must be "
            "reviewed manually. The manifest does not certify label correctness "
            "or dataset licensing. See "
            "[DATASET_PROVENANCE_REGISTER.md](DATASET_PROVENANCE_REGISTER.md) "
            "before using any uploaded archive.",
            "",
        ]
    )
    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Inventory and quality-check images inside ZIP archives."
    )
    parser.add_argument("archives", nargs="*", type=Path)
    parser.add_argument(
        "--dataset-directory",
        type=Path,
        action="append",
        default=[],
    )
    parser.add_argument("--manifest", type=Path, required=True)
    parser.add_argument("--report", type=Path, required=True)
    args = parser.parse_args()

    if not args.archives and not args.dataset_directory:
        parser.error("Provide at least one ZIP archive or --dataset-directory.")
    manifest = inspect_archives(args.archives, args.dataset_directory)
    args.manifest.parent.mkdir(parents=True, exist_ok=True)
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.manifest.write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    args.report.write_text(render_report(manifest), encoding="utf-8")
    print(json.dumps(manifest["summary"], indent=2))


if __name__ == "__main__":
    main()
