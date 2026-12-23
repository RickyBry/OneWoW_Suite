# OneWoW - Shopping List

**A shopping and crafting list manager. Build lists to track what you need to buy, craft, or farm — and see what you already have, on this character or across your account.**

---

## Features

### Shopping List Management

- Create multiple shopping lists (Main List plus your own).
- Add items by ID, by drag-and-drop from your bags, or by importing a pasted list (name-based imports become "unresolved" entries that can be resolved later by the **Scan All** button).
- Set per-item quantities. Each list also has a multiplier — bumping the list quantity scales every item's required count.
- Status colors at a glance show what you have vs. need:
  - **Green** — your bags, personal bank and Warband Bank cover the need.
  - **Blue** — you also need items from other characters or guild banks to cover the need.
  - **Yellow** — partial coverage.
  - **Red** — none owned.
- Hover an item's status to see exact locations (which character, bank tab, guild bank, etc.).
- Per-item right-click menu: move to another list, send to the Farming List, or create a craft order from the item.
- Item names are left-aligned on one line. Counts appear when the list opens and move below long names without shifting the quantity or action buttons.

### Farming List

One account-wide list on the **Farming** tab, grouped by where to get the item. Select a row for item info, where you already have copies, where to get it when Catalog packs are already loaded, a buy-instead vendor notice, Auction House search, a note, and a quantity. Send a farm row to a shopping list. Notes Collectibles Farming intent adds the item here when we can resolve an item id. Want stays on the Notes record.

Select a Farming item and choose **Create Shipment** to open a Quick shipment with that item and quantity filled in.

### Shipments

With [Mail](../OneWoW_Mail/README.md) enabled, **Shipments** gives you the same list and controls in both windows. Plan anywhere, but open a mailbox to send manually. Delete warns that the shipment will disappear from both windows. Farming items and mail already sent stay put.

- **Quick Shipment** (crate) — check the sender, pick a tracked alt, and add items by ID or drag-and-drop. Set each quantity. **Until Filled** resumes partial sends. **Until Stopped** repeats on each mailbox visit. **Only mail what's needed** tops up personal stock, including incoming mail but not shared banks.
- New Quick shipments wait for **Activity > Process** at the named sender's OneWoW mailbox. Turn off **Review before sending** for automatic sends. Existing Farming orders keep sending automatically.
- **Advanced Shipment** (envelope) — set a schedule, target a character or role, and send gold or items. Choose **Search rules** or **Specific items**. **Advanced Settings** converts a Quick shipment while keeping the sender and progress.

### Multiple Lists

- A pinned **Main List** that cannot be deleted.
- Set any list as the default (loaded on open).
- Favorite lists float to the top of the sidebar.
- Rename, delete, export, and import lists from the right-click menu.
- Auto-generated **Craft Order** sub-lists nest under their parent in the sidebar when you use the **Craft** icon (see Crafting Integration). User-created sub-lists are not exposed in the UI yet — see [TODO.md](TODO.md).

### Crafting Integration

In the in-game Profession crafting page, three buttons appear under the schematic:

- **Make List** — create a new list named after the recipe and populate it with the recipe's reagents.
- **Add to Active** — add the recipe's reagents to the current default/active list.
- **Add to List** — pick any existing list to add the reagents to.
- **Shift-click** any of the three buttons to enter how many crafts to add (materials scale accordingly).

With **OneWoW_CatDB_TradeSkillDB** installed, click **Craft** on an item row to compare recipes before adding materials, even for a single recipe. Recipes your characters know appear first. Hover over a recipe to see who knows it.

Each row shows recipe details on the left and materials on the right. In narrow windows, materials stack below the recipe. Each material shows **owned / needed** and highlights any shortage. Counts follow the list's **Search Alts** setting and treat quality variants of the same reagent as interchangeable.

Click a recipe to create a `Craft: <item>` sub-list with its reagents. Ordering the same item again under the same parent list merges the quantities.

### Crafting Orders Integration

When the Profession Orders page is open, dedicated buttons on the order details let you push the order's reagents into a list, mirroring the crafting page workflow. The QoL Crafting Orders overlay can also add missing crafter reagents from the browse list (active list, Make List, or pick a list).

### Bag Integration

- A cart icon appears on bag (and other item) slots holding items that are on any list. Configure it under QoL Overlays (icon, position, vendor, Auction House). Optional: only when you still need more.
- Toggleable Auction House quick-search button anchored to the bag UI.
- Toggleable in-bag "open Shopping List" button.
- Extra bag / profession / Auction House buttons can be turned off in Shopping List settings.

### Tooltip Integration

Item tooltips show the needed/owned counts whenever the item is on a list.

### Cross-Character Support (with Storage / Character data)

- With **Search Alts** off, the list counts your bags, personal bank and Warband Bank.
- Turn it on to also count your other characters' bags and personal banks and all tracked guild banks. Each guild bank counts once.
- Bank and alt counts use the latest scans from `OneWoW_AltTracker_Storage`. Without it, only your current character's bags count. Storage can run with Shopping List even if the AltTracker hub is off.

### Loot Alerts

A chat alert prints when an item from any of your lists drops into your bags, with a 60-second per-item cooldown to avoid spam.

### Customization

- Suite-wide color themes (managed in **OneWoW** settings — affects all OneWoW addons together).
- Quick-access minimap button (registered through the **OneWoW** hub).
- Optional confirmation dialogs for deletes (item delete, list delete) — both can be silenced via "Don't ask again".

---

## Installation

Copy the folders into the AddOns folder for the game you play:
- Retail: `World of Warcraft\_retail_\Interface\AddOns\`
- WoW Forever: `World of Warcraft\_forever_\Interface\AddOns\`

The game loads the matching TOC automatically.

1. Extract the `OneWoW_ShoppingList` folder into that AddOns folder.
2. Extract the `OneWoW` folder (required dependency) to the same directory.
3. Restart World of Warcraft or type `/reload` in-game.
4. Type `/1wsl` in-game to open the addon.

## Requirements

- **OneWoW** — Core hub addon (required).
- **OneWoW_Mail** — Provides **Shipments** and **Create Shipment** from Farming.
- **OneWoW_AltTracker_Storage** — Optional. Enables alt / personal-bank / guild-bank scanning (pulled when ShoppingList is enabled in Manage Features; AltTracker hub not required).
- **OneWoW_CatDB_TradeSkillDB** — Optional. Enables the **Craft** button on
  item rows, alt-recipe-knowledge lookup, and quality-variant reagent matching.
  Does not require the Catalog hub UI.

## Slash Commands

- `/1wsl` — toggle the main window.
- `/1wsl show` — show the main window.
- `/1wsl hide` — hide the main window.
- `/1wsl add <itemID>` — add an item to the active list.
- `/1wsl farm` — open the Farming tab.
- `/1wsl help` — print the command list.

## Keybindings

Configurable under WoW's **Key Bindings** menu under the **OneWoW** category:

- **Toggle Shopping List Window**
- **Show Shopping List Window**

## Localization

Supports all 11 suite locales — see [LOCALES.md](../OneWoW/Docs/LOCALES.md).

## Contributing

See [CONTRIBUTING.md](../CONTRIBUTING.md).

## Support

**Website:** https://onewow.net/

**Report issues:** Through the Discord community or the website above.

## OneWoW Suite

Part of the [OneWoW Suite](../README.md). See the suite README for the full addon catalog and install guide.

---

**Author:** Ignored Society LLC

**Website:** https://onewow.net/

**License:** See [LICENSE.md](LICENSE.md). Copyright (c) 2024 Ignored Society LLC. All rights reserved.
