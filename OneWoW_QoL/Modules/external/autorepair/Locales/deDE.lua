local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["AUTOREPAIR_TITLE"] = "Auto-Reparatur",
    ["AUTOREPAIR_DESC"] = "Repariert automatisch deine gesamte Ausrüstung, wenn du einen Händler besuchst, der Reparaturen unterstützt. Gibt die Kosten im Chat aus.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Gildenbank-Reparatur verwenden",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Versucht, die Gildenbank für die Reparaturkosten zu nutzen, bevor dein eigenes Gold verwendet wird.",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "Die andere Boerse versuchen",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "Wenn die erste Reparaturquelle nicht zahlen kann, das eigene Gold oder die Gildenbank versuchen.",

    ["AUTOREPAIR_GUILD"] = "Automatisch mit Gildenbank repariert für %s",
    ["AUTOREPAIR_DONE"] = "Automatisch repariert für %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Nicht genug Gold fuer die automatische Reparatur",

})
