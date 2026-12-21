local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.ShipmentsUI = {}
local ShipmentsUI = ns.ShipmentsUI

local mailPanel
local visible = {}
local icons = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\"
local crate = icons .. "_1wUsed\\shipment.png"
local envelope = icons .. "_1wUsed\\others\\Letter-Closed.png"
local trash = icons .. "_1wUsed\\trash.png"

local function Recipient(s)
    if s.targetKind == "role" then
        local role = OneWoW.AltScope:GetRole(s.targetRoleId)
        return role and role.name or L["TARGET_ROLE_PICK"]
    end
    return s.target ~= "" and s.target or L["FARM_MAIL_PICK"]
end

local function Specific(s)
    return s.kind ~= "gold" and s.matchMode == "specific"
end

local function Progress(s)
    if not Specific(s) or #s.items == 0 then return "" end
    local sent, total = 0, 0
    for _, item in ipairs(s.items) do
        sent = sent + (item.sent or 0)
        total = total + item.quantity
    end
    if s.repeatUntilStopped == nil then return string.format("x%d", total) end
    return string.format("%d/%d", sent, total)
end

local function ModeLabel(s)
    if s.mode == "auto" then return L["MODE_AUTO"] end
    if s.mode == "auto_preview" then return L["MODE_AUTO_PREVIEW"] end
    return L["MODE_MANUAL"]
end

local function AttachTooltip(frame, title, body)
    OneWoW_GUI:AttachPlatedTooltip(frame, { tooltipTitle = title, tooltipText = body, tooltipAnchor = "ANCHOR_RIGHT" })
end

--- Thin coin-tinted border (same chrome as Compose money fields).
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

local function SetWidgetEnabled(widget, on)
    if not widget then
        return
    end
    if on then
        widget:Enable()
        widget:SetAlpha(1)
    else
        widget:Disable()
        widget:SetAlpha(0.45)
    end
end

local function Current(panel)
    return panel.selectedId and ns.Shipments:Get(panel.selectedId)
end

local function ReleaseEditorFocus(panel)
    local dw = panel.dw
    if not dw then return end
    dw.targetSuggest:Hide()
    for _, box in ipairs(dw.ruleEditors) do
        if box:HasFocus() then box:ClearFocus() end
    end
end

local nameDialog, deleteDialog, activeDialog

local function CloseDialog(panel)
    if activeDialog and (not panel or activeDialog.owner == panel) then activeDialog.frame:Hide() end
end

local function DialogIsStale(dialog)
    local shipment = dialog.shipment
    return shipment and (ns.Shipments:Get(shipment.id) ~= shipment or shipment.name ~= dialog.originalName
        or (dialog.box and Current(dialog.owner) ~= shipment) or ns.Shipments:IsBusy(shipment.id))
end

local function BindDialog(dialog)
    dialog.frame:HookScript("OnHide", function()
        if activeDialog == dialog then activeDialog = nil end
        dialog.owner, dialog.shipment, dialog.originalName = nil, nil, nil
        dialog.buttons[1]:SetScript("OnClick", nil)
        if dialog.box then
            dialog.box:ClearFocus()
            dialog.box:SetScript("OnEnterPressed", nil)
            dialog.box:SetText("")
        end
    end)
end

local function OpenDialog(dialog, panel, shipment, action, preview, accept)
    CloseDialog()
    if not preview then ReleaseEditorFocus(panel) end
    activeDialog = dialog
    dialog.owner = panel
    dialog.shipment = shipment
    dialog.originalName = shipment and shipment.name
    dialog.titleBar:SetTitle(L["TAB_SHIPMENTS"])
    dialog.buttons[1]:SetFitText(action)
    dialog.buttons[2]:SetFitText(CANCEL)

    -- UI Test replaces click and Enter handlers. Bind both on every open.
    local function Submit()
        if activeDialog ~= dialog or preview then
            dialog.frame:Hide()
            return
        end
        if DialogIsStale(dialog) then
            dialog.frame:Hide()
            panel:Refresh()
            return
        end
        local ok, err = accept()
        if not ok and err then
            UIErrorsFrame:AddMessage(L[err], 1, 0, 0)
            if dialog.box then dialog.box:SetFocus() else dialog.frame:Hide() end
            return
        end
        dialog.frame:Hide()
    end
    dialog.buttons[1]:SetScript("OnClick", Submit)
    if dialog.box then dialog.box:SetScript("OnEnterPressed", Submit) end
    dialog.frame:Show()
    dialog.frame:Raise()
end

local function CancelDialog(frame)
    frame:Hide()
end

local function LayoutNameDialog()
    local dialog = nameDialog
    local pad = ns.Constants.GUI.PADDING
    local gap = OneWoW_GUI:GetSpacing("SM")
    local buttonsWidth = dialog.buttons[1]:GetWidth() + gap + dialog.buttons[2]:GetWidth()
    dialog.frame:SetWidth(math.max(420, buttonsWidth + 2 * pad))
    dialog.box:FitTextInside()
    -- The shared dialog owns both the title bar and the button strip.
    local chrome = dialog.frame:GetHeight() - dialog.contentFrame:GetHeight()
    dialog.frame:SetHeight(chrome + 2 * pad + dialog.prompt:GetStringHeight() + gap + dialog.box:GetHeight())
end

local function BuildNameDialog()
    local dialog = OneWoW_GUI:CreateDialog({
        name = "OneWoW_MailShipmentName",
        title = L["TAB_SHIPMENTS"],
        width = 420,
        height = 160,
        relayout = LayoutNameDialog,
        buttons = {
            { text = L["CREATE"] },
            { text = CANCEL, onClick = CancelDialog },
        },
    })
    local pad = ns.Constants.GUI.PADDING
    local prompt = OneWoW_GUI:CreateFS(dialog.contentFrame, 12)
    prompt:SetPoint("TOPLEFT", pad, -pad)
    prompt:SetPoint("TOPRIGHT", -pad, -pad)
    prompt:SetJustifyH("LEFT")
    prompt:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(prompt, "text", "TEXT_SECONDARY")
    dialog.prompt = prompt
    dialog.box = OneWoW_GUI:CreateEditBox(dialog.contentFrame, {
        showClear = false,
        onEscapePressed = function() dialog.frame:Hide() end,
        onTextChanged = function(text)
            SetWidgetEnabled(dialog.buttons[1], strtrim(text) ~= "")
        end,
    })
    dialog.box:SetPoint("TOPLEFT", prompt, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("SM"))
    dialog.box:SetPoint("TOPRIGHT", prompt, "BOTTOMRIGHT", 0, -OneWoW_GUI:GetSpacing("SM"))
    BindDialog(dialog)
    return dialog
end

--- Preview uses a sample name and never requires a mailbox or saves changes.
---@param rename boolean
---@param preview boolean|nil
---@param panel Frame|nil
function ShipmentsUI:ShowNameDialog(rename, preview, panel)
    local shipment = rename and not preview and Current(panel) or nil
    if rename and not preview and (not shipment or ns.Shipments:IsBusy(shipment.id)) then return end
    nameDialog = nameDialog or BuildNameDialog()
    local dialog = nameDialog
    local action = rename and L["RENAME"] or L["CREATE"]
    dialog.prompt:SetText(rename and L["SHIPMENT_RENAME_ENTER"] or L["SHIPMENT_CREATE_ENTER"])
    OpenDialog(dialog, panel, shipment, action, preview, function()
        local name = dialog.box:GetSearchText()
        if rename then return ns.Shipments:Rename(shipment.id, name) end
        return ns.Shipments:CreateAdvanced(name)
    end)
    LayoutNameDialog()
    dialog.box:SetText(rename and (preview and L["TAB_SHIPMENTS"] or shipment.name) or "")
    OneWoW_GUI:BindThemeColor(dialog.box, "text", "TEXT_PRIMARY")
    SetWidgetEnabled(dialog.buttons[1], strtrim(dialog.box:GetSearchText()) ~= "")
    dialog.box:SetFocus()
    if rename then dialog.box:HighlightText() end
end

--- The row can be recycled while its confirmation is open.
---@param preview boolean|nil
---@param panel Frame|nil
---@param id string|nil
function ShipmentsUI:ShowDeleteDialog(preview, panel, id)
    local shipment = not preview and ns.Shipments:Get(id) or nil
    if not preview and (not shipment or ns.Shipments:IsBusy(id)) then return end
    if not deleteDialog then
        deleteDialog = OneWoW_GUI:CreateConfirmDialog({
            name = "OneWoW_MailShipmentDelete",
            addonTitle = L["TAB_SHIPMENTS"],
            title = DELETE,
            buttons = {
                { text = DELETE, danger = true },
                { text = CANCEL, onClick = CancelDialog },
            },
        })
        BindDialog(deleteDialog)
    end
    local name = preview and L["TAB_SHIPMENTS"] or shipment.name or shipment.id
    deleteDialog.messageLabel:SetText(string.format(L["SHIPMENT_DELETE_CONFIRM"], name))
    OpenDialog(deleteDialog, panel, shipment, DELETE, preview, function()
        return ns.Shipments:Delete(shipment.id)
    end)
end

local function AcquireListRow(panel, index)
    if panel.rows[index] then return panel.rows[index] end
    local row
    row = OneWoW_GUI:CreateListingRow(panel.split.listScrollChild, {
        linesSize = 3, icon = true, statusDot = true,
        zebraIndex = index,
        optionalIcons = { {
            iconTexture = trash, tint = true, size = 18, tooltipTitle = DELETE,
            onClick = function() ShipmentsUI:ShowDeleteDialog(false, panel, row.shipmentId) end,
        } },
        onClick = function(myself)
            if panel.selectedId == myself.shipmentId then return end
            CloseDialog(panel)
            ReleaseEditorFocus(panel)
            panel:Refresh(myself.shipmentId)
        end,
    })
    row.typeIcon = row:CreateTexture(nil, "OVERLAY")
    row.typeIcon:SetSize(16, 16)
    row._leading = row.typeIcon
    row:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(myself.label:GetText(), r, g, b)
        r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        GameTooltip:AddLine(myself.summary, r, g, b, true)
        GameTooltip:Show()
    end)
    row:HookScript("OnLeave", GameTooltip_Hide)
    panel.rows[index] = row
    return row
end

---@param shipment table
---@return table|nil
function ShipmentsUI:GetIconDesign(shipment)
    if shipment.iconDesign then return shipment.iconDesign end
    local id = shipment.targetRoleId
    if shipment.targetKind == "role" and id and id ~= "" and OneWoW.AltScope:GetRole(id) then
        return OneWoW_GUI:GetIconSlot("mail:role:" .. id)
    end
    return nil
end

local function LayoutList(panel)
    local split = panel.split
    local child = split.listScrollChild
    local scroll = split.listScrollFrame
    local rowH = OneWoW_GUI:ListingRowHeight(3, true)
    local y, selectedY = 5, nil
    for _, row in ipairs(panel.rows) do
        if not row:IsShown() then break end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", child, "TOPLEFT", 4, -y)
        row:SetPoint("TOPRIGHT", child, "TOPRIGHT", -4, -y)
        row:Layout()
        if row.shipmentId == panel.selectedId then selectedY = y end
        y = y + rowH + 3
    end
    child:SetHeight(y + 2)
    scroll:UpdateScrollChildRect()
    if selectedY and panel.listedId ~= panel.selectedId then
        local top = scroll:GetVerticalScroll()
        local bottom = selectedY + rowH + 5
        if selectedY < top then
            scroll:SetVerticalScroll(selectedY - 5)
        elseif bottom > top + scroll:GetHeight() then
            scroll:SetVerticalScroll(math.max(0, bottom - scroll:GetHeight()))
        end
    end
    panel.listedId = panel.selectedId
end

local function RefreshList(panel)
    local shipments = ns.db.global.mail.shipments
    for index, s in ipairs(shipments) do
        local row = AcquireListRow(panel, index)
        row.shipmentId = s.id
        row:SetActive(s.id == panel.selectedId)
        SetWidgetEnabled(row.optionalIcons[1], not ns.Shipments:IsBusy(s.id))
        if s.mode == "auto" then
            row.dot:SetStatus(true)
        elseif s.mode == "auto_preview" then
            OneWoW_GUI:BindThemeColor(row.dot, "vertex", "TEXT_WARNING")
        else
            OneWoW_GUI:BindThemeColor(row.dot, "vertex", "TEXT_MUTED")
        end
        local recipient, progress = Recipient(s), Progress(s)
        local status = progress ~= "" and (progress .. "  |  " .. ModeLabel(s)) or ModeLabel(s)
        row.summary = (s.quick and L["SHIPMENT_QUICK"] or L["SHIPMENT_ADVANCED"]) .. "\n" .. recipient .. "\n" .. status
        row:SetText(1, s.name or s.id)
        row:SetText(2, recipient)
        row:SetText(3, status)
        row.typeIcon:SetTexture(s.quick and crate or envelope)
        local canvas = OneWoW_GUI:ApplyIconDesign(row, ShipmentsUI:GetIconDesign(s), row.icon:GetWidth())
        local single = Specific(s) and #s.items == 1 and s.items[1]
        row:SetIcon(not canvas and (single and C_Item.GetItemIconByID(single.itemID) or crate) or nil)
        if canvas then
            canvas:ClearAllPoints()
            canvas:SetPoint("CENTER", row.icon, "CENTER")
        end
        row:Show()
    end
    for index = #shipments + 1, #panel.rows do
        panel.rows[index]:Hide()
        panel.rows[index].shipmentId = nil
    end
    LayoutList(panel)
end

local function RefreshRoleIcon(panel)
    local dw, s = panel.dw, Current(panel)
    local id = s and s.targetRoleId
    local valid = id and id ~= "" and OneWoW.AltScope:GetRole(id)
    dw.roleDesigner:SetShown(not not valid)
    local design = valid and OneWoW_GUI:GetIconSlot("mail:role:" .. id) or nil
    local canvas = OneWoW_GUI:ApplyIconDesign(dw.roleDesigner, design, 18)
    if canvas then
        canvas:ClearAllPoints()
        canvas:SetPoint("LEFT", dw.roleDesigner, "RIGHT", 6, 0)
    end
end

-- Keep every action visible, reserving only the rows that its column needs.
local function LayoutActions(buttons, anchor, point, width)
    local gap = OneWoW_GUI:GetSpacing("XS")
    local x, y, rowHeight = 0, gap, 0
    for _, button in ipairs(buttons) do
        rowHeight = math.max(rowHeight, button:GetHeight())
    end
    for _, button in ipairs(buttons) do
        local w = button:GetWidth()
        if x > 0 and x + w > width then
            x, y = 0, y + rowHeight + gap
        end
        button:ClearAllPoints()
        button:SetPoint("LEFT", anchor, point, x, -y - rowHeight / 2)
        x = x + w + gap
    end
    return y + rowHeight + gap
end

-- Each host keeps its own editor, item draft, scroll position and pending actions.
local function BuildDetail(host)
    local split = host.split
    local detailFrame = split.detailPanel
    local dw = { binding = true, revision = 0 }
    host.dw = dw

    local function Editable()
        local s = Current(host)
        if s and s == dw.bound and not dw.binding and visible[host] and not ns.Shipments:IsBusy(s.id) then
            return s
        end
    end

    dw.empty = OneWoW_GUI:CreateFS(detailFrame, 12)
    dw.empty:SetPoint("TOPLEFT", detailFrame, "TOPLEFT", 8, -8)
    dw.empty:SetPoint("TOPRIGHT", detailFrame, "TOPRIGHT", -8, -8)
    dw.empty:SetJustifyH("LEFT")
    dw.empty:SetText(L["SHIPMENT_SELECT"])
    dw.empty:Hide()

    -- Preview and Send stay outside the scrolling form.
    local parent = detailFrame:GetParent()
    local footer = OneWoW_GUI:CreateLayoutFrame(parent)
    footer:SetPoint("TOPLEFT", detailFrame, "BOTTOMLEFT")
    footer:SetPoint("TOPRIGHT", detailFrame, "BOTTOMRIGHT")
    dw.footer = footer

    local content = split.detailScrollChild
    dw.detailScroll = split.detailScrollFrame

    local summary = OneWoW_GUI:CreateFrame(content, {
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    local route = OneWoW_GUI:CreateFrame(content, {
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    local schedule = OneWoW_GUI:CreateFrame(content, {
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    local rules = OneWoW_GUI:CreateFrame(content, {
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    local preview = OneWoW_GUI:CreateFrame(content, {
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    preview:Hide()
    local function LayoutDetails()
        if dw.binding or content:GetWidth() <= 1 then return end
        local cards = summary:IsShown() and { summary } or { route, schedule, rules }
        if preview:IsShown() then tinsert(cards, preview) end
        OneWoW_GUI:LayoutSettingsCards(content, cards)
    end
    dw.LayoutDetails = LayoutDetails

    local function Changed(s)
        dw.revision = dw.revision + 1
        if preview:IsShown() then
            preview:Hide()
            LayoutDetails()
        end
        ns.Shipments:Changed(s, host)
    end

    local function SetField(key, value)
        local s = Editable()
        if not s or s[key] == value then return false end
        if Specific(s) and (key == "target" or (key == "repeatUntilStopped" and not value)) then
            for i, item in ipairs(s.items) do
                item.sent = 0
                dw.draft[i].sent = 0
            end
        end
        s[key] = value
        Changed(s)
        return true
    end

    local function RebindRule(key, value)
        ReleaseEditorFocus(host)
        local s = Editable()
        if not s then return end
        if s[key] ~= value then
            -- A new rule type must not inherit permission to send a different
            -- payload automatically (especially switching from items to gold).
            if s.mode == "auto" then s.mode = "auto_preview" end
            s[key] = value
            if key == "matchMode" and value == "specific" and not s.items then s.items = {} end
            if not Specific(s) or s.targetKind == "role" then s.repeatUntilStopped = nil end
            if not Specific(s) then
                local capped = s.kind == "gold" and s.maxCopperEnabled or (s.kind ~= "gold" and s.maxQtyEnabled)
                if not capped then s.restock = false end
            end
            Changed(s)
        end
        host:Refresh()
    end

    local summaryText = OneWoW_GUI:CreateFS(summary, 12)
    summaryText:SetJustifyH("LEFT")
    summaryText:SetWordWrap(true)
    summaryText:SetNonSpaceWrap(true)
    OneWoW_GUI:BindThemeColor(summaryText, "text", "TEXT_PRIMARY")
    local edit = OneWoW_GUI:CreateFitTextButton(summary, {
        text = EDIT, height = ns.Constants.GUI.BUTTON_HEIGHT,
        onClick = function()
            local s = Editable()
            if s and s.quick then ns.QuickShipment:Open(nil, nil, host, s) end
        end,
    })
    local convert = OneWoW_GUI:CreateFitTextButton(summary, {
        text = L["SHIPMENT_CONVERT"], height = ns.Constants.GUI.BUTTON_HEIGHT,
        onClick = function()
            local s = Editable()
            if not s or not s.quick then return end
            local ok, err = ns.Shipments:Convert(s.id)
            if not ok then UIErrorsFrame:AddMessage(L[err], 1, 0, 0) end
        end,
    })
    local summaryRows = {}
    function dw.BindSummary(s, busy)
        local compact = busy or s.quick == true
        summary:SetShown(compact)
        route:SetShown(not compact)
        schedule:SetShown(not compact)
        rules:SetShown(not compact)
        if not compact then return end
        local lines = { s.name or s.id }
        if s.sender then tinsert(lines, string.format(L["FARM_MAIL_FROM"], s.sender)) end
        tinsert(lines, TARGET .. ": " .. Recipient(s))
        tinsert(lines, ModeLabel(s))
        if s.repeatUntilStopped ~= nil then
            tinsert(lines, s.repeatUntilStopped and L["FARM_MAIL_STOPPED"] or L["FARM_MAIL_FILLED"])
        end
        if s.restock then tinsert(lines, L["FARM_MAIL_RESTOCK"]) end
        if busy then tinsert(lines, L["FARM_MAIL_BUSY"]) end
        summaryText:SetText(table.concat(lines, "\n"))
        edit:SetShown(not busy)
        convert:SetShown(not busy)
        local count = Specific(s) and #s.items or 0
        for i = 1, count do
            local item = s.items[i]
            local row = summaryRows[i]
            if not row then
                row = OneWoW_GUI:CreateLayoutFrame(summary)
                row.icon = OneWoW_GUI:CreateSkinnedIcon(row, { size = 32 })
                row.icon:SetPoint("LEFT")
                row.label = OneWoW_GUI:CreateFS(row, 12)
                row.label:SetJustifyH("LEFT")
                row.label:SetWordWrap(true)
                row.label:SetNonSpaceWrap(true)
                row.label:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
                OneWoW_GUI:BindThemeColor(row.label, "text", "TEXT_PRIMARY")
                summaryRows[i] = row
            end
            OneWoW_GUI:UpdateIconTexture(row.icon, C_Item.GetItemIconByID(item.itemID) or crate)
            local qty = s.repeatUntilStopped == nil and string.format("x%d", item.quantity)
                or string.format("%d/%d", item.sent or 0, item.quantity)
            row.label:SetText(ns.ItemLabel.ResolveLabel(item.itemID, nil) .. "  |  " .. qty)
            row:Show()
        end
        for i = count + 1, #summaryRows do summaryRows[i]:Hide() end
    end

    local designer = OneWoW_GUI:CreateFitTextButton(route, {
        text = L["ICON_DESIGNER"],
        height = ns.Constants.GUI.BUTTON_HEIGHT,
        onClick = function()
            local shipment = Editable()
            if not shipment then return end
            local revision = dw.revision
            OneWoW_GUI:ShowIconPickerDialog({
                current = shipment.iconDesign,
                allowClear = true,
                onAccept = function(design)
                    if revision ~= dw.revision or Editable() ~= shipment or shipment.iconDesign == design then return end
                    shipment.iconDesign = design
                    Changed(shipment)
                    RefreshList(host)
                end,
            })
        end,
    })
    dw.nameFs = OneWoW_GUI:CreateFS(route, 14)
    dw.nameFs:SetJustifyH("LEFT")
    dw.nameFs:SetWordWrap(true)
    dw.nameFs:SetNonSpaceWrap(true)
    OneWoW_GUI:BindThemeColor(dw.nameFs, "text", "TEXT_ACCENT")

    local modeChoices = {
        { value = "manual", text = L["MODE_MANUAL"], tooltip = L["TT_MODE_MANUAL"] },
        { value = "auto_preview", text = L["MODE_AUTO_PREVIEW"], tooltip = L["TT_MODE_AUTO_PREVIEW"] },
        { value = "auto", text = L["MODE_AUTO"], tooltip = L["TT_MODE_AUTO"] },
    }
    local frequencyChoices = {
        { value = "session", text = L["FREQ_SESSION"], tooltip = L["TT_FREQ_SESSION"] },
        { value = "visit", text = L["FREQ_VISIT"], tooltip = L["TT_FREQ_VISIT"] },
    }
    local function ScheduleField(key, title, choices)
        local label = OneWoW_GUI:CreateFS(schedule, 12)
        label:SetText(title)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_ACCENT")
        local dropdown = OneWoW_GUI:CreateDropdown(schedule, { height = ns.Constants.GUI.BUTTON_HEIGHT })
        local function Bind(value)
            local selected = choices[1]
            for _, choice in ipairs(choices) do
                if choice.value == value then selected = choice end
            end
            dropdown._activeValue = selected.value
            dropdown._text:SetText(selected.text)
        end
        OneWoW_GUI:AttachFilterMenu(dropdown, {
            searchable = false,
            menuHeight = 120,
            buildItems = function() return choices end,
            getActiveValue = function() return dropdown._activeValue end,
            onSelect = function(value)
                local s = Editable()
                if not s or not SetField(key, value) then return end
                Bind(value)
                if key == "mode" then RefreshList(host) end
                LayoutDetails()
            end,
        })
        return label, dropdown, Bind
    end
    local modeLabel, mode, bindMode = ScheduleField("mode", L["SHIPMENT_MODE"], modeChoices)
    local freqLabel, frequency, bindFrequency = ScheduleField("frequency", L["SHIPMENT_FREQUENCY"], frequencyChoices)
    function dw.BindSchedule(s)
        bindMode(s.mode)
        bindFrequency(s.frequency)
    end

    dw.kindLabel = OneWoW_GUI:CreateFS(rules, 12)
    OneWoW_GUI:BindThemeColor(dw.kindLabel, "text", "TEXT_ACCENT")
    dw.kindButtons = {}
    function dw.SetKindChecked(kind)
        for key, cb in pairs(dw.kindButtons) do
            cb:SetChecked(key == kind)
        end
    end
    do
        for _, def in ipairs({
            { key = "items", label = L["KIND_ITEMS"], tt = L["TT_KIND_ITEMS"] },
            { key = "gold", label = L["KIND_GOLD"], tt = L["TT_KIND_GOLD"] },
        }) do
            local cb = OneWoW_GUI:CreateCheckbox(rules, {
                label = def.label, wrap = true, onClick = function() RebindRule("kind", def.key) end,
            })
            AttachTooltip(cb, def.label, def.tt)
            dw.kindButtons[def.key] = cb
        end
    end

    -- Shared target (both kinds): Character name or Alt role.
    dw.targetLabel = OneWoW_GUI:CreateFS(route, 12)
    dw.targetLabel:SetText(TARGET)
    OneWoW_GUI:BindThemeColor(dw.targetLabel, "text", "TEXT_ACCENT")
    AttachTooltip(dw.targetLabel, TARGET, L["TT_SHIPMENT_TARGET"])

    dw.targetKindButtons = {}
    function dw.SetTargetKindChecked(kind)
        for key, cb in pairs(dw.targetKindButtons) do
            cb:SetChecked(key == kind)
        end
    end
    do
        for _, def in ipairs({
            { key = "char", label = CHARACTER, tt = L["TT_TARGET_KIND_CHAR"] },
            { key = "role", label = ROLE, tt = L["TT_TARGET_KIND_ROLE"] },
        }) do
            local cb = OneWoW_GUI:CreateCheckbox(route, {
                label = def.label, wrap = true, onClick = function() RebindRule("targetKind", def.key) end,
            })
            AttachTooltip(cb, def.label, def.tt)
            dw.targetKindButtons[def.key] = cb
        end
    end

    dw.targetBox = OneWoW_GUI:CreateEditBox(route, {
        width = 280,
        height = 24,
        placeholderText = "",
        showClear = true,
    })
    local function CommitTarget(text)
        local s = Editable()
        if not s or s.quick or s.targetKind == "role" or text ~= dw.targetSuggest:GetText() then return end
        if text ~= ns.AddressBook:NormalizeRecipient(s.target) and SetField("target", text) then
            RefreshList(host)
        end
        dw.SyncActionButtons()
    end
    dw.targetSuggest = ns.AddressSuggest:Attach(dw.targetBox, { onCommit = CommitTarget })
    dw.targetBox:HookScript("OnTextChanged", function(_, userInput)
        if userInput then dw.SyncActionButtons() end
    end)
    dw.targetBox:HookScript("OnEditFocusLost", function()
        CommitTarget(dw.targetSuggest:GetText())
    end)
    AttachTooltip(dw.targetBox, TARGET, L["TT_SHIPMENT_TARGET"])

    local DISTRIBUTE_LABELS = {
        fill_first = L["ROLE_DIST_FILL"],
        round_robin = L["ROLE_DIST_RR"],
        equal_split = L["ROLE_DIST_EQUAL"],
    }
    local CROSS_LABELS = {
        send = L["CROSS_REALM_SEND"],
        cancel = L["CROSS_REALM_CANCEL"],
        warbound = L["CROSS_REALM_WARBAND"],
    }

    dw.roleDropdown = OneWoW_GUI:CreateDropdown(route, {
        width = 200,
        height = 24,
        text = L["TARGET_ROLE_PICK"],
    })
    dw.roleDesigner = OneWoW_GUI:CreateFitTextButton(dw.roleDropdown, {
        text = L["ICON_DESIGNER"],
        height = ns.Constants.GUI.BUTTON_HEIGHT,
        onClick = function()
            local shipment = Editable()
            local id = shipment and shipment.targetRoleId
            if not id or id == "" then return end
            OneWoW_GUI:ShowIconSlotPicker("mail:role:" .. id, {
                allowClear = true,
                onAccept = function()
                    ShipmentsUI:RefreshVisible()
                end,
            })
        end,
    })
    dw.roleDesigner:SetPoint("LEFT", dw.roleDropdown, "RIGHT", 6, 0)
    OneWoW_GUI:AttachFilterMenu(dw.roleDropdown, {
        searchable = false,
        menuHeight = 200,
        buildItems = function()
            local items = {}
            for _, role in ipairs(OneWoW.AltScope:GetRolesSorted()) do
                tinsert(items, {
                    text = role.name or role.id,
                    value = role.id,
                })
            end
            if #items == 0 then
                tinsert(items, { text = L["TARGET_ROLE_NONE"], value = "" })
            end
            return items
        end,
        onSelect = function(value, text)
            if not SetField("targetRoleId", value or "") then return end
            dw.roleDropdown._text:SetText(text)
            dw.roleDropdown._activeValue = value
            RefreshRoleIcon(host)
            LayoutDetails()
            RefreshList(host)
            dw.SyncActionButtons()
        end,
        getActiveValue = function()
            local s = Current(host)
            return s and s.targetRoleId or nil
        end,
    })
    AttachTooltip(dw.roleDropdown, ROLE, L["TT_TARGET_KIND_ROLE"])


    dw.crossLabel = OneWoW_GUI:CreateFS(route, 11)
    dw.crossLabel:SetText(L["CROSS_REALM"] .. ":")
    AttachTooltip(dw.crossLabel, L["CROSS_REALM"], L["TT_CROSS_REALM"])

    dw.crossDropdown = OneWoW_GUI:CreateDropdown(route, {
        width = 220,
        height = 24,
        text = CROSS_LABELS.send,
    })
    OneWoW_GUI:AttachFilterMenu(dw.crossDropdown, {
        searchable = false,
        menuHeight = 100,
        buildItems = function()
            return {
                { text = CROSS_LABELS.send, value = "send", tooltip = L["TT_CROSS_REALM_SEND"] },
                { text = CROSS_LABELS.cancel, value = "cancel", tooltip = L["TT_CROSS_REALM_CANCEL"] },
                { text = CROSS_LABELS.warbound, value = "warbound", tooltip = L["TT_CROSS_REALM_WARBAND"] },
            }
        end,
        onSelect = function(value, text)
            if not SetField("crossRealm", value) then return end
            dw.crossDropdown._text:SetText(text)
            dw.crossDropdown._activeValue = value
            LayoutDetails()
        end,
        getActiveValue = function()
            local s = Current(host)
            return (s and s.crossRealm) or "send"
        end,
    })
    AttachTooltip(dw.crossDropdown, L["CROSS_REALM"], L["TT_CROSS_REALM"])

    dw.distLabel = OneWoW_GUI:CreateFS(route, 11)
    dw.distLabel:SetText(L["ROLE_DISTRIBUTE"] .. ":")
    AttachTooltip(dw.distLabel, L["ROLE_DISTRIBUTE"], L["TT_ROLE_DISTRIBUTE"])

    dw.distDropdown = OneWoW_GUI:CreateDropdown(route, {
        width = 220,
        height = 24,
        text = DISTRIBUTE_LABELS.fill_first,
    })
    OneWoW_GUI:AttachFilterMenu(dw.distDropdown, {
        searchable = false,
        menuHeight = 100,
        buildItems = function()
            return {
                { text = DISTRIBUTE_LABELS.fill_first, value = "fill_first", tooltip = L["TT_ROLE_DIST_FILL"] },
                { text = DISTRIBUTE_LABELS.round_robin, value = "round_robin", tooltip = L["TT_ROLE_DIST_RR"] },
                { text = DISTRIBUTE_LABELS.equal_split, value = "equal_split", tooltip = L["TT_ROLE_DIST_EQUAL"] },
            }
        end,
        onSelect = function(value, text)
            if not SetField("roleDistribute", value) then return end
            dw.distDropdown._text:SetText(text)
            dw.distDropdown._activeValue = value
            LayoutDetails()
        end,
        getActiveValue = function()
            local s = Current(host)
            return (s and s.roleDistribute) or "fill_first"
        end,
    })
    AttachTooltip(dw.distDropdown, L["ROLE_DISTRIBUTE"], L["TT_ROLE_DISTRIBUTE"])

    function dw.SyncTargetKind()
        local role = dw.targetKindButtons.role:GetChecked()
        dw.targetBox:SetShown(not role)
        dw.targetSuggest.chevron:SetShown(not role)
        if role then dw.targetSuggest:Hide() end
        dw.roleDropdown:SetShown(role)
        dw.distLabel:SetShown(role)
        dw.distDropdown:SetShown(role)
        LayoutDetails()
    end

    local function BindNumber(box, key, scale)
        box:SetNumeric(true)
        local function Commit()
            SetField(key, (tonumber(box:GetSearchText()) or 0) * scale)
        end
        box:HookScript("OnTextChanged", function(_, userInput)
            if userInput then Commit() end
        end)
        if box.clearButton then box.clearButton:HookScript("OnClick", Commit) end
    end

    local function ToggleCap(key, checked)
        ReleaseEditorFocus(host)
        local s = Editable()
        if not s then return end
        s[key] = checked
        if not checked then s.restock = false end
        Changed(s)
        host:Refresh()
    end

    dw.itemPanel = OneWoW_GUI:CreateLayoutFrame(rules)
    dw.specific = OneWoW_GUI:CreateCheckbox(rules, {
        label = L["SHIPMENT_SPECIFIC"], wrap = true,
        onClick = function() RebindRule("matchMode", "specific") end,
    })
    dw.search = OneWoW_GUI:CreateCheckbox(rules, {
        label = L["SHIPMENT_SEARCH"], wrap = true,
        onClick = function() RebindRule("matchMode", "search") end,
    })
    dw.untilFilled = OneWoW_GUI:CreateCheckbox(dw.itemPanel, {
        label = L["FARM_MAIL_FILLED"], wrap = true,
        onClick = function(myself)
            local s = Editable()
            if not s or not Specific(s) or s.targetKind == "role" then return end
            if SetField("repeatUntilStopped", not myself:GetChecked()) then RefreshList(host) end
        end,
    })
    -- The item widget mutates before notifying. Never expose a live queued order to it.
    dw.items = ns.ShipmentItems:Create(dw.itemPanel, function()
        local s = Editable()
        if not s or s.quick or not Specific(s) then return end
        s.items = CopyTable(dw.draft)
        Changed(s)
        RefreshList(host)
        LayoutDetails()
    end)
    dw.matchLabel = OneWoW_GUI:CreateFS(dw.itemPanel, 11)
    dw.matchLabel:SetText(L["SHIPMENT_MATCH"] .. ":")
    AttachTooltip(dw.matchLabel, L["SHIPMENT_MATCH"], L["TT_SHIPMENT_MATCH"])

    dw.matchBox = OneWoW_GUI:CreateEditBox(dw.itemPanel, {
        width = 360,
        height = 24,
        placeholderText = "",
    })
    dw.matchBox:HookScript("OnEnterPressed", function(myself) myself:ClearFocus() end)
    local function CommitMatch()
        local s = Editable()
        local text = dw.matchBox:GetSearchText()
        if s and text ~= (s.match or "") then SetField("match", text) end
    end
    dw.matchBox:HookScript("OnEditFocusLost", CommitMatch)
    if dw.matchBox.clearButton then dw.matchBox.clearButton:HookScript("OnClick", CommitMatch) end
    AttachTooltip(dw.matchBox, L["SHIPMENT_MATCH"], L["TT_SHIPMENT_MATCH"])

    dw.keepLabel = OneWoW_GUI:CreateFS(dw.itemPanel, 12)
    dw.keepLabel:SetText(L["SHIPMENT_KEEP"] .. ":")
    AttachTooltip(dw.keepLabel, L["SHIPMENT_KEEP"], L["TT_SHIPMENT_KEEP"])

    dw.keepBox = OneWoW_GUI:CreateEditBox(dw.itemPanel, {
        width = 56,
        height = 22,
        placeholderText = "0",
    })
    BindNumber(dw.keepBox, "keepQty", 1)
    AttachTooltip(dw.keepBox, L["SHIPMENT_KEEP"], L["TT_SHIPMENT_KEEP"])

    dw.maxEnable = OneWoW_GUI:CreateCheckbox(dw.itemPanel, {
        wrap = true,
        label = L["SHIPMENT_MAX"] .. ":",
        onClick = function(myself) ToggleCap("maxQtyEnabled", not not myself:GetChecked()) end,
    })
    AttachTooltip(dw.maxEnable, L["SHIPMENT_MAX"], L["TT_SHIPMENT_MAX"])

    dw.maxBox = OneWoW_GUI:CreateEditBox(dw.itemPanel, {
        width = 56,
        height = 22,
        placeholderText = "0",
    })
    BindNumber(dw.maxBox, "maxQty", 1)
    AttachTooltip(dw.maxBox, L["SHIPMENT_MAX"], L["TT_SHIPMENT_MAX"])

    dw.restock = OneWoW_GUI:CreateCheckbox(dw.itemPanel, {
        wrap = true,
        label = L["SHIPMENT_RESTOCK"],
        onClick = function(myself)
            if SetField("restock", not not myself:GetChecked()) then LayoutDetails() end
        end,
    })
    AttachTooltip(dw.restock, L["SHIPMENT_RESTOCK"], L["TT_SHIPMENT_RESTOCK"])

    dw.restockSourcesLabel = OneWoW_GUI:CreateFS(dw.itemPanel, 11)
    dw.restockSourcesLabel:SetText(L["SHIPMENT_RESTOCK_SOURCES"] .. ":")
    AttachTooltip(dw.restockSourcesLabel, L["SHIPMENT_RESTOCK_SOURCES"], L["TT_SHIPMENT_RESTOCK_SOURCES"])

    dw.restockSourceButtons = {}
    for _, def in ipairs({
        { key = "bags", label = HUD_EDIT_MODE_BAGS_LABEL },
        { key = "bank", label = BANK },
        { key = "warband", label = ACCOUNT_BANK_PANEL_TITLE },
        { key = "guild", label = GUILD_BANK },
    }) do
        local cb = OneWoW_GUI:CreateCheckbox(dw.itemPanel, {
            label = def.label, wrap = true,
            onClick = function(myself)
                local s = Editable()
                if not s then return end
                s.restockSources = ns:NormalizeRestockSources(s.restockSources)
                s.restockSources[def.key] = not not myself:GetChecked()
                Changed(s)
            end,
        })
        AttachTooltip(cb, def.label, L["TT_SHIPMENT_RESTOCK_SOURCES"])
        dw.restockSourceButtons[def.key] = cb
    end
    dw.goldPanel = OneWoW_GUI:CreateLayoutFrame(rules)
    dw.goldPanel:Hide()

    dw.goldKeepLabel = OneWoW_GUI:CreateFS(dw.goldPanel, 12)
    dw.goldKeepLabel:SetText(L["SHIPMENT_GOLD_KEEP"] .. ":")
    AttachTooltip(dw.goldKeepLabel, L["SHIPMENT_GOLD_KEEP"], L["TT_SHIPMENT_GOLD_KEEP"])

    dw.goldKeepBox = OneWoW_GUI:CreateEditBox(dw.goldPanel, {
        width = 80,
        height = 22,
        placeholderText = GOLD_AMOUNT_SYMBOL,
    })
    BindNumber(dw.goldKeepBox, "keepCopper", 10000)
    StyleMoneyBox(dw.goldKeepBox, ns.Constants.MONEY_COLORS.GOLD)
    AttachTooltip(dw.goldKeepBox, L["SHIPMENT_GOLD_KEEP"], L["TT_SHIPMENT_GOLD_KEEP"])

    dw.goldMaxEnable = OneWoW_GUI:CreateCheckbox(dw.goldPanel, {
        wrap = true,
        label = L["SHIPMENT_GOLD_MAX"] .. ":",
        onClick = function(myself) ToggleCap("maxCopperEnabled", not not myself:GetChecked()) end,
    })
    AttachTooltip(dw.goldMaxEnable, L["SHIPMENT_GOLD_MAX"], L["TT_SHIPMENT_GOLD_MAX"])

    dw.goldMaxBox = OneWoW_GUI:CreateEditBox(dw.goldPanel, {
        width = 80,
        height = 22,
        placeholderText = GOLD_AMOUNT_SYMBOL,
    })
    BindNumber(dw.goldMaxBox, "maxCopper", 10000)
    StyleMoneyBox(dw.goldMaxBox, ns.Constants.MONEY_COLORS.GOLD)
    AttachTooltip(dw.goldMaxBox, L["SHIPMENT_GOLD_MAX"], L["TT_SHIPMENT_GOLD_MAX"])

    dw.goldRestock = OneWoW_GUI:CreateCheckbox(dw.goldPanel, {
        wrap = true,
        label = L["SHIPMENT_GOLD_RESTOCK"] .. ":",
        onClick = function(myself)
            local s = Editable()
            if not s then return end
            s.restock = not not myself:GetChecked()
            if s.restock and (s.restockCopper or 0) == 0 and (s.maxCopper or 0) > 0 then
                s.restockCopper = s.maxCopper
                dw.goldRestockBox:SetText(tostring(math.floor(s.restockCopper / 10000)))
            end
            SetWidgetEnabled(dw.goldRestockBox, s.restock)
            Changed(s)
        end,
    })
    AttachTooltip(dw.goldRestock, L["SHIPMENT_GOLD_RESTOCK"], L["TT_SHIPMENT_GOLD_RESTOCK"])

    dw.goldRestockBox = OneWoW_GUI:CreateEditBox(dw.goldPanel, {
        width = 80,
        height = 22,
        placeholderText = GOLD_AMOUNT_SYMBOL,
    })
    BindNumber(dw.goldRestockBox, "restockCopper", 10000)
    StyleMoneyBox(dw.goldRestockBox, ns.Constants.MONEY_COLORS.GOLD)
    AttachTooltip(dw.goldRestockBox, L["SHIPMENT_GOLD_RESTOCK"], L["TT_SHIPMENT_GOLD_RESTOCK"])
    local previewTitle = OneWoW_GUI:CreateFS(preview, 12)
    previewTitle:SetText(PREVIEW)
    OneWoW_GUI:BindThemeColor(previewTitle, "text", "TEXT_ACCENT")
    local previewLines = {}
    local function SetPreviewRows(rows)
        preview:SetShown(#rows > 0)
        for i, row in ipairs(rows) do
            local line = previewLines[i]
            if not line then
                line = OneWoW_GUI:CreateFS(preview, 11)
                line:SetJustifyH("LEFT")
                line:SetWordWrap(true)
                local hit = OneWoW_GUI:CreateLayoutFrame(preview)
                hit:SetAllPoints(line)
                hit:EnableMouse(true)
                hit:SetScript("OnEnter", function(myself)
                    GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
                    local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                    GameTooltip:SetText(myself.title, r, g, b)
                    if myself.body and myself.body ~= "" then
                        r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                        GameTooltip:AddLine(myself.body, r, g, b, true)
                    end
                    GameTooltip:Show()
                end)
                hit:SetScript("OnLeave", GameTooltip_Hide)
                line.hit = hit
                previewLines[i] = line
            end
            line:SetText(row.text)
            OneWoW_GUI:BindThemeColor(line, "text", row.warning and "TEXT_WARNING" or "TEXT_PRIMARY")
            line.hit.title, line.hit.body = row.tipTitle, row.tipBody
            line.hit:SetShown(row.tipTitle ~= nil)
            line:Show()
        end
        for i = #rows + 1, #previewLines do
            previewLines[i]:Hide()
            previewLines[i].hit:Hide()
        end
        LayoutDetails()
    end
    dw.SetPreviewRows = SetPreviewRows

    local pad = ns.Constants.GUI.PADDING
    local gap = OneWoW_GUI:GetSpacing("SM")
    local small = OneWoW_GUI:GetSpacing("XS")

    function summary:Measure()
        local width = math.max(1, self:GetWidth() - 2 * pad)
        summaryText:SetWidth(width)
        summaryText:SetPoint("TOPLEFT", pad, -pad)
        local y = pad + summaryText:GetStringHeight() + gap
        for _, row in ipairs(summaryRows) do
            if not row:IsShown() then break end
            row:SetWidth(width)
            row.label:SetWidth(math.max(1, width - row.icon:GetWidth() - 6))
            row:SetHeight(math.max(row.icon:GetHeight(), row.label:GetStringHeight()))
            row:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -y)
            y = y + row:GetHeight() + gap
        end
        if edit:IsShown() then
            local x = 0
            for _, button in ipairs({ edit, convert }) do
                if x > 0 and x + button:GetWidth() > width then
                    x, y = 0, y + edit:GetHeight() + small
                end
                button:SetPoint("TOPLEFT", self, "TOPLEFT", pad + x, -y)
                x = x + button:GetWidth() + small
            end
            y = y + convert:GetHeight() + gap
        end
        return y - gap + pad
    end

    -- Pair short choices with their heading. Long translations get their own row.
    local function ChoiceRow(host, y, width, label, first, second)
        local col = (width - pad) / 2
        for _, cb in ipairs({ first, second }) do
            local textWidth = OneWoW_GUI:MeasureStringWidth(cb.label:GetText(), 12)
            cb:SetLabelWidth(math.min(col - cb:GetWidth() - small, math.max(20, textWidth)))
        end
        local h = math.max(first:GetMeasuredHeight(), second:GetMeasuredHeight())
        local choices = first:GetMeasuredWidth() + pad + second:GetMeasuredWidth()
        local inline = label and label:GetStringWidth() + pad + choices <= width
        local x = inline and width - choices or 0
        if label then
            local titleH = inline and math.max(h, label:GetStringHeight()) or label:GetStringHeight()
            label:SetPoint("LEFT", host, "TOPLEFT", pad, -y - titleH / 2)
            if inline then h = titleH else y = y + titleH + small end
        end
        first:SetPoint("LEFT", host, "TOPLEFT", pad + x, -y - h / 2)
        second:SetPoint("LEFT", host, "TOPLEFT", pad + x + first:GetMeasuredWidth() + pad, -y - h / 2)
        return y + h + gap
    end

    local function DropdownRow(host, y, width, label, dropdown)
        local labelW = OneWoW_GUI:MeasureStringWidth(label:GetText(), 12)
        local valueW = OneWoW_GUI:MeasureStringWidth(dropdown._text:GetText(), 10) + 40
        local inline = labelW + gap + valueW <= width
        label:SetJustifyH("LEFT")
        label:SetWidth(inline and labelW or width)
        local h = inline and math.max(label:GetStringHeight(), dropdown:GetHeight()) or label:GetStringHeight()
        label:SetPoint("LEFT", host, "TOPLEFT", pad, -y - h / 2)
        if not inline then
            y = y + h + small
            h = dropdown:GetHeight()
        end
        dropdown:SetWidth(inline and width - labelW - gap or width)
        dropdown:SetPoint("RIGHT", host, "TOPRIGHT", -pad, -y - h / 2)
        return y + h + gap
    end

    function route:Measure()
        local width = self:GetWidth() - 2 * pad
        local room = width - designer:GetWidth() - gap
        dw.nameFs:SetWidth(math.max(1, room))
        local h = math.max(designer:GetHeight(), dw.nameFs:GetStringHeight())
        dw.nameFs:SetPoint("LEFT", self, "TOPLEFT", pad, -pad - h / 2)
        designer:SetPoint("RIGHT", self, "TOPRIGHT", -pad, -pad - h / 2)
        local y = ChoiceRow(self, pad + h + gap, width, dw.targetLabel, dw.targetKindButtons.char, dw.targetKindButtons.role)
        if dw.targetKindButtons.role:GetChecked() then
            local reserve = dw.roleDesigner:IsShown() and (6 + dw.roleDesigner:GetWidth() + 6 + 18) or 0
            dw.roleDropdown:SetWidth(math.max(1, width - reserve))
            dw.roleDropdown:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -y)
            y = y + math.max(dw.roleDropdown:GetHeight(), dw.roleDesigner:GetHeight()) + gap
            y = DropdownRow(self, y, width, dw.distLabel, dw.distDropdown)
        else
            dw.targetBox:SetWidth(width - dw.targetSuggest.chevron:GetWidth() - 2)
            dw.targetBox:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -y)
            y = y + math.max(dw.targetBox:GetHeight(), dw.targetSuggest.chevron:GetHeight()) + gap
        end
        return DropdownRow(self, y, width, dw.crossLabel, dw.crossDropdown) - gap + pad
    end

    function schedule:Measure()
        local width = self:GetWidth() - 2 * pad
        local y = DropdownRow(self, pad, width, modeLabel, mode)
        local automatic = mode._activeValue ~= "manual"
        freqLabel:SetShown(automatic)
        frequency:SetShown(automatic)
        if automatic then y = DropdownRow(self, y, width, freqLabel, frequency) end
        return y - gap + pad
    end

    local function RuleRow(host, y, width, label, box)
        local room = width - (box and box:GetWidth() + gap or 0)
        local h = box and box:GetHeight() or 0
        if label.label then
            label:SetLabelWidth(room - label:GetWidth() - small)
            h = math.max(h, label:GetMeasuredHeight())
        else
            label:SetWidth(room)
            label:SetJustifyH("LEFT")
            label:SetWordWrap(true)
            h = math.max(h, label:GetStringHeight())
        end
        label:SetPoint("LEFT", host, "TOPLEFT", 0, -y - h / 2)
        if box then box:SetPoint("RIGHT", host, "TOPRIGHT", 0, -y - h / 2) end
        return y + h + gap
    end

    local sources = { dw.restockSourceButtons.bags, dw.restockSourceButtons.bank,
        dw.restockSourceButtons.warband, dw.restockSourceButtons.guild }
    local function MeasureItems(width)
        local panel = dw.itemPanel
        local specific = dw.specific:GetChecked()
        local y = 0
        dw.matchLabel:SetShown(not specific)
        dw.matchBox:SetShown(not specific)
        dw.maxEnable:SetShown(not specific)
        dw.maxBox:SetShown(not specific)
        dw.items:SetShown(specific)
        dw.untilFilled:SetShown(specific and not dw.targetKindButtons.role:GetChecked())
        if specific then
            dw.items:SetPoint("TOPLEFT", panel, "TOPLEFT")
            y = dw.items:Measure(width) + gap
            if dw.untilFilled:IsShown() then y = RuleRow(panel, y, width, dw.untilFilled) end
        else
            y = RuleRow(panel, y, width, dw.matchLabel)
            dw.matchBox:SetWidth(width)
            dw.matchBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
            y = y + dw.matchBox:GetHeight() + gap
        end
        y = RuleRow(panel, y, width, dw.keepLabel, dw.keepBox)
        if not specific then y = RuleRow(panel, y, width, dw.maxEnable, dw.maxBox) end
        local capped = specific or dw.maxEnable:GetChecked()
        dw.restock:SetShown(capped)
        if capped then y = RuleRow(panel, y, width, dw.restock) end
        local topUp = capped and dw.restock:GetChecked()
        dw.restockSourcesLabel:SetShown(topUp)
        for _, cb in ipairs(sources) do cb:SetShown(topUp) end
        if topUp then
            y = RuleRow(panel, y, width, dw.restockSourcesLabel)
            local col = (width - gap) / 2
            for i = 1, #sources, 2 do
                local left, right = sources[i], sources[i + 1]
                left:SetLabelWidth(col - left:GetWidth() - small)
                right:SetLabelWidth(col - right:GetWidth() - small)
                local h = math.max(left:GetMeasuredHeight(), right:GetMeasuredHeight())
                left:SetPoint("LEFT", panel, "TOPLEFT", 0, -y - h / 2)
                right:SetPoint("LEFT", panel, "TOPLEFT", col + gap, -y - h / 2)
                y = y + h + small
            end
        end
        return y - gap
    end

    function rules:Measure()
        local width = self:GetWidth() - 2 * pad
        local gold = dw.kindButtons.gold:GetChecked()
        dw.kindLabel:SetText(gold and L["SHIPMENT_GOLD_RULES"] or L["SHIPMENT_RULES"])
        local top = ChoiceRow(self, pad, width, dw.kindLabel, dw.kindButtons.items, dw.kindButtons.gold)
        dw.specific:SetShown(not gold)
        dw.search:SetShown(not gold)
        if not gold then top = ChoiceRow(self, top, width, nil, dw.specific, dw.search) end
        local panel = gold and dw.goldPanel or dw.itemPanel
        panel:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -top)
        panel:SetWidth(width)
        local h
        if gold then
            local y = RuleRow(panel, 0, width, dw.goldKeepLabel, dw.goldKeepBox)
            y = RuleRow(panel, y, width, dw.goldMaxEnable, dw.goldMaxBox)
            local capped = dw.goldMaxEnable:GetChecked()
            dw.goldRestock:SetShown(capped)
            dw.goldRestockBox:SetShown(capped)
            if capped then y = RuleRow(panel, y, width, dw.goldRestock, dw.goldRestockBox) end
            h = y - gap
        else
            h = MeasureItems(width)
        end
        panel:SetHeight(h)
        return top + h + pad
    end

    function preview:Measure()
        previewTitle:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -pad)
        local y = pad + previewTitle:GetStringHeight() + gap
        for _, line in ipairs(previewLines) do
            if not line:IsShown() then break end
            line:SetWidth(self:GetWidth() - 2 * pad)
            line:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -y)
            y = y + line:GetStringHeight() + small
        end
        return y - small + pad
    end

    local lastWidth
    content:HookScript("OnSizeChanged", function(_, width)
        if width == lastWidth then return end
        lastWidth = width
        LayoutDetails()
    end)

    local SKIP_SHORT = {
        ["restock-met"] = "PREVIEW_SKIP_RESTOCK_MET",
        ["keep-holds"] = "PREVIEW_SKIP_KEEP_HOLDS",
        ["underfunded"] = "PREVIEW_SKIP_UNDERFUNDED",
        ["cap-zero"] = "PREVIEW_SKIP_CAP_ZERO",
        ["no-match"] = "PREVIEW_SKIP_NO_MATCH",
        ["nothing"] = "PREVIEW_SKIP_NOTHING",
        ["cross-realm-cancel"] = "PREVIEW_SKIP_CROSS_REALM_CANCEL",
        ["cross-realm-warbound"] = "PREVIEW_SKIP_CROSS_REALM_WARBAND",
        ["cross-realm-gold"] = "PREVIEW_SKIP_CROSS_REALM_GOLD",
        ["cross-realm-other"] = "PREVIEW_SKIP_CROSS_REALM_OTHER",
    }
    local SKIP_FULL = {
        ["restock-met"] = "LOG_SKIP_RESTOCK_MET",
        ["keep-holds"] = "LOG_SKIP_KEEP_HOLDS",
        ["underfunded"] = "LOG_SKIP_UNDERFUNDED",
        ["cap-zero"] = "LOG_SKIP_CAP_ZERO",
        ["no-match"] = "LOG_SKIP_NO_MATCH",
        ["nothing"] = "LOG_SKIP_NOTHING",
        ["cross-realm-cancel"] = "LOG_SKIP_CROSS_REALM_CANCEL",
        ["cross-realm-warbound"] = "LOG_SKIP_CROSS_REALM_WARBAND",
        ["cross-realm-gold"] = "LOG_SKIP_CROSS_REALM_GOLD",
        ["cross-realm-other"] = "LOG_SKIP_CROSS_REALM_OTHER",
    }

    local function RenderShipmentPreview(shipment, allowRetry)
        local revision = dw.revision
        local result = ns.ShipmentEvaluator:Preview(shipment.id)
        local rows = {}
        local needsRetry = false
        local roleLabel = nil
        if (shipment.targetKind or "char") == "role" and shipment.targetRoleId and shipment.targetRoleId ~= "" then
            local role = OneWoW.AltScope:GetRole(shipment.targetRoleId)
            roleLabel = (role and role.name) or shipment.targetRoleId
        end
        local function TargetLabel(target)
            local name = target or "?"
            local short = strsplit("-", name, 2)
            if roleLabel then
                return string.format("%s >> %s", roleLabel, short or name)
            end
            return short or name
        end
        for _, plan in ipairs(result.plans) do
            local who = TargetLabel(plan.target)
            local hadEntry = false
            for _, entry in ipairs(plan.entries or {}) do
                hadEntry = true
                if entry.money then
                    local amount = OneWoW.Format.FormatGold(entry.money)
                    tinsert(rows, {
                        text = string.format("%s  |  %s", who, amount),
                        tipTitle = who,
                        tipBody = amount,
                    })
                else
                    local link = entry.slots and entry.slots[1] and entry.slots[1].link
                    local name, resolved = ns.ItemLabel.ResolveName(entry.itemID, link)
                    ns.ItemLabel.RequestLoadIfNeeded(entry.itemID, link)
                    if not resolved then
                        needsRetry = true
                    end
                    local quality = C_Item.GetItemQualityByID(entry.itemID)
                    local r, g, b = OneWoW_GUI:GetItemQualityColor(quality)
                    local colored = string.format(
                        "|cff%02x%02x%02x%s|r",
                        math.floor(r * 255 + 0.5),
                        math.floor(g * 255 + 0.5),
                        math.floor(b * 255 + 0.5),
                        name
                    )
                    local amount = string.format("%s x%d", colored, entry.quantity)
                    tinsert(rows, {
                        text = string.format("%s  |  %s", who, amount),
                        tipTitle = who,
                        tipBody = string.format("%s x%d", name, entry.quantity),
                    })
                end
            end
            if not hadEntry and not plan.error and plan.skipReason then
                local shortKey = SKIP_SHORT[plan.skipReason] or "PREVIEW_SKIP_NOTHING"
                local fullKey = SKIP_FULL[plan.skipReason] or "LOG_SKIP_NOTHING"
                local tipBody = L[fullKey]
                if plan.skipDetail then
                    tipBody = tipBody .. "\n" .. plan.skipDetail
                end
                tinsert(rows, {
                    text = string.format("%s  |  %s", who, L[shortKey]),
                    tipTitle = who,
                    tipBody = tipBody,
                })
            elseif plan.omitDetail then
                tinsert(rows, {
                    text = string.format("%s  |  %s", who, L["PREVIEW_SKIP_CROSS_REALM_WARBAND"]),
                    tipTitle = who,
                    tipBody = plan.omitDetail,
                })
            end
        end
        for _, err in ipairs(result.errors) do
            tinsert(rows, { text = err, warning = true, tipTitle = err })
        end
        local jobCount = #(result.jobs or {})
        if jobCount > 0 then
            local postage = (GetSendMailPrice() or 30) * jobCount
            local postageText = SEND_MAIL_COST .. " " .. OneWoW.Format.FormatGold(postage)
            tinsert(rows, { text = postageText, tipTitle = postageText })
        end
        if #rows == 0 then
            tinsert(rows, { text = L["PREVIEW_EMPTY"] })
        end
        SetPreviewRows(rows)
        C_Timer.After(0, function()
            if revision == dw.revision and preview:IsVisible() and Editable() == shipment then
                local top = content:GetTop() - preview:GetTop()
                dw.detailScroll:SetVerticalScroll(math.min(dw.detailScroll:GetVerticalScrollRange(), math.max(0, top)))
            end
        end)
        if needsRetry and allowRetry then
            C_Timer.After(0.25, function()
                if revision ~= dw.revision or Editable() ~= shipment then
                    return
                end
                RenderShipmentPreview(shipment, false)
            end)
        end
    end

    local function ValidateItems(s)
        if not s then return false end
        if not s.quick and Specific(s) and not dw.items:IsValid() then
            UIErrorsFrame:AddMessage(L["FARM_MAIL_INVALID"], 1, 0, 0)
            return false
        end
        return true
    end

    dw.previewBtn = OneWoW_GUI:CreateFitTextButton(footer, {
        text = PREVIEW, height = 26,
        onClick = function()
            ReleaseEditorFocus(host)
            local s = Editable()
            if ValidateItems(s) then RenderShipmentPreview(s, true) end
        end,
    })

    local function CanSend(s)
        return s and ns.Shell:IsMailboxOpen() and (not s.sender or s.sender == OneWoW_GUI:GetCharacterKey())
            and not ns.SendQueue:IsBusy() and not ns.Collect:IsRunning()
    end

    local function RequestSend()
        ReleaseEditorFocus(host)
        local s = Editable()
        if not CanSend(s) or not ValidateItems(s) then return end
        local revision = dw.revision
        local to = s.target or ""
        local function SendShipment()
            if revision ~= dw.revision or Editable() ~= s or not CanSend(s) or not ValidateItems(s) then return end
            ns.ShipmentEvaluator:Run({ shipmentId = s.id }, function(ok, _, summary)
                if ok then
                    print(L["ADDON_CHAT_PREFIX"] .. " " .. string.format(L["SEND_DONE"], summary.sent))
                end
            end)
        end
        if (s.targetKind or "char") == "role" then
            if not s.targetRoleId or s.targetRoleId == "" then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["ERR_NO_TARGET"])
                return
            end
            SendShipment()
        elseif to == "" then
            print(L["ADDON_CHAT_PREFIX"] .. " " .. L["ERR_NO_TARGET"])
        elseif ns.AddressBook:IsSelfRecipient(to) then
            ns.RunLog:Add("error", s.name, to, ERR_MAIL_TO_SELF)
        else
            dw.targetSuggest:Hide()
            ns.AddressSuggest:ConfirmRecipient(to, function()
                if s.targetKind ~= "role" and s.target == to
                    and (s.quick or dw.targetSuggest:GetText() == ns.AddressBook:NormalizeRecipient(to)) then
                    SendShipment()
                end
            end)
        end
    end
    dw.sendBtn = OneWoW_GUI:CreateFitTextButton(footer, {
        text = L["BTN_SEND_SHIPMENT"], height = 26, onClick = RequestSend,
    })

    local actions = { dw.previewBtn, dw.sendBtn }
    local function LayoutFooter()
        local height = LayoutActions(actions, footer, "TOPLEFT", detailFrame:GetWidth())
        footer:SetHeight(height)
        detailFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, height)
    end
    parent:HookScript("OnSizeChanged", LayoutFooter)
    footer:HookScript("OnShow", LayoutFooter)
    OneWoW_GUI:AddFontReflow(footer, LayoutFooter)
    LayoutFooter()

    function dw.SyncActionButtons()
        local s = Editable()
        local hasTarget = false
        if s and (s.targetKind or "char") == "role" then
            hasTarget = s.targetRoleId and s.targetRoleId ~= ""
        elseif s then
            hasTarget = strtrim(s.quick and s.target or dw.targetSuggest:GetText() or "") ~= ""
        end
        SetWidgetEnabled(dw.previewBtn, hasTarget)
        SetWidgetEnabled(dw.sendBtn, hasTarget and CanSend(s))
    end
    dw.ruleEditors = { dw.targetBox, dw.matchBox, dw.keepBox, dw.maxBox, dw.goldKeepBox, dw.goldMaxBox, dw.goldRestockBox }
    dw.menus = { mode, frequency, dw.roleDropdown, dw.distDropdown, dw.crossDropdown, dw.targetSuggest.chevron }
end

local function BindAdvanced(panel, s)
    local dw = panel.dw
    local name = s.name or s.id
    if s.sender then name = name .. "\n" .. string.format(L["FARM_MAIL_FROM"], s.sender) end
    dw.nameFs:SetText(name)
    dw.BindSchedule(s)
    dw.SetKindChecked(s.kind or "items")
    dw.SetTargetKindChecked(s.targetKind or "char")
    dw.targetSuggest:SetText(s.target or "")
    local roleId = s.targetRoleId or ""
    dw.roleDropdown._activeValue = roleId
    RefreshRoleIcon(panel)
    if roleId ~= "" then
        local role = OneWoW.AltScope:GetRole(roleId)
        dw.roleDropdown._text:SetText((role and role.name) or roleId)
    else
        dw.roleDropdown._text:SetText(L["TARGET_ROLE_PICK"])
    end
    local dist = s.roleDistribute or "fill_first"
    dw.distDropdown._activeValue = dist
    local distLabels = {
        fill_first = L["ROLE_DIST_FILL"],
        round_robin = L["ROLE_DIST_RR"],
        equal_split = L["ROLE_DIST_EQUAL"],
    }
    dw.distDropdown._text:SetText(distLabels[dist] or distLabels.fill_first)
    local cross = s.crossRealm or "send"
    if cross ~= "send" and cross ~= "cancel" and cross ~= "warbound" then
        cross = "send"
    end
    local crossLabels = {
        send = L["CROSS_REALM_SEND"],
        cancel = L["CROSS_REALM_CANCEL"],
        warbound = L["CROSS_REALM_WARBAND"],
    }
    dw.crossDropdown._activeValue = cross
    dw.crossDropdown._text:SetText(crossLabels[cross] or crossLabels.send)
    dw.SyncTargetKind()
    dw.specific:SetChecked(s.matchMode == "specific")
    dw.search:SetChecked(s.matchMode ~= "specific")
    dw.untilFilled:SetChecked(s.repeatUntilStopped == false)
    dw.draft = Specific(s) and CopyTable(s.items) or {}
    dw.items:Bind(dw.draft)
    dw.matchBox:SetText(s.match or "")
    dw.keepBox:SetText(tostring(s.keepQty or 0))
    dw.maxEnable:SetChecked(s.maxQtyEnabled and true or false)
    dw.maxBox:SetText(tostring(s.maxQty or 0))
    dw.restock:SetChecked(s.restock and true or false)
    local sources = ns:NormalizeRestockSources(s.restockSources and CopyTable(s.restockSources))
    for key, cb in pairs(dw.restockSourceButtons) do
        cb:SetChecked(sources[key] and true or false)
    end

    local keepGold = math.floor((s.keepCopper or 0) / 10000)
    dw.goldKeepBox:SetText(tostring(keepGold))
    dw.goldMaxEnable:SetChecked(s.maxCopperEnabled and true or false)
    local maxGold = math.floor((s.maxCopper or 0) / 10000)
    dw.goldMaxBox:SetText(tostring(maxGold))
    dw.goldRestock:SetChecked(s.restock and (s.kind or "items") == "gold")
    local restockGold = math.floor((s.restockCopper or 0) / 10000)
    dw.goldRestockBox:SetText(tostring(restockGold))
    for _, box in ipairs(dw.ruleEditors) do
        OneWoW_GUI:BindThemeColor(box, "text", "TEXT_PRIMARY")
    end
    dw.itemPanel:SetShown(s.kind ~= "gold")
    dw.goldPanel:SetShown(s.kind == "gold")
    SetWidgetEnabled(dw.maxBox, s.maxQtyEnabled)
    SetWidgetEnabled(dw.goldMaxBox, s.maxCopperEnabled)
    SetWidgetEnabled(dw.goldRestockBox, s.maxCopperEnabled and s.restock)
end

local function Unbind(panel)
    local dw = panel.dw
    if not dw then return end
    dw.revision = dw.revision + 1
    dw.binding = true
    ReleaseEditorFocus(panel)
    for _, dropdown in ipairs(dw.menus) do
        if dropdown._menu then OneWoW_GUI:CloseAttachFilterMenu() end
    end
end

local function RefreshDetail(panel)
    if not panel.dw then BuildDetail(panel) end
    local dw, s = panel.dw, Current(panel)
    local resetScroll = dw.bound ~= s or dw.quick ~= (s and s.quick)
    dw.bound, dw.quick = s, s and s.quick
    local busy = s and ns.Shipments:IsBusy(s.id)
    SetWidgetEnabled(panel.renameBtn, s and not busy)
    dw.empty:SetShown(not s)
    dw.detailScroll:SetShown(s ~= nil)
    dw.footer:SetShown(s ~= nil and not busy)
    dw.SetPreviewRows({})
    if not s then return end
    dw.BindSummary(s, busy)
    if not s.quick and not busy then BindAdvanced(panel, s) end
    dw.binding = false
    dw.LayoutDetails()
    dw.SyncActionButtons()
    if resetScroll then dw.detailScroll:SetVerticalScroll(0) end
end

--- Use the same type markers in the action strip and in the list.
---@param parent Frame
---@param quick boolean
---@param onClick fun()|nil
---@return Button
function ShipmentsUI:CreateNewButton(parent, quick, onClick)
    local label = quick and L["SHIPMENT_QUICK"] or L["SHIPMENT_ADVANCED"]
    return OneWoW_GUI:CreateFitTextButton(parent, {
        text = string.format("|T%s:16:16|t %s", quick and crate or envelope, label),
        height = ns.Constants.GUI.BUTTON_HEIGHT, paddingX = 16, onClick = onClick,
    })
end

--- Mail and Shopping List share the model, never a live set of widgets.
---@param parent Frame
---@return Frame panel
function ShipmentsUI:CreatePanel(parent)
    local panel = OneWoW_GUI:CreateLayoutFrame(parent)
    panel:SetAllPoints(parent)
    panel.rows = {}
    local btnH = ns.Constants.GUI.BUTTON_HEIGHT
    local split = OneWoW_GUI:CreateSplitPanel(panel, { hideTitles = true })
    panel.split = split
    split.leftStatusBar:Hide()
    split.rightStatusBar:Hide()
    OneWoW_GUI:AddFontReflow(split.listPanel, function() LayoutList(panel) end)

    local quick = self:CreateNewButton(panel, true, function()
        CloseDialog()
        ReleaseEditorFocus(panel)
        ns.QuickShipment:Open(nil, nil, panel)
    end)
    local advanced = self:CreateNewButton(panel, false, function()
        ShipmentsUI:ShowNameDialog(false, false, panel)
    end)
    panel.renameBtn = OneWoW_GUI:CreateFitTextButton(panel, {
        text = L["RENAME"], height = btnH, paddingX = 16,
        onClick = function() ShipmentsUI:ShowNameDialog(true, false, panel) end,
    })

    local actions = { quick, advanced, panel.renameBtn }
    local function LayoutListActions()
        local listWidth = math.max(ns.Constants.GUI.LEFT_PANEL_WIDTH, math.min(360, panel:GetWidth() * 0.4))
        split.listPanel:SetWidth(listWidth)
        local height = LayoutActions(actions, split.listPanel, "BOTTOMLEFT", listWidth)
        split.listPanel:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 0, height)
    end
    panel:HookScript("OnSizeChanged", LayoutListActions)
    OneWoW_GUI:AddFontReflow(panel, LayoutListActions)
    LayoutListActions()

    ---@param selectID string|nil
    function panel:Refresh(selectID)
        Unbind(self)
        local id = selectID or self.selectedId
        local shipment = id and ns.Shipments:Get(id) or ns.db.global.mail.shipments[1]
        self.selectedId = shipment and shipment.id
        if activeDialog and activeDialog.owner == self and DialogIsStale(activeDialog) then CloseDialog(self) end
        RefreshList(self)
        RefreshDetail(self)
    end

    local function Show()
        visible[panel] = true
        panel:RegisterEvent("MAIL_SHOW")
        panel:RegisterEvent("MAIL_CLOSED")
        panel:Refresh()
    end
    panel:HookScript("OnShow", Show)
    panel:HookScript("OnHide", function()
        -- A user leaving the tab commits their own edits. A model rebind instead
        -- sets binding first, so focus loss cannot write an outdated form back.
        ReleaseEditorFocus(panel)
        visible[panel] = nil
        panel:UnregisterEvent("MAIL_SHOW")
        panel:UnregisterEvent("MAIL_CLOSED")
        CloseDialog(panel)
        Unbind(panel)
    end)
    panel:SetScript("OnEvent", function()
        panel.dw.SyncActionButtons()
    end)
    if panel:IsVisible() then Show() end
    return panel
end

--- In-place edits leave the originating editor and its keyboard focus intact.
---@param selectID string|nil
---@param exceptPanel Frame|nil
function ShipmentsUI:RefreshVisible(selectID, exceptPanel)
    for panel in pairs(visible) do
        if panel ~= exceptPanel then panel:Refresh(selectID) end
    end
end

---@param parent Frame
function ShipmentsUI:Create(parent)
    mailPanel = self:CreatePanel(parent)
end

function ShipmentsUI:Refresh()
    if mailPanel then mailPanel:Refresh() end
end

function ShipmentsUI:Reset()
    if mailPanel then mailPanel:Hide() end
    mailPanel = nil
end
