local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["KEYSTONE_TITLE"] = "Clé mythique",
    ["KEYSTONE_DESC"] = "Place ta clé mythique quand la fenêtre s'ouvre, si l'emplacement est vide et que la clé est dans tes sacs.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Insertion auto",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Place ta clé mythique dans l'emplacement quand la fenêtre s'ouvre et qu'il est vide.",
})
