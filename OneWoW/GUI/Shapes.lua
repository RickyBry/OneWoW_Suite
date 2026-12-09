-- ============================================================================
-- Round surfaces
-- ============================================================================
-- Same construction as a disc cut into nine slices. The art is a 64px disc
-- (Media/ui-round.tga). The center strip is one texel wide (2/128 of the
-- texture) so it stretches, and each corner keeps a quarter of the disc.
-- Media/ui-round-soft.tga is that disc blurred, used for the drop shadow.
--
-- The 1px edge is the fill lifted 13% toward white. That is a hairline on a
-- dark theme color. Vertex alpha is the caller's, so a theme color's own
-- alpha is not applied a second time.
-- ============================================================================

local OneWoW_GUI = OneWoW_GUI

local MEDIA = OneWoW_GUI.Constants.MEDIA_BASE
local CIRCLE = MEDIA .. "ui-round.tga"
local SOFT = MEDIA .. "ui-round-soft.tga"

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

local function LayoutSlices(slices, frame, radius, inset, dy)
    local o = inset or 0
    local y = dy or 0
    for _, index in ipairs({ 1, 3, 7, 9 }) do
        slices[index]:ClearAllPoints()
        slices[index]:SetSize(radius, radius)
    end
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
---@field Layout fun(self: OneWoWRoundBox, radius: number, inset: number|nil, dy: number|nil)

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

    function box:Layout(r, inset, dy)
        LayoutSlices(slices, frame, r, inset, dy)
    end

    function box:SetRGBA(r, g, b, a)
        TintSlices(slices, r, g, b, a)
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

--- Filled disc with a 1px edge. The edge is the fill lifted 13% toward white.
---@param frame Frame
---@param radius number
---@param fillKey string
---@param alpha number|nil
---@return OneWoWRoundSurface
function OneWoW_GUI:PaintRoundSurface(frame, radius, fillKey, alpha)
    alpha = alpha or 1
    local edge = OneWoW_GUI:PaintRoundBox(frame, radius, nil, alpha, "BACKGROUND", -7)
    local fill = OneWoW_GUI:PaintRoundBox(frame, radius - 1, nil, alpha, "BACKGROUND", -6)
    fill:Layout(radius - 1, 1, 0)

    local surface = {
        fillKey = fillKey,
        alpha = alpha,
    }

    local function apply()
        local r, g, b = OneWoW_GUI:GetThemeColor(surface.fillKey)
        fill:SetRGBA(r, g, b, surface.alpha)
        local lift = 0.13
        edge:SetRGBA(r + (1 - r) * lift, g + (1 - g) * lift, b + (1 - b) * lift, surface.alpha)
    end

    function surface:SetFillKey(key)
        self.useKey = true
        self.fillKey = key
        apply()
    end

    function surface:SetShown(shown)
        fill:SetShown(shown)
        edge:SetShown(shown)
    end

    function surface:Layout(radius)
        edge:Layout(radius, 0, 0)
        local inner = radius - 1
        if inner < 1 then inner = 1 end
        fill:Layout(inner, 1, 0)
    end

    function surface:SetFillRGBA(r, g, b, a)
        surface.useKey = false
        fill:SetRGBA(r, g, b, a)
    end

    function surface:SetEdgeRGBA(r, g, b, a)
        edge:SetRGBA(r, g, b, a)
    end

    OneWoW_GUI:BindThemePainter(frame, function()
        if surface.useKey ~= false then apply() end
    end)
    return surface
end

local ROUND_ROLES = {
    window = { radius = 16, alpha = 0.97, shadow = 26, dy = 12, shadowAlpha = 0.55 },
    menu   = { radius = 9,  alpha = 0.98, shadow = 14, dy = 6,  shadowAlpha = 0.5 },
    panel  = { radius = 9,  alpha = 1 },
    fill   = { radius = 6,  alpha = 1, noEdge = true },
}

local function RoundRoleFor(backdrop)
    local constants = OneWoW_GUI.Constants
    if backdrop == constants.BACKDROP_SOFT then return "window" end
    if backdrop == constants.BACKDROP_SIMPLE or backdrop == constants.BACKDROP_EDGE then return "fill" end
    return "panel"
end

local function FitRadius(frame, want)
    local w, h = frame:GetWidth(), frame:GetHeight()
    if not w or not h or w < 4 or h < 4 then return want end
    local limit = math.floor(math.min(w, h) / 2) - 1
    if limit < 2 then limit = 2 end
    if want > limit then return limit end
    return want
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
    local chrome = frame._roundChrome
    if not chrome then
        chrome = { role = role, spec = spec }
        frame._roundChrome = chrome
        if spec.noEdge then
            chrome.box = OneWoW_GUI:PaintRoundBox(frame, spec.radius, nil, spec.alpha, "BACKGROUND", -6)
        else
            if spec.shadow then
                chrome.shadow = OneWoW_GUI:PaintRoundShadow(frame, spec.shadow, spec.dy, spec.shadowAlpha)
            end
            chrome.surface = OneWoW_GUI:PaintRoundSurface(frame, spec.radius, "BG_PRIMARY", spec.alpha)
        end
        local fillR, fillG, fillB, fillA = 0, 0, 0, spec.alpha
        local edgeR, edgeG, edgeB, edgeA = 0, 0, 0, spec.alpha
        function frame:SetBackdropColor(r, g, b, a)
            fillR, fillG, fillB, fillA = r, g, b, a or 1
            if chrome.box then
                chrome.box:SetRGBA(fillR, fillG, fillB, fillA)
            elseif chrome.surface then
                chrome.surface:SetFillRGBA(fillR, fillG, fillB, fillA)
                if not chrome.borderSet then
                    local lift = 0.13
                    edgeR = fillR + (1 - fillR) * lift
                    edgeG = fillG + (1 - fillG) * lift
                    edgeB = fillB + (1 - fillB) * lift
                    edgeA = fillA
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
        local radius = FitRadius(frame, spec.radius)
        if chrome.surface then
            chrome.surface:Layout(radius)
        elseif chrome.box then
            chrome.box:Layout(radius, 0, 0)
        end
        if spec.shadow and not chrome.shadow then
            chrome.shadow = OneWoW_GUI:PaintRoundShadow(frame, spec.shadow, spec.dy, spec.shadowAlpha)
        end
        if chrome.shadow and spec.shadow then
            local spread = spec.shadow
            local w, h = frame:GetWidth(), frame:GetHeight()
            if w and h and w > 4 and h > 4 then
                local maxSpread = math.floor((math.min(w, h) - 2) / 4)
                if maxSpread < 1 then maxSpread = 1 end
                if spread > maxSpread then spread = maxSpread end
            end
            chrome.shadow:Layout(spread * 2, -spread, spec.dy)
        end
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

    cb:SetSize(32, 19)
    local track = OneWoW_GUI:PaintRoundBox(cb, 9.5, nil, 1, "BACKGROUND", -5)
    local knob = cb:CreateTexture(nil, "ARTWORK")
    knob:SetTexture(CIRCLE)
    knob:SetSize(14, 14)

    local function paint()
        local on = cb:GetChecked() and true or false
        if on then
            local r, g, b = OneWoW_GUI:GetThemeColor("BG_FEATURES_ENABLED")
            track:SetRGBA(r, g, b, 1)
            knob:SetVertexColor(1, 1, 1, 1)
            knob:ClearAllPoints()
            knob:SetPoint("LEFT", 15.5, 0)
        else
            local r, g, b = OneWoW_GUI:GetThemeColor("BG_PRIMARY")
            local lift = 0.13
            track:SetRGBA(r + (1 - r) * lift, g + (1 - g) * lift, b + (1 - b) * lift, 1)
            local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
            knob:SetVertexColor(mr, mg, mb, 1)
            knob:ClearAllPoints()
            knob:SetPoint("LEFT", 2.5, 0)
        end
    end
    local setChecked = cb.SetChecked
    function cb:SetChecked(on)
        setChecked(self, on)
        paint()
    end
    -- The widget flips its checked state before OnClick, and that path does
    -- not call SetChecked, so the pill has to repaint from the click itself.
    cb:HookScript("OnClick", function()
        paint()
    end)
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
    local box = OneWoW_GUI:PaintRoundBox(frame, spread * 2, nil, alpha, "BACKGROUND", -8, "soft")
    box:SetRGBA(0, 0, 0, alpha)
    box:Layout(spread * 2, -spread, dy)
    return box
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

    local function paintFill(value)
        local span = hi - lo
        local t = span == 0 and 0 or (value - lo) / span
        fill:SetWidth(math.max(2, t * (width - 15) + 7.5))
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
    paintFill(lo)

    local function tick(value, key)
        local label = OneWoW_GUI:CreateFS(slider, 10)
        OneWoW_GUI:BindThemeColor(label, "text", key)
        local x = (hi == lo) and 0 or (value - lo) / (hi - lo) * (width - 15) + 7.5
        if value == lo then
            label:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -1)
        elseif value == hi then
            label:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", 0, -1)
        else
            label:SetPoint("TOP", slider, "BOTTOMLEFT", x, -1)
        end
        label:SetText(value)
    end
    tick(lo, "TEXT_MUTED")
    tick(hi, "TEXT_MUTED")
    if defaultValue and defaultValue ~= lo and defaultValue ~= hi then
        tick(defaultValue, "TEXT_ACCENT")
    end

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
