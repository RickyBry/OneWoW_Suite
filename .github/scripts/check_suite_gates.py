#!/usr/bin/env python3
"""Run the Suite locale and GUI gates. Used by GitHub Actions."""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCRIPTS = (
    "locale_verify.py",
    "check_locale_encoding.py",
    "check_locale_ui.py",
    "check_gui_bypass.py",
    "check_search_settings.py",
)


def main() -> int:
    rc = 0
    for name in SCRIPTS:
        print(f"== {name}")
        result = subprocess.call([sys.executable, str(HERE / name)])
        if result != 0:
            rc = result
        print()
    return rc


if __name__ == "__main__":
    sys.exit(main())
