local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local C_SpecializationInfo = C_SpecializationInfo

local L = ns.L

ns.UI = ns.UI or {}

local selectedSetName = nil
local selectedRow = nil
local showAllBars = false
local activeFilterClass = nil
local selectedBars = {}

local BAR_NAMES = {
    [1]  = "AB_PAGE_1",
    [2]  = "AB_PAGE_2",
    [3]  = "AB_ACTION_BAR_5",
    [4]  = "AB_ACTION_BAR_4",
    [5]  = "AB_ACTION_BAR_3",
    [6]  = "AB_ACTION_BAR_2",
    [7]  = "AB_STANCE_BAR_1",
    [8]  = "AB_STANCE_BAR_2",
    [9]  = "AB_STANCE_BAR_3",
    [10] = "AB_STANCE_BAR_4",
    [11] = "AB_SKYRIDING_BAR",
    [12] = "AB_BONUS_BAR_6",
    [13] = "AB_ACTION_BAR_6",
    [14] = "AB_ACTION_BAR_7",
    [15] = "AB_ACTION_BAR_8",
}
local BAR_DISPLAY_ORDER = {1, 2, 6, 5, 4, 3, 13, 14, 15, 7, 8, 9, 10, 11, 12}

local function ClassLabel(className)
    return ns.AltTrackerFormatters:GetCompactClassName(className)
end

local function ShowRestoreBarDialog(setName, sourceBarNumber)
    local barName = L[BAR_NAMES[sourceBarNumber]] or string.format(L["AB_LABEL_BAR"], sourceBarNumber)
    local selectedTargetBar = sourceBarNumber

    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_AT_RestoreBarDialog",
        showBrand = true,
        title = string.format(L["AB_RESTORE_SINGLE"], barName),
        width = 400,
        height = 220,
        movable = false,
        buttons = {
            { text = L["AB_LABEL_RESTORE"], onClick = function(dialog)
                if ns.ActionBarsModule and ns.ActionBarsModule.RestoreSingleBarFromSet then
                    ns.ActionBarsModule:RestoreSingleBarFromSet(setName, sourceBarNumber, selectedTargetBar)
                end
                dialog:Hide()
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    })

    local cf = result.contentFrame
    local instructionText = OneWoW_GUI:CreateFS(cf, 12)
    instructionText:SetPoint("TOP", cf, "TOP", 0, -10)
    instructionText:SetText(L["AB_SELECT_TARGET_BAR"])
    OneWoW_GUI:BindThemeColor(instructionText, "text", "TEXT_PRIMARY")

    local dropdown = OneWoW_GUI:CreateDropdown(cf, {
        width = 200,
        height = 28,
        text = L[BAR_NAMES[sourceBarNumber]] or string.format(L["AB_LABEL_BAR"], sourceBarNumber),
    })
    dropdown:SetPoint("TOP", instructionText, "BOTTOM", 0, -10)

    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, barNumber in ipairs(BAR_DISPLAY_ORDER) do
                table.insert(items, {
                    value = barNumber,
                    text = L[BAR_NAMES[barNumber]] or string.format(L["AB_LABEL_BAR"], barNumber),
                })
            end
            return items
        end,
        onSelect = function(value, displayText)
            selectedTargetBar = value
            dropdown._text:SetText(displayText)
        end,
        getActiveValue = function() return selectedTargetBar end,
    })

    OneWoW_GUI:ApplyFontToFrame(result.frame)
    result.frame:Show()
end

local function ShowRestoreAllDialog(setName)
    local result = OneWoW_GUI:CreateConfirmDialog({
        name = "OneWoW_AT_RestoreAllDialog",
        showBrand = true,
        title = L["AB_DIALOG_RESTORE_ALL_TITLE"],
        message = string.format(L["AB_DIALOG_RESTORE_ALL"], setName),
        buttons = {
            { text = L["AB_BUTTON_RESTORE_ALL"], danger = true, onClick = function(dialog)
                if ns.ActionBarsModule and ns.ActionBarsModule.RestoreAllBarsFromSet then
                    ns.ActionBarsModule:RestoreAllBarsFromSet(setName)
                end
                dialog:Hide()
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    })
    result.frame:Show()
end

local function BuildSelectedBarList()
    local list = {}
    for _, barNumber in ipairs(BAR_DISPLAY_ORDER) do
        if selectedBars[barNumber] then
            tinsert(list, barNumber)
        end
    end
    return list
end

local function ShowRestoreSelectedDialog(setName, barList, split)
    local nameLines = {}
    for _, barNumber in ipairs(barList) do
        tinsert(nameLines, L[BAR_NAMES[barNumber]] or string.format(L["AB_LABEL_BAR"], barNumber))
    end
    local result = OneWoW_GUI:CreateConfirmDialog({
        name = "OneWoW_AT_RestoreSelectedDialog",
        showBrand = true,
        title = L["AB_DIALOG_RESTORE_SELECTED_TITLE"],
        message = string.format(L["AB_DIALOG_RESTORE_SELECTED"], setName, table.concat(nameLines, "\n")),
        buttons = {
            { text = L["AB_RESTORE_SELECTED"], danger = true, onClick = function(dialog)
                if ns.ActionBarsModule and ns.ActionBarsModule.RestoreSelectedBarsFromSet then
                    ns.ActionBarsModule:RestoreSelectedBarsFromSet(setName, barList)
                end
                dialog:Hide()
                wipe(selectedBars)
                if split then
                    ns.UI.ShowSetDetails(split, setName)
                end
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    })
    result.frame:Show()
end

local function ShowRestoreMacrosDialog(setName, setData)
    local accountCount = 0
    local charCount = 0
    if setData.macros then
        if setData.macros.account then
            for _ in pairs(setData.macros.account) do accountCount = accountCount + 1 end
        end
        if setData.macros.character then
            for _ in pairs(setData.macros.character) do charCount = charCount + 1 end
        end
    end

    local layoutMacros
    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_AT_RestoreMacrosDialog",
        showBrand = true,
        title = L["AB_RESTORE_MACROS"],
        width = 420,
        height = 240,
        movable = false,
        buttons = {},
        relayout = function()
            if layoutMacros then layoutMacros() end
        end,
    })

    local cf = result.contentFrame
    local infoText = OneWoW_GUI:CreateFS(cf, 12)
    infoText:SetJustifyH("CENTER")
    infoText:SetWordWrap(true)
    infoText:SetText(string.format(L["AB_DIALOG_RESTORE_MACROS"], setName))
    OneWoW_GUI:BindThemeColor(infoText, "text", "TEXT_PRIMARY")

    local function RestoreMacros(scope)
        if ns.ActionBarsModule then
            ns.ActionBarsModule:RestoreMacrosFromSet(setName, scope)
        end
        result.frame:Hide()
    end

    local accountBtn = OneWoW_GUI:CreateFitTextButton(cf, {
        text = string.format(L["AB_BUTTON_ACCOUNT_ONLY"], accountCount),
        height = 28,
        onClick = function() RestoreMacros("account") end,
    })
    local charBtn = OneWoW_GUI:CreateFitTextButton(cf, {
        text = string.format(L["AB_BUTTON_CHARACTER_ONLY"], charCount),
        height = 28,
        onClick = function() RestoreMacros("character") end,
    })
    local bothBtn = OneWoW_GUI:CreateFitTextButton(cf, {
        text = L["AB_BUTTON_BOTH"],
        height = 28,
        onClick = function() RestoreMacros("both") end,
    })
    local cancelBtn = OneWoW_GUI:CreateFitTextButton(cf, {
        text = CANCEL,
        height = 28,
        onClick = function() result.frame:Hide() end,
    })

    layoutMacros = function()
        local width = (cf:GetWidth() or 0) - 24
        if width < 80 then width = 360 end
        infoText:ClearAllPoints()
        infoText:SetPoint("TOPLEFT", cf, "TOPLEFT", 12, -12)
        infoText:SetWidth(width)
        local text = infoText:GetText()
        if text then infoText:SetText(text) end
        local y = -12 - (infoText:GetStringHeight() or 14) - 12
        local buttons = { accountBtn, charBtn, bothBtn, cancelBtn }
        for i = 1, #buttons do
            local btn = buttons[i]
            btn:ClearAllPoints()
            btn:SetPoint("TOP", cf, "TOP", 0, y)
            y = y - (btn:GetHeight() or 28) - 8
        end
        result.frame:SetHeight(26 + math.abs(y) + 16)
    end
    layoutMacros()

    OneWoW_GUI:ApplyFontToFrame(result.frame)
    result.frame:Show()
end

local function ShowBackupDialog(split)
    local playerName = UnitName("player")
    local specIndex = C_SpecializationInfo.GetSpecialization()
    local specName = specIndex and select(2, C_SpecializationInfo.GetSpecializationInfo(specIndex)) or ""
    local defaultName = playerName .. " " .. specName

    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_AT_BackupDialog",
        showBrand = true,
        title = L["AB_BACKUP_SET_TITLE"],
        width = 420,
        height = 200,
        movable = false,
        buttons = {
            { text = SAVE, onClick = function(dialog)
                local nameBox = dialog.nameEditBox
                if nameBox then
                    local setName = strtrim(nameBox:GetText())
                    if setName == "" then
                        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["AB_SET_NAME_EMPTY"])
                        return
                    end
                    if ns.ActionBarsModule then
                        local saved = ns.ActionBarsModule:SaveActionBarSet(setName)
                        if saved then
                            selectedSetName = setName
                            if split then
                                ns.UI.BuildActionBarSetsList(split, "")
                                ns.UI.ShowSetDetails(split, setName)
                            end
                        end
                    end
                end
                dialog:Hide()
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    })

    local cf = result.contentFrame
    local msgText = OneWoW_GUI:CreateFS(cf, 12)
    msgText:SetPoint("TOP", cf, "TOP", 0, -10)
    msgText:SetWidth(380)
    msgText:SetText(L["AB_BACKUP_SET_MESSAGE"])
    OneWoW_GUI:BindThemeColor(msgText, "text", "TEXT_PRIMARY")
    msgText:SetJustifyH("CENTER")

    local nameBox = OneWoW_GUI:CreateEditBox(cf, {
        width = 300,
        height = 28,
        placeholder = "",
    })
    nameBox:SetPoint("TOP", msgText, "BOTTOM", 0, -12)
    nameBox:SetText(defaultName)
    nameBox:HighlightText()
    nameBox:SetFocus()

    result.frame.nameEditBox = nameBox

    OneWoW_GUI:ApplyFontToFrame(result.frame)
    result.frame:Show()
end

local function ShowRenameDialog(split, oldName)
    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_AT_RenameDialog",
        showBrand = true,
        title = L["AB_RENAME_SET_TITLE"],
        width = 420,
        height = 200,
        movable = false,
        buttons = {
            { text = L["RENAME"], onClick = function(dialog)
                local nameBox = dialog.nameEditBox
                if nameBox then
                    local newName = strtrim(nameBox:GetText())
                    if newName == "" then
                        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["AB_SET_NAME_EMPTY"])
                        return
                    end
                    if newName == oldName then
                        dialog:Hide()
                        return
                    end
                    local sets = ns.ActionBarsModule and ns.ActionBarsModule:GetActionBarSets()
                    if sets and sets[newName] then
                        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["AB_SET_NAME_EXISTS"])
                        return
                    end
                    if ns.ActionBarsModule then
                        local success = ns.ActionBarsModule:RenameActionBarSet(oldName, newName)
                        if success then
                            selectedSetName = newName
                            if split then
                                ns.UI.BuildActionBarSetsList(split, "")
                                ns.UI.ShowSetDetails(split, newName)
                            end
                        end
                    end
                end
                dialog:Hide()
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    })

    local cf = result.contentFrame
    local msgText = OneWoW_GUI:CreateFS(cf, 12)
    msgText:SetPoint("TOP", cf, "TOP", 0, -10)
    msgText:SetWidth(380)
    msgText:SetText(string.format(L["AB_RENAME_SET_MESSAGE"], oldName))
    OneWoW_GUI:BindThemeColor(msgText, "text", "TEXT_PRIMARY")
    msgText:SetJustifyH("CENTER")

    local nameBox = OneWoW_GUI:CreateEditBox(cf, {
        width = 300,
        height = 28,
        placeholder = "",
    })
    nameBox:SetPoint("TOP", msgText, "BOTTOM", 0, -12)
    nameBox:SetText(oldName)
    nameBox:HighlightText()
    nameBox:SetFocus()

    result.frame.nameEditBox = nameBox

    OneWoW_GUI:ApplyFontToFrame(result.frame)
    result.frame:Show()
end

local function ShowDeleteDialog(split, setName)
    local result = OneWoW_GUI:CreateConfirmDialog({
        name = "OneWoW_AT_DeleteSetDialog",
        showBrand = true,
        title = L["AB_DELETE_SET_TITLE"],
        message = string.format(L["AB_DELETE_SET_MESSAGE"], setName),
        buttons = {
            { text = DELETE, danger = true, onClick = function(dialog)
                if ns.ActionBarsModule then
                    ns.ActionBarsModule:DeleteActionBarSet(setName)
                    selectedSetName = nil
                    selectedRow = nil
                    if split then
                        ns.UI.BuildActionBarSetsList(split, "")
                        OneWoW_GUI:ClearFrame(split.detailScrollChild)
                        split.detailTitle:SetText(L["AB_SET_DETAILS"])
                        split.detailTitle:Show()
                        if split.rightStatusText then
                            split.rightStatusText:SetText("")
                        end
                    end
                end
                dialog:Hide()
            end },
            { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
        },
    })
    OneWoW_GUI:ApplyFontToFrame(result.frame)
    result.frame:Show()
end

local function ShowDetailPlaceholder(detailScrollChild, message)
    OneWoW_GUI:ClearFrame(detailScrollChild)
    local placeholder = OneWoW_GUI:CreateFS(detailScrollChild, 12)
    placeholder:SetPoint("TOP", detailScrollChild, "TOP", 0, -40)
    placeholder:SetWidth(detailScrollChild:GetWidth() - 20)
    placeholder:SetText(message)
    OneWoW_GUI:BindThemeColor(placeholder, "text", "TEXT_MUTED")
    placeholder:SetJustifyH("CENTER")
    detailScrollChild:SetHeight(math.max(100, placeholder:GetStringHeight() + 60))
end

function ns.UI.ShowSetDetails(split, setName)
    local detailScrollChild = split.detailScrollChild
    local fw = split.detailScrollFrame:GetWidth()
    if fw > 0 then
        detailScrollChild:SetWidth(fw)
    end
    OneWoW_GUI:ClearFrame(detailScrollChild)

    if not setName then
        split.detailTitle:SetText(L["AB_SET_DETAILS"])
        split.detailTitle:Show()
        ShowDetailPlaceholder(detailScrollChild, L["AB_SET_NO_SELECTION"])
        return
    end

    if not ns.ActionBarsModule then
        split.detailTitle:SetText(L["AB_NO_DATA_AVAILABLE"])
        split.detailTitle:Show()
        return
    end

    local setData = ns.ActionBarsModule:GetActionBarSet(setName)
    if not setData or not setData.bars then
        split.detailTitle:SetText(L["AB_NO_DATA_AVAILABLE"])
        split.detailTitle:Show()
        return
    end

    split.detailTitle:Hide()

    wipe(selectedBars)

    local yOffset = -10

    local headerBox = OneWoW_GUI:CreateFrame(detailScrollChild, {
        bgColor = "BG_SECONDARY",
        shadow = true,
    })
    headerBox:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", 0, yOffset)
    headerBox:SetPoint("TOPRIGHT", detailScrollChild, "TOPRIGHT", 0, yOffset)

    local headerTitle = OneWoW_GUI:CreateFS(headerBox, 16)
    headerTitle:SetJustifyH("LEFT")
    headerTitle:SetJustifyV("MIDDLE")
    headerTitle:SetWordWrap(false)
    headerTitle:SetText(setName)
    OneWoW_GUI:BindThemeColor(headerTitle, "text", "ACCENT_PRIMARY")

    local sourceText = OneWoW_GUI:CreateFS(headerBox, 10)
    sourceText:SetJustifyH("LEFT")
    sourceText:SetWordWrap(true)
    local charName = setData.sourceChar and setData.sourceChar:match("^([^%-]+)") or "?"
    sourceText:SetText(string.format(L["AB_SET_SOURCE"], charName, setData.sourceSpec or "?"))
    OneWoW_GUI:BindThemeColor(sourceText, "text", "TEXT_SECONDARY")

    local updatedText
    if setData.lastUpdate then
        updatedText = OneWoW_GUI:CreateFS(headerBox, 10)
        updatedText:SetJustifyH("LEFT")
        updatedText:SetWordWrap(true)
        local updatedStamp = date("%Y-%m-%d %H:%M", setData.lastUpdate)
        updatedText:SetText(string.format(L["AB_SET_UPDATED"], updatedStamp))
        OneWoW_GUI:BindThemeColor(updatedText, "text", "TEXT_SECONDARY")
    end

    local renameBtn = OneWoW_GUI:CreateFitTextButton(headerBox, {
        text = L["RENAME"],
        height = 24,
        paddingX = 12,
        onClick = function()
            ShowRenameDialog(split, setName)
        end,
    })

    local deleteBtn = OneWoW_GUI:CreateFitTextButton(headerBox, {
        text = DELETE,
        height = 24,
        paddingX = 12,
        danger = true,
        onClick = function()
            ShowDeleteDialog(split, setName)
        end,
    })

    local restoreLabel = OneWoW_GUI:CreateFS(headerBox, 12)
    restoreLabel:SetJustifyH("LEFT")
    restoreLabel:SetJustifyV("MIDDLE")
    restoreLabel:SetText(L["AB_LABEL_RESTORE"])
    OneWoW_GUI:BindThemeColor(restoreLabel, "text", "TEXT_PRIMARY")

    local restoreAllBtn = OneWoW_GUI:CreateFitTextButton(headerBox, {
        text = L["AB_BTN_ALL_BARS"],
        height = 24,
        paddingX = 12,
        danger = true,
        onClick = function()
            ShowRestoreAllDialog(setName)
        end,
    })

    local restoreSelectedBtn = OneWoW_GUI:CreateFitTextButton(headerBox, {
        text = L["AB_BTN_SELECTED"],
        height = 24,
        paddingX = 12,
        danger = true,
        onClick = function()
            local barList = BuildSelectedBarList()
            if #barList == 0 then
                return
            end
            ShowRestoreSelectedDialog(setName, barList, split)
        end,
    })
    restoreSelectedBtn:SetEnabled(false)

    local function refreshRestoreSelectedEnabled()
        restoreSelectedBtn:SetEnabled(next(selectedBars) ~= nil)
    end

    local keybindCount = 0
    if setData.keybinds and setData.keybinds.bindings then
        for _ in pairs(setData.keybinds.bindings) do
            keybindCount = keybindCount + 1
        end
    end

    local restoreKeybindsBtn = OneWoW_GUI:CreateFitTextButton(headerBox, {
        text = L["AB_BTN_KEYBINDS"],
        height = 24,
        paddingX = 12,
        onClick = function()
            if ns.ActionBarsModule then
                ns.ActionBarsModule:RestoreKeybindsFromSet(setName)
            end
        end,
    })
    if keybindCount == 0 then
        restoreKeybindsBtn:SetEnabled(false)
    end

    local accountMacros = 0
    local charMacros = 0
    if setData.macros then
        if setData.macros.account then
            for _ in pairs(setData.macros.account) do accountMacros = accountMacros + 1 end
        end
        if setData.macros.character then
            for _ in pairs(setData.macros.character) do charMacros = charMacros + 1 end
        end
    end
    local macroCount = accountMacros + charMacros

    local restoreMacrosBtn = OneWoW_GUI:CreateFitTextButton(headerBox, {
        text = MACROS,
        height = 24,
        paddingX = 12,
        onClick = function()
            ShowRestoreMacrosDialog(setName, setData)
        end,
    })
    if macroCount == 0 then
        restoreMacrosBtn:SetEnabled(false)
    end

    local function LayoutHeader()
        local pad = 10
        local y = -8
        renameBtn:ClearAllPoints()
        renameBtn:SetPoint("TOPRIGHT", headerBox, "TOPRIGHT", -pad, y)
        deleteBtn:ClearAllPoints()
        deleteBtn:SetPoint("RIGHT", renameBtn, "LEFT", -6, 0)
        local titleH = headerTitle:GetStringHeight() or 18
        local btnH = renameBtn:GetHeight() or 24
        if btnH > titleH then titleH = btnH end
        headerTitle:ClearAllPoints()
        headerTitle:SetPoint("TOPLEFT", headerBox, "TOPLEFT", pad, y)
        headerTitle:SetPoint("TOPRIGHT", deleteBtn, "TOPLEFT", -8, 0)
        headerTitle:SetHeight(titleH)
        y = y - titleH - 8
        sourceText:ClearAllPoints()
        sourceText:SetPoint("TOPLEFT", headerBox, "TOPLEFT", pad, y)
        sourceText:SetPoint("TOPRIGHT", headerBox, "TOPRIGHT", -pad, y)
        local sourceCopy = sourceText:GetText()
        if sourceCopy then sourceText:SetText(sourceCopy) end
        y = y - (sourceText:GetStringHeight() or 12) - 2
        if updatedText then
            updatedText:ClearAllPoints()
            updatedText:SetPoint("TOPLEFT", headerBox, "TOPLEFT", pad, y)
            updatedText:SetPoint("TOPRIGHT", headerBox, "TOPRIGHT", -pad, y)
            local updatedCopy = updatedText:GetText()
            if updatedCopy then updatedText:SetText(updatedCopy) end
            y = y - (updatedText:GetStringHeight() or 12) - 2
        end
        y = y - 6
        local rowH = restoreAllBtn:GetHeight() or 24
        restoreLabel:ClearAllPoints()
        restoreLabel:SetPoint("TOPLEFT", headerBox, "TOPLEFT", pad, y)
        restoreLabel:SetHeight(rowH)
        restoreAllBtn:ClearAllPoints()
        restoreAllBtn:SetPoint("LEFT", restoreLabel, "RIGHT", 8, 0)
        restoreSelectedBtn:ClearAllPoints()
        restoreSelectedBtn:SetPoint("LEFT", restoreAllBtn, "RIGHT", 8, 0)
        restoreKeybindsBtn:ClearAllPoints()
        restoreKeybindsBtn:SetPoint("LEFT", restoreSelectedBtn, "RIGHT", 8, 0)
        restoreMacrosBtn:ClearAllPoints()
        restoreMacrosBtn:SetPoint("LEFT", restoreKeybindsBtn, "RIGHT", 8, 0)
        y = y - rowH - 8
        headerBox:SetHeight(math.abs(y))
    end
    LayoutHeader()

    yOffset = yOffset - headerBox:GetHeight() - 10

    local showAllCheckbox = OneWoW_GUI:CreateCheckbox(detailScrollChild, {
        label = L["AB_SHOW_ALL_BARS"],
        checked = showAllBars,
        onClick = function(myself)
            showAllBars = myself:GetChecked() and true or false
            if selectedSetName then
                ns.UI.ShowSetDetails(split, selectedSetName)
            end
        end,
    })
    showAllCheckbox:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", 10, yOffset)
    yOffset = yOffset - showAllCheckbox:GetMeasuredHeight() - 8

    local barOrder = BAR_DISPLAY_ORDER
    local SWITCH_W = 32
    local SWITCH_H = 19
    local CHECK_GAP = 4

    for _, barNumber in ipairs(barOrder) do
        local barData = setData.bars and setData.bars[barNumber]

        if showAllBars or (barData and barData.slots) then
            local BAR_HEADER_H = 20
            local slotGap = 6
            local SLOT_SIZE = 32
            local SLOT_STEP = 36
            local slotXStart = 10 + SWITCH_W + CHECK_GAP
            local iconRowRight = slotXStart + ((12 - 1) * SLOT_STEP) + SLOT_SIZE

            local capturedBarNumber = barNumber
            local barLabel = OneWoW_GUI:CreateFS(detailScrollChild, 13)
            barLabel:SetJustifyH("LEFT")
            barLabel:SetJustifyV("MIDDLE")
            barLabel:SetWordWrap(false)
            barLabel:SetText(L[BAR_NAMES[capturedBarNumber]] or string.format(L["AB_LABEL_BAR"], capturedBarNumber))
            OneWoW_GUI:BindThemeColor(barLabel, "text", "TEXT_PRIMARY")
            local headerH = barLabel:GetStringHeight() or BAR_HEADER_H
            if headerH < BAR_HEADER_H then headerH = BAR_HEADER_H end

            local restoreBarBtn
            if barData and barData.slots then
                restoreBarBtn = OneWoW_GUI:CreateFitTextButton(detailScrollChild, {
                    text = L["AB_LABEL_RESTORE"],
                    height = headerH,
                    paddingX = 12,
                    minWidth = 30,
                    onClick = function()
                        ShowRestoreBarDialog(setName, capturedBarNumber)
                    end,
                })
                restoreBarBtn:SetPoint("TOPRIGHT", detailScrollChild, "TOPLEFT", iconRowRight, yOffset)
            end

            barLabel:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", 10, yOffset)
            if restoreBarBtn then
                barLabel:SetPoint("TOPRIGHT", restoreBarBtn, "TOPLEFT", -8, 0)
            else
                barLabel:SetPoint("RIGHT", detailScrollChild, "RIGHT", -10, 0)
            end
            barLabel:SetHeight(headerH)

            local slotYOffset = yOffset - headerH - slotGap

            if barData and barData.slots then
                local barCheck = OneWoW_GUI:CreateCheckbox(detailScrollChild, {
                    label = "",
                    checked = selectedBars[capturedBarNumber],
                    onClick = function(myself)
                        if myself:GetChecked() then
                            selectedBars[capturedBarNumber] = true
                        else
                            selectedBars[capturedBarNumber] = nil
                        end
                        refreshRestoreSelectedEnabled()
                    end,
                })
                barCheck:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", 10, slotYOffset - ((SLOT_SIZE - SWITCH_H) / 2))
            end

            for slotIndex = 1, 12 do
                local capturedSlot = slotIndex
                local slotData = barData and barData.slots and barData.slots[capturedSlot]
                local xPos = slotXStart + ((capturedSlot - 1) * SLOT_STEP)

                local fillColor, edgeColor
                if slotData then
                    local r, g, b = unpack(ns.ActionBarsModule:GetActionColor(slotData))
                    fillColor = { r * 0.3, g * 0.3, b * 0.3, 1 }
                    edgeColor = { r, g, b, 1 }
                end
                local slotFrame = OneWoW_GUI:CreateFrame(detailScrollChild, {
                    width = SLOT_SIZE,
                    height = SLOT_SIZE,
                    bgColor = "BG_SECONDARY",
                    borderColor = "BORDER_SUBTLE",
                    fillColor = fillColor,
                    edgeColor = edgeColor,
                })
                slotFrame:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", xPos, slotYOffset)

                if slotData then

                    local slotIcon = slotFrame:CreateTexture(nil, "ARTWORK")
                    slotIcon:SetPoint("TOPLEFT", slotFrame, "TOPLEFT", 2, -2)
                    slotIcon:SetPoint("BOTTOMRIGHT", slotFrame, "BOTTOMRIGHT", -2, 2)
                    slotIcon:SetTexture(slotData.texture or "Interface\\Icons\\INV_Misc_QuestionMark")
                    slotIcon:SetTexCoord(0.1, 0.9, 0.1, 0.9)

                    if slotData.actionType == "spell" and slotData.spellID == 1229376 then
                        local assistOverlay = OneWoW_GUI:CreateFS(slotFrame, 10)
                        assistOverlay:SetAllPoints()
                        assistOverlay:SetText("AC")
                        assistOverlay:SetJustifyH("CENTER")
                        assistOverlay:SetJustifyV("MIDDLE")
                        OneWoW_GUI:BindThemeColor(assistOverlay, "text", "ACCENT_PRIMARY")
                    end

                    local slotLabel = L[BAR_NAMES[capturedBarNumber]] or string.format(L["AB_LABEL_BAR"], capturedBarNumber)
                    slotFrame:EnableMouse(true)
                    slotFrame:SetScript("OnEnter", function(self)
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        local displayName = ns.ActionBarsModule:GetDisplayText(slotData)
                        GameTooltip:SetText(displayName or UNKNOWN, r, g, b, 1)

                        local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
                        if slotData.actionType == "spell" and slotData.spellID == 1229376 then
                            local wr, wg, wb = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
                            GameTooltip:AddLine(L["AB_ASSISTED_COMBAT"], wr, wg, wb)
                        elseif slotData.actionType == "spell" and slotData.spellID then
                            GameTooltip:AddLine(string.format(L["AB_SPELL_ID"], slotData.spellID), mr, mg, mb)
                        elseif slotData.actionType == "item" and slotData.itemID then
                            GameTooltip:AddLine(string.format(L["AB_ITEM_ID"], slotData.itemID), mr, mg, mb)
                        elseif slotData.actionType == "macro" and slotData.macroBody then
                            local firstLine = slotData.macroBody:match("([^\r\n]+)")
                            if firstLine and #firstLine > 0 then
                                if #firstLine > 40 then
                                    firstLine = firstLine:sub(1, 37) .. "..."
                                end
                                local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                                GameTooltip:AddLine(firstLine, sr, sg, sb)
                            end
                        end

                        local lr, lg, lb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                        GameTooltip:AddLine(slotLabel .. ", " .. string.format(L["AB_LABEL_SLOT"], capturedSlot), lr, lg, lb)
                        GameTooltip:Show()
                    end)
                    slotFrame:SetScript("OnLeave", function()
                        GameTooltip:Hide()
                    end)
                end

                slotFrame:Show()
            end

            yOffset = yOffset - headerH - slotGap - SLOT_SIZE - 14
        end
    end

    local newHeight = math.max(400, math.abs(yOffset) + 20)
    detailScrollChild:SetHeight(newHeight)
    split.UpdateDetailThumb()

    if split.rightStatusText then
        split.rightStatusText:SetText(setName)
    end

    OneWoW_GUI:ApplyFontToFrame(split.detailScrollChild)
end

function ns.UI.BuildActionBarSetsList(split, filterText)
    local listScrollChild = split.listScrollChild
    OneWoW_GUI:ClearFrame(listScrollChild)
    selectedRow = nil

    if not ns.ActionBarsModule then
        ShowDetailPlaceholder(listScrollChild, L["AB_SET_EMPTY"])
        if split.leftStatusText then split.leftStatusText:SetText("") end
        return
    end

    local sets = ns.ActionBarsModule:GetActionBarSets()
    local setNames = {}
    for name, data in pairs(sets) do
        table.insert(setNames, { name = name, data = data })
    end

    table.sort(setNames, function(a, b)
        return (a.name or "") < (b.name or "")
    end)

    local filter = (filterText and #filterText > 0) and filterText:lower() or nil
    local shownCount = 0
    local totalCount = #setNames

    local yOffset = -5
    local rowHeight = 32

    local function matchesFilter(entry)
        if not filter then return true end
        return entry.name and entry.name:lower():find(filter, 1, true)
    end

    local favEntries = {}
    for _, entry in ipairs(setNames) do
        if ns.IsFavoriteBarSet(entry.name) and matchesFilter(entry) then
            local cls = entry.data.sourceClass or "UNKNOWN"
            if not activeFilterClass or activeFilterClass == cls then
                table.insert(favEntries, entry)
            end
        end
    end
    table.sort(favEntries, function(a, b)
        return (a.name or "") < (b.name or "")
    end)

    if #favEntries > 0 then
        local favLabel = OneWoW_GUI:CreateFS(listScrollChild, 10)
        favLabel:SetPoint("TOPLEFT", listScrollChild, "TOPLEFT", 8, yOffset)
        favLabel:SetPoint("TOPRIGHT", listScrollChild, "TOPRIGHT", -8, yOffset)
        favLabel:SetJustifyH("LEFT")
        favLabel:SetText(FAVORITES)
        OneWoW_GUI:BindThemeColor(favLabel, "text", "ACCENT_SECONDARY")
        yOffset = yOffset - favLabel:GetStringHeight() - 4

        for _, entry in ipairs(favEntries) do
            local capturedName = entry.name
            shownCount = shownCount + 1
            local hasBarData = ns.ActionBarsModule:HasSetBarData(capturedName)

            local row = OneWoW_GUI:CreateListRowBasic(listScrollChild, {
                height = rowHeight,
                label = capturedName,
                showDot = true,
                dotEnabled = hasBarData,
                favoriteToggle = {
                    isFavorite = true,
                    size = 16,
                    tooltipTitle = L["AB_FAVORITE_SET_TT"],
                    tooltipText = L["AB_FAVORITE_SET_TT_DESC"],
                    onChange = function(isFav)
                        ns.SetFavoriteBarSet(capturedName, isFav)
                        ns.UI.BuildActionBarSetsList(split, split.searchBox and split.searchBox:GetSearchText() or "")
                    end,
                },
                onClick = function(self)
                    if selectedRow and selectedRow ~= self then
                        selectedRow:SetActive(false)
                    end
                    selectedSetName = capturedName
                    selectedRow = self
                    self:SetActive(true)
                    ns.UI.ShowSetDetails(split, capturedName)
                end,
            })
            row:SetPoint("TOPLEFT", listScrollChild, "TOPLEFT", 4, yOffset)
            row:SetPoint("TOPRIGHT", listScrollChild, "TOPRIGHT", -4, yOffset)

            if selectedSetName == capturedName then
                row:SetActive(true)
                selectedRow = row
            end

            yOffset = yOffset - rowHeight - 4
        end

        yOffset = yOffset - 8
    end

    local classBuckets = {}
    local classOrder = {}

    for _, entry in ipairs(setNames) do
        local className = entry.data.sourceClass or "UNKNOWN"
        if not classBuckets[className] then
            classBuckets[className] = {}
            table.insert(classOrder, className)
        end
        table.insert(classBuckets[className], entry)
    end

    table.sort(classOrder, function(a, b)
        return ClassLabel(a) < ClassLabel(b)
    end)

    for _, className in ipairs(classOrder) do
        if not activeFilterClass or activeFilterClass == className then
            local entries = classBuckets[className]
            local filteredEntries = {}

            for _, entry in ipairs(entries) do
                if ns.IsFavoriteBarSet(entry.name) then
                    -- Listed under Favorites only
                elseif not filter or entry.name:lower():find(filter, 1, true) then
                    table.insert(filteredEntries, entry)
                end
            end

            if #filteredEntries > 0 then
                local classColor = RAID_CLASS_COLORS[className]
                local catLabel = OneWoW_GUI:CreateFS(listScrollChild, 10)
                catLabel:SetPoint("TOPLEFT", listScrollChild, "TOPLEFT", 8, yOffset)
                catLabel:SetPoint("TOPRIGHT", listScrollChild, "TOPRIGHT", -8, yOffset)
                catLabel:SetJustifyH("LEFT")
                catLabel:SetText(ClassLabel(className))
                if classColor then
                    catLabel:SetTextColor(classColor.r, classColor.g, classColor.b)
                else
                    OneWoW_GUI:BindThemeColor(catLabel, "text", "ACCENT_SECONDARY")
                end
                yOffset = yOffset - catLabel:GetStringHeight() - 4

                for _, entry in ipairs(filteredEntries) do
                    local capturedName = entry.name
                    shownCount = shownCount + 1

                    local hasBarData = ns.ActionBarsModule:HasSetBarData(capturedName)

                    local row = OneWoW_GUI:CreateListRowBasic(listScrollChild, {
                        height = rowHeight,
                        label = capturedName,
                        showDot = true,
                        dotEnabled = hasBarData,
                        favoriteToggle = {
                            isFavorite = false,
                            size = 16,
                            tooltipTitle = L["AB_FAVORITE_SET_TT"],
                            tooltipText = L["AB_FAVORITE_SET_TT_DESC"],
                            onChange = function(isFav)
                                ns.SetFavoriteBarSet(capturedName, isFav)
                                ns.UI.BuildActionBarSetsList(split, split.searchBox and split.searchBox:GetSearchText() or "")
                            end,
                        },
                        onClick = function(self)
                            if selectedRow and selectedRow ~= self then
                                selectedRow:SetActive(false)
                            end
                            selectedSetName = capturedName
                            selectedRow = self
                            self:SetActive(true)
                            ns.UI.ShowSetDetails(split, capturedName)
                        end,
                    })
                    row:SetPoint("TOPLEFT", listScrollChild, "TOPLEFT", 4, yOffset)
                    row:SetPoint("TOPRIGHT", listScrollChild, "TOPRIGHT", -4, yOffset)

                    if selectedSetName == capturedName then
                        row:SetActive(true)
                        selectedRow = row
                    end

                    yOffset = yOffset - rowHeight - 4
                end

                yOffset = yOffset - 8
            end
        end
    end

    if shownCount == 0 then
        ShowDetailPlaceholder(listScrollChild, L["AB_SET_EMPTY"])
    end

    listScrollChild:SetHeight(math.max(400, math.abs(yOffset) + 10))
    split.UpdateListThumb()

    if split.leftStatusText then
        if filter or activeFilterClass then
            split.leftStatusText:SetText(string.format(L["AB_SETS_FILTERED"], shownCount, totalCount))
        else
            split.leftStatusText:SetText(string.format(L["AB_SETS_COUNT"], totalCount))
        end
    end

    OneWoW_GUI:ApplyFontToFrame(listScrollChild)
end

function ns.UI.CreateActionBarsTab(parent)
    local gap = OneWoW_GUI:SettingsPageGap()
    local contentPanel = OneWoW_GUI:CreateLayoutFrame(parent)
    contentPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    contentPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    parent.contentPanel = contentPanel

    local controlPanel = OneWoW_GUI:CreateFrame(contentPanel, {
        height = 50,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
    controlPanel:SetPoint("TOPLEFT", contentPanel, "TOPLEFT", gap, -gap)
    controlPanel:SetPoint("TOPRIGHT", contentPanel, "TOPRIGHT", -gap, -gap)

    local controlTitle = OneWoW_GUI:CreateFS(controlPanel, 12)
    controlTitle:SetPoint("LEFT", controlPanel, "LEFT", 10, 0)
    controlTitle:SetJustifyH("LEFT")
    controlTitle:SetWordWrap(false)
    local currentSpec = select(2, C_SpecializationInfo.GetSpecializationInfo(C_SpecializationInfo.GetSpecialization())) or UNKNOWN
    local playerName = UnitName("player")
    controlTitle:SetText(playerName .. " - " .. currentSpec)
    OneWoW_GUI:BindThemeColor(controlTitle, "text", "ACCENT_PRIMARY")

    local splitContainer = OneWoW_GUI:CreateLayoutFrame(contentPanel)
    splitContainer:SetPoint("TOPLEFT", controlPanel, "BOTTOMLEFT", 0, -gap)
    splitContainer:SetPoint("BOTTOMRIGHT", contentPanel, "BOTTOMRIGHT", 0, gap)

    local split = OneWoW_GUI:CreateSplitPanel(splitContainer, {
        showSearch = true,
        searchPlaceholder = L["AB_SEARCH_HINT"],
    })

    split.listTitle:SetText(L["AB_SETS_LIST"])
    split.detailTitle:SetText(L["AB_SET_DETAILS"])

    local backupBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["AB_BACKUP_SET"],
        height = 28,
        onClick = function()
            ShowBackupDialog(split)
        end,
    })
    backupBtn:SetPoint("RIGHT", controlPanel, "RIGHT", -10, 0)

    local filterDropdown = OneWoW_GUI:CreateDropdown(controlPanel, {
        width = 160,
        height = 28,
        text = ALL_CLASSES,
    })
    filterDropdown:SetPoint("RIGHT", backupBtn, "LEFT", -10, 0)
    controlTitle:SetPoint("RIGHT", filterDropdown, "LEFT", -10, 0)

    local fittingBar = false
    local function FitControlBar()
        if fittingBar then return end
        fittingBar = true
        local textH = controlTitle:GetStringHeight() or 14
        local btnH = backupBtn:GetHeight() or 28
        local dropH = filterDropdown:GetHeight() or 28
        local h = textH
        if btnH > h then h = btnH end
        if dropH > h then h = dropH end
        h = h + 16
        if h < 50 then h = 50 end
        controlPanel:SetHeight(h)
        fittingBar = false
    end
    FitControlBar()
    controlPanel:HookScript("OnSizeChanged", FitControlBar)

    OneWoW_GUI:AttachFilterMenu(filterDropdown, {
        searchable = false,
        buildItems = function()
            local items = {{ value = nil, text = ALL_CLASSES }}
            local sets = ns.ActionBarsModule and ns.ActionBarsModule:GetActionBarSets() or {}
            local classesFound = {}
            for _, data in pairs(sets) do
                local cls = data.sourceClass
                if cls and not classesFound[cls] then
                    classesFound[cls] = true
                    table.insert(items, {
                        value = cls,
                        text = ClassLabel(cls),
                    })
                end
            end
            table.sort(items, function(a, b)
                if a.value == nil then return true end
                if b.value == nil then return false end
                return (a.text or "") < (b.text or "")
            end)
            return items
        end,
        onSelect = function(value, displayText)
            activeFilterClass = value
            filterDropdown._text:SetText(displayText)
            local searchText = split.searchBox:GetSearchText()
            ns.UI.BuildActionBarSetsList(split, searchText)
        end,
        getActiveValue = function() return activeFilterClass end,
    })

    split.searchBox:HookScript("OnTextChanged", function(myself)
        ns.UI.BuildActionBarSetsList(split, myself:GetSearchText())
    end)

    parent.split = split
    parent.controlPanel = controlPanel
    parent.controlTitle = controlTitle

    OneWoW_GUI:ApplyFontToFrame(parent)

    C_Timer.After(0.5, function()
        ns.UI.BuildActionBarSetsList(split, "")
    end)
end

function ns.UI.RefreshActionBarsListing(actionBarsTab)
    if actionBarsTab and actionBarsTab.split then
        local searchText = actionBarsTab.split.searchBox and actionBarsTab.split.searchBox:GetSearchText() or ""
        ns.UI.BuildActionBarSetsList(actionBarsTab.split, searchText)
    end
end

function ns.UI.ShowActionBarDetails(actionBarsTab, _, _)
    if actionBarsTab and actionBarsTab.split then
        ns.UI.ShowSetDetails(actionBarsTab.split, selectedSetName)
    end
end

ns.UI.ShowRestoreBarDialog = ShowRestoreBarDialog
ns.UI.ShowRestoreAllDialog = ShowRestoreAllDialog
ns.UI.ShowRestoreSelectedDialog = ShowRestoreSelectedDialog
ns.UI.ShowRestoreMacrosDialog = ShowRestoreMacrosDialog
ns.UI.ShowBackupDialog = ShowBackupDialog
ns.UI.ShowRenameDialog = ShowRenameDialog
ns.UI.ShowDeleteDialog = ShowDeleteDialog
