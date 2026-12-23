# OneWoW Bags API & Integration Guide

This folder is the OneWoW Bags integration API. Overlay callbacks are one
part of `OneWoW_Bags_API`; the full function list lives in
[`Docs/ITEM_BUTTON.md`](../Docs/ITEM_BUTTON.md).

## Quick Navigation

- **[START HERE](./INTEGRATION_GUIDE.md)** - How to integrate with OneWoW Bags
- **[API Reference](../Docs/ITEM_BUTTON.md)** - Complete `OneWoW_Bags_API` documentation
- **[Docs index](../Docs/README.md)** - Architecture, categorization, search syntax, import/export
- **[Examples](./Examples/)** - Working code examples
- **[Example notes](./Examples/README.md)** - What each example is for

## What is This?

OneWoW Bags publishes `OneWoW_Bags_API`. Overlay callbacks let your addon add overlays, decorations, or custom UI elements to item buttons. Other functions open Bags windows, Explorer, and category tools.

## Who Should Read This?

- Addon developers who want to add overlays to OneWoW Bags items
- Authors of transmog tools, loot helpers, or any addon that marks items
- Anyone integrating with OneWoW Bags

## Five-Minute Quick Start

1. Copy `Examples/Basic.lua` to your addon folder
2. Rename it and add your custom logic
3. Add it to your addon's `.toc` file
4. Your file must call `OneWoW_Bags_API.RegisterItemButtonCallback`. Bags does not auto-detect integrations.

See [INTEGRATION_GUIDE.md](./INTEGRATION_GUIDE.md) for detailed instructions.

New to the API: read this page, follow the integration guide, then copy an example. If you already know WoW addons, skim the guide and start from the closest example. Transmog overlays: copy `Examples/TransmogLootHelper.lua`.

## Files

| File | Purpose |
| --- | --- |
| [README.md](./README.md) | Overview and quick start |
| [INTEGRATION_GUIDE.md](./INTEGRATION_GUIDE.md) | Step-by-step setup |
| [../Docs/ITEM_BUTTON.md](../Docs/ITEM_BUTTON.md) | Canonical API reference and troubleshooting |
| [Examples/Basic.lua](./Examples/Basic.lua) | Commented template |
| [Examples/TransmogLootHelper.lua](./Examples/TransmogLootHelper.lua) | Working transmog overlay |
| [Examples/ColorOverlay.lua](./Examples/ColorOverlay.lua) | Colored texture overlay |
| [Examples/TextBadge.lua](./Examples/TextBadge.lua) | Text badge on items |

## Common Use Cases

- **Transmog Overlays** - Mark items that match appearances you're looking for
- **Loot Filters** - Highlight items matching your criteria
- **Item Pricing** - Display market prices on items
- **Collection Status** - Show which mounts/pets you already have
- **Quest Items** - Mark quest-related items
- **Rarity Highlighting** - Custom rarity color schemes

## Integration notes

Register with `OneWoW_Bags_API.RegisterItemButtonCallback("MyAddon", callback)`. Unregister with `OneWoW_Bags_API.UnregisterItemButtonCallback("MyAddon")`. Guard the call so your addon still runs when OneWoW Bags is not installed.

Callbacks fire whenever Bags updates visible item buttons. Keep them lightweight. Give overlay frames unique keys on the button (for example `button.MyAddonOverlay`) so addons do not overwrite each other.

## Support

Questions? Check the examples, [ITEM_BUTTON.md troubleshooting](../Docs/ITEM_BUTTON.md#troubleshooting), or the integration guide.
