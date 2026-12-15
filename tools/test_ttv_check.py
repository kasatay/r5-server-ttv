from pathlib import Path
import os
import tempfile
import unittest
from ttv_check import summarize


class LocalCheck(unittest.TestCase):
    def test_recent_only(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.assertIn("не найдены", summarize(root)[-1])
            for i in [1, 2]:
                path = root / "logs" / str(i) / "server.log"
                path.parent.mkdir(parents=True)
                path.write_bytes(b"SERVER SCRIPT COMPILE ERROR secret-name\n"
                                 b"AI node graph 'maps/graphs/mp_rr_desertlands_holiday.ain' is out of date\n")
                os.utime(path, (i, i))
            report = "\n".join(summarize(root))
            self.assertNotIn("secret-name", report)
            self.assertIn("граф holiday — 1", report)
            self.assertIn("компиляции сервера — 1", report)


class SiegeScripts(unittest.TestCase):
    def test_front_and_routes(self):
        path = Path(__file__).resolve().parents[1] / "scripts/vscripts/gamemodes/fs_tdm/_fs_siege.nut"
        script = path.read_text(encoding="utf-8")
        spawn = script.split("bool function SiegeSpawn(")[1].split("void function SiegeRelease(")[0]
        self.assertIn("slot.entry = SiegeNearest( pos, true, false )", spawn)
        self.assertIn("slot.onRoof = true", script)
        self.assertNotIn("slot.patrol", script)
        self.assertNotIn("wing", spawn)
        self.assertNotIn("sp.SetVelocity(", script)
        self.assertNotIn("sp.SetOrigin(", script)
        self.assertIn("siege.descended++", script)
