"""Local TTV monitor. Python 3.10+, standard library only."""
import argparse
import collections
import dataclasses
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
import statistics
import time
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
REPORT = re.compile(r"\b(?:cheat(?:s|er|ers|ing)?|aimbots?|wallhack(?:s|ing)?|hack(?:er|ers|ing))\b", re.I)


def read_block(path):
    lines = path.read_text(encoding="utf-8-sig", errors="replace").splitlines()
    if len(lines) < 2:
        return
    marker, stamp, seq, rnd, size = lines[0].split("|")
    if marker != "BEGIN" or lines[-1] != "END|" + seq:
        return
    return int(stamp), int(seq), rnd, size, lines[1:-1]


@dataclasses.dataclass
class Session:
    joined: int
    sample: int
    mode: str = ""
    since: int = 0
    previous: str = ""
    ended: int = 0
    idle: int = 0
    known: bool = True
    alerted: bool = False
    observed: int = 0
    has_join: bool = False


class Monitor:
    def __init__(self, path, send):
        self.db = sqlite3.connect(path)
        self.db.executescript("""
        CREATE TABLE IF NOT EXISTS seen(id TEXT PRIMARY KEY, first INTEGER);
        CREATE TABLE IF NOT EXISTS visits(t INTEGER, config TEXT, round TEXT, mode TEXT,
            seconds INTEGER, idle INTEGER, starts_idle INTEGER, afk INTEGER);
        CREATE TABLE IF NOT EXISTS exits(t INTEGER, config TEXT, round TEXT, mode TEXT,
            elapsed INTEGER, previous TEXT, post INTEGER, duration INTEGER, idle INTEGER, complete INTEGER);
        CREATE TABLE IF NOT EXISTS processed(stamp INTEGER, seq INTEGER, PRIMARY KEY(stamp,seq));
        """)
        self.send = send
        self.chat = collections.deque()
        self.reports = {}
        self.names = {}
        self.live = {}
        self.previous_stamp = 0
        self.last_crowd = -1000

    def alert(self, stamp, reason):
        chat = [f"{time.strftime('%H:%M:%S', time.localtime(t))} {name}: {msg}"
                for t, name, msg in self.chat if 0 <= stamp - t <= 300]
        self.send({"time": stamp, "reason": reason, "chat": "\n".join(chat)})

    def start(self, uid, t, joined):
        key = hashlib.sha256(uid.encode()).hexdigest()
        inserted = self.db.execute("INSERT OR IGNORE INTO seen VALUES (?,?)", (key, t)).rowcount
        self.live[uid] = Session(t, t, known=not (joined and inserted), has_join=joined)

    def message(self, uid, t, name, msg):
        self.chat.append((t, name, msg))
        clean = msg.casefold()
        for nick in sorted(set(self.names.values()), key=len, reverse=True):
            if nick and REPORT.search(nick):
                clean = re.sub(r"(?<!\w)" + re.escape(nick.casefold()) + r"(?!\w)", " ", clean)
        if REPORT.search(clean):
            self.reports[uid] = t
            self.reports = {u: when for u, when in self.reports.items() if t - when <= 120}
            if len(self.reports) >= 4 and t - self.last_crowd >= 120:
                self.alert(t, "Четыре разных игрока запросили проверку за две минуты")
                self.last_crowd = t
                self.reports.clear()

    def block(self, data):
        stamp, seq, rnd, size, lines = data
        if not self.db.execute("INSERT OR IGNORE INTO processed VALUES (?,?)", (stamp, seq)).rowcount:
            self.db.commit()
            return
        if stamp - self.previous_stamp > 12 or stamp < self.previous_stamp:
            self.live.clear()
            self.names.clear()
        self.previous_stamp = stamp
        self.db.execute("DELETE FROM processed WHERE stamp < ?", (stamp - 120,))
        while self.chat and stamp - self.chat[0][0] > 305:
            self.chat.popleft()
        rows = [line.split("|") for line in lines]
        for row in rows:
            if len(row) == 8 and row[1] == "SAMPLE":
                self.names[row[2]] = row[-1]
        for row in rows:
            if len(row) < 4:
                continue
            t, kind, uid, *fields = row
            t = int(t)
            if kind == "CHAT" and len(fields) == 2:
                self.message(uid, t, *fields)
            elif kind == "JOIN":
                self.names[uid] = fields[0]
                self.start(uid, t, True)
            elif kind == "STREAK":
                self.alert(t, f"Проверить {fields[0]} — 20 убийств подряд в DM")
            elif kind == "SAMPLE" and len(fields) == 5:
                mode, idle, shots, hits, name = fields
                idle, shots, hits = map(int, (idle, shots, hits))
                if uid not in self.live:
                    self.start(uid, t, False)
                s = self.live[uid]
                dt = max(0, min(10, t - s.sample))
                if s.mode != mode:
                    s.previous, s.ended = s.mode, t
                    s.mode, s.since = mode, t if s.previous else s.joined
                if mode != "EXCLUDED":
                    s.observed += dt
                    self.db.execute("INSERT INTO visits VALUES (?,?,?,?,?,?,?,?)",
                                    (t, size, rnd, mode, dt, dt if idle >= 30 else 0,
                                     int(s.idle < 30 <= idle), int(s.idle < 120 <= idle)))
                s.sample, s.idle = t, idle
                if not s.known and not s.alerted and t - s.joined <= 300 and shots >= 120 and 0.6 * shots < hits <= shots:
                    self.alert(t, f"Проверить новичка {name}: {hits}/{shots} попаданий в выборке ({hits/shots:.1%})")
                    s.alerted = True
            elif kind == "LEAVE":
                self.names.pop(uid, None)
                s = self.live.pop(uid, None)
                if s and fields[0] != "EXCLUDED" and s.mode != "EXCLUDED":
                    elapsed = max(0, t - s.since) if fields[0] == s.mode else 0
                    prev, post = (s.previous, t - s.ended) if fields[0] == s.mode else (s.mode, 0)
                    self.db.execute("INSERT INTO exits VALUES (?,?,?,?,?,?,?,?,?,?)",
                                    (t, size, rnd, fields[0], elapsed, prev if post <= 120 else "",
                                     post if post <= 120 else None, t - s.joined, s.idle, int(s.has_join and s.observed > 0)))
        self.db.commit()

    def summary(self):
        for size, mode, seconds, idle, starts, afk in self.db.execute(
                "SELECT config,mode,sum(seconds),sum(idle),sum(starts_idle),sum(afk) FROM visits GROUP BY config,mode"):
            leaves = self.db.execute("SELECT count(*) FROM exits WHERE config=? AND mode=?", (size, mode)).fetchone()[0]
            post = self.db.execute("SELECT count(*) FROM exits WHERE config=? AND previous=?", (size, mode)).fetchone()[0]
            if seconds:
                print(f"размер={size} {mode} {seconds/60:.1f} игроко-минут | {leaves*6000/seconds:.2f} выходов на 100 минут | "
                      f"{post} выходов за 120 с после события | простой {idle/seconds:.1%} | {starts} долгих простоев | {afk} AFK")
        for size, rnd in self.db.execute("SELECT DISTINCT config,round FROM exits"):
            durations = [v for v, in self.db.execute(
                "SELECT duration FROM exits WHERE config=? AND round=? AND complete=1", (size, rnd))]
            if durations:
                print(f"размер={size} раунд={rnd} сессий={len(durations)} среднее={statistics.mean(durations):.1f} с "
                      f"медиана={statistics.median(durations):.1f} с", *[
                          f">{m} мин={sum(x > m*60 for x in durations)/len(durations):.1%}" for m in (5, 15, 30)])


def deliver(payload):
    print(payload["reason"], flush=True)
    url = os.getenv("TTV_MACRODROID_URL")
    if not url:
        return
    if not url.startswith("https://"):
        print("Для вебхука требуется HTTPS.")
        return
    request = urllib.request.Request(url, data=json.dumps(payload).encode(),
                                    headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=4) as response:
            print("Ответ вебхука", response.status)
    except OSError as error:
        print("Ошибка доставки вебхука", type(error).__name__)


def main():
    parser = argparse.ArgumentParser(description="Локальный монитор сервера TTV")
    parser.add_argument("--report", action="store_true", help="показать сводку и выйти")
    parser.add_argument("--feed", help="папка с данными сервера", type=Path, default=ROOT / "scripts" / "vscripts")
    parser.add_argument("--database", help="файл базы SQLite", type=Path, default=ROOT / "tools" / "ttv.sqlite")
    args = parser.parse_args()
    monitor = Monitor(args.database, deliver)
    if args.report:
        monitor.summary()
        return
    print("Жду данные /monitor в папке", args.feed, flush=True)
    while True:
        blocks = []
        for path in args.feed.glob("ttv_feed_*.txt"):
            try:
                block = read_block(path)
                if block and abs(time.time() - block[0]) < 30:
                    blocks.append(block)
            except (OSError, ValueError):
                continue  # Server may still be writing this slot.
        for block in sorted(blocks):
            if block[0] >= monitor.previous_stamp:
                monitor.block(block)
        time.sleep(1)


if __name__ == "__main__":
    main()
