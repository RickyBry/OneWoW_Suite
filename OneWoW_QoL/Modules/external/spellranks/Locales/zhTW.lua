local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["SPELLRANKS_TITLE"] = "法術等級",
    ["SPELLRANKS_DESC"] = "當你學會動作條上某個法術的更高等級時, 戰鬥結束後會換掉較低等級. 巨集不會被修改.",
    ["SPELLRANKS_UPGRADE"] = "升級動作條等級",
    ["SPELLRANKS_UPGRADE_DESC"] = "戰鬥結束後, 把你已學會的最高等級放到仍是該法術較低等級的動作條按鈕上.",
})
