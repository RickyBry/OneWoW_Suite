local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["COMPANION_TITLE"] = "Mascotte da compagnia",
    ["COMPANION_DESC"] = "Evoca una mascotte preferita casuale qualche secondo dopo che il gioco rimuove la tua. Contano la morte, le schermate di caricamento, le rotte di volo e i veicoli. Se congedi la mascotte tu stesso, resta via finché non ne evochi un'altra. Non fa nulla in combattimento, nelle spedizioni, nelle incursioni, in PvP, in modalità furtiva o su una cavalcatura.",
    ["COMPANION_TOGGLE_RESUMMON"] = "Evoca di nuovo la preferita",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "Riporta una mascotte preferita casuale dopo che il gioco rimuove la tua mascotte.",
})
