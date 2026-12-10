#!/usr/bin/env python3
"""Standalone IMU SNN trainer matching the CNN data pipeline, without training-time augmentation."""
import argparse
import copy
import csv
import json
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from sklearn.model_selection import GroupShuffleSplit
import torch
from torch import nn
from torch.utils.data import DataLoader, TensorDataset
import snntorch as snn
from snntorch import surrogate
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.utils.class_weight import compute_class_weight

# ============================================================
# DATASET CONFIGURATION (match the CNN)
# ============================================================
SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_DIR = SCRIPT_DIR.parent

ROOT = PROJECT_DIR / "dataset" / "aug4"
OUT_DIR = SCRIPT_DIR / "snn_output_erik_magnus_4"

NUM_CLASSES = 5
CLASS_NAMES = [
    "circle",
    "idle",
    "square",
    "stroke",
    "triangle"
]
SAMPLING_RATE = 100
SEQUENCE_LENGTH = 384
NUM_CHANNELS = 6
TRAIN_SPLIT = 0.70
VALIDATION_SPLIT = 0.15
TEST_SPLIT = 0.15

# Training settings
BATCH_SIZE = 16
EPOCHS = 20
LEARNING_RATE = 0.001
PATIENCE = 5
DROPOUT_RATE = 0.2

# Window preprocessing
WINDOW_SIZE = SEQUENCE_LENGTH 
DETREND_CHANNELS = (0, 1, 2)
FEATURE_COLUMNS = [
    "acc_x",
    "acc_y",
    "acc_z",
    "gyro_x",
    "gyro_y",
    "gyro_z"
]

# ============================================================
# SNN CONFIGURATION
# ============================================================
SEED = 99
POOL_SIZE = 4
N_FEATURES = NUM_CHANNELS
HIDDEN1, HIDDEN2 = 64, 32
BETA = 0.9
THRESHOLD = 1.0
WEIGHT_SCALE = 128  # Weight quantization only; NOT the input data scale.
# Optional SNN-only regularizer; zero for a CNN-like classification objective.
SPIKE_PENALTY_WEIGHT = 0.0

# ============================================================
# DATA LOADING AND PREPROCESSING
# ============================================================
def load_dataset():
    X = []
    y = []
    source_files = []
    source_groups = []

    csv_files = []
    for class_name in CLASS_NAMES:
        class_dir = ROOT / class_name
        class_files = sorted(class_dir.rglob("*.csv"))

        if not class_files:
            raise ValueError(
                f"No CSV recordings found for class '{class_name}' "
                f"in {class_dir}"
            )

        csv_files.extend(class_files)

    if not csv_files:
        raise ValueError(f"No CSV files found in {ROOT}")

    manifest_path = ROOT / "manifest.csv"
    manifest_groups = {}
    if manifest_path.is_file():
        manifest = pd.read_csv(manifest_path)
        required_manifest_columns = {"csv_path", "label", "parent_path"}
        if not required_manifest_columns.issubset(manifest.columns):
            raise ValueError(
                f"{manifest_path} must contain "
                f"{sorted(required_manifest_columns)}"
            )

        for row in manifest.itertuples(index=False):
            csv_path = str(row.csv_path).replace("\\", "/")
            parent_path = str(row.parent_path).replace("\\", "/")
            label = str(row.label).strip()
            group = f"{label}:{parent_path}"
            if csv_path in manifest_groups and manifest_groups[csv_path] != group:
                raise ValueError(
                    f"Conflicting source recordings for {csv_path} "
                    f"in {manifest_path}"
                )
            manifest_groups[csv_path] = group
            manifest_groups.setdefault(parent_path, group)

    augmented_files = [
        path for path in csv_files if "_aug_" in path.stem.lower()
    ]
    if augmented_files and not manifest_path.is_file():
        raise ValueError(
            f"Augmented recordings were found in {ROOT}, but {manifest_path} "
            "is missing. A manifest is required to keep augmented siblings "
            "together when splitting the dataset."
        )

    total_files = len(csv_files)
    print(f"Loading {total_files} recordings from {ROOT}...")

    skipped_files = 0
    for index, file_path in enumerate(csv_files, start=1):
        relative_path = file_path.relative_to(ROOT).as_posix()

        print(
            f"\rLoading recording {index}/{total_files}: {relative_path}",
            end="",
            flush=True
        )

        # Read CSV
        df = pd.read_csv(file_path)

        # Check required columns
        required_columns = ["timestamp"] + FEATURE_COLUMNS + ["label"]

        if not all(col in df.columns for col in required_columns):
            raise ValueError(f"Missing columns in {file_path}")

        # Remove rows with missing values
        df = df.dropna(subset=required_columns)

        if df.empty:
            print(f"\nSkipping empty recording: {relative_path}")
            skipped_files += 1
            continue

        # Get timestamps and sensor readings
        timestamps = df["timestamp"].to_numpy(dtype=np.float64)
        sensor_data = df[FEATURE_COLUMNS].to_numpy(dtype=np.float32)

        # Get the label for this recording
        labels = df["label"].astype(str).str.strip().unique()

        if len(labels) != 1:
            raise ValueError(
                f"Expected one label per file, found {labels} "
                f"in {file_path}"
            )

        label = labels[0]

        if label not in CLASS_NAMES:
            raise ValueError(
                f"Unknown label '{label}' in {file_path}"
            )

        if (
            "_aug_" in file_path.stem.lower()
            and relative_path not in manifest_groups
        ):
            raise ValueError(
                f"No source-recording entry for {relative_path} "
                f"in {manifest_path}"
            )
        source_group = manifest_groups.get(
            relative_path,
            f"{label}:{relative_path}"
        )

        # Sort timestamps and remove duplicates
        sort_indices = np.argsort(timestamps)
        timestamps = timestamps[sort_indices]
        sensor_data = sensor_data[sort_indices]

        timestamps, unique_indices = np.unique(
            timestamps,
            return_index=True
        )
        sensor_data = sensor_data[unique_indices]

        if len(timestamps) < 2:
            print(
                f"\nSkipping {relative_path}: "
                "fewer than two unique readings"
            )
            skipped_files += 1
            continue

        resampled_data = resample_recording(timestamps, sensor_data)
        class_index = CLASS_NAMES.index(label)
        X.append(resampled_data)
        y.append(class_index)
        source_files.append(relative_path)
        source_groups.append(source_group)

    print()

    if not X:
        raise ValueError(
            "No recordings were resampled. Check your recording lengths "
            "and timestamps."
        )

    X = np.asarray(X, dtype=np.float32)
    y = np.asarray(y, dtype=np.int64)

    print("Dataset loaded!")
    print("X shape:", X.shape)
    print("y shape:", y.shape)
    print("Unique source recordings:", len(set(source_groups)))
    print("Resampled recordings:", len(X))
    print("Skipped recordings:", skipped_files)

    for class_index, class_name in enumerate(CLASS_NAMES):
        count = np.sum(y == class_index)
        print(f"{class_name}: {count} recordings")

    return X, y, source_files, source_groups


def resample_recording(timestamps, sensor_data):
    target_timestamps = np.linspace(
        timestamps[0], timestamps[-1], WINDOW_SIZE
    )
    resampled = np.empty(
        (WINDOW_SIZE, sensor_data.shape[1]), dtype=np.float32
    )
    for channel in range(sensor_data.shape[1]):
        resampled[:, channel] = np.interp(
            target_timestamps, timestamps, sensor_data[:, channel]
        )
    return resampled


def temporal_average_pool(X, pool_size):
    """Average adjacent timesteps; a size of 1 leaves the input unchanged."""
    if X.ndim != 3:
        raise ValueError("Expected data with shape [samples, timesteps, channels].")
    if pool_size < 1 or X.shape[1] % pool_size:
        raise ValueError("Pool size must be positive and divide the timestep count.")
    if pool_size == 1:
        return X

    time_steps = X.shape[1] // pool_size
    return X.reshape(
        X.shape[0], time_steps, pool_size, X.shape[2]
    ).mean(axis=2)


def remove_window_mean(X):
    # Remove each window's average from the selected channels.
    # This reduces gravity and orientation offsets in accelerometer data.
    if not DETREND_CHANNELS:
        return X
    X = X.copy()
    channels = list(DETREND_CHANNELS)
    X[:, :, channels] -= X[:, :, channels].mean(axis=1, keepdims=True)
    return X


def split_dataset(
    X, y, source_groups, is_augmented, *, return_indices=False
):

    if not np.isclose(
        TRAIN_SPLIT + VALIDATION_SPLIT + TEST_SPLIT,
        1.0
    ):
        raise ValueError("Train, validation, and test splits must sum to 1.")

    groups = np.asarray(source_groups)
    is_augmented = np.asarray(is_augmented, dtype=bool)
    if len(X) != len(y) or len(X) != len(groups) or len(X) != len(is_augmented):
        raise ValueError("Data, labels, groups, and augmentation flags must match.")

    original_indices = np.flatnonzero(~is_augmented)
    if not len(original_indices):
        raise ValueError("No original recordings are available for validation and test.")

    test_splitter = GroupShuffleSplit(
        n_splits=1,
        test_size=TEST_SPLIT,
        random_state=42
    )
    train_val_local, test_local = next(
        test_splitter.split(
            X[original_indices],
            y[original_indices],
            groups=groups[original_indices]
        )
    )

    train_fraction = TRAIN_SPLIT / (TRAIN_SPLIT + VALIDATION_SPLIT)
    train_val_splitter = GroupShuffleSplit(
        n_splits=1,
        train_size=train_fraction,
        random_state=43
    )
    train_original_local, val_local = next(
        train_val_splitter.split(
            X[original_indices[train_val_local]],
            y[original_indices[train_val_local]],
            groups=groups[original_indices[train_val_local]]
        )
    )

    original_train_indices = original_indices[
        train_val_local[train_original_local]
    ]
    val_indices = original_indices[train_val_local[val_local]]
    test_indices = original_indices[test_local]
    train_groups = np.unique(groups[original_train_indices])
    train_indices = np.flatnonzero(np.isin(groups, train_groups))

    for split_name, indices in (
        ("training", train_indices),
        ("validation", val_indices),
        ("test", test_indices)
    ):
        missing_classes = set(range(NUM_CLASSES)) - set(y[indices])
        if missing_classes:
            missing_names = [CLASS_NAMES[i] for i in sorted(missing_classes)]
            raise ValueError(
                f"The {split_name} split is missing classes {missing_names}. "
                "Add more original source recordings or change the split."
            )

    X_train = X[train_indices]
    X_val = X[val_indices]
    X_test = X[test_indices]

    y_train = y[train_indices]
    y_val = y[val_indices]
    y_test = y[test_indices]

    print("Training recordings:", len(set(groups[train_indices])))
    print("Validation recordings:", len(set(groups[val_indices])))
    print("Test recordings:", len(set(groups[test_indices])))
    print("Training augmented recordings:", int(is_augmented[train_indices].sum()))
    if is_augmented[val_indices].any() or is_augmented[test_indices].any():
        raise RuntimeError("Validation and test splits must contain original recordings only.")

    result = (X_train, X_val, X_test, y_train, y_val, y_test)
    if return_indices:
        return (*result, train_indices, val_indices, test_indices)
    return result


def normalize_data(X_train, X_val, X_test):

    # Use training data only to calculate the mean and standard deviation.
    mean = np.mean(X_train, axis=(0, 1))
    std = np.std(X_train, axis=(0, 1))

    # Keep constant channels from causing division by zero.
    std = np.where(std == 0, 1.0, std)

    # Apply the training-data values to every split.
    X_train = (X_train - mean) / std
    X_val = (X_val - mean) / std
    X_test = (X_test - mean) / std

    # Saved with SNN exports, not over the CNN's normalization.npz.
    return X_train, X_val, X_test, mean, std


# ============================================================
# SNN MODEL, TRAINING AND FPGA EXPORT
# ============================================================
class IMUSNNMLP(nn.Module):
    def __init__(self, pool_size):
        super().__init__()
        if pool_size < 1 or SEQUENCE_LENGTH % pool_size:
            raise ValueError("Pool size must be positive and divide the sequence length.")
        self.pool_size = pool_size
        self.time_steps = SEQUENCE_LENGTH // pool_size
        self.fc1 = nn.Linear(N_FEATURES, HIDDEN1)
        self.fc2 = nn.Linear(HIDDEN1, HIDDEN2)
        self.fc3 = nn.Linear(HIDDEN2, NUM_CLASSES)
        self.dropout1 = nn.Dropout(p=DROPOUT_RATE)
        self.dropout2 = nn.Dropout(p=DROPOUT_RATE)
        # Keep neuron settings consistent with the FPGA model.
        options = dict(beta=BETA, threshold=THRESHOLD,
                       spike_grad=surrogate.fast_sigmoid(),
                       reset_mechanism='subtract', reset_delay=True)
        self.lif1 = snn.Leaky(**options)
        self.lif2 = snn.Leaky(**options)
        self.lif3 = snn.Leaky(**options)

    def forward(self, x, return_spike_stats=False):
        # Input sequences are averaged into groups before reaching the model.
        if x.ndim != 3 or x.shape[1:] != (self.time_steps, N_FEATURES):
            raise ValueError(
                f'Expected [batch,{self.time_steps},{N_FEATURES}], '
                f'got {tuple(x.shape)}'
            )
        m1 = x.new_zeros((x.size(0), HIDDEN1))
        m2 = x.new_zeros((x.size(0), HIDDEN2))
        m3 = x.new_zeros((x.size(0), NUM_CLASSES))
        logits_sum = x.new_zeros((x.size(0), NUM_CLASSES))
        spikes = x.new_zeros((x.size(0), 3)) if return_spike_stats else None

        # Compute the first layer for all timesteps at once.
        # Update each neuron's membrane one timestep at a time.
        cur1 = self.fc1(x)
        for t in range(self.time_steps):
            s1, m1 = self.lif1(cur1[:, t, :], m1)
            s2, m2 = self.lif2(self.fc2(self.dropout1(s1)), m2)
            s3, m3 = self.lif3(self.fc3(self.dropout2(s2)), m3)
            # Original SNN decision rule: average output membrane potential.
            logits_sum = logits_sum + m3
            if return_spike_stats:
                spikes = spikes + torch.stack((s1.sum(1), s2.sum(1), s3.sum(1)), dim=1)
        logits = logits_sum / self.time_steps
        return (logits, spikes) if return_spike_stats else logits


def make_loader(X, y, batch_size, shuffle, device):
    dataset = TensorDataset(torch.from_numpy(np.ascontiguousarray(X, dtype=np.float32)),
                            torch.from_numpy(np.ascontiguousarray(y, dtype=np.int64)))
    return DataLoader(dataset, batch_size=batch_size, shuffle=shuffle,
                      num_workers=0, pin_memory=device.type == 'cuda')


@torch.no_grad()
def evaluate(model, loader, device):
    model.eval()
    criterion = nn.CrossEntropyLoss(reduction='sum')
    loss, correct, total = 0.0, 0, 0
    logits_list = []
    for x, y in loader:
        x, y = x.to(device), y.to(device)
        logits = model(x)
        loss += criterion(logits, y).item()
        correct += (logits.argmax(1) == y).sum().item()
        total += len(y)
        logits_list.append(logits.cpu().numpy())
    return loss / total, correct / total, np.concatenate(logits_list)


def aggregate_group_logits(y_true, logits, groups):
    y_true = np.asarray(y_true)
    logits = np.asarray(logits)
    groups = np.asarray(groups)
    if y_true.ndim != 1 or logits.ndim != 2 or groups.ndim != 1:
        raise ValueError("Expected 1D labels/groups and 2D logits.")
    if len(y_true) != len(logits) or len(y_true) != len(groups):
        raise ValueError("Labels, logits, and groups must have matching lengths.")

    group_indices = {}
    for index, group in enumerate(groups):
        group_indices.setdefault(group, []).append(index)

    group_labels = []
    group_logits = []
    for group, indices in group_indices.items():
        labels = np.unique(y_true[indices])
        if len(labels) != 1:
            raise ValueError(f"Source group {group!r} contains multiple labels.")
        group_labels.append(labels[0])
        group_logits.append(logits[indices].mean(axis=0))

    return np.asarray(group_labels), np.asarray(group_logits)


def write_c_array(path, values):
    # Same numeric initializer format as the CNN exporter; no declaration.
    a = np.asarray(values, dtype=np.float32)
    def fmt(row):
        if row.ndim == 1:
            return '{' + ', '.join(f'{float(v):.9g}' for v in row) + '}'
        return '{\n' + ',\n'.join('    ' + fmt(r) for r in row) + '\n}'
    path.write_text(fmt(a), encoding='utf-8')


def quantize_weights(a):
    # Match the original SNN scale but saturate instead of wrapping on overflow.
    return np.clip(np.rint(a * WEIGHT_SCALE), -32768, 32767).astype(np.int16)


def export_fpga(model, out, mean, std, normalized, y, files, test_indices, test_logits):
    out.mkdir(parents=True, exist_ok=True)
    weights = {}
    for name in ('fc1', 'fc2', 'fc3'):
        layer = getattr(model, name)
        for suffix, tensor in [('w', layer.weight), ('b', layer.bias)]:
            key = f'{name}_{suffix}'
            a = tensor.detach().cpu().numpy()
            weights[key] = quantize_weights(a)
            np.save(out / f'{key}_float.npy', a)
            np.save(out / f'{key}_int16.npy', weights[key])
            write_c_array(out / f'{key}.txt', a)
            # CNN-style filenames, while retaining the existing SNN names.
            write_c_array(out / f'{name}_{"weights" if suffix == "w" else "bias"}.txt', a)
    # Preserve PyTorch [output neuron][input neuron] weight order.
    def c_float(v):
        s = f'{float(v):.9g}'
        if '.' not in s and 'e' not in s.lower():
            s += '.0'
        return s + 'f'
    with (out / 'fpga_weights.h').open('w', encoding='utf-8') as f:
        f.write('#ifndef SNN_FPGA_WEIGHTS_H\n#define SNN_FPGA_WEIGHTS_H\n#include <stdint.h>\n\n')
        f.write('// Weight order: [out][in]; divide integers by WEIGHT_SCALE.\n')
        f.write('// Input order: time-major, acc_x, acc_y, acc_z, gyro_x, gyro_y, gyro_z.\n')
        for name, value in dict(T_STEPS=model.time_steps,
                                POOL_SIZE=model.pool_size,
                                RAW_T_STEPS=SEQUENCE_LENGTH,
                                N_FEATURES=N_FEATURES,
                                INPUT_SIZE=model.time_steps*N_FEATURES,
                                SAMPLE_RATE_HZ=SAMPLING_RATE,
                                NUM_CLASSES=NUM_CLASSES, HIDDEN1=HIDDEN1,
                                HIDDEN2=HIDDEN2, WEIGHT_SCALE=WEIGHT_SCALE).items():
            f.write(f'#define {name} {value}\n')
        f.write('// Average each group of POOL_SIZE raw timesteps before inference.\n')
        f.write(f'#define LIF_BETA {c_float(BETA)}\n#define LIF_THRESHOLD {c_float(THRESHOLD)}\n')
        f.write('// LIF reset: subtract, delayed by one timestep; output: mean membrane.\n')
        f.write('// Class indices: ' + ', '.join(f'{i}={n}' for i,n in enumerate(CLASS_NAMES)) + '\n')
        f.write('static const float normalization_mean[N_FEATURES] = {' + ', '.join(map(c_float,mean)) + '};\n')
        f.write('static const float normalization_std[N_FEATURES] = {' + ', '.join(map(c_float,std)) + '};\n')
        f.write('static const uint8_t detrend_channel[N_FEATURES] = {' + ', '.join(str(int(i in DETREND_CHANNELS)) for i in range(N_FEATURES)) + '};\n\n')
        for name, a in weights.items():
            dims = ''.join(f'[{d}]' for d in a.shape)
            if a.ndim == 1:
                body = '{' + ', '.join(map(str,a.tolist())) + '}'
            else:
                body = '{\n' + ',\n'.join('    {' + ', '.join(map(str,row.tolist())) + '}' for row in a) + '\n}'
            f.write(f'static const int16_t {name}{dims} = {body};\n\n')
        f.write('#endif\n')
    write_c_array(out / 'normalization_mean.txt', mean)
    write_c_array(out / 'normalization_std.txt', std)
    np.savez(out / 'normalization.npz', mean=mean, std=std)
    (out / 'class_names.txt').write_text('\n'.join(CLASS_NAMES)+'\n', encoding='utf-8')
    # Same full normalized dataset export format as the CNN.
    # Test indices identify the held-out subset of these rows, in test-loader order.
    write_c_array(out / 'dataset_inputs.txt', normalized.reshape(len(normalized), -1))
    (out / 'dataset_labels.txt').write_text('{' + ', '.join(map(str,y.tolist())) + '}', encoding='utf-8')
    (out / 'dataset_files.txt').write_text('{\n' + ',\n'.join('    '+json.dumps(s) for s in files) + '\n}', encoding='utf-8')
    (out / 'dataset_size.txt').write_text(str(len(y)), encoding='utf-8')
    np.save(out / 'test_indices.npy', test_indices)
    (out / 'test_indices.txt').write_text('{' + ', '.join(map(str,test_indices.tolist())) + '}', encoding='utf-8')
    write_c_array(out / 'test_logits_float.txt', test_logits)
    np.save(out / 'test_logits_float.npy', test_logits)
    (out / 'test_predictions.txt').write_text('{' + ', '.join(map(str,test_logits.argmax(1).tolist())) + '}', encoding='utf-8')
    print('FPGA files saved to', out)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--epochs', type=int, default=EPOCHS)
    parser.add_argument('--batch-size', type=int, default=BATCH_SIZE)
    parser.add_argument('--lr', type=float, default=LEARNING_RATE)
    parser.add_argument('--patience', type=int, default=PATIENCE)
    parser.add_argument(
        '--pool-size',
        type=int,
        default=POOL_SIZE,
        help='Average this many adjacent timesteps (1 disables pooling)'
    )
    parser.add_argument('--output', type=Path, default=OUT_DIR)
    args = parser.parse_args()
    if min(args.epochs, args.batch_size, args.patience) < 1 or args.lr <= 0:
        parser.error('epochs, batch-size, patience and lr must be positive')
    if args.pool_size < 1 or SEQUENCE_LENGTH % args.pool_size:
        parser.error(
            f'pool-size must be positive and divide the sequence length '
            f'({SEQUENCE_LENGTH})'
        )
    out = args.output
    out.mkdir(parents=True, exist_ok=True)
    torch.manual_seed(SEED)
    np.random.seed(SEED)
    device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
    print('Device:', device, '| dataset:', ROOT)
    print(f'Epochs: {args.epochs} | Batch size: {args.batch_size} | LR: {args.lr} | Patience: {args.patience}')
    print(
        f'Temporal average pool size: {args.pool_size} '
        f'({SEQUENCE_LENGTH // args.pool_size} SNN timesteps)'
    )
    print('On-the-fly augmentation: disabled; precomputed augmentation is training-only')

    # Same preprocessing and group splits as the CNN (sort its CSV file lists too).
    X, y, files, groups = load_dataset()
    is_augmented = np.asarray(
        ["_aug_" in Path(file).stem.lower() for file in files],
        dtype=bool
    )
    X = remove_window_mean(X)
    (X_train, X_val, X_test, y_train, y_val, y_test,
     train_idx, val_idx, test_idx) = split_dataset(
        X, y, groups, is_augmented, return_indices=True
    )
    X_train, X_val, X_test, mean, std = normalize_data(X_train, X_val, X_test)
    normalized = ((X - mean) / std).astype(np.float32)
    del X
    X_train = temporal_average_pool(X_train, args.pool_size)
    X_val = temporal_average_pool(X_val, args.pool_size)
    X_test = temporal_average_pool(X_test, args.pool_size)
    normalized = temporal_average_pool(normalized, args.pool_size)
    class_weights = compute_class_weight('balanced', classes=np.arange(NUM_CLASSES), y=y_train)
    # Use only the windows already present in the dataset.
    print('Class weights:', {name: round(float(w), 2) for name, w in zip(CLASS_NAMES, class_weights)})
    print('Train:', X_train.shape, 'Validation:', X_val.shape, 'Test:', X_test.shape)
    np.savez(out / 'split_indices.npz', train=train_idx, val=val_idx, test=test_idx)
    train_loader = make_loader(X_train, y_train, args.batch_size, True, device)
    val_loader = make_loader(X_val, y_val, args.batch_size, False, device)
    test_loader = make_loader(X_test, y_test, args.batch_size, False, device)
    del X_train, X_val, X_test

    model = IMUSNNMLP(args.pool_size).to(device)
    optimizer = torch.optim.Adam(model.parameters(), lr=args.lr)
    # Keras class_weight uses per-sample weights and divides by batch size.
    criterion = nn.CrossEntropyLoss(reduction='none')
    class_weights = torch.tensor(class_weights, dtype=torch.float32, device=device)
    history = []
    best_loss, best_state, stale = float('inf'), None, 0
    # Show training progress live when an interactive display is available.
    plt.ion()
    fig, ax = plt.subplots()
    train_line, = ax.plot([], [], label='Train')
    val_line, = ax.plot([], [], label='Validation')
    ax.set_xlabel('Epoch')
    ax.set_ylabel('Accuracy')
    ax.set_xlim(1, max(args.epochs, 2))
    ax.set_ylim(0, 1)
    ax.legend()
    ax.grid()
    fig.tight_layout()
    plt.show(block=False)

    for epoch in range(1, args.epochs+1):
        model.train()
        ce_sum, correct, total = 0.0, 0, 0
        for batch, (x, labels) in enumerate(train_loader, 1):
            x, labels = x.to(device), labels.to(device)
            optimizer.zero_grad(set_to_none=True)
            if SPIKE_PENALTY_WEIGHT > 0:
                logits, spikes = model(x, return_spike_stats=True)
                penalty = SPIKE_PENALTY_WEIGHT * spikes.sum(1).mean()
            else:
                logits = model(x)
                penalty = 0.0
            ce = (criterion(logits, labels) * class_weights[labels]).mean()
            loss = ce + penalty
            loss.backward()
            optimizer.step()
            ce_sum += ce.item()*len(labels)
            correct += (logits.argmax(1) == labels).sum().item()
            total += len(labels)
            if batch % 100 == 0:
                print(f'Epoch {epoch} batch {batch}/{len(train_loader)} loss={loss.item():.4f}', flush=True)
        val_loss, val_acc, val_logits = evaluate(model, val_loader, device)
        val_report = classification_report(
            y_val, val_logits.argmax(1), labels=range(NUM_CLASSES),
            target_names=CLASS_NAMES, zero_division=0, output_dict=True
        )
        val_group_labels, val_group_logits = aggregate_group_logits(
            y_val, val_logits, np.asarray(groups)[val_idx]
        )
        val_group_report = classification_report(
            val_group_labels, val_group_logits.argmax(1),
            labels=range(NUM_CLASSES), target_names=CLASS_NAMES,
            zero_division=0, output_dict=True
        )
        row = dict(
            epoch=epoch, train_ce=ce_sum/total, train_acc=correct/total,
            val_loss=val_loss, val_acc=val_acc,
            val_macro_f1=val_report['macro avg']['f1-score'],
            val_group_acc=float(
                (val_group_logits.argmax(1) == val_group_labels).mean()
            ),
            val_group_macro_f1=val_group_report['macro avg']['f1-score']
        )
        for class_name in CLASS_NAMES:
            for metric in ('precision', 'recall', 'f1-score'):
                metric_name = metric.replace('-', '_')
                row[f'val_{class_name}_{metric_name}'] = val_report[class_name][metric]
                row[f'val_group_{class_name}_{metric_name}'] = val_group_report[class_name][metric]
        history.append(row)
        # Refresh both lines after each epoch's validation pass.
        epochs = [entry['epoch'] for entry in history]
        train_line.set_data(epochs, [entry['train_acc'] for entry in history])
        val_line.set_data(epochs, [entry['val_acc'] for entry in history])
        fig.canvas.draw_idle()
        fig.canvas.flush_events()
        plt.pause(0.001)
        print(
            f"Epoch {epoch}/{args.epochs}: loss={val_loss:.4f} "
            f"val_acc={val_acc:.4f} val_macro_f1={row['val_macro_f1']:.4f} "
            f"val_group_macro_f1={row['val_group_macro_f1']:.4f} "
            f"stroke P/R/F1={val_report['stroke']['precision']:.3f}/"
            f"{val_report['stroke']['recall']:.3f}/"
            f"{val_report['stroke']['f1-score']:.3f}",
            flush=True
        )
        if np.isfinite(val_loss) and val_loss < best_loss:
            best_loss, stale = val_loss, 0
            best_state = copy.deepcopy(model.state_dict())
        else:
            stale += 1
            if stale >= args.patience:
                print('Early stopping (training only; inference still uses all 384 timesteps).')
                break
    if best_state is None:
        raise RuntimeError('No valid checkpoint; check for non-finite loss.')
    model.load_state_dict(best_state)
    val_loss, val_acc, val_logits = evaluate(model, val_loader, device)
    val_predictions = val_logits.argmax(1)
    val_report = classification_report(
        y_val, val_predictions, labels=range(NUM_CLASSES),
        target_names=CLASS_NAMES, zero_division=0
    )
    val_cm = confusion_matrix(y_val, val_predictions, labels=range(NUM_CLASSES))
    val_group_labels, val_group_logits = aggregate_group_logits(
        y_val, val_logits, np.asarray(groups)[val_idx]
    )
    val_group_predictions = val_group_logits.argmax(1)
    val_group_report = classification_report(
        val_group_labels, val_group_predictions, labels=range(NUM_CLASSES),
        target_names=CLASS_NAMES, zero_division=0
    )
    val_group_cm = confusion_matrix(
        val_group_labels, val_group_predictions, labels=range(NUM_CLASSES)
    )
    print(
        f'Best-checkpoint validation loss: {val_loss:.4f}\n'
        f'Validation accuracy: {val_acc:.4f}\n{val_cm}\n{val_report}'
    )
    print(
        f'Validation by source group (mean logits per group; '
        f'{len(val_group_labels)} groups):\n{val_group_cm}\n{val_group_report}'
    )
    (out / 'validation_report.txt').write_text(
        f'Validation loss: {val_loss:.6f}\n'
        f'Validation accuracy: {val_acc:.6f}\n'
        f'Confusion matrix:\n{val_cm}\n{val_report}',
        encoding='utf-8'
    )
    (out / 'validation_group_report.txt').write_text(
        f'Aggregation: mean logits per source group\n'
        f'Source groups: {len(val_group_labels)}\n'
        f'Confusion matrix:\n{val_group_cm}\n{val_group_report}',
        encoding='utf-8'
    )
    test_loss, test_acc, test_logits = evaluate(model, test_loader, device)
    predictions = test_logits.argmax(1)
    report = classification_report(y_test, predictions, labels=range(NUM_CLASSES), target_names=CLASS_NAMES, zero_division=0)
    cm = confusion_matrix(y_test, predictions, labels=range(NUM_CLASSES))
    print(f'Test loss: {test_loss:.4f}\nTest accuracy: {test_acc:.4f}\n{cm}\n{report}')
    metadata = dict(
                    input_shape=[model.time_steps,N_FEATURES],
                    raw_input_shape=[SEQUENCE_LENGTH,N_FEATURES],
                    pool_size=model.pool_size,
                    pooling='temporal average',
                    class_names=CLASS_NAMES,
                    feature_columns=FEATURE_COLUMNS, sample_rate_hz=SAMPLING_RATE,
                    resampling_method='linear interpolation over recording timestamps',
                    resampled_length=WINDOW_SIZE, windows_per_recording=1,
                    detrend_channels=DETREND_CHANNELS,
                    normalization_mean=mean.tolist(), normalization_std=std.tolist(),
                    beta=BETA, threshold=THRESHOLD, reset_mechanism='subtract', reset_delay=True,
                    output_rule=f'mean output membrane potential over {model.time_steps} steps',
                    weight_order='out,in', weight_scale=WEIGHT_SCALE,
                    dropout_rate=DROPOUT_RATE,
                    batch_size=args.batch_size, epochs=args.epochs, learning_rate=args.lr,
                    patience=args.patience, spike_penalty_weight=SPIKE_PENALTY_WEIGHT,
                    training_time_augmentation=False,
                    precomputed_augmentation_in_training=True,
                    test_loss=test_loss, test_accuracy=test_acc, snntorch_version=snn.__version__)
    torch.save(model.state_dict(), out / 'snn_mlp_dict.pt')
    torch.save(dict(model_state_dict=model.state_dict(), **metadata), out / 'snn_mlp_checkpoint.pt')
    (out / 'run_info.json').write_text(json.dumps(metadata, indent=2), encoding='utf-8')
    (out / 'test_report.txt').write_text(f'Test loss: {test_loss:.6f}\nTest accuracy: {test_acc:.6f}\n{cm}\n{report}', encoding='utf-8')
    with (out / 'history.csv').open('w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=history[0].keys()); writer.writeheader(); writer.writerows(history)
    plt.ioff()
    fig.savefig(out / 'accuracy_vs_epoch.png', dpi=150)
    plt.close(fig)
    export_fpga(model, out / 'weights_c_style', mean, std, normalized, y, files, test_idx, test_logits)


if __name__ == '__main__':
    main()
