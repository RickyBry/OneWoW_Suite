local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.Compose = {}
local Compose = ns.Compose

local ui = {}
local toSuggest
local sendMoneyMode = true -- true = Send Money, false = COD
local eventsWired = false

local SLOT_SIZE = 37
local SLOT_GAP = 4
local MAX_SLOTS = ns.Constants.SEND_ATTACH_SLOTS

local function DismissRecipientDialog()
    ns.AddressSuggest:DismissConfirmation()
end

local function GetFieldText(box)
    if not box then
        return ""
    end
    if box.GetSearchText then
        return box:GetSearchText() or ""
    end
    return box:GetText() or ""
end

local function SetFieldText(box, text)
    if not box then
        return
    end
    text = text or ""
    box:SetText(text)
    if text ~= "" then
        box:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif box.RestorePlaceholder then
        box:RestorePlaceholder()
    end
    if box.UpdateClearButton then
        box:UpdateClearButton()
    end
end

local function HideSuggestions()
    if toSuggest then
        toSuggest:Hide()
    end
end

local function SyncAttachmentSlot(slot, slotIndex)
    local name, _, texture, count = GetSendMailItem(slotIndex)
    if name and texture then
        slot._skinnedIcon:SetTexture(texture)
        slot._skinnedIcon:Show()
        slot.itemLink = GetSendMailItemLink(slotIndex)
        slot._countText:SetText(count and count > 1 and count or "")
    else
        slot._skinnedIcon:Hide()
        slot._countText:SetText("")
        slot.itemLink = nil
    end
end

local function RefreshAllSlots()
    if not ui.slots then
        return
    end
    for i = 1, MAX_SLOTS do
        local slot = ui.slots[i]
        if slot then
            SyncAttachmentSlot(slot, i)
        end
    end
end

local function UpdatePostage()
    if not ui.sendBtn then return end
    local cost = GetSendMailPrice() or 0
    if cost == ui.postageCost then return end
    ui.postageCost = cost
    ui.sendBtn:SetFitText(SEND_LABEL .. " (" .. SEND_MAIL_COST .. " " .. OneWoW.Format.FormatGold(cost) .. ")")
    ui.LayoutActions()
end

local function MoneyCopper()
    local g = tonumber(GetFieldText(ui.goldBox)) or 0
    local s = tonumber(GetFieldText(ui.silverBox)) or 0
    local c = tonumber(GetFieldText(ui.copperBox)) or 0
    return g * 10000 + s * 100 + c
end

local function SyncMoneyModeButtons()
    if not ui.sendMoneyBtn or not ui.codBtn then
        return
    end
    ui.sendMoneyBtn:SetActive(sendMoneyMode)
    ui.codBtn:SetActive(not sendMoneyMode)
end

--- Thin coin-tinted border so g/s/c fields read at a glance (survives CreateEditBox focus chrome).
local function StyleMoneyBox(box, color)
    local r, g, b = color[1], color[2], color[3]
    local function applyIdle()
        box:SetBackdropBorderColor(r, g, b, 0.85)
    end
    local function applyFocus()
        box:SetBackdropBorderColor(math.min(1, r + 0.12), math.min(1, g + 0.12), math.min(1, b + 0.12), 1)
    end
    applyIdle()
    box:HookScript("OnEditFocusGained", applyFocus)
    box:HookScript("OnEditFocusLost", applyIdle)
end

local function ClearFormFields()
    DismissRecipientDialog()
    SetFieldText(ui.toBox, "")
    SetFieldText(ui.subjectBox, "")
    if ui.bodyBox then
        ui.bodyBox:SetText("")
    end
    SetFieldText(ui.goldBox, "")
    SetFieldText(ui.silverBox, "")
    SetFieldText(ui.copperBox, "")
    sendMoneyMode = true
    SyncMoneyModeButtons()
    HideSuggestions()
    RefreshAllSlots()
    UpdatePostage()
end

local function ChangeAttachment(slot, button)
    if button == "RightButton" and not CursorHasItem() then
        ClickSendMailItemButton(slot.slotIndex, true)
    else
        ClickSendMailItemButton(slot.slotIndex)
    end
end

local function CreateAttachmentSlot(parent, slotIndex)
    -- Use the Bags skin without the container template's bag-use handlers.
    local slot = OneWoW_GUI:CreateSkinnedIcon(parent, {
        preset = "clean", size = SLOT_SIZE, showCount = true,
        onClick = ChangeAttachment,
    })
    slot.slotIndex = slotIndex
    slot._skinnedIcon:Hide()
    slot:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    slot:RegisterForDrag("LeftButton")
    slot:SetScript("OnReceiveDrag", ChangeAttachment)
    slot:HookScript("OnEnter", function(myself)
        if not myself.itemLink then return end
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(myself.itemLink)
        GameTooltip:Show()
    end)
    slot:HookScript("OnLeave", GameTooltip_Hide)
    return slot
end

-- Blizzard rejects blank subjects (send hangs until timeout). Fill only when the
-- player left Subject empty — do not write back into the edit box.
local SUBJECT_MAX = 64

---@param s string
---@return string
local function TruncateSubject(s)
    if strlenutf8(s) <= SUBJECT_MAX then
        return s
    end
    return strsubutf8(s, 1, SUBJECT_MAX)
end

--- Resolve a send subject. Blank → first attachment name (+N extras), else
--- send-money coin text, else localized "(No subject)".
---@param subject string|nil
---@param moneyCopper number|nil send-money copper only (not COD)
---@return string
function Compose.ResolveSendSubject(subject, moneyCopper)
    subject = strtrim(subject or "")
    if subject ~= "" then
        return subject
    end

    local firstName
    local attachCount = 0
    for i = 1, MAX_SLOTS do
        if HasSendMailItem(i) then
            attachCount = attachCount + 1
            if not firstName then
                firstName = GetSendMailItem(i)
            end
        end
    end
    if attachCount > 0 then
        local suffix = ""
        if attachCount > 1 then
            suffix = " +" .. (attachCount - 1)
        end
        local name = firstName or "?"
        local room = SUBJECT_MAX - strlenutf8(suffix)
        if room < 1 then
            return TruncateSubject(suffix)
        end
        if strlenutf8(name) > room then
            name = strsubutf8(name, 1, room)
        end
        return name .. suffix
    end

    if (moneyCopper or 0) > 0 then
        -- Plain localized coin text — FormatGold textures/colors are not valid
        -- in mail subjects.
        return TruncateSubject(C_CurrencyInfo.GetCoinText(moneyCopper))
    end

    return L["SUBJECT_NONE"]
end

local function SendDraft(sendTo, draftSubject, body, copper, stillCurrent)
    ns.NativeSend:Activate("compose")
    if not sendMoneyMode then
        SetSendMailMoney(0)
        SetSendMailCOD(copper)
    else
        SetSendMailCOD(0)
        SetSendMailMoney(copper)
    end

    -- Snapshot before SendMail — Blizzard clears the send frame on success.
    local items = {}
    for i = 1, MAX_SLOTS do
        if HasSendMailItem(i) then
            local _, _, _, count = GetSendMailItem(i)
            local link = GetSendMailItemLink(i)
            if link then
                tinsert(items, { link = link, count = count or 1 })
            end
        end
    end
    local gold = sendMoneyMode and copper or 0
    local cod = (not sendMoneyMode) and copper or 0
    local subject = Compose.ResolveSendSubject(draftSubject, gold)

    ns.SendResult:Listen(function()
        ns.AddressBook:RememberRecipient(sendTo)
        -- A shipment or a later draft must not be cleared by this acknowledgement.
        if stillCurrent() then
            ClearFormFields()
            ui.toBox:ClearFocus()
        end
        local short, full = ns.RunLog.FormatLoot(gold, items)
        if short == "" then
            short = "-"
        end
        local detail = full
        if cod > 0 then
            local codLine = COD .. ": " .. OneWoW.Format.FormatGold(cod)
            detail = (detail ~= "" and (detail .. "\n") or "") .. codLine
        end
        if subject ~= "" then
            detail = subject .. (detail ~= "" and ("\n" .. detail) or "")
        end
        ns.RunLog:Add("info", nil, sendTo, string.format(L["LOG_SEND_OK"], short), {
            detail = detail ~= "" and detail or nil,
        })
    end, function(reason, uiError)
        local message
        local logOpts = {}
        if reason == "timeout" then
            message = L["ERR_SEND_TIMEOUT"]
            logOpts.code = "timeout"
            logOpts.detail = message
        elseif uiError and uiError ~= "" then
            message = uiError
        else
            message = L["ERR_SEND_FAILED"]
            logOpts.code = "failed"
            logOpts.detail = message
        end
        ns.RunLog:Add("error", nil, sendTo, message, logOpts)
    end)

    SendMail(sendTo, subject, body)
end

local function DoSend()
    if ns.SendQueue:IsBusy() or ns.Collect:IsRunning() then return end
    local box = ui.toBox
    local to = ns.AddressBook:NormalizeRecipient(GetFieldText(box))
    if to == "" then
        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["ERR_NO_TARGET"])
        return
    end
    if ns.AddressBook:IsSelfRecipient(to) then
        ns.RunLog:Add("error", nil, to, ERR_MAIL_TO_SELF)
        return
    end
    local copper, moneyMode = MoneyCopper(), sendMoneyMode
    if not moneyMode and copper <= 0 then
        print(L["ADDON_CHAT_PREFIX"] .. " " .. AMOUNT_TO_SEND)
        return
    end
    local subject, body = GetFieldText(ui.subjectBox), ui.bodyBox:GetText()
    local function StillCurrent()
        return ui.toBox == box and ns.AddressBook:NormalizeRecipient(GetFieldText(box)) == to
            and GetFieldText(ui.subjectBox) == subject and ui.bodyBox:GetText() == body
            and MoneyCopper() == copper and sendMoneyMode == moneyMode
    end
    HideSuggestions()
    ns.AddressSuggest:ConfirmRecipient(to, function()
        if not StillCurrent() or not box:IsVisible() then return end
        if ns.SendQueue:IsBusy() or ns.Collect:IsRunning() then return end
        SendDraft(to, subject, body, copper, StillCurrent)
    end)
end

local function WireEvents()
    if eventsWired then
        return
    end
    eventsWired = true
    local f = CreateFrame("Frame")
    f:RegisterEvent("MAIL_SEND_SUCCESS")
    f:RegisterEvent("MAIL_FAILED")
    f:RegisterEvent("MAIL_SEND_INFO_UPDATE")
    f:SetScript("OnEvent", function(_, event)
        if event == "MAIL_SEND_INFO_UPDATE" then DismissRecipientDialog() end
        RefreshAllSlots()
        UpdatePostage()
    end)
end

function Compose:Reset()
    DismissRecipientDialog()
    HideSuggestions()
    wipe(ui)
    toSuggest = nil
end

function Compose:Create(parent)
    wipe(ui)

    local gap = OneWoW_GUI:GetSpacing("SM")
    local SECTION_GAP = ns.Constants.GUI.PADDING
    local btnH = ns.Constants.GUI.BUTTON_HEIGHT

    local footer = OneWoW_GUI:CreateLayoutFrame(parent)
    footer:SetPoint("BOTTOMLEFT")
    footer:SetPoint("BOTTOMRIGHT")
    ui.sendBtn = OneWoW_GUI:CreateFitTextButton(parent, {
        text = SEND_LABEL, height = 28, onClick = DoSend,
    })

    ui.clearBtn = OneWoW_GUI:CreateFitTextButton(parent, { text = CLEAR_ALL, height = 28 })
    ui.clearBtn:FitToFont()
    ui.clearBtn:SetPoint("RIGHT", ui.sendBtn, "LEFT", -6, 0)
    ui.clearBtn:SetScript("OnClick", function()
        ClearSendMail()
        ClearFormFields()
    end)

    local toLabel = OneWoW_GUI:CreateFS(parent, 12)
    toLabel:SetText(MAIL_TO_LABEL)
    OneWoW_GUI:BindThemeColor(toLabel, "text", "TEXT_PRIMARY")

    ui.toBox = OneWoW_GUI:CreateEditBox(parent, {
        width = 320,
        height = btnH,
        placeholderText = "",
        showClear = true,
    })
    toLabel:SetPoint("RIGHT", ui.toBox, "LEFT", -gap, 0)
    toSuggest = ns.AddressSuggest:Attach(ui.toBox, {
        onAdvance = function()
            if ui.subjectBox then
                ui.subjectBox:SetFocus()
            end
        end,
    })
    local safeWidth = parent:GetWidth()
    if safeWidth < 50 then
        safeWidth = ns.Constants.GUI.WINDOW_WIDTH
    end
    local safeNextY, _, safeRefs = OneWoW_GUI:CreateToggleRow(parent, {
        yOffset = 0,
        contentWidth = safeWidth,
        label = L["SAFE_MODE"],
        description = L["TT_SAFE_MODE"],
        isEnabled = true,
        value = ns.db.global.mail.safeMode == true,
        onValueChange = function(newVal)
            ns.db.global.mail.safeMode = newVal == true
            DismissRecipientDialog()
        end,
    })
    local safeRow = { refs = safeRefs, nextY = safeNextY, y = 0 }

    local subLabel = OneWoW_GUI:CreateFS(parent, 12)
    subLabel:SetText(MAIL_SUBJECT_LABEL)
    OneWoW_GUI:BindThemeColor(subLabel, "text", "TEXT_PRIMARY")

    ui.subjectBox = OneWoW_GUI:CreateEditBox(parent, {
        height = btnH,
        placeholderText = "",
    })
    subLabel:SetPoint("RIGHT", ui.subjectBox, "LEFT", -gap, 0)
    ui.subjectBox:SetPoint("RIGHT", parent, "RIGHT")
    ui.subjectBox:HookScript("OnTabPressed", function()
        if ui.bodyBox then
            ui.bodyBox:SetFocus()
        end
    end)

    -- Money / COD
    ui.sendMoneyBtn = OneWoW_GUI:CreateFitTextButton(parent, {
        text = SEND_MONEY,
        height = 22,
        toggleable = true,
    })
    ui.sendMoneyBtn:FitToFont()
    ui.sendMoneyBtn:SetScript("OnClick", function()
        DismissRecipientDialog()
        sendMoneyMode = true
        SyncMoneyModeButtons()
    end)

    ui.codBtn = OneWoW_GUI:CreateFitTextButton(parent, {
        text = COD,
        height = 22,
        toggleable = true,
    })
    ui.codBtn:FitToFont()
    ui.codBtn:SetPoint("LEFT", ui.sendMoneyBtn, "RIGHT", 6, 0)
    ui.codBtn:SetScript("OnClick", function()
        DismissRecipientDialog()
        sendMoneyMode = false
        SyncMoneyModeButtons()
    end)
    SyncMoneyModeButtons()

    local moneyColors = ns.Constants.MONEY_COLORS
    ui.goldBox = OneWoW_GUI:CreateEditBox(parent, { width = 56, height = 22, placeholderText = GOLD_AMOUNT_SYMBOL })
    ui.goldBox:SetNumeric(true)
    StyleMoneyBox(ui.goldBox, moneyColors.GOLD)

    ui.silverBox = OneWoW_GUI:CreateEditBox(parent, { width = 40, height = 22, placeholderText = SILVER_AMOUNT_SYMBOL })
    ui.silverBox:SetPoint("LEFT", ui.goldBox, "RIGHT", 6, 0)
    ui.silverBox:SetNumeric(true)
    StyleMoneyBox(ui.silverBox, moneyColors.SILVER)

    ui.copperBox = OneWoW_GUI:CreateEditBox(parent, { width = 40, height = 22, placeholderText = COPPER_AMOUNT_SYMBOL })
    ui.copperBox:SetPoint("LEFT", ui.silverBox, "RIGHT", 6, 0)
    ui.copperBox:SetNumeric(true)
    StyleMoneyBox(ui.copperBox, moneyColors.COPPER)

    local slotRow = OneWoW_GUI:CreateLayoutFrame(parent)
    slotRow:SetPoint("BOTTOMLEFT", footer, "TOPLEFT", 0, SECTION_GAP)
    slotRow:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", 0, SECTION_GAP)
    ui.slotRow = slotRow
    ui.slots = {}

    for i = 1, MAX_SLOTS do
        ui.slots[i] = CreateAttachmentSlot(slotRow, i)
    end

    local attachLabel = OneWoW_GUI:CreateFS(parent, 12)
    attachLabel:SetPoint("BOTTOMLEFT", slotRow, "TOPLEFT", 0, 6)
    attachLabel:SetPoint("BOTTOMRIGHT", slotRow, "TOPRIGHT", 0, 6)
    attachLabel:SetJustifyH("LEFT")
    attachLabel:SetWordWrap(true)
    attachLabel:SetText(ATTACHMENT_TEXT)
    attachLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
    ui.attachLabel = attachLabel

    -- Message body fills the gap between Subject and Attachments.
    local bodyWrap = OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_TERTIARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    bodyWrap:SetPoint("TOPRIGHT", ui.subjectBox, "BOTTOMRIGHT", 0, -gap)
    bodyWrap:SetPoint("BOTTOMLEFT", attachLabel, "TOPLEFT", 0, SECTION_GAP)

    local bodyScroll, bodyBox = OneWoW_GUI:CreateScrollEditBox(bodyWrap, {
        fontSize = 12,
        maxLetters = 500,
    })
    bodyScroll:ClearAllPoints()
    bodyScroll:SetPoint("TOPLEFT", bodyWrap, "TOPLEFT", 4, -4)
    bodyScroll:SetPoint("BOTTOMRIGHT", bodyWrap, "BOTTOMRIGHT", -4, 4)
    ui.bodyBox = bodyBox
    ui.bodyWrap = bodyWrap
    for _, box in ipairs({ ui.subjectBox, bodyBox, ui.goldBox, ui.silverBox, ui.copperBox }) do
        box:HookScript("OnTextChanged", function(_, userInput)
            if userInput then DismissRecipientDialog() end
        end)
    end

    local columns
    local function LayoutActions()
        local width = parent:GetWidth()
        if width <= 0 then return end
        local labelWidth = math.max(toLabel:GetStringWidth(), subLabel:GetStringWidth()) + gap
        ui.toBox:SetPoint("TOPLEFT", parent, "TOPLEFT", labelWidth, -gap)
        local reserve = toSuggest.chevron:GetWidth() + 2
        ui.toBox:SetWidth(math.max(1, width - labelWidth - reserve))
        local safeY = -gap - ui.toBox:GetHeight() - gap
        safeRow.refs.label:ClearAllPoints()
        safeRow.refs.label:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, safeY)
        safeRow.refs.button:ClearAllPoints()
        safeRow.refs.button:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -12, safeY)
        local safeH = -(safeRow.nextY)
        ui.subjectBox:ClearAllPoints()
        ui.subjectBox:SetPoint("TOPLEFT", ui.toBox, "BOTTOMLEFT", 0, -gap - safeH - gap)
        ui.subjectBox:SetPoint("RIGHT", parent, "RIGHT")

        local modes = ui.sendMoneyBtn:GetWidth() + 6 + ui.codBtn:GetWidth()
        local coins = ui.goldBox:GetWidth() + ui.silverBox:GetWidth() + ui.copperBox:GetWidth() + 12
        local actions = ui.clearBtn:GetWidth() + 6 + ui.sendBtn:GetWidth()
        local rowH = math.max(ui.sendBtn:GetHeight(), ui.clearBtn:GetHeight(), ui.sendMoneyBtn:GetHeight(),
            ui.codBtn:GetHeight(), ui.goldBox:GetHeight())
        local leftWidth = modes + SECTION_GAP + coins
        local moneyY = leftWidth + SECTION_GAP + actions > width and rowH + gap or 0
        ui.sendBtn:SetPoint("RIGHT", footer, "BOTTOMRIGHT", 0, rowH / 2)
        ui.goldBox:ClearAllPoints()
        if leftWidth > width then
            ui.goldBox:SetPoint("LEFT", footer, "BOTTOMLEFT", 0, moneyY + rowH / 2)
            moneyY = moneyY + rowH + gap
        else
            ui.goldBox:SetPoint("LEFT", ui.codBtn, "RIGHT", SECTION_GAP, 0)
        end
        ui.sendMoneyBtn:SetPoint("LEFT", footer, "BOTTOMLEFT", 0, moneyY + rowH / 2)
        footer:SetHeight(moneyY + rowH)

        local pitch = SLOT_SIZE + SLOT_GAP
        local count = width >= MAX_SLOTS * pitch - SLOT_GAP and MAX_SLOTS or 6
        if columns == count then return end
        columns = count
        slotRow:SetHeight(math.ceil(MAX_SLOTS / columns) * pitch - SLOT_GAP)
        for i, slot in ipairs(ui.slots) do
            local col = (i - 1) % columns
            local row = math.floor((i - 1) / columns)
            slot:SetPoint("TOPLEFT", slotRow, "TOPLEFT", col * pitch, -row * pitch)
        end
    end
    ui.LayoutActions = LayoutActions
    parent:HookScript("OnSizeChanged", LayoutActions)
    parent:HookScript("OnShow", LayoutActions)
    OneWoW_GUI:AddFontReflow(parent, LayoutActions)
    WireEvents()
    UpdatePostage()
end

--- Compose tab selected or MAIL_SHOW while Compose is current.
function Compose:Activate()
    HideSuggestions()
    ns.NativeSend:Activate("compose")
    ns.NativeSend:ReassertPark()

    if ns.db.global.mail.autoFillLastRecipient and ns.db.global.mail.lastRecipient ~= "" then
        if GetFieldText(ui.toBox) == "" then
            SetFieldText(ui.toBox, ns.db.global.mail.lastRecipient)
        end
    end

    RefreshAllSlots()
    UpdatePostage()
end

--- Leave Compose tab (fields kept for this mailbox visit).
function Compose:Deactivate()
    DismissRecipientDialog()
    HideSuggestions()
    ns.NativeSend:Deactivate("compose")
end

--- Mailbox closed — clear form + tear down native send.
function Compose:OnMailboxClosed()
    HideSuggestions()
    ClearFormFields()
    ns.NativeSend:DeactivateAll()
end

function Compose:OnShow()
    self:Activate()
end

function Compose:OnHide()
    self:Deactivate()
end

function Compose:Refresh()
    RefreshAllSlots()
    UpdatePostage()
end
