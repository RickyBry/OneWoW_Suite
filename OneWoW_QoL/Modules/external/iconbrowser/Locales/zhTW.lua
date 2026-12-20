local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW, pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {
    ["ICONBROWSER_TITLE"] = "圖示設計器按鈕",
    ["ICONBROWSER_DESC"] = "在巨集、銀行分頁、公會銀行欄頁、裝備設定和塑形服裝的圖示選擇器中加入圖示設計器按鈕。仍可使用預設選擇器。載入 IconBrowser 插件時，此功能會保持關閉。",

    ["ICONBROWSER_CULTURE"] = "文化",

    ["ICONBROWSER_ELVEN"] = "精靈",
    ["ICONBROWSER_DWARVEN"] = "矮人",
    ["ICONBROWSER_GNOMISH"] = "地精",
    ["ICONBROWSER_ORCISH"] = "獸人",
    ["ICONBROWSER_HARANIR"] = "哈拉尼爾",
    ["ICONBROWSER_DRACTHYR"] = "半龍人",
    ["ICONBROWSER_DRAENEI"] = "德萊尼",
    ["ICONBROWSER_GOBLIN"] = "哥布林",
    ["ICONBROWSER_HUMAN"] = "人類",
    ["ICONBROWSER_PANDAREN"] = "熊貓人",
    ["ICONBROWSER_TAUREN"] = "牛頭人",
    ["ICONBROWSER_TROLL"] = "食人妖",
    ["ICONBROWSER_UNDEAD"] = "不死族",
    ["ICONBROWSER_VULPERA"] = "狐狸人",
    ["ICONBROWSER_WORGEN"] = "狼人",

    ["ICONBROWSER_VOID"] = "虛無",
    ["ICONBROWSER_JEWELRY"] = "珠寶",
    ["ICONBROWSER_DRINK"] = "飲料",
    ["ICONBROWSER_POTION"] = "藥水",

    ["ICONBROWSER_AXE"] = "斧",
    ["ICONBROWSER_DAGGER"] = "匕首",
    ["ICONBROWSER_FIST"] = "拳套",
    ["ICONBROWSER_MACE"] = "錘",
    ["ICONBROWSER_POLEARM"] = "長柄武器",
    ["ICONBROWSER_STAFF"] = "法杖",
    ["ICONBROWSER_SWORD"] = "劍",
    ["ICONBROWSER_WAND"] = "魔杖",
    ["ICONBROWSER_WARGLAIVE"] = "戰刃",
    ["ICONBROWSER_BOW"] = "弓",
    ["ICONBROWSER_CROSSBOW"] = "弩",
    ["ICONBROWSER_GUN"] = "槍械",
    ["ICONBROWSER_THROWN"] = "投擲武器",

    ["ICONBROWSER_ARCHAEOLOGY"] = "考古學",
    ["ICONBROWSER_FIRST_AID"] = "急救",

    ["ICONBROWSER_CLOTH"] = "布甲",
    ["ICONBROWSER_LEATHER"] = "皮甲",
    ["ICONBROWSER_MAIL_ARMOR"] = "鎖甲",
    ["ICONBROWSER_PLATE"] = "鎧甲",
})
