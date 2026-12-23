# OneWoW AltTracker: Character

> **See also:** [OneWoW/Docs/ARCHITECTURE.md](../../OneWoW/Docs/ARCHITECTURE.md) §6 (store access rules)

Load-on-demand character collector for OneWoW AltTracker. It writes per-character snapshots (and a few account-wide buckets) into `OneWoW_AltTracker_Character_DB`. There is no standalone UI. Install lives in the [suite README](../../README.md).

**RequiredDeps:** `OneWoW`, `OneWoW_AltTracker`. Retail loads `OneWoW_AltTracker_Character.toc`; Forever loads `OneWoW_AltTracker_Character_Forever.toc`. `Flavor/Retail/Load.lua` or `Flavor/Forever/Load.lua` sets `ns.Flavor`.

## What it collects

`Modules/DataManager.lua` owns collection. `CollectAllData` runs the modules below for the logged-in character. Action bars are collected only when `CollectActionBars` is called.

| Module | Stored on | Collects |
| --- | --- | --- |
| `CharacterBasics.lua` | `charData` | Name, realm, GUID, level, class, race, sex, faction, title, `lastLogin` |
| `CharacterStats.lua` | `charData.stats` | Primary stats, armor, attack power, crit, haste, mastery, spec. Retail also stores versatility and hero spec. Secret values are stored as nil. Skipped while `OneWoW.Restriction.IsAddonRestricted()`. |
| `PlayTime.lua` | `charData.playTime` | Total and this-level play time. `RequestTimePlayed` is throttled (default 300s) and gated by `settings.enablePlaytimeTracking`. The write happens on `TIME_PLAYED_MSG`. |
| `XPProgression.lua` | `charData.xp` | Current/max XP, rested XP, rest state, resting, XP-disabled |
| `Location.lua` | `charData.location` | Zone, subzone, bind location, map ID, x/y. Hearth map is captured when the character is standing at the bind, then shared with same-bind alts that have no hearth map yet. |
| `Guild.lua` | `charData.guild` | Guild name, rank, rank index, guild faction standing. Cleared when the character is not in a guild. |
| `Economy.lua` | `charData.money`, `moneyBank`, `currencies` | Character gold, personal-bank gold, and currency rows keyed by currency ID |
| `Equipment.lua` | `charData.equipment`, `itemLevel`, `itemLevelColor` | Equipped slots 1-19: link, ID, name, quality, item level, durability, enchant, sockets, set ID |
| `Weeklies.lua` | `charData.weeklies`; Retail `account.weeklies.tradingPost` | Weekly profession quests on the character. Trading Post progress is account-wide and Retail-only. |
| `Housing.lua` | Retail `account.housing` | Owned houses, current house, level/favor, budgets, rewards, neighborhood endeavor, owned decor. No interiors. Forever does not collect housing. |
| `ActionBars.lua` | `charData.specs`, `macros`, `keybinds`; root `actionBarSets` | Per-spec action bars and pet bar, account and character macros, keybinds. Named sets live on the SavedVariables root. |

Gameplay refresh events (registered on DataManager's local frame): level, spec/talents, name, money/currency, XP/rest, zone/hearth, guild/faction, equipment, `TIME_PLAYED_MSG`. Retail also listens for housing events.

## Lifecycle

`Core/Core.lua` calls `OneWoW:BootStore`. Core owns `ADDON_LOADED` / `PLAYER_LOGIN` / `PLAYER_ENTERING_WORLD`; this unit does not register those events.

- **OnAddonLoaded:** ensure `OneWoW_AltTracker_Character_DB`, `MergeMissing` from `ns.DatabaseDefaults`, then `ns:InitializeDatabase()` (canonical character keys and action-bar `sourceChar` keys).
- **onLogin:** `DataManager:Initialize()` and `RegisterEvents()`. BootStore then signals data-ready.
- **onEnteringWorld:** `DataManager:OnEnteringWorld()` collects all data after a 1 second delay.

`sortField` is `lastLogin`. Character keys are `Name-Realm`.

## SavedVariables

**Name:** `OneWoW_AltTracker_Character_DB`

```lua
OneWoW_AltTracker_Character_DB = {
    characters = {
        ["CharName-RealmName"] = { --[[ per-character snapshot ]] },
    },
    account = {
        housing = { --[[ Retail ]] },
        weeklies = { tradingPost = { --[[ Retail ]] } },
    },
    settings = {
        enablePlaytimeTracking = true,
        playtimeThrottle = 300,
        enableDataCollection = true,
    },
    settingsProfiles = {},
    actionBarSets = {},
}
```

Cross-unit readers use `OneWoW_AltTracker_Character_API`. They do not read `_DB` (see §6 above).

## Public API

Published from `Core/API.lua` as `OneWoW_AltTracker_Character_API` (dot-functions):

| Function | Purpose |
| --- | --- |
| `GetCharacterData(charKey)` | Stored snapshot for one character |
| `GetAllCharacters()` | Live `charKey -> charData` map |
| `GetCurrentCharacterKey()` | Key for the logged-in player |
| `DeleteCharacter(charKey)` | Remove one character's stored data |
| `CollectActionBars()` | Collect action bars, macros, and keybinds for the current character |
| `GetActionBarsModule()` | `ns.ActionBars` (save/restore layouts, macros, keybinds). The hub action-bars tab drives it with colon-methods. |
| `ForceDataCollection()` | Full `CollectAllData` pass for the current character |

## Files

```
OneWoW_AltTracker_Character/
├── OneWoW_AltTracker_Character.toc
├── OneWoW_AltTracker_Character_Forever.toc
├── Flavor/Retail/Load.lua
├── Flavor/Forever/Load.lua
├── Locales/*.lua
├── Core/Database.lua
├── Core/API.lua
├── Core/Core.lua
├── Modules/CharacterBasics.lua
├── Modules/CharacterStats.lua
├── Modules/PlayTime.lua
├── Modules/XPProgression.lua
├── Modules/Location.lua
├── Modules/Guild.lua
├── Modules/Economy.lua
├── Modules/Equipment.lua
├── Modules/ActionBars.lua
├── Modules/Housing.lua
├── Modules/Weeklies.lua
├── Modules/DataManager.lua
├── OneWoW_AltTracker_Character.lua
└── SelfTest.lua
```
