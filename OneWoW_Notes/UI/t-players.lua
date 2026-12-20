local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.UI = ns.UI or {}

local selectedPlayer  = nil
local playerListItems = {}
local categoryFilter  = "All"
local storageFilter   = "All"
local searchFilter    = ""
local currentSort     = { by = "name", ascending = true }

local detailPanel    = nil
local emptyMessage   = nil
local leftStatusText = nil
local scrollChild    = nil

local MEDIA = OneWoW_GUI.Constants.MEDIA_BASE
local C = OneWoW_GUI.Constants
local Detail = ns.Constants.Detail

local CLASS_IDS = {
    WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5,
    DEATHKNIGHT = 6, SHAMAN = 7, MAGE = 8, WARLOCK = 9, MONK = 10,
    DRUID = 11, DEMONHUNTER = 12, EVOKER = 13,
}

local RACE_IDS = {
    Human = 1, Orc = 2, Dwarf = 3,
    ["Night Elf"] = 4, NightElf = 4,
    Undead = 5, Scourge = 5,
    Tauren = 6, Gnome = 7, Troll = 8, Goblin = 9,
    ["Blood Elf"] = 10, BloodElf = 10,
    Draenei = 11, Worgen = 22, Pandaren = 24,
    Nightborne = 27,
    ["Highmountain Tauren"] = 28, HighmountainTauren = 28,
    ["Void Elf"] = 29, VoidElf = 29,
    ["Lightforged Draenei"] = 30, LightforgedDraenei = 30,
    ["Zandalari Troll"] = 31, ZandalariTroll = 31,
    ["Kul Tiran"] = 32, KulTiran = 32,
    ["Dark Iron Dwarf"] = 34, DarkIronDwarf = 34,
    Vulpera = 35, Mechagnome = 37, Dracthyr = 52, Earthen = 84,
}

local PROFESSION_SKILL_LINE = {
    Alchemy = 171, Blacksmithing = 164, Enchanting = 333, Engineering = 202,
    Herbalism = 182, Inscription = 773, Jewelcrafting = 755, Leatherworking = 165,
    Mining = 186, Skinning = 393, Tailoring = 197,
}

local function ClassLabel(classFile)
    if not classFile or classFile == "" then
        return ""
    end
    local classID = CLASS_IDS[classFile]
    if classID then
        local info = C_CreatureInfo.GetClassInfo(classID)
        if info then
            return info.className
        end
    end
    return classFile
end

local function RaceLabel(race)
    if not race or race == "" then
        return ""
    end
    local raceID = RACE_IDS[race]
    if raceID then
        local info = C_CreatureInfo.GetRaceInfo(raceID)
        if info then
            return info.raceName
        end
    end
    return race
end

local function ProfessionLabel(token)
    if not token or token == "" or token == "None" then
        return NONE
    end
    local skillLine = PROFESSION_SKILL_LINE[token]
    if skillLine then
        local name = C_TradeSkillUI.GetTradeSkillDisplayName(skillLine)
        if name ~= "" then
            return name
        end
    end
    return token
end

local function PrintPlayers(message)
    print(string.format(L["PLAYER_CHAT_PREFIX"], message))
end

local function CreateBubble(parent, bgColor, height)
    return OneWoW_GUI:CreateFrame(parent, {
        backdrop = C.BACKDROP_INNER_NO_INSETS,
        bgColor = bgColor or "BG_PRIMARY",
        shadow = true,
        height = height,
    })
end

local function HookTooltip(widget, title, body, anchor)
    widget:HookScript("OnEnter", function(self)
        local tip = body
        if type(body) == "function" then
            tip = body()
        end
        GameTooltip:SetOwner(self, anchor or "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(title, r, g, b)
        if tip and tip ~= "" then
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(tip, sr, sg, sb, true)
        end
        GameTooltip:Show()
    end)
    widget:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

local function CreateOptionsDropdown(parent, labelPrefix, width, height)
    local dropdown, textFS = OneWoW_GUI:CreateDropdown(parent, {
        width = width,
        height = height,
    })
    dropdown._value = nil
    dropdown._displayText = ""
    dropdown._labelPrefix = labelPrefix or ""
    dropdown._options = {}
    dropdown.onSelect = nil

    local function RefreshText()
        if dropdown._labelPrefix ~= "" then
            textFS:SetText(dropdown._labelPrefix .. ": " .. dropdown._displayText)
        else
            textFS:SetText(dropdown._displayText)
        end
    end

    function dropdown:SetOptions(options)
        self._options = options
    end

    function dropdown:SetSelected(value)
        for _, opt in ipairs(self._options) do
            if opt.value == value then
                self._value = value
                self._displayText = opt.text
                self._activeValue = value
                RefreshText()
                return
            end
        end
    end

    function dropdown:GetValue()
        return self._value
    end

    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, opt in ipairs(dropdown._options) do
                items[#items + 1] = {
                    value = opt.value,
                    text = opt.text,
                    rightText = opt.rightText,
                }
            end
            return items
        end,
        onSelect = function(value, displayText)
            dropdown._value = value
            dropdown._displayText = displayText
            dropdown._activeValue = value
            RefreshText()
            if dropdown.onSelect then
                dropdown.onSelect(value, displayText)
            end
        end,
        getActiveValue = function()
            return dropdown._value
        end,
    })

    return dropdown
end

local openDialogs = {}
local confirmSerial = 0

local function NextConfirmName(prefix)
    confirmSerial = confirmSerial + 1
    return prefix .. confirmSerial
end

local function CreateNotesDialog(config)
    local name = config.name
    local cached = openDialogs[name]
    if cached and cached:IsShown() then
        cached:Raise()
        return cached
    end

    local result = OneWoW_GUI:CreateDialog({
        name = NextConfirmName(name),
        title = config.title or "",
        width = config.width or 500,
        height = config.height or 400,
        showBrand = true,
        buttons = config.buttons,
    })
    local frame = result.frame
    frame.content = result.contentFrame
    openDialogs[name] = frame
    frame:HookScript("OnHide", function()
        if frame._notesRetired then return end
        frame._notesRetired = true
        ns.UI.CloseAllOpenDropdowns()
        if openDialogs[name] == frame then
            openDialogs[name] = nil
        end
        OneWoW_GUI:RetireFrame(frame)
    end)
    return frame
end

function ns.UI.CreatePlayersTab(parent)
    do
        local p = ns.db.global.tabSortPrefs.players
        currentSort.by        = ns.UI.NormalizeSortBy(p.by) or "name"
        currentSort.ascending = p.ascending ~= false
        if p.by == "manual" then
            ns.db.global.tabSortPrefs.players = { by = "custom", ascending = p.ascending ~= false }
        end
    end

    local controlPanel = CreateBubble(parent, "BG_SECONDARY")
    controlPanel:SetPoint("TOPLEFT",  parent, "TOPLEFT",  0, 0)
    controlPanel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)

    local addTargetBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["BUTTON_ADD_TARGET"],
        height = 25,
        minWidth = 80,
        onClick = function()
            if ns.Players then
                local playerInfo = ns.Players:GetTargetPlayerInfo()
                if not playerInfo then
                    PrintPlayers(L["MSG_TARGET_PLAYER_FIRST"])
                    return
                end
                if ns.Players:GetPlayer(playerInfo.fullName) then
                    PrintPlayers(L["MSG_PLAYER_EXISTS"])
                    return
                end
                local fullName = ns.Players:AddPlayer(playerInfo.fullName, playerInfo)
                parent.RefreshPlayersList()
                if parent.SelectPlayer and fullName then parent.SelectPlayer(fullName) end
            end
        end,
    })
    addTargetBtn:SetPoint("TOPLEFT", controlPanel, "TOPLEFT", 10, -10)
    HookTooltip(addTargetBtn, L["BUTTON_ADD_TARGET"], L["TOOLTIP_BUTTON_ADD_TARGET_PLAYER_DESC"])

    local addManualBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["BUTTON_MANUAL_ENTRY"],
        height = 25,
        minWidth = 70,
        onClick = function()
            ns.UI.ShowManualPlayerEntryDialog(parent)
        end,
    })
    addManualBtn:SetPoint("LEFT", addTargetBtn, "RIGHT", 5, 0)
    HookTooltip(addManualBtn, L["BUTTON_MANUAL_ENTRY"], L["TOOLTIP_BUTTON_MANUAL_ENTRY_PLAYER_DESC"])

    local addAltsBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["PLAYER_ADD_ALTS"],
        height = 25,
        minWidth = 70,
    })
    addAltsBtn:SetPoint("LEFT", addManualBtn, "RIGHT", 5, 0)

    local function CharacterRosterReady()
        return OneWoW_AltTracker_Character_API ~= nil
    end

    local function ApplyAddAltsEnabled()
        if CharacterRosterReady() then
            addAltsBtn:Enable()
            addAltsBtn:SetAlpha(1)
        else
            addAltsBtn:Disable()
            addAltsBtn:SetAlpha(0.4)
        end
    end

    ApplyAddAltsEnabled()
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Character", ApplyAddAltsEnabled)

    addAltsBtn:SetScript("OnClick", function()
        if not CharacterRosterReady() then
            PrintPlayers(L["PLAYER_ALTS_NO_DATA"])
            return
        end
        ns.UI.ShowAddAltsDialog(parent)
    end)
    addAltsBtn:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(L["PLAYER_ADD_ALTS"], r, g, b)
        if CharacterRosterReady() then
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(L["PLAYER_ADD_ALTS_DESC"], sr, sg, sb, true)
        else
            local wr, wg, wb = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
            GameTooltip:AddLine(L["PLAYER_ALTS_NOT_INSTALLED"], wr, wg, wb, true)
        end
        GameTooltip:Show()
    end)
    addAltsBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

    local addGuildBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["PLAYER_ADD_GUILD"],
        height = 25,
        minWidth = 70,
        onClick = function()
            ns.UI.ShowAddGuildDialog(parent)
        end,
    })
    addGuildBtn:SetPoint("LEFT", addAltsBtn, "RIGHT", 5, 0)
    HookTooltip(addGuildBtn, L["PLAYER_ADD_GUILD"], L["PLAYER_ADD_GUILD_DESC"])

    local catDD = CreateOptionsDropdown(controlPanel, CATEGORY, 140, 25)
    catDD:SetPoint("LEFT", addGuildBtn, "RIGHT", 8, 0)
    local storeDD
    local function CountPlayersForFilters(ignoreDim)
        local counts = { all = 0, byCategory = {}, byStorage = { All = 0, account = 0, character = 0 } }
        if not ns.Players then return counts end
        local searchLower = (searchFilter or ""):lower()
        local allPlayers = ns.Players:GetAllPlayers()
        for fullName, pd in pairs(allPlayers) do
            if type(pd) == "table" then
                local ok = true
                if ignoreDim ~= "category" and categoryFilter ~= "All"
                    and pd.category ~= categoryFilter then
                    ok = false
                end
                if ignoreDim ~= "storage" and storageFilter ~= "All"
                    and pd.storage ~= storageFilter then
                    ok = false
                end
                if searchLower ~= "" then
                    local nameLower = (pd.name or fullName):lower()
                    if not nameLower:find(searchLower, 1, true) then
                        ok = false
                    end
                end
                if ok then
                    counts.all = counts.all + 1
                    local cat = pd.category or "General"
                    counts.byCategory[cat] = (counts.byCategory[cat] or 0) + 1
                    local stor = pd.storage == "character" and "character" or "account"
                    counts.byStorage[stor] = (counts.byStorage[stor] or 0) + 1
                    counts.byStorage.All = counts.byStorage.All + 1
                end
            end
        end
        return counts
    end
    local function RefreshCatOpts()
        local catCounts = CountPlayersForFilters("category")
        local opts = {{
            text = ALL,
            value = "All",
            rightText = ns.UI.FormatSectionCount(catCounts.all),
        }}
        if ns.Players then
            for _, c in ipairs(ns.Players:GetCategories()) do
                opts[#opts + 1] = {
                    text = c,
                    value = c,
                    rightText = ns.UI.FormatSectionCount(catCounts.byCategory[c] or 0),
                }
            end
        end
        catDD:SetOptions(opts)
        catDD:SetSelected(categoryFilter)
    end
    RefreshCatOpts()
    catDD.onSelect = function(value)
        categoryFilter = value
        parent.RefreshPlayersList()
    end

    local manageCategoriesBtn = OneWoW_GUI:CreateIconButton(controlPanel, {
        iconTexture = ns.UI.Glyph.categories,
        tint = true,
        size = 20,
        tooltipTitle = L["CATMGR_TITLE"],
        tooltipText = L["UI_MANAGE_CATEGORIES_DESC"],
        onClick = function()
            ns.UI.ShowCategoryManager("players")
        end,
    })
    manageCategoriesBtn:SetPoint("LEFT", catDD, "RIGHT", 4, 0)

    storeDD = CreateOptionsDropdown(controlPanel, L["LABEL_STORAGE"], 130, 25)
    storeDD:SetPoint("LEFT", manageCategoriesBtn, "RIGHT", 4, 0)
    local function RefreshStorageOpts()
        local storCounts = CountPlayersForFilters("storage")
        storeDD:SetOptions({
            {text = ALL, value = "All",
                rightText = ns.UI.FormatSectionCount(storCounts.byStorage.All)},
            {text = L["UI_STORAGE_ACCOUNT"], value = "account",
                rightText = ns.UI.FormatSectionCount(storCounts.byStorage.account)},
            {text = CHARACTER, value = "character",
                rightText = ns.UI.FormatSectionCount(storCounts.byStorage.character)},
        })
        storeDD:SetSelected(storageFilter)
    end
    RefreshStorageOpts()
    storeDD.onSelect = function(value)
        storageFilter = value
        parent.RefreshPlayersList()
    end

    local playerSortHandle = OneWoW_GUI:CreateSortControls(controlPanel, {
        sortFields = {
            {key = "name",     label = NAME},
            {key = "class",    label = CLASS},
            {key = "faction",  label = FACTION},
            {key = "level",    label = LEVEL},
            {key = "category", label = CATEGORY},
            {key = "custom",   label = CUSTOM},
        },
        defaultField  = currentSort.by,
        defaultAsc    = currentSort.ascending,
        dropdownWidth = 100,
        onChange = function(field, ascending)
            currentSort.by        = field
            currentSort.ascending = ascending
            ns.db.global.tabSortPrefs.players = { by = field, ascending = ascending }
            parent.RefreshPlayersList()
        end,
    })
    playerSortHandle.dropdown:SetPoint("LEFT", storeDD, "RIGHT", 6, 0)

    local helpButton = OneWoW_GUI:CreateIconButton(controlPanel, {
        iconTexture = ns.UI.Glyph.question,
        tint = true,
        size = 28,
        tooltipTitle = L["UI_HELP_PANEL_TITLE"],
        tooltipText = L["UI_NOTES_HYPERLINK_HINT"],
        tooltipAnchor = "ANCHOR_TOP",
        onClick = function()
            if not ns.UI.notesHelpPanel then
                ns.UI.notesHelpPanel = ns.UI.CreateNotesHelpPanel()
            end
            if ns.UI.notesHelpPanel:IsShown() then
                ns.UI.notesHelpPanel:Hide()
            else
                ns.UI.notesHelpPanel:Show()
            end
        end,
    })
    helpButton:SetPoint("TOPRIGHT", controlPanel, "TOPRIGHT", -10, -10)
    OneWoW_GUI:WatchFitToChildren(controlPanel, 10)

    local listingPanel = CreateBubble(parent, "BG_PRIMARY")
    listingPanel:SetPoint("TOPLEFT",  controlPanel, "BOTTOMLEFT",  0, -10)
    listingPanel:SetPoint("BOTTOMLEFT", parent,     "BOTTOMLEFT",  0, 35)
    listingPanel:SetWidth(OneWoW_GUI.Constants.GUI.LEFT_PANEL_WIDTH)

    local listingTitle = OneWoW_GUI:CreateFS(listingPanel, 16)
    listingTitle:SetPoint("TOP", listingPanel, "TOP", 0, -10)
    listingTitle:SetText(L["PLAYERS_LIST"])
    OneWoW_GUI:BindThemeColor(listingTitle, "text", "ACCENT_PRIMARY")

    local searchBox = OneWoW_GUI:CreateEditBox(listingPanel, {
        placeholderText = L["SEARCH"],
        onTextChanged = function(text)
            searchFilter = text
            if parent.RefreshPlayersList then parent.RefreshPlayersList() end
        end,
    })
    searchBox:SetPoint("TOPLEFT",  listingPanel, "TOPLEFT",  8, -30)
    searchBox:SetPoint("TOPRIGHT", listingPanel, "TOPRIGHT", -38, -30)
    playerSortHandle.dirBtn:SetParent(listingPanel)
    playerSortHandle.dirBtn:ClearAllPoints()
    playerSortHandle.dirBtn:SetPoint("LEFT", searchBox, "RIGHT", 6, 0)

    local listScroll = ns.UI.CreateCustomScroll(listingPanel)
    scrollChild = listScroll.scrollChild
    listScroll.container:SetPoint("TOPLEFT",     listingPanel, "TOPLEFT",     10, -62)
    listScroll.container:SetPoint("BOTTOMRIGHT", listingPanel, "BOTTOMRIGHT", -10, 10)

    local sectionRowFrames = {}
    local sectionDataBags = {}
    local sectionReorders = {}
    local function GetOrCreateSectionReorder(sectionKey)
        if sectionReorders[sectionKey] then
            return sectionReorders[sectionKey]
        end
        local ctrl = ns.UI.CreateNotesListReorderDrag({
            getItems = function()
                return sectionRowFrames[sectionKey]
            end,
            getScrollFrame = function()
                return listScroll.scrollFrame
            end,
            onReorder = function(fromIdx, toIdx, insertBefore)
                local bag = sectionDataBags[sectionKey]
                if ns.UI.ApplySectionReorder(bag, fromIdx, toIdx, insertBefore) then
                    ns.UI.EnsureCustomSort(playerSortHandle, currentSort, "players")
                    parent.RefreshPlayersList()
                end
            end,
        })
        sectionReorders[sectionKey] = ctrl
        return ctrl
    end
    local function IsAnyPlayersReorderActive()
        for _, ctrl in pairs(sectionReorders) do
            if ctrl:IsActive() or ctrl:ShouldSuppressClick() then
                return true
            end
        end
        return false
    end

    detailPanel = CreateBubble(parent, "BG_PRIMARY")
    detailPanel:SetPoint("TOPLEFT",     listingPanel, "TOPRIGHT",    10, 0)
    detailPanel:SetPoint("BOTTOMRIGHT", parent,       "BOTTOMRIGHT",  0, 35)
    detailPanel:SetClipsChildren(true)

    emptyMessage = OneWoW_GUI:CreateFS(detailPanel, 16)
    emptyMessage:SetPoint("CENTER", detailPanel, "CENTER")
    emptyMessage:SetText(L["PLAYERS_SELECT"])
    OneWoW_GUI:BindThemeColor(emptyMessage, "text", "TEXT_MUTED")

    local leftStatusBar = CreateBubble(parent, "BG_SECONDARY", 25)
    leftStatusBar:SetPoint("TOPLEFT",  listingPanel, "BOTTOMLEFT",  0, -5)
    leftStatusBar:SetPoint("TOPRIGHT", listingPanel, "BOTTOMRIGHT", 0, -5)

    leftStatusText = OneWoW_GUI:CreateFS(leftStatusBar, 10)
    leftStatusText:SetPoint("LEFT", leftStatusBar, "LEFT", 10, 0)
    OneWoW_GUI:BindThemeColor(leftStatusText, "text", "TEXT_SECONDARY")
    leftStatusText:SetText(string.format(L["UI_COUNT_FORMAT"], L["TAB_PLAYERS"], 0))

    local rightStatusBar = CreateBubble(parent, "BG_SECONDARY", 25)
    rightStatusBar:SetPoint("TOPLEFT",     detailPanel, "BOTTOMLEFT",  0, -5)
    rightStatusBar:SetPoint("TOPRIGHT",    detailPanel, "BOTTOMRIGHT", 0, -5)

    local rightStatusText = OneWoW_GUI:CreateFS(rightStatusBar, 10)
    rightStatusText:SetPoint("LEFT", rightStatusBar, "LEFT", 10, 0)
    OneWoW_GUI:BindThemeColor(rightStatusText, "text", "TEXT_SECONDARY")
    rightStatusText:SetText(READY)

    local function ShowEditor()
        emptyMessage:Hide()
        for _, child in ipairs({detailPanel:GetChildren()}) do
            if child ~= emptyMessage then child:Hide() end
        end

        if not detailPanel.editorContent then
            local editorHeader = ns.UI.CreateDetailHeader(detailPanel)

            local nameServerLine = OneWoW_GUI:CreateFS(editorHeader, 16)
            nameServerLine:SetPoint("TOPLEFT", editorHeader, "TOPLEFT", 12, -12)
            nameServerLine:SetPoint("TOPRIGHT", editorHeader, "TOPRIGHT", -100, -12)
            nameServerLine:SetJustifyH("LEFT")
            nameServerLine:SetText("")
            OneWoW_GUI:BindThemeColor(nameServerLine, "text", "ACCENT_PRIMARY")
            editorHeader.nameServerLine = nameServerLine

            local levelClassRaceLine = OneWoW_GUI:CreateFS(editorHeader, 12)
            levelClassRaceLine:SetPoint("TOPLEFT", nameServerLine, "BOTTOMLEFT", 0, -4)
            levelClassRaceLine:SetText("")
            OneWoW_GUI:BindThemeColor(levelClassRaceLine, "text", "TEXT_SECONDARY")
            editorHeader.levelClassRaceLine = levelClassRaceLine

            local guildLine = OneWoW_GUI:CreateFS(editorHeader, 12)
            guildLine:SetPoint("TOPLEFT", levelClassRaceLine, "BOTTOMLEFT", 0, -2)
            guildLine:SetText("")
            OneWoW_GUI:BindThemeColor(guildLine, "text", "TEXT_MUTED")
            editorHeader.guildLine = guildLine

            local categoryLine = OneWoW_GUI:CreateFS(editorHeader, 10)
            categoryLine:SetPoint("BOTTOMRIGHT", editorHeader, "BOTTOMRIGHT", -12, Detail.META_LINE_Y_UPPER)
            categoryLine:SetText(string.format(L["UI_CATEGORY_WITH_VALUE"], GENERAL))
            OneWoW_GUI:BindThemeColor(categoryLine, "text", "ACCENT_PRIMARY")
            categoryLine:SetJustifyH("RIGHT")
            editorHeader.categoryLine = categoryLine

            local professionsLine = OneWoW_GUI:CreateFS(editorHeader, 10)
            professionsLine:SetPoint("BOTTOMRIGHT", editorHeader, "BOTTOMRIGHT", -12, Detail.META_LINE_Y_LOWER)
            professionsLine:SetText("")
            OneWoW_GUI:BindThemeColor(professionsLine, "text", "ACCENT_PRIMARY")
            professionsLine:SetJustifyH("RIGHT")
            editorHeader.professionsLine = professionsLine

            local deleteBtn = ns.UI.CreateHeaderIconButton(editorHeader, {
                texture = "icon-trash.png",
                tooltipTitle = L["TOOLTIP_PLAYER_DELETE"],
                tooltipDesc = L["TOOLTIP_PLAYER_DELETE_DESC"],
                onClick = function()
                    if not selectedPlayer then return end
                    local fullName = selectedPlayer
                    local confirmResult = OneWoW_GUI:CreateConfirmDialog({
                        name = NextConfirmName("OneWoW_NotesDeletePlayerConfirm"),
                        title = L["DIALOG_CONFIRM_DELETE"],
                        message = L["POPUP_DELETE_PLAYER"],
                        buttons = {
                            {
                                text = DELETE,
                                onClick = function(dlg)
                                    if ns.Players then
                                        ns.Players:RemovePlayer(fullName)
                                        if selectedPlayer == fullName then
                                            selectedPlayer = nil
                                            if detailPanel.editorContent then
                                                for _, f in pairs(detailPanel.editorContent) do
                                                    if f and f.Hide then f:Hide() end
                                                end
                                            end
                                            emptyMessage:Show()
                                        end
                                        parent.RefreshPlayersList()
                                    end
                                    dlg:Hide()
                                end,
                            },
                            { text = CANCEL, onClick = function(dlg) dlg:Hide() end },
                        },
                    })
                    confirmResult.frame:Show()
                end,
            })
            editorHeader.deleteBtn = deleteBtn

            local propertiesBtn = ns.UI.CreateHeaderIconButton(editorHeader, {
                texture = "icon-gears.png",
                relativeTo = deleteBtn,
                tooltipTitle = L["DIALOG_PLAYER_PROPERTIES"],
                tooltipDesc = L["TOOLTIP_PLAYER_PROPERTIES_DESC"],
                onClick = function()
                    if selectedPlayer then
                        ns.UI.ShowPlayerPropertiesDialog(selectedPlayer, parent)
                    end
                end,
            })
            editorHeader.propertiesBtn = propertiesBtn

            local alertBtn = ns.UI.CreateHeaderIconButton(editorHeader, {
                texture = "icon-alert.png",
                relativeTo = propertiesBtn,
                check = true,
                tooltipTitle = L["TOOLTIP_PLAYER_SOUND"],
                tooltipDesc = L["TOOLTIP_PLAYER_SOUND_DESC"],
                onToggle = function(state)
                    if selectedPlayer and ns.Players then
                        local pd = ns.Players:GetPlayer(selectedPlayer)
                        if pd then
                            pd.soundEnabled = state
                            ns.Players:SavePlayer(selectedPlayer, pd)
                            parent.RefreshPlayersList()
                        end
                    end
                end,
            })
            editorHeader.alertBtn = alertBtn

            local favoriteBtn = ns.UI.CreateHeaderIconButton(editorHeader, {
                texture = "icon-fav.png",
                relativeTo = alertBtn,
                check = true,
                tooltipTitle = L["TOOLTIP_PLAYER_FAVORITE"],
                tooltipDesc = L["TOOLTIP_PLAYER_FAVORITE_DESC"],
                onToggle = function(state)
                    if selectedPlayer and ns.Players then
                        local pd = ns.Players:GetPlayer(selectedPlayer)
                        if pd then
                            pd.favorite = state
                            ns.Players:SavePlayer(selectedPlayer, pd)
                            parent.RefreshPlayersList()
                        end
                    end
                end,
            })
            editorHeader.favoriteBtn = favoriteBtn
            ns.UI.LayoutHeaderIcons(editorHeader, {
                alert = alertBtn,
                edit = propertiesBtn,
                trash = deleteBtn,
                fav = favoriteBtn,
            })

            local body = ns.UI.CreateDetailBody(detailPanel, editorHeader, {
                onTextChanged = function(self, userInput)
                    if userInput and selectedPlayer and ns.Players then
                        local pd = ns.Players:GetPlayer(selectedPlayer)
                        if pd then pd.content = self:GetText() pd.modified = GetServerTime() end
                    end
                end,
            })
            local contentBg = body.contentBg
            local contentScroll = body.contentScroll
            local contentEditBox = body.contentEditBox
            contentEditBox:SetHyperlinksEnabled(true)
            contentEditBox:SetScript("OnHyperlinkClick", function(_, link, text, button)
                SetItemRef(link, text, button)
            end)
            contentEditBox:SetScript("OnReceiveDrag", function(self)
                local cursorType, _, itemLink = GetCursorInfo()
                if cursorType == "item" and itemLink then self:Insert(itemLink) ClearCursor() end
            end)
            contentEditBox:SetScript("OnMouseUp", function(self, button)
                if button == "RightButton" and ns.NotesContextMenu then
                    ns.NotesContextMenu:ShowEditBoxContextMenu(self)
                end
            end)
            if ns.NotesHyperlinks then ns.NotesHyperlinks:EnhanceEditBox(contentEditBox) end
            contentEditBox._skipGlobalFont = true
            detailPanel.contentEditBox = contentEditBox

            contentBg:SetScript("OnMouseDown", function(_, button)
                if detailPanel.contentEditBox then
                    detailPanel.contentEditBox:SetFocus()
                    if button == "RightButton" and ns.NotesContextMenu then
                        ns.NotesContextMenu:ShowEditBoxContextMenu(detailPanel.contentEditBox)
                    end
                end
            end)

            local tip = ns.UI.CreateTooltipLinesSection(detailPanel, contentBg, {
                onLineChanged = function(index, text, userInput)
                    if userInput and selectedPlayer and ns.Players then
                        local pd = ns.Players:GetPlayer(selectedPlayer)
                        if pd then
                            if not pd.tooltipLines then pd.tooltipLines = {"","","",""} end
                            pd.tooltipLines[index] = text
                        end
                    end
                end,
            })
            local tooltipSection = tip.section
            local tooltipEdits = tip.edits

            detailPanel.editorContent = {
                header         = editorHeader,
                contentBg      = contentBg,
                contentScroll  = contentScroll,
                tooltipSection = tooltipSection,
                tooltipEdits   = tooltipEdits,
            }
        end

        for _, f in pairs(detailPanel.editorContent) do
            if f and f.Show then f:Show() end
        end
        if detailPanel.contentEditBox then detailPanel.contentEditBox:Show() end
        ns.UI.activeContentEditBox = detailPanel.contentEditBox

        if selectedPlayer and ns.Players then
            local pd = ns.Players:GetPlayer(selectedPlayer)
            if pd then
                local pinColorKey = ns.Players:GetPinColorKey(pd.class)
                local colorConfig = ns.Config.PIN_COLORS[pinColorKey] or ns.Config.PIN_COLORS["hunter"]
                local bgColor = colorConfig.background
                local borderColor = colorConfig.border
                local opacity = pd.opacity or 0.9

                local header = detailPanel.editorContent.header
                header:SetBackdropColor(bgColor[1], bgColor[2], bgColor[3], opacity)
                header:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], 1)
                local contentBg = detailPanel.editorContent.contentBg
                if contentBg then
                    contentBg:SetBackdropColor(bgColor[1], bgColor[2], bgColor[3], opacity)
                    contentBg:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], 1)
                end

                if header.nameServerLine then
                    local nameText = (pd.name or UNKNOWN) .. "-" .. (pd.realm or UNKNOWN)
                    header.nameServerLine:SetText(nameText)
                    header.nameServerLine:SetTextColor(borderColor[1], borderColor[2], borderColor[3])
                end
                if header.levelClassRaceLine then
                    local txt = ""
                    if pd.level and pd.level > 0 then
                        txt = string.format(UNIT_LEVEL_TEMPLATE, pd.level) .. " "
                    end
                    txt = txt .. ClassLabel(pd.class) .. " " .. RaceLabel(pd.race)
                    header.levelClassRaceLine:SetText(txt)
                end
                if header.guildLine then
                    if pd.guild and pd.guild ~= "" then
                        header.guildLine:SetText("<" .. pd.guild .. ">")
                        OneWoW_GUI:BindThemeColor(header.guildLine, "text", "ACCENT_SECONDARY")
                    else
                        header.guildLine:SetText(L["UI_GUILD_NONE"])
                        OneWoW_GUI:BindThemeColor(header.guildLine, "text", "TEXT_MUTED")
                    end
                end
                if header.categoryLine then
                    header.categoryLine:SetText(string.format(L["UI_CATEGORY_WITH_VALUE"], pd.category or GENERAL))
                    header.categoryLine:SetTextColor(borderColor[1], borderColor[2], borderColor[3])
                end
                if header.professionsLine then
                    local parts = {}
                    if pd.profession1 then parts[#parts + 1] = pd.profession1 end
                    if pd.profession2 then parts[#parts + 1] = pd.profession2 end
                    if #parts > 0 then
                        local list = parts[1]
                        if parts[2] then list = list .. ", " .. parts[2] end
                        header.professionsLine:SetText(string.format(L["UI_PROFESSIONS_WITH_VALUE"], list))
                    else
                        header.professionsLine:SetText("")
                    end
                    header.professionsLine:SetTextColor(borderColor[1], borderColor[2], borderColor[3])
                end
                if header.alertBtn then
                    ns.UI.PaintNoteAlert(header.alertBtn, pd, ns.UI.NoteIconContext("players", pd), pd.soundEnabled)
                end
                if header.favoriteBtn then
                    header.favoriteBtn:SetActiveVisual(pd.favorite)
                end
                if detailPanel.contentEditBox then
                    detailPanel.contentEditBox:SetText(pd.content or "")
                end
                if detailPanel.editorContent.tooltipEdits and pd.tooltipLines then
                    for i = 1, 4 do
                        if detailPanel.editorContent.tooltipEdits[i] then
                            detailPanel.editorContent.tooltipEdits[i]:SetText(pd.tooltipLines[i] or "")
                        end
                    end
                end
            end
        end
    end

    function parent.SelectPlayer(fullName)
        selectedPlayer = fullName
        ShowEditor()
        parent.RefreshPlayersList()
    end

    function parent.GetNavEntity()
        if selectedPlayer then
            return "player", selectedPlayer
        end
    end

    function parent.RestoreNavEntity(kind, id)
        if kind == "player" then
            parent.SelectPlayer(id)
        end
    end

    parent:HookScript("OnShow", function()
        if ns.pendingPlayerSelect then
            local name = ns.pendingPlayerSelect
            ns.pendingPlayerSelect = nil
            parent.SelectPlayer(name)
        end
    end)

    local function CreateSectionHeader(text, yPos, count)
        local section = ns.UI.NotesListHeader(scrollChild, {
            title = text,
            yOffset = yPos,
            rightText = ns.UI.FormatSectionCount(count),
        })
        table.insert(playerListItems, section)
        return section
    end

    function parent.RefreshPlayersList()
        if scrollChild then
            scrollChild._onewowZebraSeq = nil
        end
        for _, ctrl in pairs(sectionReorders) do
            ctrl:Cancel()
        end
        for _, item in pairs(playerListItems) do item:Hide() end
        playerListItems = {}
        wipe(sectionRowFrames)
        wipe(sectionDataBags)

        if not ns.Players then
            if leftStatusText then leftStatusText:SetText(string.format(L["UI_COUNT_FORMAT"], L["TAB_PLAYERS"], 0)) end
            return
        end

        RefreshCatOpts()
        RefreshStorageOpts()

        local allPlayers = ns.Players:GetAllPlayers()
        local playersList = {}

        for fullName, pd in pairs(allPlayers) do
            if type(pd) == "table" then
                local matches = true
                if categoryFilter ~= "All" and pd.category ~= categoryFilter then matches = false end
                if storageFilter  ~= "All" and pd.storage  ~= storageFilter  then matches = false end
                if searchFilter ~= "" then
                    local nameLower = (pd.name or fullName):lower()
                    if not nameLower:find(searchFilter:lower(), 1, true) then matches = false end
                end
                if matches then
                    table.insert(playersList, {fullName = fullName, data = pd})
                end
            end
        end

        local favorites  = {}
        local regular    = {}
        for _, p in ipairs(playersList) do
            if p.data.favorite then
                table.insert(favorites, p)
            else
                table.insert(regular, p)
            end
        end

        local function sortPlayers(a, b)
            local nameA = a.data.name or a.id or ""
            local nameB = b.data.name or b.id or ""
            if currentSort.by == "class" then
                local ca = a.data.class or ""
                local cb = b.data.class or ""
                if ca == cb then return nameA < nameB end
                if currentSort.ascending then return ca < cb else return ca > cb end
            elseif currentSort.by == "faction" then
                local fa = a.data.faction or ""
                local fb = b.data.faction or ""
                if fa == fb then return nameA < nameB end
                if currentSort.ascending then return fa < fb else return fa > fb end
            elseif currentSort.by == "level" then
                local la = a.data.level or 0
                local lb = b.data.level or 0
                if la == lb then return nameA < nameB end
                if currentSort.ascending then return la < lb else return la > lb end
            elseif currentSort.by == "category" then
                local ca = a.data.category or ""
                local cb = b.data.category or ""
                if ca == cb then return nameA < nameB end
                if currentSort.ascending then return ca < cb else return ca > cb end
            elseif currentSort.by == "modified" then
                if currentSort.ascending then return (a.data.modified or 0) < (b.data.modified or 0)
                else return (a.data.modified or 0) > (b.data.modified or 0) end
            elseif currentSort.by == "custom" then
                local sa = a.data.sortOrder or 0
                local sb = b.data.sortOrder or 0
                if sa == sb then return nameA < nameB end
                if currentSort.ascending then return sa < sb else return sa > sb end
            else
                if currentSort.ascending then return nameA < nameB else return nameA > nameB end
            end
        end
        table.sort(favorites,  sortPlayers)
        table.sort(regular,    sortPlayers)

        local function BuildPlayerRow(player, yOffset, sectionKey)
            local classFile = player.data.class
            local barColor, titleColor
            if classFile and RAID_CLASS_COLORS[classFile] then
                local c = RAID_CLASS_COLORS[classFile]
                barColor = { c.r * 0.7, c.g * 0.7, c.b * 0.7 }
                titleColor = { c.r, c.g, c.b }
            end
            local classAtlas
            if classFile and classFile ~= "" then
                classAtlas = "classicon-" .. classFile:lower()
            end

            local detail = ""
            if player.data.realm and player.data.realm ~= "" then detail = player.data.realm .. " " end
            if player.data.class and player.data.class ~= "" then detail = detail .. player.data.class end

            local rowOpts = {
                section     = "players",
                record      = player.data,
                iconContext = titleColor and { class = titleColor },
                yOffset     = yOffset,
                barColor    = barColor,
                titleColor  = titleColor,
                iconAtlas   = classAtlas,
                icon        = "Interface\\Icons\\INV_Misc_QuestionMark",
                title       = player.data.name or player.fullName,
                detail      = detail,
                storageText = player.data.storage == "character" and CHARACTER or L["UI_STORAGE_ACCOUNT"],
                selected    = (selectedPlayer == player.fullName),
                shouldSuppressSelect = IsAnyPlayersReorderActive,
                onSelect    = function()
                    selectedPlayer = player.fullName
                    ShowEditor()
                    parent.RefreshPlayersList()
                end,
                alert = {
                    active  = player.data.soundEnabled and true or false,
                    tooltip = { title = L["TOOLTIP_PLAYER_SOUND"], desc = L["TOOLTIP_PLAYER_SOUND_DESC"] },
                    onToggle = function(state)
                        if not ns.Players then return end
                        local pd = ns.Players:GetPlayer(player.fullName)
                        if not pd then return end
                        pd.soundEnabled = state
                        ns.Players:SavePlayer(player.fullName, pd)
                        if selectedPlayer == player.fullName and detailPanel.editorContent and detailPanel.editorContent.header then
                            local h = detailPanel.editorContent.header
                            if h.alertBtn then
                                h.alertBtn:SetActiveVisual(state)
                            end
                        end
                    end,
                },
                fav = {
                    active  = player.data.favorite and true or false,
                    tooltip = { title = L["TOOLTIP_PLAYER_FAVORITE"], desc = L["TOOLTIP_PLAYER_FAVORITE_DESC"] },
                    onToggle = function(state)
                        if not ns.Players then return end
                        local pd = ns.Players:GetPlayer(player.fullName)
                        if pd then
                            pd.favorite = state
                            ns.Players:SavePlayer(player.fullName, pd)
                            parent.RefreshPlayersList()
                        end
                    end,
                },
                props = {
                    tooltip = { title = L["TOOLTIP_PLAYER_PROPERTIES_DESC"] },
                    onClick = function()
                        if ns.UI.ShowPlayerPropertiesDialog then ns.UI.ShowPlayerPropertiesDialog(player.fullName, parent) end
                    end,
                },
                delete = {
                    tooltip = { title = L["TOOLTIP_PLAYER_DELETE"], desc = L["TOOLTIP_PLAYER_DELETE_DESC"] },
                    onClick = function()
                        local fullName = player.fullName
                        local confirmResult = OneWoW_GUI:CreateConfirmDialog({
                            name = NextConfirmName("OneWoW_NotesDeletePlayerConfirm"),
                            title = L["DIALOG_CONFIRM_DELETE"],
                            message = L["POPUP_DELETE_PLAYER"],
                            buttons = {
                                {
                                    text = DELETE,
                                    onClick = function(dlg)
                                        if ns.Players then
                                            ns.Players:RemovePlayer(fullName)
                                            if selectedPlayer == fullName then
                                                selectedPlayer = nil
                                                emptyMessage:Show()
                                                if detailPanel.editorContent then
                                                    for _, f in pairs(detailPanel.editorContent) do
                                                        if f and f.Hide then f:Hide() end
                                                    end
                                                end
                                            end
                                            parent.RefreshPlayersList()
                                        end
                                        dlg:Hide()
                                    end,
                                },
                                { text = CANCEL, onClick = function(dlg) dlg:Hide() end },
                            },
                        })
                        confirmResult.frame:Show()
                    end,
                },
            }

            local row = ns.UI.CreateNotesListRow(scrollChild, rowOpts, sectionKey,
                sectionRowFrames[sectionKey], GetOrCreateSectionReorder(sectionKey))
            tinsert(playerListItems, row)
        end

        local function PaintSection(sectionKey, title, bag, yOffset)
            if #bag == 0 then
                return yOffset
            end
            sectionDataBags[sectionKey] = bag
            sectionRowFrames[sectionKey] = {}
            CreateSectionHeader(title, yOffset, #bag)
            yOffset = yOffset - 30
            for _, player in ipairs(bag) do
                BuildPlayerRow(player, yOffset, sectionKey)
                yOffset = yOffset - ns.UI.LIST_ROW_SPACING
            end
            return yOffset
        end

        local yOffset = 0
        yOffset = PaintSection("favorites", FAVORITES, favorites, yOffset)
        yOffset = PaintSection("regular", L["TAB_PLAYERS"], regular, yOffset)

        scrollChild:SetHeight(math.abs(yOffset) + 50)
        if leftStatusText then
            leftStatusText:SetText(string.format(L["UI_COUNT_FORMAT"], L["TAB_PLAYERS"], #favorites + #regular))
        end
    end

    ns.UI.NoteListRefresh.players = parent.RefreshPlayersList
    parent.RefreshPlayersList()
end

local PLAYER_RACES = {
    "Human", "Orc", "Dwarf", "Night Elf", "Undead", "Tauren", "Gnome", "Troll",
    "Goblin", "Blood Elf", "Draenei", "Worgen", "Pandaren", "Nightborne",
    "Highmountain Tauren", "Void Elf", "Lightforged Draenei", "Zandalari Troll",
    "Kul Tiran", "Dark Iron Dwarf", "Vulpera", "Mechagnome", "Dracthyr", "Earthen"
}

local PLAYER_CLASSES = {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT",
    "SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID", "DEMONHUNTER", "EVOKER"
}

local PLAYER_PROFESSIONS = {
    "None", "Alchemy", "Blacksmithing", "Enchanting", "Engineering",
    "Herbalism", "Inscription", "Jewelcrafting", "Leatherworking",
    "Mining", "Skinning", "Tailoring",
}

local function MakeDialogLabel(parentFrame, text, x, y)
    local lbl = OneWoW_GUI:CreateFS(parentFrame, 12)
    lbl:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", x, y)
    lbl:SetText(text)
    OneWoW_GUI:BindThemeColor(lbl, "text", "TEXT_SECONDARY")
    return lbl
end

local function MakeDialogInput(parentFrame, x, y, w)
    local input = OneWoW_GUI:CreateEditBox(parentFrame, {
        width = w,
        height = 26,
        onEnterPressed = function(self)
            self:ClearFocus()
        end,
    })
    input:ClearAllPoints()
    input:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", x, y)
    return input
end

function ns.UI.ShowManualPlayerEntryDialog(refreshParent)
    local COL1_X = 10
    local COL2_X = 300
    local COL_W  = 260
    local ROW_H  = 50
    local LBL_GAP = 18

    local dialog = CreateNotesDialog({
        name           = "OneWoW_NotesManualPlayerEntry",
        title          = L["PLAYER_MANUAL_ENTRY_TITLE"],
        width          = 580,
        height         = 580,
        destroyOnClose = true,
        buttons = {
            {
                text = L["BUTTON_ADD_NOTE"],
                onClick = function(dlg)
                    local name  = dlg._nameInput  and dlg._nameInput:GetText()  or ""
                    local realm = dlg._realmInput and dlg._realmInput:GetText() or ""
                    if name == "" then
                        PrintPlayers(L["PLAYER_ERROR_NAME_REQUIRED"])
                        return
                    end
                    if realm == "" then realm = GetRealmName() or UNKNOWN end
                    local fullName = name .. "-" .. realm

                    if ns.Players and ns.Players:GetPlayer(fullName) then
                        PrintPlayers(L["MSG_PLAYER_EXISTS"])
                        return
                    end

                    local levelText = dlg._levelInput and dlg._levelInput:GetText() or "1"
                    local level = tonumber(levelText) or 1
                    local guild = dlg._guildInput and dlg._guildInput:GetText() or ""
                    local race  = dlg._raceDD  and dlg._raceDD:GetValue()  or ""
                    local class = dlg._classDD and dlg._classDD:GetValue() or ""
                    local cat   = dlg._catDD   and dlg._catDD:GetValue()   or "General"
                    local store = dlg._storeDD and dlg._storeDD:GetValue() or "account"
                    local prof1 = dlg._prof1DD and dlg._prof1DD:GetValue() or "None"
                    local prof2 = dlg._prof2DD and dlg._prof2DD:GetValue() or "None"
                    local noteContent = dlg._noteEditBox and dlg._noteEditBox:GetText() or ""

                    if ns.Players then
                        ns.Players:AddPlayer(fullName, {
                            name = name, realm = realm, fullName = fullName,
                            level = level, guild = guild, race = race, class = class,
                            category = cat, storage = store,
                            profession1 = prof1 ~= "None" and prof1 or nil,
                            profession2 = prof2 ~= "None" and prof2 or nil,
                            content = noteContent,
                        })
                        dlg:Hide()
                        if refreshParent and refreshParent.RefreshPlayersList then
                            refreshParent.RefreshPlayersList()
                        end
                        if refreshParent and refreshParent.SelectPlayer then
                            refreshParent.SelectPlayer(fullName)
                        end
                    end
                end,
            },
            { text = CANCEL, onClick = function(dlg) dlg:Hide() end },
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true

    local content = dialog.content
    local yPos = -10

    MakeDialogLabel(content, L["LABEL_NAME"], COL1_X, yPos)
    dialog._nameInput = MakeDialogInput(content, COL1_X, yPos - LBL_GAP, COL_W)
    dialog._nameInput:SetAutoFocus(true)

    MakeDialogLabel(content, L["PLAYER_LABEL_LEVEL"], COL2_X, yPos)
    dialog._levelInput = MakeDialogInput(content, COL2_X, yPos - LBL_GAP, COL_W)
    dialog._levelInput:SetNumeric(true)
    dialog._levelInput:SetText("1")
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["LABEL_SERVER"], COL1_X, yPos)
    dialog._realmInput = MakeDialogInput(content, COL1_X, yPos - LBL_GAP, COL_W)
    dialog._realmInput:SetText(GetRealmName() or "")

    MakeDialogLabel(content, L["GUILD"], COL2_X, yPos)
    dialog._guildInput = MakeDialogInput(content, COL2_X, yPos - LBL_GAP, COL_W)
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["RACE"], COL1_X, yPos)
    local raceDD = CreateOptionsDropdown(content, "", COL_W, 26)
    raceDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local raceOpts = {{text = "", value = ""}}
    for _, r in ipairs(PLAYER_RACES) do
        raceOpts[#raceOpts + 1] = {text = RaceLabel(r), value = r}
    end
    raceDD:SetOptions(raceOpts)
    raceDD:SetSelected("")
    dialog._raceDD = raceDD

    MakeDialogLabel(content, L["PLAYER_LABEL_CLASS"], COL2_X, yPos)
    local classDD = CreateOptionsDropdown(content, "", COL_W, 26)
    classDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    local classOpts = {{text = "", value = ""}}
    for _, c in ipairs(PLAYER_CLASSES) do
        classOpts[#classOpts + 1] = {text = ClassLabel(c), value = c}
    end
    classDD:SetOptions(classOpts)
    classDD:SetSelected("")
    dialog._classDD = classDD
    yPos = yPos - ROW_H

    MakeDialogLabel(content, CATEGORY, COL1_X, yPos)
    local catDD = CreateOptionsDropdown(content, "", COL_W, 26)
    catDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local catOpts = {}
    if ns.Players then
        for _, c in ipairs(ns.Players:GetCategories()) do
            catOpts[#catOpts + 1] = {text = c, value = c}
        end
    end
    catDD:SetOptions(catOpts)
    catDD:SetSelected("General")
    dialog._catDD = catDD

    MakeDialogLabel(content, L["LABEL_STORAGE"], COL2_X, yPos)
    local storeDD = CreateOptionsDropdown(content, "", COL_W, 26)
    storeDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    storeDD:SetOptions({
        {text = L["UI_STORAGE_ACCOUNT"],   value = "account"},
        {text = CHARACTER, value = "character"},
    })
    storeDD:SetSelected("account")
    dialog._storeDD = storeDD
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["LABEL_PROFESSION_1"], COL1_X, yPos)
    local prof1DD = CreateOptionsDropdown(content, "", COL_W, 26)
    prof1DD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local profOpts = {}
    for _, p in ipairs(PLAYER_PROFESSIONS) do
        profOpts[#profOpts + 1] = {text = ProfessionLabel(p), value = p}
    end
    prof1DD:SetOptions(profOpts)
    prof1DD:SetSelected("None")
    dialog._prof1DD = prof1DD

    MakeDialogLabel(content, L["LABEL_PROFESSION_2"], COL2_X, yPos)
    local prof2DD = CreateOptionsDropdown(content, "", COL_W, 26)
    prof2DD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    prof2DD:SetOptions(profOpts)
    prof2DD:SetSelected("None")
    dialog._prof2DD = prof2DD
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["LABEL_NOTE_CONTENT"], COL1_X, yPos)
    yPos = yPos - LBL_GAP

    local noteBg = CreateBubble(content, "BG_SECONDARY")
    noteBg:SetPoint("TOPLEFT",     content, "TOPLEFT",     COL1_X, yPos)
    noteBg:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -COL1_X, 6)

    local noteScroll, noteEditBox = OneWoW_GUI:CreateScrollEditBox(noteBg, {})
    noteScroll:ClearAllPoints()
    noteScroll:SetPoint("TOPLEFT",     noteBg, "TOPLEFT",     4, -4)
    noteScroll:SetPoint("BOTTOMRIGHT", noteBg, "BOTTOMRIGHT", -26, 4)
    dialog._noteEditBox = noteEditBox

    dialog:Show()
end

function ns.UI.ShowPlayerPropertiesDialog(fullName, refreshParent)
    if not fullName or not ns.Players then return end
    local pd = ns.Players:GetPlayer(fullName)
    if not pd then return end

    local COL1_X = 10
    local COL2_X = 300
    local COL_W  = 260
    local ROW_H  = 50
    local LBL_GAP = 18

    local dialog = CreateNotesDialog({
        name           = "OneWoW_NotesPlayerProperties",
        title          = (L["DIALOG_PLAYER_PROPERTIES"]) .. ": " .. (pd.name or fullName),
        width          = 580,
        height         = 580,
        destroyOnClose = true,
        buttons = {
            { text = CLOSE, onClick = function(dlg) dlg:Hide() end },
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true

    local content = dialog.content
    local yPos = -10

    local refreshIcon
    local function SaveField(field, value)
        local d = ns.Players:GetPlayer(fullName)
        if d then
            d[field] = value
            ns.Players:SavePlayer(fullName, d)
            if field == "category" or field == "class" then refreshIcon() end
        end
        -- Refresh list + detail header (category, professions, etc.)
        if refreshParent and refreshParent.SelectPlayer then
            refreshParent.SelectPlayer(fullName)
        elseif refreshParent and refreshParent.RefreshPlayersList then
            refreshParent.RefreshPlayersList()
        end
    end

    MakeDialogLabel(content, L["LABEL_NAME"], COL1_X, yPos)
    local nameInput = MakeDialogInput(content, COL1_X, yPos - LBL_GAP, COL_W)
    nameInput:SetText(pd.name or "")
    nameInput:SetScript("OnEnterPressed", function(self)
        local newName = self:GetText()
        if newName ~= "" then
            local d = ns.Players:GetPlayer(fullName)
            if d then d.name = newName ns.Players:SavePlayer(fullName, d) end
            if refreshParent and refreshParent.RefreshPlayersList then refreshParent.RefreshPlayersList() end
        end
        self:ClearFocus()
    end)

    MakeDialogLabel(content, L["PLAYER_LABEL_LEVEL"], COL2_X, yPos)
    local levelInput = MakeDialogInput(content, COL2_X, yPos - LBL_GAP, COL_W)
    levelInput:SetNumeric(true)
    levelInput:SetText(tostring(pd.level or 0))
    levelInput:SetScript("OnEnterPressed", function(self)
        SaveField("level", tonumber(self:GetText()) or 0)
        self:ClearFocus()
    end)
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["LABEL_SERVER"], COL1_X, yPos)
    local realmInput = MakeDialogInput(content, COL1_X, yPos - LBL_GAP, COL_W)
    realmInput:SetText(pd.realm or "")
    realmInput:SetScript("OnEnterPressed", function(self)
        SaveField("realm", self:GetText())
        self:ClearFocus()
    end)

    MakeDialogLabel(content, L["GUILD"], COL2_X, yPos)
    local guildInput = MakeDialogInput(content, COL2_X, yPos - LBL_GAP, COL_W)
    guildInput:SetText(pd.guild or "")
    guildInput:SetScript("OnEnterPressed", function(self)
        SaveField("guild", self:GetText())
        self:ClearFocus()
    end)
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["RACE"], COL1_X, yPos)
    local raceDD = CreateOptionsDropdown(content, "", COL_W, 26)
    raceDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local raceOpts = {{text = "", value = ""}}
    for _, r in ipairs(PLAYER_RACES) do
        raceOpts[#raceOpts + 1] = {text = RaceLabel(r), value = r}
    end
    raceDD:SetOptions(raceOpts)
    raceDD:SetSelected(pd.race or "")
    raceDD.onSelect = function(value) SaveField("race", value) end

    MakeDialogLabel(content, L["PLAYER_LABEL_CLASS"], COL2_X, yPos)
    local classDD = CreateOptionsDropdown(content, "", COL_W, 26)
    classDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    local classOpts = {{text = "", value = ""}}
    for _, c in ipairs(PLAYER_CLASSES) do
        classOpts[#classOpts + 1] = {text = ClassLabel(c), value = c}
    end
    classDD:SetOptions(classOpts)
    classDD:SetSelected(pd.class or "")
    classDD.onSelect = function(value) SaveField("class", value) end
    yPos = yPos - ROW_H

    MakeDialogLabel(content, CATEGORY, COL1_X, yPos)
    local catDD = CreateOptionsDropdown(content, "", COL_W, 26)
    catDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local catOpts = {}
    if ns.Players then
        for _, c in ipairs(ns.Players:GetCategories()) do
            catOpts[#catOpts + 1] = {text = c, value = c}
        end
    end
    catDD:SetOptions(catOpts)
    catDD:SetSelected(pd.category or "General")
    catDD.onSelect = function(value) SaveField("category", value) end

    MakeDialogLabel(content, L["LABEL_STORAGE"], COL2_X, yPos)
    local storeDD = CreateOptionsDropdown(content, "", COL_W, 26)
    storeDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    storeDD:SetOptions({
        {text = L["UI_STORAGE_ACCOUNT"],   value = "account"},
        {text = CHARACTER, value = "character"},
    })
    storeDD:SetSelected(pd.storage or "account")
    storeDD.onSelect = function(value)
        local d = ns.Players:GetPlayer(fullName)
        if d then
            local oldDB = ns.Players:GetNotesDB(d.storage or "account")
            if oldDB then oldDB[fullName] = nil end
            d.storage = value
            ns.Players:SavePlayer(fullName, d)
        end
        if refreshParent and refreshParent.RefreshPlayersList then refreshParent.RefreshPlayersList() end
    end
    yPos = yPos - ROW_H

    MakeDialogLabel(content, L["LABEL_PROFESSION_1"], COL1_X, yPos)
    local prof1DD = CreateOptionsDropdown(content, "", COL_W, 26)
    prof1DD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local profOpts = {}
    for _, p in ipairs(PLAYER_PROFESSIONS) do
        profOpts[#profOpts + 1] = {text = ProfessionLabel(p), value = p}
    end
    prof1DD:SetOptions(profOpts)
    prof1DD:SetSelected(pd.profession1 or "None")
    prof1DD.onSelect = function(value)
        SaveField("profession1", value ~= "None" and value or nil)
    end

    MakeDialogLabel(content, L["LABEL_PROFESSION_2"], COL2_X, yPos)
    local prof2DD = CreateOptionsDropdown(content, "", COL_W, 26)
    prof2DD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    prof2DD:SetOptions(profOpts)
    prof2DD:SetSelected(pd.profession2 or "None")
    prof2DD.onSelect = function(value)
        SaveField("profession2", value ~= "None" and value or nil)
    end
    yPos = yPos - ROW_H

    local alertCB = OneWoW_GUI:CreateCheckbox(content, {
        label = L["TOOLTIP_PLAYER_SOUND"],
        checked = pd.soundEnabled or false,
        tooltipTitle = L["TOOLTIP_PLAYER_SOUND"],
        tooltipText = L["TOOLTIP_PLAYER_SOUND_DESC"],
        onClick = function(self)
            SaveField("soundEnabled", self:GetChecked())
        end,
    })
    alertCB:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos)
    yPos = yPos - 30

    refreshIcon = ns.UI.CreateNoteIconControls(content, {
        section = "players", record = pd, x = COL1_X, y = yPos,
        alertX = COL2_X, alertLabel = L["TOOLTIP_PLAYER_SOUND"], save = SaveField,
        fallback = "Interface\\Icons\\INV_Misc_QuestionMark",
    })
    yPos = yPos - 36

    MakeDialogLabel(content, L["LABEL_NOTE_PREVIEW"], COL1_X, yPos)
    yPos = yPos - LBL_GAP

    local noteBg = CreateBubble(content, "BG_SECONDARY")
    noteBg:SetPoint("TOPLEFT",     content, "TOPLEFT",     COL1_X, yPos)
    noteBg:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -COL1_X, 6)

    local noteScroll, noteEditBox = OneWoW_GUI:CreateScrollEditBox(noteBg, {})
    noteScroll:ClearAllPoints()
    noteScroll:SetPoint("TOPLEFT",     noteBg, "TOPLEFT",     4, -4)
    noteScroll:SetPoint("BOTTOMRIGHT", noteBg, "BOTTOMRIGHT", -26, 4)
    noteEditBox:SetText(pd.content or "")
    noteEditBox:EnableMouse(false)

    dialog:Show()
end

function ns.UI.ShowAddAltsDialog(refreshParent)
    if not OneWoW_AltTracker_Character_API then
        PrintPlayers(L["PLAYER_ALTS_NO_DATA"])
        return
    end

    local altsToAdd = {}
    for charKey, charData in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
        if type(charData) == "table" then
            local name  = charData.name
            local realm = charData.realm
            if not name and charKey:find("-") then
                name, realm = strsplit("-", charKey)
            end
            if name and realm then
                local fullName = name .. "-" .. realm
                if not ns.Players:GetPlayer(fullName) then
                    local guildName = ""
                    if type(charData.guild) == "table" then
                        guildName = charData.guild.name or ""
                    elseif type(charData.guild) == "string" then
                        guildName = charData.guild
                    end

                    table.insert(altsToAdd, {
                        fullName    = fullName,
                        name        = name,
                        realm       = realm,
                        level       = charData.level or 0,
                        class       = charData.class or "",
                        className   = charData.className or ClassLabel(charData.class),
                        race        = charData.race or "",
                        raceName    = charData.raceName or charData.race or "",
                        guild       = guildName,
                        faction     = charData.faction or "",
                        checked     = false,
                    })
                end
            end
        end
    end

    if #altsToAdd == 0 then
        PrintPlayers(L["PLAYER_ALTS_NONE_NEW"])
        return
    end

    table.sort(altsToAdd, function(a, b) return a.name < b.name end)

    local dialog = CreateNotesDialog({
        name           = "OneWoW_NotesAddAlts",
        title          = L["PLAYER_ADD_ALTS"],
        width          = 520,
        height         = 480,
        destroyOnClose = true,
        buttons = {
            {
                text = L["PLAYER_ADD_SELECTED"],
                onClick = function(dlg)
                    local count = 0
                    for _, alt in ipairs(altsToAdd) do
                        if alt.checked then
                            ns.Players:AddPlayer(alt.fullName, {
                                name = alt.name, realm = alt.realm, fullName = alt.fullName,
                                level = alt.level, class = alt.class, race = alt.race,
                                guild = alt.guild, faction = alt.faction,
                                category = "General", storage = "account",
                            })
                            count = count + 1
                        end
                    end
                    if count > 0 then
                        if refreshParent and refreshParent.RefreshPlayersList then
                            refreshParent.RefreshPlayersList()
                        end
                    end
                    dlg:Hide()
                end,
            },
            { text = CANCEL, onClick = function(dlg) dlg:Hide() end },
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true

    local content = dialog.content
    local allCheckboxes = {}

    local selectAllBtn = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["BUTTON_SELECT_ALL"],
        height = 25,
        onClick = function()
            for _, entry in ipairs(altsToAdd) do entry.checked = true end
            for _, cb in ipairs(allCheckboxes) do cb:SetChecked(true) end
        end,
    })
    selectAllBtn:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -8)

    local deselectAllBtn = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["BUTTON_DESELECT_ALL"],
        height = 25,
        onClick = function()
            for _, entry in ipairs(altsToAdd) do entry.checked = false end
            for _, cb in ipairs(allCheckboxes) do cb:SetChecked(false) end
        end,
    })
    deselectAllBtn:SetPoint("LEFT", selectAllBtn, "RIGHT", 6, 0)

    local scroll = ns.UI.CreateCustomScroll(content)
    scroll.container:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -40)
    scroll.container:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -8, 4)

    local ROW_H = 36
    local yPos = 0

    for _, alt in ipairs(altsToAdd) do
        local row = CreateBubble(scroll.scrollChild, "BG_PRIMARY", ROW_H)
        row:SetPoint("TOPLEFT", scroll.scrollChild, "TOPLEFT", 0, -yPos)
        row:SetPoint("TOPRIGHT", scroll.scrollChild, "TOPRIGHT", 0, -yPos)

        local cb = OneWoW_GUI:CreateCheckbox(row, {
            onClick = function(self)
                alt.checked = self:GetChecked()
            end,
        })
        cb:SetPoint("LEFT", row, "LEFT", 4, 0)
        allCheckboxes[#allCheckboxes + 1] = cb

        local nameFS = OneWoW_GUI:CreateFS(row, 12)
        nameFS:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        nameFS:SetText(alt.name)
        OneWoW_GUI:BindThemeColor(nameFS, "text", "TEXT_PRIMARY")

        local infoFS = OneWoW_GUI:CreateFS(row, 10)
        infoFS:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        local infoText = ""
        if alt.level and alt.level > 0 then
            infoText = string.format(UNIT_LEVEL_TEMPLATE, alt.level) .. " "
        end
        if alt.className and alt.className ~= "" then
            infoText = infoText .. alt.className
        elseif alt.class and alt.class ~= "" then
            infoText = infoText .. ClassLabel(alt.class)
        end
        if alt.realm and alt.realm ~= "" then infoText = infoText .. " - " .. alt.realm end
        infoFS:SetText(infoText)
        OneWoW_GUI:BindThemeColor(infoFS, "text", "TEXT_SECONDARY")

        row:EnableMouse(true)
        row:SetScript("OnMouseDown", function()
            alt.checked = not alt.checked
            cb:SetChecked(alt.checked)
        end)

        yPos = yPos + ROW_H + 2
    end

    scroll.scrollChild:SetHeight(math.max(1, yPos))
    scroll.UpdateThumb()
    dialog:Show()
end

function ns.UI.ShowAddGuildDialog(refreshParent)
    if not IsInGuild() then
        PrintPlayers(L["PLAYER_GUILD_NOT_IN"])
        return
    end

    local guildMembers = {}
    local numTotal = GetNumGuildMembers()
    for i = 1, numTotal do
        local name, rankName, _, level, _, _, _, _, isOnline, _, classFile = GetGuildRosterInfo(i)
        if name then
            local charName, realm = strsplit("-", name)
            if not realm or realm == "" then realm = GetRealmName() or UNKNOWN end
            local fullName = charName .. "-" .. realm
            if not ns.Players:GetPlayer(fullName) then
                table.insert(guildMembers, {
                    fullName  = fullName,
                    name      = charName,
                    realm     = realm,
                    level     = level or 0,
                    class     = classFile or "",
                    rank      = rankName or "",
                    isOnline  = isOnline,
                    checked   = false,
                })
            end
        end
    end

    if #guildMembers == 0 then
        PrintPlayers(L["PLAYER_GUILD_NONE_NEW"])
        return
    end

    table.sort(guildMembers, function(a, b) return a.name < b.name end)

    local dialog = CreateNotesDialog({
        name           = "OneWoW_NotesAddGuild",
        title          = L["PLAYER_ADD_GUILD_TITLE"],
        width          = 520,
        height         = 480,
        destroyOnClose = true,
        buttons = {
            {
                text = L["PLAYER_ADD_SELECTED"],
                onClick = function(dlg)
                    local count = 0
                    for _, member in ipairs(guildMembers) do
                        if member.checked then
                            ns.Players:AddPlayer(member.fullName, {
                                name = member.name, realm = member.realm, fullName = member.fullName,
                                level = member.level, class = member.class,
                                guild = GetGuildInfo("player") or "",
                                category = "Guild Member", storage = "account",
                            })
                            count = count + 1
                        end
                    end
                    if count > 0 then
                        if refreshParent and refreshParent.RefreshPlayersList then
                            refreshParent.RefreshPlayersList()
                        end
                    end
                    dlg:Hide()
                end,
            },
            { text = CANCEL, onClick = function(dlg) dlg:Hide() end },
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true

    local content = dialog.content
    local allCheckboxes = {}

    local selectAllBtn = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["BUTTON_SELECT_ALL"],
        height = 25,
        onClick = function()
            for _, entry in ipairs(guildMembers) do entry.checked = true end
            for _, cb in ipairs(allCheckboxes) do cb:SetChecked(true) end
        end,
    })
    selectAllBtn:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -8)

    local deselectAllBtn = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["BUTTON_DESELECT_ALL"],
        height = 25,
        onClick = function()
            for _, entry in ipairs(guildMembers) do entry.checked = false end
            for _, cb in ipairs(allCheckboxes) do cb:SetChecked(false) end
        end,
    })
    deselectAllBtn:SetPoint("LEFT", selectAllBtn, "RIGHT", 6, 0)

    local scroll = ns.UI.CreateCustomScroll(content)
    scroll.container:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -40)
    scroll.container:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -8, 4)

    local ROW_H = 36
    local yPos = 0

    for _, member in ipairs(guildMembers) do
        local row = CreateBubble(scroll.scrollChild, "BG_PRIMARY", ROW_H)
        row:SetPoint("TOPLEFT", scroll.scrollChild, "TOPLEFT", 0, -yPos)
        row:SetPoint("TOPRIGHT", scroll.scrollChild, "TOPRIGHT", 0, -yPos)

        local cb = OneWoW_GUI:CreateCheckbox(row, {
            onClick = function(self)
                member.checked = self:GetChecked()
            end,
        })
        cb:SetPoint("LEFT", row, "LEFT", 4, 0)
        allCheckboxes[#allCheckboxes + 1] = cb

        local nameFS = OneWoW_GUI:CreateFS(row, 12)
        nameFS:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        nameFS:SetText(member.name)
        if member.isOnline then
            OneWoW_GUI:BindThemeColor(nameFS, "text", "ACCENT_PRIMARY")
        else
            OneWoW_GUI:BindThemeColor(nameFS, "text", "TEXT_PRIMARY")
        end

        local rankFS = OneWoW_GUI:CreateFS(row, 10)
        rankFS:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        local infoText = ""
        if member.level and member.level > 0 then
            infoText = string.format(UNIT_LEVEL_TEMPLATE, member.level) .. " "
        end
        if member.class and member.class ~= "" then
            infoText = infoText .. ClassLabel(member.class) .. " "
        end
        if member.rank and member.rank ~= "" then infoText = infoText .. "(" .. member.rank .. ")" end
        rankFS:SetText(infoText)
        OneWoW_GUI:BindThemeColor(rankFS, "text", "TEXT_SECONDARY")

        row:EnableMouse(true)
        row:SetScript("OnMouseDown", function()
            member.checked = not member.checked
            cb:SetChecked(member.checked)
        end)

        yPos = yPos + ROW_H + 2
    end

    scroll.scrollChild:SetHeight(math.max(1, yPos))
    scroll.UpdateThumb()
    dialog:Show()
end
