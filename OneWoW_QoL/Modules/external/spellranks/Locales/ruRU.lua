local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["SPELLRANKS_TITLE"] = "Ранги заклинаний",
    ["SPELLRANKS_DESC"] = "Когда вы изучаете более высокий ранг заклинания на панели команд, низкий ранг заменяется после боя. Макросы не изменяются.",
    ["SPELLRANKS_UPGRADE"] = "Обновлять ранги на панели",
    ["SPELLRANKS_UPGRADE_DESC"] = "После боя ставит самый высокий известный ранг на ячейки, где еще лежит более низкий ранг этого заклинания.",
})
