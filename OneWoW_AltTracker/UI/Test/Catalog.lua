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

local function ProfessionStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-professions.lua",
        show = function(parent)
            local card = ns.UI.CreateProfessionsStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
end

local function EquipmentStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-equipment.lua",
        show = function(parent)
            local card = ns.UI.CreateEquipmentStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
end

local function ProgressStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-progress.lua",
        show = function(parent)
            local card = ns.UI.CreateProgressStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
end

local function LockoutsStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-lockouts.lua",
        show = function(parent)
            local card = ns.UI.CreateLockoutsStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
end

local function SummaryStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-summary.lua",
        show = function(parent)
            local card = ns.UI.CreateSummaryStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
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

Row("AT-t-summary-M01", "UI/t-summary.lua", "main", function() return L()["SUMMARY"] end, function()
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
        Row("AT-t-progress-M-" .. id, "UI/t-progress.lua", "main", function()
            return Join(L()["PROGRESS"], sub.label())
        end, function()
            OpenProgress(id)
        end)
    end
end

Row("AT-t-bank-M01", "UI/t-bank.lua", "main", function() return Join(BANK, L()["BANK_PERSONAL"]) end, function() OpenBank("personal") end)
Row("AT-t-bank-M02", "UI/t-bank.lua", "main", function() return Join(BANK, L()["BANK_WARBAND"]) end, function() OpenBank("warband") end)
Row("AT-t-bank-M03", "UI/t-bank.lua", "main", function() return Join(BANK, GUILD) end, function() OpenBank("guild") end)
Row("AT-t-bank-M04", "UI/t-bank.lua", "main", function() return Join(BANK, L()["BANK_BAGS"]) end, function() OpenBank("bags") end)
Row("AT-t-bank-D01", "UI/t-bank.lua", "dialogs", function() return CoreL()["CMD_KEYWORD_HELP"] end, function()
    OneWoW_GUI:ShowKeywordHelp()
end)
Dropdown("AT-t-bank-W01", "UI/t-bank.lua", function() return L()["CHARACTERS"] end, { width = 170 })
Dropdown("AT-t-bank-W02", "UI/t-bank.lua", function() return GUILD end, { width = 170 })
ns.UITest("AT-t-bank-W03", "controls", function() return L()["SEARCH"] end, {
    file = "UI/t-bank.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            placeholderText = L()["SEARCH"],
        })
    end,
})
ns.UITest("AT-t-bank-W04", "buttons", function() return CoreL()["CMD_KEYWORD_HELP"] end, {
    file = "UI/t-bank.lua",
    show = function(parent)
        return OneWoW_GUI:CreateKeywordHelpButton(parent, { size = 22 })
    end,
})
Button("AT-t-bank-W05", "UI/t-bank.lua", function() return L()["BANK_PERSONAL"] end, { height = 28 })
Button("AT-t-bank-W06", "UI/t-bank.lua", function() return L()["BANK_WARBAND"] end, { height = 28 })
Button("AT-t-bank-W07", "UI/t-bank.lua", function() return GUILD end, { height = 28 })
Button("AT-t-bank-W08", "UI/t-bank.lua", function() return L()["BANK_BAGS"] end, { height = 28 })
Row("AT-t-equipment-M01", "UI/t-equipment.lua", "main", function() return L()["SUBTAB_EQUIPMENT"] end, function() OpenModule("equipment") end)
Row("AT-t-professions-M01", "UI/t-professions.lua", "main", function() return L()["SUBTAB_PROFESSIONS"] end, function() OpenModule("professions") end)
Row("AT-t-auctions-M01", "UI/t-auctions.lua", "main", function() return AUCTIONS end, function() OpenModule("auctions") end)
Row("AT-ah-prices-M01", "UI/ah-prices.lua", "main", function() return L()["AH_PANEL_TITLE"] end, function()
    ns.AHPrices:ShowForReview()
end)
Row("AT-t-financials-M01", "UI/t-financials.lua", "main", function() return L()["SUBTAB_FINANCIALS"] end, function() OpenFinancials(false, false) end)
Row("AT-t-financials-M02", "UI/t-financials.lua", "main", function() return Join(L()["SUBTAB_FINANCIALS"], L()["FIN_DASHBOARD"]) end, function() OpenFinancials(true, false) end)
Row("AT-t-financials-M03", "UI/t-financials.lua", "main", function() return Join(L()["SUBTAB_FINANCIALS"], SETTINGS) end, function() OpenFinancials(false, true) end)
Row("AT-t-items-M01", "UI/t-items.lua", "main", function() return ITEMS end, function()
    SetCheck(OpenModule("items").checkDupes, false)
end)
Row("AT-t-items-M02", "UI/t-items.lua", "main", function() return Join(ITEMS, L()["DUPE_TOGGLE"]) end, function()
    SetCheck(OpenModule("items").checkDupes, true)
end)
Row("AT-t-actionbars-M01", "UI/t-actionbars.lua", "main", function() return L()["SUBTAB_ACTIONBARS"] end, function() OpenModule("actionbars") end)
Row("AT-t-lockouts-M01", "UI/t-lockouts.lua", "main", function() return L()["LOCKOUTS"] end, function() OpenModule("lockouts") end)
LockoutsStat("AT-t-lockouts-W01", function() return L()["ATTENTION"] end, function()
    return {
        label = L()["ATTENTION"],
        value = "0",
        ttTitle = L()["ATTENTION"],
        ttDesc = L()["TT_LOCKOUTS_ATTENTION_DESC"],
    }
end)
LockoutsStat("AT-t-lockouts-W02", function() return L()["LOCKOUTS_ACTIVE"] end, function()
    return {
        label = L()["LOCKOUTS_ACTIVE"],
        value = "0",
        ttTitle = L()["TT_LOCKOUTS_ACTIVE"],
        ttDesc = L()["TT_LOCKOUTS_ACTIVE_DESC"],
    }
end)
LockoutsStat("AT-t-lockouts-W03", function() return DUNGEONS end, function()
    return {
        label = DUNGEONS,
        value = "0",
        ttTitle = DUNGEONS,
        ttDesc = L()["TT_LOCKOUTS_DUNGEONS_DESC"],
    }
end)
LockoutsStat("AT-t-lockouts-W04", function() return RAIDS end, function()
    return {
        label = RAIDS,
        value = "0",
        ttTitle = RAIDS,
        ttDesc = L()["TT_LOCKOUTS_RAIDS_DESC"],
    }
end)
LockoutsStat("AT-t-lockouts-W05", function() return L()["LOCKOUTS_NEXT_IN"] end, function()
    return {
        label = L()["LOCKOUTS_NEXT_IN"],
        value = string.format("%d%s", 0, L()["FMT_MINUTE_SHORT"]),
        ttTitle = L()["LOCKOUTS_NEXT_IN"],
        ttDesc = L()["TT_LOCKOUTS_NEXT_IN_DESC"],
    }
end)
ns.UITest("AT-t-lockouts-W06", "buttons", function() return L()["TT_COL_STAR"] end, {
    file = "UI/t-lockouts.lua",
    show = function(parent)
        return ns.UI.CreateFavoriteStarButton(parent, FirstCharKey() or "preview")
    end,
})
Row("AT-t-settings-M01", "UI/t-settings.lua", "main", function() return Join(SETTINGS, L()["ADDON_TITLE_SHORT"]) end, OpenSettings)

Row("AT-t-summary-D01", "UI/t-summary.lua", "dialogs", function() return L()["PLAYTIME_BY_CLASS"] end, function()
    ns.UI.ShowPlaytimeDialog()
end)
SummaryStat("AT-t-summary-W01", function() return L()["ATTENTION"] end, function()
    return {
        label = L()["ATTENTION"],
        value = "-",
        ttTitle = L()["ATTENTION"],
        ttDesc = L()["TT_ATTENTION_DESC"],
    }
end)
SummaryStat("AT-t-summary-W02", function() return L()["CHARACTERS"] end, function()
    return {
        label = L()["CHARACTERS"],
        value = "0",
        ttTitle = L()["CHARACTERS"],
        ttDesc = L()["TT_CHARACTERS_DESC"],
    }
end)
SummaryStat("AT-t-summary-W03", function() return L()["TOTAL_GOLD"] end, function()
    return {
        label = L()["TOTAL_GOLD"],
        value = OneWoW.Format.FormatGold(0),
        ttTitle = L()["GOLD_TOTAL"],
        ttDesc = L()["TT_TOTAL_GOLD_DESC"],
    }
end)
SummaryStat("AT-t-summary-W04", function() return L()["FACTIONS"] end, function()
    return {
        label = L()["FACTIONS"],
        value = "0/0",
        ttTitle = L()["FACTIONS"],
        ttDesc = L()["TT_FACTIONS_DESC"],
    }
end)
SummaryStat("AT-t-summary-W05", function() return L()["RESTED"] end, function()
    return {
        label = L()["RESTED"],
        value = "0",
        ttTitle = L()["TT_RESTED"],
        ttDesc = L()["TT_RESTED_DESC"],
    }
end)
SummaryStat("AT-t-summary-W06", function() return L()["PLAYTIME"] end, function()
    return {
        label = L()["PLAYTIME"],
        value = ns.UI.FormatPlaytimeCompact(0),
        ttTitle = L()["PLAYTIME"],
        ttDesc = L()["TT_PLAYTIME_DESC"],
        onClick = function() end,
        extraTooltipLines = {
            { text = L()["TT_PLAYTIME_CLICK"], colorKey = "TEXT_ACCENT", wrap = true },
        },
    }
end)
SummaryStat("AT-t-summary-W07", function() return MOUNTS end, function()
    return {
        label = MOUNTS,
        value = "0(0)",
        ttTitle = MOUNTS,
        ttDesc = L()["TT_MOUNTS_DESC"],
        onClick = function() end,
        extraTooltipLines = {
            { text = L()["TT_CLICK_OPEN"], colorKey = "TEXT_ACCENT", wrap = true },
        },
    }
end)
SummaryStat("AT-t-summary-W08", function() return PETS end, function()
    return {
        label = PETS,
        value = "0",
        ttTitle = PETS,
        ttDesc = L()["TT_PETS_DESC"],
        onClick = function() end,
        extraTooltipLines = {
            { text = L()["TT_CLICK_OPEN"], colorKey = "TEXT_ACCENT", wrap = true },
        },
    }
end)
SummaryStat("AT-t-summary-W09", function() return L()["PRIMARY_PROFESSIONS"] end, function()
    return {
        label = L()["PRIMARY_PROFESSIONS"],
        value = "0/" .. #ns.ProfessionData.PRIMARY_PROFESSIONS,
        ttTitle = L()["PRIMARY_PROFESSIONS"],
        ttDesc = L()["TT_PRIMARY_PROFESSIONS_DESC"],
    }
end)
SummaryStat("AT-t-summary-W10", function() return ACHIEVEMENTS end, function()
    return {
        label = ACHIEVEMENTS,
        value = "0",
        ttTitle = ACHIEVEMENTS,
        ttDesc = L()["TT_ACHIEVEMENTS_DESC"],
        onClick = function() end,
        extraTooltipLines = {
            { text = L()["TT_CLICK_OPEN"], colorKey = "TEXT_ACCENT", wrap = true },
        },
    }
end)
ns.UITest("AT-t-summary-W11", "buttons", function() return L()["TT_COL_STAR"] end, {
    file = "UI/t-summary.lua",
    show = function(parent)
        return ns.UI.CreateFavoriteStarButton(parent, FirstCharKey() or "preview")
    end,
})
EquipmentStat("AT-t-equipment-W01", function() return L()["ATTENTION"] end, function()
    return {
        label = L()["ATTENTION"],
        value = "0",
        ttTitle = L()["ATTENTION"],
        ttDesc = L()["TT_EQUIPMENT_ATTENTION_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W02", function() return L()["CHARACTERS"] end, function()
    return {
        label = L()["CHARACTERS"],
        value = "0",
        ttTitle = L()["CHARACTERS"],
        ttDesc = L()["TT_EQUIPMENT_CHARACTERS_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W03", function() return L()["PROGRESS_AVG_ILVL"] end, function()
    return {
        label = L()["PROGRESS_AVG_ILVL"],
        value = "0",
        ttTitle = L()["TT_EQUIPMENT_AVG_ILVL"],
        ttDesc = L()["TT_EQUIPMENT_AVG_ILVL_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W04", function() return L()["EQUIPMENT_HIGHEST_ILVL"] end, function()
    return {
        label = L()["EQUIPMENT_HIGHEST_ILVL"],
        value = "0",
        ttTitle = L()["EQUIPMENT_HIGHEST_ILVL"],
        ttDesc = L()["TT_EQUIPMENT_HIGHEST_ILVL_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W05", function() return L()["EQUIPMENT_LOWEST_ILVL"] end, function()
    return {
        label = L()["EQUIPMENT_LOWEST_ILVL"],
        value = "0",
        ttTitle = L()["EQUIPMENT_LOWEST_ILVL"],
        ttDesc = L()["TT_EQUIPMENT_LOWEST_ILVL_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W06", function() return L()["EQUIPMENT_MISSING_ENCHANTS"] end, function()
    return {
        label = L()["EQUIPMENT_MISSING_ENCHANTS"],
        value = "0",
        ttTitle = L()["EQUIPMENT_MISSING_ENCHANTS"],
        ttDesc = L()["TT_EQUIPMENT_MISSING_ENCHANTS_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W07", function() return L()["EQUIPMENT_MISSING_GEMS"] end, function()
    return {
        label = L()["EQUIPMENT_MISSING_GEMS"],
        value = "0",
        ttTitle = L()["EQUIPMENT_MISSING_GEMS"],
        ttDesc = L()["TT_EQUIPMENT_MISSING_GEMS_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W08", function() return L()["EQUIPMENT_LOW_DURABILITY"] end, function()
    return {
        label = L()["EQUIPMENT_LOW_DURABILITY"],
        value = "0",
        ttTitle = L()["EQUIPMENT_LOW_DURABILITY"],
        ttDesc = L()["TT_EQUIPMENT_LOW_DURABILITY_DESC"],
    }
end)
EquipmentStat("AT-t-equipment-W09", function() return L()["EQUIPMENT_SET_BONUSES"] end, function()
    return {
        label = L()["EQUIPMENT_SET_BONUSES"],
        value = "0",
        ttTitle = L()["EQUIPMENT_SET_BONUSES"],
        ttDesc = L()["TT_EQUIPMENT_SET_BONUSES_DESC"],
    }
end)
ns.UITest("AT-t-equipment-W10", "buttons", function() return L()["TT_COL_STAR"] end, {
    file = "UI/t-equipment.lua",
    show = function(parent)
        return ns.UI.CreateFavoriteStarButton(parent, FirstCharKey() or "preview")
    end,
})
ProfessionStat("AT-t-professions-W01", function() return L()["ATTENTION"] end, function()
    return {
        label = L()["ATTENTION"],
        value = "0",
        ttTitle = L()["ATTENTION"],
        ttDesc = L()["TT_PROF_ATTENTION_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W02", function() return L()["CHARACTERS"] end, function()
    return {
        label = L()["CHARACTERS"],
        value = "0",
        ttTitle = L()["CHARACTERS"],
        ttDesc = L()["TT_PROF_CHARACTERS_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W03", function() return L()["PROF_PRIMARY_PROFS"] end, function()
    return {
        label = L()["PROF_PRIMARY_PROFS"],
        value = "0/11",
        ttTitle = L()["PRIMARY_PROFESSIONS"],
        ttDesc = L()["TT_PROF_PRIMARY_PROFS_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W04", function() return L()["PROF_SECONDARY_PROFS"] end, function()
    return {
        label = L()["PROF_SECONDARY_PROFS"],
        value = "0/3",
        ttTitle = L()["TT_PROF_SECONDARY_PROFS"],
        ttDesc = L()["TT_PROF_SECONDARY_PROFS_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W05", function() return L()["PROF_MAX_LEVEL"] end, function()
    return {
        label = L()["PROF_MAX_LEVEL"],
        value = "0",
        ttTitle = L()["PROF_MAX_LEVEL"],
        ttDesc = L()["TT_PROF_MAX_LEVEL_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W06", function() return L()["PROF_NO_PROFESSIONS"] end, function()
    return {
        label = L()["PROF_NO_PROFESSIONS"],
        value = "0",
        ttTitle = L()["PROF_NO_PROFESSIONS"],
        ttDesc = L()["TT_PROF_NO_PROFESSIONS_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W07", function() return L()["PROF_INCOMPLETE_SECONDARY"] end, function()
    return {
        label = L()["PROF_INCOMPLETE_SECONDARY"],
        value = "0",
        ttTitle = L()["PROF_INCOMPLETE_SECONDARY"],
        ttDesc = L()["TT_PROF_INCOMPLETE_SECONDARY_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W08", function() return L()["PROF_MISSING_EQUIPMENT"] end, function()
    return {
        label = L()["PROF_MISSING_EQUIPMENT"],
        value = "0",
        ttTitle = L()["PROF_MISSING_EQUIPMENT"],
        ttDesc = L()["TT_PROF_MISSING_EQUIPMENT_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W09", function() return L()["PROF_RECIPES"] end, function()
    return {
        label = L()["PROF_RECIPES"],
        value = "0/0",
        ttTitle = L()["TT_PROF_RECIPES"],
        ttDesc = L()["TT_PROF_RECIPES_DESC"],
    }
end)
ProfessionStat("AT-t-professions-W10", function() return L()["PROF_TOOLS_MISSING"] end, function()
    return {
        label = L()["PROF_TOOLS_MISSING"],
        value = "0",
        ttTitle = L()["PROF_TOOLS_MISSING"],
        ttDesc = L()["TT_PROF_TOOLS_MISSING_DESC"],
    }
end)
ns.UITest("AT-t-professions-W11", "buttons", function() return L()["TT_COL_STAR"] end, {
    file = "UI/t-professions.lua",
    show = function(parent)
        return ns.UI.CreateFavoriteStarButton(parent, FirstCharKey() or "preview")
    end,
})
Row("AT-MailDetail-D01", "UI/MailDetail.lua", "dialogs", function()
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
ns.UITest("AT-MailDetail-W01", "controls", function()
    return L()["MAIL_DETAIL_COL_SENDER"]
end, {
    file = "UI/MailDetail.lua",
    show = function(parent)
        return ns.UI.CreateMailDetailSampleRow(parent)
    end,
})
Row("AT-ProgressTracking-D01", "UI/ProgressTracking.lua", "dialogs", function() return L()["STATUS_TITLE"] end, function()
    ns.UI.ShowProgressTrackingDialog()
end)
Row("AT-ProgressTracking-C01", "UI/ProgressTracking.lua", "confirmations", function() return L()["OVERRIDE_RESET_DEFAULTS"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["OVERRIDE_RESET_DEFAULTS"],
        message = CONFIRM_RESET_SETTINGS,
        buttons = {
            { text = RESET },
            { text = CANCEL },
        },
    })
end)
Row("AT-ProgressTracking-C02", "UI/ProgressTracking.lua", "confirmations", function() return RESET end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = RESET,
        message = CONFIRM_RESET_SETTINGS,
        buttons = {
            { text = RESET },
            { text = CANCEL },
        },
    })
end)
Row("AT-t-settings-D01", "UI/t-settings.lua", "dialogs", function() return L()["SEASON_CHECKLIST_TITLE"] end, function()
    OpenSettings()
    ns.UI.ShowSeasonChecklist()
end)
Row("AT-t-financials-D01", "UI/t-financials.lua", "dialogs", function() return L()["FIN_EDIT_AMOUNT"] end, function()
    ns.UI.ShowEditAmountDialog(SampleTx())
end)
Row("AT-t-financials-D02", "UI/t-financials.lua", "dialogs", function() return L()["FIN_EDIT_ITEM"] end, function()
    ns.UI.ShowEditItemNameDialog(SampleTx())
end)
Row("AT-t-financials-D03", "UI/t-financials.lua", "dialogs", function() return L()["FIN_EDIT_CATEGORY"] end, function()
    ns.UI.ShowChangeCategoryMenu(SampleTx())
end)
Row("AT-t-financials-D04", "UI/t-financials.lua", "dialogs", function() return L()["FIN_CONTEXT_TITLE"] end, function()
    ns.UI.ShowTransactionContextMenu(SampleTx())
end)
Row("AT-t-actionbars-D01", "UI/t-actionbars.lua", "dialogs", function() return format(L()["AB_RESTORE_SINGLE"], L()["AB_PAGE_1"]) end, function()
    ns.UI.ShowRestoreBarDialog(Sample(), 1)
end)
Row("AT-t-actionbars-D02", "UI/t-actionbars.lua", "dialogs", function() return L()["AB_RESTORE_MACROS"] end, function()
    ns.UI.ShowRestoreMacrosDialog(Sample(), {
        macros = { account = { a = true, b = true }, character = { c = true } },
    })
end)
Row("AT-t-actionbars-D03", "UI/t-actionbars.lua", "dialogs", function() return L()["AB_BACKUP_SET_TITLE"] end, function()
    ns.UI.ShowBackupDialog(nil)
end)
Row("AT-t-actionbars-D04", "UI/t-actionbars.lua", "dialogs", function() return L()["AB_RENAME_SET_TITLE"] end, function()
    ns.UI.ShowRenameDialog(nil, Sample())
end)
Row("AT-t-settings-D02", "UI/t-settings.lua", "dialogs", function() return CoreL()["CMD_KEYWORD_HELP"] end, function()
    OneWoW_GUI:ShowKeywordHelp()
end)

Row("AT-t-actionbars-C01", "UI/t-actionbars.lua", "confirmations", function() return L()["AB_DIALOG_RESTORE_ALL_TITLE"] end, function()
    ns.UI.ShowRestoreAllDialog(Sample())
end)
Row("AT-t-actionbars-C02", "UI/t-actionbars.lua", "confirmations", function() return L()["AB_DIALOG_RESTORE_SELECTED_TITLE"] end, function()
    ns.UI.ShowRestoreSelectedDialog(Sample(), { 1, 6, 5 }, nil)
end)
Row("AT-t-actionbars-C03", "UI/t-actionbars.lua", "confirmations", function() return L()["AB_DELETE_SET_TITLE"] end, function()
    ns.UI.ShowDeleteDialog(nil, Sample())
end)
Row("AT-t-financials-C01", "UI/t-financials.lua", "confirmations", function() return L()["FIN_DELETE_TX"] end, function()
    ns.UI.ShowDeleteConfirmation(SampleTx())
end)
Row("AT-t-financials-C02", "UI/t-financials.lua", "confirmations", function() return L()["FIN_RESET_DATA"] end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["FIN_RESET_CONFIRM"],
        message = L()["FIN_RESET_CONFIRM"],
        buttons = {
            { text = L()["FIN_RESET_ACCEPT"] },
            { text = CANCEL },
        },
    })
end)

local settingsDbNameKeys = {
    "AT_DB_CORE_NAME",
    "AT_DB_CHARACTER_NAME",
    "AT_DB_STORAGE_NAME",
    "AT_DB_PROFESSIONS_NAME",
    "AT_DB_ENDGAME_NAME",
    "AT_DB_ACCOUNTING_NAME",
    "AT_DB_AUCTIONS_NAME",
    "AT_DB_COLLECTIONS_NAME",
}
for i = 1, #settingsDbNameKeys do
    local key = settingsDbNameKeys[i]
    local shared = function() return OneWoW.Locale:GetTable("shared") end
    Row("AT-t-settings-C" .. string.format("%02d", i), "UI/t-settings.lua", "confirmations", function()
        return format(shared()["DATABASE_MANAGER_RESET_TITLE"], L()[key])
    end, function()
        local loc = shared()
        local name = L()[key]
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

Row("AT-ah-prices-C01", "UI/ah-prices.lua", "confirmations", function() return L()["AH_PANEL_TITLE"] end, function()
    ns.AHPrices:ShowEarlyScanConfirm()
end)
Button("AT-ah-prices-W01", "UI/ah-prices.lua", function() return L()["AH_PANEL_SCAN"] end, { text = L()["AH_PANEL_SCAN"] })
Button("AT-ah-prices-W04", "UI/ah-prices.lua", function() return L()["AH_PANEL_STOP_SCAN"] end, { text = L()["AH_PANEL_STOP_SCAN"] })
Check("AT-ah-prices-W02", "UI/ah-prices.lua", function() return L()["AH_PANEL_AUTO_SCAN"] end, { label = L()["AH_PANEL_AUTO_SCAN"] })
Dropdown("AT-ah-prices-W03", "UI/ah-prices.lua", function()
    return OneWoW.Locale:GetTable("shared")["SHARED_AH_SOURCE_LABEL"]
end, {
    text = function()
        return OneWoW.Locale:GetTable("shared")["SHARED_AH_SOURCE_ONEWOW"]
    end,
    width = 220,
})
ns.UITest("AT-ah-prices-W05", "controls", function() return L()["AH_PANEL_STAT_LAST"] end, {
    file = "UI/ah-prices.lua",
    show = function(parent)
        local strip = OneWoW_GUI:CreateSummaryStrip(parent, {
            insetX = 0,
            yOffset = 0,
            shadow = true,
            bgColor = "BG_SECONDARY",
            borderColor = "BORDER_SUBTLE",
            items = {
                {
                    label = L()["AH_PANEL_STAT_LAST"],
                    value = L()["AH_PANEL_STAT_NEVER"],
                    valueColor = "TEXT_PRIMARY",
                },
                {
                    label = L()["AH_PANEL_STAT_NEXT"],
                    value = L()["AH_PANEL_STAT_READY"],
                    valueColor = "TEXT_PRIMARY",
                    tooltipTitle = L()["AH_PANEL_SCAN"],
                    onClick = function() end,
                },
            },
        })
        strip:ClearAllPoints()
        strip:SetWidth(280)
        strip:Measure()
        return strip
    end,
})
ns.UITest("AT-ah-prices-W06", "controls", function() return L()["AH_PANEL_STAT_AUCTIONS"] end, {
    file = "UI/ah-prices.lua",
    show = function(parent)
        local strip = OneWoW_GUI:CreateSummaryStrip(parent, {
            insetX = 0,
            yOffset = 0,
            shadow = true,
            bgColor = "BG_SECONDARY",
            borderColor = "BORDER_SUBTLE",
            items = {
                {
                    label = L()["AH_PANEL_STAT_AUCTIONS"],
                    value = "-",
                    valueColor = "TEXT_PRIMARY",
                },
                {
                    label = L()["AH_PANEL_STAT_PRICES"],
                    value = "-",
                    valueColor = "TEXT_PRIMARY",
                },
            },
        })
        strip:ClearAllPoints()
        strip:SetWidth(280)
        strip:Measure()
        return strip
    end,
})
ns.UITest("AT-ah-prices-W07", "controls", function() return L()["AH_PANEL_SCAN_WAITING"] end, {
    file = "UI/ah-prices.lua",
    show = function(parent)
        local bar = OneWoW_GUI:CreateProgressBar(parent, {
            min = 0,
            max = 1,
            value = 0.4,
            showText = false,
            colorKey = "ACCENT_PRIMARY",
            trackKey = "BG_TERTIARY",
        })
        bar:SetWidth(220)
        return bar
    end,
})
Button("AT-ProgressTracking-W01", "UI/ProgressTracking.lua", function() return REMOVE end, { text = REMOVE, height = 20, danger = true })
Button("AT-ProgressTracking-W02", "UI/ProgressTracking.lua", function() return ADD end, { text = ADD, height = 22 })
Button("AT-ProgressTracking-W03", "UI/ProgressTracking.lua", function() return RESET end, { text = RESET, height = 22 })
Button("AT-ProgressTracking-W04", "UI/ProgressTracking.lua", function() return ADD end, { text = ADD, height = 22 })
Button("AT-ProgressTracking-W05", "UI/ProgressTracking.lua", function() return L()["OVERRIDE_RESET_DEFAULTS"] end, { text = L()["OVERRIDE_RESET_DEFAULTS"], height = 28, minWidth = 80 })
Button("AT-ProgressTracking-W06", "UI/ProgressTracking.lua", function() return CLOSE end, { text = CLOSE, height = 28, minWidth = 80 })
Button("AT-ProgressTracking-W07", "UI/ProgressTracking.lua", function() return RESET end, { text = RESET, height = 28, minWidth = 80 })
Button("AT-ProgressTracking-W08", "UI/ProgressTracking.lua", function() return CANCEL end, { text = CANCEL, height = 28, minWidth = 80 })
Check("AT-ProgressTracking-W09", "UI/ProgressTracking.lua", function() return CURRENCY end, { label = CURRENCY })
ns.UITest("AT-ProgressTracking-W10", "controls", function() return L()["OVERRIDE_ENTER_QUEST_ID"] end, {
    file = "UI/ProgressTracking.lua",
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, { width = 90, height = 22 })
        box:SetNumeric(true)
        box:SetMaxLetters(8)
        return box
    end,
})
ns.UITest("AT-ProgressTracking-W11", "controls", function() return L()["OVERRIDE_ENTER_CURRENCY_ID"] end, {
    file = "UI/ProgressTracking.lua",
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, { width = 90, height = 22 })
        box:SetNumeric(true)
        box:SetMaxLetters(8)
        return box
    end,
})
Button("AT-t-actionbars-W01", "UI/t-actionbars.lua", function() return L()["AB_BUTTON_BOTH"] end, { text = L()["AB_BUTTON_BOTH"], height = 28 })
Button("AT-t-actionbars-W02", "UI/t-actionbars.lua", function() return CANCEL end, { text = CANCEL, height = 28 })
Button("AT-t-actionbars-W03", "UI/t-actionbars.lua", function() return L()["RENAME"] end, { text = L()["RENAME"], height = 24, paddingX = 12 })
Button("AT-t-actionbars-W04", "UI/t-actionbars.lua", function() return DELETE end, { text = DELETE, height = 24, danger = true, paddingX = 12 })
Button("AT-t-actionbars-W05", "UI/t-actionbars.lua", function() return L()["AB_BTN_ALL_BARS"] end, { text = L()["AB_BTN_ALL_BARS"], height = 24, danger = true, paddingX = 12 })
Button("AT-t-actionbars-W06", "UI/t-actionbars.lua", function() return L()["AB_BTN_SELECTED"] end, { text = L()["AB_BTN_SELECTED"], height = 24, danger = true, paddingX = 12 })
Button("AT-t-actionbars-W07", "UI/t-actionbars.lua", function() return L()["AB_BTN_KEYBINDS"] end, { text = L()["AB_BTN_KEYBINDS"], height = 24, paddingX = 12 })
Button("AT-t-actionbars-W08", "UI/t-actionbars.lua", function() return MACROS end, { text = MACROS, height = 24, paddingX = 12 })
Check("AT-t-actionbars-W09", "UI/t-actionbars.lua", function() return L()["AB_SHOW_ALL_BARS"] end, { label = L()["AB_SHOW_ALL_BARS"] })
Button("AT-t-actionbars-W10", "UI/t-actionbars.lua", function() return L()["AB_LABEL_RESTORE"] end, { text = L()["AB_LABEL_RESTORE"], paddingX = 12, minWidth = 30 })
Button("AT-t-actionbars-W11", "UI/t-actionbars.lua", function() return L()["AB_BACKUP_SET"] end, { text = L()["AB_BACKUP_SET"], height = 28 })
Dropdown("AT-t-actionbars-W12", "UI/t-actionbars.lua", function() return ALL_CLASSES end, { text = ALL_CLASSES, width = 160 })
Button("AT-t-auctions-W01", "UI/t-auctions.lua", function() return L()["PLACEHOLDER_DELETE"] end, { text = L()["PLACEHOLDER_DELETE"], height = 22 })
Dropdown("AT-t-auctions-W02", "UI/t-auctions.lua", function() return L()["AUCTIONS_ALL_ALTS"] end, { text = L()["AUCTIONS_ALL_ALTS"], width = 150 })
Dropdown("AT-t-auctions-W03", "UI/t-auctions.lua", function() return L()["AUCTIONS_ALL_REALMS"] end, { text = L()["AUCTIONS_ALL_REALMS"], width = 130 })
ns.UITest("AT-t-auctions-W04", "controls", function() return L()["SEARCH_ITEMS"] end, {
    file = "UI/t-auctions.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 20,
            chrome = false,
            placeholderText = L()["SEARCH_ITEMS"],
        })
    end,
})
ns.UITest("AT-t-auctions-W05", "buttons", function() return CoreL()["CMD_KEYWORD_HELP"] end, {
    file = "UI/t-auctions.lua",
    show = function(parent)
        return OneWoW_GUI:CreateKeywordHelpButton(parent, { size = 20 })
    end,
})
ns.UITest("AT-t-auctions-W06", "buttons", function() return L()["MAIL_PENDING_PICKUP"] end, {
    file = "UI/t-auctions.lua",
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\Minimap\\Tracking\\Mailbox",
            size = 24,
            desaturated = true,
        })
    end,
})
Button("AT-t-auctions-W07", "UI/t-auctions.lua", function() return ALL end, { text = ALL, height = 24, toggleable = true })
Button("AT-t-auctions-W08", "UI/t-auctions.lua", function() return L()["AUCTIONS_FILTER_AUCTIONS"] end, { text = L()["AUCTIONS_FILTER_AUCTIONS"], height = 24, toggleable = true })
Button("AT-t-auctions-W09", "UI/t-auctions.lua", function() return L()["AUCTIONS_FILTER_BIDS"] end, { text = L()["AUCTIONS_FILTER_BIDS"], height = 24, toggleable = true })
Button("AT-t-auctions-W10", "UI/t-auctions.lua", function() return L()["AUCTIONS_EXPIRING"] end, { text = L()["AUCTIONS_EXPIRING"], height = 24, toggleable = true })
Button("AT-t-auctions-W11", "UI/t-auctions.lua", function() return HISTORY end, { text = HISTORY, height = 24, toggleable = true })
ns.UITest("AT-t-auctions-W12", "buttons", function() return L()["TT_COL_EXPAND"] end, {
    file = "UI/t-auctions.lua",
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "Gamepad_Rev_Plus_64",
            size = 14,
        })
    end,
})
local function AuctionsStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-auctions.lua",
        show = function(parent)
            local card = ns.UI.CreateAuctionsStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
end
AuctionsStat("AT-t-auctions-W13", function() return L()["ATTENTION"] end, function()
    return {
        label = L()["ATTENTION"],
        value = "0",
        ttTitle = L()["ATTENTION"],
        ttDesc = L()["TT_AUCTIONS_ATTENTION_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W14", function() return L()["AUCTIONS_TOTAL"] end, function()
    return {
        label = L()["AUCTIONS_TOTAL"],
        value = "0",
        ttTitle = L()["AUCTIONS_TOTAL"],
        ttDesc = L()["TT_AUCTIONS_TOTAL_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W15", function() return L()["AUCTIONS_ACTIVE"] end, function()
    return {
        label = L()["AUCTIONS_ACTIVE"],
        value = "0",
        ttTitle = L()["TT_AUCTIONS_ACTIVE"],
        ttDesc = L()["TT_AUCTIONS_ACTIVE_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W16", function() return L()["AUCTIONS_LIKELY_SOLD"] end, function()
    return {
        label = L()["AUCTIONS_LIKELY_SOLD"],
        value = "0",
        ttTitle = L()["AUCTIONS_LIKELY_SOLD"],
        ttDesc = L()["TT_AUCTIONS_LIKELY_SOLD_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W17", function() return L()["AUCTIONS_VALUE"] end, function()
    return {
        label = L()["AUCTIONS_VALUE"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
        ttTitle = L()["AUCTIONS_VALUE"],
        ttDesc = L()["TT_AUCTIONS_VALUE_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W18", function() return L()["CHARACTERS"] end, function()
    return {
        label = L()["CHARACTERS"],
        value = "0",
        ttTitle = L()["CHARACTERS"],
        ttDesc = L()["TT_AUCTIONS_CHARACTERS_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W19", function() return L()["AUCTIONS_EXPIRING"] end, function()
    return {
        label = L()["AUCTIONS_EXPIRING"],
        value = "0",
        ttTitle = L()["AUCTIONS_EXPIRING"],
        ttDesc = L()["TT_AUCTIONS_EXPIRING_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W20", function() return L()["AUCTIONS_EXPIRED"] end, function()
    return {
        label = L()["AUCTIONS_EXPIRED"],
        value = "0",
        ttTitle = L()["AUCTIONS_EXPIRED"],
        ttDesc = L()["TT_AUCTIONS_EXPIRED_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W21", function() return L()["MAIL_GOLD_WAITING"] end, function()
    return {
        label = L()["MAIL_GOLD_WAITING"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
        ttTitle = L()["TT_MAIL_GOLD_WAITING"],
        ttDesc = L()["TT_MAIL_GOLD_WAITING_DESC"],
    }
end)
AuctionsStat("AT-t-auctions-W22", function() return L()["HISTORY_GOLD_EARNED"] end, function()
    return {
        label = L()["HISTORY_GOLD_EARNED"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
        ttTitle = L()["TT_HISTORY_GOLD_EARNED"],
        ttDesc = L()["TT_HISTORY_GOLD_EARNED_DESC"],
    }
end)
Row("AT-t-auctions-D01", "UI/t-auctions.lua", "dialogs", function() return CoreL()["CMD_KEYWORD_HELP"] end, function()
    OneWoW_GUI:ShowKeywordHelp()
end)
Button("AT-t-financials-W01", "UI/t-financials.lua", function() return ACCEPT end, { text = ACCEPT, height = 26 })
Button("AT-t-financials-W02", "UI/t-financials.lua", function() return ACCEPT end, { text = ACCEPT, height = 26 })
Dropdown("AT-t-financials-W03", "UI/t-financials.lua", function() return L()["FIN_PERIOD_WEEK"] end, { text = L()["FIN_PERIOD_WEEK"], width = 120 })
Dropdown("AT-t-financials-W04", "UI/t-financials.lua", function() return ALL end, { text = ALL, width = 110 })
Button("AT-t-financials-W05", "UI/t-financials.lua", function() return ALL end, { text = ALL, height = 24 })
Button("AT-t-financials-W07", "UI/t-financials.lua", function() return L()["FIN_DASHBOARD"] end, { text = L()["FIN_DASHBOARD"], height = 24, toggleable = true })
Check("AT-t-financials-W08", "UI/t-financials.lua", function() return L()["FIN_GUILD_AS_PERSONAL"] end, { label = L()["FIN_GUILD_AS_PERSONAL"] })
Button("AT-t-financials-W09", "UI/t-financials.lua", function() return L()["FIN_RESET_DATA"] end, { text = L()["FIN_RESET_DATA"], height = 24, danger = true })
Dropdown("AT-t-financials-W06", "UI/t-financials.lua", function() return CATEGORY end, { text = ALL, width = 140 })
Dropdown("AT-t-financials-W10", "UI/t-financials.lua", function() return L()["FIN_DETAIL_RETENTION"] end, { text = OFF, width = 100 })
ns.UITest("AT-t-financials-W11", "buttons", function() return SETTINGS end, {
    file = "UI/t-financials.lua",
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "mechagon-projects",
            size = 24,
            tooltipTitle = SETTINGS,
            tooltipText = L()["FIN_OPTIONS_TT"],
        })
    end,
})
ns.UITest("AT-t-financials-W12", "buttons", function() return L()["TT_COL_EXPAND"] end, {
    file = "UI/t-financials.lua",
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "Gamepad_Rev_Plus_64",
            size = 14,
        })
    end,
})
local function FinancialsStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-financials.lua",
        show = function(parent)
            local card = ns.UI.CreateFinancialsStatCard(parent, spec())
            card:SetWidth(160)
            card:GetMeasuredHeight()
            return card
        end,
    })
end
FinancialsStat("AT-t-financials-W13", function() return L()["FIN_INCOME"] end, function()
    return {
        label = L()["FIN_INCOME"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
        ttTitle = L()["FIN_INCOME"],
        ttDesc = L()["TT_FIN_INCOME_DESC"],
    }
end)
FinancialsStat("AT-t-financials-W14", function() return L()["FIN_EXPENSE"] end, function()
    return {
        label = L()["FIN_EXPENSE"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
        ttTitle = L()["FIN_EXPENSE"],
        ttDesc = L()["TT_FIN_EXPENSE_DESC"],
    }
end)
FinancialsStat("AT-t-financials-W15", function() return L()["FIN_PROFIT"] end, function()
    return {
        label = L()["FIN_PROFIT"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
        ttTitle = L()["FIN_PROFIT"],
        ttDesc = L()["TT_FIN_PROFIT_DESC"],
    }
end)
FinancialsStat("AT-t-financials-W16", function() return L()["FIN_SUCCESS_RATE"] end, function()
    return {
        label = L()["FIN_SUCCESS_RATE"],
        value = "0",
        ttTitle = L()["TT_FIN_ROI"],
        ttDesc = L()["TT_FIN_ROI_DESC"],
    }
end)
FinancialsStat("AT-t-financials-W17", function() return L()["FIN_TRANSACTIONS"] end, function()
    return {
        label = L()["FIN_TRANSACTIONS"],
        value = "0",
        ttTitle = L()["FIN_TRANSACTIONS"],
        ttDesc = L()["TT_FIN_TRANSACTIONS_DESC"],
    }
end)
FinancialsStat("AT-t-financials-W18", function() return L()["FIN_CHIP_EARNED"] end, function()
    return {
        label = L()["FIN_CHIP_EARNED"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
    }
end)
FinancialsStat("AT-t-financials-W19", function() return L()["FIN_CHIP_SPENT"] end, function()
    return {
        label = L()["FIN_CHIP_SPENT"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
    }
end)
FinancialsStat("AT-t-financials-W20", function() return L()["FIN_CHIP_PROFIT"] end, function()
    return {
        label = L()["FIN_CHIP_PROFIT"],
        value = OneWoW.Format.FormatGold(0),
        money = true,
    }
end)
ns.UITest("AT-t-financials-W21", "controls", function() return L()["FIN_EDIT_ITEM"] end, {
    file = "UI/t-financials.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 300,
            height = 22,
        })
    end,
})
ns.UITest("AT-t-financials-W22", "controls", function() return L()["FIN_EDIT_AMOUNT"] end, {
    file = "UI/t-financials.lua",
    show = function(parent)
        return OneWoW_GUI:CreateMoneyInput(parent, {})
    end,
})
ns.UITest("AT-t-financials-W23", "controls", function() return L()["FIN_WALLET"] end, {
    file = "UI/t-financials.lua",
    show = function(parent)
        local panel = OneWoW_GUI:CreateMetricPanel(parent, {
            label = L()["FIN_WALLET"],
            ttTitle = L()["FIN_WALLET"],
            ttDesc = L()["TT_FIN_WALLET_DESC"],
        })
        panel:SetWidth(180)
        return panel
    end,
})
Check("AT-t-items-W01", "UI/t-items.lua", function() return PRIMARY end, { label = PRIMARY })
Check("AT-t-items-W02", "UI/t-items.lua", function() return SECONDARY end, { label = SECONDARY })
Check("AT-t-items-W03", "UI/t-items.lua", function() return L()["DUPE_OPT_SOCKET"] end, { label = L()["DUPE_OPT_SOCKET"] })
Check("AT-t-items-W04", "UI/t-items.lua", function() return L()["DUPE_OPT_TRACK"] end, { label = L()["DUPE_OPT_TRACK"] })
Check("AT-t-items-W05", "UI/t-items.lua", function() return L()["DUPE_OPT_SIMILAR"] end, { label = L()["DUPE_OPT_SIMILAR"] })
Check("AT-t-items-W06", "UI/t-items.lua", function() return L()["ITEMS_FILTER_BOUND"] end, { label = L()["ITEMS_FILTER_BOUND"] })
Check("AT-t-items-W07", "UI/t-items.lua", function() return L()["ITEMS_FILTER_NO_VENDOR"] end, { label = L()["ITEMS_FILTER_NO_VENDOR"] })
Check("AT-t-items-W08", "UI/t-items.lua", function() return L()["DUPE_TOGGLE"] end, { label = L()["DUPE_TOGGLE"] })
ns.UITest("AT-t-items-W09", "controls", function() return L()["SEARCH_ITEMS"] end, {
    file = "UI/t-items.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 22,
            chrome = false,
            placeholderText = L()["SEARCH_ITEMS"],
        })
    end,
})
ns.UITest("AT-t-items-W10", "buttons", function() return CoreL()["CMD_KEYWORD_HELP"] end, {
    file = "UI/t-items.lua",
    show = function(parent)
        return OneWoW_GUI:CreateKeywordHelpButton(parent, { size = 20 })
    end,
})
Dropdown("AT-t-items-W11", "UI/t-items.lua", function() return L()["DUPE_PRESET_SAME_ITEM"] end, {
    text = L()["DUPE_PRESET_SAME_ITEM"],
    width = 130,
})
Dropdown("AT-t-items-W12", "UI/t-items.lua", function() return L()["DUPE_ILVL_RANGE"] end, {
    text = L()["DUPE_ILVL_RANGE"],
    width = 95,
})
local function ItemsStat(id, label, spec)
    ns.UITest(id, "controls", label, {
        file = "UI/t-items.lua",
        show = function(parent)
            local overview = OneWoW_GUI:CreateOverviewPanel(parent, {
                columns = 1, height = 70, stats = { spec() },
            })
            return overview.panel
        end,
    })
end
ItemsStat("AT-t-items-W13", function() return L()["ITEMS_STAT_UNIQUE"] end, function()
    return {
        label = L()["ITEMS_STAT_UNIQUE"],
        value = "0",
        ttTitle = L()["ITEMS_STAT_UNIQUE"],
        ttDesc = L()["TT_ITEMS_STAT_UNIQUE_DESC"],
    }
end)
ItemsStat("AT-t-items-W14", function() return L()["ITEMS_STAT_TOTAL_QTY"] end, function()
    return {
        label = L()["ITEMS_STAT_TOTAL_QTY"],
        value = "0",
        ttTitle = L()["TT_ITEMS_STAT_TOTAL_QTY"],
        ttDesc = L()["TT_ITEMS_STAT_TOTAL_QTY_DESC"],
    }
end)
ItemsStat("AT-t-items-W15", function() return L()["ITEMS_STAT_VENDOR_VALUE"] end, function()
    return {
        label = L()["ITEMS_STAT_VENDOR_VALUE"],
        value = "0",
        ttTitle = L()["TT_ITEMS_STAT_VENDOR_VALUE"],
        ttDesc = L()["TT_ITEMS_STAT_VENDOR_VALUE_DESC"],
    }
end)
ItemsStat("AT-t-items-W16", function() return L()["ITEMS_STAT_AH_VALUE"] end, function()
    return {
        label = L()["ITEMS_STAT_AH_VALUE"],
        value = "0",
        ttTitle = L()["ITEMS_STAT_AH_VALUE"],
        ttDesc = L()["TT_ITEMS_STAT_AH_VALUE_DESC"],
    }
end)
ItemsStat("AT-t-items-W17", function() return L()["ITEMS_STAT_BOUND"] end, function()
    return {
        label = L()["ITEMS_STAT_BOUND"],
        value = "0",
        ttTitle = L()["ITEMS_STAT_BOUND"],
        ttDesc = L()["TT_ITEMS_STAT_BOUND_DESC"],
    }
end)
ns.UITest("AT-t-items-W18", "buttons", function() return L()["TT_ITEMS_COL_FAVORITE"] end, {
    file = "UI/t-items.lua",
    show = function(parent)
        return OneWoW_GUI:CreateFavoriteToggleButton(parent, {
            size = 18,
            favorite = false,
            tooltipTitle = L()["TT_ITEMS_COL_FAVORITE"],
            tooltipText = L()["TT_ITEMS_COL_FAVORITE_DESC"],
            onClick = function() end,
        })
    end,
})
Row("AT-t-items-D01", "UI/t-items.lua", "dialogs", function() return CoreL()["CMD_KEYWORD_HELP"] end, function()
    OneWoW_GUI:ShowKeywordHelp()
end)
Button("AT-t-progress-W01", "UI/t-progress.lua", function() return OPTIONS end, { text = OPTIONS, height = 24 })
ProgressStat("AT-t-progress-W02", function() return L()["CHARACTERS"] end, function()
    return {
        id = "characters",
        label = L()["CHARACTERS"],
        value = "0",
        ttTitle = L()["CHARACTERS"],
        ttDesc = L()["TT_PROGRESS_CHARACTERS_DESC"],
    }
end)
if ns.UI.RunsOn({ "retail" }) then
    ProgressStat("AT-t-progress-W03", function() return L()["PROGRESS_KEYS"] end, function()
        return {
            id = "keys",
            label = L()["PROGRESS_KEYS"],
            value = "0",
            ttTitle = L()["PROGRESS_KEYS"],
            ttDesc = L()["TT_PROGRESS_KEYS_DESC"],
        }
    end)
    ProgressStat("AT-t-progress-W04", function() return L()["PROGRESS_VAULT"] end, function()
        return {
            id = "vault",
            label = L()["PROGRESS_VAULT"],
            value = "0",
            ttTitle = L()["PROGRESS_VAULT"],
            ttDesc = L()["TT_PROGRESS_VAULT_DESC"],
        }
    end)
    ProgressStat("AT-t-progress-W05", function() return L()["PROGRESS_HIGHEST_KEY"] end, function()
        return {
            id = "highest",
            label = L()["PROGRESS_HIGHEST_KEY"],
            value = "0",
            ttTitle = L()["TT_PROGRESS_HIGHEST_KEY"],
            ttDesc = L()["TT_PROGRESS_HIGHEST_KEY_DESC"],
        }
    end)
    ProgressStat("AT-t-progress-W06", function() return L()["PROGRESS_AVG_RATING"] end, function()
        return {
            id = "rating",
            label = L()["PROGRESS_AVG_RATING"],
            value = "0",
            ttTitle = L()["PROGRESS_AVG_RATING"],
            ttDesc = L()["TT_PROGRESS_AVG_RATING_DESC"],
        }
    end)
end
ProgressStat("AT-t-progress-W07", function() return L()["PROGRESS_AVG_ILVL"] end, function()
    return {
        id = "ilvl",
        label = L()["PROGRESS_AVG_ILVL"],
        value = "0",
        ttTitle = L()["PROGRESS_AVG_ILVL"],
        ttDesc = L()["TT_PROGRESS_AVG_ILVL_DESC"],
    }
end)
if ns.UI.RunsOn({ "retail" }) then
    ProgressStat("AT-t-progress-W08", function() return L()["PROGRESS_WORLD_BOSSES"] end, function()
        return {
            id = "bosses",
            label = L()["PROGRESS_WORLD_BOSSES"],
            value = "0",
            ttTitle = L()["TT_PROGRESS_WORLD_BOSSES"],
            ttDesc = L()["TT_PROGRESS_WORLD_BOSSES_DESC"],
        }
    end)
    Button("AT-t-progress-W09", "UI/t-progress.lua", function() return L()["SUBTAB_MYTHICPLUS"] end, { text = function() return L()["SUBTAB_MYTHICPLUS"] end, height = 28 })
    Button("AT-t-progress-W11", "UI/t-progress.lua", function() return WEEKLY end, { text = function() return WEEKLY end, height = 28 })
end
Button("AT-t-progress-W10", "UI/t-progress.lua", function() return RAIDS end, { text = function() return RAIDS end, height = 28 })
Button("AT-t-progress-W12", "UI/t-progress.lua", function() return L()["SUBTAB_CURRENCIES"] end, { text = function() return L()["SUBTAB_CURRENCIES"] end, height = 28 })
ns.UITest("AT-t-progress-W13", "buttons", function() return L()["TT_COL_STAR"] end, {
    file = "UI/t-progress.lua",
    show = function(parent)
        return ns.UI.CreateFavoriteStarButton(parent, FirstCharKey() or "preview")
    end,
})
Check("AT-t-settings-W01", "UI/t-settings.lua", function() return L()["AT_PIN_CURRENT"] end, { label = L()["AT_PIN_CURRENT"] })
Button("AT-t-settings-W02", "UI/t-settings.lua", function() return OPTIONS end, { text = OPTIONS, height = 28 })
Button("AT-t-settings-W03", "UI/t-settings.lua", function() return L()["SEASON_CHECKLIST_BTN"] end, { text = L()["SEASON_CHECKLIST_BTN"], height = 28 })
ns.UITest("AT-t-settings-W04", "buttons", function()
    return CoreL()["ROLES_ALTS_SUBTAB"]
end, {
    file = "UI/t-settings.lua",
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = CoreL()["ROLES_ALTS_SUBTAB"],
            fontSize = 12,
            nav = true,
            onClick = function() end,
        })
    end,
})
for i = 1, #settingsDbNameKeys do
    local key = settingsDbNameKeys[i]
    Button("AT-t-settings-W" .. format("%02d", 4 + i), "UI/t-settings.lua", function()
        return Join(L()[key], RESET)
    end, { text = RESET, height = 28, danger = true })
end
Button("AT-t-settings-W13", "UI/t-settings.lua", function() return CLEAR_ALL end, { text = CLEAR_ALL, height = 28, minWidth = 80 })
Button("AT-t-settings-W14", "UI/t-settings.lua", function() return CLOSE end, { text = CLOSE, height = 28, minWidth = 80 })
local checklistCheckKeys = {
    "SEASON_P_RAIDS",
    "SEASON_P_DUNGEONS",
    "SEASON_P_CURRENCIES",
    "SEASON_P_BOSSES",
    "SEASON_P_WEEKLIES",
    "SEASON_PO_S1",
    "SEASON_PO_S2",
    "SEASON_PO_MID",
    "SEASON_PO_TOGGLES",
    "SEASON_BA_BONUS",
    "SEASON_TR_PRESET",
    "SEASON_B_MAXSLOTS",
    "SEASON_E_SLOTS",
    "SEASON_G_INTERFACE",
    "SEASON_G_JOURNAL",
}
for i = 1, #checklistCheckKeys do
    local key = checklistCheckKeys[i]
    Check("AT-t-settings-W" .. format("%02d", 14 + i), "UI/t-settings.lua", function()
        return L()[key]
    end, { label = function() return L()[key] end })
end
Button("AT-t-actionbars-W13", "UI/t-actionbars.lua", function() return format(L()["AB_BUTTON_ACCOUNT_ONLY"], 2) end, { text = function() return format(L()["AB_BUTTON_ACCOUNT_ONLY"], 2) end, height = 28 })
Button("AT-t-actionbars-W14", "UI/t-actionbars.lua", function() return format(L()["AB_BUTTON_CHARACTER_ONLY"], 2) end, { text = function() return format(L()["AB_BUTTON_CHARACTER_ONLY"], 2) end, height = 28 })
Button("AT-t-actionbars-W15", "UI/t-actionbars.lua", function() return SAVE end, { text = function() return SAVE end, height = 28, minWidth = 80 })
Button("AT-t-actionbars-W16", "UI/t-actionbars.lua", function() return L()["AB_BUTTON_RESTORE_ALL"] end, { text = function() return L()["AB_BUTTON_RESTORE_ALL"] end, height = 28, minWidth = 80, danger = true })
Button("AT-t-actionbars-W17", "UI/t-actionbars.lua", function() return L()["AB_RESTORE_SELECTED"] end, { text = function() return L()["AB_RESTORE_SELECTED"] end, height = 28, minWidth = 80, danger = true })
Button("AT-t-actionbars-W18", "UI/t-actionbars.lua", function() return L()["AB_LABEL_RESTORE"] end, { text = function() return L()["AB_LABEL_RESTORE"] end, height = 28, minWidth = 80 })
Button("AT-t-actionbars-W25", "UI/t-actionbars.lua", function() return CANCEL end, { text = function() return CANCEL end, height = 28, minWidth = 80 })
ns.UITest("AT-t-actionbars-W19", "controls", function() return L()["AB_SEARCH_HINT"] end, {
    file = "UI/t-actionbars.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            placeholderText = L()["AB_SEARCH_HINT"],
        })
    end,
})
ns.UITest("AT-t-actionbars-W20", "controls", function() return L()["AB_BACKUP_SET_TITLE"] end, {
    file = "UI/t-actionbars.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 300,
            height = 28,
        })
    end,
})
ns.UITest("AT-t-actionbars-W21", "controls", function() return L()["AB_RENAME_SET_TITLE"] end, {
    file = "UI/t-actionbars.lua",
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 300,
            height = 28,
        })
    end,
})
Dropdown("AT-t-actionbars-W22", "UI/t-actionbars.lua", function() return L()["AB_SELECT_TARGET_BAR"] end, {
    text = function() return L()["AB_PAGE_1"] end,
    width = 200,
    height = 28,
})
ns.UITest("AT-t-actionbars-W23", "controls", function() return L()["AB_BTN_SELECTED"] end, {
    file = "UI/t-actionbars.lua",
    show = function(parent)
        return OneWoW_GUI:CreateCheckbox(parent, {
            label = "",
            checked = false,
            onClick = function() end,
        })
    end,
})
ns.UITest("AT-t-actionbars-W24", "buttons", function() return L()["AB_FAVORITE_SET_TT"] end, {
    file = "UI/t-actionbars.lua",
    show = function(parent)
        return OneWoW_GUI:CreateFavoriteToggleButton(parent, {
            size = 16,
            favorite = false,
            tooltipTitle = L()["AB_FAVORITE_SET_TT"],
            tooltipText = L()["AB_FAVORITE_SET_TT_DESC"],
            onClick = function() end,
        })
    end,
})
ns.UITest("AT-t-actionbars-W26", "buttons", function() return L()["AB_SETS_LIST"] end, {
    file = "UI/t-actionbars.lua",
    show = function(parent)
        local row = OneWoW_GUI:CreateListRowBasic(parent, {
            height = 32,
            label = Sample(),
            showDot = true,
            dotEnabled = true,
            onClick = function() end,
        })
        row:SetWidth(220)
        return row
    end,
})
