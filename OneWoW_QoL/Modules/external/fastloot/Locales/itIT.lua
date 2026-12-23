local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["FASTLOOT_TITLE"] = "Saccheggio rapido",
    ["FASTLOOT_DESC"] = "Saccheggia automaticamente tutti gli oggetti da un cadavere o forziere nel momento in cui la finestra del bottino è pronta. Funziona insieme all'impostazione di saccheggio automatico del gioco.",
    ["FASTLOOT_TOGGLE_HIDE"] = "Nascondi finestra del bottino",
    ["FASTLOOT_TOGGLE_HIDE_DESC"] = "Mantiene nascosta la finestra del bottino mentre gli oggetti vengono raccolti automaticamente. Se qualcosa non può essere raccolto (borse piene, un oggetto bloccato o un oggetto che richiede un tiro o una conferma), la finestra appare subito.",
    ["FASTLOOT_TOGGLE_CONFIRM_BOP"] = "Conferma vincolo alla raccolta",
    ["FASTLOOT_TOGGLE_CONFIRM_BOP_DESC"] = "Se non sei in un gruppo, accetta il bottino che si vincola alla raccolta. In un gruppo, la conferma resta aperta.",
})
