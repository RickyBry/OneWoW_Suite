local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["SPELLRANKS_TITLE"] = "Gradi degli incantesimi",
    ["SPELLRANKS_DESC"] = "Quando impari un grado piu alto di un incantesimo presente su una barra delle azioni, il grado inferiore viene sostituito dopo il combattimento. Le macro restano invariate.",
    ["SPELLRANKS_UPGRADE"] = "Aggiorna i gradi in barra",
    ["SPELLRANKS_UPGRADE_DESC"] = "Dopo il combattimento, mette il grado piu alto che conosci negli scomparti che hanno ancora un grado inferiore di quell'incantesimo.",
})
