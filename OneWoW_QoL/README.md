# OneWoW - Quality of Life

**Toggleable helpers for automation, UI, social, combat, and vendors. Turn each one on or off in QoL Features.**

Open **OneWoW → Quality of Life** or type `/1wqol`. Full module catalog: [MODULES.md](MODULES.md).

---

## Automation

Hands-off helpers for repairs, looting, mounts, quests, and cinematics.

- **Auto Repair** — repair at merchants (optional guild bank)
- **Fast Loot** — loot corpses and chests as soon as the window opens
- **Auto Mount** — mount when you start moving; smart terrain and dismount rules
- **Auto Open** — open containers from your bags (skips bank/mail/vendor and locked items)
- **Fast Forward** — skip movies and cinematics (hold a modifier to watch)
- **Mythic+ Keystone** — slot your keystone when the receptacle opens, if the slot is empty and the keystone is in your bags (Retail)
- **Quest Tools** — auto-accept, turn-in, reward highlight, quest gossip (hold a modifier to skip, or require it first)
- **Untrack Completed Achievements** — clear stuck achievement tracking slots on login
- **Screenshot On Achievement** — capture achievement toasts to Screenshots
- **Spell Ranks** — replace a lower action-bar rank after combat when you learn a higher rank; macros stay unchanged (Forever)

## Interface

UI panels, map tools, bars, and screen customization.

- **AFK Panel** — full-screen AFK overlay with the same Character Card and Zone Card as ESC (portrait + faction, weekly bars, Item Alert icons), plus an Info card in the same style (summary strip, icons, and bars for alerts, reset timers, profession weeklies, and more). Optional dock background. If Zones Catalog is not loaded, the Zone Card says so.
- **Auto Delete** — skip typing DELETE when destroying items
- **ESC Menu Panel** — Character Card (portrait + faction, mail, durability, auction attention, Great Vault, Trading Post, Housing Endeavors), Zone Card (this place's collections and Item Alert icons), and a portal strip beside the ESC menu. Hover mail, durability, or the cart for details; click to open that window. Item Alert puts hits left of | and the rest on the right. Hover an icon for the list or note; click to open it. Click the Character Card to open the character screen, or the Zone Card to open that zone in Catalog. If Zones Catalog is not loaded, the card says so; left-click still opens that zone, right-click loads the pack and refreshes the card.
- **Bag Bar** — movable bar of bag items matched by keyword expression
- **Quest Item Bar** — clickable quest-item buttons with sorting and filters ([details](Modules/external/questitembar/README.md))
- **Professions Panel** — expansion skills, recipe counts, and first-craft tracking beside the profession window (Retail)
- **Crafting Orders** — Craftable now / Missing mats / Recipe Unlearned on the profession orders page; Compact View and OneWoW prices by default; click Order, Gold, Profit / Loss, or Time to sort; starting an order keeps that row in place; column width sliders and hide list scrollbar in Features; add missing mats to a Shopping List; start, craft, and complete from one button (Retail)
- **Character Info Sheet** — ilvl, enchants, gems, and durability on the character sheet
- **Coords Display** — map coordinates near the minimap (right-click to copy)
- **Cursor Enhancer** — ring and optional mouse trail
- **Frame Mover** — reposition Blizzard frames; Ctrl+Scroll to scale
- **Hide Combat Error Spam** — suppress common red combat error text
- **Inspect Gear** — gear list on inspect; save to Notes (Retail)
- **Icon Designer Button** — search and filter game icons for macros, bank tabs, guild bank tabs, equipment sets, and transmog outfits
- **LFG Lockouts** — raid and dungeon lockouts beside Group Finder (Retail)
- **Map (Mini) Tools** — minimap shape, border, clock, zoom, and layout
- **Map (World) Tools** — world map reveal, tints, coordinates, and comfort options
- **Minimap Addon Collector** — themed container for minimap addon buttons. Hover opens the grid or fan, left-click opens OneWoW, and right-click opens AddOns.
- **Player Mounts** — show mounts/forms other players are using
- **Prey Hunt Bar** — prey hunt progress bar for the current zone (Retail)
- **Reputation Tracker** — session total and reputation left on faction gain chat; off until you turn it on
- **Wayguide** — distance and a click-through marker for your tracked quest or user waypoint; an edge arrow when that target is off screen (Forever)

## Social

Group and interaction automation.

- **Auto-Accept Party Invites** — from trusted sources you configure
- **Auto-Accept Ready Check** — confirm ready automatically
- **Auto-Accept Resurrection** — accept rezzes (skipped in combat)
- **Auto-Accept Summon** — accept warlock and summoning-stone requests
- **Auto-Decline Duels** — dismiss duel popups

## Combat

Nameplate helpers for questing.

- **Quest Plates** — quest icon and objective progress on the nameplate of a mob that still counts for a quest you are on

## Economy

Auction House, gems, and vendor convenience.

- **Auction House - Current Expansion** — filter AH to current-expansion items on open (Retail)
- **Gem Helper** — list bag gems that fit the open socket; click a gem to pick it up (Retail)
- **Vendor Panel** — junk filters and quick sell at vendor windows

## Utility

Companion, clipboard, fishing, and consumable tools.

- **Companion Pet** — summon a random favorite companion a few seconds after the game removes yours; stays away if you dismiss it yourself
- **Copy Text** — copy tooltip or UI text under the cursor (`/1wcopytext`, `/1wct`)
- **Fishing tools** — secure button equips a pole, applies a lure, and casts; lowers music, ambience, and dialog while you fish (Forever)
- **Level consumables** — secure buttons use the best food, drink, bandage, or mana item in your bags for your level (Forever)

## Built-in (always available)

These ship with QoL core code (not separate external modules):

- **Toggles** — searchable list of current game Options (gameplay, interface, nameplates, combat text, camera, chat, audio, graphics). Star a row to keep it at the top.
- **Tooltips** — Collections status on the item type line, plus optional Item Tracker (where it is / where to get it when that Catalog pack is already loaded)
- **Toast notifications** — New Collections (loot of uncollected collectibles), Upgrade Alerts, instance, and note alerts (`Features/`)
- **Portal hub data** — hearthstones, teleports, and custom portals integrated with ESC Panel and the [OneWoW](../OneWoW/README.md) hub (`Portals/`)

---

## Customization

### Modular system
Each external module toggles independently. See [MODULES.md](MODULES.md) for all 45 modules (Retail 41 / Forever 37), folder paths, and module ids.

### Theme support
All QoL UI integrates with suite-wide themes via **OneWoW** — switch instantly with no reload.

### Language support
Supports all 11 suite locales — see [LOCALES.md](../OneWoW/Docs/LOCALES.md).

## Documentation

- [MODULES.md](MODULES.md) — full external module catalog (by category)
- [DEVELOPERS.md](DEVELOPERS.md) — authoring new modules
- [OneWoW/Docs/README.md](../OneWoW/Docs/README.md) — suite technical docs

---

## Installation

1. Extract the `OneWoW_QoL` folder to your `World of Warcraft\_retail_\Interface\AddOns\` or `World of Warcraft\_forever_\Interface\AddOns\` directory, matching the game you play
2. Extract the `OneWoW` folder (required dependency) to the same directory
3. Restart World of Warcraft or type `/reload` in-game
4. Type `/1wqol` to open the addon

## Requirements

- **OneWoW** - Required as the core hub addon

## Slash Commands

- `/1wqol` - Open Quality of Life
- `/1wbb` - Toggle the Bag Bar module (QoL must be loaded)
- `/1wcopytext` / `/1wct` - Copy Text (only while that module is enabled)

## Localization

Supports all 11 suite locales — see [LOCALES.md](../OneWoW/Docs/LOCALES.md).

## Contributing

See [CONTRIBUTING.md](../CONTRIBUTING.md). Original modules: set `author` in
`module.lua` to your name ([DEVELOPERS.md](DEVELOPERS.md),
[MODULE_CREDITS.md](../MODULE_CREDITS.md)).

## Support

**Website:** https://onewow.net/

**Report issues:** Through Discord community or our website

## OneWoW Suite

Part of the [OneWoW Suite](../README.md). See the suite README for the full addon catalog and install guide.

---

**Author:** Ignored Society LLC

**Website:** https://onewow.net/

**License:** See [LICENSE.md](LICENSE.md). Copyright (c) 2024 Ignored Society LLC except third-party files and community modules that name their own license (listed in the suite MODULE_CREDITS file). All rights reserved.
