import argparse
from pathlib import Path

import matplotlib.pyplot as plt

SHAPES = ("square", "triangle", "circle", "stroke")
DEFAULT_COORDS_DIR = Path("dataset_coords_v2")


def read_coordinates(path: Path) -> tuple[list[float], list[float], list[float]]:
    x_values = []
    y_values = []
    z_values = []

    with path.open(encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):
            line = line.strip()
            if not line or line.startswith("#"):
                continue

            fields = line.split()
            if len(fields) != 4:
                raise ValueError(
                    f"{path}:{line_number}: expected time, x, y, z; "
                    f"found {len(fields)} values"
                )

            try:
                _, x, y, z = map(float, fields)
            except ValueError as exc:
                raise ValueError(
                    f"{path}:{line_number}: expected numeric values"
                ) from exc

            x_values.append(x)
            y_values.append(y)
            z_values.append(z)

    if not x_values:
        raise ValueError(f"No coordinate rows found in {path}")

    return x_values, y_values, z_values


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Plot one Cartesian coordinate sample in 3D."
    )
    parser.add_argument(
        "--coords-dir",
        type=Path,
        default=DEFAULT_COORDS_DIR,
        help="directory containing the generated coordinate folders",
    )
    parser.add_argument(
        "--shape",
        choices=SHAPES,
        default="circle",
        help="shape folder and filename prefix to plot",
    )
    parser.add_argument(
        "--sample",
        type=int,
        default=0,
        help="sample number, e.g. 0 selects circle_0000.txt",
    )
    args = parser.parse_args()

    if args.sample < 0:
        parser.error("--sample must be non-negative")

    input_path = args.coords_dir / args.shape / f"{args.shape}_{args.sample:04d}.txt"
    if not input_path.is_file():
        parser.error(f"coordinate file not found: {input_path}")

    x_values, y_values, z_values = read_coordinates(input_path)

    figure = plt.figure()
    axes = figure.add_subplot(111, projection="3d")
    axes.plot(x_values, y_values, z_values, label="Trajectory")
    axes.scatter(
        x_values[0], y_values[0], z_values[0], color="green", label="Start"
    )
    axes.scatter(
        x_values[-1], y_values[-1], z_values[-1], color="red", label="End"
    )
    axes.set_title(input_path.stem)
    axes.set_xlabel("X (m)")
    axes.set_ylabel("Y (m)")
    axes.set_zlabel("Z (m)")
    axes.legend()

    ranges = [
        max(values) - min(values)
        for values in (x_values, y_values, z_values)
    ]
    max_range = max(ranges) or 1.0
    axes.set_box_aspect(tuple(value or max_range * 0.02 for value in ranges))

    plt.show()


if __name__ == "__main__":
    main()
