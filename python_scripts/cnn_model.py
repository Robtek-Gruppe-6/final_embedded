import os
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
from sklearn.model_selection import train_test_split





#CONFIG
ROOT = Path(__file__).resolve().parent / "dataset" / "augmented_development_v3"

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
SEQUENCE_LENGTH = 128
NUM_CHANNELS = 6

# Dataset splitting
TRAIN_SPLIT = 0.70
VALIDATION_SPLIT = 0.30
TEST_SPLIT = 0.0

# Training
BATCH_SIZE = 32
EPOCHS = 20
LEARNING_RATE = 0.001

# CNN architecture
CONV1_FILTERS = 8
CONV1_KERNEL = 5

CONV2_FILTERS = 16
CONV2_KERNEL = 3

DROPOUT_RATE = 0.1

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

    csv_files = []
    for class_name in CLASS_NAMES:
        class_dir = ROOT / class_name
        class_files = list(class_dir.rglob("*.csv"))
        if not class_files:
            raise ValueError(
                f"No CSV recordings found for class '{class_name}' in {class_dir}"
            )
        csv_files.extend(class_files)

    if not csv_files:
        raise ValueError(f"No CSV files found in {ROOT}")

    total_files = len(csv_files)
    print(f"Loading {total_files} recordings from {ROOT}...")

    for index, file_path in enumerate(csv_files, start=1):
        relative_path = file_path.relative_to(ROOT)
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

        # Get sensor readings and timestamps
        timestamps = df["timestamp"].to_numpy(dtype=np.float32)
        sensor_data = df[FEATURE_COLUMNS].to_numpy(dtype=np.float32)

        # Get the label for this recording
        labels = df["label"].astype(str).str.strip().unique()

        if len(labels) != 1:
            raise ValueError(
                f"Expected one label per file, found {labels} in {file_path}"
            )

        label = labels[0]

        if label not in CLASS_NAMES:
            raise ValueError(f"Unknown label '{label}' in {file_path}")

        # Remove duplicate timestamps
        timestamps, unique_indices = np.unique(
            timestamps, return_index=True
        )
        sensor_data = sensor_data[unique_indices]

        if len(timestamps) < 2:
            raise ValueError(f"Not enough readings in {file_path}")

        # Resample the recording to SEQUENCE_LENGTH readings
        new_timestamps = np.linspace(
            timestamps[0],
            timestamps[-1],
            SEQUENCE_LENGTH
        )

        resampled_data = np.zeros(
            (SEQUENCE_LENGTH, NUM_CHANNELS),
            dtype=np.float32
        )

        for channel in range(NUM_CHANNELS):
            resampled_data[:, channel] = np.interp(
                new_timestamps,
                timestamps,
                sensor_data[:, channel]
            )

        # Convert class name to integer
        class_index = CLASS_NAMES.index(label)

        X.append(resampled_data)
        y.append(class_index)
        source_files.append(file_path.relative_to(ROOT).as_posix())

    print()
    X = np.array(X, dtype=np.float32)
    y = np.array(y, dtype=np.int64)

    print("Dataset loaded!")
    print("X shape:", X.shape)
    print("y shape:", y.shape)

    return X, y, source_files


def split_dataset(X, y):
    X_train, X_val, y_train, y_val = train_test_split(
        X,
        y,
        train_size=TRAIN_SPLIT,
        test_size=VALIDATION_SPLIT,
        random_state=42,
        stratify=y
    )

    return X_train, X_val, y_train, y_val


def normalize_data(X_train, X_val):

    # Calculate mean and standard deviation from training data only
    mean = np.mean(X_train, axis=(0, 1))
    std = np.std(X_train, axis=(0, 1))

    # Avoid division by zero
    std = np.where(std == 0, 1.0, std)

    # Apply the same normalization to all datasets
    X_train = (X_train - mean) / std
    X_val = (X_val - mean) / std

    # Save normalization parameters for later FPGA use
    np.savez(
        ROOT / "normalization.npz",
        mean=mean,
        std=std
    )

    return X_train, X_val, mean, std


def augment_training_data(X, y, copies=100, noise_std=0.05, scale_range=(0.6, 1.4)):
    rng = np.random.default_rng(42)
    augmented_X = [X]
    augmented_y = [y]

    for _ in range(copies):
        scale = rng.uniform(
            scale_range[0],
            scale_range[1],
            size=(X.shape[0], 1, 1)
        ).astype(np.float32)
        noise = rng.normal(0.0, noise_std, size=X.shape).astype(np.float32)
        augmented_X.append(X * scale + noise)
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
    plot_path = Path(__file__).resolve().parent / "training_accuracy.png"
    plt.savefig(plot_path, dpi=150)
    plt.close()
    print(f"Training accuracy plot saved to {plot_path}")
    os.startfile(str(plot_path))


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

    for layer_name in ("conv1", "conv2", "classifier"):
        weights, bias = model.get_layer(layer_name).get_weights()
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

def build():
    model =  Sequential([
			layers.Input(shape=(SEQUENCE_LENGTH, NUM_CHANNELS)),
   
			layers.Conv1D(filters = CONV1_FILTERS, kernel_size = CONV1_KERNEL, name="conv1"),
			layers.ReLU(),
			layers.Dropout(DROPOUT_RATE),
			
   
			layers.MaxPooling1D(pool_size = 2),
   
			layers.Conv1D(filters = CONV2_FILTERS, kernel_size = CONV2_KERNEL, name="conv2"),
			layers.ReLU(),
			layers.Dropout(DROPOUT_RATE),
   
			layers.GlobalAveragePooling1D(),
   			layers.Dense(NUM_CLASSES, activation="softmax", name="classifier")
	])
    return model









def main():
    # Load recordings
    X, y, dataset_files = load_dataset()

    # Split before augmentation so validation recordings remain unseen.
    X_train, X_val, y_train, y_val = split_dataset(X, y)

    # Normalize sensor data
    X_train, X_val, normalization_mean, normalization_std = normalize_data(
        X_train, X_val
    )
    normalized_dataset = (
        (X - normalization_mean) / normalization_std
    ).astype(np.float32)
    X_train, y_train = augment_training_data(X_train, y_train)

    print("Augmented training shape:", X_train.shape)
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
    	patience=5,
    	restore_best_weights=True
	)

    # Train
    history = model.fit(
        X_train,
        y_train,
        validation_data=(X_val, y_val),
        epochs=EPOCHS,
        batch_size=BATCH_SIZE,
        callbacks=[early_stopping]
    )

    plot_training_accuracy(history)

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

    # Save model
    #model.save("imu_cnn.keras")


if __name__ == "__main__":
    main()