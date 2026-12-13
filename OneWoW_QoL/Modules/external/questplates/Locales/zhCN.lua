local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["QUESTPLATES_TITLE"] = "任务姓名板",
    ["QUESTPLATES_DESC"] = "在仍计入你已接任务的怪物姓名板上显示任务图标和目标进度。",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "显示进度",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "在姓名板上显示目标完成了多少。",
})
