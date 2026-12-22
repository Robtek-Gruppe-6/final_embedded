import serial
import csv
import time
import argparse
from pathlib import Path
from datetime import datetime

PORT = "COM8"
BUARDRATE = 115200

DATASET_DIR = Path(__file__).resolve().parent.parent / "dataset"

parser = argparse.ArgumentParser(prog='collection', description='Collects data from UART and saves it to file with label')

parser.add_argument('--shape',
                    required = True,
                    choices = ["circle", "square", "triangle", "stroke", "idle"])

args = parser.parse_args()
shape = args.shape


# Dataset

save_dir = DATASET_DIR / shape
save_dir.mkdir(parents = True, exist_ok = True)

existing = list(save_dir.glob(f"{shape}_*.csv"))
recording_number = len(existing) + 1
filename = save_dir / f"{shape}_{recording_number:03d}.csv"

                    
# UART
ser = serial.Serial(PORT, BUARDRATE, timeout = 1)


print("\n-----------------------------")
print(f" Gesture: {shape.upper()}")
print(f" Saving: {filename}")
print("-----------------------------")

input("Press enter to record...")
print("Recording in 2")
time.sleep(1)
print("1")
time.sleep(1)

print("Draw shape. Press CTRL+C to stop.\n")

start_time = time.perf_counter()
sample_count = 0

try:
    with open(filename, "w", newline="") as file:

        writer = csv.writer(file)

        writer.writerow([
            "timestamp",
            "acc_x", "acc_y", "acc_z",
            "gyro_x", "gyro_y", "gyro_z",
            "label"
        ])

        while True:

            line = ser.readline().decode(
                "utf-8", errors="ignore"
            ).strip()

            if not line:
                continue

            try:
                values = [
                    float(x) for x in line.split(",")
                ]

                if len(values) != 6:
                    continue

                timestamp = time.perf_counter() - start_time

                writer.writerow([
                    timestamp,
                    *values,
                    shape
                ])

                sample_count += 1

            except ValueError:
                continue

except KeyboardInterrupt:
    print("\nRecording stopped.")

finally:
    ser.close()


duration = time.perf_counter() - start_time
print(f"\nSaved: {filename}")
print(f"Samples collected: {sample_count}")
print(f"Duration: {duration:.2f} seconds")


