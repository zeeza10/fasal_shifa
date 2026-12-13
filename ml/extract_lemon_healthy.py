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


DATASET = "Project-AgML/lemon_leaf_disease_classification"
ROWS_API = "https://datasets-server.huggingface.co/filter"
TARGET_LABEL = "Healthy Leaf"
CLASS_NAME = "lemon_healthy"
PAGE_SIZE = 100


def fetch_json(url: str):
    request = Request(url, headers={"User-Agent": "FasalShifa-dataset-loader/1.0"})
    with urlopen(request, timeout=90) as response:
        return json.load(response)


def fetch_page(label_id: int, offset: int, length: int):
    query = urlencode(
        {
            "dataset": DATASET,
            "config": "raw",
            "split": "train",
            "where": f'"label"={label_id}',
            "offset": offset,
            "length": length,
        }
    )
    return fetch_json(f"{ROWS_API}?{query}")


def save_image(item, output_dir: Path):
    output_path = output_dir / f"lemon_raw_{item['row_idx']:06d}.jpg"
    if output_path.exists():
        return

    image_url = item["row"]["image"]["src"]
    request = Request(
        image_url,
        headers={"User-Agent": "FasalShifa-dataset-loader/1.0"},
    )
    with urlopen(request, timeout=120) as response:
        image_bytes = response.read()

    with Image.open(BytesIO(image_bytes)) as image:
        image.load()
        image.thumbnail((1024, 1024))
        image.convert("RGB").save(output_path, quality=90)


def main():
    parser = argparse.ArgumentParser(
        description="Extract healthy lemon leaves from a CC BY 4.0 dataset."
    )
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    first_page = fetch_page(label_id=0, offset=0, length=1)
    label_features = next(
        feature for feature in first_page["features"] if feature["name"] == "label"
    )
    label_names = label_features["type"]["names"]
    label_id = label_names.index(TARGET_LABEL)
    first_page = fetch_page(label_id, offset=0, length=PAGE_SIZE)
    total_rows = first_page["num_rows_total"]
    output_dir = args.output / CLASS_NAME
    output_dir.mkdir(parents=True, exist_ok=True)

    for offset in range(0, total_rows, PAGE_SIZE):
        page = first_page if offset == 0 else fetch_page(
            label_id,
            offset,
            min(PAGE_SIZE, total_rows - offset),
        )
        for item in page["rows"]:
            save_image(item, output_dir)
        print(
            f"{CLASS_NAME}: processed {min(offset + len(page['rows']), total_rows)}"
            f"/{total_rows}",
            flush=True,
        )
        time.sleep(0.2)

    count = len(list(output_dir.glob("*.jpg")))
    print({CLASS_NAME: count})
    print(
        "Source: Project-AgML lemon dataset, CC BY 4.0. "
        "Attribute Project-AgML and the original dataset authors."
    )


if __name__ == "__main__":
    main()
