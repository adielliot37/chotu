"""Hindi voice in, Hindi voice out: Saaras STT, intent router, Bulbul TTS.

python voice_loop.py                 Bulbul speaks a test question, Saaras hears it
python voice_loop.py question.wav    use your own recording
python voice_loop.py --text "..."    skip Saaras and start from text

Without SARVAM_API_KEY it runs in mock mode: fixed text in, a beep out.
"""

import argparse
import os
import sys
import urllib.error
from pathlib import Path

from chotu.replies import reply
from chotu.router import route
from chotu.sarvam import speak, transcribe
from demo_tts import save_beep

QUESTION = "छोटू, मेरी दवाई कब लेनी है?"

# Made up family for the demo.
FAMILY = {
    "contacts": [
        {"name": "राहुल", "aliases": ["rahul"]},
        {"name": "सुनीता", "aliases": ["sunita", "बेटी"]},
    ],
    "medicines": [
        {"name": "बीपी की गोली", "aliases": ["बीपी"], "time": "सुबह आठ बजे"},
        {"name": "कैल्शियम", "aliases": [], "time": "रात आठ बजे"},
    ],
}


def hear(args, live):
    if args.text:
        return args.text
    if not live:
        return QUESTION
    if args.wav:
        return transcribe(Path(args.wav).read_bytes())
    question = speak(QUESTION)
    Path("chotu_question.wav").write_bytes(question)
    return transcribe(question)


def run(args):
    live = bool(os.environ.get("SARVAM_API_KEY"))
    if live:
        print("LIVE: using Sarvam")
    else:
        print("MOCK MODE: SARVAM_API_KEY is not set. Sarvam is not used.")
        if args.wav:
            print(f"{args.wav} is ignored in mock mode")

    text = hear(args, live)
    intent = route(text, FAMILY)
    answer = reply(intent, FAMILY)
    print(f"Heard:  {text}")
    print(f"Intent: {intent.name} {intent.action} {', '.join(intent.matches)}")
    print(f"Reply:  {answer}")

    if live:
        path = "chotu_reply.wav"
        Path(path).write_bytes(speak(answer))
    else:
        path = "chotu_mock.wav"
        save_beep(path)
    print(f"Saved {path}")


def main():
    # Windows terminals may not default to UTF-8.
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("wav", nargs="?")
    parser.add_argument("--text")
    try:
        run(parser.parse_args())
    except urllib.error.HTTPError as error:
        raise SystemExit(f"Sarvam error {error.code}: {error.read().decode()}")


if __name__ == "__main__":
    main()
