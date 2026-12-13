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


DATASET = "InriaXagriscienceFM/sugarcane_disease_mendeley_classification"
ROWS_API = "https://datasets-server.huggingface.co/rows"
PAGE_SIZE = 10


def fetch_json(url: str):
    request = Request(url, headers={"User-Agent": "FasalShifa-dataset-loader/1.0"})
    with urlopen(request, timeout=90) as response:
        return json.load(response)


def fetch_image(url: str) -> Image.Image:
    request = Request(url, headers={"User-Agent": "FasalShifa-dataset-loader/1.0"})
    with urlopen(request, timeout=120) as response:
        image_bytes = response.read()
    with Image.open(BytesIO(image_bytes)) as image:
        image.load()
        image = image.convert("RGB")
        image.thumbnail((1024, 1024))
        return image.copy()


def main():
    parser = argparse.ArgumentParser(
        description="Fetch only Red rot images from the public HF rows API."
    )
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    first_page = fetch_json(
        ROWS_API
        + "?"
        + urlencode(
            {
                "dataset": DATASET,
                "config": "default",
                "split": "train",
                "offset": 0,
                "length": PAGE_SIZE,
            }
        )
    )
    total_rows = first_page["num_rows_total"]
    label_names = first_page["features"][1]["type"]["names"]
    red_rot_label = label_names.index("Red rot")
    output_dir = args.output / "sugarcane_red_rot"
    output_dir.mkdir(parents=True, exist_ok=True)
    count = len(list(output_dir.glob("*.jpg")))

    for offset in range(0, total_rows, PAGE_SIZE):
        page = fetch_json(
            ROWS_API
            + "?"
            + urlencode(
                {
                    "dataset": DATASET,
                    "config": "default",
                    "split": "train",
                    "offset": offset,
                    "length": min(PAGE_SIZE, total_rows - offset),
                }
            )
        )
        for item in page["rows"]:
            row = item["row"]
            if row["label"] != red_rot_label:
                continue

            image = fetch_image(row["image"]["src"])
            image.save(output_dir / f"{count:06d}.jpg", quality=90)
            count += 1
            print(f"Downloaded Red rot image {count}", flush=True)
        time.sleep(0.2)

    print({"sugarcane_red_rot": count})


if __name__ == "__main__":
    main()
