-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI
local Constants = OneWoW_GUI.Constants

local CreateFrame = CreateFrame
local unpack = unpack

local ICON_TRIM_COORDS = { 0.07, 0.93, 0.07, 0.93 }
local ICON_FULL_COORDS = { 0, 1, 0, 1 }

local ICON_STYLE_PRESETS = {
    clean = {
        borderSize = 1,
        padding = 1,
        trimIcon = true,
        showHighlight = true,
        highlightAlpha = 0.3,
        bgAlpha = 0.9,
    },
    thick = {
        borderSize = 2,
        padding = 1,
        trimIcon = true,
        showHighlight = true,
        highlightAlpha = 0.3,
        bgAlpha = 0.9,
    },
    minimal = {
        borderSize = 1,
        padding = 0,
        trimIcon = true,
        showHighlight = true,
        highlightAlpha = 0.2,
        bgAlpha = 0.8,
    },
    none = {
        borderSize = 0,
        padding = 0,
        trimIcon = true,
        showHighlight = false,
        highlightAlpha = 0,
        bgAlpha = 0,
    },
}

local BORDER_EDGE_FILE = "Interface\\Buttons\\WHITE8X8"

local function ApplyBorderBackdrop(border, edgeSize)
    border:SetBackdrop({
        edgeFile = BORDER_EDGE_FILE,
        edgeSize = edgeSize,
    })
end

-- Uses Blizzard's BackdropTemplate (not custom OVERLAY textures) so 1px edges
-- pixel-snap reliably even when the parent lands on non-integer physical pixels.
-- FrameLevel = parent + 1 so the border draws above the icon (same plane as
-- Overlays Quality Border chrome). Overlay containers (ilvl, icon overlays)
-- render at parent + 2 so content stays above chrome.
local function CreateEdgeBorder(frame, edgeSize)
    local border = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    border:SetAllPoints(frame)
    border:SetFrameLevel(frame:GetFrameLevel() + 1)
    border:EnableMouse(false)
    ApplyBorderBackdrop(border, edgeSize)
    border:SetBackdropBorderColor(1, 1, 1, 1)
    border._edgeSize = edgeSize
    return border
end

--- Square quality edge for a Blizzard item button. SetBackdrop runs only when
--- the thickness changes, so a repaint does not rebuild the edge textures.
---@param parent Frame
---@param quality number
---@param edgeSize number
---@param alpha number|nil
---@return Frame
function OneWoW_GUI:PaintQualityEdge(parent, quality, edgeSize, alpha)
    local border = parent.onewow_qualityBorderFrame
    if not border then
        border = CreateEdgeBorder(parent, edgeSize)
        border.onewow_overlayManaged = true
        parent.onewow_qualityBorderFrame = border
    elseif border._edgeSize ~= edgeSize then
        ApplyBorderBackdrop(border, edgeSize)
    end
    if border:GetParent() ~= parent then
        border:SetParent(parent)
        border:SetAllPoints(parent)
    end
    border:SetFrameLevel(parent:GetFrameLevel() + 1)
    local r, g, b = self:GetItemQualityColor(quality)
    border:SetBackdropBorderColor(r, g, b, alpha or 1)
    border:Show()
    return border
end

function OneWoW_GUI:CreateItemIcon(parent, options)
    options = options or {}
    local size = options.size or 48
    local showIlvl = options.showIlvl ~= false
    local itemLink = options.itemLink
    local itemID = options.itemID
    local quality = options.quality or 1
    local itemLevel = options.itemLevel
    local iconTexture = options.iconTexture

    local iconFrame = CreateFrame("Button", nil, parent, "BackdropTemplate")
    iconFrame:SetSize(size, size)

    local tex = iconFrame:CreateTexture(nil, "BACKGROUND")
    tex:SetAllPoints(iconFrame)

    if iconTexture then
        tex:SetTexture(iconTexture)
    elseif itemID then
        local icon = C_Item.GetItemIconByID(itemID)
        tex:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    else
        tex:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
    end

    local borderFrame = CreateFrame("Frame", nil, iconFrame, "BackdropTemplate")
    borderFrame:SetAllPoints(iconFrame)
    borderFrame:SetFrameLevel(iconFrame:GetFrameLevel() + 1)

    if itemLink or itemID then
        borderFrame:SetBackdrop({
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        borderFrame:SetBackdropBorderColor(OneWoW_GUI:GetItemQualityColor(quality))
    else
        borderFrame:SetBackdrop({
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        OneWoW_GUI:BindThemeColor(borderFrame, "border", "BORDER_SUBTLE")
    end

    local ilvlText = nil
    if showIlvl then
        ilvlText = iconFrame:CreateFontString(nil, "OVERLAY")
        ilvlText:SetFont("Fonts\\ARIALN.TTF", 11, "OUTLINE")
        ilvlText:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -2, 2)
        ilvlText:SetTextColor(unpack(Constants.ICON_OVERLAY_TEXT))
        ilvlText:SetShadowColor(0, 0, 0, 1)
        ilvlText:SetShadowOffset(1, -1)

        if itemLevel and itemLevel > 0 then
            ilvlText:SetText(tostring(itemLevel))
        else
            ilvlText:SetText("")
        end
    end

    if itemLink then
        iconFrame:SetScript("OnEnter", function(myself)
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(itemLink)
            GameTooltip:Show()
        end)
        iconFrame:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end

    return {
        frame = iconFrame,
        texture = tex,
        border = borderFrame,
        ilvlText = ilvlText,
    }
end

--- Portrait with a faction badge on the corner. Call :SetUnit / :SetFaction.
---@param parent Frame
---@param options { size: number|nil, badgeSize: number|nil }
---@return Frame
function OneWoW_GUI:CreatePortraitWithFaction(parent, options)
    options = options or {}
    local size = options.size or 56
    local badgeSize = options.badgeSize or 18
    local C = OneWoW_GUI.Constants

    local frame = OneWoW_GUI:CreateFrame(parent, {
        width = size + 8,
        height = size + 8,
        backdrop = C.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_ACCENT",
    })
    frame:EnableMouse(false)

    local portrait = frame:CreateTexture(nil, "ARTWORK")
    portrait:SetSize(size, size)
    portrait:SetPoint("CENTER", frame, "CENTER", 0, 0)
    frame.portrait = portrait

    local factionIcon = frame:CreateTexture(nil, "OVERLAY")
    factionIcon:SetSize(badgeSize, badgeSize)
    factionIcon:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 4, -4)
    frame.factionIcon = factionIcon

    function frame:SetUnit(unit)
        SetPortraitTexture(self.portrait, unit)
    end

    function frame:SetFaction(faction)
        local icons = C.ICON_TEXTURES
        if faction == "Horde" then
            self.factionIcon:SetTexture(icons.horde)
        elseif faction == "Alliance" then
            self.factionIcon:SetTexture(icons.alliance)
        else
            self.factionIcon:SetTexture(icons.neutral)
        end
    end

    function frame:SetClassBorder(classFile)
        local color = (classFile and RAID_CLASS_COLORS[classFile]) or { r = 1, g = 1, b = 1 }
        self:SetBackdropBorderColor(color.r, color.g, color.b, 1)
    end

    return frame
end

--- Round frame with a creature portrait. The model is inset so the round
--- edge stays visible. SetCreature on the frame forwards to the model.
---@param parent Frame
---@param options table|nil width, height, camera, portraitZoom, borderColor
---@return Frame portrait
function OneWoW_GUI:CreateModelPortrait(parent, options)
    options = options or {}
    local width = options.width or 60
    local height = options.height or 60
    local frame = OneWoW_GUI:CreateFrame(parent, {
        width = width,
        height = height,
        borderColor = options.borderColor or "BORDER_DEFAULT",
        shadow = true,
    })

    local model = CreateFrame("PlayerModel", nil, frame)
    local inset = 3
    model:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
    model:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
    model:SetCamera(options.camera or 0)
    model:SetPortraitZoom(options.portraitZoom or 0.8)
    frame.model = model

    function frame:SetCreature(creatureID)
        self.model:SetCreature(creatureID)
    end

    return frame
end

function OneWoW_GUI:CreateFactionIcon(parent, options)
    options = options or {}
    local faction = options.faction or "Alliance"
    local size = options.size or 18
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(size, size)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(size, size)
    icon:SetPoint("CENTER")
    if faction == "Alliance" then
        icon:SetTexture("Interface\\FriendsFrame\\PlusManz-Alliance")
    elseif faction == "Horde" then
        icon:SetTexture("Interface\\FriendsFrame\\PlusManz-Horde")
    else
        icon:SetTexture("Interface\\FriendsFrame\\PlusManz-Alliance")
        icon:SetDesaturated(true)
    end
    frame.icon = icon
    return frame
end

function OneWoW_GUI:CreateMailIcon(parent, options)
    options = options or {}
    local hasMail = options.hasMail or false
    local size = options.size or 16
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(size, size)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(size, size)
    icon:SetPoint("CENTER")
    icon:SetTexture("Interface\\Minimap\\Tracking\\Mailbox")
    if not options.plain then
        if hasMail then
            icon:SetVertexColor(1, 1, 0, 1)
        else
            icon:SetVertexColor(0.3, 0.3, 0.3, 0.5)
        end
    end
    frame.icon = icon
    return frame
end

function OneWoW_GUI:GetIconStylePreset(name)
    return ICON_STYLE_PRESETS[name] or ICON_STYLE_PRESETS.clean
end

function OneWoW_GUI:SkinIconFrame(frame, options)
    options = options or {}
    local preset = options.preset and ICON_STYLE_PRESETS[options.preset] or ICON_STYLE_PRESETS.clean
    local borderSize = preset.borderSize
    if options.borderSize ~= nil then
        borderSize = options.borderSize
    end
    local padding = options.padding or preset.padding
    local trimIcon = options.trimIcon ~= nil and options.trimIcon or preset.trimIcon
    local showHighlight = options.showHighlight ~= nil and options.showHighlight or preset.showHighlight
    local highlightAlpha = options.highlightAlpha or preset.highlightAlpha
    local bgAlpha = preset.bgAlpha
    if options.bgAlpha ~= nil then
        bgAlpha = options.bgAlpha
    end
    local quality = options.quality
    local borderColorKey = options.borderColorKey or "BORDER_DEFAULT"
    local hoverBorderColorKey = options.hoverBorderColorKey or "BORDER_ACCENT"
    local desaturate = options.desaturate or false
    local iconTexture = options.iconTexture

    local iconTex = frame._skinnedIcon
    if not iconTex then
        local regions = { frame:GetRegions() }
        for _, region in ipairs(regions) do
            if region:IsObjectType("Texture") and region:GetDrawLayer() ~= "OVERLAY" then
                iconTex = region
                break
            end
        end
    end

    if iconTex then
        if trimIcon then
            iconTex:SetTexCoord(unpack(ICON_TRIM_COORDS))
        else
            iconTex:SetTexCoord(unpack(ICON_FULL_COORDS))
        end
        iconTex:ClearAllPoints()
        iconTex:SetPoint("TOPLEFT", frame, "TOPLEFT", padding + borderSize, -(padding + borderSize))
        iconTex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(padding + borderSize), padding + borderSize)
        iconTex:SetDesaturated(desaturate)
        if iconTexture then
            iconTex:SetTexture(iconTexture)
        end
        frame._skinnedIcon = iconTex
    end

    if not frame._skinBg then
        frame._skinBg = frame:CreateTexture(nil, "BORDER")
        frame._skinBg:SetAllPoints(frame)
    end
    frame._skinBg:SetColorTexture(0, 0, 0, bgAlpha)
    if bgAlpha > 0 then
        frame._skinBg:Show()
    else
        frame._skinBg:Hide()
    end

    if borderSize > 0 then
        if not frame._skinBorder then
            frame._skinBorder = CreateEdgeBorder(frame, borderSize)
        else
            ApplyBorderBackdrop(frame._skinBorder, borderSize)
            frame._skinBorder._edgeSize = borderSize
        end

        if quality and quality > 1 then
            frame._skinBorder:SetBackdropBorderColor(self:GetItemQualityColor(quality))
        else
            OneWoW_GUI:BindThemeColor(frame._skinBorder, "border", borderColorKey)
        end
        frame._skinBorderColorKey = borderColorKey
        frame._skinHoverBorderColorKey = hoverBorderColorKey
        frame._skinQuality = quality
    elseif frame._skinBorder then
        frame._skinBorder:SetBackdrop(nil)
    end

    if showHighlight then
        if not frame._skinHighlight then
            frame._skinHighlight = frame:CreateTexture(nil, "HIGHLIGHT")
            frame._skinHighlight:SetPoint("TOPLEFT", frame, "TOPLEFT", padding + borderSize, -(padding + borderSize))
            frame._skinHighlight:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(padding + borderSize), padding + borderSize)
            frame._skinHighlight:SetColorTexture(1, 1, 1, highlightAlpha)
            frame._skinHighlight:SetBlendMode("ADD")
        else
            frame._skinHighlight:ClearAllPoints()
            frame._skinHighlight:SetPoint("TOPLEFT", frame, "TOPLEFT", padding + borderSize, -(padding + borderSize))
            frame._skinHighlight:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(padding + borderSize), padding + borderSize)
            frame._skinHighlight:SetColorTexture(1, 1, 1, highlightAlpha)
        end
    elseif frame._skinHighlight then
        frame._skinHighlight:SetColorTexture(1, 1, 1, 0)
    end

    frame._skinOptions = options

    return frame
end

--- Bag or bank slot. The button stays on the container item template so
--- drag, stack count, and Masque still see a container item button.
---@param parent Frame|nil
---@param options table|nil name, size, template, preset
---@return ItemButton button
function OneWoW_GUI:CreateContainerItemButton(parent, options)
    options = options or {}
    local size = options.size or 37
    local template = options.template or "ContainerFrameItemButtonTemplate"
    local button = CreateFrame("ItemButton", options.name, parent or UIParent, template)
    button:SetSize(size, size)

    local normalTexture = button:GetNormalTexture()
    if normalTexture then
        normalTexture:SetTexture(nil)
    end
    local highlightTexture = button:GetHighlightTexture()
    if highlightTexture then
        highlightTexture:SetTexture(nil)
    end
    button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    local pushedTexture = button:GetPushedTexture()
    if pushedTexture then
        pushedTexture:SetAllPoints()
    end

    if button.IconBorder then button.IconBorder:Hide() end
    if button.IconOverlay then button.IconOverlay:Hide() end
    if button.ItemContextOverlay then button.ItemContextOverlay:Hide() end
    if button.ExtendedSlot then button.ExtendedSlot:Hide() end
    if button.IconQuestTexture then button.IconQuestTexture:Hide() end

    button._skinnedIcon = button.icon
    OneWoW_GUI:SkinIconFrame(button, { preset = options.preset or "clean" })
    if button.icon then
        button.icon:SetDrawLayer("ARTWORK")
    end
    return button
end

--- Skin a wide button that shows a square icon beside a label.
--- Trim, border, and hover light stay on the icon. The highlight texture is
--- parented to the button so hover lights the icon and not the label.
--- Does not set click or tooltip scripts. `button.icon` is the spell texture.
--- `button.label`, when present, is placed to the right of the icon.
---@param button Button|Frame
---@param options table|nil preset, iconSize, gap, iconTexture, quality, desaturate, borderColorKey, hoverBorderColorKey
---@return Button|Frame button
function OneWoW_GUI:SkinIconLabelRow(button, options)
    options = options or {}
    local presetName = options.preset or "clean"
    local preset = ICON_STYLE_PRESETS[presetName] or ICON_STYLE_PRESETS.clean
    local iconSize = options.iconSize or 36
    local gap = options.gap or self:GetSpacing("SM")
    local showHighlight = options.showHighlight
    if showHighlight == nil then
        showHighlight = preset.showHighlight
    end

    local host = button._iconLabelHost
    if not host then
        host = CreateFrame("Frame", nil, button)
        host:EnableMouse(false)
        button._iconLabelHost = host
    end
    host:SetSize(iconSize, iconSize)
    host:ClearAllPoints()
    host:SetPoint("LEFT", button, "LEFT", gap, 0)

    local icon = button.icon or button._skinnedIcon
    if not icon then
        icon = host:CreateTexture(nil, "ARTWORK")
    else
        icon:SetParent(host)
    end
    button.icon = icon
    host._skinnedIcon = icon

    self:SkinIconFrame(host, {
        preset = presetName,
        iconTexture = options.iconTexture,
        quality = options.quality,
        desaturate = options.desaturate,
        borderColorKey = options.borderColorKey,
        hoverBorderColorKey = options.hoverBorderColorKey,
        showHighlight = false,
    })
    button._skinnedIcon = icon
    button._skinBorder = host._skinBorder

    local highlight = button._iconLabelHighlight
    if showHighlight then
        if not highlight then
            highlight = button:CreateTexture(nil, "HIGHLIGHT")
            highlight:SetBlendMode("ADD")
            button._iconLabelHighlight = highlight
        end
        highlight:ClearAllPoints()
        highlight:SetPoint("TOPLEFT", icon, "TOPLEFT", 0, 0)
        highlight:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0, 0)
        highlight:SetColorTexture(1, 1, 1, preset.highlightAlpha)
        highlight:Show()
    elseif highlight then
        highlight:Hide()
    end

    if button.cooldown then
        button.cooldown:SetFrameLevel(host:GetFrameLevel() + 2)
    end

    local label = button.label
    if label then
        label:ClearAllPoints()
        label:SetPoint("LEFT", host, "RIGHT", gap, 0)
        label:SetPoint("RIGHT", button, "RIGHT", -gap, 0)
    end

    button._iconLabelOptions = options
    return button
end

function OneWoW_GUI:UpdateIconQuality(frame, quality)
    if not frame or not frame._skinBorder then return end
    frame._skinQuality = quality
    if quality and quality > 1 then
        frame._skinBorder:SetBackdropBorderColor(self:GetItemQualityColor(quality))
    else
        local key = frame._skinBorderColorKey or "BORDER_DEFAULT"
        OneWoW_GUI:BindThemeColor(frame._skinBorder, "border", key)
    end
end

function OneWoW_GUI:UpdateIconTexture(frame, texture)
    if not frame or not frame._skinnedIcon then return end
    frame._skinnedIcon:SetTexture(texture)
end

function OneWoW_GUI:SetIconDesaturated(frame, desaturate)
    if not frame or not frame._skinnedIcon then return end
    frame._skinnedIcon:SetDesaturated(desaturate)
end

function OneWoW_GUI:CreateSkinnedIcon(parent, options)
    options = options or {}
    local size = options.size or 36
    local preset = options.preset or "clean"
    local iconTexture = options.iconTexture
    local quality = options.quality
    local itemLink = options.itemLink
    local itemID = options.itemID
    local showIlvl = options.showIlvl
    local itemLevel = options.itemLevel
    local showCount = options.showCount
    local count = options.count
    local onClick = options.onClick
    local onEnter = options.onEnter
    local onLeave = options.onLeave
    local tooltip = options.tooltip

    local frameType = (onClick or itemLink or tooltip) and "Button" or "Frame"
    local iconFrame = CreateFrame(frameType, nil, parent)
    iconFrame:SetSize(size, size)

    local presetData = ICON_STYLE_PRESETS[preset] or ICON_STYLE_PRESETS.clean
    local borderSize = options.borderSize or presetData.borderSize
    local padding = options.padding or presetData.padding
    local inset = padding + borderSize

    local bg = iconFrame:CreateTexture(nil, "BORDER")
    bg:SetAllPoints(iconFrame)
    bg:SetColorTexture(0, 0, 0, presetData.bgAlpha)
    iconFrame._skinBg = bg

    local tex = iconFrame:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", iconFrame, "TOPLEFT", inset, -inset)
    tex:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -inset, inset)

    if presetData.trimIcon then
        tex:SetTexCoord(unpack(ICON_TRIM_COORDS))
    end

    if iconTexture then
        tex:SetTexture(iconTexture)
    elseif itemID then
        local icon = C_Item.GetItemIconByID(itemID)
        tex:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    else
        tex:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
    end
    iconFrame._skinnedIcon = tex

    if borderSize > 0 then
        local border = CreateEdgeBorder(iconFrame, borderSize)

        if quality and quality > 1 then
            border:SetBackdropBorderColor(self:GetItemQualityColor(quality))
        else
            OneWoW_GUI:BindThemeColor(border, "border", options.borderColorKey or "BORDER_DEFAULT")
        end
        iconFrame._skinBorder = border
        iconFrame._skinBorderColorKey = options.borderColorKey or "BORDER_DEFAULT"
        iconFrame._skinHoverBorderColorKey = options.hoverBorderColorKey or "BORDER_ACCENT"
        iconFrame._skinQuality = quality
    end

    if presetData.showHighlight then
        local highlight = iconFrame:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetPoint("TOPLEFT", iconFrame, "TOPLEFT", inset, -inset)
        highlight:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -inset, inset)
        highlight:SetColorTexture(1, 1, 1, presetData.highlightAlpha)
        highlight:SetBlendMode("ADD")
        iconFrame._skinHighlight = highlight
    end

    if showIlvl then
        local ilvlText = iconFrame:CreateFontString(nil, "OVERLAY")
        ilvlText:SetFont("Fonts\\ARIALN.TTF", math.max(9, math.floor(size * 0.24)), "OUTLINE")
        ilvlText:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -2, 2)
        ilvlText:SetTextColor(unpack(Constants.ICON_OVERLAY_TEXT))
        ilvlText:SetShadowColor(0, 0, 0, 1)
        ilvlText:SetShadowOffset(1, -1)
        if itemLevel and itemLevel > 0 then
            ilvlText:SetText(tostring(itemLevel))
        else
            ilvlText:SetText("")
        end
        iconFrame._ilvlText = ilvlText
    end

    if showCount then
        local countText = iconFrame:CreateFontString(nil, "OVERLAY")
        countText:SetFont("Fonts\\ARIALN.TTF", math.max(9, math.floor(size * 0.24)), "OUTLINE")
        countText:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -2, 2)
        countText:SetTextColor(unpack(Constants.ICON_OVERLAY_TEXT))
        countText:SetShadowColor(0, 0, 0, 1)
        countText:SetShadowOffset(1, -1)
        if count and count > 1 then
            countText:SetText(tostring(count))
        else
            countText:SetText("")
        end
        iconFrame._countText = countText
    end

    local hasHoverBorder = iconFrame._skinBorder and not (quality and quality > 1)
    if itemLink then
        iconFrame:SetScript("OnEnter", function(myself)
            if hasHoverBorder then
                OneWoW_GUI:BindThemeColor(myself._skinBorder, "border", myself._skinHoverBorderColorKey or "BORDER_ACCENT")
            end
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(itemLink)
            GameTooltip:Show()
            if onEnter then onEnter(myself) end
        end)
        iconFrame:SetScript("OnLeave", function(myself)
            if hasHoverBorder then
                OneWoW_GUI:BindThemeColor(myself._skinBorder, "border", myself._skinBorderColorKey or "BORDER_DEFAULT")
            end
            GameTooltip:Hide()
            if onLeave then onLeave(myself) end
        end)
    elseif tooltip then
        iconFrame:SetScript("OnEnter", function(myself)
            if hasHoverBorder then
                OneWoW_GUI:BindThemeColor(myself._skinBorder, "border", myself._skinHoverBorderColorKey or "BORDER_ACCENT")
            end
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            if type(tooltip) == "function" then
                tooltip(myself)
            else
                GameTooltip:SetText(tostring(tooltip), 1, 1, 1)
            end
            GameTooltip:Show()
            if onEnter then onEnter(myself) end
        end)
        iconFrame:SetScript("OnLeave", function(myself)
            if hasHoverBorder then
                OneWoW_GUI:BindThemeColor(myself._skinBorder, "border", myself._skinBorderColorKey or "BORDER_DEFAULT")
            end
            GameTooltip:Hide()
            if onLeave then onLeave(myself) end
        end)
    elseif hasHoverBorder then
        iconFrame:EnableMouse(true)
        iconFrame:SetScript("OnEnter", function(myself)
            OneWoW_GUI:BindThemeColor(myself._skinBorder, "border", myself._skinHoverBorderColorKey or "BORDER_ACCENT")
            if onEnter then onEnter(myself) end
        end)
        iconFrame:SetScript("OnLeave", function(myself)
            OneWoW_GUI:BindThemeColor(myself._skinBorder, "border", myself._skinBorderColorKey or "BORDER_DEFAULT")
            if onLeave then onLeave(myself) end
        end)
    end

    if onClick and frameType == "Button" then
        iconFrame:SetScript("OnClick", function(myself, button)
            onClick(myself, button)
        end)
    end

    iconFrame._skinOptions = options

    return iconFrame
end

--- Round addon/minimap icon. The disc mask is the core round art, so callers
--- do not build their own circle.
---@param parent Frame
---@param options table|nil
---@return Button
function OneWoW_GUI:CreateRoundIcon(parent, options)
    options = options or {}
    local size = options.size or 36
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(size, size)

    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    local mask = btn:CreateMaskTexture()
    mask:SetAllPoints(tex)
    mask:SetTexture(Constants.MEDIA_BASE .. "ui-round.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    tex:AddMaskTexture(mask)
    btn._icon = tex

    function btn:SetRoundIcon(iconOptions)
        iconOptions = iconOptions or {}
        local face = self._icon
        if iconOptions.atlas and iconOptions.atlas ~= "" then
            face:SetAtlas(iconOptions.atlas)
            face:SetTexCoord(0, 1, 0, 1)
        else
            face:SetTexture(iconOptions.texture or "Interface\\Icons\\INV_Misc_QuestionMark")
            face:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        face:SetDesaturated(iconOptions.desaturate and true or false)
        face:SetAlpha(iconOptions.alpha or 1)
        if iconOptions.onClick then
            self:SetScript("OnClick", iconOptions.onClick)
        end
    end

    btn:SetRoundIcon(options)
    if options.onClick then
        btn:SetScript("OnClick", function(myself, button)
            options.onClick(myself, button)
        end)
    end
    return btn
end

function OneWoW_GUI:CreateIconRow(parent, options)
    options = options or {}
    local icons = options.icons or {}
    local iconSize = options.iconSize or 36
    local spacing = options.spacing or 4
    local preset = options.preset or "clean"
    local anchorPoint = options.anchorPoint or "LEFT"

    local container = CreateFrame("Frame", nil, parent)
    local totalWidth = (#icons * iconSize) + (math.max(0, #icons - 1) * spacing)
    container:SetSize(totalWidth, iconSize)

    container._icons = {}

    for i, iconData in ipairs(icons) do
        iconData.size = iconData.size or iconSize
        iconData.preset = iconData.preset or preset
        local iconFrame = self:CreateSkinnedIcon(container, iconData)

        if i == 1 then
            if anchorPoint == "CENTER" then
                iconFrame:SetPoint("LEFT", container, "LEFT", 0, 0)
            else
                iconFrame:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
            end
        else
            iconFrame:SetPoint("LEFT", container._icons[i - 1], "RIGHT", spacing, 0)
        end

        container._icons[i] = iconFrame
    end

    return container
end

function OneWoW_GUI:SkinCooldown(cooldown, options)
    options = options or {}
    if not cooldown then return end

    local swipeR = options.swipeR or 0
    local swipeG = options.swipeG or 0
    local swipeB = options.swipeB or 0
    local swipeAlpha = options.swipeAlpha or 0.6
    local hideEdge = options.hideEdge ~= false
    local hideBling = options.hideBling ~= false

    cooldown:SetSwipeColor(swipeR, swipeG, swipeB, swipeAlpha)

    if hideEdge and cooldown.SetEdgeTexture then
        cooldown:SetEdgeTexture("")
    end
    if hideBling and cooldown.SetBlingTexture then
        cooldown:SetBlingTexture("")
    end

    if cooldown:GetDrawSwipe() == false then
        cooldown:SetDrawSwipe(true)
    end

    return cooldown
end

--- Suite feature face. Ring art stays ring art: no second plate, no status
--- mark drawn on top of the face. `plate == false` is the ring itself.
---@param parent Frame
---@param options table|nil addonName, or texture / atlas / texCoords / plate, size
---@return Frame
function OneWoW_GUI:CreateFeatureIcon(parent, options)
    options = options or {}
    local size = options.size or 36
    local face = nil
    if options.addonName then
        face = OneWoW:GetFeatureIcon(options.addonName)
    end
    local plate = options.plate
    if plate == nil then
        plate = face and face.plate ~= false
    end
    local host
    if plate then
        host = self:CreateFrame(parent, {
            width = size + 6,
            height = size + 6,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
            shadow = false,
        })
    else
        host = self:CreateLayoutFrame(parent, { width = size, height = size })
    end
    local icon = host:CreateTexture(nil, "ARTWORK")
    icon:SetSize(size, size)
    icon:SetPoint("CENTER", host, "CENTER", 0, 0)
    host.icon = icon

    function host:SetFeatureFace(info)
        info = info or {}
        if info.atlas and info.atlas ~= "" then
            icon:SetAtlas(info.atlas, false)
            icon:SetTexCoord(0, 1, 0, 1)
        else
            icon:SetTexture(info.texture or options.texture or OneWoW_GUI:GetBrandIcon())
            if info.texCoords then
                icon:SetTexCoord(unpack(info.texCoords))
            else
                icon:SetTexCoord(0, 1, 0, 1)
            end
        end
    end

    function host:SetMuted(muted)
        icon:SetDesaturated(muted and true or false)
        if muted then
            icon:SetVertexColor(0.55, 0.55, 0.55, 1)
        else
            icon:SetVertexColor(1, 1, 1, 1)
        end
    end

    host:SetFeatureFace(face or {
        atlas = options.atlas,
        texture = options.texture,
        texCoords = options.texCoords,
    })
    return host
end

-- Radio grid. icons = { { key, texture } or { key, atlas } }.
-- The selected cell uses BORDER_ACCENT.
function OneWoW_GUI:CreateIconPicker(parent, options)
    options = options or {}
    local icons = options.icons or {}
    local size = options.size or 26
    local perRow = options.perRow or 7
    local gap = options.gap or 4
    local picker = CreateFrame("Frame", nil, parent)
    picker._selectedKey = options.selectedKey
    picker._buttons = {}

    local function paint()
        for i = 1, #picker._buttons do
            local cell = picker._buttons[i]
            local key = (cell._iconKey == picker._selectedKey) and "BORDER_ACCENT" or "BORDER_SUBTLE"
            OneWoW_GUI:BindThemeColor(cell, "border", key)
        end
    end

    for i = 1, #icons do
        local def = icons[i]
        local col = (i - 1) % perRow
        local rowN = math.floor((i - 1) / perRow)
        local cell = CreateFrame("Button", nil, picker, "BackdropTemplate")
        cell:SetSize(size, size)
        cell:SetPoint("TOPLEFT", picker, "TOPLEFT", col * (size + gap), -rowN * (size + gap))
        OneWoW_GUI:ApplyRoundChrome(cell, Constants.BACKDROP_INNER_NO_INSETS)
        cell:SetBackdropColor(0, 0, 0, 0)
        cell._iconKey = def.key

        local tex = cell:CreateTexture(nil, "ARTWORK")
        tex:SetPoint("TOPLEFT", 2, -2)
        tex:SetPoint("BOTTOMRIGHT", -2, 2)
        if def.atlas then
            tex:SetAtlas(def.atlas)
        else
            tex:SetTexture(def.texture)
            tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        end

        local hl = cell:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        local function paintHl()
            local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
            hl:SetColorTexture(r, g, b, 0.25)
        end
        OneWoW_GUI:BindThemePainter(hl, paintHl)

        cell:SetScript("OnClick", function(self)
            picker._selectedKey = self._iconKey
            paint()
            if options.onSelect then
                options.onSelect(self._iconKey)
            end
        end)
        picker._buttons[i] = cell
    end

    if #icons == 0 then
        picker:SetSize(1, 1)
    else
        local rows = math.ceil(#icons / perRow)
        picker:SetWidth(perRow * (size + gap) - gap)
        picker:SetHeight(rows * (size + gap) - gap)
    end
    paint()

    function picker:SetSelectedKey(key)
        self._selectedKey = key
        paint()
    end

    function picker:GetSelectedKey()
        return self._selectedKey
    end

    return picker
end
