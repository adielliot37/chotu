import unittest

from chotu.replies import reply
from chotu.router import route

FAMILY = {
    "contacts": [{"name": "राहुल"}, {"name": "सुनीता"}],
    "medicines": [
        {"name": "बीपी की गोली", "aliases": ["बीपी"], "time": "सुबह आठ बजे"},
        {"name": "कैल्शियम", "time": "रात आठ बजे"},
    ],
}

CASES = [
    ("मदद करो", "मैंने सुन लिया, आपको मदद चाहिए।"),
    ("राहुल को फोन करो", "ठीक है, राहुल को फोन करना है।"),
    ("फोन करो", "किसको फोन करना है?"),
    ("राहुल और सुनीता को फोन करो", "राहुल या सुनीता, किसको फोन करना है?"),
    ("दवाई कब लेनी है", "बीपी की गोली, सुबह आठ बजे। कैल्शियम, रात आठ बजे।"),
    ("बीपी की गोली कब लेनी है", "बीपी की गोली, सुबह आठ बजे।"),
    ("मैंने दवाई ले ली", "ठीक है, आपने बताया कि दवाई ले ली।"),
    ("क्या मैंने दवाई ली", "मेरे पास इसका रिकॉर्ड नहीं है। दोबारा लेने से पहले घर वालों से पूछ लीजिए।"),
    ("आज मौसम कैसा है", "माफ़ कीजिए, मैं समझा नहीं। फिर से बोलिए।"),
]


class RepliesTest(unittest.TestCase):
    def test_cases(self):
        for text, expected in CASES:
            with self.subTest(text=text):
                self.assertEqual(reply(route(text, FAMILY), FAMILY), expected)

    def test_no_medicines(self):
        self.assertEqual(reply(route("दवाई कब लेनी है", {}), {}), "अभी कोई दवाई लिखी नहीं है।")


if __name__ == "__main__":
    unittest.main()
