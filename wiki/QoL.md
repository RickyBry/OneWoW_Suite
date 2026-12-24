**OneWoW QoL** is a set of **toggleable** quality-of-life modules — automation, UI helpers, social, combat, and economy. Enable only what you want; each module turns on or off independently.

**Requires:** [OneWoW](Home) core. Enable **QoL** under [Manage Features](Getting-Started).

**Open:** `/1wqol` (see [Slash commands](Slash-Commands))

---

## How to use it

1. Open QoL from the hub or a slash command.
2. Browse modules by category and turn on the ones you need.
3. Configure options on each module’s panel.
4. Themes and locales follow suite-wide OneWoW settings.

Module shortcuts (when QoL is loaded):

* `/1wbb` — toggle **Bag Bar**
* `/1wcopytext` / `/1wct` — **Copy Text** (only while that module is enabled)

## Toggles

QoL has a **Toggles** tab (not a module). It is a searchable list of current game Options: gameplay, interface, nameplates, combat text, camera, chat, audio, and graphics. Star a row to keep it at the top. Changes write the same settings as Esc > Options.

## Tooltips

QoL has a **Tooltips** tab (not a module toggle).

* **Collections** puts Collected or Not Collected on the item type line. Show status for non-collectable items also marks items that are not a collectible.
* **Item Tracker** adds **Where it is** (bags, bank, alts, and so on) and **Where to get it** (quest, vendor, instance, profession). Source lines appear only when that Catalog pack is already loaded this session. Hovering an item does not load packs.
* Turn individual lines on or off under QoL → Tooltips → Item Tracker.

## Waypoints

**Waypoint arrow** is in Settings (not a QoL tab). It chooses where a click sends a coordinate: the Blizzard map pin, or TomTom when that addon is enabled.

* TomTom shows Not Detected until it is loaded, and cannot be turned on then.
* Turning TomTom off uses the Blizzard map pin again.
* The same choice covers tracker steps, OneWay Pins, vendors, NPCs, and hearth.
* The arrow name is the step, pin, vendor, NPC, or place you clicked.

---

## Module categories (overview)

Open a module in QoL Features for its own options. The list below is the short version.

### Automation

* **Auto Repair** — repair at a merchant. Optional fallback to the other purse.
* **Fast Loot** — loot as soon as the window opens. Optional hide of the loot window, and a solo bind-on-pickup confirm.
* **Auto Mount** — mount when you start moving. Forever can show flight-path ETA.
* **Auto Open** — open containers from your bags. Skips bank, mail, vendor, and locked items.
* **Fast Forward** — skip movies and cinematics. Hold a modifier to watch. Retail can hide or mute the talking head.
* **Mythic+ Keystone** — slot your keystone when the receptacle opens, if the slot is empty and the keystone is in your bags. Retail.
* **Quest Tools** — accept, turn in, and handle quest gossip. Hold a modifier to skip, or require that modifier first.
* **Untrack Completed Achievements** — clear stuck completed achievements on login.
* **Screenshot On Achievement** — save a screenshot when an achievement toast appears.
* **Spell Ranks** — after combat, replace a lower action-bar rank when you learn a higher rank of that spell. Macros stay unchanged. Forever.

### Interface

* **AFK Panel** — full-screen AFK overlay with the same Character Card and Zone Card as ESC, plus an Info card.
* **Auto Delete** — skip typing DELETE when destroying items.
* **ESC Menu Panel** — Character Card, Zone Card, and a portal strip beside the ESC menu.
* **Bag Bar** — movable bar of bag items matched by [search expressions](Bags-Search-Syntax).
* **Quest Item Bar** — clickable quest-item buttons.
* **Professions Panel** — expansion skills, recipe counts, and first-craft tracking beside the profession window. Retail.
* **Crafting Orders** — Craftable now, Missing mats, and Recipe Unlearned on the profession orders page. On by default. Retail.
* **Character Info Sheet** — item level, enchants, gems, and durability on the character sheet.
* **Coords Display** — map coordinates near the minimap. Right-click to copy.
* **Cursor Enhancer** — ring around the cursor, with an optional trail.
* **Frame Mover** — drag Blizzard frames. Ctrl+Scroll scales them.
* **Hide Combat Error Spam** — hide common red combat error text.
* **Icon Designer Button** — Icon Designer on the Blizzard picker for macros, bank tabs, equipment sets, and transmog outfits.
* **Inspect Gear** — gear list on inspect. Save it to Notes. Retail.
* **LFG Lockouts** — raid and dungeon lockouts beside Group Finder. Retail.
* **Map (Mini) Tools** — minimap shape, border, clock, zoom, and layout.
* **Map (World) Tools** — world map reveal, tints, coordinates, and comfort options.
* **Minimap Addon Collector** — gather addon minimap buttons into one container. Hover opens the grid or fan. Left-click opens OneWoW. Right-click opens AddOns, with OneWoW units and the other addons on this character. Show 1W, Show 1W Database, and Show Disabled sit under the search bar. While it is on, the OneWoW minimap button stays hidden unless you turn Show OneWoW minimap button on.
* **Player Mounts** — show the mount or form another player is using.
* **Prey Hunt Bar** — prey hunt progress for the current zone. Retail.
* **Reputation Tracker** — session total and reputation left on faction gain chat. Off until you turn it on.
* **Wayguide** — distance and a click-through marker for your tracked quest or user waypoint. An arrow sits at the screen edge when that target is off screen. Forever.

### Social

* **Auto-Accept Party Invites** — from trusted sources you choose.
* **Auto-Accept Ready Check**
* **Auto-Accept Resurrection** — skipped in combat.
* **Auto-Accept Summon**
* **Auto-Decline Duels**

### Combat

* **Quest Plates** — quest icon and objective progress on the nameplate of a mob that still counts for a quest you are on.

### Economy

* **Auction House — Current Expansion** — filter to current expansion items when the Auction House opens. Retail.
* **Gem Helper** — list gems in your bags that fit the open socket. Click a gem to pick it up. Retail.
* **Vendor Panel** — junk filters and quick sell. Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.

### Utility

* **Companion Pet** — summon a random favorite companion a few seconds after the game removes yours. If you dismiss the pet yourself, it stays away until you summon one again.
* **Copy Text** — copy tooltip or UI text under the cursor, copy a chat window, and turn website and Discord addresses into copy links.
* **Fishing tools** — a secure button equips a pole, applies a lure, and casts. Music, ambience, and dialog are lowered while you fish. Forever.
* **Level consumables** — secure buttons use the best food, drink, bandage, or mana item in your bags for your level. Forever.

Built-in with QoL, not separate toggles: collection and upgrade toasts, instance and note alerts, and the Portals hub / ESC strip. Portals settings cover hearthstone toy, season flyouts, and a Group Finder teleport prompt after you join a dungeon.

There are **45** modules in the catalog. Retail shows 41. Forever shows 37. The full labeled catalog lives in the repo ([MODULES.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_QoL/MODULES.md)).

---

## Tips

* Start with a few modules (Repair, Fast Loot, Quest Tools) before enabling everything.
* Open **Details** on a module to see who wrote it.
* Bag Bar and similar tools use the same expression language as Bags — see [Search syntax](Bags-Search-Syntax).
* Hold the Quest Tools modifier (Shift by default) on a quest, turn-in, or gossip dialog when you want to handle it yourself. Quest Automation can instead require that key before those actions run.

## Related

* [Slash commands](Slash-Commands)
* [Catalog](Catalog)
* [Bags search syntax](Bags-Search-Syntax)
* [Getting started](Getting-Started)

### Sources

* [OneWoW_QoL/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_QoL/README.md)
* [OneWoW_QoL/MODULES.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_QoL/MODULES.md)
* [MODULE_CREDITS.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/MODULE_CREDITS.md)
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md)
