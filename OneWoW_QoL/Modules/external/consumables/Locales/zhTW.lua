local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["CONSUMABLES_TITLE"] = "等級消耗品",
    ["CONSUMABLES_DESC"] = "安全按鈕會使用背包裡最適合你目前等級的食物, 飲料, 繃帶或法力物品. 不會綁定按鍵.",
    ["CONSUMABLES_FOOD"] = "食物按鈕",
    ["CONSUMABLES_FOOD_DESC"] = "使用背包中你能滿足其需求等級, 且需求等級最高的食物.",
    ["CONSUMABLES_DRINK"] = "飲料按鈕",
    ["CONSUMABLES_DRINK_DESC"] = "使用背包中你能滿足其需求等級, 且需求等級最高的飲料.",
    ["CONSUMABLES_BANDAGE"] = "繃帶按鈕",
    ["CONSUMABLES_BANDAGE_DESC"] = "使用背包中你能滿足其需求等級, 且需求等級最高的繃帶.",
    ["CONSUMABLES_MANA"] = "法力按鈕",
    ["CONSUMABLES_MANA_DESC"] = "使用背包中你能滿足其需求等級, 且需求等級最高的法力藥水.",
})
