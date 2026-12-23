**OneWoW Catalog** is an in-game reference for instances, NPCs, professions/recipes, quests, item sources, collectibles, and housing decor.

**Requires:** [OneWoW](Home) core. Enable **Catalog** under [Manage Features](Getting-Started). That is the encyclopedia switch for the suite, not only the Catalog window. Companion **CatDB** folders fill Journal, NPCs, Tradeskills, Quests, and Item Search: one addon per expansion you installed, **Other** for unassigned rows, and Tradeskills. Collectibles and Housing list from the game journals.

**Open:** `/1wcat` (see [Slash commands](Slash-Commands))

---

## Tabs (overview)

* **Journal** — dungeons, raids, Delves, and World hubs. Cards show encounters, Adventure Guide loot, extras, and achievements when that expansion's Zones topic is on.
* **NPCs** — shops, trainers, innkeepers, repair, stables, flight masters, bankers, quest givers, rares, and bosses. Opening the tab checks **Current Zone Only** and loads this zone's expansion first.
* **Tradeskills** — recipes for Classic through Midnight (patch 12.1), with materials, skill ranks, and where to learn a recipe when we know it.
* **Quests** — quests and completion for each expansion you have turned on. Opening the tab loads that data.
* **Item Search** — find an item Catalog already has a source for, then open those sources.
* **Collectibles** — transmog, mounts, pets, and toys from the Collections journals, with live collected status.
* **Housing** — housing decor from the game catalog, with owned, stored, and placed counts when the game reports them.

**Journal.** **In This Zone** is on when you open the tab. It shows where you are standing plus the dungeons, raids, Delves, and cities that belong here, and sets the expansion list to All. Encounter rows start collapsed. **See Guide** opens that boss in the Adventure Guide. The pin next to the favorite star opens the map at the entrance. Right-click that pin to save a OneWay Pin in Notes. City and zone cards have **See NPCs**.

**NPCs.** Search by name, encounter, NPC id, encounter id, or quest id. Filter by expansion, zone, currency, or type. Encounter cards show type, related quests, and Adventure Guide text when the game has it. **View loot** opens that encounter on Zones. **Save Pin** writes a OneWay Pin; it becomes **Open Pin** after that location is saved. Shops you have not opened yet show Unseen. The list may show an NPC id until you open the card.

**Quests.** The list icon is the strongest status for that quest. A red mark means another status also applies. Hover the icon to see them.

**Collectibles and Housing.** Filter Collected Only or Not Collected Only. Click a vendor, drop, quest, or world rare to open that Catalog tab or the map. These two tabs stop at 50 rows, or 100 when you filter or search, then ask you to narrow the list. They read the game journals and do not need a CatDB folder to list rows.

Search and filters work across the data you have loaded. Vendor, drop, and quest lines on a selected item show when those topics are already loaded. A click still opens that Catalog tab and loads the data if needed.

---

## Data packs

Catalog data is the **CatDB** addons. Each expansion folder is optional. Turn off an expansion, or uncheck a topic under it, if you want that data to stay unloaded; Catalog itself still opens. On WoW Forever, Classic and Tradeskills packs load. Other Catalog packs currently load on Retail.

| Pack | Folder | Fills |
|------|--------|--------|
| **Expansion** (Classic through Midnight) | `OneWoW_CatDB_<Expansion>` | Journal, NPCs, quests, and items for that expansion. Turn the expansion on to use it on every Catalog tab. Opening a tab loads that data. Uncheck a topic under the expansion to skip it. |
| **Other** | `OneWoW_CatDB_Other` | Rows not yet assigned to an expansion. Items and achievements are on by default. Distro always includes this folder. |
| **Tradeskills** | `OneWoW_CatDB_TradeSkillDB` | Recipes for Classic through Midnight (patch 12.1), materials, skill ranks, and where to learn a recipe (including Specialization) |

Turning an expansion off empties that expansion from Catalog tabs and related details. Other tabs keep working. Turning **Catalog** off stops the encyclopedia: no APIs, no expansion packs, no Other, no Tradeskills. ESC / AFK zone cards, item sources, and profession extras go empty. Use Apply & Reload if Catalog already loaded this session. After an update, delete a leftover `OneWoW_CatDB` folder in AddOns if Curse left one; keep the expansion folders.

---

## Tips

* For crafting lists, keep the **Tradeskills** pack installed even if you rarely open Catalog — [Shopping List](Shopping-List) uses it for the Craft button and recipe picker.
* On a recipe, Learned From shows the trainer or vendor name. Click a vendor name to open that shop in NPCs.
* On Journal cards, the pin beside the star opens the world map at the instance entrance. Right-click it to save a OneWay Pin in Notes. Gold pins are Wowhead locations used until Blizzard publishes an official door. Hub cards have no pin.
* On an encounter row, **See NPC** opens that boss on NPCs, **See Guide** opens the Adventure Guide, and **See Map** pins that encounter when we have a location.
* Instance Type includes World, Zones, Cities, and Delves. Loot matches the Adventure Guide. World cards split World Bosses and World Rares. Extra drops with a known boss or rare sit on that encounter. Unplaced extras stay under General Loot.
* Source icons mark Adventure Guide or shipped OneWoW data. When AllTheThings is loaded, a shield sits on the Journal filter bar. Journal can add anything AllTheThings has live.
* While Delves is selected, **Show Bountiful** keeps only this week's bountiful doors. The checkbox clears when you close Catalog or press Clear.
* Zone and City cards list rares, bosses, and achievements for that map. **See NPCs** opens shops and trainers for that place. Cities and outdoor zones ship with that expansion's Catalog data.
* Delve cards show today's story on the type line and use the official entrance background. Other cards without their own art use that expansion's Adventure Guide background.
* Quests load per expansion you have turned on. Right-click a quest map ID to save a OneWay Pin in Notes. Opening a quest asks the game for the giver and turn-in names and remembers them.
* Cards show bosses, items, and achievements on one line. World cards also show a rares count. Delves show remaining Stories progress while that achievement is incomplete.
* Details list achievements above items. Click a row to open it in the Achievements window. On a Delve, Stories lists each variant until the achievement is complete.
* Dungeons and raids have an Adventure Guide button on the details toolbar. Delves keep the Difficulty dropdown in place, but it stays disabled.
* Collectibles and Housing sit next to Item Search. Filter or search when the list asks you to narrow it.
* Themes follow suite-wide OneWoW settings.
* If Catalog is missing a quest, NPC, or recipe you just saw, OneWoW can flag it. CompSync **Contribute** (or Cloud with **Also upload Contribute data**) sends those flags for a later release. They do not appear on [app.onewow.net](https://app.onewow.net/). See [About](About).

## Related

* [Shopping List](Shopping-List)
* [AltTracker](AltTracker)
* [About](About)
* [Slash commands](Slash-Commands)

### Sources

* [OneWoW_Catalog/README.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Catalog/README.md)
* [OneWoW_Catalog/Docs/CATDB.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Catalog/Docs/CATDB.md)
* [suitecommands.md](https://github.com/RickyBry/OneWoW_Suite/blob/main/suitecommands.md)
