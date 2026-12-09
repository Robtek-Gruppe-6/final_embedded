#!/usr/bin/env python3
"""Train a temporal spiking CNN on the same IMU windows as the CNN model."""
import argparse
import copy
import csv
import json
from pathlib import Path

import numpy as np
import torch
from torch import nn
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.utils.class_weight import compute_class_weight
import snntorch as snn
from snntorch import surrogate

import imu_snn_Erik_Magnus as data_pipeline


SCRIPT_DIR = Path(__file__).resolve().parent
OUT_DIR = SCRIPT_DIR / "snn_test_output"

NUM_CLASSES = data_pipeline.NUM_CLASSES
CLASS_NAMES = data_pipeline.CLASS_NAMES
SEQUENCE_LENGTH = data_pipeline.SEQUENCE_LENGTH
NUM_CHANNELS = data_pipeline.NUM_CHANNELS
BATCH_SIZE = data_pipeline.BATCH_SIZE
EPOCHS = data_pipeline.EPOCHS
LEARNING_RATE = data_pipeline.LEARNING_RATE
PATIENCE = data_pipeline.PATIENCE
DROPOUT_RATE = data_pipeline.DROPOUT_RATE
SEED = data_pipeline.SEED

CONV1_FILTERS, CONV2_FILTERS, CONV3_FILTERS = 8, 16, 16
KERNEL_SIZE = 7
POOL1_SIZE, POOL2_SIZE, POOL3_SIZE = 4, 4, 2
BETA = 0.9
THRESHOLD = 1.0


class SpikingCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.conv1 = nn.Conv1d(NUM_CHANNELS, CONV1_FILTERS, KERNEL_SIZE)
        self.bn1 = nn.BatchNorm1d(CONV1_FILTERS)
        self.conv2 = nn.Conv1d(CONV1_FILTERS, CONV2_FILTERS, KERNEL_SIZE)
        self.bn2 = nn.BatchNorm1d(CONV2_FILTERS)
        self.conv3 = nn.Conv1d(CONV2_FILTERS, CONV3_FILTERS, KERNEL_SIZE)
        self.bn3 = nn.BatchNorm1d(CONV3_FILTERS)

        self.pool1 = nn.MaxPool1d(POOL1_SIZE)
        self.pool2 = nn.MaxPool1d(POOL2_SIZE)
        self.pool3 = nn.MaxPool1d(POOL3_SIZE)
        self.dropout1 = nn.Dropout(DROPOUT_RATE)
        self.dropout2 = nn.Dropout(DROPOUT_RATE)
        self.dropout3 = nn.Dropout(DROPOUT_RATE)

        lif_options = dict(
            beta=BETA,
            threshold=THRESHOLD,
            spike_grad=surrogate.fast_sigmoid(),
            reset_mechanism="subtract",
            reset_delay=True,
        )
        self.lif1 = snn.Leaky(**lif_options)
        self.lif2 = snn.Leaky(**lif_options)
        self.lif3 = snn.Leaky(**lif_options)
        self.classifier = nn.Linear(CONV3_FILTERS, NUM_CLASSES)

    @staticmethod
    def _run_lif_over_time(current, neuron):
        membrane = current.new_zeros((current.size(0), current.size(1)))
        spike_sequence = []
        for timestep in range(current.size(2)):
            spikes, membrane = neuron(current[:, :, timestep], membrane)
            spike_sequence.append(spikes)
        return torch.stack(spike_sequence, dim=2)

    def forward(self, x, return_spike_rates=False):
        if x.ndim != 3 or x.shape[1:] != (SEQUENCE_LENGTH, NUM_CHANNELS):
            raise ValueError(
                f"Expected [batch,{SEQUENCE_LENGTH},{NUM_CHANNELS}], "
                f"got {tuple(x.shape)}"
            )

        x = x.transpose(1, 2).contiguous()

        spikes1 = self._run_lif_over_time(
            self.bn1(self.conv1(x)), self.lif1
        )
        rate1 = spikes1.mean(dim=(1, 2))
        spikes1 = self.pool1(self.dropout1(spikes1))

        spikes2 = self._run_lif_over_time(
            self.bn2(self.conv2(spikes1)), self.lif2
        )
        rate2 = spikes2.mean(dim=(1, 2))
        spikes2 = self.pool2(self.dropout2(spikes2))

        spikes3 = self._run_lif_over_time(
            self.bn3(self.conv3(spikes2)), self.lif3
        )
        rate3 = spikes3.mean(dim=(1, 2))
        spikes3 = self.pool3(self.dropout3(spikes3))

        spike_rates = spikes3.mean(dim=2)
        logits = self.classifier(spike_rates)
        if return_spike_rates:
            rates = torch.stack((rate1, rate2, rate3), dim=1)
            return logits, rates
        return logits


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--epochs", type=int, default=EPOCHS)
    parser.add_argument("--batch-size", type=int, default=BATCH_SIZE)
    parser.add_argument("--lr", type=float, default=LEARNING_RATE)
    parser.add_argument("--patience", type=int, default=PATIENCE)
    parser.add_argument("--output", type=Path, default=OUT_DIR)
    args = parser.parse_args()
    if min(args.epochs, args.batch_size, args.patience) < 1 or args.lr <= 0:
        parser.error("epochs, batch-size, patience and lr must be positive")

    torch.manual_seed(SEED)
    np.random.seed(SEED)
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    out = args.output
    out.mkdir(parents=True, exist_ok=True)

    print("Device:", device, "| dataset:", data_pipeline.ROOT)
    print(
        f"Spiking CNN: Conv1D {NUM_CHANNELS}->{CONV1_FILTERS}->"
        f"{CONV2_FILTERS}->{CONV3_FILTERS}, kernel={KERNEL_SIZE}, "
        f"pools={POOL1_SIZE}/{POOL2_SIZE}/{POOL3_SIZE}"
    )

    X, y, files, groups, source_splits = data_pipeline.load_dataset()
    X = data_pipeline.remove_window_mean(X)
    (
        X_train, X_val, X_test, y_train, y_val, y_test,
        train_idx, val_idx, test_idx,
    ) = data_pipeline.split_dataset(
        X,
        y,
        groups,
        source_splits,
        seed=SEED,
        return_indices=True,
    )
    X_train, X_val, X_test, mean, std = data_pipeline.normalize_data(
        X_train, X_val, X_test
    )
    del X

    class_weights = np.sqrt(
        compute_class_weight(
            "balanced", classes=np.arange(NUM_CLASSES), y=y_train
        )
    )
    print(
        "Train:", X_train.shape,
        "Validation:", X_val.shape,
        "Test:", X_test.shape,
    )
    print(
        "Class weights:",
        {name: round(float(weight), 2)
         for name, weight in zip(CLASS_NAMES, class_weights)},
    )

    np.savez(out / "split_indices.npz", train=train_idx, val=val_idx, test=test_idx)
    train_loader = data_pipeline.make_loader(
        X_train, y_train, args.batch_size, True, device
    )
    val_loader = data_pipeline.make_loader(
        X_val, y_val, args.batch_size, False, device
    )
    test_loader = data_pipeline.make_loader(
        X_test, y_test, args.batch_size, False, device
    )
    del X_train, X_val, X_test

    model = SpikingCNN().to(device)
    optimizer = torch.optim.Adam(model.parameters(), lr=args.lr)
    criterion = nn.CrossEntropyLoss(reduction="none")
    class_weights = torch.tensor(class_weights, dtype=torch.float32, device=device)

    history = []
    best_loss = float("inf")
    best_state = None
    stale_epochs = 0

    for epoch in range(1, args.epochs + 1):
        model.train()
        loss_sum = 0.0
        correct = 0
        total = 0
        rate_sum = torch.zeros(3, device=device)

        for x_batch, labels in train_loader:
            x_batch = x_batch.to(device)
            labels = labels.to(device)
            optimizer.zero_grad(set_to_none=True)

            logits, rates = model(x_batch, return_spike_rates=True)
            loss = (
                criterion(logits, labels) * class_weights[labels]
            ).mean()
            loss.backward()
            optimizer.step()

            batch_size = len(labels)
            loss_sum += loss.item() * batch_size
            correct += (logits.argmax(dim=1) == labels).sum().item()
            total += batch_size
            rate_sum += rates.detach().sum(dim=0)

        val_loss, val_acc, val_logits = data_pipeline.evaluate(
            model, val_loader, device
        )
        val_predictions = val_logits.argmax(axis=1)
        val_report = classification_report(
            y_val,
            val_predictions,
            labels=range(NUM_CLASSES),
            target_names=CLASS_NAMES,
            zero_division=0,
            output_dict=True,
        )
        group_labels, group_logits = data_pipeline.aggregate_group_logits(
            y_val, val_logits, np.asarray(groups)[val_idx]
        )
        group_report = classification_report(
            group_labels,
            group_logits.argmax(axis=1),
            labels=range(NUM_CLASSES),
            target_names=CLASS_NAMES,
            zero_division=0,
            output_dict=True,
        )

        row = {
            "epoch": epoch,
            "train_loss": loss_sum / total,
            "train_accuracy": correct / total,
            "val_loss": val_loss,
            "val_accuracy": val_acc,
            "val_macro_f1": val_report["macro avg"]["f1-score"],
            "val_group_accuracy": float(
                (group_logits.argmax(axis=1) == group_labels).mean()
            ),
            "val_group_macro_f1": group_report["macro avg"]["f1-score"],
            "layer1_spike_rate": (rate_sum[0] / total).item(),
            "layer2_spike_rate": (rate_sum[1] / total).item(),
            "layer3_spike_rate": (rate_sum[2] / total).item(),
        }
        history.append(row)
        print(
            f"Epoch {epoch}/{args.epochs}: "
            f"loss={val_loss:.4f} val_acc={val_acc:.4f} "
            f"val_macro_f1={row['val_macro_f1']:.4f} "
            f"group_macro_f1={row['val_group_macro_f1']:.4f} "
            f"spike_rates={row['layer1_spike_rate']:.3f}/"
            f"{row['layer2_spike_rate']:.3f}/"
            f"{row['layer3_spike_rate']:.3f}"
        )

        if np.isfinite(val_loss) and val_loss < best_loss:
            best_loss = val_loss
            best_state = copy.deepcopy(model.state_dict())
            stale_epochs = 0
        else:
            stale_epochs += 1
            if stale_epochs >= args.patience:
                print("Early stopping.")
                break

    if best_state is None:
        raise RuntimeError("No valid checkpoint; check for non-finite loss.")
    model.load_state_dict(best_state)

    test_loss, test_accuracy, test_logits = data_pipeline.evaluate(
        model, test_loader, device
    )
    test_predictions = test_logits.argmax(axis=1)
    test_report = classification_report(
        y_test,
        test_predictions,
        labels=range(NUM_CLASSES),
        target_names=CLASS_NAMES,
        zero_division=0,
    )
    test_cm = confusion_matrix(y_test, test_predictions, labels=range(NUM_CLASSES))
    print(
        f"Test loss: {test_loss:.4f}\n"
        f"Test accuracy: {test_accuracy:.4f}\n{test_cm}\n{test_report}"
    )

    metadata = {
        "architecture": "Conv1D-LIF spiking CNN",
        "input_shape": [SEQUENCE_LENGTH, NUM_CHANNELS],
        "class_names": CLASS_NAMES,
        "feature_columns": data_pipeline.FEATURE_COLUMNS,
        "sample_rate_hz": data_pipeline.SAMPLING_RATE,
        "window_length": data_pipeline.WINDOW_SIZE,
        "window_stride": data_pipeline.WINDOW_STRIDE,
        "detrend_channels": data_pipeline.DETREND_CHANNELS,
        "normalization_mean": mean.tolist(),
        "normalization_std": std.tolist(),
        "conv_filters": [
            CONV1_FILTERS, CONV2_FILTERS, CONV3_FILTERS
        ],
        "kernel_size": KERNEL_SIZE,
        "pool_sizes": [POOL1_SIZE, POOL2_SIZE, POOL3_SIZE],
        "lif_beta": BETA,
        "lif_threshold": THRESHOLD,
        "dropout_rate": DROPOUT_RATE,
        "batch_size": args.batch_size,
        "epochs_requested": args.epochs,
        "learning_rate": args.lr,
        "patience": args.patience,
        "test_loss": test_loss,
        "test_accuracy": test_accuracy,
    }
    torch.save(
        {"model_state_dict": model.state_dict(), **metadata},
        out / "spiking_cnn_checkpoint.pt",
    )
    (out / "run_info.json").write_text(
        json.dumps(metadata, indent=2), encoding="utf-8"
    )
    (out / "test_report.txt").write_text(
        f"Test loss: {test_loss:.6f}\n"
        f"Test accuracy: {test_accuracy:.6f}\n"
        f"{test_cm}\n{test_report}",
        encoding="utf-8",
    )
    np.save(out / "test_logits.npy", test_logits)
    np.save(out / "test_predictions.npy", test_predictions)
    with (out / "history.csv").open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=history[0].keys())
        writer.writeheader()
        writer.writerows(history)
    print("Training outputs saved to", out)


if __name__ == "__main__":
    main()
