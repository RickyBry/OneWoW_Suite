local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.Inbox = {}
local Inbox = ns.Inbox

local panel
local scrollChild
local rowPool = {}
local statusMail
local statusGold
local statusItems
local syncActions
local expandedRow -- exclusive accordion
local expandRestoreKey -- survive Blizzard CheckInbox / MAIL_INBOX_UPDATE rebuilds

local ROW_H = ns.Constants.GUI.ROW_HEIGHT
local ROW_GAP = 2
local ROW_ICON_SIZE = 28
local LETTER_ICON = "Interface\\Icons\\INV_Letter_02"
local DETAIL_PAD = 8
local ATTACH_SIZE = 32
local ATTACH_GAP = 4
local MAX_RECV = ATTACHMENTS_MAX_RECEIVE or 16

local function ScrollGutter()
    return ns.Constants.GUI.SCROLLBAR_CONTENT_GUTTER
end

local function MailKey(sender, subject, money, attachments, CODAmount)
    return table.concat({
        tostring(sender or ""),
        tostring(subject or ""),
        tostring(money or 0),
        tostring(attachments or 0),
        tostring(CODAmount or 0),
    }, "\0")
end

local COLLECT_BY = {
    { id = "sold", labelKey = "FILTER_SOLD", tipKey = "TT_FILTER_SOLD" },
    { id = "bought", labelKey = "FILTER_BOUGHT", tipKey = "TT_FILTER_BOUGHT" },
    { id = "canceled", labelKey = "FILTER_CANCELED", tipKey = "TT_FILTER_CANCELED" },
    { id = "expired", labelKey = "FILTER_EXPIRED", tipKey = "TT_FILTER_EXPIRED" },
    { id = "other", labelKey = "FILTER_OTHER", tipKey = "TT_FILTER_OTHER" },
}

local function StartCollect(id)
    ns.Collect:Start(id, ns.Shell:GetSelected())
end

local function FormatCount(n, oneKey, manyKey)
    if n == 1 then
        return string.format(L[oneKey], n)
    end
    return string.format(L[manyKey], n)
end

-- Compact inbox expiry. Color threshold mirrors Blizzard InboxFrame_Update
-- (.wow_docs_retail/mail/MailFrame.lua ~254-257): >= 1 day green, else red.
---@param daysLeft number|nil fractional days from GetInboxHeaderInfo
---@return string text
---@return boolean urgent true when under one day
local function FormatDaysLeft(daysLeft)
    daysLeft = tonumber(daysLeft) or 0
    if daysLeft >= 1 then
        return string.format("%dd", math.floor(daysLeft)), false
    end
    local secs = math.max(0, math.floor(daysLeft * 24 * 60 * 60))
    local h = math.floor(secs / 3600)
    local m = math.floor((secs % 3600) / 60)
    if h > 0 and m > 0 then
        return string.format("%dh%dm", h, m), true
    elseif h > 0 then
        return string.format("%dh", h), true
    end
    return string.format("%dm", math.max(1, m)), true
end

---@param row table
---@param index number
---@param daysLeft number|nil
local function SetRowExpire(row, index, daysLeft)
    local text, urgent = FormatDaysLeft(daysLeft)
    row.expire:SetText(text)
    -- Blizzard MailFrame.lua ~254-257: GREEN_FONT_COLOR vs RED_FONT_COLOR.
    if urgent then
        row.expire:SetTextColor(RED_FONT_COLOR:GetRGB())
    else
        row.expire:SetTextColor(GREEN_FONT_COLOR:GetRGB())
    end
    row.expireHit.mailIndex = index
end

--- Label + gold amount on one line (Blizzard *_COLON globals already include ":").
---@param label string
---@param copper number
---@return string
local function InvoiceMoneyLine(label, copper)
    return label .. " " .. OneWoW.Format.FormatGold(copper)
end

--- Full AH invoice text for the expand panel (Blizzard OpenMail parity).
---@param index number
---@return string|nil text
---@return string|nil invoiceType
local function BuildInvoiceText(index)
    local invoiceType, itemName, playerName, bid, _, deposit, consignment, _, etaHour, etaMin, count, commerceAuction =
        GetInboxInvoiceInfo(index)
    if not invoiceType then
        return nil, nil
    end

    bid = bid or 0
    deposit = deposit or 0
    consignment = consignment or 0
    count = count or 1

    if playerName == nil then
        playerName = (invoiceType == "buyer") and AUCTION_HOUSE_MAIL_MULTIPLE_SELLERS
            or AUCTION_HOUSE_MAIL_MULTIPLE_BUYERS
    end

    local multipleSale = count > 1
    local displayItem = itemName or ""
    if multipleSale and itemName then
        displayItem = string.format(AUCTION_MAIL_ITEM_STACK, itemName, count)
    end

    local lines = {}

    if invoiceType == "buyer" then
        tinsert(lines, ITEM_PURCHASED_COLON .. " " .. displayItem)
        if not commerceAuction then
            tinsert(lines, SOLD_BY_COLON .. " " .. playerName)
        end
        tinsert(lines, InvoiceMoneyLine(AMOUNT_PAID_COLON, bid))
    elseif invoiceType == "seller" then
        tinsert(lines, ITEM_SOLD_COLON .. " " .. displayItem)
        if not commerceAuction then
            tinsert(lines, PURCHASED_BY_COLON .. " " .. playerName)
        end
        local saleCopper = multipleSale and math.floor(bid / count) or bid
        local saleLine = InvoiceMoneyLine(SALE_PRICE_COLON, saleCopper)
        if multipleSale then
            saleLine = saleLine .. "  " .. string.format(AUCTION_HOUSE_MAIL_FORMAT_COUNT, count)
        end
        tinsert(lines, saleLine)
        tinsert(lines, InvoiceMoneyLine(DEPOSIT_COLON, deposit))
        tinsert(lines, RED_FONT_COLOR:WrapTextInColorCode(
            InvoiceMoneyLine(AUCTION_HOUSE_CUT_COLON, consignment)))
        tinsert(lines, InvoiceMoneyLine(AMOUNT_RECEIVED_COLON, bid + deposit - consignment))
    elseif invoiceType == "seller_temp_invoice" then
        tinsert(lines, ITEM_SOLD_COLON .. " " .. displayItem)
        if not commerceAuction then
            tinsert(lines, PURCHASED_BY_COLON .. " " .. playerName)
        end
        tinsert(lines, InvoiceMoneyLine(AUCTION_INVOICE_PENDING_FUNDS_COLON, bid + deposit - consignment))
        tinsert(lines, AUCTION_INVOICE_FUNDS_NOT_YET_SENT)
        if etaHour ~= nil and etaMin ~= nil then
            tinsert(lines, string.format(AUCTION_INVOICE_FUNDS_DELAY, GameTime_GetFormattedTime(etaHour, etaMin, true)))
        end
    else
        return nil, nil
    end

    return table.concat(lines, "\n"), invoiceType
end

--- Whether the expand control should be clickable (button always visible).
local function MailCanExpand(index, attachments, CODAmount)
    if (attachments or 0) > 1 then
        return true
    end
    if (CODAmount or 0) > 0 then
        return true
    end
    local invoiceType = GetInboxInvoiceInfo(index)
    if invoiceType then
        return true
    end
    local _, _, _, _, _, _, _, _, wasRead, _, _, canReply = GetInboxHeaderInfo(index)
    if canReply then
        return true
    end
    -- Already-read mail: safe to peek body without changing unread state further.
    if wasRead then
        local body = GetInboxText(index)
        if body and strtrim(body) ~= "" then
            return true
        end
    end
    -- Single attachment still gets a detail strip with a proper item tooltip.
    if (attachments or 0) == 1 then
        return true
    end
    return false
end

local function CollapseRow(row)
    if not row then
        return
    end
    row.isExpanded = false
    if row.expandIcon then
        row.expandIcon:SetAtlas("Gamepad_Rev_Plus_64")
    end
    if row.detail then
        row.detail:Hide()
    end
    if expandedRow == row then
        expandedRow = nil
    end
end

local function CaptureExpandKey()
    if expandedRow and expandedRow.mailKey then
        expandRestoreKey = expandedRow.mailKey
    end
end

local ExpandRow -- forward decl for RestoreExpandedRow

local function RestoreExpandedRow()
    if not expandRestoreKey then
        return
    end
    for _, row in ipairs(rowPool) do
        if row:IsShown() and row.mailKey == expandRestoreKey and row.canExpand then
            ExpandRow(row)
            return
        end
    end
    -- Mail gone (collected/deleted) — drop the restore target.
    expandRestoreKey = nil
end

-- Remeasure the displayed content without reopening a letter during a resize.
local function LayoutDetail(detail)
    local width = math.max(100, scrollChild:GetWidth() - 2 * DETAIL_PAD)
    local y = DETAIL_PAD
    if detail.moneyLine:IsShown() then
        detail.moneyLine:SetWidth(width)
        detail.moneyLine:SetText(detail.moneyLine:GetText())
        y = y + detail.moneyLine:GetStringHeight()
    end
    if detail.bodyScroll:IsShown() then
        if detail.moneyLine:IsShown() then y = y + 6 end
        detail.bodyScroll:ClearAllPoints()
        detail.bodyScroll:SetPoint("TOPLEFT", detail, "TOPLEFT", DETAIL_PAD, -y)
        detail.bodyScroll:SetPoint("TOPRIGHT", detail, "TOPRIGHT", -DETAIL_PAD, -y)
        detail.bodyText:SetWidth(math.max(100, width - ScrollGutter()))
        detail.bodyText:SetText(detail.bodyText:GetText())
        local bodyH = math.max(12, detail.bodyText:GetStringHeight())
        detail.bodyChild:SetHeight(bodyH)
        local viewH = math.min(96, math.max(36, bodyH + 4))
        detail.bodyScroll:SetHeight(viewH)
        y = y + viewH
    end
    if detail.attachRow:IsShown() then
        y = y + ATTACH_GAP * 2
        detail.attachRow:ClearAllPoints()
        detail.attachRow:SetPoint("TOPLEFT", detail, "TOPLEFT", DETAIL_PAD, -y)
        detail.attachRow:SetPoint("TOPRIGHT", detail, "TOPRIGHT", -DETAIL_PAD, -y)
        y = y + ATTACH_SIZE
    end
    detail:SetHeight(y + DETAIL_PAD)
end

local function RelayoutRows()
    if not scrollChild then
        return
    end
    local y = 0
    for _, row in ipairs(rowPool) do
        if row:IsShown() then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, -y)
            local height = math.max(ROW_H, 2 * math.max(row.sender:GetStringHeight(), row.subject:GetStringHeight()) + 6)
            row:SetHeight(height)
            row.expireHit:SetSize(math.max(44, row.expire:GetStringWidth() + 2), height)
            row.expandBtn:SetHeight(height)
            y = y + height
            if row.isExpanded and row.detail and row.detail:IsShown() then
                row.detail:ClearAllPoints()
                row.detail:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -ROW_GAP)
                row.detail:SetPoint("TOPRIGHT", row, "BOTTOMRIGHT", 0, -ROW_GAP)
                LayoutDetail(row.detail)
                y = y + ROW_GAP + row.detail:GetHeight()
            end
            y = y + ROW_GAP
        end
    end
    scrollChild:SetHeight(math.max(1, y))
end

local function EnsureDetail(row)
    if row.detail then
        return row.detail
    end
    local detail = OneWoW_GUI:CreateFrame(scrollChild, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    detail:Hide()

    detail.moneyLine = OneWoW_GUI:CreateFS(detail, 11)
    detail.moneyLine:SetPoint("TOPLEFT", detail, "TOPLEFT", DETAIL_PAD, -DETAIL_PAD)
    detail.moneyLine:SetJustifyH("LEFT")
    detail.moneyLine:SetJustifyV("TOP")
    detail.moneyLine:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(detail.moneyLine, "text", "TEXT_SECONDARY")

    detail.bodyScroll, detail.bodyChild = OneWoW_GUI:CreateScrollFrame(detail, {})
    detail.bodyScroll:ClearAllPoints()

    detail.bodyText = OneWoW_GUI:CreateFS(detail.bodyChild, 11)
    detail.bodyText:SetPoint("TOPLEFT", detail.bodyChild, "TOPLEFT", 0, 0)
    detail.bodyText:SetJustifyH("LEFT")
    detail.bodyText:SetJustifyV("TOP")
    detail.bodyText:SetWordWrap(true)

    detail.attachRow = OneWoW_GUI:CreateLayoutFrame(detail, { height = ATTACH_SIZE })
    detail.slots = {}

    for i = 1, MAX_RECV do
        local slot = OneWoW_GUI:CreateChromeButton(detail.attachRow, {
            width = ATTACH_SIZE,
            height = ATTACH_SIZE,
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        })
        slot:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
        slot:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
        slot:SetPoint("LEFT", detail.attachRow, "LEFT", (i - 1) * (ATTACH_SIZE + ATTACH_GAP), 0)
        slot:Hide()

        slot.icon = slot:CreateTexture(nil, "ARTWORK")
        slot.icon:SetPoint("TOPLEFT", 2, -2)
        slot.icon:SetPoint("BOTTOMRIGHT", -2, 2)
        slot.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        slot.count = OneWoW_GUI:CreateFS(slot, 11)
        slot.count:SetPoint("BOTTOMRIGHT", -1, 1)
        slot.count:SetJustifyH("RIGHT")
        slot.count:Hide()

        slot:SetScript("OnEnter", function(myself)
            if not myself.mailIndex or not myself.attachIndex then
                return
            end
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetInboxItem(myself.mailIndex, myself.attachIndex)
            GameTooltip:Show()
        end)
        slot:SetScript("OnLeave", GameTooltip_Hide)
        slot:SetScript("OnClick", function(myself)
            if myself.mailIndex and myself.attachIndex then
                TakeInboxItem(myself.mailIndex, myself.attachIndex)
                C_Timer.After(0.2, function()
                    if ns.Inbox and ns.Inbox.Refresh then
                        ns.Inbox:Refresh()
                    end
                end)
            end
        end)

        detail.slots[i] = slot
    end

    row.detail = detail
    return detail
end

local function PopulateDetail(row)
    local detail = EnsureDetail(row)
    local index = row.mailIndex
    local _, _, _, _, money, CODAmount = GetInboxHeaderInfo(index)
    money = money or 0
    CODAmount = CODAmount or 0

    local invoiceText = BuildInvoiceText(index)
    local parts = {}
    if invoiceText then
        tinsert(parts, invoiceText)
        -- Invoice already includes amount received / paid; skip generic Gold line.
    elseif money > 0 then
        tinsert(parts, string.format(L["INBOX_STAT_GOLD"], OneWoW.Format.FormatGold(money)))
    end
    if CODAmount > 0 then
        tinsert(parts, COD .. ": " .. OneWoW.Format.FormatGold(CODAmount))
    end

    detail.moneyLine:SetText(table.concat(parts, "\n"))
    detail.moneyLine:SetShown(#parts > 0)

    local body = GetInboxText(index)
    body = body and strtrim(body) or ""
    -- Invoice-first: skip empty-body placeholder when the breakdown is shown.
    local showBody = body ~= "" or not invoiceText
    detail.bodyScroll:SetShown(showBody)
    if showBody then
        detail.bodyText:SetText(body ~= "" and body or L["INBOX_NO_BODY"])
        OneWoW_GUI:BindThemeColor(detail.bodyText, "text", body ~= "" and "TEXT_PRIMARY" or "TEXT_MUTED")
    end

    local shown = 0
    for i = 1, MAX_RECV do
        local slot = detail.slots[i]
        local name, _, texture, count = GetInboxItem(index, i)
        if name and texture then
            slot.mailIndex = index
            slot.attachIndex = i
            slot.icon:SetTexture(texture)
            if count and count > 1 then
                slot.count:SetText(count)
                slot.count:Show()
            else
                slot.count:Hide()
            end
            slot:Show()
            shown = shown + 1
        else
            slot.mailIndex = nil
            slot.attachIndex = nil
            slot:Hide()
        end
    end

    detail.attachRow:SetShown(shown > 0)
    detail:Show()
end

ExpandRow = function(row)
    if not row.canExpand then
        return
    end
    if expandedRow and expandedRow ~= row then
        CollapseRow(expandedRow)
    end
    row.isExpanded = true
    if row.expandIcon then
        row.expandIcon:SetAtlas("Gamepad_Rev_Minus_64")
    end
    expandedRow = row
    expandRestoreKey = row.mailKey
    PopulateDetail(row)
    RelayoutRows()
end

local function ToggleRow(row)
    if not row.canExpand then
        return
    end
    if row.isExpanded then
        CollapseRow(row)
        expandRestoreKey = nil
        RelayoutRows()
    else
        ExpandRow(row)
    end
end

--- Plain click expands. Shift collects. Ctrl returns. Right-click is unused.
---@param row table
---@param button string
local function HandleMailClick(row, button)
    if button == "RightButton" then
        return
    end
    local index = row.mailIndex
    if IsShiftKeyDown() then
        if row.codAmount == 0 and not row.isGM then
            -- Mark read so the minimap mail icon clears (Collect does the same;
            -- Blizzard's modified click opens the letter, which also marks read).
            GetInboxText(index)
            AutoLootMailItem(index)
        end
        return
    end
    if IsControlKeyDown() then
        local _, _, _, _, _, cod, _, _, _, wasReturned, _, canReply = GetInboxHeaderInfo(index)
        if canReply and not wasReturned and (cod or 0) == 0 then
            ReturnInboxItem(index)
        end
        return
    end
    ToggleRow(row)
end

local function SetExpandEnabled(row, enabled)
    row.canExpand = enabled and true or false
    local btn = row.expandBtn
    if not btn then
        return
    end
    -- Keep the button "enabled" so tooltips still fire; gate clicks via canExpand.
    btn:Enable()
    if enabled then
        btn:SetAlpha(1)
        row.expandIcon:SetDesaturated(false)
        btn.tooltipBody = L["TT_INBOX_EXPAND"]
    else
        btn:SetAlpha(0.45)
        row.expandIcon:SetDesaturated(true)
        btn.tooltipBody = L["TT_INBOX_EXPAND_DISABLED"]
        if row.isExpanded then
            CollapseRow(row)
        end
    end
end

local function AcquireRow(parent)
    for _, row in ipairs(rowPool) do
        if not row:IsShown() then
            row:SetParent(parent)
            CollapseRow(row)
            row:Show()
            return row
        end
    end

    local row = OneWoW_GUI:CreateChromeButton(parent, {
        height = ROW_H,
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
    })
    row:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
    row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
    row.isExpanded = false
    row.canExpand = false

    row.expandBtn = CreateFrame("Button", nil, row)
    row.expandBtn:SetSize(22, ROW_H)
    row.expandBtn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.expandIcon = row.expandBtn:CreateTexture(nil, "ARTWORK")
    row.expandIcon:SetSize(14, 14)
    row.expandIcon:SetPoint("CENTER")
    row.expandIcon:SetAtlas("Gamepad_Rev_Plus_64")
    row.expandBtn:SetScript("OnClick", function()
        ToggleRow(row)
    end)
    row.expandBtn:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_LEFT")
        GameTooltip:SetText(L["INBOX_EXPAND"], 1, 1, 1)
        GameTooltip:AddLine(myself.tooltipBody or L["TT_INBOX_EXPAND"], 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    row.expandBtn:SetScript("OnLeave", GameTooltip_Hide)

    -- Expire hit + label: expand | expire | money | badge
    row.expireHit = CreateFrame("Button", nil, row)
    row.expireHit:SetSize(44, ROW_H)
    row.expireHit:SetPoint("RIGHT", row.expandBtn, "LEFT", -2, 0)
    row.expireHit:SetScript("OnEnter", function(myself)
        if not myself.mailIndex then
            return
        end
        GameTooltip:SetOwner(myself, "ANCHOR_LEFT")
        if InboxItemCanDelete(myself.mailIndex) then
            GameTooltip:SetText(TIME_UNTIL_DELETED, 1, 1, 1)
        else
            GameTooltip:SetText(TIME_UNTIL_RETURNED, 1, 1, 1)
        end
        GameTooltip:Show()
    end)
    row.expireHit:SetScript("OnLeave", GameTooltip_Hide)
    row.expireHit:SetScript("OnClick", function(_, button)
        HandleMailClick(row, button)
    end)

    row.expire = OneWoW_GUI:CreateFS(row.expireHit, 11)
    row.expire:SetPoint("RIGHT")
    row.expire:SetJustifyH("RIGHT")
    row.expire:SetJustifyV("MIDDLE")

    row.check = OneWoW_GUI:CreateCheckbox(row, {
        onClick = function(myself)
            local selected = ns.Shell:GetSelected()
            selected[row.mailIndex] = myself:GetChecked() or nil
            Inbox:SyncActionButtons()
        end,
    })
    row.check:SetPoint("LEFT", row, "LEFT", 6, 0)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE)
    row.icon:SetPoint("LEFT", row.check, "RIGHT", 4, 0)

    row.iconHit = CreateFrame("Button", nil, row)
    row.iconHit:SetAllPoints(row.icon)
    row.iconHit:SetScript("OnEnter", function(myself)
        if myself.mailIndex and myself.attachIndex then
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetInboxItem(myself.mailIndex, myself.attachIndex)
            GameTooltip:Show()
        end
    end)
    row.iconHit:SetScript("OnLeave", GameTooltip_Hide)
    row.iconHit:SetScript("OnClick", function(_, button)
        HandleMailClick(row, button)
    end)

    row.sender = OneWoW_GUI:CreateFS(row, 12)
    row.sender:SetPoint("BOTTOMLEFT", row.icon, "RIGHT", 8, 0)
    row.sender:SetJustifyH("LEFT")
    row.sender:SetWordWrap(false)

    row.subject = OneWoW_GUI:CreateFS(row, 11)
    row.subject:SetPoint("TOPLEFT", row.icon, "RIGHT", 8, 0)
    row.subject:SetJustifyH("LEFT")
    row.subject:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(row.subject, "text", "TEXT_SECONDARY")

    row.money = OneWoW_GUI:CreateFS(row, 12)
    row.money:SetPoint("RIGHT", row.expireHit, "LEFT", -8, 0)
    row.money:SetJustifyH("RIGHT")

    row.badge = OneWoW_GUI:CreateFS(row, 10)
    row.badge:SetPoint("RIGHT", row.money, "LEFT", -8, 0)
    row.sender:SetPoint("BOTTOMRIGHT", row.badge, "LEFT", -8, 0)
    row.subject:SetPoint("TOPRIGHT", row.badge, "LEFT", -8, 0)

    row:SetScript("OnClick", function(_, button)
        HandleMailClick(row, button)
    end)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    rowPool[#rowPool + 1] = row
    return row
end

local function ReleaseRows()
    if expandedRow then
        CollapseRow(expandedRow)
    end
    for _, row in ipairs(rowPool) do
        CollapseRow(row)
        row:Hide()
        row:ClearAllPoints()
        if row.detail then
            row.detail:Hide()
            row.detail:ClearAllPoints()
        end
    end
end

-- Keep the empty illustration outside the scroll child and the actionable row pool.
local function CreateEmptyState(parent, scroll)
    local state = OneWoW_GUI:CreateLayoutFrame(parent)
    state:Hide()
    state:SetAllPoints(scroll)
    local inset = OneWoW_GUI:GetSpacing("SM")
    local gap = OneWoW_GUI:GetSpacing("XS")
    local hero = OneWoW_GUI:CreateFrame(state, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY", borderColor = "BORDER_DEFAULT", shadow = true,
    })
    hero:SetPoint("TOPLEFT")
    hero:SetPoint("TOPRIGHT")
    local letter = OneWoW_GUI:CreateFeatureIcon(hero, { texture = LETTER_ICON, size = ROW_H, plate = true })
    letter:SetPoint("LEFT", hero, "LEFT", OneWoW_GUI:GetSpacing("LG"), 0)
    OneWoW_GUI:BindThemeColor(letter, "border", "BORDER_ACCENT")

    local text = OneWoW_GUI:CreateLayoutFrame(hero)
    text:SetPoint("LEFT", letter, "RIGHT", OneWoW_GUI:GetSpacing("MD"), 0)
    text:SetPoint("RIGHT", hero, "RIGHT", -inset, 0)
    local title = OneWoW_GUI:CreateFS(text, 18)
    title:SetPoint("TOPLEFT")
    title:SetPoint("TOPRIGHT")
    title:SetJustifyH("LEFT")
    title:SetText(INBOX)
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    local subtitle = OneWoW_GUI:CreateFS(text, 12)
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -gap)
    subtitle:SetPoint("TOPRIGHT", title, "BOTTOMRIGHT", 0, -gap)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetText(EMPTY)
    OneWoW_GUI:BindThemeColor(subtitle, "text", "TEXT_PRIMARY")

    local function LayoutBanner()
        local textHeight = title:GetStringHeight() + gap + subtitle:GetStringHeight()
        text:SetHeight(textHeight)
        hero:SetHeight(math.max(letter:GetHeight(), textHeight) + 2 * inset)
    end
    hero:HookScript("OnShow", LayoutBanner)
    OneWoW_GUI:AddFontReflow(hero, LayoutBanner)
    LayoutBanner()

    local stack = OneWoW_GUI:CreateLayoutFrame(state)
    stack:SetPoint("TOPLEFT", hero, "BOTTOMLEFT", 0, -inset)
    stack:SetPoint("BOTTOMRIGHT", state, "BOTTOMRIGHT")
    local rows = {}
    local iconX = 6 + ns.Constants.GUI.CHECKBOX_SIZE + 4
    for i = 1, 5 do
        local row = OneWoW_GUI:CreateFrame(stack, {
            height = ROW_H, backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY", borderColor = "BORDER_DEFAULT", shadow = true,
        })
        local y = -(i - 1) * (ROW_H + ROW_GAP)
        row:SetPoint("TOPLEFT", stack, "TOPLEFT", 0, y)
        row:SetPoint("TOPRIGHT", stack, "TOPRIGHT", 0, y)
        row:SetAlpha(0.45 - (i - 1) * 0.08)

        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(ROW_ICON_SIZE, ROW_ICON_SIZE)
        icon:SetPoint("LEFT", row, "LEFT", iconX, 0)
        icon:SetTexture(LETTER_ICON)
        icon:SetDesaturated(true)
        row.sender = row:CreateTexture(nil, "ARTWORK")
        row.sender:SetPoint("BOTTOMLEFT", icon, "RIGHT", inset, ROW_GAP)
        OneWoW_GUI:BindThemeColor(row.sender, "texture", "TEXT_MUTED")
        row.subject = row:CreateTexture(nil, "ARTWORK")
        row.subject:SetPoint("TOPLEFT", icon, "RIGHT", inset, -ROW_GAP)
        row.subject:SetAlpha(0.55)
        OneWoW_GUI:BindThemeColor(row.subject, "texture", "TEXT_MUTED")
        rows[i] = row
    end

    local function LayoutPlaceholders()
        local width = math.max(1, stack:GetWidth() - iconX - ROW_ICON_SIZE - 2 * inset)
        local count = math.floor((stack:GetHeight() + ROW_GAP) / (ROW_H + ROW_GAP))
        for i, row in ipairs(rows) do
            row:SetShown(i <= count)
            row.sender:SetSize(width * (0.16 + i % 3 * 0.04), inset)
            row.subject:SetSize(width * (0.32 + i % 2 * 0.12), inset)
        end
    end
    stack:HookScript("OnSizeChanged", LayoutPlaceholders)
    stack:HookScript("OnShow", LayoutPlaceholders)
    return state
end

function Inbox:Reset()
    panel = nil
    scrollChild = nil
    wipe(rowPool)
    statusMail = nil
    statusGold = nil
    statusItems = nil
    syncActions = nil
    expandedRow = nil
    expandRestoreKey = nil
end

function Inbox:SyncActionButtons()
    if syncActions then
        syncActions(next(ns.Shell:GetSelected()) ~= nil, ns.Collect:IsRunning())
    end
end

function Inbox:Create(parent)
    panel = parent
    local btnH = ns.Constants.GUI.BUTTON_HEIGHT
    local gap = OneWoW_GUI:GetSpacing("XS")
    local inset = OneWoW_GUI:GetSpacing("SM")

    local header = OneWoW_GUI:CreateLayoutFrame(parent)
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT")
    local btnBar = OneWoW_GUI:CreateFrame(header, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    btnBar:SetPoint("TOPLEFT")
    btnBar:SetPoint("TOPRIGHT")
    local collectLabel = OneWoW_GUI:CreateFS(btnBar, 12)
    collectLabel:SetText(L["COLLECT_LABEL"])
    OneWoW_GUI:BindThemeColor(collectLabel, "text", "TEXT_ACCENT")

    local function Action(text, tip, onClick, danger, tipTitle)
        return OneWoW_GUI:CreateFitTextButton(btnBar, {
            text = text, height = btnH, danger = danger,
            tooltipTitle = tipTitle or text, tooltipText = tip, tooltipAnchor = "ANCHOR_BOTTOM",
            onClick = onClick,
        })
    end
    local all = Action(ALL, L["TT_FILTER_ALL"], function() StartCollect("all") end, false, L["FILTER_ALL"])
    local gold = Action(L["FILTER_GOLD"], L["TT_FILTER_GOLD"], function() StartCollect("gold") end)
    local items = Action(L["FILTER_ITEMS"], L["TT_FILTER_ITEMS"], function() StartCollect("items") end)
    local collectBy = OneWoW_GUI:CreateDropdown(btnBar, { text = L["COLLECT_BY"], height = btnH })
    OneWoW_GUI:AttachPlatedTooltip(collectBy, {
        tooltipTitle = L["COLLECT_BY"], tooltipText = L["TT_COLLECT_BY"], tooltipAnchor = "ANCHOR_BOTTOM",
    })
    OneWoW_GUI:AttachFilterMenu(collectBy, {
        searchable = false,
        menuWidth = 320,
        buildItems = function()
            local actions = {}
            for _, def in ipairs(COLLECT_BY) do
                tinsert(actions, { value = def.id, text = L[def.labelKey], tooltip = L[def.tipKey] })
            end
            return actions
        end,
        -- These are commands, not a persistent list filter.
        getActiveValue = function() return "" end,
        onSelect = StartCollect,
    })
    local selectedBtn = Action(L["FILTER_SELECTED"], L["TT_FILTER_SELECTED"], function() StartCollect("selected") end)
    local returnBtn = Action(L["BTN_RETURN"], L["TT_BTN_RETURN"], function()
        ns.Collect:ReturnSelected(ns.Shell:GetSelected())
    end)
    local deleteBtn = Action(DELETE, L["TT_BTN_DELETE"], function()
        ns.Collect:DeleteSelected(ns.Shell:GetSelected())
    end, true)
    local cancelBtn = Action(CANCEL, L["TT_BTN_CANCEL"], function() ns.Collect:Cancel() end)
    local buttons = { all, gold, items, collectBy, selectedBtn, returnBtn, deleteBtn, cancelBtn }

    local sortLabel = OneWoW_GUI:CreateFS(btnBar, 12)
    sortLabel:SetText(L["SORT_BY_EXPIRY"])
    OneWoW_GUI:BindThemeColor(sortLabel, "text", "TEXT_PRIMARY")
    local hubL = OneWoW.Locale:GetTable("OneWoW")
    local sortBtn = OneWoW_GUI:CreateOnOffToggleButtons(btnBar, {
        onLabel = hubL["GUI_TOGGLE_ON"],
        offLabel = hubL["GUI_TOGGLE_OFF"],
        height = btnH,
        isEnabled = true,
        value = ns.db.global.mail.sortByExpiry == true,
        onValueChange = function(newVal)
            ns.db.global.mail.sortByExpiry = newVal == true
            Inbox:Refresh()
        end,
    })
    OneWoW_GUI:AttachPlatedTooltip(sortBtn, {
        tooltipTitle = L["SORT_BY_EXPIRY"],
        tooltipText = L["TT_SORT_BY_EXPIRY"],
        tooltipAnchor = "ANCHOR_BOTTOM",
    })
    local hint = OneWoW_GUI:CreateFS(header, 11)
    hint:SetPoint("TOPLEFT", btnBar, "BOTTOMLEFT", 0, -gap)
    hint:SetPoint("TOPRIGHT", btnBar, "BOTTOMRIGHT", 0, -gap)
    hint:SetText(L["INBOX_ROW_HINT"])
    hint:SetJustifyH("LEFT")
    hint:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")

    local function LayoutActions()
        local width = parent:GetWidth() - 2 * inset
        if width <= 1 then return end
        local sortW = sortLabel:GetStringWidth() + gap + sortBtn:GetWidth()
        local sortX = width - sortW
        local height = math.max(all:GetHeight(), sortBtn:GetHeight(), collectLabel:GetStringHeight(), sortLabel:GetStringHeight())
        local x, y, limit = collectLabel:GetStringWidth() + inset, 0, sortX - gap
        collectLabel:SetPoint("LEFT", btnBar, "TOPLEFT", inset, -inset - height / 2)
        local selectionWidth = selectedBtn:GetWidth() + returnBtn:GetWidth() + deleteBtn:GetWidth() + 2 * gap
        for _, button in ipairs(buttons) do
            if button:IsShown() then
                local w = button:GetWidth()
                local needed = button == selectedBtn and selectionWidth or w
                if x > 0 and x + needed > limit then
                    x, y, limit = 0, y + height + gap, width
                end
                button:ClearAllPoints()
                button:SetPoint("LEFT", btnBar, "TOPLEFT", inset + x, -inset - y - height / 2)
                x = x + w + gap
            end
        end
        sortBtn:ClearAllPoints()
        sortBtn:SetPoint("TOPRIGHT", btnBar, "TOPRIGHT", -inset, -inset - (height - sortBtn:GetHeight()) / 2)
        sortLabel:ClearAllPoints()
        sortLabel:SetPoint("RIGHT", sortBtn, "LEFT", -gap, 0)
        local barHeight = y + height + 2 * inset
        btnBar:SetHeight(barHeight)
        hint:ClearAllPoints()
        hint:SetPoint("TOPLEFT", btnBar, "BOTTOMLEFT", 0, -gap)
        hint:SetPoint("TOPRIGHT", btnBar, "BOTTOMRIGHT", 0, -gap)
        header:SetHeight(barHeight + (hint:IsShown() and gap + hint:GetStringHeight() or 0))
    end
    local function FitActions()
        for _, button in ipairs(buttons) do
            button:FitToFont()
        end
        sortBtn:FitToFont()
        collectBy:SetWidth(OneWoW_GUI:MeasureStringWidth(L["COLLECT_BY"], 10) + 40)
        collectBy:SetHeight(all:GetHeight())
        LayoutActions()
    end
    syncActions = function(hasSelection, running)
        selectedBtn:SetShown(hasSelection)
        returnBtn:SetShown(hasSelection)
        deleteBtn:SetShown(hasSelection)
        cancelBtn:SetShown(running)
        LayoutActions()
    end
    parent:HookScript("OnSizeChanged", LayoutActions)
    parent:HookScript("OnShow", LayoutActions)
    OneWoW_GUI:AddFontReflow(parent, FitActions)
    FitActions()

    local statusBar = OneWoW_GUI:CreateFrame(parent, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    statusBar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    statusBar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    statusBar:SetHeight(26)

    statusMail = OneWoW_GUI:CreateFS(statusBar, 11)
    statusMail:SetPoint("LEFT", statusBar, "LEFT", 10, 0)
    statusMail:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(statusMail, "text", "TEXT_PRIMARY")

    statusGold = OneWoW_GUI:CreateFS(statusBar, 11)
    statusGold:SetPoint("CENTER", statusBar, "CENTER", 0, 0)
    statusGold:SetJustifyH("CENTER")
    OneWoW_GUI:BindThemeColor(statusGold, "text", "TEXT_PRIMARY")

    statusItems = OneWoW_GUI:CreateFS(statusBar, 11)
    statusItems:SetPoint("RIGHT", statusBar, "RIGHT", -10, 0)
    statusItems:SetJustifyH("RIGHT")
    OneWoW_GUI:BindThemeColor(statusItems, "text", "TEXT_PRIMARY")

    local scroll, child = OneWoW_GUI:CreateScrollFrame(parent, {})
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -inset)
    scroll:SetPoint("BOTTOMRIGHT", statusBar, "TOPRIGHT", 0, -4)
    scrollChild = child
    panel.scroll = scroll
    panel.emptyState = CreateEmptyState(parent, scroll)
    panel.rowHint = hint
    panel.statusBar = statusBar
    local lastWidth
    child:HookScript("OnSizeChanged", function(_, width)
        if width == lastWidth then return end
        lastWidth = width
        if expandedRow then RelayoutRows() end
    end)
    OneWoW_GUI:AddFontReflow(child, RelayoutRows)

    self:SyncActionButtons()
end

function Inbox:Refresh()
    if not scrollChild then
        return
    end
    CaptureExpandKey()
    ReleaseRows()
    local selected = ns.Shell:GetSelected()
    local num = GetInboxNumItems() or 0
    panel.emptyState:SetShown(num == 0)
    panel.rowHint:SetShown(num > 0)
    local totalGold = 0
    local totalItems = 0

    local order = {}
    for i = 1, num do
        local daysLeft = select(7, GetInboxHeaderInfo(i)) or 0
        order[#order + 1] = { index = i, daysLeft = daysLeft }
    end
    if ns.db.global.mail.sortByExpiry then
        sort(order, function(a, b)
            if a.daysLeft ~= b.daysLeft then
                return a.daysLeft < b.daysLeft
            end
            return a.index < b.index
        end)
    end

    for _, entry in ipairs(order) do
        local i = entry.index
        local _, stationeryIcon, sender, subject, money, CODAmount, daysLeft, itemCount, wasRead = GetInboxHeaderInfo(i)
        local category, hasCOD, isGM = ns.MailClassify:Classify(i)
        money = money or 0
        local attachments = tonumber(itemCount) or 0
        totalGold = totalGold + money
        totalItems = totalItems + attachments

        local row = AcquireRow(scrollChild)
        row.mailIndex = i
        row.mailKey = MailKey(sender, subject, money, attachments, CODAmount)
        row.codAmount = CODAmount or 0
        row.isGM = isGM

        row.check:SetChecked(selected[i] == true)

        local tex
        if attachments > 0 then
            local _, _, texture = GetInboxItem(i, 1)
            tex = texture
            row.iconHit.mailIndex = i
            row.iconHit.attachIndex = 1
        else
            row.iconHit.mailIndex = nil
            row.iconHit.attachIndex = nil
        end
        row.icon:SetTexture(tex or stationeryIcon or LETTER_ICON)

        local senderText = sender or "?"
        if isGM then
            senderText = senderText .. " [GM]"
        end
        if hasCOD then
            senderText = senderText .. " [COD]"
        end
        row.sender:SetText(senderText)
        OneWoW_GUI:BindThemeColor(row.sender, "text", wasRead == false and "TEXT_ACCENT" or "TEXT_PRIMARY")

        row.subject:SetText(subject or "")
        row.badge:SetText(L["CAT_" .. strupper(category)])
        if money > 0 then
            row.money:SetText(OneWoW.Format.FormatGold(money))
        else
            row.money:SetText("")
        end
        SetRowExpire(row, i, daysLeft or entry.daysLeft)

        SetExpandEnabled(row, MailCanExpand(i, attachments, CODAmount))
    end

    RelayoutRows()
    RestoreExpandedRow()

    if statusMail then
        statusMail:SetText(FormatCount(num, "INBOX_MAIL_ONE", "INBOX_MAIL_MANY"))
    end
    if statusGold then
        statusGold:SetText(string.format(L["INBOX_STAT_GOLD"], OneWoW.Format.FormatGold(totalGold)))
    end
    if statusItems then
        statusItems:SetText(FormatCount(totalItems, "INBOX_ITEMS_ONE", "INBOX_ITEMS_MANY"))
    end
    self:SyncActionButtons()
end
