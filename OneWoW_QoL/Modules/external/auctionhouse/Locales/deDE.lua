local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["AUCTIONHOUSE_TITLE"] = "Auktionshaus - Aktuelle Erweiterung",
    ["AUCTIONHOUSE_DESC"] = "Filtert das Auktionshaus automatisch so, dass beim Öffnen nur Gegenstände der aktuellen Erweiterung angezeigt werden.",
})
