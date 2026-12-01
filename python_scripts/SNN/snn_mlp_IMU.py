#!/usr/bin/env python3

from pathlib import Path
from functools import partial
import numpy as np
import matplotlib.pyplot as plt
import json
import csv

import torch
import torch.nn as nn
from torch.utils.data import Dataset, DataLoader, Subset
from sklearn.model_selection import train_test_split

import snntorch as snn
from snntorch import surrogate

# Use acceleration data, not position data, for training and evaluation
ROOT = Path("/home/zenith/Documents/University/7.Semester/EMS/Exercises/Final/dataset/synthetic_txt")

CLASS_FOLDERS = [
    "square",
    "circle",
    "stroke",
    "triangle",
    "idle",
]

SAMPLE_RATE_HZ = 100
T = 1
IMU_FIELDS = ("AX", "AY", "AZ", "GX", "GY", "GZ")
N_FEATURES = len(IMU_FIELDS)
GRAVITY_M_S2 = 9.81
GYRO_SCALE_DEG_S = 180.0

MODEL_TYPE = "snn"

SUBSET_SIZE = 1000000000
BATCH_SIZE = 256
EPOCHS = 100
LR = 1e-3
SEED = 42

SPIKE_PENALTY_WEIGHT = 1e-5
EARLY_EXIT_CONFIDENCE = 0.70

DEVICE = "cuda" if torch.cuda.is_available() else "cpu"

OUT_DIR = Path("/home/zenith/Documents/University/7.Semester/EMS/Exercises/Final/Output")

MODELS_DIR = OUT_DIR / "models"
PLOTS_DIR = OUT_DIR / "plots"
REPORTS_DIR = OUT_DIR / "reports"

for d in [MODELS_DIR, PLOTS_DIR, REPORTS_DIR]:
    d.mkdir(parents=True, exist_ok=True)


FEATURE_TYPE_NAME = "imu_ax_ay_az_gx_gy_gz"
ARCHITECTURE_NAME = (
    f"{MODEL_TYPE.upper()} IMU MLP [variable T, {N_FEATURES}] -> 64 -> 32 -> "
    f"{len(CLASS_FOLDERS)} with LIF3"
)


def read_imu_sequence(path):
    rows = []

    with path.open(encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue

            fields = line.split()
            if len(fields) != len(IMU_FIELDS):
                raise ValueError(
                    f"{path}:{line_number}: expected {len(IMU_FIELDS)} IMU fields"
                )

            try:
                if any("=" in field for field in fields):
                    labeled_values = {}
                    for field in fields:
                        name, separator, value = field.partition("=")
                        if (
                            not separator
                            or name not in IMU_FIELDS
                            or name in labeled_values
                        ):
                            raise ValueError("invalid or duplicate IMU field")
                        labeled_values[name] = value

                    if set(labeled_values) != set(IMU_FIELDS):
                        raise ValueError("missing IMU field")
                    values = [float(labeled_values[name]) for name in IMU_FIELDS]
                else:
                    values = list(map(float, fields))
            except ValueError as exc:
                raise ValueError(
                    f"{path}:{line_number}: invalid IMU row: {exc}"
                ) from exc

            rows.append(values)

    if len(rows) < 3:
        raise ValueError(f"{path}: expected at least 3 samples, found {len(rows)}")

    sequence = np.asarray(rows, dtype=np.float32)
    sequence[:, :3] /= GRAVITY_M_S2
    sequence[:, 3:] /= GYRO_SCALE_DEG_S
    return sequence


class IMUDataset(Dataset):
    def __init__(self, root, class_folders):
        self.samples = []
        sequences = []
        labels = []

        for label, class_name in enumerate(class_folders):
            folder = root / class_name
            if not folder.is_dir():
                raise FileNotFoundError(f"Missing class folder: {folder}")

            files = sorted(folder.rglob(f"{class_name}_*.txt"))
            if not files:
                raise FileNotFoundError(f"No IMU sample files found in {folder}")

            loaded_count = 0
            for path in files:
                try:
                    sequence = read_imu_sequence(path)
                except ValueError as exc:
                    print(f"Skipping invalid sample: {exc}")
                    continue

                sequences.append(sequence)
                labels.append(label)
                self.samples.append((path, label))
                loaded_count += 1

            if loaded_count == 0:
                raise ValueError(f"No valid IMU sequences found in {folder}")

            print(
                f"{class_name}: label {label}, "
                f"valid IMU samples={loaded_count}/{len(files)}"
            )

        self.X = sequences
        self.Y = np.asarray(labels, dtype=np.int64)
        self.max_length = max(len(sequence) for sequence in self.X)
        print(
            "Total samples:",
            len(self.samples),
            "| features per timestep:",
            N_FEATURES,
            "| sequence length:",
            f"{min(map(len, self.X))}-{self.max_length}",
        )

    def __len__(self):
        return len(self.Y)

    def __getitem__(self, idx):
        x = torch.from_numpy(self.X[idx])
        y = torch.tensor(self.Y[idx], dtype=torch.long)
        return x, y, len(x)


def collate_imu_batch(batch, max_length):
    sequences, labels, lengths = zip(*batch)
    padded = torch.zeros(
        (len(batch), max_length, N_FEATURES),
        dtype=sequences[0].dtype,
    )
    for index, sequence in enumerate(sequences):
        padded[index, :len(sequence)] = sequence

    return (
        padded,
        torch.stack(labels),
        torch.tensor(lengths, dtype=torch.long),
    )


class IMUMLP(nn.Module):
    def __init__(self, input_size, num_classes=4):
        super().__init__()

        self.net = nn.Sequential(
            nn.Linear(input_size, 64),
            nn.ReLU(),
            nn.Linear(64, 32),
            nn.ReLU(),
            nn.Linear(32, num_classes),
        )

    def forward(
        self,
        x,
        lengths=None,
        return_spike_stats=False,
        early_exit=False,
        confidence_threshold=0.90,
    ):
        x = x.reshape(x.size(0), -1)
        logits = self.net(x)

        if return_spike_stats:
            dummy_spikes = {
                "layer1": torch.zeros(x.size(0), device=x.device),
                "layer2": torch.zeros(x.size(0), device=x.device),
                "layer3": torch.zeros(x.size(0), device=x.device),
            }
            return logits, dummy_spikes, 1

        return logits


class IMUSNNMLP(nn.Module):
    def __init__(
        self,
        input_size=N_FEATURES,
        hidden1=64,
        hidden2=32,
        num_classes=4,
        beta=0.9,
    ):
        super().__init__()

        spike_grad = surrogate.fast_sigmoid()

        self.fc1 = nn.Linear(input_size, hidden1)
        self.lif1 = snn.Leaky(beta=beta, spike_grad=spike_grad)

        self.fc2 = nn.Linear(hidden1, hidden2)
        self.lif2 = snn.Leaky(beta=beta, spike_grad=spike_grad)

        self.fc3 = nn.Linear(hidden2, num_classes)
        self.lif3 = snn.Leaky(beta=beta, spike_grad=spike_grad)

    def forward(
        self,
        x,
        lengths=None,
        return_spike_stats=False,
        early_exit=False,
        confidence_threshold=0.90,
    ):
        mem1 = x.new_zeros((x.size(0), self.fc1.out_features))
        mem2 = x.new_zeros((x.size(0), self.fc2.out_features))
        mem3 = x.new_zeros((x.size(0), self.fc3.out_features))

        if lengths is None:
            lengths = torch.full(
                (x.size(0),),
                x.size(1),
                dtype=torch.long,
                device=x.device,
            )
        else:
            lengths = lengths.to(x.device)

        logits_sum = torch.zeros(
            (x.size(0), self.fc3.out_features),
            device=x.device,
            dtype=x.dtype,
        )
        steps_used = torch.zeros(x.size(0), device=x.device, dtype=x.dtype)
        finished = torch.zeros(x.size(0), device=x.device, dtype=torch.bool)

        layer_spikes = {
            "layer1": torch.zeros(x.size(0), device=x.device),
            "layer2": torch.zeros(x.size(0), device=x.device),
            "layer3": torch.zeros(x.size(0), device=x.device),
        }

        T_steps = x.size(1)

        for t in range(T_steps):
            active = lengths > t
            if early_exit:
                active = active & ~finished

            active_mask = active.unsqueeze(1)

            cur1 = self.fc1(x[:, t, :])
            spk1, next_mem1 = self.lif1(cur1, mem1)
            mem1 = torch.where(active_mask, next_mem1, mem1)
            spk1 = spk1 * active_mask

            cur2 = self.fc2(spk1)
            spk2, next_mem2 = self.lif2(cur2, mem2)
            mem2 = torch.where(active_mask, next_mem2, mem2)
            spk2 = spk2 * active_mask

            cur3 = self.fc3(spk2)
            spk3, next_mem3 = self.lif3(cur3, mem3)
            mem3 = torch.where(active_mask, next_mem3, mem3)
            spk3 = spk3 * active_mask

            logits_sum += mem3 * active_mask
            steps_used += active.to(x.dtype)

            layer_spikes["layer1"] += spk1.sum(dim=1)
            layer_spikes["layer2"] += spk2.sum(dim=1)
            layer_spikes["layer3"] += spk3.sum(dim=1)

            if early_exit:
                logits_avg_now = logits_sum / steps_used.clamp_min(1).unsqueeze(1)
                probs = torch.softmax(logits_avg_now, dim=1)
                max_conf = probs.max(dim=1).values
                finished = finished | (active & (max_conf >= confidence_threshold))
                if torch.all(finished | (lengths <= t + 1)):
                    break

        logits_avg = logits_sum / steps_used.clamp_min(1).unsqueeze(1)
        mean_steps_used = float(steps_used.mean().item())

        if return_spike_stats:
            return logits_avg, layer_spikes, mean_steps_used

        return logits_avg


def plot_accuracy(train_accs, val_accs, save_path=None):
    epochs = np.arange(1, len(train_accs) + 1)

    plt.figure(figsize=(8, 5))

    plt.plot(
        epochs,
        train_accs,
        marker="o",
        linewidth=2,
        label="Train Accuracy",
    )

    plt.plot(
        epochs,
        val_accs,
        marker="o",
        linewidth=2,
        label="Validation Accuracy",
    )

    plt.xlabel("Epoch")
    plt.ylabel("Accuracy")
    plt.xticks(epochs)

    plt.title(
        f"{MODEL_TYPE.upper()} snn_mlp Accuracy\n"
        f"padded T={T}, IMU features={N_FEATURES}"
    )

    plt.grid(True)
    plt.legend()
    plt.tight_layout()

    if save_path is not None:
        plt.savefig(save_path, dpi=200)

    plt.show()
    plt.close()


def export_fpga_weights(model, save_dir, scale=128):
    save_dir.mkdir(parents=True, exist_ok=True)

    def q_int16(arr):
        return np.round(arr * scale).astype(np.int16)

    if MODEL_TYPE == "snn":
        layers = {
            "fc1_w": model.fc1.weight.detach().cpu().numpy(),
            "fc1_b": model.fc1.bias.detach().cpu().numpy(),
            "fc2_w": model.fc2.weight.detach().cpu().numpy(),
            "fc2_b": model.fc2.bias.detach().cpu().numpy(),
            "fc3_w": model.fc3.weight.detach().cpu().numpy(),
            "fc3_b": model.fc3.bias.detach().cpu().numpy(),
        }
    else:
        layers = {
            "mlp_fc1_w": model.net[0].weight.detach().cpu().numpy(),
            "mlp_fc1_b": model.net[0].bias.detach().cpu().numpy(),
            "mlp_fc2_w": model.net[2].weight.detach().cpu().numpy(),
            "mlp_fc2_b": model.net[2].bias.detach().cpu().numpy(),
            "mlp_fc3_w": model.net[4].weight.detach().cpu().numpy(),
            "mlp_fc3_b": model.net[4].bias.detach().cpu().numpy(),
        }

    for name, arr in layers.items():
        np.save(save_dir / f"{name}_float.npy", arr)
        np.save(save_dir / f"{name}_int16.npy", q_int16(arr))

    header_path = save_dir / "fpga_weights.h"

    with open(header_path, "w") as f:
        f.write("#ifndef FPGA_WEIGHTS_H\n")
        f.write("#define FPGA_WEIGHTS_H\n\n")
        f.write("#include <stdint.h>\n\n")
        f.write(f"// Input feature order: {', '.join(IMU_FIELDS)}\n")
        f.write(f"#define WEIGHT_SCALE {scale}\n")
        f.write(f"#define T_STEPS {T}\n")
        f.write(f"#define SAMPLE_RATE_HZ {SAMPLE_RATE_HZ}\n")
        f.write(f"#define N_FEATURES {N_FEATURES}\n")
        f.write(f"#define ACCELERATION_SCALE_M_S2 {GRAVITY_M_S2}f\n")
        f.write(f"#define GYRO_SCALE_DEG_S {GYRO_SCALE_DEG_S:.1f}f\n")
        f.write("#define HIDDEN1 64\n")
        f.write("#define HIDDEN2 32\n")
        f.write(f"#define NUM_CLASSES {len(CLASS_FOLDERS)}\n\n")

        for name, arr in layers.items():
            q = q_int16(arr)

            if q.ndim == 2:
                rows, cols = q.shape
                f.write(f"static const int16_t {name}[{rows}][{cols}] = {{\n")
                for r in range(rows):
                    row = ", ".join(str(int(v)) for v in q[r])
                    f.write(f"    {{{row}}},\n")
                f.write("};\n\n")

            elif q.ndim == 1:
                size = q.shape[0]
                values = ", ".join(str(int(v)) for v in q)
                f.write(f"static const int16_t {name}[{size}] = {{{values}}};\n\n")

        f.write("#endif\n")

    print("Saved FPGA weights to:", save_dir)
    print("Saved FPGA C header:", header_path)


def save_outputs(
    model,
    optimizer,
    train_accs,
    val_accs,
    train_losses,
    avg_val_steps_list,
):
    history = {
        "model_type": MODEL_TYPE,
        "feature_type": FEATURE_TYPE_NAME,
        "sample_rate_hz": SAMPLE_RATE_HZ,
        "feature_names": IMU_FIELDS,
        "normalization": {
            "acceleration_divisor_m_s2": GRAVITY_M_S2,
            "gyro_divisor_deg_s": GYRO_SCALE_DEG_S,
        },
        "n_features_per_timestep": N_FEATURES,
        "input_shape": [T, N_FEATURES],
        "sequence_length_mode": (
            "variable; zero-padded to the longest sample and masked by true length"
        ),
        "train_acc": train_accs,
        "val_acc": val_accs,
        "train_ce_loss": train_losses,
        "avg_val_steps": avg_val_steps_list,
        "T": T,
        "architecture": ARCHITECTURE_NAME,
        "spike_penalty_weight": SPIKE_PENALTY_WEIGHT,
        "early_exit_confidence": EARLY_EXIT_CONFIDENCE,
        "output_lif_layer": True,
        "loss_output":         "final_lif3_membrane_potential",
        "spike_penalty_layers": ["lif1", "lif2", "lif3"],
    }

    with open(REPORTS_DIR / "history.json", "w") as f:
        json.dump(history, f, indent=2)

    with open(REPORTS_DIR / "history.csv", "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(
            [
                "epoch",
                "train_ce_loss",
                "train_acc",
                "val_acc",
                "avg_val_steps",
            ]
        )

        for i, (loss, ta, va, steps) in enumerate(
            zip(train_losses, train_accs, val_accs, avg_val_steps_list),
            start=1,
        ):
            writer.writerow([i, loss, ta, va, steps])

    with open(OUT_DIR / "run_info.txt", "w") as f:
        f.write(f"root={ROOT}\n")
        f.write(f"classes={CLASS_FOLDERS}\n")
        f.write(f"T={T}\n")
        f.write(f"sample_rate_hz={SAMPLE_RATE_HZ}\n")
        f.write(f"feature_names={IMU_FIELDS}\n")
        f.write(f"n_features_per_timestep={N_FEATURES}\n")
        f.write(f"input_shape=[{T}, {N_FEATURES}]\n")
        f.write(f"model_type={MODEL_TYPE}\n")
        f.write(f"feature_type={FEATURE_TYPE_NAME}\n")
        f.write(f"subset_size={SUBSET_SIZE}\n")
        f.write(f"batch_size={BATCH_SIZE}\n")
        f.write(f"epochs={EPOCHS}\n")
        f.write(f"lr={LR}\n")
        f.write(f"seed={SEED}\n")
        f.write(f"acceleration_scale={GRAVITY_M_S2}_m_s2\n")
        f.write("sequence_length_mode=variable_with_zero_padding_and_true_length_mask\n")
        f.write(f"gyro_scale={GYRO_SCALE_DEG_S}_deg_s\n")
        f.write(f"architecture={ARCHITECTURE_NAME}\n")
        f.write(f"spike_penalty_weight={SPIKE_PENALTY_WEIGHT}\n")
        f.write(f"early_exit_confidence={EARLY_EXIT_CONFIDENCE}\n")
        f.write(f"device={DEVICE}\n")
        f.write("output_lif_layer=True\n")
        f.write("loss_output=final_lif3_membrane_potential\n")
        f.write("spike_penalty_layers=lif1,lif2,lif3\n")

    torch.save(
        model.state_dict(),
        MODELS_DIR / "snn_mlp_dict.pt",
    )

    torch.save(
        {
            "model_state_dict": model.state_dict(),
            "optimizer_state_dict": optimizer.state_dict(),
            "class_folders": CLASS_FOLDERS,
            "model_type": MODEL_TYPE,
            "feature_type": FEATURE_TYPE_NAME,
            "sample_rate_hz": SAMPLE_RATE_HZ,
            "feature_names": IMU_FIELDS,
            "normalization": {
                "acceleration_divisor_m_s2": GRAVITY_M_S2,
                "gyro_divisor_deg_s": GYRO_SCALE_DEG_S,
            },
            "T": T,
            "n_features_per_timestep": N_FEATURES,
            "input_shape": [T, N_FEATURES],
            "sequence_length_mode": (
                "variable; zero-padded to the longest sample and masked by true length"
            ),
            "architecture": ARCHITECTURE_NAME,
            "seed": SEED,
            "train_accs": train_accs,
            "val_accs": val_accs,
            "train_losses": train_losses,
            "avg_val_steps": avg_val_steps_list,
            "output_lif_layer": True,
            "loss_output": "final_lif3_membrane_potential",
            "spike_penalty_layers": ["lif1", "lif2", "lif3"],
        },
        MODELS_DIR / "snn_mlp_checkpoint.pt",
    )

    export_fpga_weights(
        model=model,
        save_dir=MODELS_DIR / "fpga_export",
        scale=128,
    )

    print("\nSaved outputs to:", OUT_DIR)


def train():
    global T, ARCHITECTURE_NAME

    torch.manual_seed(SEED)
    np.random.seed(SEED)

    dataset_full = IMUDataset(ROOT, CLASS_FOLDERS)

    if len(dataset_full) == 0:
        raise RuntimeError("No samples found.")

    T = dataset_full.max_length
    ARCHITECTURE_NAME = (
        f"{MODEL_TYPE.upper()} IMU MLP [T={T}, {N_FEATURES}] -> 64 -> 32 -> "
        f"{len(CLASS_FOLDERS)} with LIF3"
    )

    subset_size = min(SUBSET_SIZE, len(dataset_full))

    all_indices = np.arange(len(dataset_full))
    all_labels = np.array([label for _, label in dataset_full.samples])

    if subset_size == len(dataset_full):
        subset_indices = all_indices
    else:
        subset_indices, _ = train_test_split(
            all_indices,
            train_size=subset_size,
            stratify=all_labels,
            random_state=SEED,
        )

    subset_labels = all_labels[subset_indices]

    train_indices, val_indices = train_test_split(
        subset_indices,
        test_size=0.30,
        stratify=subset_labels,
        random_state=SEED,
    )

    print("Using subset:", len(subset_indices), "out of", len(dataset_full))
    print("Train samples:", len(train_indices))
    print("Val samples:", len(val_indices))

    train_set = Subset(dataset_full, train_indices.tolist())
    val_set = Subset(dataset_full, val_indices.tolist())

    train_loader = DataLoader(
        train_set,
        batch_size=BATCH_SIZE,
        shuffle=True,
        num_workers=0,
        pin_memory=True,
        collate_fn=partial(collate_imu_batch, max_length=T),
    )

    val_loader = DataLoader(
        val_set,
        batch_size=BATCH_SIZE,
        shuffle=False,
        num_workers=0,
        pin_memory=True,
        collate_fn=partial(collate_imu_batch, max_length=T),
    )

    if MODEL_TYPE == "snn":
        model = IMUSNNMLP(
            input_size=N_FEATURES,
            num_classes=len(CLASS_FOLDERS),
        ).to(DEVICE)

    elif MODEL_TYPE == "mlp":
        model = IMUMLP(
            input_size=N_FEATURES * T,
            num_classes=len(CLASS_FOLDERS),
        ).to(DEVICE)

    else:
        raise ValueError("MODEL_TYPE must be 'snn' or 'mlp'")

    optimizer = torch.optim.Adam(model.parameters(), lr=LR)
    criterion = nn.CrossEntropyLoss()

    train_accs = []
    val_accs = []
    train_losses = []
    avg_val_steps_list = []

    for epoch in range(EPOCHS):
        model.train()

        train_loss = 0.0
        train_correct = 0
        train_total = 0

        epoch_l1_spikes = 0.0
        epoch_l2_spikes = 0.0
        epoch_l3_spikes = 0.0
        epoch_total_layer_spikes = 0.0
        epoch_samples = 0

        for batch_idx, (x, y, lengths) in enumerate(train_loader):
            x = x.to(DEVICE, non_blocking=True)
            y = y.to(DEVICE, non_blocking=True)
            lengths = lengths.to(DEVICE, non_blocking=True)

            logits, layer_spikes, steps_used = model(
                x,
                lengths=lengths,
                return_spike_stats=True,
                early_exit=False,
            )

            ce_loss = criterion(logits, y)

            l1_spikes_per_sample = layer_spikes["layer1"]
            l2_spikes_per_sample = layer_spikes["layer2"]
            l3_spikes_per_sample = layer_spikes["layer3"]

            total_layer_spikes_per_sample = (
                l1_spikes_per_sample
                + l2_spikes_per_sample
                + l3_spikes_per_sample
            )

            if MODEL_TYPE == "snn":
                spike_penalty = (
                    SPIKE_PENALTY_WEIGHT
                    * total_layer_spikes_per_sample.mean()
                )
            else:
                spike_penalty = torch.tensor(0.0, device=DEVICE)

            loss = ce_loss + spike_penalty

            optimizer.zero_grad()
            loss.backward()
            optimizer.step()

            train_loss += ce_loss.item() * x.size(0)

            pred = logits.argmax(dim=1)
            train_correct += (pred == y).sum().item()
            train_total += y.size(0)

            batch_size = x.size(0)

            epoch_l1_spikes += l1_spikes_per_sample.sum().item()
            epoch_l2_spikes += l2_spikes_per_sample.sum().item()
            epoch_l3_spikes += l3_spikes_per_sample.sum().item()
            epoch_total_layer_spikes += total_layer_spikes_per_sample.sum().item()
            epoch_samples += batch_size

            if batch_idx % 100 == 0:
                input_mean_abs = x.abs().mean().item()

                print(
                    f"Epoch {epoch + 1:02d}/{EPOCHS} "
                    f"batch {batch_idx}/{len(train_loader)} | "
                    f"progress={100.0 * (epoch * len(train_loader) + batch_idx + 1) / (EPOCHS * len(train_loader)):.1f}% | "
                    f"ce_loss={ce_loss.item():.4f} | "
                    f"spike_penalty={spike_penalty.item():.6f} | "
                    f"loss={loss.item():.4f} | "
                    f"input_mean_abs={input_mean_abs:.4f} | "
                    f"L1/sample={l1_spikes_per_sample.mean().item():.1f} | "
                    f"L2/sample={l2_spikes_per_sample.mean().item():.1f} | "
                    f"L3/sample={l3_spikes_per_sample.mean().item():.1f}"
                )

        train_acc = train_correct / train_total
        train_loss = train_loss / train_total

        avg_l1_spikes = epoch_l1_spikes / epoch_samples
        avg_l2_spikes = epoch_l2_spikes / epoch_samples
        avg_l3_spikes = epoch_l3_spikes / epoch_samples
        avg_total_layer_spikes = epoch_total_layer_spikes / epoch_samples

        model.eval()

        val_correct = 0
        val_total = 0
        val_steps_used = 0

        with torch.no_grad():
            for x, y, lengths in val_loader:
                x = x.to(DEVICE, non_blocking=True)
                y = y.to(DEVICE, non_blocking=True)
                lengths = lengths.to(DEVICE, non_blocking=True)

                logits, _, steps_used = model(
                    x,
                    lengths=lengths,
                    return_spike_stats=True,
                    early_exit=False,
                    confidence_threshold=EARLY_EXIT_CONFIDENCE,
                )

                pred = logits.argmax(dim=1)

                val_correct += (pred == y).sum().item()
                val_total += y.size(0)
                val_steps_used += steps_used * x.size(0)

        val_acc = val_correct / val_total
        avg_val_steps = val_steps_used / val_total

        train_accs.append(train_acc)
        val_accs.append(val_acc)
        train_losses.append(train_loss)
        avg_val_steps_list.append(avg_val_steps)

        max_steps = T if MODEL_TYPE == "snn" else 1

        print(
            f"Epoch {epoch + 1:02d}/{EPOCHS} DONE | "
            f"ce_loss={train_loss:.4f} | "
            f"train_acc={train_acc:.4f} | "
            f"val_acc={val_acc:.4f} | "
            f"avg_val_steps={avg_val_steps:.2f}/{max_steps} | "
            f"avg_L1/sample={avg_l1_spikes:.1f} | "
            f"avg_L2/sample={avg_l2_spikes:.1f} | "
            f"avg_L3/sample={avg_l3_spikes:.1f} | "
            f"avg_total_layer/sample={avg_total_layer_spikes:.1f}"
        )

    plot_accuracy(train_accs, val_accs, PLOTS_DIR / "accuracy_vs_epoch.png")

    save_outputs(
        model=model,
        optimizer=optimizer,
        train_accs=train_accs,
        val_accs=val_accs,
        train_losses=train_losses,
        avg_val_steps_list=avg_val_steps_list,
    )


if __name__ == "__main__":
    print("Device:", DEVICE)
    print("Model type:", MODEL_TYPE)
    print("Sample rate:", SAMPLE_RATE_HZ, "Hz (variable-length sequences)")
    print("IMU fields:", IMU_FIELDS)
    print("Features per timestep:", N_FEATURES)
    print("Input shape per sample: [variable, 6]")
    print("Input shape per sample:", [T, N_FEATURES])
    print("Architecture:", ARCHITECTURE_NAME)
    print("Feature type:", FEATURE_TYPE_NAME)
    print("Training data from:", ROOT)
    print("Saving outputs to:", OUT_DIR)
    train()



