import argparse
import csv
import queue
import threading
import time
import tkinter as tk
from pathlib import Path
from tkinter import messagebox

import serial

PORT = "COM3"
BAUDRATE = 115200
DATASET_DIR = Path(__file__).resolve().parent.parent / "dataset"
SHAPES = ["circle", "square", "triangle", "stroke", "idle"]

parser = argparse.ArgumentParser(
    prog="data_recorder_buttons",
    description="Record UART data using a single Start/Stop button.",
)
parser.add_argument("--shape", required=True, choices=SHAPES)
args = parser.parse_args()
shape = args.shape

commands = queue.Queue()
statuses = queue.Queue()
recording_active = False


def next_filename():
    save_dir = DATASET_DIR / shape
    save_dir.mkdir(parents=True, exist_ok=True)

    recording_number = 1
    while True:
        filename = save_dir / f"{shape}_{recording_number:03d}.csv"
        if not filename.exists():
            return filename
        recording_number += 1


root = tk.Tk()
root.title("UART Data Recorder")
root.resizable(False, False)

try:
    ser = serial.Serial(PORT, BAUDRATE, timeout=0.1)
except serial.SerialException as error:
    root.withdraw()
    messagebox.showerror("UART connection failed", str(error))
    root.destroy()
    raise SystemExit(1) from error


def record_from_serial():
    output_file = None
    writer = None
    filename = None
    start_time = None
    sample_count = 0

    def finish_recording():
        nonlocal output_file, writer, filename, start_time, sample_count
        if output_file is None:
            return

        duration = time.perf_counter() - start_time
        output_file.close()
        statuses.put(
            ("stopped", (filename, sample_count, duration))
        )
        output_file = None
        writer = None
        filename = None
        start_time = None
        sample_count = 0

    try:
        while True:
            try:
                command = commands.get_nowait()
            except queue.Empty:
                command = None

            if command == "shutdown":
                finish_recording()
                break
            if command == "stop":
                finish_recording()
            elif command == "start" and writer is None:
                ser.reset_input_buffer()
                filename = next_filename()
                output_file = filename.open("w", newline="", encoding="utf-8")
                writer = csv.writer(output_file)
                writer.writerow(
                    [
                        "timestamp",
                        "acc_x",
                        "acc_y",
                        "acc_z",
                        "gyro_x",
                        "gyro_y",
                        "gyro_z",
                        "label",
                    ]
                )
                start_time = time.perf_counter()
                sample_count = 0
                statuses.put(("recording", filename))

            line = ser.readline().decode("utf-8", errors="ignore").strip()
            if not line or writer is None:
                continue

            try:
                values = [float(value) for value in line.split(",")]
            except ValueError:
                continue

            if len(values) != 6:
                continue

            timestamp = time.perf_counter() - start_time
            writer.writerow([timestamp, *values, shape])
            sample_count += 1
    except (OSError, serial.SerialException, csv.Error) as error:
        statuses.put(("error", str(error)))
    finally:
        if output_file is not None:
            output_file.close()
        ser.close()


def toggle_recording():
    toggle_button.config(state=tk.DISABLED)
    if recording_active:
        commands.put("stop")
        status_text.set("Stopping recording...")
    else:
        commands.put("start")
        status_text.set("Starting recording...")


def poll_status():
    global recording_active

    while True:
        try:
            status, details = statuses.get_nowait()
        except queue.Empty:
            break

        if status == "recording":
            recording_active = True
            status_text.set(f"Recording to {details}")
            toggle_button.config(text="Stop recording", state=tk.NORMAL)
        elif status == "stopped":
            filename, sample_count, duration = details
            recording_active = False
            status_text.set(
                f"Saved {filename} ({sample_count} samples, {duration:.2f} s)"
            )
            toggle_button.config(text="Start recording", state=tk.NORMAL)
        elif status == "error":
            messagebox.showerror("Recording failed", details)
            root.destroy()
            return

    root.after(100, poll_status)


def close_window():
    toggle_button.config(state=tk.DISABLED)
    commands.put("shutdown")
    worker.join()
    root.destroy()


tk.Label(root, text=f"Gesture: {shape.upper()}", font=("Segoe UI", 14)).pack(
    padx=20, pady=(18, 8)
)
status_text = tk.StringVar(value=f"Ready on {PORT}")
tk.Label(root, textvariable=status_text, wraplength=420).pack(
    padx=20, pady=8
)

toggle_button = tk.Button(
    root, text="Start recording", command=toggle_recording, width=22
)
toggle_button.pack(padx=20, pady=(8, 20))

worker = threading.Thread(target=record_from_serial, daemon=False)
worker.start()
root.protocol("WM_DELETE_WINDOW", close_window)
root.after(100, poll_status)
root.mainloop()
