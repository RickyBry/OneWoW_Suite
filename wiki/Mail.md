**OneWoW Mail** replaces the default mailbox and lets you plan **Shipments** of items or gold to characters and roles. You can manage the same shipments in [Shopping List](Shopping-List).

**Requires:** [OneWoW](Home) core. Enable **Mail** under [Manage Features](Getting-Started). Storage / Character data (pulled with Mail) helps alt addressing, restock, and in-transit tracking — AltTracker hub not required.

**Open:** at a mailbox, or `/1wmail` (see [Slash commands](Slash-Commands))

---

## What you get

### Mailbox shell

* **Inbox** — in the **Collect** bar, choose **All**, **Gold**, or **Items**. Choosing an auction category or **Other** under **Collect By** collects matching mail immediately. Use **Cancel** to stop a collection.
* Click a letter to open its details. Check a letter to see **Collect Selected**, **Return**, and **Delete**. Shift-click collects one letter, and Ctrl-click returns it. Delete says why a checked letter stayed (item, gold, or C.O.D.).
* Use **Expiry sort** to see expiring mail first. Set automatic gold and item collection in **Mail Settings**.
* Richer Auction House invoice breakdown when recognized
* **Compose** — browse recipients with the arrow beside **To**. Drag items into the attachment slots. Mail blocks sends to your own character.
* **Safe Mode** is off by default. Turn it on beside **To** to confirm unfamiliar recipients before sending from Compose or manually sending a shipment to one character. Cancel keeps your draft. Your tracked alts, guildmates and characters you whispered in the last 30 minutes of this session skip the prompt. A name in the address list alone is not enough. Automatic shipments and role targets are unchanged.
* **Shipments** — create, edit, and check progress on every shipment.
* **Activity** — check the session log and process or discard pending shipments.
* **WoW UI / One UI** — switch to the default WoW mailbox and back without turning Mail off. Auto-collect and shipment auto-run do not run while WoW UI is on. `/1wmail` or the minimap while WoW UI is showing returns to One UI.

## Shipments

Open **Shipments** in Mail or Shopping List. Both windows show the same list and controls. You can plan away from a mailbox, but manual sends require an open mailbox. Delete asks you to confirm removal from both windows. It won't remove Farming items or recall mail.

### Quick Shipment (crate)

1. On the character who will send the items, choose **Quick Shipment**. Or select an item under **Shopping List > Farming** and choose **Create Shipment** to fill in the item and quantity.
2. Check **From** and pick a tracked alt. Drag in items from your bags or enter item IDs. Set a quantity for each item. The named sender supplies the items from their bags.
3. Choose how long to keep sending and save. **Review before sending** starts on. When the sender opens the OneWoW mailbox, go to **Activity** and click **Process** to send. Turn off review for automatic sends. Existing Farming orders keep sending automatically.

Choose how to count each quantity:

* **Until Filled** sends up to the chosen total, resuming after partial sends on later visits. It stops early if the recipient's target is met.
* **Until Stopped** repeats on each visit. With the top-up option off, this sends up to the full quantity on **each** visit.
* **Only mail what's needed** treats the quantity as a target. The recipient's last known bags, personal bank, non-C.O.D. inbox items and mail in transit count. Shared banks don't. Without a bag snapshot, top-ups wait for the recipient's bags to be tracked.

Changing the recipient or switching from **Until Stopped** to **Until Filled** resets the sent count. To add more options, choose **Advanced Settings**. This converts the shipment and keeps its sender and progress.

### Advanced Shipment (envelope)

Choose **Advanced Shipment** to set a schedule, send gold, or supply a role:

* Target a **character** or a **role** (Settings → Roles & Alts)
* For items, choose **Specific items** to list exact items and quantities, or **Search rules** to match bag items with [Bags search expressions](Bags-Search-Syntax). Soulbound items are excluded.
* Keep / cap / top-up rules for items and gold. Item top-ups count non-C.O.D. attachments in the inbox and in transit.
* When topping up, choose whether the recipient's bags, bank, Warband Bank, and guild bank count as already owned (Warband Bank starts on). You still send from your bags.
* Role distribute: fill first, round-robin, or equal split
* **Other realms**, under the target: Send (the usual full letter), Cancel shipment (send nothing when someone outside this realm group cannot take the whole letter; Activity says who), or Warbound items only (full letter in this realm group, Warbound items to your alts on other realms). Connected realms count as this realm. Shipments you already have stay on Send until you change them.
* Send manually, review on **Activity**, or send automatically. Schedule automatic runs once per game session or every time you open the mailbox.

---

## Tips

* Practice a simple character shipment before role-wide distributes.
* Shipment match rules use English `#` keywords like Bags — see [Search syntax](Bags-Search-Syntax).
* Open **Mail Settings** from the gear beside **Close**. If the title bar is hidden, the gear sits beside the tabs.
* To switch to the default mailbox, check **Use WoW mailbox** in **Mail Settings**.
* Drag the bottom-right corner to resize the mailbox. The buttons wrap and any tabs that don't fit move into the overflow menu.

## Related

* [Shopping List](Shopping-List)
* [Bags search syntax](Bags-Search-Syntax)
* [AltTracker](AltTracker)
* [Slash commands](Slash-Commands)

### Sources

* [OneWoW_Mail/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Mail/README.md) — player overview
* [OneWoW_Mail/Docs/ARCHITECTURE.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Mail/Docs/ARCHITECTURE.md) — engineering reference
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md)
