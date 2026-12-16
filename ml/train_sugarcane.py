"""Train the 11-class sugarcane disease model as a research-only experiment.

This entry point is intentionally separate from the 20-class multi-crop model.
It does not authorize deployment: data rights, expert labels, leakage checks,
field evaluation, and confidence calibration remain independent release gates.
"""
from __future__ import annotations

import argparse
import hashlib
import random
from pathlib import Path


from .group_split import SplitManifestError, load_group_split_manifest
from .training_clearance import TrainingClearanceError, require_training_clearance
from .training_utils import (
    build_image_datasets,
    checkpoint_callback,
    convert_and_verify_tflite,
    evaluate_classifier,
    load_training_config,
    write_json,
)


CLASS_NAMES = [
    "sugarcane_banded_chlorosis",
    "sugarcane_brown_spot",
    "sugarcane_brown_rust",
    "sugarcane_dried",
    "sugarcane_grassy_shoot",
    "sugarcane_healthy",
    "sugarcane_pokkah_boeng",
    "sugarcane_sett_rot",
    "sugarcane_smut",
    "sugarcane_viral_disease",
    "sugarcane_yellow_leaf",
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Train a research-only 11-class sugarcane MobileNetV2 model "
            "from a reviewed, group-safe dataset manifest."
        )
    )
    parser.add_argument("--data", type=Path, required=True)
    parser.add_argument("--split-manifest", type=Path, required=True)
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("ml/artifacts/sugarcane_11_class"),
    )
    parser.add_argument("--config", type=Path)
    parser.add_argument("--epochs", type=int)
    parser.add_argument("--batch-size", type=int)
    parser.add_argument("--seed", type=int)
    parser.add_argument("--min-images", type=int)
    parser.add_argument("--clearance", type=Path)
    parser.add_argument(
        "--preflight-only",
        action="store_true",
        help="Validate dataset/split and print its hash without training.",
    )
    args = parser.parse_args()
    args.training_config = load_training_config(
        args.config,
        {
            "epochs": args.epochs,
            "batch_size": args.batch_size,
            "seed": args.seed,
            "min_images": args.min_images,
        },
    )
    return args


def compute_class_weights(counts: dict[str, int]) -> dict[int, float]:
    if set(counts) != set(CLASS_NAMES) or any(counts[name] <= 0 for name in CLASS_NAMES):
        raise ValueError("Training counts must include every sugarcane class.")
    total = sum(counts.values())
    return {
        index: total / (len(CLASS_NAMES) * counts[name])
        for index, name in enumerate(CLASS_NAMES)
    }


def build_model(config: dict):
    import tensorflow as tf

    base = tf.keras.applications.MobileNetV2(
        input_shape=(224, 224, 3),
        include_top=False,
        weights="imagenet",
        pooling="avg",
    )
    base.trainable = False
    inputs = tf.keras.Input(shape=(224, 224, 3))
    features = base(inputs, training=False)
    features = tf.keras.layers.Dropout(0.25)(features)
    outputs = tf.keras.layers.Dense(
        len(CLASS_NAMES),
        activation="softmax",
        name="predictions",
    )(features)
    model = tf.keras.Model(inputs, outputs)
    model.compile(
        optimizer=tf.keras.optimizers.Adam(
            learning_rate=config["learning_rate"],
        ),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    return model, base


def main() -> None:
    args = parse_args()
    config = args.training_config
    random.seed(config["seed"])

    try:
        split = load_group_split_manifest(
            args.data,
            args.split_manifest,
            CLASS_NAMES,
            config["min_images"],
        )
    except SplitManifestError as error:
        raise SystemExit(f"Unsafe sugarcane training data: {error}") from error

    if args.preflight_only:
        print("DATASET PREFLIGHT PASSED")
        print(f"dataset_sha256={split['dataset_sha256']}")
        print(f"split_manifest_sha256={split['manifest_sha256']}")
        print(f"split_counts={split['counts']}")
        print("No model training was started. Obtain human clearance for this exact dataset hash.")
        return

    if args.clearance is None:
        raise SystemExit("--clearance is required unless --preflight-only is used.")
    try:
        clearance = require_training_clearance(
            args.clearance,
            split["dataset_sha256"],
            CLASS_NAMES,
        )
    except TrainingClearanceError as error:
        raise SystemExit(f"Training blocked by clearance gate: {error}") from error

    clearance_sha256 = hashlib.sha256(args.clearance.read_bytes()).hexdigest()
    import numpy as np
    import tensorflow as tf

    np.random.seed(config["seed"])
    tf.random.set_seed(config["seed"])

    args.output.mkdir(parents=True, exist_ok=True)
    write_json(args.output / "training_config.json", config)
    write_json(
        args.output / "dataset_version.json",
        {
            "task": "sugarcane_leaf_disease_classification",
            "class_names": CLASS_NAMES,
            "dataset_sha256": split["dataset_sha256"],
            "split_manifest_sha256": split["manifest_sha256"],
            "split_counts": split["counts"],
            "training_clearance_sha256": clearance_sha256,
            "training_clearance_decision": clearance["decision"],
            "image_hashes_included": True,
            "deployment_status": "research_only_not_for_diagnosis",
        },
    )

    train_counts = split["counts"]["train"]
    train_ds, val_ds, test_ds = build_image_datasets(
        split["records"],
        CLASS_NAMES,
        config,
    )
    model, base = build_model(config)
    callbacks = [
        checkpoint_callback(args.output, tf),
        tf.keras.callbacks.EarlyStopping(
            monitor="val_accuracy",
            mode="max",
            patience=config["early_stopping_patience"],
            restore_best_weights=True,
        ),
        tf.keras.callbacks.ReduceLROnPlateau(
            monitor="val_loss",
            factor=0.3,
            patience=config["reduce_lr_patience"],
            min_lr=1e-6,
        ),
    ]
    class_weights = compute_class_weights(train_counts)
    frozen_history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=config["epochs"],
        callbacks=callbacks,
        class_weight=class_weights,
    )

    base.trainable = True
    for layer in base.layers[:-config["fine_tune_layers"]]:
        layer.trainable = False
    model.compile(
        optimizer=tf.keras.optimizers.Adam(
            learning_rate=config["fine_tune_learning_rate"],
        ),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    fine_tune_history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=max(5, config["epochs"] // 3),
        callbacks=callbacks,
        class_weight=class_weights,
    )

    model = tf.keras.models.load_model(args.output / "checkpoints" / "best.keras")
    evaluation = evaluate_classifier(model, test_ds, CLASS_NAMES)
    evaluation.update(
        {
            "task": "sugarcane_leaf_disease_classification",
            "dataset_sha256": split["dataset_sha256"],
            "split_manifest_sha256": split["manifest_sha256"],
            "deployment_status": "research_only_not_for_diagnosis",
        }
    )
    write_json(args.output / "evaluation_report.json", evaluation)
    write_json(
        args.output / "training_history.json",
        {
            "frozen_base": frozen_history.history,
            "fine_tuning": fine_tune_history.history,
        },
    )
    metadata = convert_and_verify_tflite(
        model,
        args.output,
        CLASS_NAMES,
        test_ds,
        {
            "model": "MobileNetV2-Sugarcane-11-Class",
            "task": "sugarcane_leaf_disease_classification",
            "dataset_sha256": split["dataset_sha256"],
            "split_manifest_sha256": split["manifest_sha256"],
            "split_counts": split["counts"],
            "normalization": "pixel / 127.5 - 1.0",
            "preprocessing": "RGB, bilinear resize 224x224",
            "deployment_status": "research_only_not_for_diagnosis",
        },
        "sugarcane_disease_model.tflite",
    )
    print(
        "Research-only TFLite export complete: "
        f"sha256={metadata['model_sha256']}"
    )


if __name__ == "__main__":
    main()
