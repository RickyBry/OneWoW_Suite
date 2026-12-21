local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

-- Dev shortcut for the shared Display settings. Opens on login and reload
-- when ns.DebugMode is 2 (UI/Test/Register.lua). Retail and Forever only.

local DebugPanel = {}
ns.DebugPanel = DebugPanel

local dialog = nil

local function LangNative(code)
    for _, entry in ipairs(ns.Locale.SUPPORTED) do
        if entry.code == code then
            return entry.native
        end
    end
    return code
end

local function HubNavLabel(value)
    if value == "tabs" then
        return ns.L["HUB_NAV_TABS"]
    end
    return ns.L["HUB_NAV_DROPDOWNS"]
end

local function FormatOffset(value)
    if value > 0 then
        return "+" .. value
    end
    return tostring(value)
end

local function OpenUITest()
    OneWoW:EnsureLoaded("OneWoW_Utility_DevTool")
    local slash = SlashCmdList["ONEWOW_DEVTOOL"]
    if slash then
        slash("test")
    end
end

local function ShouldAutoShow()
    if ns.DebugMode ~= 2 then
        return false
    end
    return ns.Flavor == "retail" or ns.Flavor == "forever"
end

local iconWatch = {
    on = false,
    path = nil,
    tone = nil,
    box = nil,
    overlay = nil,
    tip = nil,
    text = nil,
    copyFrame = nil,
}

local function IconUnderCursor(cx, cy)
    local best
    local function Consider(tex)
        local path = tex._owgMediaPath
        if type(path) ~= "string" then
            return
        end
        if not tex:IsShown() or not tex:IsVisible() then
            return
        end
        local scale = tex:GetEffectiveScale()
        local left, bottom, right, top = tex:GetLeft(), tex:GetBottom(), tex:GetRight(), tex:GetTop()
        if not left or not bottom or not right or not top then
            return
        end
        if cx < left * scale or cx > right * scale or cy < bottom * scale or cy > top * scale then
            return
        end
        local missing = tex._owgMediaMissing and true or false
        if not missing and path:gsub("/", "\\"):lower():find("\\ui\\", 1, true) then
            return
        end
        local area = (right - left) * (top - bottom)
        if not best or (missing and not best.missing) or (missing == best.missing and area < best.area) then
            best = { path = path, missing = missing, area = area }
        end
    end
    local function Scan(frame)
        if not frame or frame:IsForbidden() then
            return
        end
        if frame == iconWatch.overlay or frame == iconWatch.tip then
            return
        end
        if frame.GetRegions then
            for _, region in ipairs({ frame:GetRegions() }) do
                if region:GetObjectType() == "Texture" then
                    Consider(region)
                end
            end
        end
        local kind = frame:GetObjectType()
        if kind == "Button" or kind == "CheckButton" then
            local faces = {
                frame:GetNormalTexture(),
                frame:GetPushedTexture(),
                frame:GetHighlightTexture(),
            }
            if kind == "CheckButton" then
                faces[#faces + 1] = frame:GetCheckedTexture()
            end
            for i = 1, #faces do
                if faces[i] then
                    Consider(faces[i])
                end
            end
        end
    end
    iconWatch.overlay:EnableMouse(false)
    local stack = C_System.GetFrameStack()
    for i = 1, #stack do
        Scan(stack[i])
    end
    local overPanel = dialog and dialog:IsShown() and dialog:IsMouseOver()
    iconWatch.overlay:EnableMouse(not overPanel)
    return best
end

local function PlaceIconTip()
    local tip = iconWatch.tip
    local text = iconWatch.text
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    x, y = x / scale, y / scale
    local maxW = math.max(160, GetScreenWidth() - 24)
    text:SetWordWrap(false)
    local w = text:GetUnboundedStringWidth()
    if w < 8 then
        w = 8
    end
    if w > maxW then
        text:SetWordWrap(true)
        text:SetWidth(maxW)
        w = maxW
    else
        text:SetWidth(w)
    end
    local h = (text:GetStringHeight() or 14) + 12
    tip:SetSize(w + 16, h)
    local px, py = x + 18, y + 18
    if px + w + 16 > GetScreenWidth() then
        px = x - w - 28
    end
    if py + h > GetScreenHeight() then
        py = y - h - 12
    end
    if px < 4 then
        px = 4
    end
    if py < 4 then
        py = 4
    end
    tip:ClearAllPoints()
    tip:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", px, py)
end

local function EnsureIconWatch()
    if iconWatch.overlay then
        return
    end
    local overlay = CreateFrame("Frame", nil, UIParent)
    overlay:SetAllPoints(UIParent)
    overlay:SetFrameStrata("FULLSCREEN_DIALOG")
    overlay:EnableMouse(true)
    overlay:EnableKeyboard(true)
    overlay:Hide()
    iconWatch.overlay = overlay

    local tip = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_DebugIconWatch",
        width = 200,
        height = 28,
        shadow = false,
    })
    tip:SetFrameStrata("TOOLTIP")
    tip:EnableMouse(false)
    tip:Hide()
    local text = OneWoW_GUI:CreateFS(tip, 12)
    text:SetPoint("TOPLEFT", tip, "TOPLEFT", 8, -6)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
    iconWatch.tip = tip
    iconWatch.text = text
    iconWatch.tone = "TEXT_PRIMARY"

    local nextSample = 0
    overlay:SetScript("OnUpdate", function()
        local now = GetTime()
        if now < nextSample then
            return
        end
        nextSample = now + 0.05
        if iconWatch.copyFrame and iconWatch.copyFrame:IsShown() then
            tip:Hide()
            return
        end
        local found = IconUnderCursor(GetCursorPosition())
        local label
        local tone
        if not found then
            iconWatch.path = nil
            label = ns.L["DEBUG_ICON_NONE"]
            tone = "TEXT_MUTED"
        else
            iconWatch.path = found.path
            if found.missing then
                label = string.format(ns.L["DEBUG_ICON_MISSING"], found.path)
                tone = "TEXT_WARNING"
            else
                label = found.path
                tone = "TEXT_PRIMARY"
            end
        end
        if iconWatch.tone ~= tone then
            iconWatch.tone = tone
            OneWoW_GUI:BindThemeColor(text, "text", tone)
        end
        text:SetText(label)
        PlaceIconTip()
        tip:Show()
    end)
    overlay:SetScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            DebugPanel:SetIconWatch(false)
            return
        end
        if button ~= "LeftButton" or not iconWatch.path then
            return
        end
        ns.CopyPaste:Copy(ns.L["UITEST_COPY_TEXT"], iconWatch.path, {
            readOnly = true,
            autoHide = true,
            frameStrata = "TOOLTIP",
        })
        iconWatch.copyFrame = _G["OneWoW_CopyPasteCopyDialog"]
    end)
    overlay:SetScript("OnKeyDown", function(self, key)
        if key == "ESCAPE" then
            self:SetPropagateKeyboardInput(false)
            DebugPanel:SetIconWatch(false)
        else
            self:SetPropagateKeyboardInput(true)
        end
    end)
end

function DebugPanel:SetIconWatch(on)
    iconWatch.on = on and true or false
    if iconWatch.box then
        iconWatch.box:SetChecked(iconWatch.on)
    end
    if not iconWatch.on then
        if iconWatch.overlay then
            iconWatch.overlay:Hide()
        end
        if iconWatch.tip then
            iconWatch.tip:Hide()
        end
        iconWatch.path = nil
        return
    end
    EnsureIconWatch()
    iconWatch.overlay:Show()
end

local function BuildThemeItems()
    local L = ns.L
    local C = OneWoW_GUI.Constants
    local items = { { type = "header", text = SPECIAL } }
    for _, opt in ipairs(C.THEME_SPECIAL_OPTIONS or {}) do
        items[#items + 1] = {
            text = (opt.labelKey and L[opt.labelKey]) or opt.label,
            value = opt.key,
            swatchRGB = { 0.55, 0.45, 0.95 },
        }
    end
    for _, group in ipairs(C.THEME_MENU_GROUPS or {}) do
        items[#items + 1] = {
            type = "header",
            text = (group.titleKey and L[group.titleKey]) or group.title,
        }
        for _, themeKey in ipairs(group.keys) do
            if C.THEMES[themeKey] then
                items[#items + 1] = {
                    text = OneWoW_GUI:GetThemeName(themeKey),
                    value = themeKey,
                    swatchTheme = themeKey,
                }
            end
        end
    end
    return items
end

local function AddCheck(parent, label, checked, onClick)
    return OneWoW_GUI:CreateCheckbox(parent, {
        label = label,
        checked = checked,
        onClick = onClick,
    })
end

local function Build(frame)
    local L = ns.L
    local scroll, content = OneWoW_GUI:CreateScrollFrame(frame, { name = "OneWoW_DebugPanelScroll" })
    local rows = {}

    local function Heading(text)
        local fs = OneWoW_GUI:CreateFS(content, 14)
        fs:SetJustifyH("LEFT")
        fs:SetText(text)
        OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
        rows[#rows + 1] = { widget = fs, height = 18, gap = 4 }
    end

    local watchBox = OneWoW_GUI:CreateCheckbox(content, {
        label = L["DEBUG_ICON_WATCH"],
        checked = iconWatch.on,
        tooltipTitle = L["DEBUG_ICON_WATCH"],
        tooltipText = L["DEBUG_ICON_WATCH_TIP"],
        onClick = function(myself)
            DebugPanel:SetIconWatch(myself:GetChecked())
        end,
    })
    iconWatch.box = watchBox
    rows[#rows + 1] = { widget = watchBox, height = 26 }

    -- Keep the designer in DIALOG with Blizzard's color picker. Raising it to
    -- Debug's FULLSCREEN_DIALOG would cover the native picker.
    local hookedPicker, previousStrata
    local function RaisePicker(picker)
        DebugPanel:SetIconWatch(false)
        if hookedPicker ~= picker then
            hookedPicker = picker
            picker:HookScript("OnHide", function()
                if previousStrata then
                    dialog:SetFrameStrata(previousStrata)
                    previousStrata = nil
                end
            end)
        end
        previousStrata = previousStrata or dialog:GetFrameStrata()
        dialog:SetFrameStrata(picker:GetFrameStrata())
        picker:Raise()
    end

    local pickerButton = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["ICON_DESIGNER"],
        onClick = function() RaisePicker(OneWoW_GUI:ShowIconPickerDialog()) end,
    })
    rows[#rows + 1] = { widget = pickerButton, height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT }

    Heading(LANGUAGE)
    local langDropdown, langText = OneWoW_GUI:CreateDropdown(content, {
        width = 280,
        height = 28,
        text = LangNative(OneWoW_GUI:GetSetting("language") or "enUS"),
    })
    OneWoW_GUI:AttachFilterMenu(langDropdown, {
        searchable = false,
        menuWidth = 240,
        buildItems = function()
            local items = {}
            for _, lang in ipairs(ns.Locale.SUPPORTED) do
                local face = lang.font
                if not face and lang.script then
                    face = OneWoW_GUI:GetFallbackFace(lang.script)
                end
                items[#items + 1] = { text = lang.native, value = lang.code, fontPath = face }
            end
            return items
        end,
        onSelect = function(value, text)
            langText:SetText(text)
            OneWoW_GUI:SetSetting("language", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("language") or "enUS"
        end,
    })
    rows[#rows + 1] = { widget = langDropdown, height = 28, fill = true }

    Heading(L["FONT_SECTION"])
    local fontKey = OneWoW_GUI:GetSetting("font") or "default"
    local fontInfo = OneWoW_GUI:GetFontInfoByKey(fontKey)
    local fontDropdown, fontText = OneWoW_GUI:CreateDropdown(content, {
        width = 280,
        height = 28,
        text = (fontInfo and fontInfo.label) or fontKey,
    })
    OneWoW_GUI:AttachFilterMenu(fontDropdown, {
        searchable = true,
        menuWidth = 260,
        menuHeight = 320,
        buildItems = function()
            local items = {}
            for _, entry in ipairs(OneWoW_GUI:GetFontList()) do
                items[#items + 1] = { text = entry.label, value = entry.key, fontPath = entry.file }
            end
            return items
        end,
        onSelect = function(value, text)
            fontText:SetText(text)
            OneWoW_GUI:SetSetting("font", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("font") or "default"
        end,
    })
    rows[#rows + 1] = { widget = fontDropdown, height = 28, fill = true }

    Heading(L["FONT_SIZE_SECTION"])
    local fontSlider = OneWoW_GUI:CreateRoundSlider(content, 280, -10, 32, 0)
    fontSlider.formatValue = FormatOffset
    fontSlider:SetValue(OneWoW_GUI:GetSetting("fontSizeOffset") or 0)
    fontSlider:HookScript("OnMouseUp", function(myself)
        local val = myself._dragValue
        myself._dragValue = nil
        if val == nil or val == OneWoW_GUI:GetSetting("fontSizeOffset") then
            return
        end
        OneWoW_GUI:SetSetting("fontSizeOffset", val)
    end)
    fontSlider.onChange = function(value)
        if fontSlider.held then
            fontSlider._dragValue = math.floor(value + 0.5)
        end
    end
    rows[#rows + 1] = { widget = fontSlider, height = 48, fill = true }

    Heading(L["MINIMAP_SECTION"])
    rows[#rows + 1] = {
        widget = AddCheck(content, L["MINIMAP_SHOW_BTN"], OneWoW_GUI:GetSetting("minimap.hide") ~= true, function(myself)
            OneWoW_GUI:SetSetting("minimap.hide", not myself:GetChecked())
        end),
        height = 26,
    }
    local iconButton = ns.UI:CreateThemeIconButton(content, RaisePicker)
    rows[#rows + 1] = { widget = iconButton, height = 28, fill = true }

    Heading(L["THEME_SECTION"])
    local themeDropdown, themeText = OneWoW_GUI:CreateDropdown(content, {
        width = 280,
        height = 28,
        text = OneWoW_GUI:GetThemeDisplayName(),
    })
    OneWoW_GUI:AttachFilterMenu(themeDropdown, {
        searchable = true,
        menuWidth = 268,
        menuHeight = 400,
        buildItems = BuildThemeItems,
        onSelect = function(value)
            if value == "random" then
                OneWoW_GUI.Constants.SESSION_RANDOM_THEME_KEY = nil
            end
            OneWoW_GUI:SetSetting("theme", value)
            themeText:SetText(OneWoW_GUI:GetThemeDisplayName())
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("theme")
        end,
    })
    rows[#rows + 1] = { widget = themeDropdown, height = 28, fill = true }
    Heading(L["LOOK_SECTION"])
    local lookDropdown, lookText = OneWoW_GUI:CreateDropdown(content, {
        width = 280,
        height = 28,
        text = OneWoW_GUI:GetLookDisplayName(),
    })
    OneWoW_GUI:AttachFilterMenu(lookDropdown, {
        searchable = false,
        menuWidth = 220,
        buildItems = function()
            local items = {}
            for _, look in ipairs(OneWoW_GUI.Constants.LOOKS) do
                items[#items + 1] = {
                    text = OneWoW_GUI:GetLookName(look.key),
                    value = look.key,
                }
            end
            return items
        end,
        onSelect = function(value)
            OneWoW_GUI:ApplyLook(value)
            lookText:SetText(OneWoW_GUI:GetLookDisplayName())
            themeText:SetText(OneWoW_GUI:GetThemeDisplayName())
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetActiveLookKey()
        end,
    })
    rows[#rows + 1] = { widget = lookDropdown, height = 28, fill = true }
    rows[#rows + 1] = {
        widget = AddCheck(content, L["POPUP_TRIM"], OneWoW_GUI:GetSetting("popupTrim") ~= false, function(myself)
            OneWoW_GUI:SetSetting("popupTrim", myself:GetChecked() and true or false)
        end),
        height = 26,
    }
    rows[#rows + 1] = {
        widget = AddCheck(content, L["DROP_SHADOW"], OneWoW_GUI:GetSetting("dropShadow") ~= false, function(myself)
            OneWoW_GUI:SetSetting("dropShadow", myself:GetChecked() and true or false)
        end),
        height = 26,
    }
    rows[#rows + 1] = {
        widget = AddCheck(content, L["TITLE_BAR_FILL"], OneWoW_GUI:GetSetting("titleBarFill") == true, function(myself)
            OneWoW_GUI:SetSetting("titleBarFill", myself:GetChecked() and true or false)
        end),
        height = 26,
    }
    local function TitleBarModeLabel(mode)
        if mode == "normal" then return L["TITLE_BAR_NORMAL"] end
        if mode == "none" then return NONE end
        return L["TITLE_BAR_THIN"]
    end
    local barModeDrop, barModeText = OneWoW_GUI:CreateDropdown(content, {
        width = 280,
        height = 28,
        text = TitleBarModeLabel(OneWoW_GUI:GetSetting("titleBarMode")),
    })
    OneWoW_GUI:AttachFilterMenu(barModeDrop, {
        searchable = false,
        menuWidth = 180,
        buildItems = function()
            return {
                { text = L["TITLE_BAR_THIN"], value = "thin" },
                { text = L["TITLE_BAR_NORMAL"], value = "normal" },
                { text = NONE, value = "none" },
            }
        end,
        onSelect = function(value, text)
            barModeText:SetText(text)
            OneWoW_GUI:SetSetting("titleBarMode", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("titleBarMode")
        end,
    })
    rows[#rows + 1] = { widget = barModeDrop, height = 28, fill = true }
    Heading(L["HUB_NAV"])
    local navDropdown, navText = OneWoW_GUI:CreateDropdown(content, {
        width = 280,
        height = 28,
        text = HubNavLabel(OneWoW_GUI:GetSetting("hubNav")),
    })
    OneWoW_GUI:AttachFilterMenu(navDropdown, {
        searchable = false,
        menuWidth = 200,
        buildItems = function()
            return {
                { text = L["HUB_NAV_DROPDOWNS"], value = "dropdown" },
                { text = L["HUB_NAV_TABS"], value = "tabs" },
            }
        end,
        onSelect = function(value, text)
            navText:SetText(text)
            OneWoW_GUI:SetSetting("hubNav", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("hubNav")
        end,
    })
    rows[#rows + 1] = { widget = navDropdown, height = 28, fill = true }

    Heading(L["VALUE_DISPLAY_SECTION"])
    rows[#rows + 1] = {
        widget = AddCheck(content, L["VALUE_DISPLAY_LETTERS"], OneWoW_GUI:GetSetting("moneyDisplay.useLetters") and true or false, function(myself)
            OneWoW_GUI:SetSetting("moneyDisplay.useLetters", myself:GetChecked() and true or false)
        end),
        height = 26,
    }
    rows[#rows + 1] = {
        widget = AddCheck(content, L["VALUE_DISPLAY_GROUPING"], OneWoW_GUI:GetSetting("moneyDisplay.useGrouping") ~= false, function(myself)
            OneWoW_GUI:SetSetting("moneyDisplay.useGrouping", myself:GetChecked() and true or false)
        end),
        height = 26,
    }
    rows[#rows + 1] = {
        widget = AddCheck(content, L["VALUE_DISPLAY_REGIONAL"], OneWoW_GUI:GetSetting("moneyDisplay.useRegionalNumbers") ~= false, function(myself)
            OneWoW_GUI:SetSetting("moneyDisplay.useRegionalNumbers", myself:GetChecked() and true or false)
        end),
        height = 26,
    }
    rows[#rows + 1] = {
        widget = AddCheck(content, L["VALUE_DISPLAY_WHITE"], OneWoW_GUI:GetSetting("moneyDisplay.useWhiteValues") and true or false, function(myself)
            OneWoW_GUI:SetSetting("moneyDisplay.useWhiteValues", myself:GetChecked() and true or false)
        end),
        height = 26,
    }

    local function WidgetHeight(widget, fallback)
        if widget.GetMeasuredHeight then
            local h = widget:GetMeasuredHeight()
            if h and h > 1 then return h end
        end
        if widget.GetObjectType and widget:GetObjectType() == "FontString" then
            local h = widget:GetStringHeight() or 0
            if h > 1 then return h end
        end
        local h = widget.GetHeight and widget:GetHeight() or 0
        if h > 1 then return h end
        return fallback
    end

    local function Layout()
        local width = scroll:GetWidth() or 0
        if width < 80 then
            width = 360
        end
        local y = -8
        for _, row in ipairs(rows) do
            local widget = row.widget
            widget:ClearAllPoints()
            widget:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
            if row.fill and widget.SetWidth then
                widget:SetWidth(math.max(140, width - 36))
            end
            y = y - WidgetHeight(widget, row.height) - (row.gap or 8)
        end
        content:SetHeight(math.abs(y) + 12)
    end

    scroll:HookScript("OnSizeChanged", Layout)
    scroll:HookScript("OnShow", Layout)
    OneWoW_GUI:AddFontReflow(content, Layout)
    Layout()
end

function DebugPanel:Show()
    if dialog and dialog:IsShown() then
        dialog:Raise()
        return
    end
    if not dialog then
        local result = OneWoW_GUI:CreateDialog({
            name = "OneWoW_DebugPanel",
            title = ns.L["DEBUG_PANEL_TITLE"],
            width = 440,
            height = 640,
            movable = true,
            showBrand = true,
            buttons = {
                {
                    text = ns.L["RESET_UI_BTN"],
                    onClick = function()
                        ns.UI:ResetUIToDefaults()
                    end,
                },
                {
                    text = RELOADUI,
                    onClick = function()
                        OneWoW_GUI:ReloadUI()
                    end,
                },
                {
                    text = ns.L["UITEST_TITLE"],
                    onClick = function()
                        OpenUITest()
                    end,
                },
            },
        })
        dialog = result.frame
        local function SavePosition()
            local g = ns.db and ns.db.global
            if not g then
                return
            end
            g.debugPanelPosition = g.debugPanelPosition or {}
            OneWoW_GUI:SaveWindowPosition(dialog, g.debugPanelPosition)
        end
        dialog:HookScript("OnDragStop", SavePosition)
        dialog:HookScript("OnHide", SavePosition)
        result.titleBar:HookScript("OnDragStop", SavePosition)
        local saved = ns.db and ns.db.global and ns.db.global.debugPanelPosition
        if not saved or not OneWoW_GUI:RestoreWindowPosition(dialog, saved) then
            dialog:ClearAllPoints()
            dialog:SetPoint("CENTER")
        end
        Build(result.contentFrame)
    end
    dialog:Show()
    dialog:SetFrameStrata("FULLSCREEN_DIALOG")
    dialog:Raise()
    -- FadeIn starts the frame at alpha 0. If that tick never finishes
    -- during login, the panel stays invisible.
    C_Timer.After(0.3, function()
        if dialog then
            dialog:SetAlpha(1)
            dialog:Show()
        end
    end)
end

local autoShowQueued = false

local function TryAutoShow()
    if autoShowQueued or not ShouldAutoShow() then
        return
    end
    autoShowQueued = true
    C_Timer.After(1, function()
        local ok, err = pcall(function()
            DebugPanel:Show()
        end)
        if not ok then
            print(string.format(ns.L["DEBUG_PANEL_ERROR"], tostring(err)))
        end
    end)
end

ns:RegisterCoreLoginHandler("debugPanel", TryAutoShow, "late")
ns:RegisterCoreEnteringWorldHandler("debugPanel", function(isLogin, isReload)
    if isLogin or isReload then
        TryAutoShow()
    end
end)

SLASH_ONEWOW_DEBUG1 = "/1wdebug"
SlashCmdList["ONEWOW_DEBUG"] = function()
    DebugPanel:Show()
end
