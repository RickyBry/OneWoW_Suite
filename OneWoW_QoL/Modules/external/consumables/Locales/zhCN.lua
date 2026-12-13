local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["CONSUMABLES_TITLE"] = "等级消耗品",
    ["CONSUMABLES_DESC"] = "安全按钮会使用背包里最适合你当前等级的食物, 饮料, 绷带或法力物品. 不会绑定按键.",
    ["CONSUMABLES_FOOD"] = "食物按钮",
    ["CONSUMABLES_FOOD_DESC"] = "使用背包中你能满足其要求等级, 且要求等级最高的食物.",
    ["CONSUMABLES_DRINK"] = "饮料按钮",
    ["CONSUMABLES_DRINK_DESC"] = "使用背包中你能满足其要求等级, 且要求等级最高的饮料.",
    ["CONSUMABLES_BANDAGE"] = "绷带按钮",
    ["CONSUMABLES_BANDAGE_DESC"] = "使用背包中你能满足其要求等级, 且要求等级最高的绷带.",
    ["CONSUMABLES_MANA"] = "法力按钮",
    ["CONSUMABLES_MANA_DESC"] = "使用背包中你能满足其要求等级, 且要求等级最高的法力药水.",
})
