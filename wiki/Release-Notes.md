## Current

- **Status**: Draft

#### Home
- Hub pages share one margin from the window edge. Summary, Settings, and the split pages start in the same place.
- What's New lists each installed addon on the left and that addon's notes on the right. Updating one addon opens it again, on that addon. Each addon shows its own version.
- Home shows each addon's own version. Addons no longer need to match each other, and a different version is not listed under Needs attention.
- Each addon card on Home lists that addon's commands. The description, the commands, and the version no longer sit on top of each other.

#### Hub menu
- Hub navigation sits under Language on Display, and those two panels together match the height of Theme beside them. It switches the top of the window between dropdowns and tabs. The addon row, the page row, and favorite pins fill the width and split it across however many are showing. The choice is remembered.
- The section menu lists only addons that are loaded. With only OneWoW running, it shows Home and Settings.
- Favorite pages stay on one row for every section. A page you pin in Settings is still there in AltTracker. Pins from an addon that is not loaded stay hidden until that addon is back. Drag a pin to move it.

#### Settings
- Settings lists its pages on the left. The page you pick opens on the right. Notes, AltTracker, Catalog, and Trackers appear there when they are installed.
- The settings list on the left is a quarter narrower, so the page beside it has more room.
- Font size now goes both ways. Buttons, dropdowns, toggles, search fields, gold amounts, headers, and list rows grow and shrink with it, and the Search label stays inside the field.
- Catalog, Notes, Settings, and QoL lists share one row. The icon sits in the same place. Item Search, Notes, and most of those lists are two lines. Quests are three. Waypoint options live in Settings.
- Progress rows for raids and the Great Vault open again.
- Panels, cards, toasts, and search no longer have a color bar on the left.
- Font size drags without rebuilding the page. The new size applies when you release the slider, and it runs from -10 to +32. Zero stays marked on the track.
- Display uses two columns. Language and hub navigation stack beside theme color and the faction icon. Font style and size share a panel, beside the minimap button. Currency display sits beside reset window. Panels grow with the font so text stays inside.
- Value display switches move when you click them.
- Korean, Chinese, and Russian show their own names in the language list.
- Switching language shows that language's letters in panels, menus, buttons, and search. A font that does not include those letters falls back to one that does.
- Display setting panels have a soft shadow.
- Display has a Drop shadows switch under Theme - Color. Turning it off removes the shadow from windows, menus, panels, and sliders.
- Dropdowns use the hub navigation arrow, smaller and pointing down.
- The hub search filter uses that same arrow, and its filter list opens in the shared menu.
- Roles and Alts panels grow with the text, and that text uses the full width of each panel.
- Roles and Alts asks you to install or enable AltTracker. Enable also turns on AltTracker's data addons. Roles and Characters stay off until it is running.
- Characters and roles are each listed in two columns. A role shows the characters assigned to it.
- The window resize grip follows the round corner.
- Favorite tabs use the same buttons as the rest of the hub.
- Search Shortcuts explains what to type, and its list and editor use the shared panels.
- Settings pages start in the same place. Profiles uses those same panels for settings profiles and character backup.
- Manage Features uses those same panels. Each feature keeps its icon, name, description, and switch. Its sub-addons sit in small bubbles, three across, in even columns. Stand-alone addons sit two across. While an expansion is on, its card has an arrow that opens the topic switches. Hovering a feature or a sub-addon shows what it does.
- Opening Manage Features no longer freezes the game.
- Apply and Reload uses the current reload. Reload now, and the Reload UI key, reload the UI.
- The hub search box, minimap menu, status cards, and toasts use the shared panels. The UI Test panel can show a toast and an instance toast.
- Popups show 1W instead of OneWoW when the font size is +4 or higher.
- Confirm dialogs put the title in the title bar, and Delete uses the danger button.
- Popups can be dragged by the title bar.
- The scrollbar sits beside the panels instead of on the window edge.

#### Window title
- Window title bars show the OneWoW icon and name on the left, the page name in the center, and Close on the right. Narrow windows shorten the name to 1W.
- Title bars sit at the top of the window, on the main window and on dialogs.
- Pages keep the same width when a scrollbar is showing. The bar sits on the right edge, and the page runs closer to the bottom of the window. Long lists do the same.
- Hub search sits in the main window title bar, to the left of Back and Forward.
- Search results open on the bar you typed in. The floating bar keeps its list with it, and the hub bar keeps its own.
- Clicking off a search bar clears it. Closing the hub clears the hub search too.
- Search results for collectibles show Collected or Not Collected on the right. A recipe an alt knows shows Alt Collected. Titles show Known or Not Known.
- The line under a search result is what it is, then where it comes from. A mount from the Trading Post reads Mount - Trading Post. Housing decor does the same. Extra source lines stay on the hover tip.
- Search help uses the question icon.

#### Popups
- Popups use an accent-colored edge. Turn it off under Settings, Color Theme.
- What's New can be dragged by its title bar.
- The Pawn prompt, and the Auctionator and TSM notices, use the same confirm dialog as the rest of OneWoW.
- What's New and the version notice close with the normal Close button.
- Copy dialogs tell you how to copy in your language.
- Search results open in the shared panel.
- Toast alerts use the shared panel. The toast anchor is translated.

---

### QoL
- Quest Plates is back under Features, Combat. A mob that still counts for a quest you have shows a quest icon on its nameplate, with the percent or the kill count.
- Companion Pet, Gem Helper, and Mythic+ Keystone load on Retail. Companion Pet, Level consumables, Fishing tools, Spell Ranks, and Wayguide load on Forever. They were present but not in the load list.

---

### DevTool
- UI Test lists Core screens, popups, and confirmation boxes. Open it with /1wdt test, or the UI Test tab. Confirmation previews only close. Welcome is the real window.
- The window uses the same title bar as the main OneWoW window. Tabs sit under that bar, and the resize grip follows the round corner.
- DevTool tabs use the same text-width buttons as the hub favorite row.
- The Events tab, event picker, and import window use the shared panels, buttons, and scrollbar.
- Errors, Monitor, Globals, Textures, and Fonts use the shared panels, buttons, and scrollbar. Their lists and labels follow the font size.
- The Errors tab keeps an even gap between the options, the error list, the details, and the analysis.
- Monitor Play stays lit while it is running, and Stop ends it. The list shows addon icons, includes addons that are off, and the tooltip lists what the addon does.
- Addon names stop before the numbers. The memory graphs scale from the low value to the high value. On Show Enabled, on by default, hides addons that are off. CPU profiling asks with the shared confirm.
- Monitor this addon opens in a shared window, with a live memory graph. The Monitor tab shows the same kind of graph for the whole session.
- That window puts memory, its share, and the change since you opened it in one bubble. Live and the memory graph sit in the next. CPU now, average, and peak have their own bubble and graph. Spike score has a graph under the other numbers.
- Frame Inspector uses the shared panels and buttons. The hierarchy and the frame details follow the font size and the language.
- UI Test adds a DevTool tab next to Core. Each button opens that DevTool screen, or the window that screen uses, so you can check the real layout.
- The UI Test tab lists those sections on the tab itself.
- DevTool runs with OneWoW turned off. It keeps a copy of the shared windows, and `refresh_bundled_gui.py` updates that copy before a release.
- With OneWoW off, DevTool loads when it is enabled and puts its own button on the minimap. Open it with /1wdt.

---

### AltTracker
- The auction house price panel uses the same window, font, and colors as the rest of OneWoW, and its text follows your language.
- The price tab shows again on the auction house when you open it.
- Scan auction house starts the scan, and tells you when it is still on cooldown. The panel is split into scan, auto-scan, and price source.
- Gold entries for repairs, mail, vendors, and the other tracked sources follow your language, including ones already saved.
- Action bar save and restore messages follow your language.
- AltTracker settings can keep the character you are playing at the top of character lists. Pin current character is on by default, after favorites. Turn it off to sort only by the column you choose.
- Those settings list each saved database in two columns.

---

### Catalog
- Quest rows use the strongest status as the icon: completed for your Warband, completed on this character, active on this character, completed on a tracked alt, active on a tracked alt, or not started. A red mark means another status also applies. Hover the icon to see which. The favorite star sits in the middle of the right side.

---

### Bags
- Bag, bank, guild bank, and the guild bank log follow the title bar. Thin, normal, and none give that space back to the items. Drag the title bar to move the window.
- Categories, settings, cleanup, the shopping list, direct deposit, save search, and deposit matching items use the new icons.

---

*No user-facing changes this release for Direct Deposit, Mail, or Shopping List.*

---

- **Last Updated**: Dec 14, 2026
## R6.2609.1519

Released Sep 16, 2026. Per-expansion Catalog packs with Collectibles, Housing, and NPCs, ESC and AFK Character and Zone cards, Shopping List Farming, and OneWay Pins.

[Read full release notes](Release-Notes-R6.2609.1519)

## R6.2609.0106

Released Sep 1, 2026. Pin Packs, hub search, Mail WoW UI / One UI, Trackers hide-when-done and Midnight rares, Catalog location data, slash command updates, and Crafting Orders compact view.

[Read full release notes](Release-Notes-R6.2609.0106)

## R6.2608.2902

Released Aug 29, 2026. Home version check, hub Back and Forward, list sorting and row stripe, OneWay Pins, Crafting Orders, Portals consumable, and DEVMODE Copy All.

[Read full release notes](Release-Notes-R6.2608.2902)

## R6.2608.2707

Released Aug 27, 2026. Catalog tradeskills and quests through Midnight 12.1, Crafting Orders One UI, Shopping List bag overlay, and Bags shopping-list search.

[Read full release notes](Release-Notes-R6.2608.2707)

## R6.2608.2507

Released Aug 25, 2026. Tracker editor and list polish, Catalog quest, Journal, and vendor work, plus Home website and waypoint fixes.

[Read full release notes](Release-Notes-R6.2608.2507)

## R6.2608.1804

Released Aug 18, 2026. Midnight Season 2 across Portals, Journal, AltTracker Progress, and Trackers, plus Icon Browser search, Bags replacement toggles, and Mail language/font fixes.

[Read full release notes](Release-Notes-R6.2608.1804)

## R6.2608.1105

Released Aug 11, 2026. Home attention filtering, suite On/Off settings chrome, Portals and Catalog Tradeskills/Quests polish, plus Mail shipment and AH receipt fixes.

[Read full release notes](Release-Notes-R6.2608.1105)

## R6.2608.0406

Released Aug 4, 2026. Home hub cards and What’s New, slash cleanup path, Mail AH invoice breakdown, Catalog Journal/Vendors work, AltTracker auctions, and Notes list polish.

[Read full release notes](Release-Notes-R6.2608.0406)

## Related

* [Home](Home)
* [Slash commands](Slash-Commands)
* [Getting started](Getting-Started)

### Sources

* [CHANGELOG.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/CHANGELOG.md)
* In-game: Home → What’s New (highlights only)
