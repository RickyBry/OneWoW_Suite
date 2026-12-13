local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["COMPANION_TITLE"] = "Companion Pet",
    ["COMPANION_DESC"] = "Summons a random favorite companion a few seconds after the game removes yours. Death, loading screens, flight paths, and vehicles count. If you dismiss the pet yourself, it stays away until you summon one again. Does nothing in combat, dungeons, raids, PvP, stealth, or while you are mounted.",
    ["COMPANION_TOGGLE_RESUMMON"] = "Resummon favorite",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "Bring a random favorite back after the game removes your companion.",
})
