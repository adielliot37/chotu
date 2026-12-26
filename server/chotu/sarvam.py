"""Sarvam clients: Saaras STT, Bulbul TTS, Mayura translate.

Model and field names are not yet checked against the live API.
"""

import base64
import json
import os
import urllib.request
import uuid

BASE_URL = "https://api.sarvam.ai"


def _post(path, body, content_type):
    key = os.environ.get("SARVAM_API_KEY")
    if not key:
        raise RuntimeError("SARVAM_API_KEY is not set")
    request = urllib.request.Request(
        BASE_URL + path,
        data=body,
        headers={"api-subscription-key": key, "Content-Type": content_type},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def _post_json(path, payload):
    return _post(path, json.dumps(payload).encode(), "application/json")


def transcribe(wav, language="hi-IN"):
    """WAV bytes to text."""
    boundary = uuid.uuid4().hex
    fields = {"model": "saaras:v3", "mode": "transcribe", "language_code": language}
    head = "".join(
        f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'
        for k, v in fields.items()
    )
    head += (
        f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="audio.wav"\r\n'
        "Content-Type: audio/wav\r\n\r\n"
    )
    body = head.encode() + wav + f"\r\n--{boundary}--\r\n".encode()
    return _post("/speech-to-text", body, f"multipart/form-data; boundary={boundary}")["transcript"]


def speak(text, language="hi-IN", pace=0.85):
    """Text to WAV bytes, slightly slow for seniors."""
    payload = {
        "text": text,
        "target_language_code": language,
        "model": "bulbul:v3",
        "pace": pace,
    }
    return base64.b64decode(_post_json("/text-to-speech", payload)["audios"][0])


def translate(text, source, target):
    payload = {
        "input": text,
        "source_language_code": source,
        "target_language_code": target,
        "model": "mayura:v1",
    }
    return _post_json("/translate", payload)["translated_text"]
