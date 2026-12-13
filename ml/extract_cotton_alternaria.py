import argparse
import json
import sys
import time
from pathlib import Path

_REPOSITORY_ROOT = str(Path(__file__).resolve().parents[1])
if _REPOSITORY_ROOT not in sys.path:
    sys.path.insert(0, _REPOSITORY_ROOT)

import tools.hf_ipv4
tools.hf_ipv4.install()

from io import BytesIO
from urllib.parse import urlencode
from urllib.request import Request, urlopen

from PIL import Image


DATASET = "Project-AgML/cotton_disease_classification"
ROWS_API = "https://datasets-server.huggingface.co/rows"
PAGE_SIZE = 10


def fetch_json(url: str):
    request = Request(url, headers={"User-Agent": "FasalShifa-dataset-loader/1.0"})
    with urlopen(request, timeout=90) as response:
        return json.load(response)


def download_image(url: str) -> Image.Image:
    request = Request(url, headers={"User-Agent": "FasalShifa-dataset-loader/1.0"})
    with urlopen(request, timeout=120) as response:
        data = response.read()
    with Image.open(BytesIO(data)) as image:
        image.load()
        result = image.convert("RGB")
        result.thumbnail((1024, 1024))
        return result.copy()


def rows_url(offset: int, length: int) -> str:
    return ROWS_API + "?" + urlencode(
        {
            "dataset": DATASET,
            "config": "default",
            "split": "train",
            "offset": offset,
            "length": length,
        }
    )


def main():
    parser = argparse.ArgumentParser(
        description="Fetch only Alternaria-labelled cotton images."
    )
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    first_page = fetch_json(rows_url(0, PAGE_SIZE))
    total_rows = first_page["num_rows_total"]
    labels = first_page["features"][1]["type"]["names"]
    alternaria_label = labels.index("Alternaria")
    output_dir = args.output / "cotton_alternaria_leaf_spot"
    output_dir.mkdir(parents=True, exist_ok=True)
    count = len(list(output_dir.glob("*.jpg")))

    for offset in range(0, total_rows, PAGE_SIZE):
        page = first_page if offset == 0 else fetch_json(
            rows_url(offset, min(PAGE_SIZE, total_rows - offset))
        )
        for item in page["rows"]:
            row = item["row"]
            if row["label"] != alternaria_label:
                continue
            image = download_image(row["image"]["src"])
            image.save(output_dir / f"{count:06d}.jpg", quality=90)
            count += 1
            print(f"Downloaded Alternaria image {count}", flush=True)
        time.sleep(0.2)

    print({"cotton_alternaria_leaf_spot": count})
    print("Source is CC BY 4.0; it includes both real and synthetic imagery.")


if __name__ == "__main__":
    main()
