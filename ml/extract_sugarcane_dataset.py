import argparse
import sys
from pathlib import Path

_REPOSITORY_ROOT = str(Path(__file__).resolve().parents[1])
if _REPOSITORY_ROOT not in sys.path:
    sys.path.insert(0, _REPOSITORY_ROOT)

import tools.hf_ipv4
tools.hf_ipv4.install()
from datasets import load_dataset


CLASS_MAP = {
    "Healthy": "sugarcane_healthy",
    "Smut": "sugarcane_smut",
    "BrownRust": "sugarcane_rust",
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    dataset = load_dataset(
        "Project-AgML/sugarcane_leaf_disease_classification",
        split="train",
    )
    label_names = dataset.features["label"].names
    counts = {name: 0 for name in CLASS_MAP.values()}

    for row in dataset:
        label = row["label"]
        label_name = label if isinstance(label, str) else label_names[label]
        mapped_name = CLASS_MAP.get(label_name)
        if mapped_name is None:
            continue

        class_dir = args.output / mapped_name
        class_dir.mkdir(parents=True, exist_ok=True)
        row["image"].convert("RGB").save(
            class_dir / f"{counts[mapped_name]:06d}.jpg",
            quality=95,
        )
        counts[mapped_name] += 1

    print(counts)


if __name__ == "__main__":
    main()
