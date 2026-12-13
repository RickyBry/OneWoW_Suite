local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["GEMHELPER_TITLE"] = "Ayuda de gemas",
    ["GEMHELPER_DESC"] = "Muestra las gemas de tus bolsas que encajan en el engarce abierto. Haz clic en una gema para recogerla.",
    ["GEMHELPER_TOGGLE_LIST"] = "Mostrar lista de gemas",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Muestra las gemas compatibles junto a la ventana de engarce.",
    ["GEMHELPER_EMPTY"] = "No hay gemas compatibles en tus bolsas.",
})
