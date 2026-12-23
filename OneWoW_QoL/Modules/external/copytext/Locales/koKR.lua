local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR (replaces TEST placeholder), pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["COPYTEXT_TITLE"] = "텍스트 복사",
    ["COPYTEXT_DESC"] = "툴팁, UI 또는 대화창의 보이는 텍스트를 복사합니다. 대화의 웹사이트와 discord.gg 주소는 클릭하면 복사할 수 있습니다. 대화의 아이템 링크에는 아이템 레벨이 표시됩니다. /1wcopytext(또는 /1wct)를 사용하여 커서 아래에 있는 것을 복사하세요.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "툴팁 모드",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "복사할 때 커서 아래의 모든 보이는 툴팁에서 텍스트를 가져옵니다.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "전체 모드",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "복사할 때 툴팁뿐 아니라 커서 아래의 모든 보이는 UI 요소에서 텍스트를 가져옵니다.",
    ["COPYTEXT_TOGGLE_FAST"] = "빠른 복사",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "복사 대화 상자의 모든 텍스트를 자동으로 선택하여 클릭하지 않고 즉시 복사할 수 있습니다.",
    ["COPYTEXT_NO_TEXT"] = "커서 아래에서 텍스트를 찾을 수 없습니다.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "툴팁 내용",
    ["COPYTEXT_UI_CONTENT"] = "UI 텍스트",
    ["COPYTEXT_TOGGLE_CHAT"] = "대화 복사 버튼",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "커서가 대화창 위에 있는 동안 해당 창의 보이는 텍스트를 복사하는 버튼을 표시합니다.",
    ["COPYTEXT_TOGGLE_LINKS"] = "웹 링크 복사",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "대화의 웹사이트와 discord.gg 주소를 클릭하면 복사 창이 열리고 주소가 선택됩니다.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "대화 아이템 레벨",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "대화의 아이템 링크 옆에 아이템 레벨을 표시합니다.",
    ["COPYTEXT_CHAT_TITLE"] = "대화창",
    ["COPYTEXT_LINK_TITLE"] = "웹 주소",
    ["COPYTEXT_CHAT_EMPTY"] = "해당 대화창에 보이는 텍스트가 없습니다.",
})
