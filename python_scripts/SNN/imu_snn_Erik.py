#!/usr/bin/env python3
"""Standalone IMU SNN trainer matching the CNN data pipeline, without training-time augmentation."""
import argparse
import copy
import csv
import json
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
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
NUM_CLASSES = 5
CLASS_NAMES = [
    "circle",
    "idle",
    "square",
    "stroke",
    "triangle"
]
ROOT = PROJECT_DIR / "dataset" / "augmented_development_v5"
OUT_DIR = SCRIPT_DIR / "snn_output_erik"


SAMPLING_RATE = 100
SEQUENCE_LENGTH = 384
NUM_CHANNELS = 6
# Train, validation and test assignments are taken from manifest.csv.

# Training settings
BATCH_SIZE = 32
EPOCHS = 25
LEARNING_RATE = 0.0003
PATIENCE = 8

# Window preprocessing
WINDOW_SIZE = SEQUENCE_LENGTH
WINDOW_STRIDE = 10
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
SEED = 42
POOL_SIZE = 4
T_STEPS = SEQUENCE_LENGTH // POOL_SIZE
N_FEATURES = NUM_CHANNELS
HIDDEN1, HIDDEN2 = 64, 32
BETA = 0.9
THRESHOLD = 1.0

DROPOUT = 0.30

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
    source_splits = []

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
    if not manifest_path.is_file():
        raise ValueError(f"Missing split manifest: {manifest_path}")

    manifest = pd.read_csv(manifest_path)
    required_manifest_columns = {"csv_path", "label", "parent_path", "source", "split"}
    if not required_manifest_columns.issubset(manifest.columns):
        raise ValueError(
            f"{manifest_path} must contain {sorted(required_manifest_columns)}"
        )

    manifest_entries = {}
    group_splits = {}
    original_groups = set()
    for row in manifest.itertuples(index=False):
        csv_path = str(row.csv_path).replace("\\", "/")
        parent_path = str(row.parent_path).replace("\\", "/")
        label = str(row.label).strip()
        group = f"{label}:{parent_path}"
        split = str(row.split).strip().lower()
        source = str(row.source).strip().lower()
        if split not in ("train", "validation", "test"):
            raise ValueError(f"Invalid split '{split}' for {csv_path}")
        if source not in ("original", "augmented_real"):
            raise ValueError(f"Invalid source '{source}' for {csv_path}")
        if source != "original" and split != "train":
            raise ValueError(f"Augmented recording in {split}: {csv_path}")
        if "_aug_" in Path(csv_path).stem.lower() and source == "original":
            raise ValueError(f"Augmented filename marked as original: {csv_path}")
        if csv_path in manifest_entries:
            raise ValueError(f"Duplicate manifest entry: {csv_path}")
        if group in group_splits and group_splits[group] != split:
            raise ValueError(f"Source recording crosses splits: {group}")
        group_splits[group] = split
        if source == "original":
            original_groups.add(group)
        assume_100hz = str(getattr(row, "parent_rate_assumed", False)).strip().lower() == "true"
        manifest_entries[csv_path] = (group, split, source, label, assume_100hz)

    if set(group_splits) - original_groups:
        raise ValueError("Manifest contains augmented recordings without original parents.")
    actual_paths = {path.relative_to(ROOT).as_posix() for path in csv_files}
    if actual_paths != set(manifest_entries):
        raise ValueError("CSV files and manifest entries do not match.")

    total_files = len(csv_files)
    print(f"Loading {total_files} recordings from {ROOT}...")

    skipped_files = 0
    padded_files = 0

    for index, file_path in enumerate(csv_files, start=1):
        relative_path = file_path.relative_to(ROOT).as_posix()
        source_group, source_split, source, manifest_label, assume_100hz = manifest_entries[relative_path]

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
        if source == "original" and assume_100hz:
            df = df.dropna(subset=FEATURE_COLUMNS + ["label"])
        else:
            df = df.dropna(subset=required_columns)

        if df.empty:
            print(f"\nSkipping empty recording: {relative_path}")
            skipped_files += 1
            continue

        # Get timestamps and sensor readings
        if source == "original" and assume_100hz:
            timestamps = np.arange(len(df), dtype=np.float64) / SAMPLING_RATE
        elif source == "original":
            timestamps = df["timestamp"].to_numpy(dtype=np.float64)
        else:
            timestamps = df["timestamp"].to_numpy(dtype=np.float32)
        sensor_data = df[FEATURE_COLUMNS].to_numpy(dtype=np.float32)

        # Get the label for this recording
        labels = df["label"].astype(str).str.strip().str.lower().unique()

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

        if label != manifest_label:
            raise ValueError(f"Label mismatch with manifest: {relative_path}")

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

        if len(timestamps) < WINDOW_SIZE:
            padding = WINDOW_SIZE - len(timestamps)
            left_padding = padding // 2
            right_padding = padding - left_padding
            sensor_data = np.pad(
                sensor_data,
                ((left_padding, right_padding), (0, 0)),
                mode="edge"
            )
            start_positions = [0]
            padded_files += 1
        else:
            # Generate window start positions
            start_positions = list(
                range(
                    0,
                    len(timestamps) - WINDOW_SIZE + 1,
                    WINDOW_STRIDE
                )
            )

            # Include the final possible window so the end of the
            # recording is not unnecessarily discarded.
            final_start = len(timestamps) - WINDOW_SIZE

            if start_positions[-1] != final_start:
                start_positions.append(final_start)

        class_index = CLASS_NAMES.index(label)

        # Use consecutive samples so each window represents the same
        # fixed-duration stream segment.
        for start in start_positions:
            end = start + WINDOW_SIZE
            X.append(sensor_data[start:end])
            y.append(class_index)

            source_files.append(relative_path)
            source_groups.append(source_group)
            source_splits.append(source_split)

    print()

    if not X:
        raise ValueError(
            "No windows were generated. Check your recording lengths "
            "and WINDOW_SIZE."
        )

    X = np.asarray(X, dtype=np.float32)
    y = np.asarray(y, dtype=np.int64)

    print("Dataset loaded!")
    print("X shape:", X.shape)
    print("y shape:", y.shape)
    print("Unique source recordings:", len(set(source_groups)))
    print("Total windows:", len(X))
    print("Skipped recordings:", skipped_files)
    print("Short recordings padded:", padded_files)

    for class_index, class_name in enumerate(CLASS_NAMES):
        count = np.sum(y == class_index)
        print(f"{class_name}: {count} windows")

    return X, y, source_files, source_groups, source_splits


def remove_window_mean(X):
    # Subtract each window's own per-channel mean on DETREND_CHANNELS.
    # Removes gravity / device-orientation offset from the accelerometer.
    if not DETREND_CHANNELS:
        return X
    X = X.copy()
    channels = list(DETREND_CHANNELS)
    X[:, :, channels] -= X[:, :, channels].mean(axis=1, keepdims=True)
    return X


def split_dataset(X, y, source_groups, source_splits, *, return_indices=False):

    groups = np.asarray(source_groups)
    splits = np.asarray(source_splits)

    train_indices = np.flatnonzero(splits == "train")
    val_indices = np.flatnonzero(splits == "validation")
    test_indices = np.flatnonzero(splits == "test")

    if len(train_indices) + len(val_indices) + len(test_indices) != len(y):
        raise ValueError("Some windows have invalid split assignments.")

    train_groups = set(groups[train_indices])
    val_groups = set(groups[val_indices])
    test_groups = set(groups[test_indices])
    if (train_groups & val_groups or train_groups & test_groups or val_groups & test_groups):
        raise ValueError("Source recording leakage between splits.")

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
                "Add more independent source recordings or change the split."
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

    result = (X_train, X_val, X_test, y_train, y_val, y_test)
    if return_indices:
        return (*result, train_indices, val_indices, test_indices)
    return result


def normalize_data(X_train, X_val, X_test):

    # Calculate mean and standard deviation from training data only
    mean = np.mean(X_train, axis=(0, 1))
    std = np.std(X_train, axis=(0, 1))

    # Avoid division by zero
    std = np.where(std == 0, 1.0, std)

    # Apply the same normalization to all datasets
    X_train = (X_train - mean) / std
    X_val = (X_val - mean) / std
    X_test = (X_test - mean) / std

    # Saved with SNN exports, not over the CNN's normalization.npz.
    return X_train, X_val, X_test, mean, std


# ============================================================
# SNN MODEL, TRAINING AND FPGA EXPORT
# ============================================================
class IMUSNNMLP(nn.Module):
    def __init__(self):
        super().__init__()

        self.fc1 = nn.Linear(N_FEATURES, HIDDEN1)
        self.fc2 = nn.Linear(HIDDEN1, HIDDEN2)
        self.fc3 = nn.Linear(HIDDEN2, NUM_CLASSES)

        # Dropout layers
        self.dropout1 = nn.Dropout(p=DROPOUT)
        self.dropout2 = nn.Dropout(p=DROPOUT)

        options = dict(
            beta=BETA,
            threshold=THRESHOLD,
            spike_grad=surrogate.fast_sigmoid(),
            reset_mechanism='subtract',
            reset_delay=True
        )

        self.lif1 = snn.Leaky(**options)
        self.lif2 = snn.Leaky(**options)
        self.lif3 = snn.Leaky(**options)

    def forward(self, x, return_spike_stats=False):
        # x: [batch, 384, 6]; one six-channel sample per SNN timestep.
        if x.ndim != 3 or x.shape[1:] != (SEQUENCE_LENGTH, N_FEATURES):
            raise ValueError(
            f'Expected [batch,{SEQUENCE_LENGTH},{N_FEATURES}], '
            f'got {tuple(x.shape)}'
        )

        # Temporal average pooling: 384 -> 96 timesteps
        x = x.reshape(
            x.size(0),
            T_STEPS,
            POOL_SIZE,
            N_FEATURES
        ).mean(dim=2)
        m1 = x.new_zeros((x.size(0), HIDDEN1))
        m2 = x.new_zeros((x.size(0), HIDDEN2))
        m3 = x.new_zeros((x.size(0), NUM_CLASSES))
        logits_sum = x.new_zeros((x.size(0), NUM_CLASSES))
        spikes = x.new_zeros((x.size(0), 3)) if return_spike_stats else None

        # Vectorize the independent first-layer projections across time.
        # LIF membrane updates remain sequential, as in the original network.
        cur1 = self.fc1(x)


        for t in range(T_STEPS):

            # Hidden layer 1
            s1, m1 = self.lif1(cur1[:, t, :], m1)
            s1_drop = self.dropout1(s1)

            # Hidden layer 2
            s2, m2 = self.lif2(self.fc2(s1_drop), m2)
            s2_drop = self.dropout2(s2)

            # Output layer
            s3, m3 = self.lif3(self.fc3(s2_drop), m3)

            logits_sum = logits_sum + m3

            if return_spike_stats:
                spikes = spikes + torch.stack(
                    (s1.sum(1), s2.sum(1), s3.sum(1)),
                    dim=1
            )

        logits = logits_sum / T_STEPS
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
        for name, value in dict(T_STEPS=T_STEPS, N_FEATURES=N_FEATURES,
                                INPUT_SIZE=T_STEPS*N_FEATURES, SAMPLE_RATE_HZ=SAMPLING_RATE,
                                WINDOW_STRIDE=WINDOW_STRIDE, NUM_CLASSES=NUM_CLASSES,
                                HIDDEN1=HIDDEN1, HIDDEN2=HIDDEN2, WEIGHT_SCALE=WEIGHT_SCALE).items():
            f.write(f'#define {name} {value}\n')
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
    parser.add_argument('--output', type=Path, default=OUT_DIR)
    args = parser.parse_args()
    if min(args.epochs, args.batch_size, args.patience) < 1 or args.lr <= 0:
        parser.error('epochs, batch-size, patience and lr must be positive')
    out = args.output
    out.mkdir(parents=True, exist_ok=True)
    torch.manual_seed(SEED)
    np.random.seed(SEED)
    device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
    print('Device:', device, '| dataset:', ROOT)
    print(f'Epochs: {args.epochs} | Batch size: {args.batch_size} | LR: {args.lr} | Patience: {args.patience}')
    print('Training-time augmentation: disabled')

    # Use the generator's fixed split assignments.
    X, y, files, groups, splits = load_dataset()
    X = remove_window_mean(X)
    (X_train, X_val, X_test, y_train, y_val, y_test,
     train_idx, val_idx, test_idx) = split_dataset(X, y, groups, splits, return_indices=True)
    X_train, X_val, X_test, mean, std = normalize_data(X_train, X_val, X_test)
    normalized = ((X - mean) / std).astype(np.float32)
    del X
    class_weights = compute_class_weight('balanced', classes=np.arange(NUM_CLASSES), y=y_train)
    # Use only the windows already present in the dataset.
    print('Class weights:', {name: round(float(w), 2) for name, w in zip(CLASS_NAMES, class_weights)})
    print('Train:', X_train.shape, 'Validation:', X_val.shape, 'Test:', X_test.shape)
    np.savez(out / 'split_indices.npz', train=train_idx, val=val_idx, test=test_idx)
    train_loader = make_loader(X_train, y_train, args.batch_size, True, device)
    val_loader = make_loader(X_val, y_val, args.batch_size, False, device)
    test_loader = make_loader(X_test, y_test, args.batch_size, False, device)
    del X_train, X_val, X_test

    model = IMUSNNMLP().to(device)
    optimizer = torch.optim.Adam(model.parameters(), lr=args.lr)
    # Keras class_weight uses per-sample weights and divides by batch size.
    criterion = nn.CrossEntropyLoss(reduction='none')
    class_weights = torch.tensor(class_weights, dtype=torch.float32, device=device)
    history = []
    best_loss, best_state, stale = float('inf'), None, 0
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
        val_loss, val_acc, _ = evaluate(model, val_loader, device)
        row = dict(epoch=epoch, train_ce=ce_sum/total, train_acc=correct/total,
                   val_loss=val_loss, val_acc=val_acc)
        history.append(row)
        print(f'Epoch {epoch}/{args.epochs}: {row}', flush=True)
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
    test_loss, test_acc, test_logits = evaluate(model, test_loader, device)
    predictions = test_logits.argmax(1)
    report = classification_report(y_test, predictions, labels=range(NUM_CLASSES), target_names=CLASS_NAMES, zero_division=0)
    cm = confusion_matrix(y_test, predictions, labels=range(NUM_CLASSES))
    print(f'Test loss: {test_loss:.4f}\nTest accuracy: {test_acc:.4f}\n{cm}\n{report}')
    metadata = dict(input_shape=[T_STEPS,N_FEATURES], class_names=CLASS_NAMES,
                    feature_columns=FEATURE_COLUMNS, sample_rate_hz=SAMPLING_RATE,
                    window_stride=WINDOW_STRIDE, detrend_channels=DETREND_CHANNELS,
                    normalization_mean=mean.tolist(), normalization_std=std.tolist(),
                    beta=BETA, threshold=THRESHOLD, reset_mechanism='subtract', reset_delay=True,
                    output_rule=f'mean output membrane potential over {T_STEPS} steps',
                    weight_order='out,in', weight_scale=WEIGHT_SCALE,
                    batch_size=args.batch_size, epochs=args.epochs, learning_rate=args.lr,
                    patience=args.patience, spike_penalty_weight=SPIKE_PENALTY_WEIGHT,
                    training_time_augmentation=False,
                    test_loss=test_loss, test_accuracy=test_acc, snntorch_version=snn.__version__)
    torch.save(model.state_dict(), out / 'snn_mlp_dict.pt')
    torch.save(dict(model_state_dict=model.state_dict(), **metadata), out / 'snn_mlp_checkpoint.pt')
    (out / 'run_info.json').write_text(json.dumps(metadata, indent=2), encoding='utf-8')
    (out / 'test_report.txt').write_text(f'Test loss: {test_loss:.6f}\nTest accuracy: {test_acc:.6f}\n{cm}\n{report}', encoding='utf-8')
    with (out / 'history.csv').open('w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=history[0].keys()); writer.writeheader(); writer.writerows(history)
    plt.plot([r['epoch'] for r in history], [r['train_acc'] for r in history], label='Train')
    plt.plot([r['epoch'] for r in history], [r['val_acc'] for r in history], label='Validation')
    plt.xlabel('Epoch'); plt.ylabel('Accuracy'); plt.legend(); plt.grid(); plt.tight_layout()
    plt.savefig(out / 'accuracy_vs_epoch.png', dpi=150); plt.close()
    export_fpga(model, out / 'weights_c_style', mean, std, normalized, y, files, test_idx, test_logits)


if __name__ == '__main__':
    main()
