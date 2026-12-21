**OneWoW AltTracker** is account-wide character tracking — gold, storage, gear, professions, auctions, progress, and more — without logging into every alt for a quick look.

**Requires:** [OneWoW](Home) core. Enable **AltTracker** under [Manage Features](Getting-Started). Install the companion `OneWoW_AltTracker_*` data folders for full coverage.

**Open:** `/1wat` (see [Slash commands](Slash-Commands)).

---

## What you can do

| Area | Highlights |
|------|------------|
| **Summary** | Account gold, characters, factions/realms, guild and rank, collection totals, rested, playtime |
| **Progress** | Quests/campaigns, levels, zones, expansion milestones |
| **Items / storage** | Search bags, banks, warband, guild, mail, and auctions across alts. Click a bags or bank location to open it in Bags Explorer. |
| **Equipment** | Equipped gear, item levels, sets, comparisons |
| **Professions** | Skill levels, recipes learned, specializations, materials |
| **Auctions** | Active auctions/bids, sales, mail gold, history and filters |
| **Financials** | Income/expense tracking, sources, profit/loss over time |
| **Items** | Browse the full inventory, search across alts, or check for duplicates. Expand an item to see quantities by location. Auction prices fill in as you browse. |
| **Profiles** | Backup/restore action bars, macros, keybinds (multi-spec); restore all bars, one bar (with remap), or a selected set of bars |
| **Lockouts** | Raid/dungeon/M+ style lockouts and weekly planning |

Exact tabs depend on which companion data stores you have enabled.

---

## Companion data stores

These folders feed AltTracker (no separate player UI of their own). Enable them with AltTracker in Manage Features:

* **Storage** — bags, banks, warband, guild, mail contents
* **Character** — profiles and equipment
* **Professions** — skills, recipes, cooldowns
* **Collections** — mounts, pets, toys, transmog (and related progress data)
* **Endgame** — M+, delves, endgame progress
* **Auctions** — auction house listings
* **Accounting** — gold and currency balances

Log into each character periodically so their data stays fresh. Open banks/AH when you want those views updated.

### Checking mail

Click a character's mail icon to see every message loaded at the last mailbox visit. A new mail alert can appear before you open the mailbox. It doesn't update the list. If you see **No inbox scan on record** after an update, open that character's mailbox once to refresh the list, even if it's empty.

With Storage mail tracking on, a successful send to a tracked alt appears as **In transit** without logging in to the recipient. This includes manual mail from either mailbox and automatic shipments. Check the mail icon for the sender, items and quantities. The next inbox scan replaces matching incoming letters with confirmed mail.

AltTracker and the AFK and Esc cards count unexpired messages still in the inbox, even if you've read them. Incoming mail is separate from that count.

---

## Tips

* Summary guild and rank come from the last time you logged into that character.
* You do not need the AltTracker hub open for other suite features that only need Storage (for example [Shopping List](Shopping-List) alt scanning).
* Themes follow suite-wide OneWoW settings.
* Progress shows the current season and patch under the overview. **Options** on that bar is the picker: raids, Mythic+, and weeklies follow the season; turn currencies on or off, add extras by ID, and edit world-boss quests. Log into each alt once after you add a currency so quantities store.
* Progress Raids counts bosses from raid lockouts and the Adventure Guide for each difficulty. Tidebound Grotto includes the weekly World kill. Log into each alt once so those kills store.

## Related

* [Shopping List](Shopping-List)
* [Catalog](Catalog)
* [Bags](Bags) — Explorer for saved bags and banks
* [Slash commands](Slash-Commands)

### Sources

* [OneWoW_AltTracker/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_AltTracker/README.md)
* [README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/README.md) — AltTracker data-store catalog
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md)
