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
    lines = ["Проверка TTV v5. Локальные файлы и журналы"]
    for name in ("_gamemode_fsdm.nut", "_fs_siege.nut"):
        try:
            raw = (scripts / "gamemodes/fs_tdm" / name).read_bytes()
            raw.decode("utf-8")
            state = "обнаружен BOM" if raw.startswith(codecs.BOM_UTF8) else "UTF-8 без BOM"
            if b"FS_SiegeStatus" not in raw:
                state += ", отсутствует признак v5"
        except (OSError, UnicodeError):
            state = "не удалось прочитать в UTF-8"
        lines.append(f"{name} — {state}")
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
        for label, pattern in PATTERNS.items():
            counts[label] += len(re.findall(pattern, data, re.I))
    lines.append(f"Последняя активная папка. Прочитано {scanned} из {len(selected)} выбранных файлов, до 1 МиБ с конца каждого.")
    if scanned:
        lines.extend(f"{label} — {count}" for label, count in counts.items())
    lines.append("Счётчики обозначают совпадения в доступных фрагментах. Ноль не исключает проблему.")
    return lines


if __name__ == "__main__":
    (ROOT / "ttv_local_check.txt").write_text("\n".join(summarize(ROOT)) + "\n", encoding="utf-8")
