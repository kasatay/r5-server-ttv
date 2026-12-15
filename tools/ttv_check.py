"""Локальная сводка последнего запуска R5R. Python 3.10+, без сети."""
from pathlib import Path
import codecs
import re

ROOT = Path(__file__).resolve().parents[1]
PATTERNS = {
    "Устаревший граф holiday": rb"AI node graph[^\r\n]*mp_rr_desertlands_holiday\.ain[^\r\n]*out of date",
    "Ошибки компиляции сервера": rb"SERVER SCRIPT COMPILE ERROR",
    "Ошибки выполнения скрипта": rb"SCRIPT ERROR|SCRIPT RUNTIME ERROR",
    "Нет материала": rb"Material [^\r\n]*not found",
    "Ошибки загрузки уровня": rb"level not valid",
}


def summarize(root):
    scripts = root / "scripts/vscripts"
    lines = ["Проверка TTV v6. Локальные файлы и журналы"]
    markers = {
        "_gamemode_fsdm.nut": b"FS_ProbeCommand",
        "_fs_siege.nut": b"queen ? 3.10 : 1.75",
        "_fs_showroom.nut": b"FS_ShowPause",
        "_fs_spider_lab.nut": b"FS_SpiderLabTick",
    }
    for name, marker in markers.items():
        try:
            raw = (scripts / "gamemodes/fs_tdm" / name).read_bytes()
            raw.decode("utf-8")
            state = "обнаружен BOM" if raw.startswith(codecs.BOM_UTF8) else "UTF-8 без BOM"
            if marker not in raw:
                state += ", отсутствует признак v6"
        except (OSError, UnicodeError):
            state = "не удалось прочитать в UTF-8"
        lines.append(f"{name} — {state}")
    try:
        manifest = (scripts / "scripts.rson").read_text(encoding="utf-8-sig")
        entries = ["gamemodes/fs_tdm/" + name for name in markers]
        registered = all(manifest.count(entry) == 1 and
                         manifest.split(entry, 1)[0].rsplit("When:", 1)[-1].lstrip().startswith('"SERVER"')
                         for entry in entries)
        lines.append("Серверные модули в scripts.rson — " + ("все четыре" if registered else "проверь регистрацию"))
    except (OSError, UnicodeError):
        lines.append("Не удалось прочитать scripts.rson")
    graph = root / "maps/graphs/mp_rr_desertlands_holiday.ain"
    lines.append("Отдельный граф holiday в platform — " + ("есть" if graph.is_file() else "не найден, архивы не проверялись"))
    files = []
    for path in (root / "logs").glob("*/*"):
        try:
            if path.suffix.lower() in (".log", ".txt") and path.is_file() and not path.is_symlink():
                files.append((path.stat().st_mtime_ns, path))
        except OSError:
            continue
    if not files:
        return lines + ["В logs/<папка> журналы не найдены. Состояние навигации неизвестно."]
    latest = max(files)[1].parent
    counts = dict.fromkeys(PATTERNS, 0)
    locations = set()
    scanned = 0
    selected = [p for _, p in sorted(files, reverse=True) if p.parent == latest][:24]
    for path in selected:
        try:
            with path.open("rb") as stream:
                stream.seek(max(0, path.stat().st_size - 2**20))
                data = stream.read(2**20)
        except OSError:
            continue
        scanned += 1
        for match in re.finditer(rb"(_[a-z_]+\.nut)\s+line\s+\[(\d{1,6})\]", data, re.I):
            module = match[1].decode("ascii").lower()
            if module in markers and len(locations) < 20:
                locations.add((module, int(match[2])))
        for label, pattern in PATTERNS.items():
            counts[label] += len(re.findall(pattern, data, re.I))
    lines.append(f"Последняя активная папка. Прочитано {scanned} из {len(selected)} выбранных файлов, до 1 МиБ с конца каждого.")
    if scanned:
        lines.extend(f"{label} — {count}" for label, count in counts.items())
    for module, number in sorted(locations):
        lines.append(f"Упоминание в журнале — {module}, строка {number}")
    lines.append("Счётчики обозначают совпадения в доступных фрагментах. Ноль не исключает проблему.")
    return lines


if __name__ == "__main__":
    (ROOT / "ttv_local_check.txt").write_text("\n".join(summarize(ROOT)) + "\n", encoding="utf-8")
