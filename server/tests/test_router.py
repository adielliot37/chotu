import unittest

from chotu.router import route

FAMILY = {
    "contacts": [
        {"name": "राहुल", "aliases": ["rahul"]},
        {"name": "सुनीता", "aliases": ["sunita", "बेटी", "beti"]},
    ],
    "medicines": [{"name": "बीपी की गोली", "aliases": ["bp ki goli", "बीपी"]}],
}

CASES = [
    # help
    ("मदद करो", "help", "alert", []),
    ("छोटू, बचाओ!", "help", "alert", []),
    ("मैं गिर गई हूँ", "help", "alert", []),
    ("मैं गिर पड़ा", "help", "alert", []),
    ("मुझे साँस नहीं आ रही", "help", "alert", []),
    ("chotu madad chahiye", "help", "alert", []),
    ("राहुल को फोन करो, मदद चाहिए", "help", "alert", []),
    ("दवाई खाकर तबीयत ख़राब है", "help", "alert", []),
    # call
    ("राहुल को फ़ोन लगाओ", "call", "dial", ["राहुल"]),
    ("राहुल को फोन लगाओ।", "call", "dial", ["राहुल"]),
    ("बेटी से बात कराओ", "call", "dial", ["सुनीता"]),
    ("Rahul ko call karo", "call", "dial", ["राहुल"]),
    ("फोन लगाओ", "call", "ask_who", []),
    ("मोहन को फोन करो", "call", "ask_who", []),
    ("राहुल और सुनीता को फोन करो", "call", "ask_who", ["राहुल", "सुनीता"]),
    # medicine
    ("मेरी दवाई कब लेनी है", "medicine", "schedule", []),
    ("कौन सी गोली खानी है?", "medicine", "schedule", []),
    ("सिर दर्द की दवाई कौन सी है", "medicine", "schedule", []),
    ("बीपी की गोली कब लेनी है", "medicine", "schedule", ["बीपी की गोली"]),
    ("क्या मैंने दवाई ली", "medicine", "check_taken", []),
    ("मैंने दवाई ली", "medicine", "check_taken", []),
    ("मैंने दवाई ले ली या नहीं", "medicine", "check_taken", []),
    ("मैंने दवाई ले ली?", "medicine", "check_taken", []),
    ("मैंने दवाई नहीं ली", "medicine", "check_taken", []),
    ("मैंने बीपी की गोली खा ली", "medicine", "log_taken", ["बीपी की गोली"]),
    ("maine dawai le li", "medicine", "log_taken", []),
    # unknown
    ("राहुल अच्छा लड़का है", "unknown", "", []),
    ("आज मौसम कैसा है", "unknown", "", []),
    ("", "unknown", "", []),
]


class RouterTest(unittest.TestCase):
    def test_cases(self):
        for text, name, action, matches in CASES:
            with self.subTest(text=text):
                intent = route(text, FAMILY)
                self.assertEqual((intent.name, intent.action, intent.matches), (name, action, matches))


if __name__ == "__main__":
    unittest.main()
