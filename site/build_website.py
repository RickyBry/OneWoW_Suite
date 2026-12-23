#!/usr/bin/env python3
"""Build the onewow.net static site chrome from Suite wiki and locale pages.

Changelog, TOC version, and zip labels are baked from Suite files at build time.
The browser still refreshes them from GitHub when that fetch succeeds.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import shutil
import sys
from pathlib import Path

SITE_ROOT = Path(__file__).resolve().parent
SITE = SITE_ROOT
DEFAULT_ORIGIN = "https://onewow.net"
LEGACY_ORIGIN_RE = re.compile(r"https?://wow2\.xyz", re.IGNORECASE)
SUITE_ROOT = Path(os.environ.get("ONEWOW_SUITE") or SITE_ROOT.parent)
if str(SITE) not in sys.path:
    sys.path.insert(0, str(SITE))

from i18n import LOCALES, t  # noqa: E402
from i18n_seo import OG_LOCALE, WIKI_SEO  # noqa: E402

try:
    import markdown
except ImportError:
    print("Error: 'markdown' is required. Install with: pip install markdown", file=sys.stderr)
    sys.exit(1)

WIKI = SUITE_ROOT / "wiki"
MODULES = SUITE_ROOT / "OneWoW_QoL" / "MODULES.md"
CORE_LOCALES = SUITE_ROOT / "OneWoW" / "Locales"
SHARED_LOCALES = SUITE_ROOT / "OneWoW" / "Locales" / "Shared"
MEDIA = SUITE_ROOT / "OneWoW" / "Media"
FEATURE_ICONS = MEDIA / "Icons" / "Features"

WIKI_HREF = {
    "Home": "index.html",
    "Install": "docs/install/index.html",
    "Getting-Started": "docs/getting-started/index.html",
    "Slash-Commands": "docs/slash-commands/index.html",
    "Release-Notes": "changelog/index.html",
    "Bags": "features/bags/index.html",
    "Bags-Search-Syntax": "docs/search-syntax/index.html",
    "QoL": "features/qol/index.html",
    "AltTracker": "features/alttracker/index.html",
    "Catalog": "features/catalog/index.html",
    "Trackers": "features/trackers/index.html",
    "Notes": "features/notes/index.html",
    "Shopping-List": "features/shopping-list/index.html",
    "Mail": "features/mail/index.html",
    "Direct-Deposit": "features/direct-deposit/index.html",
    "DevTool": "features/devtool/index.html",
    "FAQ": "docs/faq/index.html",
    "Developers": "docs/developers/index.html",
    "About": "about/index.html",
    "Compare": "compare/index.html",
}

WIKI_PAGES = [
    ("Install.md", "docs/install", "page_install", "eyebrow_start", "docs"),
    ("Getting-Started.md", "docs/getting-started", "page_getting_started", "eyebrow_start", "docs"),
    ("Slash-Commands.md", "docs/slash-commands", "page_slash", "eyebrow_start", "docs"),
    ("FAQ.md", "docs/faq", "page_faq", "eyebrow_help", "docs"),
    ("Bags-Search-Syntax.md", "docs/search-syntax", "page_search", "eyebrow_docs", "docs"),
    ("Developers.md", "docs/developers", "page_developers", "eyebrow_docs", "docs"),
    ("About.md", "about", "page_about", "eyebrow_about", "docs"),
    ("Compare.md", "compare", "page_compare", "eyebrow_about", "docs"),
    ("Bags.md", "features/bags", "MODULE_BAGS", "eyebrow_features", "features"),
    ("QoL.md", "features/qol", "MODULE_QOL", "eyebrow_features", "features"),
    ("AltTracker.md", "features/alttracker", "MODULE_ALTTRACKER", "eyebrow_features", "features"),
    ("Catalog.md", "features/catalog", "MODULE_CATALOG", "eyebrow_features", "features"),
    ("Trackers.md", "features/trackers", "MODULE_TRACKERS", "eyebrow_features", "features"),
    ("Notes.md", "features/notes", "MODULE_NOTES", "eyebrow_features", "features"),
    ("Shopping-List.md", "features/shopping-list", "MODULE_SHOPPINGLIST", "eyebrow_features", "features"),
    ("Mail.md", "features/mail", "MAIL", "eyebrow_features", "features"),
    ("Direct-Deposit.md", "features/direct-deposit", "MODULE_DIRECTDEPOSIT", "eyebrow_features", "features"),
    ("DevTool.md", "features/devtool", "MODULE_DEVTOOLS", "eyebrow_features", "features"),
]

SOURCES_RE = re.compile(r"\n### Sources\n.*\Z", re.DOTALL)
CENTER_IMG_RE = re.compile(r"<p align=\"center\">.*?</p>\s*", re.DOTALL | re.IGNORECASE)
WIKI_LINK_RE = re.compile(r"\[([^\]]+)\]\(([^)]+)\)")
RELEASE_LINK_RE = re.compile(r"Release-Notes-(R[\d.]+)")
LUA_KEY_RE = re.compile(r'\["([^"]+)"\]\s*=\s*"((?:\\.|[^"\\])*)"')

CREST_NEUTRAL = MEDIA / "Icons" / "Crests" / "Crests-Other" / "OneWoW-Crest-Neutral.png"

BRAND_FILES = (
    (WIKI / "onewow_icon.png", "onewow_icon.png"),
    (CREST_NEUTRAL, "neutral-large.png"),
    (CREST_NEUTRAL, "neutral-mini.png"),
)


def load_config() -> dict:
    return json.loads((SITE / "config.json").read_text(encoding="utf-8"))


def site_origin(config: dict) -> str:
    return (config.get("site_origin") or DEFAULT_ORIGIN).rstrip("/")


def public_path(page_rel: str, slug: str = "") -> str:
    path = page_rel
    if path.endswith("index.html"):
        path = path[: -len("index.html")]
    path = path.strip("/")
    parts = [p for p in ((f"{slug}/" if slug else "") + path).split("/") if p]
    if not parts:
        return "/"
    return "/" + "/".join(parts) + "/"


def page_url(origin: str, page_rel: str, slug: str = "") -> str:
    return origin + public_path(page_rel, slug)


def iso_day(path: Path) -> str:
    return dt.datetime.fromtimestamp(path.stat().st_mtime, dt.timezone.utc).date().isoformat()


def parse_toc_version(toc: str) -> str:
    match = re.search(r"^## Version:\s*(\S+)", toc, re.M)
    return match.group(1) if match else ""


def strip_notes_chrome(md: str) -> str:
    text = md.replace("\r\n", "\n")
    text = re.sub(r'<p align="center">[\s\S]*?</p>\s*', "", text, flags=re.I)
    cut = text.find("\n### Sources\n")
    if cut >= 0:
        text = text[:cut]
    return text.strip() + "\n"


def split_notes(md: str) -> tuple[str, list[tuple[str, str]]]:
    text = strip_notes_chrome(md)
    current = ""
    shipped: list[tuple[str, str]] = []
    for part in re.split(r"^## ", text, flags=re.M):
        if not part.strip():
            continue
        nl = part.find("\n")
        title = (part if nl < 0 else part[:nl]).strip()
        body = "" if nl < 0 else part[nl + 1 :].strip()
        if title.lower() == "current":
            current = body
        elif title[:1] == "R":
            shipped.append((title, body))
    return current, shipped


def changelog_body(md: str) -> str:
    return re.sub(r"^# OneWoW Suite Changelog\s*", "", md, flags=re.I).strip()


def is_draft_only(md: str) -> bool:
    text = re.sub(r"\*\*Status\*\*\s*:\s*Draft", "", md, flags=re.I)
    text = re.sub(r"^[-*]\s*", "", text, flags=re.M)
    text = re.sub(r"<[^>]+>", "", text)
    text = re.sub(r"\s+", " ", text).strip()
    return not text


def excerpt_md(md: str, more_link: str) -> str:
    text = md.strip()
    if not text:
        return ""
    parts = text.split("\n---\n")
    excerpt = "".join(parts[:2])
    if len(parts) > 2 and more_link:
        excerpt += f"\n\n[Read the full changelog]({more_link})\n"
    return excerpt


_SUITE_NOTES: dict | None = None


def suite_notes() -> dict:
    """Parse wiki release notes, CHANGELOG, and TOC once per build."""
    global _SUITE_NOTES
    if _SUITE_NOTES is not None:
        return _SUITE_NOTES
    notes_path = WIKI / "Release-Notes.md"
    log_path = SUITE_ROOT / "CHANGELOG.md"
    toc_path = SUITE_ROOT / "OneWoW" / "OneWoW.toc"
    notes = notes_path.read_text(encoding="utf-8") if notes_path.is_file() else ""
    changelog = log_path.read_text(encoding="utf-8") if log_path.is_file() else ""
    toc = toc_path.read_text(encoding="utf-8") if toc_path.is_file() else ""
    current, shipped = split_notes(notes)
    pending = current
    log = changelog_body(changelog)
    if is_draft_only(pending) and log and not is_draft_only(log):
        pending = log
    excerpt = ""
    if pending and not is_draft_only(pending):
        excerpt = excerpt_md(pending, "CHANGELOG_LINK")
    elif shipped:
        excerpt = f"## {shipped[0][0]}\n\n{shipped[0][1]}\n"
    archives: list[tuple[str, str, Path]] = []
    for path in sorted(WIKI.glob("Release-Notes-R*.md"), reverse=True):
        version = path.stem.removeprefix("Release-Notes-")
        archives.append((version, version.lower().replace(".", "-"), path))
    stamp = max(
        (p.stat().st_mtime for p in (notes_path, log_path, toc_path) if p.is_file()),
        default=0,
    )
    _SUITE_NOTES = {
        "version": parse_toc_version(toc),
        "pending": pending,
        "shipped": shipped,
        "excerpt": excerpt,
        "archives": archives,
        "lastmod": dt.datetime.fromtimestamp(stamp, dt.timezone.utc).date().isoformat()
        if stamp
        else dt.date.today().isoformat(),
    }
    return _SUITE_NOTES


def notes_html(md: str, locale: str, origin: str) -> str:
    if not md.strip():
        return ""
    return md_to_html(rewrite_links(rewrite_legacy_origin(md, origin), locale))


def json_ld_script(data: dict) -> str:
    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    return f'<script type="application/ld+json">{payload.replace("<", "\\u003c")}</script>'


def rewrite_legacy_origin(text: str, origin: str) -> str:
    return LEGACY_ORIGIN_RE.sub(origin, text)


_STATS: dict[str, int] | None = None


def suite_stats() -> dict[str, int]:
    """Live counts from the Suite tree so the home strip stays honest."""
    global _STATS
    if _STATS is not None:
        return _STATS
    locales = len(list(CORE_LOCALES.glob("*.lua")))
    catalog = (SUITE_ROOT / "OneWoW" / "Core" / "FirstRunWizard.lua").read_text(encoding="utf-8")
    modules = 1 + len(re.findall(r'group\s*=\s*"(?:feature|standalone|utility)"', catalog))
    qol_toc = (SUITE_ROOT / "OneWoW_QoL" / "OneWoW_QoL.toc").read_text(encoding="utf-8")
    qol = sum(
        1
        for line in qol_toc.splitlines()
        if (stripped := line.strip())
        and not stripped.startswith("#")
        and re.search(r"Modules[\\/]external[\\/][^\\/]+[\\/]module\.lua$", stripped, re.I)
    )
    _STATS = {"locales": locales, "modules": modules, "qol": qol, "hub": 1}
    return _STATS


_LUA_CACHE: dict[str, dict[str, str]] = {}


def load_lua_table(path: Path) -> dict[str, str]:
    key = str(path)
    cached = _LUA_CACHE.get(key)
    if cached is not None:
        return cached
    if not path.is_file():
        _LUA_CACHE[key] = {}
        return _LUA_CACHE[key]
    out: dict[str, str] = {}
    for match in LUA_KEY_RE.finditer(path.read_text(encoding="utf-8")):
        out[match.group(1)] = match.group(2).replace(r"\"", '"').replace(r"\n", "\n")
    _LUA_CACHE[key] = out
    return out


def addon_label(loc: str, key: str) -> str:
    if key == "MAIL":
        table = load_lua_table(SHARED_LOCALES / f"{loc}.lua")
    else:
        table = load_lua_table(CORE_LOCALES / f"{loc}.lua")
    return table.get(key) or load_lua_table(CORE_LOCALES / "enUS.lua").get(key) or key


def prefixes(rel_dir: str, slug: str) -> tuple[str, str]:
    page_parts = [p for p in rel_dir.replace("\\", "/").strip("/").split("/") if p]
    loc_parts = ([slug] if slug else []) + page_parts
    root = "" if not loc_parts else "../" * len(loc_parts)
    locale = "" if not page_parts else "../" * len(page_parts)
    return root, locale


def rewrite_wiki_href(target: str, locale: str) -> str | None:
    raw = target.strip()
    if raw.startswith("http://") or raw.startswith("https://") or raw.startswith("#"):
        return None
    page = raw.split("#", 1)[0].removesuffix(".md")
    if page.endswith("MODULES") or page.endswith("OneWoW_QoL/MODULES"):
        return f"{locale}features/qol/modules/index.html"
    archive = RELEASE_LINK_RE.fullmatch(page)
    if archive:
        slug = archive.group(1).lower().replace(".", "-")
        return f"{locale}changelog/{slug}/index.html"
    mapped = WIKI_HREF.get(page)
    if mapped:
        return locale + mapped
    return None


def rewrite_links(md: str, locale: str) -> str:
    def repl(match: re.Match[str]) -> str:
        text, target = match.group(1), match.group(2)
        rewritten = rewrite_wiki_href(target, locale)
        if rewritten is None:
            return match.group(0)
        return f"[{text}]({rewritten})"

    return WIKI_LINK_RE.sub(repl, md)


def strip_wiki_chrome(md: str) -> str:
    md = CENTER_IMG_RE.sub("", md)
    md = SOURCES_RE.sub("\n", md)
    return md.strip() + "\n"


def md_to_html(md: str) -> str:
    return markdown.markdown(
        md,
        extensions=["tables", "fenced_code", "sane_lists"],
        output_format="html",
    )


_FAQ_BLOCK_RE = re.compile(
    r"<(?P<tag>h[23]|p|ul|ol|pre|blockquote|table)(?P<attrs>\s[^>]*)?>(?P<body>.*?)</(?P=tag)>",
    re.DOTALL | re.IGNORECASE,
)


def faq_layout(html: str) -> str:
    """Group FAQ H2/H3 prose into sectioned accordion cards."""
    blocks = list(_FAQ_BLOCK_RE.finditer(html))
    if not blocks:
        return html

    lead: list[str] = []
    sections: list[dict] = []
    current: dict | None = None
    item: dict | None = None

    def close_item() -> None:
        nonlocal item
        if item is not None and current is not None:
            current["items"].append(item)
        item = None

    def close_section() -> None:
        nonlocal current
        close_item()
        if current is not None:
            sections.append(current)
        current = None

    for match in blocks:
        tag = match.group("tag").lower()
        raw = match.group(0)
        if tag == "h2":
            close_section()
            current = {"title": raw, "items": [], "rest": []}
        elif tag == "h3":
            if current is None:
                current = {"title": "", "items": [], "rest": []}
            close_item()
            item = {"q": match.group("body"), "body": []}
        elif item is not None:
            item["body"].append(raw)
        elif current is not None:
            current["rest"].append(raw)
        else:
            lead.append(raw)
    close_section()

    parts = list(lead)
    for section in sections:
        if section["items"]:
            parts.append('<section class="faq-group">')
            if section["title"]:
                parts.append(section["title"])
            parts.append('<div class="faq-list">')
            for index, entry in enumerate(section["items"]):
                opened = " open" if index == 0 else ""
                parts.append(f'<details class="faq-item"{opened}>')
                parts.append(f"<summary><h3>{entry['q']}</h3></summary>")
                parts.append('<div class="faq-answer">')
                parts.extend(entry["body"] or ["<p></p>"])
                parts.append("</div></details>")
            parts.append("</div></section>")
            parts.extend(section["rest"])
        else:
            if section["title"]:
                parts.append(section["title"])
            parts.extend(section["rest"])
    return "\n".join(parts)


def read_template(name: str) -> str:
    return (SITE / "templates" / name).read_text(encoding="utf-8")


def fill(template: str, mapping: dict[str, str]) -> str:
    out = template
    for key, value in mapping.items():
        out = out.replace("{{" + key + "}}", value)
    leftover = re.findall(r"\{\{[a-z_]+\}\}", out)
    if leftover:
        raise SystemExit(f"Unfilled template keys: {', '.join(sorted(set(leftover)))}")
    return out


def nav_attrs(active: str) -> dict[str, str]:
    keys = ("home", "features", "docs", "changelog", "download", "support")
    return {f"on_{name}": ' class="is-on"' if name == active else "" for name in keys}


IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".gif"}


def list_screenshots(slot: str) -> list[Path]:
    folder = SITE / "media" / "screenshots" / slot
    if not folder.is_dir():
        return []
    shots = [p for p in folder.iterdir() if p.is_file() and p.suffix.lower() in IMAGE_EXTS]
    shots.sort(key=lambda p: p.name.lower())
    return shots


def gallery_html(slot: str, root: str, loc: str, *, heading: bool = True) -> str:
    shots = list_screenshots(slot)
    title = t(loc, "shots_heading")
    if not shots:
        head = f"<h2>{title}</h2>" if heading else ""
        return (
            f'<section class="shots" data-slot="{slot}">{head}'
            f'<p class="shots-empty muted">{t(loc, "shots_empty")}</p></section>'
        )
    figs: list[str] = []
    for shot in shots:
        alt = shot.stem.replace("-", " ").replace("_", " ")
        src = f"{root}media/screenshots/{slot}/{shot.name}"
        figs.append(
            f'<figure class="shot"><a href="{src}" data-lightbox>'
            f'<img src="{src}" alt="{alt}" loading="lazy"></a>'
            f"<figcaption>{alt}</figcaption></figure>"
        )
    head = f"<h2>{title}</h2>" if heading else ""
    return (
        f'<section class="shots" data-slot="{slot}">{head}'
        f'<div class="shot-grid">{"".join(figs)}</div></section>'
    )


def support_card(
    title: str,
    body: str,
    href: str,
    btn: str,
    *,
    external: bool = False,
    closed: bool = False,
) -> str:
    if closed:
        return (
            f'<article class="support-card support-card-closed"><h3>{title}</h3>'
            f'<p>{body}</p><span class="btn btn-ghost is-closed">{btn}</span></article>'
        )
    rel = ' rel="noopener"' if external else ""
    return (
        f'<article class="support-card"><h3>{title}</h3><p>{body}</p>'
        f'<a class="btn btn-ghost" href="{href}"{rel}>{btn}</a></article>'
    )


def hreflang_tags(page_rel: str, origin: str) -> str:
    tags: list[str] = []
    origin = origin.rstrip("/")
    for _loc, slug, html_lang, _label in LOCALES:
        tags.append(
            f'<link rel="alternate" hreflang="{html_lang}" href="{page_url(origin, page_rel, slug)}">'
        )
    tags.append(f'<link rel="alternate" hreflang="x-default" href="{page_url(origin, page_rel, "")}">')
    return "\n  ".join(tags)


def og_locale_tags(current_html: str, page_rel: str, origin: str) -> str:
    tags: list[str] = []
    for _loc, slug, html_lang, _label in LOCALES:
        if html_lang == current_html:
            continue
        locale = OG_LOCALE.get(html_lang, html_lang.replace("-", "_"))
        tags.append(
            f'<meta property="og:locale:alternate" content="{locale}">'
        )
    return "\n  ".join(tags)


def lang_switcher(root: str, page_rel: str, current: str) -> str:
    links: list[str] = []
    current_label = "English"
    for code, slug, _html, label in LOCALES:
        href = f"{root}{slug + '/' if slug else ''}{page_rel}"
        cls = ' class="is-on"' if code == current else ""
        links.append(f'<a href="{href}"{cls}>{label}</a>')
        if code == current:
            current_label = label
    return (
        f'<details class="lang"><summary>{current_label}</summary>'
        f'<div class="lang-menu">{"".join(links)}</div></details>'
    )


def docs_note(loc: str) -> str:
    if loc == "enUS":
        return ""
    return f'<p class="note">{t(loc, "docs_english_note")}</p>'


def feature_cards(config: dict, loc: str, locale: str, root: str) -> str:
    cards: list[str] = []
    for feat in config["features"]:
        href = f"{locale}features/{feat['id']}/index.html"
        title = addon_label(loc, feat["title_key"])
        blurb = t(loc, feat["blurb_key"])
        icon = feat.get("icon") or ""
        icon_html = (
            f'<img class="card-icon" src="{root}media/features/{icon}" alt="" width="96" height="96">'
            if icon
            else ""
        )
        cards.append(
            f'<a class="card" href="{href}">{icon_html}<h3>{title}</h3><p>{blurb}</p></a>'
        )
    return "\n".join(cards)


def live_placeholder(loc: str) -> str:
    return f'<p class="muted">{t(loc, "live_loading")}</p>'


def curseforge_button(config: dict, loc: str) -> str:
    cf = config.get("curseforge_url") or ""
    if not cf:
        return ""
    return f'<a class="btn btn-ghost" href="{cf}" rel="noopener">{t(loc, "btn_curseforge")}</a>'


def html_attr(text: str) -> str:
    return (
        text.replace("&", "&amp;")
        .replace('"', "&quot;")
        .replace("<", "&lt;")
    )


def write_html(path: Path, html: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(html.replace("\n", "\n"), encoding="utf-8", newline="\n")


def render_shell(
    *,
    title: str,
    description: str,
    body: str,
    root: str,
    locale: str,
    loc: str,
    slug: str,
    html_lang: str,
    page_rel: str,
    config: dict,
    active: str,
) -> str:
    origin = site_origin(config)
    canonical = page_url(origin, page_rel, slug)
    og_image = f"{origin}/media/brand/onewow_icon.png"
    cf = config.get("curseforge_url") or ""
    cf_link = f'<a href="{cf}" rel="noopener">CurseForge</a>' if cf else ""
    notes = suite_notes()
    graph = [
        {
            "@type": "Organization",
            "@id": f"{origin}/#org",
            "name": "OneWoW",
            "legalName": "Ignored Society LLC",
            "url": f"{origin}/",
            "logo": og_image,
            "sameAs": [u for u in (config.get("github_url"), cf, config.get("discord_url"), config.get("app_url")) if u],
        },
        {
            "@type": "SoftwareApplication",
            "@id": f"{origin}/#app",
            "name": "OneWoW",
            "applicationCategory": "GameApplication",
            "operatingSystem": "World of Warcraft Retail 12.1+",
            "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
            "url": f"{origin}/",
            "downloadUrl": (config.get("downloads") or {}).get("current") or "",
            "softwareVersion": notes["version"],
            "description": t("enUS", "seo_home_description"),
            "author": {"@id": f"{origin}/#org"},
            "codeRepository": config.get("github_url") or "",
        },
        {
            "@type": "WebPage",
            "url": canonical,
            "name": title,
            "description": description,
            "isPartOf": {"@type": "WebSite", "name": "OneWoW", "url": f"{origin}/"},
        },
    ]
    return fill(
        read_template("base.html"),
        {
            "html_lang": html_lang,
            "title": title,
            "description": html_attr(description),
            "canonical": canonical,
            "og_image": og_image,
            "og_locale": OG_LOCALE.get(html_lang, "en_US"),
            "og_locales": og_locale_tags(html_lang, page_rel, origin),
            "json_ld": json_ld_script({"@context": "https://schema.org", "@graph": graph}),
            "body": body.rstrip() + "\n",
            "root": root,
            "locale": locale,
            "home": f"{locale}index.html",
            "skip": t(loc, "skip"),
            "nav_home_label": addon_label(loc, "HOME_TAB"),
            "nav_features": t(loc, "nav_features"),
            "nav_docs": t(loc, "nav_docs"),
            "nav_changelog": t(loc, "nav_changelog"),
            "nav_download": t(loc, "nav_download"),
            "nav_support": t(loc, "nav_support"),
            "nav_about": t(loc, "nav_about"),
            "nav_app": t(loc, "nav_app"),
            "nav_compare": t(loc, "nav_compare"),
            "nav_discord": t(loc, "nav_discord"),
            "footer_tag": t(loc, "footer_tag"),
            "discord_url": config["discord_url"],
            "app_url": config["app_url"],
            "github_url": config["github_url"],
            "curseforge_link": cf_link,
            "lang_switcher": lang_switcher(root, page_rel, loc),
            "hreflang": hreflang_tags(page_rel, origin),
            "live_loading": html_attr(t(loc, "live_loading")),
            "live_error": html_attr(t(loc, "live_error")),
            **nav_attrs(active),
        },
    )


def out_dir(base: Path, slug: str, rel_dir: str) -> Path:
    parts = [p for p in ((slug + "/" if slug else "") + rel_dir).split("/") if p]
    path = base
    for part in parts:
        path = path / part
    return path


def build_home(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    root, locale = prefixes("", slug)
    notes = suite_notes()
    version = notes["version"] or "—"
    changelog_link = f"{locale}changelog/index.html"
    excerpt = notes["excerpt"].replace("CHANGELOG_LINK", changelog_link)
    excerpt_html = notes_html(excerpt, locale, site_origin(config)) or live_placeholder(loc)
    body = fill(
        read_template("home.html"),
        {
            "hero_eyebrow": t(loc, "hero_eyebrow", version=version),
            "hero_eyebrow_tpl": html_attr(t(loc, "hero_eyebrow", version="{version}")),
            "hero_title": t(loc, "hero_title"),
            "hero_line2": t(loc, "hero_line2"),
            "hero_pitch": t(loc, "hero_pitch"),
            "live_loading": t(loc, "live_loading"),
            "dl_recommended": t(loc, "dl_recommended"),
            "dl_current_title": t(loc, "dl_current_title"),
            "dl_current_body": t(loc, "dl_current_body", version=version, meta=""),
            "dl_current_tpl": html_attr(t(loc, "dl_current_body", version="{version}", meta="{meta}")),
            "dl_in_progress": t(loc, "dl_in_progress"),
            "dl_nightly_title": t(loc, "dl_nightly_title"),
            "dl_nightly_body": t(loc, "dl_nightly_body", meta=""),
            "dl_nightly_tpl": html_attr(t(loc, "dl_nightly_body", meta="{meta}")),
            "current_zip": config["downloads"]["current"],
            "nightly_zip": config["downloads"]["nightly"],
            "btn_download_zip": t(loc, "btn_download_zip"),
            "btn_nightly_zip": t(loc, "btn_nightly_zip"),
            "btn_open_install": t(loc, "btn_open_install"),
            "curseforge_button": curseforge_button(config, loc),
            "root": root,
            "locale": locale,
            "stat_locales": str(suite_stats()["locales"]),
            "stat_locales_label": t(loc, "stat_locales_label"),
            "stat_modules": str(suite_stats()["modules"]),
            "stat_modules_label": t(loc, "stat_modules_label"),
            "stat_qol": str(suite_stats()["qol"]),
            "stat_qol_label": t(loc, "stat_qol_label"),
            "stat_hub": str(suite_stats()["hub"]),
            "stat_hub_label": t(loc, "stat_hub_label"),
            "app_url": config["app_url"],
            "app_eyebrow": t(loc, "app_eyebrow"),
            "app_title": t(loc, "app_title"),
            "app_lead": t(loc, "app_lead"),
            "app_card_roster_title": t(loc, "app_card_roster_title"),
            "app_card_roster": t(loc, "app_card_roster"),
            "app_card_progress_title": t(loc, "app_card_progress_title"),
            "app_card_progress": t(loc, "app_card_progress"),
            "app_card_storage_title": t(loc, "app_card_storage_title"),
            "app_card_storage": t(loc, "app_card_storage"),
            "app_card_collections_title": t(loc, "app_card_collections_title"),
            "app_card_collections": t(loc, "app_card_collections"),
            "btn_open_app": t(loc, "btn_open_app"),
            "what_you_get": t(loc, "what_you_get"),
            "what_you_get_lead": t(loc, "what_you_get_lead"),
            "feature_cards": feature_cards(config, loc, locale, root),
            "whats_new": addon_label(loc, "HOME_WHATS_NEW"),
            "whats_new_lead": t(loc, "whats_new_lead"),
            "full_changelog": t(loc, "full_changelog"),
            "changelog_excerpt": excerpt_html,
            "shots_hub_heading": t(loc, "shots_hub_heading"),
            "shots_hub_lead": t(loc, "shots_hub_lead"),
            "hub_gallery": gallery_html("hub", root, loc, heading=False),
            "support_title": t(loc, "support_title"),
            "support_home_lead": t(loc, "support_home_lead"),
            "nav_support": t(loc, "nav_support"),
        },
    )
    html = render_shell(
        title=t(loc, "seo_home_title"),
        description=t(loc, "seo_home_description"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel="index.html",
        config=config,
        active="home",
    )
    dest = out_dir(base, slug, "")
    write_html(dest / "index.html", html)


def build_features_index(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    root, locale = prefixes("features", slug)
    body = fill(
        read_template("features.html"),
        {
            "features_eyebrow": t(loc, "features_eyebrow"),
            "features_title": t(loc, "nav_features"),
            "features_lead": t(loc, "features_lead"),
            "feature_cards": feature_cards(config, loc, locale, root),
        },
    )
    html = render_shell(
        title=t(loc, "seo_features_title"),
        description=t(loc, "seo_features_description"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel="features/index.html",
        config=config,
        active="features",
    )
    write_html(out_dir(base, slug, "features") / "index.html", html)


def build_wiki_page(
    base: Path,
    config: dict,
    loc: str,
    slug: str,
    html_lang: str,
    wiki_name: str,
    rel_dir: str,
    heading: str,
    eyebrow: str,
    active: str,
    extra_md: str = "",
) -> None:
    root, locale = prefixes(rel_dir, slug)
    override = SITE / "pages" / slug / wiki_name if slug and wiki_name else None
    if extra_md:
        source = extra_md
        translated = False
    elif override and override.is_file():
        source = override.read_text(encoding="utf-8")
        translated = True
    else:
        source = (WIKI / wiki_name).read_text(encoding="utf-8")
        translated = False
    content = md_to_html(
        rewrite_links(rewrite_legacy_origin(strip_wiki_chrome(source), site_origin(config)), locale)
    )
    if wiki_name == "FAQ.md":
        content = faq_layout(content)
    parts = rel_dir.split("/")
    slot = parts[1] if parts[0] == "features" and len(parts) == 2 else ""
    body = fill(
        read_template("page.html"),
        {
            "eyebrow": eyebrow,
            "heading": heading,
            "docs_note": "" if translated else docs_note(loc),
            "gallery": gallery_html(slot, root, loc) if slot else "",
            "content": content,
            "prose_class": " faq" if wiki_name == "FAQ.md" else "",
        },
    )
    seo_keys = WIKI_SEO.get(wiki_name)
    if seo_keys:
        seo_title, seo_desc = t(loc, seo_keys[0]), t(loc, seo_keys[1])
    elif wiki_name == "":
        seo_title, seo_desc = t(loc, "seo_qol_modules_title"), t(loc, "seo_qol_modules_description")
    else:
        seo_title, seo_desc = f"{heading} · OneWoW", f"{heading} — OneWoW"
    html = render_shell(
        title=seo_title,
        description=seo_desc,
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel=f"{rel_dir}/index.html",
        config=config,
        active=active,
    )
    write_html(out_dir(base, slug, rel_dir) / "index.html", html)


def build_support(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    root, locale = prefixes("support", slug)
    email = config.get("support_email") or "support@onewow.net"
    cf = config.get("curseforge_url") or ""
    discord = config["discord_url"]
    wiki = config.get("github_wiki_url") or config["github_url"] + "/wiki"
    issue = config.get("github_new_issue_url") or config["github_url"] + "/issues/new"

    def card(
        title_key: str,
        body_key: str,
        href: str,
        btn_key: str,
        *,
        external: bool = False,
        closed: bool = False,
        **fmt: str,
    ) -> str:
        return support_card(
            t(loc, title_key),
            t(loc, body_key, **fmt),
            href,
            t(loc, btn_key),
            external=external,
            closed=closed,
        )

    ask = [
        card("support_faq_title", "support_faq_body", f"{locale}docs/faq/index.html", "btn_open_faq"),
        card("support_start_title", "support_start_body", f"{locale}docs/getting-started/index.html", "btn_open_start"),
        card("support_discord_title", "support_discord_body", discord, "btn_open_discord", external=True),
        card("support_email_title", "support_email_body", f"mailto:{email}", "btn_email", email=email),
    ]
    if cf:
        ask.append(card("support_curse_title", "support_curse_body", cf, "btn_open_curse", external=True))
    ask.append(
        card(
            "support_discuss_title",
            "support_discuss_body",
            "#",
            "btn_discuss_closed",
            closed=True,
        )
    )

    bug = [
        card("support_issue_title", "support_issue_body", issue, "btn_new_issue", external=True),
        card("support_email_title", "support_email_body", f"mailto:{email}", "btn_email", email=email),
        card("support_discord_title", "support_discord_body", discord, "btn_open_discord", external=True),
    ]
    if cf:
        bug.append(card("support_curse_title", "support_curse_body", cf, "btn_open_curse", external=True))

    help_cards = [
        card("support_install_title", "support_install_body", f"{locale}docs/install/index.html", "btn_open_install"),
        card("support_download_title", "support_download_body", f"{locale}download/index.html", "btn_open_download"),
        card("support_wiki_title", "support_wiki_body", wiki, "btn_open_wiki", external=True),
        card("support_discord_title", "support_discord_body", discord, "btn_open_discord", external=True),
        card("support_email_title", "support_email_body", f"mailto:{email}", "btn_email", email=email),
    ]

    body = fill(
        read_template("support.html"),
        {
            "support_eyebrow": t(loc, "support_eyebrow"),
            "support_title": t(loc, "support_title"),
            "support_lead": t(loc, "support_lead"),
            "support_ask_title": t(loc, "support_ask_title"),
            "support_ask_lead": t(loc, "support_ask_lead"),
            "support_bug_title": t(loc, "support_bug_title"),
            "support_bug_lead": t(loc, "support_bug_lead"),
            "support_help_title": t(loc, "support_help_title"),
            "support_help_lead": t(loc, "support_help_lead"),
            "ask_cards": "\n".join(ask),
            "bug_cards": "\n".join(bug),
            "help_cards": "\n".join(help_cards),
        },
    )
    html = render_shell(
        title=t(loc, "seo_support_title"),
        description=t(loc, "seo_support_description"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel="support/index.html",
        config=config,
        active="support",
    )
    write_html(out_dir(base, slug, "support") / "index.html", html)


def download_hosts_html(config: dict, loc: str) -> str:
    """Download sites: GitHub Releases + CurseForge now; Wago / WoWInterface once configured.

    Config slots (site/config.json "hosts"): {"github": url, "curseforge": url, "wago": url,
    "wowinterface": url}. An empty url leaves that site off the page.
    """
    hosts = dict(config.get("hosts") or {})
    hosts.setdefault("github", "https://github.com/RickyBry/OneWoW_Suite/releases")
    hosts.setdefault("curseforge", config.get("curseforge_url") or "")
    labels = (("curseforge", "CurseForge"), ("github", "GitHub Releases"),
              ("wago", "Wago Addons"), ("wowinterface", "WoWInterface"))
    items = []
    for key, label in labels:
        url = str(hosts.get(key) or "").strip()
        if url:
            items.append('<li><a class="btn btn-ghost" href="' + url + '" rel="noopener">' + label + '</a></li>')
    if not items:
        return ""
    return ('<section class="dl-hosts" data-hosts="download">'
            "<h2>" + t(loc, "dl_hosts_title") + "</h2>"
            '<ul class="dl-host-list">' + "".join(items) + "</ul></section>")


def build_download(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    root, locale = prefixes("download", slug)
    override = SITE / "pages" / slug / "Install.md" if slug else None
    if override and override.is_file():
        install_md = override.read_text(encoding="utf-8")
        install_note = ""
    else:
        install_md = (WIKI / "Install.md").read_text(encoding="utf-8")
        install_note = docs_note(loc)
    install = rewrite_links(strip_wiki_chrome(install_md), locale)
    cf_btn = curseforge_button(config, loc)
    body = fill(
        read_template("download.html"),
        {
            "download_eyebrow": t(loc, "download_eyebrow"),
            "download_title": t(loc, "download_title"),
            "download_lead": t(loc, "download_lead"),
            "docs_note": install_note,
            "dl_recommended": t(loc, "dl_recommended"),
            "dl_current_title": t(loc, "dl_current_title"),
            "dl_current_body": t(loc, "dl_current_body", version=suite_notes()["version"] or "—", meta=""),
            "dl_current_tpl": html_attr(t(loc, "dl_current_body", version="{version}", meta="{meta}")),
            "dl_in_progress": t(loc, "dl_in_progress"),
            "dl_nightly_title": t(loc, "dl_nightly_title"),
            "dl_nightly_body": t(loc, "dl_nightly_body", meta=""),
            "dl_nightly_tpl": html_attr(t(loc, "dl_nightly_body", meta="{meta}")),
            "current_zip": config["downloads"]["current"],
            "nightly_zip": config["downloads"]["nightly"],
            "btn_download_zip": t(loc, "btn_download_zip"),
            "btn_nightly_zip": t(loc, "btn_nightly_zip"),
            "curseforge_button": cf_btn,
            "download_hosts": download_hosts_html(config, loc),
            "live_loading": t(loc, "live_loading"),
            "content": md_to_html(install),
        },
    )
    html = render_shell(
        title=t(loc, "seo_download_title"),
        description=t(loc, "seo_download_description"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel="download/index.html",
        config=config,
        active="download",
    )
    write_html(out_dir(base, slug, "download") / "index.html", html)


def build_changelog(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    root, locale = prefixes("changelog", slug)
    notes = suite_notes()
    origin = site_origin(config)
    waiting = live_placeholder(loc)
    latest_md = ""
    if notes["shipped"]:
        title, body = notes["shipped"][0]
        latest_md = f"## {title}\n\n{body}\n"
    older_md = ""
    if len(notes["shipped"]) > 1:
        older_md = "\n".join(f"## {title}\n\n{body}\n" for title, body in notes["shipped"][1:])
    body = fill(
        read_template("changelog.html"),
        {
            "changelog_eyebrow": t(loc, "changelog_eyebrow"),
            "changelog_title": t(loc, "changelog_title"),
            "docs_note": docs_note(loc),
            "latest_update": t(loc, "latest_update"),
            "pending_work": t(loc, "pending_work"),
            "older_releases": t(loc, "older_releases"),
            "latest_html": notes_html(latest_md, locale, origin) or waiting,
            "pending_html": notes_html(notes["pending"], locale, origin) or waiting,
            "older_html": notes_html(older_md, locale, origin) or waiting,
        },
    )
    html = render_shell(
        title=t(loc, "seo_changelog_title"),
        description=t(loc, "seo_changelog_description"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel="changelog/index.html",
        config=config,
        active="changelog",
    )
    write_html(out_dir(base, slug, "changelog") / "index.html", html)
    shipped = notes["shipped"]
    fallback = notes_html(
        f"## {shipped[0][0]}\n\n{shipped[0][1]}\n" if shipped else notes["pending"],
        locale,
        origin,
    ) or f'<p class="muted">{t(loc, "live_loading")}</p>'
    build_changelog_archive(
        base,
        config,
        loc,
        slug,
        html_lang,
        "changelog/release",
        t(loc, "changelog_title"),
        fallback,
    )
    for version, arch_slug, path in notes["archives"]:
        source = path.read_text(encoding="utf-8")
        content = notes_html(strip_wiki_chrome(source), locale, origin)
        build_changelog_archive(
            base,
            config,
            loc,
            slug,
            html_lang,
            f"changelog/{arch_slug}",
            version,
            content or fallback,
        )


def build_changelog_archive(
    base: Path,
    config: dict,
    loc: str,
    slug: str,
    html_lang: str,
    rel_dir: str,
    heading: str,
    content: str,
) -> None:
    root, locale = prefixes(rel_dir, slug)
    body = fill(
        read_template("changelog-archive.html"),
        {
            "eyebrow": t(loc, "changelog_eyebrow"),
            "heading": heading,
            "docs_note": docs_note(loc),
            "content": content,
        },
    )
    html = render_shell(
        title=f"{heading} · OneWoW" if heading != t(loc, "changelog_title") else t(loc, "seo_changelog_title"),
        description=t(loc, "seo_changelog_description"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel=f"{rel_dir}/index.html",
        config=config,
        active="changelog",
    )
    write_html(out_dir(base, slug, rel_dir) / "index.html", html)


def build_qol_modules(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    md = MODULES.read_text(encoding="utf-8")
    md = re.sub(r"^# .+\n+", "", md)
    build_wiki_page(
        base,
        config,
        loc,
        slug,
        html_lang,
        "",
        "features/qol/modules",
        t(loc, "page_qol_modules"),
        addon_label(loc, "MODULE_QOL"),
        "features",
        extra_md=md,
    )


def build_notfound(base: Path, config: dict) -> None:
    loc, slug, html_lang = "enUS", "", "en"
    root, locale = prefixes("", slug)
    body = fill(
        read_template("notfound.html"),
        {
            "root": root,
            "home": "index.html",
            "locale": locale,
            "discord_url": config["discord_url"],
            "not_found_title": t(loc, "not_found_title"),
            "not_found_lead": t(loc, "not_found_lead"),
            "not_found_home": t(loc, "not_found_home"),
            "nav_download": t(loc, "nav_download"),
            "nav_discord": t(loc, "nav_discord"),
        },
    )
    html = render_shell(
        title="404",
        description=t(loc, "not_found_title"),
        body=body,
        root=root,
        locale=locale,
        loc=loc,
        slug=slug,
        html_lang=html_lang,
        page_rel="index.html",
        config=config,
        active="home",
    )
    write_html(base / "404.html", html)


def copy_static(out: Path) -> None:
    css_dir = out / "css"
    css_dir.mkdir(parents=True, exist_ok=True)
    shutil.copy2(SITE / "css" / "site.css", css_dir / "site.css")
    js_dir = out / "js"
    js_dir.mkdir(parents=True, exist_ok=True)
    shutil.copy2(SITE / "js" / "site.js", js_dir / "site.js")
    brand = out / "media" / "brand"
    brand.mkdir(parents=True, exist_ok=True)
    for src, name in BRAND_FILES:
        if src.is_file():
            shutil.copy2(src, brand / name)
    features_dir = out / "media" / "features"
    features_dir.mkdir(parents=True, exist_ok=True)
    config = load_config()
    for feat in config["features"]:
        icon = feat.get("icon")
        if not icon:
            continue
        src = FEATURE_ICONS / icon
        if not src.is_file():
            raise SystemExit(f"Missing suite feature icon: {src}")
        shutil.copy2(src, features_dir / icon)
    shots_src = SITE / "media" / "screenshots"
    shots_dst = out / "media" / "screenshots"
    if shots_src.is_dir():
        shutil.copytree(
            shots_src,
            shots_dst,
            dirs_exist_ok=True,
            ignore=shutil.ignore_patterns(".gitkeep"),
        )


def collect_page_rels() -> list[str]:
    rels = [
        "index.html",
        "features/index.html",
        "download/index.html",
        "changelog/index.html",
        "changelog/release/index.html",
        "support/index.html",
        "features/qol/modules/index.html",
    ]
    for _wiki, rel_dir, _heading, _eyebrow, _active in WIKI_PAGES:
        rels.append(f"{rel_dir}/index.html")
    for _version, arch_slug, _path in suite_notes()["archives"]:
        rels.append(f"changelog/{arch_slug}/index.html")
    return rels


def write_sitemap(out: Path, config: dict) -> None:
    origin = site_origin(config)
    lastmod = suite_notes()["lastmod"]
    chunks: list[str] = []
    for rel in collect_page_rels():
        alts = []
        for _code, slug, html_lang, _label in LOCALES:
            alts.append(
                f'    <xhtml:link rel="alternate" hreflang="{html_lang}" href="{page_url(origin, rel, slug)}"/>'
            )
        alts.append(
            f'    <xhtml:link rel="alternate" hreflang="x-default" href="{page_url(origin, rel, "")}"/>'
        )
        alt_xml = "\n".join(alts)
        for _code, slug, _html, _label in LOCALES:
            chunks.append(
                "  <url>\n"
                f"    <loc>{page_url(origin, rel, slug)}</loc>\n"
                f"    <lastmod>{lastmod}</lastmod>\n"
                f"{alt_xml}\n"
                "  </url>"
            )
    xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"\n'
        '        xmlns:xhtml="http://www.w3.org/1999/xhtml">\n'
        + "\n".join(chunks)
        + "\n</urlset>\n"
    )
    write_html(out / "sitemap.xml", xml)


def write_extras(out: Path, config: dict) -> None:
    write_html(
        out / ".htaccess",
        "\n".join(
            [
                "DirectoryIndex index.html",
                "ErrorDocument 404 /404.html",
                "RewriteEngine On",
                "RewriteBase /",
                "RewriteCond %{REQUEST_FILENAME} !-f",
                "RewriteCond %{REQUEST_FILENAME} !-d",
                "RewriteRule ^(ko|fr|de|es|es-mx|ru|zh-cn|zh-tw|pt|it)/changelog/r[0-9][0-9a-z.-]*/index\\.html$ /$1/changelog/release/index.html [L]",
                "RewriteCond %{REQUEST_FILENAME} !-f",
                "RewriteCond %{REQUEST_FILENAME} !-d",
                "RewriteRule ^changelog/r[0-9][0-9a-z.-]*/index\\.html$ /changelog/release/index.html [L]",
                "RewriteCond %{THE_REQUEST} \\s/+(.*/)?index\\.html[\\s?]",
                "RewriteRule ^(.*)index\\.html$ /$1 [R=301,L]",
                "",
            ]
        ),
    )
    write_html(
        out / "robots.txt",
        f"User-agent: *\nAllow: /\nSitemap: {site_origin(config)}/sitemap.xml\n",
    )
    write_sitemap(out, config)


def build_locale(base: Path, config: dict, loc: str, slug: str, html_lang: str) -> None:
    build_home(base, config, loc, slug, html_lang)
    build_features_index(base, config, loc, slug, html_lang)
    build_download(base, config, loc, slug, html_lang)
    build_changelog(base, config, loc, slug, html_lang)
    build_support(base, config, loc, slug, html_lang)
    build_qol_modules(base, config, loc, slug, html_lang)
    for wiki_name, rel_dir, heading_key, eyebrow_key, active in WIKI_PAGES:
        if heading_key.startswith("MODULE_") or heading_key == "MAIL":
            heading = addon_label(loc, heading_key)
        else:
            heading = t(loc, heading_key)
        build_wiki_page(
            base,
            config,
            loc,
            slug,
            html_lang,
            wiki_name,
            rel_dir,
            heading,
            t(loc, eyebrow_key),
            active,
        )


def build(out: Path) -> None:
    if out.exists():
        for child in out.iterdir():
            if child.name in {".ftpquota", "wow2.xyz", "cgi-bin", ".well-known"}:
                continue
            if child.is_dir():
                shutil.rmtree(child, ignore_errors=True)
                if child.exists():
                    shutil.rmtree(child, ignore_errors=True)
            elif child.exists():
                child.unlink(missing_ok=True)
    out.mkdir(parents=True, exist_ok=True)

    config = load_config()
    copy_static(out)
    write_extras(out, config)
    build_notfound(out, config)
    for loc, slug, html_lang, _label in LOCALES:
        build_locale(out, config, loc, slug, html_lang)
    stats = suite_stats()
    print(
        f"Built OneWoW site in {len(LOCALES)} locales -> {out} "
        f"[{stats['locales']} languages, {stats['modules']} modules, "
        f"{stats['qol']} QoL features, {stats['hub']} hub]"
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Build the onewow.net static site from Suite sources.")
    parser.add_argument(
        "--out",
        type=Path,
        default=SITE_ROOT / "_site",
        help="Output directory (default: site/_site)",
    )
    parser.add_argument(
        "--cname",
        default="onewow.net",
        help="Custom domain for GitHub Pages CNAME file (empty to skip)",
    )
    args = parser.parse_args()
    if not SUITE_ROOT.is_dir():
        raise SystemExit(
            f"Suite repo not found at {SUITE_ROOT}. Set ONEWOW_SUITE if it lives elsewhere."
        )
    out_dir = args.out.resolve()
    build(out_dir)
    (out_dir / ".nojekyll").write_text("", encoding="utf-8")
    if args.cname.strip():
        (out_dir / "CNAME").write_text(args.cname.strip() + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
