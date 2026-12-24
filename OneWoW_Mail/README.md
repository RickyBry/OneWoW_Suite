# OneWoW - Mail

**Collect and compose mail, then plan shipments of items or gold to characters and roles. Manage the same shipments in Mail and Shopping List.**

---

## Features

### Mailbox shell
Replaces the default mailbox UI while you are at a mailbox:
- **Inbox** — in the **Collect** bar, choose **All**, **Gold**, or **Items**. **Collect By** immediately collects mail from the category you choose: AH Sold, AH Bought, AH Cancelled, AH Expired, or Other. It doesn't filter the list.
- Select mail to show **Collect Selected**, **Return**, and **Delete**. **Cancel** appears during collection. Click a letter to open its details. Shift-click a letter to collect it or Ctrl-click to return it. Turn on **Expiry sort** above the list to see expiring mail first.
- Expandable mail details (body and attachments) where there is something to preview
- Richer Auction House invoice breakdown when that mail type is recognized
- **Compose** — browse recipients beside **To** and drag items into Bags-style attachment slots. Mail blocks self-mail and records rejections in Activity.
- **Safe Mode** (off by default) — confirm unfamiliar recipients before sending from Compose or manually sending a shipment to a character. Cancel keeps your draft. Tracked alts, guildmates and characters you whispered in the last 30 minutes of this session skip the prompt. Automatic shipments and role targets are unchanged.
- **Activity** — review collect and send results, then process or discard pending shipments. Tabs that don't fit move into **More**. While reviews are pending, Activity stays visible with their count.
- **Settings** (gear) — choose whether to collect gold, items, or both automatically when opening a mailbox. Auto-collect runs before shipments.
- **Use WoW mailbox** in Settings switches to the default mailbox without turning Mail off. Auto-collect and shipment auto-run pause in that mode. Use **One UI**, `/1wmail`, or the minimap button to switch back.

### Shipments

Open **Shipments** in Mail or [Shopping List](../OneWoW_ShoppingList/README.md) to create, edit, or check progress on any shipment. You can plan anywhere, but manual sends require an open mailbox. Delete asks you to confirm removing the shipment from both windows. It won't remove Farming items or recall mail.

**Quick Shipment (crate)**

- Start on the character who will send the items. Check **From**, choose a tracked alt, and drop in items or enter their IDs. Set a quantity for each. **Shopping List > Farming > Create Shipment** fills in the first item and quantity for you.
- **Until Filled** resumes partial sends until the total is met. **Until Stopped** repeats on each visit. **Only mail what's needed** tops up the recipient using known bags, personal bank, non-C.O.D. inbox items and mail in transit, not shared banks.
- **Review before sending** starts on. Open the named sender's OneWoW mailbox and choose **Activity > Process** to send. Turn review off to send automatically. Existing Farming orders keep sending automatically.
- Choose **Advanced Settings** to convert the shipment while keeping its sender and progress.

**Advanced Shipment (envelope)**

- Target a **character** or a **role** (suite Roles & Alts — AltTracker hub not required)
- Choose **Specific items** for exact items and quantities or **Search rules** to match bag items with Bags search syntax (`#` keywords, operators, saved searches). Soulbound items are always excluded.
- Per-item rules: leave some on this character, cap send amount, or **top up** the target using known alt inventory (bags, bank, Warband Bank, optional guild bank; includes non-C.O.D. attachments in the inbox and in transit)
- Gold rules: keep / cap / restock on the recipient
- Role distribute modes: fill first, round-robin, or equal split
- **Other realms** (under the target): Send keeps today's full letter. Cancel shipment sends nothing when someone outside this realm group cannot take the whole letter, and Activity says who. Warbound items only still sends the full letter inside this realm group, and sends Warbound items to your alts on other realms. Connected realms count as this realm. Existing shipments stay on Send until you change them.
- Send manually or schedule a run once per game session or on every mailbox visit. Scheduled runs can wait for review on **Activity** or send immediately.
- Skip role members already successfully shipped this session

---

## Installation

Copy the folders into the AddOns folder for the game you play:
- Retail: `World of Warcraft\_retail_\Interface\AddOns\`
- WoW Forever: `World of Warcraft\_forever_\Interface\AddOns\`

The game loads the matching TOC automatically.

1. Extract the `OneWoW_Mail` folder into that AddOns folder
2. Extract the `OneWoW` folder (required dependency) to the same directory
3. (Recommended) Keep `OneWoW_AltTracker_Storage` and `OneWoW_AltTracker_Character` available — Manage Features can pull them with Mail for alt addressing, restock, and in-transit tracking
4. Restart World of Warcraft or type `/reload` in-game
5. Enable **Mail** under OneWoW **Manage Features**
6. Open a mailbox, or type `/1wmail`

## Requirements

- **OneWoW** — Core hub addon (required)
- **OneWoW_AltTracker_Storage** / **OneWoW_AltTracker_Character** — Recommended for shipments that top up alts and track mail in transit (pulled when Mail is enabled; AltTracker hub not required)

## Slash Commands

- `/1wmail` — Toggle the Mail UI shell. At a mailbox on WoW UI, switches back to One UI.

## Localization

Supports all 11 suite locales — see [LOCALES.md](../OneWoW/Docs/LOCALES.md).

## Documentation

- Player wiki: [Mail](https://github.com/RickyBry/OneWoW_Suite/wiki/Mail)
- Search expressions: [OneWoW_Bags/Docs/SEARCH_SYNTAX.md](../OneWoW_Bags/Docs/SEARCH_SYNTAX.md) (player wiki: [Bags Search Syntax](https://github.com/RickyBry/OneWoW_Suite/wiki/Bags-Search-Syntax))
- Contributor architecture: [Docs/ARCHITECTURE.md](Docs/ARCHITECTURE.md)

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
