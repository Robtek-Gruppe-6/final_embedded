# Embedded IMU Neural Network Project

This repository contains the hardware and software used to collect IMU data, train neural networks, and deploy CNN/SNN accelerators on a PYNQ-Z2 Zynq system.

## Repository layout

- `python_scripts/` - Dataset collection, preprocessing, CNN and SNN training, and weight export.
- `python_scripts/CNN/` - CNN training script and C-style exported weights.
- `python_scripts/data_collection/` - UART collection, recording, and augmentation utilities.
- `python_scripts/Testing/` - Board and hardware testing utilities.
- `python_scripts/dataset/` - Collected and organized motion datasets.
- `python_scripts/SNN/` - SNN training scripts and exported model artifacts.
- `python_scripts/artifacts/cnn/` - Archived CNN model files and training plots.
- `python_scripts/requirements/` - Separate CNN and SNN dependency manifests.
- `matlab/` - FIR and IIR filter coefficient design.
- `vivado/` - Vivado source files, block design, HLS IP, constraints, and exported platform files.
- `vivado/hls_ips/imu_cnn/` - CNN HLS IP package.
- `vivado/hls_ips/snn_mlp/` - SNN HLS IP package.
- `vitis/` - Vitis platform, HLS components, and PYNQ applications.
- `vitis/platform/snn_mlp_ip/` - SNN IP driver and HDL package used by the Vitis platform.

## Main workflows

### 1. Collect and prepare data

Use the scripts in `python_scripts/data_collection/` for recording IMU samples and generating augmented datasets. The dataset folders are organized by motion class.

### 2. Train models

- CNN workflow: `python_scripts/CNN/cnn_model.py`
- SNN workflow: `python_scripts/SNN/`

See [python_scripts/README.md](python_scripts/README.md) and [python_scripts/SNN/README.md](python_scripts/SNN/README.md) for environment and training instructions.

### 3. Export and deploy

1. Export trained weights as C/HLS-compatible artifacts.
2. Build or regenerate the Vivado HLS IP in `vivado/hls_ips/`.
3. Open or rebuild the Vivado block design under `vivado/block_design/`.
4. Export the platform to `vivado/export/`.
5. Build the corresponding application under `vitis/applications/`.

Generated environments, build directories, simulation outputs, caches, and augmented datasets are intentionally excluded from Git.
