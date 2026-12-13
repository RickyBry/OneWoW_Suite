local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["GEMHELPER_TITLE"] = "보석 도우미",
    ["GEMHELPER_DESC"] = "열린 보석 홈에 맞는 가방의 보석을 보여 줍니다. 보석을 클릭하면 집어 듭니다.",
    ["GEMHELPER_TOGGLE_LIST"] = "보석 목록 표시",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "보석 장착 창 옆에 맞는 보석을 표시합니다.",
    ["GEMHELPER_EMPTY"] = "가방에 맞는 보석이 없습니다.",
})
