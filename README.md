How to set up python environment. Two sepererate environment necessary for this project.

'''bash
py -m venv .venv-cnn
py -m venv .venv-snn

.\.venv-cnn\Scripts\python.exe -m pip install -r .\requirements_cnn.txt
.\.venv-snn\Scripts\python.exe -m pip install -r .\requirements_snn.txt  
'''
