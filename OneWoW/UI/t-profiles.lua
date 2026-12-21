local _, ns = ...

local UI = ns.UI

local OneWoW_GUI = OneWoW_GUI

local Constants = OneWoW_GUI.Constants
local RESERVED_DEFAULT = "Default"

-- ============================================================
-- Utilities
-- ============================================================

local function DeepCopy(src)
    if type(src) ~= "table" then return src end
    local dst = {}
    for k, v in pairs(src) do
        dst[k] = type(v) == "table" and DeepCopy(v) or v
    end
    return dst
end

local function DeepMerge(dst, src)
    if type(src) ~= "table" then return end
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then
            DeepMerge(dst[k], v)
        else
            dst[k] = v
        end
    end
end

local function SyncSettingToChildAddons(settingType, _)
    local integratedAddons = {
        "OneWoW_AltTracker", "OneWoW_Notes", "OneWoW_QoL",
        "OneWoW_Catalog", "OneWoW_DirectDeposit", "OneWoW_Bags",
        "OneWoW_ShoppingList", "OneWoW_Trackers", "OneWoW_Utility_DevTool",
    }
    -- Themes are applied per child addon (each owns its theme). Language is NOT looped
    -- here: it lives in one central scope-folded view, so the caller applies it once via
    -- ns.Locale:SetLanguage(). (settingType is always "theme" now.)
    for _, globalName in ipairs(integratedAddons) do
        local addon = _G[globalName]
        if addon and settingType == "theme" and addon.ApplyTheme then
            addon:ApplyTheme()
        end
    end
end

-- ============================================================
-- Backend
-- ============================================================

ns.Profiles = {}

function ns.Profiles.CaptureSettings()
    local snapshot = {}

    local g = ns.db.global
    snapshot.core = {
        language  = g.language,
        theme     = g.theme,
        minimap   = DeepCopy(g.minimap),
        settings  = DeepCopy(g.settings),
        portalHub = DeepCopy(g.portalHub),
        searchCatalog = DeepCopy(g.searchCatalog),
    }

    if OneWoW_QoL_API then
        snapshot.qol = OneWoW_QoL_API.CaptureProfileSettings()
    end

    snapshot.cvars = {}
    if OneWoW_QoL_API and OneWoW_QoL_API.GetCVarList then
        local cvarList = OneWoW_QoL_API.GetCVarList()
        if cvarList then
            for _, entry in ipairs(cvarList) do
                local val = C_CVar.GetCVar(entry.cvar)
                if val then snapshot.cvars[entry.cvar] = val end
            end
        end
    end

    return snapshot
end

function ns.Profiles.ApplySettings(snapshot, profileName)
    if not snapshot then return end

    if snapshot.core then
        local g = ns.db.global
        if snapshot.core.language then g.language = snapshot.core.language end
        if snapshot.core.theme    then g.theme    = snapshot.core.theme    end
        if snapshot.core.minimap then
            if snapshot.core.minimap.hide  ~= nil then g.minimap.hide  = snapshot.core.minimap.hide  end
            if snapshot.core.minimap.theme       then g.minimap.theme  = snapshot.core.minimap.theme end
            if snapshot.core.minimap.seasonalRegion then g.minimap.seasonalRegion = snapshot.core.minimap.seasonalRegion end
            if snapshot.core.minimap.seasonalCalendar ~= nil then g.minimap.seasonalCalendar = snapshot.core.minimap.seasonalCalendar end
            if snapshot.core.minimap.seasonalBackup then g.minimap.seasonalBackup = snapshot.core.minimap.seasonalBackup end
        end
        if snapshot.core.settings then DeepMerge(g.settings,  snapshot.core.settings)  end
        if snapshot.core.portalHub then DeepMerge(g.portalHub, snapshot.core.portalHub) end
        if snapshot.core.searchCatalog then
            g.searchCatalog = DeepCopy(snapshot.core.searchCatalog)
            OneWoW.SearchCatalog:InvalidateAll()
        end
    end

    if snapshot.qol and OneWoW_QoL_API then
        OneWoW_QoL_API.ApplyProfileSettings(snapshot.qol)
    end

    if snapshot.cvars then
        for cvarName, value in pairs(snapshot.cvars) do
            C_CVar.SetCVar(cvarName, value)
        end
    end

    if snapshot.core and snapshot.core.theme then
        OneWoW_GUI:ApplyTheme(ns)
        SyncSettingToChildAddons("theme", snapshot.core.theme)
    end
    if snapshot.core and snapshot.core.language then ns.Locale:SetLanguage(snapshot.core.language) end

    if profileName then
        ns.db.global.activeProfile = profileName
    end

    UI:RebuildContent()
    UI:Show("settings")
    UI:SelectSubTab("settings", "profiles")
end

function ns.Profiles.AutoSaveDefault()
    local snap = ns.Profiles.CaptureSettings()
    snap._isDefault = true
    snap._updatedAt = time()
    ns.db.global.profiles[RESERVED_DEFAULT] = snap
    ns.db.global.defaultProfile = RESERVED_DEFAULT
end

-- ============================================================
-- Serialization
-- ============================================================

function ns.Profiles.SerializeProfile(profileName, profile)
    local exportable = {}
    for k, v in pairs(profile) do
        if k ~= "_isDefault" and k ~= "_updatedAt" then
            exportable[k] = v
        end
    end
    exportable._exportName = profileName
    local body = UI.SerializeVal(exportable, 0)
    if not body then return nil end
    return "-- OneWoW Settings Profile\n-- Version: 1\n" .. body
end

function ns.Profiles.DeserializeProfile(str)
    if not str or str == "" then return nil, "PROFILES_ERR_EMPTY" end
    local cleaned = str:gsub("%-%-[^\n]*\n?", "")
    local func = loadstring("return " .. cleaned)
    if not func then return nil, "PROFILES_ERR_PARSE" end
    local ok, data = pcall(func)
    if not ok then return nil, "PROFILES_ERR_EXEC" end
    if type(data) ~= "table" then return nil, "PROFILES_ERR_FORMAT" end
    return data, nil
end

function ns.Profiles.ImportProfile(str)
    local data, err = ns.Profiles.DeserializeProfile(str)
    if not data then return false, err end
    local profiles = ns.db.global.profiles
    local name = data._exportName or ns.L["PROFILES_IMPORTED_NAME"]
    if name == RESERVED_DEFAULT then name = ns.L["PROFILES_IMPORTED_DEFAULT"] end
    data._exportName = nil
    if profiles[name] then
        local base, i = name, 2
        while profiles[name] do name = base .. " (" .. i .. ")"; i = i + 1 end
    end
    profiles[name] = data
    return true, name
end

-- ============================================================
-- Auto-save hooks
-- ============================================================

ns:RegisterCoreLoginHandler("profiles.AutoSaveDefault", function()
    ns.Profiles.AutoSaveDefault()
end)

local _autoSaveFrame = CreateFrame("Frame")
_autoSaveFrame:RegisterEvent("PLAYER_LOGOUT")
_autoSaveFrame:SetScript("OnEvent", function()
    ns.Profiles.AutoSaveDefault()
end)

-- ============================================================
-- Export / Import Dialogs
-- ============================================================

function UI:ShowSettingsProfileExportDialog(profileName, serializedStr)
    local L = ns.L
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_SettingsProfileExportDialog",
        width = 620,
        height = 500,
        strata = "FULLSCREEN_DIALOG",
        showBrand = true,
        buttons = {
            { text = L["PROFILES_SELECT_ALL"], onClick = function(d)
                d._editBox:SetFocus()
                d._editBox:HighlightText()
            end },
            { text = CLOSE, onClick = function(d) d:Hide() end },
        },
    }, function(dialog)
        local cf = dialog.contentFrame
        local hint = OneWoW_GUI:CreateFS(cf, 12)
        hint:SetPoint("TOPLEFT", cf, "TOPLEFT", 10, -8)
        hint:SetPoint("RIGHT", cf, "RIGHT", -10, 0)
        hint:SetJustifyH("LEFT")
        hint:SetWordWrap(true)
        hint:SetText(L["PROFILES_EXPORT_HINT"])
        OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")

        local textBG = OneWoW_GUI:CreateFrame(cf, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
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

    result.titleBar._titleText:SetText(string.format(L["PROFILES_EXPORT_TITLE"], profileName))
    local eb = result.frame._editBox
    result.frame:Show()
    C_Timer.After(0, function()
        eb:SetText(serializedStr or "")
        eb:SetCursorPosition(0)
    end)
end

function UI:ShowSettingsProfileImportDialog(onImported)
    local L = ns.L
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_SettingsProfileImportDialog",
        title = L["PROFILES_IMPORT_TITLE"],
        width = 620,
        height = 460,
        strata = "FULLSCREEN_DIALOG",
        showBrand = true,
        buttons = {
            { text = L["PROFILES_IMPORT"], onClick = function(d)
                local ok, res = ns.Profiles.ImportProfile(d._editBox:GetText())
                if ok then
                    print(string.format(L["PROFILES_IMPORTED_OK"], res))
                    d:Hide()
                    if d._onImported then d._onImported() end
                else
                    local err = res or "PROFILES_ERR_UNKNOWN"
                    print(string.format(L["PROFILES_IMPORT_FAIL"], L[err]))
                end
            end },
            { text = CANCEL, onClick = function(d) d:Hide() end },
        },
    }, function(dialog)
        local cf = dialog.contentFrame
        local hint = OneWoW_GUI:CreateFS(cf, 12)
        hint:SetPoint("TOPLEFT", cf, "TOPLEFT", 10, -8)
        hint:SetPoint("RIGHT", cf, "RIGHT", -10, 0)
        hint:SetJustifyH("LEFT")
        hint:SetWordWrap(true)
        hint:SetText(L["PROFILES_IMPORT_HINT"])
        OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")

        local textBG = OneWoW_GUI:CreateFrame(cf, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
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

    result.frame._onImported = onImported
    result.frame._editBox:SetText("")
    result.frame:Show()
end

local function ShowDeleteConfirm(profileName, onConfirm)
    local L = ns.L
    local confirm = OneWoW_GUI:CreateConfirmDialog({
        title = L["PROFILES_DELETE_TITLE"],
        message = string.format(L["PROFILES_DELETE_MSG"], profileName),
        width = 420,
        buttons = {
            { text = DELETE, onClick = function(d)
                d:Hide()
                if onConfirm then onConfirm() end
            end },
            { text = CANCEL, onClick = function(d) d:Hide() end },
        },
    })
    confirm.frame:Show()
end

-- ============================================================
-- Profiles Tab
-- ============================================================

function UI:CreateProfilesTab(parent)
    local L = ns.L
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_ProfilesScroll")
    local C = OneWoW_GUI.Constants
    local cards = {}
    local layingOut = false
    local lastW
    local Relayout

    local function LineHeight(fs)
        local h = fs:GetStringHeight() or 0
        if h < 1 then
            local _, size = fs:GetFont()
            h = (size or 12) + 2
        end
        return h
    end

    local function TextWidth(card)
        local w = card and card:GetWidth() or 0
        if w < 80 then
            w = content:GetWidth() or 0
        end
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

    local function MakeCard()
        local card = OneWoW_GUI:CreateFrame(content, {
            backdrop = C.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            shadow = true,
        })
        cards[#cards + 1] = card
        return card
    end

    local settingsCard = MakeCard()
    local title = OneWoW_GUI:CreateFS(settingsCard, 16)
    title:SetText(L["PROFILES_SETTINGS_TITLE"])
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    local desc = OneWoW_GUI:CreateFS(settingsCard, 12)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetText(L["PROFILES_SETTINGS_DESC"])
    OneWoW_GUI:BindThemeColor(desc, "text", "TEXT_PRIMARY")

    local nameInput = OneWoW_GUI:CreateEditBox(settingsCard, {
        name = "OneWoW_ProfileNameInput",
        height = 28,
        placeholderText = L["PROFILES_NAME"],
    })
    nameInput:SetAutoFocus(false)

    local profileRows = {}
    local listHost = CreateFrame("Frame", nil, settingsCard)
    local emptyFS = OneWoW_GUI:CreateFS(settingsCard, 12)
    emptyFS:SetJustifyH("LEFT")
    emptyFS:SetWordWrap(true)
    emptyFS:SetText(L["PROFILES_EMPTY"])
    OneWoW_GUI:BindThemeColor(emptyFS, "text", "TEXT_MUTED")
    emptyFS:Hide()

    local RefreshSettings

    local saveBtn = OneWoW_GUI:CreateFitTextButton(settingsCard, {
        text = L["PROFILES_SAVE"],
        height = 28,
        onClick = function()
            local name = nameInput:GetSearchText():trim()
            if name == "" then
                print(L["PROFILES_NAME_EMPTY"])
                return
            end
            if name == RESERVED_DEFAULT then
                print(string.format(L["PROFILES_NAME_RESERVED"], DEFAULT))
                return
            end
            local snap = ns.Profiles.CaptureSettings()
            snap._updatedAt = time()
            ns.db.global.profiles[name] = snap
            ns.db.global.activeProfile = name
            nameInput:SetText("")
            print(string.format(L["PROFILES_SAVED_OK"], name))
            RefreshSettings()
        end,
    })

    local importBtn = OneWoW_GUI:CreateFitTextButton(settingsCard, {
        text = L["PROFILES_IMPORT_PROFILE"],
        height = 28,
        onClick = function()
            UI:ShowSettingsProfileImportDialog(RefreshSettings)
        end,
    })

    local function AddRowButtons(row, buttons)
        local built = {}
        for i = 1, #buttons do
            local spec = buttons[i]
            built[i] = OneWoW_GUI:CreateFitTextButton(row, {
                text = spec.text,
                height = 22,
                danger = spec.danger,
                onClick = spec.onClick,
            })
        end
        return built
    end

    RefreshSettings = function()
        OneWoW_GUI:ClearFrame(listHost)
        profileRows = {}

        local profiles = ns.db.global.profiles or {}
        local activeProfile = ns.db.global.activeProfile
        local sorted = {}
        if profiles[RESERVED_DEFAULT] then
            tinsert(sorted, { name = RESERVED_DEFAULT, data = profiles[RESERVED_DEFAULT] })
        end
        for name, data in pairs(profiles) do
            if name ~= RESERVED_DEFAULT and type(data) == "table" then
                tinsert(sorted, { name = name, data = data })
            end
        end
        sort(sorted, function(a, b)
            if a.name == RESERVED_DEFAULT then return true end
            if b.name == RESERVED_DEFAULT then return false end
            return a.name:lower() < b.name:lower()
        end)

        emptyFS:SetShown(#sorted == 0)

        for _, entry in ipairs(sorted) do
            local name = entry.name
            local data = entry.data
            local isDefault = (name == RESERVED_DEFAULT)
            local isActive = (activeProfile == name)
            local row = OneWoW_GUI:CreateFrame(listHost, {
                backdrop = C.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_TERTIARY",
                shadow = true,
            })
            local nameFS = OneWoW_GUI:CreateFS(row, 13)
            nameFS:SetJustifyH("LEFT")
            nameFS:SetWordWrap(true)
            nameFS:SetText(isDefault and DEFAULT or name)
            OneWoW_GUI:BindThemeColor(nameFS, "text", (isActive or isDefault) and "TEXT_ACCENT" or "TEXT_PRIMARY")

            local badge = OneWoW_GUI:CreateFS(row, 11)
            badge:SetJustifyH("LEFT")
            badge:SetWordWrap(true)
            if isDefault then
                badge:SetText(L["PROFILES_DEFAULT_BADGE"])
                OneWoW_GUI:BindThemeColor(badge, "text", "ACCENT_SECONDARY")
            elseif isActive then
                badge:SetText(L["PROFILES_ACTIVE"])
                OneWoW_GUI:BindThemeColor(badge, "text", "TEXT_ACCENT")
            else
                badge:SetText("")
                badge:Hide()
            end

            local dateFS = OneWoW_GUI:CreateFS(row, 11)
            dateFS:SetJustifyH("LEFT")
            local ts = data._updatedAt or 0
            local when = ts > 0 and date("%Y-%m-%d %H:%M", ts) or UNKNOWN
            dateFS:SetText(string.format(isDefault and L["PROFILES_UPDATED"] or L["PROFILES_SAVED_AT"], when))
            OneWoW_GUI:BindThemeColor(dateFS, "text", "TEXT_SECONDARY")

            local tags = {}
            if data.core then
                local parts = {}
                if data.core.theme then tinsert(parts, data.core.theme) end
                if data.core.language then tinsert(parts, data.core.language) end
                if #parts > 0 then
                    tinsert(tags, string.format(L["PROFILES_CORE_DETAIL"], table.concat(parts, ", ")))
                else
                    tinsert(tags, L["PROFILES_CORE"])
                end
            end
            if data.qol then
                local mc = 0
                if data.qol.modules then
                    for _ in pairs(data.qol.modules) do mc = mc + 1 end
                end
                tinsert(tags, string.format(L["PROFILES_QOL"], mc))
            end
            if data.cvars then
                local cc = 0
                for _ in pairs(data.cvars) do cc = cc + 1 end
                if cc > 0 then tinsert(tags, string.format(L["PROFILES_CVARS"], cc)) end
            end
            local tagsFS = OneWoW_GUI:CreateFS(row, 11)
            tagsFS:SetJustifyH("LEFT")
            tagsFS:SetWordWrap(true)
            if #tags > 0 then
                tagsFS:SetText(table.concat(tags, " | "))
            else
                tagsFS:SetText("")
                tagsFS:Hide()
            end
            OneWoW_GUI:BindThemeColor(tagsFS, "text", "TEXT_SECONDARY")

            local capturedName = name
            local buttons
            if isDefault then
                buttons = AddRowButtons(row, {
                    { text = L["PROFILES_EXPORT"], onClick = function()
                        local serialized = ns.Profiles.SerializeProfile(RESERVED_DEFAULT, data)
                        if serialized then UI:ShowSettingsProfileExportDialog(RESERVED_DEFAULT, serialized) end
                    end },
                    { text = L["PROFILES_RESTORE_NOW"], onClick = function()
                        ns.Profiles.ApplySettings(data, RESERVED_DEFAULT)
                    end },
                })
            else
                buttons = AddRowButtons(row, {
                    { text = DELETE, danger = true, onClick = function()
                        ShowDeleteConfirm(capturedName, function()
                            ns.db.global.profiles[capturedName] = nil
                            if ns.db.global.activeProfile == capturedName then
                                ns.db.global.activeProfile = nil
                            end
                            RefreshSettings()
                        end)
                    end },
                    { text = L["PROFILES_EXPORT"], onClick = function()
                        local serialized = ns.Profiles.SerializeProfile(capturedName, data)
                        if serialized then UI:ShowSettingsProfileExportDialog(capturedName, serialized) end
                    end },
                    { text = L["PROFILES_LOAD"], onClick = function()
                        ns.Profiles.ApplySettings(data, capturedName)
                    end },
                })
            end

            profileRows[#profileRows + 1] = {
                row = row,
                nameFS = nameFS,
                badge = badge,
                dateFS = dateFS,
                tagsFS = tagsFS,
                buttons = buttons,
            }
        end

        if Relayout then Relayout() end
    end

    function settingsCard:Measure()
        local width = TextWidth(self)
        local y = -14
        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - LineHeight(title) - 8
        desc:ClearAllPoints()
        desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(desc, width) - 10
        nameInput:ClearAllPoints()
        nameInput:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        nameInput:SetWidth(width)
        y = y - (nameInput:GetHeight() or 28) - 10
        saveBtn:ClearAllPoints()
        saveBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        local saveW = saveBtn:GetWidth() or 80
        local importW = importBtn:GetWidth() or 80
        importBtn:ClearAllPoints()
        local btnH = saveBtn:GetHeight() or 28
        if saveW + 8 + importW > width then
            y = y - btnH - 8
            importBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - (importBtn:GetHeight() or 28) - 10
        else
            importBtn:SetPoint("TOPLEFT", saveBtn, "TOPRIGHT", 8, 0)
            local importH = importBtn:GetHeight() or 28
            if importH > btnH then btnH = importH end
            y = y - btnH - 10
        end
        if emptyFS:IsShown() then
            emptyFS:ClearAllPoints()
            emptyFS:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - WrapHeight(emptyFS, width) - 14
            listHost:Hide()
            return math.abs(y)
        end
        listHost:Show()
        listHost:ClearAllPoints()
        listHost:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        listHost:SetPoint("TOPRIGHT", self, "TOPRIGHT", -15, y)
        local yPos = 0
        for i = 1, #profileRows do
            local entry = profileRows[i]
            local row = entry.row
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", listHost, "TOPLEFT", 0, -yPos)
            row:SetWidth(width)
            local rowW = width - 24
            if rowW < 40 then rowW = 40 end
            entry.nameFS:ClearAllPoints()
            entry.nameFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -10)
            local nameH = WrapHeight(entry.nameFS, rowW)
            local block = 10 + nameH + 4
            if entry.badge:IsShown() then
                entry.badge:ClearAllPoints()
                entry.badge:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -block)
                block = block + WrapHeight(entry.badge, rowW) + 4
            end
            entry.dateFS:ClearAllPoints()
            entry.dateFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -block)
            block = block + LineHeight(entry.dateFS) + 4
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
                local btn = entry.buttons[b]
                btn:ClearAllPoints()
                if not prev then
                    btn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -block)
                else
                    btn:SetPoint("TOPRIGHT", prev, "TOPLEFT", -6, 0)
                end
                local h = btn:GetHeight() or 22
                if h > bH then bH = h end
                prev = btn
            end
            local rowH = block + bH + 10
            row:SetHeight(rowH)
            yPos = yPos + rowH + 8
        end
        listHost:SetHeight(math.max(1, yPos))
        y = y - yPos - 6
        return math.abs(y)
    end

    local charCard = MakeCard()
    UI:FillCharProfilesCard(charCard, function()
        if Relayout then Relayout() end
    end)

    Relayout = function()
        if layingOut then return end
        layingOut = true
        lastW = content:GetWidth() or 0
        OneWoW_GUI:LayoutSettingsCards(content, cards)
        layingOut = false
    end

    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        C_Timer.After(0, function()
            if charCard.Refresh then charCard:Refresh() end
            RefreshSettings()
            OneWoW_GUI:ApplyFontToFrame(content)
            Relayout()
        end)
    end)

    C_Timer.After(0, function()
        ns.Profiles.AutoSaveDefault()
        if charCard.Refresh then charCard:Refresh() end
        RefreshSettings()
        OneWoW_GUI:ApplyFontToFrame(content)
        Relayout()
    end)

    parent.Activate = function()
        ns.Profiles.AutoSaveDefault()
        if charCard.Refresh then charCard:Refresh() end
        RefreshSettings()
    end
end
