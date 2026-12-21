#!/usr/bin/env python3
"""Verify locale-file parity for a scope's Locales directory.

Runs from the Suite repo so GitHub Actions and local pre-commit do not need
OneWoW_Workspace. Same checks as Workspace bin/locale/locale_verify.py.

For every <locale>.lua next to enUS.lua, checks:
  * key parity   - same set of keys as enUS (reports missing / extra)
  * format specs - each shared key has the same multiset of printf-style
                   directives (%s, %d, %d%%, ...) as the enUS value
  * duplicate keys - no key is assigned twice in the same table

Usage:
    python .github/scripts/locale_verify.py
    python .github/scripts/locale_verify.py <path/to/Locales> ...
    python .github/scripts/locale_verify.py <path/to/foo.lua> ...
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
KEY_RE = re.compile(r'\[\s*"((?:[^"\\]|\\.)*)"\s*\]\s*=\s*"((?:[^"\\]|\\.)*)"')
SPEC_RE = re.compile(r"%[-+#0]*[0-9]*\.?[0-9]*[sdfgxXc%]")
LONGSTRING_RE = re.compile(r"\[\[.*?\]\]", re.S)
SKIP_PARTS = {".cache", ".wow_docs_retail", "Libs"}


def parse(path: Path) -> dict[str, list[str]]:
    text = path.read_text(encoding="utf-8")
    text = LONGSTRING_RE.sub("", text)
    out: dict[str, list[str]] = {}
    for m in KEY_RE.finditer(text):
        out[m.group(1)] = sorted(SPEC_RE.findall(m.group(2)))
    return out


def find_dupes(path: Path) -> dict[str, int]:
    text = path.read_text(encoding="utf-8")
    text = LONGSTRING_RE.sub("", text)
    counts: dict[str, int] = {}
    for m in KEY_RE.finditer(text):
        counts[m.group(1)] = counts.get(m.group(1), 0) + 1
    return {k: c for k, c in counts.items() if c > 1}


def verify_dir(locales_dir: Path) -> bool:
    ref_path = locales_dir / "enUS.lua"
    if not ref_path.exists():
        print(f"!! {locales_dir}: no enUS.lua reference")
        return False

    ref = parse(ref_path)
    ref_keys = set(ref)
    ok_all = True
    print(f"== {locales_dir}  (enUS = {len(ref)} keys)")

    ref_dupes = find_dupes(ref_path)
    if ref_dupes:
        ok_all = False
        print(f"   {'enUS':6} {len(ref)}/{len(ref)} | dup {len(ref_dupes)} FAIL")
        for k in sorted(ref_dupes):
            print(f"        * dup-key: {k} (x{ref_dupes[k]})")

    for path in sorted(locales_dir.glob("*.lua")):
        if path.name == "enUS.lua":
            continue
        loc = parse(path)
        if not loc:
            continue
        loc_keys = set(loc)
        missing = ref_keys - loc_keys
        extra = loc_keys - ref_keys
        spec = sorted(k for k in (ref_keys & loc_keys) if ref[k] != loc[k])
        dupes = find_dupes(path)
        status = "OK" if not (missing or extra or spec or dupes) else "FAIL"
        if status == "FAIL":
            ok_all = False
        print(
            f"   {path.stem:6} {len(loc)}/{len(ref)} | "
            f"miss {len(missing)} extra {len(extra)} spec {len(spec)} "
            f"dup {len(dupes)} {status}"
        )
        for k in sorted(missing):
            print(f"        - missing: {k}")
        for k in sorted(extra):
            print(f"        + extra:   {k}")
        for k in spec:
            print(f"        ~ spec:    {k}  enUS={ref[k]} vs {loc[k]}")
        for k in sorted(dupes):
            print(f"        * dup-key: {k} (x{dupes[k]})")
    return ok_all


def resolve_arg(raw: str) -> Path:
    path = Path(raw)
    if path.exists():
        return path
    candidate = ROOT / raw
    if candidate.exists():
        return candidate
    return path


def scope_dirs_from_args(args: list[str]) -> list[Path]:
    dirs: list[Path] = []
    for a in args:
        p = resolve_arg(a)
        d = p if p.is_dir() else p.parent
        if d not in dirs:
            dirs.append(d)
    return dirs


def all_scope_dirs() -> list[Path]:
    refs = sorted(ROOT.glob("**/Locales/**/enUS.lua")) + sorted(ROOT.glob("**/Locales/enUS.lua"))
    dirs: list[Path] = []
    for ref in refs:
        if SKIP_PARTS.intersection(ref.parts):
            continue
        d = ref.parent
        if d not in dirs:
            dirs.append(d)
    return dirs


def main(argv: list[str]) -> int:
    dirs = scope_dirs_from_args(argv[1:]) if len(argv) > 1 else all_scope_dirs()
    if not dirs:
        print("locale_verify: no Locales scopes to check")
        return 0
    ok = True
    for d in dirs:
        ok = verify_dir(d) and ok
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
