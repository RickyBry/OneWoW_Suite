local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["COPYTEXT_TITLE"] = "复制文本",
    ["COPYTEXT_DESC"] = "复制工具提示、界面或聊天窗口中的可见文本。点击聊天中的网站和 discord.gg 地址即可复制。聊天中的物品链接会显示物品等级。使用 /1wcopytext（或 /1wct）复制光标下的内容。",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "工具提示模式",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "复制时，从光标下任何可见的工具提示中获取文本。",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "任意模式",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "复制时，从光标下任何可见的界面元素中获取文本，而不仅仅是工具提示。",
    ["COPYTEXT_TOGGLE_FAST"] = "快速复制",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "自动选中复制对话框中的所有文本，让你无需点击即可立即复制。",
    ["COPYTEXT_NO_TEXT"] = "光标下未找到文本。",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "工具提示内容",
    ["COPYTEXT_UI_CONTENT"] = "界面文本",
    ["COPYTEXT_TOGGLE_CHAT"] = "聊天复制按钮",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "当光标位于聊天窗口上时，显示一个按钮，用于复制该窗口的可见文本。",
    ["COPYTEXT_TOGGLE_LINKS"] = "复制网页链接",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "点击聊天中的网站和 discord.gg 地址会打开复制对话框，并选中该地址。",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "聊天物品等级",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "在聊天的物品链接旁显示物品等级。",
    ["COPYTEXT_CHAT_TITLE"] = "聊天窗口",
    ["COPYTEXT_LINK_TITLE"] = "网址",
    ["COPYTEXT_CHAT_EMPTY"] = "该聊天窗口没有可见文本。",
})
