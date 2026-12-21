#!/usr/bin/env python3
"""Fail when a settings toggle is missing from hub search, or a setting still uses a checkbox.

Rules:
  * Raw CheckButton outside OneWoW_GUI is already a GUI bypass.
  * CreateToggleRow / CreateOnOffToggleButtons / CreateFeatureHeaderToggle
    in addon UI must resolve to a registered search title key, unless the
    file is an auto-registered surface (QoL Features, tooltips, overlays,
    toasts, CVars, portals).
  * Settings-page CreateCheckbox is banned unless the locale key is a
    listed filter, dialog, or per-item control.

Usage:
    python .github/scripts/check_search_settings.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

SKIP_PARTS = {"Libs", "Locales", ".git", "Data", "DataExtra", "Data_Forever", "Test"}
SKIP_PREFIXES = (
    "OneWoW/GUI/",
    "OneWoW_Utility_DevTool/",
    "OneWoW_CatDB_",
)
AUTO_TOGGLE_FILES = {
    "OneWoW_QoL/UI/t-features.lua",
    "OneWoW_QoL/UI/t-toggles.lua",
    "OneWoW_QoL/UI/t-portals.lua",
}

# Settings pages whose boolean prefs must be toggles, not checkboxes.
SETTINGS_FILES = {
    "OneWoW/UI/settings-shared-panel.lua",
    "OneWoW_Notes/UI/t-settings.lua",
    "OneWoW_Notes/UI/ui-waypin-settings.lua",
    "OneWoW_QoL/Modules/external/minimapbuttons/minimapbuttons-ui.lua",
    "OneWoW_Mail/UI/Shell.lua",
    "OneWoW_DirectDeposit/GUI/MainWindow.lua",
    "OneWoW_ShoppingList/GUI/MainWindow.lua",
}

# Checkboxes that stay: filters, per-item, dialogs, list chrome.
STAY_CHECK_KEYS = {
    "WAYPINS_SHOW_DISABLED_PACKS",
    "SEARCH_FILTER_OPTIONS",
    "SEARCH_FILTER_NPC",
    "SEARCH_FILTER_LOCATION",
    "SEARCH_FILTER_ITEM",
    "SEARCH_FILTER_QUEST",
    "SEARCH_FILTER_MOUNT",
    "SEARCH_FILTER_COLLECTIBLE",
    "SEARCH_FILTER_SPELL",
    "SEARCH_FILTER_SAVED",
    "SEARCH_FILTER_ALL",
    "SEARCH_FILTER_OWNED",
    "SEARCH_FILTER_MISSING",
    "OWSL_LABEL_SEARCH_ALTS",
}

TOGGLE_CALL = re.compile(
    r"CreateToggleRow|CreateOnOffToggleButtons|CreateFeatureHeaderToggle"
)
CHECK_CALL = re.compile(r"CreateCheckbox")
KEY_IN_LABEL = re.compile(
    r"""(?:label|title)\s*=\s*(?:
        L\[(["'])([A-Z0-9_]+)\1\]
        | ns\.L\[(["'])([A-Z0-9_]+)\3\]
        | shared\[(["'])([A-Z0-9_]+)\5\]
        | ML\([^,]+,\s*(["'])([A-Z0-9_]+)\7\)
        | Shared\((["'])([A-Z0-9_]+)\9\)
        | Label\((["'])([A-Z0-9_]+)\11\)
        | L\[([A-Za-z_][A-Za-z0-9_]*)\]
        | spec\.label
    )""",
    re.VERBOSE,
)
REG_TITLE = re.compile(
    r"""title\s*=\s*(?:
        (["'])([A-Z0-9_]+)\1
        | Shared\((["'])([A-Z0-9_]+)\3\)
        | Label\((["'])([A-Z0-9_]+)\5\)
    )""",
    re.VERBOSE,
)
DEFINE_LABEL = re.compile(r"""label\s*=\s*(["'])([A-Z0-9_]+)\1""")
FEATURE_TITLE = re.compile(r"""title\s*=\s*(["'])([A-Z0-9_]+)\1""")


def rel_posix(path: Path) -> str:
    return path.relative_to(ROOT).as_posix()


def should_skip(path: Path) -> bool:
    rel = rel_posix(path)
    if any(part in SKIP_PARTS for part in path.parts):
        return True
    return rel.startswith(SKIP_PREFIXES)


def iter_lua() -> list[Path]:
    return [p for p in sorted(ROOT.rglob("*.lua")) if not should_skip(p)]


def collect_registered(files: list[Path]) -> set[str]:
    keys: set[str] = set()
    for path in files:
        text = path.read_text(encoding="utf-8")
        rel = rel_posix(path)
        if path.name in {"Search.lua", "SearchExtras.lua", "CoreEntries.lua", "SearchSettings.lua"}:
            for m in REG_TITLE.finditer(text):
                keys.add(next(g for g in m.groups()[1::2] if g))
            keys.update(re.findall(r'"([A-Z][A-Z0-9_]+)"', text))
        if path.name == "module.lua" and "Modules/external/" in rel:
            for m in DEFINE_LABEL.finditer(text):
                keys.add(m.group(2))
        if "SettingsFeatureRegistry" in text or path.name in {
            "t-tooltips.lua",
            "t-overlays.lua",
            "t-toastalerts.lua",
        }:
            for m in FEATURE_TITLE.finditer(text):
                keys.add(m.group(2))
        if path.name == "t-toggles.lua":
            for m in DEFINE_LABEL.finditer(text):
                keys.add(m.group(2))
    return keys


def keys_near(text: str, start: int) -> set[str]:
    window = text[start : start + 400]
    found = set()
    for m in KEY_IN_LABEL.finditer(window):
        quoted = [g for g in m.groups()[1::2] if g]
        if quoted:
            found.add(quoted[0])
    return found


def check_file(path: Path, registered: set[str]) -> list[str]:
    rel = rel_posix(path)
    text = path.read_text(encoding="utf-8")
    hits: list[str] = []

    if rel not in AUTO_TOGGLE_FILES:
        for m in TOGGLE_CALL.finditer(text):
            keys = keys_near(text, m.start())
            if not keys:
                # Helper rows and per-item toggles use a variable label.
                # The addon's Search.lua still has to register the setting keys.
                continue
            missing = [k for k in keys if k not in registered]
            if missing:
                line = text.count("\n", 0, m.start()) + 1
                hits.append(
                    f"{rel}:{line}: toggle {', '.join(missing)} is not registered for search"
                )

    if rel in SETTINGS_FILES:
        for m in CHECK_CALL.finditer(text):
            keys = keys_near(text, m.start())
            stay = keys & STAY_CHECK_KEYS
            if stay:
                continue
            if not keys and rel.endswith("minimapbuttons-ui.lua"):
                continue
            line = text.count("\n", 0, m.start()) + 1
            label = ", ".join(sorted(keys)) if keys else "unlabeled"
            hits.append(f"{rel}:{line}: setting checkbox {label} must be a toggle")
    return hits


def main() -> int:
    files = iter_lua()
    registered = collect_registered(files)
    # Shared Display keys live in CoreEntries as Shared("KEY") / Label("KEY").
    core = ROOT / "OneWoW" / "Search" / "CoreEntries.lua"
    if core.exists():
        text = core.read_text(encoding="utf-8")
        for m in REG_TITLE.finditer(text):
            registered.add(next(g for g in m.groups()[1::2] if g))

    problems: list[str] = []
    for path in files:
        problems.extend(check_file(path, registered))

    if problems:
        print("search-settings: FAIL")
        for row in problems:
            print(row)
        print(f"{len(problems)} violation(s). Settings use toggles and every toggle is registered.")
        return 1
    print("search-settings: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
