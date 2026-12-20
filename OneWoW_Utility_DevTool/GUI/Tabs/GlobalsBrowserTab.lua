local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local L = ns.L

local format = format
local ceil = math.ceil
local floor = math.floor
local ipairs = ipairs
local max = math.max
local min = math.min
local tostring = tostring
local wipe = wipe
local BreakUpLargeNumbers = _G["BreakUpLargeNumbers"]

local BOOKMARK_ICON_PATH = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\fav.png"
local BOOKMARK_ICON_SIZE = 14

local INDENT_PX = 14
local ROW_FONT = 12

local GB

local function ensureBrowser()
    if not GB then
        GB = ns.GlobalsBrowser
    end
    return GB
end

local function getDU()
    return ns.Constants and ns.Constants.DEVTOOL_UI or {}
end

local function setActionButtonEnabled(btn, enabled)
    if not btn then
        return
    end
    if enabled then
        btn:Enable()
    else
        btn:Disable()
    end
end

local function refreshToolbarButton(btn, enabled, active)
    if not btn then
        return
    end
    if not enabled then
        btn:SetActive(false)
        btn:Disable()
        return
    end
    btn:Enable()
    btn:SetActive(active and true or false)
end

local function ensureListRowBookmarkIcon(btn)
    if btn._globalsBookmarkIcon then
        return
    end
    local tex = btn:CreateTexture(nil, "OVERLAY")
    tex:SetSize(BOOKMARK_ICON_SIZE, BOOKMARK_ICON_SIZE)
    tex:Hide()
    btn._globalsBookmarkIcon = tex
end

local function placeListRowBookmarkIcon(btn, rowHeight)
    local tex = btn._globalsBookmarkIcon
    if not tex then
        return
    end
    local pad = OneWoW_GUI:GetSpacing("SM")
    local topInset = -floor(((rowHeight - BOOKMARK_ICON_SIZE) / 2) + 0.5)
    tex:ClearAllPoints()
    tex:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -pad, topInset)
end

local function styleListButtonText(btn)
    local fs = btn:GetFontString()
    if not fs then
        return
    end
    local xs = OneWoW_GUI:GetSpacing("XS")
    local pad = OneWoW_GUI:GetSpacing("SM")
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("MIDDLE")
    fs:SetWordWrap(false)
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", btn, "LEFT", xs, 0)
    if btn._globalsBookmarkIcon and btn._globalsBookmarkIcon:IsShown() then
        fs:SetPoint("RIGHT", btn._globalsBookmarkIcon, "LEFT", -xs, 0)
    else
        fs:SetPoint("RIGHT", btn, "RIGHT", -pad, 0)
    end
end

local function attachTooltip(widget, text)
    if not widget or not text or text == "" then
        return
    end
    if widget.EnableMouse then
        widget:EnableMouse(true)
    end
    widget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(text, r, g, b)
        GameTooltip:Show()
    end)
    widget:SetScript("OnLeave", GameTooltip_Hide)
end

local function scheduleFilterRefresh(tab)
    if tab._filterTicker then
        tab._filterTicker:Cancel()
        tab._filterTicker = nil
    end
    tab._filterTicker = C_Timer.NewTimer(0.12, function()
        tab._filterTicker = nil
        if not tab.searchBox then
            return
        end
        GB:SetFilterText(tab.searchBox:GetSearchText())
        ns.UI.GlobalsTab_RefreshList(tab)
        ns.UI.GlobalsTab_RestoreSelection(tab, true)
    end)
end

local function scheduleTreeFilterRefresh(tab)
    if tab._treeFilterTicker then
        tab._treeFilterTicker:Cancel()
        tab._treeFilterTicker = nil
    end
    tab._treeFilterTicker = C_Timer.NewTimer(0.12, function()
        tab._treeFilterTicker = nil
        if not tab.treeSearchBox then
            return
        end
        GB:SetTreeFilterText(tab.treeSearchBox:GetSearchText())
        ns.UI.GlobalsTab_RebuildTree(tab)
    end)
end

local function findFilteredIndexForEntry(targetEntry)
    if not targetEntry then
        return nil
    end
    local targetBookmarkKey = targetEntry.bookmarkKey
    local targetReference = targetEntry.reference
    for index = 1, GB:GetFilteredCount() do
        local entry = GB:GetFilteredEntry(index)
        if entry then
            if targetBookmarkKey and entry.bookmarkKey == targetBookmarkKey then
                return index
            end
            if not targetBookmarkKey and targetReference and entry.reference == targetReference then
                return index
            end
        end
    end
    return nil
end

local function saveCurrentRootIdentity(tab)
    if not tab or not tab.selectedRootEntry then
        return nil
    end
    return {
        reference = tab.selectedRootEntry.reference,
        bookmarkKey = tab.selectedRootEntry.bookmarkKey,
    }
end

local function restoreCurrentRootIdentity(tab, identity)
    if tab and identity then
        tab.selectedRootEntry = {
            reference = identity.reference,
            bookmarkKey = identity.bookmarkKey,
        }
    end
end

local function getRootIdentity(entry)
    if not entry then
        return nil
    end
    return entry.bookmarkKey or entry.reference
end

local function clearTreeBuildState(tab)
    if not tab then
        return
    end
    tab._lastTreeRootIdentity = nil
    tab._lastTreeIndexVersion = nil
    tab._lastTreeFilterText = nil
end

local function getCurrentTarget(tab)
    return tab.selectedTreeNode or tab.selectedRootEntry
end

local function formatRootCountText()
    local count = GB and GB:GetFilteredCount() or 0
    local countText = BreakUpLargeNumbers and BreakUpLargeNumbers(count) or tostring(count)
    return format("%s %s", countText, L["GLOBALS_COUNT_ENTRIES"])
end

local function updateRootCountLabel(tab)
    if tab and tab.rootCountText then
        tab.rootCountText:SetText(formatRootCountText())
    end
end

local function updateHeader(tab)
    local rootTarget = tab.selectedRootEntry
    local pathTarget = tab.selectedTreeNode or rootTarget
    if not rootTarget then
        tab.nameText:SetText(L["GLOBALS_MSG_SELECT"])
        tab.metaText:SetText(" ")
        tab.pathText:SetText(" ")
        return
    end
    tab.nameText:SetText(GB:GetHeaderTitle(rootTarget))
    tab.metaText:SetText(GB:GetHeaderSubtitle(rootTarget))
    tab.pathText:SetText(GB:GetBreadcrumb(pathTarget))
end

local function updateActionButtons(tab)
    local target = getCurrentTarget(tab)
    local hasRoot = tab.selectedRootEntry ~= nil
    local isBookmarked = hasRoot and GB:IsBookmarked(tab.selectedRootEntry)
    setActionButtonEnabled(tab.copyReferenceBtn, target and GB:GetCopyReference(target) ~= nil)
    setActionButtonEnabled(tab.copyValueBtn, target ~= nil)
    setActionButtonEnabled(tab.homeBtn, tab.selectedTreeNode ~= nil)
    setActionButtonEnabled(tab.upBtn, tab.selectedTreeNode and tab.selectedTreeNode.parentNode ~= nil)
    setActionButtonEnabled(tab.expandAllBtn, hasRoot)
    setActionButtonEnabled(tab.collapseAllBtn, hasRoot)
    refreshToolbarButton(tab.bookmarkBtn, hasRoot, isBookmarked)
    refreshToolbarButton(tab.favoritesBtn, true, GB.favoritesOnly)
    if tab.bookmarkBtn then
        local bookmarkText = (isBookmarked and (L["BTN_REMOVE_BOOKMARK"])) or (L["BTN_BOOKMARK"])
        if tab.bookmarkBtn.SetFitText then
            tab.bookmarkBtn:SetFitText(bookmarkText)
        elseif tab.bookmarkBtn.text then
            tab.bookmarkBtn.text:SetText(bookmarkText)
        end
    end
    if tab.noisyRootsCheck then
        tab.noisyRootsCheck:SetChecked(GB.includeNoisyRoots and true or false)
    end
end

local function applyTreeSelection(tab, node)
    tab.selectedTreeNode = node
    updateHeader(tab)
    updateActionButtons(tab)
end

function ns.UI.GlobalsTab_RebuildTree(tab)
    if not tab or not tab.tree then
        return
    end
    tab.selectedTreeNode = nil
    tab.tree:SetSelectedNode(nil)
    if tab.selectedRootEntry then
        tab.tree:SetNodes(GB:BuildValueTree(tab.selectedRootEntry))
        if GB.treeFilterText ~= "" then
            tab.tree:ExpandAll()
        end
        tab._lastTreeRootIdentity = getRootIdentity(tab.selectedRootEntry)
        tab._lastTreeIndexVersion = GB:GetIndexVersion()
        tab._lastTreeFilterText = GB.treeFilterText
    else
        tab.tree:SetNodes({})
        clearTreeBuildState(tab)
    end
    updateHeader(tab)
    updateActionButtons(tab)
end

local function createGlobalsTree(parent, tab)
    local tree = {}
    tree.rootNodes = {}
    tree.expandedNodes = {}
    tree.selectedNodeId = nil
    tree.pendingScroll = false
    local visibleNodes = {}
    tree.visibleNodes = visibleNodes

    local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH

    local function rebuildVisible()
        wipe(visibleNodes)
        local function walk(nodes, depth)
            if not nodes then
                return
            end
            for _, node in ipairs(nodes) do
                node.depth = depth
                visibleNodes[#visibleNodes + 1] = node
                if tree.expandedNodes[node.id] and node.children and #node.children > 0 then
                    walk(node.children, depth + 1)
                end
            end
        end
        walk(tree.rootNodes, 0)
    end

    -- selectOnClick stays off so the expand mark toggles without selecting the row.
    -- getRowHeight is read on Refresh; rowHeight is captured once at creation.
    local api = OneWoW_GUI:CreateVirtualizer(parent, {
        name = "GlobalsBrowserTreeScroll",
        rowHeight = tab.rowHeight,
        minRowHeight = 12,
        getRowHeight = function()
            return tab.rowHeight
        end,
        getCount = function()
            return #visibleNodes
        end,
        getEntry = function(index)
            return visibleNodes[index]
        end,
        selectOnClick = false,
        rowInset = 0,
        numVisibleRows = tab._numVisibleRows,
        createRow = function(content)
            local nodeFrame = OneWoW_GUI:CreateChromeButton(content, {
                chrome = false,
                height = tab.rowHeight,
                clicks = { "LeftButtonUp", "RightButtonUp" },
            })
            nodeFrame:SetHitRectInsets(0, barW, 0, 0)

            nodeFrame.bg = nodeFrame:CreateTexture(nil, "BACKGROUND")
            nodeFrame.bg:SetPoint("TOPLEFT", nodeFrame, "TOPLEFT", 0, 0)
            nodeFrame.bg:SetPoint("BOTTOMRIGHT", nodeFrame, "BOTTOMRIGHT", -barW, 0)
            OneWoW_GUI:BindThemeColor(nodeFrame.bg, "texture", "BG_HOVER")
            nodeFrame.bg:Hide()

            nodeFrame.toggle = OneWoW_GUI:CreateFS(nodeFrame, ROW_FONT)
            nodeFrame.toggle:SetWidth(INDENT_PX)
            nodeFrame.toggle:SetJustifyH("CENTER")
            nodeFrame.toggle:SetJustifyV("MIDDLE")
            OneWoW_GUI:BindThemeColor(nodeFrame.toggle, "text", "TEXT_SECONDARY")

            nodeFrame.label = OneWoW_GUI:CreateFS(nodeFrame, ROW_FONT)
            nodeFrame.label:SetJustifyH("LEFT")
            nodeFrame.label:SetJustifyV("MIDDLE")
            nodeFrame.label:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(nodeFrame.label, "text", "TEXT_PRIMARY")

            OneWoW_GUI:HandleButton(nodeFrame, {
            onEnter = function(myself)
                myself.bg:Show()
            end,
            onLeave = function(myself)
                if not myself.isSelectedStyle then
                    myself.bg:Hide()
                end
            end,
            onMouseDown = function(myself, button)
                if button ~= "LeftButton" and button ~= "RightButton" then
                    return
                end
                myself.isGutterHit = false
                myself.isToggleHit = false
                local node = myself.nodeData
                local frameLeft = myself:GetLeft()
                if not frameLeft then
                    return
                end
                local cursorX = GetCursorPosition()
                local scale = myself:GetEffectiveScale()
                frameLeft = frameLeft * scale
                local depth = (node and node.depth) or 0
                local toggleStart = frameLeft + (depth * INDENT_PX) * scale
                local toggleEnd = toggleStart + (INDENT_PX * scale)
                myself.isGutterHit = cursorX < toggleStart
                myself.isToggleHit = cursorX >= toggleStart and cursorX < toggleEnd
            end,
            onClick = function(myself, button)
                local node = myself.nodeData
                local gutterHit = myself.isGutterHit
                local toggleHit = myself.isToggleHit
                myself.isGutterHit = false
                myself.isToggleHit = false
                if not node then
                    return
                end
                if button == "RightButton" then
                    if gutterHit then
                        return
                    end
                    local copyText = GB:GetCopyReference(node) or node.text
                    if copyText then
                        ns:CopyToClipboard(copyText)
                    end
                    return
                end
                if gutterHit then
                    return
                end
                if node.isTruncated then
                    if GB:LoadMoreNode(node) then
                        tree:Render()
                    end
                    return
                end
                if node.isInfoNode then
                    return
                end
                if toggleHit and node.hasChildren then
                    tree:ToggleNode(node)
                    return
                end
                tree:SetSelectedNode(node)
                applyTreeSelection(tab, node)
            end,
            })
            return nodeFrame
        end,
        bindRow = function(nodeFrame, _, node)
            nodeFrame.nodeData = node
            local depth = node.depth or 0
            nodeFrame.bg:ClearAllPoints()
            nodeFrame.bg:SetPoint("TOPLEFT", nodeFrame, "TOPLEFT", depth * INDENT_PX, 0)
            nodeFrame.bg:SetPoint("BOTTOMRIGHT", nodeFrame, "BOTTOMRIGHT", -barW, 0)
            nodeFrame.toggle:ClearAllPoints()
            nodeFrame.toggle:SetPoint("LEFT", nodeFrame, "LEFT", depth * INDENT_PX, 0)
            nodeFrame.label:ClearAllPoints()
            nodeFrame.label:SetPoint("LEFT", nodeFrame.toggle, "RIGHT", 2, 0)
            nodeFrame.label:SetPoint("RIGHT", nodeFrame, "RIGHT", -barW, 0)

            if node.isTruncated then
                nodeFrame.toggle:SetText("+")
            elseif node.hasChildren then
                nodeFrame.toggle:SetText(tree.expandedNodes[node.id] and "-" or "+")
            else
                nodeFrame.toggle:SetText(" ")
            end

            local isSelected = node.id == tree.selectedNodeId
            nodeFrame.isSelectedStyle = isSelected
            nodeFrame.label:SetText(node.text or "")
            OneWoW_GUI:ApplyFont(nodeFrame.label, ROW_FONT)
            OneWoW_GUI:ApplyFont(nodeFrame.toggle, ROW_FONT)
            if isSelected then
                nodeFrame.bg:Show()
                OneWoW_GUI:BindThemeColor(nodeFrame.label, "text", "TEXT_ACCENT")
            else
                if not nodeFrame:IsMouseOver() then
                    nodeFrame.bg:Hide()
                end
                OneWoW_GUI:BindThemeColor(nodeFrame.label, "text", "TEXT_PRIMARY")
            end
        end,
    })
    tree.virtualizer = api
    tree.scrollFrame = api.listScroll

    function tree:Clear()
        self.rootNodes = {}
        self.expandedNodes = {}
        self.selectedNodeId = nil
        self.pendingScroll = false
        wipe(visibleNodes)
        self.virtualizer.Refresh()
    end

    function tree:SetNodes(nodes)
        self:Clear()
        self.rootNodes = nodes or {}
        self:Render()
    end

    function tree:SetSelectedNode(node)
        if not node then
            self.selectedNodeId = nil
            self.pendingScroll = false
        else
            self.selectedNodeId = node.id
            self.pendingScroll = true
        end
        self:Render()
    end

    function tree:ExpandNode(node)
        if not node or not node.hasChildren then
            return
        end
        if node.children == nil then
            GB:PopulateNodeChildren(node)
        end
        self.expandedNodes[node.id] = true
        self:Render()
    end

    function tree:CollapseNode(node)
        if not node then
            return
        end
        self.expandedNodes[node.id] = false
        self:Render()
    end

    function tree:ToggleNode(node)
        if not node or not node.hasChildren then
            return
        end
        if self.expandedNodes[node.id] then
            self:CollapseNode(node)
        else
            self:ExpandNode(node)
        end
    end

    function tree:CollapseAll()
        self.expandedNodes = {}
        self:Render()
    end

    function tree:ExpandAll()
        local function expandNodes(nodes)
            if not nodes then
                return
            end
            for _, node in ipairs(nodes) do
                if node.hasChildren then
                    if node.children == nil then
                        GB:PopulateNodeChildren(node)
                    end
                    self.expandedNodes[node.id] = true
                    if node.children and #node.children > 0 then
                        expandNodes(node.children)
                    end
                end
            end
        end
        expandNodes(self.rootNodes)
        self:Render()
    end

    function tree:Render()
        rebuildVisible()
        self.virtualizer.Refresh()
        if self.pendingScroll and self.selectedNodeId then
            self.pendingScroll = false
            local rowH = tab.rowHeight
            local scrollFrame = self.scrollFrame
            for index, node in ipairs(visibleNodes) do
                if node.id == self.selectedNodeId then
                    local totalHeight = max(#visibleNodes * rowH, 1)
                    local selectedY = (index - 1) * rowH
                    local scrollHeight = scrollFrame:GetHeight()
                    local targetScroll = selectedY - (scrollHeight / 2) + (rowH / 2)
                    targetScroll = max(0, min(targetScroll, totalHeight - scrollHeight))
                    local scrollBar = scrollFrame.ScrollBar
                    if scrollBar then
                        scrollBar:SetValue(targetScroll)
                    else
                        scrollFrame:SetVerticalScroll(targetScroll)
                    end
                    break
                end
            end
        end
    end

    return tree
end

function ns.UI.GlobalsTab_RefreshList(tab)
    if tab and tab.virtualizedList then
        tab.virtualizedList.Refresh()
    end
    updateRootCountLabel(tab)
end

function ns.UI.GlobalsTab_RestoreSelection(tab, preferFirst)
    if not tab or not tab.virtualizedList then
        return
    end

    local count = GB:GetFilteredCount()
    if count <= 0 then
        tab.virtualizedList.SetSelectedIndex(nil)
        tab.selectedListIndex = nil
        tab.selectedRootEntry = nil
        tab.selectedTreeNode = nil
        tab.tree:SetNodes({})
        clearTreeBuildState(tab)
        updateHeader(tab)
        updateActionButtons(tab)
        return
    end

    local targetIndex = findFilteredIndexForEntry(tab.selectedRootEntry)
    if not targetIndex and preferFirst then
        targetIndex = 1
    end

    if targetIndex then
        tab.virtualizedList.SetSelectedIndex(targetIndex)
    else
        tab.virtualizedList.SetSelectedIndex(nil)
        tab.selectedListIndex = nil
        tab.selectedRootEntry = nil
        tab.selectedTreeNode = nil
        tab.tree:SetNodes({})
        clearTreeBuildState(tab)
        updateHeader(tab)
        updateActionButtons(tab)
    end
end

local function applyListSelection(tab, index)
    local entry = GB:GetFilteredEntry(index)
    local nextIdentity = getRootIdentity(entry)
    local currentIdentity = getRootIdentity(tab.selectedRootEntry)
    tab.selectedListIndex = index
    tab.selectedRootEntry = entry
    if nextIdentity
        and nextIdentity == currentIdentity
        and tab._lastTreeRootIdentity == nextIdentity
        and tab._lastTreeIndexVersion == GB:GetIndexVersion()
        and tab._lastTreeFilterText == GB.treeFilterText
    then
        updateHeader(tab)
        updateActionButtons(tab)
        return
    end
    ns.UI.GlobalsTab_RebuildTree(tab)
end

function ns.UI:CreateGlobalsBrowserTab(parent)
    GB = ensureBrowser()
    local DU = getDU()
    local GUI = OneWoW_GUI.Constants.GUI
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local rowGap = xs
    local ctrlH = GUI.SEARCH_HEIGHT
    local numRows = DU.GLOBALS_BROWSER_LIST_VISIBLE_ROWS or 40
    local leftDefault = DU.GLOBALS_BROWSER_LEFT_PANE_DEFAULT_WIDTH or 300
    local leftMin = DU.GLOBALS_BROWSER_LEFT_PANE_MIN_WIDTH or 200
    local rightMin = DU.GLOBALS_BROWSER_RIGHT_PANE_MIN_WIDTH or 320
    local dividerWidth = DU.FRAME_INSPECTOR_DIVIDER_WIDTH or 6
    local splitPadding = dividerWidth + pad
    local fallbackRowHeight = DU.GLOBALS_BROWSER_LIST_ROW_HEIGHT or 20

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()
    tab._numVisibleRows = numRows

    local rowProbe = OneWoW_GUI:CreateFS(tab, ROW_FONT)
    rowProbe:SetWordWrap(false)
    rowProbe:SetWidth(40)
    rowProbe:SetPoint("TOPLEFT", tab, "TOPLEFT", 0, 0)
    rowProbe:SetText("")

    local function measureRowHeight()
        local prev = rowProbe:GetText()
        rowProbe:SetText("Ag")
        local h = rowProbe:GetStringHeight()
        rowProbe:SetText(prev or "")
        if not h or h < 1 then
            return fallbackRowHeight
        end
        return ceil(h + xs)
    end

    tab.rowHeight = measureRowHeight()

    local function categoryLabel(value)
        if value == GB.CATEGORY_GLOBALS then
            return L["GLOBALS_FILTER_GLOBALS"]
        elseif value == GB.CATEGORY_ENUM then
            return L["GLOBALS_FILTER_ENUM"]
        elseif value == GB.CATEGORY_ADDON_DATA then
            return L["GLOBALS_FILTER_ADDON_DATA"]
        end
        return ALL
    end

    local searchBox = OneWoW_GUI:CreateEditBox(tab, {
        width = 180,
        height = ctrlH,
        placeholderText = L["FILTER"],
        onTextChanged = function()
            scheduleFilterRefresh(tab)
        end,
    })
    searchBox:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    tab.searchBox = searchBox

    local categoryDropdown = OneWoW_GUI:CreateDropdown(tab, { width = 120, height = ctrlH, text = "" })
    function categoryDropdown:SetText(text)
        self._text:SetText(text)
    end
    categoryDropdown:SetText(ALL)
    categoryDropdown:SetPoint("LEFT", searchBox, "RIGHT", xs, 0)
    OneWoW_GUI:AttachFilterMenu(categoryDropdown, {
        searchable = false,
        menuHeight = 120,
        getActiveValue = function()
            return GB.categoryFilter
        end,
        buildItems = function()
            return {
                { value = GB.CATEGORY_ALL, text = ALL },
                { value = GB.CATEGORY_GLOBALS, text = L["GLOBALS_FILTER_GLOBALS"] },
                { value = GB.CATEGORY_ENUM, text = L["GLOBALS_FILTER_ENUM"] },
                { value = GB.CATEGORY_ADDON_DATA, text = L["GLOBALS_FILTER_ADDON_DATA"] },
            }
        end,
        onSelect = function(value)
            GB:SetCategoryFilter(value)
            categoryDropdown:SetText(categoryLabel(value))
            local noisyRelevant = (value == GB.CATEGORY_ALL or value == GB.CATEGORY_GLOBALS)
            if tab.noisyRootsCheck then
                if noisyRelevant then
                    tab.noisyRootsCheck:Enable()
                    if tab.noisyRootsCheck.label then
                        OneWoW_GUI:BindThemeColor(tab.noisyRootsCheck.label, "text", "TEXT_PRIMARY")
                    end
                else
                    tab.noisyRootsCheck:Disable()
                    if tab.noisyRootsCheck.label then
                        OneWoW_GUI:BindThemeColor(tab.noisyRootsCheck.label, "text", "TEXT_MUTED")
                    end
                end
            end
            tab.selectedRootEntry = nil
            ns.UI.GlobalsTab_RefreshList(tab)
            ns.UI.GlobalsTab_RestoreSelection(tab, true)
        end,
    })
    tab.categoryDropdown = categoryDropdown

    local refreshBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = REFRESH,
        height = ctrlH,
        onClick = function()
            local currentIdentity = saveCurrentRootIdentity(tab)
            GB:RefreshIndex()
            ns.UI.GlobalsTab_RefreshList(tab)
            restoreCurrentRootIdentity(tab, currentIdentity)
            ns.UI.GlobalsTab_RestoreSelection(tab, true)
        end,
    })
    refreshBtn:SetPoint("LEFT", categoryDropdown, "RIGHT", xs, 0)

    local favoritesBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = FAVORITES,
        height = ctrlH,
        toggleable = true,
        onClick = function()
            GB:SetFavoritesOnly(not GB.favoritesOnly)
            ns.UI.GlobalsTab_RefreshList(tab)
            ns.UI.GlobalsTab_RestoreSelection(tab, true)
            updateActionButtons(tab)
        end,
    })
    favoritesBtn:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -rowGap)
    tab.favoritesBtn = favoritesBtn

    local bookmarkBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_BOOKMARK"],
        height = ctrlH,
        toggleable = true,
        onClick = function()
            if not tab.selectedRootEntry then
                return
            end
            GB:ToggleBookmark(tab.selectedRootEntry)
            ns.UI.GlobalsTab_RefreshList(tab)
            ns.UI.GlobalsTab_RestoreSelection(tab, true)
            updateActionButtons(tab)
        end,
    })
    bookmarkBtn:SetPoint("LEFT", favoritesBtn, "RIGHT", xs, 0)
    tab.bookmarkBtn = bookmarkBtn

    local noisyRootsCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["GLOBALS_TOGGLE_NOISY_ROOTS"],
        checked = GB.includeNoisyRoots,
        onClick = function(myself)
            local currentIdentity = saveCurrentRootIdentity(tab)
            GB:SetIncludeNoisyRoots(myself:GetChecked())
            ns.UI.GlobalsTab_RefreshList(tab)
            restoreCurrentRootIdentity(tab, currentIdentity)
            ns.UI.GlobalsTab_RestoreSelection(tab, true)
        end,
    })
    noisyRootsCheck:SetPoint("LEFT", bookmarkBtn, "RIGHT", pad, 0)
    tab.noisyRootsCheck = noisyRootsCheck
    attachTooltip(noisyRootsCheck, L["GLOBALS_TOGGLE_NOISY_ROOTS_TIP"])
    attachTooltip(noisyRootsCheck.label, L["GLOBALS_TOGGLE_NOISY_ROOTS_TIP"])

    local rootCountText = OneWoW_GUI:CreateFS(tab, ROW_FONT)
    rootCountText:SetPoint("LEFT", noisyRootsCheck.label, "RIGHT", pad, 0)
    rootCountText:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(rootCountText, "text", "TEXT_SECONDARY")
    rootCountText:SetText("")
    tab.rootCountText = rootCountText

    local savedListWidth = ns.db.global.globalsBrowserLeftPaneWidth
    local initialListWidth = leftDefault
    if type(savedListWidth) == "number" and savedListWidth >= leftMin then
        initialListWidth = savedListWidth
    end

    local leftPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = initialListWidth,
        height = 100,
    })
    leftPanel:ClearAllPoints()
    leftPanel:SetPoint("TOPLEFT", favoritesBtn, "BOTTOMLEFT", 0, -rowGap)
    leftPanel:SetPoint("BOTTOM", tab, "BOTTOM", 0, pad)
    leftPanel:SetWidth(initialListWidth)

    local listAPI = OneWoW_GUI:CreateVirtualizer(leftPanel, {
        name = "GlobalsBrowserListScroll",
        rowHeight = tab.rowHeight,
        minRowHeight = 12,
        numVisibleRows = numRows,
        getRowHeight = function()
            return tab.rowHeight
        end,
        getCount = function()
            return GB:GetFilteredCount()
        end,
        getEntry = function(index)
            return GB:GetFilteredEntry(index)
        end,
        onSelect = function(index)
            applyListSelection(tab, index)
        end,
        rowInset = GUI.SCROLLBAR_WIDTH,
        createRow = function(content)
            local btn = CreateFrame("Button", nil, content)
            btn:SetHeight(tab.rowHeight)
            local fs = OneWoW_GUI:CreateFS(btn, ROW_FONT)
            btn:SetFontString(fs)
            fs:SetJustifyH("LEFT")
            fs:SetJustifyV("MIDDLE")
            fs:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
            ensureListRowBookmarkIcon(btn)
            return btn
        end,
        bindRow = function(btn, _, entry, state)
            local label = GB:GetRootLabel(entry)
            btn:SetText(label)
            local fs = btn:GetFontString()
            if fs then
                OneWoW_GUI:ApplyFont(fs, ROW_FONT)
                OneWoW_GUI:BindThemeColor(fs, "text", state.selected and "TEXT_ACCENT" or "TEXT_PRIMARY")
            end
            btn._tooltipFullText = GB:GetRootTooltip(entry)
            placeListRowBookmarkIcon(btn, tab.rowHeight)
            if GB:IsBookmarked(entry) then
                btn._globalsBookmarkIcon:SetTexture(BOOKMARK_ICON_PATH)
                btn._globalsBookmarkIcon:SetTexCoord(0, 1, 0, 1)
                btn._globalsBookmarkIcon:Show()
            else
                btn._globalsBookmarkIcon:Hide()
            end
            styleListButtonText(btn)
        end,
        enableKeyboardNav = true,
        focusCompetitor = searchBox,
    })
    tab.virtualizedList = listAPI

    local rightPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })

    OneWoW_GUI:CreateVerticalPaneResizer({
        parent = tab,
        leftPanel = leftPanel,
        rightPanel = rightPanel,
        dividerWidth = dividerWidth,
        leftMinWidth = leftMin,
        rightMinWidth = rightMin,
        splitPadding = splitPadding,
        bottomOuterInset = pad,
        rightOuterInset = pad,
        resizeCap = DU.MAIN_FRAME_RESIZE_CAP or 0.95,
        mainFrame = ns.UI and ns.UI.mainFrame,
        onWidthChanged = function(width)
            ns.db.global.globalsBrowserLeftPaneWidth = width
        end,
    })

    local rightToolbar = OneWoW_GUI:CreateLayoutFrame(tab)
    rightToolbar:SetPoint("TOP", searchBox, "TOP", 0, 0)
    rightToolbar:SetPoint("LEFT", rightPanel, "LEFT", 0, 0)
    rightToolbar:SetPoint("RIGHT", rightPanel, "RIGHT", 0, 0)
    tab.rightToolbar = rightToolbar

    local homeBtn = OneWoW_GUI:CreateFitTextButton(rightToolbar, {
        text = HOME,
        height = ctrlH,
        onClick = function()
            tab.selectedTreeNode = nil
            tab.tree:SetSelectedNode(nil)
            updateHeader(tab)
            updateActionButtons(tab)
        end,
    })
    homeBtn:SetPoint("TOPRIGHT", rightToolbar, "TOPRIGHT", -xs, 0)
    tab.homeBtn = homeBtn

    local upBtn = OneWoW_GUI:CreateFitTextButton(rightToolbar, {
        text = L["UP"],
        height = ctrlH,
        onClick = function()
            local parentNode = tab.selectedTreeNode and tab.selectedTreeNode.parentNode
            if not parentNode then
                tab.selectedTreeNode = nil
                tab.tree:SetSelectedNode(nil)
            else
                tab.tree:SetSelectedNode(parentNode)
                applyTreeSelection(tab, parentNode)
            end
            updateHeader(tab)
            updateActionButtons(tab)
        end,
    })
    upBtn:SetPoint("RIGHT", homeBtn, "LEFT", -xs, 0)
    tab.upBtn = upBtn

    local collapseAllBtn = OneWoW_GUI:CreateFitTextButton(rightToolbar, {
        text = L["GLOBALS_BTN_COLLAPSE_ALL"],
        height = ctrlH,
        onClick = function()
            tab.tree:CollapseAll()
            tab.tree:SetSelectedNode(nil)
            tab.selectedTreeNode = nil
            updateHeader(tab)
            updateActionButtons(tab)
        end,
    })
    collapseAllBtn:SetPoint("RIGHT", upBtn, "LEFT", -xs, 0)
    tab.collapseAllBtn = collapseAllBtn

    local expandAllBtn = OneWoW_GUI:CreateFitTextButton(rightToolbar, {
        text = L["GLOBALS_BTN_EXPAND_ALL"],
        height = ctrlH,
        onClick = function()
            tab.tree:ExpandAll()
            updateActionButtons(tab)
        end,
    })
    expandAllBtn:SetPoint("RIGHT", collapseAllBtn, "LEFT", -xs, 0)
    tab.expandAllBtn = expandAllBtn

    local treeSearchBox = OneWoW_GUI:CreateEditBox(rightToolbar, {
        width = 120,
        height = ctrlH,
        placeholderText = L["GLOBALS_SEARCH_TREE_PLACEHOLDER"],
        onTextChanged = function()
            scheduleTreeFilterRefresh(tab)
        end,
    })
    treeSearchBox:ClearAllPoints()
    treeSearchBox:SetPoint("TOPLEFT", expandAllBtn, "BOTTOMLEFT", 0, -rowGap)
    treeSearchBox:SetPoint("RIGHT", homeBtn, "RIGHT", 0, 0)
    tab.treeSearchBox = treeSearchBox

    local function measureToolbar()
        local row1 = max(homeBtn:GetHeight(), upBtn:GetHeight(), collapseAllBtn:GetHeight(), expandAllBtn:GetHeight())
        local row2 = treeSearchBox:GetHeight()
        if row1 < 1 then
            row1 = ctrlH
        end
        if row2 < 1 then
            row2 = ctrlH
        end
        rightToolbar:SetHeight(row1 + rowGap + row2)
    end
    measureToolbar()

    tab.nameText = OneWoW_GUI:CreateFS(rightPanel, 16)
    tab.nameText:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -pad)
    tab.nameText:SetPoint("TOPRIGHT", rightPanel, "TOPRIGHT", -pad, 0)
    tab.nameText:SetJustifyH("LEFT")
    tab.nameText:SetWordWrap(true)
    if tab.nameText.SetMaxLines then
        tab.nameText:SetMaxLines(2)
    end
    OneWoW_GUI:BindThemeColor(tab.nameText, "text", "TEXT_PRIMARY")
    tab.nameText:SetText("")

    tab.metaText = OneWoW_GUI:CreateFS(rightPanel, ROW_FONT)
    tab.metaText:SetPoint("TOPLEFT", tab.nameText, "BOTTOMLEFT", 0, -pad)
    tab.metaText:SetPoint("TOPRIGHT", rightPanel, "TOPRIGHT", -pad, 0)
    tab.metaText:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(tab.metaText, "text", "TEXT_SECONDARY")
    tab.metaText:SetText("")

    tab.pathText = OneWoW_GUI:CreateFS(rightPanel, ROW_FONT)
    tab.pathText:SetPoint("TOPLEFT", tab.metaText, "BOTTOMLEFT", 0, -xs)
    tab.pathText:SetPoint("TOPRIGHT", rightPanel, "TOPRIGHT", -pad, 0)
    tab.pathText:SetJustifyH("LEFT")
    tab.pathText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(tab.pathText, "text", "TEXT_MUTED")
    tab.pathText:SetText("")

    local copyRow = OneWoW_GUI:CreateLayoutFrame(rightPanel)
    copyRow:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, pad)
    copyRow:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -pad, pad)

    local copyRowLabel = OneWoW_GUI:CreateFS(copyRow, 14)
    copyRowLabel:SetText(L["FONT_COPY_ROW_LABEL"])
    OneWoW_GUI:BindThemeColor(copyRowLabel, "text", "TEXT_ACCENT")
    copyRowLabel:SetPoint("BOTTOMLEFT", copyRow, "BOTTOMLEFT", 0, 0)

    local copyReferenceBtn = OneWoW_GUI:CreateFitTextButton(copyRow, {
        text = L["GLOBALS_BTN_COPY_REFERENCE"],
        height = ctrlH,
        onClick = function()
            local target = getCurrentTarget(tab)
            local reference = target and GB:GetCopyReference(target)
            if reference then
                ns:CopyToClipboard(reference)
            end
        end,
    })
    copyReferenceBtn:SetPoint("BOTTOMLEFT", copyRowLabel, "BOTTOMRIGHT", xs, 0)
    tab.copyReferenceBtn = copyReferenceBtn

    local copyValueBtn = OneWoW_GUI:CreateFitTextButton(copyRow, {
        text = L["GLOBALS_BTN_COPY_VALUE"],
        height = ctrlH,
        onClick = function()
            local target = getCurrentTarget(tab)
            if target then
                ns:CopyToClipboard(GB:GetCopyValue(target))
            end
        end,
    })
    copyValueBtn:SetPoint("BOTTOMLEFT", copyReferenceBtn, "BOTTOMRIGHT", xs, 0)
    tab.copyValueBtn = copyValueBtn

    local function measureCopyRow()
        local labelH = copyRowLabel:GetStringHeight()
        if not labelH or labelH < 1 then
            labelH = 0
        end
        local h = max(labelH, copyReferenceBtn:GetHeight(), copyValueBtn:GetHeight())
        if h < 1 then
            h = ctrlH
        end
        copyRow:SetHeight(h)
    end
    measureCopyRow()

    local treePanel = OneWoW_GUI:CreateFrame(rightPanel, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    treePanel:ClearAllPoints()
    treePanel:SetPoint("TOPLEFT", tab.pathText, "BOTTOMLEFT", 0, -pad)
    treePanel:SetPoint("BOTTOMRIGHT", copyRow, "TOPRIGHT", 0, xs)

    tab.tree = createGlobalsTree(treePanel, tab)
    tab.treeScroll = tab.tree.scrollFrame

    local function refit(button)
        button:SetFitText(button.text:GetText() or "")
    end

    tab:SetScript("OnShow", function()
        if GB then
            if not GB.indexBuilt then
                GB:RefreshIndex()
            end
            tab:Reflow()
            ns.UI.GlobalsTab_RefreshList(tab)
            ns.UI.GlobalsTab_RestoreSelection(tab, true)
        end
    end)

    tab:SetScript("OnHide", function()
        if tab._filterTicker then
            tab._filterTicker:Cancel()
            tab._filterTicker = nil
        end
        if tab._treeFilterTicker then
            tab._treeFilterTicker:Cancel()
            tab._treeFilterTicker = nil
        end
    end)

    function tab:Reflow()
        refit(refreshBtn)
        refit(favoritesBtn)
        refit(bookmarkBtn)
        refit(homeBtn)
        refit(upBtn)
        refit(collapseAllBtn)
        refit(expandAllBtn)
        refit(copyReferenceBtn)
        refit(copyValueBtn)
        self.rowHeight = measureRowHeight()
        measureToolbar()
        measureCopyRow()
        if self.tree then
            self.tree:Render()
        end
        if self.virtualizedList then
            self.virtualizedList.Refresh()
        end
    end

    function tab:Teardown()
        if self._filterTicker then
            self._filterTicker:Cancel()
            self._filterTicker = nil
        end
        if self._treeFilterTicker then
            self._treeFilterTicker:Cancel()
            self._treeFilterTicker = nil
        end
        if ns.GlobalsBrowserTab == self then
            ns.GlobalsBrowserTab = nil
        end
    end

    ns.GlobalsBrowserTab = tab

    GB:ResetFilterState()
    categoryDropdown:SetText(ALL)
    noisyRootsCheck:SetChecked(GB.includeNoisyRoots and true or false)
    updateRootCountLabel(tab)
    tab:Reflow()
    ns.UI.GlobalsTab_RefreshList(tab)
    ns.UI.GlobalsTab_RestoreSelection(tab, true)

    return tab
end
