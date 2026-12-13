local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["QUESTPLATES_TITLE"] = "Barres de quête",
    ["QUESTPLATES_DESC"] = "Affiche une icône de quête et la progression de l'objectif sur la barre d'info d'une créature qui compte encore pour une quête en cours.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Afficher la progression",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Indique sur la barre d'info où en est l'objectif.",
})
