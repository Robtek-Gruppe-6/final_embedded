#!/usr/bin/env python3
"""Preprocess one raw IMU CSV like cnn_model.py and stream it to the CNN."""
import argparse
import struct
import sys
from pathlib import Path

import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import serial
from sklearn.metrics import ConfusionMatrixDisplay, confusion_matrix

T, CH, FRAC = 128, 6, 20
N_CLASSES = 5
COLS = ["acc_x", "acc_y", "acc_z", "gyro_x", "gyro_y", "gyro_z"]
ROOT = Path(__file__).resolve().parent
NORMALIZATION_FILE = ROOT / "dataset" / "augmented_development_v3" / "normalization.npz"
CLASS_NAMES_FILE = ROOT / "weights_c_style" / "class_names.txt"
DATA_T_MAX = (1 << 11) - (1.0 / (1 << FRAC))  # ap_fixed<32,12> maximum


def preprocess_recording(csv_path):
    df = pd.read_csv(csv_path)
    required = ["timestamp"] + COLS
    missing = [column for column in required if column not in df.columns]
    if missing:
        raise ValueError(f"{csv_path} is missing required columns: {', '.join(missing)}")

    if "label" in df.columns:
        required.append("label")
    df = df.dropna(subset=required)

    timestamps = df["timestamp"].to_numpy(dtype=np.float32)
    sensor_data = df[COLS].to_numpy(dtype=np.float32)
    label = None
    if "label" in df.columns:
        labels = df["label"].astype(str).str.strip().unique()
        if len(labels) != 1:
            raise ValueError(
                f"{csv_path} must contain one label per recording; found {labels}"
            )
        label = labels[0]

    timestamps, unique_indices = np.unique(timestamps, return_index=True)
    sensor_data = sensor_data[unique_indices]
    if len(timestamps) < 2:
        raise ValueError(f"{csv_path} must contain at least two unique timestamps")

    new_timestamps = np.linspace(timestamps[0], timestamps[-1], T)
    window = np.zeros((T, CH), dtype=np.float32)
    for channel in range(CH):
        window[:, channel] = np.interp(
            new_timestamps, timestamps, sensor_data[:, channel]
        )
    return window, label


def load_training_parameters():
    if not NORMALIZATION_FILE.is_file():
        raise FileNotFoundError(
            f"Training normalization was not found at {NORMALIZATION_FILE}. "
            "Run cnn_model.py first so it can save normalization.npz."
        )
    if not CLASS_NAMES_FILE.is_file():
        raise FileNotFoundError(
            f"Model class order was not found at {CLASS_NAMES_FILE}. "
            "Run cnn_model.py first so it can export class_names.txt."
        )

    with np.load(NORMALIZATION_FILE) as params:
        mean = params["mean"].astype(np.float32)
        std = params["std"].astype(np.float32)
    if mean.shape != (CH,) or std.shape != (CH,):
        raise ValueError(
            f"Expected six normalization values, got mean {mean.shape} and std {std.shape}"
        )
    if not np.all(np.isfinite(mean)) or not np.all(np.isfinite(std)) or np.any(std <= 0):
        raise ValueError("Training normalization contains invalid mean/std values")

    classes = [
        name.strip()
        for name in CLASS_NAMES_FILE.read_text(encoding="utf-8").splitlines()
        if name.strip()
    ]
    if len(classes) != N_CLASSES:
        raise ValueError(f"Expected {N_CLASSES} model classes, found {len(classes)}")
    return mean, std, classes


def quantise(win):
    q = np.round(np.clip(win, -2048.0, DATA_T_MAX) * (1 << FRAC))
    return q.astype("<i4").reshape(-1)  # row-major: ax0,ay0,az0,gx0,gy0,gz0,ax1,...


def build_frame(q):
    return q.tobytes()


def read_response(ser):
    n = 1 + 4 + 4 * N_CLASSES
    body = ser.read(n)
    if len(body) != n:
        raise TimeoutError("short/no response from board")
    pred, us = struct.unpack("<BI", body[:5])
    logits = struct.unpack("<%df" % N_CLASSES, body[5:])
    return 0, pred, us, logits


def collect_csv_files(input_path, classes):
    source = Path(input_path).expanduser()
    if source.is_file():
        return [source], source.parent
    if not source.is_dir():
        raise FileNotFoundError(f"CSV file or folder not found: {source}")

    class_dirs = [source / name for name in classes if (source / name).is_dir()]
    search_dirs = class_dirs if class_dirs else [source]
    csv_files = sorted(
        csv_path
        for directory in search_dirs
        for csv_path in directory.rglob("*.csv")
        if csv_path.name.lower() != "manifest.csv"
    )
    if not csv_files:
        raise ValueError(f"No recording CSV files found in {source}")
    return csv_files, source


def save_confusion_matrix(true_labels, predictions, classes, output_path):
    matrix = confusion_matrix(
        true_labels, predictions, labels=list(range(len(classes)))
    )
    figure, axis = plt.subplots(figsize=(8, 6))
    display = ConfusionMatrixDisplay(
        confusion_matrix=matrix, display_labels=classes
    )
    display.plot(ax=axis, cmap="Blues", values_format="d", colorbar=False)
    axis.set_title("CNN confusion matrix")
    figure.tight_layout()
    figure.savefig(output_path, dpi=150)
    plt.close(figure)
    return matrix


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("input", help="one labeled CSV recording or a folder of recordings")
    ap.add_argument("--port", required=True, help="e.g. COM5 or /dev/ttyUSB1")
    ap.add_argument("--baud", type=int, default=921600)
    args = ap.parse_args()

    mean, std, classes = load_training_parameters()
    csv_files, source = collect_csv_files(args.input, classes)
    true_labels = []
    predictions = []

    with serial.Serial(args.port, args.baud, timeout=2) as ser:
        ser.reset_input_buffer()
        for index, csv_path in enumerate(csv_files, start=1):
            window, label = preprocess_recording(csv_path)
            if label not in classes:
                raise ValueError(
                    f"{csv_path} has label {label!r}, not in model classes {classes}"
                )
            window = ((window - mean) / std).astype(np.float32)
            ser.write(build_frame(quantise(window)))
            status, pred, us, _ = read_response(ser)
            if status != 0:
                sys.exit(f"board error status={status} for {csv_path}")
            if pred < 0 or pred >= len(classes):
                sys.exit(f"board returned invalid class index {pred} for {csv_path}")

            true_labels.append(classes.index(label))
            predictions.append(pred)
            print(
                f"{index}/{len(csv_files)} {csv_path.name}: "
                f"predicted={classes[pred]}, true={label} ({us} us)"
            )

    output_path = source / "confusion_matrix.png"
    matrix = save_confusion_matrix(
        true_labels, predictions, classes, output_path
    )
    print("\nConfusion matrix (rows=true, columns=predicted):")
    print(matrix)
    print(f"Saved confusion matrix to: {output_path}")
    print(f"Label accuracy: {np.trace(matrix)}/{len(true_labels)} "
          f"= {np.trace(matrix) / len(true_labels):.1%}")


if __name__ == "__main__":
    main()
