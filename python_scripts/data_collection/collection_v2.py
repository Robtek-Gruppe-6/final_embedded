"""Collect six comma-separated IMU values from UART; preserve the project CSV format.

Reception timestamps are NOT hardware acquisition timestamps. Quality checks
are preliminary diagnostics, not proof of uniform acquisition or no lost samples.
"""
import argparse
import csv
import math
import statistics
import time
from datetime import datetime
from pathlib import Path

PORT = "COM8"
BAUDRATE = 115200
SAMPLE_RATE_HZ = 100
BASE_DIR = Path(__file__).resolve().parent.parent
DATASET_DIR = BASE_DIR / "dataset"
SHAPES = ("circle", "square", "triangle", "stroke", "idle")
HEADER = ("timestamp", "acc_x", "acc_y", "acc_z",
          "gyro_x", "gyro_y", "gyro_z", "label")


def parse_line(line):
    """Reject malformed, incomplete or non-finite messages."""
    try:
        if not line.endswith(b"\n"):
            return None
        values = tuple(float(v) for v in line.decode("ascii").strip().split(","))
        if len(values) == 6 and all(math.isfinite(v) for v in values):
            return values
    except (UnicodeError, ValueError):
        pass
    return None


def synchronize(ser, clock=time.perf_counter):
    """Discard backlog and the first line (which may start mid-message)."""
    ser.reset_input_buffer()
    deadline = clock() + 2.0
    while clock() < deadline:
        if ser.readline().endswith(b"\n"):
            return
    raise RuntimeError("No complete UART line received after clearing the buffer.")


def capture(ser, duration=None, clock=time.perf_counter):
    """Read until Ctrl+C or a specified duration. Keep original PC times."""
    rows = []
    invalid = 0
    partial = False
    start = clock()
    try:
        while duration is None or clock() - start < duration:
            line = ser.readline()
            timestamp = clock() - start
            if duration is not None and timestamp >= duration:
                break
            if not line:
                continue
            # A timeout can return part of a line. Never parse its suffix alone.
            if partial:
                partial = not line.endswith(b"\n")
                continue
            if not line.endswith(b"\n"):
                invalid += 1
                partial = True
                continue
            values = parse_line(line)
            if values is None:
                invalid += 1
                continue
            rows.append((timestamp, *values))
    except KeyboardInterrupt:
        print("\nRecording stopped.")
    return rows, invalid


def analyze(rows, invalid):
    n = len(rows)
    t = [r[0] for r in rows]
    dt = [b-a for a,b in zip(t, t[1:])]
    duplicates = sum(a[1:] == b[1:] for a,b in zip(rows, rows[1:]))
    duplicate_pct = 100 * duplicates / (n-1) if n > 1 else 0.0
    span = t[-1]-t[0] if n > 1 else 0.0
    rate = (n-1)/span if span > 0 else 0.0
    tail = [v for v in t if v >= t[0]+0.5] if t else []
    tail_rate = (len(tail)-1)/(tail[-1]-tail[0]) if len(tail)>1 and tail[-1]>tail[0] else None
    short = sum(v < 0.001 for v in dt)
    gaps = sum(v > 0.030 for v in dt)
    print("\n--- Recording diagnostics ---")
    print(f"Samples received:             {n}")
    print(f"Reception time span:          {span:.3f} s")
    print(f"Average reception rate:       {rate:.2f} Hz (target: {SAMPLE_RATE_HZ})")
    if tail_rate is not None:
        print(f"Rate after first 0.5 s:       {tail_rate:.2f} Hz")
    if dt:
        print(f"Median reception interval:    {statistics.median(dt)*1000:.3f} ms")
        print(f"Longest reception interval:   {max(dt)*1000:.3f} ms")
    print(f"Intervals below 1 ms:         {short}")
    print(f"Intervals above 30 ms:        {gaps}")
    print(f"Identical consecutive rows:   {duplicates}/{max(n-1,0)} ({duplicate_pct:.1f}%)")
    print(f"Invalid/incomplete messages:  {invalid}")
    problems = []
    if n < 5:
        problems.append("Fewer than five valid measurements.")
    if not 90 <= rate <= 110:
        problems.append("Average reception rate outside 90-110 Hz.")
    if tail_rate is not None and not 90 <= tail_rate <= 110:
        problems.append("Reception rate after startup outside 90-110 Hz.")
    if any(v <= 0 for v in dt):
        problems.append("Non-increasing reception timestamps.")
    if duplicate_pct > 5.0:
        problems.append("More than 5% identical consecutive rows (investigate freshness).")
    if invalid:
        problems.append("Invalid/incomplete UART messages detected.")
    if short or gaps:
        print("NOTE: Short/long PC intervals can be caused by USB/OS buffering.")
    for p in problems:
        print(f"WARNING: {p}")
    print("These checks cannot establish the true IMU acquisition rate or detect all lost samples.")
    return problems


def save_recording(rows, shape, diagnostic, problems, root=DATASET_DIR):
    if not rows:
        return None
    if diagnostic or problems:
        folder = root / "acquisition_checks" / shape
        folder.mkdir(parents=True, exist_ok=True)
        stamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
        path = folder / f"{shape}_{stamp}.csv"
    else:
        folder = root / shape
        folder.mkdir(parents=True, exist_ok=True)
        existing = [int(p.stem.rsplit("_",1)[-1]) for p in folder.glob(f"{shape}_*.csv")
                    if p.stem.rsplit("_",1)[-1].isdigit()]
        path = folder / f"{shape}_{max(existing,default=0)+1:03d}.csv"
    # Exclusive creation prevents accidental overwrite.
    with path.open("x", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(HEADER)
        writer.writerows((*r, shape) for r in rows)
    return path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--shape", required=True, choices=SHAPES)
    parser.add_argument("--port", default=PORT)
    parser.add_argument("--duration", type=float, help="Automatically stop after this many seconds.")
    parser.add_argument("--diagnostic", action="store_true", help="Save outside the gesture dataset.")
    args = parser.parse_args()
    if args.duration is not None and (not math.isfinite(args.duration) or args.duration <= 0):
        parser.error("--duration must be a positive finite number")
    try:
        import serial
    except ImportError:
        parser.exit(1, "Missing pyserial. Install with: python -m pip install pyserial\n")
    print(f"Gesture: {args.shape.upper()} | Port: {args.port} | Target: {SAMPLE_RATE_HZ} Hz")
    try:
        with serial.Serial(args.port, BAUDRATE, timeout=0.25) as ser:
            input("Press Enter to record...")
            for i in (3,2,1):
                print(f"Recording in {i}", flush=True)
                time.sleep(1)
            print("Draw shape now. Press Ctrl+C to stop.", flush=True)
            synchronize(ser)
            rows, invalid = capture(ser, args.duration)
    except KeyboardInterrupt:
        print("Cancelled before recording.")
        return 1
    except (serial.SerialException, RuntimeError) as e:
        print(f"Acquisition failed: {e}")
        return 1
    problems = analyze(rows, invalid)
    path = save_recording(rows, args.shape, args.diagnostic, problems)
    if path is None:
        print("No valid measurements; no file saved.")
        return 1
    print(f"\nSaved: {path}")
    if args.diagnostic or problems:
        print("Saved separately from dataset class folders; not used by frequency analysis.")
    else:
        print("Preliminary checks passed. Verify hardware timing before analysis.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
