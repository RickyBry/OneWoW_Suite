local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["KEYSTONE_TITLE"] = "신화 쐐기돌",
    ["KEYSTONE_DESC"] = "신화 쐐기돌 창이 열릴 때 슬롯이 비어 있고 가방에 쐐기돌이 있으면 삽입합니다.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "자동 삽입",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "창이 열리고 슬롯이 비어 있으면 쐐기돌을 삽입합니다.",
})
