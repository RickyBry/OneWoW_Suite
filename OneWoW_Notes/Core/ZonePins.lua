local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local PinSupport = ns.PinSupport
local C = OneWoW_GUI.Constants

local ZonePins = {}
ns.ZonePins = ZonePins

local MIN_ICON = C.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-min.png"
local MAX_ICON = C.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-max.png"

local function PaintMinimizeButton(btn, hot)
    btn._hover:SetShown(hot)
    OneWoW_GUI:BindThemeColor(btn._icon, "vertex", hot and "TEXT_PRIMARY" or "TEXT_MUTED")
end

ns.zonePins = {}
local pausedForMap = false

--- The world map can pause the overlays without changing any saved pin.
---@param paused boolean
function ZonePins:SetMapPaused(paused)
    pausedForMap = paused
    for _, pin in pairs(ns.zonePins) do
        pin:SetShown(pin.zoneActive and not paused)
    end
end

function ZonePins:ShowZonePin(noteId, zoneData)
    if not noteId or not zoneData then return end
    local pin = ns.zonePins[noteId]
    if pin then
        if pin.zoneActive then return pin end
        pin.contentText:SetText(zoneData.content or "")
        pin.titleBar:SetTitle(ns.Zones:FormatTitleFromData(zoneData))
        pin.zoneActive = true
        pin:SetShown(not pausedForMap)
        return pin
    end

    return self:CreateZonePin(noteId, zoneData)
end

function ZonePins:HideZonePin(zoneName)
    local pin = ns.zonePins[zoneName]
    if not pin then return end
    pin.zoneActive = false
    pin:Hide()
end

function ZonePins:DestroyZonePin(zoneName)
    local pin = ns.zonePins[zoneName]
    if not pin then return end
    ns.zonePins[zoneName] = nil
    pin:Hide()
    OneWoW_GUI:RetireFrame(pin)
    ns.WayPinsCompanion:SyncDock()
end

function ZonePins:CreateZonePin(zoneName, zoneData)
    if not zoneName or not zoneData then return end

    local pinColor    = zoneData.pinColor  or "hunter"
    local colorConfig = ns.Config:GetResolvedColorConfig(pinColor)
    local bgColor     = colorConfig.background
    local borderColor = colorConfig.border

    -- Sanitize zone name for frame global name
    local safeName = zoneName:gsub("[^%w]", "_")

    local function FinishMoveOrResize(myself)
        PinSupport.SaveGeometry(myself, ns.db.global.zonePinPositions, zoneName)
        ns.WayPinsCompanion:SyncDock()
    end

    local pin = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_ZonePin_" .. safeName,
        width = 300,
        height = 400,
        backdrop = C.BACKDROP_SOFT,
        shadow = true,
    })
    pin._cachedWidth = 300
    pin._cachedHeight = 400
    pin:Hide()
    pin.zoneActive = true
    pin:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -100, -50)
    pin:SetResizable(true)
    PinSupport.ApplyPinScale(pin)
    PinSupport.SetPinResizeBounds(pin, 200, 150)
    pin:EnableMouse(true)
    pin:SetScript("OnMouseDown", function(myself)
        if myself.windowInfo and ns.BringWindowToFront then
            ns:BringWindowToFront(myself)
        end
    end)

    local pinAlpha = zoneData.opacity or 0.9
    PinSupport.ApplyOpacityBackdrop(pin, bgColor, pinAlpha, borderColor)
    pin:SetAlpha(1.0)
    pin.zoneName = zoneName
    pin.collapsed = false
    pin._savedWidth = 300
    pin._savedHeight = 400

    local function Dismiss()
        local zd = ns.Zones:GetZone(zoneName)
        if not zd then return end
        zd.dismissedUntil = GetServerTime() + 30 * 60
        ns.Zones:SaveZone(zoneName, zd)
        ns.Zones:CheckZones(true)
    end

    local textColor = ns.Config:GetResolvedFontColor(zoneData.fontColor or "match", pinColor)
    local titleBar = OneWoW_GUI:CreateTitleBar(pin, {
        title = ns.Zones:FormatTitleFromData(zoneData),
        onClose = Dismiss,
    })
    pin.titleBar = titleBar
    pin.titleText = titleBar._titleText
    pin.closeBtn = titleBar._closeBtn
    pin.noteTextColor = textColor

    pin.UpdateTitleHeight = function(myself)
        myself.titleBar:Relayout()
    end

    local function RelayoutTitle()
        pin:UpdateTitleHeight()
    end

    local function ToggleCollapsed()
        if pin.collapsed then
            pin.collapsed = false
            pin:SetSize(pin._savedWidth, pin._savedHeight)
            pin._cachedWidth, pin._cachedHeight = pin._savedWidth, pin._savedHeight
            pin.hoverPanel:ApplyLocks()
        else
            pin._savedWidth = PinSupport.GetPinWidth(pin, 300)
            pin._savedHeight = PinSupport.GetPinHeight(pin, 400)
            pin.collapsed = true
        end
        pin.minimizeBtn._icon:SetTexture(pin.collapsed and MAX_ICON or MIN_ICON)
        pin:RefreshLayout()
        PinSupport.SaveGeometry(pin, ns.db.global.zonePinPositions, zoneName)
    end

    local minimizeBtn = OneWoW_GUI:CreateChromeButton(titleBar, {
        chrome = false,
        clicks = { "LeftButtonUp" },
        onClick = ToggleCollapsed,
        onEnter = function(myself)
            PaintMinimizeButton(myself, true)
            if not pin.collapsed then
                PinSupport.ShowTooltip(myself, "ANCHOR_BOTTOM", MINIMIZE)
            end
        end,
        onLeave = function(myself)
            PaintMinimizeButton(myself, false)
            PinSupport.HideTooltip()
        end,
    })
    minimizeBtn:SetFrameLevel(titleBar:GetFrameLevel() + 5)
    minimizeBtn._titleBarIcon = true
    minimizeBtn._hover = OneWoW_GUI:PaintStandardBox(minimizeBtn, "BTN_NORMAL", 1, "BACKGROUND", -5)
    minimizeBtn._icon = minimizeBtn:CreateTexture(nil, "ARTWORK")
    minimizeBtn._icon:SetPoint("CENTER")
    PaintMinimizeButton(minimizeBtn, false)
    minimizeBtn:SetPoint("RIGHT", pin.closeBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
    minimizeBtn:HookScript("OnShow", RelayoutTitle)
    minimizeBtn:HookScript("OnHide", RelayoutTitle)
    pin.closeBtn:HookScript("OnShow", RelayoutTitle)
    pin.closeBtn:HookScript("OnHide", RelayoutTitle)
    pin.minimizeBtn = minimizeBtn
    PinSupport.CreateEditButton(pin, function()
        OneWoW_Notes_API.OpenZone(zoneName)
    end)

    -- Content area (scrollable)
    local contentFrame = CreateFrame("Frame", nil, pin)
    contentFrame:SetPoint("TOPLEFT",  titleBar, "BOTTOMLEFT",  5, -5)
    contentFrame:SetPoint("TOPRIGHT", pin,      "TOPRIGHT",    -5, -5)
    contentFrame:SetHeight(120)

    local scrollFrame, contentText = PinSupport.CreateNoteBody(contentFrame, zoneData, textColor)
    pin.contentText  = contentText
    pin.contentFrame = contentFrame
    pin.scrollFrame  = scrollFrame

    -- Todo section
    local todoMainFrame = CreateFrame("Frame", nil, pin)
    todoMainFrame:SetPoint("TOPLEFT",     titleBar, "BOTTOMLEFT",  5, -5)
    todoMainFrame:SetPoint("BOTTOMRIGHT", pin,      "BOTTOMRIGHT", -5, 15)
    pin.todoMainFrame = todoMainFrame

    local todoScroll, todoContainer = OneWoW_GUI:CreateScrollFrame(todoMainFrame, { edge = 0 })
    pin.todoScrollFrame = todoScroll
    pin.todoContainer = todoContainer
    pin.todoItems = {}

    pin.RefreshLayout = function(myself, skipTodoRefresh)
        if not myself.contentFrame or not myself.todoMainFrame then return end

        local zd = ns.Zones and ns.Zones:GetZone(zoneName)
        if not zd then return end

        myself:UpdateTitleHeight()

        if myself.collapsed then
            local ch = PinSupport.CollapsedPinHeight(myself)
            PinSupport.SetPinResizeBounds(myself, 200, ch)
            myself:SetHeight(ch)
            myself._cachedHeight = ch
            myself.contentFrame:Hide()
            myself.todoMainFrame:Hide()
            myself.hoverPanel:ApplyLocks()
            return
        end
        if not skipTodoRefresh then
            myself:RefreshTodos()
            return
        end

        local todoCount = #(zd.todos or {})
        local taskHeight = 0
        if todoCount > 0 then
            taskHeight = PinSupport.GetFrameHeight(myself.todoContainer, myself._cachedTodoHeight or 40)
            if taskHeight <= 10 then
                taskHeight = math.max(40, todoCount * 25 + 20)
            end
            myself._cachedTodoHeight = taskHeight
        end

        local hasContent  = zd.content and zd.content ~= ""
        local titleBarHeight = PinSupport.GetFrameHeight(myself.titleBar, C.GUI.TITLEBAR_HEIGHT) + 10
        local minWindow = titleBarHeight + (hasContent and 60 or 10) + (todoCount > 0 and 40 or 0) + 35
        PinSupport.SetPinResizeBounds(myself, 200, minWindow)

        PinSupport.LayoutSections(myself, zd.tasksOnTop, hasContent, taskHeight)

        if PinSupport.IsLayoutBlocked() then
            PinSupport.RegisterDeferredPin(myself)
        else
            PinSupport.CachePinSize(myself)
        end
    end

    pin.RefreshTodos = function(myself)
        if not myself.todoContainer then return end

        for i = #myself.todoItems, 1, -1 do
            local item = tremove(myself.todoItems, i)
            if item then
                item:Hide()
                item._checkbox._pinOnClick = nil
                item._checkbox:SetChecked(false)
                if not ns.NotesPins._zoneTodoPool then ns.NotesPins._zoneTodoPool = {} end
                tinsert(ns.NotesPins._zoneTodoPool, item)
            end
        end

        local zd = ns.Zones and ns.Zones:GetZone(zoneName)
        if not zd or not zd.todos or #zd.todos == 0 then
            myself.todoContainer:SetHeight(0)
            myself:RefreshLayout(true)
            return
        end

        if not ns.NotesPins._zoneTodoPool then ns.NotesPins._zoneTodoPool = {} end

        local containerWidth = PinSupport.GetPinWidth(myself, 300)
        if containerWidth < 50 then containerWidth = 280 end

        local yOffset = 0
        local rowGap = OneWoW_GUI:GetSpacing("XS")
        local context = ns.UI.NoteIconContext("zones", zd)
        local width = containerWidth - 10 - C.GUI.SCROLLBAR_WIDTH - OneWoW_GUI:GetSpacing("SM")
        for _, todo in ipairs(zd.todos) do
            local todoFrame = tremove(ns.NotesPins._zoneTodoPool)
            if todoFrame then
                todoFrame:SetParent(myself.todoContainer)
                todoFrame:ClearAllPoints()
                todoFrame:Show()
            else
                todoFrame = CreateFrame("Frame", nil, myself.todoContainer)
                todoFrame._checkbox = OneWoW_GUI:CreateCheckbox(todoFrame, {
                    label = "",
                    onClick = function(myself)
                        local fn = myself._pinOnClick
                        if fn then fn(myself) end
                    end,
                })
                todoFrame._checkbox:SetPoint("TOPLEFT", todoFrame, "TOPLEFT", 0, 0)
                todoFrame._checkbox.label:Hide()
                todoFrame._text = OneWoW_GUI:CreateFS(todoFrame, 12)
                todoFrame._text:SetJustifyH("LEFT")
                todoFrame._text:SetWordWrap(true)
                todoFrame._text:SetNonSpaceWrap(false)
            end

            todoFrame:SetPoint("TOPLEFT", myself.todoContainer, "TOPLEFT", 0, yOffset)
            todoFrame:SetPoint("RIGHT",   myself.todoContainer, "RIGHT",   0, 0)

            local completed = ns.Zones:IsTodoCompleted(todo)
            myself.hoverPanel:Watch(todoFrame._checkbox)
            todoFrame._checkbox:SetChecked(completed)
            todoFrame._checkbox._pinOnClick = function(cb)
                todo.completed, todo.done = cb:GetChecked(), nil
                ns.Zones:SaveTasks(zoneName, zd)
            end

            PinSupport.LayoutTask(todoFrame, todo, context, width)

            local fs = zd.fontSize or 12
            local todoFontPath = ns.Config:ResolveFontPath(zd.fontFamily)
            todoFrame._text:SetFont(todoFontPath, fs, zd.fontOutline or "")
            todoFrame._text:SetText(todo.text or "")

            if completed then
                OneWoW_GUI:BindThemeColor(todoFrame._text, "text", "TEXT_MUTED")
            else
                local color = myself.noteTextColor
                todoFrame._text:SetTextColor(color[1], color[2], color[3], 1)
            end

            local textH = todoFrame._text:GetStringHeight() or 0
            local boxH = todoFrame._checkbox:GetMeasuredHeight()
            local rowHeight = math.max(boxH, textH)
            todoFrame:SetHeight(rowHeight)

            tinsert(myself.todoItems, todoFrame)
            yOffset = yOffset - (rowHeight + rowGap)
        end

        local totalHeight = math.abs(yOffset) + OneWoW_GUI:GetSpacing("SM")
        myself.todoContainer:SetHeight(totalHeight)
        myself._cachedTodoHeight = totalHeight
        myself:RefreshLayout(true)
    end

    local resizeBtn = OneWoW_GUI:CreateResizeGrip(pin, {
        onMouseUp = function()
            FinishMoveOrResize(pin)
            pin:RefreshLayout()
        end,
    })
    pin.resizeBtn = resizeBtn

    PinSupport.BindPinDrag(pin, {
        onStart = function() ns.WayPinsCompanion:OnNoteDragStart(pin) end,
        onStop = FinishMoveOrResize,
        toggle = ToggleCollapsed,
    })
    PinSupport.RestoreGeometry(pin, ns.db.global.zonePinPositions[zoneName])
    minimizeBtn._icon:SetTexture(pin.collapsed and MAX_ICON or MIN_ICON)
    local hoverPanel = PinSupport.CreateControls(pin, function() return ns.Zones:GetZone(zoneName) end)
    hoverPanel:Watch(minimizeBtn)

    titleBar:HookScript("OnEnter", function()
        PinSupport.ShowTooltip(titleBar, "ANCHOR_BOTTOM", L["DOUBLE_CLICK_OR_SHIFT_CLICK_TO_COLLAPSE_OR_EXPAND"])
    end)
    titleBar:HookScript("OnLeave", function()
        PinSupport.HideTooltip()
    end)

    ns.zonePins[zoneName] = pin

    pin:HookScript("OnHide", function(myself)
        if myself.windowInfo then
            ns:UnregisterWindow(myself)
            myself.windowInfo = nil
        end
    end)
    pin:SetScript("OnShow", function(myself)
        myself.windowInfo = ns:RegisterWindow(myself, "zone_pinned", Dismiss)
        ZonePins:RefreshZonePinColors(zoneName)
    end)

    OneWoW_GUI:RegisterFontRoot(pin, function()
        local zd = ns.Zones and ns.Zones:GetZone(zoneName)
        if zd then
            pin.contentText:SetFont(ns.Config:ResolveFontPath(zd.fontFamily), zd.fontSize or 12, zd.fontOutline or "")
            pin.titleBar:SetTitle(ns.Zones:FormatTitleFromData(zd))
        end
        pin:RefreshLayout()
    end)

    PinSupport.ApplyOverlayStrata(pin)
    pin:SetShown(not pausedForMap)

    return pin
end

function ZonePins:RefreshZonePinColors(zoneName)
    ns.WayPinsCompanion:ApplyTheme()
    local pinFrame = ns.zonePins[zoneName]
    if not pinFrame then return end

    local zoneData = ns.Zones:GetZone(zoneName)
    if not zoneData then return end

    pinFrame.titleBar:SetTitle(ns.Zones:FormatTitleFromData(zoneData))
    if not pinFrame:IsShown() then return end

    local pinColorKey = zoneData.pinColor or "hunter"
    local colorConfig = ns.Config:GetResolvedColorConfig(pinColorKey)
    local bgColor     = colorConfig.background
    local borderColor = colorConfig.border
    local pinAlpha    = zoneData.opacity or 0.9
    local listItemColor = colorConfig.listItem

    PinSupport.ApplyOpacityBackdrop(pinFrame, bgColor, pinAlpha, borderColor)

    if pinFrame.titleBar then
        local titleColor = colorConfig.titleBar
        pinFrame.titleBar:SetBackdropColor(titleColor[1], titleColor[2], titleColor[3], 0.8)
    end
    if pinFrame.hoverPanel then
        PinSupport.ApplyOpacityBackdrop(pinFrame.hoverPanel, listItemColor, pinAlpha, borderColor)
    end

    local fontSize = zoneData.fontSize or 12
    local textColor = ns.Config:GetResolvedFontColor(zoneData.fontColor or "match", pinColorKey)
    pinFrame.noteTextColor = textColor

    if pinFrame.titleText then
        pinFrame.titleText:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
    end
    if pinFrame.contentText then
        pinFrame.contentText:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
        local fontPath = ns.Config:ResolveFontPath(zoneData.fontFamily)
        pinFrame.contentText:SetFont(fontPath, fontSize, zoneData.fontOutline or "")
    end
    if pinFrame.RefreshTodos then
        pinFrame:RefreshTodos()
    end
end

function ZonePins:RefreshAllPinFonts()
    if not ns.zonePins then return end
    for zoneName, pinFrame in pairs(ns.zonePins) do
        if pinFrame and pinFrame:IsShown() then
            self:RefreshZonePinColors(zoneName)
        end
    end
end

function ZonePins:RefreshSyncPins()
    for id, pin in pairs(ns.zonePins) do
        local data = ns.Zones:GetZone(id)
        if pin:IsShown() and data and (data.pinColor == "sync" or data.fontColor == "sync") then
            self:RefreshZonePinColors(id)
        end
    end
end
