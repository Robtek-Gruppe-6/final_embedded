#!/usr/bin/env python3

from pathlib import Path
import struct
import time

import numpy as np
import serial


BASE_DIR = Path(__file__).resolve().parent
ROOT = BASE_DIR / "synthetic_test"
SERIAL_PORT = "/dev/ttyUSB1"
BAUD_RATE = 4_000_000
MAX_SAMPLES_PER_CLASS = 1000
SERIAL_TIMEOUT_SECONDS = 30

SAMPLE_RATE_HZ = 100
T_STEPS = 210
FEATURE_NAMES = ("AX", "AY", "AZ", "GX", "GY", "GZ")
N_FEATURES = len(FEATURE_NAMES)
NUM_CLASSES = 5
ACCELERATION_SCALE_M_S2 = 9.81
GYRO_SCALE_DEG_S = 180.0
WEIGHT_SCALE = 128

CLASS_FOLDERS = ("square", "circle", "stroke", "triangle", "idle")
FRAME_START = b"\xAA\x55"
REPLY_SIZE = 27


def load_quantized_sequence(path: Path) -> tuple[int, np.ndarray]:
    rows = []

    with path.open(encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue

            values_by_name = {}
            for token in line.split():
                name, separator, value = token.partition("=")
                if (
                    not separator
                    or name not in FEATURE_NAMES
                    or name in values_by_name
                ):
                    raise ValueError(f"{path}:{line_number}: invalid IMU field {token!r}")
                try:
                    values_by_name[name] = float(value)
                except ValueError as exc:
                    raise ValueError(
                        f"{path}:{line_number}: invalid numeric value {value!r}"
                    ) from exc

            if set(values_by_name) != set(FEATURE_NAMES):
                raise ValueError(f"{path}:{line_number}: expected all AX-GZ fields")
            rows.append([values_by_name[name] for name in FEATURE_NAMES])

    if not 3 <= len(rows) <= T_STEPS:
        raise ValueError(
            f"{path}: expected 3..{T_STEPS} rows, found {len(rows)}"
        )

    sequence = np.asarray(rows, dtype=np.float32)
    if not np.isfinite(sequence).all():
        raise ValueError(f"{path}: IMU values must be finite")

    sequence[:, :3] /= np.float32(ACCELERATION_SCALE_M_S2)
    sequence[:, 3:] /= np.float32(GYRO_SCALE_DEG_S)
    scaled = sequence * np.float32(WEIGHT_SCALE)
    rounded = np.where(
        scaled >= 0,
        np.floor(scaled + np.float32(0.5)),
        np.ceil(scaled - np.float32(0.5)),
    )
    if np.any((rounded < -32768) | (rounded > 32767)):
        raise ValueError(f"{path}: quantized feature is outside int16 range")

    return len(sequence), rounded.astype(np.int16).reshape(-1)


def exchange_sample(ser, valid_steps: int, features: np.ndarray):
    packet = (
        FRAME_START
        + struct.pack("<H", valid_steps)
        + features.astype("<i2", copy=False).tobytes()
    )
    ser.reset_input_buffer()
    ser.write(packet)
    ser.flush()

    reply = ser.read(REPLY_SIZE)
    if len(reply) != REPLY_SIZE:
        raise RuntimeError(f"Incomplete FPGA reply ({len(reply)}/{REPLY_SIZE} bytes)")
    if reply[0] != 0xA5 or reply[-1] != 0x5A:
        raise RuntimeError(f"Invalid FPGA reply frame: {reply.hex()}")

    prediction = reply[1]
    time_us = struct.unpack_from("<I", reply, 2)[0]
    logits = struct.unpack_from("<iiiii", reply, 6)
    if prediction >= NUM_CLASSES:
        raise RuntimeError(f"FPGA returned invalid class index {prediction}")

    return prediction, time_us, logits


def main():
    if not ROOT.is_dir():
        raise FileNotFoundError(f"Test dataset folder does not exist: {ROOT}")

    samples_by_class = {}
    for class_name in CLASS_FOLDERS:
        class_dir = ROOT / class_name
        if not class_dir.is_dir():
            raise FileNotFoundError(f"Missing test class folder: {class_dir}")
        files = sorted(class_dir.glob("*.txt"))[:MAX_SAMPLES_PER_CLASS]
        if not files:
            raise FileNotFoundError(f"No .txt IMU samples found in {class_dir}")
        samples_by_class[class_name] = files

    total_samples = sum(len(files) for files in samples_by_class.values())
    confusion = np.zeros((NUM_CLASSES, NUM_CLASSES), dtype=np.int64)
    correct = 0
    total = 0

    print(f"Dataset: {ROOT}")
    print(f"Serial: {SERIAL_PORT} at {BAUD_RATE} baud")
    print(f"Sampling rate: {SAMPLE_RATE_HZ} Hz; max sequence length: {T_STEPS}")

    with serial.Serial(
        port=SERIAL_PORT,
        baudrate=BAUD_RATE,
        timeout=SERIAL_TIMEOUT_SECONDS,
        write_timeout=5,
    ) as ser:
        time.sleep(2)
        ser.reset_input_buffer()
        ser.reset_output_buffer()

        for label, class_name in enumerate(CLASS_FOLDERS):
            files = samples_by_class[class_name]
            print(f"\n{class_name}: testing {len(files)} samples")

            for path in files:
                valid_steps, features = load_quantized_sequence(path)
                prediction, time_us, logits = exchange_sample(
                    ser, valid_steps, features
                )
                total += 1
                correct += int(prediction == label)
                confusion[label, prediction] += 1
                progress = 100.0 * total / total_samples
                accuracy = 100.0 * correct / total
                print(
                    f"[{total:05d}/{total_samples:05d}] "
                    f"{progress:6.2f}% | "
                    f"{path.name[:24]:<24} | "
                    f"true={class_name:<8} | "
                    f"pred={CLASS_FOLDERS[prediction]:<8} | "
                    f"steps={valid_steps:3d} | "
                    f"time={time_us:8d} us | "
                    f"accuracy={accuracy:6.2f}%"
                )

    print(f"\nAccuracy: {correct}/{total} ({100 * correct / total:.2f}%)")
    print("Confusion matrix (rows=true, columns=predicted):")
    print(confusion)


if __name__ == "__main__":
    main()
