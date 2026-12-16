#!/usr/bin/env python3
"""Probe Mendeley Data's public OAI-PMH metadata endpoint.

This is a metadata-only connectivity/capability probe. It requests Identify and
ListMetadataFormats, saves the exact XML responses, and does not enumerate the
repository, fetch dataset files, download images, or train models.
"""
from __future__ import annotations

import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any

BASE_URL = "https://data.mendeley.com/oai"
OUT = Path("ml/reports/sugarcane_source_manifests/oai_probe")
USER_AGENT = "FasalShifa-Mendeley-OAI-Probe/1.0"
OAI_NS = {"oai": "http://www.openarchives.org/OAI/2.0/"}


def fetch_verb(verb: str) -> tuple[int | None, str, str | None]:
    query = urllib.parse.urlencode({"verb": verb})
    url = f"{BASE_URL}?{query}"
    request = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept": "application/xml,text/xml"},
    )
    try:
        with urllib.request.urlopen(request, timeout=45) as response:
            body = response.read().decode("utf-8", errors="replace")
            return response.status, body, None
    except urllib.error.HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace")
        return exc.code, body, f"HTTPError: {exc.code} {exc.reason}"
    except Exception as exc:
        return None, "", f"{type(exc).__name__}: {exc}"


def parse_response(body: str) -> dict[str, Any]:
    if not body:
        return {"xml_valid": False, "parse_error": "Empty response"}
    try:
        root = ET.fromstring(body)
    except ET.ParseError as exc:
        return {"xml_valid": False, "parse_error": str(exc)}

    result: dict[str, Any] = {"xml_valid": True}
    errors = []
    for node in root.findall(".//oai:error", OAI_NS):
        errors.append({
            "code": node.attrib.get("code"),
            "message": (node.text or "").strip(),
        })
    result["oai_errors"] = errors

    identify = root.find(".//oai:Identify", OAI_NS)
    if identify is not None:
        fields = (
            "repositoryName", "baseURL", "protocolVersion", "adminEmail",
            "earliestDatestamp", "deletedRecord", "granularity",
        )
        result["identify"] = {
            field: [(node.text or "").strip() for node in identify.findall(f"oai:{field}", OAI_NS)]
            for field in fields
        }

    formats = []
    for node in root.findall(".//oai:metadataFormat", OAI_NS):
        formats.append({
            field: (node.findtext(f"oai:{field}", default="", namespaces=OAI_NS)).strip()
            for field in ("metadataPrefix", "schema", "metadataNamespace")
        })
    if formats:
        result["metadata_formats"] = formats

    request_node = root.find(".//oai:request", OAI_NS)
    if request_node is not None:
        result["request"] = {
            "verb": request_node.attrib.get("verb"),
            "base_url": (request_node.text or "").strip(),
        }
    return result


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    report: dict[str, Any] = {
        "audit_type": "Mendeley OAI-PMH metadata capability probe only",
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "base_url": BASE_URL,
        "dataset_dois_in_scope": [
            "10.17632/355y629ynj.1",
            "10.17632/9twjtv92vk.1",
        ],
        "requests": {},
        "limitations": [
            "Identify and ListMetadataFormats do not identify either DOI's OAI item identifier.",
            "No ListRecords/ListIdentifiers repository-wide harvest is performed.",
            "No dataset file inventory, image bytes, or per-image hashes are retrieved.",
            "Successful OAI-PMH access does not establish copyright ownership or training permission.",
        ],
    }

    for verb in ("Identify", "ListMetadataFormats"):
        status, body, error = fetch_verb(verb)
        xml_path = OUT / f"{verb.lower()}.xml"
        if body:
            xml_path.write_text(body, encoding="utf-8")
        parsed = parse_response(body)
        report["requests"][verb] = {
            "http_status": status,
            "transport_error": error,
            "xml_file": str(xml_path) if body else None,
            **parsed,
        }

    summary_path = OUT / "oai_probe_summary.json"
    summary_path.write_text(
        json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    print(json.dumps(report, indent=2, ensure_ascii=False))
    print(f"\nSaved OAI-PMH probe results under: {OUT}")
    return 0 if any(
        item.get("http_status") == 200 and item.get("xml_valid")
        for item in report["requests"].values()
    ) else 1


if __name__ == "__main__":
    sys.exit(main())
