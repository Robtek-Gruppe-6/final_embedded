How to set up Python environments. Two separate environments are necessary for this project.

```bash
py -3.13 -m venv .venv-cnn313
py -3.12 -m venv .venv-snn312

.\.venv-cnn313\Scripts\python.exe -m pip install -r .\requirements\requirements_cnn.txt
.\.venv-snn312\Scripts\python.exe -m pip install -r .\requirements\requirements_snn.txt
```

## Folder guide

- `CNN/` - CNN training and generated C-style weights.
- `data_collection/` - UART collection, recording, and data augmentation scripts.
- `Testing/` - Board-side testing and evaluation scripts.
- `SNN/` - SNN training, testing, synthetic-data, and exported model artifacts.
- `dataset/` - Recorded and test data organized by class.
- `artifacts/cnn/models/` - Saved CNN model files.
- `artifacts/cnn/training_accuracy/` - Archived CNN training plots.
- `requirements/` - Separate CNN and SNN dependency manifests.
- `weights_c_style/` - Generated CNN C-style weights used by Vitis HLS.

The general executable scripts remain at this level because several of them use paths relative to `python_scripts/`.

To run the data reader script:

```powershell
.\.venv-cnn313\Scripts\python.exe data_collection\data_reader_uart.py --shape <shape>
```

shape can be circle, triangle, square, stroke, or idle.

To record with one button that toggles between Start and Stop, run:

```powershell
.\.venv-cnn313\Scripts\python.exe data_collection\data_recorder_buttons.py --shape <shape>
```

Click **Start recording** to create a new CSV file, then click the same button
(now labeled **Stop recording**) to finish it.

To augment the data:

```powershell
python data_collection\generate_data_v3.py --development --assume-100hz --variants 5 --preview
```
