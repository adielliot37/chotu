"""Rule-based intent router for Hindi speech, in Devanagari or Roman script."""

import re
import unicodedata
from dataclasses import dataclass, field

HELP = "help"
CALL = "call"
MEDICINE = "medicine"
UNKNOWN = "unknown"

HELP_PHRASES = [
    "मदद", "बचाओ", "बचा लो", "हेल्प", "एसओएस", "इमरजेंसी", "एंबुलेंस", "एम्बुलेंस",
    "गिर गया", "गिर गई", "गिर गयी", "गिर पड़ा", "गिर पड़ी",
    "सीने में दर्द", "छाती में दर्द", "सांस नहीं", "तबीयत खराब", "तबियत खराब",
    "madad", "bachao", "bacha lo", "help", "sos", "emergency", "ambulance",
    "gir gaya", "gir gayi", "gir gai", "seene mein dard", "chhati mein dard",
    "saans nahi", "tabiyat kharab",
]
CALL_PHRASES = [
    "फोन", "कॉल", "काल", "बात करा", "बात कराओ", "बात करवा", "बात करवाओ",
    "बात करनी", "बात करना", "बुलाओ", "बुला दो",
    "phone", "fon", "call", "baat kara", "baat karao", "baat karwa",
    "baat karwao", "baat karni", "baat karna", "bulao", "bula do",
]
MEDICINE_PHRASES = [
    "दवा", "दवाई", "दवाइयां", "दवाएं", "गोली", "गोलियां", "टैबलेट",
    "dawa", "dawai", "dava", "davai", "goli", "tablet", "medicine",
]
TAKEN_PHRASES = ["ले ली", "ले लिया", "खा ली", "खा लिया", "le li", "le liya", "kha li", "kha liya"]
PAST_PHRASES = TAKEN_PHRASES + ["ली", "खाई", "खायी", "li", "khayi", "khai"]
DOUBT_PHRASES = [
    "क्या", "कब", "कौन", "नहीं", "ना", "न",
    "kya", "kab", "kaun", "nahi", "nahin", "na",
]


@dataclass
class Intent:
    name: str
    action: str = ""
    # Matched contact or medicine names from the family setup.
    matches: list[str] = field(default_factory=list)


def normalize(text):
    # NFD splits off the nukta, so फ़ोन and फोन compare equal.
    text = unicodedata.normalize("NFD", text).replace("\u093c", "").replace("ँ", "ं")
    text = re.sub(r"[।॥,.?!'\"…:;\-]", " ", text.casefold())
    return " ".join(text.split())


def has_any(text, phrases):
    return any(f" {normalize(p)} " in f" {text} " for p in phrases)


def find_names(text, entries):
    return [e["name"] for e in entries if has_any(text, [e["name"], *e.get("aliases", [])])]


def route(raw, family):
    """family: {"contacts": [{name, aliases}], "medicines": [{name, aliases}]}"""
    text = normalize(raw)

    # Help always wins: a false alarm is better than a missed one.
    if has_any(text, HELP_PHRASES):
        return Intent(HELP, "alert")

    if has_any(text, CALL_PHRASES):
        contacts = find_names(text, family.get("contacts", []))
        return Intent(CALL, "dial" if len(contacts) == 1 else "ask_who", contacts)

    medicines = find_names(text, family.get("medicines", []))
    if medicines or has_any(text, MEDICINE_PHRASES):
        doubt = "?" in raw or has_any(text, DOUBT_PHRASES)
        # Log a dose only on a clear statement. Anything unsure becomes a check.
        if has_any(text, TAKEN_PHRASES) and not doubt:
            return Intent(MEDICINE, "log_taken", medicines)
        if has_any(text, PAST_PHRASES):
            return Intent(MEDICINE, "check_taken", medicines)
        return Intent(MEDICINE, "schedule", medicines)

    return Intent(UNKNOWN)
