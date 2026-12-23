local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["MMBTNS_TITLE"] = "小地圖按鈕收集器",
    ["MMBTNS_DESC"] = "將小地圖插件按鈕收集到一個帶佈景主題的容器中。使用 OneWoW 品牌圖示，支援格狀佈局、自動關閉以及增強的 OneWoW 快速啟動列。",

    ["MMBTNS_TOOLTIP_LINE1"] = "|cFFFFD100OneWoW|r 按鈕收集器",
    ["MMBTNS_TOOLTIP_BUTTONS"] = "已收集 %d 個按鈕",
    ["MMBTNS_TOOLTIP_HINT"] = "左鍵點擊以切換",
    ["MMBTNS_TOOLTIP_HINT_FAN"] = "游標移上去開啟",
    ["MMBTNS_TOOLTIP_HINT_RIGHT"] = "右鍵點擊開啟選單",
    ["MMBTNS_TOOLTIP_DRAG"] = "拖曳以移動",

    ["MMBTNS_CLOSE_MODE"] = "關閉行為",
    ["MMBTNS_STAY_OPEN"] = "保持開啟",
    ["MMBTNS_AUTO_CLOSE"] = "自動關閉",
    ["MMBTNS_AUTO_CLOSE_DELAY"] = "自動關閉延遲（秒）",

    ["MMBTNS_ENHANCED_MENU"] = "增強的 OneWoW 選單",
    ["MMBTNS_ENHANCED_MENU_DESC"] = "新增一列 OneWoW 快速啟動圖示。在下方選擇要顯示的圖示。",
    ["MMBTNS_ENHANCED_EXTRAS_DESC"] = "列出全部 OneWoW 圖示。取消勾選你不想出現在該列的圖示。僅在對應插件已載入時顯示。",

    ["MMBTNS_MAX_COLUMNS"] = "最大欄數",
    ["MMBTNS_MAX_ROWS"] = "最大列數",
    ["MMBTNS_MAX_ROWS_DESC"] = "0 = 無限制。當存在多個按鈕時不能為 1x1。",
    ["MMBTNS_BUTTON_SCALE"] = "收集圖示縮放",
    ["MMBTNS_BUTTON_SPACING"] = "按鈕間距",

    ["MMBTNS_LOCK_POSITION"] = "鎖定位置",
    ["MMBTNS_GROW_LEFT"] = "左",
    ["MMBTNS_GROW_RIGHT"] = "右",

    ["MMBTNS_ALSO_SHOW_ON_MINIMAP"] = "同時顯示在小地圖上",
    ["MMBTNS_ALSO_SHOW_ON_MINIMAP_DESC"] = "在收集器中以可點擊的副本顯示已收集的按鈕，同時將其保留在小地圖上。",
    ["MMBTNS_SHOW_TOOLTIPS"] = "顯示提示資訊",
    ["MMBTNS_SHOW_TOOLTIPS_DESC"] = "將滑鼠游標停在容器中的按鈕上時顯示原始插件的提示資訊。",

    ["MMBTNS_ICONS_HEADER"] = "小地圖圖示",
    ["MMBTNS_ICONS_DESC"] = "偵測到的每個小地圖圖示都列在下方。請選擇每個圖示的歸屬：收集器 = 在 OneWoW 面板內，地圖 = 回到小地圖，隱藏 = 完全從視野中移除。X 用於移除過時項目（僅在所屬插件被停用後可用）。你的選擇會在重新載入以及插件啟用/停用週期間保留。",
    ["MMBTNS_ICONS_EMPTY"] = "尚未偵測到小地圖圖示。先開啟一次收集器讓它掃描，然後重新開啟設定。",
    ["MMBTNS_ICONS_MINI"] = "收集器",
    ["MMBTNS_ICONS_MAP"] = "地圖",
    ["MMBTNS_ICONS_ENABLED"] = "已啟用",
    ["MMBTNS_ICONS_DISABLED"] = "已停用",
    ["MMBTNS_ICONS_DISABLED_INSTALLED"] = "已停用（已安裝）",
    ["MMBTNS_ICONS_REMOVE_TT"] = "從清單中移除此項目",
    ["MMBTNS_ICONS_REMOVE_LOCKED_TT"] = "此插件目前已載入。如果你不想看到它，請將其圖示切換為隱藏；只有在插件被停用或解除安裝後才能移除該項目。",

    ["MMBTNS_SETTINGS_HEADER"] = "收集器設定",
    ["MMBTNS_LAYOUT_HEADER"] = "佈局",
    ["MMBTNS_LAYOUT_FAN"] = "扇形佈局",
    ["MMBTNS_LAYOUT_FAN_DESC"] = "滑鼠停在收集器上時，OneWoW 圖示和外掛圖示會展開，指標離開後收合。",
    ["MMBTNS_FAN_DIRECTION"] = "方向",
    ["MMBTNS_FAN_AUTO"] = "自動",
    ["MMBTNS_FAN_DIR_DESC"] = "自動會朝畫面中間展開。",
    ["MMBTNS_FAN_SHAPE"] = "形狀",
    ["MMBTNS_FAN_SHAPE_FAN"] = "扇形",
    ["MMBTNS_FAN_SHAPE_RING"] = "環形",
    ["MMBTNS_FAN_SHAPE_DESC"] = "扇形朝一個方向展開。環形把圖示排成一圈。",
    ["MMBTNS_FAN_ONEWOW"] = "顯示 OneWoW 圖示",
    ["MMBTNS_FAN_ONEWOW_DESC"] = "把 OneWoW 快捷圖示放進扇形裡。關閉後仍保留 OneWoW 圖示。",
    ["MMBTNS_FAN_CLOSE_DELAY"] = "關閉延遲（秒）",
    ["MMBTNS_BEHAVIOR_HEADER"] = "行為",

    ["MMBTNS_CONTEXT_LOCK"] = "鎖定位置",
    ["MMBTNS_CONTEXT_REFRESH"] = "重新整理按鈕",

    ["MMBTNS_1X1_WARNING"] = "存在多個按鈕時無法設定 1x1 佈局。最大列數已重設為無限制。",

    ["MMBTNS_COLLECT"] = "收納小地圖按鈕",
    ["MMBTNS_COLLECT_DESC"] = "設為收集器的圖示會移入 OneWoW 按鈕。關掉後它們回到小地圖。每個圖示自己的設定會保留。",
    ["MMBTNS_SHOW_DISABLED"] = "顯示已停用的插件",
    ["MMBTNS_SHOW_DISABLED_DESC"] = "也列出關掉的插件。在你啟用之前，它們會變暗。",
    ["MMBTNS_SHOW_PANEL"] = "顯示背景",
    ["MMBTNS_SHOW_PANEL_DESC"] = "關掉後只留下圖示和搜尋列。",
    ["MMBTNS_ADDON_OFF"] = "已關閉",
    ["MMBTNS_ADDON_RUNNING"] = "正在執行",
    ["MMBTNS_ADDON_NOT_RUNNING"] = "未在執行",
    ["MMBTNS_ADDON_CLICK"] = "點擊開啟",
    ["MMBTNS_ADDON_RIGHT"] = "右鍵點擊以啟用或停用",
    ["MMBTNS_ADDON_AFTER_RELOAD"] = "重新載入介面後才會生效。",
    ["MMBTNS_PROMPT_TITLE"] = "小地圖按鈕",
    ["MMBTNS_PROMPT_ASK_ONE"] = "還有 %d 個插件按鈕在小地圖上。把它收進 OneWoW？",
    ["MMBTNS_PROMPT_ASK_MANY"] = "還有 %d 個插件按鈕在小地圖上。把它們收進 OneWoW？",
    ["MMBTNS_PROMPT_COLLECT"] = "收納",
    ["MMBTNS_PROMPT_LATER"] = "以後再說",
    ["MMBTNS_PROMPT_NEVER"] = "不要再詢問",
    ["MMBTNS_PROMPT_SETTINGS_HINT"] = "之後仍可在小地圖按鈕收集器的設定裡收納它們。",

    ["MMBTNS_DISABLE_RELOAD_TEXT"] = "關閉小地圖按鈕收集器會使 LibDBIcon 和其他小地圖掛勾在介面重新載入前處於異常狀態（在方形地圖上圖示可能無法拖曳，重新啟用時可能不顯示容器）。\n\n現在重新載入介面以恢復正常的小地圖按鈕嗎？",
    ["MMBTNS_DISABLE_RELOAD_BTN"] = "重新載入介面",
    ["MMBTNS_DISABLE_RELOAD_CHAT"] = "稍後用 |cFFFFD100/reload|r 重新載入以完全恢復小地圖按鈕。",
})
