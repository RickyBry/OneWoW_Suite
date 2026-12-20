local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {
    ["ICONBROWSER_TITLE"] = "아이콘 디자이너 버튼",
    ["ICONBROWSER_DESC"] = "매크로, 은행 보관함, 길드 은행 보관함, 장비 구성 및 형상변환 의상의 아이콘 선택기에 아이콘 디자이너 버튼을 추가합니다. 기본 선택기도 계속 사용할 수 있습니다. IconBrowser 애드온이 로드되면 이 기능은 작동하지 않습니다.",

    ["ICONBROWSER_CULTURE"] = "문화",

    ["ICONBROWSER_ELVEN"] = "엘프",
    ["ICONBROWSER_DWARVEN"] = "드워프",
    ["ICONBROWSER_GNOMISH"] = "노움",
    ["ICONBROWSER_ORCISH"] = "오크",
    ["ICONBROWSER_HARANIR"] = "하라니르",
    ["ICONBROWSER_DRACTHYR"] = "드랙티르",
    ["ICONBROWSER_DRAENEI"] = "드레나이",
    ["ICONBROWSER_GOBLIN"] = "고블린",
    ["ICONBROWSER_HUMAN"] = "인간",
    ["ICONBROWSER_PANDAREN"] = "판다렌",
    ["ICONBROWSER_TAUREN"] = "타우렌",
    ["ICONBROWSER_TROLL"] = "트롤",
    ["ICONBROWSER_UNDEAD"] = "언데드",
    ["ICONBROWSER_VULPERA"] = "불페라",
    ["ICONBROWSER_WORGEN"] = "늑대인간",

    ["ICONBROWSER_VOID"] = "공허",
    ["ICONBROWSER_JEWELRY"] = "장신구",
    ["ICONBROWSER_DRINK"] = "음료",
    ["ICONBROWSER_POTION"] = "물약",

    ["ICONBROWSER_AXE"] = "도끼",
    ["ICONBROWSER_DAGGER"] = "단검",
    ["ICONBROWSER_FIST"] = "장착 무기",
    ["ICONBROWSER_MACE"] = "둔기",
    ["ICONBROWSER_POLEARM"] = "장창",
    ["ICONBROWSER_STAFF"] = "지팡이",
    ["ICONBROWSER_SWORD"] = "도검",
    ["ICONBROWSER_WAND"] = "마법봉",
    ["ICONBROWSER_WARGLAIVE"] = "전투검",
    ["ICONBROWSER_BOW"] = "활",
    ["ICONBROWSER_CROSSBOW"] = "석궁",
    ["ICONBROWSER_GUN"] = "총",
    ["ICONBROWSER_THROWN"] = "투척",

    ["ICONBROWSER_ARCHAEOLOGY"] = "고고학",
    ["ICONBROWSER_FIRST_AID"] = "응급치료",

    ["ICONBROWSER_CLOTH"] = "천",
    ["ICONBROWSER_LEATHER"] = "가죽",
    ["ICONBROWSER_MAIL_ARMOR"] = "사슬 방어구",
    ["ICONBROWSER_PLATE"] = "판금",
})
