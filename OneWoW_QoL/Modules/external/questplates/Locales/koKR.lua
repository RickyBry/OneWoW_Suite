local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR (replaces TEST placeholder), pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["QUESTPLATES_TITLE"] = "퀘스트 이름표",
    ["QUESTPLATES_DESC"] = "수행 중인 퀘스트에 아직 집계되는 몬스터의 이름표에 퀘스트 아이콘과 임무 진행 상태를 표시합니다.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "진행 상태 표시",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "이름표에 임무가 얼마나 진행되었는지 표시합니다.",
})
