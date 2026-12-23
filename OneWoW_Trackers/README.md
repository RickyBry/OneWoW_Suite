# OneWoW - Trackers

**Customizable tracker lists for guides, dailies, weeklies, todos, and farm value. Pin lists as overlays, auto-complete steps from game events, and share lists with friends.**

---

## Features

### Tracker Lists
- Create lists by type: guide, daily, weekly, todo, repeating, or farm value. Repeating lists clear after a custom hour interval.
- Organize with topic-folder categories, favorites, and filters (including hide completed)
- Author sections and steps; import, export, and share lists. **Edit** on a tracker, section, or step sets Faction, profession, and calendar event. Those hide unmatched sections and steps on the pinned window; the Trackers tab still shows every section and step so you can edit them.
- Bundled presets and example lists to get started quickly

### Auto-Tracking
- Many step types auto-complete from game events: quests, renown, vault slots, professions, transmog, kills/loot, coordinates, exploration, custom timers, and more. Open-world rares use Kill a Rare or Boss; dungeon and raid bosses use Kill a Dungeon or Raid Boss (fill during the fight or just after). Rare Quest tracks the hidden loot lock: fill from target, search by name, or use the Midnight Zone Rares preset. Click a rare to set a waypoint when spawn coords are known.
- Daily, weekly, repeating (hour interval), or one-time reset rules; optional account-wide progress

### Pinned Overlays & Map
- Click the pin on a list or in its detail toolbar to show or remove its floating progress window. The pin comes to the front. Choose **Edit** to change the icon, Faction, or show the pin only for characters in selected Roles. If nothing on the pin applies to this character, the window says so.
- Hover over each pinned tracker for its own opacity slider, **Lock Move**, **Lock Resize**, and **Hide Scrollbar**. The scrollbar appears when needed by default. You can still scroll with the mouse wheel when it's hidden.
- Use **minimize** on the title bar, or double-click / Shift-click the bar, to show only the title bar. The X matches the other pinned windows.
- For lists with steps, **Hide completed** hides finished steps and **Hide pin when done** hides the window until reset once every visible step is complete. Farm value trackers have no completion options.
- World-map pins for coordinate steps on pinned lists

### Farm Value
- Track unbound bag items with quantity, unit price, and total value
- Session snapshot mode ("count from now") or full bag totals
- Watchlist you curate, or every unbound stack in bags
- Pricing follows QoL > Tooltips > Value (Auction House and optional TradeSkillMaster)

### Settings
- Open **Settings > Trackers** in the hub
- Pinned list scale (50% to 200%) applies to every pinned overlay
- Weekly reset region override (auto-detect or US/EU/Asia)

---

## Installation

Copy the folders into the AddOns folder for the game you play:
- Retail: `World of Warcraft\_retail_\Interface\AddOns\`
- WoW Forever: `World of Warcraft\_forever_\Interface\AddOns\`

The game loads the matching TOC automatically.

1. Extract the `OneWoW_Trackers` folder into that AddOns folder
2. Extract the `OneWoW` folder (required dependency) to the same directory
3. Restart World of Warcraft or type `/reload` in-game
4. Open via the OneWoW hub **Tracker** tab or `/1wt`

## Requirements

- **OneWoW** — Core hub addon (required)
- **TradeSkillMaster** / **Auctionator** — Optional; farm value pricing

## Slash Commands

- `/1wt` — Open Trackers (hub tab or standalone window)

## Documentation

Contributor reference: [Docs/ARCHITECTURE.md](Docs/ARCHITECTURE.md). Direction parking lot (not committed scope): [Docs/TRACKERS_IDEAS.md](Docs/TRACKERS_IDEAS.md). Suite docs: [OneWoW/Docs/README.md](../OneWoW/Docs/README.md).

## Localization

Supports all 11 suite locales — see [LOCALES.md](../OneWoW/Docs/LOCALES.md).

## Contributing

See [CONTRIBUTING.md](../CONTRIBUTING.md).

## Support

**Website:** https://onewow.net/

**Report issues:** Through Discord community or our website

## OneWoW Suite

Part of the [OneWoW Suite](../README.md). See the suite README for the full addon catalog and install guide.

---

**Author:** Ignored Society LLC

**Website:** https://onewow.net/

**License:** See [LICENSE.md](LICENSE.md). Copyright (c) 2024 Ignored Society LLC. All rights reserved.
