local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["AUTOREPAIR_TITLE"] = "自動修理",
    ["AUTOREPAIR_DESC"] = "當你拜訪支援修理的商人時自動修理你的全部裝備。將費用顯示到聊天。",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "使用公會銀行修理",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "在使用你自己的金幣之前，嘗試用公會銀行支付修理費用。",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "嘗試另一處資金",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "如果首選修理來源無法支付，則嘗試你的金幣或公會銀行。",

    ["AUTOREPAIR_GUILD"] = "已使用公會銀行自動修理，花費 %s",
    ["AUTOREPAIR_DONE"] = "已自動修理，花費 %s",
    ["AUTOREPAIR_NO_FUNDS"] = "自動修理資金不足",

})
