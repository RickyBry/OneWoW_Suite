-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "zhTW", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "OneWoW 覆蓋層",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "圖示選擇器",
    ["PICKER_BACKGROUNDS"] = "背景",
    ["PICKER_FRAMES"] = "外框",
    ["PICKER_ICONS"] = "圖示",
    ["PICKER_ADVANCED"] = "進階控制",
    ["PICKER_SPECIAL"] = "特殊選項",
    ["PICKER_PRESETS"] = "設計預設",
    ["PICKER_LINK"] = "連結至預設",
    ["PICKER_COPY"] = "使用副本",
    ["PICKER_LINK_HINT"] = "變更此預設時，已連結的圖示會同步更新。編輯圖示時會建立副本。",
    ["PICKER_SAVE_AS"] = "另存新檔",
    ["PICKER_DELETE_PROMPT"] = "要刪除此已儲存的設計嗎？",
    ["PICKER_DELETED_HINT"] = "已連結的圖示會保留刪除前的外觀。",
    ["PICKER_NAME"] = "設計名稱",
    ["PICKER_FAVORITE_NAME"] = "為收藏的設計命名，然後按 Enter 鍵或點選另存新檔。",
    ["PICKER_BAD_NAME"] = "請輸入尚未使用的新名稱。",
    ["PICKER_BAD_IMPORT"] = "設計代碼無效。",
    ["PICKER_CODE"] = "在此貼上設計代碼。",
    ["PICKER_RESET_LAYER"] = "重設圖層",
    ["PICKER_RESET_ALL"] = "全部重設",
    ["PICKER_RESTORE"] = "使用預設值",
    ["PICKER_NO_ICON"] = "無圖示",
    ["PICKER_NO_CUSTOM_ICON"] = "無自訂圖示",
    ["PICKER_ORIGINAL"] = "原始效果",
    ["PICKER_TRANSPARENT"] = "透明",
    ["PICKER_CONTEXT"] = "預覽位置",
    ["PICKER_NOTES"] = "筆記清單",
    ["PICKER_ITEM"] = "背包物品",
    ["PICKER_VISIBLE"] = "顯示",
    ["PICKER_THEME"] = "主題",
    ["PICKER_QUALITY"] = "物品品質",
    ["PICKER_NOTE_COLOR"] = "筆記顏色",
    ["PICKER_TIP_ORIGINAL"] = "保留此圖層的原始顏色。",
    ["PICKER_TIP_CUSTOM"] = "為此圖層選擇顏色。之後可點選色塊變更顏色。",
    ["PICKER_TIP_THEME"] = "使用主題的第一個強調色。切換主題時顏色會跟著改變。",
    ["PICKER_TIP_THEME2"] = "使用主題的第二個強調色。切換主題時顏色會跟著改變。",
    ["PICKER_TIP_CLASS"] = "使用角色的職業顏色。",
    ["PICKER_TIP_QUALITY"] = "使用物品品質對應的顏色。",
    ["PICKER_TIP_NOTE"] = "使用為筆記設定的顏色。",
    ["PICKER_TIP_RARITY"] = "使用目前稀有度對應的顏色。",
    ["PICKER_TIP_FACTION"] = "使用陣營顏色。",
    ["PICKER_ANGLE"] = "旋轉",
    ["PICKER_THICKNESS"] = "粗細",
    ["PICKER_FLIP_X"] = "水平翻轉",
    ["PICKER_FLIP_Y"] = "垂直翻轉",
    ["PICKER_SHAPE"] = "形狀",
    ["PICKER_ADDITIVE"] = "加法混合",
    ["PICKER_PULSE"] = "脈動",
    ["PICKER_FADE"] = "淡入淡出",
    ["PICKER_BOUNCE"] = "彈跳",
    ["PICKER_SHAKE"] = "抖動",
    ["PICKER_FLOAT"] = "飄浮",
    ["PICKER_BREATHE"] = "呼吸光暈",
    ["PICKER_ORBIT"] = "環繞",
    ["PICKER_SPARKLE"] = "星光閃爍",
    ["PICKER_SHIMMER"] = "微光",
    ["PICKER_INTENSITY"] = "強度",
    ["PICKER_REVERSE"] = "反轉方向",
    ["PICKER_DELAY"] = "重複間隔 (秒)",
    ["PICKER_RECENT"] = "最近使用",
    ["PICKER_ATLASES"] = "暴雪圖集",
    ["PICKER_GAME"] = "遊戲圖示",
    ["PICKER_GAME_ONLY"] = "僅限暴雪圖示。請選擇遊戲圖示或輸入其檔案 ID。",
    ["PICKER_CREST_ONLY"] = "請選擇一個 OneWoW 徽章。",
    ["PICKER_INPUT"] = "圖集、檔案 ID、路徑或檔名",
    ["PICKER_CUSTOM_HELP"] = "自訂圖片",
    ["PICKER_CUSTOM_STEPS"] = "將靜態 PNG、TGA 或 BLP 圖片直接放入以下資料夾：\n%s\n\n在底部欄位輸入包含副檔名的檔名（例如 MyIcon.png），然後點選%s。",
    ["PICKER_CUSTOM_SIZE"] = "請勿使用動態圖片。盡量縮小檔案大小，建議使用 128x128 像素的圖片。尺寸越大的圖片載入後會占用越多記憶體。",
    ["PICKER_INVALID"] = "無法使用此圖像。",
    ["PICKER_EMPTY"] = "沒有相符的圖像。",
    ["PICKER_PRESET_GOLD"] = "傳說金色",
    ["PICKER_PRESET_RARE"] = "稀有生物",
    ["PICKER_PRESET_DANGER"] = "危險 NPC",
    ["PICKER_PRESET_QUEST"] = "任務標記",
    ["PICKER_PRESET_TREASURE"] = "寶箱",
    ["PICKER_PRESET_NOTE"] = "重要筆記",
    ["PICKER_PRESET_COLLECT"] = "尚未收藏",
    ["PICKER_PRESET_UPGRADE"] = "裝備升級",
    ["PICKER_ARTWORK"] = "圖像",
    ["PICKER_LAYERS"] = "圖層清單",
    ["PICKER_LAYER"] = "圖層",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "介面測試",
    ["DEBUG_PANEL_TITLE"] = "除錯",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "游標下的圖示",
    ["DEBUG_ICON_WATCH_TIP"] = "指向一個 OneWoW 圖示. 點擊會複製它正在載入的媒體路徑. 右鍵或 Esc 停止.",
    ["DEBUG_ICON_NONE"] = "沒有 OneWoW 圖示",
    ["DEBUG_ICON_MISSING"] = "缺少: %s",
    ["DEBUG_MISSING_PINK"] = "缺少的 OneWoW 媒體顯示為粉色",
    ["DEBUG_MISSING_PINK_TIP"] = "將缺少的 OneWoW 媒體檔標成粉色。其他插件不受影響。在你開啟之前保持關閉。",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "圖示設計器檢查",
    ["DEBUG_IDR_HINT"] = "點一下某一列即可開啟該畫面。",
    ["DEBUG_IDR_UNMARKED"] = "未標記",
    ["DEBUG_IDR_COUNTS"] = "保留 %d，刪除 %d，未標記 %d",
    ["DEBUG_IDR_FILTER_ALL"] = "全部位置",
    ["DEBUG_IDR_LOC_TODO"] = "清單列",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "筆記屬性",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "區段標題選單",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "步驟列選單",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "使用者覆蓋層",
    ["DEBUG_IDR_LOC_SECTION"] = "區段",
    ["DEBUG_IDR_LOC_GROUP"] = "群組圖示",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "設定所選搜尋捷徑的圖示",
    ["DEBUG_IDR_DOES_STANDALONE"] = "開啟沒有目標的獨立圖示設計器",
    ["DEBUG_IDR_DOES_NOTE"] = "設定該筆記的圖示",
    ["DEBUG_IDR_DOES_TODO"] = "設定清單項目的圖示",
    ["DEBUG_IDR_DOES_CATEGORY"] = "設定分類的圖示",
    ["DEBUG_IDR_DOES_PIN"] = "設定該圖釘的外觀",
    ["DEBUG_IDR_DOES_PACK"] = "設定圖釘包的共用外觀",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "設定該清單的圖示",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "設定該區段的圖示",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "設定該步驟的圖示",
    ["DEBUG_IDR_DOES_CURSOR"] = "設定該游標外觀",
    ["DEBUG_IDR_DOES_OVERLAY"] = "設定該覆蓋層圖示",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "在暴雪圖示視窗開啟單一圖示選擇器",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "設定該區段圖示",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "設定該分類圖示",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "設定該群組圖示",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "選擇銀行分頁圖示",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "設定該運送圖示",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "設定該清單圖示",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "設定該採集群組圖示",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "選擇一個捷徑，然後使用圖示設計器連結。",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "點一下新增筆記以查看圖示設計器按鈕。",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "開啟筆記屬性以查看圖示設計器按鈕。",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "點一下管理分類以查看分類圖示。",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins 已關閉。開啟後才能檢查此位置。",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "開啟一個圖釘包，然後開啟包外觀。",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "對此條目寫明的列或儲存格按右鍵。",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "在所選清單上點一下編輯。",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "在區段上點一下編輯。",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "在步驟上點一下編輯。",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "選擇裝備升級覆蓋層。",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "選擇一個使用者覆蓋層。",
    ["DEBUG_IDR_HINT_MACROS"] = "開啟巨集圖示選擇器以查看圖示設計器按鈕。",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "選擇一個分類，並將分組方式設為無以外的選項。",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "對銀行分頁按右鍵，然後點一下分頁圖示。",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "選擇一個運送。",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "對清單按右鍵，然後選擇清單圖示。",
    ["DEBUG_IDR_HINT_FARM"] = "對採集群組標題按右鍵。",
    ["UITEST_CORE"] = "核心",
    ["UITEST_SCREENS"] = "頁面",
    ["UITEST_POPUPS"] = "彈出視窗",
    ["UITEST_CONFIRMS"] = "確認框",
    ["UITEST_CAT_MAIN"] = "主畫面",
    ["UITEST_CAT_DIALOGS"] = "對話框",
    ["UITEST_CAT_CONFIRMATIONS"] = "確認",
    ["UITEST_CAT_BUTTONS"] = "按鈕",
    ["UITEST_CAT_CONTROLS"] = "控制項",
    ["UITEST_BUTTON_VIEW"] = "按鈕外觀",
    ["UITEST_CONTROL_VIEW"] = "控制項外觀",
    ["UITEST_PREVIEW_LANG"] = "測試語言",
    ["UITEST_HINT"] = "對話框和確認框會開啟真正的視窗。它們的按鈕只會關閉。按鈕和控制項列顯示插件自己的控制項。它們不接受點擊。",
    ["UITEST_COPY_LINK"] = "複製連結",
    ["UITEST_COPY_TEXT"] = "複製文字",
    ["UITEST_PASTE"] = "貼上",
    ["UITEST_AUCTIONATOR"] = "Auctionator 提示",
    ["UITEST_TSM"] = "TSM 提示",
    ["UITEST_CATALOG_REPORT"] = "目錄報告",
    ["UITEST_DELETE_ROLE"] = "刪除職責",
    ["UITEST_DELETE_SHORTCUT"] = "刪除快捷搜尋",
    ["UITEST_SAMPLE"] = "範例",
    ["UITEST_TOAST"] = "提示",
    ["UITEST_TOAST_INSTANCE"] = "副本提示",
    ["POPUP_TRIM"] = "彈出視窗強調色描邊",
    ["DROP_SHADOW"] = "投影",
    ["TITLE_BAR_FILL"] = "標題列填色",
    ["TITLE_BAR"] = "標題列",
    ["TITLE_BAR_NORMAL"] = "標準",
    ["TITLE_BAR_THIN"] = "細",
    ["HUB_NAV"] = "導覽方式",
    ["HUB_NAV_DESC"] = "在視窗頂端使用下拉選單或標籤。",
    ["HUB_NAV_DROPDOWNS"] = "下拉選單",
    ["HUB_NAV_TABS"] = "標籤",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "戰鬥中無法載入該插件 - 請在戰鬥結束後重試。",
    ["LOAD_FAIL_OPTED_OUT"] = "該插件已對此角色軟停用 - 請先在「管理功能」中啟用它。",
    ["LOAD_FAIL_UNKNOWN"] = "無法載入該插件。",

    ["HOME_TAB"] = "首頁",
    ["SEARCH_NO_RESULTS"] = "沒有符合的設定或功能。",
    ["PROFILES_SUBTAB"] = "設定檔",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "介面與插件設定",
    ["PROFILES_SETTINGS_DESC"] = "儲存 OneWoW 的主題、語言、覆蓋層、傳送門設定和全部 QoL 開關。匯出即可分享, 也可以從其他玩家匯入。",
    ["PROFILES_NAME"] = "設定檔名稱",
    ["PROFILES_SAVE"] = "儲存設定檔",
    ["PROFILES_IMPORT_PROFILE"] = "匯入設定檔",
    ["PROFILES_IMPORT"] = "匯入",
    ["PROFILES_EMPTY"] = "還沒有設定檔。請在上方儲存一個。",
    ["PROFILES_DEFAULT_BADGE"] = "帳號預設 - 自動更新",
    ["PROFILES_ACTIVE"] = "使用中",
    ["PROFILES_UPDATED"] = "更新於: %s",
    ["PROFILES_SAVED_AT"] = "儲存於: %s",
    ["PROFILES_CORE"] = "核心",
    ["PROFILES_CORE_DETAIL"] = "核心 (%s)",
    ["PROFILES_QOL"] = "QoL (%d modules)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "匯出",
    ["PROFILES_LOAD"] = "載入",
    ["PROFILES_RESTORE_NOW"] = "立即還原",
    ["PROFILES_SELECT_ALL"] = "全選",
    ["PROFILES_DELETE_TITLE"] = "刪除設定檔",
    ["PROFILES_DELETE_MSG"] = "刪除設定檔 %s? 此動作無法復原。",
    ["PROFILES_NAME_EMPTY"] = "設定檔名稱不能為空。",
    ["PROFILES_NAME_RESERVED"] = "名稱 %s 已被保留。",
    ["PROFILES_SAVED_OK"] = "已儲存設定檔: %s",
    ["PROFILES_IMPORTED_OK"] = "已匯入設定檔: %s",
    ["PROFILES_IMPORT_FAIL"] = "匯入失敗: %s",
    ["PROFILES_EXPORT_TITLE"] = "匯出設定檔: %s",
    ["PROFILES_EXPORT_HINT"] = "全選並複製 (Ctrl+A, Ctrl+C) 以分享此設定檔:",
    ["PROFILES_EXPORT_FILE"] = "-- OneWoW 設定檔\n-- 版本: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "匯入介面與插件設定檔",
    ["PROFILES_IMPORT_HINT"] = "將匯出的設定檔資料貼到下方, 然後按匯入:",
    ["PROFILES_ERR_EMPTY"] = "輸入為空",
    ["PROFILES_ERR_PARSE"] = "讀取錯誤",
    ["PROFILES_ERR_EXEC"] = "執行錯誤",
    ["PROFILES_ERR_FORMAT"] = "格式無效",
    ["PROFILES_ERR_UNKNOWN"] = "未知錯誤",
    ["PROFILES_IMPORTED_NAME"] = "已匯入",
    ["PROFILES_IMPORTED_DEFAULT"] = "匯入的預設設定檔",
    ["PROFILES_CHAR_TITLE"] = "角色備份",
    ["PROFILES_CHAR_DESC"] = "備份角色的完整設定: 按鍵、巨集、遊戲設定、已啟用插件和全部 OneWoW 資料。匯出後可在分身還原或與他人分享。",
    ["PROFILES_CHAR_KEYBINDS"] = "按鍵",
    ["PROFILES_CHAR_ACC_MACROS"] = "帳號巨集",
    ["PROFILES_CHAR_CHAR_MACROS"] = "角色巨集",
    ["PROFILES_CHAR_GAME"] = "遊戲設定",
    ["PROFILES_CHAR_ADDON_SET"] = "插件組合",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "插件設定",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "還沒有角色設定檔。",
    ["PROFILES_CHAR_SAVED_BY"] = "儲存者 %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "按鍵 (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "帳號巨集 (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "角色巨集 (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "插件 (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "插件設定 (%d)",
    ["PROFILES_CHAR_RESTORE"] = "還原",
    ["PROFILES_CHAR_DELETE_TITLE"] = "刪除角色設定檔",
    ["PROFILES_CHAR_DELETE_MSG"] = "刪除角色設定檔 %s? 此動作無法復原。",
    ["PROFILES_CHAR_SAVED_OK"] = "已儲存角色設定檔: %s",
    ["PROFILES_CHAR_DELETED"] = "已刪除角色設定檔: %s",
    ["PROFILES_CHAR_RESTORED"] = "已還原角色設定檔: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "需要重新載入介面才能套用變更。",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "需要重新載入",
    ["PROFILES_CHAR_RELOAD_MSG"] = "需要重新載入介面才能套用還原的設定。現在重新載入?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "立即重新載入",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "還原設定檔: %s",
    ["PROFILES_CHAR_SELECT"] = "選擇要還原的內容:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "全選並複製 (Ctrl+A, Ctrl+C) 以分享此設定檔:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- OneWoW 角色設定檔\n-- 版本: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "匯入角色設定檔",
    ["PROFILES_CHAR_IMPORTED"] = "已匯入角色設定檔: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "已達巨集上限, 已略過: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "缺少設定檔名稱",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d 個按鍵",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d 個帳號巨集",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d 個角色巨集",
    ["PROFILES_CHAR_N_GAME"] = "%d 項遊戲設定",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d 項插件組合變更",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d 項插件設定",
    ["MANAGE_FEATURES_SUBTAB"] = "管理功能",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "角色與分身",
    ["ROLES_ALTS_TITLE"] = "角色與分身",
    ["ROLES_ALTS_DESC"] = "建立角色群組（如工匠或主力），分配角色並管理 OneWoW 追蹤的角色。群組可讓提示僅顯示你關心的小號資料。",
    ["ROLES_ALTS_NEED_AT"] = "角色與分身需要 OneWoW AltTracker。",
    ["ROLES_ALTS_INSTALL"] = "安裝",
    ["ROLES_SECTION"] = "群組",
    ["ROLES_SECTION_DESC"] = "將角色歸入命名群組。一個角色可屬於多個群組。支援小號範圍的提示可使用這些群組。",
    ["ROLE_PRIORITY_DESC"] = "在「管理功能」中，每項功能都以清單中第一個設定該功能的群組為準。角色的個別設定優先於群組設定。",
    ["ROLE_MOVE_UP"] = "將群組上移",
    ["ROLE_MOVE_DOWN"] = "將群組下移",
    ["ROLES_NEW_BTN"] = "+ 新增群組",
    ["ROLES_NONE"] = "尚無群組。建立一個開始吧。",
    ["ROLES_MEMBER_COUNT"] = "%d 個角色",
    ["ROLES_ASSIGN_BTN"] = "分配",
    ["ROLES_NEW_TITLE"] = "新增群組",
    ["ROLES_RENAME_TITLE"] = "重新命名群組",
    ["ROLES_NAME_LABEL"] = "群組名稱",
    ["ROLES_DELETE_CONFIRM"] = "刪除群組「%s」？角色資料保留，僅移除群組歸類。",
    ["ROLES_ASSIGN_NONE"] = "找不到角色。",
    ["CHAR_LIST_TITLE"] = "角色清單",
    ["CHAR_LIST_DESC"] = "選擇在 OneWoW 各處的角色選擇清單中顯示哪些資訊。角色名稱一律顯示，若有同名角色，還會顯示伺服器。公會成員只會出現在可選擇其他玩家的清單中。",
    ["CHAR_LIST_GUILD"] = "包含公會成員",
    ["CHAR_LIST_COLOR"] = "在清單中使用職業顏色",
    ["CHAR_LIST_REALM"] = "顯示伺服器",
    ["CHAR_LIST_LEVEL"] = "顯示等級",
    ["CHAR_LIST_RANK"] = "顯示公會會階",
    ["CHARS_SECTION"] = "角色",
    ["CHARS_SECTION_DESC"] = "OneWoW 有資料的所有角色。選擇已在遊戲中刪除或重新命名的角色，從所有 OneWoW 資料庫中移除。移除後將重新載入介面。",
    ["CHARS_NEED_ALTTRACKER"] = "載入 AltTracker 以檢視和管理角色。",
    ["CHARS_REMOVE_BTN"] = "移除所選",
    ["CHARS_COUNT"] = "在所有資料庫中找到 %d 個角色",
    ["CHARS_NONE"] = "任何資料庫中均未找到角色。",
    ["CHARS_ROLES_LABEL"] = "群組：",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "確認移除",
    ["CHARS_REMOVE_CONFIRM"] = "從所有 OneWoW 資料庫中永久刪除 %d 個角色？\n\n|cFFFF6666%s|r\n\n此動作無法復原。將重新載入介面。",
    ["CHARS_REMOVE_NONE_SELECTED"] = "未選擇角色。",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "角色群組、提示小號篩選以及從 OneWoW 資料庫移除已刪角色，均在設定 / %s 中管理。",
    ["SETTINGS_ROLES_ALTS_BTN"] = "開啟角色與分身",
    ["HOME_STANDALONE_ADDONS"] = "獨立插件",
    ["HOME_STATUS_NOT_FOUND"] = "未找到",
    ["PLACEHOLDER_ENABLE_POINTER"] = "啟用位置",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "此檢視整合了來自多個插件的資料。在管理功能中啟用下方任一資料來源即可查看物品。",
    ["HOME_MINIMAP_PLACEHOLDER"] = "即將推出",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "點擊切換 OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "已載入 %d 個模組",
    ["MINIMAP_RIGHT_CLICK"] = "右鍵點擊查看選項",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "按 Ctrl+C 複製",
    ["COPYPASTE_HINT_COPY_MAC"] = "按 Cmd+C 複製",

    ["WIZARD_TITLE"] = "歡迎使用 OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "套用於：",
    ["MANAGE_SCOPE_ALL"] = "所有角色",
    ["MANAGE_INHERIT"] = "重設個別設定",
    ["MANAGE_CUSTOMIZED"] = "已自訂",
    ["MANAGE_ROLE_PREFIX"] = "群組：%s",
    ["MANAGE_OFFLINE_HINT"] = "儲存的設定將於下次登入時生效。在 WoW 中停用的插件必須在插件清單中啟用。",
    ["MANAGE_SCOPE_HELP"] = "角色優先繼承群組設定，其次繼承「所有角色」的設定。選擇「重設個別設定」後，套用變更時就會還原繼承的設定。",
    ["MANAGE_RESET_PENDING"] = "套用變更時將重設個別設定。",
    ["MANAGE_ROLE_MISSING"] = "此群組已刪除。請選擇其他目標。",
    ["MANAGE_CURRENT"] = "%s（目前）",
    ["MANAGE_KEEP_EDITS"] = "要只將尚未儲存的變更帶到新選取的目標，還是捨棄這些變更？",
    ["MANAGE_ROLE_HINT"] = "此群組的設定優先於「所有角色」的設定，但優先順序較高的群組和角色的個別設定仍然優先。變更將於下次登入時生效。",
    ["MANAGE_ACCOUNT_HINT"] = "這些是所有角色的預設值。群組和角色的個別設定都會保留。",
    ["WIZARD_HERO_TITLE"] = "建立你的 OneWoW 配置",
    ["WIZARD_HERO_SUBTITLE"] = "選擇你真正使用的插件。OneWoW 會管理配套的資料模組。",
    ["WIZARD_HERO_DESC"] = "從預設開始，然後微調每張功能卡片。未勾選的插件在重載後會完全停用，因此不會佔用記憶體、CPU 或 SavedVariables。",
    ["WIZARD_HERO_CALLOUT"] = "智慧配置精靈",
    ["WIZARD_PRESET_MINIMAL"] = "精簡",
    ["WIZARD_PRESET_MANUAL"] = "手動",
    ["WIZARD_APPLY_TOOLTIP"] = "套用而不重載。重新啟用一個軟停用的功能會立即載入它。未勾選的功能將在你下次重載或登入時停止載入。",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "請使用「套用並重載」：重新啟用在 WoW 插件列表中被停用的插件需要重載。",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "沒有待套用的變更。",
    ["WIZARD_APPLY_RELOAD"] = "套用並重載",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "將變更寫入 WoW 的插件列表並立即重載。用它來在 WoW 列表中完全停用某功能，或重新啟用在那裡被停用的功能。",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "無需重載。使用「套用」或每列的「載入插件」按鈕進行軟啟用/停用。",
    ["WIZARD_LOAD_ADDON"] = "載入插件",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "立即載入此功能，無需重載。",
    ["WIZARD_LOAD_DATA_ADDONS"] = "載入資料插件",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "立即載入此功能及其選取的資料插件，無需重載。",
    ["WIZARD_DONT_SHOW_AGAIN"] = "不再顯示",
    ["WIZARD_GROUP_FEATURES"] = "核心功能",
    ["WIZARD_SUMMARY_SELECTED"] = "已選插件",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "資料模組",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "目前資料片與上一資料片的任務資料庫與完成追蹤。",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "經典版到巨龍崛起的任務資料。瀏覽舊資料片、搜尋全部任務或查看任務獎勵時才會載入。",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "NPC、商店、遭遇以及物品搜尋中的出售資訊。",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "物品搜尋、日誌掉落、商人和配方所用的物品名稱與識別資訊。",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "此資料片的地點、NPC、任務、物品與地圖釘。開啟 Catalog 分頁會載入這些資料。取消主題可略過。",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "尚未歸入資料片的 Catalog 列。知道所屬資料片後會移過去。",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "關閉任務封存",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "在 Catalog 中:\n• 任務分頁、搜尋和物品搜尋獎勵會缺少經典版到巨龍崛起的任務\n\n目前資料片與上一資料片仍由任務資料包提供。",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "停用 Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Catalog 本身：\n• 所有 Catalog 分頁皆為空\n• 不會載入任何資料片、其他或專業技能資料\n\n其他地方：\n• ESC 與 AFK 區域卡片沒有區域或地城資料\n• 物品提示不再顯示掉落、商人、任務或配方來源\n• QoL 專業技能面板沒有 Catalog 配方資料\n• 購物清單的製作偵測、製作訂單與配方選擇為空\n• AltTracker 的專業技能地點與配方知識受限\n\n若本階段已經載入 Catalog，請使用套用並重新載入以從記憶體移除。",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "關閉物品資料庫",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "在 Catalog 中:\n• 物品搜尋名稱和物品列會變少\n• 日誌掉落、商人庫存和配方列在即時填入前沒有附帶的物品名稱\n\n其他位置:\n• QoL 物品追蹤以及其他用物品識別的介面會等待即時物品名稱",
    ["WIZARD_SUMMARY_RELOAD"] = "重載狀態",
    ["WIZARD_SUMMARY_PENDING"] = "待處理變更",
    ["WIZARD_RELOAD_TEXT"] = "功能選擇已儲存。重載介面以套用？",
    ["WIZARD_RELOAD_NOW"] = "立即重載",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "跨角色儀表板，用於進度、金幣、專業、銀行、拍賣和副本鎖定。",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "整個套件的資料庫：地城導覽、NPC、專業技能、任務、物品來源、收藏品和住宅。其他 OneWoW 視窗也會使用這些資料。",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "為角色、玩家、NPC、區域、物品和 OneWay Pins 記筆記。",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "世界地圖與小地圖上的自訂地標。關閉後隱藏分頁、圖示與新增選單。已儲存的圖釘仍在。",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "建立自訂追蹤列表、攻略、每日、每週和待辦事項。",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "功能包：自動拾取、自動修理、座標、坐騎、面板和介面開關。",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "統一的背包、銀行和公會銀行介面，帶分類、排序和匯入。",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "購物和製作材料清單，可感知專業和分身物品欄。",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "自動在你的角色與戰隊銀行之間轉移金幣和物品。",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "帶選擇性收取、通訊錄與分身貨運的郵箱替換。",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "開發者工具，用於框架檢查、事件、錯誤、全域變數和圖集瀏覽。",

    ["HOME_COMMAND_OPTIONS"] = "指令選項",
    ["HOME_SUMMARY_FORMAT"] = "已載入 %d 個插件 | %d 個需要注意",
    ["HOME_SUMMARY_FORMAT_ONE"] = "已載入 %d 個插件 | %d 個需要注意",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s 已啟用但尚未載入。請在「管理功能」中載入。",
    ["HOME_ATTENTION_RELOAD"] = "%s 已啟用。你有尚未套用的變更，需要重新載入介面。",
    ["HOME_ATTENTION_DIMINISHED"] = "%s 在缺少 %s 的情況下執行。部分功能受限 - 請查看「管理功能」。",
    ["HOME_ATTENTION_BROKEN"] = "%s 無法載入：%s",
    ["HOME_ATTENTION_DISMISS"] = "忽略",
    ["HOME_NOT_INSTALLED"] = "未安裝",
    ["FEATURE_GET_MISSING"] = "%s 尚未安裝。複製 CurseForge 連結，安裝後重新載入介面。",
    ["FEATURE_GET_PACK_MISSING"] = "%s 尚未安裝。它隨 %s 一起提供。複製 CurseForge 連結，安裝後重新載入介面。",
    ["FEATURE_GET_DISABLED"] = "%s 已安裝但已關閉。啟用後即可使用。",
    ["FEATURE_GET_HARD_DISABLED"] = "%s 在插件列表中已停用。啟用後重新載入介面。也可以複製 CurseForge 連結重新安裝。",
    ["FEATURE_GET_NOT_LOADED"] = "%s 已啟用但尚未載入。立即載入。",
    ["FEATURE_GET_LOAD_FAILED"] = "%s 無法載入：%s",
    ["FEATURE_GET_LINKS"] = "連結",
    ["FEATURE_GET_COPY"] = "複製",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "尚無連結",
    ["FEATURE_GET_RELOAD_HINT"] = "複製下面的連結，安裝插件，然後重新載入介面。",
    ["HOME_WHATS_NEW"] = "更新內容",
    ["WHATS_NEW_TITLE"] = "更新內容 - %s",
    ["WHATS_NEW_DONT_SHOW"] = "有插件更新前不再顯示",
    ["WHATS_NEW_NO_NOTES"] = "此版本沒有更新說明。",
    ["WHATS_NEW_UPDATED"] = "已更新",
    ["WHATS_NEW_FOOTER"] = "上方清單是此插件的全部變更。發行說明按鈕會開啟 wiki 上的副本。",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "發行說明",
    ["WHATS_NEW_H_HOME_BODY"] = "首頁的「需要注意」只列出真正的問題（版本不符、載入失敗、缺少資料包），不會把你主動關閉的功能算進去。非重要項目可以忽略。",
    ["WHATS_NEW_H_SLASH_TITLE"] = "斜線指令",
    ["WHATS_NEW_H_SLASH_BODY"] = "部分聊天指令已更改。如果巨集裡還在用舊指令，請改掉。背包列為 /1wbb。複製文字為 /1wcopytext 或 /1wct。",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "主介面搜尋",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "在 OneWoW 標題列搜尋框輸入，即可跳到對應設定、功能或視窗。簡短問句也可以，試試 popup pins。",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "設定",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "開/關控制改為顯示目前狀態的單一按鈕（柔和綠色開，暗淡關並帶紅色文字）。列配置為左側標題與說明、右側開/關 - 用於背包、QoL 功能、滑鼠提示等。",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - 傳送門",
    ["WHATS_NEW_H_PORTALS_BODY"] = "ESC 傳送門保留第1賽季彈出選單，並新增可顯示或隱藏的第2賽季列。包含至暗之夜賽季2地城傳送。未學會的傳送門可以變暗顯示，可在設定中或選單開啟時調整 ESC 圖示大小。",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - 滑鼠提示",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "物品追蹤的如何取得不再列出隱藏或內部任務，這些行上也不再顯示任務或成就ID。如果目錄已開啟但該資料不在記憶體中，會顯示目錄資料未載入。",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "商業技能配方已更新到艾澤拉斯至至暗之夜（更新檔 12.1），包含材料、技能等級，以及我們知道時的學習來源。名稱跟隨遊戲語言。有 Storage 時，擁有/需要數量、手頭和已有材料仍然可用。",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "任務隨你開啟的資料片一起載入。從艾澤拉斯到至暗之夜（更新檔 12.1）已填入我們現有的座標和文字。開啟任務、切換資料片或完成篩選、與任務給予者對話以及回報任務領獎不再卡住。點擊給予者或交還者姓名，可在 Catalog NPC 中開啟該人物。你接取而我們未隨附的任務會被儲存。",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "商人分頁會在你拜訪之前列出從經典舊世到至暗之夜的商店。名稱、地區和物品名稱會在你查看時填入，一般商店物品會顯示金幣價格。房屋、補給官、PvP、公會和探究商店會附帶類型。打開商人仍會補齊其餘資訊。可依資料片、地區、貨幣或類型篩選。",
    ["WHATS_NEW_H_MAIL_BODY"] = "在郵箱處，WoW UI / One UI 可切換到預設魔獸郵箱再切回來，無需關閉郵件。WoW UI 下不會自動收取，也不會自動執行寄件計畫。/1wmail 或小地圖可回到 One UI。",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "自動坐騎",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "自動坐騎會在戰鬥及其他光環受限情況下暫停，無需掃描保密增益即可偵測潛行，並在光環資料受限時不再出錯。玩家坐騎的滑鼠提示使用同樣的保護。",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Journal 掉落與冒險指南一致。世界卡片分別列出世界首領與世界稀有及其掉落，並包含該資料片的探索與冒險者成就。副本類型也列出區域與主城。世界總覽仍是完整清單；稀有、首領或成就上的圖釘在知道區域時會開啟該地的卡片。各資料片的主城與戶外區域都隨 Journal 提供。卡片顯示首領、稀有、物品與成就數量。多個稀有都會掉落的物品會分別列在每個稀有下。已對應首領或稀有的額外掉落會歸到該條目，其餘仍在普通戰利品。來源圖示標出冒險指南或 OneWoW 資料。已載入 AllTheThings 時，Journal 會顯示已偵測到 ATT，並可加入其即時資料。探究仍在地心之戰與至暗之夜，並保留豐碩篩選。開啟 Journal 與卡片不再卡住。",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "在背包設定 >> 一般中，可以分別取代背包、銀行（個人與戰隊一起）和公會銀行。用 #disenchantable (#de) 尋找可分解物品，用 #midnights1 / #midnights2 尋找至暗之夜賽季1與賽季2裝備。",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - 製造訂單",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "你提供會顯示你已經有的材料。勾選只顯示我還缺的材料即可隱藏它們。金幣欄可以僅顯示金幣。將滑鼠懸停在一列上可查看銀幣和銅幣。該選項在欄下面。",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - 圖示瀏覽器",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "QoL 功能現已包含圖示瀏覽器。選擇巨集、銀行分頁、公會銀行分頁、裝備設定或塑形套裝圖示時可搜尋並篩選。",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "進度團隊依團隊進度和冒險指南計算首領。浪縛岩窟包含每週世界擊殺。傳奇鑰石欄使用本賽季地圖，因此不必對照英文名稱也能顯示最佳紀錄。",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "在較舊的地城或團隊副本中開始首領戰鬥不會再報錯。",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "QoL 的路徑點箭頭會選擇點擊把座標發到哪裡：暴雪地圖標記，或在該插件已啟用時發到 TomTom。TomTom 在載入之前一直顯示未偵測到。同一選擇也用於追蹤器步驟、OneWay Pins、商人、NPC 和爐石。",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "新功能 - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "儲存銀行、製作台、商人以及任何你還會再去的地標。圖釘用你自己的圖示留在世界地圖與小地圖上。打開 Notes >> OneWay Pins，或世界地圖上的 OneWoW 圖釘按鈕。右鍵自己的單位框架可在腳下插針，右鍵任何 NPC 的目標框架可釘住該 NPC。尋找地點可搜尋區域內的 NPC。在區域中顯示標記清單（預設開啟）會打開已勾選在釘選視窗中顯示的圖釘清單。沒有勾選就沒有清單。沒有筆記也能使用清單。拖曳清單可單獨儲存位置，或將滑鼠移到清單上，開啟「停靠至區域筆記」，讓清單隨釘選的區域筆記移動。小地圖圖釘動畫預設關閉。在功能管理的 Notes 下開關 OneWay Pins。地圖、點擊與大小選項在 OneWay Pins 設定面板中。可在該面板關閉地圖點擊選單。開啟時，從世界地圖新增預設為 Ctrl-右鍵。",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - 圖釘包",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "把 OneWay Pins 收進一個包。圖釘頁籤上的一列代表整組。匯入的包可像自己建立的一樣編輯：新增、刪除、重新命名和調整順序。右鍵圖釘或包可看到更多操作。關掉包後，其中圖釘會從地圖上全部隱藏。可設定包外觀，也可給單枚圖釘單獨圖示、背景和效果。可匯入或匯出包字串，也可把圖釘送進包。",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "資料庫已更新",
    ["WHATS_NEW_H_DATABASE_BODY"] = "首頁和功能管理按資料片列出 Catalog 資料，另有其他和專業。開啟資料片即可在每個 Catalog 分頁使用。開啟區域、NPC、任務或物品搜尋會載入已開啟資料片的資料。若該分頁要略過，取消資料片下的主題。",
    ["WHATS_NEW_H_ESC_TITLE"] = "ESC 選單",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC 現在只顯示角色卡片、區域卡片和傳送門。郵件、耐久度和拍賣提醒在角色卡片上：懸停查看詳情，點擊即可開啟。區域卡片保留物品提醒圖示；將滑鼠移到筆記上可查看區域筆記。如果區域目錄未載入，卡片會說明：左鍵仍會開啟該區域，右鍵載入資料包並重新整理卡片。暫離和副本提示使用同一說明。提醒欄和額外的區域筆記區塊已去掉。",
    ["WHATS_NEW_H_AFK_TITLE"] = "暫離面板",
    ["WHATS_NEW_H_AFK_BODY"] = "暫離畫面上的角色留在中間空隙，不再擋住角色、區域或資訊卡片。附魔、採礦、草藥學和剝皮週常在交回後顯示為已完成。",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - 收藏品和家園",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog 在物品搜尋旁邊新增收藏品和家園分頁。收藏品列出幻化、坐騎、寵物和玩具及收集狀態。家園列出裝飾和擁有數量。點擊商人、掉落或任務來源即可開啟對應的 Catalog 分頁。",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "目錄 - NPC",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "目錄的NPC分頁列出商店、訓練師、任務給予者、稀有和首領。遭遇卡片顯示類型、擊殺任務、相關任務、掉落和位置。點擊任務、查看掉落或位置可跳到任務、地區或地圖。",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "購物清單 - 刷取",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "購物清單現在有刷取分頁：一份帳號共用清單，依取得地點分組。商人提示與拍賣場搜尋會告訴你何時可以改買不刷。筆記收藏品的刷取意圖會在能解析物品時加入刷取清單。",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "「郵件」和「購物清單」顯示同一份貨運清單。你可以在任一處建立或編輯快速貨運和進階貨運。預設情況下，新建的快速貨運會等候你在 OneWoW 信箱中檢查。選擇「活動 >> 處理」即可寄出。",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - 小地圖按鈕收集器",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "OneWoW 小地圖列可加入 Mail、Settings 和 Portals 按鈕。在收集器設定中分別開關。已載入 Mail 時，右鍵 OneWoW 圖示也可開啟 Mail。",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "更新提示",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "附近有人使用較新的 OneWoW 時，聊天、彈出視窗和首頁「需要注意」會提醒你更新。請從 CurseForge 或 onewow.net 下載。",
    ["WHATS_NEW_H_NAV_TITLE"] = "後退與前進",
    ["WHATS_NEW_H_NAV_BODY"] = "OneWoW 標題列現在有後退與前進。會記住你這次開啟的幾個分區和分頁，以及正在看的任務、NPC 或商人。關閉視窗後紀錄會清空。",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - 拍賣",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "過期拍賣提醒只計算仍在拍賣場或郵件中等待的物品，不會把歷史上每個過期拍賣都算進去。完整掃描會在價格資料就緒後開始，而不再停在 Waiting for auction data。",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - 拍賣場價格",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "過早結束的掃描所儲存的拍賣價格已清除，包括很多物品顯示同一金幣價格的那些。開啟拍賣場再掃描一次。掃描會等到完整列表。5 分鐘後可以再開始一次。15 分鐘內會先警告你，因為拍賣場可能會忽略這次掃描。",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - 物品",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "在物品中點選背包、銀行、戰隊或公會位置，即可在 Bags 瀏覽器中開啟該庫存。銀行分頁已移除。",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - 瀏覽器",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "背包、銀行與瀏覽器使用相同的圓角 OneWoW 面板。視窗外觀設定包含瀏覽器的搜尋、頂欄與角色清單開關。瀏覽器仍以唯讀方式開啟已儲存的庫存。",
    ["WHATS_NEW_H_CATALOG_BODY"] = "你在對話框裡學到的任務獎勵之後會顯示為物品來源。來源行為空時，如果目錄已開啟但該資料不在記憶體中，會顯示目錄資料未載入。專業視窗在 Tradeskills 資料尚未載入時不會再報錯。",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "視窗文字",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "按鈕和標籤文字在視窗第一次打開時就會顯示，包括更新內容和顧客訂單，而不會在該字型用過一次之前一直空白。",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - 角色卡片",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "角色卡片可以只顯示金幣，不顯示銀幣和銅幣。選項在 ESC 選單面板設定的角色卡片下。",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - 任務自動化",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "任務自動化可以在自動接受、繳交或任務對話執行前要求 SHIFT、CTRL 或 ALT。關閉後，按住該鍵會跳過這些操作，包括繳交。",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "每筆出貨的目標下方都有其他伺服器選項。寄送不變。如果此伺服器群組之外有人無法收下整封信，取消出貨就不會寄出任何東西，活動會寫出是誰。僅戰隊物品仍會把整封信寄給此伺服器群組，並把戰隊物品寄給你在其他伺服器上的角色。",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "任務列表包含最新正式服更新加入的任務。",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "任務狀態",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "任務列表圖示只顯示最優先的一種狀態：戰隊已完成、當前角色已完成、當前角色進行中、已追蹤角色已完成、已追蹤角色進行中，或尚未開始。紅色標記表示還有其他狀態。將滑鼠移到圖示上可查看具體狀態。收藏星在右側置中。",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "任務對話",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "關閉 Catalog 後，任務對話不再報錯。",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Forever 的 Catalog 現在列出這個遊戲的區域、任務、物品、NPC 和配方。Alt Tracker 會在 Forever 上記錄角色。傳奇鑰石、宏偉寶庫等 Retail 專用欄仍只在 Retail 顯示。",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - 目前資料片",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog 只載入你所在的資料片，因此分頁開啟更快、佔用記憶體更少。在篩選中選擇資料片或全部，或在物品搜尋中輸入兩個以上字母，即可載入其餘資料片。本區域仍會列出地圖上的所有地城、團隊副本和探究。",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - 地圖標記",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins 把每個資料片的寶藏、稀有、商人、雕紋、節慶、傳送門和其他種類的地圖釘各自做成一個包。在 Pins 標籤裡打開或關閉一個包。你還沒用過的資料片包預設是關的。你自己儲存的釘不會變。拖曳標記清單即可取消停靠並儲存位置。將滑鼠移到清單上即可重新開啟「停靠至區域筆記」。",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - 至暗之夜地圖釘包",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins 現在只列出至暗之夜包。舊資料片清單不再包含。如果還需要那些釘，請匯入包字串。你自己儲存的釘不會變。",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "不必切換角色就能設定其他角色。在設定的套用對象中選擇群組或角色。你也可以調整群組優先順序並預覽角色清單。",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "為筆記、地圖標記、覆蓋層等設計圖示。你可以分別設定背景、外框和圖示的圓角、動畫與顏色。將多個圖示連結至同一個預設即可一起更新，也可以使用副本單獨編輯。圖案清單現在包含整理後的圖示資料夾。",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "搜尋",
    ["WHATS_NEW_H_SEARCH_BODY"] = "在 OneWoW 按鍵設定裡綁定搜尋, 即可隨時打開搜尋. 結果先顯示名稱, 再顯示它是什麼、在哪裡, 並分組列出. 物品結果會顯示收集狀態, 以及小號、銀行和郵件中的存放位置. 製造物品可以顯示誰能製作. 搜尋也會找到尚未擁有的寵物、玩具和塑形. 點擊結果可閱讀說明. 點擊開關、滑桿或數值即可變更. Alt-點擊仍會開啟該頁面. 輸入設定名稱, 例如顯示已停用的插件, 即可找到並更改該選項. 輸入 mount 會列出你擁有的坐騎, 輸入名稱可找到物品、NPC、任務和設定. 列表下方會顯示目前選取的結果.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "節慶紋章",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "主題 - 圖示可以使用節慶。選擇美服、歐服或亞服節日套組，開啟或關閉遊戲行事曆，並為平常日子選擇備用紋章。十二月可以顯示冬幕節，12月25日改用聖誕。",
    ["CMD_TOGGLE_ONEWOW"] = "切換 OneWoW",
    ["CMD_KEYWORD_HELP"] = "開啟搜尋關鍵字說明",
    ["CMD_OPEN_ALTTRACKER"] = "開啟 AltTracker",
    ["CMD_OPEN_NOTES"] = "開啟 Notes",
    ["CMD_OPEN_CATALOG"] = "開啟 Catalog",
    ["CMD_OPEN_TRACKERS"] = "開啟 Trackers",
    ["CMD_OPEN_BAGS"] = "開啟 Bags",
    ["CMD_BAGS_EXPORT"] = "匯出 Bags 設定",
    ["CMD_OPEN_MAIL"] = "開啟 Mail",
    ["CMD_OPEN_DD"] = "開啟 Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "手動存入",
    ["CMD_DEPOSIT_PAUSE"] = "暫停存入",
    ["CMD_OPEN_QOL"] = "開啟 QoL",
    ["CMD_OPEN_SL"] = "開啟 Shopping List",
    ["CMD_SL_ADD"] = "將物品加入使用中的列表",
    ["CMD_OPEN_DEVTOOLS"] = "開啟 DevTools",
    ["CMD_BAG_BAR"] = "切換背包列",
    ["CMD_COPY_TEXT"] = "複製游標下的文字",

    ["RESET_UI_SECTION"] = "視窗 - 重設版面",
    ["RESET_UI_DESC"] = "將 OneWoW 視窗重設為預設大小和位置。",
    ["RESET_UI_BTN"] = "重設視窗",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator 現在是 OneWoW 滑鼠提示中拍賣場價格的來源。OneWoW 已關閉重疊的 Auctionator 滑鼠提示行。用 Auctionator 掃描拍賣場以重新整理價格。此選項開啟期間，OneWoW 的完整拍賣場掃描按鈕將被隱藏。",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW 將在滑鼠提示中顯示一條 TSM 價格行。為避免資訊重複，請開啟 TSM > Settings > Tooltip Settings 並關閉「Enable TSM tooltips」，或清除你不需要的單條 TSM 滑鼠提示行。",

    ["HOME_STATUS_ALL"] = "對所有角色啟用",
    ["HOME_STATUS_SOME"] = "對部分角色啟用",
    ["HOME_STATUS_NOTLOADED"] = "已啟用，但未載入。請在「管理功能」中載入它。",
    ["HOME_STATUS_PENDING_DISABLE"] = "已啟用並載入，但下次重載時將不會載入。",
    ["HOME_STATUS_NONE"] = "對此角色停用",
    ["HOME_MANAGE_POINTER"] = "在此處啟用或停用功能",
    ["HOME_MANAGE_LINK"] = "管理功能",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "部分 OneWoW 插件已過期，與核心版本 %s 不一致。請重新下載完整的 OneWoW 套件，使所有插件保持相同版本。",
    ["HOME_VERSION_MISMATCH_NAMED"] = "已過期：%s。請重新安裝套件，使所有插件達到 %s。",
    ["HOME_REMOTE_UPDATE"] = "有較新的 OneWoW（%s）。你目前為 %s。請從 onewow.net 下載。",
    ["VERSION_CHECK_CHAT"] = "有較新的 OneWoW（%s）。請從 onewow.net 下載。",
    ["VERSION_CHECK_POPUP_TITLE"] = "OneWoW 有更新",
    ["VERSION_CHECK_POPUP_BODY"] = "有較新的 OneWoW。\n\n你目前：%s\n較新：%s\n\n請從 onewow.net 下載套件（CurseForge 或網站壓縮檔）。",
    ["VERSION_CHECK_DONT_SHOW"] = "此版本不再顯示",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "下載",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "區域資料庫",
    ["CAT_MOD_NPCDB"] = "NPC資料庫",
    ["CAT_MOD_ITEMDB"] = "物品資料庫",
    ["CAT_MOD_QUESTDB_CURRENT"] = "任務資料庫",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "任務封存資料庫",
    ["CAT_MOD_TRADESKILLDB"] = "專業技能資料庫",
    ["CAT_MOD_CATDB"] = "目錄資料",
    ["CAT_MOD_ERA_CLASSIC"] = "艾澤拉斯",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "燃燒的遠征",
    ["CAT_MOD_ERA_WOTLK"] = "巫妖王之怒",
    ["CAT_MOD_ERA_CATACLYSM"] = "浩劫與重生",
    ["CAT_MOD_ERA_MOP"] = "潘達利亞之謎",
    ["CAT_MOD_ERA_WOD"] = "德拉諾之霸",
    ["CAT_MOD_ERA_LEGION"] = "軍臨天下",
    ["CAT_MOD_ERA_BFA"] = "決戰艾澤拉斯",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "暗影之境",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "巨龍崛起",
    ["CAT_MOD_ERA_TWW"] = "地心之戰",
    ["CAT_MOD_ERA_MIDNIGHT"] = "至暗之夜",
    ["CAT_MOD_ERA_OTHER"] = "其他",
    ["CAT_MOD_TOPIC_HUBS"] = "城市與樞紐",
    ["CAT_MOD_TOPIC_ZONE"] = "地區與地城",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "剩餘遭遇",
    ["CAT_MOD_TOPIC_NPC"] = "NPC",
    ["CAT_MOD_TOPIC_QUEST"] = "任務",
    ["CAT_MOD_TOPIC_MAPPIN"] = "地圖釘",

    ["HOME_UTILITIES"] = "實用工具",
    ["HOME_SPECIAL_THANKS"] = "特別鳴謝",
    ["HOME_THANKS_NAMES"] = "MacMode、SnerkDevil、tiradox、kellzilla，以及所有的 Beta 測試者",
    ["HUB_NAV_FAVS"] = "最喜愛的",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "選擇最喜愛的頁面",
    ["SUBNAV_FAVORITE_TIP"] = "點擊將此頁面加入最喜愛的頁面或從中移除。在標籤模式下，可在最喜愛的標籤中拖曳頁面來調整順序。",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "新增筆記",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "新增坐騎資訊",
    ["UNIT_CTX_MATCH_MOUNT"] = "匹配坐騎",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "新增筆記",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "編輯筆記",
    ["UNIT_CTX_UPDATE_LOCATION"] = "更新位置",
    ["UNIT_CTX_ADD_WAYPIN"] = "新增 OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "在此新增 OneWay Pin",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "在目錄中開啟NPC",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes 未載入。",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts 未載入。",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "目標不是玩家。",
    ["UNIT_CTX_PLAYER_EXISTS"] = "玩家筆記已存在：%s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "已更新 %s 的位置 (%.1f, %.1f)，位於 %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "無法確定目前位置。",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s 未騎乘坐騎。",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "你的收藏中沒有 %s。",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "無法匹配 %s（移動形態）。",
    ["UNIT_CTX_CANNOT_FLYING"] = "飛行時無法切換坐騎。",
    ["UNIT_CTX_MATCHING_MOUNT"] = "正在匹配坐騎：%s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "坐騎資訊已加入 %s 的筆記。",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "%s 的筆記中已記錄坐騎資訊。",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "已為 %s 建立帶坐騎資訊的筆記。",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "移動形態：%s",
    ["UNIT_CTX_MOUNT_LABEL"] = "坐騎：%s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "來源：%s",
    ["UNIT_CTX_MOUNT_STATUS"] = "狀態：%s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "無法辨識%s的坐騎。",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "切換 OneWoW 視窗",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "重載介面",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "將物品標記為垃圾",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "將物品標記為受保護",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "搜尋",
    ["SEARCH_HINT_CHECK"] = "點擊開關即可更改. Alt-點擊: 顯示此選項.",
    ["SEARCH_HINT_OPEN"] = "點擊: 開啟.",
    ["SEARCH_HINT_MOUNT"] = "點擊: 召喚.",
    ["SEARCH_HINT_CATALOG"] = "點擊: Catalog.",
    ["SEARCH_HINT_QUEST"] = "點擊: 任務.",
    ["SEARCH_HINT_NPC"] = "點擊: NPC.",
    ["SEARCH_HINT_ZONE"] = "點擊: 區域.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "點擊: 成就.",
    ["SEARCH_HINT_USE"] = "點擊: 使用.",
    ["SEARCH_HINT_TOYBOX"] = "點擊: 玩具箱.",
    ["SEARCH_HINT_SPELL"] = "點擊: 法術書.",
    ["SEARCH_HINT_TITLE"] = "點擊: 頭銜.",
    ["SEARCH_HINT_BAGS"] = "點擊: 背包.",
    ["SEARCH_HINT_MAIL"] = "點擊: 郵件.",
    ["SEARCH_HINT_NOTE"] = "點擊: 筆記.",
    ["SEARCH_HINT_PIN"] = "點擊: 地圖標記.",
    ["SEARCH_HINT_TRACKER"] = "點擊: 追蹤.",
    ["SEARCH_HINT_LIST"] = "點擊: 購物清單.",
    ["SEARCH_HINT_CHARACTER"] = "點擊: 角色.",
    ["SEARCH_HINT_HOUSING"] = "點擊: 住宅.",
    ["SEARCH_HINT_MOUNTS"] = "點擊: 坐騎.",
    ["SEARCH_HINT_PETS"] = "點擊: 寵物.",
    ["SEARCH_HINT_TRANSMOG"] = "點擊: 外觀.",
    ["SEARCH_HINT_STORAGE"] = "點擊: 物品.",
    ["SEARCH_HINT_SLIDER"] = "用 - 和 + 變更。Alt-點擊: 顯示此選項。",
    ["SEARCH_HINT_DROPDOWN"] = "點擊數值進行變更。Alt-點擊: 顯示此選項。",
    ["SEARCH_KNOWN"] = "已知",
    ["SEARCH_NOT_KNOWN"] = "未知",
    ["SEARCH_ALT_COLLECTED"] = "小號已收集",
    ["SEARCH_DRAG"] = "拖曳即可移動.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "右鍵選擇搜尋列保持顯示, 變淡或隱藏.",
    ["SEARCH_IDLE_SHOW"] = "總是顯示",
    ["SEARCH_IDLE_DIM"] = "未使用 - 變淡",
    ["SEARCH_IDLE_HIDE"] = "未使用 - 隱藏",
    ["SEARCH_IDLE_PRESS"] = "按 %s 顯示",
    ["SEARCH_IDLE_PRESS_TWO"] = "按 %s 或 %s 顯示",
    ["SEARCH_IDLE_UNBOUND"] = "在%s中設定按鍵以顯示",
    ["SEARCH_LINE_PLACE"] = "地點",
    ["SEARCH_LINE_BOSS"] = "首領",
    ["SEARCH_LINE_ACHIEVEMENT"] = "成就",
    ["SEARCH_LINE_TOY"] = "玩具",
    ["SEARCH_LINE_PET"] = "寵物",
    ["SEARCH_LINE_SPELL"] = "法術",
    ["SEARCH_LINE_TITLE"] = "頭銜",
    ["SEARCH_LINE_BAG"] = "背包: %d",
    ["SEARCH_LINE_BANK"] = "銀行: %d",
    ["SEARCH_LINE_WARBAND"] = "戰隊銀行: %d",
    ["SEARCH_LINE_NOTE"] = "筆記",
    ["SEARCH_LINE_PIN"] = "地圖標記",
    ["SEARCH_LINE_TRACKER"] = "追蹤",
    ["SEARCH_LINE_LIST"] = "購物清單",
    ["SEARCH_LINE_CHARACTER"] = "角色",
    ["SEARCH_LINE_RECIPE"] = "配方",
    ["SEARCH_LINE_HOUSING"] = "住宅",
    ["SEARCH_LINE_MAIL"] = "郵件",
    ["SEARCH_LINE_GOLD"] = "金幣",
    ["SEARCH_LINE_VENDOR"] = "商人: %s",
    ["SEARCH_LINE_ZONE"] = "區域: %s",
    ["SEARCH_LINE_COST"] = "價格: %s",
    ["SEARCH_LINE_ILVL"] = "物品等級 %d",
    ["SEARCH_LINE_COUNT"] = "擁有 %d",
    ["SEARCH_LINE_NPC"] = "NPC",
    ["SEARCH_LINE_QUEST"] = "任務",
    ["SEARCH_LINE_TRANSMOG"] = "外觀",
    ["SEARCH_LINE_STORAGE"] = "存放",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "可由 %s 製作",
    ["SEARCH_STATE_ON"] = "開",
    ["SEARCH_STATE_OFF"] = "關",
    ["SEARCH_FILTER"] = "篩選",
    ["SEARCH_FILTER_SHOW"] = "顯示這些結果",
    ["SEARCH_FILTER_OPTIONS"] = "OneWoW 選項",
    ["SEARCH_FILTER_NPC"] = "NPC",
    ["SEARCH_FILTER_LOCATION"] = "地點",
    ["SEARCH_FILTER_ITEM"] = "物品",
    ["SEARCH_FILTER_QUEST"] = "任務",
    ["SEARCH_FILTER_MOUNT"] = "坐騎",
    ["SEARCH_FILTER_COLLECTIBLE"] = "收藏",
    ["SEARCH_FILTER_SPELL"] = "法術",
    ["SEARCH_FILTER_SAVED"] = "筆記和清單",
    ["SEARCH_FILTER_ONLY"] = "只顯示",
    ["SEARCH_FILTER_ALL"] = "全部",
    ["SEARCH_FILTER_OWNED"] = "我已擁有",
    ["SEARCH_FILTER_MISSING"] = "我還沒有",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "捷徑是搜尋的短名稱。在任何 OneWoW 搜尋框中，自訂關鍵字輸入 #name，已儲存的運算式輸入 SAVED(Name)。背包分類列在這裡，方便查看名稱。分類請在背包中修改。",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "刪除自訂關鍵字 #%s？",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "刪除已儲存運算式 %s？",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "所有類型",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "依名稱或運算式篩選",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "自訂關鍵字",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "已儲存運算式",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "檢查失效引用",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "自訂關鍵字",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "已儲存運算式",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "背包分類",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "選擇要編輯的捷徑",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "運算式",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "插入關鍵字...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "選擇內建關鍵字，插入到運算式中的游標位置。別名用於搜尋；一律插入主要名稱。",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "字母、數字、底線",
    ["SEARCH_SHORTCUTS_USED_BY"] = "用於",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "尚無引用。",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "還有 +%d 個",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d 個引用：",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "在背包中開啟",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "背包無法使用。請在功能管理中啟用。",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "沒有符合此篩選的捷徑。",
    ["CATALOG_WRITE_PROCEED"] = "仍然儲存",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "仍然刪除",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "仍然重新命名",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "使用此名稱",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "刪除「%1$s」將破壞 %2$d 處引用：",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "名稱「%1$s」仍作為舊名稱在使用。收回它會悄然改變 %2$d 處引用的含義：",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "重新命名會騰出空間並丟棄最舊的舊名稱「%1$s」，而 %2$d 處引用仍在使用它：",
    ["CATALOG_WRITE_SAFE_DELETE"] = "目前刪除「%s」不會破壞任何內容。",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "目前收回名稱「%s」不會改變任何內容。",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "目前丟棄舊名稱「%s」不會破壞任何內容。",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "若之後刪除新項目，此名稱將不再指向任何內容 - 舊的重新導向不會恢復。",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "目前未受影響，但儲存在你可以復原的狀態中：",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "在載入其中之一前不會有任何變化 - 載入後，上述文字會回來，但其指向的內容已不存在。",
    ["CATALOG_WRITE_MORE"] = "......以及另外 %d 項",
    ["CATALOG_WRITE_INCOMPLETE"] = "另有 %1$d 個插件未載入，因此此清單可能不完整：%2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "關鍵字",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "運算式",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "背包分類",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "也回應 %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "檢查引用",
    ["CATALOG_LINT_TITLE"] = "引用檢查",
    ["CATALOG_LINT_CLEAN"] = "所有引用均可解析，也未發現其他問題。",
    ["CATALOG_LINT_HEADER"] = "有 %d 處引用值得檢查：",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "發現的其他問題：",
    ["CATALOG_LINT_INCOMPLETE"] = "有 %1$d 個插件未載入，因此結果不完整：%2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "無此項目 - 拼寫錯誤，或已被刪除",
    ["CATALOG_LINT_STATUS_FORMER"] = "透過舊名稱解析",
    ["CATALOG_LINT_STATUS_EMPTY"] = "項目存在但沒有規則",
    ["CATALOG_PRUNE_BUTTON"] = "清理舊名稱",
    ["CATALOG_PRUNE_TITLE"] = "清理舊名稱",
    ["CATALOG_PRUNE_NONE"] = "每個舊名稱仍被引用。無需清理。",
    ["CATALOG_PRUNE_BLOCKED"] = "無法安全檢查：以下插件擁有自己的運算式但未載入 - %s。請載入它們，或使用 /1wsc prune apply force。",
    ["CATALOG_PRUNE_HEADER"] = "有 %d 個舊名稱未被任何內容引用，可以刪除：",
    ["CATALOG_PRUNE_TAIL"] = "舊名稱的存在只是為了讓較早的文字仍能解析。刪除一個會釋放該項目的一個欄位；此後使用該名稱撰寫的內容將不再匹配。",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - %2$s 的舊名稱",
    ["CATALOG_PRUNE_CONFIRM"] = "清理",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "物品提醒",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "全部!",
    ["STATUSCARD_NOTES_HERE"] = "此處筆記",
    ["STATUSCARD_SOURCE_EMPTY"] = "此處沒有",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "點擊開啟%s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "還有 %d 件",
    ["STATUSCARD_CACHE_AVAILABLE"] = "寶箱可領取",
    ["STATUSCARD_NO_GUILD"] = "無公會",
    ["STATUSCARD_NO_COLLECTIONS"] = "此地沒有收藏品",
    ["STATUSCARD_RARES_FORMAT"] = "%d 個稀有",
    ["STATUSCARD_COLLECTED_FORMAT"] = "已收集 %d/%d",
    ["STATUSCARD_MISSING_FORMAT"] = "缺少 %d",
    ["STATUSCARD_TMOGS_FORMAT"] = "塑形: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "坐騎: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "寵物: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "玩具: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "配方: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "住宅: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "任務: %d/%d",
    ["STATUSCARD_CITY"] = "城市",
    ["STATUSCARD_INSTANCE"] = "副本",
    ["STATUSCARD_CLICK_CHARACTER"] = "點擊開啟角色視窗",
    ["STATUSCARD_CLICK_CATALOG"] = "點擊在目錄中開啟此區域",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "區域目錄未載入",
    ["CATALOG_NOT_ENABLED"] = "目錄未啟用",
    ["CATALOG_NOT_LOADED"] = "目錄資料未載入",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "右鍵立即載入",
    ["STATUSCARD_ZONE_NOTES"] = "區域筆記",
    ["STATUSCARD_ZONE_TODOS"] = "任務:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "新增筆記",
    ["STATUSCARD_NO_ZONE_NOTES"] = "此區域沒有筆記",
    ["STATUSCARD_NO_NOTES"] = "沒有筆記",
    ["STATUSCARD_AFK_TIME"] = "暫離：%s",
    ["STATUSCARD_ALERTS"] = "提醒",
    ["STATUSCARD_NO_ALERTS"] = "目前沒有提示",
    ["STATUSCARD_MAIL_WAITING"] = "有郵件待取",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d 個拍賣即將到期",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d 個已過期拍賣",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "拍賣金幣待取: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "%d 個分身有郵件",
    ["STATUSCARD_NO_MAIL"] = "沒有未讀郵件",
    ["STATUSCARD_DURABILITY_FORMAT"] = "已裝備耐久度：%d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "耐久度偏低（%d%%）",
    ["STATUSCARD_WEEKLY_RESET"] = "每週重置",
    ["STATUSCARD_DAILY_RESET"] = "每日重置",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "尚未接受",
    ["STATUSCARD_RESTED"] = "休息經驗值",
    ["STATUSCARD_FULLY_RESTED"] = "已滿",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "商人不只賣東西，還能修理。",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "把爐石綁在你常去的旅店。",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "郵件會在信箱裡留 30 天。",
    ["STATUSCARD_TIP_BANK_GEAR"] = "背包會裝滿 - 把不用的裝備存進銀行。",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "WoW 預設",
    ["GUI_EDIT_BOX"] = "編輯框",
    ["GUI_TOGGLE_ON"] = "開",
    ["GUI_TOGGLE_OFF"] = "關",
    ["KW_CAT_GRAMMAR"] = "語法與運算子",
    ["KW_CAT_BIND"] = "綁定",
    ["KW_CAT_GEAR"] = "裝備",
    ["KW_CAT_WEAPON"] = "武器",
    ["KW_CAT_SLOT"] = "裝備欄",
    ["KW_CAT_CLASS"] = "職業 / 專精",
    ["KW_CAT_STAT"] = "屬性",
    ["KW_CAT_SOCKET"] = "插槽 / 寶石",
    ["KW_CAT_CONSUM"] = "消耗品",
    ["KW_CAT_PROF"] = "專業 / 配方",
    ["KW_CAT_COLLECT"] = "收藏品 (玩具 / 坐騎 / 寵物)",
    ["KW_CAT_TRANSMOG"] = "塑形 / 催化器",
    ["KW_CAT_UPGRADE"] = "升級",
    ["KW_CAT_STATE"] = "物品狀態",
    ["KW_CAT_CONTEXT"] = "物品來源",
    ["KW_HELP_WINDOW_TITLE"] = "搜尋關鍵字與語法",
    ["KW_HELP_FOOTER"] = "點一下任一關鍵字即可插入搜尋框。用 & | ! (or and / or / not) 組合。",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "篩選關鍵字 (例如 mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "搜尋說明",
    ["KW_HELP_BUTTON_DESC"] = "依物品名稱或 #keywords 搜尋。用 & | ! (or and / or / not) 組合。id= 是物品 ID; 純數字符合 ilvl。點一下可開啟關鍵字標籤。",
    ["KW_HELP_SEARCH_DESC"] = "依物品名稱或 #keywords 搜尋。用 & | ! (or and / or / not) 組合。id= 是物品 ID; 純數字符合 ilvl。用 ? 按鈕開啟關鍵字標籤。",
    ["KW_GRAMMAR_AND"] = "兩個條件都必須相符 (預設)。",
    ["KW_GRAMMAR_OR"] = "任一條件相符即可。",
    ["KW_GRAMMAR_NOT"] = "否定一個條件。",
    ["KW_GRAMMAR_GROUP"] = "用括號把詞分組。",
    ["KW_GRAMMAR_RARE"] = "符合所有精良品質物品。",
    ["KW_GRAMMAR_BOUND"] = "符合靈魂綁定或戰隊綁定的物品。",
    ["KW_GRAMMAR_MIX"] = "混用 OR 和 AND 的範例。",
    ["KW_GRAMMAR_ILVL"] = "數值屬性比較與範圍。",
    ["KW_GRAMMAR_PRICE"] = "金/銀/銅數值: 50g, 10s 5c, 或原始銅幣。",
    ["KW_GRAMMAR_NAME"] = "依物品名稱做'包含'相符 (直接輸入文字也一樣)。",
    ["KW_GRAMMAR_COMPLEX"] = "複雜範例: 物品等級 600 以上且非靈魂綁定的史詩物品。",
    ["VERSION_NEARBY_LINE"] = "附近: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "小隊",
    ["VERSION_NEARBY_RAID"] = "團隊",
    ["VERSION_NEARBY_INSTANCE"] = "副本",
    ["VERSION_NEARBY_GUILD"] = "公會",
    ["VERSION_NEARBY_YELL"] = "大喊範圍",
    ["VERSION_NEARBY_WHISPER"] = "密語",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "已偵測到 Pawn - 升級偵測使用 %s 模式。",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "找不到 Pawn - 升級偵測已改為物品等級模式。",
    ["LOCALE_REPORT_TITLE"] = "OneWoW 語言",
    ["LOCALE_REPORT_NONE"] = "(無)",
    ["LOCALE_REPORT_ACTIVE"] = "目前語言: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "支援: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d 個鍵 [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "沒有 shared/scope 衝突。",
    ["LOCALE_REPORT_COLLISIONS"] = "%d 個 shared/scope 衝突:",
    ["LOCALE_REPORT_DEFINES"] = "%s 定義了 shared 鍵 %s",
    ["LOCALE_REPORT_UNKNOWN"] = "未知語言 (不在 SUPPORTED 中): ",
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
    ["KW_HELP_ALIASES"] = "別名: %s",
    ["KW_HELP_CLICK_INSERT"] = "點一下即可插入搜尋框。",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00已載入|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " 匯出 - 記錄 %s, %d 個事件",
    ["TRACE_DUMP_EMPTY"] = "  (沒有事件 - 先 /1wtrace on, 再 /reload 以記錄啟動過程)",
    ["TRACE_ENABLED"] = ": |cFF00FF00已啟用|r. /reload 以記錄啟動過程, 然後 /1wtrace dump",
    ["TRACE_DISABLED"] = ": 已停用. /1wtrace dump 仍可使用.",
    ["TRACE_CLEARED"] = ": 環形記錄已清空.",
    ["TRACE_USAGE"] = ": 用法: /1wtrace on | off | clear | dump  (記錄 %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (沒有滑鼠提示資料)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d 行",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === 滑鼠提示除錯 ===",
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
    ["PE_DEBUG_NEED_TARGET"] = ": 將滑鼠停在背包欄/提示物品上, 拿起一個物品, 或傳入 itemID / 物品連結",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (即時)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (快取)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (即時)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (快取)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d 個來源, 可見運算式 %d 個:",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00未載入, 因此缺少其來源:|r %s",
    ["SC_PRUNE_DONE"] = "已清理 %d 個舊名稱:",
    ["SC_PRUNE_DRY"] = "將清理 %d 個舊名稱:",
    ["SC_PRUNE_APPLY_HINT"] = "執行 |cFFFFFFFF/1wsc prune apply|r 以刪除它們.",
    ["SC_USAGE"] = "用法:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - 列出損壞、過期和沒有規則的引用",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - 列出已註冊的儲存及各自看到的運算式數量",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - 顯示哪些舊名稱已不再被引用",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - 實際刪除它們",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - 忽略未載入插件的安全檢查",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333OneWoW 除錯面板:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "將滑鼠停在寶箱/箱子提示上, 或傳入 itemID (例如 /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== 收集清單除錯 ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "此 itemID 沒有 CACHE_ENTRIES",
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
    ["PUNCH_DEBUG_EMPTY"] = "(沒有缺少 >> 提示顯示已全部收集)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "全部變更",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "這是一次重大更新。每個視窗都已重寫，程式碼已優化，每個插件只需 Core 即可執行，而且每個插件都能在 Retail 與 WoW Forever 載入。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "搜尋可找到物品、NPC、任務、坐騎、寵物、外觀與設定。物品結果會顯示你是否擁有，以及副本存放在哪裡。點擊設定結果即可變更。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "為筆記、圖釘、背包、郵件以及套件其餘部分製作圖示。儲存設計後即可重複使用。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "從你正在遊玩的角色，把功能選擇套用到每個角色、一個群組，或一個分身。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "重寫",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates 與小地圖",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates 回來了。點擊已收集的小地圖圖示可開啟該插件，再點一次即可關閉。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools 已重寫並優化。它會在 Retail 與 Forever 載入，而且可以在關閉 OneWoW 時執行。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "物品、郵件與拍賣",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "已儲存的背包與銀行會在 Bags Explorer 中開啟。Mail 給分身會顯示運送中。拍賣掃描會等待完整清單。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer 會開啟已儲存分身的背包或銀行。個人銀行、戰隊銀行與公會銀行共用同一個銀行視窗。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "貨運",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail 與 Shopping List 共用同一套快速貨運與進階貨運。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "製作與銀行",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "製作會顯示你擁有多少、需要多少，以及還缺多少。你的個人銀行會計入擁有數量。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "金幣與物品",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "金幣規則可以存入、提領，或兩者皆可，並附預覽。物品清單分為戰隊綁定、保留與存入。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "篩選與釘選",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "追蹤器可依陣營、專業技能或行事曆隱藏區塊。可從該列釘選、編輯或加入最愛。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "圖釘與筆記",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "搜尋 OneWay Pins，把圖釘清單停靠到區域筆記，並從圖釘編輯已釘選的筆記。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "這是一次重大更新。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "每個 OneWoW 視窗都已重寫。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "每個插件只需 Core 即可執行。你不再需要完整套件。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "每個插件的程式碼都已優化。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "每個插件都能在 Retail 與 WoW Forever 載入。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "本次發行加入了許多新功能。下方說明列出全部變更。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "插件視窗、清單列與列條使用共用的圓角 OneWoW 面板。私有外觀的方形框已移除。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "主介面頁面與視窗邊緣共用同一邊距。概要、設定與分割頁面都從同一位置開始。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "首頁的大型紋章就是「主題 - 圖示」中所選的那一個。變更該選擇會更新首頁。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "首頁插件卡片使用功能圖片。搜尋清除按鈕使用視窗清除圖片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "更新內容會在左側列出每個已安裝的插件。該插件會顯示其 R7 說明與本次發行的全部變更。更新單一插件會再次開啟更新內容，並停在該插件。每個插件顯示自己的版本。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "首頁顯示每個插件自己的版本。插件不再需要彼此相符，不同版本也不會列在「需要注意」之下。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "首頁上的每張插件卡片會列出該插件的指令。說明、指令與版本不再互相重疊。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "圖示資料夾重新整理後，關閉、設定、最愛以及其他視窗圖片會再次顯示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "仍使用舊金色圓形圖片的覆蓋層、首頁收藏與物品提醒圖示，現在改用替換圖組。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "搜尋可找到更多設定，包括小地圖按鈕收集器上的「顯示已停用的插件」。輸入選項名稱，即可從結果變更。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "主介面搜尋可找到 Catalog 的 NPC、物品、任務、配方、寵物、玩具、坐騎與外觀，包括你尚未擁有的。物品結果會顯示收集狀態，以及副本存放在此角色、分身、銀行、郵件或戰隊銀行的位置。製作物品或配方可以標出誰能製作，例如 Valmark - 裁縫。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "主介面搜尋與浮動搜尋列會先顯示結果名稱，再顯示它是什麼、在哪裡。結果會分組，清單下方有詳細列。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "點擊搜尋結果可閱讀其說明。點擊該列上的開關、滑桿或數值即可變更。Alt-點擊仍會開啟該頁面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "搜尋可找到顯示選項、滑鼠提示與覆蓋層功能、Bags、Mail、Direct Deposit、Notes、Trackers、Shopping List，以及更多 QoL 設定，其中許多可從結果變更。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "浮動搜尋列預設顯示在畫面頂端中央。拖曳即可移動，或右鍵點擊紋章使其變淡或隱藏。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "設定結果使用替換後的金色圓形齒輪圖片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "最喜愛的頁面不再佔用獨立一列。在第一個下拉選單選擇「最喜愛的」，再在第二個選擇頁面。在標籤模式下，於設定之後開啟「最喜愛的」。把頁面拖到那裡即可重新排序。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "OneWoW 小地圖按鈕的右鍵選單會留在畫面上，即使靠近角落也一樣。表格標題選單與子選單也是如此。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "顯示中的導覽方式會在視窗頂端於下拉選單與標籤之間切換。標籤會均分每一列的寬度。此選擇會被記住。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "分區選單只列出已載入的插件。未載入插件的最喜愛項目仍會保存，並在該插件載入後重新出現。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "右鍵選單使用與 OneWoW 其餘部分相同的主題彈出視窗。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "用來開啟或關閉某項功能的設定，現在使用相同的開 / 關開關。篩選與清單選擇仍使用核取方塊。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "在管理功能中，可從任一角色使用「套用於」，為所有角色、一個群組或一個分身設定預設。離線變更會在登入時生效。重設個別設定會讓角色或群組回到繼承的選擇。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "在角色與分身中，可依優先順序排列群組並預覽角色清單。可選擇職業顏色、伺服器、等級與公會會階。公會成員可以出現在 Mail 中，但不會成為你設定的目標。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "滑桿現在會跟隨左右拖曳，並對齊自己的增量。上下移動滑鼠不再讓數值跳動。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "設定會在左側列出頁面。你選的頁面會在右側開啟。Notes、AltTracker、Catalog 與 Trackers 安裝後會出現在那裡。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "左側設定清單窄了四分之一，旁邊的頁面因此有更多空間。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "字型大小現在可以雙向調整。按鈕、下拉選單、開關、搜尋欄、金幣金額、標題與清單列會跟著放大或縮小，搜尋標籤也會留在欄位內。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Catalog、Notes、設定與 QoL 清單共用同一種列。圖示位於同一位置。物品搜尋、Notes 與其中大多數清單是兩行。任務是三行。路徑點選項在設定中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "團隊副本與寶庫的進度列可以再次開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "面板、卡片、提示與搜尋左側不再有色條。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "拖曳字型大小時不會重建頁面。放開滑桿後才套用新大小，範圍從 -10 到 +32。零仍標在軌道上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "在顯示中，語言、導覽方式與小地圖按鈕會堆疊在主題旁邊。字型與貨幣並排，重設視窗橫跨底部。標題與說明靠左對齊，下拉選單會顯示你的選擇，不再另加第二個標籤。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "數值顯示開關在點擊時會移動。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "韓文、中文與俄文會在語言清單中顯示各自的名稱。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "切換語言後，面板、選單、按鈕與搜尋會顯示該語言的文字。不含這些文字的字型會改用包含它們的字型。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "柔和投影會跟隨視窗、選單與面板調整大小時的圓角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "顯示在「主題 - 顏色」下方有投影開關。關閉後會移除視窗、選單、面板與滑桿的投影。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "下拉選單使用與後退、前進相同的箭頭，較小且指向下方。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "主介面搜尋篩選使用同一個箭頭，其篩選清單會在共用選單中開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "角色與分身面板會隨文字增高，該文字也會使用每個面板的完整寬度。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "角色與分身會要求你安裝或啟用 AltTracker。啟用也會開啟 AltTracker 的資料插件。在它執行之前，群組與角色會保持關閉。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "角色與群組各自以兩欄列出。群組會顯示分配給它的角色。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "視窗調整大小的握把會跟隨圓角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "最喜愛的標籤使用與主介面其餘部分相同的按鈕。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "搜尋捷徑會說明該輸入什麼，其清單與編輯器使用共用面板。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "設定頁面從同一位置開始。設定檔對設定檔與角色備份使用相同面板。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "管理功能使用相同面板。每項功能保留其圖示、名稱、說明與開關。其子插件放在小氣泡中，一列三個，欄距均勻。獨立插件一列兩個。資料片開啟時，其卡片有箭頭可打開主題開關。將滑鼠移到功能或子插件上會顯示它的作用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "開啟管理功能不再讓遊戲卡住。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "套用並重載使用目前的重載。立即重載，以及重新載入使用者介面按鍵，都會重載介面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "主介面搜尋框、小地圖選單、狀態卡片與提示使用共用面板。介面測試面板可以顯示提示與副本提示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "字型大小為 +4 或更高時，彈出視窗會顯示 1W 而不是 OneWoW。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "確認對話框把標題放在標題列，刪除使用危險按鈕。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "彈出視窗可以拖曳標題列來移動。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "捲軸位於面板旁邊，而不是視窗邊緣。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "視窗標題列左側顯示 OneWoW 圖示與名稱，中央顯示頁面名稱，右側是關閉。較窄的視窗會把名稱縮成 1W。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "標題列紋章稍大一些。細標題列仍使用較小的紋章。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "那些標題列上的關閉使用 X。黑色 OneWoW 圖示使用紋章。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "主題 - 圖示是下拉選單：中立、部落 1 與 2、聯盟 1 與 2、銀色 1 與 2、黑色 1 與 2，以及節慶。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "節慶可讓你選擇美服、歐服或亞服節日，開啟或關閉遊戲行事曆，並從同一份下拉清單選擇備用紋章。冬幕節可顯示到十二月，聖誕則用於 12 月 25 日。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "搜尋篩選按鈕使用篩選圖片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "開啟的最愛使用填滿的星星，並以主題強調色上色。關閉的使用空心星星，並保持暗淡。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "標題列位於視窗頂端，主視窗與對話框都是如此。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "顯示捲軸時，頁面仍保持相同寬度。捲軸位於右緣，頁面更靠近視窗底部。長清單也是如此。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "設定面板現在兩側留下相等空間，包括 Direct Deposit 的三個分頁。Catalog 與 Trackers 設定會隨你調整視窗大小而貼合。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "捲軸底部有更多內容時，小向下箭頭會彈跳。隱藏捲軸時它仍留在同一位置，到達底部後消失。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "主介面搜尋位於主視窗標題列，在後退與前進左側。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "後退與前進使用新箭頭。它們會像關閉一樣跟隨主題，無法使用的按鈕會保持暗淡。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "細標題列會把後退、前進，以及釘選筆記的收合按鈕，與關閉一起縮小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "在細模式下，標題列背景現在會跟隨視窗的圓角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "把標題列設為無，並用紋章旁的選單使用隱藏的按鈕。右鍵點擊紋章可變更標題列或關閉視窗。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "搜尋結果會開在你輸入的那一列。浮動列會帶著自己的清單，主介面列也保留自己的清單。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "點擊搜尋列以外的地方會清除它。關閉主介面也會清除主介面搜尋。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "收藏品的搜尋結果會在右側顯示已收集或未收集。分身已學會的配方會顯示小號已收集。頭銜會顯示已知或未知。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "搜尋結果下方那一行先寫它是什麼，再寫它從哪裡來。來自貿易站的坐騎會顯示坐騎 - 貿易站。房屋裝飾也是如此。額外來源行仍留在懸停提示中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "搜尋說明使用問號圖示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "加入最愛會儲存整個設計，包括圖層、顏色與效果。為它命名並按 Enter。之後可在最愛清單的設計預設中找到它。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "圖片說明請選擇自訂。即使已加入圖片，問號仍會開啟指南。將滑鼠移到顏色選擇上可查看其作用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer 會開啟目前的設計。若你尚未選擇，開啟選擇器並點擊確定不再新增圖示。使用預設值會還原原始圖案，或選擇無圖示，讓清單一開始沒有圖示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "可以自訂筆記、地圖標記、疊加層與搜尋捷徑的圖示。圖示設計器保留在這些玩家自建清單，以及背包標籤、追蹤器、購物清單、郵件運送與銀行分頁上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "導覽方式、最喜愛的、首頁插件卡片與通知使用其標準圖示。顯示中的導覽方式現在只在標籤與下拉選單之間切換。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "可分別為背景、外框與圖示設定圓角、動畫與顏色。可為每一層選擇自訂顏色，或使用主題 1 或主題 2 跟隨你的主題。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "選擇連結至預設，變更預設時會更新每個已連結的圖示。選擇使用副本，讓這個圖示保持獨立。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "開啟特殊選項可變更圖釘大小，或移動物品上的覆蓋層。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "可在 Icon Designer 中編輯覆蓋層圖示、裝備升級指示與游標標記。在你變更之前，現有圖案會保持原樣。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "在設定中選擇 OneWoW 紋章。在支援的暴雪視窗中，包括巨集，可用 Icon Designer 搜尋並篩選遊戲圖示。暴雪只會儲存單一圖示，不會儲存分層設計。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "圖案清單包含整理後的圖示資料夾，例如字母、數字與紋章。紋章會顯示每個紋章，包括美服、歐服、亞服、魔獸節日以及其他紋章圖片。Bags & Items、地圖標記、任務圖示，以及其他相符清單，會同時顯示原始圖片與新資料夾圖片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "全部會顯示每一張圖片，包括遊戲圖示。分類選單以全部、最近使用、自訂與 OneWoW 開始，其餘清單依名稱排序。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "使用舊圖示資料夾的已儲存設計會保留其圖片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "仍指向舊 Media 根目錄金色圓形圖片的已儲存設計，現在會載入替換圖組。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "搜尋旁的問號會開啟關鍵字說明，並使用一般標題列與關閉按鈕。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "用 OneWoW 顏色選擇器預覽顏色。可使用色輪、輸入 RGB 或 hex 值，或選擇主題顏色。把顏色加上星號，即可與最近選擇一起重複使用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "彈出視窗使用強調色描邊。可在設定、顏色主題中關閉。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "可在 OneWoW 各處拖曳浮動視窗的標題列，包括更新內容。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "Pawn 提示，以及 Auctionator 與 TSM 通知，使用與 OneWoW 其餘部分相同的確認對話框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "更新內容與版本通知使用一般關閉按鈕關閉。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "複製對話框會用你的語言告訴你如何複製。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "搜尋結果會在共用面板中開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "提示通知使用共用面板。提示錨點已翻譯。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "點擊調整大小握把不再讓視窗跳動。拖曳時左上角會保持原位。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "拖曳 Mail、Direct Deposit 或 Shopping List 的右下角即可調整大小。每個視窗會記住自己的大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "主介面、Shopping List、Direct Deposit、Bags 與銀行視窗，只有在會超出畫面時才會縮小。有空間時會回到你偏好的大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "插件列表圖示顯示金色 OneWoW 紋章。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "主介面裡已關閉功能的預留圖使用大型中立紋章。",
    ["WHATS_NEW_C_CORE_111"] = "在主頁和管理功能中，點一下未安裝的插件可複製其 CurseForge 連結。點一下已安裝但關閉的插件可將其啟用。",
    ["WHATS_NEW_C_CORE_112"] = "取得插件視窗會顯示圖示、說明、狀態和可複製連結。",
    ["WHATS_NEW_C_CORE_113"] = "啟用一個必須重新載入後才能載入的功能時，現在會提示重新載入，並提供重新載入按鈕。",
    ["WHATS_NEW_C_CORE_114"] = "其他插件的圖示不再變成粉色。缺少的 OneWoW 媒體在你於除錯面板開啟粉色標記之前不會被標出。",
    ["WHATS_NEW_C_CORE_115"] = "圖示設計器保留在筆記、標記、追蹤器、背包標籤、購物清單、疊加層、游標標記、搜尋捷徑、郵件運送與銀行分頁上。目錄、AltTracker、Direct Deposit 與大多數 QoL 方塊上多餘的按鈕已去掉。",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "從主頁取得插件",
    ["WHATS_NEW_H_GETADDON_BODY"] = "如果只安裝了 OneWoW，主頁仍會列出其他插件。點一下未安裝的插件可複製其 CurseForge 連結。點一下已安裝但關閉的插件可將其啟用。管理功能也一樣。",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "更少的圖示設計器按鈕",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "圖示設計器保留在你自建的筆記、清單、標記、疊加層與捷徑上。目錄、AltTracker、Direct Deposit 與大多數 QoL 方塊保持原來的圖示。",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "QoL 功能在左側把模組列得更緊。每個氣泡保留名稱與說明，間距與其他 QoL 清單相同。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "寶石助手、小地圖按鈕收集提示與副本統計使用標準標題列與關閉按鈕。暫離畫面使用相同標題，並保留原本的離開控制。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "在小地圖選單開啟 QoL，以及收集器上的 QoL 圖示，都會前往 QoL 功能。傳送門圖示會直接前往傳送門。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "點擊小地圖按鈕收集器中的增強圖示，可開啟其頁面或視窗。再點一次即可關閉。OneWoW 圖示前往首頁，紅色 Dev Tools 圖示前往錯誤。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates 回到功能、戰鬥之下。仍計入你已接任務的怪物會在名條上顯示任務圖示，並附百分比或擊殺數。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "同伴寵物、寶石助手與傳奇鑰石會在 Retail 載入。同伴寵物、等級消耗品、釣魚工具、法術等級與路線指引會在 Forever 載入。它們原本就在，但不在載入清單中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "關閉物品類型後，即使收藏開啟，滑鼠提示中的物品類型也會隱藏。收集狀態仍會顯示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "地城與團隊的還原按鈕顯示地城與團隊圖示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "功能詳情不再尋找從未附上的預覽圖。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "傳送門分頁在繪製傳送門圖示時不再報錯。",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "任務工具",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "任務工具可以跳過日常、週常、低等級和需要付費的任務，從對話視窗接取任務，並且只追蹤目前區域。右鍵點擊已追蹤任務即可固定。",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "小地圖工具",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "小地圖工具可以隨朝向旋轉、顯示子區域，並在懸停前隱藏追蹤、郵件和行事曆。收集器提供可選的扇形配置。",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "商人購買與複製文字",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Shift-點擊商人物品可購買一組或你能攜帶的最大數量。複製文字可以複製聊天視窗、複製網站和 Discord 地址，並在聊天物品連結上顯示物品等級。",
    ["WHATS_NEW_C_QOL_012"] = "任務工具可以跳過日常、週常、低等級以及需要金幣或貨幣的任務，從對話視窗接取任務，關閉遊戲已經給予的任務，並且只追蹤目前區域的任務。右鍵點擊已追蹤任務即可固定。",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "小地圖按鈕收集器提供可選的扇形配置。",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "技術 ID 可以顯示在一行可換行的文字上。",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "將滑鼠懸停在法術、物品或其他 ID 來源上時，技術 ID 提示不再報錯。",
    ["WHATS_NEW_C_QOL_024"] = "小地圖工具：隨面向旋轉會註明圓形地圖看起來更好。除錯圖示在隱藏後仍保留位置，可稍放到地圖外，擺放時隱藏區域名和時鐘，重設按鈕位置可還原。",
    ["WHATS_NEW_C_QOL_025"] = "圖示設計器保留在游標中心標記、疊加層與巨集圖示選擇上。收集器方塊、地圖工具、背包列、任務列、傳送門與其他游標部件保持原來的圖案。",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools 已重寫並優化。它會在 Retail 與 Forever 載入，而且可以在關閉 OneWoW 時執行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "介面測試列出 Core 畫面、彈出視窗與確認框。可用 /1wdt test 或介面測試分頁開啟。確認預覽只會關閉。歡迎是真正的視窗。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "視窗使用與 OneWoW 主視窗相同的標題列。分頁位於該列下方，調整大小握把會跟隨圓角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "DevTool 分頁使用與主介面最喜愛頁面相同的依文字寬度按鈕。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "事件分頁、事件選擇器與匯入視窗使用共用面板、按鈕與捲軸。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "錯誤、監視器、全域變數、材質與字型使用共用面板、按鈕與捲軸。其清單與標籤會跟隨字型大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "錯誤分頁在選項、錯誤清單、詳細資料與分析之間保持均勻間距。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "監視器播放在執行期間保持亮起，停止會結束它。清單顯示插件圖示，包含已關閉的插件，滑鼠提示會列出該插件的作用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "插件名稱在數字前停止。記憶體圖表從低值縮放到高值。只顯示已啟用預設開啟，會隱藏已關閉的插件。CPU 分析會用共用確認詢問。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "監視此插件會在共用視窗中開啟，並附即時記憶體圖表。監視器分頁會為整個工作階段顯示同類圖表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "該視窗把記憶體、其占比，以及自你開啟以來的變化放在同一個氣泡。即時與記憶體圖表在下一個氣泡。目前 CPU、平均與峰值有自己的氣泡與圖表。尖峰分數在其他數字下方有圖表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "框架檢查器使用共用面板與按鈕。階層與框架詳細資料會跟隨字型大小與語言。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "介面測試在 Core 旁新增 DevTool 分頁。每個按鈕會開啟該 DevTool 畫面，或該畫面使用的視窗，方便你檢查真正的版面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "介面測試分頁會在分頁本身列出那些區段。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool 可在關閉 OneWoW 時執行。它保留一份共用視窗副本，發行前由 refresh_bundled_gui.py 更新該副本。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "關閉 OneWoW 時，DevTool 在啟用後載入，並把專屬按鈕放到小地圖上。可用 /1wdt 開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "關閉 OneWoW 時，小地圖按鈕使用中立紋章。",
    ["WHATS_NEW_C_DEV_018"] = "設定可以開啟 OneWoW 除錯面板，也可以在登入時開啟，無需修改核心標記。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "在財務中，收入、支出、利潤與錢包使用與下方卡片相同的圓角面板與投影。顯示中的投影仍可關閉那些投影。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "點擊財務清單該行的任何位置，即可展開或收合其詳細資料。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "銀行分頁已移除。可從 Bags Explorer 開啟已儲存的背包、銀行、戰隊或公會庫存，或在物品中點擊位置。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "物品會以搜尋列、篩選與完整物品清單開啟。你不必先調整視窗大小。該分頁不再在物品清單外再加一條捲軸。拍賣價格載入期間，搜尋與排序會重用清單。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "拍賣會以搜尋列、篩選與拍賣清單開啟。你不必先調整視窗大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "寄信給已追蹤分身時，寄送成功後即可看到寄件者與內容標為運送中，即使你尚未登入該分身。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "在專業技能中展開角色，會以簡短區塊列出技能、裝備與配方。每一行只與文字同高，標籤也保持你的語言。配方清單尚未載入時，該專業技能會顯示已儲存的配方數量，頂端的配方總數也一樣，而不再以 /0 結尾。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "進度與鎖定上展開的列會為那些行上色，而不再在文字後印出顏色名稱。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "角色清單會先讓每一欄容納完整文字，再分配多餘寬度。在裝備中，力量與其他屬性會隨視窗變寬，直到數字放得下。視窗夠寬後，每一欄都會留在該列上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "在裝備中展開角色時，會在裝備上方標出每個欄位名稱。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "編輯金幣金額時，使用與「顯示 - 貨幣」相同的錢幣圖示或字母、分組與數字顏色。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "拍賣場價格面板使用與 OneWoW 其餘部分相同的視窗、字型與顏色，文字也跟隨你的語言。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "開啟拍賣場時，價格分頁會再次顯示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "掃描拍賣場會開始掃描，並在仍處於冷卻時告知你。面板分為掃描、自動掃描與價格來源。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "過早停止的掃描所留下的拍賣場價格已清除，包括全部顯示同一金幣價格的物品。請在拍賣場再掃描一次。拍賣場送出清單後就會開始讀取。價格面板會顯示此伺服器、上次掃描完成時間、讀取了多少拍賣、儲存了多少價格，以及何時可以再掃描。點擊下次掃描即可開始。5 分鐘後可以再掃描。15 分鐘內會先警告你，因為拍賣場可能不會送出新清單。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "拍賣場價格資料是拍賣場面板與滑鼠提示數值設定中的下拉選單。它列出 OneWoW、Auctionator 與 TradeSkillMaster，每一列顯示該來源是否已安裝。未安裝的仍留在清單中且無法選取。將滑鼠移到上面可查看原因。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "字型較大時，拍賣場價格面板會捲動。掃描拍賣場的寬度與其標籤相同。上次掃描、下次掃描、拍賣與價格使用一般文字顏色，下次掃描會顯示滑鼠標記，因為點擊它會開始掃描。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "修理、郵件、商人以及其他已追蹤來源的金幣項目會跟隨你的語言，包括已經儲存的項目。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker 以及暫離與 Esc 卡片現在會計入收件箱中已讀郵件，略過過期郵件，並在你收取全部後顯示。Mail 詳細資料會換行，並列出每一封已載入的訊息，而不只是前 20 封。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "動作條儲存與還原訊息會跟隨你的語言。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "AltTracker 設定可以把你正在遊玩的角色留在角色清單頂端。固定目前角色預設開啟，排在最愛之後。關閉後只依你選擇的欄位排序。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "那些設定會以兩欄列出每個已儲存的資料庫。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "拍賣時間警告、經驗關閉標記與地城備用圖示會再次顯示。",
    ["WHATS_NEW_C_AT_025"] = "AltTracker 不再從角色名稱、職業列、貨幣、專業、專注或拍賣掃描冷卻開啟圖示設計器。這些列保持遊戲圖示。",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Catalog 視窗、清單與設定使用共用的 OneWoW 版面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "Catalog 搜尋可在 Catalog 視窗中找到項目。主介面搜尋也可找到 Catalog 物品、NPC、任務、配方與收藏品。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Catalog 清單使用共用列。物品搜尋與大多數清單是兩行。任務是三行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Catalog 卡片、清單與日誌項目可以使用 Icon Designer 圖案。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "任務列使用最優先的狀態作為圖示：戰隊已完成、此角色已完成、此角色進行中、已追蹤分身已完成、已追蹤分身進行中，或尚未開始。紅色標記表示還有其他狀態。將滑鼠移到圖示上可查看是哪一種。最愛星位於右側中央。",
    ["WHATS_NEW_C_CAT_007"] = "目錄設定不再為收藏、收集標籤或任務狀態圖示提供圖示設計器。這些標記保持原來的圖案。",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "戰隊銀行儲存現在會讀取每個戰隊分頁。請開啟一次戰隊銀行，Explorer 才能顯示每個分頁上的物品。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Explorer 的背包與分頁檢視會把每個格子留在其背包或分頁區段內，並顯示每個已儲存的戰隊分頁以及材料袋。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer 與 Bank Explorer 使用同一份清單。戰隊銀行與公會銀行留在頂端，接著是目前角色，然後是分身。開啟角色可選擇 Bags、銀行，或該角色的公會銀行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "在 Explorer 中關閉品質邊框會立即移除邊框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Explorer 空格使用與銀行格子相同的深色填色。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Explorer 按鈕顯示切換到 Explorer，或在 Explorer 開啟時顯示切換到 Bags / 切換到銀行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "分類垂直間距也會變更緊湊分類檢視中的間距。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "物品覆層、品質邊框與顯示空格都有 Explorer 開關。無法使用、垃圾暗化、垃圾覆層，以及其他全部選項，也會重新整理 Explorer。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "套用到每個視窗的設定會在開關上方顯示全部。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "搜尋歷史最多可保留 50 次搜尋。預設仍是 10。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags、銀行與 Explorer 使用與套件其餘部分相同的圓角 OneWoW 面板。分類群組、搜尋，以及背包與銀行列不再繪製方形框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "視窗外觀設定在 Bags 與銀行旁有 Explorer 開關，用於搜尋列、標題列與資料片篩選。顯示 Explorer 清單會隱藏左側角色清單。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "背包、銀行與 Explorer 的視窗外觀開關，都會以相同方式重新整理已開啟的視窗。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "背包與銀行格子使用更深的填色與更粗的邊緣。Explorer 不再用新物品光暈點亮每個格子。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Explorer 格子不再使用暴雪的藍色背包格外框。空格是與 Bags 其餘部分相同的深色 OneWoW 格子。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer 顯示與即時背包和銀行相同的覆層、品質邊框、垃圾暗化與無法使用淡化。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Bags 設定為背包與銀行開關各自留下列空間，標籤與開關不再重疊。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "在銀行中移動物品時，銀行視窗會以與背包相同的方式更新。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "點擊銀行分頁後再切換到分類或清單，不再把其他分頁區段留在畫面上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Explorer 物品會留在 Bags 或銀行視窗內。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "顯示設定分為物品顯示與分類位置。標籤靠左對齊。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "公會銀行再次顯示檢視選單、搜尋、分類按鈕、分頁圖示、金幣與存入控制。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Bags 設定把共用選項分在一起。覆層與品質邊框各自有 Bags 開關與銀行開關。關閉覆層後，品質邊框仍會保留。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "銀行、戰隊銀行與公會銀行以分頁檢視開啟，物品會留在格子中，你也可以留下空位。清單檢視仍會排序。緊湊分類間距適用於背包與銀行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "離開時自動關閉會在你離開商人、銀行或公會銀行時關閉背包與銀行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "下拉清單會開得夠寬，以顯示完整物品名稱，包括資料片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags 與銀行共用同一套庫存顯示。個人銀行、戰隊銀行與公會銀行會在同一個銀行視窗中開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer 會以唯讀方式開啟已儲存角色的背包，或已儲存的個人銀行、戰隊銀行或公會銀行。在側邊清單選擇角色或公會。/1wbags explore 也可以開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Bags 設定以用途開始。完全取代會保留 OneWoW 背包與銀行。僅 Explorer 會把即時背包留給暴雪或其他插件，背包按鍵、小地圖按鈕與 /1wbags 會開啟 Explorer。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "顯示、視窗外觀、分類與覆層分在一起。銀行分頁檢視標為分頁。公會銀行有分類檢視。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "隱藏標題列時，可從 Bags、銀行與公會銀行中紋章旁的選單開啟設定、Shopping List 與 Direct Deposit。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "背包、銀行、公會銀行與公會銀行記錄會跟隨標題列。細、標準與無會把該空間還給物品。拖曳標題列即可移動視窗。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "分類、設定、清理、Shopping List、Direct Deposit、儲存搜尋，以及存入相符物品，都使用新圖示。",
    ["WHATS_NEW_C_BAGS_035"] = "自訂分類管理員中的來源標記保持原來的圓點。群組圖示仍在分類管理員中變更。在背包畫面右鍵群組標題不再開啟圖示設計器。銀行分頁圖示仍使用單圖示選擇。",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail 與 Shopping List 顯示相同的貨運。可在任一視窗建立或編輯任何貨運。刪除會警告你它會從兩邊移除該貨運，但不會移除刷取物品，也不會召回郵件。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "選擇快速貨運（箱子）可把多件物品寄給已追蹤分身。放入物品或輸入其 ID，並設定每件數量。直到完成會繼續未完成的寄送。直到手動停止會在每次造訪郵箱時重複。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "新的快速貨運會在寄件者郵箱等待活動 >> 處理。關閉寄送前檢查即可自動寄送。既有刷取訂單仍會自動寄送。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "選擇進階貨運（信封）可用於群組、金幣、排程，以及搜尋規則或指定物品清單。進階設定會轉換快速貨運，而不遺失寄件者或進度。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "郵箱會縮小，讓每個分頁與按鈕都留在畫面上，包括掌上裝置與較大的介面縮放。你仍可拖曳它。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "視窗變窄時，收件箱按鈕會換行。拍賣郵件與其他類別請使用依類別收取。勾選信件可看到收取所選郵件、退回與刪除。收取期間會出現取消。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "可從關閉旁的齒輪開啟 Mail 設定，若隱藏標題列則在分頁旁。可在那裡設定自動收取金幣與物品，或切換到 WoW 郵箱。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "在收件人旁開啟安全模式，寄送前會確認不熟悉的收件人。取消會保留草稿。安全模式預設關閉。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail 會阻止你寄給自己。WoW 拒絕寄送時，活動會顯示原因，而不再回報逾時。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "收件箱收取列把全部、金幣、物品與依類別收取分在一起，依到期排序在右側。空的收件箱會顯示訊息與淡化的列。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "撰寫提供更多書寫空間。附件使用與 Bags 相同的格子，發送按鈕會顯示郵資。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "將滑鼠移到貨運上不再造成錯誤。",
    ["WHATS_NEW_C_MAIL_014"] = "郵件設定不再為地址來源或活動標記開啟圖示設計器。運送圖示保留。角色圖示只保留角色名稱。",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "可從關閉旁的齒輪開啟設定。若隱藏標題列，齒輪會移到分頁旁。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "從設定返回會讓你的物品重新出現在畫面中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "最愛、數量與清單控制靠右對齊。購物與刷取使用與其他 OneWoW 清單相同的選取醒目提示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "側欄中的製作訂單會顯示製作圖示，後面是你正在製作的物品。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "製作會在材料旁顯示配方，包括你擁有多少、需要多少，以及還缺多少。已知配方會先出現。視窗較窄時，欄位會堆疊。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "即使關閉搜尋其他角色，你的個人銀行現在也會與背包和戰隊銀行一起計算。開啟後會納入其他角色的背包與銀行，以及所有已追蹤的公會銀行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "較柔和的彎曲邊緣會顯示每個清單、製作訂單或物品你擁有多少。點擊購物物品可查看你在哪裡有副本。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "購物物品名稱靠左對齊並保持單行。開啟清單後數量會立刻出現，位於較長名稱下方。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "刷取會在兩欄上方顯示說明，並依來源分組物品。選取物品可查看地點與來源。建立貨運會為快速貨運填入物品與數量。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "數量與操作留在相同欄位。沒有配方時，製作圖示會變暗。星星與垃圾桶與 Notes 一致。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "將滑鼠移到購物或刷取物品上，可在其滑鼠提示下方看到捷徑。刷取會說明來自 OneWoW 各處的物品如何依來源分組。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "對清單按右鍵並選擇清單圖示即可變更。選擇無圖示即可移除。",
    ["WHATS_NEW_C_SL_014"] = "購物清單保留清單圖示。提醒圖示與完成圖示已去掉。採集群組仍有群組圖示。",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "在金幣中，選擇帳號規則或角色覆寫，設定要保留的金額，並選擇存入、提領或兩者。預覽會顯示銀行將發生什麼，若兩者都未選取則會警告你。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "物品會分開戰隊綁定物品與材料、要保留的物品，以及存入清單。立即存入物品只會移動清單中的物品。",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit 不再在金幣、戰隊、保留或物品清單列提供圖示設計器。存放訊息使用標準勾選，物品列保持物品圖示。",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "可從追蹤器該列編輯、釘選、刪除或加入最愛。也可以從詳細工具列釘選。選擇編輯可變更其圖示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "每個追蹤器都有分開的標題、分類詳細資料與進度行。刪除追蹤器會要求確認。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "在新建中，範本顯示全彩圖示，並會增高以容納說明。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "將滑鼠移到釘選的追蹤器上，可調整透明度、鎖定移動或調整大小，或隱藏捲軸。預設每個追蹤器在需要時顯示捲軸。隱藏捲軸後仍可用滑鼠滾輪。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "釘選的追蹤器有與其他釘選視窗相同的最小化按鈕與 X。雙擊或 Shift-點擊標題列可最小化或還原。最小化後只顯示標題列。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "開啟釘選的追蹤器時，它會來到最前面。點擊釘選視窗可把它帶到主介面前面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "追蹤器上的編輯現在包含陣營、專業技能與行事曆活動。這些會在釘選的追蹤器上隱藏不相符的區塊。設為聯盟或部落的區塊會在標題上顯示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "若釘選追蹤器上沒有適用於此角色的內容，圖釘會說明，而不再保持空白。",
    ["WHATS_NEW_C_TR_010"] = "建立自訂清單不再要求選擇圖示。之後可在編輯清單中設定清單圖示。",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes 已重寫並優化。只需 Core 即可執行，適用於 Retail 與 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes、玩家、NPC、區域、OneWay Pins、物品與收藏品不再捲動整個頁面。清單項目超過可顯示數量時仍會捲動。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Notes 的七個分頁會對齊控制面板、搜尋框、清單與狀態列。按鈕需要更多空間時，開啟新增即可找到它們。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "編輯器面板使用你的主題。圖釘顏色仍會出現在清單項目與浮動筆記上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "在 OneWay Pins 清單上方搜尋，可篩選圖釘與包。若只有包內圖釘相符，開啟該包會顯示那些圖釘。顯示已停用的包在控制面板上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "OneWay Pins 分頁上的設定可以再次開啟。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "區域釘選視窗留在區域控制面板上。將滑鼠移到上面可看到它會顯示或隱藏每個浮動區域視窗。同一開關仍在 Notes 設定中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "取消釘選子區域筆記後，其上層區域筆記與 OneWay Pins 清單仍會留在畫面上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "在釘選筆記或區域筆記上點擊編輯即可編輯，或在圖釘清單上開啟 OneWay Pins。若標題列已隱藏，請從紋章旁的選單選擇編輯。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "將滑鼠移到釘選筆記或區域筆記上，可看到專屬透明度滑桿、鎖定移動、鎖定調整大小與隱藏捲軸。筆記文字與待辦清單預設隱藏捲軸。你仍可用滑鼠滾輪捲動兩者。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "OneWay Pins 清單有相同的懸停控制，並使用圖釘對話框顏色。它保留自己的設定，沒有區域筆記也能使用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "停靠至區域 Notes 預設開啟時，拖曳筆記時清單會切到空間較多的一側。拖曳清單本身可解除停靠，並儲存獨立位置。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "雙擊或 Shift-點擊 OneWay Pins 標題列可最小化或還原清單。最小化或還原任一視窗時，它仍停靠在同一則區域筆記。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "清單上的顯示區域 Notes 現在使用與設定中區域釘選視窗相同的開關。它會顯示或隱藏所有區域視窗，而不變更你釘選了哪些筆記。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "清單圖示會以筆記或職業顏色發光，或在可用時對應物品品質。發光現在也適用於收藏品中較小的套裝成員。NPC 與區域的旗幟、羅盤、圖釘、提醒與星星圖示會再次顯示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "筆記旗幟與羅盤圖示使用替換後的金色圓形圖片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "釘選筆記的收合與向外開啟按鈕與關閉一致：大小相同，並跟隨主題，不再保持明亮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "釘選筆記、區域筆記、OneWay Pins 清單與釘選追蹤器共用相同的最小化按鈕、X 與雙擊。最小化後，每個視窗只顯示標題列。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "筆記上的刪除使用垃圾桶圖片。釘選使用圖釘圖片，筆記屬性使用設定圖片，提醒使用提醒圖片。NPC 上的建立路徑點使用路徑圖片。待辦上的重設、新增與刪除使用那些圖片。管理分類使用管理圖片，說明使用說明圖片，排序使用排序圖片。",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins 現在只列出至暗之夜包。艾澤拉斯到地心之戰，以及其他，不再包含。如果還需要那些釘，請匯入包字串。你自己儲存的釘不會變。",
    ["WHATS_NEW_C_NOTES_021"] = "玩家、NPC、區域與物品的警報圖示保持標準警報圖案。圖示設計器保留在筆記、玩家、NPC、區域、它們的分類、清單與標記上。",
    ["WHATS_NEW_C_NOTES_022"] = "清單列與分類列用設計器圖案開啟圖示設計器。選好圖示後，該列仍顯示你選的圖示。",
    ["WHATS_NEW_C_NOTES_023"] = "物品與收藏品保持物品或收藏品圖示。新增物品與物品屬性顯示該圖示，並且不開啟圖示設計器。",

})
