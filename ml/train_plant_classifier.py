"""Train a research-only plant/non-plant MobileNetV2 classifier."""

from __future__ import annotations

import argparse
import random
from pathlib import Path

import numpy as np
import tensorflow as tf

from .group_split import SplitManifestError, load_group_split_manifest
from .training_clearance import (
    TrainingClearanceError,
    require_training_clearance,
)
from .training_utils import (
    build_image_datasets,
    checkpoint_callback,
    convert_and_verify_tflite,
    evaluate_classifier,
    load_training_config,
    write_json,
)


CLASS_NAMES = ["non_plant", "plant"]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Run a research-only plant/non-plant MobileNetV2 experiment using "
            "a verified group-safe three-way split manifest."
        )
    )
    parser.add_argument("--data", type=Path, required=True)
    parser.add_argument("--split-manifest", type=Path, required=True)
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("ml/artifacts/plant_classifier"),
    )
    parser.add_argument("--config", type=Path)
    parser.add_argument(
        "--clearance",
        type=Path,
        required=True,
        help="Human-reviewed JSON approval for this exact dataset and class set.",
    )
    parser.add_argument("--epochs", type=int)
    parser.add_argument("--batch-size", type=int)
    parser.add_argument("--seed", type=int)
    parser.add_argument("--min-images", type=int)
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


def build_model(config: dict) -> tuple[tf.keras.Model, tf.keras.Model]:
    base = tf.keras.applications.MobileNetV2(
        input_shape=(224, 224, 3),
        include_top=False,
        weights="imagenet",
        pooling="avg",
    )
    base.trainable = False
    inputs = tf.keras.Input(shape=(224, 224, 3))
    x = base(inputs, training=False)
    x = tf.keras.layers.Dropout(0.25)(x)
    outputs = tf.keras.layers.Dense(2, activation="softmax", name="predictions")(x)
    model = tf.keras.Model(inputs, outputs)
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=config["learning_rate"]),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )
    return model, base


def main() -> None:
    args = parse_args()
    config = args.training_config
    random.seed(config["seed"])
    np.random.seed(config["seed"])
    tf.random.set_seed(config["seed"])
    try:
        split = load_group_split_manifest(
            args.data,
            args.split_manifest,
            CLASS_NAMES,
            config["min_images"],
        )
    except SplitManifestError as error:
        raise SystemExit(f"Unsafe training data: {error}") from error

    try:
        clearance = require_training_clearance(
            args.clearance,
            split["dataset_sha256"],
            CLASS_NAMES,
        )
    except TrainingClearanceError as error:
        raise SystemExit(f"Training clearance blocked: {error}") from error

    args.output.mkdir(parents=True, exist_ok=True)
    write_json(args.output / "training_config.json", config)
    write_json(
        args.output / "dataset_version.json",
        {
            "dataset_sha256": split["dataset_sha256"],
            "split_manifest_sha256": split["manifest_sha256"],
            "split_counts": split["counts"],
            "image_hashes_included": True,
            "clearance_decision": clearance["decision"],
            "clearance_reviewed_by": clearance["reviewed_by"],
            "clearance_reviewed_at": clearance["reviewed_at"],
        },
    )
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
    history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=config["epochs"],
        callbacks=callbacks,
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
    )

    model = tf.keras.models.load_model(args.output / "checkpoints" / "best.keras")
    evaluation = evaluate_classifier(model, test_ds, CLASS_NAMES)
    evaluation["dataset_sha256"] = split["dataset_sha256"]
    evaluation["split_manifest_sha256"] = split["manifest_sha256"]
    write_json(args.output / "evaluation_report.json", evaluation)
    write_json(
        args.output / "training_history.json",
        {
            "frozen_base": history.history,
            "fine_tuning": fine_tune_history.history,
        },
    )
    convert_and_verify_tflite(
        model,
        args.output,
        CLASS_NAMES,
        test_ds,
        {
            "model": "MobileNetV2-PlantNonPlant",
            "dataset_sha256": split["dataset_sha256"],
            "split_manifest_sha256": split["manifest_sha256"],
            "split_counts": split["counts"],
            "normalization": "pixel / 127.5 - 1.0",
            "preprocessing": "RGB, bilinear resize 224x224",
            "output_labels": CLASS_NAMES,
            "decision_thresholds": None,
            "deployment_status": "blocked_pending_provenance_calibration_and_field_validation",
        },
        "plant_nonplant_classifier.tflite",
    )


if __name__ == "__main__":
    main()
