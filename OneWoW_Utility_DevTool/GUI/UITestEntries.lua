local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local UI = ns.UI
local L = ns.L
local format = string.format

local function AddonLabel()
    return L["ADDON_TITLE"]
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "devtool",
        addonOrder = 2,
        addonLabel = AddonLabel,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local function OpenTab(tabKey)
    UI:Show()
    UI:RefreshTabs(tabKey)
end

local function EditorContent()
    UI:Initialize()
    UI:EnsureTabBuilt("editor")
    return UI.tabs.editor.content
end

local screenOrder = 10
for _, tabKey in ipairs(UI:GetOrderedTabKeys()) do
    if tabKey ~= "uitest" then
        local key = tabKey
        Reg("screens", screenOrder, function()
            return UI:GetTabLabel(key)
        end, function()
            OpenTab(key)
        end)
        screenOrder = screenOrder + 10
    end
end

Reg("popups", 10, function() return L["INSTALL_NOTICE_TITLE"] end, function()
    ns.InstallNotice:Show(true)
end)

Reg("popups", 20, function() return L["DIALOG_TITLE_SELECT_EVENTS"] end, function()
    UI:ShowEventSelector()
end)

Reg("popups", 30, function() return L["EVENT_IMPORT_TITLE"] end, function()
    UI:ShowEventImportDialog()
end)

Reg("popups", 40, function() return L["MON_PIN_MONITOR"] end, function()
    ns.MonitorTab:CreatePinnedPopup("OneWoW_Utility_DevTool", L["ADDON_TITLE"])
end)

Reg("popups", 50, function() return L["EDITOR_SHORTCUTS_TITLE"] end, function()
    EditorContent():ShowShortcutsDialog()
end)

Reg("popups", 60, function() return L["NEW_CATEGORY"] end, function()
    EditorContent():ShowNewCategoryDialog()
end)

Reg("confirms", 10, function() return L["MON_LABEL_CPU_PROFILING"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["ADDON_TITLE"],
        message = L["MON_CPU_RELOAD_CONFIRM"],
        buttons = {
            { text = YES },
            { text = NO },
        },
    })
end)

Reg("confirms", 20, function() return L["EDITOR_UNSAVED_TITLE"] end, function()
    EditorContent():ShowUnsavedDialog()
end)

Reg("confirms", 30, function() return DELETE end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = DELETE,
        message = format(L["EDITOR_SNIPPET_DELETE_CONFIRM"], L["ADDON_TITLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)

Reg("confirms", 40, function() return L["EDITOR_CTX_DELETE_CATEGORY"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["EDITOR_CTX_DELETE_CATEGORY"],
        message = format(L["EDITOR_CATEGORY_DELETE_CONFIRM"], L["ADDON_TITLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)

Reg("confirms", 50, function() return L["BTN_CLEAR"] .. " - " .. L["TAB_ERRORS"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["ADDON_TITLE"],
        message = L["DEVTOOL_CONFIRM_CLEAR_ERRORS"],
        buttons = {
            { text = L["BTN_CLEAR"], danger = true },
            { text = CANCEL },
        },
    })
end)

Reg("confirms", 60, function() return L["BTN_CLEAR"] .. " - " .. L["TAB_EVENTS"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["ADDON_TITLE"],
        message = L["DEVTOOL_CONFIRM_CLEAR_EVENTS"],
        buttons = {
            { text = L["BTN_CLEAR"], danger = true },
            { text = CANCEL },
        },
    })
end)

Reg("confirms", 70, function() return RESET .. " - " .. L["TAB_MONITOR"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["ADDON_TITLE"],
        message = L["DEVTOOL_CONFIRM_RESET_MONITOR"],
        buttons = {
            { text = RESET, danger = true },
            { text = CANCEL },
        },
    })
end)

Reg("confirms", 80, function() return L["CLEAR"] .. " - " .. L["TAB_TEXTURES"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["ADDON_TITLE"],
        message = L["DEVTOOL_CONFIRM_CLEAR_COLLECTED"],
        buttons = {
            { text = L["CLEAR"], danger = true },
            { text = CANCEL },
        },
    })
end)
