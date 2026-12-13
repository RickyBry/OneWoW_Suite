local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["WAYGUIDE_TITLE"] = "길안내",
    ["WAYGUIDE_DESC"] = "추적 중인 퀘스트나 사용자 웨이포인트의 거리와 클릭이 통과하는 표식을 보여 줍니다. 목표가 화면 밖에 있으면 화면 가장자리에 화살표가 있고, 도착하면 표식이 숨습니다.",
    ["WAYGUIDE_GUIDE"] = "방향 안내",
    ["WAYGUIDE_GUIDE_DESC"] = "추적 중인 퀘스트나 사용자 웨이포인트를 거리 표시와 클릭을 막지 않는 표식으로 따라갑니다.",
    ["WAYGUIDE_DISTANCE"] = "%d미터",
})
