local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local Location = OneWoW.Location
local PinSupport = ns.PinSupport
local Visual = ns.WayPinsVisual

local ipairs, tinsert = ipairs, tinsert
local IsControlKeyDown = IsControlKeyDown

-- ============================================================================
-- WayPinsCompanion
-- ============================================================================
-- One list per map. Docking changes only the anchor; the list always owns
-- its controls, geometry and color, even when a zone note is hidden.
-- ============================================================================

local Companion = {}
ns.WayPinsCompanion = Companion

local C = OneWoW_GUI.Constants
local MIN_WIDTH, DOCK_GAP = 220, 4

local SYMBOLS = C.MEDIA_BASE .. "Icons\\pngs\\symbols\\"
local ADD_ICON = SYMBOLS .. "add.png"
local MIN_ICON = SYMBOLS .. "window-min.png"
local MAX_ICON = SYMBOLS .. "window-max.png"

local function TintAddButton(btn)
    OneWoW_GUI:BindThemeColor(btn:GetNormalTexture(), "vertex", "ACCENT_PRIMARY")
    OneWoW_GUI:BindThemeColor(btn:GetPushedTexture(), "vertex", "ACCENT_PRIMARY")
    OneWoW_GUI:BindThemeColor(btn:GetHighlightTexture(), "vertex", "ACCENT_PRIMARY")
end

local function PaintMinimizeButton(btn, hot)
    btn._hover:SetShown(hot)
    OneWoW_GUI:BindThemeColor(btn._icon, "vertex", hot and "TEXT_PRIMARY" or "TEXT_MUTED")
end

local frame, dockedTo
local pausedForMap = false
local listDismissUntil = {}
local rows = {}

local function DialogColorConfig()
    local db = ns.db.global
    if db.waypinDialogColor == "custom" then
        return ns.Config:GetResolvedColorConfig(db.waypinDialogColorKey)
    end
    if db.waypinDialogColor == "zone" then
        for _, entry in ipairs(ns.Zones:FindMatchingNotes(GetZoneText(), GetSubZoneText())) do
            local key = entry.data.pinColor
            if key and key ~= "" and key ~= "sync" then
                return ns.Config:GetResolvedColorConfig(key)
            end
        end
    end
end

local function PaintWindow()
    local cfg = DialogColorConfig()
    local alpha = ns.db.global.waypinWindow.opacity
    local bg = cfg and cfg.background or { OneWoW_GUI:GetThemeColor("BG_PRIMARY") }
    local border = cfg and cfg.border or { OneWoW_GUI:GetThemeColor("BORDER_DEFAULT") }
    local title = cfg and cfg.titleBar or { OneWoW_GUI:GetThemeColor("TITLEBAR_BG") }
    PinSupport.ApplyOpacityBackdrop(frame, bg, alpha, border)
    PinSupport.ApplyOpacityBackdrop(frame.hoverPanel, cfg and cfg.listItem or bg, alpha, border)
    frame.titleBar:SetBackdropColor(title[1], title[2], title[3], alpha)
    if cfg then
        frame.titleBar._titleText:SetTextColor(border[1], border[2], border[3], 1)
    else
        OneWoW_GUI:BindThemeColor(frame.titleBar._titleText, "text", "ACCENT_PRIMARY")
    end
    TintAddButton(frame.addBtn)
    PaintMinimizeButton(frame.minimizeBtn, frame.minimizeBtn:IsVisible() and frame.minimizeBtn:IsMouseOver())
end

--- Repaint without disturbing a live drag, dock, or scroll position.
function Companion:ApplyTheme()
    if frame then PaintWindow() end
end

local function SavePosition(resized)
    local settings = ns.db.global.waypinWindow
    local pos = settings.position
    local width, height = pos.width, pos.height
    OneWoW_GUI:SaveWindowPosition(frame, pos)
    if not resized then pos.width = width end
    if settings.collapsed then pos.height = height end
end

local function BuildControls()
    local settings = ns.db.global.waypinWindow
    local panel = OneWoW_GUI:CreatePinControls(frame, {
        titleBar = frame.titleBar, resizeGrip = frame.resizeBtn, scrollFrames = { frame.scroll },
        getSettings = function() return settings end,
        isCollapsed = function() return settings.collapsed end,
        onOpacity = PaintWindow,
    })
    frame.hoverPanel = panel
    panel:Watch(frame.addBtn)
    panel:Watch(frame.editBtn)
    panel:Watch(frame.minimizeBtn)
    panel:Watch(frame.child)
    frame.dockCB = panel:AddCheckbox({
        label = L["WAYPINS_DOCK_NOTE"], checked = settings.dock,
        onClick = function(cb)
            if not cb:GetChecked() and dockedTo then
                OneWoW_GUI:AnchorWindowToScreen(frame)
                SavePosition()
            end
            settings.dock = cb:GetChecked()
            Companion:Sync()
        end,
    })
    frame.showNoteCB = panel:AddCheckbox({
        label = L["WAYPINS_SHOW_NOTE"],
        tooltipTitle = L["SETTINGS_ZONE_PINNED_WINDOW"],
        tooltipText = L["SETTINGS_ZONE_PINNED_WINDOW_DESC"],
    })
    ns.Zones:BindWindowCheck(frame.showNoteCB)
end

local function ApplyCollapseState(settings)
    local _, screenHeight = OneWoW_GUI:GetWindowScreenSize(frame)
    local minH = settings.collapsed and PinSupport.CollapsedPinHeight(frame) or 120
    PinSupport.SetPinResizeBounds(frame, MIN_WIDTH, minH)
    frame:SetHeight(settings.collapsed and minH or math.min(screenHeight, settings.position.height))
    frame.scroll:SetShown(not settings.collapsed)
    frame.minimizeBtn._icon:SetTexture(settings.collapsed and MAX_ICON or MIN_ICON)
    frame.hoverPanel:ApplyLocks()
end

local function EnsureFrame()
    if frame then return end
    local settings = ns.db.global.waypinWindow
    frame = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_WayPinsCompanion",
        width = settings.position.width, height = settings.position.height,
        backdrop = C.BACKDROP_SOFT, shadow = true,
    })
    frame:Hide()
    local titleBar = OneWoW_GUI:CreateTitleBar(frame, {
        title = L["TAB_WAYPINS"], showBrand = true,
        onClose = function()
            local mapID = Location.GetPlayerMapID()
            if mapID then listDismissUntil[mapID] = GetTime() + 1800 end
            Companion:Sync()
        end,
    })
    frame.titleBar = titleBar
    local function AddMenu(myself, button)
        if button == "RightButton" then ns.WayPinsMap:ShowAddMenu(myself) end
    end
    frame:SetScript("OnMouseUp", AddMenu)
    titleBar:SetScript("OnMouseUp", AddMenu)
    local function ToggleCollapsed()
        settings.collapsed = not settings.collapsed
        ApplyCollapseState(settings)
        if not settings.collapsed then Companion:RefreshRows() end
    end
    local minimizeBtn = OneWoW_GUI:CreateChromeButton(titleBar, {
        chrome = false,
        clicks = { "LeftButtonUp" },
        onEnter = function(myself)
            PaintMinimizeButton(myself, true)
            if not settings.collapsed then
                PinSupport.ShowTooltip(myself, "ANCHOR_BOTTOM", MINIMIZE)
            end
        end,
        onLeave = function(myself)
            PaintMinimizeButton(myself, false)
            PinSupport.HideTooltip()
        end,
        onClick = ToggleCollapsed,
    })
    minimizeBtn:SetFrameLevel(titleBar:GetFrameLevel() + 5)
    minimizeBtn._titleBarIcon = true
    minimizeBtn._hover = OneWoW_GUI:PaintStandardBox(minimizeBtn, "BTN_NORMAL", 1, "BACKGROUND", -5)
    minimizeBtn._icon = minimizeBtn:CreateTexture(nil, "ARTWORK")
    minimizeBtn._icon:SetPoint("CENTER")
    PaintMinimizeButton(minimizeBtn, false)
    minimizeBtn:SetPoint("RIGHT", titleBar._closeBtn, "LEFT", -2, 0)
    frame.minimizeBtn = minimizeBtn

    local function ShowAddMenu(anchor)
        ns.WayPinsMap:ShowAddMenu(anchor)
    end
    local addBtn = OneWoW_GUI:CreateIconButton(titleBar, {
        iconTexture = ADD_ICON,
        size = 18,
        tint = true,
        tooltipTitle = L["WAYPINS_ADD_PIN"],
        tooltipText = L["WAYPINS_COMPANION_ADD_TT"],
        onClick = ShowAddMenu,
    })
    addBtn:SetPoint("RIGHT", minimizeBtn, "LEFT", -2, 0)
    frame.addBtn = addBtn
    titleBar:RegisterAction(L["WAYPINS_ADD_PIN"], ShowAddMenu, addBtn)
    PinSupport.CreateEditButton(frame, function() ns.WayPinsMap:OpenPinTab() end)
    PinSupport.BindPinDrag(frame, {
        state = settings,
        toggle = ToggleCollapsed,
        onStart = function()
            dockedTo = nil
            settings.dock = false
            frame.dockCB:SetChecked(false)
        end,
        onStop = function()
            SavePosition()
            Companion:Sync()
        end,
    })

    local scroll, child = OneWoW_GUI:CreateScrollFrame(frame, {})
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 7, -4)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -8, 8)
    frame.scroll = scroll
    frame.child = child
    child:EnableMouse(true)
    child:SetScript("OnMouseUp", AddMenu)
    local function EndResize()
        if dockedTo then
            settings.position.width, settings.position.height = frame:GetSize()
        else
            SavePosition(true)
        end
        Companion:Sync()
    end
    frame.resizeBtn = OneWoW_GUI:CreateResizeGrip(frame, {
        onMouseUp = EndResize,
    })
    BuildControls()
    OneWoW_GUI:RegisterFontRoot(frame, function()
        frame.titleBar:Relayout()
        Companion:Sync()
    end)
end

local function CreateRow(parent)
    local row = CreateFrame("Button", nil, parent)
    row:EnableMouse(true)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local preview = CreateFrame("Button", nil, row)
    preview:SetPoint("LEFT", 2, 0)
    preview:EnableMouse(false)
    row.preview = preview

    local label = OneWoW_GUI:CreateFS(row, 12)
    label:SetPoint("LEFT", preview, "RIGHT", 6, 0)
    label:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    row.label = label

    row:SetScript("OnEnter", function(myself)
        OneWoW_GUI:BindThemeColor(myself.label, "text", "ACCENT_HIGHLIGHT")
        local pin = myself.pinData
        if pin then
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            ns.WayPinsTooltip.Fill(GameTooltip, pin, L["WAYPINS_COMPANION_TT"])
            GameTooltip:Show()
        end
    end)
    row:SetScript("OnLeave", function(myself)
        Companion:PaintRow(myself)
        GameTooltip:Hide()
    end)
    frame.hoverPanel:Watch(row)
    row:SetScript("OnClick", function(myself, button)
        local pin = myself.pinData
        if not pin then return end
        if button == "RightButton" then
            ns.WayPinsMap:ShowListMenu(myself, pin)
            return
        end
        if IsControlKeyDown() then
            ns.WayPinsMap:OpenPinTab(pin.id)
            return
        end
        ns.WayPins:Track(pin.id)
    end)

    return row
end

function Companion:PaintRow(row)
    if not row.pinData then return end
    local tracked = ns.WayPinsMap:GetLivePinID() == row.pinData.id
    if tracked then
        OneWoW_GUI:BindThemeColor(row.label, "text", "ACCENT_HIGHLIGHT")
    else
        OneWoW_GUI:BindThemeColor(row.label, "text", "TEXT_PRIMARY")
    end
    Visual.Apply(row.preview, row.pinData, { size = 18, tracked = tracked, animate = false })
end

--- Refresh displayed pin rows without re-anchoring the window.
---@param pins? table
function Companion:RefreshRows(pins)
    if not frame or not frame:IsShown() or ns.db.global.waypinWindow.collapsed then return end
    pins = pins or ns.WayPins:GetForMap(Location.GetPlayerMapID(), "list")
    local y = 0
    for i, pin in ipairs(pins) do
        local row = rows[i] or CreateRow(frame.child)
        rows[i] = row
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame.child, "TOPLEFT", 0, -y)
        row:SetPoint("TOPRIGHT", frame.child, "TOPRIGHT", 0, -y)
        row.pinData = pin
        row.label:SetText(pin.title or L["WAYPINS_UNTITLED"])
        local height = math.max(26, row.label:GetStringHeight() + 8)
        row:SetHeight(height)
        self:PaintRow(row)
        row:Show()
        y = y + height
    end
    for i = #pins + 1, #rows do
        rows[i].pinData = nil
        rows[i]:Hide()
    end
    frame.child:SetHeight(math.max(y, 1))
end

--- Hide both map overlays without losing zone changes while the map is open.
function Companion:PauseForMap()
    pausedForMap = true
    ns.ZonePins:SetMapPaused(true)
    self:Sync()
end

function Companion:ResumeAfterMap()
    pausedForMap = false
    ns.ZonePins:SetMapPaused(false)
    self:Sync()
end

---@param strata string
function Companion:ApplyOverlayStrata(strata)
    if frame then frame:SetFrameStrata(strata) end
end

local function ListPins()
    if pausedForMap or not Visual.Enabled() or not Visual.ShowZoneList() or Visual.HideListHere() then return end
    local mapID = Location.GetPlayerMapID()
    if not mapID or GetTime() < (listDismissUntil[mapID] or 0) then return end
    local pins = ns.WayPins:GetForMap(mapID, "list")
    if pins[1] then return pins end
end

local function DockTarget()
    local hasPinned = false
    for _, entry in ipairs(ns.Zones:FindMatchingNotes(GetZoneText(), GetSubZoneText())) do
        if entry.data.pinEnabled then
            hasPinned = true
            local pin = ns.zonePins[entry.id]
            if pin and pin:IsShown() then return pin, true end
        end
    end
    return nil, hasPinned
end

-- Compare the free space in the list's units, not the clamped list's position.
-- Only the list changes anchors; the note stays under the pointer.
local function PositionBeside(target)
    local left, right = target:GetLeft(), target:GetRight()
    local current, relativeTo = frame:GetPoint()
    local sw = OneWoW_GUI:GetWindowScreenSize(frame)
    local leftSpace, rightSpace = 0, sw
    if not OneWoW.Restriction.IsSecretValue(left) and not OneWoW.Restriction.IsSecretValue(right) and left and right then
        local ratio = target:GetEffectiveScale() / frame:GetEffectiveScale()
        leftSpace, rightSpace = left * ratio, sw - right * ratio
    elseif relativeTo == target then
        return
    end
    local useLeft = leftSpace > rightSpace
    local point = useLeft and "TOPRIGHT" or "TOPLEFT"
    local available = math.max(leftSpace, rightSpace) - DOCK_GAP
    local width = math.min(sw, ns.db.global.waypinWindow.position.width, math.max(MIN_WIDTH, available))
    if frame:GetWidth() ~= width then frame:SetWidth(width) end
    if current == point and relativeTo == target then return end
    frame:ClearAllPoints()
    frame:SetPoint(point, target, useLeft and "TOPLEFT" or "TOPRIGHT", useLeft and -DOCK_GAP or DOCK_GAP, 0)
end

local function FollowMovingNote()
    if not dockedTo or not OneWoW_GUI:IsWindowDragging(dockedTo) then
        frame:SetScript("OnUpdate", nil)
        return
    end
    PositionBeside(dockedTo)
end

--- Follow only the active dock target, without rebuilding the list while it moves.
---@param pin Frame
function Companion:OnNoteDragStart(pin)
    if pin == dockedTo then
        frame.hoverPanel:Hide()
        frame:SetScript("OnUpdate", FollowMovingNote)
    end
end

local function LayoutDock()
    local settings = ns.db.global.waypinWindow
    local target, hasPinned = DockTarget()
    if not settings.dock then target = nil end
    if target and OneWoW_GUI:IsWindowDragging(target) then return false end
    frame:SetScript("OnUpdate", nil)
    PinSupport.ApplyPinScale(frame)
    ApplyCollapseState(settings)
    if target then
        PositionBeside(target)
    else
        local pos = settings.position
        local sw = OneWoW_GUI:GetWindowScreenSize(frame)
        frame:SetWidth(math.min(sw, pos.width))
        if dockedTo or not frame:IsShown() then
            OneWoW_GUI:RestoreWindowAnchor(frame, pos)
            OneWoW_GUI:AnchorWindowToScreen(frame)
        end
    end
    dockedTo = target
    frame.showNoteCB:SetShown(hasPinned)
    if frame.hoverPanel:IsShown() then
        frame.hoverPanel:Relayout()
        frame.hoverPanel:CheckLeave()
    end
    return true
end

--- Editing a zone note can move the list, never open or close it.
function Companion:SyncDock()
    if frame and frame:IsShown() and not OneWoW_GUI:IsWindowDragging(frame) then
        LayoutDock()
    end
end

function Companion:Sync()
    if frame and OneWoW_GUI:IsWindowDragging(frame) and not pausedForMap then return end
    local pins = ListPins()
    if not pins then
        if frame then
            frame:SetScript("OnUpdate", nil)
            frame:Hide()
        end
        dockedTo = nil
        return
    end
    EnsureFrame()
    if not LayoutDock() then return end
    PinSupport.ApplyOverlayStrata(frame)
    PaintWindow()
    frame:Show()
    self:RefreshRows(pins)
end
