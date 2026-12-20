local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local L = ns.L

local format = format
local floor = math.floor
local ceil = math.ceil
local max = math.max
local tinsert = tinsert
local tonumber = tonumber
local tostring = tostring
local strtrim = strtrim
local pcall = pcall

local SB
local applyListSelection
local refreshListSelection

local BOOKMARK_ICON_PATH = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\fav.png"

local MANUAL_FDID = "fdid"
local MANUAL_KIT = "kit"
local MANUAL_KEY = "key"
local SEARCH_SCOPE_CURRENT = "current"
local SEARCH_SCOPE_ALL = "all"

local SOUND_CHANNELS = {
    "Master",
    "SFX",
    "Music",
    "Ambience",
    "Dialog",
    "Talking Head",
}

local function getSavedSoundChannel()
    local value = ns.db.global.soundBrowserChannel
    for _, channel in ipairs(SOUND_CHANNELS) do
        if value == channel then
            return channel
        end
    end
    return "SFX"
end

local function scheduleFilterRefresh(tab)
    if tab._filterTicker then
        tab._filterTicker:Cancel()
        tab._filterTicker = nil
    end
    local delay = 0.12
    if SB and SB:IsSearchingAll() then
        delay = 0.2
    end
    tab._filterTicker = C_Timer.NewTimer(delay, function()
        tab._filterTicker = nil
        if not tab.searchBox then return end
        SB:SetFilterText(tab.searchBox:GetSearchText())
        refreshListSelection(tab, true)
    end)
end

local function styleListButtonText(btn)
    local fs = btn:GetFontString()
    if not fs then return end
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("MIDDLE")
    fs:SetWordWrap(false)
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", btn, "LEFT", xs, 0)
    if btn._soundBmTex and btn._soundBmTex:IsShown() then
        fs:SetPoint("RIGHT", btn._soundBmTex, "LEFT", -xs, 0)
    else
        fs:SetPoint("RIGHT", btn, "RIGHT", -pad, 0)
    end
end

function ns.UI.SoundTab_RefreshList(tab)
    if tab and tab.virtualizedList then
        tab.virtualizedList.Refresh()
    end
end

local function refreshSoundToolbar(tab)
    if tab.favsBtn then
        tab.favsBtn:SetActive(SB.favoritesOnly and true or false)
    end
    if tab.bookmarkBtn then
        local bm = false
        if tab.selectedEntry then
            bm = SB:IsBookmarked(tab.selectedEntry) and true or false
        end
        if bm then
            tab.bookmarkBtn:SetFitText(L["BTN_REMOVE_BOOKMARK"])
        else
            tab.bookmarkBtn:SetFitText(L["BTN_BOOKMARK"])
        end
        tab.bookmarkBtn:SetActive(bm)
    end
    if tab.manualToggle and tab.manualPanel then
        tab.manualToggle:SetActive(tab.manualPanel:IsShown() and true or false)
    end
end

local function setCopyBtnEnabled(btn, enabled)
    if not btn then return end
    btn:SetEnabled(enabled and true or false)
end

function ns.UI.SoundTab_StopPlayback(tab)
    if not tab then return end
    local h = tab.activeSoundHandle
    if h then
        pcall(StopSound, h)
        tab.activeSoundHandle = nil
    end
end

function ns.UI.SoundTab_GlobalStopPlayback()
    local t = ns.SoundBrowserTab
    if t and t.StopPlayback then
        t:StopPlayback()
    end
end

function ns.UI.SoundTab_RefreshSoundCvarCheckboxes()
    local t = ns.SoundBrowserTab
    if not t or not t.soundCvarMusicCb or not t.soundCvarAmbienceCb then return end
    local cm = ns.Constants.SOUND_CVAR_ENABLE_MUSIC
    local ca = ns.Constants.SOUND_CVAR_ENABLE_AMBIENCE
    t._syncingSoundCvars = true
    t.soundCvarMusicCb:SetChecked(C_CVar.GetCVar(cm) == "1")
    t.soundCvarAmbienceCb:SetChecked(C_CVar.GetCVar(ca) == "1")
    t._syncingSoundCvars = false
end

local function getSoundChannel(tab)
    return tab.soundChannelValue or "SFX"
end

local function SoundTab_updateLastPlayLine(tab, ok, ref)
    tab.lastPlayOk = ok and true or false
    tab.lastPlayRef = ref
end

local function startPlaySoundFile(tab, fileDataId)
    if type(fileDataId) ~= "number" then return false end
    ns.UI.SoundTab_StopPlayback(tab)
    tab.manualLastSoundKitId = nil
    local ch = getSoundChannel(tab)
    local willPlay, handle = PlaySoundFile(fileDataId, ch)
    if type(handle) == "number" then
        tab.activeSoundHandle = handle
    end
    return willPlay and true or false, handle
end

local function startPlaySoundKit(tab, kitId)
    if type(kitId) ~= "number" then return false end
    ns.UI.SoundTab_StopPlayback(tab)
    tab.manualLastSoundKitId = kitId
    local ch = getSoundChannel(tab)
    local willPlay, handle = PlaySound(kitId, ch)
    if type(handle) == "number" then
        tab.activeSoundHandle = handle
    end
    return willPlay and true or false, handle
end

function ns.UI.SoundTab_PlayListSelection(tab)
    if not tab.selectedEntry then return end
    local id = SB:GetFileDataIdNumber(tab.selectedEntry)
    if not id then return end
    local ok = startPlaySoundFile(tab, id)
    SoundTab_updateLastPlayLine(tab, ok, id)
    ns.UI.SoundTab_UpdateDetails(tab)
end

function ns.UI.SoundTab_UpdateDetails(tab)
    if not tab.infoText then return end
    local lines = {}
    local e = tab.selectedEntry
    if not e then
        if SB:IsRebuilding() then
            tab.infoText:SetText(L["SOUND_MSG_SEARCHING"])
        elseif SB:IsSearchingAll() and SB:NeedsSearchTerm() then
            tab.infoText:SetText(format(L["SOUND_MSG_SEARCH_ALL_MIN"], SB:GetAllSearchMinLength()))
        else
            tab.infoText:SetText(L["SOUND_MSG_SELECT"])
        end
    else
        local top, sub, fileName, fdidStr = SB:GetEntryInfo(e)
        tinsert(lines, OneWoW_GUI:WrapThemeColor(L["SOUND_SECTION_FILE"], "TEXT_ACCENT"))
        tinsert(lines, (L["LABEL_NAME"]) .. " " .. tostring(fileName))
        tinsert(lines, (L["SOUND_BTN_COPY_FDID"]) .. ": " .. tostring(fdidStr))
        tinsert(lines, (L["SOUND_LABEL_CATEGORY"]) .. " " .. tostring(top) .. " / " .. tostring(sub))
        tinsert(lines, (L["SOUND_LABEL_PATH"]) .. " " .. SB:GetFullPath(e))
        tinsert(lines, "")
        tinsert(lines, (L["SOUND_LABEL_CHANNEL"]) .. " " .. getSoundChannel(tab))
        if tab.lastPlayRef ~= nil then
            tinsert(lines, "")
            if tab.lastPlayOk then
                tinsert(lines, (L["SOUND_MSG_PLAY_OK"]) .. " (" .. tostring(tab.lastPlayRef) .. ")")
            else
                tinsert(lines, (L["SOUND_MSG_PLAY_FAIL"]) .. " (" .. tostring(tab.lastPlayRef) .. ")")
            end
        end
        if SB:IsBookmarked(e) then
            tinsert(lines, "")
            tinsert(lines, OneWoW_GUI:WrapThemeColor(L["LABEL_BOOKMARKED"], "TEXT_FEATURES_ENABLED"))
        end
        tab.infoText:SetText(table.concat(lines, "\n"))
    end
    if tab.MeasureInfo then
        tab:MeasureInfo()
    end
end

function ns.UI.SoundTab_UpdateCopyRow(tab)
    local e = tab.selectedEntry
    setCopyBtnEnabled(tab.copyFdidBtn, e ~= nil)
    setCopyBtnEnabled(tab.copyPathBtn, e ~= nil)
    setCopyBtnEnabled(tab.copySnippetBtn, e ~= nil)
    local kit = tab.manualLastSoundKitId
    local showKit = type(kit) == "number"
    setCopyBtnEnabled(tab.copyKitBtn, showKit)
    setCopyBtnEnabled(tab.copyPlaySoundSnippetBtn, showKit)
end

applyListSelection = function(tab, idx)
    local e = SB:GetFilteredEntry(idx)
    tab.selectedListIndex = idx
    tab.selectedEntry = e
    if e and tab.nameText then
        tab.nameText:SetText(SB:GetFileName(e))
    elseif tab.nameText then
        tab.nameText:SetText("")
    end
    if tab.LayoutName then
        tab:LayoutName()
    end
    ns.UI.SoundTab_UpdateDetails(tab)
    ns.UI.SoundTab_UpdateCopyRow(tab)
    refreshSoundToolbar(tab)
end

refreshListSelection = function(tab, preferFirst)
    if not tab or not tab.virtualizedList then
        return
    end
    ns.UI.SoundTab_RefreshList(tab)
    local count = SB:GetFilteredCount()
    if count <= 0 then
        tab.virtualizedList.SetSelectedIndex(nil)
        applyListSelection(tab, nil)
        return
    end

    local targetIndex = nil
    local currentKey = tab.selectedEntry and SB:GetBookmarkKey(tab.selectedEntry)
    if currentKey then
        for i = 1, count do
            local entry = SB:GetFilteredEntry(i)
            if entry and SB:GetBookmarkKey(entry) == currentKey then
                targetIndex = i
                break
            end
        end
    end

    if not targetIndex then
        local currentIndex = tab.selectedListIndex
        if type(currentIndex) == "number" and currentIndex >= 1 and currentIndex <= count then
            targetIndex = currentIndex
        elseif preferFirst then
            targetIndex = 1
        end
    end

    if targetIndex then
        tab.virtualizedList.SetSelectedIndex(targetIndex)
    else
        tab.virtualizedList.SetSelectedIndex(nil)
        applyListSelection(tab, nil)
    end
end

local function addDropdownSetText(dropdown)
    function dropdown:SetText(label)
        self._text:SetText(label or "")
    end
end

local function refreshTopDropdownLabel(tab)
    local dd = tab.topDropdown
    if not dd then return end
    dd:SetText(SB.selectedTop or CATEGORY)
end

local function refreshSubDropdownLabel(tab)
    local dd = tab.subDropdown
    if not dd then return end
    dd:SetText(SB.selectedSub or L["SOUND_DD_PICK_SUB"])
end

local function refreshChannelDropdownLabel(tab)
    local dd = tab.channelDropdown
    if not dd then return end
    dd:SetText(getSoundChannel(tab))
end

local function refreshSearchScopeDropdownLabel(tab)
    local dd = tab.searchScopeDropdown
    if not dd then return end
    if SB:IsSearchingAll() then
        dd:SetText(L["SOUND_SEARCH_SCOPE_ALL"])
    else
        dd:SetText(L["SOUND_SEARCH_SCOPE_CURRENT"])
    end
end

local function manualModeLabel(mode)
    if mode == MANUAL_KIT then
        return L["SOUND_MANUAL_MODE_KIT"]
    end
    if mode == MANUAL_KEY then
        return L["SOUND_MANUAL_MODE_KEY"]
    end
    return L["SOUND_MANUAL_MODE_FDID"]
end

local function refreshManualModeDropdownLabel(tab)
    local dd = tab.manualModeDropdown
    if not dd then return end
    dd:SetText(manualModeLabel(tab.manualModeValue or MANUAL_FDID))
end

local function bindSoundCvarCheckboxTooltip(cb, tipText)
    cb:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(tipText, r, g, b)
        GameTooltip:Show()
    end)
    cb:SetScript("OnLeave", GameTooltip_Hide)
end

local function afterBookmarkToggle(tab)
    if SB.favoritesOnly then
        SB:RebuildFiltered()
        refreshListSelection(tab, true)
    else
        SB:RebuildFiltered()
        refreshListSelection(tab, false)
    end
    refreshSoundToolbar(tab)
end

function ns.UI:CreateSoundBrowserTab(parent)
    SB = ns.SoundBrowser
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local GUI = OneWoW_GUI.Constants.GUI
    local btnH = GUI.ROW2_FAVORITE_HEIGHT
    local barW = GUI.SCROLLBAR_WIDTH

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    function tab:StopPlayback()
        ns.UI.SoundTab_StopPlayback(self)
    end

    if not SB then
        return tab
    end

    if not SB:IsDataAvailable() then
        local warn = OneWoW_GUI:CreateFS(tab, 12)
        warn:SetJustifyH("LEFT")
        warn:SetJustifyV("TOP")
        warn:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(warn, "text", "TEXT_SECONDARY")
        local unloadOn = self:GetUnloadOnDisable("sounds")
        local msg
        if unloadOn then
            msg = L["SOUND_MSG_UNLOADED"]
        elseif ns._DevToolSoundAssetsPurgedSession then
            msg = L["SOUND_MSG_RELOAD_RESTORE"]
        else
            msg = L["SOUND_MSG_NO_DATA"]
        end
        local function layoutWarn()
            local w = tab:GetWidth()
            if not w or w <= pad * 2 then return end
            warn:ClearAllPoints()
            warn:SetWidth(w - pad * 2)
            warn:SetText(msg)
            local textH = warn:GetStringHeight()
            if not textH or textH < 1 then
                warn:SetText(msg)
            end
            warn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
        end
        function tab:Reflow()
            if self._reflowing then return end
            self._reflowing = true
            layoutWarn()
            self._reflowing = false
        end
        function tab:Teardown()
            if ns.SoundBrowserTab == self then
                ns.SoundBrowserTab = nil
            end
        end
        tab:HookScript("OnShow", function()
            tab:Reflow()
        end)
        tab:HookScript("OnSizeChanged", function()
            tab:Reflow()
        end)
        ns.SoundBrowserTab = tab
        tab:Reflow()
        return tab
    end

    local DU = ns.Constants.DEVTOOL_UI
    local NUM_ROWS = DU.SOUND_BROWSER_LIST_VISIBLE_ROWS
    local LEFT_DEFAULT = DU.SOUND_BROWSER_LEFT_PANE_DEFAULT_WIDTH
    local LEFT_MIN = DU.SOUND_BROWSER_LEFT_PANE_MIN_WIDTH
    local RIGHT_MIN = DU.SOUND_BROWSER_RIGHT_PANE_MIN_WIDTH
    local DIV_W = DU.FRAME_INSPECTOR_DIVIDER_WIDTH
    local splitPadding = DIV_W + pad
    local iconSize = DU.TEXTURE_BROWSER_BOOKMARK_ICON_SIZE

    SB:EnsureDefaultCategory()
    SB:SetFilterText("")
    SB:RebuildFiltered()
    SB:SetFilteredReadyCallback(function()
        if ns.SoundBrowserTab ~= tab then
            return
        end
        refreshListSelection(tab, true)
    end)

    tab.soundChannelValue = getSavedSoundChannel()
    tab.manualModeValue = MANUAL_FDID
    tab.manualLastSoundKitId = nil
    tab.listRowHeight = btnH

    local panelOpts = {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    }

    local topDropdown = OneWoW_GUI:CreateDropdown(tab, { width = 140, height = btnH, text = "" })
    addDropdownSetText(topDropdown)
    topDropdown:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    OneWoW_GUI:AttachFilterMenu(topDropdown, {
        searchable = true,
        menuHeight = 280,
        getActiveValue = function() return SB.selectedTop end,
        buildItems = function()
            local items = {}
            for _, k in ipairs(SB:GetTopKeys()) do
                tinsert(items, { value = k, text = k })
            end
            return items
        end,
        onSelect = function(value)
            SB:SetCategory(value, nil)
            refreshTopDropdownLabel(tab)
            refreshSubDropdownLabel(tab)
            if SB:IsSearchingAll() then
                refreshListSelection(tab, false)
            else
                tab.selectedListIndex = nil
                tab.selectedEntry = nil
                if tab.nameText then tab.nameText:SetText("") end
                refreshListSelection(tab, true)
            end
            refreshSoundToolbar(tab)
        end,
    })
    tab.topDropdown = topDropdown
    refreshTopDropdownLabel(tab)

    local subDropdown = OneWoW_GUI:CreateDropdown(tab, { width = 160, height = btnH, text = "" })
    addDropdownSetText(subDropdown)
    subDropdown:SetPoint("LEFT", topDropdown, "RIGHT", xs, 0)
    OneWoW_GUI:AttachFilterMenu(subDropdown, {
        searchable = true,
        menuHeight = 320,
        getActiveValue = function() return SB.selectedSub end,
        buildItems = function()
            local items = {}
            local top = SB.selectedTop
            if not top then return items end
            for _, k in ipairs(SB:GetSubKeys(top)) do
                tinsert(items, { value = k, text = k })
            end
            return items
        end,
        onSelect = function(value)
            SB:SetCategory(SB.selectedTop, value)
            refreshSubDropdownLabel(tab)
            if SB:IsSearchingAll() then
                refreshListSelection(tab, false)
            else
                tab.selectedListIndex = nil
                tab.selectedEntry = nil
                if tab.nameText then tab.nameText:SetText("") end
                refreshListSelection(tab, true)
            end
            refreshSoundToolbar(tab)
        end,
    })
    tab.subDropdown = subDropdown
    refreshSubDropdownLabel(tab)

    local searchBox = OneWoW_GUI:CreateEditBox(tab, {
        width = 132,
        height = btnH,
        placeholderText = L["FILTER"],
        onTextChanged = function()
            scheduleFilterRefresh(tab)
        end,
    })
    searchBox:SetPoint("LEFT", subDropdown, "RIGHT", xs, 0)
    tab.searchBox = searchBox

    local searchScopeDropdown = OneWoW_GUI:CreateDropdown(tab, { width = 110, height = btnH, text = "" })
    addDropdownSetText(searchScopeDropdown)
    searchScopeDropdown:SetPoint("LEFT", searchBox, "RIGHT", xs, 0)
    OneWoW_GUI:AttachFilterMenu(searchScopeDropdown, {
        searchable = false,
        menuHeight = 120,
        getActiveValue = function() return SB.searchScope end,
        buildItems = function()
            return {
                { value = SEARCH_SCOPE_CURRENT, text = L["SOUND_SEARCH_SCOPE_CURRENT"] },
                { value = SEARCH_SCOPE_ALL, text = L["SOUND_SEARCH_SCOPE_ALL"] },
            }
        end,
        onSelect = function(value)
            SB:SetSearchScope(value)
            refreshSearchScopeDropdownLabel(tab)
            refreshListSelection(tab, true)
        end,
    })
    tab.searchScopeDropdown = searchScopeDropdown
    refreshSearchScopeDropdownLabel(tab)

    local favsBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = FAVORITES,
        height = btnH,
        minWidth = 64,
        toggleable = true,
        onClick = function()
            SB:SetFavoritesOnly(not SB.favoritesOnly)
            tab.selectedListIndex = nil
            tab.selectedEntry = nil
            afterBookmarkToggle(tab)
        end,
    })
    favsBtn:SetPoint("TOPLEFT", topDropdown, "BOTTOMLEFT", 0, -xs)
    tab.favsBtn = favsBtn

    local bookmarkBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_BOOKMARK"],
        height = btnH,
        minWidth = 64,
        toggleable = true,
        onClick = function()
            if not tab.selectedEntry then return end
            local added = SB:ToggleBookmark(tab.selectedEntry)
            local label = SB:GetFileName(tab.selectedEntry)
            if label == "" then
                label = SB:GetFileDataIdString(tab.selectedEntry)
            end
            if added then
                ns:Print((L["MSG_BOOKMARKED"]):gsub("{name}", tostring(label)))
            else
                ns:Print((L["MSG_REMOVED_BOOKMARK"]):gsub("{name}", tostring(label)))
            end
            afterBookmarkToggle(tab)
        end,
    })
    bookmarkBtn:SetPoint("LEFT", favsBtn, "RIGHT", xs, 0)
    tab.bookmarkBtn = bookmarkBtn

    local savedListW = ns.db.global.soundBrowserLeftPaneWidth
    local initListW = LEFT_DEFAULT
    if type(savedListW) == "number" and savedListW >= LEFT_MIN then
        initListW = savedListW
    end

    local leftPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
        width = initListW,
        height = 100,
    })
    leftPanel:ClearAllPoints()
    leftPanel:SetPoint("TOPLEFT", favsBtn, "BOTTOMLEFT", 0, -xs)
    leftPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
    leftPanel:SetWidth(initListW)

    local listAPI = OneWoW_GUI:CreateVirtualizer(leftPanel, {
        name = "SoundBrowserListScroll",
        rowHeight = btnH,
        minRowHeight = 12,
        getRowHeight = function()
            return tab.listRowHeight
        end,
        numVisibleRows = NUM_ROWS,
        getCount = function() return SB:GetFilteredCount() end,
        getEntry = function(idx) return SB:GetFilteredEntry(idx) end,
        onSelect = function(idx)
            applyListSelection(tab, idx)
        end,
        createRow = function(content)
            local btn = CreateFrame("Button", nil, content)
            btn:SetHeight(tab.listRowHeight)
            local fs = OneWoW_GUI:CreateFS(btn, 12)
            btn:SetFontString(fs)
            fs:SetJustifyH("LEFT")
            fs:SetJustifyV("MIDDLE")
            fs:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
            local tex = btn:CreateTexture(nil, "OVERLAY")
            tex:SetSize(iconSize, iconSize)
            tex:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -pad, 0)
            tex:Hide()
            btn._soundBmTex = tex
            btn.bookmarkIcon = tex
            btn:SetScript("OnDoubleClick", function(b)
                if b.entryIndex and tab.virtualizedList then
                    tab.virtualizedList.SetSelectedIndex(b.entryIndex)
                    ns.UI.SoundTab_PlayListSelection(tab)
                end
            end)
            return btn
        end,
        bindRow = function(btn, _, entry, state)
            local tex = btn._soundBmTex
            if SB:IsBookmarked(entry) then
                tex:SetTexture(BOOKMARK_ICON_PATH)
                tex:Show()
            else
                tex:Hide()
            end
            local rowH = btn:GetHeight()
            if not rowH or rowH < 1 then
                rowH = tab.listRowHeight
            end
            local topInset = -floor((rowH - iconSize) / 2 + 0.5)
            tex:ClearAllPoints()
            tex:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -pad, topInset)
            btn:SetText(SB:GetDisplayName(entry))
            local fs = btn:GetFontString()
            if fs then
                OneWoW_GUI:ApplyFont(fs, 12)
                OneWoW_GUI:BindThemeColor(fs, "text", state.selected and "TEXT_ACCENT" or "TEXT_PRIMARY")
            end
            btn._tooltipFullText = SB:GetFileName(entry) .. "\n" .. SB:GetCategoryLabel(entry) .. "\n" .. SB:GetFileDataIdString(entry) .. "\n" .. SB:GetFullPath(entry)
            styleListButtonText(btn)
        end,
        enableKeyboardNav = true,
        focusCompetitor = searchBox,
    })
    tab.virtualizedList = listAPI
    leftPanel:HookScript("OnKeyDown", function(myself, key)
        if key ~= "ENTER" and key ~= "NUMPADENTER" then
            return
        end
        myself:SetPropagateKeyboardInput(false)
        if tab.virtualizedList and tab.selectedEntry then
            ns.UI.SoundTab_PlayListSelection(tab)
        end
    end)

    local rightPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
        width = 100,
        height = 100,
    })
    tab.rightPanel = rightPanel

    OneWoW_GUI:CreateVerticalPaneResizer({
        parent = tab,
        leftPanel = leftPanel,
        rightPanel = rightPanel,
        dividerWidth = DIV_W,
        leftMinWidth = LEFT_MIN,
        rightMinWidth = RIGHT_MIN,
        splitPadding = splitPadding,
        bottomOuterInset = pad,
        rightOuterInset = pad,
        resizeCap = DU.MAIN_FRAME_RESIZE_CAP,
        mainFrame = ns.UI.mainFrame,
        onWidthChanged = function(w)
            ns.db.global.soundBrowserLeftPaneWidth = w
        end,
    })

    tab.nameText = OneWoW_GUI:CreateFS(rightPanel, 16)
    tab.nameText:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -pad)
    tab.nameText:SetWidth(RIGHT_MIN - pad * 2)
    tab.nameText:SetJustifyH("LEFT")
    tab.nameText:SetJustifyV("TOP")
    tab.nameText:SetWordWrap(true)
    tab.nameText:SetText("")
    OneWoW_GUI:BindThemeColor(tab.nameText, "text", "TEXT_PRIMARY")

    local channelLabel = OneWoW_GUI:CreateFS(rightPanel, 12)
    channelLabel:SetJustifyH("LEFT")
    channelLabel:SetWordWrap(false)
    channelLabel:SetText(L["SOUND_LABEL_CHANNEL"])
    OneWoW_GUI:BindThemeColor(channelLabel, "text", "TEXT_SECONDARY")
    channelLabel:SetPoint("TOPLEFT", tab.nameText, "BOTTOMLEFT", 0, -pad)

    local channelDropdown = OneWoW_GUI:CreateDropdown(rightPanel, { width = 120, height = btnH, text = "" })
    addDropdownSetText(channelDropdown)
    channelDropdown:SetPoint("LEFT", channelLabel, "RIGHT", pad, 0)
    tab.channelDropdown = channelDropdown
    OneWoW_GUI:AttachFilterMenu(channelDropdown, {
        searchable = false,
        menuHeight = 200,
        getActiveValue = function() return tab.soundChannelValue end,
        buildItems = function()
            local items = {}
            for _, ch in ipairs(SOUND_CHANNELS) do
                tinsert(items, { value = ch, text = ch })
            end
            return items
        end,
        onSelect = function(value)
            tab.soundChannelValue = value
            ns.db.global.soundBrowserChannel = value
            refreshChannelDropdownLabel(tab)
            ns.UI.SoundTab_UpdateDetails(tab)
        end,
    })
    refreshChannelDropdownLabel(tab)

    local musicCvar = ns.Constants.SOUND_CVAR_ENABLE_MUSIC
    local ambienceCvar = ns.Constants.SOUND_CVAR_ENABLE_AMBIENCE

    local musicCb = OneWoW_GUI:CreateCheckbox(rightPanel, {
        label = L["SOUND_CVAR_MUSIC_LABEL"],
        checked = C_CVar.GetCVar(musicCvar) == "1",
        onClick = function(myself)
            if tab._syncingSoundCvars then return end
            C_CVar.SetCVar(musicCvar, myself:GetChecked() and "1" or "0")
        end,
    })
    musicCb:SetPoint("LEFT", channelDropdown, "RIGHT", pad, 0)
    tab.soundCvarMusicCb = musicCb
    bindSoundCvarCheckboxTooltip(musicCb, L["SOUND_CVAR_MUSIC_TIP"])

    local ambienceCb = OneWoW_GUI:CreateCheckbox(rightPanel, {
        label = L["SOUND_CVAR_AMBIENCE_LABEL"],
        checked = C_CVar.GetCVar(ambienceCvar) == "1",
        onClick = function(myself)
            if tab._syncingSoundCvars then return end
            C_CVar.SetCVar(ambienceCvar, myself:GetChecked() and "1" or "0")
        end,
    })
    ambienceCb:SetPoint("LEFT", musicCb.label, "RIGHT", pad, 0)
    tab.soundCvarAmbienceCb = ambienceCb
    bindSoundCvarCheckboxTooltip(ambienceCb, L["SOUND_CVAR_AMBIENCE_TIP"])

    local soundCvarListener = OneWoW_GUI:CreateLayoutFrame(tab)
    soundCvarListener:SetPoint("TOPLEFT", tab, "TOPLEFT", 0, 0)
    soundCvarListener:SetSize(1, 1)
    soundCvarListener:Hide()
    soundCvarListener:SetScript("OnEvent", function(_, _, cvarName)
        if cvarName ~= musicCvar and cvarName ~= ambienceCvar then return end
        if ns.UI.currentTabKey ~= "sounds" then return end
        ns.UI.SoundTab_RefreshSoundCvarCheckboxes()
    end)
    soundCvarListener:RegisterEvent("CVAR_UPDATE")
    tab.soundCvarListener = soundCvarListener

    local playBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["SOUND_BTN_PLAY"],
        height = btnH,
        minWidth = 48,
        onClick = function()
            if not tab.selectedEntry then return end
            ns.UI.SoundTab_PlayListSelection(tab)
        end,
    })
    playBtn:SetPoint("TOPLEFT", channelLabel, "BOTTOMLEFT", 0, -pad)

    local stopBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["STOP"],
        height = btnH,
        minWidth = 48,
        onClick = function()
            ns.UI.SoundTab_StopPlayback(tab)
            SoundTab_updateLastPlayLine(tab, false, nil)
            ns.UI.SoundTab_UpdateDetails(tab)
        end,
    })
    stopBtn:SetPoint("LEFT", playBtn, "RIGHT", xs, 0)

    tab.manualPanel = OneWoW_GUI:CreateLayoutFrame(rightPanel)
    tab.manualPanel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, pad)
    tab.manualPanel:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -pad, pad)
    tab.manualPanel:SetHeight(1)
    tab.manualPanel:Hide()

    local manualModeDrop = OneWoW_GUI:CreateDropdown(tab.manualPanel, { width = 130, height = btnH, text = "" })
    addDropdownSetText(manualModeDrop)
    manualModeDrop:SetPoint("TOPLEFT", tab.manualPanel, "TOPLEFT", 0, 0)
    tab.manualModeDropdown = manualModeDrop
    OneWoW_GUI:AttachFilterMenu(manualModeDrop, {
        searchable = false,
        getActiveValue = function() return tab.manualModeValue end,
        buildItems = function()
            return {
                { value = MANUAL_FDID, text = L["SOUND_MANUAL_MODE_FDID"] },
                { value = MANUAL_KIT, text = L["SOUND_MANUAL_MODE_KIT"] },
                { value = MANUAL_KEY, text = L["SOUND_MANUAL_MODE_KEY"] },
            }
        end,
        onSelect = function(value)
            tab.manualModeValue = value
            refreshManualModeDropdownLabel(tab)
        end,
    })
    refreshManualModeDropdownLabel(tab)

    local manualEdit = OneWoW_GUI:CreateEditBox(tab.manualPanel, {
        width = 200,
        height = btnH,
        placeholderText = L["SOUND_MANUAL_PLACEHOLDER"],
    })
    manualEdit:SetPoint("LEFT", manualModeDrop, "RIGHT", xs, 0)
    tab.manualEdit = manualEdit

    local function playManualInput()
        local raw = strtrim(manualEdit:GetSearchText() or "")
        local mode = tab.manualModeValue or MANUAL_FDID
        if mode == MANUAL_FDID then
            local n = tonumber(raw)
            if not n then
                ns:Print(L["SOUND_ERR_BAD_FDID"])
                return
            end
            local ok = startPlaySoundFile(tab, n)
            SoundTab_updateLastPlayLine(tab, ok, n)
            ns.UI.SoundTab_UpdateDetails(tab)
            ns.UI.SoundTab_UpdateCopyRow(tab)
            return
        end
        if mode == MANUAL_KIT then
            local n = tonumber(raw)
            if not n then
                ns:Print(L["SOUND_ERR_BAD_KIT"])
                return
            end
            local ok = startPlaySoundKit(tab, n)
            SoundTab_updateLastPlayLine(tab, ok, n)
            ns.UI.SoundTab_UpdateDetails(tab)
            ns.UI.SoundTab_UpdateCopyRow(tab)
            return
        end
        local kitId, err = SB:ParseSoundKitKeyInput(raw)
        if not kitId then
            if err == "empty" then
                ns:Print(L["SOUND_ERR_EMPTY_KEY"])
            elseif err == "nosoundkit" then
                ns:Print(L["SOUND_ERR_NO_SOUNDKIT"])
            else
                ns:Print(L["SOUND_ERR_UNKNOWN_KEY"])
            end
            return
        end
        local ok = startPlaySoundKit(tab, kitId)
        SoundTab_updateLastPlayLine(tab, ok, kitId)
        ns.UI.SoundTab_UpdateDetails(tab)
        ns.UI.SoundTab_UpdateCopyRow(tab)
    end

    local manualPlayBtn = OneWoW_GUI:CreateFitTextButton(tab.manualPanel, {
        text = L["SOUND_BTN_PLAY"],
        height = btnH,
        minWidth = 48,
        onClick = playManualInput,
    })
    manualPlayBtn:SetPoint("LEFT", manualEdit, "RIGHT", xs, 0)

    local manualCopyKit = OneWoW_GUI:CreateFitTextButton(tab.manualPanel, {
        text = L["SOUND_BTN_COPY_KIT"],
        height = btnH,
        minWidth = 56,
        onClick = function()
            local k = tab.manualLastSoundKitId
            if type(k) == "number" then
                ns:CopyToClipboard(tostring(k))
            end
        end,
    })
    manualCopyKit:SetPoint("TOPLEFT", manualModeDrop, "BOTTOMLEFT", 0, -pad)
    tab.copyKitBtn = manualCopyKit

    local manualCopyPS = OneWoW_GUI:CreateFitTextButton(tab.manualPanel, {
        text = L["SOUND_BTN_COPY_PLAY_SOUND"],
        height = btnH,
        minWidth = 72,
        onClick = function()
            local k = tab.manualLastSoundKitId
            if type(k) == "number" then
                ns:CopyToClipboard(SB:GetPlaySoundSnippet(k, getSoundChannel(tab)))
            end
        end,
    })
    manualCopyPS:SetPoint("LEFT", manualCopyKit, "RIGHT", xs, 0)
    tab.copyPlaySoundSnippetBtn = manualCopyPS

    local infoPanel = OneWoW_GUI:CreateFrame(rightPanel, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
        width = 100,
        height = 100,
    })
    infoPanel:ClearAllPoints()
    infoPanel:SetPoint("TOPLEFT", playBtn, "BOTTOMLEFT", 0, -pad)
    infoPanel:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -pad, pad)
    tab.infoPanel = infoPanel

    local infoScroll, infoContent = OneWoW_GUI:CreateScrollFrame(infoPanel, {})
    infoScroll:ClearAllPoints()
    infoScroll:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", barW, -pad)
    infoScroll:SetPoint("BOTTOMRIGHT", infoPanel, "BOTTOMRIGHT", 0, pad)
    tab.infoScroll = infoScroll

    tab.infoText = OneWoW_GUI:CreateFS(infoContent, 12)
    tab.infoText:SetPoint("TOPLEFT", infoContent, "TOPLEFT", 0, 0)
    tab.infoText:SetJustifyH("LEFT")
    tab.infoText:SetJustifyV("TOP")
    tab.infoText:SetWordWrap(true)
    tab.infoText:SetText("")
    OneWoW_GUI:BindThemeColor(tab.infoText, "text", "TEXT_PRIMARY")

    local function measureInfo()
        local dt = tab.infoText
        if not dt or tab._measuringInfo then return end
        local width = infoContent:GetWidth()
        if not width or width < 2 then return end
        tab._measuringInfo = true
        local text = dt:GetText() or ""
        dt:SetWidth(max(1, width - barW))
        dt:SetText(text)
        local textH = dt:GetStringHeight() or 0
        local viewH = infoScroll:GetHeight() or 0
        infoContent:SetHeight(max(textH + xs * 2, viewH))
        tab._measuringInfo = false
    end
    function tab:MeasureInfo()
        measureInfo()
    end
    infoScroll:HookScript("OnSizeChanged", function(_, w)
        if w and w > 0 then
            infoContent:SetWidth(w)
        end
        measureInfo()
    end)
    OneWoW_GUI:BindThemePainter(tab.infoText, function()
        ns.UI.SoundTab_UpdateDetails(tab)
    end)

    local copyRowLabel = OneWoW_GUI:CreateFS(rightPanel, 14)
    copyRowLabel:SetText(L["FONT_COPY_ROW_LABEL"])
    copyRowLabel:SetJustifyH("LEFT")
    copyRowLabel:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(copyRowLabel, "text", "TEXT_ACCENT")
    copyRowLabel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, pad)

    local copyFdidBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["SOUND_BTN_COPY_FDID"],
        height = btnH,
        minWidth = 44,
        onClick = function()
            local e = tab.selectedEntry
            if e then
                ns:CopyToClipboard(SB:GetFileDataIdString(e))
            end
        end,
    })
    copyFdidBtn:SetPoint("LEFT", copyRowLabel, "RIGHT", xs, 0)
    tab.copyFdidBtn = copyFdidBtn

    local copyPathBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["SOUND_BTN_COPY_PATH"],
        height = btnH,
        minWidth = 44,
        onClick = function()
            local e = tab.selectedEntry
            if e then
                ns:CopyToClipboard(SB:GetFullPath(e))
            end
        end,
    })
    copyPathBtn:SetPoint("LEFT", copyFdidBtn, "RIGHT", xs, 0)
    tab.copyPathBtn = copyPathBtn

    local copySnippetBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["FONT_BTN_COPY_SNIPPET"],
        height = btnH,
        minWidth = 52,
        onClick = function()
            local e = tab.selectedEntry
            if e then
                ns:CopyToClipboard(SB:GetPlaySoundFileSnippet(e, getSoundChannel(tab)))
            end
        end,
    })
    copySnippetBtn:SetPoint("LEFT", copyPathBtn, "RIGHT", xs, 0)
    tab.copySnippetBtn = copySnippetBtn

    local manualToggle = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["SOUND_BTN_MANUAL"],
        height = btnH,
        minWidth = 56,
        toggleable = true,
        onClick = function()
            if tab.manualPanel:IsShown() then
                tab.manualPanel:Hide()
            else
                tab.manualPanel:Show()
            end
            tab:LayoutChrome()
            refreshSoundToolbar(tab)
        end,
    })
    manualToggle:SetPoint("LEFT", bookmarkBtn, "RIGHT", xs, 0)
    tab.manualToggle = manualToggle

    local function refitButton(button)
        if button and button.SetFitText and button.text then
            button:SetFitText(button.text:GetText() or "")
        end
    end

    local function layoutName()
        local width = rightPanel:GetWidth()
        if not width or width <= pad * 2 then return end
        local name = tab.nameText
        local current = name:GetText() or ""
        name:ClearAllPoints()
        name:SetWidth(width - pad * 2)
        name:SetText(current)
        local textH = name:GetStringHeight()
        if not textH or textH < 1 then
            textH = btnH
        end
        name:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -pad)
        channelLabel:ClearAllPoints()
        channelLabel:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -(pad + textH + pad))
    end

    local function manualPanelHeight()
        local row1 = max(manualModeDrop:GetHeight() or 0, manualEdit:GetHeight() or 0, manualPlayBtn:GetHeight() or 0)
        local row2 = max(manualCopyKit:GetHeight() or 0, manualCopyPS:GetHeight() or 0)
        if row1 < 1 then row1 = btnH end
        if row2 < 1 then row2 = btnH end
        return row1 + pad + row2
    end

    local function placeCopyRow()
        local labelH = copyRowLabel:GetStringHeight() or 0
        local buttonH = copyFdidBtn:GetHeight() or btnH
        if labelH < 1 then labelH = buttonH end
        local rowH = max(labelH, buttonH)
        local labelW = copyRowLabel:GetStringWidth() or 0
        if labelW < 1 then
            labelW = buttonH
        end
        copyRowLabel:ClearAllPoints()
        copyRowLabel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, pad + (rowH - labelH) / 2)
        copyFdidBtn:ClearAllPoints()
        copyFdidBtn:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad + labelW + xs, pad + (rowH - buttonH) / 2)
        copyPathBtn:ClearAllPoints()
        copyPathBtn:SetPoint("LEFT", copyFdidBtn, "RIGHT", xs, 0)
        copySnippetBtn:ClearAllPoints()
        copySnippetBtn:SetPoint("LEFT", copyPathBtn, "RIGHT", xs, 0)
        return rowH + pad * 2
    end

    local function positionLower(strip)
        tab.manualPanel:ClearAllPoints()
        tab.manualPanel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, strip)
        tab.manualPanel:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -pad, strip)
        tab.infoPanel:ClearAllPoints()
        tab.infoPanel:SetPoint("TOPLEFT", playBtn, "BOTTOMLEFT", 0, -pad)
        if tab.manualPanel:IsShown() then
            tab.manualPanel:SetHeight(manualPanelHeight())
            tab.infoPanel:SetPoint("BOTTOMRIGHT", tab.manualPanel, "TOPRIGHT", 0, pad)
        else
            tab.manualPanel:SetHeight(1)
            tab.infoPanel:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -pad, strip)
        end
    end

    function tab:LayoutName()
        layoutName()
    end

    function tab:LayoutChrome()
        if self._laying then return end
        self._laying = true
        local strip = placeCopyRow()
        layoutName()
        positionLower(strip)
        measureInfo()
        self._laying = false
    end

    local function measureListRow()
        local content = tab.virtualizedList and tab.virtualizedList.listContent
        local probe
        if content then
            local n = select("#", content:GetChildren())
            for i = 1, n do
                local child = select(i, content:GetChildren())
                if child and child.GetFontString then
                    probe = child:GetFontString()
                    if probe then break end
                end
            end
        end
        if not probe then
            return tab.listRowHeight or btnH
        end
        local prev = probe:GetText()
        OneWoW_GUI:ApplyFont(probe, 12)
        probe:SetText("Ag")
        local h = probe:GetStringHeight()
        probe:SetText(prev or "")
        if not h or h < 1 then
            h = btnH
        end
        return ceil(h + xs)
    end

    function tab:Reflow()
        if self._reflowing then return end
        self._reflowing = true
        refitButton(favsBtn)
        refitButton(bookmarkBtn)
        refitButton(manualToggle)
        refitButton(playBtn)
        refitButton(stopBtn)
        refitButton(manualPlayBtn)
        refitButton(manualCopyKit)
        refitButton(manualCopyPS)
        refitButton(copyFdidBtn)
        refitButton(copyPathBtn)
        refitButton(copySnippetBtn)
        refreshSoundToolbar(self)
        self.listRowHeight = measureListRow()
        self:LayoutChrome()
        if self.virtualizedList then
            self.virtualizedList.Refresh()
        end
        self._reflowing = false
    end

    rightPanel:HookScript("OnSizeChanged", function()
        if tab._reflowing or tab._laying then return end
        tab:LayoutChrome()
    end)
    tab:HookScript("OnShow", function()
        tab:Reflow()
    end)

    tab:SetScript("OnHide", function()
        if tab._filterTicker then
            tab._filterTicker:Cancel()
            tab._filterTicker = nil
        end
        if SB then
            SB:CancelSearch()
        end
        ns.UI.SoundTab_StopPlayback(tab)
    end)

    function tab:Teardown()
        if self._filterTicker then
            self._filterTicker:Cancel()
            self._filterTicker = nil
        end
        if SB then
            SB:CancelSearch()
            SB:SetFilteredReadyCallback(nil)
        end
        if self.soundCvarListener then
            self.soundCvarListener:UnregisterAllEvents()
            self.soundCvarListener:SetScript("OnEvent", nil)
            self.soundCvarListener = nil
        end
        ns.UI.SoundTab_StopPlayback(self)
        if ns.SoundBrowserTab == self then
            ns.SoundBrowserTab = nil
        end
    end

    ns.SoundBrowserTab = tab

    ns.UI.SoundTab_RefreshList(tab)
    if SB:GetFilteredCount() > 0 then
        tab.virtualizedList.SetSelectedIndex(1)
    else
        ns.UI.SoundTab_UpdateDetails(tab)
        ns.UI.SoundTab_UpdateCopyRow(tab)
    end
    refreshSoundToolbar(tab)
    ns.UI.SoundTab_RefreshSoundCvarCheckboxes()
    tab:Reflow()

    return tab
end
