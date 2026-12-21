**OneWoW Bags** replaces (or sits alongside) the default bag UI with one window for backpack, bags, and reagent bag — categories, search, and suite themes.

**Requires:** [OneWoW](Home) core. Enable **Bags** under [Manage Features](Getting-Started).

**Open:** `/1wbags` (see [Slash commands](Slash-Commands)). `/1wbags explore` opens Explorer.

---

## What you can do

### One window

* Backpack, character bags, and reagent bag in a single layout
* Rarity coloring, free-slot count, resize the window, and scale bags, personal bank, warband bank, and guild bank separately
* Suite themes from OneWoW settings

### View modes

* **List** — flat scan
* **Category** — grouped by type (and your custom categories)
* **Bag** — grouped by which bag the item is in
* **Tab** — grouped by bank or guild bank tab

### Categories

* Built-in groups (equipment, consumables, reagents, recipes, junk, and more)
* **Custom categories** — your own rules, including search expressions
* Pin specific items into a category; drag-and-drop where the UI allows. Sort those pinned items by name or item ID.
* Optional special rows such as **Recent Items** and junk handling

Category **search rules** use the same language as the search bar — see [Search syntax](Bags-Search-Syntax).

### Search and filters

* Type in the search bar to filter what you see
* Plain text matches names; `#keywords`, operators, and properties unlock advanced filters
* Optional **Expansion** dropdown on the header bar (enable in Bags settings) — pick one or more expansions; the filter clears when you close the window
* Save frequent expressions as **Search Shortcuts** (hub: **OneWoW Settings → Search Shortcuts**; Bags also has a Save control on the search bar)

Full reference: [Search syntax](Bags-Search-Syntax).

### Convenience

* Auto-open at vendors, and auto-close bags and bank when you leave a vendor, bank, or guild bank (when enabled)
* Lock window position
* Highlight recently acquired items
* Optional Shopping List integration for what you still need
* **Usage** on Bags settings: **Full replacement** uses OneWoW bags and banks. **Explorer only** leaves live bags to Blizzard or another addon. Bag keys, the minimap button, and `/1wbags` then open Explorer. **Custom** keeps the Bags, Bank, and Guild Bank replacement switches.
* **Explorer** on the Bags or Bank window shows a saved inventory. The side list has warband bank, tracked characters, and guild banks. The view is read-only.

### Layout tweaks

* Icon size, columns, and a scale slider shared across bags and banks
* **Tab** view on bank, warband bank, and guild bank keeps items in their slots so you can move them and leave gaps. **List** still sorts.
* **Compact categories** can pack groups side by side. **Compact Category Gap** sets the space between those groups on bags and banks.
* **Short Expansion Names** (Display): short labels like BC, Wrath or Mid in expansion filters and expansion category headers
* Sort and grouping options (global and per-category where available)
* Recent-item highlight duration

### Settings

Bags settings are grouped as Usage, Display, Chrome, Items, Categories, and Integrations. Shared options such as overlays, quality borders, empty slots, search, and the header bar have a **Bags** switch and a **Bank** switch on the same row. Search, header, and expansion filter also have an **Explorer** switch. **Show Explorer List** hides the character list. **Item Overlays** and **Quality Border** are separate.

---

## Setup checklist

1. Install `OneWoW` and `OneWoW_Bags` ([Install](Install)).
2. Enable **Bags** in Manage Features.
3. Open Bags with `/1wbags` and pick a view mode you like.
4. Skim [Search syntax](Bags-Search-Syntax) — start with the quick-start table.
5. Create a custom category or saved search when you outgrow typing the same filter every time.

---

## Related

* [Search syntax](Bags-Search-Syntax)
* [Slash commands](Slash-Commands)
* [Shopping List](Shopping-List)
* [QoL](QoL) — overlays and other UI helpers that can use the same search language

### Sources

* [OneWoW_Bags/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Bags/README.md) — player feature overview
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md) — Bags slash commands
