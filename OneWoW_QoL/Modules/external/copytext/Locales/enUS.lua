local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["COPYTEXT_TITLE"] = "Copy Text",
    ["COPYTEXT_DESC"] = "Copies visible text from tooltips, the UI, or a chat window. Website and discord.gg addresses in chat can be clicked to copy. Item links in chat show their item level. Use /1wcopytext (or /1wct) to copy what is under your cursor.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Tooltip Mode",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "When copying, capture text from any visible tooltips under your cursor.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Anything Mode",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "When copying, capture text from any visible UI element under your cursor, not just tooltips.",
    ["COPYTEXT_TOGGLE_FAST"] = "Fast Copy",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Auto-select all text in the copy dialog so you can copy it instantly without having to click.",
    ["COPYTEXT_NO_TEXT"] = "No text found under cursor.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Tooltip Content",
    ["COPYTEXT_UI_CONTENT"] = "UI Text",
    ["COPYTEXT_TOGGLE_CHAT"] = "Chat Copy Button",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "While the cursor is over a chat window, show a button that copies that window's visible text.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Copy Web Links",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Website and discord.gg addresses in chat open the copy dialog when clicked, with the address selected.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Chat Item Level",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Show the item level next to item links in chat.",
    ["COPYTEXT_CHAT_TITLE"] = "Chat Window",
    ["COPYTEXT_LINK_TITLE"] = "Web Address",
    ["COPYTEXT_CHAT_EMPTY"] = "No visible text in that chat window.",
})
