local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW, pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["GEMHELPER_TITLE"] = "寶石助手",
    ["GEMHELPER_DESC"] = "列出背包中符合目前插槽的寶石。點擊寶石即可拿起。",
    ["GEMHELPER_TOGGLE_LIST"] = "顯示寶石列表",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "在物品插入視窗旁顯示符合的寶石。",
    ["GEMHELPER_EMPTY"] = "背包中沒有符合的寶石。",
})
