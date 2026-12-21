local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local MAX_ACCOUNT_MACROS = Constants.MacroConsts.MAX_ACCOUNT_MACROS
local MAX_CHARACTER_MACROS = Constants.MacroConsts.MAX_CHARACTER_MACROS

local UI = ns.UI

local function GetCharProfiles()
    return ns.db.global.charProfiles
end

-- ============================================================
-- Backend
-- ============================================================

ns.CharProfiles = {}
local Module = ns.CharProfiles

function Module:CaptureKeybinds()
    local bindings = {}
    for i = 1, GetNumBindings() do
        local command, _, key1, key2 = GetBinding(i)
        if command and (key1 or key2) then
            tinsert(bindings, { command = command, key1 = key1, key2 = key2 })
        end
    end
    return { bindings = bindings, count = #bindings, capturedAt = time() }
end

function Module:CaptureMacros()
    local account = {}
    local accountCount = 0
    for i = 1, MAX_ACCOUNT_MACROS do
        local name, iconTexture, body = GetMacroInfo(i)
        if name then
            local macroIcon
            if type(iconTexture) == "number" then
                macroIcon = iconTexture
            elseif type(iconTexture) == "string" then
                macroIcon = iconTexture:gsub("^Interface\\Icons\\", "")
            else
                macroIcon = "INV_Misc_QuestionMark"
            end
            account[i] = { id = i, name = name, icon = macroIcon, body = body }
            accountCount = accountCount + 1
        end
    end

    local character = {}
    local charCount = 0
    for i = MAX_ACCOUNT_MACROS + 1, MAX_ACCOUNT_MACROS + MAX_CHARACTER_MACROS do
        local name, iconTexture, body = GetMacroInfo(i)
        if name then
            local macroIcon
            if type(iconTexture) == "number" then
                macroIcon = iconTexture
            elseif type(iconTexture) == "string" then
                macroIcon = iconTexture:gsub("^Interface\\Icons\\", "")
            else
                macroIcon = "INV_Misc_QuestionMark"
            end
            character[i] = { id = i, name = name, icon = macroIcon, body = body }
            charCount = charCount + 1
        end
    end

    return {
        account = account,
        character = character,
        accountCount = accountCount,
        charCount = charCount,
        capturedAt = time(),
    }
end

function Module:CaptureGameSettings()
    if not ConsoleGetAllCommands or not GetCVar then return nil end
    local commands = ConsoleGetAllCommands()
    if not commands then return nil end
    local cvars = {}
    local count = 0
    for _, cmdInfo in ipairs(commands) do
        if cmdInfo.commandType == 0 and cmdInfo.command then
            local value = GetCVar(cmdInfo.command)
            if value ~= nil then
                cvars[cmdInfo.command] = value
                count = count + 1
            end
        end
    end
    if count == 0 then return nil end
    return { cvars = cvars, count = count, capturedAt = time() }
end

function Module:CaptureAddonSet()
    if not C_AddOns then return nil end
    local addons = {}
    local total = C_AddOns.GetNumAddOns()
    local charName = UnitName("player")
    for i = 1, total do
        local name, title = C_AddOns.GetAddOnInfo(i)
        if name then
            local state = C_AddOns.GetAddOnEnableState(name, charName)
            tinsert(addons, { name = name, title = title or name, enabled = (state == 2) })
        end
    end
    return { addons = addons, count = #addons, capturedAt = time() }
end

local ADDON_SETTINGS_MAP = {
    {
        dbName = "OneWoW_DB",
        displayName = "OneWoW",
        globalWrap = true,
        keys = {"language", "theme", "minimap", "mainFrameSize", "mainFramePosition", "portalHub", "settings", "searchCatalog"},
    },
    {
        dbName = "OneWoW_AltTracker_DB",
        displayName = "AltTracker",
        acedb = true,
        keys = {"language", "theme", "minimap", "mainFrameSize", "mainFramePosition", "altTrackerSettings", "overrides", "favorites", "seasonChecklist"},
    },
    {
        dbName = "OneWoW_QoL_DB",
        displayName = "QoL",
        acedb = true,
        keys = {"language", "theme", "lastTab", "minimap", "modules"},
    },
    {
        dbName = "OneWoW_Notes_DB",
        displayName = "Notes",
        acedb = true,
        keys = {"language", "theme", "minimap", "lastTab", "mainFrameSize", "mainFramePosition", "sortCompletedTasks", "zoneAlertsEnabled", "npcScanEnabled", "playerScanEnabled", "pinnedScale"},
    },
    {
        dbName = "OneWoW_Catalog_DB",
        displayName = "Catalog",
        acedb = true,
        keys = {"language", "theme", "lastTab", "minimap", "mainFrameSize", "mainFramePosition"},
    },
    {
        dbName = "OneWoW_Bags_DB",
        displayName = "Bags",
        keys = {"language", "theme", "minimap", "viewMode", "columns", "bagScale", "bankScale", "warbandBankScale", "guildBankScale", "iconSize", "autoOpen", "autoClose", "locked", "showBagsBar", "showNewItems", "recentItemDuration", "categorySort", "showEmptySlots"},
    },
    {
        dbName = "OneWoW_DirectDeposit_DB",
        displayName = "DirectDeposit",
        keys = {"language", "theme", "minimap", "directDeposit"},
    },
    {
        dbName = "OneWoW_ShoppingList_DB",
        displayName = "ShoppingList",
        globalWrap = true,
        keys = {"settings", "minimap"},
    },
    {
        dbName = "OneWoW_AltTracker_Character_DB",
        displayName = "AltTracker Character",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_AltTracker_Accounting_DB",
        displayName = "AltTracker Accounting",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_AltTracker_Auctions_DB",
        displayName = "AltTracker Auctions",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_AltTracker_Professions_DB",
        displayName = "AltTracker Professions",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_AltTracker_Collections_DB",
        displayName = "AltTracker Collections",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_AltTracker_Endgame_DB",
        displayName = "AltTracker Endgame",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_AltTracker_Storage_DB",
        displayName = "AltTracker Storage",
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_CatDB_ZoneDB_DB",
        displayName = "CatDB Places",
        acedb = true,
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_CatDB_TradeSkillDB_DB",
        displayName = "CatDB TradeSkillDB",
        acedb = true,
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_CatDB_NPCDB_DB",
        displayName = "CatDB NPCs",
        acedb = true,
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_CatDB_QuestDBCurrent_DB",
        displayName = "CatDB Quests",
        acedb = true,
        keys = {"settings"},
    },
    {
        dbName = "OneWoW_CatDB_ItemDB_DB",
        displayName = "CatDB Items",
        acedb = true,
        keys = {"settings"},
    },
}

local SETTINGS_MAP_BY_DBNAME = {}
for _, entry in ipairs(ADDON_SETTINGS_MAP) do
    SETTINGS_MAP_BY_DBNAME[entry.dbName] = entry
end

function Module:CaptureAddonSettings()
    local captured = {}
    local count = 0
    for _, entry in ipairs(ADDON_SETTINGS_MAP) do
        local db = _G[entry.dbName]
        if db then
            local source = db
            if (entry.acedb or entry.globalWrap) and type(db.global) == "table" then
                source = db.global
            end
            local settings = {}
            local hasData = false
            for _, key in ipairs(entry.keys) do
                if source[key] ~= nil then
                    if type(source[key]) == "table" then
                        settings[key] = CopyTable(source[key])
                    else
                        settings[key] = source[key]
                    end
                    hasData = true
                end
            end
            if hasData then
                captured[entry.dbName] = {
                    displayName = entry.displayName,
                    acedb = entry.acedb or false,
                    globalWrap = entry.globalWrap or false,
                    settings = settings,
                }
                count = count + 1
            end
        end
    end
    return { addons = captured, count = count, capturedAt = time() }
end

function Module:RestoreKeybinds(keybindData)
    if not keybindData or not keybindData.bindings then return 0 end
    LoadBindings(2)
    local count = 0
    for _, bindData in ipairs(keybindData.bindings) do
        if bindData.key1 then
            local ctx = C_KeyBindings.GetBindingContextForAction(bindData.command) or 1
            SetBinding(bindData.key1, bindData.command, ctx)
        end
        if bindData.key2 then
            local ctx = C_KeyBindings.GetBindingContextForAction(bindData.command) or 1
            SetBinding(bindData.key2, bindData.command, ctx)
        end
        count = count + 1
    end
    SaveBindings(2)
    return count
end

function Module:RestoreMacros(macroData, doAccount, doCharacter)
    if not macroData then return 0 end
    local count = 0

    local function FindOrCreate(macroInfo, isChar)
        if not macroInfo or not macroInfo.name then return end
        local existing = GetMacroIndexByName(macroInfo.name)
        if existing and existing > 0 then
            count = count + 1
            return
        end
        local numGlobal, numPerChar = GetNumMacros()
        local canCreate = isChar and (numPerChar < MAX_CHARACTER_MACROS) or (numGlobal < MAX_ACCOUNT_MACROS)
        if canCreate then
            local icon = macroInfo.icon or "INV_Misc_QuestionMark"
            local newId = CreateMacro(macroInfo.name, icon, macroInfo.body or "", isChar)
            if newId then count = count + 1 end
        else
            print(string.format(ns.L["PROFILES_CHAR_MACRO_SKIP"], macroInfo.name))
        end
    end

    if doAccount and macroData.account then
        for _, macroInfo in pairs(macroData.account) do
            FindOrCreate(macroInfo, false)
        end
    end
    if doCharacter and macroData.character then
        for _, macroInfo in pairs(macroData.character) do
            FindOrCreate(macroInfo, true)
        end
    end
    return count
end

function Module:RestoreGameSettings(gameData)
    if not gameData or not gameData.cvars or not SetCVar then return 0 end
    local count = 0
    for cvarName, value in pairs(gameData.cvars) do
        SetCVar(cvarName, value)
        count = count + 1
    end
    return count
end

function Module:RestoreAddonSet(addonData)
    if not addonData or not addonData.addons or not C_AddOns then return 0 end
    local charName = UnitName("player")
    local count = 0
    for _, addonInfo in ipairs(addonData.addons) do
        if C_AddOns.GetAddOnInfo(addonInfo.name) then
            local currentState = C_AddOns.GetAddOnEnableState(addonInfo.name, charName)
            local isEnabled = (currentState == 2)
            if addonInfo.enabled ~= isEnabled then
                if addonInfo.enabled then
                    C_AddOns.EnableAddOn(addonInfo.name, charName)
                else
                    C_AddOns.DisableAddOn(addonInfo.name, charName)
                end
                count = count + 1
            end
        end
    end
    return count
end

function Module:RestoreAddonSettings(addonData)
    if not addonData or not addonData.addons then return 0 end
    local count = 0
    for dbName, entry in pairs(addonData.addons) do
        local db = _G[dbName]
        if db then
            -- Resolve the wrap flags from the current map, not the snapshot:
            -- a profile captured before a DB changed shape (e.g. a flat root
            -- later gaining a .global subtable) must restore into the DB's
            -- current layout. Snapshot flags only cover dbNames that have
            -- since left the map.
            local mapEntry = SETTINGS_MAP_BY_DBNAME[dbName] or entry
            local target = db
            if (mapEntry.acedb or mapEntry.globalWrap) and type(db.global) == "table" then
                target = db.global
            end
            for key, value in pairs(entry.settings) do
                if type(value) == "table" then
                    target[key] = CopyTable(value)
                else
                    target[key] = value
                end
            end
            count = count + 1
        end
    end
    return count
end

function Module:SaveProfile(name, options)
    if not name or name == "" then
        print(ns.L["PROFILES_NAME_EMPTY"])
        return false
    end

    local profile = { name = name, timestamp = time(), savedBy = OneWoW_GUI:BuildCharKey() }

    if options.keybinds then
        profile.keybinds = self:CaptureKeybinds()
    end
    if options.accountMacros or options.characterMacros then
        local macros = self:CaptureMacros()
        if options.accountMacros then
            profile.accountMacros = { data = macros.account, count = macros.accountCount, capturedAt = macros.capturedAt }
        end
        if options.characterMacros then
            profile.characterMacros = { data = macros.character, count = macros.charCount, capturedAt = macros.capturedAt }
        end
    end
    if options.gameSettings then
        profile.gameSettings = self:CaptureGameSettings()
    end
    if options.addonSet then
        profile.addonSet = self:CaptureAddonSet()
    end
    if options.addonSettings then
        profile.addonSettings = self:CaptureAddonSettings()
    end

    GetCharProfiles()[name] = profile
    print(string.format(ns.L["PROFILES_CHAR_SAVED_OK"], name))
    return true
end

function Module:DeleteProfile(name)
    local profiles = GetCharProfiles()
    if not profiles[name] then return false end
    profiles[name] = nil
    print(string.format(ns.L["PROFILES_CHAR_DELETED"], name))
    return true
end

function Module:GetProfilesList()
    local profiles = GetCharProfiles()
    local list = {}
    for name, data in pairs(profiles) do
        if type(data) == "table" and data.name and data.timestamp then
            tinsert(list, { name = name, data = data })
        end
    end
    sort(list, function(a, b)
        return (a.data.timestamp or 0) > (b.data.timestamp or 0)
    end)
    return list
end

function Module:GetCurrentCounts()
    local counts = {}
    local bindCount = 0
    for i = 1, GetNumBindings() do
        local cmd, _, k1, k2 = GetBinding(i)
        if cmd and (k1 or k2) then bindCount = bindCount + 1 end
    end
    counts.keybinds = bindCount
    local numGlobal, numPerChar = GetNumMacros()
    counts.accountMacros = numGlobal or 0
    counts.characterMacros = numPerChar or 0
    counts.addonSet = C_AddOns.GetNumAddOns() or 0
    return counts
end

function Module:SerializeProfile(profile)
    local body = UI.SerializeVal(profile, 0)
    if not body then return nil end
    return ns.L["PROFILES_CHAR_EXPORT_FILE"] .. body
end

function Module:DeserializeProfile(str)
    if not str or str == "" then return nil, "PROFILES_ERR_EMPTY" end
    local cleaned = str:gsub("%-%-[^\n]*\n?", "")
    local func = loadstring("return " .. cleaned)
    if not func then return nil, "PROFILES_ERR_PARSE" end
    local ok, data = pcall(func)
    if not ok then return nil, "PROFILES_ERR_EXEC" end
    if type(data) ~= "table" then return nil, "PROFILES_ERR_FORMAT" end
    if type(data.name) ~= "string" or data.name == "" then return nil, "PROFILES_CHAR_ERR_NAME" end
    return data, nil
end

function Module:ImportProfile(str)
    local data, err = self:DeserializeProfile(str)
    if not data then return false, err end
    local profiles = GetCharProfiles()
    local name = data.name
    if profiles[name] then
        local base = name
        local i = 2
        while profiles[name] do
            name = base .. " (" .. i .. ")"
            i = i + 1
        end
        data.name = name
    end
    data.timestamp = data.timestamp or time()
    profiles[name] = data
    return true, name
end

-- ============================================================
-- Dialogs
-- ============================================================

local RESTORE_ROWS = {
    { key = "keybinds",        label = "PROFILES_CHAR_KEYBINDS",        result = "PROFILES_CHAR_N_KEYBINDS" },
    { key = "accountMacros",   label = "PROFILES_CHAR_ACC_MACROS",       result = "PROFILES_CHAR_N_ACC_MACROS" },
    { key = "characterMacros", label = "PROFILES_CHAR_CHAR_MACROS",      result = "PROFILES_CHAR_N_CHAR_MACROS" },
    { key = "gameSettings",    label = "PROFILES_CHAR_GAME",             result = "PROFILES_CHAR_N_GAME" },
    { key = "addonSet",        label = "PROFILES_CHAR_ADDON_SET",        result = "PROFILES_CHAR_N_ADDON_SET" },
    { key = "addonSettings",   label = "PROFILES_CHAR_ADDON_SETTINGS",   result = "PROFILES_CHAR_N_SETTINGS" },
}

local function IsRestoreChecked(dialog, key)
    local cb = dialog._restoreChecks[key]
    return cb:IsShown() and cb:GetChecked()
end

local function RestoreSelected(dialog)
    local L = ns.L
    local M = ns.CharProfiles
    local profile = dialog._profile
    local results = {}
    local reloadNeeded = false

    if IsRestoreChecked(dialog, "keybinds") then
        local n = M:RestoreKeybinds(profile.keybinds)
        tinsert(results, string.format(L["PROFILES_CHAR_N_KEYBINDS"], n))
    end
    if IsRestoreChecked(dialog, "accountMacros") then
        local n = M:RestoreMacros(
            { account = type(profile.accountMacros) == "table" and profile.accountMacros.data or {} },
            true, false)
        tinsert(results, string.format(L["PROFILES_CHAR_N_ACC_MACROS"], n))
    end
    if IsRestoreChecked(dialog, "characterMacros") then
        local n = M:RestoreMacros(
            { character = type(profile.characterMacros) == "table" and profile.characterMacros.data or {} },
            false, true)
        tinsert(results, string.format(L["PROFILES_CHAR_N_CHAR_MACROS"], n))
    end
    if IsRestoreChecked(dialog, "gameSettings") then
        local n = M:RestoreGameSettings(profile.gameSettings)
        tinsert(results, string.format(L["PROFILES_CHAR_N_GAME"], n))
        reloadNeeded = true
    end
    if IsRestoreChecked(dialog, "addonSet") then
        local n = M:RestoreAddonSet(profile.addonSet)
        tinsert(results, string.format(L["PROFILES_CHAR_N_ADDON_SET"], n))
        reloadNeeded = true
    end
    if IsRestoreChecked(dialog, "addonSettings") then
        local n = M:RestoreAddonSettings(profile.addonSettings)
        tinsert(results, string.format(L["PROFILES_CHAR_N_SETTINGS"], n))
        reloadNeeded = true
    end

    dialog:Hide()
    print(string.format(L["PROFILES_CHAR_RESTORED"], dialog._profileName))
    for _, line in ipairs(results) do
        print(string.format(L["PROFILES_CHAR_RESULT"], line))
    end

    if reloadNeeded then
        print(L["PROFILES_CHAR_RELOAD"])
        C_Timer.After(1.5, function()
            local reloadDialog = OneWoW_GUI:CreateConfirmDialog({
                title = L["PROFILES_CHAR_RELOAD_TITLE"],
                message = L["PROFILES_CHAR_RELOAD_MSG"],
                width = 420,
                buttons = {
                    { text = L["PROFILES_CHAR_RELOAD_NOW"], onClick = function() OneWoW_GUI:ReloadUI() end },
                    { text = LATER, onClick = function(d) d:Hide() end },
                },
            })
            reloadDialog.frame:Show()
        end)
    end

    if dialog._onRestored then dialog._onRestored() end
end

local function RestoreTextHeight(fs, width)
    fs:SetWidth(width)
    local text = fs:GetText()
    if text then fs:SetText(text) end
    local h = fs:GetStringHeight() or 0
    if h < 1 then
        local _, size = fs:GetFont()
        h = (size or 12) + 2
    end
    return h
end

local function LayoutRestoreDialog(dialog)
    local cf = dialog.contentFrame
    local frame = dialog.frame
    local width = cf:GetWidth() or 0
    if width < 80 then
        width = (frame:GetWidth() or 480) - 2
    end
    width = width - 30
    if width < 40 then width = 420 end

    local y = -10
    frame._savedDate:ClearAllPoints()
    frame._savedDate:SetPoint("TOPLEFT", cf, "TOPLEFT", 15, y)
    y = y - RestoreTextHeight(frame._savedDate, width) - 4
    if frame._savedBy:IsShown() then
        frame._savedBy:ClearAllPoints()
        frame._savedBy:SetPoint("TOPLEFT", cf, "TOPLEFT", 15, y)
        y = y - RestoreTextHeight(frame._savedBy, width) - 8
    else
        y = y - 4
    end
    frame._selectLabel:ClearAllPoints()
    frame._selectLabel:SetPoint("TOPLEFT", cf, "TOPLEFT", 15, y)
    y = y - RestoreTextHeight(frame._selectLabel, width) - 8
    for _, def in ipairs(RESTORE_ROWS) do
        local cb = frame._restoreChecks[def.key]
        if cb:IsShown() then
            cb:ClearAllPoints()
            cb:SetPoint("TOPLEFT", cf, "TOPLEFT", 15, y)
            local labelW = width - 46
            if labelW < 40 then labelW = 40 end
            cb:SetLabelWidth(labelW)
            y = y - cb:GetMeasuredHeight() - 8
        end
    end
    local titleH = OneWoW_GUI.Constants.GUI.TITLEBAR_HEIGHT
    local buttonRow = 28 + 10 + 10
    frame:SetHeight(titleH + math.abs(y) + 8 + buttonRow)
end

function UI:ShowCharProfileRestoreDialog(profileName, profile, onRestored)
    local L = ns.L
    local held
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_CharProfileRestoreDialog",
        width = 480,
        height = 360,
        strata = "FULLSCREEN_DIALOG",
        showBrand = true,
        relayout = function()
            if held then LayoutRestoreDialog(held) end
        end,
        buttons = {
            { text = L["PROFILES_CHAR_RESTORE"], onClick = RestoreSelected },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    }, function(dialog)
        held = dialog
        local cf = dialog.contentFrame
        local frame = dialog.frame
        frame._savedDate = OneWoW_GUI:CreateFS(cf, 12)
        frame._savedDate:SetJustifyH("LEFT")
        frame._savedDate:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(frame._savedDate, "text", "TEXT_SECONDARY")
        frame._savedBy = OneWoW_GUI:CreateFS(cf, 12)
        frame._savedBy:SetJustifyH("LEFT")
        frame._savedBy:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(frame._savedBy, "text", "TEXT_SECONDARY")
        frame._selectLabel = OneWoW_GUI:CreateFS(cf, 12)
        frame._selectLabel:SetJustifyH("LEFT")
        frame._selectLabel:SetWordWrap(true)
        frame._selectLabel:SetText(L["PROFILES_CHAR_SELECT"])
        OneWoW_GUI:BindThemeColor(frame._selectLabel, "text", "TEXT_PRIMARY")
        frame._restoreChecks = {}
        for _, def in ipairs(RESTORE_ROWS) do
            frame._restoreChecks[def.key] = OneWoW_GUI:CreateCheckbox(cf, {
                label = L[def.label],
                wrap = true,
            })
        end
    end)
    held = result

    local frame = result.frame
    frame._profileName = profileName
    frame._profile = profile
    frame._onRestored = onRestored
    result.titleBar:SetTitle(string.format(L["PROFILES_CHAR_RESTORE_TITLE"], profileName))
    local savedAtFormat = "%Y-%m-%d %H:%M"
    frame._savedDate:SetText(string.format(L["PROFILES_SAVED_AT"], date(savedAtFormat, profile.timestamp or 0)))
    frame._selectLabel:SetText(L["PROFILES_CHAR_SELECT"])
    if profile.savedBy then
        frame._savedBy:SetText(string.format(L["PROFILES_CHAR_SAVED_BY"], profile.savedBy))
        frame._savedBy:Show()
    else
        frame._savedBy:Hide()
    end
    for _, def in ipairs(RESTORE_ROWS) do
        local cb = frame._restoreChecks[def.key]
        local section = profile[def.key]
        if type(section) == "table" then
            local count = section.count or 0
            local label = L[def.label]
            if count > 0 then
                label = string.format(L["PROFILES_CHAR_WITH_COUNT"], label, count)
            end
            cb.label:SetText(label)
            cb:SetChecked(true)
            cb:Show()
        else
            cb:Hide()
        end
    end
    frame:Show()
    LayoutRestoreDialog(result)
end

local function ReflowDialogHint(dialog)
    local hint = dialog.frame._hint
    local text = hint:GetText()
    if text then hint:SetText(text) end
end

function UI:ShowCharProfileExportDialog(profileName, serializedStr)
    local L = ns.L
    local held
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_CharProfileExportDialog",
        width = 620,
        height = 500,
        strata = "FULLSCREEN_DIALOG",
        showBrand = true,
        relayout = function()
            if held then ReflowDialogHint(held) end
        end,
        buttons = {
            { text = L["PROFILES_SELECT_ALL"], onClick = function(dialog)
                dialog._editBox:SetFocus()
                dialog._editBox:HighlightText()
            end },
            { text = CLOSE, onClick = function(dialog) dialog:Hide() end },
        },
    }, function(dialog)
        local cf = dialog.contentFrame
        local hint = OneWoW_GUI:CreateFS(cf, 12)
        hint:SetPoint("TOPLEFT", cf, "TOPLEFT", 10, -8)
        hint:SetPoint("TOPRIGHT", cf, "TOPRIGHT", -10, -8)
        hint:SetJustifyH("LEFT")
        hint:SetWordWrap(true)
        hint:SetText(L["PROFILES_CHAR_EXPORT_HINT"])
        OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")
        dialog.frame._hint = hint
        local textBG = OneWoW_GUI:CreateFrame(cf, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_PRIMARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
        })
        textBG:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -8)
        textBG:SetPoint("BOTTOMRIGHT", cf, "BOTTOMRIGHT", -10, 4)
        local _, eb = OneWoW_GUI:CreateScrollEditBox(textBG, {
            onEscapePressed = function() dialog.frame:Hide() end,
        })
        dialog.frame._editBox = eb
    end)
    held = result
    result.titleBar:SetTitle(string.format(L["PROFILES_EXPORT_TITLE"], profileName))
    local eb = result.frame._editBox
    result.frame:Show()
    C_Timer.After(0, function()
        ReflowDialogHint(result)
        eb:SetText(serializedStr or "")
        eb:SetCursorPosition(0)
    end)
end

function UI:ShowCharProfileImportDialog(onImported)
    local L = ns.L
    local held
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_CharProfileImportDialog",
        title = L["PROFILES_CHAR_IMPORT_TITLE"],
        width = 620,
        height = 460,
        strata = "FULLSCREEN_DIALOG",
        showBrand = true,
        relayout = function()
            if held then ReflowDialogHint(held) end
        end,
        buttons = {
            { text = L["PROFILES_IMPORT"], onClick = function(dialog)
                local ok, res = ns.CharProfiles:ImportProfile(dialog._editBox:GetText())
                if ok then
                    print(string.format(L["PROFILES_CHAR_IMPORTED"], res))
                    dialog:Hide()
                    if dialog._onImported then dialog._onImported() end
                else
                    local err = res or "PROFILES_ERR_UNKNOWN"
                    print(string.format(L["PROFILES_IMPORT_FAIL"], L[err]))
                end
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    }, function(dialog)
        local cf = dialog.contentFrame
        local hint = OneWoW_GUI:CreateFS(cf, 12)
        hint:SetPoint("TOPLEFT", cf, "TOPLEFT", 10, -8)
        hint:SetPoint("TOPRIGHT", cf, "TOPRIGHT", -10, -8)
        hint:SetJustifyH("LEFT")
        hint:SetWordWrap(true)
        hint:SetText(L["PROFILES_IMPORT_HINT"])
        OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")
        dialog.frame._hint = hint
        local textBG = OneWoW_GUI:CreateFrame(cf, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_PRIMARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
        })
        textBG:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -8)
        textBG:SetPoint("BOTTOMRIGHT", cf, "BOTTOMRIGHT", -10, 4)
        local _, eb = OneWoW_GUI:CreateScrollEditBox(textBG, {
            onEscapePressed = function() dialog.frame:Hide() end,
        })
        dialog.frame._editBox = eb
    end)
    held = result
    result.titleBar:SetTitle(L["PROFILES_CHAR_IMPORT_TITLE"])
    result.frame._onImported = onImported
    result.frame._editBox:SetText("")
    result.frame:Show()
    C_Timer.After(0, function()
        ReflowDialogHint(result)
    end)
end

function UI:FillCharProfilesCard(card, relayout)
    local L = ns.L
    local M = ns.CharProfiles
    local C = OneWoW_GUI.Constants

    local function LineHeight(fs)
        local h = fs:GetStringHeight() or 0
        if h < 1 then
            local _, size = fs:GetFont()
            h = (size or 12) + 2
        end
        return h
    end

    local function TextWidth()
        local w = card:GetWidth() or 0
        if w < 80 then w = 200 end
        w = w - 30
        if w < 40 then w = 180 end
        return w
    end

    local function WrapHeight(fs, width)
        if width < 40 then width = TextWidth() end
        fs:SetWidth(width)
        local text = fs:GetText()
        if text then fs:SetText(text) end
        return LineHeight(fs)
    end

    local title = OneWoW_GUI:CreateFS(card, 16)
    title:SetText(L["PROFILES_CHAR_TITLE"])
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    local desc = OneWoW_GUI:CreateFS(card, 12)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText(L["PROFILES_CHAR_DESC"])
    OneWoW_GUI:BindThemeColor(desc, "text", "TEXT_PRIMARY")

    local nameEdit = OneWoW_GUI:CreateEditBox(card, {
        height = 28,
        maxLetters = 64,
        placeholderText = L["PROFILES_NAME"],
    })

    local checkDefs = {
        { labelKey = "PROFILES_CHAR_KEYBINDS", countKey = "keybinds", opt = "keybinds" },
        { labelKey = "PROFILES_CHAR_ACC_MACROS", countKey = "accountMacros", opt = "accountMacros" },
        { labelKey = "PROFILES_CHAR_ADDON_SET", countKey = "addonSet", opt = "addonSet" },
        { labelKey = "PROFILES_CHAR_GAME", opt = "gameSettings" },
        { labelKey = "PROFILES_CHAR_CHAR_MACROS", countKey = "characterMacros", opt = "characterMacros" },
        { labelKey = "PROFILES_CHAR_ADDON_SETTINGS", opt = "addonSettings" },
    }
    local checks = {}
    for i = 1, #checkDefs do
        local def = checkDefs[i]
        local cb = OneWoW_GUI:CreateCheckbox(card, {
            label = L[def.labelKey],
            checked = false,
            wrap = true,
        })
        checks[i] = { cb = cb, def = def }
    end

    local saveBtn = OneWoW_GUI:CreateFitTextButton(card, {
        text = L["PROFILES_SAVE"],
        height = 28,
        onClick = function()
            local name = nameEdit:GetSearchText():trim()
            local saveOpts = {}
            for i = 1, #checks do
                saveOpts[checks[i].def.opt] = checks[i].cb:GetChecked() and true or false
            end
            if M:SaveProfile(name, saveOpts) then
                nameEdit:SetText("")
                for i = 1, #checks do
                    checks[i].cb:SetChecked(false)
                end
                card:Refresh()
            end
        end,
    })
    local importBtn = OneWoW_GUI:CreateFitTextButton(card, {
        text = L["PROFILES_IMPORT_PROFILE"],
        height = 28,
        onClick = function()
            UI:ShowCharProfileImportDialog(function() card:Refresh() end)
        end,
    })

    local listHost = CreateFrame("Frame", nil, card)
    local emptyFS = OneWoW_GUI:CreateFS(card, 12)
    emptyFS:SetJustifyH("LEFT")
    emptyFS:SetWordWrap(true)
    emptyFS:SetText(L["PROFILES_CHAR_EMPTY"])
    OneWoW_GUI:BindThemeColor(emptyFS, "text", "TEXT_MUTED")
    emptyFS:Hide()
    local rows = {}

    local function Tag(list, key, count)
        if count and count > 0 then
            tinsert(list, string.format(L[key], count))
        end
    end

    function card:Refresh()
        local counts = M:GetCurrentCounts()
        for i = 1, #checks do
            local entry = checks[i]
            local label = L[entry.def.labelKey]
            local n = entry.def.countKey and counts[entry.def.countKey]
            if n and n > 0 then
                label = string.format(L["PROFILES_CHAR_WITH_COUNT"], label, n)
            end
            entry.cb.label:SetText(label)
        end

        OneWoW_GUI:ClearFrame(listHost)
        rows = {}
        local profilesList = M:GetProfilesList()
        emptyFS:SetShown(#profilesList == 0)
        for _, entry in ipairs(profilesList) do
            local name = entry.name
            local data = entry.data
            local row = OneWoW_GUI:CreateFrame(listHost, {
                backdrop = C.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_TERTIARY",
                shadow = true,
            })
            local nameFS = OneWoW_GUI:CreateFS(row, 13)
            nameFS:SetJustifyH("LEFT")
            nameFS:SetWordWrap(true)
            nameFS:SetText(name)
            OneWoW_GUI:BindThemeColor(nameFS, "text", "TEXT_PRIMARY")
            local dateFS = OneWoW_GUI:CreateFS(row, 11)
            dateFS:SetJustifyH("LEFT")
            dateFS:SetWordWrap(true)
            local dateStr = string.format(L["PROFILES_SAVED_AT"], date("%Y-%m-%d %H:%M", data.timestamp or 0))
            if data.savedBy then
                dateStr = dateStr .. "  " .. string.format(L["PROFILES_CHAR_SAVED_BY"], data.savedBy)
            end
            dateFS:SetText(dateStr)
            OneWoW_GUI:BindThemeColor(dateFS, "text", "TEXT_SECONDARY")
            local tags = {}
            if type(data.keybinds) == "table" then Tag(tags, "PROFILES_CHAR_KEYBINDS_N", data.keybinds.count) end
            if type(data.accountMacros) == "table" then Tag(tags, "PROFILES_CHAR_ACC_MACROS_N", data.accountMacros.count) end
            if type(data.characterMacros) == "table" then Tag(tags, "PROFILES_CHAR_CHAR_MACROS_N", data.characterMacros.count) end
            if type(data.gameSettings) == "table" then Tag(tags, "PROFILES_CHAR_CVARS_N", data.gameSettings.count) end
            if type(data.addonSet) == "table" then Tag(tags, "PROFILES_CHAR_ADDONS_N", data.addonSet.count) end
            if type(data.addonSettings) == "table" then Tag(tags, "PROFILES_CHAR_SETTINGS_N", data.addonSettings.count) end
            local tagsFS = OneWoW_GUI:CreateFS(row, 11)
            tagsFS:SetJustifyH("LEFT")
            tagsFS:SetWordWrap(true)
            if #tags > 0 then
                tagsFS:SetText(table.concat(tags, " | "))
            else
                tagsFS:Hide()
            end
            OneWoW_GUI:BindThemeColor(tagsFS, "text", "TEXT_SECONDARY")

            local capturedName = name
            local buttons = {
                OneWoW_GUI:CreateFitTextButton(row, {
                    text = DELETE,
                    height = 22,
                    danger = true,
                    onClick = function()
                        local confirm = OneWoW_GUI:CreateConfirmDialog({
                            title = L["PROFILES_CHAR_DELETE_TITLE"],
                            message = string.format(L["PROFILES_CHAR_DELETE_MSG"], capturedName),
                            width = 420,
                            buttons = {
                                { text = DELETE, onClick = function(d)
                                    d:Hide()
                                    M:DeleteProfile(capturedName)
                                    card:Refresh()
                                end },
                                { text = CANCEL, onClick = function(d) d:Hide() end },
                            },
                        })
                        confirm.frame:Show()
                    end,
                }),
                OneWoW_GUI:CreateFitTextButton(row, {
                    text = L["PROFILES_EXPORT"],
                    height = 22,
                    onClick = function()
                        local exportData = {}
                        for k, v in pairs(data) do
                            if k ~= "gameSettings" and k ~= "addonSettings" then
                                exportData[k] = v
                            end
                        end
                        local serialized = ns.CharProfiles:SerializeProfile(exportData)
                        if serialized then UI:ShowCharProfileExportDialog(name, serialized) end
                    end,
                }),
                OneWoW_GUI:CreateFitTextButton(row, {
                    text = L["PROFILES_CHAR_RESTORE"],
                    height = 22,
                    onClick = function()
                        UI:ShowCharProfileRestoreDialog(name, data, function() card:Refresh() end)
                    end,
                }),
            }
            rows[#rows + 1] = {
                row = row,
                nameFS = nameFS,
                dateFS = dateFS,
                tagsFS = tagsFS,
                buttons = buttons,
            }
        end
        if relayout then relayout() end
    end

    function card:Measure()
        local width = TextWidth()
        local y = -14
        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
        y = y - LineHeight(title) - 8
        desc:ClearAllPoints()
        desc:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
        y = y - WrapHeight(desc, width) - 10
        nameEdit:ClearAllPoints()
        nameEdit:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
        nameEdit:SetWidth(width)
        y = y - (nameEdit:GetHeight() or 28) - 10

        local colGap = 8
        local colW = math.floor((width - colGap) / 2)
        local columns = 2
        if colW < 180 then
            colW = width
            columns = 1
        end
        local i = 1
        while i <= #checks do
            local rowH = 0
            for col = 0, columns - 1 do
                local entry = checks[i + col]
                if entry then
                    local cb = entry.cb
                    cb:ClearAllPoints()
                    cb:SetPoint("TOPLEFT", card, "TOPLEFT", 15 + col * (colW + colGap), y)
                    local labelW = colW - 46
                    if labelW < 40 then labelW = 40 end
                    cb:SetLabelWidth(labelW)
                    local h = cb:GetMeasuredHeight()
                    if h > rowH then rowH = h end
                end
            end
            y = y - rowH - 8
            i = i + columns
        end
        y = y - 2
        saveBtn:ClearAllPoints()
        saveBtn:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
        local saveW = saveBtn:GetWidth() or 80
        local importW = importBtn:GetWidth() or 80
        importBtn:ClearAllPoints()
        local btnH = saveBtn:GetHeight() or 28
        if saveW + 8 + importW > width then
            y = y - btnH - 8
            importBtn:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
            y = y - (importBtn:GetHeight() or 28) - 10
        else
            importBtn:SetPoint("TOPLEFT", saveBtn, "TOPRIGHT", 8, 0)
            local importH = importBtn:GetHeight() or 28
            if importH > btnH then btnH = importH end
            y = y - btnH - 10
        end
        if emptyFS:IsShown() then
            emptyFS:ClearAllPoints()
            emptyFS:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
            y = y - WrapHeight(emptyFS, width) - 14
            listHost:Hide()
            return math.abs(y)
        end
        listHost:Show()
        listHost:ClearAllPoints()
        listHost:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
        listHost:SetPoint("TOPRIGHT", card, "TOPRIGHT", -15, y)
        local yPos = 0
        for r = 1, #rows do
            local entry = rows[r]
            local row = entry.row
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", listHost, "TOPLEFT", 0, -yPos)
            row:SetWidth(width)
            local rowW = width - 24
            if rowW < 40 then rowW = 40 end
            entry.nameFS:ClearAllPoints()
            entry.nameFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -10)
            local block = 10 + WrapHeight(entry.nameFS, rowW) + 4
            entry.dateFS:ClearAllPoints()
            entry.dateFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -block)
            block = block + WrapHeight(entry.dateFS, rowW) + 4
            if entry.tagsFS:IsShown() then
                entry.tagsFS:ClearAllPoints()
                entry.tagsFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -block)
                block = block + WrapHeight(entry.tagsFS, rowW) + 8
            else
                block = block + 4
            end
            local prev
            local bH = 22
            for b = 1, #entry.buttons do
                local button = entry.buttons[b]
                button:ClearAllPoints()
                if not prev then
                    button:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -block)
                else
                    button:SetPoint("TOPRIGHT", prev, "TOPLEFT", -6, 0)
                end
                local h = button:GetHeight() or 22
                if h > bH then bH = h end
                prev = button
            end
            local rowH = block + bH + 10
            row:SetHeight(rowH)
            yPos = yPos + rowH + 8
        end
        listHost:SetHeight(math.max(1, yPos))
        y = y - yPos - 6
        return math.abs(y)
    end
end
