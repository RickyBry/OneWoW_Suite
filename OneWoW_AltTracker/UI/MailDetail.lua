-- ============================================================================
-- OneWoW_AltTracker/UI/MailDetail.lua
--   All roster mail icons and the shared detail dialog follow Storage's
--   mail summary. Shipments are separate from the received inbox.
-- ============================================================================
local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.UI = ns.UI or {}

local ROW_HEIGHT = 30
local DIALOG_WIDTH = 660
local DIALOG_HEIGHT = 480
local TEXT_INSET = 12
local COLUMN_GAP = 8
local COLUMNS = {
    { key = "sender", label = "MAIL_DETAIL_COL_SENDER", fraction = 0.22 },
    { key = "subject", label = "MAIL_DETAIL_COL_SUBJECT", fraction = 0.32 },
    { key = "contents", label = "MAIL_DETAIL_COL_CONTENTS", fraction = 0.28 },
    { key = "expires", label = "TT_COL_EXPIRES", fraction = 0.18 },
}

local dialogResult -- single reused dialog instance
local rowPool = {}
local rowCount = 0
local openMailDetailCharKey
local mailDetailRefreshPending = false

local function OnStorageChanged(info)
    if info and info.scope and info.scope ~= "mail" then
        return
    end
    local charKey = info and info.charKey
    ns.UI.RefreshMailIcons(charKey)
    if not openMailDetailCharKey or mailDetailRefreshPending or (charKey and charKey ~= openMailDetailCharKey) then
        return
    end
    mailDetailRefreshPending = true
    C_Timer.After(0.3, function()
        mailDetailRefreshPending = false
        if openMailDetailCharKey and dialogResult.frame:IsShown() then
            ns.UI.ShowMailDetail(openMailDetailCharKey)
        end
    end)
end

local function ExpiryColorKey(seconds)
    if not seconds then return "TEXT_MUTED" end
    local daysFloat = seconds / 86400
    if daysFloat < 1 then
        return "TEXT_FEATURES_DISABLED"
    end
    if daysFloat < 5 then
        return "TEXT_WARNING"
    end
    return "TEXT_FEATURES_ENABLED"
end

local loadingItems = {}

-- Saved links retain the exact item name even before the client cache is warm.
local function AttachmentName(item, onLoaded)
    local name = item.itemLink and item.itemLink:match("%[([^%]]+)%]")
    if name then return name end
    name = item.itemName or item.name
    if name and name ~= "" then return name end
    local id = item.itemID
    if not id then return "?" end
    name = C_Item.GetItemNameByID(id) or C_Item.GetItemInfo(id)
    if name and name ~= "" then return name end
    if onLoaded and not loadingItems[id] then
        loadingItems[id] = { [onLoaded] = true }
        Item:CreateFromItemID(id):ContinueOnItemLoad(function()
            local callbacks = loadingItems[id]
            loadingItems[id] = nil
            if C_Item.GetItemNameByID(id) then
                for callback in pairs(callbacks) do callback() end
            end
        end)
    elseif onLoaded then
        loadingItems[id][onLoaded] = true
    end
    return string.format(L["AB_ITEM_ID"], id)
end

local function ContentsLabel(mail, separator, onLoaded)
    local parts = {}
    if mail.CODAmount and mail.CODAmount > 0 then
        tinsert(parts, string.format(L["MAIL_DETAIL_COD_PREFIX"], OneWoW.Format.FormatGold(mail.CODAmount)))
    elseif mail.money and mail.money > 0 then
        tinsert(parts, string.format(L["MAIL_DETAIL_GOLD_PREFIX"], OneWoW.Format.FormatGold(mail.money)))
    end
    if mail.items then
        local slots = {}
        for slot in pairs(mail.items) do tinsert(slots, slot) end
        sort(slots)
        for _, slot in ipairs(slots) do
            local item = mail.items[slot]
            tinsert(parts, string.format("%s x%d", AttachmentName(item, onLoaded), item.count or 1))
        end
    end
    return table.concat(parts, separator)
end

--- Compact preview for a single envelope. Account-wide cards also identify its recipient.
---@param mail table
---@param recipient string|nil
---@param onLoaded function|nil
---@return string
function ns.UI.MailPreview(mail, recipient, onLoaded)
    local sender = L["MAIL_DETAIL_COL_SENDER"] .. ": " .. (mail.sender or "?")
    if recipient then sender = recipient .. " - " .. sender end
    local contents = ContentsLabel(mail, ", ", onLoaded or OnStorageChanged)
    if contents == "" then contents = mail.subject or "" end
    if contents == "" then return sender end
    return sender .. " - " .. contents
end

local function AcquireRow()
    rowCount = rowCount + 1
    local row = rowPool[rowCount]
    if not row then
        row = OneWoW_GUI:CreateDataRow(dialogResult.scrollContent, { rowHeight = ROW_HEIGHT, expandable = false })
        for _, col in ipairs(COLUMNS) do
            local fs = OneWoW_GUI:CreateFS(row, 12)
            fs:SetJustifyH(col.key == "expires" and "RIGHT" or "LEFT")
            fs:SetWordWrap(true)
            fs:SetNonSpaceWrap(true)
            row[col.key] = fs
        end
        rowPool[rowCount] = row
    end
    row:Show()
    return row
end

local function LayoutText(fs, width, offset)
    if not fs:GetText() or fs:GetText() == "" then return offset end
    local content = dialogResult.scrollContent
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", content, "TOPLEFT", TEXT_INSET, -offset)
    fs:SetPoint("TOPRIGHT", content, "TOPRIGHT", -TEXT_INSET, -offset)
    fs:SetWidth(width - 2 * TEXT_INSET)
    return offset + math.ceil(fs:GetStringHeight()) + TEXT_INSET
end

-- The scroll frame owns the child anchors and width. Measure only its contents.
local function Relayout()
    local content = dialogResult.scrollContent
    local width = content:GetWidth()
    local available = width - (#COLUMNS + 1) * COLUMN_GAP
    if available <= 0 then return end
    local offset = LayoutText(dialogResult._subtitle, width, TEXT_INSET)
    offset = LayoutText(dialogResult._message, width, offset)
    for i = 1, rowCount do
        local row = rowPool[i]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -offset)
        row:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -offset)
        local x, height = COLUMN_GAP, ROW_HEIGHT
        for _, col in ipairs(COLUMNS) do
            local fs = row[col.key]
            local w = math.floor(available * col.fraction)
            fs:ClearAllPoints()
            fs:SetPoint("LEFT", row, "LEFT", x, 0)
            fs:SetWidth(w)
            height = math.max(height, math.ceil(fs:GetStringHeight()) + COLUMN_GAP)
            x = x + w + COLUMN_GAP
        end
        row:SetHeight(height)
        offset = offset + height + 1
    end
    content:SetHeight(offset)
end

local function CreateStatusText(parent, size, justify)
    local fs = OneWoW_GUI:CreateFS(parent, size)
    fs:SetJustifyH(justify)
    fs:SetWordWrap(true)
    fs:SetNonSpaceWrap(true)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

local function SetStatus(dialog, summary)
    local status = summary and summary.status or "unknown"
    local age = summary and summary.lastScan and ns.UI.FormatMailDuration(time() - summary.lastScan)
    local subtitle = age and string.format(L["TT_MAIL_LAST_SCAN"], age) or ""
    local message = ""
    if status == "waiting" then
        local oldest = summary.oldestExpirySeconds and ns.UI.FormatMailDuration(summary.oldestExpirySeconds)
        if oldest and age then
            subtitle = string.format(L["MAIL_DETAIL_SUBTITLE"], summary.count, oldest, age)
        else
            local parts = { string.format(L["TT_MAIL_COUNT"], summary.count) }
            if oldest then tinsert(parts, string.format(L["TT_MAIL_OLDEST"], oldest)) end
            if age then tinsert(parts, subtitle) end
            subtitle = table.concat(parts, "  ")
        end
    elseif status == "new" then
        message = L["TT_MAIL_NEW_UNSCANNED"]
    elseif status == "empty" then
        message = L["TT_MAIL_NONE"]
    elseif status == "unknown" then
        message = L["MAIL_DETAIL_NEVER_SCANNED"]
    end
    if summary and summary.inTransitCount > 0 then
        local transit = L["MAIL_DETAIL_IN_TRANSIT"] .. ": " .. summary.inTransitCount
        message = message == "" and transit or message .. "\n" .. transit
    end
    dialog._subtitle:SetText(subtitle)
    dialog._message:SetText(message)
end

local function EnsureDialog()
    if dialogResult then return dialogResult end

    dialogResult = OneWoW_GUI:CreateDialog({
        name = "OneWoW_AltTrackerMailDetailDialog",
        title = L["MAIL_DETAIL_TITLE"]:gsub("%%s", ""),
        width = DIALOG_WIDTH,
        height = DIALOG_HEIGHT,
        showScrollFrame = true,
        relayout = Relayout,
        escClose = true,
        buttons = {
            { text = CLOSE, onClick = function(dialog) dialog:Hide() end },
        },
    })

    dialogResult.frame:HookScript("OnHide", function()
        openMailDetailCharKey = nil
    end)

    dialogResult._subtitle = CreateStatusText(dialogResult.scrollContent, 12, "LEFT")
    dialogResult._message = CreateStatusText(dialogResult.scrollContent, 13, "CENTER")
    dialogResult.scrollFrame:HookScript("OnSizeChanged", Relayout)

    return dialogResult
end

local function FillRow(mail, remaining, inTransit)
    local row = AcquireRow()
    local color = inTransit and "TEXT_ACCENT" or "TEXT_PRIMARY"
    local sender = mail.sender or "?"
    if mail.wasReturned then sender = sender .. L["MAIL_DETAIL_RETURNED_FLAG"] end
    row.sender:SetText(sender)
    row.subject:SetText(mail.subject or "")
    local contents = ContentsLabel(mail, "\n", OnStorageChanged)
    row.contents:SetText(contents ~= "" and contents or "-")
    row.expires:SetText(inTransit and L["MAIL_DETAIL_IN_TRANSIT"] or (remaining and ns.UI.FormatMailDuration(remaining) or "-"))
    OneWoW_GUI:BindThemeColor(row.sender, "text", color)
    OneWoW_GUI:BindThemeColor(row.subject, "text", color)
    OneWoW_GUI:BindThemeColor(row.contents, "text", "TEXT_SECONDARY")
    OneWoW_GUI:BindThemeColor(row.expires, "text", inTransit and "TEXT_ACCENT" or ExpiryColorKey(remaining))
end

--- Show the character's current inbox and any shipments still in transit.
---@param charKey string
function ns.UI.ShowMailDetail(charKey)
    if not charKey then return end
    local dialog = EnsureDialog()
    local resetScroll = openMailDetailCharKey ~= charKey
    openMailDetailCharKey = charKey

    local charData = OneWoW_AltTracker_Character_API
        and OneWoW_AltTracker_Character_API.GetCharacterData(charKey)
    local charName = (charData and charData.name) or charKey
    dialog.titleBar._titleText:SetText(string.format(L["MAIL_DETAIL_TITLE"], charName))

    local summary = ns.UI.GetMailSummaryForChar(charKey)
    SetStatus(dialog, summary)
    local previousCount = rowCount
    rowCount = 0
    if summary and (summary.count > 0 or summary.inTransitCount > 0) then
        local header = AcquireRow()
        for _, col in ipairs(COLUMNS) do
            header[col.key]:SetText(L[col.label])
            OneWoW_GUI:BindThemeColor(header[col.key], "text", "TEXT_ACCENT")
        end
        for i = summary.inTransitCount, 1, -1 do
            FillRow(summary.inTransit[i], nil, true)
        end
        local ids = {}
        for id in pairs(summary.mails) do tinsert(ids, id) end
        local remaining = summary.remainingSeconds
        sort(ids, function(a, b)
            return (remaining[a] or math.huge) < (remaining[b] or math.huge)
        end)
        for _, id in ipairs(ids) do
            FillRow(summary.mails[id], remaining[id], false)
        end
    end
    for i = rowCount + 1, previousCount do rowPool[i]:Hide() end
    dialog.frame:Show()
    Relayout()
    if resetScroll or rowCount == 0 then dialog.scrollFrame:SetVerticalScroll(0) end
end

-- Register before any roster tabs build, even if nobody opens the dialog.
local subscribed = false
OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Storage", function()
    if subscribed then return end
    subscribed = true
    OneWoW_AltTracker_Storage_API.RegisterStorageChanged(OnStorageChanged)
    OnStorageChanged()
end)
