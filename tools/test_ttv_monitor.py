import tempfile
import unittest
from pathlib import Path
from ttv_monitor import Monitor, read_block


class MonitorTest(unittest.TestCase):
    def setUp(self):
        self.alerts = []
        self.m = Monitor(":memory:", self.alerts.append)
        self.addCleanup(self.m.db.close)

    def push(self, t, *rows):
        self.m.block((t, t, "2", "6", [f"{t}|{row}" for row in rows]))

    def test_partial_and_complete(self):
        with tempfile.TemporaryDirectory() as folder:
            f = Path(folder) / "feed"
            f.write_text("BEGIN|110|2|1|6\n109|JOIN|a|Sam\nEND|1\n")
            self.assertIsNone(read_block(f))
            f.write_text("BEGIN|110|2|1|6\n109|JOIN|a|Sam\nEND|2\n")
            self.assertEqual(read_block(f), (110, 2, "1", "6", ["109|JOIN|a|Sam"]))

    def test_report_and_chat(self):
        self.push(1000, "CHAT|a|A|old")
        self.push(1301, "JOIN|a|Cheater", "CHAT|a|Cheater|hello",
                  "CHAT|b|B|CheatAbuser123", "CHAT|c|C|Cheater", "CHAT|d|D|cheating",
                  "CHAT|d|D|cheating", "CHAT|e|E|aimbot", "CHAT|f|F|hackers")
        self.assertFalse(self.alerts)
        self.push(1304, "CHAT|g|G|cheats!")
        self.assertEqual(len(self.alerts), 1)
        self.assertNotIn("old", self.alerts[0]["chat"])
        self.assertIn("hello", self.alerts[0]["chat"])

    def test_accuracy_first_visit_only(self):
        self.push(1000, "JOIN|aa|Sam", "SAMPLE|aa|DM|0|119|90|Sam")
        self.push(1003, "SAMPLE|aa|DM|0|120|72|Sam")
        self.assertFalse(self.alerts)
        self.push(1006, "SAMPLE|aa|DM|0|125|76|Sam")
        self.push(1009, "LEAVE|aa|DM", "JOIN|aa|Sam", "SAMPLE|aa|DM|0|130|120|Sam")
        self.assertEqual(len(self.alerts), 1)

    def test_retention_and_streak(self):
        self.push(1000, "JOIN|a|A", "SAMPLE|a|ZIP|0|0|0|A")
        self.push(1003, "SAMPLE|a|ZIP|30|0|0|A")
        self.push(1006, "SAMPLE|a|DM|120|0|0|A", "STREAK|a|A")
        self.push(1006, "SAMPLE|a|DM|120|0|0|A", "STREAK|a|A")
        self.push(1009, "LEAVE|a|DM")
        self.assertEqual(len(self.alerts), 1)
        self.assertEqual(self.m.db.execute("SELECT sum(seconds),sum(starts_idle),sum(afk) FROM visits").fetchone(), (6, 1, 1))
        self.assertEqual(self.m.db.execute("SELECT mode,previous,post,duration FROM exits").fetchone(), ("DM", "ZIP", 3, 9))


if __name__ == "__main__":
    unittest.main()
