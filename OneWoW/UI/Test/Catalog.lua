local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local format = string.format

local UI = ns.UI

local function L()
    return ns.L
end

local function Sample()
    return L()["UITEST_SAMPLE"]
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

local function OpenSettings(subtab)
    UI:Show("settings")
    UI:SelectSubTab("settings", subtab)
end

ns.UITest("CORE-Layout-TitleActions", "buttons", function() return CONTEXT_ACTION_LABEL_MORE_ACTIONS end, {
    file = "GUI/Layout.lua",
    show = function(parent)
        local button = OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\_1wUsed\\menu.png",
            size = 22,
        })
        OneWoW_GUI:BindThemeColor(button.icon, "vertex", "TEXT_PRIMARY")
        OneWoW_GUI:BindThemeColor(button:GetPushedTexture(), "vertex", "ACCENT_PRIMARY")
        return button
    end,
})

Row("CORE-t-home-M01", "UI/t-home.lua", "main", function() return L()["HOME_TAB"] end, function()
    UI:Show("home")
end)
Row("CORE-t-settings-M01", "UI/t-settings.lua", "main", function() return DISPLAY end, function()
    OpenSettings("settings")
end)
Row("CORE-t-rolesandalts-M01", "UI/t-rolesandalts.lua", "main", function() return L()["ROLES_ALTS_SUBTAB"] end, function()
    OpenSettings("rolesandalts")
end)
Row("CORE-t-searchshortcuts-M01", "UI/t-searchshortcuts.lua", "main", function() return L()["SEARCH_SHORTCUTS_SUBTAB"] end, function()
    OpenSettings("searchshortcuts")
end)
Row("CORE-t-profiles-M01", "UI/t-profiles.lua", "main", function() return L()["PROFILES_SUBTAB"] end, function()
    OpenSettings("profiles")
end)
Row("CORE-t-charprofiles-M01", "UI/t-charprofiles.lua", "main", function() return L()["PROFILES_CHAR_TITLE"] end, function()
    OpenSettings("profiles")
end)
Row("CORE-t-managefeatures-M01", "UI/t-managefeatures.lua", "main", function() return L()["MANAGE_FEATURES_SUBTAB"] end, function()
    OpenSettings("managefeatures")
end)
Row("CORE-t-bugreport-M01", "UI/t-bugreport.lua", "main", function() return L()["BUG_REPORT_SUBTAB"] end, function()
    OpenSettings("bugreport")
end)
Dropdown("CORE-t-bugreport-W01", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_FEATURE"] end, { text = function() return L()["ADDON_TITLE"] end, width = 220 })
Dropdown("CORE-t-bugreport-W02", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_FREQ"] end, { text = function() return L()["BUG_REPORT_FREQ_ONCE"] end, width = 220 })
Button("CORE-t-bugreport-W03", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_COPY_BTN"] end, { text = L()["BUG_REPORT_COPY_BTN"], height = 28 })
Button("CORE-t-bugreport-W04", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_COPY_DISCORD"] end, { text = L()["BUG_REPORT_COPY_DISCORD"], height = 26 })
Button("CORE-t-bugreport-W05", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_COPY_GITHUB"] end, { text = L()["BUG_REPORT_COPY_GITHUB"], height = 26 })
Button("CORE-t-bugreport-W06", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_START_DEBUG"] end, { text = L()["BUG_REPORT_START_DEBUG"], height = 28, danger = true })
Button("CORE-t-bugreport-W07", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_STOP_DEBUG"] end, { text = L()["BUG_REPORT_STOP_DEBUG"], height = 28 })
Button("CORE-t-bugreport-W08", "UI/t-bugreport.lua", function() return L()["BUG_REPORT_MAKE_REPORT"] end, { text = L()["BUG_REPORT_MAKE_REPORT"], height = 28 })
Button("CORE-t-bugreport-W09", "UI/t-bugreport.lua", function() return L()["FEATURE_GET_COPY"] end, { text = L()["FEATURE_GET_COPY"], height = 22 })

Row("CORE-WhatsNew-D01", "Core/WhatsNew.lua", "dialogs", function() return L()["HOME_WHATS_NEW"] end, function()
    ns.WhatsNew:Show(true)
end)
ns.UITest("CORE-IconPicker-D01", "dialogs", function() return L()["ICON_DESIGNER"] end, {
    file = "GUI/IconPickerDialog.lua",
    preview = false,
    open = function() OneWoW_GUI:ShowIconPickerDialog() end,
})
ns.UITest("CORE-ColorPicker-D01", "dialogs", function() return COLOR_PICKER end, {
    file = "GUI/ColorPicker.lua",
    preview = false,
    open = function()
        local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        OneWoW_GUI:ShowColorPicker({ r = r, g = g, b = b, opacity = 0.75 })
    end,
})
Row("CORE-DebugPanel-D01", "UI/DebugPanel.lua", "dialogs", function() return L()["DEBUG_PANEL_TITLE"] end, function()
    ns.DebugPanel:Show()
end)
Row("CORE-IconDesignerReview-D01", "UI/IconDesignerReview.lua", "dialogs", function() return L()["DEBUG_IDR_TITLE"] end, function()
    ns.IconDesignerReview:Show()
end)
Check("CORE-DebugPanel-W01", "UI/DebugPanel.lua", function() return L()["DEBUG_ICON_WATCH"] end, { label = L()["DEBUG_ICON_WATCH"] })
Check("CORE-DebugPanel-W02", "UI/DebugPanel.lua", function() return L()["DEBUG_MISSING_PINK"] end, { label = L()["DEBUG_MISSING_PINK"] })
Row("CORE-FirstRunWizard-D01", "Core/FirstRunWizard.lua", "dialogs", function() return L()["WIZARD_TITLE"] end, function()
    ns.FirstRun:ShowWizard()
end)
Row("CORE-VersionCheck-D01", "Core/VersionCheck.lua", "dialogs", function() return L()["VERSION_CHECK_POPUP_TITLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        addonTitle = L()["ADDON_TITLE"],
        title = L()["VERSION_CHECK_POPUP_TITLE"],
        message = format(L()["VERSION_CHECK_POPUP_BODY"], "1", "2"),
        width = 480,
        showBrand = true,
        checkbox = { label = L()["VERSION_CHECK_DONT_SHOW"], wrap = true },
        buttons = { { text = CLOSE } },
    })
end)
Row("CORE-CopyPaste-D01", "Core/CopyPaste.lua", "dialogs", function() return L()["UITEST_COPY_LINK"] end, function()
    OneWoW_GUI:ShowCopyURLDialog(L()["LINK_ONEWOW_HOME"], "https://onewow.net/")
end)
Row("CORE-CopyPaste-D02", "Core/CopyPaste.lua", "dialogs", function() return L()["UITEST_COPY_TEXT"] end, function()
    ns.CopyPaste:Copy(L()["UITEST_COPY_TEXT"], "https://onewow.net/")
end)
Row("CORE-CopyPaste-D03", "Core/CopyPaste.lua", "dialogs", function() return L()["UITEST_PASTE"] end, function()
    ns.CopyPaste:Paste(L()["UITEST_PASTE"], function() end)
end)
Row("CORE-FirstRunWizard-D02", "Core/FirstRunWizard.lua", "dialogs", function() return L()["WIZARD_AFFECTED_CATALOG_TITLE"] end, function()
    ns.FirstRun:ShowStoreAffectedDialog("OneWoW_Catalog")
end)
Row("CORE-FeatureGet-D01", "Core/FeatureGet.lua", "dialogs", function() return L()["WIZARD_FEATURE_BAGS"] end, function()
    ns:ShowFeatureGetDialog("OneWoW_Bags", { previewMissing = true })
end)
Row("CORE-FeatureGet-D02", "Core/FeatureGet.lua", "dialogs", function() return RELOADUI end, function()
    ns:ShowFeatureReloadPrompt("OneWoW_QoL")
end)
Row("CORE-toast-engine-D01", "Services/toast-engine.lua", "dialogs", function() return L()["TOAST_ANCHOR_TITLE"] end, function()
    ns.Toasts.ShowAnchor()
end)
Row("CORE-toast-engine-D02", "Services/toast-engine.lua", "dialogs", function() return L()["UITEST_TOAST"] end, function()
    ns.Toasts.Preview({
        toastType = "loot",
        title = L()["UITEST_TOAST"],
        subtitle = L()["ADDON_TITLE"],
        icon = "Interface\\Icons\\INV_Misc_QuestionMark",
    })
end)
Row("CORE-toast-engine-D03", "Services/toast-engine.lua", "dialogs", function() return L()["UITEST_TOAST_INSTANCE"] end, function()
    ns.Toasts.Preview({
        toastType = "instance",
        title = L()["UITEST_TOAST_INSTANCE"],
        subtitle = L()["ADDON_TITLE"],
    })
end)
Row("CORE-t-profiles-D01", "UI/t-profiles.lua", "dialogs", function() return L()["PROFILES_EXPORT"] end, function()
    UI:ShowSettingsProfileExportDialog(Sample(), Sample())
end)
Row("CORE-t-profiles-D02", "UI/t-profiles.lua", "dialogs", function() return L()["PROFILES_IMPORT_TITLE"] end, function()
    UI:ShowSettingsProfileImportDialog()
end)
Row("CORE-t-charprofiles-D01", "UI/t-charprofiles.lua", "dialogs", function()
    return format(L()["PROFILES_CHAR_RESTORE_TITLE"], Sample())
end, function()
    UI:ShowCharProfileRestoreDialog(Sample(), {
        timestamp = time(),
        savedBy = Sample(),
        keybinds = { count = 2 },
        accountMacros = { count = 2 },
        characterMacros = { count = 2 },
        gameSettings = { count = 2 },
        addonSet = { count = 2 },
        addonSettings = { count = 2 },
    })
end)
Row("CORE-t-charprofiles-D02", "UI/t-charprofiles.lua", "dialogs", function()
    return format(L()["PROFILES_EXPORT_TITLE"], Sample())
end, function()
    UI:ShowCharProfileExportDialog(Sample(), Sample())
end)
Row("CORE-t-charprofiles-D03", "UI/t-charprofiles.lua", "dialogs", function() return L()["PROFILES_CHAR_IMPORT_TITLE"] end, function()
    UI:ShowCharProfileImportDialog()
end)
Row("CORE-t-rolesandalts-D01", "UI/t-rolesandalts.lua", "dialogs", function() return L()["ROLES_NEW_TITLE"] end, function()
    UI:ShowRoleNamePrompt(L()["ROLES_NEW_TITLE"], L()["ROLES_NAME_LABEL"], "", function() end)
end)
Row("CORE-t-rolesandalts-D02", "UI/t-rolesandalts.lua", "dialogs", function() return L()["ROLES_RENAME_TITLE"] end, function()
    UI:ShowRoleNamePrompt(L()["ROLES_RENAME_TITLE"], L()["ROLES_NAME_LABEL"], Sample(), function() end)
end)
Row("CORE-ReportDialog-D01", "GUI/ReportDialog.lua", "dialogs", function() return L()["UITEST_CATALOG_REPORT"] end, function()
    OneWoW_GUI:ShowReportDialog({
        key = "uitest_report",
        title = L()["ADDON_TITLE"],
        rows = {
            { kind = "prompt", text = L()["UITEST_CATALOG_REPORT"] },
            { kind = "source", text = Sample() },
            { kind = "usage", text = Sample() },
        },
        buttons = {
            { text = CANCEL },
            { text = L()["CATALOG_WRITE_PROCEED_DELETE"], danger = true, onClick = function() end },
        },
    })
end)

Row("CORE-upgrade-detection-C01", "Services/upgrade-detection.lua", "confirmations", function() return L()["OVR_UPGRADE_PAWN_ENABLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["OVR_UPGRADE_PAWN_ENABLE"],
        message = L()["OVR_UPGRADE_PAWN_DETECTED_TEXT"],
        buttons = {
            { text = L()["OVR_UPGRADE_PAWN_ENABLE"] },
            { text = L()["OVR_UPGRADE_PAWN_NO_THANKS"] },
        },
    })
end)
Row("CORE-ExternalTooltipSync-C01", "Integrations/ExternalTooltipSync.lua", "confirmations", function() return L()["UITEST_AUCTIONATOR"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["VALUE_AUCTIONATOR_POPUP_TEXT"],
        buttons = { { text = OKAY } },
    })
end)
Row("CORE-ExternalTooltipSync-C02", "Integrations/ExternalTooltipSync.lua", "confirmations", function() return L()["UITEST_TSM"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["ADDON_TITLE"],
        message = L()["VALUE_TSM_POPUP_TEXT"],
        buttons = { { text = OKAY } },
    })
end)
Row("CORE-FirstRunWizard-C01", "Core/FirstRunWizard.lua", "confirmations", function() return L()["WIZARD_APPLY_RELOAD"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["WIZARD_APPLY_RELOAD"],
        message = L()["WIZARD_RELOAD_TEXT"],
        buttons = {
            { text = L()["WIZARD_RELOAD_NOW"] },
            { text = LATER },
        },
    })
end)
Row("CORE-FirstRunWizard-C02", "Core/FirstRunWizard.lua", "confirmations", function() return L()["MANAGE_SCOPE_LABEL"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["MANAGE_SCOPE_LABEL"],
        message = L()["MANAGE_KEEP_EDITS"],
        buttons = {
            { text = L()["KEEP"] },
            { text = L()["DISCARD"] },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-managefeatures-C01", "UI/t-managefeatures.lua", "confirmations", function() return L()["MANAGE_SCOPE_LABEL"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["MANAGE_SCOPE_LABEL"],
        message = L()["MANAGE_KEEP_EDITS"],
        buttons = {
            { text = L()["KEEP"] },
            { text = L()["DISCARD"] },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-profiles-C01", "UI/t-profiles.lua", "confirmations", function() return L()["PROFILES_DELETE_TITLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["PROFILES_DELETE_TITLE"],
        message = format(L()["PROFILES_DELETE_MSG"], Sample()),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-charprofiles-C01", "UI/t-charprofiles.lua", "confirmations", function() return L()["PROFILES_CHAR_DELETE_TITLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["PROFILES_CHAR_DELETE_TITLE"],
        message = format(L()["PROFILES_CHAR_DELETE_MSG"], Sample()),
        width = 420,
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-charprofiles-C02", "UI/t-charprofiles.lua", "confirmations", function() return L()["PROFILES_CHAR_RELOAD_TITLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["PROFILES_CHAR_RELOAD_TITLE"],
        message = L()["PROFILES_CHAR_RELOAD_MSG"],
        width = 420,
        buttons = {
            { text = L()["PROFILES_CHAR_RELOAD_NOW"] },
            { text = LATER },
        },
    })
end)
Row("CORE-t-rolesandalts-C01", "UI/t-rolesandalts.lua", "confirmations", function() return L()["UITEST_DELETE_ROLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = DELETE,
        message = format(L()["ROLES_DELETE_CONFIRM"], Sample()),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-rolesandalts-C02", "UI/t-rolesandalts.lua", "confirmations", function() return L()["CHARS_REMOVE_CONFIRM_TITLE"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["CHARS_REMOVE_CONFIRM_TITLE"],
        message = format(L()["CHARS_REMOVE_CONFIRM"], 2, Sample()),
        width = 440,
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-searchshortcuts-C01", "UI/t-searchshortcuts.lua", "confirmations", function() return L()["UITEST_DELETE_SHORTCUT"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = DELETE,
        message = format(L()["SEARCH_SHORTCUT_ALIAS_DELETE"], Sample()),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Row("CORE-t-searchshortcuts-C02", "UI/t-searchshortcuts.lua", "confirmations", function()
    local ref = "SAVED(" .. Sample() .. ")"
    return format(L()["SEARCH_SHORTCUTS_DUPLICATE_TITLE"], ref)
end, function()
    local ref = "SAVED(" .. Sample() .. ")"
    OneWoW_GUI:ShowPreviewConfirm({
        title = format(L()["SEARCH_SHORTCUTS_DUPLICATE_TITLE"], ref),
        message = format(L()["SEARCH_SHORTCUTS_DUPLICATE_BODY"], ref),
        buttons = {
            { text = L()["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] },
            { text = L()["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] },
        },
    })
end)
Row("CORE-DatabaseManager-C01", "GUI/DatabaseManager.lua", "confirmations", function()
    return format(L()["DATABASE_MANAGER_RESET_TITLE"], Sample())
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = format(L()["DATABASE_MANAGER_RESET_TITLE"], Sample()),
        message = format(L()["DATABASE_MANAGER_RESET_TEXT"], Sample()),
        showBrand = true,
        buttons = {
            { text = RESET },
            { text = CANCEL },
        },
    })
end)

Check("CORE-settings-shared-panel-W01", "UI/settings-shared-panel.lua", function() return L()["POPUP_TRIM"] end, { label = L()["POPUP_TRIM"] })
Check("CORE-settings-shared-panel-W02", "UI/settings-shared-panel.lua", function() return L()["DROP_SHADOW"] end, { label = L()["DROP_SHADOW"] })
Check("CORE-settings-shared-panel-W03", "UI/settings-shared-panel.lua", function() return L()["TITLE_BAR_FILL"] end, { label = L()["TITLE_BAR_FILL"] })
Dropdown("CORE-settings-shared-panel-W03b", "UI/settings-shared-panel.lua", function() return L()["TITLE_BAR_STYLE"] end, { text = function() return L()["TITLE_BAR_THIN"] end })
Check("CORE-settings-shared-panel-W04", "UI/settings-shared-panel.lua", function() return L()["MINIMAP_SHOW_BTN"] end, { label = L()["MINIMAP_SHOW_BTN"] })
Check("CORE-settings-shared-panel-W05", "UI/settings-shared-panel.lua", function() return L()["VALUE_DISPLAY_LETTERS"] end, { label = L()["VALUE_DISPLAY_LETTERS"] })
Check("CORE-settings-shared-panel-W06", "UI/settings-shared-panel.lua", function() return L()["VALUE_DISPLAY_GROUPING"] end, { label = L()["VALUE_DISPLAY_GROUPING"] })
Check("CORE-settings-shared-panel-W07", "UI/settings-shared-panel.lua", function() return L()["VALUE_DISPLAY_REGIONAL"] end, { label = L()["VALUE_DISPLAY_REGIONAL"] })
Check("CORE-settings-shared-panel-W08", "UI/settings-shared-panel.lua", function() return L()["VALUE_DISPLAY_WHITE"] end, { label = L()["VALUE_DISPLAY_WHITE"] })
Button("CORE-t-charprofiles-W01", "UI/t-charprofiles.lua", function() return L()["PROFILES_SAVE"] end, { text = L()["PROFILES_SAVE"], height = 28 })
Button("CORE-t-charprofiles-W02", "UI/t-charprofiles.lua", function() return L()["PROFILES_IMPORT_PROFILE"] end, { text = L()["PROFILES_IMPORT_PROFILE"], height = 28 })
Button("CORE-t-charprofiles-W03", "UI/t-charprofiles.lua", function() return DELETE end, { text = DELETE, height = 22, danger = true })
Button("CORE-t-charprofiles-W04", "UI/t-charprofiles.lua", function() return L()["PROFILES_EXPORT"] end, { text = L()["PROFILES_EXPORT"], height = 22 })
Button("CORE-t-charprofiles-W05", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_RESTORE"] end, { text = L()["PROFILES_CHAR_RESTORE"], height = 22 })
Button("CORE-t-charprofiles-W21", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_RESTORE"] end, { text = L()["PROFILES_CHAR_RESTORE"], height = 28, minWidth = 80 })
Button("CORE-t-charprofiles-W06", "UI/t-charprofiles.lua", function() return L()["PROFILES_SELECT_ALL"] end, { text = L()["PROFILES_SELECT_ALL"], height = 28, minWidth = 80 })
Button("CORE-t-charprofiles-W07", "UI/t-charprofiles.lua", function() return CLOSE end, { text = CLOSE, height = 28, minWidth = 80 })
Button("CORE-t-charprofiles-W08", "UI/t-charprofiles.lua", function() return L()["PROFILES_IMPORT"] end, { text = L()["PROFILES_IMPORT"], height = 28, minWidth = 80 })
Button("CORE-t-charprofiles-W09", "UI/t-charprofiles.lua", function() return CANCEL end, { text = CANCEL, height = 28, minWidth = 80 })
Button("CORE-t-charprofiles-W10", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_RELOAD_NOW"] end, { text = L()["PROFILES_CHAR_RELOAD_NOW"], height = 28, minWidth = 80 })
Button("CORE-t-charprofiles-W11", "UI/t-charprofiles.lua", function() return LATER end, { text = LATER, height = 28, minWidth = 80 })
ns.UITest("CORE-t-charprofiles-W12", "controls", function() return L()["PROFILES_NAME"] end, {
    file = "UI/t-charprofiles.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            placeholderText = L()["PROFILES_NAME"],
            width = 220,
            height = 28,
            maxLetters = 64,
        })
    end,
})
Check("CORE-t-charprofiles-W13", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_KEYBINDS"] end, { label = L()["PROFILES_CHAR_KEYBINDS"] })
Check("CORE-t-charprofiles-W14", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_ACC_MACROS"] end, { label = L()["PROFILES_CHAR_ACC_MACROS"] })
Check("CORE-t-charprofiles-W15", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_ADDON_SET"] end, { label = L()["PROFILES_CHAR_ADDON_SET"] })
Check("CORE-t-charprofiles-W16", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_GAME"] end, { label = L()["PROFILES_CHAR_GAME"] })
Check("CORE-t-charprofiles-W17", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_CHAR_MACROS"] end, { label = L()["PROFILES_CHAR_CHAR_MACROS"] })
Check("CORE-t-charprofiles-W18", "UI/t-charprofiles.lua", function() return L()["PROFILES_CHAR_ADDON_SETTINGS"] end, { label = L()["PROFILES_CHAR_ADDON_SETTINGS"] })
ns.UITest("CORE-t-charprofiles-W19", "controls", function() return L()["PROFILES_CHAR_EXPORT_HINT"] end, {
    file = "UI/t-charprofiles.lua",
    show = function(parent)
        local host = OneWoW_GUI:CreateFrame(parent, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_PRIMARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
            width = 280,
            height = 72,
        })
        OneWoW_GUI:CreateScrollEditBox(host, {})
        return host
    end,
})
ns.UITest("CORE-t-charprofiles-W20", "controls", function() return L()["PROFILES_IMPORT_HINT"] end, {
    file = "UI/t-charprofiles.lua",
    show = function(parent)
        local host = OneWoW_GUI:CreateFrame(parent, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_PRIMARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
            width = 280,
            height = 72,
        })
        OneWoW_GUI:CreateScrollEditBox(host, {})
        return host
    end,
})
Button("CORE-t-profiles-W01", "UI/t-profiles.lua", function() return L()["PROFILES_SAVE"] end, { text = L()["PROFILES_SAVE"], height = 28 })
Button("CORE-t-profiles-W02", "UI/t-profiles.lua", function() return L()["PROFILES_IMPORT_PROFILE"] end, { text = L()["PROFILES_IMPORT_PROFILE"], height = 28 })
Button("CORE-t-profiles-W03", "UI/t-profiles.lua", function() return DELETE end, { text = DELETE, height = 22, danger = true })
Button("CORE-t-profiles-W04", "UI/t-profiles.lua", function() return L()["PROFILES_EXPORT"] end, { text = L()["PROFILES_EXPORT"], height = 22 })
Button("CORE-t-profiles-W05", "UI/t-profiles.lua", function() return L()["PROFILES_RESTORE_NOW"] end, { text = L()["PROFILES_RESTORE_NOW"], height = 22 })
Button("CORE-t-profiles-W06", "UI/t-profiles.lua", function() return L()["PROFILES_LOAD"] end, { text = L()["PROFILES_LOAD"], height = 22 })
Button("CORE-t-profiles-W07", "UI/t-profiles.lua", function() return L()["PROFILES_SELECT_ALL"] end, { text = L()["PROFILES_SELECT_ALL"], height = 28, minWidth = 80 })
Button("CORE-t-profiles-W08", "UI/t-profiles.lua", function() return CLOSE end, { text = CLOSE, height = 28, minWidth = 80 })
Button("CORE-t-profiles-W09", "UI/t-profiles.lua", function() return L()["PROFILES_IMPORT"] end, { text = L()["PROFILES_IMPORT"], height = 28, minWidth = 80 })
Button("CORE-t-profiles-W10", "UI/t-profiles.lua", function() return CANCEL end, { text = CANCEL, height = 28, minWidth = 80 })
ns.UITest("CORE-t-profiles-W11", "controls", function() return L()["PROFILES_NAME"] end, {
    file = "UI/t-profiles.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            placeholderText = L()["PROFILES_NAME"],
            width = 220,
            height = 28,
        })
    end,
})
ns.UITest("CORE-t-profiles-W12", "controls", function() return L()["PROFILES_EXPORT_HINT"] end, {
    file = "UI/t-profiles.lua",
    show = function(parent)
        local host = OneWoW_GUI:CreateFrame(parent, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_PRIMARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
            width = 280,
            height = 72,
        })
        OneWoW_GUI:CreateScrollEditBox(host, {})
        return host
    end,
})
Button("CORE-t-rolesandalts-W01", "UI/t-rolesandalts.lua", function() return SAVE end, { text = SAVE, height = 28 })
Button("CORE-t-rolesandalts-W02", "UI/t-rolesandalts.lua", function() return CANCEL end, { text = CANCEL, height = 28 })
Button("CORE-t-rolesandalts-W03", "UI/t-rolesandalts.lua", function() return L()["ROLES_NEW_BTN"] end, { text = L()["ROLES_NEW_BTN"], height = 28 })
Button("CORE-t-rolesandalts-W04", "UI/t-rolesandalts.lua", function() return DELETE end, { text = DELETE, height = 22 })
Button("CORE-t-rolesandalts-W05", "UI/t-rolesandalts.lua", function() return L()["RENAME"] end, { text = L()["RENAME"], height = 22 })
Button("CORE-t-rolesandalts-W07", "UI/t-rolesandalts.lua", function() return L()["CHARS_REMOVE_BTN"] end, { text = L()["CHARS_REMOVE_BTN"], height = 30, danger = true })
Button("CORE-t-rolesandalts-W08", "UI/t-rolesandalts.lua", function() return L()["ROLE_MOVE_UP"] end, { text = L()["ROLE_MOVE_UP"], height = 22 })
Button("CORE-t-rolesandalts-W09", "UI/t-rolesandalts.lua", function() return L()["ROLE_MOVE_DOWN"] end, { text = L()["ROLE_MOVE_DOWN"], height = 22 })
Dropdown("CORE-t-searchshortcuts-W01", "UI/t-searchshortcuts.lua", function() return L()["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] end, { text = L()["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"], width = 140 })
Button("CORE-t-searchshortcuts-W02", "UI/t-searchshortcuts.lua", function() return NEW end, { text = NEW, height = 28, minWidth = 56 })
Button("CORE-t-searchshortcuts-W03", "UI/t-searchshortcuts.lua", function() return L()["SEARCH_SHORTCUTS_LINT_LINK"] end, { text = L()["SEARCH_SHORTCUTS_LINT_LINK"], height = 28 })
Dropdown("CORE-t-searchshortcuts-W04", "UI/t-searchshortcuts.lua", function() return L()["SEARCH_SHORTCUTS_INSERT_KEYWORD"] end, { text = L()["SEARCH_SHORTCUTS_INSERT_KEYWORD"], width = 200 })
Button("CORE-t-searchshortcuts-W05", "UI/t-searchshortcuts.lua", function() return DELETE end, { text = DELETE, height = 26, danger = true })
Button("CORE-t-searchshortcuts-W06", "UI/t-searchshortcuts.lua", function() return SAVE end, { text = SAVE, height = 26, minWidth = 64 })
Button("CORE-t-searchshortcuts-W07", "UI/t-searchshortcuts.lua", function() return REVERT end, { text = REVERT, height = 26, minWidth = 64 })
ns.UITest("CORE-t-searchshortcuts-W08", "controls", function() return L()["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] end, {
    file = "UI/t-searchshortcuts.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            placeholderText = L()["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"],
            width = 220,
            height = 28,
            showClear = true,
        })
    end,
})
ns.UITest("CORE-t-searchshortcuts-W09", "controls", function() return NAME end, {
    file = "UI/t-searchshortcuts.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 185,
            height = 26,
        })
    end,
})
ns.UITest("CORE-t-searchshortcuts-W10", "controls", function() return L()["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] end, {
    file = "UI/t-searchshortcuts.lua",
    show = function(parent)
        local host = OneWoW_GUI:CreateFrame(parent, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
            width = 280,
            height = 72,
        })
        OneWoW_GUI:CreateScrollEditBox(host, { fontSize = 12 })
        return host
    end,
})
ns.UITest("CORE-t-searchshortcuts-W11", "buttons", function() return COPY_NAME end, {
    file = "UI/t-searchshortcuts.lua",
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = COPY_NAME,
            fontSize = 11,
        })
    end,
})
ns.UITest("CORE-t-searchshortcuts-W12", "buttons", function() return L()["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] end, {
    file = "UI/t-searchshortcuts.lua",
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = L()["SEARCH_SHORTCUTS_OPEN_IN_BAGS"],
            fontSize = 11,
        })
    end,
})
Button("CORE-t-settings-W01", "UI/t-settings.lua", function() return L()["RESET_UI_BTN"] end, { text = L()["RESET_UI_BTN"], height = 28 })
Button("CORE-FirstRunWizard-W01", "Core/FirstRunWizard.lua", function() return L()["WIZARD_APPLY_RELOAD"] end, { text = L()["WIZARD_APPLY_RELOAD"], height = 26, minWidth = 130 })
Button("CORE-FirstRunWizard-W02", "Core/FirstRunWizard.lua", function() return APPLY end, { text = APPLY, height = 26, minWidth = 80 })
Check("CORE-FirstRunWizard-W03", "Core/FirstRunWizard.lua", function() return L()["WIZARD_DONT_SHOW_AGAIN"] end, { label = L()["WIZARD_DONT_SHOW_AGAIN"] })
Button("CORE-FirstRunWizard-W04", "Core/FirstRunWizard.lua", function() return RECOMMENDED end, { text = RECOMMENDED, height = 26, minWidth = 80, toggleable = true })
Button("CORE-FirstRunWizard-W05", "Core/FirstRunWizard.lua", function() return L()["WIZARD_PRESET_MINIMAL"] end, { text = L()["WIZARD_PRESET_MINIMAL"], height = 26, minWidth = 80, toggleable = true })
Button("CORE-FirstRunWizard-W06", "Core/FirstRunWizard.lua", function() return L()["WIZARD_PRESET_MANUAL"] end, { text = L()["WIZARD_PRESET_MANUAL"], height = 26, minWidth = 80, toggleable = true })
Button("CORE-FirstRunWizard-W07", "Core/FirstRunWizard.lua", function() return L()["WIZARD_LOAD_ADDON"] end, { text = L()["WIZARD_LOAD_ADDON"], height = 20, minWidth = 60, paddingX = 14 })
Button("CORE-FirstRunWizard-W08", "Core/FirstRunWizard.lua", function() return L()["WIZARD_LOAD_DATA_ADDONS"] end, { text = L()["WIZARD_LOAD_DATA_ADDONS"], height = 20, minWidth = 60, paddingX = 14 })
Button("CORE-FirstRunWizard-W09", "Core/FirstRunWizard.lua", function() return L()["WIZARD_WHATS_AFFECTED"] end, { text = L()["WIZARD_WHATS_AFFECTED"], height = 18, minWidth = 40, paddingX = 8 })
Button("CORE-FirstRunWizard-W10", "Core/FirstRunWizard.lua", function() return L()["WIZARD_HERO_CALLOUT"] end, { text = L()["WIZARD_HERO_CALLOUT"], height = 18 })
ns.UITest("CORE-FirstRunWizard-W11", "buttons", function() return FILTERS end, {
    file = "Core/FirstRunWizard.lua",
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "common-icon-forwardarrow",
            size = 16,
            onClick = function() end,
        })
    end,
})
ns.UITest("CORE-FirstRunWizard-W12", "controls", function() return L()["MANAGE_SCOPE_LABEL"] end, {
    file = "Core/FirstRunWizard.lua",
    show = function(parent)
        local dropdown, text = OneWoW_GUI:CreateDropdown(parent, { text = L()["MANAGE_SCOPE_ALL"], width = 232, height = 28 })
        OneWoW_GUI:AttachCharacterPicker(dropdown, {
            prefixItems = function() return { { text = L()["MANAGE_SCOPE_ALL"], value = "all" } } end,
            onSelect = function(_, label) text:SetText(label) end,
            menuWidth = 360,
        })
        return dropdown
    end,
})
Button("CORE-FirstRunWizard-W21", "Core/FirstRunWizard.lua", function() return L()["MANAGE_INHERIT"] end, { text = L()["MANAGE_INHERIT"], height = 26 })
Check("CORE-FirstRunWizard-W13", "Core/FirstRunWizard.lua", function() return L()["CAT_MOD_TOPIC_HUBS"] end, { label = L()["CAT_MOD_TOPIC_HUBS"] })
Check("CORE-FirstRunWizard-W14", "Core/FirstRunWizard.lua", function() return L()["CAT_MOD_TOPIC_ZONE"] end, { label = L()["CAT_MOD_TOPIC_ZONE"] })
Check("CORE-FirstRunWizard-W15", "Core/FirstRunWizard.lua", function() return L()["CAT_MOD_TOPIC_ZONE_EXTRA"] end, { label = L()["CAT_MOD_TOPIC_ZONE_EXTRA"] })
Check("CORE-FirstRunWizard-W16", "Core/FirstRunWizard.lua", function() return L()["CAT_MOD_TOPIC_NPC"] end, { label = L()["CAT_MOD_TOPIC_NPC"] })
Check("CORE-FirstRunWizard-W17", "Core/FirstRunWizard.lua", function() return L()["CAT_MOD_TOPIC_QUEST"] end, { label = L()["CAT_MOD_TOPIC_QUEST"] })
Check("CORE-FirstRunWizard-W18", "Core/FirstRunWizard.lua", function() return ITEMS end, { label = ITEMS })
Check("CORE-FirstRunWizard-W19", "Core/FirstRunWizard.lua", function() return ACHIEVEMENTS end, { label = ACHIEVEMENTS })
Check("CORE-FirstRunWizard-W20", "Core/FirstRunWizard.lua", function() return L()["CAT_MOD_TOPIC_MAPPIN"] end, { label = L()["CAT_MOD_TOPIC_MAPPIN"] })
Button("CORE-VersionCheck-W01", "Core/VersionCheck.lua", function() return L()["VERSION_CHECK_DOWNLOAD_BTN"] end, { text = L()["VERSION_CHECK_DOWNLOAD_BTN"], height = 28, minWidth = 80 })
Button("CORE-WhatsNew-W01", "Core/WhatsNew.lua", function() return L()["WHATS_NEW_RELEASE_NOTES_BTN"] end, { text = L()["WHATS_NEW_RELEASE_NOTES_BTN"], height = 28, minWidth = 80 })
Dropdown("CORE-t-rolesandalts-W06", "UI/t-rolesandalts.lua", function() return L()["ROLES_ASSIGN_BTN"] end, { text = L()["ROLES_ASSIGN_BTN"], width = 130, height = 22 })
ns.UITest("CORE-t-rolesandalts-W10", "controls", function() return L()["ROLES_NAME_LABEL"] end, {
    file = "UI/t-rolesandalts.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 340,
            height = 26,
            maxLetters = 40,
        })
    end,
})
ns.UITest("CORE-t-rolesandalts-W11", "controls", function() return L()["CHARS_SECTION"] end, {
    file = "UI/t-rolesandalts.lua",
    show = function(parent)
        return OneWoW_GUI:CreateCheckbox(parent, {
            label = "",
            onClick = function() end,
        })
    end,
})

local CARD_FILE = "Services/StatusCards.lua"

local function ShowCard(dialogName, title, dialogW, dialogH, cardW, build, refresh)
    local dialog = OneWoW_GUI:GetOrCreateDialog({
        name = dialogName,
        title = title,
        width = dialogW,
        height = dialogH,
        showBrand = true,
    }, function(result)
        local card = build(result.contentFrame, cardW)
        card:SetPoint("TOPLEFT", result.contentFrame, "TOPLEFT", 16, -12)
        result.card = card
    end)
    dialog.titleBar:SetTitle(title)
    refresh(dialog.card)
    dialog.frame:Show()
    dialog.frame:Raise()
end

local function OpenCard(dialogName, title, dialogW, dialogH, cardW, build, refresh)
    OneWoW_GUI:Preview(function()
        ShowCard(dialogName, title, dialogW, dialogH, cardW, build, refresh)
    end)
end

Row("CORE-StatusCards-M01", CARD_FILE, "main", function() return L()["STATUSCARD_CLICK_CHARACTER"] end, function()
    local title = L()["STATUSCARD_CLICK_CHARACTER"]
    OpenCard("OneWoWUITestStatusYou", title, 440, 720, 400, function(parent, cardW)
        return ns.StatusCards:CreateYou(parent, {
            width = cardW,
            interactive = true,
            mail = true,
            durability = true,
            vault = true,
            cache = true,
            endeavors = true,
            timer = true,
        })
    end, function(card)
        ns.StatusCards:RefreshYou(card, ns.StatusCards:CollectYou({
            vault = true,
            cache = true,
            endeavors = true,
        }))
        ns.StatusCards:SetYouTimer(card, 90)
    end)
end)
Row("CORE-StatusCards-M02", CARD_FILE, "main", function() return L()["STATUSCARD_CLICK_CATALOG"] end, function()
    local title = L()["STATUSCARD_CLICK_CATALOG"]
    OpenCard("OneWoWUITestStatusHere", title, 440, 720, 400, function(parent, cardW)
        return ns.StatusCards:CreateHere(parent, {
            width = cardW,
            interactive = true,
            collections = true,
            zoneNotes = true,
        })
    end, function(card)
        ns.StatusCards:RefreshHere(card, ns.StatusCards:CollectHere())
    end)
end)
Row("CORE-StatusCards-M03", CARD_FILE, "main", function() return INFO end, function()
    OpenCard("OneWoWUITestStatusInfo", INFO, 440, 520, 400, function(parent, cardW)
        return ns.StatusCards:CreateInfo(parent, { width = cardW })
    end, function(card)
        ns.StatusCards:RefreshInfo(card, ns.StatusCards:CollectInfo({ idleKind = "tip", idleTipIndex = 1 }))
    end)
end)
Row("CORE-StatusCards-M04", CARD_FILE, "main", function() return L()["STATUSCARD_ALERTS"] end, function()
    local title = L()["STATUSCARD_ALERTS"]
    OpenCard("OneWoWUITestStatusAlerts", title, 440, 420, 400, function(parent, cardW)
        return ns.StatusCards:CreateAlerts(parent, {
            width = cardW,
            height = 80,
            keepVisible = true,
        })
    end, function(card)
        ns.StatusCards:RefreshAlerts(card, ns.StatusCards:CollectAlerts())
    end)
end)
Row("CORE-StatusCards-M05", CARD_FILE, "main", function() return L()["STATUSCARD_ZONE_TODOS"] end, function()
    local title = L()["STATUSCARD_ZONE_TODOS"]
    OpenCard("OneWoWUITestStatusTasks", title, 440, 420, 400, function(parent, cardW)
        return ns.StatusCards:CreateTaskList(parent, {
            width = cardW,
            header = title,
        })
    end, function(card)
        ns.StatusCards:RefreshTaskList(card, {
            { title = L()["UITEST_SAMPLE"], tasks = { L()["UITEST_SAMPLE"] } },
        })
    end)
end)
Row("CORE-StatusCards-M06", CARD_FILE, "main", function() return L()["STATUSCARD_ZONE_NOTES"] end, function()
    local title = L()["STATUSCARD_ZONE_NOTES"]
    OpenCard("OneWoWUITestStatusGroups", title, 440, 420, 400, function(parent, cardW)
        return ns.StatusCards:CreateTaskList(parent, { width = cardW })
    end, function(card)
        ns.StatusCards:RefreshGroupedTaskList(card, {
            {
                header = title,
                notes = {
                    { title = L()["UITEST_SAMPLE"], tasks = { L()["UITEST_SAMPLE"] } },
                },
            },
        })
    end)
end)

Button("CORE-StatusCards-W01", CARD_FILE, function() return L()["OVR_CARD_MANAGE"] end, {
    text = L()["OVR_CARD_MANAGE"],
    height = 22,
    minWidth = 100,
})
Button("CORE-StatusCards-W02", CARD_FILE, function() return L()["STATUSCARD_ADD_ZONE_NOTE"] end, {
    text = L()["STATUSCARD_ADD_ZONE_NOTE"],
    height = 22,
    minWidth = 100,
})
ns.UITest("CORE-StatusCards-W03", "buttons", function() return DURABILITY end, {
    file = CARD_FILE,
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            width = 36,
            height = 16,
        })
        local fs = OneWoW_GUI:CreateFS(btn, 11)
        fs:SetAllPoints()
        fs:SetJustifyH("RIGHT")
        fs:SetWordWrap(false)
        fs:SetFormattedText("%d%%", 100)
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
        return btn
    end,
})
ns.UITest("CORE-StatusCards-W04", "buttons", function() return MAIL_LABEL end, {
    file = CARD_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\Minimap\\Tracking\\Mailbox",
            size = 16,
        })
    end,
})
ns.UITest("CORE-StatusCards-W05", "buttons", function() return AUCTIONS end, {
    file = CARD_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "Perks-ShoppingCart",
            size = 16,
        })
    end,
})
ns.UITest("CORE-StatusCards-W06", "buttons", function() return L()["STATUSCARD_WAYPINS"] end, {
    file = CARD_FILE,
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            width = 160,
            height = 18,
        })
        local fs = OneWoW_GUI:CreateFS(btn, 11)
        fs:SetAllPoints()
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        fs:SetText(L()["UITEST_SAMPLE"])
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        return btn
    end,
})

local SEARCH_FILE = "Search/SearchFrame.lua"

Row("CORE-SearchFrame-M01", SEARCH_FILE, "main", function() return L()["SEARCH"] end, function()
    UI:Show("home")
end)
Row("CORE-SearchFrame-D01", SEARCH_FILE, "dialogs", function() return L()["SEARCH"] end, function()
    ns.Search:Open()
end)
ns.UITest("CORE-SearchFrame-W01", "buttons", function() return L()["SEARCH_FILTER"] end, {
    file = SEARCH_FILE,
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            width = 14,
            height = 14,
        })
        local tex = btn:CreateTexture(nil, "ARTWORK")
        tex:SetSize(10, 10)
        tex:SetPoint("CENTER")
        tex:SetAtlas("common-icon-forwardarrow")
        tex:SetDesaturated(true)
        tex:SetRotation(-math.pi / 2)
        OneWoW_GUI:BindThemeColor(tex, "vertex", "TEXT_MUTED")
        return btn
    end,
})
ns.UITest("CORE-SearchFrame-W02", "buttons", function() return L()["SEARCH_DRAG"] end, {
    file = SEARCH_FILE,
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            width = 32,
            height = 32,
        })
        local tex = btn:CreateTexture(nil, "OVERLAY")
        tex:SetSize(18, 18)
        tex:SetPoint("CENTER")
        tex:SetTexture(OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme") or "horde"))
        return btn
    end,
})
ns.UITest("CORE-SearchFrame-C01", "controls", function() return L()["SEARCH"] end, {
    file = SEARCH_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            placeholderText = L()["SEARCH"],
            width = OneWoW_GUI.Constants.GUI.SEARCH_WIDTH,
            height = OneWoW_GUI.Constants.GUI.SEARCH_HEIGHT,
        })
    end,
})
ns.UITest("CORE-SearchFrame-C02", "controls", function() return L()["SEARCH"] end, {
    file = SEARCH_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            chrome = false,
            width = 360,
            height = 26,
            fontSize = 13,
            textInsets = { 2, 18, 0, 0 },
            placeholderText = L()["SEARCH"],
        })
    end,
})

local MAIN_FILE = "UI/MainWindow.lua"

local function OpenPlaceholder(dialogName, title, height, build)
    OneWoW_GUI:Preview(function()
        local dialog = OneWoW_GUI:GetOrCreateDialog({
            name = dialogName,
            title = title,
            width = 520,
            height = height,
            showBrand = true,
        }, function(result)
            local host = CreateFrame("Frame", nil, result.contentFrame)
            host:SetAllPoints()
            build(host)
        end)
        dialog.titleBar:SetTitle(title)
        dialog.frame:Show()
        dialog.frame:Raise()
    end)
end

local function ShowNavButton(parent, flip)
    local btn = OneWoW_GUI:CreateAtlasIconButton(parent, {
        atlas = "common-icon-forwardarrow",
        width = 20,
        height = 20,
        onClick = function() end,
    })
    btn.icon:SetDesaturated(true)
    if flip then
        btn.icon:SetTexCoord(1, 0, 0, 1)
    end
    OneWoW_GUI:BindThemeColor(btn.icon, "vertex", "ACCENT_PRIMARY")
    return btn
end

local function ShowTabBar(parent, tabs, selected)
    local bar = OneWoW_GUI:CreatePackedTabBar(parent, {
        height = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT,
        fill = true,
        onSelect = function() end,
    })
    bar:SetWidth(360)
    bar:SetState({
        tabs = tabs,
        selected = selected,
        extra = {},
        reserveRight = 0,
    })
    return bar
end

Row("CORE-MainWindow-M01", MAIN_FILE, "main", function() return L()["ADDON_TITLE"] end, function()
    UI:Show()
end)
Row("CORE-MainWindow-M02", MAIN_FILE, "main", function() return L()["PLACEHOLDER_ENABLE_POINTER"] end, function()
    local title = L()["MODULE_CATALOG"]
    OpenPlaceholder("OneWoWUITestAddonPlaceholder", title, 420, function(host)
        UI:CreateAddonPlaceholderFrame(host, {
            addonName = "OneWoW_Catalog",
            localeKey = "MODULE_CATALOG",
            name = title,
        })
    end)
end)
Row("CORE-MainWindow-M03", MAIN_FILE, "main", function() return L()["AGGREGATOR_PLACEHOLDER_DESC"] end, function()
    local title = L()["MODULE_CATALOG"]
    OpenPlaceholder("OneWoWUITestAggregatorPlaceholder", title, 520, function(host)
        UI:CreateAggregatorPlaceholderFrame(host, {
            name = title,
            addons = { "OneWoW_CatDB_Dragonflight", "OneWoW_CatDB_TheWarWithin" },
        })
    end)
end)

ns.UITest("CORE-MainWindow-W01", "buttons", function() return BACK end, {
    file = MAIN_FILE,
    show = function(parent)
        return ShowNavButton(parent, true)
    end,
})
ns.UITest("CORE-MainWindow-W02", "buttons", function() return BROWSER_FORWARD_TOOLTIP end, {
    file = MAIN_FILE,
    show = function(parent)
        return ShowNavButton(parent, false)
    end,
})
ns.UITest("CORE-MainWindow-W03", "buttons", function() return FAVORITES end, {
    file = MAIN_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateFavoriteToggleButton(parent, {
            size = 16,
            favorite = true,
            tooltipTitle = FAVORITES,
            tooltipText = L()["SUBNAV_FAVORITE_TIP"],
            onClick = function() end,
        })
    end,
})
Button("CORE-MainWindow-W04", MAIN_FILE, function() return L()["PROFILES_SUBTAB"] end, {
    height = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT,
    toggleable = true,
})
ns.UITest("CORE-MainWindow-W05", "buttons", function() return L()["RESET_UI_SECTION"] end, {
    file = MAIN_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateResizeGrip(parent, {
            onMouseDown = function() end,
            onMouseUp = function() end,
        })
    end,
})

Dropdown("CORE-MainWindow-C01", MAIN_FILE, function() return FAVORITES end, {
    width = 170,
    height = 26,
})
Dropdown("CORE-MainWindow-C02", MAIN_FILE, function() return L()["HUB_NAV_CHOOSE_FAVORITE"] end, {
    width = 190,
    height = 26,
})
ns.UITest("CORE-MainWindow-C03", "controls", function() return L()["HUB_NAV_TABS"] end, {
    file = MAIN_FILE,
    show = function(parent)
        return ShowTabBar(parent, {
            { id = "home", label = L()["HOME_TAB"] },
            { id = "settings", label = SETTINGS },
            { id = "favorites", label = L()["HUB_NAV_FAVS"] },
        }, "favorites")
    end,
})
ns.UITest("CORE-MainWindow-C04", "controls", function() return L()["PROFILES_SUBTAB"] end, {
    file = MAIN_FILE,
    show = function(parent)
        return ShowTabBar(parent, {
            { id = "settings", label = SETTINGS },
            { id = "profiles", label = L()["PROFILES_SUBTAB"] },
        }, "profiles")
    end,
})

local MINIMAP_FILE = "UI/Minimap.lua"

ns.UITest("CORE-Minimap-W01", "buttons", function() return L()["MINIMAP_SECTION"] end, {
    file = MINIMAP_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateRoundIcon(parent, {
            size = 35,
            texture = OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme")),
            onClick = function() end,
        })
    end,
})
Row("CORE-Minimap-D01", MINIMAP_FILE, "dialogs", function() return L()["MINIMAP_RIGHT_CLICK"] end, function()
    ns.Minimap:ShowMenu(Minimap)
end)

ns.UITest("CORE-navigation-W01", "buttons", function() return L()["HOME_MANAGE_LINK"] end, {
    file = "UI/navigation.lua",
    show = function(parent)
        local host = CreateFrame("Frame", nil, parent)
        host:SetSize(420, 22)
        UI:CreateManageFeaturesLinkRow(host)
        return host
    end,
})

local CONTEXT_FILE = "Features/ContextMenus.lua"
Button("CORE-ContextMenus-W01", CONTEXT_FILE, function() return L()["UNIT_CTX_ADD_WAYPIN_HERE"] end)
Button("CORE-ContextMenus-W02", CONTEXT_FILE, function() return L()["UNIT_CTX_ADD_PLAYER_NOTE"] end)
Button("CORE-ContextMenus-W03", CONTEXT_FILE, function() return L()["UNIT_CTX_EDIT_NPC_NOTE"] end)
Button("CORE-ContextMenus-W04", CONTEXT_FILE, function() return L()["UNIT_CTX_ADD_MOUNT_INFO"] end)
Button("CORE-ContextMenus-W05", CONTEXT_FILE, function() return L()["UNIT_CTX_MATCH_MOUNT"] end)
Button("CORE-ContextMenus-W06", CONTEXT_FILE, function() return L()["UNIT_CTX_ADD_NPC_NOTE"] end)
Button("CORE-ContextMenus-W07", CONTEXT_FILE, function() return L()["UNIT_CTX_UPDATE_LOCATION"] end)
Button("CORE-ContextMenus-W08", CONTEXT_FILE, function() return L()["UNIT_CTX_ADD_WAYPIN"] end)
Button("CORE-ContextMenus-W09", CONTEXT_FILE, function() return L()["UNIT_CTX_OPEN_VENDOR_DETAILS"] end)

ns.UITest("CORE-ItemPrices-C01", "controls", function() return L()["SHARED_AH_SOURCE_LABEL"] end, {
    file = "Services/ItemPrices.lua",
    show = function(parent)
        local host = CreateFrame("Frame", nil, parent)
        host:SetSize(320, 140)
        ns.ItemPrices:AttachAHSourceControl(host, { width = 300 })
        return host
    end,
})
