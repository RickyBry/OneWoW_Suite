local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["QUESTPLATES_TITLE"] = "Barre missione",
    ["QUESTPLATES_DESC"] = "Mostra un'icona di missione e il progresso dell'obiettivo sulla barra di una creatura che conta ancora per una missione accettata.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Mostra progresso",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Mostra sulla barra a che punto è l'obiettivo.",
})
