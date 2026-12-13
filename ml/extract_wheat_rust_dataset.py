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
        "InriaXagriscienceFM/bread_wheat_yellow_rust_19_wheat_classification",
        split="train",
    )
    label_names = dataset.features["label"].names
    counts = {"wheat_healthy": 0, "wheat_rust": 0}

    for row in dataset:
        label = row["label"]
        label_name = label if isinstance(label, str) else label_names[label]
        class_name = "wheat_healthy" if label_name == "0" else "wheat_rust"
        class_dir = args.output / class_name
        class_dir.mkdir(parents=True, exist_ok=True)
        row["image"].convert("RGB").save(
            class_dir / f"{counts[class_name]:06d}.jpg",
            quality=95,
        )
        counts[class_name] += 1

    print(counts)
    print(
        "Rust severity labels were grouped into wheat_rust; "
        "confirm mapping against the source paper before deployment."
    )


if __name__ == "__main__":
    main()
