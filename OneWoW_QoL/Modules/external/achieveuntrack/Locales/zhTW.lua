local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["ACHIEVEUNTRACK_TITLE"] = "取消追蹤已完成成就",
    ["ACHIEVEUNTRACK_DESC"] = "在你登入時自動掃描並取消追蹤已完成的成就。釋放在當機或跨角色完成後可能卡住的隱藏追蹤欄位。",

    ["ACHIEVEUNTRACK_UNTRACKED"] = "已取消追蹤完成的成就：%s",

})
