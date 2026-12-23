local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR (replaces TEST placeholder), pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["QUESTTOOLS_TITLE"] = "퀘스트 도구",
    ["QUESTTOOLS_DESC"] = "퀘스트 수락, 완료 보고, 보상 강조, 대화를 자동화합니다. 같은 보조 키 아래에서 대화 창은 완료된 보고를 먼저 고르고, 그다음 받을 수 있는 퀘스트, 그다음 클라이언트가 유일한 선택으로 표시한 대화 항목 하나를 고릅니다. 건너뛰기 설정은 일일, 주간, 저레벨, 골드나 화폐가 필요한 퀘스트를 남겨 둡니다. 지역 추적은 추적 목록을 현재 지역으로 제한합니다.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "퀘스트 자동 수락",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "퀘스트 창이 나타나면 퀘스트를 자동으로 수락합니다. 건너뛰기 설정은 일일, 주간, 저레벨, 또는 골드나 화폐가 필요한 퀘스트를 남겨 둘 수 있습니다. 퀘스트 자동화가 보조 키를 정하고, 그 키를 누르고 있으면 자동 수락을 건너뛸지 아니면 먼저 눌러야 하는지 정합니다.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "일일 퀘스트 건너뛰기",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "자동 수락이 켜져 있으면 일일 퀘스트를 수락하지 않습니다.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "주간 퀘스트 건너뛰기",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "자동 수락이 켜져 있으면 주간 퀘스트를 수락하지 않습니다.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "골드나 화폐가 필요한 퀘스트 건너뛰기",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "자동 수락이 켜져 있으면 골드나 화폐가 필요한 퀘스트를 수락하지 않습니다.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "저레벨 퀘스트 건너뛰기",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "자동 수락이 켜져 있으면 저레벨 퀘스트를 수락하지 않습니다.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "현재 지역 퀘스트만 추적",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "현재 지역에 없는 퀘스트의 추적을 해제하고, 그 지역에 들어가면 다시 추적합니다. 추적 중인 퀘스트를 오른쪽 클릭하면 고정되어 계속 추적됩니다. 고정한 퀘스트는 저장됩니다.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "이 퀘스트를 모든 지역에서 추적 상태로 유지합니다.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "이 퀘스트는 해당 지역에 있는 동안에만 추적합니다.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "퀘스트 자동 완료 보고",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "모든 요구 조건을 충족하면 퀘스트를 자동으로 완료하고 보고합니다. 여러 보상이 있으면 선택을 기다립니다.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "최고 보상 강조",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "상인 판매 가치가 가장 높은 퀘스트 보상 아이템에 금화 아이콘을 표시합니다.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "자동 대화 (퀘스트 표시 줄)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "퀘스트 표시(QuestLabelPrepend)로 지정된 대화 옵션, 즉 UI가 퀘스트 스타일 라벨로 표시하는 것과 같은 줄을 자동으로 선택합니다. 여러 개가 해당되면 보이는 줄 텍스트로 결정합니다. 퀘스트 자동화가 보조 키를 정하고, 그 키를 누르고 있으면 자동 대화를 건너뛸지 아니면 먼저 눌러야 하는지 정합니다. 클라이언트에 C_GossipInfo와 QuestLabelPrepend(FlagsUtil / Enum.GossipOptionRecFlags) 지원이 필요합니다.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "대화 단축키",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "대화 창이나 퀘스트 창이 열려 있는 동안 1-9 키로 해당 선택지나 퀘스트를 고르고, 스페이스 키로 퀘스트를 수락, 계속 또는 완료합니다. 각 줄에 번호가 표시됩니다. 키는 단축키 설정의 OneWoW QoL 항목에서 바꿀 수 있습니다.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "퀘스트 자동화",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "자동화에 보조 키 필요",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "켜면 자동 수락, 완료 보고, 퀘스트 대화는 보조 키를 누르고 있는 동안에만 실행됩니다. 끄면 보조 키를 누르고 있지 않을 때 실행됩니다.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "보조 키",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "퀘스트 자동화가 확인하는 키입니다. Shift, Ctrl 또는 Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r 대화: API 이름 vs UI 버튼 텍스트",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API 순서 %s 이름 %s 아이콘 %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (GossipFrame 스크롤 버튼):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (없음 - GossipFrame이 열려 있나요?)",

})
