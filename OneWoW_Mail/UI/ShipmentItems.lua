-- ============================================================================
-- Shipment items
-- ============================================================================
-- Quick binds a draft, Advanced binds the selected shipment's ordered items.
-- Only valid quantities reach the caller; an unfinished edit stays in its box.
-- ============================================================================

local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local GUI = ns.Constants.GUI
local L = ns.L

ns.ShipmentItems = {}

local function ValidID(id)
    return type(id) == "number" and id > 0 and id <= 2147483647
        and id == math.floor(id) and C_Item.DoesItemExistByID(id)
end

local function Quantity(text)
    local n = text:match("^%d+$") and tonumber(text)
    if n and n > 0 and n < math.huge then return n end
end

local function ShowItem(row, id)
    local name, loaded = ns.ItemLabel.ResolveName(id)
    row.name:SetText(name)
    row.icon._skinnedIcon:SetTexture(C_Item.GetItemIconByID(id) or "Interface\\Icons\\INV_Misc_QuestionMark")
    if not loaded then
        Item:CreateFromItemID(id):ContinueOnItemLoad(function()
            if row.itemID ~= id then return end
            row.name:SetText(ns.ItemLabel.ResolveLabel(id))
            row.icon._skinnedIcon:SetTexture(C_Item.GetItemIconByID(id))
        end)
    end
end

local function LayoutRow(row)
    local gap = OneWoW_GUI:GetSpacing("XS")
    local room = math.max(1, row:GetWidth() - 2 * gap)
    row.amount:FitTextInside()
    row.remove:SetFitText(REMOVE)
    local actionWidth = row.remove:GetWidth() + gap + GUI.VALUE_ADD_INPUT_WIDTH
    local icon = row.icon:GetWidth()
    local stacked = room < icon + 2 * gap + actionWidth + GUI.VALUE_ADD_INPUT_WIDTH
    local nameWidth = room - icon - gap - (stacked and 0 or actionWidth + gap)
    row.name:SetWidth(math.max(1, nameWidth))
    local itemH = math.max(icon, math.ceil(row.name:GetStringHeight()))
    local fieldH = math.max(row.amount:GetHeight(), row.remove:GetHeight())
    local height = stacked and itemH + gap + fieldH or math.max(itemH, fieldH)
    row.icon:SetPoint("LEFT", row, "TOPLEFT", gap, -gap - (stacked and itemH or height) / 2)
    row.remove:SetPoint("RIGHT", row, "TOPRIGHT", -gap, -gap - height + (stacked and fieldH or height) / 2)
    row.amount:SetWidth(math.max(1, math.min(GUI.VALUE_ADD_INPUT_WIDTH, room - gap - row.remove:GetWidth())))
    return height + 2 * gap
end

local function LayoutAddRow(add, width)
    local gap = OneWoW_GUI:GetSpacing("SM")
    local box, button, chip, label = add.editBox, add.addButton, add.chip, add.label
    box:FitTextInside()
    button:SetFitText(ADD)
    label:SetText(L["ITEM_ID"])
    local text = add.chipText
    local current = text:GetText()
    local chipW, chipH = GUI.VALUE_ADD_CHIP_WIDTH, box:GetHeight()
    for _, hint in ipairs({ L["DRAG_ITEM_HERE"], L["INVALID_ITEM_ID"], L["SHIPMENT_ITEM_EXISTS"] }) do
        text:SetText(hint)
        chipW = math.max(chipW, math.ceil(text:GetUnboundedStringWidth()) + 2 * gap)
    end
    chipW = math.min(chipW, width)
    text:SetWidth(math.max(1, chipW - 2 * gap))
    for _, hint in ipairs({ L["DRAG_ITEM_HERE"], L["INVALID_ITEM_ID"], L["SHIPMENT_ITEM_EXISTS"] }) do
        text:SetText(hint)
        chipH = math.max(chipH, math.ceil(text:GetStringHeight()) + gap)
    end
    text:SetText(current)
    local fieldWidth = label:GetStringWidth() + 2 * gap + button:GetWidth()
    local packed = fieldWidth + GUI.VALUE_ADD_INPUT_WIDTH
    local below = packed + gap + chipW > width
    local top = math.max(box:GetHeight(), button:GetHeight(), label:GetStringHeight(), below and 0 or chipH)
    local labelAbove = packed > width
    local y = labelAbove and label:GetStringHeight() + gap or 0
    add.frame:SetSize(width, y + top + (below and gap + chipH or 0))
    label:ClearAllPoints()
    label:SetPoint("LEFT", add.frame, "TOPLEFT", 0, -(labelAbove and label:GetStringHeight() / 2 or top / 2))
    local x = labelAbove and 0 or label:GetStringWidth() + gap
    box:ClearAllPoints()
    box:SetPoint("LEFT", add.frame, "TOPLEFT", x, -y - top / 2)
    box:SetWidth(math.max(1, width - x - button:GetWidth() - gap - (below and 0 or chipW + gap)))
    button:ClearAllPoints()
    button:SetPoint("LEFT", box, "RIGHT", gap, 0)
    chip:ClearAllPoints()
    chip:SetSize(below and width or chipW, chipH)
    chip:SetPoint("RIGHT", add.frame, "TOPRIGHT", 0, below and -y - top - gap - chipH / 2 or -top / 2)
    return add.frame:GetHeight()
end

--- Create a grow-to-content editor. The host measures it again after changes.
---@param parent Frame
---@param onChange fun()
---@return OneWoWMailShipmentItems
function ns.ShipmentItems:Create(parent, onChange)
    ---@class OneWoWMailShipmentItems : Frame
    local editor = OneWoW_GUI:CreateLayoutFrame(parent)
    local items, rows = {}, {}
    local add, list

    local function Hint(message)
        add.chipText:SetText(message or L["DRAG_ITEM_HERE"])
        OneWoW_GUI:BindThemeColor(add.chipText, "text", message and "TEXT_WARNING" or "TEXT_MUTED")
    end

    local function AddItem(id)
        if not ValidID(id) then
            Hint(L["INVALID_ITEM_ID"])
            return false
        end
        for i, item in ipairs(items) do
            if item.itemID == id then
                Hint(L["SHIPMENT_ITEM_EXISTS"])
                rows[i].amount:SetFocus()
                rows[i].amount:HighlightText()
                return false
            end
        end
        tinsert(items, { itemID = id, quantity = 1, sent = 0 })
        Hint()
        list:Refresh()
        onChange()
        return true
    end

    add = OneWoW_GUI:CreateValueAddRow(editor, {
        label = L["ITEM_ID"], input = { kind = "itemId", maxLetters = 0 },
        drop = { mode = "chip", text = L["DRAG_ITEM_HERE"] }, onAdd = AddItem,
    })
    add.frame:SetPoint("TOPLEFT")
    add.chipText:SetWordWrap(true)
    add.chipText:SetNonSpaceWrap(true)
    add.editBox:HookScript("OnTextChanged", function(box)
        local text = box:GetText()
        Hint(text ~= "" and not Quantity(text) and L["INVALID_ITEM_ID"] or nil)
    end)

    local function CreateRow(row)
        tinsert(rows, row)
        row.icon = OneWoW_GUI:CreateSkinnedIcon(row, {
            size = GUI.BUTTON_HEIGHT,
            tooltip = function()
                if row.valid then GameTooltip:SetItemByID(row.itemID)
                else GameTooltip:SetText(L["INVALID_ITEM_ID"]) end
            end,
        })
        row.name = OneWoW_GUI:CreateFS(row, 12)
        row.name:SetJustifyH("LEFT")
        row.name:SetWordWrap(false)
        row.name:SetPoint("LEFT", row.icon, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
        row.remove = OneWoW_GUI:CreateFitTextButton(row, {
            text = REMOVE, height = GUI.BUTTON_HEIGHT, danger = true,
            onClick = function()
                for i, item in ipairs(items) do
                    if item == row.entry then
                        tremove(items, i)
                        list:Refresh()
                        onChange()
                        return
                    end
                end
            end,
        })
        row.amount = OneWoW_GUI:CreateEditBox(row, {
            showClear = false, height = GUI.BUTTON_HEIGHT,
            onEnterPressed = function(box) box:ClearFocus() end,
            onTextChanged = function(text, userInput)
                if not userInput then return end
                local n = Quantity(text)
                OneWoW_GUI:BindThemeColor(row.amount, "text", n and "TEXT_PRIMARY" or "TEXT_WARNING")
                if n and row.entry.quantity ~= n then
                    row.entry.quantity = n
                    onChange()
                end
            end,
        })
        row.amount:SetNumeric(true)
        row.amount:SetPoint("RIGHT", row.remove, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
        row:HookScript("OnHide", function() row.amount:ClearFocus() end)
        add:AttachDropTarget(row)
    end

    local function BindRow(row, entry)
        if row.entry ~= entry or row.itemID ~= entry.itemID then
            row.amount:ClearFocus()
            row.entry, row.itemID = entry, entry.itemID
            row.valid = ValidID(entry.itemID)
            OneWoW_GUI:BindThemeColor(row.name, "text", row.valid and "TEXT_PRIMARY" or "TEXT_WARNING")
            if row.valid then
                ShowItem(row, entry.itemID)
            else
                row.name:SetText(L["INVALID_ITEM_ID"])
                row.icon._skinnedIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
            end
            row.amount:SetText(tostring(entry.quantity or ""))
            OneWoW_GUI:BindThemeColor(row.amount, "text", "TEXT_PRIMARY")
        end
        return LayoutRow(row)
    end

    list = OneWoW_GUI:CreateEntryList(editor, {
        grow = true, emptyText = L["NO_ITEMS"],
        getEntries = function() return items end,
        createRow = CreateRow, bindRow = BindRow,
    })
    list.frame:SetPoint("TOPLEFT", add.frame, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("SM"))
    add:AttachDropTarget(list.frame)

    --- Bind by reference, without changing the order or the saved sent counts.
    ---@param entries table[]
    function editor:Bind(entries)
        if entries ~= items then
            add:Clear()
            Hint()
            for _, row in ipairs(rows) do row.entry = nil end
            items = entries
        end
        list:Refresh()
    end

    --- Reject an empty list, pending ID, or unfinished quantity before Save.
    ---@return boolean
    function editor:IsValid()
        if #items == 0 or add.editBox:GetText() ~= "" then return false end
        for i, item in ipairs(items) do
            if not rows[i].valid or not item.quantity or Quantity(rows[i].amount:GetText()) ~= item.quantity then
                return false
            end
        end
        return true
    end

    --- Lay out the pooled controls within the host's usable width.
    ---@param width number
    ---@return number height
    function editor:Measure(width)
        width = math.max(1, width)
        self:SetWidth(width)
        local top = LayoutAddRow(add, width)
        list.frame:SetWidth(width)
        list:Refresh()
        local height = top + OneWoW_GUI:GetSpacing("SM") + list:GetHeight()
        self:SetHeight(height)
        return height
    end

    return editor
end
