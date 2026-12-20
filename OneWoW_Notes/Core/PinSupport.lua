local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local PinSupport = {}
ns.PinSupport = PinSupport

local pinTooltip = CreateFrame("GameTooltip", "OneWoW_NotesPinTooltip", UIParent, "GameTooltipTemplate")

local deferredPins = {}
local deferredGeometrySaves = {}
local worldMapHooked = false

function PinSupport.IsLayoutBlocked()
    return OneWoW.Restriction.IsProtectedActionBlocked()
end

function PinSupport.ShowTooltip(owner, anchor, title, body)
    pinTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
    pinTooltip:ClearLines()
    local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
    pinTooltip:SetText(title, r, g, b)
    if body then
        local br, bg, bb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        pinTooltip:AddLine(body, br, bg, bb, true)
    end
    pinTooltip:Show()
end

function PinSupport.HideTooltip()
    pinTooltip:Hide()
end

PinSupport.SCALE_MIN     = 50
PinSupport.SCALE_MAX     = 200
PinSupport.SCALE_STEP    = 5
PinSupport.SCALE_DEFAULT = 100

--- Clamp a pinned-window scale percent to the supported range.
---@param percent number|nil
---@return number
function PinSupport.ClampScalePercent(percent)
    local n = tonumber(percent)
    if not n then n = PinSupport.SCALE_DEFAULT end
    if n < PinSupport.SCALE_MIN then return PinSupport.SCALE_MIN end
    if n > PinSupport.SCALE_MAX then return PinSupport.SCALE_MAX end
    return n
end

--- Apply resize max from screen size in the pin's local units.
---@param frame Frame
---@param minW number
---@param minH number
function PinSupport.SetPinResizeBounds(frame, minW, minH)
    local sw, sh = OneWoW_GUI:GetWindowScreenSize(frame)
    frame:SetResizeBounds(math.min(minW, sw), math.min(minH, sh), sw, sh)
end

--- Apply the saved global scale to one pin.
---@param frame Frame
function PinSupport.ApplyPinScale(frame)
    if not OneWoW_GUI:IsWindowDragging(frame) then
        frame:SetScale(PinSupport.ClampScalePercent(ns.db.global.pinnedScale) / 100)
    end
end

--- Apply the saved global scale to every live note and zone pin.
function PinSupport.ApplyAllPinScales()
    if ns.notePins then
        for _, pin in pairs(ns.notePins) do
            PinSupport.ApplyPinScale(pin)
            pin:RefreshLayout()
        end
    end
    if ns.zonePins then
        for _, pin in pairs(ns.zonePins) do
            PinSupport.ApplyPinScale(pin)
            pin:RefreshLayout()
        end
    end
    ns.WayPinsCompanion:Sync()
end

--- Keep Edit available in the action menu when the title bar is hidden.
---@param pin Frame
---@param onEdit fun()
function PinSupport.CreateEditButton(pin, onEdit)
    local bar = pin.titleBar
    local button = OneWoW_GUI:CreateIconButton(bar, {
        iconTexture = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\edit.png",
        tint = true,
        tooltipTitle = EDIT,
        tooltipAnchor = "ANCHOR_BOTTOM",
        onClick = onEdit,
    })
    button._titleBarIcon = true
    button:SetPoint("RIGHT", pin.addBtn or pin.minimizeBtn or pin.closeBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
    bar:RegisterAction(EDIT, onEdit, button)
    pin.editBtn = button
end

--- Only a press and release on the same title bar count. A drag cancels
--- the press regardless of whether OnMouseUp or OnDragStop arrives first.
---@param pin Frame
---@param options {toggle:fun(), onStop:fun(pin:Frame), onStart?:(fun(pin:Frame)), state?:table}
function PinSupport.BindPinDrag(pin, options)
    local bar = pin.titleBar
    local state = options.state or pin
    bar:RegisterAction(function()
        return state.collapsed and CONTEXT_ACTION_LABEL_EXPAND or MINIMIZE
    end, options.toggle, pin.minimizeBtn)
    local pressed, lastClick
    local function CancelClick()
        pressed, lastClick = false, nil
    end
    OneWoW_GUI:BindWindowDrag(pin, {
        handles = { pin, bar },
        onStart = function()
            CancelClick()
            pin.hoverPanel:Hide()
            if options.onStart then options.onStart(pin) end
        end,
        onStop = options.onStop,
    })
    bar:HookScript("OnHide", CancelClick)
    bar:HookScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            pressed = true
        else
            CancelClick()
        end
    end)
    bar:HookScript("OnMouseUp", function(_, button)
        if button ~= "LeftButton" or not pressed then return end
        pressed = false
        local now = GetTime()
        if IsShiftKeyDown() or (lastClick and now - lastClick < 0.4) then
            lastClick = nil
            options.toggle()
        else
            lastClick = now
        end
    end)
end

function PinSupport.CachePinSize(pin)
    if PinSupport.IsLayoutBlocked() then return end
    pin._cachedWidth = pin:GetWidth()
    pin._cachedHeight = pin:GetHeight()
end

function PinSupport.GetPinWidth(pin, fallback)
    if PinSupport.IsLayoutBlocked() then
        return pin._cachedWidth or fallback or 300
    end
    local w = pin:GetWidth()
    pin._cachedWidth = w
    return w
end

function PinSupport.GetPinHeight(pin, fallback)
    if PinSupport.IsLayoutBlocked() then
        return pin._cachedHeight or fallback or 400
    end
    local h = pin:GetHeight()
    pin._cachedHeight = h
    return h
end

function PinSupport.GetFrameHeight(frame, fallback)
    if PinSupport.IsLayoutBlocked() then
        return fallback or 20
    end
    return frame:GetHeight()
end

function PinSupport.RegisterDeferredPin(pin)
    deferredPins[pin] = true
    PinSupport.EnsureWorldMapHook()
    -- Recover when the restriction lifts, not only on WorldMapFrame:OnHide.
    OneWoW.Restriction.RunWhenUnrestricted("protected", "OneWoW_Notes.PinSupport", PinSupport.FlushDeferred)
end

function PinSupport.DeferGeometrySave(pin, fn)
    deferredGeometrySaves[pin] = fn
    PinSupport.EnsureWorldMapHook()
    -- Recover when the restriction lifts, not only on WorldMapFrame:OnHide.
    OneWoW.Restriction.RunWhenUnrestricted("protected", "OneWoW_Notes.PinSupport", PinSupport.FlushDeferred)
end

--- Keep a pin's expanded size separate from its collapsed title strip.
---@param pin Frame
---@param positions table
---@param id string
function PinSupport.SaveGeometry(pin, positions, id)
    if PinSupport.IsLayoutBlocked() then
        PinSupport.DeferGeometrySave(pin, function() PinSupport.SaveGeometry(pin, positions, id) end)
        return
    end
    local pos = positions[id] or {}
    OneWoW_GUI:AnchorWindowToScreen(pin)
    OneWoW_GUI:SaveWindowPosition(pin, pos)
    pin._cachedWidth, pin._cachedHeight = pos.width, pos.height
    pos.collapsed = pin.collapsed
    pos.expandedWidth = pin.collapsed and pin._savedWidth or pos.width
    pos.expandedHeight = pin.collapsed and pin._savedHeight or pin._pinFullHeight or pos.height
    positions[id] = pos
end

--- Normalize old center/bottom anchors before hover or collapse changes height.
---@param pin Frame
---@param pos table|nil
function PinSupport.RestoreGeometry(pin, pos)
    if not pos then return end
    if pos.point then OneWoW_GUI:RestoreWindowAnchor(pin, pos) end
    pin.collapsed = pos.collapsed == true
    pin._savedWidth = pos.expandedWidth or pos.width or pin._cachedWidth
    pin._savedHeight = pos.expandedHeight or pos.height or pin._cachedHeight
    pin._cachedWidth = pin._savedWidth
    pin._cachedHeight = pin.collapsed and PinSupport.CollapsedPinHeight(pin) or pin._savedHeight
    if pin.collapsed then
        PinSupport.SetPinResizeBounds(pin, 200, pin._cachedHeight)
        pin:SetResizable(false)
    end
    pin:SetSize(pin._cachedWidth, pin._cachedHeight)
    OneWoW_GUI:AnchorWindowToScreen(pin)
end

function PinSupport.FlushDeferred()
    PinSupport.HideTooltip()

    for pin, fn in pairs(deferredGeometrySaves) do
        if pin and fn then
            fn()
        end
    end
    wipe(deferredGeometrySaves)

    for pin in pairs(deferredPins) do
        if pin and pin:IsShown() and pin.RefreshLayout then
            pin:RefreshLayout()
        end
    end
    wipe(deferredPins)
end

--- Collapsed pin height from the shared title bar, plus the existing bottom pad.
---@param pin Frame
---@return number
function PinSupport.CollapsedPinHeight(pin)
    local fallback = OneWoW_GUI.Constants.GUI.TITLEBAR_HEIGHT
    return PinSupport.GetFrameHeight(pin.titleBar, fallback) + 14
end

--- Reclaim the icon's space when a pooled task row returns to plain text.
---@param row Frame
---@param todo table
---@param context table
---@param width number
function PinSupport.LayoutTask(row, todo, context, width)
    local gap = OneWoW_GUI:GetSpacing("XS")
    local size = row._checkbox:GetMeasuredHeight()
    local canvas = OneWoW_GUI:ApplyIconDesign(row, todo.iconDesign, size, context)
    if canvas then
        canvas:ClearAllPoints()
        canvas:SetPoint("LEFT", row._checkbox, "RIGHT", gap, 0)
        width = width - size - gap
    end
    row._text:ClearAllPoints()
    row._text:SetPoint("TOPLEFT", canvas or row._checkbox, "TOPRIGHT", gap, 0)
    row._text:SetWidth(math.max(50, width - row._checkbox:GetMeasuredWidth()))
end

--- Scrollable note text uses the edit box itself as the multiline scroll child.
---@param parent Frame
---@param data table
---@param textColor table
---@return ScrollFrame scroll
---@return EditBox body
function PinSupport.CreateNoteBody(parent, data, textColor)
    local inset = OneWoW_GUI:GetSpacing("SM")
    local scroll, box = OneWoW_GUI:CreateScrollEditBox(parent, {
        readOnly = true, edge = 0,
        font = ns.Config:ResolveFontPath(data.fontFamily),
        fontSize = data.fontSize or 12, fontFlags = data.fontOutline or "",
        textColor = textColor,
        textInsets = { inset, inset + OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH, 0, 0 },
    })
    box:SetHyperlinksEnabled(true)
    box:SetText(data.content or "")
    box:SetScript("OnHyperlinkClick", function(_, linkData, link, button)
        if button == "LeftButton" then SetItemRef(linkData, link, button) end
    end)
    return scroll, box
end

--- Both text and tasks can overflow. Leave a readable text area when they share a pin.
---@param pin Frame
---@param tasksOnTop boolean
---@param hasContent boolean
---@param taskHeight number
function PinSupport.LayoutSections(pin, tasksOnTop, hasContent, taskHeight)
    local body, tasks = pin.contentFrame, pin.todoMainFrame
    body:ClearAllPoints()
    tasks:ClearAllPoints()
    body:SetShown(not not hasContent)
    tasks:SetShown(taskHeight > 0)
    if hasContent and taskHeight > 0 then
        local title = PinSupport.GetFrameHeight(pin.titleBar, OneWoW_GUI.Constants.GUI.TITLEBAR_HEIGHT)
        local available = PinSupport.GetPinHeight(pin, 400) - title - 25
        tasks:SetHeight(math.min(taskHeight, math.max(40, available - 40)))
        if tasksOnTop then
            tasks:SetPoint("TOPLEFT", pin.titleBar, "BOTTOMLEFT", 5, -5)
            tasks:SetPoint("TOPRIGHT", pin.titleBar, "BOTTOMRIGHT", -5, -5)
            body:SetPoint("TOPLEFT", tasks, "BOTTOMLEFT", 0, -5)
            body:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -5, 15)
        else
            tasks:SetPoint("BOTTOMLEFT", pin, "BOTTOMLEFT", 5, 15)
            tasks:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -5, 15)
            body:SetPoint("TOPLEFT", pin.titleBar, "BOTTOMLEFT", 5, -5)
            body:SetPoint("BOTTOMRIGHT", tasks, "TOPRIGHT", 0, -5)
        end
    elseif hasContent or taskHeight > 0 then
        local only = hasContent and body or tasks
        only:SetPoint("TOPLEFT", pin.titleBar, "BOTTOMLEFT", 5, -5)
        only:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -5, 15)
    end
end

--- Note preferences are per record. The old zone hideScrollBar key belonged to the pin list.
---@param pin Frame
---@param getNote fun():table
---@param onHover? fun(hovered:boolean)
---@return Frame panel
function PinSupport.CreateControls(pin, getNote, onHover)
    local panel = OneWoW_GUI:CreatePinControls(pin, {
        titleBar = pin.titleBar, resizeGrip = pin.resizeBtn,
        scrollFrames = { pin.scrollFrame, pin.todoScrollFrame },
        keys = { hideScrollBar = "pinHideScrollBar" },
        getSettings = getNote,
        isCollapsed = function() return pin.collapsed end,
        defaultOpacity = 0.9, hideScrollBarByDefault = true,
        onHover = onHover,
        onOpacity = function(value, controls)
            local colors = ns.Config:GetResolvedColorConfig(getNote().pinColor)
            PinSupport.ApplyOpacityBackdrop(pin, colors.background, value, colors.border)
            PinSupport.ApplyOpacityBackdrop(controls, colors.listItem, value, colors.border)
        end,
    })
    panel:Watch(pin.editBtn)
    local data = getNote()
    local colors = ns.Config:GetResolvedColorConfig(data.pinColor)
    PinSupport.ApplyOpacityBackdrop(panel, colors.listItem, data.opacity or 0.9, colors.border)
    pin.hoverPanel = panel
    return panel
end

--- Same solid/fade switch for pinned notes, hover bars, and the pins list.
---@param frame Frame
---@param color number[]
---@param alpha number
---@param borderColor number[]|nil
function PinSupport.ApplyOpacityBackdrop(frame, color, alpha, borderColor)
    if not frame then return end
    OneWoW_GUI:ApplyRoundChrome(frame, nil, "menu")
    frame:SetBackdropColor(color[1], color[2], color[3], alpha >= 1.0 and 1 or alpha)
    if borderColor then
        frame:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], 1)
    end
end

-- Character / bank / professions sit on MEDIUM. HIGH (and MEDIUM at
-- Notes window-stack levels) paints over them. Drop overlays to LOW
-- while those panels are open; restore MEDIUM when they close.
local COVER_PANEL_NAMES = {
    CharacterFrame = true,
    BankFrame = true,
    GuildBankFrame = true,
    ProfessionsFrame = true,
    ProfessionsBookFrame = true,
}

local OVERLAY_STRATA = "MEDIUM"
local COVERED_STRATA = "LOW"
local coverHooksReady = false
local hookedCoverFrames = {}

local function WatchCoverFrame(frame)
    if not frame or hookedCoverFrames[frame] then
        return
    end
    hookedCoverFrames[frame] = true
    frame:HookScript("OnShow", PinSupport.ApplyAllOverlayStrata)
    frame:HookScript("OnHide", PinSupport.ApplyAllOverlayStrata)
end

function PinSupport.CoveringGamePanelShown()
    for name in pairs(COVER_PANEL_NAMES) do
        local panel = _G[name]
        if panel and panel:IsShown() then
            return true
        end
    end
    return false
end

function PinSupport.OverlayStrata()
    if PinSupport.CoveringGamePanelShown() then
        return COVERED_STRATA
    end
    return OVERLAY_STRATA
end

function PinSupport.ApplyOverlayStrata(frame)
    if not frame then return end
    frame:SetFrameStrata(PinSupport.OverlayStrata())
end

function PinSupport.ApplyAllOverlayStrata()
    local strata = PinSupport.OverlayStrata()
    if ns.zonePins then
        for _, pin in pairs(ns.zonePins) do
            if pin then
                pin:SetFrameStrata(strata)
            end
        end
    end
    if ns.WayPinsCompanion then ns.WayPinsCompanion:ApplyOverlayStrata(strata) end
end

local function WatchNamedCoverFrames()
    for name in pairs(COVER_PANEL_NAMES) do
        WatchCoverFrame(_G[name])
    end
end

local function EnsureCoverPanelHooks()
    if coverHooksReady then return end
    coverHooksReady = true
    local function OnPanelToggle(frame)
        if type(frame) ~= "table" or not frame.GetName then
            return
        end
        local name = frame:GetName()
        if name and COVER_PANEL_NAMES[name] then
            WatchCoverFrame(frame)
            PinSupport.ApplyAllOverlayStrata()
        end
    end
    hooksecurefunc("ShowUIPanel", OnPanelToggle)
    hooksecurefunc("HideUIPanel", OnPanelToggle)
    WatchNamedCoverFrames()
    EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", WatchNamedCoverFrames)
    EventUtil.ContinueOnAddOnLoaded("Blizzard_ProfessionsBook", WatchNamedCoverFrames)
    EventUtil.ContinueOnAddOnLoaded("Blizzard_GuildBankUI", WatchNamedCoverFrames)
end

EnsureCoverPanelHooks()

function PinSupport.EnsureWorldMapHook()
    if worldMapHooked then return end
    worldMapHooked = true

    local function HookWorldMap()
        if not WorldMapFrame then return end
        WorldMapFrame:HookScript("OnShow", PinSupport.HideTooltip)
        WorldMapFrame:HookScript("OnHide", PinSupport.FlushDeferred)
    end

    if WorldMapFrame then
        HookWorldMap()
    else
        C_Timer.After(0, HookWorldMap)
    end
end
