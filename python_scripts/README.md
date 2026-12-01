How to set up python environment. Two sepererate environment necessary for this project.

```bash
py -3.13 -m venv .venv-cnn
py -3.12 -m venv .venv-snn

.\.venv-cnn\Scripts\python.exe -m pip install -r .\requirements_cnn.txt
.\.venv-snn\Scripts\python.exe -m pip install -r .\requirements_snn.txt
```

To run the data reader script:

```powershell
.\.venv-cnn\Scripts\python.exe data_reader_uart.py --shape <shape>
```

shape can be circle, triangle, square, stroke, or idle.

To record with Start and Stop buttons instead, run:

```powershell
.\.venv-cnn\Scripts\python.exe data_recorder_buttons.py --shape <shape>
```

Click **Start recording** to create a new CSV file and **Stop recording** to
finish it. The original `data_reader_uart.py` script is unchanged.

To record with Start and Stop buttons instead, run:

```powershell
.\.venv-cnn\Scripts\python.exe data_recorder_buttons.py --shape <shape>
```

Click **Start recording** to create a new CSV file and **Stop recording** to
finish it. The original `data_reader_uart.py` script is unchanged.

```python
python generate_data_v3.py --development --assume-100hz --variants 5 --preview
```
