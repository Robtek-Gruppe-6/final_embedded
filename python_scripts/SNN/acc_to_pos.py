import argparse
from pathlib import Path

import numpy as np
from scipy.spatial.transform import Rotation

SAMPLE_RATE_HZ = 100
GRAVITY_M_S2 = 9.81
GRAVITY_WORLD = np.array([0.0, 0.0, -GRAVITY_M_S2])
WORLD_UP = np.array([0.0, 0.0, 1.0])
IMU_FIELDS = ("TIME", "AX", "AY", "AZ", "GX", "GY", "GZ", "LABEL")
BASE_DIR = Path("/home/zenith/Documents/University/7.Semester/EMS/Exercises/Final/final_embedded/final_embedded/python_scripts/dataset")


def read_imu_file(path: Path) -> tuple[np.ndarray, np.ndarray]:
    accelerometer = []
    gyroscope = []

    with path.open(encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue

            fields = line.split(",")
            if len(fields) != len(IMU_FIELDS):
                raise ValueError(
                    f"{path}:{line_number}: expected labeled "
                    f"{', '.join(IMU_FIELDS)} values"
                )

            values_by_name = {}
            try:
                for field in fields:
                    name, separator, value = field.partition("=")
                    if (
                        not separator
                        or name not in IMU_FIELDS
                        or name in values_by_name
                    ):
                        raise ValueError("invalid or duplicate IMU field")
                    values_by_name[name] = float(value)

                if set(values_by_name) != set(IMU_FIELDS):
                    raise ValueError("missing IMU field")
                values = [values_by_name[name] for name in IMU_FIELDS]
            except ValueError as exc:
                raise ValueError(
                    f"{path}:{line_number}: invalid IMU row: {exc}"
                ) from exc

            if not np.isfinite(values).all():
                raise ValueError(f"{path}:{line_number}: IMU values must be finite")

            accelerometer.append(values[:3])
            gyroscope.append(values[3:])

    if len(accelerometer) < 3:
        raise ValueError(f"{path}: expected at least 3 IMU samples")

    return (
        np.asarray(accelerometer, dtype=np.float64),
        np.asarray(gyroscope, dtype=np.float64),
    )


def estimate_orientation_and_acceleration(
    accelerometer: np.ndarray,
    gyroscope: np.ndarray,
    sample_rate_hz: int,
    rest_samples: int,
) -> np.ndarray:
    """Estimate world-frame linear acceleration from body-frame IMU readings."""
    count = len(accelerometer)
    if len(gyroscope) != count:
        raise ValueError("accelerometer and gyroscope sample counts differ")
    if rest_samples < 1 or 2 * rest_samples >= count:
        raise ValueError(
            f"rest samples must be positive and less than half the recording "
            f"length ({count})"
        )

    dt = 1.0 / sample_rate_hz
    initial_specific_force = accelerometer[:rest_samples].mean(axis=0)
    force_magnitude = np.linalg.norm(initial_specific_force)
    if force_magnitude < 1e-6:
        raise ValueError("initial rest samples do not provide a usable gravity direction")

    # At rest, specific force points opposite gravity. This determines tilt;
    # absolute yaw cannot be recovered from accelerometer and gyro alone.
    initial_orientation, _ = Rotation.align_vectors(
        WORLD_UP[None, :],
        (initial_specific_force / force_magnitude)[None, :],
    )
    gyro_bias = gyroscope[:rest_samples].mean(axis=0)
    gyro_rad_s = np.deg2rad(gyroscope - gyro_bias)

    orientations = [initial_orientation]
    for index in range(count - 1):
        mean_rate = (gyro_rad_s[index] + gyro_rad_s[index + 1]) * 0.5
        delta = Rotation.from_rotvec(mean_rate * dt)
        orientations.append(orientations[-1] * delta)

    orientation_series = Rotation.from_quat(
        np.asarray([orientation.as_quat() for orientation in orientations])
    )
    acceleration_world = (
        orientation_series.apply(accelerometer) + GRAVITY_WORLD
    )

    # The recording begins and ends at rest; use those margins to reduce
    # residual accelerometer bias and orientation-integration drift.
    start_bias = acceleration_world[:rest_samples].mean(axis=0)
    end_bias = acceleration_world[-rest_samples:].mean(axis=0)
    drift = np.linspace(start_bias, end_bias, count)
    return acceleration_world - drift


def integrate_acceleration(
    acceleration: np.ndarray, sample_rate_hz: int
) -> np.ndarray:
    """Integrate a rest-to-rest recording, constraining its final velocity to zero."""
    dt = 1.0 / sample_rate_hz
    duration = (len(acceleration) - 1) * dt
    velocity = np.zeros_like(acceleration)
    velocity[1:] = np.cumsum(
        (acceleration[:-1] + acceleration[1:]) * (0.5 * dt),
        axis=0,
    )

    # Remove constant residual acceleration that would leave nonzero final
    # velocity despite the recording ending at rest.
    acceleration = acceleration - velocity[-1] / duration
    velocity[1:] = np.cumsum(
        (acceleration[:-1] + acceleration[1:]) * (0.5 * dt),
        axis=0,
    )

    positions = np.zeros_like(acceleration)
    positions[1:] = np.cumsum(
        (velocity[:-1] + velocity[1:]) * (0.5 * dt),
        axis=0,
    )
    return positions


def convert_file(
    input_path: Path,
    output_path: Path,
    sample_rate_hz: int,
    rest_samples: int,
) -> None:
    accelerometer, gyroscope = read_imu_file(input_path)
    acceleration = estimate_orientation_and_acceleration(
        accelerometer,
        gyroscope,
        sample_rate_hz,
        rest_samples,
    )
    positions = integrate_acceleration(acceleration, sample_rate_hz)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8") as file:
        file.write("# time_s x_m y_m z_m\n")
        for index, (x, y, z) in enumerate(positions):
            file.write(
                f"{index / sample_rate_hz:.6f} {x:.6f} {y:.6f} {z:.6f}\n"
            )


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Convert labeled body-frame IMU recordings to Cartesian positions."
    )
    parser.add_argument(
        "--input-dir",
        type=Path,
        default=BASE_DIR / "augmented_development_v3" / "stroke",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=BASE_DIR / "dataset" / "augmented_development_v3" / "positions",
    )
    parser.add_argument(
        "--sample-rate",
        type=int,
        default=SAMPLE_RATE_HZ,
        help="IMU sample rate in Hz (new generator default: 100)",
    )
    parser.add_argument(
        "--rest-samples",
        type=int,
        default=5,
        help="stationary samples at both recording ends for calibration",
    )
    args = parser.parse_args()

    if args.sample_rate < 1:
        parser.error("--sample-rate must be positive")
    if args.rest_samples < 1:
        parser.error("--rest-samples must be positive")
    if not args.input_dir.is_dir():
        parser.error(f"input directory does not exist: {args.input_dir}")

    files = sorted(args.input_dir.rglob("*.csv"))
    if not files:
        parser.error(f"no CSV files found in {args.input_dir}")

    for input_path in files:
        relative_path = input_path.relative_to(args.input_dir)
        output_path = args.output_dir / relative_path
        convert_file(
            input_path,
            output_path,
            args.sample_rate,
            args.rest_samples,
        )

    print(f"Converted {len(files)} recordings to {args.output_dir}")
    print(
        "Gravity was removed using initial rest alignment and integrated gyro rates; "
        "absolute yaw remains unknown."
    )


if __name__ == "__main__":
    main()
