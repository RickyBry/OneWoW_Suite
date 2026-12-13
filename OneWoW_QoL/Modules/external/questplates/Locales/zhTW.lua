local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["QUESTPLATES_TITLE"] = "任務名條",
    ["QUESTPLATES_DESC"] = "在仍計入你已接任務的怪物名條上顯示任務圖示和目標進度。",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "顯示進度",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "在名條上顯示目標完成了多少。",
})
