local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["CONSUMABLES_TITLE"] = "Расходники по уровню",
    ["CONSUMABLES_DESC"] = "Защищенные кнопки используют лучшую еду, напиток, бинт или предмет маны в сумках для вашего уровня. Клавиши не назначаются.",
    ["CONSUMABLES_FOOD"] = "Кнопка еды",
    ["CONSUMABLES_FOOD_DESC"] = "Использует еду из сумок с самым высоким требуемым уровнем, который вы выполняете.",
    ["CONSUMABLES_DRINK"] = "Кнопка напитка",
    ["CONSUMABLES_DRINK_DESC"] = "Использует напиток из сумок с самым высоким требуемым уровнем, который вы выполняете.",
    ["CONSUMABLES_BANDAGE"] = "Кнопка бинтов",
    ["CONSUMABLES_BANDAGE_DESC"] = "Использует бинты из сумок с самым высоким требуемым уровнем, который вы выполняете.",
    ["CONSUMABLES_MANA"] = "Кнопка маны",
    ["CONSUMABLES_MANA_DESC"] = "Использует зелье маны из сумок с самым высоким требуемым уровнем, который вы выполняете.",
})
