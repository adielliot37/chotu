"""Checkpoint 2 demo: Chotu says one Hindi line with Sarvam Bulbul.

Without SARVAM_API_KEY it runs in mock mode and saves a beep instead.
"""

import os
import urllib.error
import wave

from chotu.sarvam import speak

LINE = "नमस्ते दादी जी, मैं आपका छोटू। दवाई का समय हो गया है।"


def save_beep(path):
    rate = 8000
    period = rate // 400
    samples = (3000 if i % period < period // 2 else -3000 for i in range(rate))
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(rate)
        f.writeframes(b"".join(s.to_bytes(2, "little", signed=True) for s in samples))


def main():
    if os.environ.get("SARVAM_API_KEY"):
        path = "chotu_demo.wav"
        try:
            audio = speak(LINE)
        except urllib.error.HTTPError as error:
            raise SystemExit(f"Sarvam error {error.code}: {error.read().decode()}")
        with open(path, "wb") as f:
            f.write(audio)
        print("LIVE: voice from Sarvam Bulbul")
    else:
        path = "chotu_mock.wav"
        save_beep(path)
        print("MOCK MODE: SARVAM_API_KEY is not set. This is a beep, not Sarvam.")
    print(f"Saved {path}")
    print(f"Play it: start {path} (Windows) or afplay {path} (Mac)")


if __name__ == "__main__":
    main()
