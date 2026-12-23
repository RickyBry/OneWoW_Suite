local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["AUTOREPAIR_TITLE"] = "自动修理",
    ["AUTOREPAIR_DESC"] = "当你拜访支持修理的商人时自动修理你的全部装备。将费用显示到聊天。",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "使用公会银行修理",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "在使用你自己的金币之前，尝试用公会银行支付修理费用。",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "尝试另一处资金",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "如果首选修理来源无法支付，则尝试你的金币或公会银行。",

    ["AUTOREPAIR_GUILD"] = "已使用公会银行自动修理，花费 %s",
    ["AUTOREPAIR_DONE"] = "已自动修理，花费 %s",
    ["AUTOREPAIR_NO_FUNDS"] = "自动修理资金不足",

})
