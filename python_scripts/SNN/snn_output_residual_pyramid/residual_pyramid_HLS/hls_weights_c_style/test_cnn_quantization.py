"""Run from the SNN virtual environment. No training or checkpoint changes."""
import pandas as pd
import csv
import json
from pathlib import Path
import re
import shutil
import numpy as np
import torch
import torch.nn.functional as F
import imu_snn_Erik_Magnus as data
import snn_test as cnn

RUN = Path(__file__).resolve().parent / "snn_output_residual_pyramid"
OUT = RUN / "hls_weights_c_style"
HEADER = RUN / "weights_c_style/spiking_cnn_weights.h"
A, RAW = 1024, 65536
INFO = json.loads((RUN / "run_info.json").read_text())
MEAN, STD = [np.array(INFO["normalization_"+k], np.float32) for k in ("mean","std")]
M, D = [np.rint(a * RAW).astype(np.int64) for a in (MEAN, STD)]


def parameters():
    arrays = {}
    for name, dims, values in re.findall(
            r"static const float snn_(\w+_(?:weights|bias))([\d\[\]]+) = \{([^}]+)", HEADER.read_text()):
        shape = tuple(map(int, re.findall(r"\d+", dims)))
        arrays[name] = np.fromstring(values.replace("f",""), sep=",", dtype=np.float32).reshape(shape)
    assert len(arrays) == 12
    return arrays


def divide(x, d):
    # Nearest, with ties away from zero. Works for NumPy and torch.
    return (abs(x) + d//2) // d * x.sign() if torch.is_tensor(x) else (abs(x)+d//2)//d*np.sign(x)


def preprocess(raw):
    q = np.rint(raw.astype(np.float64)*RAW).astype(np.int64)
    assert np.abs(q).max() < 2**31
    x = q.copy()
    x[:,:,:3] -= divide(x[:,:,:3].sum(1,keepdims=True),384)
    normalized = divide((x-M)*A,D)
    return q.astype("<i4"), normalized


def infer(x, params, scale=None):
    fixed = scale is not None
    stats = {}
    def check(name, z, bits=32):
        lo, hi = int(z.min()), int(z.max())
        assert -2**(bits-1) <= lo and hi < 2**(bits-1), (name,lo,hi)
        stats[name] = [lo,hi]
        return z

    # Double convolution exactly represents integer products and partial sums
    # here. Bound every MAC prefix by the sum of absolute products.
    def layer(name, x):
        w,b = [torch.from_numpy(params[name+"_"+k]).to(x.dtype) for k in ("weights","bias")]
        op = F.linear if w.ndim == 2 else lambda a,w,b: F.conv1d(a,w,b,padding=w.size(2)//2)
        if not fixed:
            return op(x,w,b)
        check(name+"_absolute_bound",op(x.abs(),w.abs(),b.abs()*A))
        return check(name+"_mac",op(x,w,b*A))

    x = torch.from_numpy(x).transpose(1,2).contiguous()
    if fixed:
        x = check("normalized",x,16)
        x = divide(x.reshape(len(x),6,96,4).sum(-1),4).double()
    else:
        x = F.avg_pool1d(x,4)
    for i in range(1,4):
        name = "conv"+str(i)
        current = layer(name,x)
        current += layer("shortcut"+str(i),x) if i<3 else x*(scale or 1)
        if fixed:
            current = divide(check(name+"_combined",current).long(),scale)
        mem = torch.zeros_like(current[:,:,0])
        last = torch.zeros_like(mem)
        spikes, states = [], []
        for u in current.unbind(2):
            decay = divide(mem*9,10) if fixed else mem*0.9
            mem = decay + u - last
            last = (mem > (A if fixed else 1)).to(mem.dtype)*(A if fixed else 1)
            spikes.append(last)
            states.append(mem)
        x = torch.stack(spikes,2)
        if fixed:
            state = check(name+"_membrane",torch.stack(states,2))
            check(name+"_decay_product",state*9)
            x = x.double()
        if i<3:
            x = F.avg_pool1d(x,2)
    bins = []
    for n in (1,2,4):
        z = x.reshape(len(x),32,n,24//n)
        bins.append((divide(z.sum(-1).long(),24//n).double() if fixed else z.mean(-1)).flatten(1))
    logits = layer("classifier",torch.cat(bins,1)).numpy()
    return logits.astype(np.int32) if fixed else logits, stats


def load_windows(indices):
    # Match the training loader's file order without decoding training CSVs.
    root = data.ROOT
    with (root/"manifest.csv").open(newline="") as f:
        manifest = {r["csv_path"]:r for r in csv.DictReader(f)}
    windows, labels = {}, {}
    cursor = 0
    for label, name in enumerate(INFO["class_names"]):
        for path in (root/name).rglob("*.csv"):
            r = manifest[path.relative_to(root).as_posix()]
            size = int(r["sample_count"])
            end = max(0,size-384)
            count = 1+(end+24)//25
            if r["split"] != "train":
                df = pd.read_csv(path)
                ts = df.timestamp.to_numpy(np.float32)
                assert len(np.unique(ts)) == size == len(df) and (df.label == name).all()
                values = df[INFO["feature_columns"]].to_numpy(np.float32)[np.argsort(ts)]
                if size<384:
                    left = (384-size)//2
                    values = np.pad(values,((left,384-size-left),(0,0)),mode="edge")
                for j in range(count):
                    start = min(j*25,end)
                    windows[cursor+j] = values[start:start+384]
                    labels[cursor+j] = label
            cursor += count
    assert set(windows) == set(indices)
    return np.stack([windows[i] for i in indices]), labels


@torch.no_grad()
def main():
    torch.set_num_threads(4)
    OUT.mkdir(exist_ok=True)
    split = np.load(RUN/"split_indices.npz")
    val,test = split["val"],split["test"]
    assert len(test)==713 and not np.intersect1d(val,test).size
    raw,labels = load_windows(np.r_[val,test])
    y = np.array([labels[i] for i in test])
    print("Validation and test windows",len(val),len(test))
    xf = ((data.remove_window_mean(raw)-MEAN)/STD).astype(np.float32)
    rawq,xi = preprocess(raw)
    model = cnn.ResidualTemporalSNN(readout_levels=(1,2,4))
    model.load_state_dict(torch.load(RUN/"spiking_cnn_checkpoint.pt",map_location="cpu",
                                     weights_only=False)["model_state_dict"])
    model.eval()
    baseline = model(torch.from_numpy(xf)).numpy()
    saved = np.load(RUN/"test_logits.npy")
    ref = saved.argmax(1)
    t = slice(len(val),None)
    assert np.array_equal(ref,np.load(RUN/"test_predictions.npy").reshape(-1))
    assert np.isclose((ref==y).mean(), INFO["test_accuracy"])
    print("Checkpoint vs saved",np.mean(baseline[t].argmax(1)==ref))
    assert np.mean(baseline[t].argmax(1)==ref) > .99
    p = parameters()
    folded = infer(xf[t],p)[0]
    print("Folded vs saved",np.mean(folded.argmax(1)==ref))
    assert np.mean(folded.argmax(1)==ref) > .99
    rows, results = [], {}
    for s in (64,128,256,512,1024,2048,4096):
        rounded = {k:np.rint(v*s) for k,v in p.items()}
        clips = sum(int(((v<-32768)|(v>32767)).sum()) for v in rounded.values())
        q = {k:v.clip(-32768,32767).astype(np.int16) for k,v in rounded.items()}
        w = infer(xf[t],{k:v.astype(np.float32)/s for k,v in q.items()})[0]
        z,stats = infer(xi,q,s)
        pred = z.argmax(1)
        agreement = np.mean(pred[:len(val)]==baseline[:len(val)].argmax(1))
        row = [s,clips,agreement,np.mean(w.argmax(1)==y),np.mean(pred[t]==y),np.mean(pred[t]==ref)]
        print(row)
        rows.append(row)
        if not clips:
            results[agreement,s] = q,z[t],stats
    key = max(results)
    export(key[1],*results[key],p,rows,test,y,rawq[t],xi[t],saved)


def initializer(a):
    if a.ndim == 1:
        return "{" + ", ".join(format(v,".9g") if a.dtype.kind=="f" else str(v) for v in a) + "}"
    return "{\n" + ",\n".join(map(initializer,a)) + "\n}"


def export(s,q,z,stats,p,rows,test,labels,raw,normalized,saved):
    def save(name,a):
        np.save(OUT/(name+".npy"),a)
        (OUT/(name+".txt")).write_text(initializer(a)+"\n")
    shutil.copyfile(HEADER,OUT/HEADER.name)
    shutil.copyfile(RUN/"run_info.json",OUT/"run_info.json")
    (OUT/"class_names.txt").write_text("\n".join(INFO["class_names"])+"\n")
    np.savez(OUT/"normalization.npz",mean=MEAN,std=STD)
    for name,a in [("normalization_mean",MEAN),("normalization_std",STD),
                   ("test_indices",test),("test_labels",labels),("test_logits_float",saved),
                   ("test_predictions",saved.argmax(1)),("test_logits_fixed",z),
                   ("test_predictions_fixed",z.argmax(1))]:
        save(name,a)
    raw.tofile(OUT/"test_raw_q16.bin")
    z.astype("<i4").tofile(OUT/"test_logits_fixed.bin")
    np.save(OUT/"test_normalized_q10.npy",normalized.astype(np.int16))
    with (OUT/"fpga_weights.h").open("w") as f:
        f.write(f"""#pragma once
#include <stdint.h>
// Residual pyramid. See README.txt for scaling and the delayed reset.
#define WEIGHT_SCALE {s}
#define ACTIVATION_SCALE {A}
#define RAW_SCALE {RAW}
#define T_STEPS 384
#define N_FEATURES 6
#define NUM_CLASSES 5
#define SAMPLE_RATE_HZ 100
#define WINDOW_STRIDE 25
#define LIF_BETA_NUM 9
#define LIF_BETA_DEN 10
#define LIF_THRESHOLD_Q ACTIVATION_SCALE
#define LOGIT_SCALE (WEIGHT_SCALE * ACTIVATION_SCALE)
static const uint8_t detrend_channel[6] = {{1,1,1,0,0,0}};
static const uint8_t readout_levels[3] = {{1,2,4}};
""")
        for name,a in dict(normalization_mean_q=M,normalization_std_q=D,**q).items():
            dims = "".join(f"[{n}]" for n in a.shape)
            typ = "int16_t" if name in q else "int32_t"
            f.write(f"static const {typ} {name}{dims} = {initializer(a)};\n")
            if name in q:
                short = name.replace("_weights","_w").replace("_bias","_b")
                np.save(OUT/(short+"_float.npy"),p[name])
                np.save(OUT/(short+"_int16.npy"),a)
                for stem in (short,name):
                    (OUT/(stem+".txt")).write_text(initializer(p[name])+"\n")
    with (OUT/"precision_sweep.csv").open("w",newline="") as f:
        writer = csv.writer(f)
        writer.writerow("scale clipped_parameters validation_agreement weights_only_accuracy fixed_accuracy fixed_agreement".split())
        writer.writerows(rows)
    stats.update({k:[int(v.min()),int(v.max())] for k,v in q.items()})
    (OUT/"ranges.json").write_text(json.dumps(stats,indent=2))
    print("Selected",s,"correct",sum(z.argmax(1)==labels))


if __name__ == "__main__":
    main()
