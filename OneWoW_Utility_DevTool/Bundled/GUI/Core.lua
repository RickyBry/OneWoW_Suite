-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- Shared UI toolkit, published as a plain global (absorbed into the OneWoW
-- load unit — see Docs/ARCHITECTURE.md §8.1). Not a LibStub library.
OneWoW_GUI = OneWoW_GUI or {}
local OneWoW_GUI = OneWoW_GUI

OneWoW_GUI.noop = function() end

-- WoW has this function but it was deprecated in 10.2.6.
-- Accounts for color overrides in game accessibility settings
function OneWoW_GUI:GetItemQualityColor(quality)
    if type(quality) ~= "number" then
        quality = 1
    end
    local t = ColorManager.GetColorDataForItemQuality(quality)
    local colorMixin = t.color
    -- Returns r, g, b, a floats
    return colorMixin:GetRGBA()
end

--- Screen bounds in a scaled window's local units.
---@param frame Frame
---@return number width, number height
function OneWoW_GUI:GetWindowScreenSize(frame)
    local ratio = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
    return UIParent:GetWidth() * ratio, UIParent:GetHeight() * ratio
end

-- Only visible, opted-in windows participate. A display change can arrive
-- before UIParent has its new dimensions, and often sends both events.
local fittedWindows = {}
local fitEvents = CreateFrame("Frame")
local fitQueued = false
local function RefitWindows()
    fitQueued = false
    for frame in pairs(fittedWindows) do
        OneWoW_GUI:RefreshWindowFit(frame)
    end
end
fitEvents:RegisterEvent("DISPLAY_SIZE_CHANGED")
fitEvents:RegisterEvent("UI_SCALE_CHANGED")
fitEvents:SetScript("OnEvent", function()
    if fitQueued or not next(fittedWindows) then return end
    fitQueued = true
    C_Timer.After(0, RefitWindows)
end)

--- Refit a UIParent window after changing its layout size or preferred scale.
--- Always measure the unscaled layout, never the previous fit.
---@param frame Frame
---@param preferredScale? number Local scale, e.g. 1.25 for 125%.
function OneWoW_GUI:RefreshWindowFit(frame, preferredScale)
    if preferredScale then frame._owgPreferredScale = preferredScale end
    local w, h = frame:GetSize()
    local sw, sh = UIParent:GetSize()
    if w <= 0 or h <= 0 or sw <= 0 or sh <= 0 then return end
    local scale = math.min(frame._owgPreferredScale, sw / w, sh / h)
    if math.abs(frame:GetScale() - scale) > 0.000001 then
        frame:SetScale(scale)
    end
    if frame._owgFitBounds then
        frame._owgFitBounds(frame, sw / scale, sh / scale)
    end
end

local function ShowFittedWindow(frame)
    fittedWindows[frame] = true
    OneWoW_GUI:RefreshWindowFit(frame)
end

--- Opt a UIParent window into shrink-to-fit without changing its saved dimensions.
--- Bind once after sizing. Restore only its anchor; resize bounds use local units.
---@param frame Frame
---@param options? {scale?:number, setBounds?:(fun(frame:Frame, width:number, height:number))}
function OneWoW_GUI:BindWindowFit(frame, options)
    frame._owgPreferredScale = options and options.scale or frame:GetScale()
    frame._owgFitBounds = options and options.setBounds
    frame:SetClampedToScreen(true)
    frame:HookScript("OnShow", ShowFittedWindow)
    frame:HookScript("OnHide", function(myself)
        fittedWindows[myself] = nil
    end)
    if frame:IsVisible() then
        ShowFittedWindow(frame)
    else
        self:RefreshWindowFit(frame)
    end
end

local function WindowOrigin(frame)
    local left, top = frame:GetLeft(), frame:GetTop()
    if OneWoW.Restriction.IsSecretValue(left) or OneWoW.Restriction.IsSecretValue(top) then return end
    return left, top
end

-- Keep the grab point in physical pixels. A window may have a different scale
-- from UIParent or be anchored to another window when it is picked up.
local motion = CreateFrame("Frame")
motion:Hide()
local moving, onDrop, grabX, grabY
local resizing

local function MoveWindow()
    local x, y = GetCursorPosition()
    local scale = moving:GetEffectiveScale()
    local width, height = OneWoW_GUI:GetWindowScreenSize(moving)
    local left, top = (x - grabX) / scale, (y - grabY) / scale
    if moving:IsClampedToScreen() then
        left = math.max(0, math.min(width - moving:GetWidth(), left))
        top = math.min(height, math.max(moving:GetHeight(), top))
    end
    moving:ClearAllPoints()
    moving:SetPoint("TOPLEFT", UIParent, "TOPLEFT", left, top - height)
end

local function DropWindow()
    local frame, callback = moving, onDrop
    moving, onDrop = nil, nil
    motion:Hide()
    if callback then callback(frame) end
end

-- The initial grab can be anywhere inside the grip. Keep the opposite corner
-- in physical pixels, including when shrink-to-fit changes scale on release.
local function AnchorResize(state)
    local frame = state.frame
    local scale = frame:GetEffectiveScale()
    local _, height = OneWoW_GUI:GetWindowScreenSize(frame)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", state.left / scale, state.top / scale - height)
end

local function FinishResize()
    local state = resizing
    resizing = nil
    motion:Hide()
    if not state.started then return end
    local frame = state.frame
    if frame._owgPreferredScale then
        OneWoW_GUI:RefreshWindowFit(frame)
    end
    if frame:GetEffectiveScale() ~= state.scale then AnchorResize(state) end
    state.options.onStop()
end

--- Apply the pointer delta from the press, never an accumulated size delta.
---@param release boolean
local function ResizeWindow(release)
    local state = resizing
    local frame = state.frame
    if not state.grip:IsVisible() or not frame:IsResizable() or frame:GetEffectiveScale() ~= state.scale then
        FinishResize()
        return
    end
    local x, y = GetCursorPosition()
    local dx = state.options.heightOnly and 0 or x - state.x
    local dy = state.y - y
    -- Ignore one-pixel click jitter, but include it in the full drag delta.
    if not state.started and math.abs(dx) < 2 and math.abs(dy) < 2 then
        if release then FinishResize() end
        return
    end
    local minW, minH, maxW, maxH = frame:GetResizeBounds()
    if frame:IsClampedToScreen() then
        local sw = OneWoW_GUI:GetWindowScreenSize(frame)
        maxW = math.min(maxW, sw - state.left / state.scale)
        maxH = math.min(maxH, state.top / state.scale)
    end
    local w = dx == 0 and state.width or math.max(minW, math.min(maxW, state.width + dx / state.scale))
    local h = dy == 0 and state.height or math.max(minH, math.min(maxH, state.height + dy / state.scale))
    if w ~= state.lastW or h ~= state.lastH then
        if not state.started then
            state.started = true
            frame._owgNeedsBoundsCheck = false
            AnchorResize(state)
            state.options.onStart()
            if resizing ~= state then return end
        end
        state.lastW, state.lastH = w, h
        if state.options.heightOnly then
            frame:SetHeight(h)
        else
            frame:SetSize(w, h)
        end
    end
    if release and resizing == state then FinishResize() end
end

motion:SetScript("OnUpdate", function()
    if resizing then
        ResizeWindow(not IsMouseButtonDown("LeftButton"))
        return
    end
    if not moving:IsVisible() or not moving:IsMovable() then
        DropWindow()
        return
    end
    MoveWindow()
    if not IsMouseButtonDown("LeftButton") then DropWindow() end
end)

--- Share the drag driver with a bottom-right grip. A press only records geometry;
--- start and stop callbacks run once for an actual resize, including a stop on hide.
---@param frame Frame
---@param grip Button
---@param options {heightOnly?:boolean, onStart:fun(), onStop:fun()}
function OneWoW_GUI:BindWindowResize(frame, grip, options)
    grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" or moving or resizing or dragArmed or not frame:IsResizable() then return end
        local left, top = WindowOrigin(frame)
        if not left or not top then return end
        local scale = frame:GetEffectiveScale()
        local width, height = frame:GetSize()
        if OneWoW.Restriction.IsSecretValue(width) or OneWoW.Restriction.IsSecretValue(height) then return end
        local x, y = GetCursorPosition()
        resizing = {
            frame = frame, grip = grip, options = options, scale = scale,
            left = left * scale, top = top * scale, x = x, y = y,
            width = width, height = height, lastW = width, lastH = height,
        }
        motion:Show()
    end)
    grip:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" and resizing and resizing.grip == grip then
            ResizeWindow(true)
        end
    end)
    grip:HookScript("OnHide", function()
        if resizing and resizing.grip == grip then FinishResize() end
    end)
end

--- Raise a floating window above the hub and the other suite windows.
---@param frame Frame|nil
function OneWoW_GUI:BringWindowToFront(frame)
    if not frame then return end
    frame:Raise()
end

local function BindWindowFront(frame, handles)
    local function Front()
        OneWoW_GUI:BringWindowToFront(frame)
    end
    frame:HookScript("OnMouseDown", Front)
    frame:HookScript("OnShow", Front)
    for _, handle in ipairs(handles) do
        if handle ~= frame then
            handle:HookScript("OnMouseDown", Front)
        end
    end
end

--- Bind a floating window and all its handles to one scale-aware drag.
--- The shared driver only runs during movement, leaving window scripts intact.
--- Clicking the window or a handle also brings it to the front.
---@param frame Frame
---@param options? {handles?:Frame[], canStart?:(fun(frame:Frame):boolean), onStart?:(fun(frame:Frame)), onStop?:(fun(frame:Frame))}
function OneWoW_GUI:BindWindowDrag(frame, options)
    options = options or {}
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    local handles = options.handles or { frame }
    BindWindowFront(frame, handles)

    local function Start()
        if moving or resizing or not frame:IsMovable() then return end
        if options.canStart and not options.canStart(frame) then return end
        local left, top = WindowOrigin(frame)
        if not left or not top then return end
        local scale = frame:GetEffectiveScale()
        local x, y = GetCursorPosition()
        grabX, grabY = x - left * scale, y - top * scale
        moving, onDrop = frame, options.onStop
        frame._owgNeedsBoundsCheck = false
        if options.onStart then options.onStart(frame) end
        if moving == frame then
            MoveWindow()
            motion:Show()
        end
    end

    local function Stop()
        if moving ~= frame then return end
        if frame:IsVisible() then MoveWindow() end
        DropWindow()
    end

    for _, handle in ipairs(handles) do
        handle:EnableMouse(true)
        handle:RegisterForDrag("LeftButton")
        handle:SetScript("OnDragStart", Start)
        handle:SetScript("OnDragStop", Stop)
    end
    frame:HookScript("OnHide", Stop)
end

--- Position restores and layout passes must not compete with a live drag or resize.
---@param frame Frame
---@return boolean
function OneWoW_GUI:IsWindowDragging(frame)
    return (moving ~= nil and moving == frame) or (resizing ~= nil and resizing.frame == frame and resizing.started == true)
end

--- Freeze a floating window at its visible top left before changing its anchor
--- or height. Offsets are in the window's units, including any local scale.
---@param frame Frame
function OneWoW_GUI:AnchorWindowToScreen(frame)
    local left, top = WindowOrigin(frame)
    if not left or not top then return end
    local _, height = self:GetWindowScreenSize(frame)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", left, top - height)
end

--- Restore only the anchor of a clamped window that manages its own size.
---@param frame Frame
---@param storage table
function OneWoW_GUI:RestoreWindowAnchor(frame, storage)
    if self:IsWindowDragging(frame) then return end
    frame:ClearAllPoints()
    frame:SetPoint(storage.point or "CENTER", UIParent, storage.relativePoint or "CENTER", storage.x or 0, storage.y or 0)
end

-- Save frame position (and size if resizable) into storage table.
-- Call from frame's OnHide script. Storage shape: { point, relativePoint, x, y, width?, height? }
function OneWoW_GUI:SaveWindowPosition(frame, storage)
    if not frame or not storage then return end
    local point, _, relativePoint, x, y = frame:GetPoint()
    storage.point = point
    storage.relativePoint = relativePoint
    storage.x = x
    storage.y = y
    if frame.GetWidth and frame.GetHeight then
        storage.width = frame:GetWidth()
        storage.height = frame:GetHeight()
    end
end

-- Restore frame position/size from storage. Returns true if restored.
-- Call after creating frame, before first Show. Caller should SetPoint("CENTER") if false.
-- Clamps restored size to the screen. On first show, nudges partial overflow back
-- on-screen; centers only when the frame is fully off-screen (lost-window salvage).
-- Corrected size/point are written back to storage so a reload keeps the fix.
function OneWoW_GUI:RestoreWindowPosition(frame, storage)
    if not frame then return false end
    if self:IsWindowDragging(frame) then return true end
    if not storage or not storage.point then return false end
    local sw, sh = self:GetWindowScreenSize(frame)
    self:RestoreWindowAnchor(frame, storage)
    if storage.width and storage.height and frame.SetSize then
        frame:SetSize(math.min(storage.width, sw), math.min(storage.height, sh))
    end
    frame._owgPositionStorage = storage
    frame._owgNeedsBoundsCheck = true
    if not frame._owgBoundsHooked then
        frame._owgBoundsHooked = true
        frame:HookScript("OnShow", function(myself)
            if not myself._owgNeedsBoundsCheck then return end
            C_Timer.After(0, function()
                if not myself:IsShown() or not myself._owgNeedsBoundsCheck then return end
                myself._owgNeedsBoundsCheck = false
                local l, b, r, t = myself:GetLeft(), myself:GetBottom(), myself:GetRight(), myself:GetTop()
                if not l or not b or not r or not t then return end
                local screenW, screenH = OneWoW_GUI:GetWindowScreenSize(myself)
                local changed = false
                local w, h = r - l, t - b
                if w > screenW or h > screenH then
                    w = math.min(w, screenW)
                    h = math.min(h, screenH)
                    myself:SetSize(w, h)
                    l, b, r, t = myself:GetLeft(), myself:GetBottom(), myself:GetRight(), myself:GetTop()
                    if not l or not b or not r or not t then return end
                    changed = true
                end
                if r < 0 or l > screenW or t < 0 or b > screenH then
                    myself:ClearAllPoints()
                    myself:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
                    changed = true
                else
                    local dx, dy = 0, 0
                    if l < 0 then
                        dx = -l
                    elseif r > screenW then
                        dx = screenW - r
                    end
                    if b < 0 then
                        dy = -b
                    elseif t > screenH then
                        dy = screenH - t
                    end
                    if dx ~= 0 or dy ~= 0 then
                        myself:ClearAllPoints()
                        myself:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l + dx, b + dy)
                        changed = true
                    end
                end
                if changed and myself._owgPositionStorage then
                    OneWoW_GUI:SaveWindowPosition(myself, myself._owgPositionStorage)
                end
            end)
        end)
    end
    return true
end

function OneWoW_GUI:ClearFrame(frame)
    if not frame then return end
    frame._onewowZebraSeq = nil
    for _, child in ipairs({ frame:GetChildren() }) do
        OneWoW_GUI:RetireFrame(child)
    end
    for _, region in ipairs({ frame:GetRegions() }) do
        region:Hide()
    end
end

-- Pink missing OneWoW media only. Other addons also use a Media folder, and
-- those files are not in OneWoW_GUI.MediaFiles. The paint stays off until the
-- debug panel turns it on.
local MISSING_R, MISSING_G, MISSING_B = 1, 0, 1
local missingPaintOn = false
local ONEWOW_MEDIA = "\\addons\\onewow\\media\\"
local DEVTOOL_MEDIA = "\\addons\\onewow_utility_devtool\\bundled\\media\\"

local textureProbe = UIParent:CreateTexture()
local textureMethods = getmetatable(textureProbe).__index

local function MediaKey(path)
    local normalized = path:gsub("/", "\\"):lower()
    local at = normalized:find(ONEWOW_MEDIA, 1, true)
    local markerLen = #ONEWOW_MEDIA
    if not at then
        at = normalized:find(DEVTOOL_MEDIA, 1, true)
        markerLen = #DEVTOOL_MEDIA
    end
    if not at then
        return nil
    end
    return normalized:sub(at + markerLen)
end

local function KnownMediaFile(key)
    local files = OneWoW_GUI.MediaFiles
    if not files or not key then
        return true
    end
    if files[key] then
        return true
    end
    if not key:match("%.%a+$") then
        return files[key .. ".tga"] or files[key .. ".png"] or files[key .. ".blp"]
    end
    return false
end

local function PaintMissing(texture)
    if texture:IsProtected() then
        return
    end
    texture:SetColorTexture(MISSING_R, MISSING_G, MISSING_B, 1)
end

local function NoteMediaTexture(texture, asset)
    if type(asset) ~= "string" or asset == "" then
        texture._owgMediaPath = nil
        texture._owgMediaMissing = nil
        return
    end
    local key = MediaKey(asset)
    if not key then
        texture._owgMediaPath = nil
        texture._owgMediaMissing = nil
        return
    end
    -- Kept for the debug-panel icon watch. SetColorTexture drops the path
    -- GetTexture would have returned.
    texture._owgMediaPath = asset
    if KnownMediaFile(key) then
        texture._owgMediaMissing = nil
        return
    end
    texture._owgMediaMissing = true
end

hooksecurefunc(textureMethods, "SetTexture", function(self, asset)
    NoteMediaTexture(self, asset)
    if missingPaintOn and self._owgMediaMissing then
        PaintMissing(self)
    end
end)

local function EachFrameTexture(frame, fn)
    if not frame or frame:IsForbidden() then
        return
    end
    if frame.GetRegions then
        for _, region in ipairs({ frame:GetRegions() }) do
            if region:GetObjectType() == "Texture" then
                fn(region)
            end
        end
    end
end

local function ScanTextures(fn)
    local frame = EnumerateFrames()
    while frame do
        EachFrameTexture(frame, fn)
        frame = EnumerateFrames(frame)
    end
end

function OneWoW_GUI:IsMissingMediaPaint()
    return missingPaintOn
end

--- Turn the missing OneWoW media pink marker on or off for this session.
---@param on boolean
function OneWoW_GUI:SetMissingMediaPaint(on)
    on = on and true or false
    if missingPaintOn == on then
        return
    end
    missingPaintOn = on
    if on then
        ScanTextures(function(texture)
            local path = texture._owgMediaPath
            if not path and texture.GetTexture then
                local current = texture:GetTexture()
                if type(current) == "string" then
                    NoteMediaTexture(texture, current)
                end
            end
            if texture._owgMediaMissing then
                PaintMissing(texture)
            end
        end)
        return
    end
    ScanTextures(function(texture)
        if texture._owgMediaMissing and texture._owgMediaPath and not texture:IsProtected() then
            texture:SetTexture(texture._owgMediaPath)
        end
    end)
end
