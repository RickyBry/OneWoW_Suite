**OneWoW Direct Deposit** keeps gold and selected items moving between your bags and banks automatically — especially the **Warband Bank**.

**Requires:** [OneWoW](Home) core. Enable **Direct Deposit** under [Manage Features](Getting-Started).

**Open:** `/1wdd` (see [Slash commands](Slash-Commands)). Manual deposit: `/1wdd deposit`; pause/stop: `/1wdd pause` or `stop`.

---

## Gold targets

1. On **Gold**, enable Direct Deposit for all characters.
2. Choose **Account-Wide Settings** to edit the default rule, or **Character-Specific Override** for a separate rule on this character. Switching back restores the other rule's values.
3. Enter the amount to keep. Blank suspends gold transfers. **0** with deposits enabled sends all gold to the Warband Bank.
4. Select **Deposit**, **Withdraw**, or both. With neither selected, no gold moves. Check **When you open the bank** for a preview.

For example, with a target of 10,000 and both directions on, opening the bank at 12,000 deposits 2,000. At 9,000 it withdraws up to 1,000, depending on the available balance.

---

## Item auto-deposit

* Build a list by item ID, drag-and-drop, or **quick-add keybindings** while hovering a bag item. Sort the list by name or item ID.
* Per-item destination: Warband Bank, Personal Bank, or Guild Bank
* Enable Direct Deposit on **Gold** and Item Auto-Deposit on **Items** to deposit listed items when you open a matching bank.
* **Deposit Items Now** or `/1wdd deposit` processes listed items only. Use `/1wdd pause` or `stop` to halt mid-run.
* Tooltips can show the queued destination for listed items

### Warbound sweep

The warbound and reagent switches work even when Direct Deposit on **Gold** is off. The warbound switch moves warbound items from bags to the Warband Bank. Items already on your per-item list keep their own routing.

### Reagent sweep

Optional: when the Warband Bank opens, deposit every crafting reagent from your bags into the Warband Bank. Gear, consumables, quest items, and keystones stay in your bags.

Keep exceptions apply to both sweeps:

* **Keep by Keyword** — expression like `#potion | #flask` (same language as [Bags search](Bags-Search-Syntax))
* **Keep Specific Items** — always leave those item IDs in bags, including warbound items and reagents. Sort that list by name or item ID.

---

## Keybindings

Under **Game Menu → Key Bindings → OneWoW Direct Deposit** (also summarized in-addon):

* Toggle window
* Deposit items now
* Quick-add to Personal / Warband / Guild Bank while hovering an item

---

## Tips

* Set a comfortable gold target on your main and `0` (or a small float) on farming alts.
* Use Keep-by-Keyword so consumables you want in bags survive a warbound sweep.

## Related

* [Bags search syntax](Bags-Search-Syntax)
* [Slash commands](Slash-Commands)
* [Getting started](Getting-Started)

### Sources

* [OneWoW_DirectDeposit/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_DirectDeposit/README.md)
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md)
