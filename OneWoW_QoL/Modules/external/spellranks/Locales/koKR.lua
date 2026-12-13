local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["SPELLRANKS_TITLE"] = "주문 등급",
    ["SPELLRANKS_DESC"] = "행동 단축바에 있는 주문의 더 높은 등급을 배우면, 전투가 끝난 뒤 낮은 등급을 바꿉니다. 매크로는 바꾸지 않습니다.",
    ["SPELLRANKS_UPGRADE"] = "행동 단축바 등급 교체",
    ["SPELLRANKS_UPGRADE_DESC"] = "전투가 끝나면, 더 낮은 등급이 남아 있는 칸에 알고 있는 가장 높은 등급을 넣습니다.",
})
