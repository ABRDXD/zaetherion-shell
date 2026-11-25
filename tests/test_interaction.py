"""The interaction checklist's checkable items (AGENTS.md, docs/UI_CRAFT.md): every custom control names itself."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
CONTROL = re.compile(r"^(\s*)AbstractButton\s*\{", re.M)


def blocks(text):
    """Each AbstractButton's own text, from its opening brace to the brace that closes it."""
    for match in CONTROL.finditer(text):
        depth, i = 0, match.end() - 1
        while i < len(text):
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            if depth == 0:
                break
            i += 1
        yield text.count("\n", 0, match.start()) + 1, text[match.end():i]


class Interaction(unittest.TestCase):
    def test_custom_controls_say_what_they_are(self):
        missing = [f"{qml.relative_to(ROOT)}:{line}" for qml in sorted((ROOT / "view").rglob("*.qml"))
                   for line, body in blocks(qml.read_text()) if "Accessible.name" not in body]
        self.assertEqual(missing, [], "give each AbstractButton an Accessible.name")

    def test_the_check_sees_a_missing_name(self):
        sample = "Item {\n    AbstractButton {\n        onClicked: x()\n    }\n    AbstractButton {\n        Accessible.name: \"Go\"\n    }\n}\n"
        self.assertEqual([("Accessible.name" in body) for _, body in blocks(sample)], [False, True])


if __name__ == "__main__":
    unittest.main()
