local ADDON_NAME = ...

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(ADDON_NAME, "zhTW", {

    ["CTX_OPEN_DD"] = "開啟直接存款",
    ["ADDON_TITLE"] = "直接存款",
    ["ADDON_SUBTITLE"] = "戰隊銀行金幣自動管理",


    ["TAB_GOLD"] = "金幣",

    ["DIRECT_DEPOSIT_TITLE"] = "直接存款",
    ["DIRECT_DEPOSIT_DESCRIPTION"] = "在你的角色與戰隊銀行之間自動管理金幣。設定一個想要保留在角色身上的目標金額，系統會在金幣過多時存入多餘部分，或在不足時提領。非常適合管理多個角色的金幣。",
    ["DIRECT_DEPOSIT_ENABLE"] = "為所有角色啟用直接存款",
    ["GOLD_MANAGEMENT"] = "金幣管理",
    ["GOLD_TRANSFERS"] = "自動轉帳",
    ["GOLD_ON_OPEN"] = "開啟銀行時",
    ["GOLD_OFF"] = "直接存款已關閉。金幣和清單中的物品不會自動轉移。",
    ["GOLD_NO_DIRECTION"] = "金幣不會轉移。請選擇存款、提款或同時選擇兩者。",
    ["GOLD_ZERO_WITHDRAW"] = "目標為0時不會提款。要提取金幣，請輸入更高的金額。",
    ["GOLD_DEPOSIT_ONLY"] = "存入超過%s的金幣，不提款。",
    ["GOLD_WITHDRAW_ONLY"] = "在餘額允許的範圍內提款，直到達到%s，不存款。",
    ["GOLD_BOTH"] = "此角色保留%s。存入多餘的金幣，餘額允許時提款補足差額。",
    ["ITEM_RULES_HELP"] = "要自動存入清單中的物品，還需在金幣分頁啟用直接存款。立即存入物品只會轉移清單中的物品。",
    ["SWEEP_HELP"] = "關閉直接存款後，這兩條規則仍然有效。會略過保留清單及存入清單中的物品。",
    ["KEEP_IN_BAGS"] = "保留在背包中",
    ["DIRECT_DEPOSIT_ENABLE_DESC"] = "在你開啟銀行時，自動從戰隊銀行存入或提領金幣，以使角色保持目標金額。",

    ["ACCOUNT_SETTINGS"] = "全帳號設定",
    ["ACCOUNT_SETTINGS_DESC"] = "這些設定適用於你帳號上的所有角色。",

    ["CHARACTER_SETTINGS"] = "角色專屬覆寫",
    ["CHARACTER_SETTINGS_DESC"] = "以此角色的自訂設定覆寫全帳號設定。適用於銀行分身或有特殊金幣管理需求的角色。",

    ["USE_CHAR_SETTINGS"] = "使用角色專屬設定",
    ["USE_CHAR_SETTINGS_DESC"] = "啟用此項可為此角色使用不同於全帳號設定的設定。",

    ["TARGET_GOLD"] = "角色保留金額",
    ["TARGET_GOLD_DESC"] = "輸入你想在角色身上保持的金幣數量（以金為單位）。留空則在設定前不進行任何自動金幣轉移。輸入 0 表示角色不保留金幣。",
    ["GOLD"] = "金",

    ["DEPOSIT_ENABLE"] = "將金幣存入戰隊銀行",
    ["DEPOSIT_ENABLE_DESC"] = "當你的金幣多於目標金額時，自動將多餘部分存入戰隊銀行。",

    ["WITHDRAW_ENABLE"] = "從戰隊銀行提領金幣",
    ["WITHDRAW_ENABLE_DESC"] = "當你的金幣少於目標金額時，自動從戰隊銀行提領以達到目標。",

    ["ITEM_DEPOSIT"] = "物品自動存入",
    ["ITEM_DEPOSIT_ENABLE"] = "啟用物品自動存入",
    ["ITEM_DEPOSIT_ENABLE_DESC"] = "在開啟銀行時，自動將特定物品存入你選擇的銀行。",
    ["ITEM_DEPOSIT_LIST"] = "自動存入物品清單",
    ["ITEM_DEPOSIT_ADD_PROMPT"] = "輸入物品 ID 或按住 Shift 點擊物品以新增：",
    ["ITEM_DEPOSIT_WARBAND"] = "戰隊",
    ["ITEM_DEPOSIT_PERSONAL"] = "個人",

    ["CLEAR"] = "清除",


    ["MINIMAP_TOOLTIP_HINT"] = "點擊以切換設定",

    ["ADDON_CHAT_PREFIX"] = "|cFFFFD100Direct Deposit:|r",
    ["DEPOSIT_NOW"] = "立即存入",

    ["TAB_KEYBINDS"] = "快捷鍵",

    ["KEYBIND_SECTION"] = "快速新增快捷鍵",
    ["KEYBIND_DESC"] = "將滑鼠游標停在任意物品上並按下快捷鍵，即可立即將其新增至存入清單。在 遊戲選單 > 按鍵設定 > OneWoW Direct Deposit 中指派按鍵。",
    ["KEYBIND_ADD_PERSONAL"] = "新增游標所指物品 - 個人銀行",
    ["KEYBIND_ADD_WARBAND"] = "新增游標所指物品 - 戰隊銀行",
    ["KEYBIND_ADD_GUILD"] = "新增游標所指物品 - 公會銀行",
    ["KEYBIND_NO_ITEM"] = "找不到物品 - 請先將游標停在物品上。",

    ["WARBOUND_SECTION"] = "戰隊自動存入",
    ["WARBOUND_ENABLE"] = "自動存入所有戰隊綁定物品",
    ["WARBOUND_ENABLE_DESC"] = "在開啟任意銀行時，自動將你背包中所有戰隊綁定（帳號綁定）物品存入戰隊銀行。已在上方存入清單中的物品將被排除。",
    ["WARBOUND_SWEEP_CHAT"] = "|cFF00FF00已自動存入|r |cFFFFFFFF%d個戰隊綁定物品|r到|cFF4A90E2戰隊銀行|r",

    ["REAGENT_ENABLE"] = "自動存入所有材料",
    ["REAGENT_ENABLE_DESC"] = "開啟戰隊銀行時，自動將背包中的製造材料存入戰隊銀行。保留清單中的物品、符合保留關鍵字的物品，以及已在存入清單中的物品會留在背包裡。",
    ["REAGENT_SWEEP_CHAT"] = "|cFF00FF00已自動存入|r |cFFFFFFFF%d個材料|r到|cFF4A90E2戰隊銀行|r",

    ["WARBOUND_EXCLUDE_KEYWORD_LABEL"] = "依關鍵字保留",
    ["WARBOUND_EXCLUDE_KEYWORD_DESC"] = "與此關鍵字運算式相符的物品將保留在你的背包中，永不自動存入。使用諸如 #potion、#flask、#elixir、#consumable 之類的關鍵字，以 | 分隔表示「或」。範例：#potion | #flask",
    ["WARBOUND_EXCLUDE_KEYWORD_PLACEHOLDER"] = "例如 #potion | #flask",
    ["WARBOUND_EXCLUDE_ITEMS_LABEL"] = "保留特定物品",
    ["WARBOUND_EXCLUDE_ITEMS_DESC"] = "這些物品將始終保留在你的背包中，包括戰隊綁定物品和材料。將物品拖曳至此處或輸入其物品 ID。",

    ["TOOLTIP_SECTION"] = "提示資訊疊加",
    ["TOOLTIP_ENABLE"] = "在提示資訊中顯示存入狀態",
    ["TOOLTIP_ENABLE_DESC"] = "排隊等待存入的物品將在其提示資訊底部顯示目標銀行。",
    ["TOOLTIP_LABEL"] = "直接存入：",
    ["TOOLTIP_PERSONAL"] = "個人",
    ["TOOLTIP_WARBAND"] = "戰隊",

    ["BINDING_HEADER_ONEWOW_DIRECTDEPOSIT"] = "|cFF00FF00OneWoW|r Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_TOGGLE"] = "切換 Direct Deposit 視窗",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_DEPOSIT"] = "立即存入物品",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL"] = "快速新增：個人銀行",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_WARBAND"] = "快速新增：戰隊銀行",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_GUILD"] = "快速新增：公會銀行",
    -- machine-drafted locale-ui keys
    ["WARBAND_EXCLUDE_RULE_LABEL"] = "戰隊排除規則",
    ["MSG_FAILED_ADD_ITEM"] = "新增物品失敗",
    ["MSG_ITEM_ALREADY_EXCLUDED"] = "物品已排除",
    ["MSG_ITEM_EXCLUDED"] = "已排除物品",
    ["MSG_INVALID_ITEM_OR_BANK"] = "無效的物品 ID 或銀行類型",
    ["MSG_ITEM_ALREADY_IN_LIST"] = "物品已在清單中",
    ["MSG_ITEM_ADDED"] = "已新增物品",
    ["CHAT_GOLD_DEPOSITED"] = "|cFFE67E22存入|r %s 到 |cFF50C878%s|r",
    ["CHAT_GOLD_WITHDREW"] = "|cFF4A90E2領出|r %s 從 |cFF50C878%s|r",
    ["CHAT_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800存放已在進行. 使用 /dddeposit pause 停止.|r",
    ["CHAT_NO_ITEMS"] = "|cFFFF0000存放清單中沒有物品.|r",
    ["CHAT_NO_BANK"] = "|cFFFF0000目前沒有開啟的銀行.|r",
    ["CHAT_START_MANUAL_DEPOSIT"] = "|cFF00FF00開始手動存放 %d 組物品...|r",
    ["CHAT_START_GUILD_DEPOSIT"] = "|cFF00FF00開始手動公會存放...|r",
    ["CHAT_GUILD_DEPOSIT_FAILED"] = "|cFFFF0000無法開始公會存放 (佇列忙碌或公會銀行關閉).|r",
    ["CHAT_GUILD_QUEUED"] = "|cFF00FF00已排隊 %d 次公會移動...|r",
    ["CHAT_ITEM_DEPOSITED"] = "|cFFE67E22存入|r |cFFFFFFFF%dx %s|r 到 %s",
    ["CHAT_CANNOT_DEPOSIT"] = "|cFFFF0000無法存放|r |cFFFFFFFF%s|r - %s",
    ["CHAT_DELETE_FAILED_NO_ID"] = "|cFFFF0000刪除失敗 - 無 itemID|r",
    ["CHAT_ITEM_NOT_IN_LIST"] = "|cFFFF0000清單中找不到物品: %s|r",
    ["CHAT_DEPOSIT_COMPLETE"] = "|cFF00FF00存放完成!|r",
    ["CHAT_DEPOSIT_SUCCESS_COUNT"] = "|cFFFFFFFF成功存放 %d 種物品|r",
    ["CHAT_DEPOSIT_FAILED_COUNT"] = "|cFFFF0000未能存放 %d 種物品|r",
    ["CHAT_DEPOSIT_PAUSED"] = "|cFFFF8800存放已暫停.|r",
    ["CHAT_DEPOSIT_STOPPED"] = "|cFFFF0000存放已停止.|r",
    ["CHAT_REMOVED_FROM"] = "|cFFFF8800已移除|r %s |cFFFFFFFF從|r %s",
    ["CHAT_MOVED_FROM_TO"] = "|cFF00FF00已移動|r %s |cFFFFFFFF從|r %s |cFFFFFFFF到|r %s",
    ["CHAT_ADDED_TO"] = "|cFF00FF00已新增|r %s |cFFFFFFFF到|r %s",
    ["CHAT_NO_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800目前沒有進行中的存放.|r",
    ["CHAT_USAGE"] = "|cFFFF8800用法: /1wdd | /1wdd deposit | /1wdd pause|stop|r",

})
