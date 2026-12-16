#!/usr/bin/env python3
"""Fetch public Sugarcane source manifests without downloading image data.

Writes JSON inventories for the two Mendeley records and the Hugging Face
repository, then compares filenames and publisher-provided SHA-256 values.
This is a metadata audit only; it does not establish licensing or label truth.
"""
from __future__ import annotations

import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any

MENDELEY_IDS = {
    "mendeley_355y629ynj_v1": "355y629ynj",
    "mendeley_9twjtv92vk_v1": "9twjtv92vk",
}
HF_REPO = "Project-AgML/sugarcane_leaf_disease_classification"
OUT = Path("ml/reports/sugarcane_source_manifests")


def request_json(url: str, *, accept: str = "application/json") -> Any:
    headers = {"User-Agent": "FasalShifa-Sugarcane-Provenance-Audit/1.0", "Accept": accept}
    token = os.environ.get("MENDELEY_ACCESS_TOKEN")
    if token and "api.data.mendeley.com" in url:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=60) as response:
        return json.loads(response.read().decode("utf-8"))


def mendeley_inventory(dataset_id: str) -> dict[str, Any]:
    base = f"https://api.data.mendeley.com/datasets/{dataset_id}"
    dataset = request_json(base + "?version=1",
                           accept="application/vnd.mendeley-public-dataset.1+json")
    files: list[dict[str, Any]] = []
    start, limit = 0, 100
    while True:
        url = (f"{base}/files?version=1&%24start={start}&%24limit={limit}")
        page = request_json(url, accept="application/vnd.mendeley-public-file.1+json")
        if isinstance(page, dict):
            rows = page.get("files") or page.get("results") or page.get("items") or []
        elif isinstance(page, list):
            rows = page
        else:
            rows = []
        if not rows:
            break
        files.extend(rows)
        if len(rows) < limit:
            break
        start += len(rows)
    return {"dataset": dataset, "files": files, "file_count": len(files)}


def hf_inventory() -> dict[str, Any]:
    # The Hub tree API is paginated. With expand=true, pages can be small,
    # so follow the server-provided Link: rel="next" URL until exhausted.
    url = "https://huggingface.co/api/datasets/" + HF_REPO + "/tree/main?recursive=true&expand=true"
    files: list[dict[str, Any]] = []
    page_count = 0
    while url:
        req = urllib.request.Request(url, headers={
            "User-Agent": "FasalShifa-Sugarcane-Provenance-Audit/1.0",
            "Accept": "application/json",
        })
        with urllib.request.urlopen(req, timeout=60) as response:
            rows = json.loads(response.read().decode("utf-8"))
            link_header = response.headers.get("Link", "")
        if not isinstance(rows, list):
            raise ValueError("Unexpected Hugging Face tree response: expected a JSON list")
        page_count += 1
        for item in rows:
            if item.get("type") != "file":
                continue
            lfs = item.get("lfs") or {}
            files.append({
                "path": item.get("path"),
                "size": item.get("size"),
                "sha256": lfs.get("oid") if str(lfs.get("oid", "")).startswith("sha256:") else None,
                "lfs": lfs or None,
            })
        next_url = None
        for part in link_header.split(","):
            if 'rel="next"' in part:
                match = re.search(r"<([^>]+)>", part)
                if match:
                    next_url = match.group(1)
                    break
        url = next_url
    return {"repo": HF_REPO, "files": files, "file_count": len(files), "page_count": page_count}



def hf_viewer_metadata() -> dict[str, Any]:
    """Read Hugging Face Dataset Viewer metadata only; never request image rows."""
    base = "https://datasets-server.huggingface.co"
    dataset_q = urllib.parse.quote(HF_REPO, safe="/")
    result: dict[str, Any] = {"dataset": HF_REPO, "endpoints": {}, "splits": []}

    def get_endpoint(name: str, params: dict[str, str]) -> Any:
        query = urllib.parse.urlencode(params)
        return request_json(f"{base}/{name}?{query}")

    try:
        splits_payload = get_endpoint("splits", {"dataset": HF_REPO})
        result["endpoints"]["splits"] = {"status": "retrieved", "data": splits_payload}
        result["splits"] = splits_payload.get("splits", []) if isinstance(splits_payload, dict) else []
    except Exception as exc:
        result["endpoints"]["splits"] = {"status": "failed", "error": f"{type(exc).__name__}: {exc}"}

    try:
        size_payload = get_endpoint("size", {"dataset": HF_REPO})
        result["endpoints"]["size"] = {"status": "retrieved", "data": size_payload}
    except Exception as exc:
        result["endpoints"]["size"] = {"status": "failed", "error": f"{type(exc).__name__}: {exc}"}

    stats: list[dict[str, Any]] = []
    for split_info in result["splits"]:
        config = str(split_info.get("config", ""))
        split = str(split_info.get("split", ""))
        if not config or not split:
            continue
        try:
            payload = get_endpoint("statistics", {
                "dataset": HF_REPO, "config": config, "split": split
            })
            stats.append({"config": config, "split": split, "status": "retrieved", "data": payload})
        except Exception as exc:
            stats.append({"config": config, "split": split, "status": "failed",
                          "error": f"{type(exc).__name__}: {exc}"})
    result["statistics"] = stats
    result["scope"] = "metadata only: splits, byte/row size, and aggregate statistics; no rows or image bytes requested"
    return result


def get_name(row: dict[str, Any]) -> str:
    return str(row.get("filename") or row.get("name") or row.get("path") or "").replace("\\", "/")


def get_sha(row: dict[str, Any]) -> str | None:
    cd = row.get("content_details") or {}
    value = cd.get("sha256_hash") or row.get("sha256") or row.get("sha256_hash")
    return str(value).lower().removeprefix("sha256:") if value else None


def compare(left: list[dict[str, Any]], right: list[dict[str, Any]]) -> dict[str, Any]:
    def index(rows: list[dict[str, Any]]) -> dict[str, dict[str, Any]]:
        return {get_name(x).lower(): x for x in rows if get_name(x)}
    a, b = index(left), index(right)
    common = sorted(set(a) & set(b))
    hash_matches = []
    for name in common:
        ha, hb = get_sha(a[name]), get_sha(b[name])
        if ha and hb and ha == hb:
            hash_matches.append(name)
    return {
        "filename_overlap_count": len(common),
        "filename_overlap": common[:500],
        "publisher_sha256_match_count": len(hash_matches),
        "publisher_sha256_matches": hash_matches[:500],
        "left_only_count": len(set(a) - set(b)),
        "right_only_count": len(set(b) - set(a)),
    }


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    report: dict[str, Any] = {
        "audit_type": "public metadata only; no image bytes downloaded",
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "sources": {},
        "errors": [],
    }
    inventories: dict[str, dict[str, Any]] = {}
    for label, dataset_id in MENDELEY_IDS.items():
        try:
            inventories[label] = mendeley_inventory(dataset_id)
            (OUT / f"{label}.json").write_text(
                json.dumps(inventories[label], indent=2, ensure_ascii=False), encoding="utf-8"
            )
            report["sources"][label] = {
                "file_count": inventories[label]["file_count"],
                "status": "retrieved",
            }
        except Exception as exc:
            report["errors"].append({"source": label, "error": f"{type(exc).__name__}: {exc}"})
            report["sources"][label] = {"status": "failed"}
    try:
        inventories["huggingface"] = hf_inventory()
        (OUT / "huggingface.json").write_text(
            json.dumps(inventories["huggingface"], indent=2, ensure_ascii=False), encoding="utf-8"
        )
        report["sources"]["huggingface"] = {
            "file_count": inventories["huggingface"]["file_count"],
            "status": "retrieved",
        }
    except Exception as exc:
        report["errors"].append({"source": "huggingface", "error": f"{type(exc).__name__}: {exc}"})
        report["sources"]["huggingface"] = {"status": "failed"}

    try:
        viewer = hf_viewer_metadata()
        (OUT / "huggingface_dataset_viewer.json").write_text(
            json.dumps(viewer, indent=2, ensure_ascii=False), encoding="utf-8"
        )
        report["huggingface_dataset_viewer"] = {
            "status": "retrieved" if any(x.get("status") == "retrieved" for x in viewer.get("endpoints", {}).values()) else "failed",
            "split_count": len(viewer.get("splits", [])),
            "statistics_split_count": len(viewer.get("statistics", [])),
            "report_file": "huggingface_dataset_viewer.json",
        }
    except Exception as exc:
        report["huggingface_dataset_viewer"] = {"status": "failed", "error": f"{type(exc).__name__}: {exc}"}

    names = list(inventories)
    comparisons = {}
    for i, left in enumerate(names):
        for right in names[i + 1:]:
            comparisons[f"{left}__vs__{right}"] = compare(
                inventories[left].get("files", []), inventories[right].get("files", [])
            )
    report["comparisons"] = comparisons
    report["comparison_limitations"] = [
        "Hugging Face repository entries may be Parquet shards, while Mendeley entries may be ZIP archives; filename overlap is not proof of image-level identity.",
        "Hugging Face LFS SHA-256 values identify whole repository files, not individual images embedded inside Parquet shards.",
    ]
    (OUT / "audit_summary.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    print(json.dumps(report, indent=2, ensure_ascii=False))
    print(f"\\nSaved metadata manifests under: {OUT}")
    print("Note: HF parquet shard hashes are not per-image hashes. A later row-level")
    print("image-byte audit is needed to compare embedded images with Mendeley originals.")
    return 0 if inventories else 1


if __name__ == "__main__":
    sys.exit(main())
