local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["WAYGUIDE_TITLE"] = "Wegweiser",
    ["WAYGUIDE_DESC"] = "Zeigt die Entfernung und eine durchklickbare Markierung fuer die verfolgte Quest oder den eigenen Kartenpunkt. Ein Pfeil sitzt am Bildschirmrand, wenn das Ziel ausserhalb liegt, und die Markierung verschwindet bei der Ankunft.",
    ["WAYGUIDE_GUIDE"] = "Richtungsanzeige",
    ["WAYGUIDE_GUIDE_DESC"] = "Folgt der verfolgten Quest oder dem eigenen Kartenpunkt mit Entfernung und einer Markierung, die Klicks nicht blockiert.",
    ["WAYGUIDE_DISTANCE"] = "%d m",
})
