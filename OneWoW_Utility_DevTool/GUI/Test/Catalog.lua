local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local format = string.format

local UI = ns.UI

local function L()
    return ns.L
end

local function Row(id, file, category, label, open)
    ns.UITest(id, category, label, { file = file, open = open })
end

local function Button(id, file, label, options)
    local spec = OneWoW_GUI:UITestButtonSpec(label, options)
    spec.file = file
    ns.UITest(id, "buttons", label, spec)
end

local function Check(id, file, label, options)
    local spec = OneWoW_GUI:UITestCheckSpec(label, options)
    spec.file = file
    ns.UITest(id, "controls", label, spec)
end

local function Dropdown(id, file, label, options)
    local spec = OneWoW_GUI:UITestDropdownSpec(label, options)
    spec.file = file
    ns.UITest(id, "controls", label, spec)
end

local function Edit(id, file, label, options)
    options = options or {}
    ns.UITest(id, "controls", label, {
        file = file,
        show = function(parent)
            local placeholder = options.placeholder
            if type(placeholder) == "function" then
                placeholder = placeholder()
            end
            local box = OneWoW_GUI:CreateEditBox(parent, {
                width = options.width or 160,
                height = options.height or OneWoW_GUI.Constants.GUI.SEARCH_HEIGHT,
                placeholderText = placeholder or "",
                showClear = options.showClear,
            })
            if options.text then
                local text = options.text
                if type(text) == "function" then
                    text = text()
                end
                box:SetText(text)
            end
            return box
        end,
    })
end

local function OpenTab(tabKey)
    UI:Show()
    UI:RefreshTabs(tabKey)
end

local function Editor()
    UI:Initialize()
    UI:EnsureTabBuilt("editor")
    return UI.tabs.editor.content
end

local screens = {
    { "frame", "GUI/Tabs/FrameInspectorTab.lua" },
    { "events", "GUI/Tabs/EventMonitorTab.lua" },
    { "errors", "GUI/Tabs/ErrorsTab.lua" },
    { "monitor", "GUI/Tabs/MonitorTab.lua" },
    { "globals", "GUI/Tabs/GlobalsBrowserTab.lua" },
    { "textures", "GUI/Tabs/TextureViewerTab.lua" },
    { "fonts", "GUI/Tabs/FontBrowserTab.lua" },
    { "sounds", "GUI/Tabs/SoundBrowserTab.lua" },
    { "colors", "GUI/Tabs/ColorToolsTab.lua" },
    { "layout", "GUI/Tabs/LayoutTab.lua" },
    { "editor", "GUI/Tabs/EditorTab.lua" },
    { "settings", "GUI/Tabs/SettingsTab.lua" },
}
for i = 1, #screens do
    local key, file = screens[i][1], screens[i][2]
    Row("DT-" .. key .. "-M01", file, "main", function()
        return UI:GetTabLabel(key)
    end, function()
        OpenTab(key)
    end)
end

Button("DT-SettingsTab-W01", "GUI/Tabs/SettingsTab.lua", function()
    return L()["SETTINGS_CORE_DEBUG_OPEN"]
end, { height = 24 })
Check("DT-SettingsTab-W02", "GUI/Tabs/SettingsTab.lua", function()
    return L()["SETTINGS_CORE_DEBUG_LOGIN"]
end, { label = L()["SETTINGS_CORE_DEBUG_LOGIN"] })

Row("DT-InstallNotice-D01", "Modules/InstallNotice.lua", "dialogs", function()
    return L()["INSTALL_NOTICE_TITLE"]
end, function()
    ns.InstallNotice:Show(true)
end)

Row("DT-events-D01", "GUI/Tabs/EventMonitorTab.lua", "dialogs", function()
    return L()["DIALOG_TITLE_SELECT_EVENTS"]
end, function()
    UI:ShowEventSelector()
end)

Row("DT-events-D02", "GUI/Tabs/EventMonitorTab.lua", "dialogs", function()
    return L()["EVENT_IMPORT_TITLE"]
end, function()
    UI:ShowEventImportDialog()
end)

Row("DT-MonitorTab-D01", "Modules/MonitorTab.lua", "dialogs", function()
    return L()["MON_PIN_MONITOR"]
end, function()
    ns.MonitorTab:CreatePinnedPopup("OneWoW_Utility_DevTool", L()["ADDON_TITLE"])
end)

Row("DT-editor-D01", "GUI/Tabs/EditorTab.lua", "dialogs", function()
    return L()["EDITOR_SHORTCUTS_TITLE"]
end, function()
    Editor():ShowShortcutsDialog()
end)

Row("DT-editor-D02", "GUI/Tabs/EditorTab.lua", "dialogs", function()
    return L()["NEW_CATEGORY"]
end, function()
    Editor():ShowNewCategoryDialog()
end)

Row("DT-monitor-C01", "GUI/Tabs/MonitorTab.lua", "confirmations", function()
    return L()["MON_LABEL_CPU_PROFILING"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["MON_CPU_RELOAD_CONFIRM"],
        buttons = {
            { text = YES },
            { text = NO },
        },
    })
end)

Row("DT-editor-C01", "GUI/Tabs/EditorTab.lua", "confirmations", function()
    return L()["EDITOR_UNSAVED_TITLE"]
end, function()
    Editor():ShowUnsavedDialog()
end)

Row("DT-editor-C02", "GUI/Tabs/EditorTab.lua", "confirmations", function()
    return DELETE
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = DELETE,
        message = format(L()["EDITOR_SNIPPET_DELETE_CONFIRM"], L()["ADDON_TITLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)

Row("DT-editor-C03", "GUI/Tabs/EditorTab.lua", "confirmations", function()
    return L()["EDITOR_CTX_DELETE_CATEGORY"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["EDITOR_CTX_DELETE_CATEGORY"],
        message = format(L()["EDITOR_CATEGORY_DELETE_CONFIRM"], L()["ADDON_TITLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)

Row("DT-errors-C01", "GUI/Tabs/ErrorsTab.lua", "confirmations", function()
    return L()["BTN_CLEAR"] .. " - " .. L()["TAB_ERRORS"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["DEVTOOL_CONFIRM_CLEAR_ERRORS"],
        buttons = {
            { text = L()["BTN_CLEAR"], danger = true },
            { text = CANCEL },
        },
    })
end)

Row("DT-events-C01", "GUI/Tabs/EventMonitorTab.lua", "confirmations", function()
    return L()["BTN_CLEAR"] .. " - " .. L()["TAB_EVENTS"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["DEVTOOL_CONFIRM_CLEAR_EVENTS"],
        buttons = {
            { text = L()["BTN_CLEAR"], danger = true },
            { text = CANCEL },
        },
    })
end)

Row("DT-monitor-C02", "GUI/Tabs/MonitorTab.lua", "confirmations", function()
    return RESET .. " - " .. L()["TAB_MONITOR"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["DEVTOOL_CONFIRM_RESET_MONITOR"],
        buttons = {
            { text = RESET, danger = true },
            { text = CANCEL },
        },
    })
end)

Row("DT-textures-C01", "GUI/Tabs/TextureViewerTab.lua", "confirmations", function()
    return L()["CLEAR"] .. " - " .. L()["TAB_TEXTURES"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["DEVTOOL_CONFIRM_CLEAR_COLLECTED"],
        buttons = {
            { text = L()["CLEAR"], danger = true },
            { text = CANCEL },
        },
    })
end)

Button("DT-ColorToolsTab-W01", "GUI/Tabs/ColorToolsTab.lua", function() return "FFFFFF" end, { text = "FFFFFF" })
Button("DT-EditorTab-W01", "GUI/Tabs/EditorTab.lua", function() return NEW end, { text = NEW })
Button("DT-EditorTab-W02", "GUI/Tabs/EditorTab.lua", function() return L()["RENAME"] end, { text = L()["RENAME"] })
Button("DT-EditorTab-W03", "GUI/Tabs/EditorTab.lua", function() return L()["DUPLICATE"] end, { text = L()["DUPLICATE"] })
Button("DT-EditorTab-W04", "GUI/Tabs/EditorTab.lua", function() return SAVE end, { text = SAVE })
Button("DT-EditorTab-W05", "GUI/Tabs/EditorTab.lua", function() return DELETE end, { text = DELETE, danger = true })
Button("DT-EditorTab-W06", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_BTN_RUN"] end, { text = L()["EDITOR_BTN_RUN"] })
Button("DT-EditorTab-W07", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_BTN_AUTOSAVE"] end, { text = L()["EDITOR_BTN_AUTOSAVE"], toggleable = true })
Button("DT-EditorTab-W10", "GUI/Tabs/EditorTab.lua", function() return NEXT end, { text = NEXT })
Button("DT-EditorTab-W11", "GUI/Tabs/EditorTab.lua", function() return PREV end, { text = PREV })
Button("DT-EditorTab-W12", "GUI/Tabs/EditorTab.lua", function() return REPLACE end, { text = REPLACE })
Button("DT-EditorTab-W13", "GUI/Tabs/EditorTab.lua", function() return ALL end, { text = ALL })
Button("DT-EditorTab-W14", "GUI/Tabs/EditorTab.lua", function() return CLOSE end, { text = CLOSE })
Button("DT-EditorTab-W15", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_BTN_CLEAR_OUTPUT"] end, { text = L()["EDITOR_BTN_CLEAR_OUTPUT"] })
Button("DT-EditorTab-W16", "GUI/Tabs/EditorTab.lua", function() return L()["COPY_DEFAULT_TITLE"] end, { text = L()["COPY_DEFAULT_TITLE"] })
Button("DT-EditorTab-W17", "GUI/Tabs/EditorTab.lua", function() return L()["NEW_CATEGORY"] end, { text = L()["NEW_CATEGORY"] })
Button("DT-EditorTab-W18", "GUI/Tabs/EditorTab.lua", function() return HELP_LABEL end, { text = HELP_LABEL })
Dropdown("DT-EditorTab-C01", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_LABEL_INDENT"] end, {
    text = function() return L()["EDITOR_LABEL_INDENT"] .. " 4" end,
    width = 96,
    height = 24,
})
Dropdown("DT-EditorTab-C02", "GUI/Tabs/EditorTab.lua", function() return L()["FONT_LABEL_SIZE"] end, {
    text = function() return L()["FONT_LABEL_SIZE"] .. " 12" end,
    width = 96,
    height = 24,
})
Edit("DT-EditorTab-C03", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_BTN_AUTOSAVE"] end, {
    width = 30,
    showClear = false,
    text = "5",
})
Edit("DT-EditorTab-C04", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_FIND_PLACEHOLDER"] end, {
    width = 150,
    placeholder = function() return L()["EDITOR_FIND_PLACEHOLDER"] end,
})
Edit("DT-EditorTab-C05", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_REPLACE_PLACEHOLDER"] end, {
    width = 120,
    placeholder = function() return L()["EDITOR_REPLACE_PLACEHOLDER"] end,
})
Edit("DT-EditorTab-C06", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_PROMPT_COMMAND"] end, {
    placeholder = function() return L()["EDITOR_PROMPT_COMMAND"] end,
})
Edit("DT-EditorTab-C07", "GUI/Tabs/EditorTab.lua", function() return L()["EDITOR_NEW_CATEGORY_PLACEHOLDER"] end, {
    placeholder = function() return L()["EDITOR_NEW_CATEGORY_PLACEHOLDER"] end,
})
ns.UITest("DT-EditorTab-C08", "controls", function() return L()["TAB_EDITOR"] end, {
    file = "GUI/Tabs/EditorTab.lua",
    show = function(parent)
        local scroll = OneWoW_GUI:CreateScrollEditBox(parent, {
            fontSize = 12,
        })
        scroll:ClearAllPoints()
        scroll:SetSize(220, 72)
        return scroll
    end,
})
Button("DT-ErrorsTab-W01", "GUI/Tabs/ErrorsTab.lua", function() return L()["BTN_CLEAR"] end, { text = L()["BTN_CLEAR"], danger = true })
Check("DT-ErrorsTab-W02", "GUI/Tabs/ErrorsTab.lua", function() return L()["ERR_CLEAR_ON_RELOAD"] end, { label = L()["ERR_CLEAR_ON_RELOAD"] })
Check("DT-ErrorsTab-W06", "GUI/Tabs/ErrorsTab.lua", function() return L()["ERR_DEVMODE"] end, { label = L()["ERR_DEVMODE"] })
Check("DT-ErrorsTab-W07", "GUI/Tabs/ErrorsTab.lua", function() return L()["ERR_DEVMODE_FLASH"] end, { label = L()["ERR_DEVMODE_FLASH"] })
Button("DT-ErrorsTab-W08", "GUI/Tabs/ErrorsTab.lua", function() return L()["BTN_COPY_ERROR"] end, { text = L()["BTN_COPY_ERROR"] })
Button("DT-ErrorsTab-W09", "GUI/Tabs/ErrorsTab.lua", function() return L()["BTN_COPY_DETAILS"] end, { text = L()["BTN_COPY_DETAILS"] })
Button("DT-ErrorsTab-W10", "GUI/Tabs/ErrorsTab.lua", function() return L()["BTN_TOGGLE_ANALYSIS"] end, { text = L()["BTN_TOGGLE_ANALYSIS"] })
Button("DT-EventMonitorTab-W01", "GUI/Tabs/EventMonitorTab.lua", function() return START end, { text = START, toggleable = true })
Button("DT-EventMonitorTab-W02", "GUI/Tabs/EventMonitorTab.lua", function() return L()["PAUSE"] end, { text = L()["PAUSE"], toggleable = true })
Button("DT-EventMonitorTab-W03", "GUI/Tabs/EventMonitorTab.lua", function() return L()["BTN_CLEAR"] end, { text = L()["BTN_CLEAR"], danger = true })
Button("DT-EventMonitorTab-W04", "GUI/Tabs/EventMonitorTab.lua", function() return L()["BTN_SELECT_EVENTS"] end, { text = L()["BTN_SELECT_EVENTS"] })
Button("DT-EventMonitorTab-W05", "GUI/Tabs/EventMonitorTab.lua", function() return L()["BTN_IMPORT_EVENTS"] end, { text = L()["BTN_IMPORT_EVENTS"] })
Button("DT-EventMonitorTab-W06", "GUI/Tabs/EventMonitorTab.lua", function() return L()["BTN_FIREHOSE"] end, { text = L()["BTN_FIREHOSE"], toggleable = true })
Button("DT-EventMonitorTab-W07", "GUI/Tabs/EventMonitorTab.lua", function() return L()["BTN_COMMON_EVENTS"] end, { text = L()["BTN_COMMON_EVENTS"] })
Button("DT-EventMonitorTab-W08", "GUI/Tabs/EventMonitorTab.lua", function() return L()["BTN_SELECT_ALL"] end, { text = L()["BTN_SELECT_ALL"] })
Button("DT-EventMonitorTab-W09", "GUI/Tabs/EventMonitorTab.lua", function() return CLEAR_ALL end, { text = CLEAR_ALL })
Button("DT-EventMonitorTab-W10", "GUI/Tabs/EventMonitorTab.lua", function() return ADD end, { text = ADD })
Button("DT-FontBrowserTab-W01", "GUI/Tabs/FontBrowserTab.lua", function() return FAVORITES end, { text = FAVORITES, toggleable = true })
Button("DT-FontBrowserTab-W02", "GUI/Tabs/FontBrowserTab.lua", function() return L()["BTN_BOOKMARK"] end, { text = L()["BTN_BOOKMARK"], toggleable = true })
Button("DT-FontBrowserTab-W03", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_BTN_COMPARE"] end, { text = L()["FONT_BTN_COMPARE"], toggleable = true })
Button("DT-FontBrowserTab-W04", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_SAMPLE_NUMBERS"] end, { text = L()["FONT_SAMPLE_NUMBERS"], height = 20 })
Button("DT-FontBrowserTab-W05", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_SAMPLE_LONG"] end, { text = L()["FONT_SAMPLE_LONG"], height = 20 })
Button("DT-FontBrowserTab-W06", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_SAMPLE_LATIN"] end, { text = L()["FONT_SAMPLE_LATIN"], height = 20 })
Button("DT-FontBrowserTab-W07", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_FLAG_OUTLINE"] end, { text = L()["FONT_FLAG_OUTLINE"], height = 18, toggleable = true })
Button("DT-FontBrowserTab-W08", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_FLAG_THICK"] end, { text = L()["FONT_FLAG_THICK"], height = 18, toggleable = true })
Button("DT-FontBrowserTab-W09", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_FLAG_MONO"] end, { text = L()["FONT_FLAG_MONO"], height = 18, toggleable = true })
Button("DT-FontBrowserTab-W10", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_BTN_RESET"] end, { text = L()["FONT_BTN_RESET"] })
Dropdown("DT-FontBrowserTab-W11", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_WIDGET_SIZE"] end, {
    text = function() return L()["FONT_WIDGET_SIZE_NONE"] end,
    width = 160,
    height = 24,
})
Button("DT-FontBrowserTab-W12", "GUI/Tabs/FontBrowserTab.lua", function() return NAME end, { text = NAME })
Button("DT-FontBrowserTab-W13", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_BTN_COPY_SET_FONT"] end, { text = L()["FONT_BTN_COPY_SET_FONT"] })
Button("DT-FontBrowserTab-W14", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_BTN_COPY_SNIPPET"] end, { text = L()["FONT_BTN_COPY_SNIPPET"] })
Button("DT-FontBrowserTab-W15", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_BTN_COPY_CREATE_FONT"] end, { text = L()["FONT_BTN_COPY_CREATE_FONT"] })
Edit("DT-FontBrowserTab-C01", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_SEARCH_PLACEHOLDER"] end, {
    width = 160,
    placeholder = function() return L()["FONT_SEARCH_PLACEHOLDER"] end,
})
Edit("DT-FontBrowserTab-C02", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SAMPLE_TEXT"] end, { showClear = false })
Edit("DT-FontBrowserTab-C03", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SPACING"] end, { width = 32, height = 18, showClear = false, text = "0" })
Edit("DT-FontBrowserTab-C04", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_ALPHA"] end, { width = 36, height = 18, showClear = false, text = "1.00" })
Edit("DT-FontBrowserTab-C05", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SIZE"] end, { width = 40, height = 18, showClear = false, text = "12" })
Edit("DT-FontBrowserTab-C06", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_TEXT_COLOR"] .. " " .. L()["FONT_CHANNEL_R"] end, { width = 36, height = 18, showClear = false, text = "1.00" })
Edit("DT-FontBrowserTab-C07", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_TEXT_COLOR"] .. " " .. L()["FONT_CHANNEL_G"] end, { width = 36, height = 18, showClear = false, text = "1.00" })
Edit("DT-FontBrowserTab-C08", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_TEXT_COLOR"] .. " " .. L()["FONT_CHANNEL_B"] end, { width = 36, height = 18, showClear = false, text = "1.00" })
Edit("DT-FontBrowserTab-C09", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_TEXT_COLOR"] .. " " .. L()["FONT_CHANNEL_A"] end, { width = 36, height = 18, showClear = false, text = "1.00" })
Edit("DT-FontBrowserTab-C10", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SHADOW_COLOR"] .. " " .. L()["FONT_CHANNEL_R"] end, { width = 36, height = 18, showClear = false, text = "0.00" })
Edit("DT-FontBrowserTab-C11", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SHADOW_COLOR"] .. " " .. L()["FONT_CHANNEL_G"] end, { width = 36, height = 18, showClear = false, text = "0.00" })
Edit("DT-FontBrowserTab-C12", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SHADOW_COLOR"] .. " " .. L()["FONT_CHANNEL_B"] end, { width = 36, height = 18, showClear = false, text = "0.00" })
Edit("DT-FontBrowserTab-C13", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SHADOW_COLOR"] .. " " .. L()["FONT_CHANNEL_A"] end, { width = 36, height = 18, showClear = false, text = "1.00" })
Edit("DT-FontBrowserTab-C14", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SHADOW_OFFSET"] .. " " .. L()["FONT_CHANNEL_X"] end, { width = 32, height = 18, showClear = false, text = "0" })
Edit("DT-FontBrowserTab-C15", "GUI/Tabs/FontBrowserTab.lua", function() return L()["FONT_LABEL_SHADOW_OFFSET"] .. " " .. L()["FONT_CHANNEL_Y"] end, { width = 32, height = 18, showClear = false, text = "0" })
ns.UITest("DT-FontBrowserTab-C16", "controls", function() return L()["FONT_PREVIEW_BG_SWATCH"] end, {
    file = "GUI/Tabs/FontBrowserTab.lua",
    show = function(parent)
        return OneWoW_GUI:CreateColorSwatch(parent, {
            size = 22,
            hasOpacity = true,
            getColor = function()
                return OneWoW_GUI:GetThemeColor("BG_TERTIARY")
            end,
            getOpacity = function()
                return 1
            end,
            onColorChanged = function() end,
            onOpacityChanged = function() end,
        })
    end,
})
Button("DT-FrameInspectorTab-W01", "GUI/Tabs/FrameInspectorTab.lua", function() return L()["BTN_PICK_FRAME"] end, { text = L()["BTN_PICK_FRAME"] })
Button("DT-FrameInspectorTab-W02", "GUI/Tabs/FrameInspectorTab.lua", function() return SEARCH end, { text = SEARCH })
Button("DT-FrameInspectorTab-W03", "GUI/Tabs/FrameInspectorTab.lua", function() return L()["BTN_COPY_DETAILS"] end, { text = L()["BTN_COPY_DETAILS"] })
Button("DT-FrameInspectorTab-W04", "GUI/Tabs/FrameInspectorTab.lua", function() return L()["BTN_COPY_DETAILS"] end, { text = L()["BTN_COPY_DETAILS"] })
Button("DT-GlobalsBrowserTab-W02", "GUI/Tabs/GlobalsBrowserTab.lua", function() return REFRESH end, { text = REFRESH })
Button("DT-GlobalsBrowserTab-W03", "GUI/Tabs/GlobalsBrowserTab.lua", function() return FAVORITES end, { text = FAVORITES, toggleable = true })
Button("DT-GlobalsBrowserTab-W04", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["BTN_BOOKMARK"] end, { text = L()["BTN_BOOKMARK"], toggleable = true })
Check("DT-GlobalsBrowserTab-W05", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["GLOBALS_TOGGLE_NOISY_ROOTS"] end, { label = L()["GLOBALS_TOGGLE_NOISY_ROOTS"] })
Button("DT-GlobalsBrowserTab-W06", "GUI/Tabs/GlobalsBrowserTab.lua", function() return HOME end, { text = HOME })
Button("DT-GlobalsBrowserTab-W07", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["UP"] end, { text = L()["UP"] })
Button("DT-GlobalsBrowserTab-W08", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["GLOBALS_BTN_COLLAPSE_ALL"] end, { text = L()["GLOBALS_BTN_COLLAPSE_ALL"] })
Button("DT-GlobalsBrowserTab-W09", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["GLOBALS_BTN_EXPAND_ALL"] end, { text = L()["GLOBALS_BTN_EXPAND_ALL"] })
Button("DT-GlobalsBrowserTab-W10", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["GLOBALS_BTN_COPY_REFERENCE"] end, { text = L()["GLOBALS_BTN_COPY_REFERENCE"] })
Button("DT-GlobalsBrowserTab-W11", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["GLOBALS_BTN_COPY_VALUE"] end, { text = L()["GLOBALS_BTN_COPY_VALUE"] })
Edit("DT-GlobalsBrowserTab-C01", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["FILTER"] end, {
    width = 180,
    placeholder = function() return L()["FILTER"] end,
})
Dropdown("DT-GlobalsBrowserTab-C02", "GUI/Tabs/GlobalsBrowserTab.lua", function() return ALL end, {
    text = function() return ALL end,
    width = 120,
    height = OneWoW_GUI.Constants.GUI.SEARCH_HEIGHT,
})
Edit("DT-GlobalsBrowserTab-C03", "GUI/Tabs/GlobalsBrowserTab.lua", function() return L()["GLOBALS_SEARCH_TREE_PLACEHOLDER"] end, {
    width = 120,
    placeholder = function() return L()["GLOBALS_SEARCH_TREE_PLACEHOLDER"] end,
})
Button("DT-LayoutTab-W01", "GUI/Tabs/LayoutTab.lua", function() return L()["BTN_TOGGLE_GRID"] end, { text = L()["BTN_TOGGLE_GRID"], toggleable = true })
Button("DT-LayoutTab-W02", "GUI/Tabs/LayoutTab.lua", function() return L()["BTN_TOGGLE_CENTER"] end, { text = L()["BTN_TOGGLE_CENTER"], toggleable = true })
Button("DT-MonitorTab-W01", "GUI/Tabs/MonitorTab.lua", function() return L()["MON_BTN_PLAY"] end, { text = L()["MON_BTN_PLAY"], toggleable = true })
Button("DT-MonitorTab-W02", "GUI/Tabs/MonitorTab.lua", function() return L()["STOP"] end, { text = L()["STOP"] })
Button("DT-MonitorTab-W03", "GUI/Tabs/MonitorTab.lua", function() return UPDATE end, { text = UPDATE })
Button("DT-MonitorTab-W04", "GUI/Tabs/MonitorTab.lua", function() return RESET end, { text = RESET, danger = true })
Check("DT-MonitorTab-W05", "GUI/Tabs/MonitorTab.lua", function() return L()["MON_LABEL_CPU_PROFILING"] end, { label = L()["MON_LABEL_CPU_PROFILING"] })
Check("DT-MonitorTab-W06", "GUI/Tabs/MonitorTab.lua", function() return L()["MON_LABEL_SHOW_ON_LOAD"] end, { label = L()["MON_LABEL_SHOW_ON_LOAD"] })
Check("DT-MonitorTab-W07", "GUI/Tabs/MonitorTab.lua", function() return L()["MON_LABEL_SHOW_ENABLED"] end, { label = L()["MON_LABEL_SHOW_ENABLED"] })
Edit("DT-MonitorTab-C01", "GUI/Tabs/MonitorTab.lua", function() return L()["FILTER"] end, {
    width = 150,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
    placeholder = function() return L()["FILTER"] end,
})
Dropdown("DT-MonitorTab-C02", "GUI/Tabs/MonitorTab.lua", function()
    return format(L()["MON_VIEW_BUTTON"], L()["MON_PRESET_BALANCED"])
end, {
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
})
Button("DT-SoundBrowserTab-W04", "GUI/Tabs/SoundBrowserTab.lua", function() return FAVORITES end, { text = FAVORITES, toggleable = true, minWidth = 64 })
Button("DT-SoundBrowserTab-W05", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["BTN_BOOKMARK"] end, { text = L()["BTN_BOOKMARK"], toggleable = true, minWidth = 64 })
Check("DT-SoundBrowserTab-W07", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_CVAR_MUSIC_LABEL"] end, { label = L()["SOUND_CVAR_MUSIC_LABEL"] })
Check("DT-SoundBrowserTab-W08", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_CVAR_AMBIENCE_LABEL"] end, { label = L()["SOUND_CVAR_AMBIENCE_LABEL"] })
Button("DT-SoundBrowserTab-W09", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_PLAY"] end, { text = L()["SOUND_BTN_PLAY"], minWidth = 48 })
Button("DT-SoundBrowserTab-W10", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["STOP"] end, { text = L()["STOP"], minWidth = 48 })
Button("DT-SoundBrowserTab-W12", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_PLAY"] end, { text = L()["SOUND_BTN_PLAY"], minWidth = 48 })
Button("DT-SoundBrowserTab-W13", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_COPY_KIT"] end, { text = L()["SOUND_BTN_COPY_KIT"], minWidth = 56 })
Button("DT-SoundBrowserTab-W14", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_COPY_PLAY_SOUND"] end, { text = L()["SOUND_BTN_COPY_PLAY_SOUND"], minWidth = 72 })
Button("DT-SoundBrowserTab-W15", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_COPY_FDID"] end, { text = L()["SOUND_BTN_COPY_FDID"], minWidth = 44 })
Button("DT-SoundBrowserTab-W16", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_COPY_PATH"] end, { text = L()["SOUND_BTN_COPY_PATH"], minWidth = 44 })
Button("DT-SoundBrowserTab-W17", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["FONT_BTN_COPY_SNIPPET"] end, { text = L()["FONT_BTN_COPY_SNIPPET"], minWidth = 52 })
Button("DT-SoundBrowserTab-W18", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_BTN_MANUAL"] end, { text = L()["SOUND_BTN_MANUAL"], toggleable = true, minWidth = 56 })
Dropdown("DT-SoundBrowserTab-C01", "GUI/Tabs/SoundBrowserTab.lua", function() return CATEGORY end, {
    text = function() return CATEGORY end,
    width = 140,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
})
Dropdown("DT-SoundBrowserTab-C02", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_DD_PICK_SUB"] end, {
    text = function() return L()["SOUND_DD_PICK_SUB"] end,
    width = 160,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
})
Edit("DT-SoundBrowserTab-C03", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["FILTER"] end, {
    width = 132,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
    placeholder = function() return L()["FILTER"] end,
})
Dropdown("DT-SoundBrowserTab-C04", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_SEARCH_SCOPE_CURRENT"] end, {
    text = function() return L()["SOUND_SEARCH_SCOPE_CURRENT"] end,
    width = 110,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
})
Dropdown("DT-SoundBrowserTab-C05", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_LABEL_CHANNEL"] end, {
    text = function() return "SFX" end,
    width = 120,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
})
Dropdown("DT-SoundBrowserTab-C06", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_MANUAL_MODE_FDID"] end, {
    text = function() return L()["SOUND_MANUAL_MODE_FDID"] end,
    width = 130,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
})
Edit("DT-SoundBrowserTab-C07", "GUI/Tabs/SoundBrowserTab.lua", function() return L()["SOUND_MANUAL_PLACEHOLDER"] end, {
    width = 200,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
    placeholder = function() return L()["SOUND_MANUAL_PLACEHOLDER"] end,
})
Button("DT-TextureViewerTab-W01", "GUI/Tabs/TextureViewerTab.lua", function() return L()["TEXTURE_VIEW_BY_SHEET"] end, { text = L()["TEXTURE_VIEW_BY_SHEET"], toggleable = true })
Button("DT-TextureViewerTab-W02", "GUI/Tabs/TextureViewerTab.lua", function() return L()["TEXTURE_VIEW_BY_ATLAS"] end, { text = L()["TEXTURE_VIEW_BY_ATLAS"], toggleable = true })
Button("DT-TextureViewerTab-W03", "GUI/Tabs/TextureViewerTab.lua", function() return FAVORITES end, { text = FAVORITES, toggleable = true })
Button("DT-TextureViewerTab-W04", "GUI/Tabs/TextureViewerTab.lua", function() return L()["BTN_BOOKMARK"] end, { text = L()["BTN_BOOKMARK"], toggleable = true })
Button("DT-TextureViewerTab-W05", "GUI/Tabs/TextureViewerTab.lua", function() return L()["TEXTURE_BTN_MANUAL"] end, { text = L()["TEXTURE_BTN_MANUAL"], toggleable = true })
Button("DT-TextureViewerTab-W06", "GUI/Tabs/TextureViewerTab.lua", function() return L()["BTN_ZOOM_IN"] end, { text = L()["BTN_ZOOM_IN"] })
Button("DT-TextureViewerTab-W07", "GUI/Tabs/TextureViewerTab.lua", function() return L()["BTN_ZOOM_OUT"] end, { text = L()["BTN_ZOOM_OUT"] })
Button("DT-TextureViewerTab-W08", "GUI/Tabs/TextureViewerTab.lua", function() return RESET end, { text = RESET })
Button("DT-TextureViewerTab-W09", "GUI/Tabs/TextureViewerTab.lua", function() return APPLY end, { text = APPLY })
Button("DT-TextureViewerTab-W10", "GUI/Tabs/TextureViewerTab.lua", function() return L()["CLEAR"] end, { text = L()["CLEAR"], danger = true })
Button("DT-TextureViewerTab-W11", "GUI/Tabs/TextureViewerTab.lua", function() return L()["COPY_DEFAULT_TITLE"] end, { text = L()["COPY_DEFAULT_TITLE"] })
Button("DT-TextureViewerTab-W12", "GUI/Tabs/TextureViewerTab.lua", function() return NAME end, { text = NAME })
Button("DT-TextureViewerTab-W13", "GUI/Tabs/TextureViewerTab.lua", function() return L()["FONT_BTN_COPY_SNIPPET"] end, { text = L()["FONT_BTN_COPY_SNIPPET"] })
Button("DT-TextureViewerTab-W14", "GUI/Tabs/TextureViewerTab.lua", function() return L()["TEXTURE_BTN_COPY_COORDS"] end, { text = L()["TEXTURE_BTN_COPY_COORDS"] })
Edit("DT-TextureViewerTab-C01", "GUI/Tabs/TextureViewerTab.lua", function() return L()["FILTER"] end, {
    width = 160,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
    placeholder = function() return L()["FILTER"] end,
})
Edit("DT-TextureViewerTab-C02", "GUI/Tabs/TextureViewerTab.lua", function() return L()["TEXTURE_MANUAL_PLACEHOLDER"] end, {
    width = OneWoW_GUI.Constants.GUI.SEARCH_WIDTH,
    height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
    placeholder = function() return L()["TEXTURE_MANUAL_PLACEHOLDER"] end,
})
Row("DT-ErrorFloat-M01", "Modules/ErrorFloat.lua", "main", function()
    return L()["ERR_DEVMODE"]
end, function()
    ns.ErrorFloat:ShowNow(nil, false, true)
end)
Button("DT-ErrorFloat-W01", "Modules/ErrorFloat.lua", function() return L()["BTN_COPY_DETAILS"] end, {
    text = L()["BTN_COPY_DETAILS"],
    height = 18,
    minWidth = 40,
    paddingX = 12,
})

local MAIN_FILE = "GUI/MainWindow.lua"

Row("DT-MainWindow-M01", MAIN_FILE, "main", function()
    return L()["ADDON_TITLE"]
end, function()
    UI:Show()
end)

local mainTabs = {
    "frame",
    "events",
    "errors",
    "monitor",
    "globals",
    "textures",
    "fonts",
    "sounds",
    "colors",
    "layout",
    "editor",
    "settings",
    "uitest",
}
for i = 1, #mainTabs do
    local tabKey = mainTabs[i]
    Button("DT-MainWindow-W" .. format("%02d", i), MAIN_FILE, function()
        return UI:GetTabLabel(tabKey)
    end, {
        height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
        toggleable = true,
    })
end

ns.UITest("DT-MainWindow-W14", "buttons", function()
    return L()["FI_RESIZE_BOUNDS"]
end, {
    file = MAIN_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateResizeGrip(parent, {
            onMouseDown = function() end,
            onMouseUp = function() end,
        })
    end,
})

Row("DT-FramePicker-D01", "Modules/FramePicker.lua", "dialogs", function()
    return L()["FRAME_PICKER_TITLE"]
end, function()
    ns.FramePicker:Start()
end)

ns.UITest("DT-FrameTree-W01", "buttons", function()
    return L()["LABEL_ANONYMOUS"]
end, {
    file = "Modules/FrameTree.lua",
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            clips = true,
            width = 240,
        })
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:Hide()

        local xs = OneWoW_GUI:GetSpacing("XS")
        local toggleW = OneWoW_GUI:GetSpacing("LG")

        local toggle = OneWoW_GUI:CreateFS(btn, 12)
        toggle:SetJustifyH("CENTER")
        toggle:SetPoint("LEFT", btn, "LEFT", 0, 0)
        toggle:SetWidth(toggleW)
        toggle:SetText("+")
        OneWoW_GUI:BindThemeColor(toggle, "text", "TEXT_SECONDARY")

        local nameText = OneWoW_GUI:CreateFS(btn, 12)
        nameText:SetJustifyH("LEFT")
        nameText:SetWordWrap(false)
        nameText:SetPoint("LEFT", toggle, "RIGHT", xs, 0)
        nameText:SetText(L()["LABEL_ANONYMOUS"])
        OneWoW_GUI:BindThemeColor(nameText, "text", "TEXT_PRIMARY")
        local nameW = nameText:GetUnboundedStringWidth()
        if not nameW or nameW < 1 then
            nameW = nameText:GetStringWidth() or 1
        end
        nameText:SetWidth(math.max(1, nameW))

        local typeText = OneWoW_GUI:CreateFS(btn, 12)
        typeText:SetJustifyH("LEFT")
        typeText:SetWordWrap(false)
        typeText:SetPoint("LEFT", nameText, "RIGHT", xs, 0)
        typeText:SetText(" (" .. UNKNOWN .. ")")
        OneWoW_GUI:BindThemeColor(typeText, "text", "TEXT_MUTED")

        local measured = nameText:GetStringHeight()
        local rowH = 16
        if measured and measured > 1 then
            rowH = math.ceil(measured + xs)
        end
        btn:SetHeight(rowH)
        return btn
    end,
})
