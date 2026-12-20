-- ============================================================================
-- Quick shipment
-- ============================================================================
-- Mail and Farming open the same draft editor. Only Save hands the draft to
-- Shipments; changes to a row never touch an active shipment while editing.
-- ============================================================================

local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local GUI = ns.Constants.GUI
local L = ns.L

ns.QuickShipment = {}

local function Text(parent, size, color)
    local fs = OneWoW_GUI:CreateFS(parent, size)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetNonSpaceWrap(true)
    OneWoW_GUI:BindThemeColor(fs, "text", color)
    return fs
end

local function MeasureText(fs, width, text)
    fs:SetWidth(width)
    fs:SetText(text)
    return math.ceil(fs:GetStringHeight())
end

local function Frequency(repeating)
    return repeating and L["FARM_MAIL_STOPPED"] or L["FARM_MAIL_FILLED"]
end

local function Recipients(rows, sender)
    local options = {}
    for _, row in ipairs(rows) do
        if row.source == "alt" then
            -- The picker also knows characters with settings but no tracking data.
            local tracked, key = ns.AddressBook:IsSuiteAlt(row.key)
            if tracked and strlower(key) ~= strlower(sender) then
                tinsert(options, { value = key, text = row.text, filterKey = key })
            end
        end
    end
    if #options == 0 then
        tinsert(options, { text = L["FARM_MAIL_NO_ALTS"], disabled = true })
    end
    return options
end

local function ResetsProgress(d)
    local s = d.existing
    if not s or (d.target == s.target and (not s.repeatUntilStopped or d.repeating)) then return false end
    for _, item in ipairs(d.items) do
        if item.sent > 0 then return true end
    end
    return false
end

local function Layout(d)
    if not d.frame:IsShown() then return end
    local pad, gap = GUI.PADDING, OneWoW_GUI:GetSpacing("SM")
    local buttonsWidth = d.buttons[1]:GetWidth() + gap + d.buttons[2]:GetWidth()
    local desiredWidth = math.max(GUI.WINDOW_WIDTH - GUI.LEFT_PANEL_WIDTH, buttonsWidth + 2 * pad)
    d.frame:SetWidth(math.min(UIParent:GetWidth() - 2 * pad, desiredWidth))
    local inner = math.max(1, d.contentFrame:GetWidth() - 2 * pad)
    local width = math.max(1, inner - GUI.SCROLLBAR_CONTENT_GUTTER)
    local body, y = d.body, 0
    local function Line(fs, text)
        fs:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
        y = y + MeasureText(fs, width, text) + gap
    end
    local function Field(label, text, widget)
        widget:FitToFont()
        label:SetText(text)
        local labelW = math.ceil(label:GetUnboundedStringWidth())
        local x = labelW + gap
        if x > width / 3 then
            Line(label, text)
            x = 0
        else
            label:SetWidth(labelW)
            label:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y - (widget:GetHeight() - label:GetStringHeight()) / 2)
        end
        widget:SetPoint("TOPLEFT", body, "TOPLEFT", x, -y)
        widget:SetWidth(math.max(1, width - x))
        y = y + widget:GetHeight() + gap
    end
    local function Check(box)
        box:SetLabelWidth(math.max(1, width - box:GetWidth() - box._labelGap))
        local h = box:GetMeasuredHeight()
        box:SetPoint("LEFT", body, "TOPLEFT", 0, -y - h / 2)
        y = y + h + gap
    end

    local restock = d.restock:GetChecked()
    Line(d.sender, string.format(L["FARM_MAIL_FROM"], d.senderKey))
    Field(d.toLabel, MAIL_TO_LABEL, d.recipient)
    Line(d.amountLabel, restock and L["FARM_MAIL_STOCK"] or AMOUNT_TO_SEND)
    d.editor:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
    y = y + d.editor:Measure(width) + gap
    Check(d.restock)
    d.sources:SetShown(restock)
    if restock then Line(d.sources, L["FARM_MAIL_SOURCES"]) end
    Field(d.modeLabel, L["SHIPMENT_FREQUENCY"], d.mode)
    if d.repeating then
        Line(d.help, restock and L["FARM_MAIL_MAINTAIN"] or L["FARM_MAIL_EACH"])
    else
        Line(d.help, restock and L["FARM_MAIL_TOP_UP"] or L["FARM_MAIL_ONCE"])
    end
    local resets = ResetsProgress(d)
    d.reset:SetShown(resets)
    if resets then Line(d.reset, L["FARM_MAIL_RESET"]) end
    Check(d.review)
    body:SetHeight(y)

    -- Keep the selected consent and any save error immediately above the buttons.
    local consent = d.review:GetChecked() and L["TT_MODE_AUTO_PREVIEW"] or L["FARM_MAIL_CONSENT"]
    local footer = pad + MeasureText(d.consent, inner, consent)
    d.error:SetShown(d.message ~= nil)
    if d.message then footer = footer + gap + MeasureText(d.error, inner, d.message) end
    d.scroll:SetPoint("BOTTOMRIGHT", d.contentFrame, "BOTTOMRIGHT", -pad, footer + gap)
    local chrome = d.frame:GetHeight() - d.contentFrame:GetHeight()
    d.frame:SetHeight(math.min(UIParent:GetHeight() - 2 * pad, chrome + pad + y + footer + gap))
end

local function Changed(d)
    d.message = nil
    local enabled = d.target ~= nil and #d.items > 0
    d.buttons[1]:SetEnabled(enabled)
    d.buttons[1]:SetAlpha(enabled and 1 or 0.45)
    Layout(d)
end

local function Save(d)
    if d.preview then d.frame:Hide() return end
    if not d.target or not d.editor:IsValid() then
        d.message = L["FARM_MAIL_INVALID"]
        Layout(d)
        return
    end
    local saved, err = ns.Shipments:SaveQuick(d.existing, d.target, d.items,
        d.restock:GetChecked() == true, d.repeating, d.review:GetChecked() == true)
    if saved then
        d.frame:Hide()
    else
        d.message = err
        Layout(d)
    end
end

local function Build(d)
    local function Update() Changed(d) end
    local pad = GUI.PADDING
    d.scroll, d.body = OneWoW_GUI:CreateScrollFrame(d.contentFrame, { edge = pad })
    d.sender = Text(d.body, 12, "TEXT_PRIMARY")
    d.toLabel = Text(d.body, 12, "TEXT_SECONDARY")
    d.amountLabel = Text(d.body, 12, "TEXT_ACCENT")
    d.modeLabel = Text(d.body, 12, "TEXT_SECONDARY")
    d.recipient, d.recipientText = OneWoW_GUI:CreateDropdown(d.body, { text = L["FARM_MAIL_PICK"] })
    OneWoW_GUI:AttachCharacterPicker(d.recipient, {
        includeGuild = false,
        buildItems = function(rows) return Recipients(rows, d.senderKey) end,
        getActiveValue = function() return d.target end,
        onSelect = function(key, text)
            d.target = key
            d.recipientText:SetText(text)
            Update()
        end,
    })
    d.editor = ns.ShipmentItems:Create(d.body, Update)
    d.restock = OneWoW_GUI:CreateCheckbox(d.body, {
        label = L["FARM_MAIL_RESTOCK"], wrap = true, onClick = Update,
    })
    d.sources = Text(d.body, 11, "TEXT_SECONDARY")
    d.mode, d.modeText = OneWoW_GUI:CreateDropdown(d.body, { text = Frequency(false) })
    OneWoW_GUI:AttachFilterMenu(d.mode, {
        searchable = false,
        getActiveValue = function() return d.repeating and "repeat" or "once" end,
        buildItems = function()
            return { { value = "once", text = Frequency(false) }, { value = "repeat", text = Frequency(true) } }
        end,
        onSelect = function(value, text)
            d.repeating = value == "repeat"
            d.modeText:SetText(text)
            Update()
        end,
    })
    d.help = Text(d.body, 12, "TEXT_PRIMARY")
    d.reset = Text(d.body, 12, "TEXT_WARNING")
    d.review = OneWoW_GUI:CreateCheckbox(d.body, {
        label = L["SHIPMENT_REVIEW"], wrap = true, onClick = Update,
    })
    d.consent = Text(d.contentFrame, 12, "TEXT_WARNING")
    d.consent:SetPoint("BOTTOMLEFT", d.contentFrame, "BOTTOMLEFT", pad, pad)
    d.error = Text(d.contentFrame, 12, "TEXT_FEATURES_DISABLED")
    d.error:SetPoint("BOTTOMLEFT", d.consent, "TOPLEFT", 0, OneWoW_GUI:GetSpacing("SM"))
    d.buttons[1]:SetScript("OnClick", function() Save(d) end)
    d.frame:HookScript("OnHide", function()
        d.existing, d.items = nil, {}
        d.editor:Bind(d.items)
        d.frame:ClearAllPoints()
    end)
end

--- Open a blank Quick shipment, an item from Farming, or a copy for editing.
---@param itemID? number
---@param quantity? number
---@param parent? Frame
---@param existingShipment? table
---@return boolean opened
function ns.QuickShipment:Open(itemID, quantity, parent, existingShipment)
    -- UI Test disarms the entire widget tree, including Add and pooled row buttons.
    local preview = OneWoW_GUI._uiTestPreview == true
    local d
    d = OneWoW_GUI:GetOrCreateDialog({
        name = preview and "OneWoW_MailQuickShipmentPreview" or "OneWoW_MailQuickShipment",
        title = L["SHIPMENT_QUICK"],
        relayout = function() Layout(d) end,
        buttons = {
            { text = SAVE },
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
        },
    }, Build)
    d.frame:Hide()
    d.frame:ClearAllPoints()
    d.frame:SetPoint("CENTER", parent or UIParent, "CENTER")
    d.preview, d.existing, d.items = preview, existingShipment, {}
    local s = existingShipment
    if s then
        for _, item in ipairs(s.items) do
            tinsert(d.items, { itemID = item.itemID, quantity = item.quantity, sent = item.sent or 0 })
        end
    elseif itemID ~= nil then
        tinsert(d.items, { itemID = itemID, quantity = quantity or 1, sent = 0 })
    end
    d.senderKey = s and s.sender or OneWoW_GUI:GetCharacterKey()
    d.target = s and s.target
    d.repeating = s and s.repeatUntilStopped or false
    d.titleBar:SetTitle(s and L["FARM_MAIL_EDIT"] or L["SHIPMENT_QUICK"])
    d.buttons[1]:SetFitText(SAVE)
    d.buttons[2]:SetFitText(CANCEL)
    d.recipient._activeValue = d.target
    d.recipientText:SetText(d.target or L["FARM_MAIL_PICK"])
    d.mode._activeValue = d.repeating and "repeat" or "once"
    d.modeText:SetText(Frequency(d.repeating))
    d.restock.label:SetText(L["FARM_MAIL_RESTOCK"])
    d.restock:SetChecked(not s or s.restock)
    d.review.label:SetText(L["SHIPMENT_REVIEW"])
    d.review:SetChecked(not s or s.mode == "auto_preview")
    d.editor:Bind(d.items)
    d.frame:Show()
    Changed(d)
    d.scroll:SetVerticalScroll(0)
    d.frame:Raise()
    return true
end
