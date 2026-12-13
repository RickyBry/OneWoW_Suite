local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["GEMHELPER_TITLE"] = "宝石助手",
    ["GEMHELPER_DESC"] = "列出背包中适合当前镶孔的宝石。点击宝石即可拿起。",
    ["GEMHELPER_TOGGLE_LIST"] = "显示宝石列表",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "在物品镶嵌窗口旁边显示匹配的宝石。",
    ["GEMHELPER_EMPTY"] = "背包中没有匹配的宝石。",
})
