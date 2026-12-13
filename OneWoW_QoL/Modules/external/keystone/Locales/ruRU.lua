local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["KEYSTONE_TITLE"] = "Эпохальный ключ",
    ["KEYSTONE_DESC"] = "Когда открывается окно эпохального ключа, вставляет ключ, если ячейка пуста и ключ лежит в сумках.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Вставлять автоматически",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Вставляет эпохальный ключ, когда окно открывается и ячейка пуста.",
})
