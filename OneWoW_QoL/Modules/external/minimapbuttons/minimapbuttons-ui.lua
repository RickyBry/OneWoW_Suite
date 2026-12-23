local _, ns = ...
local MinimapButtonsModule, L = ns.ModuleRegistry:Current()
if not MinimapButtonsModule then return end

local OneWoW_GUI = OneWoW_GUI

-- Session-only collapse memory (survives tab switches; cleared on /reload).
local collapsedCards = {}

local function GetSettings()
    return MinimapButtonsModule.GetSettings()
end

local function FanLayoutOn()
    return ns.ModuleRegistry:GetToggleValue("minimapbuttons", "layoutFan") == true
end

local function MuteControl(widget, enabled)
    if not widget then
        return
    end
    widget:SetAlpha(enabled and 1 or 0.4)
    if widget.slider then
        if enabled then
            widget.slider:Enable()
        else
            widget.slider:Disable()
        end
        widget.slider:EnableMouse(enabled)
        return
    end
    if widget:IsObjectType("FontString") then
        return
    end
    widget:EnableMouse(enabled)
end

-- ─── Detected minimap icons (per-button Collector / Map / Hide) ────────────

-- Build one row for a single detected (or previously-detected) minimap icon:
--
--   [X]  Outfitter             Enabled    [Collector ▼]
--
-- The X drops the entry from the DB (useful for stale addons that were
-- uninstalled). The dropdown sets the user's preference; ApplyButtonPref
-- moves the button between the collector panel, the minimap, or an offscreen
-- hidden frame. Enabled/Disabled reflects whether the owning addon is loaded.
local ROW_PADDING_X   = 12
local ICON_ROW_HEIGHT = 28
local ICON_ROW_GAP    = 4

local function PrefLabel(pref)
    if pref == "mini" then return L["MMBTNS_ICONS_MINI"] end
    if pref == "map" then return L["MMBTNS_ICONS_MAP"] end
    if pref == "hide" then return HIDE end
    return L["MMBTNS_ICONS_MINI"]
end

local function BuildIconRow(parent, info, yOffset, refreshFn, zebraIndex)
    local capturedName = info.name
    local pref = info.pref or "mini"

    local row = OneWoW_GUI:CreateFrame(parent, {
        height = ICON_ROW_HEIGHT,
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        shadow = false,
    })
    row:SetPoint("TOPLEFT",  parent, "TOPLEFT",   0, yOffset)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT",  0, yOffset)
    row._zebraIndex = zebraIndex or 1
    OneWoW_GUI:ApplyListRowFill(row, { zebraIndex = row._zebraIndex })
    row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))

    -- Removal is only allowed for stale entries (addon currently disabled /
    -- unloaded). Enabled rows keep the X visible for alignment but greyed out
    -- and non-clickable, so the user can't accidentally drop a row they're
    -- actively using.
    local removeBtn = CreateFrame("Button", nil, row)
    removeBtn:SetSize(14, 14)
    removeBtn:SetPoint("LEFT", row, "LEFT", 6, 0)
    removeBtn:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    if info.seen then
        removeBtn:EnableMouse(false)
        local tex = removeBtn:GetNormalTexture()
        if tex then tex:SetVertexColor(0.4, 0.4, 0.4, 0.6) end
        removeBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(L["MMBTNS_ICONS_REMOVE_LOCKED_TT"], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        removeBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    else
        removeBtn:SetHighlightTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Highlight")
        removeBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["MMBTNS_ICONS_REMOVE_TT"])
            GameTooltip:Show()
        end)
        removeBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
        removeBtn:SetScript("OnClick", function()
            MinimapButtonsModule.RemoveKnownButton(capturedName)
            if refreshFn then refreshFn() end
        end)
    end

    local label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("LEFT", removeBtn, "RIGHT", 8, 0)
    label:SetJustifyH("LEFT")
    label:SetText(info.displayName or capturedName)
    label:SetTextColor(OneWoW_GUI:GetThemeColor(info.seen and "TEXT_PRIMARY" or "TEXT_MUTED"))

    local prefDropdown, prefDropdownText = OneWoW_GUI:CreateDropdown(row, {
        width = 96,
        height = 22,
        text = PrefLabel(pref),
    })
    prefDropdown:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    prefDropdown._activeValue = pref

    OneWoW_GUI:AttachFilterMenu(prefDropdown, {
        searchable = false,
        menuHeight = 110,
        buildItems = function()
            return {
                { value = "mini", text = L["MMBTNS_ICONS_MINI"] },
                { value = "map", text = L["MMBTNS_ICONS_MAP"] },
                { value = "hide", text = HIDE },
            }
        end,
        getActiveValue = function()
            return prefDropdown._activeValue
        end,
        onSelect = function(value, text)
            prefDropdown._activeValue = value
            prefDropdownText:SetText(text)
            MinimapButtonsModule:ApplyButtonPref(capturedName, value)
        end,
    })

    local statusText = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    statusText:SetPoint("RIGHT", prefDropdown, "LEFT", -10, 0)
    statusText:SetJustifyH("RIGHT")
    statusText:SetText(info.seen and L["MMBTNS_ICONS_ENABLED"] or L["MMBTNS_ICONS_DISABLED"])
    statusText:SetTextColor(OneWoW_GUI:GetThemeColor(
        info.seen and "TEXT_FEATURES_ENABLED" or "TEXT_FEATURES_DISABLED"))

    label:SetPoint("RIGHT", statusText, "LEFT", -8, 0)

    return yOffset - ICON_ROW_HEIGHT - ICON_ROW_GAP
end

-- Card title is MMBTNS_ICONS_HEADER; body is desc + icon rows only.
-- IMPORTANT: never anchor the next element with yOffset arithmetic off a
-- wrapped FontString — GetStringHeight() can return the unwrapped (single
-- line) value if the parent's width hasn't propagated at build time,
-- which makes the rows render on top of the description. Anchor the rows
-- container to desc:BOTTOMLEFT/RIGHT instead so layout follows whatever
-- the engine actually paints.
local function FillIconColumn(parent, list, refreshFn, zebraStart)
    local y = 0
    for i, info in ipairs(list) do
        y = BuildIconRow(parent, info, y, refreshFn, zebraStart + i - 1)
    end
    parent:SetHeight(math.max(1, math.abs(y)))
    return math.abs(y)
end

local function BuildIconGroup(parent, title, list, yOffset, refreshFn, contentWidth)
    local header = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    header:SetPoint("TOPLEFT", parent, "TOPLEFT", ROW_PADDING_X, yOffset)
    header:SetText(title)
    header:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
    yOffset = yOffset - (header:GetStringHeight() or 14) - 6

    local gap = 8
    local width = tonumber(contentWidth) or parent:GetWidth() or 0
    if width < 80 then
        width = 400
    end
    local colW = math.floor((width - ROW_PADDING_X * 2 - gap) / 2)
    local mid = math.ceil(#list / 2)
    local leftList, rightList = {}, {}
    for i = 1, mid do
        leftList[#leftList + 1] = list[i]
    end
    for i = mid + 1, #list do
        rightList[#rightList + 1] = list[i]
    end

    local left = CreateFrame("Frame", nil, parent)
    left:SetPoint("TOPLEFT", parent, "TOPLEFT", ROW_PADDING_X, yOffset)
    left:SetWidth(colW)
    local right = CreateFrame("Frame", nil, parent)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", gap, 0)
    right:SetWidth(colW)

    local leftH = FillIconColumn(left, leftList, refreshFn, 1)
    local rightH = FillIconColumn(right, rightList, refreshFn, mid + 1)
    return yOffset - math.max(leftH, rightH) - 10
end

local function BuildMinimapIconsSection(parent, yOffset, refreshFn, contentWidth)
    local desc = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    desc:SetPoint("TOPLEFT",  parent, "TOPLEFT",   ROW_PADDING_X, yOffset)
    desc:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -ROW_PADDING_X, yOffset)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(true)
    desc:SetSpacing(2)
    desc:SetText(L["MMBTNS_ICONS_DESC"])
    desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    -- Re-scan every time the settings panel is rebuilt so the Enabled /
    -- Disabled status reflects the current addon state, not whatever was
    -- cached at module load time.
    MinimapButtonsModule:DiscoverButtons()

    local buttons = MinimapButtonsModule:GetKnownButtons()

    local rowsContainer = CreateFrame("Frame", nil, parent)
    rowsContainer:SetPoint("TOPLEFT",  desc, "BOTTOMLEFT",  0, -10)
    rowsContainer:SetPoint("TOPRIGHT", desc, "BOTTOMRIGHT", 0, -10)

    if #buttons == 0 then
        local empty = rowsContainer:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        empty:SetPoint("TOPLEFT",  rowsContainer, "TOPLEFT",  0, 0)
        empty:SetPoint("TOPRIGHT", rowsContainer, "TOPRIGHT", 0, 0)
        empty:SetJustifyH("CENTER")
        empty:SetWordWrap(true)
        empty:SetText(L["MMBTNS_ICONS_EMPTY"])
        empty:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        rowsContainer:SetHeight((empty:GetStringHeight() or 14) + 8)
    else
        local enabled, disabled = {}, {}
        for _, info in ipairs(buttons) do
            if info.seen then
                enabled[#enabled + 1] = info
            else
                disabled[#disabled + 1] = info
            end
        end
        local groupY = 0
        if #enabled > 0 then
            groupY = BuildIconGroup(rowsContainer, L["MMBTNS_ICONS_ENABLED"], enabled, groupY, refreshFn, contentWidth)
        end
        if #disabled > 0 then
            groupY = BuildIconGroup(rowsContainer, L["MMBTNS_ICONS_DISABLED_INSTALLED"], disabled, groupY, refreshFn, contentWidth)
        end
        rowsContainer:SetHeight(math.max(1, math.abs(groupY)))
    end

    -- For the outer yOffset accounting we still need *some* estimate of the
    -- description's rendered height. GetStringHeight may under-report on
    -- first build; pad generously so the scroll area is never shorter than
    -- the content. The rows themselves are positioned correctly regardless
    -- because rowsContainer is anchored relative to desc, not via this math.
    local descH = desc:GetStringHeight() or 14
    if descH < 28 then descH = 28 end
    return yOffset - descH - 10 - rowsContainer:GetHeight() - 4
end

-- ─── Helpers ────────────────────────────────────────────────────────────────

local ROW_HEIGHT   = 28
local SLIDER_HEIGHT = 42

local function AddLabel(parent, cy, text, color)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, cy)
    fs:SetText(text)
    fs:SetTextColor(OneWoW_GUI:GetThemeColor(color or "TEXT_SECONDARY"))
    return fs, cy - fs:GetStringHeight() - 4
end

local function AddDescription(parent, cy, text, contentWidth)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    local left, right = 36, 12
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", left, cy)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetSpacing(2)
    -- Card content width may still be 0 at build time; SetWidth from the
    -- stack's contentWidth so GetStringHeight reflects wrapped lines.
    local w = tonumber(contentWidth) or 0
    if w < 1 then
        w = parent:GetWidth() or 0
    end
    if w >= 1 then
        fs:SetWidth(math.max(1, w - left - right))
    else
        fs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -right, cy)
    end
    fs:SetText(text)
    fs:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    return fs, cy - (fs:GetStringHeight() or 14) - 8
end

-- ─── Main settings content builder ─────────────────────────────────────────

local function BuildContent(container, onRelayout)
    local s = GetSettings()
    local fanOn = FanLayoutOn()
    local gridOn = not fanOn

    local stack = OneWoW_GUI:CreateCardStack(container, {
        getCollapsed = function(key) return collapsedCards[key] end,
        setCollapsed = function(key, collapsed) collapsedCards[key] = collapsed end,
    })
    if onRelayout then
        stack.OnRelayout = onRelayout
    end

    -- ── Behavior ────────────────────────────────────────────────────────────
    stack:AddCard("mmbtns:behavior", L["MMBTNS_BEHAVIOR_HEADER"], function(content, contentWidth)
        local cy = 0

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_COLLECT"],
            description = L["MMBTNS_COLLECT_DESC"],
            value = s.collectConsent == true,
            isEnabled = true,
            onValueChange = function(newVal)
                MinimapButtonsModule:SetCollectConsent(newVal)
            end,
        })

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_SHOW_DISABLED"],
            description = L["MMBTNS_SHOW_DISABLED_DESC"],
            value = s.showDisabled == true,
            isEnabled = true,
            onValueChange = function(newVal)
                s.showDisabled = newVal and true or false
                MinimapButtonsModule:LayoutContainer()
            end,
        })

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_SHOW_PANEL"],
            description = L["MMBTNS_SHOW_PANEL_DESC"],
            value = s.showPanel ~= false,
            isEnabled = gridOn,
            onValueChange = function(newVal)
                s.showPanel = newVal and true or false
                MinimapButtonsModule:LayoutContainer()
            end,
        })

        local closeMode = s.closeMode or "autoclose"
        local closeLabels = {
            stayopen = L["MMBTNS_STAY_OPEN"],
            autoclose = L["MMBTNS_AUTO_CLOSE"],
        }

        local closeLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        closeLabel:SetPoint("TOPLEFT", content, "TOPLEFT", 12, cy)
        closeLabel:SetText(L["MMBTNS_CLOSE_MODE"] .. ":")
        closeLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

        local closeDropdown, closeDropdownText = OneWoW_GUI:CreateDropdown(content, {
            width = 140,
            height = 26,
            text = closeLabels[closeMode] or closeLabels.autoclose,
        })
        closeDropdown:SetPoint("LEFT", closeLabel, "RIGHT", 8, 0)
        closeDropdown._activeValue = closeMode
        MuteControl(closeLabel, gridOn)
        MuteControl(closeDropdown, gridOn)

        OneWoW_GUI:AttachFilterMenu(closeDropdown, {
            searchable = false,
            menuHeight = 90,
            buildItems = function()
                return {
                    { value = "stayopen", text = L["MMBTNS_STAY_OPEN"] },
                    { value = "autoclose", text = L["MMBTNS_AUTO_CLOSE"] },
                }
            end,
            getActiveValue = function()
                return GetSettings().closeMode or "autoclose"
            end,
            onSelect = function(value, text)
                local prev = s.closeMode
                s.closeMode = value
                closeDropdown._activeValue = value
                closeDropdownText:SetText(text)
                if value == "stayopen" then
                    MinimapButtonsModule:CancelAutoCloseTimer()
                end
                if prev ~= value then
                    MinimapButtonsModule._refreshCustomDetail()
                end
            end,
        })
        cy = cy - 32

        if s.closeMode == "autoclose" then
            local delayLabel
            delayLabel, cy = AddLabel(content, cy,
                string.format("%s: %d", L["MMBTNS_AUTO_CLOSE_DELAY"], s.autoCloseDelay or 3))

            local delaySlider = OneWoW_GUI:CreateSlider(content, {
                minVal     = 1,
                maxVal     = 10,
                step       = 1,
                currentVal = s.autoCloseDelay or 3,
                width      = 260,
                fmt        = "%d",
                onChange    = function(val)
                    s.autoCloseDelay = val
                    delayLabel:SetText(string.format("%s: %d", L["MMBTNS_AUTO_CLOSE_DELAY"], val))
                end,
            })
            delaySlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
            MuteControl(delayLabel, gridOn)
            MuteControl(delaySlider, gridOn)
            cy = cy - SLIDER_HEIGHT
        end

        local function DesignerButton(id)
            local slot = "qol:collector:" .. id
            return OneWoW_GUI:CreateFitTextButton(content, {
                text = L["ICON_DESIGNER"], height = 24,
                onClick = function()
                    OneWoW_GUI:ShowIconSlotPicker(slot, {
                        allowClear = true,
                        onAccept = function() MinimapButtonsModule:UpdateIcon() end,
                    })
                end,
            })
        end
        local hubDesigner = DesignerButton("hub")
        hubDesigner:SetPoint("TOPLEFT", content, "TOPLEFT", 12, cy)
        cy = cy - hubDesigner:GetHeight() - 6

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_ENHANCED_MENU"],
            description = L["MMBTNS_ENHANCED_MENU_DESC"],
            value = s.enhancedMenu == true,
            isEnabled = true,
            onValueChange = function(newVal)
                s.enhancedMenu = newVal
                MinimapButtonsModule:Refresh()
                MinimapButtonsModule._refreshCustomDetail()
            end,
        })

        if s.enhancedMenu then
            local _, extrasCy = AddDescription(content, cy, L["MMBTNS_ENHANCED_EXTRAS_DESC"], contentWidth)
            cy = extrasCy

            for _, tile in ipairs(MinimapButtonsModule:GetEnhancedTileCatalog()) do
                local capturedId = tile.id
                local cb = OneWoW_GUI:CreateCheckbox(content, {
                    label   = tile.label,
                    checked = tile.shown,
                    onClick = function(myself)
                        MinimapButtonsModule:SetEnhancedTileShown(capturedId, myself:GetChecked())
                    end,
                })
                cb:SetPoint("TOPLEFT", content, "TOPLEFT", 36, cy)
                if not tile.available then
                    cb.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                end
                local designer = DesignerButton(capturedId)
                if cb.label:GetStringWidth() + designer:GetWidth() + 90 > contentWidth then
                    cy = cy - ROW_HEIGHT
                    designer:SetPoint("TOPLEFT", content, "TOPLEFT", 60, cy)
                else
                    designer:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, cy)
                end
                cy = cy - math.max(ROW_HEIGHT, designer:GetHeight() + 4)
            end
        end

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_LOCK_POSITION"],
            value = s.locked == true,
            isEnabled = true,
            onValueChange = function(newVal)
                s.locked = newVal
            end,
        })

        -- Also Show on Minimap: collected buttons keep their normal entry in the
        -- collector AND get a click-through copy back on the minimap edge.
        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_ALSO_SHOW_ON_MINIMAP"],
            description = L["MMBTNS_ALSO_SHOW_ON_MINIMAP_DESC"],
            value = s.alsoShowOnMinimap == true,
            isEnabled = true,
            onValueChange = function(newVal)
                s.alsoShowOnMinimap = newVal
                MinimapButtonsModule:Refresh()
            end,
        })

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_SHOW_TOOLTIPS"],
            value = s.showTooltips == true,
            isEnabled = true,
            onValueChange = function(newVal)
                s.showTooltips = newVal
            end,
        })

        local growDir = s.growDirection or "down"
        local growDirLabels = {
            down = L["DOWN"],
            up = L["UP"],
            left = L["MMBTNS_GROW_LEFT"],
            right = L["MMBTNS_GROW_RIGHT"],
        }

        local growDirLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        growDirLabel:SetPoint("TOPLEFT", content, "TOPLEFT", 12, cy)
        growDirLabel:SetText(L["GROW_DIRECTION"] .. ":")
        growDirLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

        local growDirDropdown, growDirDropdownText = OneWoW_GUI:CreateDropdown(content, {
            width = 120,
            height = 26,
            text = growDirLabels[growDir] or growDirLabels.down,
        })
        growDirDropdown:SetPoint("LEFT", growDirLabel, "RIGHT", 8, 0)
        growDirDropdown._activeValue = growDir
        MuteControl(growDirLabel, gridOn)
        MuteControl(growDirDropdown, gridOn)

        OneWoW_GUI:AttachFilterMenu(growDirDropdown, {
            searchable = false,
            menuHeight = 140,
            buildItems = function()
                return {
                    { value = "down", text = L["DOWN"] },
                    { value = "up", text = L["UP"] },
                    { value = "left", text = L["MMBTNS_GROW_LEFT"] },
                    { value = "right", text = L["MMBTNS_GROW_RIGHT"] },
                }
            end,
            getActiveValue = function()
                return GetSettings().growDirection or "down"
            end,
            onSelect = function(value, text)
                s.growDirection = value
                growDirDropdown._activeValue = value
                growDirDropdownText:SetText(text)
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        cy = cy - 32

        return math.max(1, math.abs(cy))
    end)

    -- ── Fan ─────────────────────────────────────────────────────────────────
    stack:AddCard("mmbtns:fan", L["MMBTNS_LAYOUT_FAN"], function(content, contentWidth)
        local cy = 0

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_LAYOUT_FAN"],
            description = L["MMBTNS_LAYOUT_FAN_DESC"],
            value = fanOn,
            isEnabled = true,
            onValueChange = function(newVal)
                ns.ModuleRegistry:SetToggleValue("minimapbuttons", "layoutFan", newVal)
            end,
        })

        local shape = s.fanShape or "fan"
        local dirOn = fanOn and shape ~= "ring"
        local shapeLabels = {
            fan = L["MMBTNS_FAN_SHAPE_FAN"],
            ring = L["MMBTNS_FAN_SHAPE_RING"],
        }
        local shapeLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        shapeLabel:SetPoint("TOPLEFT", content, "TOPLEFT", 12, cy)
        shapeLabel:SetText(L["MMBTNS_FAN_SHAPE"] .. ":")
        shapeLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
        local shapeDropdown, shapeDropdownText = OneWoW_GUI:CreateDropdown(content, {
            width = 120,
            height = 26,
            text = shapeLabels[shape] or shapeLabels.fan,
        })
        shapeDropdown:SetPoint("LEFT", shapeLabel, "RIGHT", 8, 0)
        shapeDropdown._activeValue = shape
        MuteControl(shapeLabel, fanOn)
        MuteControl(shapeDropdown, fanOn)
        OneWoW_GUI:AttachFilterMenu(shapeDropdown, {
            searchable = false,
            menuHeight = 90,
            buildItems = function()
                return {
                    { value = "fan", text = L["MMBTNS_FAN_SHAPE_FAN"] },
                    { value = "ring", text = L["MMBTNS_FAN_SHAPE_RING"] },
                }
            end,
            getActiveValue = function()
                return GetSettings().fanShape or "fan"
            end,
            onSelect = function(value, text)
                s.fanShape = value
                shapeDropdown._activeValue = value
                shapeDropdownText:SetText(text)
                MinimapButtonsModule:LayoutContainer()
                MinimapButtonsModule._refreshCustomDetail()
            end,
        })
        cy = cy - 28
        local _, shapeDescCy = AddDescription(content, cy, L["MMBTNS_FAN_SHAPE_DESC"], contentWidth)
        cy = shapeDescCy

        local dir = s.fanDirection or "auto"
        local dirLabels = {
            auto = L["MMBTNS_FAN_AUTO"],
            up = L["UP"],
            down = L["DOWN"],
            left = L["MMBTNS_GROW_LEFT"],
            right = L["MMBTNS_GROW_RIGHT"],
        }
        local dirLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        dirLabel:SetPoint("TOPLEFT", content, "TOPLEFT", 12, cy)
        dirLabel:SetText(L["MMBTNS_FAN_DIRECTION"] .. ":")
        dirLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
        local dirDropdown, dirDropdownText = OneWoW_GUI:CreateDropdown(content, {
            width = 120,
            height = 26,
            text = dirLabels[dir] or dirLabels.auto,
        })
        dirDropdown:SetPoint("LEFT", dirLabel, "RIGHT", 8, 0)
        dirDropdown._activeValue = dir
        MuteControl(dirLabel, dirOn)
        MuteControl(dirDropdown, dirOn)
        OneWoW_GUI:AttachFilterMenu(dirDropdown, {
            searchable = false,
            menuHeight = 160,
            buildItems = function()
                return {
                    { value = "auto", text = L["MMBTNS_FAN_AUTO"] },
                    { value = "up", text = L["UP"] },
                    { value = "down", text = L["DOWN"] },
                    { value = "left", text = L["MMBTNS_GROW_LEFT"] },
                    { value = "right", text = L["MMBTNS_GROW_RIGHT"] },
                }
            end,
            getActiveValue = function()
                return GetSettings().fanDirection or "auto"
            end,
            onSelect = function(value, text)
                s.fanDirection = value
                dirDropdown._activeValue = value
                dirDropdownText:SetText(text)
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        cy = cy - 28
        local dirDesc, dirDescCy = AddDescription(content, cy, L["MMBTNS_FAN_DIR_DESC"], contentWidth)
        MuteControl(dirDesc, dirOn)
        cy = dirDescCy

        cy = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = cy,
            contentWidth = contentWidth,
            label = L["MMBTNS_FAN_ONEWOW"],
            description = L["MMBTNS_FAN_ONEWOW_DESC"],
            value = s.fanOneWoW ~= false,
            isEnabled = fanOn,
            onValueChange = function(newVal)
                s.fanOneWoW = newVal and true or false
                MinimapButtonsModule:LayoutContainer()
            end,
        })

        local fanSize = s.fanButtonSize or 30
        local fanSizeLabel
        fanSizeLabel, cy = AddLabel(content, cy,
            string.format("%s: %d", L["BUTTON_SIZE"], fanSize))
        local fanSizeSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 24,
            maxVal     = 48,
            step       = 2,
            currentVal = fanSize,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.fanButtonSize = val
                fanSizeLabel:SetText(string.format("%s: %d", L["BUTTON_SIZE"], val))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        fanSizeSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(fanSizeLabel, fanOn)
        MuteControl(fanSizeSlider, fanOn)
        cy = cy - SLIDER_HEIGHT

        local fanScale = s.fanButtonScale or 10
        local fanScaleLabel
        fanScaleLabel, cy = AddLabel(content, cy,
            string.format("%s: %.1f", L["MMBTNS_BUTTON_SCALE"], fanScale / 10))
        local fanScaleSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 1,
            maxVal     = 50,
            step       = 1,
            currentVal = fanScale,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.fanButtonScale = val
                fanScaleLabel:SetText(string.format("%s: %.1f", L["MMBTNS_BUTTON_SCALE"], val / 10))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        fanScaleSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(fanScaleLabel, fanOn)
        MuteControl(fanScaleSlider, fanOn)
        cy = cy - SLIDER_HEIGHT

        local fanSpacing = s.fanButtonSpacing or 1
        local fanSpacingLabel
        fanSpacingLabel, cy = AddLabel(content, cy,
            string.format("%s: %d", L["MMBTNS_BUTTON_SPACING"], fanSpacing))
        local fanSpacingSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 0,
            maxVal     = 8,
            step       = 1,
            currentVal = fanSpacing,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.fanButtonSpacing = val
                fanSpacingLabel:SetText(string.format("%s: %d", L["MMBTNS_BUTTON_SPACING"], val))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        fanSpacingSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(fanSpacingLabel, fanOn)
        MuteControl(fanSpacingSlider, fanOn)
        cy = cy - SLIDER_HEIGHT

        local delay = s.fanCloseDelay or 2
        local delayLabel
        delayLabel, cy = AddLabel(content, cy,
            string.format("%s: %d", L["MMBTNS_FAN_CLOSE_DELAY"], delay))
        local delaySlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 1,
            maxVal     = 30,
            step       = 1,
            currentVal = delay,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.fanCloseDelay = val
                delayLabel:SetText(string.format("%s: %d", L["MMBTNS_FAN_CLOSE_DELAY"], val))
            end,
        })
        delaySlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(delayLabel, fanOn)
        MuteControl(delaySlider, fanOn)
        cy = cy - SLIDER_HEIGHT

        return math.max(1, math.abs(cy))
    end)

    -- ── Layout ──────────────────────────────────────────────────────────────
    stack:AddCard("mmbtns:layout", L["MMBTNS_LAYOUT_HEADER"], function(content, _)
        local cy = 0

        local colsLabel
        colsLabel, cy = AddLabel(content, cy,
            string.format("%s: %d", L["MMBTNS_MAX_COLUMNS"], s.maxColumns))

        local colsSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 1,
            maxVal     = 20,
            step       = 1,
            currentVal = s.maxColumns,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.maxColumns = val
                colsLabel:SetText(string.format("%s: %d", L["MMBTNS_MAX_COLUMNS"], val))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        colsSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(colsLabel, gridOn)
        MuteControl(colsSlider, gridOn)
        cy = cy - SLIDER_HEIGHT

        local rowsDisplay = s.maxRows == 0 and "∞" or tostring(s.maxRows)
        local rowsLabel
        rowsLabel, cy = AddLabel(content, cy,
            string.format("%s: %s", L["MMBTNS_MAX_ROWS"], rowsDisplay))

        local rowsSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 0,
            maxVal     = 10,
            step       = 1,
            currentVal = s.maxRows,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.maxRows = val
                local display = val == 0 and "∞" or tostring(val)
                rowsLabel:SetText(string.format("%s: %s", L["MMBTNS_MAX_ROWS"], display))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        rowsSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(rowsLabel, gridOn)
        MuteControl(rowsSlider, gridOn)
        cy = cy - SLIDER_HEIGHT

        local rowsDesc = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        rowsDesc:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        rowsDesc:SetText(L["MMBTNS_MAX_ROWS_DESC"])
        rowsDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        MuteControl(rowsDesc, gridOn)
        cy = cy - rowsDesc:GetStringHeight() - 10

        local sizeLabel
        sizeLabel, cy = AddLabel(content, cy,
            string.format("%s: %d", L["BUTTON_SIZE"], s.buttonSize))

        local sizeSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 24,
            maxVal     = 48,
            step       = 2,
            currentVal = s.buttonSize,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.buttonSize = val
                sizeLabel:SetText(string.format("%s: %d", L["BUTTON_SIZE"], val))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        sizeSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(sizeLabel, gridOn)
        MuteControl(sizeSlider, gridOn)
        cy = cy - SLIDER_HEIGHT

        local scaleLabel
        scaleLabel, cy = AddLabel(content, cy,
            string.format("%s: %.1f", L["MMBTNS_BUTTON_SCALE"], (s.buttonScale or 10) / 10))

        local scaleSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 1,
            maxVal     = 50,
            step       = 1,
            currentVal = s.buttonScale or 10,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.buttonScale = val
                scaleLabel:SetText(string.format("%s: %.1f", L["MMBTNS_BUTTON_SCALE"], val / 10))
                MinimapButtonsModule:ApplyButtonScale()
            end,
        })
        scaleSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(scaleLabel, gridOn)
        MuteControl(scaleSlider, gridOn)
        cy = cy - SLIDER_HEIGHT

        local spacingLabel
        spacingLabel, cy = AddLabel(content, cy,
            string.format("%s: %d", L["MMBTNS_BUTTON_SPACING"], s.buttonSpacing))

        local spacingSlider = OneWoW_GUI:CreateSlider(content, {
            minVal     = 0,
            maxVal     = 8,
            step       = 1,
            currentVal = s.buttonSpacing,
            width      = 260,
            fmt        = "%d",
            onChange    = function(val)
                s.buttonSpacing = val
                spacingLabel:SetText(string.format("%s: %d", L["MMBTNS_BUTTON_SPACING"], val))
                MinimapButtonsModule:LayoutContainer()
            end,
        })
        spacingSlider:SetPoint("TOPLEFT", content, "TOPLEFT", 24, cy)
        MuteControl(spacingLabel, gridOn)
        MuteControl(spacingSlider, gridOn)
        cy = cy - SLIDER_HEIGHT + 4

        return math.max(1, math.abs(cy))
    end)

    -- ── Detected Minimap Icons ──────────────────────────────────────────────
    stack:AddCard("mmbtns:icons", L["MMBTNS_ICONS_HEADER"], function(content, contentWidth)
        local cy = BuildMinimapIconsSection(content, 0, function()
            MinimapButtonsModule._refreshCustomDetail()
        end, contentWidth)
        return math.max(1, math.abs(cy))
    end)

    stack:Finish()
    return -container:GetHeight()
end

-- ─── CreateCustomDetail (called by the module feature panel framework) ──────

function MinimapButtonsModule:CreateCustomDetail(detailScrollChild, yOffset, _)
    if detailScrollChild._mmbtnContainer then
        OneWoW_GUI:ClearFrame(detailScrollChild._mmbtnContainer)
    end

    local container = detailScrollChild._mmbtnContainer or CreateFrame("Frame", nil, detailScrollChild)
    detailScrollChild._mmbtnContainer = container
    container:SetParent(detailScrollChild)
    container:ClearAllPoints()
    container:SetPoint("TOPLEFT",  detailScrollChild, "TOPLEFT",  0, yOffset)
    container:SetPoint("TOPRIGHT", detailScrollChild, "TOPRIGHT", 0, yOffset)
    container:Show()

    local capturedYOffset = yOffset

    local function updateDetailHeight()
        detailScrollChild:SetHeight(math.abs(capturedYOffset) + container:GetHeight() + 20)
        if detailScrollChild.updateThumb then
            detailScrollChild.updateThumb()
        end
    end

    self._refreshCustomDetail = function()
        OneWoW_GUI:ClearFrame(container)
        BuildContent(container, updateDetailHeight)
        updateDetailHeight()
    end

    local cy = BuildContent(container, updateDetailHeight)

    C_Timer.After(0.2, function()
        MinimapButtonsModule:TryCollectPrompt(true)
    end)

    return yOffset + cy
end
