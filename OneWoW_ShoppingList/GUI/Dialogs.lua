local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.Dialogs = {}
local Dialogs = ns.Dialogs

local activeDialogResult = nil

local function CloseActive()
    if activeDialogResult then
        activeDialogResult.frame:Hide()
        activeDialogResult = nil
    end
end

function Dialogs:InputDialog(labelText, defaultVal, onConfirm, confirmLabel)
    CloseActive()

    local result = OneWoW_GUI:CreateDialog({
        title     = labelText,
        width     = 380,
        height    = 120,
        showBrand = true,
        strata    = "FULLSCREEN_DIALOG",
        onClose   = function() activeDialogResult = nil end,
        buttons   = {
            { text = confirmLabel or L["CREATE"] },
            { text = CANCEL, onClick = function(f)
                f:Hide()
                activeDialogResult = nil
            end },
        },
    })
    activeDialogResult = result

    local input = OneWoW_GUI:CreateEditBox(result.contentFrame, { height = 26 })
    input:SetPoint("TOPLEFT",  result.contentFrame, "TOPLEFT",  16, -14)
    input:SetPoint("TOPRIGHT", result.contentFrame, "TOPRIGHT", -16, -14)
    if defaultVal and defaultVal ~= "" then
        input:SetText(defaultVal)
    end
    C_Timer.After(0, function()
        if input:GetParent() then
            input:SetFocus()
            input:HighlightText()
        end
    end)

    result.buttons[1]:SetScript("OnClick", function()
        local val = input:GetText()
        if val and val ~= "" then
            result.frame:Hide()
            activeDialogResult = nil
            if onConfirm then onConfirm(val) end
        end
    end)

    input:SetScript("OnEnterPressed", function()
        result.buttons[1]:Click()
    end)

    result.frame:Show()
    return result.frame
end

function Dialogs:ConfirmDialog(titleText, bodyText, onConfirm, confirmLabel, _, opts)
    CloseActive()

    local showDontAsk = opts and opts.showDontAskAgain

    local result
    result = OneWoW_GUI:CreateConfirmDialog({
        addonTitle = L["OWSL_WINDOW_TITLE"],
        title      = titleText,
        message    = bodyText,
        width      = 420,
        checkbox   = showDontAsk and { label = L["OWSL_DIALOG_DONT_ASK_AGAIN"] } or nil,
        buttons    = {
            { text = confirmLabel or DELETE,
              color = { 0.7, 0.15, 0.15 },
              onClick = function(f)
                  local checked = result.checkbox and result.checkbox:GetChecked()
                  f:Hide()
                  activeDialogResult = nil
                  if checked and opts and opts.onDontAskAgain then
                      opts.onDontAskAgain()
                  end
                  if onConfirm then onConfirm() end
              end },
            { text = CANCEL, onClick = function(f)
                  f:Hide()
                  activeDialogResult = nil
              end },
        },
    })

    activeDialogResult = result
    result.frame:Show()
    return result.frame
end

function Dialogs:ExportDialog(title, exportText, _)
    CloseActive()

    local result = OneWoW_GUI:CreateDialog({
        title     = title,
        width     = 480,
        height    = 280,
        showBrand = true,
        strata    = "FULLSCREEN_DIALOG",
        onClose   = function() activeDialogResult = nil end,
        buttons   = {
            { text = CLOSE, onClick = function(f)
                f:Hide()
                activeDialogResult = nil
            end },
        },
    })
    activeDialogResult = result

    local instrLabel = OneWoW_GUI:CreateFS(result.contentFrame, 12)
    instrLabel:SetPoint("TOPLEFT", result.contentFrame, "TOPLEFT", 16, -10)
    instrLabel:SetText(L["OWSL_DIALOG_EXPORT_INSTRUCTIONS"])
    instrLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

    local editContainer = OneWoW_GUI:CreateFrame(result.contentFrame, {
        bgColor     = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
    })
    editContainer:SetPoint("TOPLEFT",     instrLabel,          "BOTTOMLEFT",  0,   -6)
    editContainer:SetPoint("BOTTOMRIGHT", result.contentFrame, "BOTTOMRIGHT", -8,   6)

    local _, editBox = OneWoW_GUI:CreateScrollEditBox(editContainer, {
        fontSize = 11,
    })
    editBox:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    editBox:SetText(exportText or "")
    C_Timer.After(0.05, function()
        if editBox:GetParent() then
            editBox:SetFocus()
            editBox:HighlightText()
        end
    end)

    result.frame:Show()
    return result.frame
end

function Dialogs:ImportDialog(onImport, _)
    CloseActive()

    local result = OneWoW_GUI:CreateDialog({
        title     = L["OWSL_IMPORT_TITLE"],
        width     = 480,
        height    = 320,
        showBrand = true,
        strata    = "FULLSCREEN_DIALOG",
        onClose   = function() activeDialogResult = nil end,
        buttons   = {
            { text = L["OWSL_BTN_IMPORT"] },
            { text = CANCEL, onClick = function(f)
                f:Hide()
                activeDialogResult = nil
            end },
        },
    })
    activeDialogResult = result

    local instrLabel = OneWoW_GUI:CreateFS(result.contentFrame, 12)
    instrLabel:SetPoint("TOPLEFT", result.contentFrame, "TOPLEFT", 16, -10)
    instrLabel:SetText(L["OWSL_DIALOG_IMPORT_INSTRUCTIONS"])
    instrLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

    local formatLabel = OneWoW_GUI:CreateFS(result.contentFrame, 10)
    formatLabel:SetPoint("TOPLEFT",  instrLabel,          "BOTTOMLEFT", 0, -4)
    formatLabel:SetPoint("TOPRIGHT", result.contentFrame, "TOPRIGHT",  -16, 0)
    formatLabel:SetText(L["OWSL_DIALOG_IMPORT_FORMAT"])
    formatLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    formatLabel:SetJustifyH("LEFT")
    formatLabel:SetWordWrap(true)

    local editContainer = OneWoW_GUI:CreateFrame(result.contentFrame, {
        bgColor     = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
    })
    editContainer:SetPoint("TOPLEFT",     formatLabel,         "BOTTOMLEFT",  0,  -6)
    editContainer:SetPoint("BOTTOMRIGHT", result.contentFrame, "BOTTOMRIGHT", -8,  6)

    local _, editBox = OneWoW_GUI:CreateScrollEditBox(editContainer, {
        fontSize = 11,
    })
    editBox:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    editBox:SetAutoFocus(true)

    result.buttons[1]:SetScript("OnClick", function()
        local text = editBox:GetText()
        if text and text ~= "" then
            result.frame:Hide()
            activeDialogResult = nil
            if onImport then onImport(text) end
        else
            print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_PASTE_TEXT"])
        end
    end)

    result.frame:Show()
    return result.frame
end

local recipePicker
local pickerWidth, pickerMaxHeight = 700, 500
local materialSize = 2 * OneWoW_GUI.Constants.GUI.ENTRY_LIST_ICON_SIZE

local function HideRecipeTooltip(owner)
    if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

local function ShowRecipeTooltip(row)
    local choice = row.choice
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(choice.recipe.name)
    if choice.details ~= "" then GameTooltip:AddLine(choice.details) end
    if #choice.crafters > 0 then
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:AddLine(L["OWSL_CRAFTABLE_BY"]:format(table.concat(choice.crafters, ", ")), r, g, b, true)
    else
        GameTooltip:AddLine(L["OWSL_CRAFTABLE_NO_CRAFTERS"])
    end
    GameTooltip:Show()
end

local function ShowMaterialTooltip(icon)
    GameTooltip:SetItemByID(icon.itemID)
    local status = icon.status
    local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
    GameTooltip:AddLine(L["OWSL_TT_QTY_COVERED"]:format(status.totalOwned, status.needed), r, g, b)
    r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
    for _, location in ipairs(status.locations) do
        GameTooltip:AddLine(location, r, g, b, true)
    end
end

local function CreateRecipeRow(parent, index)
    local row = OneWoW_GUI:CreateListingRow(parent, {
        icon = true, linesSize = 4, zebraIndex = index,
        onEnter = ShowRecipeTooltip, onLeave = HideRecipeTooltip,
        onClick = function(myself)
            local selectRecipe, recipe = recipePicker.selectRecipe, myself.choice.recipe
            CloseActive()
            selectRecipe(recipe)
        end,
    })
    row:HookScript("OnHide", HideRecipeTooltip)
    row.unavailable = OneWoW_GUI:CreateFS(row, 11)
    OneWoW_GUI:BindThemeColor(row.unavailable, "text", "TEXT_WARNING")
    row.materials = {}
    return row
end

local function BindMaterial(row, index, material, list)
    local icon = row.materials[index]
    if not icon then
        icon = OneWoW_GUI:CreateSkinnedIcon(row, {
            size = materialSize, tooltip = ShowMaterialTooltip,
            onClick = function() row:Click() end,
        })
        icon:HookScript("OnHide", HideRecipeTooltip)
        icon.nameText = OneWoW_GUI:CreateFS(icon, 11)
        OneWoW_GUI:BindThemeColor(icon.nameText, "text", "TEXT_PRIMARY")
        icon.count = OneWoW_GUI:CreateFS(icon, 11)
        row.materials[index] = icon
    end
    icon.itemID = material.itemID
    icon.nameText:SetText(ns.GetShoppingItemName(icon.itemID) or L["OWSL_ITEM_PREFIX"]:format(icon.itemID))
    OneWoW_GUI:UpdateIconTexture(icon, C_Item.GetItemIconByID(icon.itemID) or "Interface\\Icons\\INV_Misc_QuestionMark")
    local status = ns.ShoppingList:GetMaterialStatus(icon.itemID, material.quantity, list)
    icon.status = status
    local missing = status.needed - status.totalOwned
    icon.count:SetText(missing > 0 and L["OWSL_RECIPE_SHORTAGE"]:format(status.totalOwned, status.needed, missing)
        or ("%d/%d"):format(status.totalOwned, status.needed))
    OneWoW_GUI:BindThemeColor(icon.count, "text", missing > 0 and "TEXT_WARNING" or "TEXT_FEATURES_ENABLED")
    icon:Show()
end

local function PlaceText(text, parent, x, y, width)
    local value = text:GetText()
    text:ClearAllPoints()
    text:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(true)
    text:SetNonSpaceWrap(true)
    text:SetWidth(math.max(1, width))
    text:SetText(value)
    return math.ceil(text:GetStringHeight())
end

local function MeasureRecipe(row)
    local width = row:GetParent():GetWidth()
    local pad = OneWoW_GUI:SettingsPageGap()
    local gap = OneWoW_GUI:GetSpacing("XS")
    local inner = width - 2 * pad
    local stacked = inner < 42 * (12 + OneWoW_GUI:GetFontSizeOffset())
    local leftWidth = stacked and inner or math.floor((inner - pad) * 0.44)
    local indent = row.icon:GetWidth() + pad
    row.icon:ClearAllPoints()
    row.icon:SetPoint("TOPLEFT", row, "TOPLEFT", pad, -pad)
    local left = pad
    for _, text in ipairs(row.texts) do
        if text:GetText() and text:GetText() ~= "" then
            if left > pad then left = left + gap end
            left = left + PlaceText(text, row, pad + indent, left, leftWidth - indent)
        end
    end
    left = math.max(left, pad + row.icon:GetHeight())

    local x = stacked and pad or leftWidth + 2 * pad
    local y = stacked and left + pad or pad
    local rightWidth = width - x - pad
    if #row.choice.materials == 0 then
        y = y + PlaceText(row.unavailable, row, x, y, rightWidth)
    end
    local labelX = materialSize + OneWoW_GUI:GetSpacing("SM")
    for i = 1, #row.choice.materials do
        local icon = row.materials[i]
        if i > 1 then y = y + pad end
        icon:ClearAllPoints()
        icon:SetPoint("TOPLEFT", row, "TOPLEFT", x, -y)
        local h = PlaceText(icon.nameText, icon, labelX, 0, rightWidth - labelX) + gap
        h = h + PlaceText(icon.count, icon, labelX, h, rightWidth - labelX)
        y = y + math.max(materialSize, h)
    end
    return math.max(left, y) + pad
end

local function LayoutRecipes()
    local picker = recipePicker
    if not picker or not picker.list then return end
    local pad = OneWoW_GUI:SettingsPageGap()
    local width = picker.content:GetWidth()
    if width <= 1 then width = picker.frame:GetWidth() - 2 * pad end
    local height = PlaceText(picker.legend, picker.content, 0, 0, width)
    if #picker.visibleRows > 0 then
        height = height + pad
        picker.stack:ClearAllPoints()
        picker.stack:SetPoint("TOPLEFT", picker.content, "TOPLEFT", 0, -height)
        picker.stack:SetWidth(width)
        OneWoW_GUI:LayoutSettingsCards(picker.stack, picker.visibleRows)
        height = height + picker.stack:GetHeight()
    end
    picker.stack:SetShown(#picker.visibleRows > 0)
    picker.content:SetHeight(height)
    local viewport = picker.scroll:GetHeight()
    if viewport > 0 then
        local chrome = picker.frame:GetHeight() - viewport
        picker.frame:SetHeight(math.min(pickerMaxHeight, UIParent:GetHeight() - 2 * pad, chrome + height))
    end
end

--- Recount the visible choices when Shopping List invalidates its bag or storage index.
function Dialogs:RefreshRecipeMaterials()
    local picker = recipePicker
    if not picker or not picker.list then return end
    local item = picker.item
    local name = item.itemID and ns.GetShoppingItemName(item.itemID) or item.displayName
    picker.titleBar:SetTitle(L["OWSL_SELECT_RECIPE_TITLE"]:format(name .. " x" .. item.quantity))
    for _, row in ipairs(picker.visibleRows) do
        for i, material in ipairs(row.choice.materials) do
            BindMaterial(row, i, material, picker.list)
        end
        for i = #row.choice.materials + 1, #row.materials do row.materials[i]:Hide() end
    end
    LayoutRecipes()
end

local function BuildRecipePicker(result)
    local host = OneWoW_GUI:CreatePageHost(result.contentFrame)
    result.scroll, result.content = OneWoW_GUI:CreateSettingsPage(host)
    result.rows, result.visibleRows = {}, {}
    result.stack = OneWoW_GUI:CreateLayoutFrame(result.content)
    result.legend = OneWoW_GUI:CreateFS(result.content, 11)
    OneWoW_GUI:BindThemeColor(result.legend, "text", "TEXT_SECONDARY")
    result.scroll:HookScript("OnShow", LayoutRecipes)
    result.content:HookScript("OnSizeChanged", function(_, width)
        if result.width == width then return end
        result.width = width
        if result == recipePicker then LayoutRecipes() end
    end)
    result.frame:HookScript("OnHide", function()
        result.item, result.list, result.selectRecipe = nil, nil, nil
        if activeDialogResult == result then activeDialogResult = nil end
    end)
end

---@param item table
---@param choices table[]
---@param list table
---@param onSelect fun(recipe:table)
---@return Frame
function Dialogs:RecipeSelectDialog(item, choices, list, onSelect)
    CloseActive()
    recipePicker = OneWoW_GUI:GetOrCreateDialog({
        name = OneWoW_GUI._uiTestPreview and "OneWoW_ShoppingListRecipePreview" or "OneWoW_ShoppingListRecipePicker",
        title = L["OWSL_TT_CRAFT_TITLE"],
        width = pickerWidth, height = pickerMaxHeight, showBrand = true, strata = "FULLSCREEN_DIALOG",
        relayout = LayoutRecipes,
        buttons = { { text = CANCEL, onClick = CloseActive } },
    }, BuildRecipePicker)
    local picker = recipePicker
    activeDialogResult = picker
    picker.frame:SetWidth(math.min(pickerWidth, UIParent:GetWidth() - 2 * OneWoW_GUI:SettingsPageGap()))
    picker.item, picker.list, picker.selectRecipe = item, list, onSelect
    picker.legend:SetText(#choices > 0 and L["OWSL_RECIPE_MATERIALS"] or L["OWSL_MSG_NO_RECIPES"])
    wipe(picker.visibleRows)
    for i, choice in ipairs(choices) do
        local row = picker.rows[i] or CreateRecipeRow(picker.stack, i)
        picker.rows[i] = row
        picker.visibleRows[i] = row
        row.Measure = MeasureRecipe
        row.choice = choice
        row:SetIcon(choice.icon or item.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        row:SetText(1, choice.recipe.name)
        row:SetText(2, choice.details)
        local names = choice.crafters
        local first = names[1] and names[1]:match("^[^-]+")
        local known = L["OWSL_CRAFTABLE_NO_CRAFTERS"]
        if #names > 1 then
            known = L["OWSL_CRAFTABLE_BY_MORE"]:format(first, #names - 1)
        elseif first then
            known = L["OWSL_CRAFTABLE_BY"]:format(first)
        end
        local available = #choice.materials > 0
        row:SetEnabled(available)
        row:SetText(3, known)
        row:SetText(4, L["OWSL_DIALOG_QTY_NEEDED"]:format(item.quantity))
        row.unavailable:SetText(L["OWSL_MSG_NO_INGREDIENTS"])
        row.unavailable:SetShown(not available)
        OneWoW_GUI:BindThemeColor(row.line3, "text", first and "TEXT_ACCENT" or "TEXT_MUTED")
        row:Show()
    end
    for i = #choices + 1, #picker.rows do
        picker.rows[i].choice = nil
        picker.rows[i]:Hide()
    end
    self:RefreshRecipeMaterials()
    picker.scroll:SetVerticalScroll(0)
    picker.frame:Show()
    return picker.frame
end

function Dialogs:CraftablesDialog(craftableItems, listName, onCraft, _)
    CloseActive()

    local result = OneWoW_GUI:CreateDialog({
        title     = string.format(L["OWSL_CRAFTABLES_TITLE"], listName),
        width     = 480,
        height    = 420,
        showBrand = true,
        strata    = "FULLSCREEN_DIALOG",
        onClose   = function() activeDialogResult = nil end,
        buttons   = {
            { text = CLOSE, onClick = function(f)
                f:Hide()
                activeDialogResult = nil
            end },
        },
    })
    activeDialogResult = result

    local countLabel = OneWoW_GUI:CreateFS(result.contentFrame, 12)
    countLabel:SetPoint("TOPLEFT", result.contentFrame, "TOPLEFT", 16, -10)
    countLabel:SetText(string.format(L["OWSL_DIALOG_FOUND_CRAFTABLES"], #craftableItems))
    countLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

    local listContainer = CreateFrame("Frame", nil, result.contentFrame)
    listContainer:SetPoint("TOPLEFT",     countLabel,          "BOTTOMLEFT",  0, -6)
    listContainer:SetPoint("BOTTOMRIGHT", result.contentFrame, "BOTTOMRIGHT", -4, 4)

    local _, scrollContent = OneWoW_GUI:CreateScrollFrame(listContainer, {})
    local yOffset = 0

    for _, itemInfo in ipairs(craftableItems) do
        local row = OneWoW_GUI:CreateFrame(scrollContent, {
            bgColor     = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
        })
        row:SetPoint("TOPLEFT",  scrollContent, "TOPLEFT",  0, yOffset)
        row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, yOffset)
        row:SetHeight(38)

        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(28, 28)
        icon:SetPoint("LEFT", row, "LEFT", 4, 0)
        icon:SetTexture(itemInfo.icon or "Interface\\Icons\\INV_Misc_QuestionMark")

        local nameText = OneWoW_GUI:CreateFS(row, 12)
        nameText:SetPoint("TOPLEFT", icon, "TOPRIGHT", 6, -2)
        nameText:SetText(itemInfo.name or string.format(L["OWSL_ITEM_PREFIX"], itemInfo.itemID or 0))
        nameText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

        local qtyText = OneWoW_GUI:CreateFS(row, 10)
        qtyText:SetPoint("BOTTOMLEFT", icon, "BOTTOMRIGHT", 6, 2)
        qtyText:SetText(string.format(L["OWSL_DIALOG_QTY_NEEDED"], itemInfo.quantity or 1))
        qtyText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

        local capturedItem = itemInfo
        local craftBtn = OneWoW_GUI:CreateFitTextButton(row, { text = L["OWSL_BTN_CRAFT"], height = 24 })
        craftBtn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
        craftBtn:SetScript("OnClick", function()
            if onCraft then onCraft(capturedItem) end
        end)

        yOffset = yOffset - 42
    end

    scrollContent:SetHeight(math.max(math.abs(yOffset) + 4, 1))

    result.frame:Show()
    return result.frame
end

function Dialogs:Close()
    CloseActive()
end

function Dialogs:IsOpen()
    return activeDialogResult ~= nil and activeDialogResult.frame:IsShown()
end
