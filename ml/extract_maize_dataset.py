import argparse
import glob
import io
from pathlib import Path

import pyarrow.parquet as pq
from PIL import Image


LABELS = {
    7: "maize_gray_leaf_spot",
    8: "maize_common_rust",
    9: "maize_northern_leaf_blight",
    10: "maize_healthy",
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("parquet", nargs="+", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    counts = {name: 0 for name in LABELS.values()}
    parquet_paths = []
    for pattern in args.parquet:
        parquet_paths.extend(
            Path(path) for path in glob.glob(str(pattern))
        )
    if not parquet_paths:
        raise SystemExit("No matching Parquet files found.")

    for parquet_path in parquet_paths:
        table = pq.read_table(parquet_path, columns=["image", "label"])
        for label, image in zip(
            table["label"].to_pylist(),
            table["image"].to_pylist(),
        ):
            class_name = LABELS.get(label)
            if class_name is None:
                continue

            image_bytes = image.get("bytes")
            if not image_bytes:
                continue

            class_dir = args.output / class_name
            class_dir.mkdir(parents=True, exist_ok=True)
            output_path = class_dir / f"{label}_{counts[class_name]:06d}.jpg"
            with Image.open(io.BytesIO(image_bytes)) as source:
                source.convert("RGB").save(output_path, format="JPEG", quality=95)
            counts[class_name] += 1

    print(counts)


if __name__ == "__main__":
    main()
