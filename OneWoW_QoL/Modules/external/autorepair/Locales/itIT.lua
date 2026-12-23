local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["AUTOREPAIR_TITLE"] = "Riparazione automatica",
    ["AUTOREPAIR_DESC"] = "Ripara automaticamente tutto il tuo equipaggiamento quando visiti un mercante che offre riparazioni. Mostra il costo in chat.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Usa riparazione dalla banca di gilda",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Tenta di usare la banca di gilda per i costi di riparazione prima di usare il tuo oro.",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "Prova l'altra borsa",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "Se la prima fonte di riparazione non puo pagare, prova il tuo oro o la banca di gilda.",

    ["AUTOREPAIR_GUILD"] = "Riparazione automatica con banca di gilda per %s",
    ["AUTOREPAIR_DONE"] = "Riparazione automatica per %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Fondi insufficienti per la riparazione automatica",

})
