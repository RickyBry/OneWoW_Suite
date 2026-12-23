local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["COPYTEXT_TITLE"] = "複製文字",
    ["COPYTEXT_DESC"] = "複製提示資訊、介面或對話視窗中的可見文字。點擊對話中的網站與 discord.gg 位址即可複製。對話中的物品連結會顯示物品等級。使用 /1wcopytext（或 /1wct）複製游標下的內容。",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "提示資訊模式",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "複製時，從游標下任何可見的提示資訊中擷取文字。",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "任意模式",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "複製時，從游標下任何可見的介面元素中擷取文字，而不僅是提示資訊。",
    ["COPYTEXT_TOGGLE_FAST"] = "快速複製",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "自動選取複製對話框中的所有文字，讓你無需點擊即可立即複製。",
    ["COPYTEXT_NO_TEXT"] = "游標下找不到文字。",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "提示資訊內容",
    ["COPYTEXT_UI_CONTENT"] = "介面文字",
    ["COPYTEXT_TOGGLE_CHAT"] = "對話複製按鈕",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "當游標位於對話視窗上時，顯示一個按鈕，用來複製該視窗的可見文字。",
    ["COPYTEXT_TOGGLE_LINKS"] = "複製網頁連結",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "點擊對話中的網站與 discord.gg 位址會開啟複製對話框，並選取該位址。",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "對話物品等級",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "在對話的物品連結旁顯示物品等級。",
    ["COPYTEXT_CHAT_TITLE"] = "對話視窗",
    ["COPYTEXT_LINK_TITLE"] = "網址",
    ["COPYTEXT_CHAT_EMPTY"] = "該對話視窗沒有可見文字。",
})
