local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esES, pending native review.
OneWoW.Locale:Register(M._scope, "esES", {

    ["GEMHELPER_TITLE"] = "Ayuda de gemas",
    ["GEMHELPER_DESC"] = "Muestra las gemas de tus bolsas que encajan en el engarce abierto. Haz clic en una gema para recogerla.",
    ["GEMHELPER_TOGGLE_LIST"] = "Mostrar lista de gemas",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Muestra las gemas compatibles junto a la ventana de engarce.",
    ["GEMHELPER_EMPTY"] = "No hay gemas compatibles en tus bolsas.",
})
