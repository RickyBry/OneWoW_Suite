-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "koKR", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "OneWoW 오버레이",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "아이콘 선택기",
    ["PICKER_BACKGROUNDS"] = "배경",
    ["PICKER_FRAMES"] = "테두리",
    ["PICKER_ICONS"] = "아이콘",
    ["PICKER_ADVANCED"] = "고급 설정",
    ["PICKER_SPECIAL"] = "특수 옵션",
    ["PICKER_PRESETS"] = "디자인 프리셋",
    ["PICKER_LINK"] = "프리셋에 연결",
    ["PICKER_COPY"] = "복사본 사용",
    ["PICKER_LINK_HINT"] = "이 프리셋을 변경하면 연결된 아이콘에도 변경 사항이 적용됩니다. 아이콘을 편집하면 복사본이 생성됩니다.",
    ["PICKER_SAVE_AS"] = "다른 이름으로 저장",
    ["PICKER_DELETE_PROMPT"] = "저장한 디자인을 삭제할까요?",
    ["PICKER_DELETED_HINT"] = "연결된 아이콘은 마지막 모습을 유지합니다.",
    ["PICKER_NAME"] = "디자인 이름",
    ["PICKER_FAVORITE_NAME"] = "즐겨찾기 이름을 입력한 다음 Enter 키를 누르거나 다른 이름으로 저장을 클릭하세요.",
    ["PICKER_BAD_NAME"] = "아직 사용하지 않은 새 이름을 입력하세요.",
    ["PICKER_BAD_IMPORT"] = "유효하지 않은 디자인 코드입니다.",
    ["PICKER_CODE"] = "여기에 디자인 코드를 붙여넣으세요.",
    ["PICKER_RESET_LAYER"] = "레이어 초기화",
    ["PICKER_RESET_ALL"] = "모두 초기화",
    ["PICKER_RESTORE"] = "기본값 사용",
    ["PICKER_NO_ICON"] = "아이콘 없음",
    ["PICKER_NO_CUSTOM_ICON"] = "사용자 지정 아이콘 없음",
    ["PICKER_ORIGINAL"] = "원본",
    ["PICKER_TRANSPARENT"] = "투명",
    ["PICKER_CONTEXT"] = "미리보기 대상",
    ["PICKER_NOTES"] = "메모 목록",
    ["PICKER_ITEM"] = "가방 아이템",
    ["PICKER_VISIBLE"] = "표시",
    ["PICKER_THEME"] = "테마",
    ["PICKER_QUALITY"] = "아이템 등급",
    ["PICKER_NOTE_COLOR"] = "메모 색상",
    ["PICKER_TIP_ORIGINAL"] = "이 레이어의 원래 색상을 유지합니다.",
    ["PICKER_TIP_CUSTOM"] = "이 레이어에 입힐 색상을 선택합니다. 나중에 색상 견본을 클릭하여 변경할 수 있습니다.",
    ["PICKER_TIP_THEME"] = "테마의 첫 번째 강조색을 사용합니다. 테마가 바뀌면 색상도 바뀝니다.",
    ["PICKER_TIP_THEME2"] = "테마의 두 번째 강조색을 사용합니다. 테마가 바뀌면 색상도 바뀝니다.",
    ["PICKER_TIP_CLASS"] = "캐릭터의 직업 색상을 사용합니다.",
    ["PICKER_TIP_QUALITY"] = "아이템 품질에 해당하는 색상을 사용합니다.",
    ["PICKER_TIP_NOTE"] = "메모에 지정된 색상을 사용합니다.",
    ["PICKER_TIP_RARITY"] = "현재 희귀도에 해당하는 색상을 사용합니다.",
    ["PICKER_TIP_FACTION"] = "진영 색상을 사용합니다.",
    ["PICKER_ANGLE"] = "회전",
    ["PICKER_THICKNESS"] = "두께",
    ["PICKER_FLIP_X"] = "좌우 뒤집기",
    ["PICKER_FLIP_Y"] = "상하 뒤집기",
    ["PICKER_SHAPE"] = "모양",
    ["PICKER_ADDITIVE"] = "더하기 혼합",
    ["PICKER_PULSE"] = "맥동",
    ["PICKER_FADE"] = "서서히 사라짐",
    ["PICKER_BOUNCE"] = "튀어 오르기",
    ["PICKER_SHAKE"] = "흔들기",
    ["PICKER_FLOAT"] = "떠다니기",
    ["PICKER_BREATHE"] = "은은한 맥동광",
    ["PICKER_ORBIT"] = "공전",
    ["PICKER_SPARKLE"] = "반짝임",
    ["PICKER_SHIMMER"] = "아른거림",
    ["PICKER_INTENSITY"] = "강도",
    ["PICKER_REVERSE"] = "방향 반전",
    ["PICKER_DELAY"] = "반복 간격 (초)",
    ["PICKER_RECENT"] = "최근 사용",
    ["PICKER_ATLASES"] = "블리자드 아틀라스",
    ["PICKER_GAME"] = "게임 아이콘",
    ["PICKER_GAME_ONLY"] = "블리자드 아이콘만 사용할 수 있습니다. 게임 아이콘을 선택하거나 해당 아이콘의 파일 ID를 입력하세요.",
    ["PICKER_CREST_ONLY"] = "OneWoW 문장을 선택하세요.",
    ["PICKER_INPUT"] = "아틀라스, 파일 ID, 경로 또는 파일 이름",
    ["PICKER_CUSTOM_HELP"] = "사용자 지정 이미지",
    ["PICKER_CUSTOM_STEPS"] = "정지 이미지(PNG, TGA 또는 BLP)를 다음 폴더에 바로 넣으세요:\n%s\n\n하단 입력란에 확장자를 포함한 파일 이름(예: MyIcon.png)을 입력한 후 %s 버튼을 클릭하세요.",
    ["PICKER_CUSTOM_SIZE"] = "움직이는 이미지는 피하세요. 파일 크기는 작게 유지하고 128x128픽셀을 권장합니다. 이미지가 클수록 불러올 때 메모리를 더 많이 사용합니다.",
    ["PICKER_INVALID"] = "이미지를 사용할 수 없습니다.",
    ["PICKER_EMPTY"] = "일치하는 이미지가 없습니다.",
    ["PICKER_PRESET_GOLD"] = "전설의 금빛",
    ["PICKER_PRESET_RARE"] = "희귀 몬스터",
    ["PICKER_PRESET_DANGER"] = "위험한 NPC",
    ["PICKER_PRESET_QUEST"] = "퀘스트 표시",
    ["PICKER_PRESET_TREASURE"] = "보물 상자",
    ["PICKER_PRESET_NOTE"] = "중요 메모",
    ["PICKER_PRESET_COLLECT"] = "미수집품",
    ["PICKER_PRESET_UPGRADE"] = "장비 업그레이드",
    ["PICKER_ARTWORK"] = "이미지",
    ["PICKER_LAYERS"] = "레이어 목록",
    ["PICKER_LAYER"] = "레이어",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "UI 테스트",
    ["DEBUG_PANEL_TITLE"] = "디버그",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "커서 아래 아이콘",
    ["DEBUG_ICON_WATCH_TIP"] = "OneWoW 아이콘 위에 커서를 올립니다. 클릭하면 미디어 경로를 복사합니다. 오른쪽 클릭이나 Esc로 끕니다.",
    ["DEBUG_ICON_NONE"] = "OneWoW 아이콘 없음",
    ["DEBUG_ICON_MISSING"] = "없음: %s",
    ["DEBUG_MISSING_PINK"] = "없는 OneWoW 미디어를 분홍색으로",
    ["DEBUG_MISSING_PINK_TIP"] = "없는 OneWoW 미디어 파일을 분홍색으로 표시합니다. 다른 애드온은 그대로 둡니다. 켜기 전까지는 꺼져 있습니다.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "아이콘 디자이너 검토",
    ["DEBUG_IDR_HINT"] = "행을 클릭하면 해당 화면이 열립니다.",
    ["DEBUG_IDR_UNMARKED"] = "표시 없음",
    ["DEBUG_IDR_COUNTS"] = "유지 %d, 삭제 %d, 표시 없음 %d",
    ["DEBUG_IDR_FILTER_ALL"] = "모든 위치",
    ["DEBUG_IDR_LOC_TODO"] = "할 일 행",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "노트 속성",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "섹션 머리글 메뉴",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "단계 행 메뉴",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "사용자 오버레이",
    ["DEBUG_IDR_LOC_SECTION"] = "섹션",
    ["DEBUG_IDR_LOC_GROUP"] = "그룹 아이콘",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "선택한 검색 바로가기의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_STANDALONE"] = "대상 없이 단독 아이콘 디자이너를 엽니다",
    ["DEBUG_IDR_DOES_NOTE"] = "해당 노트의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_TODO"] = "할 일 항목의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_CATEGORY"] = "분류의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_PIN"] = "해당 핀의 모양을 설정합니다",
    ["DEBUG_IDR_DOES_PACK"] = "핀 팩의 공유 모양을 설정합니다",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "해당 목록의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "해당 섹션의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "해당 단계의 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_CURSOR"] = "해당 커서 모양을 설정합니다",
    ["DEBUG_IDR_DOES_OVERLAY"] = "해당 오버레이 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "블리자드 아이콘 창에서 단일 아이콘 선택기를 엽니다",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "해당 섹션 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "해당 분류 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "해당 그룹 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "은행 탭 아이콘을 고릅니다",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "해당 발송 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "해당 목록 아이콘을 설정합니다",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "해당 파밍 그룹 아이콘을 설정합니다",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "바로가기를 선택한 뒤 아이콘 디자이너 링크를 사용하세요.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "노트 추가를 클릭해 아이콘 디자이너 버튼을 보세요.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "노트 속성을 열어 아이콘 디자이너 버튼을 보세요.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "분류 관리를 클릭해 분류 아이콘을 보세요.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins가 꺼져 있습니다. 이 위치를 검토하려면 켜세요.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "핀 팩을 연 뒤 팩 모양을 여세요.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "이 항목에 나온 행이나 칸을 오른쪽 클릭하세요.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "선택한 목록에서 편집을 클릭하세요.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "섹션에서 편집을 클릭하세요.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "단계에서 편집을 클릭하세요.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "장비 업그레이드 오버레이를 선택하세요.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "사용자 오버레이를 선택하세요.",
    ["DEBUG_IDR_HINT_MACROS"] = "매크로 아이콘 선택기를 열어 아이콘 디자이너 버튼을 보세요.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "분류를 선택하고 그룹 기준을 없음이 아닌 값으로 바꾸세요.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "은행 탭을 오른쪽 클릭한 뒤 탭 아이콘을 클릭하세요.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "발송을 선택하세요.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "목록을 오른쪽 클릭한 뒤 목록 아이콘을 선택합니다.",
    ["DEBUG_IDR_HINT_FARM"] = "파밍 그룹 머리글을 오른쪽 클릭하세요.",
    ["UITEST_CORE"] = "코어",
    ["UITEST_SCREENS"] = "화면",
    ["UITEST_POPUPS"] = "팝업",
    ["UITEST_CONFIRMS"] = "확인 창",
    ["UITEST_CAT_MAIN"] = "메인",
    ["UITEST_CAT_DIALOGS"] = "대화 상자",
    ["UITEST_CAT_CONFIRMATIONS"] = "확인",
    ["UITEST_CAT_BUTTONS"] = "버튼",
    ["UITEST_CAT_CONTROLS"] = "컨트롤",
    ["UITEST_BUTTON_VIEW"] = "버튼 보기",
    ["UITEST_CONTROL_VIEW"] = "컨트롤 보기",
    ["UITEST_PREVIEW_LANG"] = "테스트 언어",
    ["UITEST_HINT"] = "대화 상자와 확인 창은 실제 창을 엽니다. 그 버튼은 닫기만 합니다. 버튼과 컨트롤 행은 애드온이 그리는 컨트롤입니다. 클릭되지 않습니다.",
    ["UITEST_COPY_LINK"] = "링크 복사",
    ["UITEST_COPY_TEXT"] = "텍스트 복사",
    ["UITEST_PASTE"] = "붙여넣기",
    ["UITEST_AUCTIONATOR"] = "Auctionator 알림",
    ["UITEST_TSM"] = "TSM 알림",
    ["UITEST_CATALOG_REPORT"] = "카탈로그 보고서",
    ["UITEST_DELETE_ROLE"] = "역할 삭제",
    ["UITEST_DELETE_SHORTCUT"] = "단축 검색 삭제",
    ["UITEST_SAMPLE"] = "예시",
    ["UITEST_TOAST"] = "알림",
    ["UITEST_TOAST_INSTANCE"] = "인스턴스 알림",
    ["POPUP_TRIM"] = "팝업 창 강조 테두리",
    ["DROP_SHADOW"] = "그림자",
    ["TITLE_BAR_FILL"] = "제목 표시줄 채우기",
    ["TITLE_BAR"] = "제목 표시줄",
    ["TITLE_BAR_NORMAL"] = "보통",
    ["TITLE_BAR_THIN"] = "얇게",
    ["HUB_NAV"] = "이동 방식",
    ["HUB_NAV_DESC"] = "창 위에 드롭다운 또는 탭을 표시합니다.",
    ["HUB_NAV_DROPDOWNS"] = "드롭다운",
    ["HUB_NAV_TABS"] = "탭",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "전투 중에는 해당 애드온을 불러올 수 없습니다. 전투 종료 후 다시 시도하세요.",
    ["LOAD_FAIL_OPTED_OUT"] = "해당 애드온은 이 캐릭터에서 소프트 비활성화되어 있습니다. 먼저 기능 관리에서 활성화하세요.",
    ["LOAD_FAIL_UNKNOWN"] = "해당 애드온을 불러올 수 없습니다.",

    ["HOME_TAB"] = "처음으로",
    ["SEARCH_NO_RESULTS"] = "일치하는 설정이나 기능이 없습니다.",
    ["PROFILES_SUBTAB"] = "프로필",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "UI 및 애드온 설정",
    ["PROFILES_SETTINGS_DESC"] = "OneWoW 테마, 언어, 오버레이, 포털 설정과 모든 QoL 토글을 저장합니다. 내보내 설정을 공유하거나 다른 플레이어의 설정을 가져오세요.",
    ["PROFILES_NAME"] = "프로필 이름",
    ["PROFILES_SAVE"] = "프로필 저장",
    ["PROFILES_IMPORT_PROFILE"] = "프로필 가져오기",
    ["PROFILES_IMPORT"] = "가져오기",
    ["PROFILES_EMPTY"] = "저장된 프로필이 없습니다. 위에서 하나 저장하세요.",
    ["PROFILES_DEFAULT_BADGE"] = "계정 기본값 - 자동 갱신",
    ["PROFILES_ACTIVE"] = "사용 중",
    ["PROFILES_UPDATED"] = "갱신: %s",
    ["PROFILES_SAVED_AT"] = "저장: %s",
    ["PROFILES_CORE"] = "코어",
    ["PROFILES_CORE_DETAIL"] = "코어 (%s)",
    ["PROFILES_QOL"] = "QoL (%d modules)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "내보내기",
    ["PROFILES_LOAD"] = "불러오기",
    ["PROFILES_RESTORE_NOW"] = "지금 복원",
    ["PROFILES_SELECT_ALL"] = "모두 선택",
    ["PROFILES_DELETE_TITLE"] = "프로필 삭제",
    ["PROFILES_DELETE_MSG"] = "설정 프로필 %s을(를) 삭제할까요? 되돌릴 수 없습니다.",
    ["PROFILES_NAME_EMPTY"] = "프로필 이름은 비울 수 없습니다.",
    ["PROFILES_NAME_RESERVED"] = "이름 %s은(는) 예약되어 있습니다.",
    ["PROFILES_SAVED_OK"] = "설정 프로필 저장: %s",
    ["PROFILES_IMPORTED_OK"] = "설정 프로필 가져옴: %s",
    ["PROFILES_IMPORT_FAIL"] = "가져오기 실패: %s",
    ["PROFILES_EXPORT_TITLE"] = "프로필 내보내기: %s",
    ["PROFILES_EXPORT_HINT"] = "모두 선택하고 복사(Ctrl+A, Ctrl+C)하여 이 프로필을 공유하세요:",
    ["PROFILES_EXPORT_FILE"] = "-- OneWoW 설정 프로필\n-- 버전: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "UI 및 애드온 설정 프로필 가져오기",
    ["PROFILES_IMPORT_HINT"] = "내보낸 프로필 데이터를 아래에 붙여 넣은 다음 가져오기를 누르세요:",
    ["PROFILES_ERR_EMPTY"] = "입력이 비어 있음",
    ["PROFILES_ERR_PARSE"] = "읽기 오류",
    ["PROFILES_ERR_EXEC"] = "실행 오류",
    ["PROFILES_ERR_FORMAT"] = "형식이 잘못됨",
    ["PROFILES_ERR_UNKNOWN"] = "알 수 없는 오류",
    ["PROFILES_IMPORTED_NAME"] = "가져옴",
    ["PROFILES_IMPORTED_DEFAULT"] = "가져온 기본값",
    ["PROFILES_CHAR_TITLE"] = "캐릭터 백업",
    ["PROFILES_CHAR_DESC"] = "캐릭터의 단축키, 매크로, 게임 설정, 활성 애드온, OneWoW 데이터를 저장합니다. 내보내 부캐에 복원하거나 공유하세요.",
    ["PROFILES_CHAR_KEYBINDS"] = "단축키",
    ["PROFILES_CHAR_ACC_MACROS"] = "계정 매크로",
    ["PROFILES_CHAR_CHAR_MACROS"] = "캐릭터 매크로",
    ["PROFILES_CHAR_GAME"] = "게임 설정",
    ["PROFILES_CHAR_ADDON_SET"] = "애드온 세트",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "애드온 설정",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "저장된 캐릭터 프로필이 없습니다.",
    ["PROFILES_CHAR_SAVED_BY"] = "%s 님이 저장",
    ["PROFILES_CHAR_KEYBINDS_N"] = "단축키 (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "계정 매크로 (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "캐릭터 매크로 (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "애드온 (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "애드온 설정 (%d)",
    ["PROFILES_CHAR_RESTORE"] = "복원",
    ["PROFILES_CHAR_DELETE_TITLE"] = "캐릭터 프로필 삭제",
    ["PROFILES_CHAR_DELETE_MSG"] = "캐릭터 프로필 %s을(를) 삭제할까요? 되돌릴 수 없습니다.",
    ["PROFILES_CHAR_SAVED_OK"] = "캐릭터 프로필 저장: %s",
    ["PROFILES_CHAR_DELETED"] = "캐릭터 프로필 삭제: %s",
    ["PROFILES_CHAR_RESTORED"] = "캐릭터 프로필 복원: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "변경을 적용하려면 UI를 다시 불러와야 합니다.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "다시 불러오기 필요",
    ["PROFILES_CHAR_RELOAD_MSG"] = "복원한 설정을 적용하려면 UI를 다시 불러와야 합니다. 지금 다시 불러올까요?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "지금 다시 불러오기",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "프로필 복원: %s",
    ["PROFILES_CHAR_SELECT"] = "복원할 항목:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "모두 선택하고 복사(Ctrl+A, Ctrl+C)하여 이 프로필을 공유하세요:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- OneWoW 캐릭터 프로필\n-- 버전: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "캐릭터 프로필 가져오기",
    ["PROFILES_CHAR_IMPORTED"] = "캐릭터 프로필 가져옴: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "매크로 한도에 도달하여 건너뜀: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "프로필 이름이 없습니다",
    ["PROFILES_CHAR_N_KEYBINDS"] = "단축키 %d",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "계정 매크로 %d",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "캐릭터 매크로 %d",
    ["PROFILES_CHAR_N_GAME"] = "게임 설정 %d",
    ["PROFILES_CHAR_N_ADDON_SET"] = "애드온 세트 변경 %d",
    ["PROFILES_CHAR_N_SETTINGS"] = "애드온 설정 %d",
    ["MANAGE_FEATURES_SUBTAB"] = "기능 관리",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "역할 및 부캐",
    ["ROLES_ALTS_TITLE"] = "역할 및 부캐",
    ["ROLES_ALTS_DESC"] = "역할(예: 제작 캐릭터, 메인 캐릭터)을 만들고 캐릭터를 할당하여 OneWoW가 추적하는 캐릭터를 관리하세요. 역할을 사용하면 관심 있는 캐릭터의 부캐 정보만 툴팁에 표시할 수 있습니다.",
    ["ROLES_ALTS_NEED_AT"] = "역할과 부캐에는 OneWoW AltTracker가 필요합니다.",
    ["ROLES_ALTS_INSTALL"] = "설치",
    ["ROLES_SECTION"] = "역할",
    ["ROLES_SECTION_DESC"] = "캐릭터를 이름이 있는 역할로 묶습니다. 한 캐릭터는 여러 역할에 속할 수 있습니다. 부캐 범위를 지원하는 툴팁에서 이 역할을 사용할 수 있습니다.",
    ["ROLE_PRIORITY_DESC"] = "기능 관리에서는 각 기능을 설정한 역할 중 목록에서 가장 위에 있는 역할의 설정이 적용됩니다. 캐릭터별 설정은 역할보다 우선합니다.",
    ["ROLE_MOVE_UP"] = "역할 위로 이동",
    ["ROLE_MOVE_DOWN"] = "역할 아래로 이동",
    ["ROLES_NEW_BTN"] = "+ 새 역할",
    ["ROLES_NONE"] = "아직 역할이 없습니다. 하나를 만들어 시작하세요.",
    ["ROLES_MEMBER_COUNT"] = "캐릭터 %d명",
    ["ROLES_ASSIGN_BTN"] = "할당",
    ["ROLES_NEW_TITLE"] = "새 역할",
    ["ROLES_RENAME_TITLE"] = "역할 이름 변경",
    ["ROLES_NAME_LABEL"] = "역할 이름",
    ["ROLES_DELETE_CONFIRM"] = "역할 \"%s\"을(를) 삭제할까요? 캐릭터 데이터는 유지되며 역할 그룹만 제거됩니다.",
    ["ROLES_ASSIGN_NONE"] = "캐릭터를 찾을 수 없습니다.",
    ["CHAR_LIST_TITLE"] = "캐릭터 목록",
    ["CHAR_LIST_DESC"] = "OneWoW에서 캐릭터를 선택할 때 표시할 정보를 고르세요. 이름은 항상 표시되며, 이름이 같으면 서버도 표시됩니다. 길드원은 다른 플레이어를 선택할 수 있는 목록에만 표시됩니다.",
    ["CHAR_LIST_GUILD"] = "길드원 포함",
    ["CHAR_LIST_COLOR"] = "목록에 직업 색상 사용",
    ["CHAR_LIST_REALM"] = "서버 표시",
    ["CHAR_LIST_LEVEL"] = "레벨 표시",
    ["CHAR_LIST_RANK"] = "길드 등급 표시",
    ["CHARS_SECTION"] = "캐릭터",
    ["CHARS_SECTION_DESC"] = "OneWoW에 데이터가 있는 모든 캐릭터입니다. 게임에서 삭제하거나 이름을 바꾼 캐릭터를 선택하여 모든 OneWoW 데이터베이스에서 제거하세요. 제거 후 UI가 다시 로드됩니다.",
    ["CHARS_NEED_ALTTRACKER"] = "캐릭터를 보고 관리하려면 AltTracker를 불러오세요.",
    ["CHARS_REMOVE_BTN"] = "선택 항목 제거",
    ["CHARS_COUNT"] = "모든 데이터베이스에서 캐릭터 %d명 발견",
    ["CHARS_NONE"] = "어떤 데이터베이스에서도 캐릭터를 찾을 수 없습니다.",
    ["CHARS_ROLES_LABEL"] = "역할:",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "제거 확인",
    ["CHARS_REMOVE_CONFIRM"] = "모든 OneWoW 데이터베이스에서 캐릭터 %d명을 영구 삭제할까요?\n\n|cFFFF6666%s|r\n\n되돌릴 수 없습니다. UI가 다시 로드됩니다.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "선택된 캐릭터가 없습니다.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "캐릭터 역할, 툴팁 부캐 필터, 삭제된 캐릭터의 OneWoW 데이터베이스 제거는 설정 / %s에서 관리합니다.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "역할 및 부캐 열기",
    ["HOME_STANDALONE_ADDONS"] = "독립형 애드온",
    ["HOME_STATUS_NOT_FOUND"] = "찾을 수 없음",
    ["PLACEHOLDER_ENABLE_POINTER"] = "다음에서 활성화:",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "이 화면은 여러 애드온의 데이터를 결합합니다. 아이템을 보려면 기능 관리에서 아래 소스 중 하나를 활성화하세요.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "곧 제공 예정",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "클릭하여 OneWoW 전환",
    ["MINIMAP_MODULES_LOADED"] = "%d개 모듈 로드됨",
    ["MINIMAP_RIGHT_CLICK"] = "우클릭하여 옵션 열기",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Ctrl+C를 눌러 복사하세요",
    ["COPYPASTE_HINT_COPY_MAC"] = "Cmd+C를 눌러 복사하세요",

    ["WIZARD_TITLE"] = "OneWoW에 오신 것을 환영합니다",
    ["MANAGE_SCOPE_LABEL"] = "적용 대상:",
    ["MANAGE_SCOPE_ALL"] = "모든 캐릭터",
    ["MANAGE_INHERIT"] = "개별 설정 초기화",
    ["MANAGE_CUSTOMIZED"] = "사용자 지정",
    ["MANAGE_ROLE_PREFIX"] = "역할: %s",
    ["MANAGE_OFFLINE_HINT"] = "저장한 설정은 다음 로그인부터 적용됩니다. WoW에서 비활성화한 애드온은 애드온 목록에서 활성화해야 합니다.",
    ["MANAGE_SCOPE_HELP"] = "캐릭터는 역할 설정을 먼저 상속하고, 그다음에 모든 캐릭터 설정을 상속합니다. 개별 설정 초기화를 선택한 후 변경 사항을 적용하면 상속한 설정으로 돌아갑니다.",
    ["MANAGE_RESET_PENDING"] = "변경 사항을 적용하면 개별 설정이 초기화됩니다.",
    ["MANAGE_ROLE_MISSING"] = "삭제된 역할입니다. 다른 대상을 선택하세요.",
    ["MANAGE_CURRENT"] = "%s (현재)",
    ["MANAGE_KEEP_EDITS"] = "저장하지 않은 변경 사항만 새 선택 항목으로 옮길까요, 아니면 버릴까요?",
    ["MANAGE_ROLE_HINT"] = "이 역할의 설정은 모든 캐릭터 설정보다 우선합니다. 우선순위가 더 높은 역할과 캐릭터별 설정은 이 역할보다 우선합니다. 변경 사항은 다음 로그인부터 적용됩니다.",
    ["MANAGE_ACCOUNT_HINT"] = "모든 캐릭터의 기본 설정입니다. 역할별 설정과 캐릭터별 설정은 유지됩니다.",
    ["WIZARD_HERO_TITLE"] = "OneWoW 설정 구성",
    ["WIZARD_HERO_SUBTITLE"] = "실제로 사용하는 애드온을 선택하세요. OneWoW가 지원 데이터 모듈을 관리합니다.",
    ["WIZARD_HERO_DESC"] = "프리셋으로 시작한 뒤 각 기능 카드를 세밀하게 조정하세요. 체크 해제된 애드온은 재시작 후 완전히 비활성화되어 메모리, CPU, SavedVariables를 사용하지 않습니다.",
    ["WIZARD_HERO_CALLOUT"] = "스마트 설정 마법사",
    ["WIZARD_PRESET_MINIMAL"] = "최소",
    ["WIZARD_PRESET_MANUAL"] = "수동",
    ["WIZARD_APPLY_TOOLTIP"] = "재시작 없이 적용합니다. 소프트 비활성화된 기능을 다시 사용하면 즉시 불러옵니다. 체크 해제된 기능은 다음 재시작 또는 로그인 시 불러오지 않습니다.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "적용 및 재시작을 사용하세요: WoW 애드온 목록에서 비활성화된 애드온을 다시 사용하려면 재시작이 필요합니다.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "적용할 대기 중인 변경 사항이 없습니다.",
    ["WIZARD_APPLY_RELOAD"] = "적용 및 재시작",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "변경 사항을 WoW 애드온 목록에 기록하고 지금 재시작합니다. WoW 목록에서 기능을 완전히 비활성화하거나 다시 활성화할 때 사용하세요.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "재시작이 필요하지 않습니다. 소프트 활성/비활성에는 적용 또는 행별 애드온 불러오기 버튼을 사용하세요.",
    ["WIZARD_LOAD_ADDON"] = "애드온 불러오기",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "재시작 없이 이 기능을 지금 불러옵니다.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "데이터 애드온 불러오기",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "재시작 없이 이 기능과 선택한 데이터 애드온을 지금 불러옵니다.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "다시 표시하지 않음",
    ["WIZARD_GROUP_FEATURES"] = "핵심 기능",
    ["WIZARD_SUMMARY_SELECTED"] = "선택된 애드온",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "데이터 모듈",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "현재 확장팩과 바로 이전 확장팩의 퀘스트 데이터베이스와 완료 추적.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "오리지널부터 용군단까지 퀘스트 데이터. 이전 확장팩을 보거나, 모든 퀘스트를 검색하거나, 퀘스트 보상을 찾을 때 불러옵니다.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "NPC, 상점, 전투, 아이템 검색의 판매처 정보.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "아이템 검색, 저널 전리품, 상인, 레시피에 쓰는 아이템 이름과 식별 정보.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "이 확장팩의 장소, NPC, 퀘스트, 아이템, 지도 핀. Catalog 탭을 열면 해당 데이터가 로드됩니다. 건너뛰려면 주제를 끄세요.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "확장팩이 아직 없는 Catalog 행. 확장팩을 알면 그쪽으로 옮깁니다.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "퀘스트 보관함 끄기",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "Catalog에서:\n• 오리지널부터 용군단 퀘스트가 퀘스트 탭, 검색, 아이템 검색 보상에서 빠집니다\n\n현재 확장팩과 바로 이전 확장팩은 퀘스트 팩에서 그대로 동작합니다.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Catalog 끄기",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Catalog 자체:\n• 모든 Catalog 탭이 비어 있음\n• 확장팩, 기타, 전문기술 데이터가 로드되지 않음\n\n다른 곳:\n• ESC 및 AFK 지역 카드에 지역/던전 데이터가 없음\n• 아이템 툴팁에 드롭, 상인, 퀘스트, 제조법 출처가 표시되지 않음\n• QoL 전문기술 패널에 Catalog 제조법 데이터가 없음\n• 쇼핑 리스트의 제작 감지, 제작 주문, 제조법 선택이 비어 있음\n• AltTracker 전문기술 위치와 제조법 정보가 제한됨\n\n이미 이번 접속에서 Catalog가 로드되었다면 적용 후 재시작으로 메모리에서 내리세요.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "아이템 데이터베이스 끄기",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "Catalog에서:\n• 아이템 검색 이름과 아이템 행이 비어 갑니다\n• 저널 전리품, 상인 재고, 레시피 행은 라이브 채움 전까지 제공된 아이템 이름이 없습니다\n\n다른 곳:\n• QoL 아이템 추적기와 아이템 식별을 쓰는 다른 화면은 라이브 아이템 이름을 기다립니다",
    ["WIZARD_SUMMARY_RELOAD"] = "재시작 상태",
    ["WIZARD_SUMMARY_PENDING"] = "변경 사항 대기 중",
    ["WIZARD_RELOAD_TEXT"] = "기능 선택이 저장되었습니다. UI를 재시작할까요?",
    ["WIZARD_RELOAD_NOW"] = "지금 재시작",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "진행도, 골드, 전문기술, 은행, 경매, 잠금 등 캐릭터 간 대시보드.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "제품군 백과사전: 저널, NPC, 전문기술, 퀘스트, 아이템 출처, 수집품, 주거. 다른 OneWoW 창도 이 데이터를 사용합니다.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "캐릭터, 플레이어, NPC, 지역, 아이템, OneWay Pins에 대한 메모를 작성합니다.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "세계 지도와 미니맵의 사용자 지정 랜드마크입니다. 끄면 탭, 아이콘, 추가 메뉴가 숨겨집니다. 저장된 핀은 남습니다.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "맞춤 추적 목록, 가이드, 일일/주간, 할 일 목록을 만듭니다.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "자동 획득, 자동 수리, 좌표, 탈것, 패널, 인터페이스 토글 기능 팩.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "분류, 정렬, 가져오기가 있는 통합 가방, 은행, 길드 은행 UI.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "전문기술 및 부캐릭터 인벤토리 인식이 있는 쇼핑 및 제작 재료 목록.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "캐릭터와 전투부대 은행 간 골드 및 아이템 이동을 자동화합니다.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "선택적 수령, 주소록, 부캐 물류 배송이 있는 우편함 대체.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "프레임 검사, 이벤트, 오류, 전역 변수, 아틀라스 탐색 개발자 유틸리티.",

    ["HOME_COMMAND_OPTIONS"] = "명령어 옵션",
    ["HOME_SUMMARY_FORMAT"] = "애드온 %d개 로드됨 | %d개 주의 필요",
    ["HOME_SUMMARY_FORMAT_ONE"] = "애드온 %d개 로드됨 | %d개 주의 필요",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s이(가) 활성화되어 있지만 로드되지 않았습니다. 기능 관리에서 로드하세요.",
    ["HOME_ATTENTION_RELOAD"] = "%s이(가) 활성화되었습니다. 변경 사항이 있으며 적용하려면 UI를 다시 불러와야 합니다.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s이(가) %s 없이 실행 중입니다. 일부 기능이 제한됩니다 - 기능 관리를 확인하세요.",
    ["HOME_ATTENTION_BROKEN"] = "%s을(를) 로드할 수 없음: %s",
    ["HOME_ATTENTION_DISMISS"] = "닫기",
    ["HOME_NOT_INSTALLED"] = "설치되지 않음",
    ["FEATURE_GET_MISSING"] = "%s이(가) 설치되어 있지 않습니다. CurseForge 링크를 복사해 설치한 뒤 UI를 다시 불러오십시오.",
    ["FEATURE_GET_PACK_MISSING"] = "%s이(가) 설치되어 있지 않습니다. %s에 포함되어 있습니다. CurseForge 링크를 복사해 설치한 뒤 UI를 다시 불러오십시오.",
    ["FEATURE_GET_DISABLED"] = "%s이(가) 설치되어 있지만 꺼져 있습니다. 사용하려면 활성화하십시오.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s이(가) 애드온 목록에서 비활성화되어 있습니다. 활성화한 뒤 UI를 다시 불러오십시오. CurseForge 링크를 복사해 다시 설치할 수도 있습니다.",
    ["FEATURE_GET_NOT_LOADED"] = "%s이(가) 활성화되어 있지만 로드되지 않았습니다. 지금 로드하십시오.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s을(를) 로드할 수 없음: %s",
    ["FEATURE_GET_LINKS"] = "링크",
    ["FEATURE_GET_COPY"] = "복사",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "아직 링크 없음",
    ["FEATURE_GET_RELOAD_HINT"] = "아래 링크를 복사해 애드온을 설치한 뒤 UI를 다시 불러오십시오.",
    ["HOME_WHATS_NEW"] = "새로운 기능",
    ["WHATS_NEW_TITLE"] = "새로운 기능 - %s",
    ["WHATS_NEW_DONT_SHOW"] = "애드온이 업데이트될 때까지 다시 표시하지 않음",
    ["WHATS_NEW_NO_NOTES"] = "이 버전에는 변경 내용이 없습니다.",
    ["WHATS_NEW_UPDATED"] = "업데이트됨",
    ["WHATS_NEW_FOOTER"] = "위 목록이 이 애드온의 모든 변경입니다. 릴리스 노트 버튼은 위키 사본을 엽니다.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "릴리스 노트",
    ["WHATS_NEW_H_HOME_BODY"] = "홈의 '주의 필요'는 실제 문제(버전 불일치, 로드 실패, 데이터 팩 누락)만 표시하며, 의도적으로 끈 기능은 세지 않습니다. 중요하지 않은 항목은 닫을 수 있습니다.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "슬래시 명령어",
    ["WHATS_NEW_H_SLASH_BODY"] = "일부 채팅 명령이 바뀌었습니다. 예전 이름을 매크로에 썼다면 고쳐 주세요. 가방 바는 /1wbb 입니다. 텍스트 복사는 /1wcopytext 또는 /1wct 입니다.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "허브 검색",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "OneWoW 제목 표시줄 검색창에 입력하면 해당 설정, 기능, 창으로 이동합니다. 짧은 질문도 됩니다. popup pins처럼 입력해 보세요.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "설정",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "켜기/끄기는 현재 상태를 보여 주는 단일 버튼입니다(부드러운 초록 켜기, 흐린 끄기+빨간 글자). 행은 왼쪽 제목 | 설명, 오른쪽 켜기/끄기 - 가방, QoL 기능, 툴팁 등에 사용됩니다.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - 포털",
    ["WHATS_NEW_H_PORTALS_BODY"] = "ESC 포털은 1시즌 플라이아웃을 유지하고 표시하거나 숨길 수 있는 2시즌 줄을 추가합니다. 한밤 2 시즌 던전 이동이 포함됩니다. 배우지 않은 포털은 흐리게 표시할 수 있고, 설정이나 메뉴가 열린 동안 ESC 아이콘 크기를 조절할 수 있습니다.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - 툴팁",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "아이템 추적의 어디서 구하는지에 숨은 퀘스트나 내부 퀘스트가 더 이상 나오지 않고, 그 줄에 퀘스트나 업적 ID도 나오지 않습니다. 도감이 켜져 있지만 그 데이터가 메모리에 없으면 도감 데이터가 로드되지 않았습니다라고 표시됩니다.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "전문기술 제조법은 오리지널부터 한밤(패치 12.1)까지 최신이며, 재료, 숙련도, 알고 있는 경우 습득처가 표시됩니다. 이름은 게임 언어를 따릅니다. Storage가 있으면 보유/필요 수량, 보유 중, 재료 보유 필터는 그대로입니다.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "켠 확장팩마다 퀘스트가 불러옵니다. 오리지널부터 한밤(패치 12.1) 목록은 우리가 가진 핀과 텍스트가 채워져 있습니다. 퀘스트를 열거나 확장팩 및 완료 필터를 바꾸거나, 퀘스트 NPC와 대화하고 보상을 받아도 더 이상 멈추지 않습니다. 시작 또는 반납 이름을 누르면 Catalog NPC에서 그 사람이 열립니다. 우리가 넣지 않은 퀘스트를 받으면 저장됩니다.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "상인 탭은 오리지널부터 한밤까지 상점을 방문하기 전에 보여 줍니다. 이름, 지역, 아이템 이름은 보는 동안 채워지고, 일반 상점 아이템은 골드 가격이 표시됩니다. 하우징, 보급 장교, PvP, 길드, 구렁 상점은 유형이 붙습니다. 상인을 열면 나머지는 계속 채워집니다. 확장팩, 지역, 화폐, 유형으로 거를 수 있습니다.",
    ["WHATS_NEW_H_MAIL_BODY"] = "우체통에서 WoW UI / One UI로 기본 WoW 우체통과 전환하며, 우편을 끄지 않습니다. WoW UI에서는 자동 수령과 배송 자동 실행이 동작하지 않습니다. /1wmail 또는 미니맵으로 One UI로 돌아갑니다.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "자동 탈것",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "자동 탈것은 전투 및 다른 오라 제한 상황에서 감지를 멈추고, 비밀 강화 효과를 검사하지 않고 은신을 감지하며, 오라 데이터가 제한되어도 오류가 나지 않습니다. 플레이어 탈것 툴팁도 같은 보호를 사용합니다.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Journal 전리품이 모험 안내서와 같습니다. 세계 카드는 야외 우두머리와 야외 희귀를 각각 전리품과 함께 나열하고, 해당 확장팩의 탐험 및 모험가 업적도 포함합니다. 인스턴스 유형에 지역과 도시도 있습니다. 세계 허브는 전체 목록을 유지하고, 희귀, 우두머리, 업적의 핀은 지역을 알면 그 장소의 카드를 엽니다. 모든 확장팩의 도시와 야외 지역이 Journal에 포함됩니다. 카드에 우두머리, 희귀, 아이템, 업적 수가 표시됩니다. 여러 희귀에게서 나오는 전리품은 각 희귀에 표시됩니다. 알려진 우두머리나 희귀에 속한 추가 항목은 그 만남에 들어가고, 나머지는 일반 전리품에 남습니다. 출처 아이콘은 모험 안내서 또는 OneWoW 데이터를 표시합니다. AllTheThings가 로드되면 Journal에 ATT 감지됨이 표시되고, 실시간 데이터가 있으면 추가됩니다. 구렁은 내부 전쟁과 한밤에 있으며 풍요로운 구렁 필터는 그대로입니다. Journal과 카드 열기가 멈추지 않습니다.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "가방 설정 >> 일반에서 가방, 은행(개인과 전투부대 함께), 길드 은행을 각각 따로 대체할 수 있습니다. #disenchantable (#de)로 마력 추출이 가능한 아이템을, #midnights1 / #midnights2로 한밤 1 시즌과 2 시즌 장비를 찾습니다.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - 제작 주문",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "내가 제공에 이미 가진 재료가 표시됩니다. 아직 부족한 재료만 표시를 켜면 숨깁니다. 골드 열은 골드만 표시할 수 있습니다. 행에 커서를 올리면 실버와 코퍼가 나옵니다. 옵션은 열 아래에 있습니다.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - 아이콘 브라우저",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "QoL 기능에 아이콘 브라우저가 있습니다. 매크로, 은행 탭, 길드 은행 탭, 장비 구성, 형상변환 복장 아이콘을 고를 때 검색하고 필터할 수 있습니다.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Progress 공격대는 공격대 귀속과 모험 안내서로 우두머리를 셉니다. 해일결속 동굴은 주간 세계 처치를 포함합니다. 신화+ 열은 이번 시즌 지도를 쓰므로 영어 이름과 맞추지 않아도 최고 기록이 나옵니다.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "오래된 던전이나 공격대에서 우두머리 전투를 시작해도 더 이상 오류가 나지 않습니다.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "QoL의 웨이포인트 화살표는 클릭이 좌표를 보낼 곳을 고릅니다. 블리자드 지도 핀이거나, 해당 애드온이 켜져 있으면 TomTom입니다. TomTom은 로드되기 전까지 감지되지 않음으로 표시됩니다. 같은 선택이 추적기 단계, OneWay Pins, 상인, NPC, 귀환석에 적용됩니다.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "신규 기능 - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "은행, 제작대, 상인 등 다시 찾을 장소를 저장합니다. 핀은 직접 고른 아이콘으로 세계 지도와 미니맵에 남습니다. Notes >> OneWay Pins 탭이나 세계 지도의 OneWoW 핀 단추에서 엽니다. 자기 유닛 프레임을 오른쪽 클릭하면 발밑에 핀을 놓고, NPC 대상 프레임을 오른쪽 클릭하면 그 NPC를 고정합니다. 위치 찾기로 지역 안 NPC를 찾습니다. 지역에서 핀 목록 표시(기본 켜짐)는 고정 창에 표시로 표시된 핀 목록을 엽니다. 표시된 핀이 없으면 목록이 없습니다. 메모 없이도 목록을 사용할 수 있습니다. 목록을 끌어 별도 위치를 저장하거나 목록에 마우스를 올리고 지역 메모에 붙이기를 켜면 고정된 지역 메모를 따라 이동합니다. 미니맵 핀 애니메이션은 기본으로 꺼져 있습니다. 기능 관리의 Notes에서 OneWay Pins를 켜거나 끕니다. 지도, 클릭, 크기 옵션은 OneWay Pins 설정 패널에 있습니다. 지도 클릭 메뉴는 그 패널에서 끌 수 있습니다. 켜져 있으면 세계 지도에서 추가는 기본이 Ctrl-오른쪽입니다.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - 핀 팩",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "OneWay Pins를 팩으로 묶습니다. 핀 탭의 한 줄이 그룹 전체를 나타냅니다. 가져온 팩도 직접 만든 것과 같이 핀을 추가, 삭제, 이름 변경, 순서를 바꿀 수 있습니다. 핀이나 팩을 오른쪽 클릭하면 더 많은 동작이 있습니다. 팩을 끄면 그 안의 핀이 지도에서 모두 숨겨집니다. 팩 모양을 정하거나 핀마다 아이콘, 배경, 효과를 따로 줄 수 있습니다. 팩 문자열을 가져오거나 내보내거나, 핀을 팩으로 보낼 수 있습니다.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "데이터베이스 업데이트",
    ["WHATS_NEW_H_DATABASE_BODY"] = "Home과 기능 관리에는 확장팩별 Catalog 데이터와 기타, 전문 기술이 표시됩니다. 확장팩을 켜면 모든 Catalog 탭에서 쓸 수 있습니다. 지역, NPC, 퀘스트, 아이템 검색을 열면 켠 확장팩 데이터가 로드됩니다. 그 탭에서 빼려면 확장팩 아래 주제를 끄세요.",
    ["WHATS_NEW_H_ESC_TITLE"] = "ESC 메뉴",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC에는 이제 캐릭터 카드, 지역 카드, 차원문만 나옵니다. 우편, 내구도, 경매 알림은 캐릭터 카드에 있습니다. 마우스를 올리면 자세한 내용이 나오고, 클릭하면 열립니다. 지역 카드는 아이템 알림 아이콘을 유지하며, 쪽지 아이콘에 마우스를 올리면 지역 쪽지가 나옵니다. 지역 도감이 로드되지 않았으면 카드에 표시됩니다. 왼쪽 클릭은 그 지역을 열고, 오른쪽 클릭은 팩을 불러온 뒤 카드를 새로 고칩니다. AFK와 인스턴스 알림도 같은 문구를 씁니다. 알림 칸과 별도의 지역 쪽지 블록은 없어졌습니다.",
    ["WHATS_NEW_H_AFK_TITLE"] = "자리 비움 패널",
    ["WHATS_NEW_H_AFK_BODY"] = "자리 비움 화면의 캐릭터는 가운데 빈칸에 있고 캐릭터, 지역, 정보 카드를 가리지 않습니다. 마법부여, 채광, 약초채집, 무두질 주간 퀘스트는 제출하면 완료로 표시됩니다.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - 수집품과 주거",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog에 아이템 검색 옆에 수집품과 주거 탭이 있습니다. 수집품은 형상변환, 탈것, 애완동물, 장난감과 수집 여부를 보여 줍니다. 주거는 장식과 보유 수를 보여 줍니다. 상인, 드롭, 퀘스트 출처를 클릭하면 해당 Catalog 탭이 열립니다.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "카탈로그 - NPC",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "카탈로그 NPC 탭에는 상점, 기술 전문가, 퀘스트 제공자, 희귀와 보스가 나옵니다. 전투 카드에는 유형, 처치 퀘스트, 관련 퀘스트, 전리품, 위치가 있습니다. 퀘스트, 전리품 보기, 위치를 클릭하면 퀘스트, 지역 또는 지도로 이동합니다.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "쇼핑 목록 - 파밍",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "쇼핑 목록에 파밍 탭이 생겼습니다. 계정 공유 목록이 획득 장소별로 모이고, 상인 안내와 경매장 검색으로 파밍 대신 살 수 있는지 보여 줍니다. 수집품에서 파밍 의도를 정하면 아이템 ID를 알 수 있을 때 파밍 목록에 추가됩니다.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "우편과 쇼핑 목록에 동일한 빠른 배송 및 고급 배송 목록이 표시됩니다. 두 곳 모두에서 두 유형의 배송을 만들고 수정할 수 있습니다. 새 빠른 배송은 기본적으로 OneWoW 우체통에서 검토를 기다립니다. 발송하려면 활동 >> 처리를 선택하세요.",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - 미니맵 버튼 수집기",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "OneWoW 미니맵 줄에 Mail, Settings, Portals 단추를 넣을 수 있습니다. 수집기 설정에서 각각 켜고 끕니다. Mail이 켜져 있으면 OneWoW 아이콘을 오른쪽 클릭해 Mail 열기도 됩니다.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "업데이트 알림",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "근처에 더 새로운 OneWoW를 쓰는 사람이 있으면 채팅, 팝업, 홈의 주의 필요로 알려 줍니다. CurseForge 또는 onewow.net에서 받으세요.",
    ["WHATS_NEW_H_NAV_TITLE"] = "뒤로 및 앞으로",
    ["WHATS_NEW_H_NAV_BODY"] = "OneWoW 제목 표시줄에 뒤로와 앞으로가 생겼습니다. 이번 세션에서 연 구역과 탭, 보고 있던 퀘스트, NPC, 상인을 기억합니다. 창을 닫으면 기록이 지워집니다.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - 경매",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "만료된 경매 알림은 아직 경매나 우편에 남아 있는 매물만 세며, 기록의 만료 매물을 모두 세지 않습니다. 전체 검색은 가격 데이터가 준비되면 시작하며 Waiting for auction data에 머물지 않습니다.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - 경매장 가격",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "너무 일찍 끝난 검색으로 저장된 경매 가격을 지웠습니다. 같은 골드 가격이 여러 줄에 보이던 것도 포함됩니다. 경매장을 열고 다시 검색하세요. 검색은 전체 목록이 올 때까지 기다립니다. 5분 뒤에 다시 시작할 수 있습니다. 15분 안에는 경매장이 무시할 수 있어 먼저 경고를 보여 줍니다.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - 아이템",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "아이템에서 가방, 은행, 전투부대, 길드 위치를 누르면 Bags 탐색기에서 해당 보관함이 열립니다. 은행 탭은 없습니다.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - 탐색기",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "가방, 은행, 탐색기가 같은 둥근 OneWoW 패널을 사용합니다. 창 구성 설정에 검색, 상단 바, 캐릭터 목록용 탐색기 스위치가 있습니다. 탐색기는 저장된 보관함을 계속 읽기 전용으로 엽니다.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "대화에서 배운 퀘스트 보상은 그 뒤 아이템 출처로 나타납니다. 빈 출처 줄은 도감이 켜져 있지만 그 데이터가 메모리에 없으면 도감 데이터가 로드되지 않았습니다라고 표시합니다. 전문 기술 창은 Tradeskills 데이터가 아직 로드되지 않았을 때 더 이상 오류가 나지 않습니다.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "창 글자",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "버튼과 라벨 글자가 창을 처음 열 때 나타납니다. 새로운 기능과 손님 주문도 포함하며, 그 글꼴을 한 번 쓰기 전까지 빈칸으로 남지 않습니다.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - 캐릭터 카드",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "캐릭터 카드는 실버나 코퍼 없이 골드만 표시할 수 있습니다. 옵션은 ESC 메뉴 패널 설정의 캐릭터 카드 아래에 있습니다.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - 퀘스트 자동화",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "퀘스트 자동화는 자동 수락, 완료 보고, 퀘스트 대화가 실행되기 전에 SHIFT, CTRL 또는 ALT를 요구할 수 있습니다. 끄면 그 키를 누르고 있는 동안 완료 보고를 포함한 해당 동작이 건너뛰어집니다.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "각 배송의 대상 아래에 다른 서버 선택이 있습니다. 보내기는 그대로입니다. 배송 취소는 이 서버 그룹 밖에서 편지 전체를 받을 수 없는 사람이 있으면 아무것도 보내지 않고, 활동에 이름이 남습니다. 전투부대 아이템만은 이 서버 그룹에 편지 전체를 보내고, 다른 서버의 캐릭터에게는 전투부대 아이템을 보냅니다.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "퀘스트 목록에 최신 정식 서버 업데이트로 추가된 퀘스트가 포함됩니다.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "퀘스트 상태",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "퀘스트 목록 아이콘은 가장 강한 상태 하나를 보여 줍니다. 전투부대 전체 완료, 이 캐릭터에서 완료, 이 캐릭터에서 진행 중, 추적 캐릭터에서 완료, 추적 캐릭터에서 진행 중, 또는 시작 전입니다. 빨간 표시는 다른 상태도 해당된다는 뜻입니다. 아이콘에 마우스를 올리면 무엇이 해당되는지 볼 수 있습니다. 즐겨찾기 별은 오른쪽 가운데에 있습니다.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "퀘스트 대화",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "Catalog를 꺼도 퀘스트 대화에서 오류가 나지 않습니다.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Forever의 Catalog가 이 게임의 지역, 퀘스트, 아이템, NPC, 제작법을 보여 줍니다. Alt Tracker가 Forever에서 캐릭터를 기록합니다. 신화+, 위대한 금고 같은 Retail 전용 열은 Retail에만 남습니다.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - 현재 확장팩",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog는 지금 있는 확장팩만 로드하므로 탭이 더 빨리 열리고 메모리를 덜 씁니다. 나머지는 필터에서 확장팩이나 전체를 고르거나 아이템 검색에 두 글자 이상 입력하면 로드됩니다. 이 지역에는 지도에 있는 모든 던전, 공격대, 구렁이 계속 표시됩니다.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - 지도 핀",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins는 각 확장팩의 보물, 희귀, 상인, 문양, 축제, 차원문과 그 밖의 핀 종류를 각자 팩으로 나눕니다. Pins 탭에서 팩을 켜거나 끄세요. 아직 쓰지 않던 확장팩 팩은 꺼진 상태로 시작합니다. 직접 저장한 핀은 그대로입니다. 핀 목록을 끌면 메모에서 분리되고 위치가 저장됩니다. 목록에 마우스를 올리면 지역 메모에 붙이기를 다시 켤 수 있습니다.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - 한밤 핀 팩",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins는 이제 한밤 팩만 표시합니다. 이전 확장팩 목록은 포함되지 않습니다. 그 핀이 아직 필요하면 팩 문자열을 가져오세요. 직접 저장한 핀은 그대로입니다.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "지금 플레이 중인 캐릭터로 다른 캐릭터를 설정하세요. 설정의 적용 대상에서 역할이나 캐릭터를 선택하세요. 역할 우선순위를 정하고 캐릭터 목록을 미리 볼 수도 있습니다.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "메모, 지도 핀, 오버레이 등에 사용할 아이콘을 만들어 보세요. 배경, 테두리, 아이콘을 각각 둥글게 만들고 움직임과 색상을 따로 설정할 수 있습니다. 여러 아이콘을 프리셋에 연결해 한 번에 변경하거나 복사본을 따로 편집하세요. 작품 목록에 정리된 아이콘 폴더가 들어 있습니다.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "검색",
    ["WHATS_NEW_H_SEARCH_BODY"] = "OneWoW 단축키에서 검색을 지정하면 어디서나 검색을 엽니다. 결과는 이름을 먼저 보여 주고, 무엇인지와 어디에 있는지를 그룹으로 보여 줍니다. 아이템 결과는 수집 상태와 부캐, 은행, 우편을 포함한 보관 위치를 보여 줍니다. 제작 아이템은 누가 만들 수 있는지 보여 줄 수 있습니다. 검색은 가지지 않은 애완동물, 장난감, 형상변환도 찾습니다. 결과를 클릭하면 설명을 읽습니다. 토글, 슬라이더, 값을 클릭하면 바뀝니다. Alt-클릭은 그 페이지를 엽니다. 꺼진 애드온 표시처럼 설정 이름을 입력하면 그 옵션을 찾아 바꿀 수 있습니다. mount를 입력하면 가진 탈것이 나오고, 이름을 입력하면 아이템, NPC, 퀘스트, 설정을 찾습니다. 목록 아래 칸이 선택한 결과를 보여 줍니다.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "시즌 아이콘",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "테마 - 아이콘에서 시즌을 고를 수 있습니다. 미국, 유럽, 아시아 기념일 세트를 고르고, 게임 달력을 켜거나 끄고, 조용한 날에 쓸 예비 아이콘을 고르세요. 12월에는 겨울맞이 축제가 보이고, 12월 25일에는 크리스마스가 나옵니다.",
    ["CMD_TOGGLE_ONEWOW"] = "OneWoW 전환",
    ["CMD_KEYWORD_HELP"] = "검색 키워드 도움말 열기",
    ["CMD_OPEN_ALTTRACKER"] = "AltTracker 열기",
    ["CMD_OPEN_NOTES"] = "Notes 열기",
    ["CMD_OPEN_CATALOG"] = "Catalog 열기",
    ["CMD_OPEN_TRACKERS"] = "Trackers 열기",
    ["CMD_OPEN_BAGS"] = "Bags 열기",
    ["CMD_BAGS_EXPORT"] = "Bags 설정 내보내기",
    ["CMD_OPEN_MAIL"] = "Mail 열기",
    ["CMD_OPEN_DD"] = "Direct Deposit 열기",
    ["CMD_MANUAL_DEPOSIT"] = "수동 입금",
    ["CMD_DEPOSIT_PAUSE"] = "입금 일시 중지",
    ["CMD_OPEN_QOL"] = "QoL 열기",
    ["CMD_OPEN_SL"] = "Shopping List 열기",
    ["CMD_SL_ADD"] = "활성 목록에 아이템 추가",
    ["CMD_OPEN_DEVTOOLS"] = "DevTools 열기",
    ["CMD_BAG_BAR"] = "가방 바 켜기/끄기",
    ["CMD_COPY_TEXT"] = "커서 아래 텍스트 복사",

    ["RESET_UI_SECTION"] = "창 - 레이아웃 초기화",
    ["RESET_UI_DESC"] = "OneWoW 창을 기본 크기와 위치로 재설정합니다.",
    ["RESET_UI_BTN"] = "창 재설정",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator가 OneWoW 툴팁의 경매장 가격 소스가 되었습니다. OneWoW가 겹치는 Auctionator 툴팁 줄을 껐습니다. Auctionator로 AH를 스캔하여 가격을 갱신하세요. 이 옵션이 켜져 있으면 OneWoW 전체 AH 스캐너 버튼이 숨겨집니다.",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW가 툴팁에 TSM 가격 줄을 표시합니다. 중복 정보를 피하려면 TSM > 설정 > 툴팁 설정에서 \"TSM 툴팁 사용\"을 끄거나, 필요 없는 개별 TSM 툴팁 줄을 지우세요.",

    ["HOME_STATUS_ALL"] = "모든 캐릭터에서 사용",
    ["HOME_STATUS_SOME"] = "일부 캐릭터에서 사용",
    ["HOME_STATUS_NOTLOADED"] = "사용 중이지만 불러오지 않음. 기능 관리에서 불러오세요.",
    ["HOME_STATUS_PENDING_DISABLE"] = "사용 및 불러옴, 다음 재시작 후 불러오지 않음.",
    ["HOME_STATUS_NONE"] = "이 캐릭터에서 사용 안 함",
    ["HOME_MANAGE_POINTER"] = "다음에서 기능 사용/사용 안 함:",
    ["HOME_MANAGE_LINK"] = "기능 관리",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "일부 OneWoW 애드온이 최신이 아니며 코어 버전 %s와(과) 일치하지 않습니다. 모든 애드온이 동일한 버전이 되도록 전체 OneWoW 모음을 다시 다운로드하세요.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "오래됨: %s. 모든 애드온을 %s(으)로 맞추려면 모음을 다시 설치하세요.",
    ["HOME_REMOTE_UPDATE"] = "더 새로운 OneWoW가 있습니다 (%s). 현재 버전은 %s입니다. onewow.net에서 받으세요.",
    ["VERSION_CHECK_CHAT"] = "더 새로운 OneWoW가 있습니다 (%s). onewow.net에서 받으세요.",
    ["VERSION_CHECK_POPUP_TITLE"] = "OneWoW 업데이트 있음",
    ["VERSION_CHECK_POPUP_BODY"] = "더 새로운 OneWoW가 있습니다.\n\n현재: %s\n최신: %s\n\nonewow.net에서 모음을 받으세요 (CurseForge 또는 사이트 zip).",
    ["VERSION_CHECK_DONT_SHOW"] = "이 버전에서는 다시 표시하지 않음",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "다운로드",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "지역 데이터베이스",
    ["CAT_MOD_NPCDB"] = "NPC 데이터베이스",
    ["CAT_MOD_ITEMDB"] = "아이템 데이터베이스",
    ["CAT_MOD_QUESTDB_CURRENT"] = "퀘스트 데이터베이스",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "퀘스트 보관함 데이터베이스",
    ["CAT_MOD_TRADESKILLDB"] = "전문 기술 데이터베이스",
    ["CAT_MOD_CATDB"] = "목록 데이터",
    ["CAT_MOD_ERA_CLASSIC"] = "오리지널",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "불타는 성전",
    ["CAT_MOD_ERA_WOTLK"] = "리치 왕의 분노",
    ["CAT_MOD_ERA_CATACLYSM"] = "대격변",
    ["CAT_MOD_ERA_MOP"] = "판다리아의 안개",
    ["CAT_MOD_ERA_WOD"] = "드레노어의 전쟁군주",
    ["CAT_MOD_ERA_LEGION"] = "군단",
    ["CAT_MOD_ERA_BFA"] = "격전의 아제로스",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "어둠땅",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "용군단",
    ["CAT_MOD_ERA_TWW"] = "내부 전쟁",
    ["CAT_MOD_ERA_MIDNIGHT"] = "한밤",
    ["CAT_MOD_ERA_OTHER"] = "기타",
    ["CAT_MOD_TOPIC_HUBS"] = "도시와 거점",
    ["CAT_MOD_TOPIC_ZONE"] = "지역과 던전",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "남은 전투",
    ["CAT_MOD_TOPIC_NPC"] = "NPC",
    ["CAT_MOD_TOPIC_QUEST"] = "퀘스트",
    ["CAT_MOD_TOPIC_MAPPIN"] = "지도 핀",

    ["HOME_UTILITIES"] = "유틸리티",
    ["HOME_SPECIAL_THANKS"] = "특별 감사",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla, 그리고 모든 베타 테스터",
    ["HUB_NAV_FAVS"] = "즐겨찾기",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "즐겨찾기 선택",
    ["SUBNAV_FAVORITE_TIP"] = "클릭하면 이 페이지를 즐겨찾기에 추가하거나 삭제합니다. 탭 모드에서는 즐겨찾기 탭에서 페이지를 드래그하여 순서를 바꿀 수 있습니다.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "메모 추가",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "탈것 정보 추가",
    ["UNIT_CTX_MATCH_MOUNT"] = "탈것 맞추기",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "메모 추가",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "메모 편집",
    ["UNIT_CTX_UPDATE_LOCATION"] = "위치 업데이트",
    ["UNIT_CTX_ADD_WAYPIN"] = "OneWay Pin 추가",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "여기에 OneWay Pin 추가",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "카탈로그에서 NPC 열기",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes가 불러와지지 않았습니다.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Player Mounts가 불러와지지 않았습니다.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "대상이 플레이어가 아닙니다.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "플레이어 메모가 이미 있습니다: %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "%s 위치 업데이트 (%.1f, %.1f) - %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "현재 위치를 확인할 수 없습니다.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s은(는) 탈것에 타고 있지 않습니다.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "수집품에 %s이(가) 없습니다.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "%s(이동 형태)은(는) 맞출 수 없습니다.",
    ["UNIT_CTX_CANNOT_FLYING"] = "비행 중에는 탈것을 바꿀 수 없습니다.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "탈것 맞추는 중: %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "%s 메모에 탈것 정보 추가됨.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "%s 메모에 탈것 정보가 이미 기록되어 있습니다.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "탈것 정보가 있는 메모를 %s에 대해 생성함.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "이동 형태: %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "탈것: %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "출처: %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "상태: %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "%s님의 탈것을 식별할 수 없습니다.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "OneWoW 창 전환",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "UI 재시작",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "아이템을 잡동사니로 표시",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "아이템을 보호로 표시",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "검색",
    ["SEARCH_HINT_CHECK"] = "토글을 클릭하면 바뀝니다. Alt-클릭: 이 옵션 표시.",
    ["SEARCH_HINT_OPEN"] = "클릭: 열기.",
    ["SEARCH_HINT_MOUNT"] = "클릭: 소환.",
    ["SEARCH_HINT_CATALOG"] = "클릭: Catalog.",
    ["SEARCH_HINT_QUEST"] = "클릭: 퀘스트.",
    ["SEARCH_HINT_NPC"] = "클릭: NPC.",
    ["SEARCH_HINT_ZONE"] = "클릭: 지역.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "클릭: 업적.",
    ["SEARCH_HINT_USE"] = "클릭: 사용.",
    ["SEARCH_HINT_TOYBOX"] = "클릭: 장난감 상자.",
    ["SEARCH_HINT_SPELL"] = "클릭: 마법책.",
    ["SEARCH_HINT_TITLE"] = "클릭: 칭호.",
    ["SEARCH_HINT_BAGS"] = "클릭: 가방.",
    ["SEARCH_HINT_MAIL"] = "클릭: 우편.",
    ["SEARCH_HINT_NOTE"] = "클릭: 노트.",
    ["SEARCH_HINT_PIN"] = "클릭: 지도 핀.",
    ["SEARCH_HINT_TRACKER"] = "클릭: 추적.",
    ["SEARCH_HINT_LIST"] = "클릭: 쇼핑 목록.",
    ["SEARCH_HINT_CHARACTER"] = "클릭: 캐릭터.",
    ["SEARCH_HINT_HOUSING"] = "클릭: 주택.",
    ["SEARCH_HINT_MOUNTS"] = "클릭: 탈것.",
    ["SEARCH_HINT_PETS"] = "클릭: 애완동물.",
    ["SEARCH_HINT_TRANSMOG"] = "클릭: 형상.",
    ["SEARCH_HINT_STORAGE"] = "클릭: 아이템.",
    ["SEARCH_HINT_SLIDER"] = "- 와 + 로 변경합니다. Alt-클릭: 이 옵션 표시.",
    ["SEARCH_HINT_DROPDOWN"] = "값을 클릭해 변경합니다. Alt-클릭: 이 옵션 표시.",
    ["SEARCH_KNOWN"] = "알고 있음",
    ["SEARCH_NOT_KNOWN"] = "모름",
    ["SEARCH_ALT_COLLECTED"] = "부 캐릭터 수집함",
    ["SEARCH_DRAG"] = "드래그하여 이동.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "오른쪽 클릭으로 검색창을 항상 표시, 흐리게 또는 숨길지 선택합니다.",
    ["SEARCH_IDLE_SHOW"] = "항상 표시",
    ["SEARCH_IDLE_DIM"] = "비활성 - 흐리게",
    ["SEARCH_IDLE_HIDE"] = "비활성 - 숨기기",
    ["SEARCH_IDLE_PRESS"] = "%s 키를 눌러 표시",
    ["SEARCH_IDLE_PRESS_TWO"] = "%s 또는 %s 키를 눌러 표시",
    ["SEARCH_IDLE_UNBOUND"] = "표시하려면 %s에서 키를 지정하세요",
    ["SEARCH_LINE_PLACE"] = "장소",
    ["SEARCH_LINE_BOSS"] = "우두머리",
    ["SEARCH_LINE_ACHIEVEMENT"] = "업적",
    ["SEARCH_LINE_TOY"] = "장난감",
    ["SEARCH_LINE_PET"] = "애완동물",
    ["SEARCH_LINE_SPELL"] = "주문",
    ["SEARCH_LINE_TITLE"] = "칭호",
    ["SEARCH_LINE_BAG"] = "가방: %d",
    ["SEARCH_LINE_BANK"] = "은행: %d",
    ["SEARCH_LINE_WARBAND"] = "전투부대 은행: %d",
    ["SEARCH_LINE_NOTE"] = "노트",
    ["SEARCH_LINE_PIN"] = "지도 핀",
    ["SEARCH_LINE_TRACKER"] = "추적",
    ["SEARCH_LINE_LIST"] = "쇼핑 목록",
    ["SEARCH_LINE_CHARACTER"] = "캐릭터",
    ["SEARCH_LINE_RECIPE"] = "제작법",
    ["SEARCH_LINE_HOUSING"] = "주택",
    ["SEARCH_LINE_MAIL"] = "우편",
    ["SEARCH_LINE_GOLD"] = "골드",
    ["SEARCH_LINE_VENDOR"] = "상인: %s",
    ["SEARCH_LINE_ZONE"] = "지역: %s",
    ["SEARCH_LINE_COST"] = "가격: %s",
    ["SEARCH_LINE_ILVL"] = "아이템 레벨 %d",
    ["SEARCH_LINE_COUNT"] = "보유 %d",
    ["SEARCH_LINE_NPC"] = "NPC",
    ["SEARCH_LINE_QUEST"] = "퀘스트",
    ["SEARCH_LINE_TRANSMOG"] = "형상",
    ["SEARCH_LINE_STORAGE"] = "보관",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "%s 제작 가능",
    ["SEARCH_STATE_ON"] = "켬",
    ["SEARCH_STATE_OFF"] = "끔",
    ["SEARCH_FILTER"] = "필터",
    ["SEARCH_FILTER_SHOW"] = "결과 표시",
    ["SEARCH_FILTER_OPTIONS"] = "OneWoW 옵션",
    ["SEARCH_FILTER_NPC"] = "NPC",
    ["SEARCH_FILTER_LOCATION"] = "장소",
    ["SEARCH_FILTER_ITEM"] = "아이템",
    ["SEARCH_FILTER_QUEST"] = "퀘스트",
    ["SEARCH_FILTER_MOUNT"] = "탈것",
    ["SEARCH_FILTER_COLLECTIBLE"] = "수집품",
    ["SEARCH_FILTER_SPELL"] = "주문",
    ["SEARCH_FILTER_SAVED"] = "노트와 목록",
    ["SEARCH_FILTER_ONLY"] = "만 표시",
    ["SEARCH_FILTER_ALL"] = "모두",
    ["SEARCH_FILTER_OWNED"] = "가진 것",
    ["SEARCH_FILTER_MISSING"] = "없는 것",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "단축어는 검색의 짧은 이름입니다. 사용자 키워드는 #name, 저장된 식은 SAVED(Name)으로 OneWoW 검색 칸에 입력합니다. 가방 분류가 여기 나와 이름을 볼 수 있습니다. 분류는 가방에서 고칩니다.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "사용자 지정 키워드 #%s을(를) 삭제할까요?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "저장된 표현식 %s을(를) 삭제할까요?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "모든 유형",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "이름 또는 표현식으로 필터",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "사용자 지정 키워드",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "저장된 표현식",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "잘못된 참조 확인",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "사용자 지정 키워드",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "저장된 표현식",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "가방 분류",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "편집할 바로가기를 선택하세요",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "표현식",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "키워드 삽입...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "표현식의 커서 위치에 삽입할 기본 제공 키워드를 선택하세요. 별칭은 검색용이며, 항상 기본 이름이 삽입됩니다.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "문자, 숫자, 밑줄",
    ["SEARCH_SHORTCUTS_USED_BY"] = "사용처",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "아직 참조하는 항목이 없습니다.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "+%d개 더",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "참조 %d개:",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "가방에서 열기",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "가방을 사용할 수 없습니다. 기능 관리에서 활성화하세요.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "이 필터와 일치하는 바로가기가 없습니다.",
    ["CATALOG_WRITE_PROCEED"] = "그래도 저장",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "그래도 삭제",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "그래도 이름 변경",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "이 이름 사용",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "\"%1$s\"을(를) 삭제하면 참조 %2$d개가 깨집니다:",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "\"%1$s\" 이름은 아직 이전 이름으로 사용 중입니다. 이를 되찾으면 참조 %2$d개의 의미가 조용히 바뀝니다:",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "이름을 바꾸면 자리를 만들기 위해 가장 오래된 이전 이름 \"%1$s\"이(가) 삭제되며, 참조 %2$d개가 아직 이를 사용합니다:",
    ["CATALOG_WRITE_SAFE_DELETE"] = "지금 \"%s\"을(를) 삭제해도 깨지는 것은 없습니다.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "지금 \"%s\" 이름을 되찾아도 바뀌는 것은 없습니다.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "지금 이전 이름 \"%s\"을(를) 버려도 깨지는 것은 없습니다.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "새 항목을 나중에 삭제하면 이 이름은 아무것도 가리키지 않게 됩니다. 이전 연결은 돌아오지 않습니다.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "지금은 문제가 없지만, 되돌아갈 수 있는 상태에 저장되어 있습니다:",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "이 중 하나를 불러오기 전까지는 아무것도 바뀌지 않습니다. 불러오면 위 텍스트가 가리킬 대상 없이 돌아옵니다.",
    ["CATALOG_WRITE_MORE"] = "... 외 %d개",
    ["CATALOG_WRITE_INCOMPLETE"] = "다른 애드온 %1$d개가 로드되지 않아 이 목록이 불완전할 수 있습니다: %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "키워드",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "표현식",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "가방 분류",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "이전 이름: %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "참조 확인",
    ["CATALOG_LINT_TITLE"] = "참조 확인",
    ["CATALOG_LINT_CLEAN"] = "모든 참조가 정상적으로 확인되며, 그 외 문제도 없습니다.",
    ["CATALOG_LINT_HEADER"] = "살펴볼 참조 %d개:",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "발견된 다른 문제:",
    ["CATALOG_LINT_INCOMPLETE"] = "애드온 %1$d개가 로드되지 않아 결과가 불완전합니다: %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "해당 항목 없음 - 오타이거나 삭제되었습니다",
    ["CATALOG_LINT_STATUS_FORMER"] = "이전 이름을 통해 확인됨",
    ["CATALOG_LINT_STATUS_EMPTY"] = "항목은 있으나 규칙이 없습니다",
    ["CATALOG_PRUNE_BUTTON"] = "이전 이름 정리",
    ["CATALOG_PRUNE_TITLE"] = "이전 이름 정리",
    ["CATALOG_PRUNE_NONE"] = "모든 이전 이름이 아직 어딘가에서 참조되고 있습니다. 정리할 항목이 없습니다.",
    ["CATALOG_PRUNE_BLOCKED"] = "안전하게 확인할 수 없습니다: 다음 애드온은 자체 표현식을 가지고 있으나 로드되지 않았습니다 - %s. 로드하거나 /1wsc prune apply force 를 사용하세요.",
    ["CATALOG_PRUNE_HEADER"] = "아무것도 참조하지 않는 이전 이름 %d개를 삭제할 수 있습니다:",
    ["CATALOG_PRUNE_TAIL"] = "이전 이름은 오래된 텍스트가 계속 해석되도록 하기 위해서만 존재합니다. 하나를 삭제하면 해당 항목의 슬롯이 비며, 이후 그 이름으로 작성한 것은 더 이상 일치하지 않습니다.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - %2$s 의 이전 이름",
    ["CATALOG_PRUNE_CONFIRM"] = "정리",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "아이템 알림",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "전부!",
    ["STATUSCARD_NOTES_HERE"] = "여기 쪽지",
    ["STATUSCARD_SOURCE_EMPTY"] = "여기 없음",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "클릭하면 %s을(를) 엽니다",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d개 더",
    ["STATUSCARD_CACHE_AVAILABLE"] = "보관함 사용 가능",
    ["STATUSCARD_NO_GUILD"] = "길드 없음",
    ["STATUSCARD_NO_COLLECTIONS"] = "이 장소에 수집품이 없습니다",
    ["STATUSCARD_RARES_FORMAT"] = "희귀 %d",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d 수집",
    ["STATUSCARD_MISSING_FORMAT"] = "%d개 남음",
    ["STATUSCARD_TMOGS_FORMAT"] = "형상변환: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "탈것: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "애완동물: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "장난감: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "제조법: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "주택: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "퀘스트: %d/%d",
    ["STATUSCARD_CITY"] = "도시",
    ["STATUSCARD_INSTANCE"] = "인스턴스",
    ["STATUSCARD_CLICK_CHARACTER"] = "클릭하면 캐릭터창을 엽니다",
    ["STATUSCARD_CLICK_CATALOG"] = "클릭하면 이 지역을 도감에서 엽니다",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "지역 도감이 로드되지 않았습니다",
    ["CATALOG_NOT_ENABLED"] = "도감이 활성화되지 않았습니다",
    ["CATALOG_NOT_LOADED"] = "도감 데이터가 로드되지 않았습니다",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "지금 불러오려면 오른쪽 클릭",
    ["STATUSCARD_ZONE_NOTES"] = "지역 쪽지",
    ["STATUSCARD_ZONE_TODOS"] = "할 일:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "쪽지 추가",
    ["STATUSCARD_NO_ZONE_NOTES"] = "이 지역의 쪽지가 없습니다",
    ["STATUSCARD_NO_NOTES"] = "쪽지 없음",
    ["STATUSCARD_AFK_TIME"] = "자리 비움: %s",
    ["STATUSCARD_ALERTS"] = "알림",
    ["STATUSCARD_NO_ALERTS"] = "현재 알림 없음",
    ["STATUSCARD_MAIL_WAITING"] = "우편 대기",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "곧 만료되는 경매 %d개",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "만료된 경매 %d개",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "대기 중인 경매 골드: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "부캐 %d개에 우편 대기",
    ["STATUSCARD_NO_MAIL"] = "읽지 않은 우편 없음",
    ["STATUSCARD_DURABILITY_FORMAT"] = "착용 내구도: %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "내구도가 낮습니다 (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "주간 초기화",
    ["STATUSCARD_DAILY_RESET"] = "일일 초기화",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "아직 수락하지 않음",
    ["STATUSCARD_RESTED"] = "휴식 경험치",
    ["STATUSCARD_FULLY_RESTED"] = "최대",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "상인은 팔기만 하는 게 아니라 수리도 합니다.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "자주 쓰는 여관에 귀환석을 연결하세요.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "우편은 우편함에 30일 동안 남습니다.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "가방이 가득 찹니다 - 안 쓰는 장비는 은행에 넣으세요.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "WoW 기본",
    ["GUI_EDIT_BOX"] = "입력 상자",
    ["GUI_TOGGLE_ON"] = "켬",
    ["GUI_TOGGLE_OFF"] = "끔",
    ["KW_CAT_GRAMMAR"] = "구문 및 연산자",
    ["KW_CAT_BIND"] = "귀속",
    ["KW_CAT_GEAR"] = "장비",
    ["KW_CAT_WEAPON"] = "무기",
    ["KW_CAT_SLOT"] = "장비 칸",
    ["KW_CAT_CLASS"] = "직업 / 전문화",
    ["KW_CAT_STAT"] = "능력치",
    ["KW_CAT_SOCKET"] = "홈 / 보석",
    ["KW_CAT_CONSUM"] = "소모품",
    ["KW_CAT_PROF"] = "전문 기술 / 제조법",
    ["KW_CAT_COLLECT"] = "수집품 (장난감 / 탈것 / 애완동물)",
    ["KW_CAT_TRANSMOG"] = "형상변환 / 촉매",
    ["KW_CAT_UPGRADE"] = "강화",
    ["KW_CAT_STATE"] = "아이템 상태",
    ["KW_CAT_CONTEXT"] = "아이템 맥락",
    ["KW_HELP_WINDOW_TITLE"] = "검색 키워드 및 구문",
    ["KW_HELP_FOOTER"] = "키워드를 클릭하면 검색창에 들어갑니다. & | ! (or and / or / not)로 조합하세요.",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "키워드 필터 (예: mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "검색 도움말",
    ["KW_HELP_BUTTON_DESC"] = "아이템 이름 또는 #keywords로 검색합니다. & | ! (or and / or / not)로 조합하세요. id= 는 아이템 ID이고, 숫자만 있으면 ilvl과 맞습니다. 클릭하면 키워드 칩이 열립니다.",
    ["KW_HELP_SEARCH_DESC"] = "아이템 이름 또는 #keywords로 검색합니다. & | ! (or and / or / not)로 조합하세요. id= 는 아이템 ID이고, 숫자만 있으면 ilvl과 맞습니다. ? 버튼으로 키워드 칩을 엽니다.",
    ["KW_GRAMMAR_AND"] = "두 조건이 모두 맞아야 합니다 (기본).",
    ["KW_GRAMMAR_OR"] = "조건 중 하나만 맞아도 됩니다.",
    ["KW_GRAMMAR_NOT"] = "조건을 부정합니다.",
    ["KW_GRAMMAR_GROUP"] = "괄호로 식을 묶습니다.",
    ["KW_GRAMMAR_RARE"] = "희귀 등급 아이템과 모두 맞습니다.",
    ["KW_GRAMMAR_BOUND"] = "귀속이거나 전투귀속인 아이템과 맞습니다.",
    ["KW_GRAMMAR_MIX"] = "OR과 AND를 함께 쓰는 예입니다.",
    ["KW_GRAMMAR_ILVL"] = "숫자 속성 비교와 범위.",
    ["KW_GRAMMAR_PRICE"] = "금/은/동 값: 50g, 10s 5c 또는 순수 구리.",
    ["KW_GRAMMAR_NAME"] = "아이템 이름 '포함' 일치 (글자만 적어도 같습니다).",
    ["KW_GRAMMAR_COMPLEX"] = "복잡한 예: 귀속되지 않은 아이템 레벨 600 이상의 영웅 등급 아이템.",
    ["VERSION_NEARBY_LINE"] = "근처: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "파티",
    ["VERSION_NEARBY_RAID"] = "공격대",
    ["VERSION_NEARBY_INSTANCE"] = "인스턴스",
    ["VERSION_NEARBY_GUILD"] = "길드",
    ["VERSION_NEARBY_YELL"] = "외침 범위",
    ["VERSION_NEARBY_WHISPER"] = "귓속말",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn 감지됨 - 강화 감지가 %s 모드를 사용합니다.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn 없음 - 강화 감지가 아이템 레벨 모드로 바뀌었습니다.",
    ["LOCALE_REPORT_TITLE"] = "OneWoW 언어",
    ["LOCALE_REPORT_NONE"] = "(없음)",
    ["LOCALE_REPORT_ACTIVE"] = "사용 중인 언어: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "지원: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d개 키 [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "shared/scope 충돌 없음.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d shared/scope 충돌:",
    ["LOCALE_REPORT_DEFINES"] = "%s 이(가) shared 키 %s 을(를) 정의함",
    ["LOCALE_REPORT_UNKNOWN"] = "알 수 없는 로케일 (SUPPORTED에 없음): ",
    ["FONT_FACE_ACTIONMAN"] = "Action Man",
    ["FONT_FACE_ADVENTURE"] = "Adventure",
    ["FONT_FACE_ATKINSON"] = "Atkinson Hyperlegible",
    ["FONT_FACE_BAZOOKA"] = "Bazooka",
    ["FONT_FACE_BLACKCHANCERY"] = "Black Chancery",
    ["FONT_FACE_CELESTIA"] = "Celestia Medium Redux",
    ["FONT_FACE_CONTINUUM"] = "Continuum Medium",
    ["FONT_FACE_DEJAVUSANS"] = "DejaVu Sans",
    ["FONT_FACE_DEJAVUSERIF"] = "DejaVu Serif",
    ["FONT_FACE_DIABLOHEAVY"] = "Diablo Heavy",
    ["FONT_FACE_DIEDIDIE"] = "DieDieDie",
    ["FONT_FACE_DORISPP"] = "DorisPP",
    ["FONT_FACE_EXPRESSWAY"] = "Expressway",
    ["FONT_FACE_FITZGERALD"] = "Fitzgerald",
    ["FONT_FACE_GENTIUMPLUS"] = "Gentium Plus",
    ["FONT_FACE_HACK"] = "Hack",
    ["FONT_FACE_HOMESPUN"] = "Homespun",
    ["FONT_FACE_HOOKEDUP"] = "All Hooked Up",
    ["FONT_FACE_LATO"] = "Lato",
    ["FONT_FACE_LIBERATIONMONO"] = "Liberation Mono",
    ["FONT_FACE_LIBERATIONSANS"] = "Liberation Sans",
    ["FONT_FACE_LIBERATIONSERIF"] = "Liberation Serif",
    ["FONT_FACE_POPPINSSEMIBOLD"] = "Poppins SemiBold",
    ["FONT_FACE_PTSANS"] = "PT Sans Narrow",
    ["FONT_FACE_ROBOTOCONDENSED"] = "Roboto Condensed Bold",
    ["FONT_FACE_SFATARIAN"] = "SF Atarian System",
    ["FONT_FACE_SFCOVINGTON"] = "SF Covington",
    ["FONT_FACE_SFMOVIEPOSTER"] = "SF Movie Poster",
    ["FONT_FACE_SFWONDERCOMIC"] = "SF Wonder Comic",
    ["FONT_FACE_SWFIT"] = "SWF!T",
    ["FONT_FACE_TEXGYRE"] = "TeX Gyre Adventor",
    ["FONT_FACE_TEXGYREBOLD"] = "TeX Gyre Adventor Bold",
    ["FONT_FACE_WENQUANYI"] = "WenQuanYi Zen Hei",
    ["FONT_FACE_YELLOWJACKET"] = "Yellowjacket",
    -- Locale-ui: keyword help, load banner, and debug slash chat.
    -- Machine-drafted.
    ["KW_HELP_ALIASES"] = "별칭: %s",
    ["KW_HELP_CLICK_INSERT"] = "클릭하면 검색창에 넣습니다.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00로드됨|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " 덤프 - 기록 %s, 이벤트 %d개",
    ["TRACE_DUMP_EMPTY"] = "  (이벤트 없음 - /1wtrace on 후 /reload 로 시작 과정을 기록하세요)",
    ["TRACE_ENABLED"] = ": |cFF00FF00켜짐|r. /reload 로 시작 과정을 기록한 뒤 /1wtrace dump",
    ["TRACE_DISABLED"] = ": 꺼짐. /1wtrace dump 는 계속 사용할 수 있습니다.",
    ["TRACE_CLEARED"] = ": 기록을 비웠습니다.",
    ["TRACE_USAGE"] = ": 사용법: /1wtrace on | off | clear | dump  (기록 %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (툴팁 데이터 없음)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d줄",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === 툴팁 디버그 ===",
    ["PE_DEBUG_ITEM"] = ": itemID=%s bag=%s slot=%s",
    ["PE_DEBUG_HYPERLINK"] = ": hyperlink=%s",
    ["PE_DEBUG_SEASON_LABEL"] = ": currentSeasonLabel=%q",
    ["PE_DEBUG_MPLUS"] = ": M+ display=%s milestone=%s reward=%s uiDisplay=%s global=%s expansionOrdinal=%s",
    ["PE_DEBUG_SEASONINFO"] = ": SeasonInfo displayUID=%s displayExp=%s LE_CURRENT=%s itemExpansion=%s",
    ["PE_DEBUG_TT_TEXT"] = ": GetTooltipText len=%d text=%q",
    ["PE_DEBUG_TT_HYPERLINK"] = ": GetTooltipTextByHyperlink len=%d text=%q",
    ["PE_DEBUG_PROPS_EXP"] = ": props.expansionID=%s isEquipment=%s",
    ["PE_DEBUG_USABLE"] = ": IsUsableItem=%s props.isUsable=%s",
    ["PE_DEBUG_USABILITY"] = ": needsFallback=%s directUse=%s combine=%s combineReady=%s teachable=%s learnable=%s isRecipe=%s unmetReqs=%s canClassEquip=%s",
    ["PE_DEBUG_REAGENT"] = ":   reagent %d: %s=%s owned=%d required=%d",
    ["PE_DEBUG_SEASON_PROPS"] = ": props.isCurrentSeason=%s resolved=%s tooltipMissing=%s",
    ["PE_DEBUG_MIDNIGHT_PROPS"] = ": props.isMidnightS1=%s isMidnightS2=%s namedResolved=%s",
    ["PE_DEBUG_MIDNIGHT_LABELS"] = ": midnightS1Label=%q mention=%s midnightS2Label=%q mention=%s",
    ["PE_DEBUG_SEASON_MENTION"] = ": CheckSeasonTooltipMention=%s",
    ["PE_DEBUG_CLASSES"] = ": eligibleClasses={%s} isGearToken=%s playerClass=%s #myclass=%s",
    ["PE_DEBUG_NEED_TARGET"] = ": 가방 칸이나 툴팁 아이템에 마우스를 올리거나, 아이템을 집거나, itemID / 아이템 링크를 넘기세요",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (새로 읽음)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (캐시)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (새로 읽음)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (캐시)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "소스 %d개, 보이는 표현식 %d개:",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00로드되지 않아 소스가 없습니다:|r %s",
    ["SC_PRUNE_DONE"] = "이전 이름 %d개를 정리했습니다:",
    ["SC_PRUNE_DRY"] = "이전 이름 %d개가 정리됩니다:",
    ["SC_PRUNE_APPLY_HINT"] = "삭제하려면 |cFFFFFFFF/1wsc prune apply|r 를 실행하세요.",
    ["SC_USAGE"] = "사용법:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - 깨지거나 오래되었거나 규칙 없는 참조를 나열",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - 등록된 저장소와 각 저장소가 보는 표현식 수",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - 더 이상 참조되지 않는 이전 이름 표시",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - 실제로 삭제",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - 로드되지 않은 애드온 안전 장치 무시",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333OneWoW 디버그 패널:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "보관함/상자 툴팁에 마우스를 올리거나 itemID를 넘기세요 (예: /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== 펀치 목록 디버그 ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "이 itemID에 대한 CACHE_ENTRIES 없음",
    ["PUNCH_DEBUG_GROUP"] = "group=%s mode=%s",
    ["PUNCH_DEBUG_MISSING_GROUP"] = "missing CONTENT_GROUPS.%s",
    ["PUNCH_DEBUG_RAW"] = "rawContents=%d - per-item:",
    ["PUNCH_DEBUG_STATUS_COLLECTED"] = "status collected=%s",
    ["PUNCH_DEBUG_STATUS_NA"] = "status=notApplicable",
    ["PUNCH_DEBUG_STATUS_NIL"] = "status=nil",
    ["PUNCH_DEBUG_ROW"] = "  [%d] %d %q flag=%s allowed=%s %s",
    ["PUNCH_DEBUG_FILTER"] = "filter: allowed=%d denied=%d filtered=%s",
    ["PUNCH_DEBUG_COLLECTION"] = "collection among raw: collected=%d missing=%d noStatus=%d",
    ["PUNCH_DEBUG_NO_SUMMARY"] = "GetPunchListSummary result=nil",
    ["PUNCH_DEBUG_SUMMARY"] = "summary cacheName=%q missingCount=%d",
    ["PUNCH_DEBUG_MISSING_ROW"] = "  missing[%d] %d %q quality=%s",
    ["PUNCH_DEBUG_EMPTY"] = "(빠진 항목 없음 >> 툴팁에 모두 수집됨 표시)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "모든 변경",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "대규모 업데이트입니다. 모든 창을 다시 작성했고, 코드를 최적화했으며, 각 애드온은 Core만으로 실행되고, 모든 애드온이 Retail과 WoW Forever에서 로드됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "검색은 아이템, NPC, 퀘스트, 탈것, 애완동물, 형상변환, 설정을 찾습니다. 아이템 결과는 보유 여부와 사본이 어디에 보관되어 있는지 보여 줍니다. 설정 결과를 클릭하면 바꿀 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "메모, 핀, 가방, 우편, 나머지 스위트에 쓸 아이콘을 만듭니다. 디자인을 저장하고 다시 쓰세요.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "지금 플레이 중인 캐릭터에서 기능 선택을 모든 캐릭터, 역할, 또는 부캐 하나에 적용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "다시 작성",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL을 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates와 미니맵",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates가 돌아왔습니다. 수집된 미니맵 아이콘을 클릭하면 그 애드온이 열리고, 다시 클릭하면 닫힙니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools를 다시 작성하고 최적화했습니다. Retail과 Forever에서 로드되며, OneWoW를 끈 상태에서도 실행할 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "아이템, 우편, 경매",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "저장된 가방과 은행은 Bags Explorer에서 열립니다. 부캐에게 보낸 Mail은 배송 중으로 표시됩니다. 경매 검색은 전체 목록을 기다립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer는 저장된 부캐의 가방이나 은행을 엽니다. 개인, 전투부대, 길드 은행은 하나의 은행 창을 공유합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail을 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "배송",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail과 Shopping List는 같은 빠른 배송과 고급 배송을 공유합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "제작과 은행",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "제작은 보유량, 필요량, 아직 부족한 양을 보여 줍니다. 개인 은행도 보유량에 포함됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit을 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "골드와 아이템",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "골드 규칙은 입금, 인출, 또는 둘 다를 할 수 있고 미리보기가 있습니다. 아이템 목록은 전투귀속, 보관, 입금으로 나뉩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "필터와 핀",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "추적기는 진영, 전문 기술, 달력으로 섹션을 숨길 수 있습니다. 행에서 고정, 편집, 즐겨찾기를 할 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "핀과 메모",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "OneWay Pins를 검색하고, 핀 목록을 지역 메모에 붙이고, 핀에서 고정된 메모를 편집합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "대규모 업데이트입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "모든 OneWoW 창을 다시 작성했습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "각 애드온은 Core만으로 실행됩니다. 전체 스위트가 더 이상 필요하지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "모든 애드온의 코드를 최적화했습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "모든 애드온이 Retail과 WoW Forever에서 로드됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "이번 배포에 새 기능이 많이 들어왔습니다. 아래 노트에 모든 변경이 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "애드온 창, 목록 행, 바는 공유된 둥근 OneWoW 패널을 사용합니다. 개별 창 구성의 사각 상자는 없어졌습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "허브 페이지는 창 가장자리에서 같은 여백을 씁니다. 요약, 설정, 분할 페이지가 같은 위치에서 시작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "홈의 큰 문장은 테마 - 아이콘에서 고른 문장입니다. 그 선택을 바꾸면 홈도 바뀝니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "홈 애드온 카드는 기능 그림을 사용합니다. 검색 지우기 버튼은 창 지우기 그림을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "새로운 기능은 왼쪽에 설치된 애드온을 나열합니다. 그 애드온은 R7 노트와 이번 배포의 모든 변경을 보여 줍니다. 애드온 하나를 업데이트하면 그 애드온에서 다시 열립니다. 각 애드온은 자기 버전을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "홈은 각 애드온의 자기 버전을 보여 줍니다. 애드온끼리 버전을 맞출 필요가 없고, 다른 버전은 주의 필요에 나오지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "홈의 각 애드온 카드는 그 애드온의 명령어를 나열합니다. 설명, 명령어, 버전이 더 이상 서로 겹치지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "아이콘 폴더를 다시 정리한 뒤 닫기, 설정, 즐겨찾기와 다른 창 그림이 다시 표시됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "예전 금색 둥근 그림을 쓰던 오버레이, 홈 수집, 아이템 알림 아이콘은 이제 교체 세트를 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "검색이 더 많은 설정을 찾습니다. 미니맵 버튼 수집기의 꺼진 애드온 표시도 포함됩니다. 옵션 이름을 입력하고 결과에서 바꾸세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "허브 검색은 Catalog NPC, 아이템, 퀘스트, 제조법, 애완동물, 장난감, 탈것, 형상변환을 찾으며, 가지지 않은 것도 포함합니다. 아이템 결과는 수집 상태와 이 캐릭터, 부캐, 은행, 우편, 전투부대 은행에 사본이 어디에 있는지를 보여 줍니다. 제작 아이템이나 제조법은 누가 만들 수 있는지 보여 줄 수 있습니다. 예: Valmark - 재봉술.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "허브 검색과 떠 있는 검색창은 결과 이름을 먼저 보여 주고, 그다음 무엇인지와 어디에 있는지를 보여 줍니다. 결과는 그룹으로 묶이고, 목록 아래에 상세 칸이 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "검색 결과를 클릭하면 설명을 읽습니다. 그 행의 토글, 슬라이더, 값을 클릭하면 바뀝니다. Alt-클릭은 그 페이지를 엽니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "검색은 표시 옵션, 툴팁과 오버레이 기능, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List와 더 많은 QoL 설정을 찾으며, 그중 많은 것을 결과에서 바꿀 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "떠 있는 검색창은 화면 위쪽 가운데에 표시된 채로 시작합니다. 끌어서 옮기거나, 문장을 오른쪽 클릭해 흐리게 하거나 숨기세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "설정 결과는 교체된 금색 둥근 톱니 그림을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "즐겨찾기는 더 이상 별도 행을 차지하지 않습니다. 첫 드롭다운에서 즐겨찾기를 고른 뒤 두 번째에서 페이지를 고르세요. 탭 모드에서는 설정 다음에 즐겨찾기를 여세요. 페이지를 그곳으로 끌어 순서를 바꿉니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "OneWoW 미니맵 버튼의 오른쪽 클릭 메뉴는 구석 근처에서도 화면 안에 남습니다. 표 머리글 메뉴와 하위 메뉴도 그렇습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "표시의 이동 방식은 창 위를 드롭다운과 탭 사이에서 바꿉니다. 탭은 각 행의 너비를 나눠 씁니다. 선택은 기억됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "섹션 메뉴는 로드된 애드온만 나열합니다. 로드되지 않은 애드온의 즐겨찾기는 저장된 채로 남고, 그 애드온이 로드되면 다시 나타납니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "오른쪽 클릭 메뉴는 나머지 OneWoW와 같은 테마 팝업을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "무언가를 켜거나 끄는 설정은 이제 같은 켜기 / 끄기 스위치를 사용합니다. 필터와 목록 선택은 체크박스로 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "기능 관리에서 어느 캐릭터에서든 적용 대상을 써서 모든 캐릭터, 역할, 또는 부캐 하나의 기본값을 정하세요. 오프라인 변경은 로그인할 때 적용됩니다. 개별 설정 초기화는 캐릭터나 역할을 상속한 선택으로 되돌립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "역할 및 부캐에서 역할을 우선순위 순으로 두고 캐릭터 목록을 미리 보세요. 직업 색상, 서버, 레벨, 길드 등급을 고르세요. 길드원은 설정 대상이 되지 않고 Mail에 나타날 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "슬라이더는 이제 좌우로 끌면 따라가고 자기 증가 단위에 맞춰집니다. 마우스를 위아래로 움직여도 값이 뛰지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "설정은 왼쪽에 페이지를 나열합니다. 고른 페이지는 오른쪽에 열립니다. Notes, AltTracker, Catalog, Trackers가 설치되어 있으면 거기에 나타납니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "왼쪽 설정 목록이 4분의 1만큼 좁아져, 옆 페이지에 공간이 더 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "글자 크기는 이제 양쪽으로 바뀝니다. 버튼, 드롭다운, 토글, 검색 칸, 골드 금액, 머리글, 목록 행이 함께 커지고 작아지며, 검색 라벨은 칸 안에 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Catalog, Notes, 설정, QoL 목록은 하나의 행을 공유합니다. 아이콘은 같은 자리에 있습니다. 아이템 검색, Notes, 그 목록 대부분은 두 줄입니다. 퀘스트는 세 줄입니다. 웨이포인트 옵션은 설정에 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "공격대와 위대한 금고의 진행 행이 다시 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "패널, 카드, 알림, 검색에는 더 이상 왼쪽 색 바가 없습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "글자 크기는 페이지를 다시 만들지 않고 끌어 바꿉니다. 슬라이더를 놓으면 새 크기가 적용되며, 범위는 -10에서 +32입니다. 0은 트랙에 표시된 채로 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "표시에서 언어, 이동 방식, 미니맵 버튼은 테마 옆에 쌓입니다. 글꼴과 화폐는 나란히 있고, 창 재설정은 아래를 가로지릅니다. 제목과 설명은 왼쪽에 맞춰지고, 드롭다운은 두 번째 라벨 없이 선택을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "값 표시 스위치는 클릭하면 움직입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "한국어, 중국어, 러시아어는 언어 목록에 자기 이름으로 표시됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "언어를 바꾸면 패널, 메뉴, 버튼, 검색에 그 언어의 글자가 표시됩니다. 그 글자가 없는 글꼴은 있는 글꼴로 대체됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "부드러운 그림자는 창, 메뉴, 패널이 크기를 바꿀 때 둥근 모서리를 따라갑니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "표시에는 테마 - 색상 아래에 그림자 스위치가 있습니다. 끄면 창, 메뉴, 패널, 슬라이더에서 그림자가 사라집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "드롭다운은 뒤로와 앞으로와 같은 화살표를 쓰며, 더 작고 아래를 가리킵니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "허브 검색 필터도 같은 화살표를 쓰며, 필터 목록은 공유 메뉴에서 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "역할 및 부캐 패널은 글에 맞춰 커지고, 그 글은 각 패널의 전체 너비를 씁니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "역할 및 부캐는 AltTracker를 설치하거나 켜라고 요청합니다. 켜기는 AltTracker의 데이터 애드온도 켭니다. 역할과 캐릭터는 그것이 실행될 때까지 꺼져 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "캐릭터와 역할은 각각 두 열로 나열됩니다. 역할은 배정된 캐릭터를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "창 크기 조절 손잡이는 둥근 모서리를 따라갑니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "즐겨찾기 탭은 나머지 허브와 같은 버튼을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Search Shortcuts는 무엇을 입력할지 설명하며, 목록과 편집기는 공유 패널을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "설정 페이지는 같은 위치에서 시작합니다. 프로필은 설정 프로필과 캐릭터 백업에 같은 패널을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "기능 관리는 같은 패널을 사용합니다. 각 기능은 아이콘, 이름, 설명, 스위치를 유지합니다. 하위 애드온은 작은 칸에 세 개씩, 고른 열로 놓입니다. 독립형 애드온은 두 개씩 놓입니다. 확장팩이 켜져 있는 동안 그 카드에는 주제 스위치를 여는 화살표가 있습니다. 기능이나 하위 애드온에 마우스를 올리면 무엇을 하는지 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "기능 관리를 열어도 게임이 멈추지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "적용 및 재시작은 현재 재시작을 사용합니다. 지금 재시작과 UI 재시작 키는 UI를 다시 불러옵니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "허브 검색 칸, 미니맵 메뉴, 상태 카드, 알림은 공유 패널을 사용합니다. UI 테스트 패널은 알림과 인스턴스 알림을 보여 줄 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "글자 크기가 +4 이상이면 팝업은 OneWoW 대신 1W를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "확인 대화 상자는 제목을 제목 표시줄에 두고, 삭제는 위험 버튼을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "팝업은 제목 표시줄로 끌 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "스크롤바는 창 가장자리가 아니라 패널 옆에 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "창 제목 표시줄은 왼쪽에 OneWoW 아이콘과 이름, 가운데에 페이지 이름, 오른쪽에 닫기를 보여 줍니다. 좁은 창은 이름을 1W로 줄입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "제목 표시줄 문장이 조금 더 큽니다. 얇은 제목 표시줄은 작은 문장을 유지합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "그 제목 표시줄의 닫기는 X를 사용합니다. 검은 OneWoW 아이콘은 문장을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "테마 - 아이콘은 드롭다운입니다. 중립, 호드 1과 2, 얼라이언스 1과 2, 은색 1과 2, 검정 1과 2, 시즌.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "시즌에서는 미국, 유럽, 아시아 기념일을 고르고, 게임 달력을 켜거나 끄고, 같은 드롭다운 목록에서 예비 문장을 고를 수 있습니다. 겨울맞이 축제는 12월 내내 보일 수 있고, 크리스마스는 12월 25일에 나옵니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "검색 필터 버튼은 필터 그림을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "켠 즐겨찾기는 테마 강조색의 채워진 별을 사용합니다. 끈 즐겨찾기는 빈 별을 쓰고 흐리게 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "제목 표시줄은 메인 창과 대화 상자에서 창 맨 위에 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "스크롤바가 보여도 페이지 너비는 같습니다. 바는 오른쪽 가장자리에 있고, 페이지는 창 아래쪽에 더 가깝게 이어집니다. 긴 목록도 같습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "설정 패널은 이제 양쪽에 같은 공간을 남기며, Direct Deposit의 세 탭도 포함합니다. Catalog와 Trackers 설정은 창 크기를 바꿀 때 창에 맞습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "더 볼 내용이 있으면 스크롤바 아래에서 작은 아래 화살표가 움직입니다. 바를 숨겨도 같은 자리에 있고, 바닥에 닿으면 사라집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "허브 검색은 메인 창 제목 표시줄에서 뒤로와 앞으로의 왼쪽에 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "뒤로와 앞으로는 새 화살표를 사용합니다. 닫기와 같이 테마를 따르며, 쓸 수 없는 버튼은 흐리게 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "얇은 제목 표시줄은 뒤로, 앞으로, 고정된 메모의 접기 버튼을 닫기와 함께 줄입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "얇게 모드에서 제목 표시줄 배경은 이제 창의 둥근 모서리를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "제목 표시줄을 없음으로 두고, 문장 옆 메뉴에서 숨긴 버튼을 쓰세요. 문장을 오른쪽 클릭하면 제목 표시줄을 바꾸거나 창을 닫습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "검색 결과는 입력한 검색창에서 열립니다. 떠 있는 검색창은 자기 목록을 함께 두고, 허브 검색창은 자기 목록을 둡니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "검색창 밖을 클릭하면 검색창이 지워집니다. 허브를 닫으면 허브 검색도 지워집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "수집품 검색 결과는 오른쪽에 수집함 또는 미수집을 보여 줍니다. 부캐가 아는 제조법은 부 캐릭터 수집함을 보여 줍니다. 칭호는 알고 있음 또는 모름을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "검색 결과 아래 줄은 무엇인지, 그다음 어디서 오는지입니다. 교역소 탈것은 탈것 - 교역소로 읽힙니다. 하우징 장식도 같습니다. 추가 출처 줄은 마우스 오버 툴팁에 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "검색 도움말은 물음표 아이콘을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "즐겨찾기에 추가는 레이어, 색, 효과를 포함한 디자인 전체를 저장합니다. 이름을 짓고 Enter를 누르세요. 즐겨찾기 목록의 디자인 프리셋에서 다시 찾습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "이미지 안내는 사용자 설정을 고르세요. 물음표는 이미지를 추가한 뒤에도 안내를 엽니다. 색 선택에 마우스를 올리면 무엇을 하는지 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer는 현재 디자인에서 열립니다. 고른 것이 없으면, 선택기를 열고 확인을 눌러도 아이콘이 추가되지 않습니다. 기본값 사용은 원래 그림을 되돌리고, 아이콘 없음은 아이콘 없이 시작하는 목록에 씁니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "노트, 지도 핀, 오버레이, 검색 바로가기의 아이콘을 바꿀 수 있습니다. 아이콘 디자이너는 이렇게 직접 만든 목록과 가방 이름, 트래커, 쇼핑 목록, 우편 발송, 은행 탭에 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "이동 방식, 즐겨찾기, 홈 애드온 카드, 알림은 기본 아이콘을 사용합니다. 표시의 이동 방식은 이제 탭과 드롭다운만 바꿉니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "배경, 테두리, 아이콘을 각각 둥글게 하고, 움직이게 하고, 색을 입히세요. 레이어마다 사용자 지정 색을 고르거나, 테마 1 또는 테마 2로 테마를 따르세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "프리셋을 바꿀 때 연결된 모든 아이콘을 갱신하려면 프리셋에 연결을 고르세요. 이 아이콘을 독립적으로 두려면 복사본 사용을 고르세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "특수 옵션을 열어 핀 크기를 바꾸거나 아이템 위 오버레이를 옮기세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Icon Designer에서 오버레이 아이콘, 장비 업그레이드 표시, 커서 표시를 편집하세요. 바꾸기 전까지 기존 그림은 그대로입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "설정에서 OneWoW 문장을 고르세요. 매크로를 포함한 지원되는 블리자드 창에서는 Icon Designer로 게임 아이콘을 검색하고 필터하세요. 블리자드는 레이어 디자인이 아니라 아이콘 하나만 저장합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "그림 목록에는 문자, 숫자, 문장 같은 정리된 아이콘 폴더가 있습니다. 문장은 미국, 유럽, 아시아, WoW 기념일, 기타 문장 그림을 포함한 모든 문장을 보여 줍니다. Bags & Items, 지도 표시, 퀘스트 아이콘과 맞는 다른 목록은 원래 그림과 새 폴더 그림을 모두 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "전체는 게임 아이콘을 포함한 모든 그림을 보여 줍니다. 분류 메뉴는 전체, 최근 사용, 사용자 설정, OneWoW로 시작한 뒤, 나머지 목록을 이름 순으로 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "예전 아이콘 폴더를 쓰던 저장된 디자인은 그림을 유지합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "예전 Media 루트의 금색 둥근 그림을 가리키던 저장된 디자인은 이제 교체 세트를 불러옵니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "검색 옆 물음표는 일반 제목 표시줄과 닫기 버튼이 있는 검색 키워드 도움말을 엽니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "OneWoW 색 지정으로 색을 미리 보세요. 원판을 쓰거나, RGB 또는 hex 값을 입력하거나, 테마 색을 고르세요. 색에 별을 달아 최근 선택과 함께 다시 쓰세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "팝업은 강조색 테두리를 사용합니다. 설정, 색상 테마에서 끄세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "새로운 기능을 포함한 떠 있는 창은 OneWoW 전체에서 제목 표시줄로 끄세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "Pawn 안내와 Auctionator 및 TSM 알림은 나머지 OneWoW와 같은 확인 대화 상자를 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "새로운 기능과 버전 안내는 일반 닫기 버튼으로 닫힙니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "복사 대화 상자는 사용 중인 언어로 복사 방법을 알려 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "검색 결과는 공유 패널에서 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "알림은 공유 패널을 사용합니다. 알림 기준점은 번역되어 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "크기 조절 손잡이를 클릭해도 창이 뛰지 않습니다. 끌 때 왼쪽 위 모서리가 제자리에 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Mail, Direct Deposit, Shopping List의 오른쪽 아래 모서리를 끌어 크기를 바꾸세요. 각 창은 자기 크기를 기억합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "허브, Shopping List, Direct Deposit, Bags, 은행 창은 화면 밖으로 나갈 때만 줄어듭니다. 공간이 다시 생기면 선호 크기로 돌아갑니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "애드온 목록 아이콘이 금색 OneWoW 문장을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "허브에서 꺼진 기능의 자리 표시는 큰 중립 문장을 사용합니다.",
    ["WHATS_NEW_C_CORE_111"] = "홈과 기능 관리에서 설치되지 않은 애드온을 클릭하면 CurseForge 링크를 복사합니다. 설치되어 있지만 꺼진 애드온을 클릭하면 활성화합니다.",
    ["WHATS_NEW_C_CORE_112"] = "애드온 받기 창이 아이콘, 설명, 상태, 복사 링크를 보여 줍니다.",
    ["WHATS_NEW_C_CORE_113"] = "재시작 전에는 WoW가 불러올 수 없는 기능을 켜면 이제 UI 재시작 안내와 UI 재시작 버튼이 표시됩니다.",
    ["WHATS_NEW_C_CORE_114"] = "다른 애드온 아이콘이 더 이상 분홍색이 되지 않습니다. 없는 OneWoW 미디어는 디버그 창에서 분홍 표시를 켜기 전까지 표시되지 않습니다.",
    ["WHATS_NEW_C_CORE_115"] = "아이콘 디자이너는 노트, 핀, 트래커, 가방 이름, 쇼핑 목록, 오버레이, 커서 표시, 검색 바로가기, 우편 발송, 은행 탭에 남습니다. 카탈로그, AltTracker, Direct Deposit, 대부분의 QoL 칸에 있던 추가 버튼은 없어졌습니다.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "홈에서 애드온 받기",
    ["WHATS_NEW_H_GETADDON_BODY"] = "OneWoW만 설치한 경우에도 홈에 다른 애드온이 표시됩니다. 설치되지 않은 애드온을 클릭하면 CurseForge 링크를 복사합니다. 설치되어 있지만 꺼진 애드온을 클릭하면 활성화합니다. 기능 관리에서도 같습니다.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "아이콘 디자이너 버튼 감소",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "아이콘 디자이너는 직접 만든 노트, 목록, 핀, 오버레이, 바로가기에 남습니다. 카탈로그, AltTracker, Direct Deposit, 대부분의 QoL 칸은 원래 아이콘을 유지합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL을 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "QoL 기능은 왼쪽에서 모듈을 더 가깝게 나열합니다. 각 칸은 이름과 설명을 유지하며, 다른 QoL 목록과 같은 간격을 둡니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "보석 도우미, 미니맵 버튼 수집 안내, 인스턴스 통계는 기본 제목 표시줄과 닫기 버튼을 사용합니다. 자리 비움 화면은 같은 머리글을 쓰고 평소 나가기 조작을 유지합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "미니맵 메뉴에서 QoL을 열기와 수집기의 QoL 아이콘은 모두 QoL 기능으로 갑니다. 포털 아이콘은 바로 포털로 갑니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "미니맵 버튼 수집기에서 향상된 아이콘을 클릭하면 그 페이지나 창이 열립니다. 다시 클릭하면 닫힙니다. OneWoW 아이콘은 홈으로 가고, 빨간 Dev Tools 아이콘은 오류로 갑니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates가 기능, 전투 아래에 돌아왔습니다. 가진 퀘스트에 아직 집계되는 몬스터는 이름표에 퀘스트 아이콘과 함께 퍼센트 또는 처치 수를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "애완동물 동행, 보석 도우미, 신화 쐐기돌은 Retail에서 로드됩니다. 애완동물 동행, 레벨 소모품, 낚시 도구, 주문 등급, 길안내는 Forever에서 로드됩니다. 있었지만 로드 목록에 없었습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "아이템 유형을 끄면 수집품이 켜져 있어도 툴팁의 아이템 유형이 숨겨집니다. 수집 상태는 계속 표시됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "던전 및 공격대 복원 버튼이 던전 및 공격대 아이콘을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "기능 세부 정보는 포함되지 않은 미리보기 그림을 더 이상 찾지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "포털 탭이 포털 아이콘을 그릴 때 더 이상 오류가 나지 않습니다.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "퀘스트 도구",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "퀘스트 도구는 일일, 주간, 저레벨, 비용이 드는 퀘스트를 건너뛰고, 대화 창에서 퀘스트를 받으며, 현재 지역만 추적할 수 있습니다. 추적 중인 퀘스트를 오른쪽 클릭하면 고정합니다.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "미니맵 도구",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "미니맵 도구는 바라보는 방향으로 회전하고, 하위 지역을 표시하며, 추적, 우편, 달력을 마우스를 올릴 때까지 숨길 수 있습니다. 수집기에는 선택형 부채꼴 배치가 있습니다.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "상인 구매와 텍스트 복사",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "상인 아이템을 Shift-클릭하면 한 묶음 또는 들 수 있는 최대 수량을 구매합니다. 텍스트 복사는 대화 창을 복사하고, 웹 및 Discord 주소를 복사하며, 대화 아이템 링크에 아이템 레벨을 표시할 수 있습니다.",
    ["WHATS_NEW_C_QOL_012"] = "퀘스트 도구는 일일, 주간, 저레벨, 골드나 화폐가 드는 퀘스트를 건너뛰고, 대화 창에서 퀘스트를 받으며, 게임이 이미 준 퀘스트를 닫고, 현재 지역 퀘스트만 추적할 수 있습니다. 추적 중인 퀘스트를 오른쪽 클릭하면 고정합니다.",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "미니맵 버튼 수집기에 선택형 부채꼴 배치가 있습니다.",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "기술 ID를 줄바꿈되는 한 줄로 표시할 수 있습니다.",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "주문, 아이템 또는 다른 ID 대상에 마우스를 올려도 기술 ID 툴팁이 더 이상 오류를 내지 않습니다.",
    ["WHATS_NEW_C_QOL_024"] = "미니맵 도구: 바라보는 방향으로 회전은 둥근 지도에서 더 잘 보인다고 안내합니다. 디버그 아이콘은 숨긴 뒤에도 저장한 자리를 유지하고, 지도 바깥에 조금 둘 수 있으며, 배치하는 동안 지역 이름과 시계를 숨기고, 버튼 위치 초기화로 되돌립니다.",
    ["WHATS_NEW_C_QOL_025"] = "아이콘 디자이너는 커서 가운데 표시, 오버레이, 매크로 아이콘 선택에 남습니다. 수집기 칸, 지도 도구, 가방 바, 퀘스트 바, 차원문, 나머지 커서 조각은 원래 그림을 유지합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools를 다시 작성하고 최적화했습니다. Retail과 Forever에서 로드되며, OneWoW를 끈 상태에서도 실행할 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "UI 테스트는 Core 화면, 팝업, 확인 창을 나열합니다. /1wdt test 또는 UI 테스트 탭으로 여세요. 확인 미리보기는 닫기만 합니다. 환영은 실제 창입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "창은 메인 OneWoW 창과 같은 제목 표시줄을 사용합니다. 탭은 그 바 아래에 있고, 크기 조절 손잡이는 둥근 모서리를 따라갑니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "DevTool 탭은 허브 즐겨찾기 페이지와 같은 글자 너비 버튼을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "이벤트 탭, 이벤트 선택기, 가져오기 창은 공유 패널, 버튼, 스크롤바를 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "오류, Monitor, Globals, 텍스처, 글꼴은 공유 패널, 버튼, 스크롤바를 사용합니다. 목록과 라벨은 글자 크기를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "오류 탭은 옵션, 오류 목록, 세부 정보, 분석 사이에 고른 간격을 유지합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Monitor 시작은 실행 중에 켜진 채로 있고, 중지가 끝냅니다. 목록은 애드온 아이콘을 보여 주고, 꺼진 애드온도 포함하며, 툴팁은 그 애드온이 하는 일을 나열합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "애드온 이름은 숫자 앞에서 멈춥니다. 메모리 그래프는 낮은 값부터 높은 값까지 맞춰집니다. 기본으로 켜진 사용 중인 항목만은 꺼진 애드온을 숨깁니다. CPU 프로파일링은 공유 확인으로 묻습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "이 애드온 감시는 공유 창에서 열리며, 실시간 메모리 그래프가 있습니다. Monitor 탭은 세션 전체에 같은 종류의 그래프를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "그 창은 메모리, 점유율, 연 뒤의 변화를 한 칸에 둡니다. 라이브와 메모리 그래프는 다음 칸에 있습니다. 현재 CPU, 평균, 최고는 자기 칸과 그래프가 있습니다. 스파이크 점수는 다른 숫자 아래에 그래프가 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "프레임 검사기는 공유 패널과 버튼을 사용합니다. 계층과 프레임 세부 정보는 글자 크기와 언어를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "UI 테스트는 Core 옆에 DevTool 탭을 추가합니다. 각 버튼은 그 DevTool 화면, 또는 그 화면이 쓰는 창을 열어 실제 배치를 확인할 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "UI 테스트 탭은 그 섹션을 탭 자체에 나열합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool은 OneWoW를 끈 상태에서도 실행됩니다. 공유 창의 사본을 유지하며, refresh_bundled_gui.py가 배포 전에 그 사본을 갱신합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "OneWoW가 꺼져 있으면 DevTool은 켜져 있을 때 로드되고 미니맵에 자기 버튼을 둡니다. /1wdt로 여세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "OneWoW가 꺼져 있으면 미니맵 버튼이 중립 문장을 사용합니다.",
    ["WHATS_NEW_C_DEV_018"] = "설정에서 코어 플래그를 수정하지 않고 OneWoW 디버그 창을 열 수 있고, 로그인 때 열리게 할 수도 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "재정에서 수입, 지출, 수익, 소지 골드는 아래 카드와 같은 둥근 패널과 그림자를 사용합니다. 표시의 그림자는 그 그림자를 여전히 끕니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "재정 목록의 줄 아무 곳이나 클릭하면 세부 정보가 펼쳐지거나 접힙니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "은행 탭은 없어졌습니다. 저장된 가방, 은행, 전투부대, 길드 보관함은 Bags Explorer에서 열거나, 아이템에서 위치를 클릭하세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "아이템은 검색창, 필터, 전체 아이템 목록과 함께 열립니다. 창 크기를 먼저 바꿀 필요가 없습니다. 탭에는 더 이상 아이템 목록 둘레의 두 번째 스크롤바가 없습니다. 검색과 정렬은 경매 가격이 로드되는 동안 목록을 다시 씁니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "경매는 검색창, 필터, 경매 목록과 함께 열립니다. 창 크기를 먼저 바꿀 필요가 없습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "추적 중인 부캐에게 우편을 보내면, 보내기가 성공하는 즉시 보낸이와 내용이 배송 중으로 표시되며, 그 부캐로 로그인하기 전에도 보입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "전문기술에서 캐릭터를 펼치면 기술, 장비, 제조법이 짧은 블록으로 나열됩니다. 각 줄은 글 높이만큼만 크고, 라벨은 사용 중인 언어로 남습니다. 제조법 목록이 로드되지 않으면 그 전문 기술은 저장된 제조법 수를 보여 주고, 위쪽 제조법 합계도 /0으로 끝나지 않고 같이 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "진행도와 잠금의 펼친 행은 글 뒤에 색 이름을 찍지 않고 그 줄에 색을 입힙니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "캐릭터 목록은 남는 너비를 나누기 전에 각 열에 전체 글이 들어갈 공간을 줍니다. 장비에서 힘과 다른 능력치는 숫자가 들어갈 때까지 창과 함께 넓어집니다. 창이 충분히 넓으면 모든 열이 행에 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "장비에서 캐릭터를 펼치면 각 칸 이름이 그 장비 위에 나옵니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "골드 금액 편집은 표시 - 화폐와 같은 동전 아이콘 또는 글자, 구분, 숫자 색을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "경매장 가격 패널은 나머지 OneWoW와 같은 창, 글꼴, 색을 사용하며, 글은 사용 중인 언어를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "경매장을 열면 가격 탭이 다시 표시됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "경매장 검색은 검색을 시작하고, 아직 재사용 대기 중이면 알려 줍니다. 패널은 검색, 자동 검색, 가격 소스로 나뉩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "너무 일찍 끝난 검색의 경매장 가격은 지워졌으며, 모두 같은 골드 가격으로 보이던 아이템도 포함됩니다. 경매장에서 다시 검색하세요. 경매장이 목록을 보내는 즉시 읽기가 시작됩니다. 가격 패널은 이 서버, 마지막 검색이 끝난 때, 읽은 경매 수, 저장한 가격 수, 다시 검색할 수 있는 때를 보여 줍니다. 다음 검색을 클릭하면 시작합니다. 5분 뒤에 다시 검색할 수 있습니다. 15분 안에는 경매장이 새 목록을 보내지 않을 수 있어 먼저 경고합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "경매장 가격 데이터는 경매장 패널과 툴팁 가치 설정의 드롭다운입니다. OneWoW, Auctionator, TradeSkillMaster를 나열하고, 각 행은 그 출처가 설치되어 있는지 보여 줍니다. 설치되지 않은 것은 목록에 남고 고를 수 없습니다. 마우스를 올리면 이유를 봅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "글꼴이 크면 경매장 가격 패널이 스크롤됩니다. 경매장 검색은 라벨만큼 넓습니다. 마지막 검색, 다음 검색, 경매, 가격은 일반 글자 색을 쓰고, 다음 검색은 클릭하면 검색이 시작되므로 마우스 표시를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "수리, 우편, 상인, 다른 추적 출처의 골드 항목은 이미 저장된 것도 포함해 사용 중인 언어를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker와 자리 비움 및 Esc 카드는 이제 받은 우편함에 남은 읽은 우편을 세고, 만료된 우편은 건너뛰며, 모두 수령했을 때 보여 줍니다. Mail 세부 정보는 줄바꿈되고, 처음 20통만이 아니라 로드된 모든 편지를 나열합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "행동 단축바 저장과 복원 메시지는 사용 중인 언어를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "AltTracker 설정은 지금 플레이 중인 캐릭터를 캐릭터 목록 맨 위에 둘 수 있습니다. 현재 캐릭터 고정은 즐겨찾기 다음으로 기본 켜짐입니다. 끄면 고른 열로만 정렬합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "그 설정은 저장된 각 데이터베이스를 두 열로 나열합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "경매 시간 경고, 경험치 비활성 표시, 던전 대체 아이콘이 다시 보입니다.",
    ["WHATS_NEW_C_AT_025"] = "AltTracker는 캐릭터 이름, 직업 행, 화폐, 전문 기술, 집중, 경매 검색 재사용 대기시간에서 아이콘 디자이너를 더 이상 열지 않습니다. 해당 행은 게임 아이콘을 유지합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Catalog 창, 목록, 설정은 공유 OneWoW 배치를 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "Catalog 검색은 Catalog 창의 항목을 찾습니다. 허브 검색은 Catalog 아이템, NPC, 퀘스트, 제조법, 수집품도 찾습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Catalog 목록은 공유 행을 사용합니다. 아이템 검색과 대부분 목록은 두 줄입니다. 퀘스트는 세 줄입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Catalog 카드, 목록, 저널 항목은 Icon Designer 그림을 쓸 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "퀘스트 행은 가장 강한 상태를 아이콘으로 씁니다. 전투부대 완료, 이 캐릭터에서 완료, 이 캐릭터에서 진행 중, 추적 부캐에서 완료, 추적 부캐에서 진행 중, 또는 시작 전입니다. 빨간 표시는 다른 상태도 해당된다는 뜻입니다. 아이콘에 마우스를 올리면 무엇이 해당되는지 봅니다. 즐겨찾기 별은 오른쪽 가운데에 있습니다.",
    ["WHATS_NEW_C_CAT_007"] = "카탈로그 설정에서 즐겨찾기, 수집 태그, 퀘스트 상태 아이콘용 아이콘 디자이너가 빠졌습니다. 해당 표시는 원래 그림을 유지합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "전투부대 은행 보관은 이제 모든 전투부대 탭을 읽습니다. Explorer가 각 탭의 아이템을 보여 주려면 전투부대 은행을 한 번 여세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Explorer 가방 보기와 탭 보기는 각 칸을 그 가방이나 탭 섹션 안에 두고, 저장된 모든 전투부대 탭과 재료 가방을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer와 Bank Explorer는 같은 목록을 사용합니다. 전투부대 은행과 길드 은행은 맨 위에 있고, 그다음 현재 캐릭터, 그다음 부캐입니다. 캐릭터를 열어 Bags, 은행, 또는 그 캐릭터의 길드 은행을 고르세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Explorer에서 품질 테두리를 끄면 테두리가 바로 사라집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Explorer 빈 칸은 은행 칸과 같은 어두운 채우기를 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Explorer 버튼은 Explorer로 전환이라고 하거나, Explorer가 열려 있으면 Bags로 전환 / 은행으로 전환이라고 합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "분류 세로 간격은 컴팩트 분류 보기의 간격도 바꿉니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "아이템 오버레이, 품질 테두리, 빈 칸 표시에는 Explorer 스위치가 있습니다. 사용 불가, 잡동사니 흐리게, 잡동사니 오버레이와 다른 전체 옵션도 Explorer를 새로 고칩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "모든 창에 적용되는 설정은 스위치 위에 전체를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "검색 기록은 최대 50개까지 보관할 수 있습니다. 기본값은 10입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags, 은행, Explorer는 나머지 스위트와 같은 둥근 OneWoW 패널을 사용합니다. 분류 그룹, 검색, 가방 바와 은행 바는 더 이상 사각 상자를 그리지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "창 구성 설정에는 검색창, 머리글 바, 확장팩 필터용으로 Bags와 은행 옆에 Explorer 스위치가 있습니다. Explorer 목록 표시는 왼쪽 캐릭터 목록을 숨깁니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "가방, 은행, Explorer 창 구성 스위치는 열린 창을 같은 방식으로 새로 고칩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "가방과 은행 칸은 더 어두운 채우기와 더 두꺼운 테두리를 사용합니다. Explorer는 더 이상 모든 칸을 새 아이템 광채로 밝히지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Explorer 칸은 더 이상 블리자드의 파란 가방 칸 테두리를 쓰지 않습니다. 빈 칸은 나머지 Bags와 같은 어두운 OneWoW 칸입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer는 실시간 가방과 은행과 같은 오버레이, 품질 테두리, 잡동사니 흐리게, 사용 불가 덮개를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Bags 설정은 Bags와 은행 토글에 자기 행 공간을 주어, 라벨과 스위치가 더 이상 겹치지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "은행에서 아이템을 옮기면 가방이 갱신되는 것과 같이 은행 창이 갱신됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "은행 탭을 클릭한 뒤 분류나 목록으로 바꿔도 다른 탭 섹션이 화면에 남지 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Explorer 아이템은 Bags 또는 은행 창 안에 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "표시 설정은 아이템 표시와 분류 배치로 나뉩니다. 라벨은 왼쪽에 맞춰집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "길드 은행은 보기 메뉴, 검색, 분류 버튼, 탭 아이콘, 골드, 맡기기 조작을 다시 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Bags 설정은 공유 옵션을 함께 묶습니다. 오버레이와 품질 테두리는 각각 Bags 스위치와 은행 스위치가 있습니다. 오버레이를 꺼도 품질 테두리는 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "은행, 전투부대 은행, 길드 은행은 탭 보기로 열려 아이템이 칸에 남고 빈칸을 둘 수 있습니다. 목록 보기는 여전히 정렬합니다. 컴팩트 분류 간격은 가방과 은행에 적용됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "떠날 때 자동 닫기는 상인, 은행, 길드 은행을 떠나면 가방과 은행을 닫습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "드롭다운 목록은 확장팩을 포함한 전체 아이템 이름이 들어갈 만큼 넓게 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags와 은행은 하나의 보관함 표시를 공유합니다. 개인 은행, 전투부대 은행, 길드 은행은 같은 은행 창에서 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer는 저장된 캐릭터의 가방, 또는 저장된 개인, 전투부대, 길드 은행을 그 창의 읽기 전용 보기로 엽니다. 옆 목록에서 캐릭터나 길드를 고르세요. /1wbags explore로도 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Bags 설정은 사용 방식으로 시작합니다. 전체 교체는 OneWoW 가방과 은행을 유지합니다. Explorer만은 실시간 가방을 블리자드나 다른 애드온에 맡기고, 가방 키, 미니맵 버튼, /1wbags가 Explorer를 엽니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "표시, 창 구성, 분류, 오버레이가 함께 묶입니다. 은행 탭 보기는 탭으로 표시됩니다. 길드 은행에는 분류 보기가 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "제목 표시줄이 숨겨져 있으면 Bags, 은행, 길드 은행에서 문장 옆 메뉴로 설정, Shopping List, Direct Deposit을 여세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "가방, 은행, 길드 은행, 길드 은행 기록은 제목 표시줄을 따릅니다. 얇게, 보통, 없음은 그 공간을 아이템에 돌려줍니다. 제목 표시줄을 끌어 창을 옮기세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "분류, 설정, 정리, Shopping List, Direct Deposit, 검색 저장, 일치 아이템 맡기기는 새 아이콘을 사용합니다.",
    ["WHATS_NEW_C_BAGS_035"] = "사용자 분류 관리자의 출처 표시는 원래 점을 유지합니다. 그룹 아이콘은 분류 관리자에서 계속 바꿉니다. 가방 화면의 그룹 머리글을 오른쪽 클릭해도 아이콘 디자이너가 열리지 않습니다. 은행 탭 아이콘은 단일 아이콘 선택을 그대로 씁니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail을 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail과 Shopping List는 같은 배송을 보여 줍니다. 어느 창에서든 배송을 만들거나 편집하세요. 삭제는 양쪽에서 배송을 제거한다고 경고하며, 파밍 아이템을 지우거나 우편을 회수하지는 않습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "빠른 배송(상자)을 골라 추적 중인 부캐에게 여러 아이템을 보내세요. 아이템을 넣거나 ID를 입력하고 각 수량을 정하세요. 목표 달성까지는 일부만 보낸 뒤 이어서 보냅니다. 직접 중지할 때까지는 우체통을 방문할 때마다 반복합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "새 빠른 배송은 보낸이 우체통에서 활동 >> 처리를 기다립니다. 발송 전 검토를 끄면 자동으로 보냅니다. 기존 파밍 주문은 자동 발송을 유지합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "역할, 골드, 일정, 검색 규칙 또는 특정 아이템 목록에는 고급 배송(봉투)을 고르세요. 고급 설정은 보낸이와 진행을 잃지 않고 빠른 배송을 바꿉니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "우체통은 휴대 기기와 더 큰 UI 확대/축소에서도 모든 탭과 버튼이 화면에 남도록 줄어듭니다. 여전히 끌 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "창이 좁아지면 받은 우편함 버튼이 줄바꿈됩니다. 경매 우편과 다른 분류에는 유형별 수령을 쓰세요. 편지를 체크하면 선택한 우편 수령, 반송, 삭제가 보입니다. 수령 중에는 취소가 나타납니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "닫기 옆 톱니, 또는 제목 표시줄을 숨겼다면 탭 옆 톱니에서 Mail 설정을 여세요. 거기서 자동 골드와 아이템 수령을 정하거나 WoW 우편함으로 바꾸세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "받는이 옆 안전 모드를 켜면 익숙하지 않은 받는이를 보내기 전에 확인합니다. 취소는 초안을 유지합니다. 안전 모드는 꺼진 채로 시작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail은 자기 자신에게 보내지 못하게 합니다. WoW가 발송을 거절하면 활동은 시간 초과 대신 이유를 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "받은 우편함 수령 바는 모두, 골드, 아이템, 유형별 수령을 묶고, 만료 정렬은 오른쪽에 있습니다. 빈 받은 우편함은 메시지와 흐린 행을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "보내기는 글을 쓸 공간이 더 있습니다. 첨부는 Bags와 같은 칸을 쓰고, 보내기 버튼은 우편 요금을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "배송에 마우스를 올려도 오류가 나지 않습니다.",
    ["WHATS_NEW_C_MAIL_014"] = "우편 설정에서 주소 출처나 활동 표시용 아이콘 디자이너가 더 이상 열리지 않습니다. 발송 아이콘은 남습니다. 역할 아이콘은 역할 이름만 유지합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "닫기 옆 톱니에서 설정을 여세요. 제목 표시줄을 숨기면 톱니가 탭 옆으로 옮겨집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "설정에서 뒤로 가면 아이템이 다시 보입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "즐겨찾기, 수량, 목록 조작은 오른쪽에 맞춰집니다. 쇼핑과 파밍은 다른 OneWoW 목록과 같은 선택 강조를 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "사이드바의 제작 주문은 제작 아이콘 다음에 만드는 아이템을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "제작은 제조법 옆에 재료를 보여 주며, 보유량, 필요량, 아직 부족한 양을 포함합니다. 아는 제조법이 먼저 나옵니다. 좁은 창에서는 열이 쌓입니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "다른 캐릭터 검색이 꺼져 있어도 개인 은행은 가방과 전투부대 은행과 함께 계산됩니다. 켜면 다른 캐릭터의 가방과 은행, 추적 중인 모든 길드 은행도 포함합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "더 부드러운 곡선 가장자리는 각 목록, 제작 주문, 아이템의 보유량을 보여 줍니다. 쇼핑 아이템을 클릭하면 사본이 어디에 있는지 봅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "쇼핑 아이템 이름은 왼쪽에 맞춰지고 한 줄에 남습니다. 수량은 목록을 열자마자 긴 이름 아래에 나타납니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "파밍은 두 열 위에 설명을 보여 주고 아이템을 출처별로 묶습니다. 아이템을 고르면 위치와 출처가 나옵니다. 배송 만들기는 빠른 배송에 아이템과 수량을 채웁니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "수량과 동작은 같은 열에 남습니다. 제조법이 없으면 제작 아이콘이 흐려집니다. 별과 휴지통은 Notes와 맞습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "쇼핑 또는 파밍 아이템에 마우스를 올리면 툴팁 아래에 단축 동작이 나옵니다. 파밍은 OneWoW 곳곳의 아이템이 출처별로 어떻게 묶이는지 설명합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "목록을 오른쪽 클릭한 뒤 목록 아이콘을 선택해 바꿉니다. 아이콘 없음을 선택하면 제거됩니다.",
    ["WHATS_NEW_C_SL_014"] = "쇼핑 목록은 목록 아이콘을 유지합니다. 알림 아이콘과 완료 아이콘은 없어졌습니다. 파밍 그룹은 그룹 아이콘을 그대로 둡니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit을 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "골드에서 계정 규칙 또는 캐릭터 재정의를 고르고, 유지할 금액을 정하고, 입금, 인출, 또는 둘 다를 고르세요. 미리보기는 은행에서 일어날 일을 보여 주고, 둘 다 고르지 않으면 경고합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "아이템은 전투귀속 아이템과 재료, 보관할 아이템, 입금 목록을 나눕니다. 지금 아이템 입금은 목록에 있는 아이템만 옮깁니다.",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit는 골드, 부대, 보관, 아이템 목록 행에서 아이콘 디자이너를 더 이상 제공하지 않습니다. 보관 메시지는 기본 체크 표시를 쓰고, 아이템 행은 아이템 아이콘을 유지합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "행에서 추적기를 편집, 고정, 삭제, 즐겨찾기하세요. 상세 도구 모음에서도 고정할 수 있습니다. 아이콘을 바꾸려면 편집을 고르세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "각 추적기는 제목, 분류 세부 정보, 진행을 위한 별도 줄이 있습니다. 추적기를 삭제하면 확인을 묻습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "만들기에서 서식은 전체 색 아이콘을 보여 주고 설명에 맞게 커집니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "고정된 추적기에 마우스를 올려 투명도를 조절하고, 이동이나 크기 조절을 잠그거나, 스크롤바를 숨기세요. 각 추적기는 기본으로 필요할 때 바를 보여 줍니다. 바가 숨겨져 있어도 마우스 휠은 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "고정된 추적기는 다른 고정 창과 같은 최소화 버튼과 X가 있습니다. 제목 표시줄을 더블클릭하거나 Shift-클릭하면 최소화하거나 되돌립니다. 최소화되면 제목 표시줄만 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "고정된 추적기는 열면 앞으로 옵니다. 고정된 창을 클릭하면 허브 앞으로 가져옵니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "추적기의 편집에는 이제 진영, 전문 기술, 달력 일정이 있습니다. 그것들은 고정된 추적기에서 맞지 않는 섹션을 숨깁니다. 얼라이언스 또는 호드로 정한 섹션은 머리글에 그것을 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "고정된 추적기에서 이 캐릭터에 해당하는 것이 없으면, 핀은 빈칸으로 남지 않고 그렇다고 말합니다.",
    ["WHATS_NEW_C_TR_010"] = "사용자 목록 만들기에서 더 이상 아이콘을 묻지 않습니다. 목록 아이콘은 나중에 목록 편집에서 정합니다.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes를 다시 작성하고 최적화했습니다. Core만으로 실행되며, Retail과 Forever에서 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes, 플레이어, NPC, 지역, OneWay Pins, 아이템, 수집품은 더 이상 페이지 전체를 스크롤하지 않습니다. 목록은 들어갈 수 있는 것보다 항목이 많을 때 여전히 스크롤됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Notes의 일곱 탭은 조작 패널, 검색 칸, 목록, 상태 바를 맞춥니다. 버튼에 공간이 더 필요하면 추가를 열어 찾으세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "편집기 패널은 테마를 사용합니다. 핀 색은 목록 항목과 떠 있는 메모에 계속 나타납니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "OneWay Pins 목록 위에서 검색해 핀과 팩을 필터하세요. 팩 안의 핀만 맞으면, 팩을 열면 그 핀이 보입니다. 비활성 팩 표시는 조작 패널에 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "OneWay Pins 탭의 설정이 다시 열립니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "지역 고정 창은 지역 조작 패널에 남습니다. 마우스를 올리면 떠 있는 모든 지역 창을 보이거나 숨긴다고 나옵니다. 같은 스위치는 Notes 설정에도 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "하위 지역 메모의 고정을 해제해도 상위 지역 메모와 OneWay Pins 목록은 화면에 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "고정된 메모나 지역 메모에서 편집을 클릭해 편집하거나, 핀 목록에서 클릭해 OneWay Pins를 여세요. 제목 표시줄이 숨겨져 있으면 문장 옆 메뉴에서 편집을 고르세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "고정된 메모나 지역 메모에 마우스를 올리면 자기 투명도 슬라이더, 이동 고정, 크기 고정, 스크롤바 숨기기가 나옵니다. 메모 글과 할 일 목록은 기본으로 스크롤바를 숨깁니다. 둘 다 마우스 휠로 여전히 스크롤할 수 있습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "OneWay Pins 목록은 핀 대화 상자 색으로 같은 마우스 오버 조작이 있습니다. 자기 설정을 유지하며 지역 메모 없이도 동작합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "지역 메모에 붙이기가 기본으로 켜져 있으면, 메모를 끌 때 목록이 공간이 더 있는 쪽으로 바뀝니다. 목록 자체를 끌어 떼고 별도 위치를 저장하세요.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "OneWay Pins 제목 표시줄을 더블클릭하거나 Shift-클릭하면 목록을 최소화하거나 되돌립니다. 어느 창을 최소화하거나 되돌려도 같은 지역 메모에 붙은 채로 남습니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "목록의 지역 메모 표시는 이제 설정의 지역 고정 창과 같은 스위치를 사용합니다. 고정한 메모를 바꾸지 않고 모든 지역 창을 보이거나 숨깁니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "목록 아이콘은 메모 색이나 직업 색으로 빛나거나, 가능하면 아이템 품질에 맞춥니다. 광채는 이제 수집품의 더 작은 세트 구성원에도 맞습니다. 깃발, 나침반, 핀, 알림, 별 아이콘이 NPC와 지역에 다시 표시됩니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "메모 깃발과 나침반 아이콘은 교체된 금색 둥근 그림을 사용합니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "고정된 메모의 접기와 밖으로 열기 버튼은 닫기와 맞습니다. 크기가 같고, 밝게 남지 않고 테마를 따릅니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "고정된 메모, 지역 메모, OneWay Pins 목록, 고정된 추적기는 같은 최소화 버튼, X, 더블클릭을 공유합니다. 최소화되면 각 창은 제목 표시줄만 보여 줍니다.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "메모의 삭제는 휴지통 그림을 사용합니다. 고정은 핀 그림, 메모 속성은 설정 그림, 알림은 알림 그림을 사용합니다. NPC의 길 표시 만들기는 경로 그림을 사용합니다. 할 일의 초기화, 추가, 삭제는 그 그림들을 사용합니다. 분류 관리는 관리 그림, 도움말은 도움말 그림, 정렬은 정렬 그림을 사용합니다.",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins는 이제 한밤 팩만 표시합니다. 오리지널부터 내부 전쟁, 그리고 기타는 더 이상 포함되지 않습니다. 그 핀이 아직 필요하면 팩 문자열을 가져오세요. 직접 저장한 핀은 그대로입니다.",
    ["WHATS_NEW_C_NOTES_021"] = "플레이어, NPC, 지역, 아이템의 알림 아이콘은 기본 알림 그림을 유지합니다. 아이콘 디자이너는 노트, 플레이어, NPC, 지역, 그 분류, 체크리스트, 핀에 남습니다.",
    ["WHATS_NEW_C_NOTES_022"] = "체크리스트 행과 분류 행은 아이콘 디자이너에 디자이너 그림을 사용합니다. 아이콘을 고른 뒤에는 그 행이 고른 아이콘을 계속 보여 줍니다.",
    ["WHATS_NEW_C_NOTES_023"] = "아이템과 수집품은 아이템 또는 수집품 아이콘을 유지합니다. 아이템 추가와 아이템 속성은 그 아이콘을 보여 주며 아이콘 디자이너를 열지 않습니다.",

})
