local ADDON_NAME = ...

OneWoW.Locale:Register(ADDON_NAME, "koKR", {

    ["CTX_OPEN_DD"] = "Direct Deposit 열기",
    ["ADDON_TITLE"] = "자동 입금",
    ["ADDON_SUBTITLE"] = "전투부대 은행 골드 자동 관리",


    ["TAB_GOLD"] = "골드",

    ["DIRECT_DEPOSIT_TITLE"] = "자동 입금",
    ["DIRECT_DEPOSIT_DESCRIPTION"] = "캐릭터와 전투부대 은행 사이의 골드를 자동으로 관리합니다. 캐릭터에 유지할 목표 금액을 설정하면 시스템이 초과 골드를 입금하거나 부족할 때 인출합니다. 여러 캐릭터 간 골드 관리에 완벽합니다.",
    ["DIRECT_DEPOSIT_ENABLE"] = "모든 캐릭터에 자동 입금 사용",
    ["GOLD_MANAGEMENT"] = "골드 관리",
    ["GOLD_TRANSFERS"] = "자동 이체",
    ["GOLD_ON_OPEN"] = "은행을 열 때",
    ["GOLD_OFF"] = "자동 입금이 꺼져 있습니다. 골드와 목록의 아이템이 자동으로 이동하지 않습니다.",
    ["GOLD_NO_DIRECTION"] = "골드가 이동하지 않습니다. 입금과 출금 중 하나 이상을 선택하세요.",
    ["GOLD_ZERO_WITHDRAW"] = "목표가 0이면 출금하지 않습니다. 골드를 출금하려면 더 큰 금액을 입력하세요.",
    ["GOLD_DEPOSIT_ONLY"] = "%s 초과분만 입금합니다. 출금하지 않습니다.",
    ["GOLD_WITHDRAW_ONLY"] = "%s에 도달할 때까지 잔액 범위에서 출금합니다. 입금하지 않습니다.",
    ["GOLD_BOTH"] = "이 캐릭터에 %s을 유지합니다. 초과분은 입금하고 부족한 금액은 잔액 범위에서 출금합니다.",
    ["ITEM_RULES_HELP"] = "목록의 아이템을 자동으로 입금하려면 골드 탭에서도 자동 입금을 켜세요. 지금 아이템 입금은 목록의 아이템만 옮깁니다.",
    ["SWEEP_HELP"] = "자동 입금이 꺼져 있어도 이 두 규칙은 적용됩니다. 보관 목록과 입금 목록에 있는 아이템은 제외됩니다.",
    ["KEEP_IN_BAGS"] = "가방에 보관",
    ["DIRECT_DEPOSIT_ENABLE_DESC"] = "은행을 열 때 전투부대 은행에서 골드를 자동으로 입금하거나 인출하여 캐릭터의 목표 금액을 유지합니다.",

    ["ACCOUNT_SETTINGS"] = "계정 전체 설정",
    ["ACCOUNT_SETTINGS_DESC"] = "이 설정은 계정의 모든 캐릭터에 적용됩니다.",

    ["CHARACTER_SETTINGS"] = "캐릭터별 재정의",
    ["CHARACTER_SETTINGS_DESC"] = "이 특정 캐릭터에 대한 사용자 정의 설정으로 계정 전체 설정을 재정의합니다. 은행 부캐나 특별한 골드 관리가 필요한 캐릭터에 유용합니다.",

    ["USE_CHAR_SETTINGS"] = "캐릭터별 설정 사용",
    ["USE_CHAR_SETTINGS_DESC"] = "계정 전체 설정 대신 이 캐릭터에 대해 다른 설정을 사용하려면 활성화하십시오.",

    ["TARGET_GOLD"] = "캐릭터에 유지할 금액",
    ["TARGET_GOLD_DESC"] = "캐릭터에 유지할 골드 금액(골드 단위)을 입력하십시오. 비워 두면 값을 입력할 때까지 자동 골드 이동이 비활성화됩니다. 0 = 캐릭터에 골드를 남기지 않음.",
    ["GOLD"] = "골드",

    ["DEPOSIT_ENABLE"] = "전투부대 은행에 골드 입금",
    ["DEPOSIT_ENABLE_DESC"] = "목표 금액보다 많을 때 초과분을 전투부대 은행에 자동으로 입금합니다.",

    ["WITHDRAW_ENABLE"] = "전투부대 은행에서 골드 인출",
    ["WITHDRAW_ENABLE_DESC"] = "목표 금액보다 적을 때 전투부대 은행에서 자동으로 인출하여 목표에 도달합니다.",

    ["ITEM_DEPOSIT"] = "아이템 자동 입금",
    ["ITEM_DEPOSIT_ENABLE"] = "아이템 자동 입금 활성화",
    ["ITEM_DEPOSIT_ENABLE_DESC"] = "은행을 열 때 선택한 은행에 특정 아이템을 자동으로 입금합니다.",
    ["ITEM_DEPOSIT_LIST"] = "자동 입금 아이템 목록",
    ["ITEM_DEPOSIT_ADD_PROMPT"] = "아이템 ID를 입력하거나 Shift+클릭하여 추가:",
    ["ITEM_DEPOSIT_WARBAND"] = "전투부대",
    ["ITEM_DEPOSIT_PERSONAL"] = "개인",

    ["CLEAR"] = "지우기",


    ["MINIMAP_TOOLTIP_HINT"] = "클릭하여 설정 전환",

    ["ADDON_CHAT_PREFIX"] = "|cFFFFD100Direct Deposit:|r",
    ["DEPOSIT_NOW"] = "지금 입금",

    ["TAB_KEYBINDS"] = "단축키",

    ["KEYBIND_SECTION"] = "빠른 추가 단축키",
    ["KEYBIND_DESC"] = "아무 아이템 위에 마우스를 올리고 단축키를 누르면 즉시 입금 목록에 추가됩니다. 게임 메뉴 > 키 설정 > OneWoW Direct Deposit에서 키를 지정하세요.",
    ["KEYBIND_ADD_PERSONAL"] = "지정한 아이템 추가 - 개인 은행",
    ["KEYBIND_ADD_WARBAND"] = "지정한 아이템 추가 - 전투부대 은행",
    ["KEYBIND_ADD_GUILD"] = "지정한 아이템 추가 - 길드 은행",
    ["KEYBIND_NO_ITEM"] = "아이템을 찾을 수 없습니다 - 먼저 아이템 위에 마우스를 올리세요.",

    ["WARBOUND_SECTION"] = "전투부대 자동 입금",
    ["WARBOUND_ENABLE"] = "모든 전투부대 귀속 아이템 자동 입금",
    ["WARBOUND_ENABLE_DESC"] = "은행을 열 때 가방에 있는 모든 전투부대 귀속(계정 귀속) 아이템을 전투부대 은행에 자동으로 입금합니다. 위의 입금 목록에 이미 있는 아이템은 제외됩니다.",
    ["WARBOUND_SWEEP_CHAT"] = "|cFF00FF00자동 입금|r |cFFFFFFFF전투부대 귀속 아이템 %d개|r |cFF4A90E2전투부대 은행|r",

    ["REAGENT_ENABLE"] = "모든 재료 자동 입금",
    ["REAGENT_ENABLE_DESC"] = "전투부대 은행을 열면 가방의 제작 재료를 전투부대 은행에 자동으로 입금합니다. 보관 목록의 아이템, 보관 키워드와 일치하는 아이템, 이미 입금 목록에 있는 아이템은 가방에 남습니다.",
    ["REAGENT_SWEEP_CHAT"] = "|cFF00FF00자동 입금|r |cFFFFFFFF재료 %d개|r |cFF4A90E2전투부대 은행|r",

    ["WARBOUND_EXCLUDE_KEYWORD_LABEL"] = "키워드로 보관",
    ["WARBOUND_EXCLUDE_KEYWORD_DESC"] = "이 키워드 식과 일치하는 아이템은 가방에 보관되며 자동으로 입금되지 않습니다. #potion, #flask, #elixir, #consumable 같은 키워드를 \"또는\"을 뜻하는 |로 구분해 사용하세요. 예: #potion | #flask",
    ["WARBOUND_EXCLUDE_KEYWORD_PLACEHOLDER"] = "예: #potion | #flask",
    ["WARBOUND_EXCLUDE_ITEMS_LABEL"] = "특정 아이템 보관",
    ["WARBOUND_EXCLUDE_ITEMS_DESC"] = "이 아이템은 전투부대 귀속 아이템과 재료를 포함해 항상 가방에 보관됩니다. 아이템을 여기로 끌어오거나 아이템 ID를 입력하세요.",

    ["TOOLTIP_SECTION"] = "툴팁 오버레이",
    ["TOOLTIP_ENABLE"] = "툴팁에 입금 상태 표시",
    ["TOOLTIP_ENABLE_DESC"] = "입금 대기 중인 아이템은 툴팁 하단에 대상 은행을 표시합니다.",
    ["TOOLTIP_LABEL"] = "입금 예정:",
    ["TOOLTIP_PERSONAL"] = "개인",
    ["TOOLTIP_WARBAND"] = "전투부대",

    ["BINDING_HEADER_ONEWOW_DIRECTDEPOSIT"] = "|cFF00FF00OneWoW|r Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_TOGGLE"] = "Direct Deposit 창 켜기/끄기",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_DEPOSIT"] = "지금 아이템 입금",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL"] = "빠른 추가: 개인 은행",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_WARBAND"] = "빠른 추가: 전투부대 은행",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_GUILD"] = "빠른 추가: 길드 은행",
    -- machine-drafted locale-ui keys
    ["WARBAND_EXCLUDE_RULE_LABEL"] = "전투부대 제외 규칙",
    ["MSG_FAILED_ADD_ITEM"] = "아이템을 추가하지 못했습니다",
    ["MSG_ITEM_ALREADY_EXCLUDED"] = "이미 제외된 아이템입니다",
    ["MSG_ITEM_EXCLUDED"] = "아이템을 제외했습니다",
    ["MSG_INVALID_ITEM_OR_BANK"] = "잘못된 아이템 ID 또는 은행 유형",
    ["MSG_ITEM_ALREADY_IN_LIST"] = "이미 목록에 있는 아이템입니다",
    ["MSG_ITEM_ADDED"] = "아이템을 추가했습니다",
    ["CHAT_GOLD_DEPOSITED"] = "|cFFE67E22입금|r %s -> |cFF50C878%s|r",
    ["CHAT_GOLD_WITHDREW"] = "|cFF4A90E2출금|r %s <- |cFF50C878%s|r",
    ["CHAT_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800이미 입금이 진행 중입니다. 중지하려면 /dddeposit pause.|r",
    ["CHAT_NO_ITEMS"] = "|cFFFF0000입금 목록에 아이템이 없습니다.|r",
    ["CHAT_NO_BANK"] = "|cFFFF0000열린 은행이 없습니다.|r",
    ["CHAT_START_MANUAL_DEPOSIT"] = "|cFF00FF00수동 입금 시작: 묶음 %d개...|r",
    ["CHAT_START_GUILD_DEPOSIT"] = "|cFF00FF00수동 길드 입금 시작...|r",
    ["CHAT_GUILD_DEPOSIT_FAILED"] = "|cFFFF0000길드 입금을 시작할 수 없습니다 (대기열 사용 중이거나 길드 은행이 닫힘).|r",
    ["CHAT_GUILD_QUEUED"] = "|cFF00FF00길드 이동 %d건을 대기열에 넣었습니다...|r",
    ["CHAT_ITEM_DEPOSITED"] = "|cFFE67E22입금|r |cFFFFFFFF%dx %s|r -> %s",
    ["CHAT_CANNOT_DEPOSIT"] = "|cFFFF0000입금할 수 없음|r |cFFFFFFFF%s|r - %s",
    ["CHAT_DELETE_FAILED_NO_ID"] = "|cFFFF0000삭제 실패 - itemID 없음|r",
    ["CHAT_ITEM_NOT_IN_LIST"] = "|cFFFF0000목록에서 아이템을 찾지 못함: %s|r",
    ["CHAT_DEPOSIT_COMPLETE"] = "|cFF00FF00입금 완료!|r",
    ["CHAT_DEPOSIT_SUCCESS_COUNT"] = "|cFFFFFFFF아이템 유형 %d개를 입금했습니다|r",
    ["CHAT_DEPOSIT_FAILED_COUNT"] = "|cFFFF0000아이템 유형 %d개 입금 실패|r",
    ["CHAT_DEPOSIT_PAUSED"] = "|cFFFF8800입금이 일시 중지되었습니다.|r",
    ["CHAT_DEPOSIT_STOPPED"] = "|cFFFF0000입금이 중지되었습니다.|r",
    ["CHAT_REMOVED_FROM"] = "|cFFFF8800제거|r %s |cFFFFFFFF출처|r %s",
    ["CHAT_MOVED_FROM_TO"] = "|cFF00FF00이동|r %s |cFFFFFFFF출처|r %s |cFFFFFFFF대상|r %s",
    ["CHAT_ADDED_TO"] = "|cFF00FF00추가|r %s |cFFFFFFFF대상|r %s",
    ["CHAT_NO_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800진행 중인 입금이 없습니다.|r",
    ["CHAT_USAGE"] = "|cFFFF8800사용법: /1wdd | /1wdd deposit | /1wdd pause|stop|r",

})
