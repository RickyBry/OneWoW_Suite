"""Refresh DevTool's bundled copy of the OneWoW GUI.

Dev Tools is the only addon that runs without OneWoW installed. This script
is how its GUI ships: the copy under Bundled/ must match OneWoW/GUI so
standalone Dev Tools still loads. Do not hand-edit Bundled/. Every other
OneWoW addon requires OneWoW and does not get its own GUI.

Run this before a DevTool release, and after a GUI change Dev Tools calls.
Skipping it leaves the previous copy in place. DevTool still loads on that
older GUI until this is run.

From the DevTool folder:
    python refresh_bundled_gui.py
"""

from __future__ import annotations

import os
import shutil
from pathlib import Path

DEVTOOL = Path(__file__).resolve().parent
ONEWOW = DEVTOOL.parent / "OneWoW"
BUNDLED = DEVTOOL / "Bundled"
BEGIN = "# BEGIN BUNDLED GUI (refresh_bundled_gui.py)"
END = "# END BUNDLED GUI"
GUARD = (
    "-- Bundled copy. Skipped when OneWoW already loaded this GUI.\n"
    "if OneWoW_GUI and OneWoW_GUI._fromSuite then return end\n\n"
)
MEDIA_FROM = "Interface\\\\AddOns\\\\OneWoW\\\\Media\\\\"
MEDIA_TO = "Interface\\\\AddOns\\\\OneWoW_Utility_DevTool\\\\Bundled\\\\Media\\\\"


def toc_entries(toc_text: str) -> list[str]:
    entries = []
    for raw in toc_text.splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        line = line.split(" [", 1)[0].strip().replace("/", "\\")
        entries.append(line)
    return entries


def wanted(entries: list[str]) -> list[str]:
    locales = [e for e in entries if e.startswith("Locales\\")]
    # The editor needs Core's presets, catalog and services, not available
    # in standalone Dev Tools. Only its reusable GUI dependencies ship here.
    gui = [
        e for e in entries if e.startswith("GUI\\") and e.endswith(".lua")
        and not e.startswith("GUI\\IconDesigner") and e != "GUI\\IconPickerDialog.lua"
    ]
    return locales + gui + ["Core\\CopyPaste.lua"]


def convert_lua(rel: str, text: str) -> str:
    if rel.startswith("Locales\\"):
        text = text.replace("ns.Locale:", "OneWoW.Locale:")
        text = text.replace(
            'OneWoW.Locale:Register(ADDON_NAME,',
            'OneWoW.Locale:Register("OneWoW",',
        )
        kept = []
        for line in text.splitlines(keepends=True):
            if line.startswith("ns.L ") or line.startswith("ns.Locales "):
                continue
            kept.append(line)
        text = "".join(kept)
    if rel == "Core\\CopyPaste.lua":
        text = text.replace("ns.CopyPaste", "OneWoW.CopyPaste")
    if rel == "GUI\\Constants.lua":
        text = text.replace(MEDIA_FROM, MEDIA_TO)
    if not text.startswith("-- Bundled copy."):
        text = GUARD + text
    return text.replace("\r\n", "\n").replace("\r", "\n").rstrip("\n") + "\n"


def refresh_toc(toc_path: Path, rel_files: list[str]) -> None:
    text = toc_path.read_text(encoding="utf-8")
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    start = text.find(BEGIN)
    stop = text.find(END)
    if start < 0 or stop < 0 or stop < start:
        raise SystemExit(f"{toc_path.name} is missing the bundled GUI markers")
    block = [BEGIN, "Bundled\\StandIn.lua"]
    for rel in rel_files:
        bundled = "Bundled\\" + rel
        block.append(bundled)
    block.append(END)
    new = text[:start] + "\n".join(block) + text[stop + len(END):]
    toc_path.write_text(new, encoding="utf-8", newline="\n")


def main() -> None:
    toc = ONEWOW / "OneWoW.toc"
    if not toc.is_file():
        raise SystemExit(f"OneWoW toc not found next to DevTool: {toc}")

    entries = wanted(toc_entries(toc.read_text(encoding="utf-8")))
    if not entries:
        raise SystemExit("No GUI or locale files found in OneWoW.toc")

    gui_dir = BUNDLED / "GUI"
    locale_dir = BUNDLED / "Locales"
    if gui_dir.exists():
        shutil.rmtree(gui_dir)
    if locale_dir.exists():
        shutil.rmtree(locale_dir)

    for rel in entries:
        src = ONEWOW / rel.replace("\\", "/")
        if not src.is_file():
            raise SystemExit(f"Missing {src}")
        dest = BUNDLED / rel.replace("\\", "/")
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(convert_lua(rel, src.read_text(encoding="utf-8")), encoding="utf-8", newline="\n")

    media_dest = BUNDLED / "Media"

    def unlock_and_retry(func, path, _exc):
        os.chmod(path, 0o700)
        func(path)

    if media_dest.exists():
        shutil.rmtree(media_dest, onexc=unlock_and_retry)
    shutil.copytree(ONEWOW / "Media", media_dest)

    for toc_name in ("OneWoW_Utility_DevTool.toc", "OneWoW_Utility_DevTool_Forever.toc"):
        refresh_toc(DEVTOOL / toc_name, entries)

    print(f"Bundled {len(entries)} Lua files and Media into {BUNDLED}")


if __name__ == "__main__":
    main()
