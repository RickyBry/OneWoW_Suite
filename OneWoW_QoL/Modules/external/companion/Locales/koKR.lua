local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["COMPANION_TITLE"] = "애완동물 동행",
    ["COMPANION_DESC"] = "게임이 소환한 애완동물을 제거하면 몇 초 뒤에 즐겨찾는 애완동물을 무작위로 다시 소환합니다. 죽음, 로딩 화면, 비행 경로, 탈것이 해당됩니다. 직접 소환을 해제하면 다시 소환할 때까지 나오지 않습니다. 전투, 던전, 공격대, PvP, 은신 중이나 탈것을 탄 동안에는 소환하지 않습니다.",
    ["COMPANION_TOGGLE_RESUMMON"] = "즐겨찾기 다시 소환",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "게임이 애완동물을 제거한 뒤 즐겨찾는 애완동물을 무작위로 다시 데려옵니다.",
})
