import argparse
import sys
from pathlib import Path

_REPOSITORY_ROOT = str(Path(__file__).resolve().parents[1])
if _REPOSITORY_ROOT not in sys.path:
    sys.path.insert(0, _REPOSITORY_ROOT)

import tools.hf_ipv4
tools.hf_ipv4.install()
from datasets import load_dataset


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    dataset = load_dataset(
        "InriaXagriscienceFM/bread_wheat_wheat_powdery_mildew_detection",
        split="train",
    )
    output_dir = args.output / "wheat_powdery_mildew"
    output_dir.mkdir(parents=True, exist_ok=True)
    count = 0

    for row in dataset:
        objects = row["objects"]
        if not objects["bbox"]:
            continue
        if any(category != 0 for category in objects["categories"]):
            raise ValueError("Unexpected class in the mildew dataset.")

        row["image"].convert("RGB").save(
            output_dir / f"{count:06d}.jpg",
            quality=95,
        )
        count += 1

    print({"wheat_powdery_mildew": count})
    print(
        "Images are labelled by disease bounding boxes; "
        "confirm the whole-image classification task before training."
    )


if __name__ == "__main__":
    main()
