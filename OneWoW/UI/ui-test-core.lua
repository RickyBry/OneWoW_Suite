local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local UI = ns.UI
local format = string.format

local function L()
    return ns.L
end

local function AddonLabel()
    return L()["UITEST_CORE"]
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "core",
        addonOrder = 1,
        addonLabel = AddonLabel,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local function OpenSettings(subtab)
    UI:Show("settings")
    UI:SelectSubTab("settings", subtab)
end

Reg("screens", 10, function() return L()["HOME_TAB"] end, function()
    UI:Show("home")
end)
Reg("screens", 20, function() return DISPLAY end, function()
    OpenSettings("settings")
end)
Reg("screens", 30, function() return L()["ROLES_ALTS_SUBTAB"] end, function()
    OpenSettings("rolesandalts")
end)
Reg("screens", 40, function() return L()["SEARCH_SHORTCUTS_SUBTAB"] end, function()
    OpenSettings("searchshortcuts")
end)
Reg("screens", 50, function() return L()["PROFILES_SUBTAB"] end, function()
    OpenSettings("profiles")
end)
Reg("screens", 60, function() return L()["MANAGE_FEATURES_SUBTAB"] end, function()
    OpenSettings("managefeatures")
end)

Reg("popups", 10, function() return L()["HOME_WHATS_NEW"] end, function()
    ns.WhatsNew:Show(true)
end)
Reg("popups", 20, function() return L()["WIZARD_TITLE"] end, function()
    ns.FirstRun:ShowWizard()
end)
Reg("popups", 30, function() return L()["VERSION_CHECK_POPUP_TITLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        addonTitle = loc["ADDON_TITLE"],
        title = loc["VERSION_CHECK_POPUP_TITLE"],
        message = format(loc["VERSION_CHECK_POPUP_BODY"], "1", "2"),
        width = 480,
        showBrand = true,
        checkbox = { label = loc["VERSION_CHECK_DONT_SHOW"], wrap = true },
        buttons = { { text = CLOSE } },
    })
end)
Reg("popups", 40, function() return L()["UITEST_COPY_LINK"] end, function()
    OneWoW_GUI:ShowCopyURLDialog(L()["LINK_ONEWOW_HOME"], "https://onewow.net/")
end)
Reg("popups", 50, function() return L()["UITEST_COPY_TEXT"] end, function()
    ns.CopyPaste:Copy(L()["UITEST_COPY_TEXT"], "https://onewow.net/")
end)
Reg("popups", 60, function() return L()["UITEST_PASTE"] end, function()
    ns.CopyPaste:Paste(L()["UITEST_PASTE"], function() end)
end)
Reg("popups", 70, function() return L()["WIZARD_AFFECTED_CATALOG_TITLE"] end, function()
    ns.FirstRun:ShowStoreAffectedDialog("OneWoW_Catalog")
end)
Reg("popups", 80, function() return L()["TOAST_ANCHOR_TITLE"] end, function()
    ns.Toasts.ShowAnchor()
end)
Reg("popups", 110, function() return L()["UITEST_TOAST"] end, function()
    ns.Toasts.Preview({
        toastType = "loot",
        title = L()["UITEST_TOAST"],
        subtitle = L()["ADDON_TITLE"],
        icon = "Interface\\Icons\\INV_Misc_QuestionMark",
        color = { 0.2, 0.8, 0.45, 1 },
    })
end)
Reg("popups", 120, function() return L()["UITEST_TOAST_INSTANCE"] end, function()
    ns.Toasts.Preview({
        toastType = "instance",
        title = L()["UITEST_TOAST_INSTANCE"],
        subtitle = L()["ADDON_TITLE"],
    })
end)
Reg("popups", 90, function() return L()["PROFILES_EXPORT"] end, function()
    UI:ShowSettingsProfileExportDialog(L()["UITEST_SAMPLE"], L()["UITEST_SAMPLE"])
end)
Reg("popups", 100, function() return L()["UITEST_CATALOG_REPORT"] end, function()
    local loc = L()
    OneWoW_GUI:ShowReportDialog({
        key = "uitest_report",
        title = loc["ADDON_TITLE"],
        rows = {
            { kind = "prompt", text = loc["UITEST_CATALOG_REPORT"] },
            { kind = "source", text = loc["UITEST_SAMPLE"] },
            { kind = "usage", text = loc["UITEST_SAMPLE"] },
        },
        buttons = {
            { text = CANCEL },
            { text = loc["CATALOG_WRITE_PROCEED_DELETE"], danger = true, onClick = function() end },
        },
    })
end)

Reg("confirms", 10, function() return L()["OVR_UPGRADE_PAWN_ENABLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["OVR_UPGRADE_PAWN_ENABLE"],
        message = loc["OVR_UPGRADE_PAWN_DETECTED_TEXT"],
        buttons = {
            { text = loc["OVR_UPGRADE_PAWN_ENABLE"] },
            { text = loc["OVR_UPGRADE_PAWN_NO_THANKS"] },
        },
    })
end)
Reg("confirms", 20, function() return L()["UITEST_AUCTIONATOR"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["ADDON_TITLE"],
        message = loc["VALUE_AUCTIONATOR_POPUP_TEXT"],
        buttons = { { text = OKAY } },
    })
end)
Reg("confirms", 30, function() return L()["UITEST_TSM"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["ADDON_TITLE"],
        message = loc["VALUE_TSM_POPUP_TEXT"],
        buttons = { { text = OKAY } },
    })
end)
Reg("confirms", 40, function() return L()["WIZARD_APPLY_RELOAD"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["WIZARD_APPLY_RELOAD"],
        message = loc["WIZARD_RELOAD_TEXT"],
        buttons = {
            { text = loc["WIZARD_RELOAD_NOW"] },
            { text = LATER },
        },
    })
end)
Reg("confirms", 50, function() return L()["MANAGE_SCOPE_LABEL"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["MANAGE_SCOPE_LABEL"],
        message = loc["MANAGE_KEEP_EDITS"],
        buttons = {
            { text = loc["KEEP"] },
            { text = loc["DISCARD"] },
            { text = CANCEL },
        },
    })
end)
Reg("confirms", 60, function() return L()["PROFILES_DELETE_TITLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["PROFILES_DELETE_TITLE"],
        message = format(loc["PROFILES_DELETE_MSG"], loc["UITEST_SAMPLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Reg("confirms", 70, function() return L()["PROFILES_CHAR_DELETE_TITLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["PROFILES_CHAR_DELETE_TITLE"],
        message = format(loc["PROFILES_CHAR_DELETE_MSG"], loc["UITEST_SAMPLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Reg("confirms", 80, function() return L()["PROFILES_CHAR_RELOAD_TITLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["PROFILES_CHAR_RELOAD_TITLE"],
        message = loc["PROFILES_CHAR_RELOAD_MSG"],
        buttons = {
            { text = loc["WIZARD_RELOAD_NOW"] },
            { text = LATER },
        },
    })
end)
Reg("confirms", 90, function() return L()["UITEST_DELETE_ROLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = DELETE,
        message = format(loc["ROLES_DELETE_CONFIRM"], loc["UITEST_SAMPLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Reg("confirms", 100, function() return L()["CHARS_REMOVE_CONFIRM_TITLE"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = loc["CHARS_REMOVE_CONFIRM_TITLE"],
        message = format(loc["CHARS_REMOVE_CONFIRM"], 2, loc["UITEST_SAMPLE"]),
        width = 440,
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Reg("confirms", 110, function() return L()["UITEST_DELETE_SHORTCUT"] end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = DELETE,
        message = format(loc["SEARCH_SHORTCUT_ALIAS_DELETE"], loc["UITEST_SAMPLE"]),
        buttons = {
            { text = DELETE },
            { text = CANCEL },
        },
    })
end)
Reg("confirms", 120, function()
    local ref = "SAVED(" .. L()["UITEST_SAMPLE"] .. ")"
    return format(L()["SEARCH_SHORTCUTS_DUPLICATE_TITLE"], ref)
end, function()
    local loc = L()
    local ref = "SAVED(" .. loc["UITEST_SAMPLE"] .. ")"
    OneWoW_GUI:ShowPreviewConfirm({
        title = format(loc["SEARCH_SHORTCUTS_DUPLICATE_TITLE"], ref),
        message = format(loc["SEARCH_SHORTCUTS_DUPLICATE_BODY"], ref),
        buttons = {
            { text = loc["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] },
            { text = loc["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] },
        },
    })
end)
Reg("confirms", 130, function() return format(L()["DATABASE_MANAGER_RESET_TITLE"], L()["UITEST_SAMPLE"]) end, function()
    local loc = L()
    OneWoW_GUI:ShowPreviewConfirm({
        title = format(loc["DATABASE_MANAGER_RESET_TITLE"], loc["UITEST_SAMPLE"]),
        message = format(loc["DATABASE_MANAGER_RESET_TEXT"], loc["UITEST_SAMPLE"]),
        showBrand = true,
        buttons = {
            { text = RESET },
            { text = CANCEL },
        },
    })
end)
