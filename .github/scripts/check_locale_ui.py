#!/usr/bin/env python3
"""Fail when Lua UI code uses English literals or locale fallbacks.

Catches:
  * L["KEY"] or "English" (and ns.L / sharedL / hubL / coreL)
  * Locale:GetOptional(...) or "English"
  * Player-facing calls that pass a quoted English string:
      SetText, SetFormattedText, SetTitle, AddLine, GameTooltip:SetText, print

A missing translation already falls back to enUS inside LocaleService. A
hardcoded English fallback or literal skips that path and stays English for
every language.

Usage:
    python .github/scripts/check_locale_ui.py
    python .github/scripts/check_locale_ui.py <file.lua> ...

Escape hatch: -- noqa: locale-ui
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SKIP_PARTS = {"Libs", "Locales", "Bundled", ".git", "OneWoW_Bag2"}
SKIP_DIR_NAMES = {"Data", "DataExtra", "Data_Forever"}
NOQA = re.compile(r"--\s*noqa:\s*locale-ui\b")

FALLBACK_RE = re.compile(
    r"""(?:(?:ns|shared|hub|core)?\.?L|L)\s*\[\s*["'][^"']+["']\s*\]\s*or\s*["']([^"']*)["']""",
    re.S,
)
OPTIONAL_FALLBACK_RE = re.compile(
    r"""GetOptional\s*\([^)]*\)\s*or\s*["']([^"']*)["']""",
    re.S,
)
UI_CALL_RE = re.compile(
    r"""(?:SetText|SetFormattedText|SetTitle|AddLine|AddDoubleLine|print)\s*\("""
)
BRAND_ONLY = re.compile(
    r"^(?:OneWoW(?:\s+QoL)?|1W|OneWoW_Bags|OneWoW Trackers|OneWoW Catalog)\s*:?\s*-?\s*$",
    re.I,
)
TEXT_FIELD_RE = re.compile(
    r"""\b(?:text|title|label|tooltip|placeholder)\s*=\s*["']([^"']+)["']"""
)

# Strings that are UI chrome, not sentences.
ALLOW_EXACT = {
    "",
    " ",
    "...",
    "-",
    "--",
    ">",
    "<",
    "v",
    "x",
    "X",
    "Ag",
    "A",
    "OK",
    "On",
    "Off",
}
ALLOW_PREFIX = (
    "Interface\\",
    "Interface/",
    "|c",
    "|T",
    "|A",
    "item:",
    "spell:",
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


def strip_wow_markup(value: str) -> str:
    s = re.sub(r"\|c[0-9a-fA-F]{8}", "", value)
    s = s.replace("|r", "")
    s = re.sub(r"\|T[^|]+\|t", "", s)
    return s


def looks_english(value: str) -> bool:
    s = strip_wow_markup(value).strip()
    if s in ALLOW_EXACT:
        return False
    if any(s.startswith(p) for p in ALLOW_PREFIX):
        return False
    if not re.search(r"[A-Za-z]", s):
        return False
    if re.fullmatch(r"[A-Z0-9_]+", s):
        return False
    if re.fullmatch(r"[0-9a-fA-F]{6}", s):
        return False
    if re.fullmatch(r"[%sdifcxX.\-:+#0-9 |<>]+", s):
        return False
    leftover = re.sub(r"%[-+#0]*[0-9]*\.?[0-9]*[sdifcxX]", "", s)
    leftover = re.sub(r"[<>\[\]|:.\-/,+%#0-9 ]", "", leftover)
    if BRAND_ONLY.match(s) or BRAND_ONLY.match(leftover):
        return False
    if not re.search(r"[A-Za-z]{3,}", leftover):
        return False
    if len(s) <= 2:
        return False
    return True


def should_skip(path: Path) -> bool:
    parts = set(path.parts)
    if parts & SKIP_PARTS:
        return True
    if path.suffix != ".lua":
        return True
    if "OneWoW_CatDB_" in path.as_posix() and parts & SKIP_DIR_NAMES:
        return True
    return False


def iter_quoted(text: str):
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch not in ("'", '"'):
            i += 1
            continue
        quote = ch
        i += 1
        buf: list[str] = []
        while i < n:
            if text[i] == "\\" and i + 1 < n:
                buf.append(text[i + 1])
                i += 2
                continue
            if text[i] == quote:
                i += 1
                break
            buf.append(text[i])
            i += 1
        yield "".join(buf)


def line_of(text: str, index: int) -> int:
    return text.count("\n", 0, index) + 1


def check_file(path: Path) -> list[tuple[int, str, str]]:
    raw = path.read_text(encoding="utf-8")
    hits: list[tuple[int, str, str]] = []
    stripped = strip_lua_comments(raw)
    raw_lines = raw.splitlines()

    def noqa_at(lineno: int) -> bool:
        if 1 <= lineno <= len(raw_lines) and NOQA.search(raw_lines[lineno - 1]):
            return True
        return False

    for rx, kind in (
        (FALLBACK_RE, "locale fallback"),
        (OPTIONAL_FALLBACK_RE, "GetOptional English fallback"),
    ):
        for m in rx.finditer(stripped):
            value = m.group(1)
            lineno = line_of(stripped, m.start())
            if noqa_at(lineno):
                continue
            hits.append((lineno, kind, value[:80]))

    for m in UI_CALL_RE.finditer(stripped):
        start = m.end()
        depth = 1
        i = start
        while i < len(stripped) and depth:
            if stripped[i] == "(":
                depth += 1
            elif stripped[i] == ")":
                depth -= 1
            i += 1
        chunk = stripped[start : i - 1]
        lineno = line_of(stripped, m.start())
        if noqa_at(lineno):
            continue
        for value in iter_quoted(chunk):
            if looks_english(value):
                hits.append((lineno, "hardcoded UI string", value[:80]))

    for m in TEXT_FIELD_RE.finditer(stripped):
        value = m.group(1)
        if " " not in value.strip():
            continue
        if not looks_english(value):
            continue
        lineno = line_of(stripped, m.start())
        if noqa_at(lineno):
            continue
        hits.append((lineno, "hardcoded UI field", value[:80]))
    return hits


def iter_lua(paths: list[Path]) -> list[Path]:
    if paths:
        out = []
        for p in paths:
            if p.is_dir():
                out.extend(sorted(p.rglob("*.lua")))
            elif p.suffix == ".lua":
                out.append(p)
        return [p for p in out if not should_skip(p)]
    files = []
    for p in sorted(ROOT.rglob("*.lua")):
        if should_skip(p):
            continue
        files.append(p)
    return files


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
        rel = path.relative_to(ROOT).as_posix() if path.is_relative_to(ROOT) else path.as_posix()
        for lineno, kind, value in hits:
            total += 1
            print(f"{rel}:{lineno}: {kind}: {value!r}")
    if rc:
        print()
        print(f"locale-ui: {total} violation(s). Use L[\"KEY\"] or a Blizzard global.")
        print("Do not write L[\"KEY\"] or \"English\". See OneWoW/Docs/LOCALES.md.")
    else:
        print("locale-ui: OK")
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv))
