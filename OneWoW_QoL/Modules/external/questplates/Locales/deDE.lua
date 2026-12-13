local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["QUESTPLATES_TITLE"] = "Questplaketten",
    ["QUESTPLATES_DESC"] = "Zeigt ein Questsymbol und den Fortschritt des Questziels auf der Namensplakette einer Kreatur, die noch für eine angenommene Quest zählt.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Fortschritt anzeigen",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Zeigt auf der Namensplakette, wie weit das Questziel ist.",
})
