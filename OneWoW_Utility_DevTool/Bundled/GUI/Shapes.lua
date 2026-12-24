-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- ============================================================================
-- Round surfaces
-- ============================================================================
-- Same construction as a disc cut into nine slices. The art is a 64px disc
-- (Media/ui/tga/ui-round.tga). The center strip is one texel wide (2/128 of the
-- texture) so it stretches, and each corner keeps a quarter of the disc.
-- Media/ui/tga/ui-round-soft.tga is that disc blurred, used for the drop shadow.
--
-- The 1px edge is the fill lifted 13% toward white. That is a hairline on a
-- dark theme color. Vertex alpha is the caller's, so a theme color's own
-- alpha is not applied a second time.
--
-- Constants.GUI.CORNER_RADIUS is the only corner. FitRadius shrinks it when a
-- frame is shorter than that, so the corner slices do not overlap.
-- ============================================================================

local OneWoW_GUI = OneWoW_GUI

local UI = OneWoW_GUI.Constants.UI_TGA
local CIRCLE = UI .. "ui-round.tga"
local SOFT = UI .. "ui-round-soft.tga"

local E = 1 / 128
local COORDS = {
    { 0, 0.5, 0, 0.5 }, { 0.5 - E, 0.5 + E, 0, 0.5 }, { 0.5, 1, 0, 0.5 },
    { 0, 0.5, 0.5 - E, 0.5 + E }, { 0.5 - E, 0.5 + E, 0.5 - E, 0.5 + E }, { 0.5, 1, 0.5 - E, 0.5 + E },
    { 0, 0.5, 0.5, 1 }, { 0.5 - E, 0.5 + E, 0.5, 1 }, { 0.5, 1, 0.5, 1 },
}

local TEXTURE = {
    circle = CIRCLE,
    soft = SOFT,
}

local function TintSlices(slices, r, g, b, a)
    for i = 1, 9 do
        slices[i]:SetVertexColor(r, g, b, a)
    end
end

local function LayoutSlices(slices, frame, radius, inset, dy, bottomRadius)
    local o = inset or 0
    local y = dy or 0
    local bottom = bottomRadius
    if bottom == nil then bottom = radius end
    -- Square ends need the full side-strip width, but only one row of
    -- opaque texels. A second full-height row would overlap short caps.
    local solidBottom = bottom == 0
    local bottomWidth = solidBottom and radius or bottom
    local bottomHeight = solidBottom and 1 or bottom
    local tl, tr = COORDS[1], COORDS[3]
    slices[1]:SetTexCoord(tl[1], tl[2], tl[3], tl[4])
    slices[3]:SetTexCoord(tr[1], tr[2], tr[3], tr[4])
    local bl, br = COORDS[7], COORDS[9]
    if solidBottom then
        bl, br = COORDS[5], COORDS[5]
    end
    slices[7]:SetTexCoord(bl[1], bl[2], bl[3], bl[4])
    slices[9]:SetTexCoord(br[1], br[2], br[3], br[4])
    for _, index in ipairs({ 1, 3, 7, 9 }) do
        slices[index]:ClearAllPoints()
    end
    slices[1]:SetSize(radius, radius)
    slices[3]:SetSize(radius, radius)
    slices[7]:SetSize(bottomWidth, bottomHeight)
    slices[9]:SetSize(bottomWidth, bottomHeight)
    slices[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", o, -o - y)
    slices[3]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -o, -o - y)
    slices[7]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", o, o - y)
    slices[9]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -o, o - y)

    local function span(index, a, pointA, b, pointB)
        slices[index]:ClearAllPoints()
        slices[index]:SetPoint("TOPLEFT", slices[a], pointA)
        slices[index]:SetPoint("BOTTOMRIGHT", slices[b], pointB)
    end
    span(2, 1, "TOPRIGHT", 3, "BOTTOMLEFT")
    span(4, 1, "BOTTOMLEFT", 7, "TOPRIGHT")
    span(5, 1, "BOTTOMRIGHT", 9, "TOPLEFT")
    span(6, 3, "BOTTOMLEFT", 9, "TOPRIGHT")
    span(8, 7, "TOPRIGHT", 9, "BOTTOMLEFT")
end

---@class OneWoWRoundBox
---@field SetFillKey fun(self: OneWoWRoundBox, key: string)
---@field SetRGBA fun(self: OneWoWRoundBox, r: number, g: number, b: number, a: number)
---@field SetShown fun(self: OneWoWRoundBox, shown: boolean)
---@field Layout fun(self: OneWoWRoundBox, radius: number, inset: number|nil, dy: number|nil, bottomRadius: number|nil)

--- Nine-slice disc painted on a frame. `tex` is "circle" or "soft".
--- `owner` draws the textures when they must sit on a parent (a slider track).
--- A theme key binds a repaint on `frame`. A nil key is a fixed color set with SetRGBA.
---@param frame Frame
---@param radius number
---@param fillKey string|nil
---@param alpha number|nil
---@param layer string|nil
---@param sublevel number|nil
---@param tex string|nil
---@param owner Frame|nil
---@return OneWoWRoundBox
function OneWoW_GUI:PaintRoundBox(frame, radius, fillKey, alpha, layer, sublevel, tex, owner)
    local slices = {}
    local drawer = owner or frame
    local path = TEXTURE[tex or "circle"]
    for i = 1, 9 do
        local piece = drawer:CreateTexture(nil, layer or "BACKGROUND", nil, sublevel or 0)
        local coord = COORDS[i]
        piece:SetTexture(path)
        piece:SetTexCoord(coord[1], coord[2], coord[3], coord[4])
        slices[i] = piece
    end

    ---@type OneWoWRoundBox
    local box = {
        slices = slices,
        fillKey = fillKey,
        vertexAlpha = alpha,
    }

    function box:Layout(r, inset, dy, bottom)
        LayoutSlices(slices, frame, r, inset, dy, bottom)
    end

    function box:SetRGBA(r, g, b, a)
        TintSlices(slices, r, g, b, a)
    end

    function box:SetSliceRGBA(indices, r, g, b, a)
        for i = 1, #indices do
            slices[indices[i]]:SetVertexColor(r, g, b, a)
        end
    end

    function box:SetFillKey(key)
        self.fillKey = key
        local r, g, b, themeAlpha = OneWoW_GUI:GetThemeColor(key)
        local vertexAlpha = self.vertexAlpha
        if vertexAlpha == nil then
            vertexAlpha = themeAlpha or 1
        end
        TintSlices(slices, r, g, b, vertexAlpha)
    end

    function box:SetShown(shown)
        for i = 1, 9 do
            slices[i]:SetShown(shown)
        end
    end

    box:Layout(radius, 0, 0)
    if fillKey and not owner then
        box:SetFillKey(fillKey)
        OneWoW_GUI:BindThemePainter(frame, function()
            box:SetFillKey(box.fillKey)
        end)
    end
    return box
end

---@class OneWoWRoundSurface
---@field SetFillKey fun(self: OneWoWRoundSurface, key: string)
---@field SetShown fun(self: OneWoWRoundSurface, shown: boolean)
---@field SetLeftAccent fun(self: OneWoWRoundSurface, r?: number, g?: number, b?: number)

local LEFT_EDGE = { 1, 4, 7 }
local ACCENT_INSET = 4

--- Filled disc with a 1px edge. The edge is the fill lifted 13% toward white.
---@param frame Frame
---@param radius number
---@param fillKey string
---@param alpha number|nil
---@return OneWoWRoundSurface
function OneWoW_GUI:PaintRoundSurface(frame, radius, fillKey, alpha)
    alpha = alpha or 1
    local edge = OneWoW_GUI:PaintRoundBox(frame, radius, nil, alpha, "BACKGROUND", -7)
    local innerRadius = math.max(1, radius - 1)
    local fill = OneWoW_GUI:PaintRoundBox(frame, innerRadius, nil, alpha, "BACKGROUND", -6)
    fill:Layout(innerRadius, 1, 0)

    local surface = {
        fillKey = fillKey,
        alpha = alpha,
        radius = radius,
    }

    function surface:SetEdgeRGBA(r, g, b, a)
        edge:SetRGBA(r, g, b, a)
        if self.leftR then
            edge:SetSliceRGBA(LEFT_EDGE, self.leftR, self.leftG, self.leftB, 1)
        end
    end

    local function paintEdge()
        local r = surface.fillR or 0
        local g = surface.fillG or 0
        local b = surface.fillB or 0
        local a = surface.alpha
        if surface.edgeKey then
            local er, eg, eb = OneWoW_GUI:GetThemeColor(surface.edgeKey)
            local mix = 0.55
            surface:SetEdgeRGBA(r + (er - r) * mix, g + (eg - g) * mix, b + (eb - b) * mix, a)
        else
            local lift = 0.13
            surface:SetEdgeRGBA(r + (1 - r) * lift, g + (1 - g) * lift, b + (1 - b) * lift, a)
        end
    end

    local function apply()
        local r, g, b = OneWoW_GUI:GetThemeColor(surface.fillKey)
        surface.fillR, surface.fillG, surface.fillB = r, g, b
        fill:SetRGBA(r, g, b, surface.alpha)
        paintEdge()
        surface.useKey = true
    end

    function surface:SetFillKey(key)
        self.useKey = true
        self.fillKey = key
        apply()
    end

    function surface:SetEdgeKey(key)
        self.edgeKey = key
        paintEdge()
    end

    function surface:SetShown(shown)
        fill:SetShown(shown)
        edge:SetShown(shown)
    end

    function surface:Layout(radius)
        self.radius = radius
        edge:Layout(radius, 0, 0)
        local inner = radius - 1
        if inner < 1 then inner = 1 end
        fill:Layout(inner, 1, 0)
        if self.leftR then
            -- Inset just the fill's left corners. Their connecting strips
            -- follow, exposing a stroke that tapers into the top/bottom edge.
            fill.slices[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", ACCENT_INSET, -1)
            fill.slices[7]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", ACCENT_INSET, 1)
            if radius < ACCENT_INSET then
                edge.slices[1]:SetWidth(ACCENT_INSET)
                edge.slices[7]:SetWidth(ACCENT_INSET)
            end
        end
    end

    function surface:SetFillRGBA(r, g, b, a)
        surface.useKey = false
        surface.fillR, surface.fillG, surface.fillB = r, g, b
        surface.fillA = a or 1
        fill:SetRGBA(r, g, b, surface.fillA)
        paintEdge()
    end

    function surface:SetLeftAccent(r, g, b)
        if not r and not self.leftR then return end
        local relayout = (r == nil) ~= (self.leftR == nil)
        self.leftR, self.leftG, self.leftB = r, g, b
        if relayout then self:Layout(self.radius) end
        if r then
            edge:SetSliceRGBA(LEFT_EDGE, r, g, b, 1)
        else
            edge:SetSliceRGBA(LEFT_EDGE, edge.slices[2]:GetVertexColor())
        end
    end

    OneWoW_GUI:BindThemePainter(frame, function()
        if surface.useKey ~= false then apply() end
    end)
    return surface
end

local ROUND_ROLES = {
    window = { alpha = 0.97, shadow = 26, dy = 12, shadowAlpha = 0.55 },
    menu   = { alpha = 0.98, shadow = 14, dy = 6,  shadowAlpha = 0.5 },
    panel  = { alpha = 1 },
    fill   = { alpha = 1, noEdge = true },
}

local function RoundRoleFor(backdrop)
    local constants = OneWoW_GUI.Constants
    if backdrop == constants.BACKDROP_SOFT then return "window" end
    if backdrop == constants.BACKDROP_SIMPLE or backdrop == constants.BACKDROP_EDGE then return "fill" end
    return "panel"
end

local dropShadowBoxes = setmetatable({}, { __mode = "k" })
local thumbShadows = setmetatable({}, { __mode = "k" })
local roundFrames = setmetatable({}, { __mode = "k" })

function OneWoW_GUI:DropShadowsEnabled()
    local db = self._settingsDB
    if not db then return true end
    return db.dropShadow ~= false
end

local function TrackThumbShadow(texture)
    thumbShadows[texture] = true
    texture:SetShown(OneWoW_GUI:DropShadowsEnabled())
end

--- nil keeps the role's shadow. true forces the window shadow. false removes it.
--- The Display drop-shadow switch removes every shadow, including a forced one.
local function ShadowFor(frame, spec)
    if not OneWoW_GUI:DropShadowsEnabled() then
        return nil
    end
    if frame._roundShadow == false then
        return nil
    end
    if spec.shadow then
        return spec.shadow, spec.dy, spec.shadowAlpha
    end
    if frame._roundShadow == true then
        local win = ROUND_ROLES.window
        return win.shadow, win.dy, win.shadowAlpha
    end
    return nil
end

local function ShadowGeometry(frame, spread)
    local w, h = frame:GetWidth(), frame:GetHeight()
    if not OneWoW.Restriction.IsSecretValue(w) and not OneWoW.Restriction.IsSecretValue(h)
        and w and h and w > 4 and h > 4 then
        local maxSpread = math.floor((math.min(w, h) - 2) / 4)
        if maxSpread < 1 then maxSpread = 1 end
        if spread > maxSpread then spread = maxSpread end
    end
    -- Expand the corner by the outset so its center stays on the surface's curve.
    local chrome = frame._roundChrome
    local radius = chrome and chrome.surface and chrome.surface.radius or OneWoW_GUI:GetCornerRadius(frame)
    return radius + spread, -spread
end

local function LayoutShadow(frame, chrome, spec)
    local spread, dy, alpha = ShadowFor(frame, spec)
    if not spread then
        if chrome.shadow then chrome.shadow:SetShown(false) end
        return
    end
    if not chrome.shadow then
        chrome.shadow = OneWoW_GUI:PaintRoundShadow(frame, spread, dy, alpha)
    else
        local radius, inset = ShadowGeometry(frame, spread)
        chrome.shadow:Layout(radius, inset, dy)
        chrome.shadow:SetShown(true)
    end
end

local function FitRadius(frame, want)
    local w, h = frame:GetWidth(), frame:GetHeight()
    -- Restricted content can make tooltip size secret. Keep the suite corner.
    if OneWoW.Restriction.IsSecretValue(w) or OneWoW.Restriction.IsSecretValue(h) then
        return want
    end
    if not w or not h or w < 4 or h < 4 then return want end
    local limit = math.floor(math.min(w, h) / 2) - 1
    if limit < 2 then limit = 2 end
    if want > limit then return limit end
    return want
end

--- Suite corner for a frame. `Constants.GUI.CORNER_RADIUS`, fitted when the
--- frame is shorter than that so the slices do not overlap.
---@param frame Frame|nil
---@return number
function OneWoW_GUI:GetCornerRadius(frame)
    local want = self.Constants.GUI.CORNER_RADIUS
    if not frame then
        return want
    end
    return FitRadius(frame, want)
end

--- Top band inside a rounded parent. `inset` is how far the band sits inside
--- the parent (title bars use 1). Top corners share the parent's corner center.
--- Leave one pixel each for the middle strip and the square bottom edge.
---@param frame Frame
---@param box OneWoWRoundBox
---@param inset number|nil
function OneWoW_GUI:LayoutCornerCap(frame, box, inset)
    local pad = inset
    if pad == nil then pad = 1 end
    local outer = self:GetCornerRadius(frame:GetParent())
    local inner = outer - pad
    if inner < 1 then inner = 1 end
    local h = frame:GetHeight()
    if h and not OneWoW.Restriction.IsSecretValue(h) and h > 0 then
        inner = math.min(inner, math.max(1, math.floor(h) - 2))
    end
    box:Layout(inner, 0, 0, 0)
end

--- Filled top band at the suite corner. Later SetBackdropColor tints the band.
---@param frame Frame
---@param fillKey string|nil
---@param inset number|nil
---@return OneWoWRoundBox
function OneWoW_GUI:PaintCornerCap(frame, fillKey, inset)
    local box = frame._cornerCap
    if not box then
        if inset == nil then inset = 1 end
        box = self:PaintRoundBox(frame, 1, fillKey, 1, "BACKGROUND", -6)
        frame._cornerCap = box
        frame._capInset = inset
        local function layout()
            OneWoW_GUI:LayoutCornerCap(frame, box, frame._capInset)
        end
        layout()
        frame:HookScript("OnSizeChanged", layout)
        local parent = frame:GetParent()
        if parent then
            parent:HookScript("OnSizeChanged", layout)
        end
        function frame:SetBackdropColor(r, g, b, a)
            self._capR, self._capG, self._capB, self._capA = r, g, b, a or 1
            box:SetRGBA(r, g, b, self._capA)
        end
        function frame:GetBackdropColor()
            return self._capR or 0, self._capG or 0, self._capB or 0, self._capA or 1
        end
        function frame:SetBackdropBorderColor() end
        function frame:GetBackdropBorderColor()
            return 0, 0, 0, 0
        end
        function frame:SetBackdrop() end
    elseif fillKey then
        box:SetFillKey(fillKey)
    end
    if inset ~= nil then
        frame._capInset = inset
        OneWoW_GUI:LayoutCornerCap(frame, box, inset)
    end
    return box
end

--- Filled disc at the suite corner. Refits when the frame changes size.
---@param frame Frame
---@param fillKey string|nil
---@param alpha number|nil
---@param layer string|nil
---@param sublevel number|nil
---@return OneWoWRoundBox
function OneWoW_GUI:PaintStandardBox(frame, fillKey, alpha, layer, sublevel)
    local box = self:PaintRoundBox(frame, self:GetCornerRadius(frame), fillKey, alpha, layer, sublevel)
    frame:HookScript("OnSizeChanged", function(region)
        box:Layout(OneWoW_GUI:GetCornerRadius(region), 0, 0)
    end)
    return box
end

--- Shared chrome for every suite frame. Replaces the tooltip border and the
--- square 1px edge. Later SetBackdropColor / SetBackdropBorderColor retint the
--- disc, so existing hover and theme calls keep working.
---@param frame Frame
---@param backdrop table|nil
---@param role "window"|"menu"|"panel"|"fill"|nil
function OneWoW_GUI:ApplyRoundChrome(frame, backdrop, role)
    role = role or RoundRoleFor(backdrop)
    local spec = ROUND_ROLES[role] or ROUND_ROLES.panel
    roundFrames[frame] = true
    local chrome = frame._roundChrome
    if not chrome then
        chrome = { role = role, spec = spec }
        frame._roundChrome = chrome
        local radius = OneWoW_GUI:GetCornerRadius(frame)
        if spec.noEdge then
            chrome.box = OneWoW_GUI:PaintRoundBox(frame, radius, nil, spec.alpha, "BACKGROUND", -6)
        else
            chrome.surface = OneWoW_GUI:PaintRoundSurface(frame, radius, "BG_PRIMARY", spec.alpha)
        end
        local fillR, fillG, fillB, fillA = 0, 0, 0, spec.alpha
        local edgeR, edgeG, edgeB, edgeA = 0, 0, 0, spec.alpha
        function frame:SetBackdropColor(r, g, b, a)
            fillR, fillG, fillB, fillA = r, g, b, a or 1
            if chrome.box then
                chrome.box:SetRGBA(fillR, fillG, fillB, fillA)
            elseif chrome.surface then
                chrome.surface:SetFillRGBA(fillR, fillG, fillB, fillA)
                if chrome.borderSet then
                    chrome.surface:SetEdgeRGBA(edgeR, edgeG, edgeB, edgeA)
                end
            end
        end
        function frame:GetBackdropColor()
            return fillR, fillG, fillB, fillA
        end
        function frame:SetBackdropBorderColor(r, g, b, a)
            chrome.borderSet = true
            edgeR, edgeG, edgeB, edgeA = r, g, b, a or 1
            if chrome.surface then
                chrome.surface:SetEdgeRGBA(edgeR, edgeG, edgeB, edgeA)
            end
        end
        function frame:GetBackdropBorderColor()
            return edgeR, edgeG, edgeB, edgeA
        end
        function frame:SetBackdrop(nextBackdrop)
            if frame._roundApplying then return end
            local nextRole = RoundRoleFor(nextBackdrop)
            if nextRole ~= chrome.role then
                frame._roundApplying = true
                OneWoW_GUI:ApplyRoundChrome(frame, nextBackdrop, nextRole)
                frame._roundApplying = false
            end
        end
        frame:HookScript("OnSizeChanged", function()
            if frame._roundChrome then frame._roundChrome:Fit() end
        end)
    end
    chrome.role = role
    chrome.spec = spec
    function chrome:Fit()
        local radius = OneWoW_GUI:GetCornerRadius(frame)
        if chrome.surface then
            chrome.surface:Layout(radius)
        elseif chrome.box then
            chrome.box:Layout(radius, 0, 0)
        end
        LayoutShadow(frame, chrome, spec)
    end
    chrome:Fit()
end

local function hideTexture(texture)
    if texture then texture:SetAlpha(0) end
end

--- 32 x 19 pill used in place of the square checkbox art.
---@param cb CheckButton
function OneWoW_GUI:PaintRoundSwitch(cb)
    hideTexture(cb:GetNormalTexture())
    hideTexture(cb:GetPushedTexture())
    hideTexture(cb:GetHighlightTexture())
    hideTexture(cb:GetCheckedTexture())
    hideTexture(cb:GetDisabledTexture())
    hideTexture(cb:GetDisabledCheckedTexture())

    local track = OneWoW_GUI:PaintRoundBox(cb, 9.5, nil, 1, "BACKGROUND", -5)
    local knob = cb:CreateTexture(nil, "ARTWORK")
    knob:SetTexture(CIRCLE)

    local function paint()
        local offset = OneWoW_GUI:GetFontSizeOffset() or 0
        local h = math.max(16, 19 + math.floor(offset * 0.65))
        local w = math.max(26, 32 + offset)
        local knobSize = math.max(10, h - 5)
        cb:SetSize(w, h)
        knob:SetSize(knobSize, knobSize)
        if track.Layout then
            track:Layout(h / 2, 0, 0)
        end
        local on = cb:GetChecked() and true or false
        local travel = w - knobSize - 5
        if travel < 2 then travel = 2 end
        knob:ClearAllPoints()
        if on then
            local r, g, b = OneWoW_GUI:GetThemeColor("BG_FEATURES_ENABLED")
            track:SetRGBA(r, g, b, 1)
            knob:SetVertexColor(1, 1, 1, 1)
            knob:SetPoint("LEFT", travel, 0)
        else
            local r, g, b = OneWoW_GUI:GetThemeColor("BG_PRIMARY")
            local lift = 0.13
            track:SetRGBA(r + (1 - r) * lift, g + (1 - g) * lift, b + (1 - b) * lift, 1)
            local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
            knob:SetVertexColor(mr, mg, mb, 1)
            knob:SetPoint("LEFT", 2.5, 0)
        end
    end
    OneWoW_GUI:AddFontReflow(cb, paint)
    local setChecked = cb.SetChecked
    function cb:SetChecked(on)
        setChecked(self, on)
        paint()
    end
    -- CheckButton flips its flag before OnClick and does not call SetChecked.
    -- SetScript replaces OnClick and drops a HookScript, so the paint stays
    -- inside the OnClick this widget owns.
    local userClick = cb:GetScript("OnClick")
    local function dispatchClick(self, button, down)
        if userClick then
            userClick(self, button, down)
        end
        paint()
    end
    local setScript = cb.SetScript
    setScript(cb, "OnClick", dispatchClick)
    function cb:SetScript(script, handler)
        if script == "OnClick" then
            userClick = handler
            setScript(self, "OnClick", dispatchClick)
            return
        end
        setScript(self, script, handler)
    end
    OneWoW_GUI:BindThemePainter(cb, paint)
    paint()
end

--- Track, fill, and round thumb for a Slider. Creates Low/High labels when the
--- Blizzard slider template is not used.
---@param slider Slider
function OneWoW_GUI:SkinRoundSlider(slider)
    for _, region in ipairs({ slider:GetRegions() }) do
        if region.GetObjectType and region:GetObjectType() == "Texture" then
            region:Hide()
        end
    end
    local width = slider:GetWidth()
    if not width or width < 20 then width = 200 end
    local track = CreateFrame("Frame", nil, slider)
    track:SetPoint("LEFT", 0, 0)
    track:SetPoint("RIGHT", 0, 0)
    track:SetHeight(4)
    local trackBox = OneWoW_GUI:PaintRoundBox(track, 2, nil, 1, "BACKGROUND", -4, "circle", slider)
    local fill = CreateFrame("Frame", nil, slider)
    fill:SetPoint("LEFT", track, "LEFT")
    fill:SetHeight(4)
    local fillBox = OneWoW_GUI:PaintRoundBox(fill, 2, nil, 1, "BACKGROUND", -3, "circle", slider)

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(CIRCLE)
    thumb:SetSize(15, 15)
    slider:SetThumbTexture(thumb)
    local shadow = slider:CreateTexture(nil, "ARTWORK")
    shadow:SetTexture(SOFT)
    shadow:SetSize(26, 26)
    shadow:SetPoint("CENTER", thumb, "CENTER", 0, -1)
    shadow:SetVertexColor(0, 0, 0, 0.6)
    TrackThumbShadow(shadow)

    local function paintFill()
        local lo, hi = slider:GetMinMaxValues()
        local value = slider:GetValue() or lo
        local span = hi - lo
        local t = span == 0 and 0 or (value - lo) / span
        local w = slider:GetWidth()
        if not w or w < 20 then w = width end
        fill:SetWidth(math.max(2, t * (w - 15) + 7.5))
    end
    local function paintTheme()
        local r, g, b = OneWoW_GUI:GetThemeColor("BG_PRIMARY")
        local lift = 0.13
        trackBox:SetRGBA(r + (1 - r) * lift, g + (1 - g) * lift, b + (1 - b) * lift, 1)
        local ar, ag, ab = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        fillBox:SetRGBA(ar, ag, ab, 1)
    end
    OneWoW_GUI:BindThemePainter(slider, function()
        paintTheme()
        paintFill()
    end)
    slider:HookScript("OnValueChanged", paintFill)
    slider:HookScript("OnSizeChanged", paintFill)

    slider:EnableMouseWheel(true)
    slider:SetScript("OnMouseWheel", function(myself, delta)
        local host = myself:GetParent()
        while host do
            local handler = host:GetScript("OnMouseWheel")
            if handler and handler ~= myself:GetScript("OnMouseWheel") then
                return handler(host, delta)
            end
            host = host:GetParent()
        end
    end)

    if not slider.Low then
        slider.Low = OneWoW_GUI:CreateFS(slider, 10)
        slider.Low:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -1)
        OneWoW_GUI:BindThemeColor(slider.Low, "text", "TEXT_MUTED")
    end
    if not slider.High then
        slider.High = OneWoW_GUI:CreateFS(slider, 10)
        slider.High:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", 0, -1)
        OneWoW_GUI:BindThemeColor(slider.High, "text", "TEXT_MUTED")
    end
    paintFill()
end

--- Soft shadow. `spread` is how far it extends past the frame. `dy` drops it.
---@param frame Frame
---@param spread number
---@param dy number
---@param alpha number|nil
---@return OneWoWRoundBox
function OneWoW_GUI:PaintRoundShadow(frame, spread, dy, alpha)
    alpha = alpha or 0.5
    local radius, inset = ShadowGeometry(frame, spread)
    local box = OneWoW_GUI:PaintRoundBox(frame, radius, nil, alpha, "BACKGROUND", -8, "soft")
    box:SetRGBA(0, 0, 0, alpha)
    box:Layout(radius, inset, dy)
    if not frame._roundChrome then
        frame:HookScript("OnSizeChanged", function(region)
            local fitted, offset = ShadowGeometry(region, spread)
            box:Layout(fitted, offset, dy)
        end)
    end
    dropShadowBoxes[box] = frame
    if not OneWoW_GUI:DropShadowsEnabled() then
        box:SetShown(false)
    end
    return box
end

function OneWoW_GUI:ApplyDropShadows()
    local on = self:DropShadowsEnabled()
    for frame in pairs(roundFrames) do
        local chrome = frame._roundChrome
        if chrome then
            LayoutShadow(frame, chrome, chrome.spec)
        end
    end
    for box, frame in pairs(dropShadowBoxes) do
        local chrome = frame and frame._roundChrome
        if not (chrome and chrome.shadow == box) then
            box:SetShown(on)
        end
    end
    for texture in pairs(thumbShadows) do
        texture:SetShown(on)
    end
end

--- Slider: 4px track, accent fill, 15px round thumb. Wheel scrolls the parent.
--- `onChange(value)` runs while the thumb is dragged or set from code.
---@param parent Frame
---@param width number
---@param lo number
---@param hi number
---@param defaultValue number|nil
---@return Slider
function OneWoW_GUI:CreateRoundSlider(parent, width, lo, hi, defaultValue)
    local slider = CreateFrame("Slider", nil, parent)
    slider:SetOrientation("HORIZONTAL")
    slider:SetSize(width, 18)
    slider:SetMinMaxValues(lo, hi)
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)

    slider:EnableMouseWheel(true)
    slider:SetScript("OnMouseWheel", function(myself, delta)
        local host = myself:GetParent()
        while host do
            local handler = host:GetScript("OnMouseWheel")
            if handler then
                return handler(host, delta)
            end
            host = host:GetParent()
        end
    end)
    slider:HookScript("OnMouseDown", function(myself)
        myself.held = true
    end)
    slider:HookScript("OnMouseUp", function(myself)
        myself.held = nil
    end)

    local setValue = slider.SetValue
    function slider:SetValue(value)
        self.fromCode = true
        setValue(self, value)
        self.fromCode = nil
        self.last = value
    end

    local track = CreateFrame("Frame", nil, slider)
    track:SetPoint("LEFT", 0, 0)
    track:SetPoint("RIGHT", 0, 0)
    track:SetHeight(4)
    local trackBox = OneWoW_GUI:PaintRoundBox(track, 2, nil, 1, "BACKGROUND", -4, "circle", slider)

    local fill = CreateFrame("Frame", nil, slider)
    fill:SetPoint("LEFT", track, "LEFT")
    fill:SetHeight(4)
    local fillBox = OneWoW_GUI:PaintRoundBox(fill, 2, nil, 1, "BACKGROUND", -3, "circle", slider)

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(CIRCLE)
    thumb:SetSize(15, 15)
    slider:SetThumbTexture(thumb)

    local shadow = slider:CreateTexture(nil, "ARTWORK")
    shadow:SetTexture(SOFT)
    shadow:SetSize(26, 26)
    shadow:SetPoint("CENTER", thumb, "CENTER", 0, -1)
    shadow:SetVertexColor(0, 0, 0, 0.6)
    TrackThumbShadow(shadow)

    local function liveWidth()
        local w = slider:GetWidth()
        if not w or w < 20 then return width end
        return w
    end

    local function paintFill(value)
        local span = hi - lo
        local t = span == 0 and 0 or (value - lo) / span
        local trackW = liveWidth()
        fill:SetWidth(math.max(2, t * (trackW - 15) + 7.5))
    end

    local function paintTheme()
        local r, g, b = OneWoW_GUI:GetThemeColor("BG_PRIMARY")
        local lift = 0.13
        trackBox:SetRGBA(r + (1 - r) * lift, g + (1 - g) * lift, b + (1 - b) * lift, 1)
        local ar, ag, ab = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        fillBox:SetRGBA(ar, ag, ab, 1)
    end
    OneWoW_GUI:BindThemePainter(slider, paintTheme)

    slider:SetScript("OnValueChanged", function(myself, value)
        if not myself.held and not myself.fromCode and myself.last and value ~= myself.last then
            return myself:SetValue(myself.last)
        end
        myself.last = value
        paintFill(value)
        if myself.onChange then
            myself.onChange(value)
        end
    end)
    paintFill(defaultValue or lo)

    local function endpoint(value, point, rel, x)
        local label = OneWoW_GUI:CreateFS(slider, 10)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_MUTED")
        label:SetPoint(point, slider, rel, x, -1)
        label:SetText(value)
        return label
    end
    slider.Low = endpoint(lo, "TOPLEFT", "BOTTOMLEFT", 0)
    slider.High = endpoint(hi, "TOPRIGHT", "BOTTOMRIGHT", 0)

    -- A default between the ends stays put, so the thumb can leave it and come back.
    local defaultMark
    if defaultValue ~= nil and defaultValue ~= lo and defaultValue ~= hi then
        defaultMark = OneWoW_GUI:CreateFS(slider, 10)
        OneWoW_GUI:BindThemeColor(defaultMark, "text", "TEXT_ACCENT")
        defaultMark:SetText(defaultValue)
        slider.Default = defaultMark
    end

    local valueLabel = OneWoW_GUI:CreateFS(slider, 10)
    OneWoW_GUI:BindThemeColor(valueLabel, "text", "TEXT_ACCENT")
    slider.valueLabel = valueLabel

    local function placeDefault()
        if not defaultMark then return end
        local span = hi - lo
        local trackW = liveWidth()
        local x = span == 0 and 0 or (defaultValue - lo) / span * (trackW - 15) + 7.5
        defaultMark:ClearAllPoints()
        defaultMark:SetPoint("TOP", slider, "BOTTOMLEFT", x, -1)
    end

    local function placeValue(value)
        local parked = value == lo or value == hi or value == defaultValue
        valueLabel:SetShown(not parked)
        if parked then return end
        local text = slider.formatValue and slider.formatValue(value) or tostring(value)
        valueLabel:SetText(text)
        local span = hi - lo
        local trackW = liveWidth()
        local x = span == 0 and 0 or (value - lo) / span * (trackW - 15) + 7.5
        valueLabel:ClearAllPoints()
        valueLabel:SetPoint("TOP", slider, "BOTTOMLEFT", x, -1)
    end
    slider.PlaceValue = placeValue

    slider:HookScript("OnValueChanged", function(_, value)
        placeValue(value)
    end)
    slider:HookScript("OnSizeChanged", function(myself)
        local value = myself:GetValue() or lo
        paintFill(value)
        placeDefault()
        placeValue(value)
    end)
    placeDefault()
    placeValue(defaultValue or lo)

    self:NoteBuiltWidget("controls", "Slider", function(parent)
        return self:CreateRoundSlider(parent, width, lo, hi, defaultValue)
    end)
    return slider
end

local fades = {}
local fadeRunner = CreateFrame("Frame")
fadeRunner:Hide()

local function FadeTick()
    local now = GetTime()
    local alive = false
    for frame, info in pairs(fades) do
        local p = (now - info.t0) / info.dur
        if p >= 1 then
            frame:SetAlpha(1)
            fades[frame] = nil
        else
            frame:SetAlpha(p)
            alive = true
        end
    end
    if not alive then
        fadeRunner:SetScript("OnUpdate", nil)
        fadeRunner:Hide()
    end
end

--- Quick fade, 0.16s, the same open as their window.
---@param frame Frame
---@param duration number|nil
function OneWoW_GUI:FadeIn(frame, duration)
    if not frame then return end
    frame:SetAlpha(0)
    fades[frame] = { t0 = GetTime(), dur = duration or 0.16 }
    fadeRunner:Show()
    fadeRunner:SetScript("OnUpdate", FadeTick)
end

local function SkinOwnerTooltip(tip)
    if not tip or tip:IsForbidden() then return end
    local data = tip:GetTooltipData()
    if data and data.type == Enum.TooltipDataType.Item then
        if tip.NineSlice then tip.NineSlice:Show() end
        return
    end
    if tip.NineSlice then tip.NineSlice:Hide() end
    if not tip._roundChrome then
        OneWoW_GUI:ApplyRoundChrome(tip, nil, "menu")
    end
end

hooksecurefunc(GameTooltip, "Show", SkinOwnerTooltip)

--- Four straight edges around a square host. Round chrome would curve the corners.
--- `SetThickness` lays the edges out. `SetEdgeColor` paints them. The caller anchors the frame.
---@param parent Frame
---@param options table|nil { name?: string, thickness?: number }
---@return Frame
function OneWoW_GUI:CreateSquareEdgeRing(parent, options)
    options = options or {}
    local frame = CreateFrame("Frame", options.name, parent)
    local edges = {}
    for i = 1, 4 do
        edges[i] = frame:CreateTexture(nil, "BORDER")
    end
    frame.edges = edges

    function frame:SetThickness(bw)
        bw = bw or 1
        if bw < 1 then bw = 1 end
        local top, right, bottom, left = edges[1], edges[2], edges[3], edges[4]
        top:ClearAllPoints()
        top:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
        top:SetHeight(bw)
        bottom:ClearAllPoints()
        bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
        bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        bottom:SetHeight(bw)
        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", top, "BOTTOMLEFT", 0, 0)
        left:SetPoint("BOTTOMLEFT", bottom, "TOPLEFT", 0, 0)
        left:SetWidth(bw)
        right:ClearAllPoints()
        right:SetPoint("TOPRIGHT", top, "BOTTOMRIGHT", 0, 0)
        right:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT", 0, 0)
        right:SetWidth(bw)
    end

    function frame:SetEdgeColor(r, g, b, a)
        for i = 1, 4 do
            edges[i]:SetColorTexture(r, g, b, a or 1)
        end
    end

    frame:SetThickness(options.thickness or 1)
    return frame
end
