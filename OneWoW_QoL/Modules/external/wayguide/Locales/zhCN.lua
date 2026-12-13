local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["WAYGUIDE_TITLE"] = "路线指引",
    ["WAYGUIDE_DESC"] = "为当前追踪的任务或自订路径点显示距离和可穿透点击的标记. 目标在屏幕外时, 箭头停在屏幕边缘, 到达后标记会隐藏.",
    ["WAYGUIDE_GUIDE"] = "方向指引",
    ["WAYGUIDE_GUIDE_DESC"] = "用距离和不挡住点击的标记跟随当前追踪的任务或自订路径点.",
    ["WAYGUIDE_DISTANCE"] = "%d码",
})
