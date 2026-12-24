After [Install](Install), use this path to get a working setup quickly. OneWoW runs on Retail and WoW Forever. Copy folders into the AddOns folder for the game you play:
- Retail: `World of Warcraft\_retail_\Interface\AddOns\`
- WoW Forever: `World of Warcraft\_forever_\Interface\AddOns\`

The game loads the matching TOC automatically.

## Open the hub

In chat, type:

* `/1w`

That toggles the OneWoW hub window: portals, settings, and a section menu for every feature you have enabled.

## First-run wizard

On a fresh install, OneWoW can open a **feature picker** so you choose which modules to load. The same panel lives under hub settings as **Manage Features**.

* Re-open Manage Features anytime from the Home section link, or **Settings → Manage Features**
* You can change your mind later — enabling or disabling modules is normal

## Manage Features

Open **Manage Features** from the hub (Home link or Settings):

* Turn on only what you use (Bags, QoL, AltTracker, Catalog, and so on)
* **Apply** can load a feature now. Turning one off stops it loading on your next login or reload.
* For **Catalog** and **AltTracker**, keep their companion `OneWoW_CatDB_*` / `AltTracker_*` folders installed; they feed the parent feature and have no separate player UI of their own. Turning Catalog off also stops those Catalog packs from loading. Turn an expansion on to use it on every Catalog tab. Opening Zones, NPCs, Quests, or Item Search loads that data. Catalog data is one addon per expansion, plus Other and Tradeskills. On WoW Forever, Classic and Tradeskills Catalog packs load. Other Catalog packs currently load on Retail.
* **Notes** lists **OneWay Pins** under Notes so you can turn that feature off without unloading Notes.
* If a feature is not installed, click it on **Home** or **Manage Features**. The popup lets you enable it when the folder is already there, or copy the CurseForge link to install it. After you add the folders, reload.
* If you enable a feature that WoW cannot load until reload, Home asks you to reload the UI and gives a **Reload UI** button.

Configure each enabled addon from its hub tab or its [slash command](Slash-Commands).

### Set up several characters from one login

1. Under **Apply to**, pick **All characters**, choose your usual features, and click **Apply**.
2. In **Settings >> Roles & Alts**, create a role such as Crafters and assign characters. In **Manage Features**, pick that role and change just the features its members need. New members inherit those choices too.
3. Pick an individual alt to make exceptions. For each feature, the character's own choice wins, then the first role with a choice, then **All characters**. Use the arrows in **Roles & Alts** to change role priority.

**Customized** marks a character or role with overrides. Choose **Reset overrides**, then **Apply**, to return to inherited choices. Editing an offline alt or role does not reload your current character. Changes take effect on the next login. If a feature is disabled in WoW's **AddOns** list, enable it there first.

### Character Lists

In **Settings >> Roles & Alts**, preview class colors, realm, level, and guild rank. Names always appear. Matching names show their realms even if you hide the realm. **Include guild members** adds guildmates to recipient suggestions in [Mail](Mail), not to your settings targets. You can still type a recipient directly.

## What the core hub already does

Even with no optional modules, **OneWoW** includes:

* **Portal hub** — teleports, portals, and hearthstones in one place (favorites, filters, one-click use)
* **Item status on hover** — collections, item level, junk, protected, quest, crafting, transmog, bind type, and more
* **Collection toasts** — alerts when you loot an uncollected collectible (and when you learn mounts, pets, or toys), plus gear-upgrade toasts when those features are on
* **Enhanced tooltips** — collection status, notes, tracking hints, recipe status, categories. Vendor price and Item Tracker (where it is / where to get it) are configurable under tooltip settings. Source lines show when that Catalog pack is already loaded.
* **Title-bar search** — type a setting, item, or short question in the hub search box or the floating search bar. Results are grouped by name. Click a toggle or value to change it, or Alt-click to open that page.
* **Shared themes** across OneWoW windows
* **Theme - Icon** on Settings >> Display picks the crest. Seasonal follows a US, EU, or Asia holiday set, can follow the in-game calendar, and uses a backup crest on a quiet day.
* **Eleven locales** — in-game text follows your WoW client language
* **Update notice** — if someone near you has a newer OneWoW, chat, a popup, and Home Needs attention tell you. Update via [CurseForge](Install) or [onewow.net](https://onewow.net/).
* **Back and Forward** — title-bar arrows remember the last few sections and tabs you opened this session, plus the quest, NPC, or vendor you were on. Closing the window starts a fresh trail.
* **Favorite pages** — click the star to save a page or remove it. Choose **Favorites** in the first dropdown and a saved page in the second. In tab mode, open **Favs** after Settings. Drag a page there to reorder it or right-click to change its icon. Favorites appears only when at least one saved page is available. Pages from unloaded addons reappear when those addons load.
* **Bug Report** — Settings lists **BUG REPORT** at the bottom of the left list. Press here to report copies everything needed. The last three reports stay on that page. See [Bug Report](Bug-Report).

## Suggested first session

1. Run the wizard / Manage Features and enable the modules you care about.
2. Glance at hub settings for theme and tooltip preferences.
3. If you use Bags, open them and try a simple search (full guide: [Bags](Bags), [Search syntax](Bags-Search-Syntax)).
4. Bookmark [Slash commands](Slash-Commands) for quick opens later.

## Related

* [Slash commands](Slash-Commands)
* [Bug Report](Bug-Report)
* [Release notes](Release-Notes)
* [FAQ](FAQ)
* Feature pages in the sidebar

### Sources

* [README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/README.md) — suite overview and Manage Features model
* [OneWoW/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW/README.md) — hub features (portals, tooltips, toasts, search)
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md) — slash command inventory (full registry; Home cards + Command Options show the canonical subset)
