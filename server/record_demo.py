"""Records a video of the voice loop with sound. Windows only, needs ffmpeg.

python record_demo.py                all arguments are passed to voice_loop.py
python record_demo.py question.wav

Runs voice_loop.py first, then shows its real output in a window, in time
with the audio. Only that window is captured, not the desktop.
Saves demo-real.mp4 in the repo root.
"""

import ctypes
import math
import os
import subprocess
import sys
import tempfile
import time
import tkinter as tk
import wave
from pathlib import Path

SERVER = Path(__file__).resolve().parent
OUTPUT = SERVER.parent / "demo-real.mp4"
TITLE = "Chotu Demo"
MIN_SECONDS = 15


def run_loop(args):
    result = subprocess.run(
        [sys.executable, "voice_loop.py", *args],
        cwd=SERVER, capture_output=True, text=True, encoding="utf-8",
    )
    if result.returncode != 0:
        raise SystemExit(f"voice_loop.py failed:\n{result.stdout}{result.stderr}")
    return result.stdout.splitlines()


def seconds(path):
    with wave.open(str(path)) as f:
        return f.getnframes() / f.getframerate()


def question_audio(args):
    """The question as a wav, or None when there was no spoken question."""
    if not os.environ.get("SARVAM_API_KEY") or "--text" in args:
        return None
    # Relative paths work because voice_loop.py runs in the server folder.
    return SERVER / (args[0] if args else "chotu_question.wav")


def plan(lines, args):
    """Returns timed text, timed audio and the total length, in seconds."""
    command = " ".join(["python voice_loop.py", *args])
    text = [(0.5, f"> {command}\n"), (2, lines[0])]
    audio = []
    at = 3

    question = question_audio(args)
    if question:
        text.append((at, "\nPlaying the question"))
        audio.append((at, question))
        at += seconds(question) + 0.5

    for line in lines[1:]:
        text.append((at, f"\n{line}"))
        at += 0.7

    live = bool(os.environ.get("SARVAM_API_KEY"))
    reply = SERVER / ("chotu_reply.wav" if live else "chotu_mock.wav")
    text.append((at, "\nPlaying the reply" if live else "\nPlaying a beep, not Sarvam"))
    audio.append((at, reply))
    at += seconds(reply) + 1.5
    return text, audio, max(at, MIN_SECONDS)


def record_window(text, length, screen):
    """Shows the text while ffmpeg records the window."""
    ctypes.windll.user32.SetProcessDPIAware()
    root = tk.Tk()
    root.title(TITLE)
    root.geometry("1200x700+80+60")
    root.configure(bg="black")
    root.attributes("-topmost", True)
    label = tk.Label(
        root, bg="black", fg="white", font=("Nirmala UI", 20),
        justify="left", anchor="nw", wraplength=1120,
    )
    label.pack(fill="both", expand=True, padx=40, pady=40)
    root.update()

    recorder = subprocess.Popen([
        "ffmpeg", "-y", "-loglevel", "error", "-f", "gdigrab", "-framerate", "15",
        "-i", f"title={TITLE}", "-t", str(length + 1),
        "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", "-c:v", "libx264", "-pix_fmt", "yuv420p",
        str(screen),
    ], stdin=subprocess.DEVNULL)
    launched = time.time()

    # Give ffmpeg a second to start before anything happens.
    for at, line in text:
        root.after(int((at + 1) * 1000), lambda line=line: label.config(text=f"{label['text']}{line}\n"))

    def tick():
        if recorder.poll() is not None:
            root.destroy()
            return
        t = time.time() - launched
        x = root.winfo_rootx() + 600 + int(300 * math.sin(t * 0.8))
        y = root.winfo_rooty() + 560 + int(60 * math.sin(t * 1.3))
        ctypes.windll.user32.SetCursorPos(x, y)
        root.after(30, tick)

    tick()
    root.mainloop()
    if recorder.returncode != 0:
        raise SystemExit("Screen recording failed")


def add_audio(screen, audio):
    inputs, filters, names = [], [], []
    for i, (at, path) in enumerate(audio, start=1):
        inputs += ["-i", str(path)]
        filters.append(f"[{i}:a]adelay={int((at + 1) * 1000)}:all=1[a{i}]")
        names.append(f"[a{i}]")
    filters.append(f"{''.join(names)}amix=inputs={len(audio)}:normalize=0,apad[out]")
    subprocess.run([
        "ffmpeg", "-y", "-loglevel", "error", "-i", str(screen), *inputs,
        "-filter_complex", ";".join(filters), "-map", "0:v", "-map", "[out]",
        "-c:v", "copy", "-c:a", "aac", "-shortest", str(OUTPUT),
    ], check=True)


def main():
    args = sys.argv[1:]
    lines = run_loop(args)
    text, audio, length = plan(lines, args)
    with tempfile.TemporaryDirectory() as temp:
        screen = Path(temp) / "screen.mp4"
        record_window(text, length, screen)
        add_audio(screen, audio)

    print(f"{lines[0]}\nSaved {OUTPUT}")
    subprocess.run([
        "ffprobe", "-v", "error", "-show_entries", "format=duration,size:stream=codec_type,codec_name",
        "-of", "default=noprint_wrappers=1", str(OUTPUT),
    ], check=True)


if __name__ == "__main__":
    main()
