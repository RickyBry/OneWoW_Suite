local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["GEMHELPER_TITLE"] = "Aide aux gemmes",
    ["GEMHELPER_DESC"] = "Liste les gemmes de vos sacs qui correspondent à la châsse ouverte. Cliquez sur une gemme pour la prendre.",
    ["GEMHELPER_TOGGLE_LIST"] = "Afficher la liste des gemmes",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Affiche les gemmes compatibles à côté de la fenêtre de sertissage.",
    ["GEMHELPER_EMPTY"] = "Aucune gemme compatible dans vos sacs.",
})
