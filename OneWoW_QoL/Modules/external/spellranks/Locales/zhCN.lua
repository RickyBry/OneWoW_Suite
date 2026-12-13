local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["SPELLRANKS_TITLE"] = "法术等级",
    ["SPELLRANKS_DESC"] = "当你学会动作条上某个法术的更高等级时, 战斗结束后会换掉较低等级. 宏不会被修改.",
    ["SPELLRANKS_UPGRADE"] = "升级动作条等级",
    ["SPELLRANKS_UPGRADE_DESC"] = "战斗结束后, 把你已学会的最高等级放到仍是该法术较低等级的动作条按钮上.",
})
