import argparse
import json
import sys
import time
from concurrent.futures import ThreadPoolExecutor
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


DATASET = "InriaXagriscienceFM/maize_corn_corn_leaf_disease_detection"
ROWS_API = "https://datasets-server.huggingface.co/filter"
CLASS_MAP = {
    "Gray Leaf Spot": "maize_gray_leaf_spot",
    "Healthy": "maize_healthy",
}
PAGE_SIZE = 100
MAX_WORKERS = 8


def fetch_json(url: str):
    request = Request(url, headers={"User-Agent": "FasalShifa-dataset-loader/1.0"})
    with urlopen(request, timeout=90) as response:
        return json.load(response)


def fetch_page(label_id: int, offset: int, length: int):
    query = urlencode(
        {
            "dataset": DATASET,
            "config": "default",
            "split": "train",
            "where": f'"label"={label_id}',
            "offset": offset,
            "length": length,
        }
    )
    return fetch_json(f"{ROWS_API}?{query}")


def save_image(row, output_dir: Path):
    source_row = row["row"]
    output_path = output_dir / f"{row['row_idx']:06d}.jpg"
    if output_path.exists():
        return False

    image_url = source_row["image"]["src"]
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
    return True


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    counts = {}
    first_page = fetch_page(label_id=0, offset=0, length=1)
    label_names = first_page["features"][1]["type"]["names"]
    with ThreadPoolExecutor(max_workers=MAX_WORKERS) as executor:
        for source_label, class_name in CLASS_MAP.items():
            label_id = label_names.index(source_label)
            first_page = fetch_page(
                label_id=label_id,
                offset=0,
                length=PAGE_SIZE,
            )
            total_rows = first_page["num_rows_total"]
            output_dir = args.output / class_name
            output_dir.mkdir(parents=True, exist_ok=True)
            count = 0

            for offset in range(0, total_rows, PAGE_SIZE):
                page = first_page if offset == 0 else fetch_page(
                    label_id=label_id,
                    offset=offset,
                    length=min(PAGE_SIZE, total_rows - offset),
                )
                rows = page["rows"]
                futures = [
                    executor.submit(save_image, item, output_dir)
                    for item in rows
                ]
                count += sum(future.result() for future in futures)
                print(
                    f"{class_name}: processed {min(offset + len(rows), total_rows)}"
                    f"/{total_rows}",
                    flush=True,
                )
                time.sleep(0.2)

            counts[class_name] = len(list(output_dir.glob("*.jpg")))

    print(counts)
    print("Source license: CC BY 4.0. Attribute InriaXagriscienceFM and Mendeley Data.")


if __name__ == "__main__":
    main()
