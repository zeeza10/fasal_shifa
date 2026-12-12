"""Shared reproducibility, evaluation, checkpoint, and export helpers."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any, Mapping, Sequence


DEFAULT_TRAINING_CONFIG: dict[str, Any] = {
    "epochs": 30,
    "batch_size": 32,
    "seed": 42,
    "min_images": 100,
    "learning_rate": 0.001,
    "fine_tune_learning_rate": 0.00001,
    "fine_tune_layers": 25,
    "early_stopping_patience": 5,
    "reduce_lr_patience": 2,
    "augmentation": {
        "horizontal_flip": True,
        "rotation_factor": 0.08,
        "zoom_factor": 0.12,
        "contrast_factor": 0.12,
    },
}


def load_training_config(
    config_path: Path | None,
    overrides: Mapping[str, Any],
) -> dict[str, Any]:
    config = dict(DEFAULT_TRAINING_CONFIG)
    if config_path is not None:
        try:
            supplied = json.loads(config_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as error:
            raise ValueError(f"Cannot read training config: {error}") from error
        if not isinstance(supplied, dict):
            raise ValueError("Training config must be a JSON object.")
        unknown = set(supplied) - set(config)
        if unknown:
            raise ValueError(
                "Unknown training config keys: " + ", ".join(sorted(unknown))
            )
        config.update(supplied)

    for key, value in overrides.items():
        if value is not None:
            config[key] = value
    for key in (
        "epochs",
        "batch_size",
        "min_images",
        "fine_tune_layers",
        "early_stopping_patience",
        "reduce_lr_patience",
    ):
        if not isinstance(config[key], int) or isinstance(config[key], bool):
            raise ValueError(f"Training config {key} must be an integer.")
        if config[key] <= 0:
            raise ValueError(f"Training config {key} must be positive.")
    if not isinstance(config["seed"], int) or isinstance(config["seed"], bool):
        raise ValueError("Training config seed must be an integer.")
    if config["seed"] < 0:
        raise ValueError("Training config seed must be non-negative.")
    for key in ("learning_rate", "fine_tune_learning_rate"):
        if (
            not isinstance(config[key], (int, float))
            or isinstance(config[key], bool)
            or not math.isfinite(config[key])
            or config[key] <= 0
        ):
            raise ValueError(f"Training config {key} must be positive.")
    augmentation = config["augmentation"]
    if not isinstance(augmentation, dict) or set(augmentation) != set(
        DEFAULT_TRAINING_CONFIG["augmentation"]
    ):
        raise ValueError("Training config augmentation fields are invalid.")
    if not isinstance(augmentation["horizontal_flip"], bool):
        raise ValueError("augmentation.horizontal_flip must be a boolean.")
    for key in ("rotation_factor", "zoom_factor", "contrast_factor"):
        value = augmentation[key]
        if (
            not isinstance(value, (int, float))
            or isinstance(value, bool)
            or not math.isfinite(value)
            or value < 0
            or value > 1
        ):
            raise ValueError(f"augmentation.{key} must be between 0 and 1.")
    return config


def write_json(path: Path, payload: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(payload, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )


def evaluate_classifier(
    model: Any,
    test_dataset: Any,
    class_names: Sequence[str],
) -> dict[str, Any]:
    import numpy as np
    from sklearn.metrics import classification_report, confusion_matrix

    y_true: list[int] = []
    y_pred: list[int] = []
    for images, labels in test_dataset:
        predictions = model.predict(images, verbose=0)
        y_true.extend(np.argmax(labels.numpy(), axis=1).tolist())
        y_pred.extend(np.argmax(predictions, axis=1).tolist())

    return {
        "evaluation_split": "test",
        "sample_count": len(y_true),
        "class_names": list(class_names),
        "per_class_metrics": classification_report(
            y_true,
            y_pred,
            labels=list(range(len(class_names))),
            target_names=list(class_names),
            digits=4,
            zero_division=0,
            output_dict=True,
        ),
        "confusion_matrix": confusion_matrix(
            y_true,
            y_pred,
            labels=list(range(len(class_names))),
        ).tolist(),
    }


def checkpoint_callback(output_dir: Path, tf: Any) -> Any:
    checkpoint_dir = output_dir / "checkpoints"
    checkpoint_dir.mkdir(parents=True, exist_ok=True)
    return tf.keras.callbacks.ModelCheckpoint(
        filepath=str(checkpoint_dir / "best.keras"),
        monitor="val_accuracy",
        mode="max",
        save_best_only=True,
    )


def build_image_datasets(
    records: Sequence[Mapping[str, Any]],
    class_names: Sequence[str],
    config: Mapping[str, Any],
) -> tuple[Any, Any, Any]:
    import tensorflow as tf

    augmentation_config = config["augmentation"]
    augmentation_layers = []
    if augmentation_config["horizontal_flip"]:
        augmentation_layers.append(tf.keras.layers.RandomFlip("horizontal"))
    augmentation_layers.extend(
        [
            tf.keras.layers.RandomRotation(augmentation_config["rotation_factor"]),
            tf.keras.layers.RandomZoom(augmentation_config["zoom_factor"]),
            tf.keras.layers.RandomContrast(augmentation_config["contrast_factor"]),
        ]
    )
    augment = tf.keras.Sequential(augmentation_layers, name="augmentation")

    def dataset_for(split: str) -> Any:
        selected = [record for record in records if record["split"] == split]
        paths = [record["path"] for record in selected]
        labels = [class_names.index(record["class_name"]) for record in selected]
        dataset = tf.data.Dataset.from_tensor_slices((paths, labels))
        if split == "train":
            dataset = dataset.shuffle(
                len(selected),
                seed=config["seed"],
                reshuffle_each_iteration=True,
            )

        def load_image(path: Any, label: Any) -> tuple[Any, Any]:
            image = tf.io.decode_image(
                tf.io.read_file(path),
                channels=3,
                expand_animations=False,
            )
            image.set_shape([None, None, 3])
            image = tf.image.resize(image, [224, 224])
            return image, tf.one_hot(label, len(class_names))

        dataset = dataset.map(
            load_image,
            num_parallel_calls=tf.data.AUTOTUNE,
        )
        if split == "train":
            dataset = dataset.map(
                lambda image, label: (augment(image, training=True), label),
                num_parallel_calls=tf.data.AUTOTUNE,
            )
        dataset = dataset.map(
            lambda image, label: (image / 127.5 - 1.0, label),
            num_parallel_calls=tf.data.AUTOTUNE,
        )
        return dataset.batch(config["batch_size"]).prefetch(tf.data.AUTOTUNE)

    return (
        dataset_for("train"),
        dataset_for("validation"),
        dataset_for("test"),
    )


def convert_and_verify_tflite(
    model: Any,
    output_dir: Path,
    class_names: Sequence[str],
    test_dataset: Any,
    metadata: Mapping[str, Any],
    model_filename: str,
) -> dict[str, Any]:
    import numpy as np
    import tensorflow as tf

    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS]
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    model_bytes = converter.convert()
    interpreter = tf.lite.Interpreter(model_content=model_bytes)
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    if len(input_details) != 1 or len(output_details) != 1:
        raise RuntimeError("TFLite model must have one input and one output.")
    input_index = input_details[0]["index"]
    output_index = output_details[0]["index"]
    if input_details[0]["dtype"] != np.float32:
        raise RuntimeError("TFLite input dtype must be float32.")
    if output_details[0]["dtype"] != np.float32:
        raise RuntimeError("TFLite output dtype must be float32.")
    interpreter.resize_tensor_input(
        input_index,
        [1, 224, 224, 3],
        strict=False,
    )
    interpreter.allocate_tensors()
    output_details = interpreter.get_output_details()
    if list(output_details[0]["shape"]) != [1, len(class_names)]:
        raise RuntimeError(
            "TFLite output shape must be "
            f"[1,{len(class_names)}], got {output_details[0]['shape']}."
        )

    test_batch = next(iter(test_dataset.take(1)), None)
    if test_batch is None:
        raise RuntimeError("Cannot verify TFLite parity without test images.")
    image = test_batch[0][:1].numpy().astype(np.float32)
    keras_output = model(image, training=False).numpy()
    interpreter.set_tensor(input_index, image)
    interpreter.invoke()
    tflite_output = interpreter.get_tensor(output_index)
    if keras_output.shape != tflite_output.shape:
        raise RuntimeError(
            f"TFLite output shape {tflite_output.shape} does not match "
            f"Keras shape {keras_output.shape}."
        )
    if not np.all(np.isfinite(keras_output)) or not np.all(np.isfinite(tflite_output)):
        raise RuntimeError("Model produced non-finite parity-check output.")
    max_absolute_error = float(np.max(np.abs(keras_output - tflite_output)))
    if not np.allclose(keras_output, tflite_output, atol=0.1, rtol=0.1):
        raise RuntimeError(
            "TFLite conversion parity check failed; artifact was not exported."
        )

    output_dir.mkdir(parents=True, exist_ok=True)
    model_path = output_dir / model_filename
    model_path.write_bytes(model_bytes)
    (output_dir / "labels.txt").write_text(
        "\n".join(class_names) + "\n",
        encoding="utf-8",
    )
    final_metadata = {
        **metadata,
        "status": "research_only_not_for_diagnosis",
        "model_sha256": hashlib.sha256(model_bytes).hexdigest(),
        "input": [1, 224, 224, 3],
        "output": [1, len(class_names)],
        "dtype": "float32",
        "tflite_parity": {
            "checked_on": "held_out_test_sample",
            "max_absolute_error": max_absolute_error,
            "tolerance": {"atol": 0.1, "rtol": 0.1},
        },
        "license_review_required": True,
    }
    write_json(output_dir / "model_metadata.json", final_metadata)
    return final_metadata
