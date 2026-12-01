import argparse
import math
import random
from pathlib import Path

SHAPES = ("square", "triangle", "circle", "stroke")
SAMPLE_RATE_HZ = 1000
DURATION_S = 1.0
POINTS_PER_SAMPLE = int(SAMPLE_RATE_HZ * DURATION_S)


def polygon_point(u, vertices):
    """Move smoothly around a closed polygon; u is in [0, 1)."""
    position = u * len(vertices)
    edge = int(position)
    fraction = position - edge
    eased = fraction * fraction * (3 - 2 * fraction)

    start = vertices[edge]
    end = vertices[(edge + 1) % len(vertices)]
    return (
        start[0] + (end[0] - start[0]) * eased,
        start[1] + (end[1] - start[1]) * eased,
    )


def path_point(shape, u):
    angle = 2 * math.pi * u

    if shape == "square":
        x, y = polygon_point(
            u, [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        )
    elif shape == "triangle":
        x, y = polygon_point(u, [(-1, -0.75), (1, -0.75), (0, 1)])
    elif shape == "circle":
        x, y = math.cos(angle), math.sin(angle)
    else:  # stroke
        x, y = math.cos(angle), 0.0

    z = 0.0 if shape == "stroke" else 0.12 * math.sin(2 * angle)
    return x, y, z


def rotate(vector, rx, ry, rz):
    x, y, z = vector

    # Rotate around X, then Y, then Z.
    y, z = y * math.cos(rx) - z * math.sin(rx), y * math.sin(rx) + z * math.cos(rx)
    x, z = x * math.cos(ry) + z * math.sin(ry), -x * math.sin(ry) + z * math.cos(ry)
    x, y = x * math.cos(rz) - y * math.sin(rz), x * math.sin(rz) + y * math.cos(rz)

    return x, y, z


def generate_sample(shape, rng, noise):
    points = POINTS_PER_SAMPLE
    dt = 1.0 / SAMPLE_RATE_HZ
    amplitude = rng.uniform(0.05, 0.20)
    phase = rng.random()

    angles = [rng.uniform(0, 2 * math.pi) for _ in range(3)]
    positions = []
    for i in range(points):
        u = (i / points + phase) % 1.0
        positions.append(tuple(amplitude * value for value in path_point(shape, u)))

    rows = []
    for i, position in enumerate(positions):
        previous = positions[(i - 1) % points]
        following = positions[(i + 1) % points]
        acceleration = tuple(
            (following[axis] - 2 * position[axis] + previous[axis]) / (dt * dt)
            for axis in range(3)
        )
        ax, ay, az = rotate(acceleration, *angles)

        readings = (
            ax + rng.gauss(0, noise),
            ay + rng.gauss(0, noise),
            az + 9.81 + rng.gauss(0, noise),
        )
        rows.append((*readings, *angles))

    return rows


def main():
    parser = argparse.ArgumentParser(description="Generate synthetic 3-axis IMU samples.")
    parser.add_argument("--output", type=Path, default=Path("dataset"))
    parser.add_argument("--samples", type=int, default=100, help="samples per shape")
    parser.add_argument("--noise", type=float, default=0.08, help="noise standard deviation in m/s^2")
    parser.add_argument("--seed", type=int, default=None)
    args = parser.parse_args()

    if args.samples < 1 or args.noise < 0:
        parser.error("samples must be positive and noise non-negative")

    rng = random.Random(args.seed)
    for shape in SHAPES:
        folder = args.output / shape
        folder.mkdir(parents=True, exist_ok=True)

        for sample_index in range(args.samples):
            rows = generate_sample(shape, rng, args.noise)
            file_path = folder / f"{shape}_{sample_index:04d}.txt"
            with file_path.open("w", encoding="utf-8") as file:
                file.write("# IMU sample: AX AY AZ GX GY GZ\n")
                for ax, ay, az, gx, gy, gz in rows:
                    file.write(
                        f"AX={ax:.3f}  AY={ay:.3f}  AZ={az:.3f}  "
                        f"GX={gx:.3f}  GY={gy:.3f}  GZ={gz:.3f}\n"
                    )


if __name__ == "__main__":
    main()