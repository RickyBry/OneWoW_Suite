local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["GEMHELPER_TITLE"] = "Помощник самоцветов",
    ["GEMHELPER_DESC"] = "Показывает самоцветы в сумках, которые подходят к открытому гнезду. Щелкните самоцвет, чтобы взять его.",
    ["GEMHELPER_TOGGLE_LIST"] = "Показывать список самоцветов",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Показывает подходящие самоцветы рядом с окном инкрустации.",
    ["GEMHELPER_EMPTY"] = "В сумках нет подходящих самоцветов.",
})
