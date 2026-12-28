# Server

Python 3.10+, standard library only.

- `chotu/router.py`: Hindi text to intent (help, call, medicine)
- `chotu/replies.py`: Hindi reply for each intent
- `chotu/sarvam.py`: Saaras STT, Bulbul TTS, Mayura translate

Set `SARVAM_API_KEY` in the environment before calling Sarvam. The tests do not need it.

```
cd server
python -m unittest discover
```

## Voice demo

Saves one Hindi line from Bulbul as a wav. In PowerShell:

```
cd server
$env:SARVAM_API_KEY = "your key"
python demo_tts.py
start chotu_demo.wav
```

With no key it runs in mock mode and saves a beep as `chotu_mock.wav`.

## Full voice loop

Hindi question to Saaras, then the intent router, then a Hindi reply from Bulbul:

```
python voice_loop.py
start chotu_reply.wav
```

With no file, Bulbul speaks a test question and Saaras transcribes it, so no mic is needed. Pass a wav to use your own voice, or `--text "राहुल को फोन करो"` to skip Saaras. With no key it runs in mock mode.

Replies only confirm what was heard. Calls, alerts and the dose log are not connected.

## Talk to it on a Mac

Needs ffmpeg and a MacBook Air, the mic name is set in the script. Put `SARVAM_API_KEY=your key` in `.env` in the repo root, then:

```
./talk.sh
```

Speak after the beep. It records 6 seconds and plays the reply.

## Record a demo video

Windows, needs ffmpeg. Do not move the mouse while it runs:

```
python record_demo.py
```

Runs the voice loop, then records its output with the audio, 15 seconds or longer. Saves `demo-real.mp4` in the repo root. With no key the video says mock mode and plays a beep.

## Testing note

The Sarvam tests use mocked responses. Saaras, Bulbul and Mayura were also run by hand against the live API on 28 Dec 2026, using speech made by Bulbul. Saaras and Bulbul were then tested with one real speaker through `talk.sh`, four lines, all heard correctly.
