local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["AUTOREPAIR_TITLE"] = "Авторемонт",
    ["AUTOREPAIR_DESC"] = "Автоматически чинит всю вашу экипировку, когда вы посещаете торговца, поддерживающего ремонт. Выводит стоимость в чат.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Использовать ремонт из банка гильдии",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Пытается использовать банк гильдии для оплаты ремонта, прежде чем использовать ваше собственное золото.",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "Попробовать другой кошелёк",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "Если первый источник оплаты ремонта не может заплатить, попробовать своё золото или банк гильдии.",

    ["AUTOREPAIR_GUILD"] = "Автоматический ремонт за счет банка гильдии: %s",
    ["AUTOREPAIR_DONE"] = "Автоматический ремонт: %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Недостаточно средств для автоматического ремонта",

})
