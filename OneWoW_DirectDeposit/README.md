# OneWoW - Direct Deposit

**Moves gold and selected items between your characters and the Warband Bank when you open the bank.**

---

## Features

### How It Works
Open `/1wdd` and select **Gold**. Enable Direct Deposit for the account, choose **Account-Wide Settings** or **Character-Specific Override**, then enter a target and select at least one transfer direction. The summary shows what will happen the next time you open the bank.

### Gold Management
- Set a target gold amount per character (leave blank to disable gold targeting until you enter a value; use **0** to keep no gold on the character and deposit everything to Warband when deposit is enabled)
- **Deposit** moves only gold above the target to the Warband Bank. **Withdraw** uses available funds to top up a shortfall. Choose both to maintain the target in either direction. With neither selected, no gold moves.
- Changing the scope switches the active gold rule for this character. Each rule keeps its own target and transfer choices.

### Item Auto-Deposit
Beyond gold, you can also auto-deposit specific items:
- Build an item list by typing an Item ID, dragging items into the addon window, or pressing a quick-add keybinding while hovering an item
- Choose the destination per item: Warband Bank, Personal Bank, or Guild Bank
- For automatic deposits, enable Direct Deposit on **Gold** and Item Auto-Deposit on **Items**. Listed items move when you open a matching bank.
- **Deposit Items Now** or `/1wdd deposit` handles the list only, not gold. Use **Pause** or `/1wdd pause` to stop mid-run.
- Tooltip overlay shows the queued destination for any item already on the list

### Warband Auto-Deposit (Warbound Items)
The warbound and reagent switches work independently of the Gold tab's account switch. Warbound items go to the Warband Bank. Items already on your auto-deposit list are excluded so per-item routing still wins.

You can keep specific items in your bags instead of sweeping them:
- **Keep by Keyword** - enter a keyword expression (e.g. `#potion | #flask`) and anything matching it is left in your bags. Uses the same keyword engine as OneWoW Bags, so categories like `#consumable`, `#elixir`, or `#food` all work.
- **Keep Specific Items** - drag an item in or enter an Item ID to always keep that exact item, including warbound items and reagents.

### Auto-Deposit All Reagents
Optional: when the Warband Bank opens, deposit every crafting reagent from your bags into the Warband Bank. Gear, consumables, quest items, and keystones stay put. The keep list, keep keywords, and the per-item deposit list apply here too, so a few reagents you want on hand can stay in your bags.

### Account-Wide vs. Per-Character Settings
- Account-wide settings that apply to all characters
- Override settings per character for special cases (bank alts, etc.)
- Perfect flexibility for different character roles

## Slash Commands

Open / close the addon window:
- `/1wdd`

Manual deposit control:
- `/1wdd deposit` - Run a manual item deposit now (uses the currently open bank)
- `/1wdd pause` or `/1wdd stop` - Halt an in-progress deposit

## Keybindings

Bindable from **Game Menu > Key Bindings** under **OneWoW Direct Deposit**:
- **Toggle Direct Deposit Window** - open/close the addon window
- **Deposit Items Now** - run a manual item deposit
- **Quick Add: Personal Bank / Warband Bank / Guild Bank** - while hovering any item in your bags, press the matching key to add it to the auto-deposit list with that destination

The in-addon **Keybinds** tab also shows your current assignments at a glance.

## Installation

Copy the folders into the AddOns folder for the game you play:
- Retail: `World of Warcraft\_retail_\Interface\AddOns\`
- WoW Forever: `World of Warcraft\_forever_\Interface\AddOns\`

The game loads the matching TOC automatically.

1. Extract the `OneWoW_DirectDeposit` folder into that AddOns folder
2. Extract the `OneWoW` folder (required dependency) to the same directory
3. Restart World of Warcraft or type `/reload` in-game
4. Type `/1wdd` to open the addon

## Requirements

- **OneWoW** — Core hub addon (required)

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
