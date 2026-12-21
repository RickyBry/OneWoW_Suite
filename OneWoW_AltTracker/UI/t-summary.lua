local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local Location = OneWoW.Location

-- Hearth coordinates are stored as raw API fractions here, unlike the 0-100 the
-- rest of the suite keeps. The map opens even when no coordinates were captured.

ns.UI = ns.UI or {}

local currentSortColumn = nil
local currentSortAscending = true
local characterRows = {}

local summaryTabRef
local summaryRefreshPending = false
local summaryStorageSubscribed = false

local function ScheduleSummaryStorageRefresh()
    -- In-transit gold / mail icons; also keep bags column live when Storage writes.
    if summaryRefreshPending then
        return
    end
    summaryRefreshPending = true
    C_Timer.After(0.3, function()
        summaryRefreshPending = false
        local tab = summaryTabRef
        if tab and tab:IsVisible() then
            ns.UI.RefreshSummaryTab(tab)
        end
    end)
end

--- Suite mail gold still in flight to this character (Storage in-transit).
local function GetInTransitGold(charKey)
    local API = OneWoW_AltTracker_Storage_API
    if not API or not API.GetInTransitShipments or not charKey then
        return 0
    end
    local total = 0
    for _, ship in ipairs(API.GetInTransitShipments(charKey) or {}) do
        total = total + (ship.money or 0)
    end
    return total
end

local function FormatGoldAmount(copper)
    return OneWoW.Format.FormatGold(copper or 0)
end

local function GuildFields(charData)
    local guild = charData.guild
    if not guild or not guild.name or guild.name == "" then
        return nil, nil, nil
    end
    local rank = guild.rank
    if rank == "" then
        rank = nil
    end
    return guild.name, rank, guild.rankIndex
end


local function PaintSummaryCellColor(fs, key, charData)
    if key == "itemLevel" and charData.itemLevelColor then
        fs:SetTextColor(charData.itemLevelColor.r, charData.itemLevelColor.g, charData.itemLevelColor.b)
    elseif key == "class" or (key == "name" and ns.Fields:NameUsesClassColor()) then
        local classColor = RAID_CLASS_COLORS[charData.class]
        if classColor then
            fs:SetTextColor(classColor.r, classColor.g, classColor.b)
        else
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        end
    elseif key == "server" or key == "lastSeen" then
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    elseif key == "guild" or key == "rank" then
        local name, rank = GuildFields(charData)
        if (key == "guild" and name) or (key == "rank" and rank) then
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        else
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_MUTED")
        end
    elseif key == "bags" then
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_FEATURES_ENABLED")
    else
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
    end
end

local function RestedColorKey(percent)
    if percent >= 150 then
        return "TEXT_FEATURES_ENABLED"
    elseif percent >= 60 then
        return "ACCENT_SECONDARY"
    elseif percent >= 30 then
        return "ACCENT_PRIMARY"
    end
    return "TEXT_WARNING"
end

local function PaintRestedColor(fs, percent)
    OneWoW_GUI:BindThemeColor(fs, "text", RestedColorKey(percent))
end

local function RestedPercent(charKey, charData)
    if not charData.xp or not charData.xp.maxXP or charData.xp.maxXP <= 0 then
        return 0
    end
    local pct = math.floor((ns.AltTrackerFormatters:EstimateRestedXP(charData, charKey) / charData.xp.maxXP) * 100)
    local race = charData.race or charData.raceName or ""
    local cap = (race == "Pandaren") and 300 or 150
    if pct > cap then
        pct = cap
    end
    return pct
end

local function PortraitKey(charKey, charData)
    return "alttracker:portrait:" .. (charData.guid or charKey)
end

local PORTRAIT_INSET = 22

local function RosterPortrait(charKey, charData)
    local design = OneWoW_GUI:GetIconSlot(PortraitKey(charKey, charData))
    if not design and charData.class then
        design = OneWoW_GUI:GetIconSlot("alttracker:class:" .. charData.class)
    end
    return design
end

--- Measure the formatted name with the same portrait inset as the roster cell.
---@param charKey string
---@param charData table
---@return number
function ns.UI.RosterNameWidth(charKey, charData)
    local text = ns.Fields:Text("name", charKey, charData)
    return OneWoW_GUI:MeasureStringWidth(text, 12) + (RosterPortrait(charKey, charData) and PORTRAIT_INSET or 0)
end

--- Expanded roster panels share one design per profession or tracked currency.
---@param grid table
---@param panel Frame
---@param slot string
---@param text string
---@param color string|nil
---@param fallback string|nil
---@return FontString
function ns.UI.AddRosterDetailLine(grid, panel, slot, text, color, fallback)
    local design = OneWoW_GUI:GetIconSlot(slot)
    if design then
        local host = OneWoW_GUI:CreateLayoutFrame(panel, { width = 16, height = 16 })
        local canvas = OneWoW_GUI:ApplyIconDesign(host, design, 16, nil, false)
        if canvas then
            local y = panel.dy
            local label = grid:AddLine(panel, text, color)
            label:ClearAllPoints()
            label:SetPoint("TOPLEFT", panel, "TOPLEFT", 26, y)
            label:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -6, y)
            host:SetPoint("RIGHT", label, "LEFT", -4, 0)
            panel.dy = math.min(panel.dy, y - 18)
            return label
        end
    end
    return grid:AddLine(panel, (fallback or "") .. text, color)
end

--- A personal portrait overrides the class group's design on every roster.
---@param charRow Frame
---@param charKey string
---@param charData table
---@return Frame|FontString
function ns.UI.CreateRosterNameCell(charRow, charKey, charData)
    local design = RosterPortrait(charKey, charData)
    local cell, canvas
    if design then
        cell = OneWoW_GUI:CreateLayoutFrame(charRow)
        cell:SetHeight(charRow:GetHeight())
        canvas = OneWoW_GUI:ApplyIconDesign(cell, design, 18, nil, false)
    end
    local text = OneWoW_GUI:CreateFS(cell or charRow, 12)
    local nameField = "name"
    text:SetText(ns.Fields:Text(nameField, charKey, charData))
    PaintSummaryCellColor(text, "name", charData)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    if cell then
        if canvas then
            canvas:ClearAllPoints()
            canvas:SetPoint("LEFT", cell, "LEFT")
        end
        cell.iconWidth = canvas and PORTRAIT_INSET or 0
        text:SetPoint("LEFT", cell, "LEFT", cell.iconWidth, 0)
        text:SetPoint("RIGHT", cell, "RIGHT")
        cell.text = text
    end
    cell = cell or text
    cell.columnKey = "name"
    return cell
end

--- One cell for the active Summary column set. Special keys keep widgets;
--- everything else is Fields:Text.
local function CreateSummaryCell(charRow, col, charKey, charData, rowHeight, currentCharKey)
    local key = col.key
    if key == "expand" then
        local cell = charRow.cells[1]
        if cell then
            cell.columnKey = "expand"
        end
        return cell
    end
    if key == "star" then
        local starBtn = ns.UI.CreateFavoriteStarButton(charRow, charKey)
        starBtn.columnKey = "star"
        return starBtn
    end
    if key == "faction" then
        local factionCell = OneWoW_GUI:CreateFactionIcon(charRow, { faction = charData.faction })
        factionCell.columnKey = "faction"
        return factionCell
    end
    if key == "mail" then
        local mailCell = OneWoW_GUI:CreateMailIcon(charRow, { plain = true })
        mailCell.columnKey = "mail"
        charRow.mailCell = mailCell
        ns.UI.RegisterMailIconCell(mailCell, charKey)
        return mailCell
    end
    if key == "name" then
        local nameText = ns.UI.CreateRosterNameCell(charRow, charKey, charData)
        local nameFrame = CreateFrame("Frame", nil, charRow)
        nameFrame:SetAllPoints(nameText)
        nameFrame:EnableMouse(true)
        nameFrame:SetScript("OnMouseUp", function(_, button)
            if button == "RightButton" then
                OneWoW_GUI:ShowIconSlotPicker(PortraitKey(charKey, charData), {
                    allowClear = true, onAccept = ns.UI.RefreshAllFavoriteRosters,
                })
            end
        end)
        nameFrame:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
            GameTooltip:SetText(charData.name or charKey, pr, pg, pb)
            if charData.guid then
                GameTooltip:AddLine(L["TT_CHAR_GUID"] .. " " .. charData.guid, sr, sg, sb, true)
            end
            if charData.sex == 2 then
                GameTooltip:AddLine(L["TT_CHAR_GENDER_MALE"], sr, sg, sb)
            elseif charData.sex == 3 then
                GameTooltip:AddLine(L["TT_CHAR_GENDER_FEMALE"], sr, sg, sb)
            end
            if charData.title then
                GameTooltip:AddLine(L["TT_CHAR_TITLE"] .. " " .. charData.title, sr, sg, sb, true)
            else
                GameTooltip:AddLine(L["TT_CHAR_NO_TITLE"], mr, mg, mb)
            end
            GameTooltip:AddLine(L["RIGHT_CLICK_FOR_MORE_OPTIONS"] .. ": " .. L["ICON_DESIGNER"], sr, sg, sb)
            GameTooltip:Show()
        end)
        nameFrame:SetScript("OnLeave", GameTooltip_Hide)
        return nameText
    end
    if key == "level" then
        local levelContainer = CreateFrame("Frame", nil, charRow)
        levelContainer:SetSize(40, rowHeight)
        local level = charData.level or 0
        local isMaxLevel = (level >= 90)
        local xpDisabled = charData.xp and charData.xp.isXPDisabled
        if isMaxLevel then
            local levelText = OneWoW_GUI:CreateFS(levelContainer, 12)
            levelText:SetPoint("CENTER")
            local levelField = "level"
            levelText:SetText(ns.Fields:Text(levelField, charKey, charData))
            OneWoW_GUI:BindThemeColor(levelText, "text", "ACCENT_PRIMARY")
        else
            local iconTexture = levelContainer:CreateTexture(nil, "ARTWORK")
            iconTexture:SetSize(10, 10)
            iconTexture:SetPoint("LEFT", levelContainer, "LEFT", 3, 0)
            if xpDisabled then
                iconTexture:SetAtlas("transmog-icon-invalid")
                OneWoW_GUI:BindThemeColor(iconTexture, "vertex", "TEXT_WARNING")
            else
                iconTexture:SetAtlas("common-icon-checkmark")
                OneWoW_GUI:BindThemeColor(iconTexture, "vertex", "TEXT_FEATURES_ENABLED")
            end
            local levelText = OneWoW_GUI:CreateFS(levelContainer, 12)
            levelText:SetPoint("LEFT", iconTexture, "RIGHT", 2, 0)
            local levelField = "level"
            levelText:SetText(ns.Fields:Text(levelField, charKey, charData))
            OneWoW_GUI:BindThemeColor(levelText, "text", "TEXT_PRIMARY")
        end
        levelContainer:EnableMouse(true)
        levelContainer:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local er, eg, eb = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED")
            local wr, wg, wb = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
            GameTooltip:SetText(L["COL_LEVEL"], pr, pg, pb)
            if isMaxLevel then
                GameTooltip:AddLine(L["TT_LEVEL_XP_ENABLED"], er, eg, eb)
            elseif xpDisabled then
                GameTooltip:AddLine(L["TT_LEVEL_XP_DISABLED"], wr, wg, wb)
            else
                GameTooltip:AddLine(L["TT_LEVEL_XP_ENABLED"], er, eg, eb)
            end
            GameTooltip:Show()
        end)
        levelContainer:SetScript("OnLeave", GameTooltip_Hide)
        levelContainer.columnKey = "level"
        return levelContainer
    end
    if key == "money" then
        local goldContainer = CreateFrame("Frame", nil, charRow)
        goldContainer:SetHeight(rowHeight)
        goldContainer:EnableMouse(true)
        local wallet = charData.money or 0
        local transit = GetInTransitGold(charKey)
        local virtual = wallet + transit
        local goldDot = OneWoW_GUI:CreateStatusDot(goldContainer, {
            size = 6,
            colorKey = "ACCENT_PRIMARY",
        })
        goldDot:SetPoint("RIGHT", goldContainer, "RIGHT", -1, 0)
        goldDot:SetShown(transit > 0)
        local goldText = OneWoW_GUI:CreateFS(goldContainer, 12)
        OneWoW_GUI:ApplyFontCapped(goldText, 12, 2)
        goldText:SetText(FormatGoldAmount(wallet))
        goldText:SetJustifyH("RIGHT")
        goldText:SetWordWrap(false)
        OneWoW_GUI:BindThemeColor(goldText, "text", "TEXT_PRIMARY")
        goldText:SetPoint("LEFT", goldContainer, "LEFT", 0, 0)
        if transit > 0 then
            goldText:SetPoint("RIGHT", goldDot, "LEFT", -4, 0)
        else
            goldText:SetPoint("RIGHT", goldContainer, "RIGHT", -1, 0)
        end
        goldContainer:SetScript("OnEnter", function(self)
            local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["TT_COL_GOLD"], pr, pg, pb)
            GameTooltip:AddDoubleLine(L["TT_COL_GOLD_WALLET"], FormatGoldAmount(wallet), sr, sg, sb, pr, pg, pb)
            GameTooltip:AddDoubleLine(L["TT_COL_GOLD_IN_TRANSIT"], FormatGoldAmount(transit), sr, sg, sb, pr, pg, pb)
            GameTooltip:AddDoubleLine(L["TT_COL_GOLD_VIRTUAL"], FormatGoldAmount(virtual), sr, sg, sb, pr, pg, pb)
            GameTooltip:Show()
        end)
        goldContainer:SetScript("OnLeave", GameTooltip_Hide)
        goldContainer.columnKey = "money"
        return goldContainer
    end
    if key == "hearth" then
        local hearthContainer = CreateFrame("Frame", nil, charRow)
        hearthContainer:SetSize(80, rowHeight)
        local hearthText = OneWoW_GUI:CreateFS(hearthContainer, 12)
        hearthText:SetPoint("LEFT", hearthContainer, "LEFT", 0, 0)
        hearthText:SetPoint("RIGHT", hearthContainer, "RIGHT", 0, 0)
        hearthText:SetJustifyH("LEFT")
        hearthText:SetWordWrap(false)
        local hearthLocation = ns.Fields:Text("hearth", charKey, charData)
        if hearthLocation == "-" then
            hearthLocation = ""
        end
        hearthText:SetText(hearthLocation)
        local hearthMapID = charData.location and charData.location.hearthMapID
        if hearthMapID then
            OneWoW_GUI:BindThemeColor(hearthText, "text", "TEXT_ACCENT")
            local hearthX = charData.location.hearthX
            local hearthY = charData.location.hearthY
            hearthContainer:EnableMouse(true)
            hearthContainer:SetScript("OnMouseUp", function()
                Location.SetWaypoint(hearthMapID, hearthX, hearthY, {
                    format = "fraction",
                    openMap = true,
                    title = hearthLocation,
                })
            end)
            hearthContainer:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(hearthLocation, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                local mapInfo = C_Map.GetMapInfo(hearthMapID)
                if mapInfo then
                    GameTooltip:AddLine(mapInfo.name, OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
                end
                GameTooltip:AddLine(L["TT_HEARTH_CLICK_MAP"], OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
                GameTooltip:Show()
            end)
            hearthContainer:SetScript("OnLeave", GameTooltip_Hide)
        else
            OneWoW_GUI:BindThemeColor(hearthText, "text", "TEXT_PRIMARY")
        end
        hearthContainer.columnKey = "hearth"
        return hearthContainer
    end
    if key == "rested" then
        local restedText = OneWoW_GUI:CreateFS(charRow, 12)
        local percent = RestedPercent(charKey, charData)
        local restedField = "rested"
        restedText:SetText(ns.Fields:Text(restedField, charKey, charData))
        PaintRestedColor(restedText, percent)
        local restedFrame = CreateFrame("Frame", nil, charRow)
        restedFrame:SetAllPoints(restedText)
        restedFrame:EnableMouse(true)
        restedFrame:SetScript("OnEnter", function(self)
            local ttLevel = charData.level or 0
            local ttIsMaxLevel = (ttLevel >= 90)
            local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            local ar, ag, ab = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
            local er, eg, eb = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED")
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["COL_RESTED_XP"], pr, pg, pb)
            if not ttIsMaxLevel and charData.xp and charData.xp.currentXP ~= nil and charData.xp.maxXP and charData.xp.maxXP > 0 then
                local currentXP = charData.xp.currentXP or 0
                local xpPercent = (currentXP / charData.xp.maxXP) * 100
                local xpNeeded = charData.xp.maxXP - currentXP
                local needed = string.format(L["TT_RESTED_XP_NEEDED"], BreakUpLargeNumbers(xpNeeded))
                GameTooltip:AddLine(L["TT_RESTED_XP_TO_LEVEL"] .. " " .. string.format("%.1f%% %s", xpPercent, needed), pr, pg, pb)
            end
            if charData.xp and charData.xp.maxXP and charData.xp.maxXP > 0 then
                local estimatedRested = ns.AltTrackerFormatters:EstimateRestedXP(charData, charKey)
                local savedRested = charData.xp.restedXP or 0
                local race = charData.race or charData.raceName or ""
                local maxRestedXP = charData.xp.maxXP * ((race == "Pandaren") and 3 or 1.5)
                GameTooltip:AddLine(L["TT_RESTED_AMOUNT"] .. " " .. BreakUpLargeNumbers(math.floor(estimatedRested)) .. " / " .. BreakUpLargeNumbers(math.floor(maxRestedXP)), ar, ag, ab)
                if math.floor(estimatedRested) > math.floor(savedRested) then
                    local gained = math.floor(estimatedRested - savedRested)
                    GameTooltip:AddLine(string.format(L["TT_RESTED_XP_OFFLINE"], BreakUpLargeNumbers(gained)), ar, ag, ab)
                end
                if estimatedRested >= maxRestedXP then
                    GameTooltip:AddLine(L["TT_RESTED_FULL"], er, eg, eb)
                else
                    local xpRemaining = maxRestedXP - estimatedRested
                    local oneXPBubble = charData.xp.maxXP / 20
                    local bubblesNeeded = xpRemaining / oneXPBubble
                    local secondsRemaining
                    if charData.xp.isResting then
                        secondsRemaining = bubblesNeeded * 28800
                    else
                        secondsRemaining = bubblesNeeded * 28800 * 4
                    end
                    local daysLeft = math.floor(secondsRemaining / 86400)
                    local hoursLeft = math.floor((secondsRemaining % 86400) / 3600)
                    local remain = string.format("%d%s %d%s", daysLeft, L["FMT_DAY_SHORT"], hoursLeft, L["FMT_HOUR_SHORT"])
                    GameTooltip:AddLine(string.format(L["TT_RESTED_FULL_IN"], remain), sr, sg, sb)
                end
            elseif charData.xp and charData.xp.restedXP then
                GameTooltip:AddLine(L["TT_RESTED_AMOUNT"] .. " " .. tostring(charData.xp.restedXP), ar, ag, ab)
            end
            if charData.xp and charData.xp.restState then
                if charData.xp.restState == 1 then
                    GameTooltip:AddLine(L["TT_RESTED_STATE_RESTED"], er, eg, eb)
                else
                    GameTooltip:AddLine(L["TT_RESTED_STATE_NORMAL"], sr, sg, sb)
                end
            end
            if charData.xp and charData.xp.isResting then
                GameTooltip:AddLine(L["TT_RESTED_IN_REST_AREA"], er, eg, eb)
            else
                GameTooltip:AddLine(L["TT_RESTED_NOT_IN_REST_AREA"], sr, sg, sb)
            end
            GameTooltip:Show()
        end)
        restedFrame:SetScript("OnLeave", GameTooltip_Hide)
        restedText.columnKey = "rested"
        return restedText
    end
    if key == "spec" then
        local specText = OneWoW_GUI:CreateFS(charRow, 12)
        local specName = ns.Fields:Text("spec", charKey, charData)
        if specName == "-" then
            specName = ""
        end
        specText:SetText(specName)
        OneWoW_GUI:BindThemeColor(specText, "text", "TEXT_PRIMARY")
        specText:SetJustifyH("LEFT")
        local specFrame = CreateFrame("Frame", nil, charRow)
        specFrame:SetAllPoints(specText)
        specFrame:EnableMouse(true)
        specFrame:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local ar, ag, ab = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
            local er, eg, eb = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED")
            local wr, wg, wb = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
            local hr, hg, hb = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
            local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
            GameTooltip:SetText(tostring(specName or ""), pr, pg, pb)
            if charData.stats and charData.stats.specRole then
                local roleText = charData.stats.specRole
                if roleText == "TANK" then
                    GameTooltip:AddLine(L["TT_SPEC_ROLE"] .. " " .. TANK, ar, ag, ab)
                elseif roleText == "HEALER" then
                    GameTooltip:AddLine(L["TT_SPEC_ROLE"] .. " " .. HEALER, er, eg, eb)
                elseif roleText == "DAMAGER" then
                    GameTooltip:AddLine(L["TT_SPEC_ROLE"] .. " " .. L["TT_SPEC_ROLE_DAMAGER"], wr, wg, wb)
                end
            end
            if charData.stats and charData.stats.heroSpecName then
                GameTooltip:AddLine(L["TT_SPEC_HERO_SPEC"] .. " " .. charData.stats.heroSpecName, hr, hg, hb)
            else
                GameTooltip:AddLine(L["TT_SPEC_NO_HERO"], mr, mg, mb)
            end
            GameTooltip:Show()
        end)
        specFrame:SetScript("OnLeave", GameTooltip_Hide)
        specText.columnKey = "spec"
        return specText
    end
    if key == "lastSeen" then
        local lastSeenContainer = CreateFrame("Frame", nil, charRow)
        lastSeenContainer:SetSize(80, rowHeight)
        local lastSeenText = OneWoW_GUI:CreateFS(lastSeenContainer, 12)
        lastSeenText:SetPoint("LEFT", lastSeenContainer, "LEFT", 0, 0)
        lastSeenText:SetPoint("RIGHT", lastSeenContainer, "RIGHT", 0, 0)
        lastSeenText:SetJustifyH("CENTER")
        lastSeenText:SetWordWrap(false)
        local lastSeenField = "lastSeen"
        lastSeenText:SetText(ns.Fields:Text(lastSeenField, charKey, charData))
        if charKey == currentCharKey then
            OneWoW_GUI:BindThemeColor(lastSeenText, "text", "TEXT_FEATURES_ENABLED")
        else
            PaintSummaryCellColor(lastSeenText, "lastSeen", charData)
        end
        local lastLogin = charData.lastLogin or 0
        lastSeenContainer:EnableMouse(true)
        lastSeenContainer:SetScript("OnEnter", function(self)
            if lastLogin > 0 then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                local lastLoginStamp = date("%Y-%m-%d %H:%M", lastLogin)
                GameTooltip:SetText(lastLoginStamp, sr, sg, sb)
                GameTooltip:Show()
            end
        end)
        lastSeenContainer:SetScript("OnLeave", GameTooltip_Hide)
        lastSeenContainer.columnKey = "lastSeen"
        return lastSeenContainer
    end

    local fs = OneWoW_GUI:CreateFS(charRow, 12)
    fs:SetText(ns.Fields:Text(key, charKey, charData))
    PaintSummaryCellColor(fs, key, charData)
    fs:SetJustifyH(col.align == "right" and "RIGHT" or (col.align == "center" and "CENTER" or "LEFT"))
    fs:SetWordWrap(false)
    fs.columnKey = key
    return fs
end

local function CloseBlizzardPanel(frame)
    HideUIPanel(frame)
    if frame:IsShown() then
        frame:Hide()
    end
end

local function ToggleCollectionsTab(tabIndex)
    CollectionsJournal_LoadUI()
    if CollectionsJournal:IsShown() then
        local selected = PanelTemplates_GetSelectedTab(CollectionsJournal) or CollectionsJournal.selectedTab
        if not selected or selected == tabIndex then
            CloseBlizzardPanel(CollectionsJournal)
            return
        end
    end
    SetCollectionsJournalShown(true, tabIndex)
end

local function ToggleAchievements()
    AchievementFrame_LoadUI()
    if AchievementFrame:IsShown() then
        CloseBlizzardPanel(AchievementFrame)
    else
        ShowUIPanel(AchievementFrame)
    end
end

local function MountCounts()
    local shown, total = 0, 0
    local ids = C_MountJournal.GetMountIDs()
    for i = 1, #ids do
        local _, _, _, _, _, _, _, _, _, hide, collected = C_MountJournal.GetMountInfoByID(ids[i])
        if collected then
            total = total + 1
            if not hide then
                shown = shown + 1
            end
        end
    end
    return shown, total
end

local function OwnedPetCount()
    local ids = C_PetJournal.GetOwnedPetIDs()
    local count = 0
    for _ in pairs(ids) do
        count = count + 1
    end
    return count
end

function ns.UI.CreateSummaryTab(parent)
    local overview = OneWoW_GUI:CreateOverviewPanel(parent, {
        height = 110,
        columns = 5,
        stats = {
            {label = L["ATTENTION"],            value = "0",    ttTitle = L["ATTENTION"],            ttDesc = L["TT_ATTENTION_DESC"]},
            {label = L["CHARACTERS"],           value = "0",    ttTitle = L["CHARACTERS"],           ttDesc = L["TT_CHARACTERS_DESC"]},
            {label = L["TOTAL_GOLD"],           value = "0g",   ttTitle = L["GOLD_TOTAL"],           ttDesc = L["TT_TOTAL_GOLD_DESC"]},
            {label = L["FACTIONS"],             value = "0/0",  ttTitle = L["FACTIONS"],             ttDesc = L["TT_FACTIONS_DESC"]},
            {label = L["RESTED"],               value = "0",    ttTitle = L["TT_RESTED"],               ttDesc = L["TT_RESTED_DESC"]},
            {label = L["PLAYTIME"],             value = "0h",   ttTitle = L["PLAYTIME"],             ttDesc = L["TT_PLAYTIME_DESC"],
                onClick = function() ns.UI.ShowPlaytimeDialog() end,
                extraTooltipLines = {
                    { text = L["TT_PLAYTIME_CLICK"], colorKey = "TEXT_ACCENT", wrap = true },
                },
            },
            {label = MOUNTS,               value = "0/0",  ttTitle = MOUNTS,               ttDesc = L["TT_MOUNTS_DESC"],
                onClick = function()
                    ToggleCollectionsTab(COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS)
                end,
                extraTooltipLines = {
                    { text = L["TT_CLICK_OPEN"], colorKey = "TEXT_ACCENT", wrap = true },
                },
            },
            {label = PETS,                 value = "0/0",  ttTitle = PETS,                 ttDesc = L["TT_PETS_DESC"],
                onClick = function()
                    ToggleCollectionsTab(COLLECTIONS_JOURNAL_TAB_INDEX_PETS)
                end,
                extraTooltipLines = {
                    { text = L["TT_CLICK_OPEN"], colorKey = "TEXT_ACCENT", wrap = true },
                },
            },
            {label = L["PRIMARY_PROFESSIONS"],  value = "0/11", ttTitle = L["PRIMARY_PROFESSIONS"],  ttDesc = L["TT_PRIMARY_PROFESSIONS_DESC"]},
            {label = ACHIEVEMENTS,         value = "0",    ttTitle = ACHIEVEMENTS,         ttDesc = L["TT_ACHIEVEMENTS_DESC"],
                onClick = ToggleAchievements,
                extraTooltipLines = {
                    { text = L["TT_CLICK_OPEN"], colorKey = "TEXT_ACCENT", wrap = true },
                },
            },
        },
    })

    local rosterPanel = OneWoW_GUI:CreateRosterPanel(parent, overview.panel)

    local columns = ns.Fields:SummaryColumnDefs()

    local function onHeaderCreate(btn, col, _)
        if col.key == "expand" then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(14, 14)
            icon:SetPoint("CENTER")
            icon:SetAtlas("Gamepad_Rev_Plus_64")
            btn.icon = icon
            btn.text:SetText("")
        elseif col.key == "mail" then
            local mail = OneWoW_GUI:CreateMailIcon(btn, { size = 12, plain = true })
            mail:SetPoint("CENTER")
            btn.icon = mail
            btn.text:SetText("")
        elseif col.key == "star" then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(12, 12)
            icon:SetPoint("CENTER")
            OneWoW_GUI:SetFavoriteAtlasTexture(icon)
            btn.icon = icon
            btn.text:SetText("")
        end
        local custom = col.key and OneWoW_GUI:ColumnTitle("AltTracker.summary", col.key)
        if custom and custom ~= "" then
            btn.text:SetText(custom)
            if btn.icon then
                btn.icon:Hide()
            end
        end
    end

    local dt
    dt = OneWoW_GUI:CreateDataTable(rosterPanel, {
        columns = columns,
        headerHeight = 26,
        rowHeight = 32,
        tableId = "AltTracker.summary",
        tabName = L["SUMMARY"],
        reorderColumns = true,
        hiddenColumnChip = {
            format = L["EQUIPMENT_HIDDEN_COLS"],
            title = L["TT_HIDDEN_COLS_TITLE"],
            desc = L["TT_HIDDEN_COLS_DESC"],
        },
        onColumnsReordered = function(cols)
            local ids = {}
            for i = 1, #cols do
                if cols[i].key ~= "expand" then
                    ids[#ids + 1] = cols[i].key
                end
            end
            ns.Fields:SetSummaryIds(ids)
            parent.columnsConfig = cols
        end,
        onHeaderCreate = onHeaderCreate,
        buildColumnMenu = function(col, menu)
            return ns.UI.SummaryColumnMenuEntries(col and col.key, menu)
        end,
        onResetColumns = function()
            ns.Fields:SetSummaryIds(ns.Fields:DefaultSummaryIds())
            local cols = ns.Fields:SummaryColumnDefs()
            parent.columnsConfig = cols
            dt:SetColumns(cols)
            ns.UI.RefreshSummaryTab(parent)
        end,
        onSort = function(sortColumn, sortAscending)
            currentSortColumn = sortColumn
            currentSortAscending = sortAscending
            ns.UI.RefreshSummaryTab(parent)
        end,
    })

    parent.dataTable = dt
    parent.columnsConfig = columns

    local status = OneWoW_GUI:CreateStatusBar(parent, rosterPanel, {
        text = ns.UI.CharactersTrackedText(0),
    })

    parent.overviewPanel = overview.panel
    parent.statsContainer = overview.statsContainer
    parent.statBoxes = overview.statBoxes
    parent.rosterPanel = rosterPanel
    parent.headerRow = dt.headerRow
    parent.scrollContent = dt.scrollContent
    parent.statusBar = status.bar
    parent.statusText = status.text

    OneWoW_GUI:ApplyFontToFrame(parent)

    summaryTabRef = parent
    local function RefreshSummary()
        ns.UI.RefreshSummaryTab(parent)
    end
    parent.Activate = RefreshSummary
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Character", RefreshSummary)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Storage", function()
        if not summaryStorageSubscribed and OneWoW_AltTracker_Storage_API
            and OneWoW_AltTracker_Storage_API.RegisterStorageChanged then
            summaryStorageSubscribed = true
            OneWoW_AltTracker_Storage_API.RegisterStorageChanged(ScheduleSummaryStorageRefresh)
        end
        RefreshSummary()
    end)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Collections", RefreshSummary)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Professions", RefreshSummary)
    OneWoW_GUI:RegisterSettingsCallback("OnMoneyDisplayChanged", parent, RefreshSummary)
    parent:HookScript("OnShow", RefreshSummary)

    ns.UI.RegisterRosterTabFrame("summary", parent)
end

function ns.UI.RefreshSummaryTab(summaryTab)
    if not summaryTab then
        return
    end

    if not OneWoW_AltTracker_Character_API then
        return
    end

    local currentCharKey = OneWoW_GUI:GetCharacterKey()
    local liveChar = OneWoW_AltTracker_Character_API.GetCharacterData(currentCharKey)
    if liveChar then
        if not liveChar.xp then liveChar.xp = {} end
        liveChar.xp.currentXP = UnitXP("player")
        liveChar.xp.maxXP = UnitXPMax("player")
        liveChar.xp.restedXP = GetXPExhaustion() or 0
        liveChar.xp.restState = GetRestState()
        liveChar.xp.isResting = IsResting()
        liveChar.xp.isXPDisabled = IsXPUserDisabled()
        liveChar.xp.lastUpdate = time()
    end

    local allChars = ns.UI.GetSortedCharacters(function(charKey, charData, col)
        return ns.Fields:SortValue(col, charKey, charData)
    end, currentSortColumn, currentSortAscending)

    if #allChars == 0 then
        if summaryTab.statusText then
            summaryTab.statusText:SetText(ns.UI.CharactersTrackedText(0))
        end
        if summaryTab.scrollContent then
            OneWoW_GUI:ClearDataRows(summaryTab.scrollContent)
            wipe(characterRows)
            if summaryTab.dataTable then summaryTab.dataTable:ClearRows() end
        end
        ns.UI.RefreshSummaryStats(summaryTab)
        return
    end

    local scrollContent = summaryTab.scrollContent
    if not scrollContent then return end

    local dt = summaryTab.dataTable
    local columnsConfig = summaryTab.columnsConfig

    OneWoW_GUI:ClearDataRows(scrollContent)
    wipe(characterRows)
    if dt then dt:ClearRows() end

    local rowHeight = 32
    local rowGap = 2

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local charData = charInfo.data

        local charRow = OneWoW_GUI:CreateDataRow(scrollContent, {
            rowHeight = rowHeight,
            expandedHeight = 100,
            rowGap = rowGap,
            data = { charKey = charKey, charData = charData },
            createDetails = function(ef, d)
                local cData = d.charData
                local cKey = d.charKey

                local grid = OneWoW_GUI:CreateExpandedPanelGrid(ef)

                local p1 = grid:AddPanel(L["EXPANDED_BASIC_INFO"])
                local totalTime = (cData.playTime and cData.playTime.total) or 0
                grid:AddLine(p1, L["EXPANDED_TOTAL_PLAYTIME"], ns.UI.FormatPlaytimeCompact(totalTime), "ACCENT_PRIMARY")

                if cData.playTime and cData.playTime.thisLevel ~= nil then
                    grid:AddLine(p1, L["EXPANDED_LEVEL_PLAYTIME"], ns.UI.FormatPlaytimeCompact(cData.playTime.thisLevel), "ACCENT_PRIMARY")
                end

                local restedPercent = 0
                if cData.xp and cData.xp.maxXP and cData.xp.maxXP > 0 then
                    local estimatedRested = ns.AltTrackerFormatters:EstimateRestedXP(cData, cKey)
                    restedPercent = math.floor((estimatedRested / cData.xp.maxXP) * 100)
                    local race = cData.race or cData.raceName or ""
                    local maxPercent = (race == "Pandaren") and 300 or 150
                    restedPercent = math.min(restedPercent, maxPercent)
                end
                grid:AddLine(p1, L["TT_RESTED_AMOUNT"], restedPercent .. "%", RestedColorKey(restedPercent))

                if cData.location and cData.location.bindLocation then
                    grid:AddLine(p1, L["EXPANDED_HEARTH"], cData.location.bindLocation)
                end

                if cData.location and cData.location.zone then
                    grid:AddLine(p1, L["EXPANDED_LAST_SEEN"], cData.location.zone, "TEXT_SECONDARY")
                end

                local p2 = grid:AddPanel(L["EXPANDED_COMMUNITY_INFO"])
                local guildName = L["EXPANDED_NO_GUILD"]
                local guildRank = ""
                if cData.guild and cData.guild.name then
                    guildName = cData.guild.name
                    guildRank = cData.guild.rank or ""
                end
                grid:AddLine(p2, L["GUILD"], guildName, "TEXT_FEATURES_ENABLED")
                if guildRank ~= "" then
                    grid:AddLine(p2, L["EXPANDED_GUILD_RANK"], guildRank, "TEXT_SECONDARY")
                end

                if cData.race or cData.raceName then
                    grid:AddLine(p2, L["RACE"], cData.race or cData.raceName, "TEXT_SECONDARY")
                end

                grid:Finish()
                OneWoW_GUI:ApplyFontToFrame(ef)
            end,
        })
        charRow.charKey = charKey
        local orderedCells = {}
        for _, col in ipairs(columnsConfig) do
            local cell = CreateSummaryCell(charRow, col, charKey, charData, rowHeight, currentCharKey)
            if cell then
                orderedCells[#orderedCells + 1] = cell
            end
        end
        for i = #charRow.cells, 1, -1 do
            local cell = charRow.cells[i]
            local keep = false
            for j = 1, #orderedCells do
                if orderedCells[j] == cell then
                    keep = true
                    break
                end
            end
            if not keep then
                OneWoW_GUI:RetireFrame(cell)
            end
        end
        charRow.cells = orderedCells

        table.insert(characterRows, charRow)
        if dt then dt:RegisterRow(charRow) end
    end

    OneWoW_GUI:LayoutDataRows(scrollContent, { rowHeight = rowHeight, rowGap = rowGap })

    -- First-open hint: auto-expand row 1 the first time this tab renders rows
    -- in the current session so users discover the per-character expand panel.
    -- Per-session only (flag lives on the tab frame, resets on /reload). After
    -- the user collapses or interacts with rows we leave their state alone.
    if not summaryTab._didInitialExpand and characterRows[1] then
        characterRows[1]:Expand()
        summaryTab._didInitialExpand = true
    end

    if summaryTab.statusText then
        summaryTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    ns.UI.RefreshSummaryStats(summaryTab)

    OneWoW_GUI:ApplyFontToFrame(summaryTab)

    if dt then
        dt.UpdateColumnLayout()
    end
end

function ns.UI.FormatPlaytimeCompact(seconds)
    seconds = tonumber(seconds) or 0
    local totalHours = math.floor(seconds / 3600)
    local days = math.floor(totalHours / 24)
    local years = math.floor(days / 365)
    local remDays = days % 365
    local remHours = totalHours % 24

    if years > 0 then
        return string.format("%dy %dd %dh", years, remDays, remHours)
    elseif days > 0 then
        return string.format("%dd %dh", days, remHours)
    else
        return string.format("%dh", totalHours)
    end
end

local playtimeDialog

local function CollectPlaytime()
    local classTotals = {}
    local byClass = {}
    local accountTotal = 0
    for _, charData in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
        local class = charData.class
        if class then
            local list = byClass[class]
            if not list then
                list = {}
                byClass[class] = list
            end
            list[#list + 1] = charData
            if charData.playTime and charData.playTime.total then
                classTotals[class] = (classTotals[class] or 0) + charData.playTime.total
                accountTotal = accountTotal + charData.playTime.total
            end
        end
    end
    local sorted = {}
    for class, time in pairs(classTotals) do
        local chars = byClass[class] or {}
        table.sort(chars, function(a, b)
            local at = (a.playTime and a.playTime.total) or 0
            local bt = (b.playTime and b.playTime.total) or 0
            return at > bt
        end)
        sorted[#sorted + 1] = { class = class, time = time, chars = chars }
    end
    table.sort(sorted, function(a, b) return a.time > b.time end)
    return sorted, accountTotal
end

local function EnsurePlaytimeDialog()
    if playtimeDialog then
        return playtimeDialog
    end
    local dialog
    dialog = OneWoW_GUI:CreateDialog({
        name = "OneWoWPlaytimeDialog",
        showBrand = true,
        title = L["PLAYTIME_BY_CLASS"],
        width = 520,
        height = 220,
        relayout = function()
            if dialog and dialog.Refresh then
                dialog:Refresh()
            end
        end,
    })
    local pad = OneWoW_GUI:GetSpacing("SM")
    local cf = dialog.contentFrame
    local totalText = OneWoW_GUI:CreateFS(cf, 14)
    totalText:SetJustifyH("LEFT")
    totalText:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(totalText, "text", "ACCENT_PRIMARY")
    totalText:SetPoint("BOTTOMLEFT", cf, "BOTTOMLEFT", pad, pad)
    totalText:SetPoint("BOTTOMRIGHT", cf, "BOTTOMRIGHT", -pad, pad)
    local scrollFrame, scrollContent = OneWoW_GUI:CreateScrollFrame(cf, {})
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", cf, "TOPLEFT", pad, -pad)
    scrollFrame:SetPoint("TOPRIGHT", cf, "TOPRIGHT", -pad, -pad)
    scrollFrame:SetPoint("BOTTOMLEFT", totalText, "TOPLEFT", 0, pad)
    scrollFrame:SetPoint("BOTTOMRIGHT", totalText, "TOPRIGHT", 0, pad)
    dialog.totalText = totalText
    dialog.scrollContent = scrollContent
    dialog.rows = {}

    local function MakeRow()
        local row = CreateFrame("Frame", nil, scrollContent)
        row:EnableMouse(true)
        local classText = OneWoW_GUI:CreateFS(row, 12)
        classText:SetJustifyH("LEFT")
        classText:SetWordWrap(false)
        classText:SetPoint("LEFT", row, "LEFT", 0, 0)
        row.classText = classText
        local timeText = OneWoW_GUI:CreateFS(row, 12)
        timeText:SetJustifyH("RIGHT")
        timeText:SetWordWrap(false)
        OneWoW_GUI:BindThemeColor(timeText, "text", "TEXT_PRIMARY")
        timeText:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        row.timeText = timeText
        local bar = OneWoW_GUI:CreateProgressBar(row, {
            min = 0,
            max = 1,
            value = 0,
            height = 12,
        })
        bar._text:SetText("")
        bar:SetPoint("LEFT", classText, "RIGHT", pad, 0)
        bar:SetPoint("RIGHT", timeText, "LEFT", -pad, 0)
        row.bar = bar
        row:SetScript("OnMouseUp", function(myself, button)
            if button == "RightButton" then
                OneWoW_GUI:ShowIconSlotPicker(myself.classSlot, {
                    allowClear = true,
                    onAccept = function()
                        dialog:Refresh()
                        ns.UI.RefreshAllFavoriteRosters()
                    end,
                })
            end
        end)
        row:SetScript("OnEnter", function(self)
            local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.className .. " - " .. #self.chars, self.cr, self.cg, self.cb)
            for rank = 1, #self.chars do
                local charData = self.chars[rank]
                local played = (charData.playTime and charData.playTime.total) or 0
                local timeStr = played > 0 and ns.UI.FormatPlaytimeCompact(played) or "-"
                local name = charData.name
                if not name or name == "" then
                    name = "-"
                end
                GameTooltip:AddDoubleLine("#" .. rank .. "  " .. name, timeStr, pr, pg, pb, sr, sg, sb)
            end
            GameTooltip:AddLine(L["RIGHT_CLICK_FOR_MORE_OPTIONS"] .. ": " .. L["ICON_DESIGNER"], sr, sg, sb)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", GameTooltip_Hide)
        return row
    end

    function dialog:Refresh()
        local sorted, accountTotal = CollectPlaytime()
        local highest = (sorted[1] and sorted[1].time) or 1
        if highest <= 0 then
            highest = 1
        end
        local classW, timeW = 48, 48
        for i = 1, #sorted do
            local info = sorted[i]
            local row = self.rows[i]
            if not row then
                row = MakeRow()
                self.rows[i] = row
            end
            local color = RAID_CLASS_COLORS[info.class]
            local cr, cg, cb
            if color then
                cr, cg, cb = color.r, color.g, color.b
                row.classText:SetTextColor(cr, cg, cb)
            else
                cr, cg, cb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                OneWoW_GUI:BindThemeColor(row.classText, "text", "TEXT_PRIMARY")
            end
            local share = 0
            if accountTotal > 0 then
                share = (info.time / accountTotal) * 100
            end
            row.classSlot = "alttracker:class:" .. info.class
            local canvas = OneWoW_GUI:ApplyIconDesign(row, OneWoW_GUI:GetIconSlot(row.classSlot), 16, nil, false)
            if canvas then
                canvas:ClearAllPoints()
                canvas:SetPoint("LEFT", row, "LEFT")
            end
            row.classInset = canvas and 20 or 0
            row.classText:ClearAllPoints()
            row.classText:SetPoint("LEFT", row, "LEFT", row.classInset, 0)
            row.classText:SetText(ns.AltTrackerFormatters:GetCompactClassName(info.class))
            row.timeText:SetText(string.format("%.1f%% - %s", share, ns.UI.FormatPlaytimeCompact(info.time)))
            row.bar:SetValue(info.time / highest)
            row.bar:SetStatusBarColor(cr, cg, cb)
            row.chars = info.chars
            row.className = LOCALIZED_CLASS_NAMES_MALE[info.class] or info.class
            row.cr, row.cg, row.cb = cr, cg, cb
            local cw = (row.classText:GetStringWidth() or 0) + row.classInset + 4
            local tw = (row.timeText:GetStringWidth() or 0) + 4
            if cw > classW then
                classW = cw
            end
            if tw > timeW then
                timeW = tw
            end
            row:Show()
        end
        for i = #sorted + 1, #self.rows do
            self.rows[i]:Hide()
        end
        local gap = OneWoW_GUI:GetSpacing("SM")
        local y = 0
        for i = 1, #sorted do
            local row = self.rows[i]
            row.classText:SetWidth(classW - row.classInset)
            row.timeText:SetWidth(timeW)
            local h = math.max(row.classText:GetStringHeight() or 12, row.timeText:GetStringHeight() or 12, 14) + gap
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, -y)
            row:SetHeight(h)
            y = y + h
        end
        scrollContent:SetHeight(math.max(1, y))
        self.totalText:SetText(TOTAL .. ": " .. ns.UI.FormatPlaytimeCompact(accountTotal))
        local footer = (self.totalText:GetStringHeight() or 16) + pad * 3
        local titleH = OneWoW_GUI.Constants.GUI.TITLEBAR_HEIGHT
        local maxH = (UIParent:GetHeight() or 0) - 48
        local want = titleH + y + footer + pad * 2
        if want < titleH + 96 then
            want = titleH + 96
        end
        if maxH > titleH and want > maxH then
            want = maxH
        end
        self.frame:SetHeight(want)
    end

    playtimeDialog = dialog
    return dialog
end

function ns.UI.ShowPlaytimeDialog()
    if not OneWoW_AltTracker_Character_API then
        return
    end
    local dialog = EnsurePlaytimeDialog()
    if dialog.frame:IsShown() then
        dialog.frame:Hide()
        return
    end
    dialog:Refresh()
    dialog.frame:Show()
end

function ns.UI.RefreshSummaryStats(summaryTab)
    if not summaryTab or not summaryTab.statBoxes then return end
    if not OneWoW_AltTracker_Character_API then
        return
    end

    local stats = {
        attention = nil,
        characters = 0,
        totalGold = 0,
        walletGold = 0,
        transitGold = 0,
        factions = {Alliance = 0, Horde = 0},
        rested = 0,
        playtime = 0,
        mounts = 0,
        pets = 0,
        professions = 0,
        achievements = 0
    }

    local allChars = {}
    for charKey, charData in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
        table.insert(allChars, {
            key = charKey,
            data = charData
        })
    end
    stats.characters = #allChars

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local charData = charInfo.data

        local wallet = charData.money or 0
        local transit = GetInTransitGold(charKey)
        stats.walletGold = stats.walletGold + wallet
        stats.transitGold = stats.transitGold + transit
        stats.totalGold = stats.totalGold + wallet + transit

        if charData.faction then
            if charData.faction == "Alliance" then
                stats.factions.Alliance = stats.factions.Alliance + 1
            elseif charData.faction == "Horde" then
                stats.factions.Horde = stats.factions.Horde + 1
            end
        end

        if charData.xp and charData.xp.maxXP and charData.xp.maxXP > 0 then
            local estRested = ns.AltTrackerFormatters:EstimateRestedXP(charData, charKey)
            if estRested > 0 then
                stats.rested = stats.rested + 1
            end
        elseif charData.xp and charData.xp.restedXP and charData.xp.restedXP > 0 then
            stats.rested = stats.rested + 1
        end

        if charData.playTime and charData.playTime.total then
            stats.playtime = stats.playtime + charData.playTime.total
        end
    end

    local mountShown, mountAll = MountCounts()
    stats.mounts = mountShown
    stats.mountsAll = mountAll
    stats.pets = OwnedPetCount()

    if OneWoW_AltTracker_Collections_API then
        for _, collData in pairs(OneWoW_AltTracker_Collections_API.GetAllCharacters()) do
            if collData.achievements and collData.achievements.totalPoints then
                stats.achievements = math.max(stats.achievements, collData.achievements.totalPoints)
            end
        end
    end

    if OneWoW_AltTracker_Professions_API then
        local uniquePrimaryProfs = {}
        for _, profData in pairs(OneWoW_AltTracker_Professions_API.GetAllCharacters()) do
            local profs = profData.professions
            if profs then
                if profs.Primary1 and profs.Primary1.name then
                    uniquePrimaryProfs[profs.Primary1.name] = true
                end
                if profs.Primary2 and profs.Primary2.name then
                    uniquePrimaryProfs[profs.Primary2.name] = true
                end
            end
        end
        for _ in pairs(uniquePrimaryProfs) do
            stats.professions = stats.professions + 1
        end
    end

    local statBoxes = summaryTab.statBoxes
    if statBoxes then
        if statBoxes[1] then statBoxes[1].value:SetText(stats.attention or "-") end
        if statBoxes[2] then statBoxes[2].value:SetText(tostring(stats.characters)) end
        if statBoxes[3] then
            statBoxes[3].value:SetText(OneWoW.Format.FormatGold(stats.totalGold, nil, 10))
            statBoxes[3].fillTooltip = function(tip)
                local warbandGold = 0
                if OneWoW_AltTracker_Storage_API then
                    warbandGold = OneWoW_AltTracker_Storage_API.GetWarbandBankGold() or 0
                end
                local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                tip:SetText(L["GOLD_TOTAL"], pr, pg, pb)
                tip:AddDoubleLine(L["TT_GOLD_CHARS_LABEL"], FormatGoldAmount(stats.walletGold), sr, sg, sb, pr, pg, pb)
                tip:AddDoubleLine(L["TT_GOLD_WARBAND_LABEL"], FormatGoldAmount(warbandGold), sr, sg, sb, pr, pg, pb)
                tip:AddDoubleLine(L["TT_GOLD_IN_TRANSIT_LABEL"], FormatGoldAmount(stats.transitGold), sr, sg, sb, pr, pg, pb)
                tip:AddLine(" ")
                tip:AddDoubleLine(L["GOLD_TOTAL"], FormatGoldAmount(stats.totalGold + warbandGold), sr, sg, sb, pr, pg, pb)
            end
        end
        if statBoxes[4] then
            local allianceTexture = ns.AltTrackerFormatters:GetFactionTexture("Alliance", 14)
            local hordeTexture = ns.AltTrackerFormatters:GetFactionTexture("Horde", 14)
            statBoxes[4].value:SetText(stats.factions.Alliance .. allianceTexture .. " - " .. hordeTexture .. stats.factions.Horde)
        end
        if statBoxes[5] then statBoxes[5].value:SetText(tostring(stats.rested)) end
        if statBoxes[6] then
            statBoxes[6].value:SetText(ns.UI.FormatPlaytimeCompact(stats.playtime))
        end
        if statBoxes[7] then
            statBoxes[7].value:SetText(string.format("%d(%d)", stats.mountsAll, stats.mounts))
            statBoxes[7].fillTooltip = function(tip)
                local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                local ar, ag, ab = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
                tip:SetText(MOUNTS, pr, pg, pb)
                tip:AddDoubleLine(L["TT_MOUNTS_ALL"], tostring(stats.mountsAll), sr, sg, sb, pr, pg, pb)
                tip:AddDoubleLine(L["TT_MOUNTS_JOURNAL"], tostring(stats.mounts), sr, sg, sb, pr, pg, pb)
                tip:AddLine(" ")
                tip:AddLine(L["TT_CLICK_OPEN"], ar, ag, ab, true)
            end
        end
        if statBoxes[8] then statBoxes[8].value:SetText(tostring(stats.pets)) end
        if statBoxes[9] then
            local primaryTotal = #ns.ProfessionData.PRIMARY_PROFESSIONS
            statBoxes[9].value:SetText(stats.professions .. "/" .. primaryTotal)
        end
        if statBoxes[10] then statBoxes[10].value:SetText(tostring(stats.achievements)) end
    end
end
