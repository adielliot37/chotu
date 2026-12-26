# Server

Python 3.10+, standard library only.

- `chotu/router.py`: Hindi text to intent (help, call, medicine)
- `chotu/sarvam.py`: Saaras STT, Bulbul TTS, Mayura translate

Set `SARVAM_API_KEY` in the environment before calling Sarvam. The tests do not need it.

```
cd server
python -m unittest discover
```

The Sarvam tests use mocked responses. The clients have not been run against the live API yet.
