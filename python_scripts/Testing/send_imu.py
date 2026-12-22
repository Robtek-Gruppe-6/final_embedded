#!/usr/bin/env python3
"""Send raw IMU recordings to the board over UART and score its predictions.

Each CSV is resampled to 384 samples x 6 channels and sent as raw float32 sensor
values. Filtering is performed by the hardware, not in this script. The
--filter option labels which hardware filter was selected for the test.

Host -> board frame (little endian):
    0xA5 0x5A | model u8 (0 keep, 1 CNN, 2 SNN) | 2304 x float32 | u32 byte-sum
Board -> host response:
    0xA5 0x5A | status u8 | pred u8 | runtime_us u32 | 5 x float32 logits
"""
import argparse
import json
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

T, CH = 384, 6
N_CLASSES = 5
COLS = ["acc_x", "acc_y", "acc_z", "gyro_x", "gyro_y", "gyro_z"]
PYTHON_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DATASET = PYTHON_ROOT / "dataset" / "test_data"
CLASS_NAMES_FILE = PYTHON_ROOT / "CNN" / "weights_c_style" / "class_names.txt"
MAGIC = b"\xa5\x5a"
MODEL_IDS = {"keep": 0, "cnn": 1, "snn": 2}
FILTERS = ("none", "fir", "iir")
STATUS_TEXT = {
    0: "ok",
    1: "board timed out receiving the frame",
    2: "checksum mismatch",
    3: "inference failed / timed out",
    4: "no model loaded or bad model id",
    5: "model switch failed",
}


def preprocess_recording(csv_path):
    """Load one CSV and resample it to T samples. Returns (window[T, CH] float32, label)."""
    df = pd.read_csv(csv_path)
    required = ["timestamp"] + COLS
    missing = [column for column in required if column not in df.columns]
    if missing:
        raise ValueError(f"{csv_path} is missing required columns: {', '.join(missing)}")

    if "label" in df.columns:
        required.append("label")
    df = df.dropna(subset=required)

    timestamps = df["timestamp"].to_numpy(dtype=np.float64)
    sensor_data = df[COLS].to_numpy(dtype=np.float64)
    label = None
    if "label" in df.columns:
        labels = df["label"].astype(str).str.strip().unique()
        if len(labels) != 1:
            raise ValueError(
                f"{csv_path} must contain one label per recording; found {labels}"
            )
        label = labels[0]

    sort_indices = np.argsort(timestamps)
    timestamps = timestamps[sort_indices]
    sensor_data = sensor_data[sort_indices]
    timestamps, unique_indices = np.unique(timestamps, return_index=True)
    sensor_data = sensor_data[unique_indices]
    if len(timestamps) < 2:
        raise ValueError(f"{csv_path} must contain at least two unique timestamps")
    if not np.isfinite(timestamps).all() or not np.isfinite(sensor_data).all():
        raise ValueError(f"{csv_path} contains non-finite timestamps or sensor data")

    new_timestamps = np.linspace(timestamps[0], timestamps[-1], T)
    window = np.zeros((T, CH), dtype=np.float32)
    for channel in range(CH):
        window[:, channel] = np.interp(
            new_timestamps, timestamps, sensor_data[:, channel]
        )
    return window, label


def load_class_names():
    if not CLASS_NAMES_FILE.is_file():
        raise FileNotFoundError(
            f"Model class order was not found at {CLASS_NAMES_FILE}. "
            "Run cnn_model.py first so it can export class_names.txt."
        )
    classes = [
        name.strip()
        for name in CLASS_NAMES_FILE.read_text(encoding="utf-8").splitlines()
        if name.strip()
    ]
    if len(classes) != N_CLASSES:
        raise ValueError(f"Expected {N_CLASSES} model classes, found {len(classes)}")
    return classes


def build_frame(window, model_id):
    """Encode a raw window in the board's framed float32 UART protocol."""
    values = np.asarray(window, dtype="<f4")
    if values.shape != (T, CH):
        raise ValueError(f"Expected an IMU window shaped {(T, CH)}, got {values.shape}")
    if not np.isfinite(values).all():
        raise ValueError("IMU window contains non-finite sensor values")
    if model_id not in MODEL_IDS.values():
        raise ValueError(f"Invalid model id: {model_id}")
    payload = np.ascontiguousarray(values).tobytes()
    checksum = sum(payload) & 0xFFFFFFFF
    return MAGIC + bytes([model_id]) + payload + struct.pack("<I", checksum)


def read_response(ser):
    matched = 0
    while matched < len(MAGIC):
        byte = ser.read(1)
        if not byte:
            raise TimeoutError("no response from board")
        if byte[0] == MAGIC[matched]:
            matched += 1
        else:
            matched = 1 if byte[0] == MAGIC[0] else 0

    response_format = "<BBI%df" % N_CLASSES
    response_size = struct.calcsize(response_format)
    body = ser.read(response_size)
    if len(body) != response_size:
        raise TimeoutError("short response from board")
    status, pred, us, *logits = struct.unpack(response_format, body)
    return status, pred, us, logits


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


def save_confusion_matrix(
    true_labels, predictions, classes, output_path, test_name, model_name,
    filter_name, average_inference_us,
):
    matrix = confusion_matrix(
        true_labels, predictions, labels=list(range(len(classes)))
    )
    row_totals = matrix.sum(axis=1, keepdims=True)
    normalized_matrix = np.divide(
        matrix,
        row_totals,
        out=np.zeros(matrix.shape, dtype=np.float64),
        where=row_totals != 0,
    )
    accuracy = np.trace(matrix) / matrix.sum()

    figure, axes = plt.subplots(1, 2, figsize=(14, 6))
    count_display = ConfusionMatrixDisplay(
        confusion_matrix=matrix, display_labels=classes
    )
    count_display.plot(
        ax=axes[0], cmap="Blues", values_format="d", colorbar=False
    )
    axes[0].set_title("Confusion matrix (counts)")

    normalized_display = ConfusionMatrixDisplay(
        confusion_matrix=normalized_matrix, display_labels=classes
    )
    normalized_display.plot(
        ax=axes[1], cmap="Blues", values_format=".1%", colorbar=False
    )
    axes[1].set_title("Normalized by true class")

    figure.suptitle(
        f"Test: {test_name} | Model: {model_name.upper()} | "
        f"Filter: {filter_name.upper()} | Accuracy: {accuracy:.1%} "
        f"({np.trace(matrix)}/{matrix.sum()}) | "
        f"Avg inference: {average_inference_us:.1f} us"
    )
    figure.tight_layout(rect=(0, 0, 1, 0.92))
    figure.savefig(output_path, dpi=150)
    plt.close(figure)
    return matrix


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "input",
        nargs="?",
        type=Path,
        default=DEFAULT_DATASET,
        help=f"labeled CSV or dataset folder (default: {DEFAULT_DATASET})",
    )
    ap.add_argument("--port", default="COM8", help="serial port (default: COM8)")
    ap.add_argument("--baud", type=int, default=4000000,
                    help="must match the board's UART baud rate (default: 4000000)")
    ap.add_argument("--model", choices=list(MODEL_IDS), default="cnn",
                    help="which model the board should use")
    ap.add_argument(
        "--filter",
        choices=FILTERS,
        default="none",
        help="label the hardware filter selected for this test; does not change it",
    )
    ap.add_argument(
        "--test-name",
        help="label for this test in the confusion-matrix figure "
             "(defaults to the input folder or CSV name)",
    )
    args = ap.parse_args()

    classes = load_class_names()
    csv_files, source = collect_csv_files(args.input, classes)
    model_id = MODEL_IDS[args.model]
    test_name = args.test_name or (
        args.input.stem if args.input.is_file() else args.input.name
    )
    true_labels = []
    predictions = []
    inference_times_us = []
    failures = 0

    print(
        f"Test: {test_name} | model={args.model} | filter={args.filter} | "
        f"port={args.port} | baud={args.baud}"
    )
    with serial.Serial(args.port, args.baud, timeout=5) as ser:
        for index, csv_path in enumerate(csv_files, start=1):
            window, label = preprocess_recording(csv_path)
            if label not in classes:
                raise ValueError(
                    f"{csv_path} has label {label!r}, not in model classes {classes}"
                )

            ser.reset_input_buffer()
            frame = build_frame(window, model_id)
            written = ser.write(frame)
            if written != len(frame):
                raise IOError(
                    f"short UART write for {csv_path}: sent {written} of {len(frame)} bytes"
                )
            ser.flush()
            status, pred, us, _ = read_response(ser)

            if status != 0:
                failures += 1
                print(f"{index}/{len(csv_files)} {csv_path.name}: "
                      f"board error {status} "
                      f"({STATUS_TEXT.get(status, 'unknown')}), skipped")
                continue
            if pred >= len(classes):
                sys.exit(f"board returned invalid class index {pred} for {csv_path}")

            true_labels.append(classes.index(label))
            predictions.append(pred)
            inference_times_us.append(us)
            print(
                f"{index}/{len(csv_files)} {csv_path.name}: "
                f"predicted={classes[pred]}, true={label} ({us} us)"
            )

    if not true_labels:
        sys.exit("No successful predictions, nothing to score.")

    average_inference_us = float(np.mean(inference_times_us))
    output_path = source / f"confusion_matrix_{args.model}_{args.filter}.png"
    matrix = save_confusion_matrix(
        true_labels, predictions, classes, output_path,
        test_name, args.model, args.filter, average_inference_us,
    )
    summary_path = source / f"inference_summary_{args.model}_{args.filter}.json"
    summary = {
        "test_name": test_name,
        "model": args.model,
        "hardware_filter": args.filter,
        "average_inference_time_us": average_inference_us,
        "successful_inferences": len(inference_times_us),
        "failed_inferences": failures,
        "accuracy": float(np.trace(matrix) / len(true_labels)),
    }
    summary_path.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")

    print("\nConfusion matrix (rows=true, columns=predicted):")
    print(matrix)
    print(f"Saved confusion matrix to: {output_path}")
    print(f"Label accuracy: {np.trace(matrix)}/{len(true_labels)} "
          f"= {np.trace(matrix) / len(true_labels):.1%}")
    print(f"Average board inference time: {average_inference_us:.1f} us")
    print(f"Saved inference summary to: {summary_path}")
    if failures:
        print(f"{failures} recording(s) failed on the board and were not scored.")


if __name__ == "__main__":
    main()
