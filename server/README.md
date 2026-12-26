# Server

Python 3.10+, standard library only.

- `chotu/router.py`: Hindi text to intent (help, call, medicine)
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

## Testing note

The Sarvam tests use mocked responses. The clients have not been run against the live API yet.
