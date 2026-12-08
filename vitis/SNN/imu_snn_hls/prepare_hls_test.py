"""Build a small held-out C++ test set from an existing SNN training export."""
import argparse
import ast
import re
import shutil
from pathlib import Path
import numpy as np


def parse_initializer(s):
    return ast.literal_eval(s.replace('{', '[').replace('}', ']'))


def define(header, key):
    match = re.search(r'^#define\s+' + key + r'\s+([^\s]+)', header, re.M)
    if not match:
        raise ValueError(f'Missing {key} in fpga_weights.h')
    return float(match.group(1).rstrip('fF'))


def integer_reference(x, weights, beta, threshold):
    # Match the C++ integer operations, including negative arithmetic shifts.
    w1,b1,w2,b2,w3,b3 = weights
    m1,m2,m3 = [np.zeros(len(b), dtype=np.int64) for b in (b1,b2,b3)]
    total = np.zeros_like(m3)
    def lif(current, m):
        return np.clip(((m*beta)>>15) + current - (m>threshold)*threshold,
                       -(2**31), 2**31-1)
    for row in x:
        m1 = lif(w1@row + b1*128, m1)
        m2 = lif((w2@(m1>threshold).astype(np.int64)+b2)*128, m2)
        m3 = lif((w3@(m2>threshold).astype(np.int64)+b3)*128, m3)
        total += m3
    # C++ signed division truncates toward zero.
    mean = np.sign(total)*(np.abs(total)//len(x))
    return int(total.argmax()), mean


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--export', type=Path, required=True, help='SNN weights_c_style directory')
    p.add_argument('--per-class', type=int, default=10)
    args = p.parse_args()
    if args.per_class < 1:
        p.error('--per-class must be positive')
    src = args.export.resolve()
    out = Path(__file__).resolve().parent
    header = (src/'fpga_weights.h').read_text()
    T,C,K,H1,H2 = [int(define(header,k)) for k in ('T_STEPS','N_FEATURES','NUM_CLASSES','HIDDEN1','HIDDEN2')]
    if C != 6 or int(define(header,'WEIGHT_SCALE')) != 128:
        raise ValueError('This implementation expects six channels and Q7 weights')
    beta = int(np.float32(define(header,'LIF_BETA'))*32768+0.5)
    threshold = int(np.float32(define(header,'LIF_THRESHOLD'))*16384+0.5)
    labels = np.asarray(parse_initializer((src/'dataset_labels.txt').read_text()),dtype=np.int64)
    idx = np.load(src/'test_indices.npy', allow_pickle=False)
    logits = np.load(src/'test_logits_float.npy', allow_pickle=False)
    if idx.ndim != 1 or len(np.unique(idx)) != len(idx) or np.any(idx<0) or np.any(idx>=len(labels)) or logits.shape != (len(idx),K):
        raise ValueError('Invalid or inconsistent test indices/logits')
    chosen = {}
    counts = np.zeros(K,dtype=int)
    for j,i in enumerate(idx):
        y = int(labels[i])
        if not 0 <= y < K: raise ValueError('Invalid label')
        if counts[y] < args.per_class:
            chosen[int(i)] = (y,int(logits[j].argmax()))
            counts[y] += 1
    if np.any(counts==0): raise ValueError('Missing held-out class')
    weights = [np.load(src/f'fc{l}_{s}_int16.npy',allow_pickle=False).astype(np.int64) for l in (1,2,3) for s in ('w','b')]
    expected_shapes = [(H1,C),(H1,),(H2,H1),(H2,),(K,H2),(K,)]
    if any(w.shape != shape for w,shape in zip(weights,expected_shapes)):
        raise ValueError('Weight dimensions do not match exported header')
    # The trainer writes one flattened sample per line; stream rather than loading the full dataset.
    cases=[]; clipped=0; row_count=0
    with (src/'dataset_inputs.txt').open() as f:
        for line in f:
            line=line.strip().rstrip(',')
            if line in ('{','}',''): continue
            i=row_count; row_count+=1
            if i not in chosen: continue
            x=np.asarray(parse_initializer(line),dtype=np.float64)
            if x.shape != (T*C,) or not np.isfinite(x).all():
                raise ValueError(f'Bad sample row {i}: expected {T*C} finite values')
            q=np.rint(x*128)
            clipped+=int(np.sum((q<-32768)|(q>32767)))
            q=np.clip(q,-32768,32767).astype(np.int64)
            pred,mean=integer_reference(q.reshape(T,C),weights,beta,threshold)
            y,fp=chosen[i]
            cases.append((i,y,fp,pred,mean,q))
    if row_count!=len(labels) or len(cases)!=len(chosen):
        raise ValueError('dataset_inputs.txt and labels/test indices do not match')
    if src/'fpga_weights.h' != out/'fpga_weights.h':
        shutil.copyfile(src/'fpga_weights.h',out/'fpga_weights.h')
    def arr(a): return '{'+','.join(str(int(v)) for v in a)+'}'
    with (out/'test_vectors.h').open('w') as f:
        f.write('#ifndef SNN_TEST_VECTORS_H\n#define SNN_TEST_VECTORS_H\n#include "snn_mlp.h"\n')
        f.write(f'#define TEST_COUNT {len(cases)}\n')
        f.write('static const data_t test_inputs[TEST_COUNT][INPUT_SIZE] = {\n'+',\n'.join(arr(c[5]) for c in cases)+'\n};\n')
        for name,j in [('test_row',0),('test_labels',1),('test_float_predictions',2),('test_integer_predictions',3)]:
            f.write(f'static const int {name}[TEST_COUNT] = '+arr([c[j] for c in cases])+';\n')
        f.write('static const acc_t test_integer_logits[TEST_COUNT][NUM_CLASSES] = {\n'+',\n'.join(arr(c[4]) for c in cases)+'\n};\n#endif\n')
    print('Generated',len(cases),'held-out cases; class counts:',counts.tolist())
    print('Clipped input values:',clipped)
    print('Float model accuracy:',sum(c[1]==c[2] for c in cases)/len(cases))
    print('Integer model accuracy:',sum(c[1]==c[3] for c in cases)/len(cases))
    print('Integer/float prediction agreement:',sum(c[2]==c[3] for c in cases)/len(cases))
    print('Files written:',out/'fpga_weights.h',out/'test_vectors.h')

if __name__=='__main__': main()
