local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local Location = OneWoW.Location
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
local searchBox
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

local function PackTitleMatches(pack)
    if searchFilter == "" then
        return true
    end
    local expName = ns.WayPinPacks:ExpansionLabel(pack)
    local hay = (pack.name or "") .. " " .. (expName or "")
    return hay:lower():find(searchFilter, 1, true) ~= nil
end

local function PackPinMatches(pin)
    local hay = (pin.title or "") .. " " .. (pin.note or "")
    return hay:lower():find(searchFilter, 1, true) ~= nil
end

local function PackMatchesSearch(pack)
    if PackTitleMatches(pack) then return true end
    local mapID = not pack.shipped and mapFilter == "current" and tonumber(Location.GetPlayerMapID())
    for _, pin in ipairs(pack.pins) do
        if (not mapID or tonumber(pin.mapID) == mapID) and PackPinMatches(pin) then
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
        local pinFilter = not PackTitleMatches(pack) and PackPinMatches or nil
        ns.UI.ShowWayPinPackPane(detailWidgets.packHost, selectedID, mapFilter, highlightPackPinId, pinFilter)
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
    detailWidgets.infoBar:SetHeight(math.max(ns.Constants.Detail.BODY_HEIGHT, 72 + extra))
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
    local selectedVisible = false
    for i, entry in ipairs(list) do
        if entry.kind == selectedKind and (entry.pack or entry.pin).id == selectedID then
            selectedVisible = true
        end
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
    if searchFilter ~= "" and not selectedVisible then
        HideDetail()
    else
        PaintDetail()
    end
end

local function ShowSelection()
    mapFilter = "all"
    if mapDropdown then
        mapDropdown:SetSelected("all")
    end
    if searchFilter ~= "" then
        searchBox:SetText("")
        searchBox:RestorePlaceholder()
    else
        ns.UI.RefreshWayPinsTab()
    end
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
    ShowSelection()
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
    ShowSelection()
end

function ns.UI.CreateWayPinsTab(parent)
    local controlPanel = ns.UI.CreateNotesControlPanel(parent)

    local addHereBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_ADD_HERE"],
        height = 25,
        onClick = function()
            ns.WayPinsMap:AddHere(ns.UI.GetSelectedPackId())
        end,
    })

    local findBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_FIND_LOCATION"],
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinFindDialog(ns.UI.GetSelectedPackId())
        end,
    })

    local importBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_IMPORT"],
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinPackImport()
        end,
    })

    local newPackBtn = OneWoW_GUI:CreateFitTextButton(controlPanel, {
        text = L["WAYPINS_PACK_NEW"],
        height = 25,
        onClick = function()
            ns.UI.OpenWayPinPackCreate()
        end,
    })

    local mapDD = ns.UI.CreateThemedDropdown(controlPanel, ZONE, 140, 25)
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

    local storeDD = ns.UI.CreateThemedDropdown(controlPanel, L["LABEL_STORAGE"], 130, 25)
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

    showDisabledCb = OneWoW_GUI:CreateCheckbox(controlPanel, {
        label = L["WAYPINS_SHOW_DISABLED_PACKS"],
        tooltipTitle = L["WAYPINS_SHOW_DISABLED_PACKS"],
        labelSide = "left",
        checked = ShowDisabledPacks(),
        onClick = function(myself)
            ns.db.global.waypinShowDisabledPacks = myself:GetChecked() and true or false
            ns.UI.RefreshWayPinsTab()
        end,
    })

    local shell = ns.UI.CreateNotesListShell(controlPanel, {
        actions = { addHereBtn, findBtn, importBtn, newPackBtn },
        filters = { mapDD, storeDD },
        toggle = showDisabledCb,
        settings = settingsBtn,
        listTitle = L["WAYPINS_LIST_TITLE"],
        emptyText = L["WAYPINS_SELECT"],
        onSearch = function(text)
            searchFilter = (text or ""):lower()
            ns.UI.RefreshWayPinsTab()
        end,
    })
    searchBox = shell.searchBox
    scrollChild = shell.scrollChild
    leftStatusText = shell.leftStatusText
    emptyMessage = shell.emptyMessage

    listEmptyMessage = OneWoW_GUI:CreateFS(shell.listScroll.scrollFrame, 12)
    listEmptyMessage:SetPoint("CENTER")
    listEmptyMessage:SetJustifyH("CENTER")
    listEmptyMessage:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(listEmptyMessage, "text", "TEXT_MUTED")
    listEmptyMessage:Hide()

    local detailPanel = shell.detailPanel
    local detail = ns.Constants.Detail
    local header = ns.UI.CreateDetailHeader(detailPanel)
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

    local packHost = OneWoW_GUI:CreateLayoutFrame(detailPanel)
    packHost:SetAllPoints(detailPanel)
    packHost:SetFrameLevel(detailPanel:GetFrameLevel() + 8)
    packHost:EnableMouse(true)
    packHost:Hide()
    detailWidgets.packHost = packHost

    local infoBar = ns.UI.CreateThemedBar(nil, detailPanel)
    infoBar:SetHeight(detail.BODY_HEIGHT)
    infoBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -detail.SECTION_GAP)
    infoBar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -detail.SECTION_GAP)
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
