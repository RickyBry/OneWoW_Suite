local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local Designer = ns.IconDesigner

local function UniqueName(text, presets)
    local name = strtrim(text)
    if name == "" or #name > 128 or name:find("[|%c]") then return nil end
    for existing in pairs(presets) do
        if existing:lower() == name:lower() then return nil end
    end
    return name
end

local function Examples(dialog, panel)
    local thumbnails = {}
    local row
    for i, preset in ipairs(Designer.Presets) do
        local column = (i - 1) % 4
        if column == 0 then row = panel:Row(72) end
        local button = OneWoW_GUI:CreateChromeButton(row, {
            width = 181, height = 72, onClick = function()
                dialog:Replace(preset.design)
                panel:SetName(ns.L[preset.label])
            end,
        })
        button:SetPoint("LEFT", column * 188, 0)
        local icon = OneWoW_GUI:CreateIconDesign(button, 42)
        icon:SetPoint("LEFT", 7, 0)
        thumbnails[i] = icon
        local name = OneWoW_GUI:CreateFS(button, 11)
        name:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        name:SetPoint("RIGHT", -5, 0)
        name:SetJustifyH("LEFT")
        name:SetWordWrap(true)
        name:SetText(ns.L[preset.label])
        OneWoW_GUI:BindThemeColor(name, "text", "TEXT_PRIMARY")
    end
    return thumbnails
end

function Designer.BuildLibrary(dialog, parent)
    local L = ns.L
    local panel = Designer.Panel(parent)
    local selectRow, nameRow = panel:Row(30), panel:Row(30)
    local feedback = panel:Row(28)
    local linkRow, hintRow, shareRow = panel:Row(30), panel:Row(28), panel:Row(30)
    local thumbnails = Examples(dialog, panel)
    local message = OneWoW_GUI:CreateFS(feedback, 12)
    message:SetPoint("LEFT")
    message:SetJustifyH("LEFT")
    message:SetWordWrap(true)
    local pending, hint
    local no = OneWoW_GUI:CreateFitTextButton(feedback, {
        text = NO, onClick = function() panel:Sync() end,
    })
    no:SetPoint("RIGHT")
    local yes = OneWoW_GUI:CreateFitTextButton(feedback, {
        text = YES, danger = true, onClick = function()
            if not pending or pending ~= dialog.saved then return end
            local store, id = Designer.Store(), Designer.PresetId(pending)
            if id then
                store.retired[id], store.presetNames[id] = store.presets[pending], nil
                if dialog.originalLink == id then dialog.originalLink = nil end
            end
            store.presets[pending] = nil
            for _, snapshot in ipairs(dialog.history) do
                if snapshot.saved == pending then snapshot.saved, snapshot.link = nil, nil end
            end
            dialog.saved, dialog.link = nil, nil
            if id then Designer.Notify(id) end
            dialog:Refresh()
        end,
    })
    yes:SetPoint("RIGHT", no, "LEFT", -8, 0)
    message:SetPoint("RIGHT", yes, "LEFT", -8, 0)
    local function Status(text, warning)
        pending = nil
        yes:Hide()
        no:Hide()
        message:SetText(text or "")
        OneWoW_GUI:BindThemeColor(message, "text", warning and "TEXT_WARNING" or "TEXT_ACCENT")
    end
    function feedback.reflow()
        return math.max(feedback.baseHeight, message:GetStringHeight())
    end
    local dropdown, caption = OneWoW_GUI:CreateDropdown(selectRow, { width = 316 })
    dropdown:SetPoint("LEFT")
    OneWoW_GUI:AttachFilterMenu(dropdown, {
        getActiveValue = function() return dialog.saved end,
        buildItems = function()
            local items = {}
            for name in pairs(Designer.Store().presets) do
                tinsert(items, { text = name, value = name })
            end
            sort(items, function(a, b) return a.text:lower() < b.text:lower() end)
            return items
        end,
        onSelect = function(name)
            dialog:Replace(Designer.Store().presets[name], name)
            panel:SetName(name)
        end,
    })
    local name = OneWoW_GUI:CreateEditBox(nameRow, { width = 316, placeholderText = L["PICKER_NAME"], maxLetters = 40 })
    name:SetPoint("LEFT")
    function panel:SetName(value)
        name:SetText(value or "")
        name:RestorePlaceholder()
        Status()
    end
    local function SaveAs(rename)
        local store = Designer.Store()
        local new = UniqueName(name:GetSearchText(), store.presets)
        if not new then
            Status(L["PICKER_BAD_NAME"], true)
            name:SetFocus()
            dialog:Layout()
            return
        end
        if rename then
            local old = dialog.saved
            local id = Designer.PresetId(old)
            if id then store.presetNames[id] = new end
            store.presets[new], store.presets[old] = store.presets[old], nil
            for _, snapshot in ipairs(dialog.history) do
                if snapshot.saved == old then snapshot.saved = new end
            end
        else
            if not dialog:HasVisibleArtwork() or not dialog:Available(dialog.draft) then
                Status(L["PICKER_INVALID"], true)
                return
            end
            store.presets[new] = Designer.Normalize(dialog.draft)
            dialog.link = nil
        end
        name:ClearFocus()
        dialog.saved = new
        dialog:Refresh()
        Status(FAVORITES .. ": " .. new)
        dialog:Layout()
    end
    function panel:StartFavorite()
        dialog:Navigate("presets")
        self:SetName("")
        Status(L["PICKER_FAVORITE_NAME"])
        dialog:Layout()
        name:SetFocus()
    end
    name:SetScript("OnEnterPressed", function() SaveAs(false) end)
    local save = OneWoW_GUI:CreateFitTextButton(selectRow, {
        text = SAVE, onClick = function()
            local id = Designer.PresetId(dialog.saved)
            Designer.Store().presets[dialog.saved] = Designer.Normalize(dialog.draft)
            if id then Designer.Notify(id) end
            dialog:Refresh()
            Status(SAVE .. ": " .. dialog.saved)
        end,
    })
    local duplicate = OneWoW_GUI:CreateFitTextButton(selectRow, {
        text = L["DUPLICATE"], onClick = function()
            -- Reserve space for the suffix without splitting a UTF-8 character.
            local base, letters = dialog.saved, 0
            for index in base:gmatch("()[^\128-\191]") do
                letters = letters + 1
                if letters > 36 or index > 120 then
                    base = base:sub(1, index - 1)
                    break
                end
            end
            local i = 2
            while Designer.Store().presets[base .. " " .. i] do i = i + 1 end
            name:SetText(base .. " " .. i)
            SaveAs(false)
        end,
    })
    local remove = OneWoW_GUI:CreateFitTextButton(selectRow, {
        text = DELETE, danger = true, onClick = function()
            Status(L["PICKER_DELETE_PROMPT"] .. "  " .. dialog.saved, true)
            pending = dialog.saved
            hint:SetText(L["PICKER_DELETED_HINT"])
            dialog:Layout()
            yes:Show()
            no:Show()
        end,
    })
    local saveAs = OneWoW_GUI:CreateFitTextButton(nameRow, {
        text = L["PICKER_SAVE_AS"], onClick = function() SaveAs(false) end,
    })
    local rename = OneWoW_GUI:CreateFitTextButton(nameRow, {
        text = L["RENAME"], onClick = function() SaveAs(true) end,
    })
    local mode = OneWoW_GUI:CreatePackedTabBar(linkRow, {
        fill = true, height = 30,
        onSelect = function(value)
            local link = value == "link" and Designer.PresetId(dialog.saved, true) or nil
            if link == dialog.link then return end
            dialog:Record()
            dialog.link = link
            dialog:Refresh()
        end,
    })
    mode:SetAllPoints()
    local modes = { { id = "copy", label = L["PICKER_COPY"] }, { id = "link", label = L["PICKER_LINK"] } }
    hint = OneWoW_GUI:CreateFS(hintRow, 12)
    hint:SetPoint("TOPLEFT")
    hint:SetPoint("TOPRIGHT")
    hint:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")
    function hintRow.reflow() return hint:GetStringHeight() end
    local code = OneWoW_GUI:CreateEditBox(shareRow, {
        placeholderText = L["PICKER_CODE"], maxLetters = 2049,
    })
    local export = OneWoW_GUI:CreateFitTextButton(shareRow, {
        text = L["PROFILES_EXPORT"], onClick = function()
            Status()
            code:SetText(Designer.Export(dialog.draft))
            code:SetFocus()
            code:HighlightText()
        end,
    })
    local import = OneWoW_GUI:CreateFitTextButton(shareRow, {
        text = L["PROFILES_IMPORT"], onClick = function()
            local design = Designer.Import(strtrim(code:GetSearchText()))
            if not design then
                Status(L["PICKER_BAD_IMPORT"], true)
            elseif not dialog:Available(design) then
                Status(L["PICKER_INVALID"], true)
            else
                code:ClearFocus()
                dialog:Replace(design)
            end
        end,
    })
    export:SetPoint("RIGHT")
    import:SetPoint("RIGHT", export, "LEFT", -8, 0)
    code:SetPoint("LEFT")
    code:SetPoint("RIGHT", import, "LEFT", -8, 0)
    local function Actions(row, buttons)
        local group = OneWoW_GUI:CreateLayoutFrame(row, { width = 418, height = 28 })
        group:SetPoint("RIGHT")
        local function Fit()
            OneWoW_GUI:LayoutPackedButtons(group, buttons, { fill = true })
        end
        OneWoW_GUI:AddFontReflow(group, Fit)
        Fit()
    end
    Actions(selectRow, { save, duplicate, remove })
    Actions(nameRow, { saveAs, rename })
    function panel:Reset()
        code:SetText("")
        code:RestorePlaceholder()
    end
    function panel:Sync()
        self:SetName(dialog.saved)
        local presets = Designer.Store().presets
        dropdown:SetEnabled(next(presets) ~= nil)
        caption:SetText(dialog.saved and FAVORITES .. ": " .. dialog.saved or FAVORITES)
        local saved = dialog.saved ~= nil
        local available = dialog:HasVisibleArtwork() and dialog:Available(dialog.draft)
        local matches = saved and Designer.Export(presets[dialog.saved]) == Designer.Export(dialog.draft)
        linkRow:SetShown(matches)
        hintRow:SetShown(saved)
        hint:SetText(L["PICKER_LINK_HINT"])
        if matches then mode:SetState({ tabs = modes, selected = dialog.link and "link" or "copy" }) end
        save:SetEnabled(saved and available)
        duplicate:SetEnabled(saved and available)
        remove:SetEnabled(saved)
        rename:SetEnabled(saved)
        saveAs:SetEnabled(available)
        export:SetEnabled(not dialog:EmptyDraft())
        for i, canvas in ipairs(thumbnails) do
            canvas:Apply(Designer.Presets[i].design, dialog.resolve, dialog.context, false)
        end
    end
    return panel
end
