How to set up python environment. Two sepererate environment necessary for this project.

```bash
py -3.13 -m venv .venv-cnn
py -3.12 -m venv .venv-snn

.\.venv-cnn\Scripts\python.exe -m pip install -r .\requirements_cnn.txt
.\.venv-snn\Scripts\python.exe -m pip install -r .\requirements_snn.txt
```

To run the data reader script:

```python
python data_reader_uart.py --shape <shape>
```

shape can be circle, triangle, square, stroke, or idle.
