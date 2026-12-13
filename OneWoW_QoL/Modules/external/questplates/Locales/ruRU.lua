local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["QUESTPLATES_TITLE"] = "Задания на индикаторах",
    ["QUESTPLATES_DESC"] = "Показывает значок задания и прогресс цели на индикаторе здоровья существа, которое ещё учитывается в принятом задании.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Показывать прогресс",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Показывает на индикаторе здоровья, насколько выполнена цель.",
})
