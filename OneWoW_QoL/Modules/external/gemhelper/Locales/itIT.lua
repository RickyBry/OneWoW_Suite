local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT, pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["GEMHELPER_TITLE"] = "Assistente gemme",
    ["GEMHELPER_DESC"] = "Elenca le gemme nelle sacche che entrano nell'incavo aperto. Fai clic su una gemma per prenderla.",
    ["GEMHELPER_TOGGLE_LIST"] = "Mostra elenco gemme",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Mostra le gemme compatibili accanto alla finestra degli incavi.",
    ["GEMHELPER_EMPTY"] = "Nessuna gemma compatibile nelle sacche.",
})
