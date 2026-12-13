local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["SPELLRANKS_TITLE"] = "Zauberraenge",
    ["SPELLRANKS_DESC"] = "Wenn du einen hoeheren Rang eines Zaubers lernst, der auf einer Aktionsleiste liegt, wird der niedrigere Rang nach dem Kampf ersetzt. Makros bleiben unveraendert.",
    ["SPELLRANKS_UPGRADE"] = "Aktionsleisten-Raenge erneuern",
    ["SPELLRANKS_UPGRADE_DESC"] = "Legt nach dem Kampf den hoechsten bekannten Rang auf Leistenplaetze, die noch einen niedrigeren Rang dieses Zaubers haben.",
})
