local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["WAYGUIDE_TITLE"] = "路線指引",
    ["WAYGUIDE_DESC"] = "為目前追蹤的任務或自訂路徑點顯示距離和可穿透點擊的標記. 目標在螢幕外時, 箭頭停在螢幕邊緣, 抵達後標記會隱藏.",
    ["WAYGUIDE_GUIDE"] = "方向指引",
    ["WAYGUIDE_GUIDE_DESC"] = "用距離和不擋住點擊的標記跟隨目前追蹤的任務或自訂路徑點.",
    ["WAYGUIDE_DISTANCE"] = "%d碼",
})
