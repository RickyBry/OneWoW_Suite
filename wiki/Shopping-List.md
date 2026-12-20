**OneWoW Shopping List** tracks what you need to buy, craft, or farm and shows what you already own. Use **Shopping** for named lists, **Farming** for the account-wide list grouped by source, and **Shipments** to manage the same shipments as [Mail](Mail).

**Requires:** [OneWoW](Home) core. Enable **Shopping List** under [Manage Features](Getting-Started).

**Open:** `/1wsl` (see [Slash commands](Slash-Commands))

Open **Settings** from the gear beside **Close**. If the title bar is hidden, the gear sits beside the tabs.

---

## Lists and status colors

* Keep the pinned **Main List** and add your own lists. Click the star on the right to mark a favorite or the house to choose the default list.
* Right-click a list and choose **Customize icons**. **List icon** marks the list itself. **Reminder icon** marks items you still need, and **Completion icon** marks items you have enough of. Choose **No icon** to clear that one choice.
* Rename, import, or export lists.
* Add items by ID, drag from bags, or paste a list (unresolved names can be fixed with **Scan All**)
* Per-item quantities plus a list multiplier that scales everything
* The curved left edge and item ring show ownership: **green** (enough here), **blue** (enough with other characters or guild storage), **yellow** (some but not enough), **red** (none). Shopping lists include their crafting orders. An empty list or one with unresolved items has no status color.
* Hover over an item for locations and a box of available shortcuts. Click the item or **+** to show its locations below the row. Right-click for actions including **Send to Farm**. With the Auction House open, Shift-click to search for that item.
* Item names line up on the left and stay on one line. Counts appear when you open the list, underneath longer names. Type the desired quantity and press Enter. For an unresolved name, enter its item ID in the separate **ID** field and press Enter.

Slash extras: `show` / `hide` / `help` / `add <itemID>` / `farm` on any Shopping List alias.

---

## Farming List

All your characters share one Farming list. When you send an item to Farm from elsewhere in OneWoW, look for it under its source on the left. Select it to see what you own and where to get more. Right-click a group heading to change or clear its icon.

Scroll the right side to see owned copies and their locations, known sources, and vendor options. You can edit the note or quantity and search the Auction House when it's open.

* Send a farm row to a shopping list you pick (adds that quantity)
* Right-click a Shopping row and choose **Send to Farm**
* Notes Collectibles **Farming** intent adds that item here when we can resolve an item id. **Want** stays on the Notes record

## Shipments

With [Mail](Mail) enabled, open **Shipments** in either window to create, edit, or check progress on any shipment. You can plan anywhere. Manual sending requires an open mailbox.

* **Quick Shipment** (crate) — on the sender, choose a tracked alt. Drag in items or enter IDs, then set each quantity. **Farming > Create Shipment** starts here with the selected item and quantity filled in.
* **Advanced Shipment** (envelope) — choose a character or role, set a schedule, and send gold or items. For items, use **Search rules** or a list of **Specific items**. Choose **Advanced Settings** on a Quick shipment to convert it without losing the sender or progress.

For a Quick shipment, **Until Filled** sends the total over as many visits as needed. **Until Stopped** repeats on each visit. Check **Only mail what's needed** to top up the recipient's personal supplies. If BeBe needs 100 cloth, has 30 and already has 20 coming in the mail, Ricky sends at most 50. Shared banks don't count.

New Quick shipments have **Review before sending** on. At the named sender's OneWoW mailbox, choose **Activity > Process** to send. Turn review off for automatic sends. Existing Farming orders keep sending automatically.

Delete asks you to confirm removal from both Shopping List and Mail. The Farming item and mail already sent stay put.

---

## Crafting

On the profession craft page:

* **Make List** / **Add to Active** / **Add to List** — push recipe reagents into a list (**Shift-click** to set craft count)

In the Shopping tab, click the **Craft** icon beside the trash can or right-click the item and choose **Create Craft Order**. Both open the recipe picker, even for a single recipe. The icon dims when no recipe is available.

Recipes your characters know appear first. Each row shows the recipe, profession, and expansion on the left and materials on the right. In a narrow window the materials move below the recipe. Hover over a row to see all known crafters. Click a recipe to add its materials to a crafting sub-list. **Cancel** closes the picker without changing the list.

Each material shows **owned / needed** and highlights any shortage. For example, **3/8** means you still need five. Hover over a material icon to see the item and where your supplies are stored. Counts use the list's **Search Alts** setting.

With **OneWoW_CatDB_TradeSkillDB** installed, Craft can pick recipes and show which characters know them; quality-tier reagents are treated as interchangeable when scanning. Crafting **Orders** get similar “push reagents to list” buttons. The QoL **Crafting Orders** overlay can add missing crafter reagents from the browse list (active list, Make List, or pick a list).

---

## Bags, tooltips, and alts

* Cart icon on items that are on a list (bags, bank, and other item buttons). Configure it under QoL >> Overlays (icon, position, vendor, Auction House). Optional: only when you still need more.
* Optional AH search and "open Shopping List" bag buttons (toggleable in Shopping List settings)
* Tooltips show needed vs owned when the item is listed
* **Search Alts** off: count your bags, personal bank and Warband Bank.
* **Search Alts** on: also count other characters' bags and personal banks, plus every tracked guild bank. Characters in the same guild share one bank count.
* Bank and alt counts use the latest scans from AltTracker **Storage**. Without Storage, only your current character's bags are available.
* Chat loot alert when a listed item drops (short per-item cooldown)

---

## Tips

* Enable Shopping List in Manage Features even if you leave the AltTracker hub off — Storage can still load for alt scanning.
* Keep Catalog on, and keep the **Tradeskills** pack (`OneWoW_CatDB_TradeSkillDB`), if you rely on Craft / recipe picker. You do not have to open Catalog tabs.

## Related

* [Mail](Mail)
* [Bags](Bags)
* [Catalog](Catalog)
* [AltTracker](AltTracker)
* [QoL](QoL)
* [Slash commands](Slash-Commands)

### Sources

* [OneWoW_ShoppingList/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_ShoppingList/README.md)
* [OneWoW_Mail/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Mail/README.md) — shipments and mailbox settings
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md)
