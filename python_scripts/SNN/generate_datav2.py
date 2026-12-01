"""Synthetic IMU gesture recordings for the Embedded Systems mini project.

Units: seconds, m/s^2 (specific force), degrees/s (body angular velocity).
R maps sensor/body coordinates into world coordinates; world +Z is up.
This is a simplified simulator, not a substitute for real IMU recordings.
Variable-length button-triggered recordings with short randomized rest margins.
Dependencies: numpy, scipy. Run with --help for options.
"""
import argparse
import csv
from pathlib import Path

import numpy as np
from scipy.spatial.transform import Rotation

SHAPES = ("square", "triangle", "circle", "stroke", "idle")
SAMPLE_RATE_HZ = 100
G_WORLD = np.array([0.0, 0.0, -9.81])
BASE_DIR = Path(__file__).resolve().parent
CHANNELS = ("AX", "AY", "AZ", "GX", "GY", "GZ")


def smoothstep(u):
    """Quintic easing: zero velocity and acceleration at both ends."""
    u = np.clip(u, 0.0, 1.0)
    return u**3 * (10.0 - 15.0*u + 6.0*u*u)


def path_point(shape, progress, rng):
    """Return Nx3 local positions in metres, including a single traversal."""
    n = len(progress)
    if shape == "idle":
        return np.zeros((n, 3))

    amplitude = rng.uniform(0.05, 0.20)
    aspect = rng.uniform(0.85, 1.15)
    direction = rng.choice([-1, 1])
    if shape in ("square", "triangle"):
        vertices = np.array([[-1., -1.], [1., -1.], [1., 1.], [-1., 1.]]) if shape == "square" else np.array([[-1., -.75], [1., -.75], [0., 1.]])
        # Vary vertices slightly; start at a random vertex and choose direction.
        vertices += rng.normal(0, 0.035, vertices.shape)
        order = (rng.integers(len(vertices)) + direction*np.arange(len(vertices))) % len(vertices)
        vertices = vertices[order]
        # Ease along each edge (slowing at corners); no wrap of the recording.
        edge_time = progress * len(vertices)
        edge = np.minimum(edge_time.astype(int), len(vertices)-1)
        fraction = smoothstep(edge_time-edge)[:, None]
        xy = vertices[edge] + fraction*(vertices[(edge+1)%len(vertices)]-vertices[edge])
    elif shape == "circle":
        phase = rng.uniform(0, 2*np.pi)
        angle = phase + direction*2*np.pi*smoothstep(progress)
        xy = np.column_stack((np.cos(angle), np.sin(angle)))
    else:  # one straight-line stroke, not an out-and-back movement
        xy = np.column_stack((direction*(2*smoothstep(progress)-1), np.zeros(n)))

    xy[:, 1] *= aspect
    # Non-straight gestures may deviate slightly out of the drawing plane.
    depth = rng.uniform(0.0, 0.08)*np.sin(2*np.pi*smoothstep(progress)) if shape != "stroke" else np.zeros(n)
    local = amplitude*np.column_stack((xy, depth))
    return local-local[0]


def body_angular_velocity(orientation, dt):
    """Angular velocity expressed in the body frame, in deg/s.

    Centered relative rotations for interior samples, one-sided at boundaries.
    Euler angle derivatives are deliberately NOT used as gyro channels.
    """
    forward = (orientation[:-1].inv()*orientation[1:]).as_rotvec()
    backward = (orientation[1:].inv()*orientation[:-1]).as_rotvec()
    omega = np.empty((len(orientation), 3))
    omega[0] = forward[0]/dt
    omega[-1] = -backward[-1]/dt
    omega[1:-1] = (forward[1:]-backward[:-1])/(2*dt)
    return np.rad2deg(omega)


def generate_sample(shape, rng, args):
    dt = 1.0/SAMPLE_RATE_HZ
    # Draw the same duration distribution for every class, including idle,
    # so recording length alone does not identify idle examples.
    def draw_steps(lo, hi):
        return int(rng.integers(round(lo*SAMPLE_RATE_HZ),
                                round(hi*SAMPLE_RATE_HZ)+1))

    active = draw_steps(args.gesture_min, args.gesture_max)
    pre = draw_steps(args.idle_min, args.idle_max)
    post = draw_steps(args.idle_min, args.idle_max)
    n = pre + active + post
    t = np.arange(n)*dt
    if shape == "idle":
        start, end = None, None
        progress = np.zeros(n)
    else:
        start, end = pre*dt, (pre+active)*dt
        progress = np.clip((np.arange(n)-pre)/active, 0, 1)

    # Draw in a nominal vertical X-Z world plane, with random in-plane angle
    # and modest plane tilt. This is independent of the sensor orientation.
    plane = (Rotation.from_euler("z", rng.uniform(-180, 180), degrees=True)
             * Rotation.from_euler("xy", [rng.uniform(65, 115), rng.uniform(-15, 15)], degrees=True)
             * Rotation.from_euler("z", rng.uniform(-180, 180), degrees=True))
    position = plane.apply(path_point(shape, progress, rng))

    # Small hand tremor, present also in idle recordings. Model positionc", first
    # so acceleration follows from the actual simulated motion.
    tremor_phase = rng.uniform(0, 2*np.pi, 3)
    tremor_freq = rng.uniform(3, 7, 3)
    position += rng.uniform(0.00003, 0.00012, 3)*np.sin(2*np.pi*t[:, None]*tremor_freq+tremor_phase)
    velocity = np.gradient(position, dt, axis=0, edge_order=2)
    acceleration_world = np.gradient(velocity, dt, axis=0, edge_order=2)

    # Nominal sensor +Y points upward, as in the example real recording.
    # R is body-to-world. Add variation between recordings and time-varying
    # wrist motion during a gesture (independent of the drawing trajectory).
    base = (Rotation.from_euler("z", rng.uniform(-180, 180), degrees=True)
            * Rotation.from_euler("x", 90, degrees=True)
            * Rotation.from_euler("xyz", rng.uniform(-25, 25, 3), degrees=True))
    s = smoothstep(progress)
    envelope = np.sin(np.pi*s)**2
    phases = rng.uniform(0, 2*np.pi, 3)
    # Rotation-vector perturbations in the sensor's nominal local frame.
    wrist = np.deg2rad(rng.uniform(3, 18, 3))*envelope[:, None]*np.sin(2*np.pi*s[:, None]+phases)
    wrist += np.deg2rad(rng.uniform(0.02, 0.06, 3))*np.sin(2*np.pi*t[:, None]*rng.uniform(3, 7, 3)+rng.uniform(0, 2*np.pi, 3))
    orientation = base*Rotation.from_rotvec(wrist)

    # An accelerometer measures specific force, not world acceleration:
    # f_body = R^T (a_world - g_world).
    acc = orientation.inv().apply(acceleration_world-G_WORLD)
    gyro = body_angular_velocity(orientation, dt)

    # Constant per-recording bias plus independent white sensor noise.
    acc += rng.normal(0, args.accel_bias, 3) + rng.normal(0, args.noise, (n, 3))
    gyro += rng.normal(0, args.gyro_bias, 3) + rng.normal(0, args.gyro_noise, (n, 3))
    readings = np.column_stack((acc, gyro))
    return t, readings, start, end


def save_csv(path, t, readings, label):
    with path.open("w", encoding="utf-8", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(("Sample", "Time_s", *CHANNELS, "Label"))
        for i, (time, row) in enumerate(zip(t, readings), start=1):
            writer.writerow((i, f"{time:.6f}", *(f"{value:.3f}" for value in row), label))


def save_txt(path, readings):
    """Write labeled AX, AY, AZ, GX, GY, GZ values."""
    with path.open("w", encoding="utf-8") as file:
        file.write(f"# Synthetic IMU sample: AX AY AZ (m/s^2), GX GY GZ (deg/s); {SAMPLE_RATE_HZ} Hz\n")
        for row in readings:
            file.write("  ".join(f"{ch}={value:.3f}" for ch, value in zip(CHANNELS, row))+"\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument(
        "--output",
        type=Path,
        default=BASE_DIR/"dataset"/"synthetic_txt",
        help="output directory (default: dataset/synthetic_txt)",
    )
    parser.add_argument("--samples", type=int, default=1000, help="recordings per class")
    parser.add_argument("--seed", type=int, default=42, help="random seed for reproducibility")
    parser.add_argument("--gesture-min", type=float, default=0.7, help="minimum active gesture duration in seconds")
    parser.add_argument("--gesture-max", type=float, default=1.8, help="maximum active gesture duration in seconds")
    parser.add_argument("--idle-min", type=float, default=0.05, help="minimum pre/post gesture rest in seconds")
    parser.add_argument("--idle-max", type=float, default=0.15, help="maximum pre/post gesture rest in seconds")
    parser.add_argument("--noise", "--accel-noise", dest="noise", type=float, default=0.08, help="accelerometer white noise std [m/s^2]")
    parser.add_argument("--gyro-noise", type=float, default=1.0, help="gyroscope white noise std [deg/s]")
    parser.add_argument("--accel-bias", type=float, default=0.08, help="accelerometer bias std [m/s^2]")
    parser.add_argument("--gyro-bias", type=float, default=0.5, help="gyroscope bias std [deg/s]")
    parser.add_argument(
        "--format",
        choices=("csv", "txt", "both"),
        default="txt",
        help="output format (default: labeled TXT)",
    )
    args = parser.parse_args()
    numeric = [args.gesture_min, args.gesture_max, args.idle_min, args.idle_max,
               args.noise, args.gyro_noise, args.accel_bias, args.gyro_bias]
    if not np.all(np.isfinite(numeric)) or args.samples < 1 or args.seed < 0 or min(args.noise, args.gyro_noise, args.accel_bias, args.gyro_bias) < 0:
        parser.error("Use finite values, positive sample count, and nonnegative seed/noise/bias.")
    if args.gesture_min < 3/SAMPLE_RATE_HZ or args.gesture_max < args.gesture_min:
        parser.error("Gesture duration must span at least 3 sample intervals and limits must be ordered.")
    if args.idle_min < 2/SAMPLE_RATE_HZ or args.idle_max < args.idle_min:
        parser.error("Idle margins must span at least 2 sample intervals and limits must be ordered.")
    if not args.output.is_absolute():
        args.output = BASE_DIR/args.output
    if args.output.exists() and (not args.output.is_dir() or any(args.output.iterdir())):
        parser.error("Output must be new or empty; choose another --output to avoid overwriting data.")

    args.output.mkdir(parents=True, exist_ok=True)
    master_rng = np.random.default_rng(args.seed)
    lengths = []
    with (args.output/"manifest.csv").open("w", encoding="utf-8", newline="") as f:
        fields = ("recording_id", "label", "source", "csv_path", "txt_path", "sample_rate_hz", "sample_count",
                  "recording_duration_s", "gesture_start_s", "gesture_end_s", "gesture_duration_s", "seed", "recording_seed",
                  "accel_noise_std", "gyro_noise_std", "accel_bias_std", "gyro_bias_std",
                  "gesture_min_s", "gesture_max_s", "idle_min_s", "idle_max_s",
                  "idle_before_s", "idle_after_s")
        writer = csv.DictWriter(f, fieldnames=fields)
        writer.writeheader()
        for shape in SHAPES:
            folder = args.output/shape
            folder.mkdir()
            for index in range(args.samples):
                recording_seed = int(master_rng.integers(0, 2**63-1))
                rng = np.random.default_rng(recording_seed)
                t, readings, start, end = generate_sample(shape, rng, args)
                lengths.append(len(t))
                stem = f"{shape}_{index:04d}"
                csv_path = folder/f"{stem}.csv"
                txt_path = folder/f"{stem}.txt"
                if args.format in ("csv", "both"):
                    save_csv(csv_path, t, readings, shape)
                if args.format in ("txt", "both"):
                    save_txt(txt_path, readings)
                writer.writerow(dict(recording_id=stem, label=shape, source="synthetic",
                    csv_path=csv_path.relative_to(args.output).as_posix() if args.format != "txt" else "",
                    txt_path=txt_path.relative_to(args.output).as_posix() if args.format != "csv" else "",
                    sample_rate_hz=SAMPLE_RATE_HZ, sample_count=len(t), recording_duration_s=len(t)/SAMPLE_RATE_HZ,
                    gesture_start_s=f"{start:.6f}" if start is not None else "",
                    gesture_end_s=f"{end:.6f}" if end is not None else "",
                    gesture_duration_s=f"{end-start:.6f}" if start is not None else "",
                    seed=args.seed, recording_seed=recording_seed, accel_noise_std=args.noise,
                    gyro_noise_std=args.gyro_noise, accel_bias_std=args.accel_bias, gyro_bias_std=args.gyro_bias,
                    gesture_min_s=args.gesture_min, gesture_max_s=args.gesture_max,
                    idle_min_s=args.idle_min, idle_max_s=args.idle_max,
                    idle_before_s=f"{start:.6f}" if start is not None else "",
                    idle_after_s=f"{len(t)/SAMPLE_RATE_HZ-end:.6f}" if end is not None else ""))
            print(f"{shape}: {args.samples} recordings generated.")
    print(f"Done: {args.samples*len(SHAPES)} recordings, {min(lengths)}–{max(lengths)} samples per recording, at {SAMPLE_RATE_HZ} Hz.")
    print(f"Output: {args.output.resolve()}")
    print("Manifest contains recording-level labels and motion timing; do not use them as model inputs.")


if __name__ == "__main__":
    main()
