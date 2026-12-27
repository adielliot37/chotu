"""Hindi replies for each intent.

Calls, alerts and the dose log are not connected yet, so replies only
confirm what was heard. They must not claim that something was done.
"""

from chotu.router import CALL, HELP, MEDICINE


def reply(intent, family):
    if intent.name == HELP:
        return "मैंने सुन लिया, आपको मदद चाहिए।"

    if intent.name == CALL:
        if intent.action == "dial":
            return f"ठीक है, {intent.matches[0]} को फोन करना है।"
        if intent.matches:
            return f"{' या '.join(intent.matches)}, किसको फोन करना है?"
        return "किसको फोन करना है?"

    if intent.name == MEDICINE:
        if intent.action == "log_taken":
            return "ठीक है, आपने बताया कि दवाई ले ली।"
        if intent.action == "check_taken":
            return "मेरे पास इसका रिकॉर्ड नहीं है। दोबारा लेने से पहले घर वालों से पूछ लीजिए।"
        medicines = [
            m for m in family.get("medicines", [])
            if not intent.matches or m["name"] in intent.matches
        ]
        if not medicines:
            return "अभी कोई दवाई लिखी नहीं है।"
        return "। ".join(f"{m['name']}, {m['time']}" for m in medicines) + "।"

    return "माफ़ कीजिए, मैं समझा नहीं। फिर से बोलिए।"
