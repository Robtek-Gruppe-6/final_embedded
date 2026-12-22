import datetime
import json

#import IPython
#import IPython.display
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from pathlib import Path
import tensorflow as tf
from tensorflow.keras import Sequential, layers
import pandas as pd
from sklearn.model_selection import GroupShuffleSplit
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.utils.class_weight import compute_class_weight  # CHANGED: new import

PYTHON_ROOT = Path(__file__).resolve().parent.parent

#CONFIG
ROOT = PYTHON_ROOT / "dataset" / "augmented_development_v4"

print(ROOT)

NUM_CLASSES = 5

CLASS_NAMES = [
    "circle",
    "idle",
    "square",
    "stroke",
    "triangle"
]

# IMU configuration
SAMPLING_RATE = 100
SEQUENCE_LENGTH = 384
NUM_CHANNELS = 6

# Dataset splitting
TRAIN_SPLIT = 0.60
VALIDATION_SPLIT = 0.20
TEST_SPLIT = 0.20

# Training
SEED = 1492745663  # Set to None to use a fresh random seed each run.
BATCH_SIZE = 32
EPOCHS = 60
LEARNING_RATE = 0.0005

# CNN architecture
CONV1_FILTERS = 8
CONV1_KERNEL = 7

CONV2_FILTERS = 16
CONV2_KERNEL = 7   

CONV3_FILTERS = 16 
CONV3_KERNEL = 7    

# CHANGED: pooling after each conv block (more time context before the classifier)
POOL1_SIZE = 4
POOL2_SIZE = 4
POOL3_SIZE = 2

DROPOUT_RATE = 0.3

WINDOW_SIZE = SEQUENCE_LENGTH
WINDOW_STRIDE = 25

# CHANGED: new settings
# Channels whose per-window mean is removed before normalization
# (0, 1, 2) = accelerometer only. Use () to disable.
# The FPGA must do the same: subtract the window's own mean on these channels,
# then apply the normalization mean/std.
DETREND_CHANNELS = (0, 1, 2)

# Training-set augmentation (time shift + time warp + per-channel gain + noise)
AUGMENT_COPIES = 0       # 0 disables
AUGMENT_MAX_SHIFT = 32       # samples, +/-
AUGMENT_WARP_RANGE = (0.8, 1.25)
AUGMENT_SCALE_RANGE = (0.8, 1.2)
AUGMENT_NOISE_STD = 0.03

#DATA
# The six sensor channels used as CNN input
FEATURE_COLUMNS = [
    "acc_x",
    "acc_y",
    "acc_z",
    "gyro_x",
    "gyro_y",
    "gyro_z"
]


def load_dataset():
    X = []
    y = []
    source_files = []
    source_groups = []
    source_splits = []

    csv_files = []
    for class_name in CLASS_NAMES:
        class_dir = ROOT / class_name
        class_files = list(class_dir.rglob("*.csv"))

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
    manifest_splits = {}
    explicit_split_manifest = False
    if manifest_path.is_file():
        manifest = pd.read_csv(manifest_path)
        required_manifest_columns = {"csv_path", "label", "parent_path"}
        if not required_manifest_columns.issubset(manifest.columns):
            raise ValueError(
                f"{manifest_path} must contain "
                f"{sorted(required_manifest_columns)}"
            )

        explicit_split_manifest = (
            "split" in manifest.columns
            and set(manifest["split"].dropna().astype(str).str.lower()).issubset(
                {"train", "validation", "test"}
            )
            and set(manifest["split"].dropna().astype(str).str.lower())
            == {"train", "validation", "test"}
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
            if explicit_split_manifest:
                manifest_splits[csv_path] = str(row.split).strip().lower()

        if explicit_split_manifest:
            discovered_paths = {path.relative_to(ROOT).as_posix() for path in csv_files}
            if discovered_paths != set(manifest_splits):
                missing = sorted(discovered_paths - set(manifest_splits))
                stale = sorted(set(manifest_splits) - discovered_paths)
                raise ValueError(
                    "Manifest split assignments must cover exactly the CSVs "
                    f"under {ROOT}. Missing={missing[:5]}, stale={stale[:5]}"
                )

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
    padded_files = 0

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
        timestamps = df["timestamp"].to_numpy(dtype=np.float32)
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
            source_splits.append(
                manifest_splits.get(relative_path, "")
                if explicit_split_manifest else ""
            )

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


# CHANGED: new function
def remove_window_mean(X):
    # Subtract each window's own per-channel mean on DETREND_CHANNELS.
    # Removes gravity / device-orientation offset from the accelerometer.
    if not DETREND_CHANNELS:
        return X
    X = X.copy()
    channels = list(DETREND_CHANNELS)
    X[:, :, channels] -= X[:, :, channels].mean(axis=1, keepdims=True)
    return X


def split_dataset(X, y, source_groups, source_splits=None, seed=42):

    if not np.isclose(
        TRAIN_SPLIT + VALIDATION_SPLIT + TEST_SPLIT,
        1.0
    ):
        raise ValueError("Train, validation, and test splits must sum to 1.")

    groups = np.asarray(source_groups)
    has_explicit_splits = (
        source_splits is not None
        and set(source_splits) == {"train", "validation", "test"}
    )
    if has_explicit_splits:
        splits = np.asarray(source_splits)
        group_splits = {}
        for group, split in zip(groups, splits):
            previous = group_splits.setdefault(group, split)
            if previous != split:
                raise ValueError(
                    f"Source group {group} appears in multiple manifest splits."
                )
        train_indices = np.flatnonzero(splits == "train")
        val_indices = np.flatnonzero(splits == "validation")
        test_indices = np.flatnonzero(splits == "test")
        print("Using train/validation/test assignments from manifest.")
    else:
        test_splitter = GroupShuffleSplit(
            n_splits=1,
            test_size=TEST_SPLIT,
            random_state=seed
        )
        train_val_indices, test_indices = next(
            test_splitter.split(X, y, groups=groups)
        )

        train_fraction = TRAIN_SPLIT / (TRAIN_SPLIT + VALIDATION_SPLIT)
        train_val_splitter = GroupShuffleSplit(
            n_splits=1,
            train_size=train_fraction,
            random_state=seed + 1
        )
        train_local_indices, val_local_indices = next(
            train_val_splitter.split(
                X[train_val_indices],
                y[train_val_indices],
                groups=groups[train_val_indices]
            )
        )

        train_indices = train_val_indices[train_local_indices]
        val_indices = train_val_indices[val_local_indices]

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

    return X_train, X_val, X_test, y_train, y_val, y_test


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

    # Save normalization parameters for later FPGA use
    np.savez(
        ROOT / "normalization.npz",
        mean=mean,
        std=std
    )

    return X_train, X_val, X_test, mean, std


# CHANGED: body replaced (time shift + time warp + per-channel gain + noise);
# it is now actually called from main(), on the normalized training set only.
def augment_training_data(X, y, seed=42):
    if AUGMENT_COPIES <= 0:
        return X, y

    rng = np.random.default_rng(seed)
    n, length, channels = X.shape
    base = np.arange(length, dtype=np.float32)[None, :]
    rows = np.arange(n)[:, None]

    augmented_X = [X]
    augmented_y = [y]

    for _ in range(AUGMENT_COPIES):
        speed = rng.uniform(*AUGMENT_WARP_RANGE, size=(n, 1)).astype(np.float32)
        shift = rng.uniform(
            -AUGMENT_MAX_SHIFT, AUGMENT_MAX_SHIFT, size=(n, 1)
        ).astype(np.float32)

        pos = (base - length / 2) * speed + length / 2 + shift
        pos = np.clip(pos, 0, length - 1)
        lo = np.floor(pos).astype(np.int64)
        hi = np.minimum(lo + 1, length - 1)
        frac = (pos - lo).astype(np.float32)[:, :, None]

        warped = X[rows, lo] * (1.0 - frac) + X[rows, hi] * frac

        gain = rng.uniform(
            AUGMENT_SCALE_RANGE[0],
            AUGMENT_SCALE_RANGE[1],
            size=(n, 1, channels)
        ).astype(np.float32)
        noise = rng.normal(0.0, AUGMENT_NOISE_STD, size=X.shape).astype(np.float32)

        augmented_X.append((warped * gain + noise).astype(np.float32))
        augmented_y.append(y)

    return np.concatenate(augmented_X, axis=0), np.concatenate(augmented_y, axis=0)


def plot_training_accuracy(history):
    epochs = range(1, len(history.history["accuracy"]) + 1)

    plt.figure()
    plt.plot(epochs, history.history["accuracy"], label="Training accuracy")
    plt.plot(epochs, history.history["val_accuracy"], label="Validation accuracy")
    plt.xlabel("Epoch")
    plt.ylabel("Accuracy")
    plt.title("Training and validation accuracy")
    plt.legend()
    plt.grid(True)
    plt.tight_layout()
    run_stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    plot_path = (
        PYTHON_ROOT
        / "artifacts"
        / "cnn"
        / "training_accuracy"
        / f"training_accuracy_{run_stamp}.png"
    )
    try:
        plt.savefig(plot_path, dpi=150)
    finally:
        plt.close()
    print(f"Training accuracy plot saved to {plot_path}")


# CHANGED: new function. Folds each BatchNorm into the conv before it, so the
# FPGA only needs conv + bias + ReLU.
def folded_conv_params(model, conv_name):
    weights, bias = model.get_layer(conv_name).get_weights()
    bn = model.get_layer(conv_name.replace("conv", "bn"))
    gamma, beta, moving_mean, moving_var = bn.get_weights()
    scale = gamma / np.sqrt(moving_var + bn.epsilon)
    return weights * scale, (bias - moving_mean) * scale + beta


def save_weights_c_style(
    model,
    out_dir: Path,
    normalization_mean,
    normalization_std,
    dataset_inputs,
    dataset_labels,
    dataset_files
):
    out_dir.mkdir(parents=True, exist_ok=True)

    def write_c_array(path: Path, values):
        array = np.asarray(values, dtype=np.float32)

        def format_array(current):
            if current.ndim == 1:
                return "{" + ", ".join(f"{float(value):.9g}" for value in current) + "}"
            return "{\n" + ",\n".join(
                "    " + format_array(row) for row in current
            ) + "\n}"

        path.write_text(format_array(array), encoding="utf-8")

    # CHANGED: conv3 is now exported, and BatchNorm is folded into the convs
    for layer_name in ("conv1", "conv2", "conv3", "classifier"):
        if layer_name == "classifier":
            weights, bias = model.get_layer(layer_name).get_weights()
        else:
            weights, bias = folded_conv_params(model, layer_name)
        write_c_array(out_dir / f"{layer_name}_weights.txt", weights)
        write_c_array(out_dir / f"{layer_name}_bias.txt", bias)
        print(f"{layer_name}: weights {weights.shape}, bias {bias.shape}")

    write_c_array(out_dir / "normalization_mean.txt", normalization_mean)
    write_c_array(out_dir / "normalization_std.txt", normalization_std)
    (out_dir / "class_names.txt").write_text(
        "\n".join(CLASS_NAMES) + "\n",
        encoding="utf-8"
    )
    write_c_array(
        out_dir / "dataset_inputs.txt",
        dataset_inputs.reshape(len(dataset_inputs), SEQUENCE_LENGTH * NUM_CHANNELS)
    )
    (out_dir / "dataset_labels.txt").write_text(
        "{" + ", ".join(str(int(label)) for label in dataset_labels) + "}",
        encoding="utf-8"
    )
    (out_dir / "dataset_files.txt").write_text(
        "{\n" + ",\n".join(
            "    " + json.dumps(file_path) for file_path in dataset_files
        ) + "\n}",
        encoding="utf-8"
    )
    (out_dir / "dataset_size.txt").write_text(
        str(len(dataset_labels)),
        encoding="utf-8"
    )
    print(
        f"C-style weights and {len(dataset_labels)} normalized dataset "
        f"samples saved to: {out_dir}"
    )




#MODEL

# CHANGED: named conv3, BatchNorm after each conv, and a pooling stage after
# every conv block, then Flatten. Shapes (valid padding, pooling floors):
#   input 256x6 -> conv1 252x8 -> pool4 63x8 -> conv2 59x16 -> pool4 14x16
#   -> conv3 10x16 -> pool2 5x16 -> flatten 80 -> dense 5
def build():
    model = Sequential([
        layers.Input(shape=(SEQUENCE_LENGTH, NUM_CHANNELS)),

        layers.Conv1D(filters=CONV1_FILTERS, kernel_size=CONV1_KERNEL, kernel_regularizer=tf.keras.regularizers.l2(1e-4), name="conv1"),
        layers.BatchNormalization(name="bn1"),
        layers.ReLU(),
        layers.Dropout(DROPOUT_RATE),
        layers.MaxPooling1D(pool_size=POOL1_SIZE),

        layers.Conv1D(filters=CONV2_FILTERS, kernel_size=CONV2_KERNEL, kernel_regularizer=tf.keras.regularizers.l2(1e-4), name="conv2"),
        layers.BatchNormalization(name="bn2"),
        layers.ReLU(),
        layers.Dropout(DROPOUT_RATE),
        layers.MaxPooling1D(pool_size=POOL2_SIZE),

        layers.Conv1D(filters=CONV3_FILTERS, kernel_size=CONV3_KERNEL, kernel_regularizer=tf.keras.regularizers.l2(1e-4), name="conv3"),
        layers.BatchNormalization(name="bn3"),
        layers.ReLU(),
        layers.Dropout(DROPOUT_RATE),
        layers.MaxPooling1D(pool_size=POOL3_SIZE),

        layers.GlobalAveragePooling1D(),
        layers.Dense(NUM_CLASSES, activation="softmax", kernel_regularizer=tf.keras.regularizers.l2(1e-4), name="classifier")
    ])
    return model









def main():
    # Resolve None once so every random operation in this run shares one seed.
    run_seed = SEED
    if run_seed is None:
        run_seed = int(
            np.random.SeedSequence().generate_state(1, dtype=np.uint32)[0]
            % (2**32 - 2)
        )
    tf.keras.utils.set_random_seed(run_seed)
    print(f"Training seed: {run_seed}")

    # Load recordings
    X, y, dataset_files, source_groups, source_splits = load_dataset()

    # CHANGED: remove each window's own mean on the accelerometer channels
    X = remove_window_mean(X)

    # Keep augmented siblings from the same original in one split.
    X_train, X_val, X_test, y_train, y_val, y_test = split_dataset(
        X,
        y,
        source_groups,
        source_splits,
        seed=run_seed
    )

    # Normalize sensor data
    X_train, X_val, X_test, normalization_mean, normalization_std = normalize_data(
        X_train,
        X_val,
        X_test
    )
    normalized_dataset = (
        (X - normalization_mean) / normalization_std
    ).astype(np.float32)

    # CHANGED: class weights (computed before augmentation) and augmentation
    # of the training set only
    class_weights = compute_class_weight(
        "balanced",
        classes=np.arange(NUM_CLASSES),
        y=y_train
    )
    class_weight = {i: float(w ** 0.5   ) for i, w in enumerate(class_weights)}
    print("Class weights:", {CLASS_NAMES[i]: round(w, 2) for i, w in class_weight.items()})

    X_train, y_train = augment_training_data(X_train, y_train, seed=run_seed)

    print("Training shape:", X_train.shape)
    print("Validation shape:", X_val.shape)

    # Build CNN
    model = build()

    # Configure training
    model.compile(
        optimizer=tf.keras.optimizers.Adam(
            learning_rate=LEARNING_RATE
        ),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"]
    )

    early_stopping = tf.keras.callbacks.EarlyStopping(
        monitor="val_loss",
        patience=15,
        restore_best_weights=True
    )

    # Train
    # CHANGED: class_weight added, early stopping enabled
    history = model.fit(
        X_train,
        y_train,
        validation_data=(X_val, y_val),
        epochs=EPOCHS,
        batch_size=BATCH_SIZE,
        class_weight=class_weight,
        callbacks=[early_stopping]
    )

    test_loss, test_accuracy = model.evaluate(
        X_test,
        y_test,
        batch_size=BATCH_SIZE,
        verbose=0
    )
    test_predictions = np.argmax(
        model.predict(X_test, batch_size=BATCH_SIZE, verbose=0),
        axis=1
    )
    print(f"Test loss: {test_loss:.4f}")
    print(f"Test accuracy: {test_accuracy:.4f}")
    print("Test confusion matrix (rows=true, columns=predicted):")
    print(confusion_matrix(y_test, test_predictions, labels=range(NUM_CLASSES)))
    normalized_confusion = confusion_matrix(
        y_test,
        test_predictions,
        labels=range(NUM_CLASSES),
        normalize="true"
    )
    print("Test normalized confusion matrix (rows=true class proportions):")
    print(np.array2string(normalized_confusion, precision=3, suppress_small=True))
    print(
        classification_report(
            y_test,
            test_predictions,
            labels=range(NUM_CLASSES),
            target_names=CLASS_NAMES,
            zero_division=0
        )
    )

    export_dir = Path(__file__).resolve().parent / "weights_c_style"
    save_weights_c_style(
        model,
        export_dir,
        normalization_mean,
        normalization_std,
        normalized_dataset,
        y,
        dataset_files
    )

    plot_training_accuracy(history)

    # Save model
    #model.save("imu_cnn.keras")


if __name__ == "__main__":
    main()
