"""Every feature row the games tag can turn off must declare games.

Scans the catalogs SettingsFeatureRegistry, QoL modules, the Toggles page,
overlay presets, and search providers. A row with no games field fails.
List both shipped games, then remove a name when that row must not run there:

    games = { "retail", "forever" }
"""
from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
MODULE_GAMES = re.compile(r"(?m)^\s*games\s*=\s*\{")
TOGGLE_ROW = re.compile(r"\{\s*id\s*=\s*\"")
CVAR_ROW = re.compile(r"\{\s*cat\s*=\s*\"")
PRESET_ID = re.compile(r"(?m)^(?P<indent>\s*)id\s*=\s*\"[^\"]+\",\s*$")
HINT = 'Add games = { "retail", "forever" } and remove a name if it does not run on that game.'


def rel(path: pathlib.Path) -> str:
    return path.relative_to(ROOT).as_posix()


def check_modules() -> list[str]:
    errors = []
    root = ROOT / "OneWoW_QoL" / "Modules" / "external"
    for path in sorted(root.glob("*/module.lua")):
        lines = path.read_text(encoding="utf-8").splitlines()
        if not MODULE_GAMES.search("\n".join(lines)):
            errors.append(f"{rel(path)}: module has no games tag. {HINT}")
        for n, line in enumerate(lines, 1):
            if TOGGLE_ROW.search(line) and "games" not in line:
                errors.append(f"{rel(path)}:{n}: toggle has no games tag. {HINT}")
    return errors


def check_cvars() -> list[str]:
    path = ROOT / "OneWoW_QoL" / "UI" / "t-toggles.lua"
    errors = []
    for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if CVAR_ROW.search(line) and "games" not in line:
            errors.append(f"{rel(path)}:{n}: toggle row has no games tag. {HINT}")
    return errors


def check_registers() -> list[str]:
    errors = []
    files = [
        ROOT / "OneWoW_QoL" / "Tooltips" / "tooltips.lua",
        ROOT / "OneWoW_QoL" / "Features" / "overlays.lua",
        ROOT / "OneWoW_QoL" / "Features" / "toastalerts.lua",
    ]
    for path in files:
        lines = path.read_text(encoding="utf-8").splitlines()
        i = 0
        while i < len(lines):
            line = lines[i]
            if "reg:Register(" not in line:
                i += 1
                continue
            chunk = [line]
            start = i + 1
            if "})" not in line:
                i += 1
                while i < len(lines):
                    chunk.append(lines[i])
                    if lines[i].strip() == "})":
                        break
                    i += 1
            if "games" not in "\n".join(chunk):
                errors.append(f"{rel(path)}:{start}: feature has no games tag. {HINT}")
            i += 1
    return errors


def check_presets() -> list[str]:
    path = ROOT / "OneWoW" / "Services" / "Overlays2" / "definitions.lua"
    text = path.read_text(encoding="utf-8")
    start = text.find("local PRESETS = {")
    end = text.find("local PRESETS_BY_ID")
    body = text[start:end]
    errors = []
    # Line numbers are relative to the whole file.
    base = text[:start].count("\n")
    body_lines = body.splitlines()
    for offset, line in enumerate(body_lines):
        if PRESET_ID.match(line):
            nxt = body_lines[offset + 1] if offset + 1 < len(body_lines) else ""
            if "games" not in nxt:
                errors.append(
                    f"{rel(path)}:{base + offset + 1}: overlay preset has no games tag. {HINT}"
                )
    return errors


def check_providers() -> list[str]:
    errors = []
    root = ROOT / "OneWoW" / "Search" / "Providers"
    for path in sorted(root.glob("*.lua")):
        text = path.read_text(encoding="utf-8")
        marker = "RegisterProvider({"
        at = text.find(marker)
        if at < 0:
            continue
        rows = text.find("rows =", at)
        chunk = text[at:rows if rows > at else at + len(marker)]
        if "games" not in chunk:
            line = text[:at].count("\n") + 1
            errors.append(f"{rel(path)}:{line}: search source has no games tag. {HINT}")
    return errors


def main() -> int:
    errors = []
    errors.extend(check_modules())
    errors.extend(check_cvars())
    errors.extend(check_registers())
    errors.extend(check_presets())
    errors.extend(check_providers())
    if errors:
        print("Feature games check failed:")
        print("\n".join(f"- {e}" for e in errors))
        return 1
    print("Feature games check passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
