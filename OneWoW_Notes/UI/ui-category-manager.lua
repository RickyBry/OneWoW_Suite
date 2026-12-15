local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS

ns.UI = ns.UI or {}

local SECTIONS = {
    { key = "notes",   label = "TAB_NOTES",   getCategories = function() return ns.NotesCategories and ns.NotesCategories:GetCategories() or {} end },
    { key = "players", label = "TAB_PLAYERS",  getCategories = function() return ns.Players and ns.Players:GetCategories() or {} end },
    { key = "npcs",    label = "TAB_NPCS",     getCategories = function() return ns.NPCs and ns.NPCs:GetCategories() or {} end },
    { key = "zones",   label = "TAB_ZONES",    getCategories = function() return ns.Zones and ns.Zones:GetCategories() or {} end },
    { key = "items",   label = "TAB_ITEMS",    getCategories = function() return ns.Items and ns.Items:GetCategories() or {} end },
    { key = "collectibles", label = "TAB_COLLECTIBLES", getCategories = function() return ns.Collectibles and ns.Collectibles:GetCategories() or {} end },
}

local BUILT_IN_CATEGORIES = {
    notes = {
        "General", "Personal", "Guild", "Raid", "Dungeon", "Quest",
        "Achievement", "Profession", "Gold Making", "PvP", "Shopping List"
    },
    players = {
        "General", "Friend", "Guild Member", "Acquaintance", "Trader",
        "PvP", "Blacklist", "Interesting", "Officer", "Crafter", "Helper"
    },
    npcs = {
        "General", "Auctioneers", "Bosses", "Event NPCs", "Flight Masters",
        "Pet Trainers", "Portals", "Profession NPCs", "PvP Vendors",
        "Quartermaster", "Quest Givers", "Rare Elites", "Repair", "Trainers",
        "Transmog", "Vendors"
    },
    zones = {
        "General", "Quest", "Farming", "Rare", "Treasure", "Dungeon", "Raid", "PvP", "Event"
    },
    items = {
        "General", "Transmog", "Crafting", "Quest", "Rare"
    },
    collectibles = {
        "General", "Want List", "Other"
    },
}

local CUSTOM_DB_KEYS = {
    notes   = "notesCustomCategories",
    players = "playerCustomCategories",
    npcs    = "npcCustomCategories",
    zones   = "zoneCustomCategories",
    items   = "itemCustomCategories",
    collectibles = "collectibleCustomCategories",
}

local function IsBuiltIn(sectionKey, categoryName)
    local builtins = BUILT_IN_CATEGORIES[sectionKey]
    if not builtins then return false end
    for _, name in ipairs(builtins) do
        if name == categoryName then return true end
    end
    return false
end

local function AddCustomCategory(sectionKey, categoryName)
    if not categoryName or categoryName == "" then
        return false, L["NOTES_CATEGORY_EMPTY"]
    end

    if sectionKey == "notes" and ns.NotesCategories then
        return ns.NotesCategories:AddCustomCategory(categoryName)
    end

    local dbKey = CUSTOM_DB_KEYS[sectionKey]
    if not dbKey then return false, L["NOTES_CATEGORY_NOT_FOUND"] end

    local sectionInfo = nil
    for _, s in ipairs(SECTIONS) do
        if s.key == sectionKey then sectionInfo = s break end
    end
    if sectionInfo then
        local allCats = sectionInfo.getCategories()
        for _, existing in ipairs(allCats) do
            if existing:lower() == categoryName:lower() then
                return false, L["NOTES_CATEGORY_EXISTS"]
            end
        end
    end

    tinsert(ns.db.global[dbKey], categoryName)
    return true
end

local function RemoveCustomCategory(sectionKey, categoryName)
    if not categoryName or categoryName == "" then
        return false, L["NOTES_CATEGORY_EMPTY"]
    end

    if IsBuiltIn(sectionKey, categoryName) then
        return false, L["NOTES_CATEGORY_BUILTIN"]
    end

    if sectionKey == "notes" and ns.NotesCategories then
        return ns.NotesCategories:RemoveCustomCategory(categoryName)
    end

    local dbKey = CUSTOM_DB_KEYS[sectionKey]
    if not dbKey then return false, L["NOTES_CATEGORY_NOT_FOUND"] end

    for i = #ns.db.global[dbKey], 1, -1 do
        if ns.db.global[dbKey][i] == categoryName then
            tremove(ns.db.global[dbKey], i)
            return true
        end
    end

    return false, L["NOTES_CATEGORY_NOT_IN_CUSTOM"]
end

function ns.UI.ShowCategoryManager(initialSection)
    local dialog = ns.UI.CreateThemedDialog({
        name           = "OneWoW_NotesCategoryManager",
        title          = L["CATMGR_TITLE"],
        width          = 450,
        height         = 500,
        destroyOnClose = true,
        buttons        = {
            { text = CLOSE, onClick = function(dlg) dlg:Hide() end },
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true

    local content = dialog.content
    local currentSection = initialSection or "notes"
    local categoryRows = {}
    local DoAdd
    local SetActiveSection

    local sectionDD, sectionText = OneWoW_GUI:CreateDropdown(content, {
        height = 26,
        text = "",
    })
    sectionDD:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -8)
    sectionDD:SetPoint("TOPRIGHT", content, "TOPRIGHT", -8, -8)

    OneWoW_GUI:AttachFilterMenu(sectionDD, {
        searchable = false,
        menuHeight = 180,
        getActiveValue = function()
            return currentSection
        end,
        buildItems = function()
            local items = {}
            for _, sectionDef in ipairs(SECTIONS) do
                items[#items + 1] = { value = sectionDef.key, text = L[sectionDef.label] }
            end
            return items
        end,
        onSelect = function(value)
            SetActiveSection(value)
        end,
    })

    local addContainer = OneWoW_GUI:CreateFrame(content, {
        height = 36,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_DEFAULT",
        backdrop = BACKDROP_INNER_NO_INSETS,
        shadow = true,
    })
    addContainer:SetPoint("TOPLEFT", sectionDD, "BOTTOMLEFT", 0, -8)
    addContainer:SetPoint("TOPRIGHT", sectionDD, "BOTTOMRIGHT", 0, -8)

    local addBtn = OneWoW_GUI:CreateFitTextButton(addContainer, {
        text = ADD,
        height = 24,
        onClick = function()
            DoAdd()
        end,
    })
    addBtn:SetPoint("RIGHT", addContainer, "RIGHT", -4, 0)

    local addInput = OneWoW_GUI:CreateEditBox(addContainer, {
        height = 24,
        showClear = false,
        placeholderText = L["NEW_CATEGORY"],
        onEnterPressed = function(myself)
            DoAdd()
            myself:ClearFocus()
        end,
    })
    addInput:SetPoint("LEFT", addContainer, "LEFT", 6, 0)
    addInput:SetPoint("RIGHT", addBtn, "LEFT", -6, 0)

    local statusLabel = OneWoW_GUI:CreateFS(content, 10)
    statusLabel:SetPoint("TOPLEFT", addContainer, "BOTTOMLEFT", 2, -4)
    OneWoW_GUI:BindThemeColor(statusLabel, "text", "TEXT_SECONDARY")
    statusLabel:SetText("")

    local scroll = ns.UI.CreateCustomScroll(content)
    scroll.container:SetPoint("TOPLEFT", addContainer, "BOTTOMLEFT", 0, -22)
    scroll.container:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -8, 4)

    local scrollChild = scroll.scrollChild

    local function RefreshCategoryList()
        for _, row in ipairs(categoryRows) do
            row:Hide()
        end
        wipe(categoryRows)

        local sectionInfo = nil
        for _, s in ipairs(SECTIONS) do
            if s.key == currentSection then sectionInfo = s break end
        end
        if not sectionInfo then return end

        local allCategories = sectionInfo.getCategories()
        local ROW_H = 30
        local ROW_GAP = 4
        local yPos = 0

        for i, catName in ipairs(allCategories) do
            local isBuiltin = IsBuiltIn(currentSection, catName)
            local removedName = catName

            local row = OneWoW_GUI:CreateFrame(scrollChild, {
                height = ROW_H,
                bgColor = "BG_PRIMARY",
                borderColor = "BORDER_SUBTLE",
                backdrop = BACKDROP_INNER_NO_INSETS,
                shadow = true,
            })
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 2, -yPos)
            row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", -2, -yPos)
            OneWoW_GUI:ApplyListRowFill(row, { zebraIndex = i })

            local delBtn
            if not isBuiltin then
                delBtn = OneWoW_GUI:CreateFitTextButton(row, {
                    text = DELETE,
                    height = 22,
                    danger = true,
                    onClick = function()
                        local ok, err = RemoveCustomCategory(currentSection, removedName)
                        if ok then
                            statusLabel:SetText(string.format(L["CATMGR_REMOVED"], removedName))
                            OneWoW_GUI:BindThemeColor(statusLabel, "text", "ACCENT_PRIMARY")
                        else
                            statusLabel:SetText(err or L["CATMGR_ERROR"])
                            OneWoW_GUI:BindThemeColor(statusLabel, "text", "TEXT_FEATURES_DISABLED")
                        end
                        RefreshCategoryList()
                    end,
                })
                delBtn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
            end

            local nameFS = OneWoW_GUI:CreateFS(row, 10)
            nameFS:SetPoint("LEFT", row, "LEFT", 8, 0)
            if delBtn then
                nameFS:SetPoint("RIGHT", delBtn, "LEFT", -6, 0)
            else
                nameFS:SetPoint("RIGHT", row, "RIGHT", -8, 0)
            end
            nameFS:SetJustifyH("LEFT")
            nameFS:SetText(catName)
            OneWoW_GUI:BindThemeColor(nameFS, "text", isBuiltin and "TEXT_SECONDARY" or "TEXT_PRIMARY")

            categoryRows[#categoryRows + 1] = row
            yPos = yPos + ROW_H + ROW_GAP
        end

        scrollChild:SetHeight(math.max(1, yPos))
        scroll.scrollFrame:SetVerticalScroll(0)
        scroll.UpdateThumb()
    end

    SetActiveSection = function(sectionKey)
        currentSection = sectionKey
        statusLabel:SetText("")
        OneWoW_GUI:BindThemeColor(statusLabel, "text", "TEXT_SECONDARY")
        addInput:SetText("")
        addInput:RestorePlaceholder()
        addInput:ClearFocus()
        sectionDD._activeValue = sectionKey
        for _, sectionDef in ipairs(SECTIONS) do
            if sectionDef.key == sectionKey then
                sectionText:SetText(L[sectionDef.label])
                break
            end
        end
        RefreshCategoryList()
    end

    DoAdd = function()
        local name = addInput:GetSearchText()
        if not name then return end
        name = strtrim(name)
        if name == "" then return end

        local ok, err = AddCustomCategory(currentSection, name)
        if ok then
            statusLabel:SetText(string.format(L["CATMGR_ADDED"], name))
            OneWoW_GUI:BindThemeColor(statusLabel, "text", "ACCENT_PRIMARY")
            addInput:SetText("")
            addInput:RestorePlaceholder()
            addInput:ClearFocus()
            RefreshCategoryList()
        else
            statusLabel:SetText(err or L["CATMGR_ERROR"])
            OneWoW_GUI:BindThemeColor(statusLabel, "text", "TEXT_FEATURES_DISABLED")
        end
    end

    SetActiveSection(currentSection)
    dialog:Show()
end
