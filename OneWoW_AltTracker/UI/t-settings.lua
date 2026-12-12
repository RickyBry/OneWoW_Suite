local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L

ns.UI = ns.UI or {}

local function WrapHeight(fs, width)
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

local function TextWidth(card)
    local width = (card:GetWidth() or 0) - 30
    if width < 40 then width = 180 end
    return width
end

local function AddTitle(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 16)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return fs
end

local function AddBody(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetSpacing(3)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

local function MakeCard(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
end

-- The shared database row is a fixed 60px. A half-width column wraps the
-- description, so measure the text and grow the row to fit.
local function BindDatabaseRow(row)
    local left = {}
    local regions = { row:GetRegions() }
    for i = 1, #regions do
        local region = regions[i]
        if region:GetObjectType() == "FontString" then
            if region:GetJustifyH() == "RIGHT" then
                row._sizeText = region
            else
                left[#left + 1] = region
            end
        end
    end
    row._nameText = left[1]
    row._descText = left[2]
    local kids = { row:GetChildren() }
    for i = 1, #kids do
        local child = kids[i]
        if child:GetObjectType() == "Button" then
            row._resetBtn = child
            break
        end
    end
end

local function MeasureDatabaseRow(row)
    local nameText = row._nameText
    local descText = row._descText
    local sizeText = row._sizeText
    local resetBtn = row._resetBtn
    local width = row:GetWidth() or 0
    if not nameText or not descText or not sizeText or not resetBtn or width < 80 then
        local h = row:GetHeight() or 60
        if h < 48 then h = 60 end
        return h
    end

    local resetW = resetBtn:GetWidth() or 40
    local sizeW = sizeText:GetStringWidth() or 0
    if sizeW < 8 then sizeW = 48 end
    local inlineW = width - sizeW - resetW - 48
    local stacked = inlineW < 80
    local textW = stacked and (width - 24) or inlineW
    if textW < 40 then textW = 40 end

    nameText:ClearAllPoints()
    nameText:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -10)
    nameText:SetWidth(textW)
    nameText:SetWordWrap(true)
    local nameRaw = nameText:GetText()
    if nameRaw then nameText:SetText(nameRaw) end
    local nameH = nameText:GetStringHeight() or 0
    if nameH < 12 then nameH = 14 end

    local descTop = 10 + nameH + 4
    descText:ClearAllPoints()
    descText:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -descTop)
    descText:SetWidth(textW)
    descText:SetWordWrap(true)
    local descRaw = descText:GetText()
    if descRaw then descText:SetText(descRaw) end
    local descH = descText:GetStringHeight() or 0
    if descH < 10 then descH = 12 end

    local textBottom = descTop + descH
    resetBtn:ClearAllPoints()
    sizeText:ClearAllPoints()
    local h
    if stacked then
        local btnTop = textBottom + 8
        resetBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -12, -btnTop)
        sizeText:SetPoint("RIGHT", resetBtn, "LEFT", -12, 0)
        h = btnTop + (resetBtn:GetHeight() or 28) + 12
    else
        resetBtn:SetPoint("RIGHT", row, "RIGHT", -12, 0)
        sizeText:SetPoint("RIGHT", resetBtn, "LEFT", -12, 0)
        h = textBottom + 12
        local btnH = (resetBtn:GetHeight() or 28) + 20
        if btnH > h then h = btnH end
    end
    if h < 48 then h = 48 end
    row:SetHeight(h)
    return h
end

function ns.UI.CreateSettingsTab(parent)
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_AltTrackerSettingsScroll")

    local coreL = OneWoW.Locale:GetTable("OneWoW")
    local sharedL = OneWoW.Locale:GetTable("shared")
    local cards = {}

    local pointerFmt = coreL["SETTINGS_ROLES_ALTS_POINTER"]
    local linkLabel = coreL["ROLES_ALTS_SUBTAB"]
    local beforeText, afterText = pointerFmt:match("^(.-)%%s(.*)$")
    if not beforeText then
        beforeText = pointerFmt
        afterText = ""
    end

    local rolesCard = MakeCard(content)
    local rolesTitle = AddTitle(rolesCard, linkLabel)
    local rolesBefore = AddBody(rolesCard, beforeText)
    local rolesLink = OneWoW_GUI:CreateTextLink(rolesCard, {
        text = linkLabel,
        fontSize = 12,
        nav = true,
        onClick = function()
            OneWoW.UI:Show("settings")
            OneWoW.UI:SelectSubTab("settings", "rolesandalts")
        end,
    })
    local rolesAfter
    if afterText ~= "" then
        rolesAfter = AddBody(rolesCard, afterText)
        rolesAfter:SetWordWrap(false)
    end
    function rolesCard:Measure()
        local width = TextWidth(self)
        local y = -14
        rolesTitle:ClearAllPoints()
        rolesTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(rolesTitle, width) - 8
        rolesBefore:ClearAllPoints()
        rolesBefore:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(rolesBefore, width) - 6
        rolesLink:ClearAllPoints()
        rolesLink:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        local linkH = rolesLink:GetHeight() or 14
        if rolesAfter then
            rolesAfter:ClearAllPoints()
            rolesAfter:SetPoint("LEFT", rolesLink, "RIGHT", 0, 0)
        end
        y = y - linkH - 14
        return math.abs(y)
    end
    tinsert(cards, rolesCard)

    local pinCard = MakeCard(content)
    local pinCheck = OneWoW_GUI:CreateCheckbox(pinCard, {
        label = L["AT_PIN_CURRENT"],
        checked = ns.db.global.altTrackerSettings.pinCurrentCharacter ~= false,
        onClick = function(myself)
            ns.db.global.altTrackerSettings.pinCurrentCharacter = myself:GetChecked() and true or false
            ns.UI.RefreshAllFavoriteRosters()
        end,
    })
    local pinDesc = AddBody(pinCard, L["AT_PIN_CURRENT_DESC"])
    function pinCard:Measure()
        local width = TextWidth(self)
        local gap = pinCheck._labelGap or 4
        local boxW = pinCheck:GetWidth() or 32
        local labelW = width - boxW - gap
        if labelW < 40 then labelW = 40 end
        pinCheck.label:SetWidth(labelW)
        pinCheck.label:SetWordWrap(true)
        local labelText = pinCheck.label:GetText()
        if labelText then pinCheck.label:SetText(labelText) end
        local textH = pinCheck.label:GetStringHeight() or 0
        local boxH = pinCheck:GetHeight() or 19
        pinCheck.label:ClearAllPoints()
        if textH > boxH then
            pinCheck.label:SetPoint("TOPLEFT", pinCheck, "TOPRIGHT", gap, 1)
        else
            pinCheck.label:SetPoint("LEFT", pinCheck, "RIGHT", gap, 0)
        end
        local checkH = textH
        if boxH > checkH then checkH = boxH end
        local y = -14
        pinCheck:ClearAllPoints()
        pinCheck:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - checkH - 6
        pinDesc:ClearAllPoints()
        pinDesc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(pinDesc, width) - 14
        return math.abs(y)
    end
    tinsert(cards, pinCard)

    local databases = {
        { key = "OneWoW_AltTracker", name = L["AT_DB_CORE_NAME"], desc = L["AT_DB_CORE_DESC"] },
        { key = "OneWoW_AltTracker_Character", name = L["AT_DB_CHARACTER_NAME"], desc = L["AT_DB_CHARACTER_DESC"] },
        { key = "OneWoW_AltTracker_Storage", name = L["AT_DB_STORAGE_NAME"], desc = L["AT_DB_STORAGE_DESC"] },
        { key = "OneWoW_AltTracker_Professions", name = L["AT_DB_PROFESSIONS_NAME"], desc = L["AT_DB_PROFESSIONS_DESC"] },
        { key = "OneWoW_AltTracker_Endgame", name = L["AT_DB_ENDGAME_NAME"], desc = L["AT_DB_ENDGAME_DESC"] },
        { key = "OneWoW_AltTracker_Accounting", name = L["AT_DB_ACCOUNTING_NAME"], desc = L["AT_DB_ACCOUNTING_DESC"] },
        { key = "OneWoW_AltTracker_Auctions", name = L["AT_DB_AUCTIONS_NAME"], desc = L["AT_DB_AUCTIONS_DESC"] },
        { key = "OneWoW_AltTracker_Collections", name = L["AT_DB_COLLECTIONS_NAME"], desc = L["AT_DB_COLLECTIONS_DESC"] },
    }

    local function GetEntryCount(dbKey)
        local db = _G[dbKey .. "_DB"]
        if not db then return nil end
        if db.characters then
            local size = 0
            for _ in pairs(db.characters) do size = size + 1 end
            return size
        end
        local size = 0
        for _ in pairs(db) do size = size + 1 end
        return math.max(0, size - 5)
    end

    local dbCard = MakeCard(content)
    local dbTitle = AddTitle(dbCard, sharedL["DATABASE_MANAGER_TITLE"])
    local dbDesc = AddBody(dbCard, sharedL["DATABASE_MANAGER_DESC"])
    local dbGrid = OneWoW_GUI:CreateCardGrid(dbCard, 2)
    for _, dbData in ipairs(databases) do
        local key = dbData.key
        local before = { dbGrid:GetChildren() }
        OneWoW_GUI:CreateDatabaseManagerRow(dbGrid, {
            name = dbData.name,
            description = dbData.desc,
            addonKey = key,
            yOffset = 0,
            getEntryCount = function()
                return GetEntryCount(key)
            end,
        })
        local seen = {}
        for i = 1, #before do
            seen[before[i]] = true
        end
        local kids = { dbGrid:GetChildren() }
        local row
        for i = 1, #kids do
            if not seen[kids[i]] then
                row = kids[i]
                break
            end
        end
        row:ClearAllPoints()
        BindDatabaseRow(row)
        function row:GetMeasuredHeight()
            return MeasureDatabaseRow(self)
        end
        dbGrid:Add(row)
    end
    function dbCard:Measure()
        local width = TextWidth(self)
        local y = -14
        dbTitle:ClearAllPoints()
        dbTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(dbTitle, width) - 8
        dbDesc:ClearAllPoints()
        dbDesc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(dbDesc, width) - 8
        local innerW = (self:GetWidth() or 0) - 30
        if innerW < 80 then innerW = width end
        dbGrid:ClearAllPoints()
        dbGrid:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        dbGrid:SetWidth(innerW)
        y = y - dbGrid:GetMeasuredHeight() - 14
        return math.abs(y)
    end
    tinsert(cards, dbCard)

    local overrideCard = MakeCard(content)
    local overrideTitle = AddTitle(overrideCard, L["STATUS_TITLE"])
    local overrideDesc = AddBody(overrideCard, L["OVERRIDE_SYSTEM_DESC"])
    local overrideBtn = OneWoW_GUI:CreateFitTextButton(overrideCard, {
        text = OPTIONS,
        height = 28,
        onClick = function()
            ns.UI.ShowProgressTrackingDialog()
        end,
    })
    function overrideCard:Measure()
        local width = TextWidth(self)
        local y = -14
        overrideTitle:ClearAllPoints()
        overrideTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(overrideTitle, width) - 8
        overrideDesc:ClearAllPoints()
        overrideDesc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(overrideDesc, width) - 8
        overrideBtn:ClearAllPoints()
        overrideBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - (overrideBtn:GetHeight() or 28) - 14
        return math.abs(y)
    end
    tinsert(cards, overrideCard)

    local checklistCard = MakeCard(content)
    local checklistTitle = AddTitle(checklistCard, L["SEASON_CHECKLIST_BTN"])
    local checklistDesc = AddBody(checklistCard, L["SEASON_CHECKLIST_DESC"])
    local checklistBtn = OneWoW_GUI:CreateFitTextButton(checklistCard, {
        text = L["SEASON_CHECKLIST_BTN"],
        height = 28,
        onClick = function()
            ns.UI.ShowSeasonChecklist()
        end,
    })
    function checklistCard:Measure()
        local width = TextWidth(self)
        local y = -14
        checklistTitle:ClearAllPoints()
        checklistTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(checklistTitle, width) - 8
        checklistDesc:ClearAllPoints()
        checklistDesc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - WrapHeight(checklistDesc, width) - 8
        checklistBtn:ClearAllPoints()
        checklistBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
        y = y - (checklistBtn:GetHeight() or 28) - 14
        return math.abs(y)
    end
    tinsert(cards, checklistCard)

    local layingOut = false
    local lastW = 0
    local function Relayout()
        OneWoW_GUI:LayoutSettingsCards(content, cards)
    end
    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        layingOut = true
        lastW = w or 0
        Relayout()
        layingOut = false
    end)
    Relayout()
    C_Timer.After(0, function()
        if layingOut then return end
        layingOut = true
        Relayout()
        layingOut = false
    end)

    parent.Activate = function()
        if layingOut then return end
        layingOut = true
        Relayout()
        layingOut = false
    end

    local function GetCurrencyIDsDisplay()
        local ids = ns:GetProgressList("trackedCurrencyIDs")
        local parts = {}
        for _, id in ipairs(ids) do
            local info = C_CurrencyInfo.GetCurrencyInfo(id)
            local name = info and info.name
            if name then
                tinsert(parts, string.format("%s (%d)", name, id))
            else
                tinsert(parts, string.format(L["SEASON_CHECK_ID_ONLY"], id))
            end
        end
        return #parts > 0 and table.concat(parts, ", ") or NONE
    end

    local function GetBossQuestIDsDisplay()
        local ids = ns:GetProgressList("worldBossQuestIDs")
        local parts = {}
        for _, id in ipairs(ids) do
            local title = C_QuestLog.GetTitleForQuestID(id) or L["Unknown"]
            tinsert(parts, string.format(L["SEASON_CHECK_QUEST"], title, id))
        end
        return #parts > 0 and table.concat(parts, ", ") or NONE
    end

    local CHECKLIST_ITEMS = {
        { section = L["SEASON_SEC_PROGRESS"] },
        { key = "p_raids_cols", label = L["SEASON_P_RAIDS"], auto = false, value = function()
            local sd = ns.SeasonData
            local parts = {}
            for _, raid in ipairs(sd.raids) do
                tinsert(parts, raid.label)
            end
            return #parts > 0 and table.concat(parts, ", ") or NONE
        end, file = "OneWoW_AltTracker/Data/d-season.lua" },
        { key = "p_dungeons_cols", label = L["SEASON_P_DUNGEONS"], auto = false, value = function()
            local sd = ns.SeasonData
            local parts = {}
            for _, dung in ipairs(sd.dungeons) do
                tinsert(parts, dung.name)
            end
            return #parts > 0 and table.concat(parts, ", ") or NONE
        end, file = L["SEASON_FILE_DUNGEONS"] },
        { key = "p_currencies", label = L["SEASON_P_CURRENCIES"], auto = false, value = GetCurrencyIDsDisplay, file = "OneWoW_AltTracker/Data/d-overrides.lua" },
        { key = "p_bosses", label = L["SEASON_P_BOSSES"], auto = false, value = GetBossQuestIDsDisplay, file = "OneWoW_AltTracker/Data/d-overrides.lua" },
        { key = "p_weeklies", label = L["SEASON_P_WEEKLIES"], auto = false, value = function()
            local list = ns:GetProgressList("weeklyActivityQuests")
            local parts = {}
            for _, entry in ipairs(list) do
                tinsert(parts, entry.key or "?")
            end
            return #parts > 0 and table.concat(parts, ", ") or NONE
        end, file = L["SEASON_FILE_WEEKLIES"] },
        { key = "p_lockouts", label = L["SEASON_P_LOCKOUTS"], auto = true, value = function() return "GetSavedInstanceInfo()" end, file = "OneWoW_AltTracker_Endgame/Modules/Raids.lua" },
        { key = "p_vault", label = L["SEASON_P_VAULT"], auto = true, value = function() return "C_WeeklyRewards.GetActivities()" end, file = "OneWoW_AltTracker_Endgame/Modules/GreatVault.lua" },

        { section = L["SEASON_SEC_PORTALS"] },
        { key = "po_s1", label = L["SEASON_PO_S1"], auto = false, value = function() return L["SEASON_VAL_PORTAL_S1"] end, file = "OneWoW_QoL/Portals/portalhub-detection.lua SEASON_PORTAL_SPELLS[1]" },
        { key = "po_s2", label = L["SEASON_PO_S2"], auto = false, value = function() return L["SEASON_VAL_PORTAL_S2"] end, file = "OneWoW_QoL/Portals/portalhub-detection.lua SEASON_PORTAL_SPELLS[2] + Data/ShortNames.lua" },
        { key = "po_mid", label = L["SEASON_PO_MID"], auto = false, value = function() return L["SEASON_VAL_PORTAL_MID"] end, file = "OneWoW_QoL/Portals/portalhub-detection.lua" },
        { key = "po_toggles", label = L["SEASON_PO_TOGGLES"], auto = false, value = function() return L["SEASON_VAL_PORTAL_SETTINGS"] end, file = "OneWoW/Core/Database.lua + OneWoW_QoL/UI/t-portals.lua" },

        { section = L["SEASON_SEC_BAGS"] },
        { key = "ba_bonus", label = L["SEASON_BA_BONUS"], auto = false, value = function() return L["SEASON_VAL_BONUS_IDS"] end, file = "OneWoW/Services/PredicateEngine.lua" },
        { key = "ba_label", label = L["SEASON_BA_LABEL"], auto = true, value = function() return "C_MythicPlus + EXPANSION_SEASON_NAME" end, file = "OneWoW/Services/PredicateEngine.lua" },

        { section = L["SEASON_SEC_TRACKERS"] },
        { key = "tr_preset", label = L["SEASON_TR_PRESET"], auto = false, value = function() return L["SEASON_VAL_TRACKER"] end, file = "OneWoW_Trackers/Core/TrackerPresets.lua bundled_midnight_routine" },

        { section = L["SEASON_SEC_BANK"] },
        { key = "b_bags", label = L["SEASON_B_BAGS"], auto = true, value = function() return "C_Container.GetContainerNumSlots(0-5)" end, file = "OneWoW_AltTracker_Storage/Modules/Bags.lua" },
        { key = "b_pbank", label = L["SEASON_B_PBANK"], auto = true, value = function() return "bankBagID = 5 + tabIndex" end, file = "OneWoW_AltTracker_Storage/Modules/PersonalBank.lua" },
        { key = "b_warband", label = L["SEASON_B_WARBAND"], auto = true, value = function() return "warbandBagID = 11 + tabIndex" end, file = "OneWoW_AltTracker_Storage/Modules/WarbandBank.lua" },
        { key = "b_maxslots", label = L["SEASON_B_MAXSLOTS"], auto = false, value = function() return L["SEASON_VAL_BANK_TABS"] end, file = "OneWoW_AltTracker_Storage/Modules/" },

        { section = L["SEASON_SEC_EQUIPMENT"] },
        { key = "e_slots", label = L["SEASON_E_SLOTS"], auto = false, value = function() return L["SEASON_VAL_EQUIP_SLOTS"] end, file = "OneWoW_AltTracker_Character/Modules/Equipment.lua" },
        { key = "e_tier", label = L["SEASON_E_TIER"], auto = true, value = function() return L["SEASON_VAL_NO_TIER_IDS"] end, file = "OneWoW_AltTracker/UI/t-equipment.lua" },
        { key = "e_ilvl", label = L["SEASON_E_ILVL"], auto = true, value = function() return L["SEASON_VAL_API_CALL"] end, file = "OneWoW_AltTracker_Character/Modules/Equipment.lua" },

        { section = L["SEASON_SEC_GENERAL"] },
        { key = "s_maxlevel", label = L["SEASON_S_MAXLEVEL"], auto = true, value = function() return string.format(L["SEASON_CHECK_LEVEL"], GetMaxPlayerLevel()) end, file = "GetMaxPlayerLevel()" },
        { key = "g_interface", label = L["SEASON_G_INTERFACE"], auto = false, value = function()
            local _, _, _, intVersion = GetBuildInfo()
            return string.format(L["SEASON_CHECK_BUILD"], intVersion or "?")
        end, file = L["SEASON_FILE_TOC"] },
        { key = "g_journal", label = L["SEASON_G_JOURNAL"], auto = false, value = function() return L["SEASON_VAL_JOURNAL"] end, file = "OneWoW_CatDB_ZoneDB/Data/Generated/" },
    }

    local checklistDialog
    local function OpenChecklistDialog()
        if checklistDialog and checklistDialog:IsShown() then
            checklistDialog:Raise()
            return
        end
        if checklistDialog then
            OneWoW_GUI:ApplyFontToFrame(checklistDialog)
            checklistDialog:Show()
            checklistDialog:Raise()
            return
        end

        local checkedBoxes = {}
        local layoutEntries = {}
        local layoutChecklist

        local clResult = OneWoW_GUI:CreateDialog({
            name = "OneWoWSeasonChecklist",
            showBrand = true,
            title = L["SEASON_CHECKLIST_TITLE"],
            width = 780,
            height = 700,
            titleHeight = 26,
            showScrollFrame = true,
            buttons = {
                { text = CLEAR_ALL, onClick = function()
                    ns.db.global.seasonChecklist = {}
                    for _, entry in ipairs(checkedBoxes) do
                        if entry.cb then
                            entry.cb:SetChecked(false)
                        end
                        OneWoW_GUI:BindThemeColor(entry.row, "bg", "BG_TERTIARY")
                        OneWoW_GUI:BindThemeColor(entry.row, "border", "BORDER_SUBTLE")
                        OneWoW_GUI:BindThemeColor(entry.label, "text", "TEXT_PRIMARY")
                    end
                end },
                { text = CLOSE, onClick = function(dialog) dialog:Hide() end },
            },
            relayout = function()
                if layoutChecklist then layoutChecklist() end
            end,
        })
        checklistDialog = clResult.frame
        local sc2 = clResult.scrollContent

        for _, item in ipairs(CHECKLIST_ITEMS) do
            if item.section then
                local sectionFS = AddTitle(sc2, item.section)
                tinsert(layoutEntries, { sectionFS = sectionFS })
            else
                local isChecked = ns.db.global.seasonChecklist[item.key] == true
                local isAuto = item.auto == true
                local row = OneWoW_GUI:CreateFrame(sc2, {
                    bgColor = isChecked and "BG_SECONDARY" or "BG_TERTIARY",
                    borderColor = isChecked and "BTN_BORDER" or "BORDER_SUBTLE",
                    shadow = true,
                })

                local labelText = OneWoW_GUI:CreateFS(row, 12)
                labelText:SetJustifyH("LEFT")
                labelText:SetWordWrap(true)
                labelText:SetText(item.label)
                OneWoW_GUI:BindThemeColor(labelText, "text", isChecked and "TEXT_MUTED" or "TEXT_PRIMARY")

                local valStr = item.value and item.value() or ""
                local valueText = OneWoW_GUI:CreateFS(row, 10)
                valueText:SetJustifyH("LEFT")
                valueText:SetWordWrap(true)
                valueText:SetText(L["SEASON_CURRENT"] .. " " .. valStr)
                OneWoW_GUI:BindThemeColor(valueText, "text", isAuto and "TEXT_FEATURES_ENABLED" or "TEXT_ACCENT")

                local fileText = OneWoW_GUI:CreateFS(row, 10)
                fileText:SetJustifyH("LEFT")
                fileText:SetWordWrap(true)
                fileText:SetText(L["FILE"] .. " " .. item.file)
                OneWoW_GUI:BindThemeColor(fileText, "text", "TEXT_MUTED")

                local cb, mark
                if isAuto then
                    mark = OneWoW_GUI:CreateFS(row, 12)
                    mark:SetText("A")
                    OneWoW_GUI:BindThemeColor(mark, "text", "TEXT_FEATURES_DISABLED")
                else
                    local itemKey = item.key
                    cb = OneWoW_GUI:CreateCheckbox(row, {
                        label = "",
                        checked = isChecked,
                        onClick = function(myself)
                            local nowChecked = myself:GetChecked() and true or false
                            ns.db.global.seasonChecklist[itemKey] = nowChecked
                            if nowChecked then
                                OneWoW_GUI:BindThemeColor(row, "bg", "BG_SECONDARY")
                                OneWoW_GUI:BindThemeColor(row, "border", "BTN_BORDER")
                                OneWoW_GUI:BindThemeColor(labelText, "text", "TEXT_MUTED")
                            else
                                OneWoW_GUI:BindThemeColor(row, "bg", "BG_TERTIARY")
                                OneWoW_GUI:BindThemeColor(row, "border", "BORDER_SUBTLE")
                                OneWoW_GUI:BindThemeColor(labelText, "text", "TEXT_PRIMARY")
                            end
                        end,
                    })
                    tinsert(checkedBoxes, { cb = cb, row = row, label = labelText })
                end

                tinsert(layoutEntries, {
                    row = row,
                    label = labelText,
                    value = valueText,
                    file = fileText,
                    cb = cb,
                    mark = mark,
                })
            end
        end

        local legend = AddBody(sc2, L["SEASON_CHECK_LEGEND"])
        legend:SetSpacing(2)

        local layingOutChecklist = false
        layoutChecklist = function()
            if layingOutChecklist then return end
            layingOutChecklist = true
            local width = sc2:GetWidth() or 0
            if width < 200 then width = 720 end
            local textW = width - 64
            if textW < 80 then textW = 80 end
            local y = -8
            for i = 1, #layoutEntries do
                local entry = layoutEntries[i]
                if entry.sectionFS then
                    entry.sectionFS:ClearAllPoints()
                    entry.sectionFS:SetPoint("TOPLEFT", sc2, "TOPLEFT", 8, y)
                    y = y - WrapHeight(entry.sectionFS, width - 16) - 8
                else
                    local row = entry.row
                    row:ClearAllPoints()
                    row:SetPoint("TOPLEFT", sc2, "TOPLEFT", 8, y)
                    row:SetPoint("TOPRIGHT", sc2, "TOPRIGHT", -8, y)
                    local labelH = WrapHeight(entry.label, textW)
                    local valueH = WrapHeight(entry.value, textW)
                    local fileH = WrapHeight(entry.file, textW)
                    local h = 8 + labelH + 4 + valueH + 2 + fileH + 8
                    if h < 48 then h = 48 end
                    row:SetHeight(h)
                    entry.label:ClearAllPoints()
                    entry.label:SetPoint("TOPLEFT", row, "TOPLEFT", 44, -8)
                    entry.value:ClearAllPoints()
                    entry.value:SetPoint("TOPLEFT", entry.label, "BOTTOMLEFT", 0, -4)
                    entry.file:ClearAllPoints()
                    entry.file:SetPoint("TOPLEFT", entry.value, "BOTTOMLEFT", 0, -2)
                    if entry.cb then
                        entry.cb:ClearAllPoints()
                        entry.cb:SetPoint("LEFT", row, "LEFT", 8, 0)
                    end
                    if entry.mark then
                        entry.mark:ClearAllPoints()
                        entry.mark:SetPoint("LEFT", row, "LEFT", 14, 0)
                    end
                    y = y - h - 6
                end
            end
            legend:ClearAllPoints()
            legend:SetPoint("TOPLEFT", sc2, "TOPLEFT", 8, y)
            y = y - WrapHeight(legend, width - 16) - 12
            sc2:SetHeight(math.abs(y) + 12)
            layingOutChecklist = false
        end
        sc2:HookScript("OnSizeChanged", layoutChecklist)
        layoutChecklist()

        OneWoW_GUI:ApplyFontToFrame(checklistDialog)
        checklistDialog:Show()
        checklistDialog:Raise()
    end

    ns.UI.ShowSeasonChecklist = OpenChecklistDialog
end
