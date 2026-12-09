local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["AFKPANEL_TITLE"] = "자리 비움 패널",
    ["AFKPANEL_DESC"] = "ESC 메뉴와 같은 캐릭터 카드와 지역 카드, 그리고 알림, 초기화 시간, 전문 기술 등이 있는 정보 카드가 있는 전체 화면 자리 비움 오버레이입니다. 독 배경은 선택입니다.",
    ["AFKPANEL_CAMERA_SPIN"] = "카메라 회전",
    ["AFKPANEL_SHOW_DOCK"] = "독 배경 표시",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "자리 비움 카드 뒤의 금색 막대를 표시합니다. 끄면 카드가 캐릭터 위에 떠 있습니다.",
    ["AFKPANEL_SHOW_MODEL"] = "캐릭터 표시",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "자리 비움 카드 사이에 캐릭터를 표시합니다. 끄면 카드와 카메라 회전만 남습니다.",
    ["AFKPANEL_ACTION"] = "캐릭터 동작",
    ["AFKPANEL_ACTION_DESC"] = "자리 비움 화면에서 캐릭터가 하는 동작입니다. 기본은 손인사 후 춤을 춥니다.",
    ["AFKPANEL_ACTION_DANCE"] = "춤",
    ["AFKPANEL_ACTION_SIT"] = "앉기",
    ["AFKPANEL_ACTION_STAND"] = "서기",
    ["AFKPANEL_ACTION_WAVE"] = "손인사",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - 자리 비움 모드",
})
