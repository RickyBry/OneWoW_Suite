#!/usr/bin/env python3
"""Fail when addon Lua builds menus, popups, or Blizzard chrome outside OneWoW_GUI.

Banned outside OneWoW/GUI and DevTool Bundled/GUI:
  * StaticPopup_Show / StaticPopupDialogs (suite confirms)
  * UIDropDownMenu / EasyMenu / ToggleDropDownMenu
  * MenuUtil / MenuUtil. / MenuUtil.CreateContextMenu
  * Menu.ModifyMenu
  * rootDescription
  * ColorPickerFrame
  * Blizzard widget templates listed in TEMPLATES
  * BackdropTemplate, SetBackdrop, ApplyRoundChrome, and PaintRound*
    chrome. Window bars, panels, and list rows come from OneWoW_GUI.

Allowed:
  * OneWoW/GUI and OneWoW_Utility_DevTool/Bundled/GUI
  * StaticPopup_Hide (QoL hiding Blizzard's own popups)
  * Libs, Locales, CatDB data tables, DevTool LuaSyntax name lists

Usage:
    python .github/scripts/check_gui_bypass.py
    python .github/scripts/check_gui_bypass.py <file.lua> ...

Escape hatch: -- noqa: gui-bypass
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NOQA = re.compile(r"--\s*noqa:\s*gui-bypass\b")

ALLOW_PREFIXES = (
    "OneWoW/GUI/",
    "OneWoW_Utility_DevTool/Bundled/GUI/",
)
SKIP_PARTS = {"Libs", "Locales", ".git", "OneWoW_Bag2"}
SKIP_FILES = {
    "OneWoW_Utility_DevTool/Data/LuaSyntax.lua",
}

CALL_PATTERNS = (
    (re.compile(r"\bStaticPopup_Show\s*\("), "StaticPopup_Show"),
    (re.compile(r"\bStaticPopupDialogs\s*\["), "StaticPopupDialogs"),
    (re.compile(r"\bUIDropDownMenu\w*"), "UIDropDownMenu"),
    (re.compile(r"\bEasyMenu\b"), "EasyMenu"),
    (re.compile(r"\bToggleDropDownMenu\b"), "ToggleDropDownMenu"),
    (re.compile(r"\bMenuUtil\.CreateContextMenu\b"), "MenuUtil.CreateContextMenu"),
    (re.compile(r"\bMenuUtil\."), "MenuUtil."),
    (re.compile(r"\bMenuUtil\b"), "MenuUtil"),
    (re.compile(r"\bMenu\.ModifyMenu\b"), "Menu.ModifyMenu"),
    (re.compile(r"\brootDescription\b"), "rootDescription"),
    (re.compile(r"\bColorPickerFrame\b"), "ColorPickerFrame"),
    (re.compile(r"""["']BackdropTemplate["']"""), "BackdropTemplate"),
    (re.compile(r":SetBackdrop\s*\("), "SetBackdrop"),
    (re.compile(r"\bApplyRoundChrome\b"), "ApplyRoundChrome"),
    (re.compile(r"\bPaintRound(?:Box|Surface|Shadow|Switch)\b"), "PaintRound"),
    (re.compile(r"\bPaintStandardBox\b"), "PaintStandardBox"),
    (re.compile(r"\bPaintCornerCap\b"), "PaintCornerCap"),
)

TEMPLATES = (
    "UICheckButtonTemplate",
    "InterfaceOptionsCheckButtonTemplate",
    "OptionsSliderTemplate",
    "UIRadioButtonTemplate",
    "UIPanelButtonTemplate",
    "MoneyInputFrameTemplate",
    "SmallMoneyFrameTemplate",
    "BankPanelTabSettingsMenuTemplate",
    "UIPanelScrollFrameTemplate",
)
TEMPLATE_RE = re.compile(
    r"""CreateFrame\s*\([^)]*["'](""" + "|".join(TEMPLATES) + r""")["']"""
)


def strip_lua_comments(text: str) -> str:
    out: list[str] = []
    i = 0
    n = len(text)
    while i < n:
        if text.startswith("--[[", i):
            end = text.find("]]", i + 4)
            if end < 0:
                break
            out.append(" " * (end + 2 - i))
            i = end + 2
            continue
        if text.startswith("--", i):
            end = text.find("\n", i)
            if end < 0:
                break
            out.append(" " * (end - i))
            i = end
            continue
        ch = text[i]
        if ch in ("'", '"'):
            quote = ch
            out.append(ch)
            i += 1
            while i < n:
                out.append(text[i])
                if text[i] == "\\" and i + 1 < n:
                    out.append(text[i + 1])
                    i += 2
                    continue
                if text[i] == quote:
                    i += 1
                    break
                i += 1
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def rel_posix(path: Path) -> str:
    try:
        return path.resolve().relative_to(ROOT).as_posix()
    except ValueError:
        return path.as_posix()


def should_skip(path: Path) -> bool:
    rel = rel_posix(path)
    if path.suffix != ".lua":
        return True
    if set(path.parts) & SKIP_PARTS:
        return True
    if rel in SKIP_FILES:
        return True
    if any(rel.startswith(p) for p in ALLOW_PREFIXES):
        return True
    if "OneWoW_CatDB_" in rel and any(part in path.parts for part in ("Data", "DataExtra", "Data_Forever")):
        return True
    return False


def line_of(text: str, index: int) -> int:
    return text.count("\n", 0, index) + 1


def check_file(path: Path) -> list[tuple[int, str]]:
    raw = path.read_text(encoding="utf-8")
    stripped = strip_lua_comments(raw)
    raw_lines = raw.splitlines()
    hits: list[tuple[int, str]] = []

    def noqa_at(lineno: int) -> bool:
        return 1 <= lineno <= len(raw_lines) and bool(NOQA.search(raw_lines[lineno - 1]))

    seen: set[tuple[int, str]] = set()
    for rx, name in CALL_PATTERNS:
        for m in rx.finditer(stripped):
            lineno = line_of(stripped, m.start())
            if noqa_at(lineno):
                continue
            # Prefer the most specific MenuUtil label on a line.
            if name == "MenuUtil." and (lineno, "MenuUtil.CreateContextMenu") in seen:
                continue
            if name == "MenuUtil" and (
                (lineno, "MenuUtil.CreateContextMenu") in seen
                or (lineno, "MenuUtil.") in seen
            ):
                continue
            key = (lineno, name)
            if key in seen:
                continue
            seen.add(key)
            hits.append(key)
    for m in TEMPLATE_RE.finditer(stripped):
        lineno = line_of(stripped, m.start())
        if noqa_at(lineno):
            continue
        hits.append((lineno, m.group(1)))
    hits.sort()
    return hits


def iter_lua(paths: list[Path]) -> list[Path]:
    if paths:
        out: list[Path] = []
        for p in paths:
            if p.is_dir():
                out.extend(sorted(p.rglob("*.lua")))
            elif p.suffix == ".lua":
                out.append(p)
        return [p for p in out if not should_skip(p)]
    return [p for p in sorted(ROOT.rglob("*.lua")) if not should_skip(p)]


def resolve_args(args: list[str]) -> list[Path]:
    paths = []
    for a in args:
        p = Path(a)
        if not p.exists():
            cand = ROOT / a
            p = cand if cand.exists() else p
        paths.append(p)
    return paths


def main(argv: list[str]) -> int:
    files = iter_lua(resolve_args(argv[1:]))
    rc = 0
    total = 0
    for path in files:
        hits = check_file(path)
        if not hits:
            continue
        rc = 1
        rel = rel_posix(path)
        for lineno, name in hits:
            total += 1
            print(f"{rel}:{lineno}: GUI bypass: {name}")
    if rc:
        print()
        print(f"gui-bypass: {total} violation(s). Use OneWoW_GUI menus, dialogs, and widgets.")
        print("See OneWoW/Docs/GUI.md.")
    else:
        print("gui-bypass: OK")
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv))
