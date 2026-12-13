local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT, pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["KEYSTONE_TITLE"] = "Chiave del Potere",
    ["KEYSTONE_DESC"] = "Quando si apre la finestra della Chiave del Potere, inserisce la chiave se lo scomparto è vuoto e la chiave è nelle sacche.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Inserimento automatico",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Inserisce la Chiave del Potere quando la finestra si apre e lo scomparto è vuoto.",
})
