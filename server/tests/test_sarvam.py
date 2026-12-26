import base64
import io
import json
import os
import unittest
from unittest.mock import patch

from chotu import sarvam


class SarvamTest(unittest.TestCase):
    def call(self, response, func, *args):
        with patch.dict(os.environ, {"SARVAM_API_KEY": "test-key"}), patch(
            "urllib.request.urlopen", return_value=io.BytesIO(json.dumps(response).encode())
        ) as urlopen:
            result = func(*args)
        request = urlopen.call_args.args[0]
        self.assertEqual(request.get_header("Api-subscription-key"), "test-key")
        return result, request

    def test_transcribe(self):
        result, request = self.call({"transcript": "मदद"}, sarvam.transcribe, b"RIFFdata")
        self.assertEqual(result, "मदद")
        self.assertIn(b"RIFFdata", request.data)
        self.assertIn(b"hi-IN", request.data)

    def test_speak(self):
        audio = base64.b64encode(b"wav").decode()
        result, request = self.call({"audios": [audio]}, sarvam.speak, "नमस्ते")
        self.assertEqual(result, b"wav")
        self.assertEqual(json.loads(request.data)["text"], "नमस्ते")

    def test_translate(self):
        result, _ = self.call({"translated_text": "help"}, sarvam.translate, "मदद", "hi-IN", "en-IN")
        self.assertEqual(result, "help")

    def test_missing_key(self):
        with patch.dict(os.environ, {}, clear=True), self.assertRaises(RuntimeError):
            sarvam.speak("नमस्ते")


if __name__ == "__main__":
    unittest.main()
