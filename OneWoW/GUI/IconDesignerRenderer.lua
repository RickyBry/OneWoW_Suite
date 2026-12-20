-- ============================================================================
-- Icon Designer renderer
-- ============================================================================
-- Each plane moves its artwork and mask together. Resting transforms belong
-- to the texture; native animations on the plane leave those transforms intact.

local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants
local layers = { "background", "icon", "frame" }
local masks = {
    circle = C.UI_TGA .. "ui-round.tga",
    square = "Interface\\Buttons\\WHITE8x8",
}

local function SetShape(plane, shape, canvasSize)
    -- Oversized artwork zooms inside the disc instead of growing the mask
    -- past the canvas and bringing the square corners back.
    local side = shape == "circle" and math.min(plane.side, canvasSize) or plane.side
    if plane.shape == shape and plane.maskSide == side then return end
    if masks[shape] then
        if not plane.mask then
            plane.mask = plane:CreateMaskTexture()
            plane.mask:SetPoint("CENTER", plane)
        end
        plane.mask:SetSize(side, side)
        if plane.shape ~= shape then
            plane.mask:SetTexture(masks[shape], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        end
        if not masks[plane.shape] then
            plane.art:AddMaskTexture(plane.mask)
        end
    elseif masks[plane.shape] then
        plane.art:RemoveMaskTexture(plane.mask)
    end
    plane.shape, plane.maskSide = shape, side
end

local function SetArtwork(plane, layer, entry, style, side)
    local art = plane.art
    if entry.atlas then
        -- Explicitly restore the atlas rectangle even when reusing the same atlas.
        art:SetAtlas(entry.atlas, false, nil, true)
    else
        art:SetTexture(entry.texture)
        art:SetTexCoord(0, 1, 0, 1)
    end
    if entry.atlas or plane.sliced then art:ClearTextureSlice() end
    local trim = layer == "icon" and style.shape == "square"
    if style.flipX or style.flipY or trim then
        local left, top, _, bottom, right = art:GetTexCoord()
        if trim then
            local dx, dy = (right - left) * 0.07, (bottom - top) * 0.07
            left, right, top, bottom = left + dx, right - dx, top + dy, bottom - dy
        end
        if style.flipX then left, right = right, left end
        if style.flipY then top, bottom = bottom, top end
        art:SetTexCoord(left, right, top, bottom)
    end

    -- Nine-slice preserves square corners, not arcs. The outer anchors stay
    -- fixed while the texture scale changes the width of the unstretched edges.
    if layer == "frame" and style.thickness ~= 1 and entry.atlas
        and entry.atlas:find("^auctionhouse%-itemicon%-border%-") then
        local width = C_Texture.GetAtlasInfo(entry.atlas).width
        local margin = math.floor(width * 0.2)
        art:SetTextureSliceMargins(margin, margin, margin, margin)
        art:SetScale(side * style.thickness / width)
        plane.sliced = true
    elseif plane.sliced then
        art:SetScale(1)
        plane.sliced = false
    end
    art:SetRotation(math.rad(style.angle))
    art:SetBlendMode(style.blend)
end

local accents = { theme = "ACCENT_PRIMARY", theme2 = "ACCENT_SECONDARY" }
local function PaintAccent(art)
    local r, g, b = OneWoW_GUI:GetThemeColor(art.accentKey)
    art:SetVertexColor(r, g, b, 1)
end

local function SetColor(plane, style, context)
    local art = plane.art
    local accent = accents[style.color]
    if accent then
        art:SetDesaturated(true)
        art.accentKey = accent
        OneWoW_GUI:BindThemePainter(art, PaintAccent)
        return
    end
    if art.accentKey then
        OneWoW_GUI:UnbindThemeSubtree(art)
        art.accentKey = nil
    end
    local rgb
    if style.color == "custom" then
        rgb = style.tint
    elseif style.color ~= "original" and context then
        rgb = context[style.color]
    end
    art:SetDesaturated(rgb ~= nil)
    if rgb then
        art:SetVertexColor(rgb[1], rgb[2], rgb[3], 1)
    else
        art:SetVertexColor(1, 1, 1, 1)
    end
end

-- Each family reuses one two-stage loop. Parallel channels share the stage
-- duration; only the return stage holds at rest for the requested delay.
local function Channel(group, kind, order)
    local anim = group:CreateAnimation(kind)
    anim:SetOrder(order)
    return anim
end

local function Loop(plane, target, family, first, second, duration, style, smoothing)
    local loop = plane[family]
    if not loop then
        local group = target:CreateAnimationGroup()
        group:SetLooping("REPEAT")
        loop = { group = group, Channel(group, first, 1), Channel(group, first, 2) }
        if second then
            loop[3] = Channel(group, second, 1)
            loop[4] = Channel(group, second, 2)
        end
        plane[family] = loop
    end
    local half = duration / (2 * style.speed)
    for i, anim in ipairs(loop) do
        anim:SetDuration(half)
        anim:SetSmoothing(i <= 2 and smoothing or "NONE")
    end
    loop[2]:SetEndDelay(style.delay)
    plane.active = loop.group
    return loop
end

local function Zoom(loop, scale)
    loop[1]:SetScale(scale, scale)
    loop[2]:SetScale(1 / scale, 1 / scale)
end

local function Fade(outward, back, from, to)
    outward:SetFromAlpha(from)
    outward:SetToAlpha(to)
    back:SetFromAlpha(to)
    back:SetToAlpha(from)
end

local function Glint(plane, style, side, direction)
    if not plane.glint then
        plane.glintHost = OneWoW_GUI:CreateLayoutFrame(plane, { width = side, height = side })
        plane.glintHost:SetPoint("CENTER")
        plane.glint = plane.glintHost:CreateTexture(nil, "OVERLAY")
        plane.glint:SetBlendMode("ADD")
        plane.glint:SetAlpha(0)
    end
    local glint = plane.glint
    plane.glintHost:SetSize(side, side)
    glint:ClearAllPoints()
    if style.effect == "sparkle" then
        glint:SetTexture(C.MEDIA_BASE .. "OneWoW_QoL\\cursorenhancer\\sparkle.tga")
        glint:SetSize(side * 0.42, side * 0.42)
        glint:SetPoint("CENTER", plane.glintHost, "CENTER", side * 0.24, side * 0.24)
        glint:SetRotation(0)
        local loop = Loop(plane, glint, "sparkle", "Alpha", "Rotation", 1.2, style, "IN_OUT")
        Fade(loop[1], loop[2], 0, style.intensity)
        loop[3]:SetDegrees(90 * direction)
        loop[4]:SetDegrees(90 * direction)
    else
        glint:SetTexture(C.UI_TGA .. "ui-round-soft.tga")
        glint:SetSize(side * 0.25, side * 0.95)
        glint:SetPoint("CENTER", plane.glintHost, "CENTER", -side * 0.45 * direction, 0)
        glint:SetRotation(-0.3)
        local loop = Loop(plane, glint, "shimmer", "Alpha", "Translation", 1.5, style, "IN_OUT")
        Fade(loop[1], loop[2], 0, style.intensity * 0.65)
        loop[3]:SetOffset(side * 0.45 * direction, 0)
        loop[4]:SetOffset(side * 0.45 * direction, 0)
    end
    plane.useGlint = true
end

local travel = { bounce = 0.7, shake = 0.24, float = 2.8 }
local light = { pulse = 1.2, fade = 2.2, flash = 0.8, breathe = 3.2 }

local function Animate(plane, style, size, side)
    local effect, amount = style.effect, style.intensity
    local direction = style.reverse and -1 or 1
    if effect == "sparkle" or effect == "shimmer" then
        Glint(plane, style, side, direction)
    elseif travel[effect] then
        local smoothing = effect == "bounce" and "OUT" or "IN_OUT"
        local loop = Loop(plane, plane, "travel", "Translation", nil, travel[effect], style, smoothing)
        if effect == "bounce" then loop[2]:SetSmoothing("IN") end
        local distance = size * amount * direction
        local x = effect == "shake" and distance * 0.09 or 0
        local y = effect == "bounce" and distance * 0.18 or effect == "float" and distance * 0.1 or 0
        loop[1]:SetOffset(x, y)
        loop[2]:SetOffset(-x, -y)
    elseif light[effect] then
        -- Cap flashes at two per second even at the highest speed.
        local duration = light[effect]
        if effect == "flash" then duration = math.max(duration, style.speed * 0.5) end
        local loop = Loop(plane, plane, "light", "Scale", "Alpha", duration, style, "IN_OUT")
        local scale = effect == "pulse" and 0.18 or effect == "breathe" and 0.09 or 0
        local dim = effect == "pulse" and 0.5 or effect == "breathe" and 0.35 or 1
        Zoom(loop, 1 + direction * scale * amount)
        Fade(loop[3], loop[4], 1, 1 - dim * amount)
        if effect == "flash" then
            loop[3]:SetSmoothing(style.reverse and "OUT" or "IN")
            loop[4]:SetSmoothing(style.reverse and "OUT" or "IN")
        elseif effect == "fade" then
            loop[3]:SetSmoothing(style.reverse and "IN" or "OUT")
            loop[4]:SetSmoothing("IN_OUT")
        end
    else
        local spin = effect ~= "zooming"
        local zoom = effect == "zooming" or effect == "both"
        local duration = effect == "spinning" and 2 / (0.5 + amount) or 2
        local loop = Loop(plane, plane, "turn", "Scale", "Rotation", duration, style, "IN_OUT")
        local pivot = effect == "orbit" and size * amount * 0.1 or 0
        Zoom(loop, zoom and 1 + amount * direction * 0.4 or 1)
        for i = 3, 4 do
            loop[i]:SetOrigin("CENTER", pivot, 0)
            loop[i]:SetDegrees(spin and -180 * direction or 0)
        end
    end
end

local function Suspend(plane)
    if plane.active then
        plane.active:Stop()
        plane:SetAlpha(1)
        if plane.useGlint then
            plane.glint:Hide()
            plane.glint:SetAlpha(0)
        end
    end
end

local function Play(plane)
    if plane.active then
        if plane.useGlint then plane.glint:Show() end
        plane.active:Play()
    end
end

local function Stop(plane)
    Suspend(plane)
    plane.active, plane.useGlint = nil, false
end

-- Draft styles change in place. Only restart the layer whose motion changed;
-- size and opacity adjust the glint's parent, not its running animation.
local function UpdateMotion(plane, style, size, baseSide, animate)
    if animate == false or style.effect == "none" or style.intensity == 0 then
        Stop(plane)
        return
    end
    local changed = not plane.active or plane.canvasSize ~= size or plane.effect ~= style.effect or plane.speed ~= style.speed
        or plane.intensity ~= style.intensity or plane.reverse ~= style.reverse or plane.delay ~= style.delay
    if changed then
        Stop(plane)
        plane.canvasSize = size
        plane.effect, plane.speed, plane.intensity = style.effect, style.speed, style.intensity
        plane.reverse, plane.delay = style.reverse, style.delay
        Animate(plane, style, size, baseSide)
    end
    if plane.useGlint then
        plane.glintHost:SetScale(style.scale)
        plane.glintHost:SetAlpha(style.alpha)
    end
    if changed and plane:IsVisible() then Play(plane) end
end

local function CreatePlane(canvas, index)
    local plane = OneWoW_GUI:CreateLayoutFrame(canvas, {})
    plane:SetFrameLevel(canvas:GetFrameLevel() + index * 2)
    plane.art = plane:CreateTexture(nil, "ARTWORK")
    plane.art:SetAllPoints(plane)
    plane:SetScript("OnHide", Suspend)
    plane:SetScript("OnShow", Play)
    return plane
end

--- Create an unanchored square canvas for previews or actual-size icons.
---@param parent Frame
---@param size number Canvas side in UI units.
---@return Frame
function OneWoW_GUI:CreateIconDesign(parent, size)
    local canvas = self:CreateLayoutFrame(parent, { width = size, height = size })
    canvas:SetClipsChildren(true)
    local planes = {}

    --- Leave the resting design visible and disable replay until the next Apply.
    function canvas:Stop()
        for _, plane in pairs(planes) do
            Stop(plane)
        end
    end

    --- Paint a normalized design. An unresolved key leaves its plane empty.
    ---@param design table
    ---@param resolve fun(layer: string, key: string): table|nil
    ---@param context table|nil RGB triples indexed by color mode.
    ---@param animate boolean|nil Defaults to true.
    function canvas:Apply(design, resolve, context, animate)
        local size = self:GetWidth()
        for index, layer in ipairs(layers) do
            local style, key = design.style[layer], design[layer]
            local entry = style.visible and key ~= "none" and resolve(layer, key)
            local plane = planes[layer]
            if entry then
                if not plane then
                    plane = CreatePlane(self, index)
                    planes[layer] = plane
                end
                local baseSide = size * (layer == "icon" and C.ICON_DESIGN_FOREGROUND or 1)
                local side = baseSide * style.scale
                if plane.side ~= side then
                    plane:SetSize(side, side)
                    plane.side = side
                end
                local x, y = size * style.x / 100, size * style.y / 100
                if plane.x ~= x or plane.y ~= y then
                    plane:SetPoint("CENTER", self, "CENTER", x, y)
                    plane.x, plane.y = x, y
                end
                SetArtwork(plane, layer, entry, style, side)
                SetShape(plane, style.shape, size)
                SetColor(plane, style, context)
                plane.art:SetAlpha(style.alpha)
                plane:Show()
                UpdateMotion(plane, style, size, baseSide, animate)
            elseif plane then
                Stop(plane)
                plane:Hide()
                plane.art:SetTexture(nil)
            end
        end
    end
    return canvas
end
