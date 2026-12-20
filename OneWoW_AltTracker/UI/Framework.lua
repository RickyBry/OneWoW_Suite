-- ============================================================================
-- OneWoW_AltTracker/UI/Framework.lua
-- INTERNAL BRIDGE ONLY - Do NOT add UI creation code here.
-- All shared UI functions belong in the OneWoW_GUI toolkit (OneWoW/GUI/).
-- This file only maps toolkit calls into the local ns.UI namespace.
-- If you need a new UI function, add it to OneWoW/GUI/OneWoW_GUI.lua first,
-- then add a thin wrapper here.
-- ============================================================================
local _, ns = ...

ns.UI = ns.UI or {}

local OneWoW_GUI = OneWoW_GUI

function ns.UI.CreateSearchBox(parent, options)
    return OneWoW_GUI:CreateEditBox(parent, options)
end

function ns.UI.ClearFrame(frame)
    return OneWoW_GUI:ClearFrame(frame)
end

function ns.UI.CreateDialog(config)
    return OneWoW_GUI:CreateDialog(config)
end

function ns.UI.CreateConfirmDialog(config)
    return OneWoW_GUI:CreateConfirmDialog(config)
end

function ns.UI.CreateFilterBar(parent, config)
    return OneWoW_GUI:CreateFilterBar(parent, config)
end

-- Weak-keyed registry of all visible mail icon cells, keyed by the cell frame
-- itself. Values are the charKey the cell belongs to. Weak keys let orphaned
-- cells (from rebuilt tabs) be garbage collected automatically.
ns.UI.mailIconCells = ns.UI.mailIconCells or setmetatable({}, { __mode = "k" })

--- Storage owns expiry, inbox state and shipments, including before the first scan.
---@param charKey string
---@return table|nil
function ns.UI.GetMailSummaryForChar(charKey)
    if not charKey then return nil end
    local api = OneWoW_AltTracker_Storage_API
    if api then
        return api.GetMailSummary(charKey)
    end
    return nil
end

local function MailCellColor(summary)
    if not summary or not summary.hasAnyMail then return "TEXT_MUTED" end
    if summary.inTransitCount > 0 then
        return summary.status == "transit" and "TEXT_ACCENT" or "TEXT_WARNING"
    end
    return "TEXT_FEATURES_ENABLED"
end

--- Shared by the mail tooltip and detail dialog for both scan age and expiry.
---@param seconds number
---@return string
function ns.UI.FormatMailDuration(seconds)
    if seconds < 60 then return ns.L["FMT_LESS_THAN_MINUTE"] end
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    if days > 0 then
        return string.format("%d%s %d%s", days, ns.L["FMT_DAY_SHORT"], hours, ns.L["FMT_HOUR_SHORT"])
    elseif hours > 0 then
        return string.format("%d%s %d%s", hours, ns.L["FMT_HOUR_SHORT"], minutes, ns.L["FMT_MINUTE_SHORT"])
    end
    return string.format("%d%s", minutes, ns.L["FMT_MINUTE_SHORT"])
end

local function AddMailLine(text, colorKey)
    local r, g, b = OneWoW_GUI:GetThemeColor(colorKey)
    GameTooltip:AddLine(text, r, g, b, true)
end

--- Show inbox status and any shipments separately for every roster mail column.
---@param anchor Frame
---@param charKey string
function ns.UI.ShowMailTooltip(anchor, charKey)
    if not anchor or not charKey then return end
    GameTooltip:SetOwner(anchor, "ANCHOR_RIGHT")

    local charData = OneWoW_AltTracker_Character_API
        and OneWoW_AltTracker_Character_API.GetCharacterData(charKey)
    local title = (charData and charData.name) or charKey
    local classColor = charData and charData.class and RAID_CLASS_COLORS[charData.class]
    if classColor then
        GameTooltip:SetText(title, classColor.r, classColor.g, classColor.b)
    else
        GameTooltip:SetText(title, 1, 1, 1)
    end

    local summary = ns.UI.GetMailSummaryForChar(charKey)
    local status = summary and summary.status or "unknown"
    if status == "waiting" then
        AddMailLine(string.format(ns.L["TT_MAIL_COUNT"], summary.count), "TEXT_PRIMARY")
        if summary.oldestExpirySeconds then
            local days = summary.oldestExpirySeconds / 86400
            local color = days < 1 and "TEXT_FEATURES_DISABLED" or days < 5 and "TEXT_WARNING" or "TEXT_FEATURES_ENABLED"
            AddMailLine(string.format(ns.L["TT_MAIL_OLDEST"], ns.UI.FormatMailDuration(summary.oldestExpirySeconds)), color)
        end
        if summary.hasCOD then
            AddMailLine(ns.L["TT_MAIL_HAS_COD"], "TEXT_WARNING")
        end
        if summary.hasReturned then
            AddMailLine(ns.L["TT_MAIL_HAS_RETURNED"], "TEXT_WARNING")
        end
    elseif status == "new" then
        AddMailLine(ns.L["TT_MAIL_NEW_UNSCANNED"], "TEXT_WARNING")
    elseif status == "empty" then
        AddMailLine(ns.L["TT_MAIL_NONE"], "TEXT_SECONDARY")
    elseif status == "unknown" then
        AddMailLine(ns.L["TT_MAIL_NEVER_SCANNED"], "TEXT_SECONDARY")
    end

    if summary and summary.inTransitCount > 0 then
        AddMailLine(ns.L["MAIL_DETAIL_IN_TRANSIT"] .. ": " .. summary.inTransitCount, "TEXT_ACCENT")
        for i = summary.inTransitCount, math.max(1, summary.inTransitCount - 2), -1 do
            AddMailLine(ns.UI.MailPreview(summary.inTransit[i]), "TEXT_PRIMARY")
        end
        if summary.inTransitCount > 3 then AddMailLine("...", "TEXT_MUTED") end
    end
    if summary and summary.lastScan then
        AddMailLine(string.format(ns.L["TT_MAIL_LAST_SCAN"], ns.UI.FormatMailDuration(time() - summary.lastScan)), "TEXT_MUTED")
    end
    if summary and (summary.count > 0 or summary.inTransitCount > 0) then
        GameTooltip:AddLine(" ")
        AddMailLine(ns.L["TT_MAIL_CLICK_HINT"], "TEXT_ACCENT")
    end
    GameTooltip:Show()
end

function ns.UI.RegisterMailIconCell(cell, charKey)
    if not cell or not charKey then return end
    ns.UI.mailIconCells[cell] = charKey
    OneWoW_GUI:BindThemeColor(cell.icon, "vertex", MailCellColor(ns.UI.GetMailSummaryForChar(charKey)))

    cell:EnableMouse(true)
    cell:SetScript("OnEnter", function(self)
        ns.UI.ShowMailTooltip(self, charKey)
    end)
    cell:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    cell:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then
            ns.UI.ShowMailDetail(charKey)
        end
    end)
end

--- Refresh registered cells in place without rebuilding their roster rows.
---@param changedCharKey string|nil
function ns.UI.RefreshMailIcons(changedCharKey)
    local states = {}
    for cell, charKey in pairs(ns.UI.mailIconCells) do
        if not changedCharKey or changedCharKey == charKey then
            if states[charKey] == nil then
                states[charKey] = MailCellColor(ns.UI.GetMailSummaryForChar(charKey))
            end
            OneWoW_GUI:BindThemeColor(cell.icon, "vertex", states[charKey])
            if GameTooltip:IsOwned(cell) then
                ns.UI.ShowMailTooltip(cell, charKey)
            end
        end
    end
end

--- True when this flavor is in games. Omitted games means every shipped game.
---@param games string[]|nil
---@return boolean
function ns.UI.RunsOn(games)
    if type(games) ~= "table" then
        return true
    end
    local flavor = ns.Flavor
    for i = 1, #games do
        if games[i] == flavor then
            return true
        end
    end
    return false
end

--- Column headers for this game. A column with no games list stays.
---@param columns table
---@return table
function ns.UI.ColumnsForFlavor(columns)
    local out = {}
    for i = 1, #columns do
        local col = columns[i]
        if ns.UI.RunsOn(col.games) then
            out[#out + 1] = col
        end
    end
    return out
end

--- "N character(s) tracked". The locale string takes the count and an s or empty.
---@param count number
---@return string
function ns.UI.CharactersTrackedText(count)
    local n = count or 0
    local key = (n == 1) and "CHARACTERS_TRACKED_ONE" or "CHARACTERS_TRACKED"
    return string.format(ns.L[key], n)
end

function ns.UI.GetSortedCharacters(getSortValue, sortColumn, sortAscending)
    if not OneWoW_AltTracker_Character_API then return {} end
    local allChars = {}
    for charKey, charData in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
        allChars[#allChars + 1] = { key = charKey, data = charData }
    end
    if #allChars == 0 then return allChars end
    -- Missing stays on. Only an explicit false sorts the logged-in character with the column.
    local pinCurrent = ns.db.global.altTrackerSettings.pinCurrentCharacter ~= false
    local currentCharKey = pinCurrent and OneWoW_GUI:GetCharacterKey() or nil
    table.sort(allChars, function(a, b)
        local aFav = ns.IsFavoriteChar(a.key)
        local bFav = ns.IsFavoriteChar(b.key)
        if aFav and not bFav then return true end
        if bFav and not aFav then return false end
        if pinCurrent then
            local aIsCurrent = (a.key == currentCharKey)
            local bIsCurrent = (b.key == currentCharKey)
            if aIsCurrent and not bIsCurrent then return true end
            if bIsCurrent and not aIsCurrent then return false end
        end
        if sortColumn and getSortValue then
            local aVal = getSortValue(a.key, a.data, sortColumn)
            local bVal = getSortValue(b.key, b.data, sortColumn)
            if aVal ~= nil and bVal ~= nil then
                if sortAscending then return aVal < bVal else return aVal > bVal end
            end
        end
        return (a.data.name or "") < (b.data.name or "")
    end)
    return allChars
end

function ns.IsFavoriteChar(charKey)
    return ns.db.global.favorites[charKey] == true
end

function ns.SetFavoriteChar(charKey, value)
    ns.db.global.favorites[charKey] = value and true or nil
end

function ns.IsFavoriteBarSet(setName)
    if not setName then return false end
    return ns.db.global.favoriteBarSets[setName] == true
end

function ns.SetFavoriteBarSet(setName, value)
    if not setName then return end
    ns.db.global.favoriteBarSets[setName] = value and true or nil
end

function ns.IsFavoriteItem(itemID)
    if not itemID then return false end
    return ns.db.global.favoriteItems[tostring(itemID)] == true
end

function ns.SetFavoriteItem(itemID, value)
    if not itemID then return end
    local k = tostring(itemID)
    ns.db.global.favoriteItems[k] = value and true or nil
end

function ns.UI.RegisterRosterTabFrame(tabName, frame)
    local addon = OneWoW_AltTracker
    if not addon or not tabName or not frame then return end
    addon.rosterTabFrames = addon.rosterTabFrames or {}
    addon.rosterTabFrames[tabName] = frame
end

local function GetRosterTabFrames()
    local addon = OneWoW_AltTracker
    return addon and addon.rosterTabFrames
end

function ns.UI.RefreshMoneyDisplayTabs()
    local t = GetRosterTabFrames()
    if not t then return end
    if ns.UI.RefreshSummaryTab and t.summary then
        ns.UI.RefreshSummaryTab(t.summary)
    end
    if ns.UI.RefreshFinancialsTab and t.financials then
        ns.UI.RefreshFinancialsTab(t.financials)
    end
    if ns.UI.RefreshItemsTab and t.items then
        ns.UI.RefreshItemsTab(t.items)
    end
    if ns.UI.RefreshAuctionsTab and t.auctions then
        ns.UI.RefreshAuctionsTab(t.auctions)
        if ns.UI.RefreshAuctionsStats then
            ns.UI.RefreshAuctionsStats(t.auctions)
        end
    end
end

function ns.UI.RefreshAllFavoriteRosters()
    local t = GetRosterTabFrames()
    if not t then return end
    if ns.UI.RefreshSummaryTab and t.summary then
        ns.UI.RefreshSummaryTab(t.summary)
    end
    if t.progress and t.progress.subTabFrames then
        for _, key in ipairs({ "mythicplus", "raids", "weekly", "currencies" }) do
            local f = t.progress.subTabFrames[key]
            if f and f.refreshFunc then
                f.refreshFunc(f)
            end
        end
        if ns.UI.RefreshProgressStats and t.progress then
            ns.UI.RefreshProgressStats(t.progress)
        end
    end
    if ns.UI.RefreshEquipmentTab and t.equipment then
        ns.UI.RefreshEquipmentTab(t.equipment)
    end
    if ns.UI.RefreshProfessionsTab and t.professions then
        ns.UI.RefreshProfessionsTab(t.professions)
    end
    if ns.UI.RefreshLockoutsTab and t.lockouts then
        ns.UI.RefreshLockoutsTab(t.lockouts)
    end
end

function ns.UI.ResizeOverviewPanels()
    local t = GetRosterTabFrames()
    if not t then return end
    for _, tabFrame in pairs(t) do
        local panel = tabFrame.overviewPanel
        if panel and panel._relayout then
            panel._relayout()
        end
    end
end

function ns.UI.CreateFavoriteStarButton(charRow, charKey)
    local L = ns.L
    local starBtn = OneWoW_GUI:CreateFavoriteToggleButton(charRow, {
        iconSize = 14,
        hitWidth = 30,
        hitHeight = 32,
        favorite = ns.IsFavoriteChar(charKey),
        tooltipTitle = L["TT_COL_STAR"],
        tooltipText = L["TT_COL_STAR_DESC"],
        onClick = function(_, isFavorite)
            ns.SetFavoriteChar(charKey, isFavorite)
            if ns.UI.RefreshAllFavoriteRosters then
                ns.UI.RefreshAllFavoriteRosters()
            end
        end,
    })
    starBtn:SetFrameLevel((charRow:GetFrameLevel() or 0) + 10)
    return starBtn
end
