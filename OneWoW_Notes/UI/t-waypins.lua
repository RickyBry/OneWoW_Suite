local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local Location = OneWoW.Location
local C = OneWoW_GUI.Constants
local Visual = ns.WayPinsVisual

ns.UI = ns.UI or {}

local selectedID
local selectedKind = "pin"
local highlightPackPinId
local listRows = {}
local showDisabledCb
local mapFilter = "current"
local storageFilter = "All"
local searchFilter = ""
local mapDropdown
local scrollChild
local emptyMessage
local listEmptyMessage
local leftStatusText
local detailWidgets = {}

local function RowH()
    return OneWoW_GUI:StandardListRowHeight(2)
end

local function ShowDisabledPacks()
    return ns.db.global.waypinShowDisabledPacks ~= false
end

local function PackMatchesSearch(pack)
    if searchFilter == "" then
        return true
    end
    local expName = ns.WayPinPacks:ExpansionLabel(pack)
    local hay = (pack.name or "") .. " " .. (expName or "")
    if hay:lower():find(searchFilter, 1, true) then
        return true
    end
    for _, pin in ipairs(pack.pins) do
        local pinHay = (pin.title or "") .. " " .. (pin.note or "")
        if pinHay:lower():find(searchFilter, 1, true) then
            return true
        end
    end
    return false
end

local function MatchesFilters(pin)
    if storageFilter ~= "All" and pin.storage ~= storageFilter then
        return false
    end
    if mapFilter == "current" then
        local mapID = Location.GetPlayerMapID()
        if tonumber(pin.mapID) ~= mapID then
            return false
        end
    end
    if searchFilter ~= "" then
        local hay = (pin.title or "") .. " " .. (pin.description or "") .. " " .. ns.WayPins:MapDisplayName(pin.mapID)
        if not hay:lower():find(searchFilter, 1, true) then
            return false
        end
    end
    return true
end

local function FilteredList(includePacks)
    local out = {}
    local total = 0
    for _, pin in pairs(ns.WayPins:GetAll()) do
        if type(pin) == "table" then
            total = total + 1
            if MatchesFilters(pin) then
                tinsert(out, { kind = "pin", pin = pin })
            end
        end
    end
    if includePacks ~= false then
        for _, pack in ipairs(ns.WayPinPacks:GetAllPacks()) do
            total = total + 1
            local enabled = ns.WayPinPacks:IsEnabled(pack)
            if (enabled or ShowDisabledPacks()) and PackMatchesSearch(pack) then
                tinsert(out, { kind = "pack", pack = pack })
            end
        end
    end
    sort(out, function(a, b)
        if a.kind ~= b.kind then
            return a.kind == "pin"
        end
        if a.kind == "pack" then
            if a.pack.shipped and b.pack.shipped then
                local ea = tonumber(a.pack.expansion) or 1000
                local eb = tonumber(b.pack.expansion) or 1000
                if ea ~= eb then
                    return ea < eb
                end
                local sa = a.pack.setOrder or 100
                local sb = b.pack.setOrder or 100
                if sa ~= sb then
                    return sa < sb
                end
            end
            return (a.pack.name or "") < (b.pack.name or "")
        end
        local za = ns.WayPins:MapDisplayName(a.pin.mapID)
        local zb = ns.WayPins:MapDisplayName(b.pin.mapID)
        if za == zb then
            return (a.pin.title or "") < (b.pin.title or "")
        end
        return za < zb
    end)
    return out, total
end

local function EmptyListCopy()
    if searchFilter ~= "" or storageFilter ~= "All" then
        return L["WAYPINS_NO_MATCH"]
    end
    if mapFilter == "current" then
        return L["WAYPINS_MAP_PANEL_EMPTY"]
    end
    return L["WAYPINS_EMPTY"]
end

local function PinForPaint(pin)
    local draft = ns.WayPinsMap and ns.WayPinsMap:GetPreviewDraft()
    if draft and pin and draft.id and draft.id == pin.id then
        return draft
    end
    return pin
end

local function HideDetail()
    emptyMessage:Show()
    ns.UI.HideWayPinPackPane()
    for key, w in pairs(detailWidgets) do
        if key == "preview" then
            Visual.Hide(w)
        elseif w.Hide then
            w:Hide()
        end
    end
end

local function PaintDetail()
    if selectedKind == "pack" then
        local pack = selectedID and ns.WayPinPacks:GetPack(selectedID)
        if not pack then
            HideDetail()
            return
        end
        emptyMessage:Hide()
        for key, w in pairs(detailWidgets) do
            if key ~= "packHost" then
                if key == "preview" then
                    Visual.Hide(w)
                elseif w.Hide then
                    w:Hide()
                end
            end
        end
        detailWidgets.packHost:Show()
        ns.UI.ShowWayPinPackPane(detailWidgets.packHost, selectedID, mapFilter, highlightPackPinId)
        return
    end
    if detailWidgets.packHost then
        detailWidgets.packHost:Hide()
    end
    ns.UI.HideWayPinPackPane()
    local pin = selectedID and ns.WayPins:GetPin(selectedID)
    if not pin then
        HideDetail()
        return
    end
    emptyMessage:Hide()
    for key, w in pairs(detailWidgets) do
        if key ~= "packHost" and w.Show then
            w:Show()
        end
    end
    local paint = PinForPaint(pin)
    Visual.Apply(detailWidgets.preview, paint, { size = 40 })
    detailWidgets.title:SetText(paint.title or L["WAYPINS_UNTITLED"])
    detailWidgets.zone:SetText(string.format("%s (%d)", ns.WayPins:MapDisplayName(paint.mapID), paint.mapID))
    detailWidgets.coords:SetText(string.format("%.1f, %.1f", paint.x or 0, paint.y or 0))
    local stor = pin.storage == "character" and CHARACTER or L["UI_STORAGE_ACCOUNT"]
    detailWidgets.storage:SetText(string.format(L["UI_STORAGE_WITH_VALUE"], stor))
    local description = paint.description
    local extra = 0
    if type(description) == "string" and description ~= "" then
        detailWidgets.desc:SetText(description)
        detailWidgets.desc:Show()
        extra = math.max(detailWidgets.desc:GetStringHeight(), 12) + 8
    else
        detailWidgets.desc:SetText("")
        detailWidgets.desc:Hide()
    end
    detailWidgets.infoBar:SetHeight(72 + extra)
end

local function PaintRowState(row, selected, muted)
    row._wayMuted = muted and true or false
    row._idleFillKey = (muted and not selected) and "BG_TERTIARY" or nil
    row:SetActive(selected)
    local titleKey = "TEXT_PRIMARY"
    if muted then
        titleKey = "TEXT_MUTED"
    elseif selected then
        titleKey = "ACCENT_PRIMARY"
    end
    OneWoW_GUI:BindThemeColor(row.title, "text", titleKey)
    OneWoW_GUI:BindThemeColor(row.sub, "text", muted and "TEXT_MUTED" or "TEXT_SECONDARY")
end

local function BindRowHover(row)
    row:SetScript("OnEnter", function(myself)
        if myself.isActive or myself._wayMuted then
            return
        end
        OneWoW_GUI:ApplyListRowFill(myself, { hover = true })
        OneWoW_GUI:BindThemeColor(myself.title, "text", "TEXT_ACCENT")
    end)
    row:SetScript("OnLeave", function(myself)
        if myself.isActive then
            OneWoW_GUI:BindThemeColor(myself.title, "text", myself._wayMuted and "TEXT_MUTED" or "ACCENT_PRIMARY")
            return
        end
        if myself._wayMuted then
            OneWoW_GUI:ApplyListRowFill(myself, { fillKey = "BG_TERTIARY" })
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_SUBTLE")
            OneWoW_GUI:BindThemeColor(myself.title, "text", "TEXT_MUTED")
            OneWoW_GUI:BindThemeColor(myself.sub, "text", "TEXT_MUTED")
            return
        end
        OneWoW_GUI:ApplyListRowFill(myself, { zebraIndex = myself._zebraIndex })
        OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_SUBTLE")
        OneWoW_GUI:BindThemeColor(myself.title, "text", "TEXT_PRIMARY")
        OneWoW_GUI:BindThemeColor(myself.sub, "text", "TEXT_SECONDARY")
    end)
end

local function PaintPinRow(row, pin)
    row.kind = "pin"
    row.pinID = pin.id
    row.packID = nil
    row.title:SetText(pin.title or L["WAYPINS_UNTITLED"])
    row.sub:SetText(string.format("%s (%d)", ns.WayPins:MapDisplayName(pin.mapID), pin.mapID))
    Visual.Apply(row.preview, PinForPaint(pin), { size = 22, animate = false })
    if row.SetDot then row:SetDot(true) end
    PaintRowState(row, selectedKind == "pin" and selectedID == pin.id, false)
end

local function PaintPackRow(row, pack)
    row.kind = "pack"
    row.pinID = nil
    row.packID = pack.id
    row.title:SetText(pack.name or "")
    local count = ns.WayPinPacks:PackPinCount(pack)
    local sub = string.format("%s (%d)", L["WAYPINS_PACK_BADGE"], count)
    local enabled = ns.WayPinPacks:IsEnabled(pack)
    if not enabled then
        sub = sub .. " - " .. L["SETTINGS_DISABLED"]
    end
    row.sub:SetText(sub)
    Visual.Apply(row.preview, ns.WayPinPacks:LookForPaint(pack), { size = 22, animate = false })
    if row.SetDot then row:SetDot(enabled) end
    local selected = selectedKind == "pack" and selectedID == pack.id
    PaintRowState(row, selected, not enabled)
end

local waypinPacksPrepared = false
local waypinPacksPending = false

function ns.UI.RefreshWayPinsTab()
    if not scrollChild then return end
    if not waypinPacksPrepared and not waypinPacksPending then
        waypinPacksPending = true
        C_Timer.After(0, function()
            ns.WayPinPacks:PrepareShippedPacks()
            waypinPacksPrepared = true
            waypinPacksPending = false
            ns.UI.RefreshWayPinsTab()
        end)
    end
    local list, total = FilteredList(waypinPacksPrepared)
    for _, row in ipairs(listRows) do
        row:Hide()
    end
    local y = 0
    for i, entry in ipairs(list) do
        local row = listRows[i]
        if not row then
            row = OneWoW_GUI:CreateListingRow(scrollChild, {
                linesSize = 2,
                linesText = 2,
                statusDot = true,
                contextMenu = true,
            })
            row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

            local preview = OneWoW_GUI:CreateChromeButton(row, {
                width = 22,
                height = 22,
                chrome = false,
            })
            preview:SetPoint("LEFT", 8, 0)
            preview:EnableMouse(false)
            Visual.Attach(preview)
            row.preview = preview

            row.label:ClearAllPoints()
            row.label:SetPoint("TOPLEFT", preview, "TOPRIGHT", 8, 2)
            row.label:SetPoint("RIGHT", row, "RIGHT", -8, 0)
            row.label:SetJustifyH("LEFT")
            row.label:SetWordWrap(false)
            row.title = row.label

            row.detail:ClearAllPoints()
            row.detail:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -2)
            row.detail:SetPoint("RIGHT", row, "RIGHT", -8, 0)
            row.sub = row.detail
            BindRowHover(row)

            row:SetScript("OnClick", function(myself, button)
                if myself.kind == "pack" then
                    selectedKind = "pack"
                    selectedID = myself.packID
                    highlightPackPinId = nil
                else
                    selectedKind = "pin"
                    selectedID = myself.pinID
                end
                ns.UI.RefreshWayPinsTab()
                if button == "RightButton" then
                    if myself.kind == "pack" and myself.packID then
                        ns.WayPinsMap:ShowPackMenu(myself, myself.packID)
                    elseif myself.pinID then
                        local data = ns.WayPins:GetPin(myself.pinID)
                        if data then
                            ns.WayPinsMap:ShowPinMenu(myself, data, { hideOpenTab = true })
                        end
                    end
                end
            end)
            listRows[i] = row
        end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -y)
        row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, -y)
        row._zebraIndex = i
        if entry.kind == "pack" then
            PaintPackRow(row, entry.pack)
        else
            PaintPinRow(row, entry.pin)
        end
        row:SetHeight(RowH())
        row:Show()
        y = y + RowH() + 4
    end
    scrollChild:SetHeight(math.max(y, 1))
    if showDisabledCb then
        showDisabledCb:SetChecked(ShowDisabledPacks())
    end
    if leftStatusText then
        leftStatusText:SetText(string.format(L["WAYPINS_SHOWING"], #list, total))
    end
    local emptyCopy = EmptyListCopy()
    if listEmptyMessage then
        listEmptyMessage:SetText(emptyCopy)
        listEmptyMessage:SetShown(#list == 0)
    end
    if emptyMessage then
        if #list == 0 then
            emptyMessage:SetText(emptyCopy)
        else
            emptyMessage:SetText(L["WAYPINS_SELECT"])
        end
    end
    PaintDetail()
end

function ns.UI.SelectWayPin(pinID)
    if ns.WayPinPacks:IsPackPinId(pinID) then
        local packId = ns.WayPinPacks:ParseDisplayId(pinID)
        selectedKind = "pack"
        selectedID = packId
        highlightPackPinId = pinID
    else
        selectedKind = "pin"
        selectedID = pinID
        highlightPackPinId = nil
    end
    mapFilter = "all"
    if mapDropdown then
        mapDropdown:SetSelected("all")
    end
    ns.UI.RefreshWayPinsTab()
end

---@return string|nil packId
function ns.UI.GetSelectedPackId()
    if selectedKind == "pack" then
        return selectedID
    end
    return nil
end

function ns.UI.SelectWayPinPack(packId)
    selectedKind = "pack"
    selectedID = packId
    highlightPackPinId = nil
    mapFilter = "all"
    if mapDropdown then
        mapDropdown:SetSelected("all")
    end
    ns.UI.RefreshWayPinsTab()
end

local function CreateBubble(parent, height)
    return OneWoW_GUI:CreateFrame(parent, {
        height = height,
        backdrop = C.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
end

local function CreateFilterDropdown(parent, labelPrefix, width, height, menuHeight)
    local dropdown, textFS = OneWoW_GUI:CreateDropdown(parent, {
        width = width,
        height = height,
    })
    dropdown._options = {}
    dropdown._value = nil
    dropdown._displayText = ""
    local prefix = labelPrefix or ""

    local function RefreshText()
        if prefix ~= "" then
            textFS:SetText(prefix .. ": " .. dropdown._displayText)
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

    function dropdown:ClosePopup()
        if self._menu and self._menu:IsShown() then
            self._menu:Hide()
        end
    end

    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        menuHeight = menuHeight,
        buildItems = function()
            local items = {}
            for _, opt in ipairs(dropdown._options) do
                tinsert(items, {
                    value = opt.value,
                    text = opt.text,
                    rightText = opt.rightText,
                })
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

function ns.UI.CreateWayPinsTab(parent)
    local panels = OneWoW_GUI:CreateSplitPanel(parent)

    local controlPanel = CreateBubble(parent)
    controlPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    controlPanel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)

    panels.listPanel:ClearAllPoints()
    panels.listPanel:SetPoint("TOPLEFT", controlPanel, "BOTTOMLEFT", 0, -6)
    panels.listPanel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 28)
    panels.detailPanel:ClearAllPoints()
    panels.detailPanel:SetPoint("TOPLEFT", panels.listPanel, "TOPRIGHT", 10, 0)
    panels.detailPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 28)

    local addHereBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_ADD_HERE"],
        height = 25,
        onClick = function()
            ns.WayPinsMap:AddHere(ns.UI.GetSelectedPackId())
        end,
    })
    addHereBtn:SetPoint("LEFT", controlPanel, "LEFT", 8, 0)

    local findBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_FIND_LOCATION"],
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinFindDialog(ns.UI.GetSelectedPackId())
        end,
    })
    findBtn:SetPoint("LEFT", addHereBtn, "RIGHT", 8, 0)

    local importBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_IMPORT"],
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinPackImport()
        end,
    })
    importBtn:SetPoint("LEFT", findBtn, "RIGHT", 8, 0)

    local newPackBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_PACK_NEW"],
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinPackCreate()
        end,
    })
    newPackBtn:SetPoint("LEFT", importBtn, "RIGHT", 8, 0)

    local mapDD = CreateFilterDropdown(controlPanel, ZONE, 140, 25)
    mapDD:SetPoint("LEFT", newPackBtn, "RIGHT", 8, 0)
    mapDropdown = mapDD
    mapDD:SetOptions({
        { text = L["WAYPINS_FILTER_CURRENT"], value = "current" },
        { text = ALL, value = "all" },
    })
    mapDD:SetSelected(mapFilter)
    mapDD.onSelect = function(value)
        mapFilter = value
        ns.UI.RefreshWayPinsTab()
    end

    local storeDD = CreateFilterDropdown(controlPanel, L["LABEL_STORAGE"], 130, 25)
    storeDD:SetPoint("LEFT", mapDD, "RIGHT", 8, 0)
    storeDD:SetOptions({
        { text = ALL, value = "All" },
        { text = L["UI_STORAGE_ACCOUNT"], value = "account" },
        { text = CHARACTER, value = "character" },
    })
    storeDD:SetSelected(storageFilter)
    storeDD.onSelect = function(value)
        storageFilter = value
        ns.UI.RefreshWayPinsTab()
    end

    local settingsBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = SETTINGS,
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinSettings()
        end,
    })
    settingsBtn:SetPoint("RIGHT", controlPanel, "RIGHT", -8, 0)
    OneWoW_GUI:WatchFitToChildren(controlPanel, 10)

    local searchBox = OneWoW_GUI:CreateEditBox(controlPanel, {
        placeholderText = SEARCH,
        width = 160,
    })
    searchBox:SetPoint("RIGHT", settingsBtn, "LEFT", -8, 0)
    searchBox:HookScript("OnTextChanged", function(myself)
        searchFilter = myself:GetSearchText():lower()
        ns.UI.RefreshWayPinsTab()
    end)

    panels.listTitle:SetText(L["WAYPINS_LIST_TITLE"])
    scrollChild = panels.listScrollChild

    showDisabledCb = OneWoW_GUI:CreateCheckbox(panels.listPanel, {
        label = L["WAYPINS_SHOW_DISABLED_PACKS"],
        checked = ShowDisabledPacks(),
        wrap = true,
        labelMaxWidth = 220,
        onClick = function(myself)
            ns.db.global.waypinShowDisabledPacks = myself:GetChecked() and true or false
            ns.UI.RefreshWayPinsTab()
        end,
    })
    showDisabledCb:SetPoint("TOPLEFT", panels.listPanel, "TOPLEFT", 6, -28)
    local listContainer = panels.listScrollFrame:GetParent()
    listContainer:ClearAllPoints()
    listContainer:SetPoint("TOPLEFT", panels.listPanel, "TOPLEFT", 8, -56)
    listContainer:SetPoint("BOTTOMRIGHT", panels.listPanel, "BOTTOMRIGHT", -8, 8)

    local leftStatusBar = CreateBubble(parent, 28)
    leftStatusBar:SetPoint("TOPLEFT", panels.listPanel, "BOTTOMLEFT", 0, -4)
    leftStatusBar:SetPoint("TOPRIGHT", panels.listPanel, "BOTTOMRIGHT", 0, -4)
    leftStatusText = OneWoW_GUI:CreateFS(leftStatusBar, 11)
    leftStatusText:SetPoint("LEFT", 8, 0)
    leftStatusText:SetJustifyH("LEFT")
    leftStatusText:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(leftStatusText, "text", "TEXT_SECONDARY")
    leftStatusText:SetPoint("RIGHT", leftStatusBar, "RIGHT", -8, 0)

    panels.detailTitle:SetText(L["WAYPINS_DETAIL_TITLE"])

    emptyMessage = OneWoW_GUI:CreateFS(panels.detailPanel, 12)
    emptyMessage:SetPoint("CENTER")
    emptyMessage:SetJustifyH("CENTER")
    emptyMessage:SetWordWrap(true)
    emptyMessage:SetText(L["WAYPINS_SELECT"])
    OneWoW_GUI:BindThemeColor(emptyMessage, "text", "TEXT_MUTED")

    listEmptyMessage = OneWoW_GUI:CreateFS(panels.listScrollFrame, 12)
    listEmptyMessage:SetPoint("CENTER")
    listEmptyMessage:SetJustifyH("CENTER")
    listEmptyMessage:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(listEmptyMessage, "text", "TEXT_MUTED")
    listEmptyMessage:Hide()

    local detail = ns.Constants.Detail
    local header = CreateBubble(panels.detailPanel, detail.HEADER_HEIGHT)
    header:SetPoint("TOPLEFT", panels.detailPanel, "TOPLEFT", detail.PANEL_INSET, -detail.PANEL_INSET)
    header:SetPoint("TOPRIGHT", panels.detailPanel, "TOPRIGHT", -detail.PANEL_INSET, -detail.PANEL_INSET)
    detailWidgets.header = header

    local preview = OneWoW_GUI:CreateChromeButton(header, {
        width = 40,
        height = 40,
        chrome = false,
    })
    preview:SetPoint("LEFT", 10, 8)
    preview:EnableMouse(false)
    Visual.Attach(preview)
    detailWidgets.preview = preview

    local title = OneWoW_GUI:CreateFS(header, 14)
    title:SetPoint("LEFT", preview, "RIGHT", 10, 8)
    title:SetPoint("RIGHT", header, "RIGHT", -10, 8)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(title, "text", "TEXT_PRIMARY")
    detailWidgets.title = title

    local goBtn = OneWoW_GUI:CreateFitTextButton(header, {
        text = L["WAYPINS_GO"],
        height = 24,
        onClick = function()
            if selectedID then
                ns.WayPins:Track(selectedID)
            end
        end,
    })
    goBtn:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", -10, 8)
    detailWidgets.goBtn = goBtn

    local showMapBtn = OneWoW_GUI:CreateFitTextButton(header, {
        text = SHOW_MAP,
        height = 24,
        onClick = function()
            local pin = selectedID and ns.WayPins:GetPin(selectedID)
            if pin then
                ns.WayPinsMap:ShowOnMap(pin)
            end
        end,
    })
    showMapBtn:SetPoint("RIGHT", goBtn, "LEFT", -6, 0)
    showMapBtn:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        GameTooltip:SetText(SHOW_MAP, 1, 1, 1)
        GameTooltip:AddLine(L["WAYPINS_SHOW_ON_MAP_TT"], OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
        GameTooltip:Show()
    end)
    showMapBtn:HookScript("OnLeave", GameTooltip_Hide)
    detailWidgets.showMapBtn = showMapBtn

    local editBtn = OneWoW_GUI:CreateFitTextButton(header, {
        text = EDIT,
        height = 24,
        onClick = function()
            local pin = selectedID and ns.WayPins:GetPin(selectedID)
            if pin then
                ns.UI.OpenWayPinDialog(pin)
            end
        end,
    })
    editBtn:SetPoint("RIGHT", showMapBtn, "LEFT", -6, 0)
    detailWidgets.editBtn = editBtn

    local delBtn = OneWoW_GUI:CreateFitTextButton(header, {
        text = DELETE,
        height = 24,
        onClick = function()
            local pin = selectedID and ns.WayPins:GetPin(selectedID)
            if pin then
                ns.WayPinsMap:ConfirmDelete(pin)
            end
        end,
    })
    delBtn:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 10, 8)
    detailWidgets.delBtn = delBtn

    local sendBtn = OneWoW_GUI:CreateFitTextButton(header, {
        text = L["WAYPINS_SEND_TO_PACK"],
        height = 24,
        onClick = function()
            if selectedKind == "pin" and selectedID then
                ns.UI.OpenWayPinSendToPack(selectedID)
            end
        end,
    })
    sendBtn:SetPoint("LEFT", delBtn, "RIGHT", 6, 0)
    detailWidgets.sendBtn = sendBtn

    local packHost = OneWoW_GUI:CreateLayoutFrame(panels.detailPanel)
    packHost:SetAllPoints(panels.detailPanel)
    packHost:SetFrameLevel(panels.detailPanel:GetFrameLevel() + 8)
    packHost:EnableMouse(true)
    packHost:Hide()
    detailWidgets.packHost = packHost

    local infoBar = CreateBubble(panels.detailPanel, 72)
    infoBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -8)
    infoBar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -8)
    detailWidgets.infoBar = infoBar

    local zone = OneWoW_GUI:CreateFS(infoBar, 12)
    zone:SetPoint("TOPLEFT", 12, -10)
    zone:SetPoint("RIGHT", -12, 0)
    zone:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(zone, "text", "TEXT_PRIMARY")
    detailWidgets.zone = zone

    local coords = OneWoW_GUI:CreateFS(infoBar, 11)
    coords:SetPoint("TOPLEFT", zone, "BOTTOMLEFT", 0, -6)
    OneWoW_GUI:BindThemeColor(coords, "text", "TEXT_SECONDARY")
    detailWidgets.coords = coords

    local storageFS = OneWoW_GUI:CreateFS(infoBar, 11)
    storageFS:SetPoint("TOPLEFT", coords, "BOTTOMLEFT", 0, -4)
    OneWoW_GUI:BindThemeColor(storageFS, "text", "TEXT_MUTED")
    detailWidgets.storage = storageFS

    local desc = OneWoW_GUI:CreateFS(infoBar, 11)
    desc:SetPoint("TOPLEFT", storageFS, "BOTTOMLEFT", 0, -4)
    desc:SetPoint("RIGHT", -12, 0)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(desc, "text", "TEXT_SECONDARY")
    detailWidgets.desc = desc

    parent:HookScript("OnShow", function()
        ns.UI.RefreshWayPinsTab()
    end)

    ns.UI.RefreshWayPinsTab()
end
