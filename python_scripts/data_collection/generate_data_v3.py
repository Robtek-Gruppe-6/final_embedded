"""Conservative real IMU augmentation at nominal 100 Hz; NumPy only (plots optional).

Development: python generate_data_v3.py --development --assume-100hz --variants 20 --preview
Final training: python generate_data_v3.py --real-train dataset/real/train --assume-100hz --variants 20
The input must contain original recordings only. Never augment validation/test.
"""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import shutil
import numpy as np

BASE = Path(__file__).resolve().parent.parent
FS = 100
CLASSES = ('circle','square','triangle','stroke','idle')
CHANNELS = ('acc_x','acc_y','acc_z','gyro_x','gyro_y','gyro_z')
HEADER = ('timestamp', *CHANNELS, 'label')


def load(path, label, assume):
    with path.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        if not set(HEADER).issubset(reader.fieldnames or []):
            raise ValueError(f'{path}: expected CSV columns {HEADER}')
        data, times = [], []
        for row in reader:
            if row['label'].strip().lower() != label:
                raise ValueError(f'{path}: class label mismatch')
            data.append([float(row[c]) for c in CHANNELS])
            try: times.append(float(row['timestamp']))
            except (TypeError, ValueError): times.append(float('nan'))
    x, t = np.asarray(data, dtype=float), np.asarray(times, dtype=float)
    if len(x) < 20 or x.shape != (len(x),6) or not np.isfinite(x).all():
        raise ValueError(f'{path}: need at least 20 finite six-channel samples')
    dt = np.diff(t)
    valid = np.isfinite(t).all() and (dt > 0).all()
    uniform = valid and np.allclose(dt, .01, rtol=.01, atol=1e-7)
    if not uniform and not assume:
        raise ValueError(f'{path}: irregular reception timing; use --assume-100hz for provisional development')
    rate = float((len(t)-1)/(t[-1]-t[0])) if valid else None
    if not uniform:
        print(f'WARNING {path.name}: reception timing ignored (rate {rate}); hardware continuity not verified.')
    return x, rate


def robust_idle_noise(parents):
    # Within-recording robust spread, not across orientations or DC offsets.
    spreads = []
    for p in parents:
        if p['label'] == 'idle':
            x = p['x']
            spreads.append(1.4826*np.median(np.abs(x-np.median(x,axis=0)),axis=0))
    if not spreads:
        return np.zeros(6), 'no_idle_zero_added_noise'
    return np.median(spreads,axis=0), 'median_idle_MAD'


def split_originals(parents, rng, train_fraction, validation_fraction):
    """Assign original recordings per class; children inherit their parent's split."""
    split_by_path = {}
    for label in dict.fromkeys(p['label'] for p in parents):
        class_parents = [p for p in parents if p['label'] == label]
        if len(class_parents) < 3:
            raise ValueError(
                f"Need at least three independent {label} recordings to "
                "put one original in train, validation, and test."
            )
        order = rng.permutation(len(class_parents))
        n_train = max(1, int(round(len(order) * train_fraction)))
        n_validation = max(1, int(round(len(order) * validation_fraction)))
        if n_train + n_validation >= len(order):
            n_train = len(order) - 2
            n_validation = 1
        for i in order[:n_train]:
            split_by_path[class_parents[int(i)]['path']] = 'train'
        for i in order[n_train:n_train+n_validation]:
            split_by_path[class_parents[int(i)]['path']] = 'validation'
        for i in order[n_train+n_validation:]:
            split_by_path[class_parents[int(i)]['path']] = 'test'
    return split_by_path


def rotation(axis, angle):
    x,y,z = axis
    K = np.array([[0,-z,y],[z,0,-x],[-y,x,0]])
    return np.eye(3)+np.sin(angle)*K+(1-np.cos(angle))*(K@K)


def augment(x, rng, args, noise, profile, label):
    # Some children retain original timing; idle is not a movement trajectory.
    temporal = profile in ('tempo','combined') and label != 'idle'
    spatial = profile in ('sensor','combined') or label == 'idle'
    factor = rng.uniform(args.duration_min,args.duration_max) if temporal else 1.
    n = max(20,round((len(x)-1)*factor)+1)
    strength = rng.uniform(-args.warp,args.warp) if temporal else 0.
    phase = rng.uniform(0,2*np.pi) if temporal else 0.
    u = np.linspace(0,1,n)
    # Monotonic, fixed endpoints. All six channels share one map.
    w = u+strength*(np.sin(2*np.pi*u+phase)-np.sin(phase))/(2*np.pi)
    w = np.clip(w,0,1)
    w[0],w[-1] = 0,1
    # Linear interpolation is a signal-level approximation (not a dynamics model).
    # Keep untouched sample values exactly when no time transformation is requested.
    y = np.column_stack([np.interp(w,np.linspace(0,1,len(x)),x[:,j]) for j in range(6)]) if temporal else x.copy()
    axis = rng.normal(size=3)
    axis /= np.linalg.norm(axis)
    angle = rng.uniform(-args.rotation_deg,args.rotation_deg) if spatial else 0.
    R = rotation(axis,np.deg2rad(angle))
    y[:,:3] = y[:,:3]@R.T
    y[:,3:] = y[:,3:]@R.T
    # Uniform bounded bias; sensor profile and combined profile only.
    bounds = np.array([args.accel_bias]*3+[args.gyro_bias]*3)
    bias = rng.uniform(-bounds,bounds) if spatial else np.zeros(6)
    sigma = noise*rng.uniform(.25,1.) if spatial else np.zeros(6)
    y += bias + rng.normal(0,sigma,size=y.shape)
    if not np.isfinite(y).all(): raise ValueError('Non-finite augmented data')
    return y, dict(profile=profile, duration_factor=(n-1)/(len(x)-1), warp_strength=strength,
                   warp_phase_rad=phase, rotation_deg=angle, rotation_axis=json.dumps(axis.tolist()),
                   noise_std=json.dumps(sigma.tolist()), bias=json.dumps(bias.tolist()))


def save_csv(path, x, label):
    with path.open('x',encoding='utf-8',newline='') as f:
        writer=csv.writer(f); writer.writerow(HEADER)
        writer.writerows([f'{i/FS:.2f}', *[f'{v:.6f}' for v in row],label] for i,row in enumerate(x))


def preview(out, examples):
    import matplotlib.pyplot as plt
    fig,axes = plt.subplots(len(examples),2,figsize=(12,2.7*len(examples)),squeeze=False)
    for i,(label,parent,children) in enumerate(examples):
        for j in range(2):
            ax=axes[i,j]; sl=slice(0,3) if j==0 else slice(3,6)
            # Magnitudes show timing/noise changes; rotation preserves norms in absence of noise/bias.
            ax.plot(np.arange(len(parent))/FS,np.linalg.norm(parent[:,sl],axis=1),color='black',lw=1.5,label='Original')
            for k,(profile,y) in enumerate(children):
                ax.plot(np.arange(len(y))/FS,np.linalg.norm(y[:,sl],axis=1),lw=.9,alpha=.8,label=profile)
            ax.set_title(f'{label} — '+('Acceleration magnitude' if j==0 else 'Angular velocity magnitude'))
            ax.set_ylabel('m/s² (assumed)' if j==0 else 'deg/s (assumed)'); ax.set_xlabel('Nominal time [s]'); ax.grid(alpha=.25)
            ax.legend(fontsize=8,loc='best')
    fig.suptitle('Real-recording augmentation examples — nominal 100 Hz, development only' if out.name.endswith('development_v3') else 'Real-recording augmentation examples — nominal 100 Hz')
    fig.tight_layout(); fig.savefig(out/'augmentation_preview.png',dpi=150); plt.close(fig)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--augment',action='store_true',help='Compatibility flag; this script only augments real data')
    mode=ap.add_mutually_exclusive_group(required=True)
    mode.add_argument('--development',action='store_true')
    mode.add_argument('--real-train',type=Path,help='Explicit original training-only folder')
    ap.add_argument('--dataset',type=Path,default=Path('dataset'),help='Original development dataset root')
    ap.add_argument('--output',type=Path)
    ap.add_argument('--variants',type=int,default=20,help='New recordings per original')
    ap.add_argument('--seed',type=int,default=42)
    ap.add_argument('--train-fraction',type=float,default=.6)
    ap.add_argument('--validation-fraction',type=float,default=.2)
    ap.add_argument('--assume-100hz',action='store_true')
    ap.add_argument('--duration-min',type=float,default=.85)
    ap.add_argument('--duration-max',type=float,default=1.15)
    ap.add_argument('--warp',type=float,default=.08)
    ap.add_argument('--rotation-deg',type=float,default=5.)
    ap.add_argument('--noise-fraction',type=float,default=.25,help='Maximum added white-noise std relative to idle MAD std')
    ap.add_argument('--accel-bias',type=float,default=.02,help='Maximum absolute bias per axis, assumed m/s²')
    ap.add_argument('--gyro-bias',type=float,default=.15,help='Maximum absolute bias per axis, assumed deg/s')
    ap.add_argument('--sensor-only',action='store_true',help='Disable all temporal interpolation; preserve original sample counts')
    ap.add_argument('--preview',action='store_true',help='Save one example per class (matplotlib required)')
    ap.add_argument('--classes',nargs='+',choices=CLASSES,default=list(CLASSES),help='Explicit subset for diagnostic runs; default all five classes')
    args=ap.parse_args()
    nums=[args.duration_min,args.duration_max,args.warp,args.rotation_deg,args.noise_fraction,args.accel_bias,args.gyro_bias]
    if not np.isfinite(nums).all() or args.variants<1 or args.seed<0 or not .5<=args.duration_min<=args.duration_max<=2 or not 0<=args.warp<.5 or not 0<=args.rotation_deg<=30 or not 0<=args.noise_fraction<=1 or min(args.accel_bias,args.gyro_bias)<0:
        ap.error('Invalid augmentation parameters; use conservative bounds.')
    if args.preview:
        try: import matplotlib.pyplot
        except ImportError: ap.error('--preview requires matplotlib; omit it to generate CSVs only.')
    root=(BASE/(args.dataset if args.development else args.real_train)).resolve()
    out=(BASE/(args.output or Path('dataset/augmented_development_v4' if args.development else 'dataset/augmented_train_v3'))).resolve()
    if args.development and (args.train_fraction <= 0 or args.validation_fraction <= 0 or args.train_fraction + args.validation_fraction >= 1):
        ap.error('Development split fractions must be positive and sum to less than 1.')
    forbidden={'test','val','validation','synthetic','acquisition_checks'}
    if any(p.lower() in forbidden or p.lower().startswith('augmented') for p in root.parts): ap.error('Input must be original development or training recordings only.')
    if not root.is_dir(): ap.error(f'Missing input folder: {root}')
    if root==out or out in root.parents or (root in out.parents and out.relative_to(root).parts[0] in CLASSES): ap.error('Output must not overlap source class folders.')
    if out.exists() and (not out.is_dir() or any(out.iterdir())): ap.error(f'Output not empty: {out}; choose a new --output.')
    if (root/'manifest.csv').exists():
        with (root/'manifest.csv').open(encoding='utf-8-sig',newline='') as f:
            for row in csv.DictReader(f):
                if 'aug' in row.get('source','').lower() or 'synthetic' in row.get('source','').lower() or row.get('split','').lower() in ('test','val','validation'):
                    ap.error('Source manifest contains generated or held-out recordings.')
    parents=[]; hashes=set()
    for label in dict.fromkeys(args.classes):
        paths=sorted((root/label).glob('*.csv'))
        if not paths: ap.error(f'No recordings found in {root/label}')
        for path in paths:
            if path.is_symlink() or path.parent.is_symlink(): ap.error(f'Symlink not allowed: {path}')
            if 'aug' in path.stem.lower(): ap.error(f'Possible previously augmented input: {path}')
            digest=hashlib.sha256(path.read_bytes()).hexdigest()
            if digest in hashes: ap.error(f'Duplicate source file: {path}')
            hashes.add(digest)
            x,rate=load(path,label,args.assume_100hz)
            parents.append(dict(label=label,path=path,x=x,sha=digest,rate=rate))
    split_rng=np.random.default_rng(args.seed)
    if args.development:
        split_by_path=split_originals(
            parents, split_rng, args.train_fraction, args.validation_fraction
        )
    else:
        split_by_path={p['path']: 'train' for p in parents}
    train_parents=[p for p in parents if split_by_path[p['path']]=='train']
    sigma, noise_method=robust_idle_noise(train_parents)
    noise=args.noise_fraction*sigma
    print('Idle robust spread:',sigma,'; maximum added noise std:',noise)
    print('Nominal 100 Hz; hardware timing and continuity are not verified by this script.')
    fields=('recording_id','label','source','csv_path','sample_rate_hz','sample_count','recording_duration_s','split','parent_path','parent_sha256','parent_rate_assumed','received_rate_hz','seed','recording_seed','profile','duration_factor','warp_strength','warp_phase_rad','rotation_deg','rotation_axis','noise_std','bias')
    out.mkdir(parents=True,exist_ok=True)
    rng=np.random.default_rng(args.seed); examples=[]; counts=dict.fromkeys(dict.fromkeys(args.classes),0)
    split_counts={split: dict.fromkeys(args.classes,0) for split in ('train','validation','test')}
    with (out/'manifest.csv').open('x',encoding='utf-8',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=fields);writer.writeheader()
        for p in parents:
            label=p['label']; folder=out/label;folder.mkdir(exist_ok=True)
            parent_rel=p['path'].relative_to(root).as_posix()
            original_target=folder/f'{p["path"].stem}.csv'
            shutil.copyfile(p['path'],original_target)
            original_split=split_by_path[p['path']]
            split_counts[original_split][label]+=1
            writer.writerow(dict(
                recording_id=p['path'].stem,label=label,source='original',
                csv_path=original_target.relative_to(out).as_posix(),
                sample_rate_hz=FS,sample_count=len(p['x']),
                recording_duration_s=(len(p['x'])-1)/FS,split=original_split,
                parent_path=parent_rel,parent_sha256=p['sha'],
                parent_rate_assumed=args.assume_100hz,received_rate_hz=p['rate'],
                seed=args.seed,recording_seed='',profile='original',
                duration_factor=1.0,warp_strength=0.0,warp_phase_rad=0.0,
                rotation_deg=0.0,rotation_axis='',noise_std='[]',bias='[]'
            ))
            if original_split != 'train':
                continue
            profiles=['sensor','tempo','combined','combined']
            # Balanced profiles per parent; idle uses sensor transforms only.
            children=[]
            for k in range(args.variants):
                profile='sensor' if label=='idle' or args.sensor_only else profiles[k%len(profiles)]
                child_seed=int(rng.integers(0,2**63-1)); y,meta=augment(p['x'],np.random.default_rng(child_seed),args,noise,profile,label)
                parent_stem=p['path'].stem
                prefix=parent_stem if parent_stem.startswith(label+'_') else f'{label}_{parent_stem}'
                stem=f'{prefix}_aug_{k+1:04d}'; target=folder/f'{stem}.csv'
                save_csv(target,y,label);counts[label]+=1
                writer.writerow(dict(recording_id=stem,label=label,source='augmented_real',csv_path=target.relative_to(out).as_posix(),sample_rate_hz=FS,sample_count=len(y),recording_duration_s=(len(y)-1)/FS,split='train',parent_path=parent_rel,parent_sha256=p['sha'],parent_rate_assumed=args.assume_100hz,received_rate_hz=p['rate'],seed=args.seed,recording_seed=child_seed,**meta))
                if args.preview and not any(e[0]==label for e in examples) and not any(c[0]==profile for c in children) and len(children)<3: children.append((profile,y))
            if children: examples.append((label,p['x'],children))
    config=vars(args).copy();config.update(input_root=str(root),output_root=str(out),split_counts_originals=split_counts,sample_rate_hz=FS,noise_method=noise_method,idle_robust_spread=sigma.tolist(),max_added_noise_std=noise.tolist(),independent_originals=len(parents),generated_count=sum(counts.values()),timing_note='Nominal 100 Hz; no physical timing verification',augmentation_note='Original development recordings are split first; only training originals are augmented. Validation and test contain untouched originals.')
    (out/'augmentation_config.json').write_text(json.dumps(config,default=str,indent=2),encoding='utf-8')
    if args.preview: preview(out,examples)
    for label,count in counts.items(): print(f'{label}: {count} augmented recordings')
    print(f'Original recordings per split and class: {split_counts}')
    print(f'{len(parents)} original recordings; {sum(counts.values())} augmented training recordings. Output: {out}')
    print('Validation and test contain original recordings only; all augmented children remain in training.')

if __name__=='__main__': main()
