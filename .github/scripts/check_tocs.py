"""Check every shipped addon TOC: flavor files, load lines and one shared Version.

Code addons ship two TOCs: `<Folder>.toc` (Retail) and `<Folder>_Forever.toc`. CatDB data
packs ship one `<Folder>.toc` whose AllowLoadGameType line sets its game. Classic is not
supported: a leftover `<Folder>_Classic.toc` (or a pack folder that only has a Classic TOC) is
ignored, never an error. Interface numbers are stamped at release by the release bot, so a
value outside the file's game is reported as a warning only.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
SKIP = {"OneWoW_AccountSync"}
LOAD = {
    "retail": ({"standard", "mainline"}, {"forever", "classic"}),
    # mainline is the family that contains forever. Excluding it blocks the Forever client.
    "forever": ({"forever"}, {"standard", "classic"}),
}
INTERFACE_RANGE = {
    "retail": range(100000, 1000000),
    "forever": range(16000, 17000),
}


def directive(text, name):
    m = re.search(rf"(?mi)^##\s*{name}\s*:\s*(.*?)\s*$", text)
    return m.group(1) if m else None


def as_set(value):
    return {p.strip().lower() for p in (value or "").split(",") if p.strip()}


def is_leftover_classic(folder, toc, text):
    """A Classic TOC nobody deleted yet: ignored by this check."""
    if toc.stem == f"{folder}_Classic":
        return True
    return bool(as_set(directive(text, "AllowLoadGameType")) & {"vanilla", "classic"})


def branch_of(folder, toc, text):
    if toc.stem == f"{folder}_Forever":
        return "forever"
    if "forever" in as_set(directive(text, "AllowLoadGameType")):
        return "forever"
    return "retail"


def main():
    errors, warnings, versions = [], [], {}
    folders = sorted(
        p for p in ROOT.iterdir()
        if p.is_dir() and p.name not in SKIP and (p.name == "OneWoW" or p.name.startswith("OneWoW_"))
    )
    for folder in folders:
        name = folder.name
        tocs = [t for t in sorted(folder.glob("*.toc"))
                if not is_leftover_classic(name, t, t.read_text(encoding="utf-8-sig"))]
        if not tocs:
            continue
        is_pack = name.startswith("OneWoW_CatDB")
        want = {f"{name}.toc"} if is_pack else {f"{name}.toc", f"{name}_Forever.toc"}
        have = {t.name for t in tocs}
        for missing in sorted(want - have):
            errors.append(f"{name}: missing {missing}")
        for extra in sorted(have - want):
            errors.append(f"{name}: unexpected TOC {extra} (case and suffix must match the folder)")
        for toc in tocs:
            if toc.name not in want:
                continue
            rel = f"{name}/{toc.name}"
            text = toc.read_text(encoding="utf-8-sig")
            branch = branch_of(name, toc, text)
            allow, exclude = LOAD[branch]
            if as_set(directive(text, "AllowLoadGameType")) != allow:
                errors.append(f"{rel}: AllowLoadGameType must be '{', '.join(sorted(allow))}' ({branch})")
            if as_set(directive(text, "ExcludeLoadGameType")) != exclude:
                errors.append(f"{rel}: ExcludeLoadGameType must be '{', '.join(sorted(exclude))}' ({branch})")
            version = directive(text, "Version")
            if not version:
                errors.append(f"{rel}: no ## Version line")
            else:
                versions.setdefault(version, []).append(rel)
            iface = directive(text, "Interface")
            if not iface:
                errors.append(f"{rel}: no ## Interface line")
                continue
            nums = [int(n) for n in re.findall(r"\d+", iface)]
            outside = [n for n in nums if n not in INTERFACE_RANGE[branch]]
            if outside:
                warnings.append(f"{rel}: Interface values outside {branch}: {outside} (fixed at release)")
    if len(versions) > 1:
        summary = ", ".join(f"{v} x{len(p)}" for v, p in sorted(versions.items()))
        errors.append(f"TOC versions differ: {summary}")
    for w in warnings:
        print(f"warning: {w}")
    if errors:
        print("TOC check failed:")
        print("\n".join(f"- {e}" for e in errors))
        return 1
    print(f"TOC check passed ({sum(len(p) for p in versions.values())} TOC files).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
