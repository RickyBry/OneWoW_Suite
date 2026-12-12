local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local format = string.format

local function L()
    return ns.L
end

local function CoreL()
    return OneWoW.Locale:GetTable("OneWoW")
end

local function Sample()
    return CoreL()["UITEST_SAMPLE"]
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "alttracker",
        addonOrder = 3,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local screenOrder, popupOrder, confirmOrder = 10, 10, 10

local function Screen(label, run)
    Reg("screens", screenOrder, label, run)
    screenOrder = screenOrder + 10
end

local function Popup(label, run)
    Reg("popups", popupOrder, label, function()
        OneWoW_GUI:Preview(run)
    end)
    popupOrder = popupOrder + 10
end

local function Confirm(label, run)
    Reg("confirms", confirmOrder, label, function()
        OneWoW_GUI:Preview(run)
    end)
    confirmOrder = confirmOrder + 10
end

local function Join(left, right)
    return left .. " - " .. right
end

local function OpenModule(tab)
    local hub = OneWoW.UI
    hub:Show("alttracker")
    hub:SelectSubTab("alttracker", tab)
    return hub:GetContentFrame("alttracker", tab)
end

local function OpenSettings()
    local hub = OneWoW.UI
    hub:Show("settings")
    hub:SelectSubTab("settings", "alttracker")
end

local function FirstCharKey()
    local api = OneWoW_AltTracker_Character_API
    if api and api.GetAllCharacters then
        local all = api.GetAllCharacters()
        if all then
            local mine = OneWoW_GUI:GetCharacterKey()
            if mine and all[mine] then
                return mine
            end
            local key = next(all)
            if key then
                return key
            end
        end
    end
    return OneWoW_GUI:GetCharacterKey()
end

local function SetCheck(box, want)
    local on = box:GetChecked() and true or false
    if on ~= (want and true or false) then
        box:Click()
    end
end

local function OpenBank(kind)
    local buttons = OpenModule("bank").bankTypeButtons
    for i = 1, #buttons do
        if buttons[i].bankType == kind then
            buttons[i]:Click()
            return
        end
    end
end

local function OpenProgress(sub)
    local function selectSub()
        local frame = OpenModule("progress")
        if frame and frame.subTabBar then
            frame.subTabBar:Select(sub)
        end
    end
    selectSub()
    C_Timer.After(0.7, selectSub)
end

local function OpenFinancials(dashboard, options)
    local function apply()
        local frame = OpenModule("financials")
        if frame.dashboardMode ~= dashboard and frame.dashboardBtn then
            frame.dashboardBtn:Click()
        end
        if frame.optionsOpen ~= options and frame.settingsBtn then
            frame.settingsBtn:Click()
        end
    end
    apply()
    C_Timer.After(0.8, apply)
end

local function SampleTx()
    return {
        id = 0,
        amount = 1234567,
        itemName = Sample(),
        source = Sample(),
        category = "repair",
    }
end

Screen(function() return L()["SUMMARY"] end, function()
    OpenModule("summary")
end)

local progressSubs = {
    { id = "mythicplus", games = { "retail" }, label = function() return L()["SUBTAB_MYTHICPLUS"] end },
    { id = "raids", label = function() return RAIDS end },
    { id = "weekly", games = { "retail" }, label = function() return WEEKLY end },
    { id = "currencies", label = function() return L()["SUBTAB_CURRENCIES"] end },
}
for i = 1, #progressSubs do
    local sub = progressSubs[i]
    if ns.UI.RunsOn(sub.games) then
        local id = sub.id
        Screen(function()
            return Join(L()["PROGRESS"], sub.label())
        end, function()
            OpenProgress(id)
        end)
    end
end

Screen(function() return Join(BANK, L()["BANK_PERSONAL"]) end, function() OpenBank("personal") end)
Screen(function() return Join(BANK, L()["BANK_WARBAND"]) end, function() OpenBank("warband") end)
Screen(function() return Join(BANK, GUILD) end, function() OpenBank("guild") end)
Screen(function() return Join(BANK, L()["BANK_BAGS"]) end, function() OpenBank("bags") end)
Screen(function() return L()["SUBTAB_EQUIPMENT"] end, function() OpenModule("equipment") end)
Screen(function() return L()["SUBTAB_PROFESSIONS"] end, function() OpenModule("professions") end)
Screen(function() return AUCTIONS end, function() OpenModule("auctions") end)
Screen(function() return L()["AH_PANEL_TITLE"] end, function()
    ns.AHPrices:ShowForReview()
end)
Screen(function() return L()["SUBTAB_FINANCIALS"] end, function() OpenFinancials(false, false) end)
Screen(function() return Join(L()["SUBTAB_FINANCIALS"], L()["FIN_DASHBOARD"]) end, function() OpenFinancials(true, false) end)
Screen(function() return Join(L()["SUBTAB_FINANCIALS"], SETTINGS) end, function() OpenFinancials(false, true) end)
Screen(function() return ITEMS end, function()
    SetCheck(OpenModule("items").checkDupes, false)
end)
Screen(function() return Join(ITEMS, L()["DUPE_TOGGLE"]) end, function()
    SetCheck(OpenModule("items").checkDupes, true)
end)
Screen(function() return L()["SUBTAB_ACTIONBARS"] end, function() OpenModule("actionbars") end)
Screen(function() return L()["LOCKOUTS"] end, function() OpenModule("lockouts") end)
Screen(function() return Join(SETTINGS, L()["ADDON_TITLE_SHORT"]) end, OpenSettings)

Popup(function() return L()["PLAYTIME_BY_CLASS"] end, function()
    ns.UI.ShowPlaytimeDialog()
end)
Popup(function()
    local key = FirstCharKey()
    local name = key
    local api = OneWoW_AltTracker_Character_API
    if api and api.GetCharacterData and key then
        local data = api.GetCharacterData(key)
        if data and data.name and data.name ~= "" then
            name = data.name
        end
    end
    return format(L()["MAIL_DETAIL_TITLE"], name or "")
end, function()
    ns.UI.ShowMailDetail(FirstCharKey())
end)
Popup(function() return L()["STATUS_TITLE"] end, function()
    ns.UI.ShowProgressTrackingDialog()
end)
Popup(function() return L()["SEASON_CHECKLIST_TITLE"] end, function()
    OpenSettings()
    ns.UI.ShowSeasonChecklist()
end)
Popup(function() return L()["FIN_EDIT_AMOUNT"] end, function()
    ns.UI.ShowEditAmountDialog(SampleTx())
end)
Popup(function() return L()["FIN_EDIT_ITEM"] end, function()
    ns.UI.ShowEditItemNameDialog(SampleTx())
end)
Popup(function() return L()["FIN_EDIT_CATEGORY"] end, function()
    ns.UI.ShowChangeCategoryMenu(SampleTx())
end)
Popup(function() return L()["FIN_CONTEXT_TITLE"] end, function()
    ns.UI.ShowTransactionContextMenu(SampleTx())
end)
Popup(function() return format(L()["AB_RESTORE_SINGLE"], L()["AB_PAGE_1"]) end, function()
    ns.UI.ShowRestoreBarDialog(Sample(), 1)
end)
Popup(function() return L()["AB_RESTORE_MACROS"] end, function()
    ns.UI.ShowRestoreMacrosDialog(Sample(), {
        macros = { account = { a = true, b = true }, character = { c = true } },
    })
end)
Popup(function() return L()["AB_BACKUP_SET_TITLE"] end, function()
    ns.UI.ShowBackupDialog(nil)
end)
Popup(function() return L()["AB_RENAME_SET_TITLE"] end, function()
    ns.UI.ShowRenameDialog(nil, Sample())
end)
Popup(function() return CoreL()["CMD_KEYWORD_HELP"] end, function()
    OneWoW_GUI:ShowKeywordHelp()
end)

Confirm(function() return L()["AB_DIALOG_RESTORE_ALL_TITLE"] end, function()
    ns.UI.ShowRestoreAllDialog(Sample())
end)
Confirm(function() return L()["AB_DIALOG_RESTORE_SELECTED_TITLE"] end, function()
    ns.UI.ShowRestoreSelectedDialog(Sample(), { 1, 6, 5 }, nil)
end)
Confirm(function() return L()["AB_DELETE_SET_TITLE"] end, function()
    ns.UI.ShowDeleteDialog(nil, Sample())
end)
Confirm(function() return L()["FIN_DELETE_TX"] end, function()
    ns.UI.ShowDeleteConfirmation(SampleTx())
end)
Confirm(function() return L()["FIN_RESET_DATA"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["FIN_RESET_CONFIRM"],
        message = L()["FIN_RESET_CONFIRM"],
        buttons = {
            { text = L()["FIN_RESET_ACCEPT"] },
            { text = CANCEL },
        },
    })
end)

local databaseNames = {
    "AltTracker Core",
    "Character Data",
    "Storage & Mail",
    "Professions",
    "Endgame Content",
    "Accounting",
    "Auctions",
    "Collections",
}
for i = 1, #databaseNames do
    local name = databaseNames[i]
    local shared = function() return OneWoW.Locale:GetTable("shared") end
    Confirm(function()
        return format(shared()["DATABASE_MANAGER_RESET_TITLE"], name)
    end, function()
        local loc = shared()
        OneWoW_GUI:ShowPreviewConfirm({
            title = format(loc["DATABASE_MANAGER_RESET_TITLE"], name),
            message = format(loc["DATABASE_MANAGER_RESET_TEXT"], name),
            showBrand = true,
            buttons = {
                { text = RESET },
                { text = CANCEL },
            },
        })
    end)
end
