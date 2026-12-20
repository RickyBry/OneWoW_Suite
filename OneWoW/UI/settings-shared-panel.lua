local _, ns = ...

-- ============================================================================
-- Shared settings panel (hub Settings → Display sub-tab)
-- ============================================================================
-- Language, theme, font, minimap, and value display.
-- Lives in hub UI (not OneWoW_GUI) — suite units no longer embed this panel.
-- Reads/writes via OneWoW_GUI:GetSetting / SetSetting.
-- ============================================================================

local UI = ns.UI
local OneWoW_GUI = OneWoW_GUI
local Constants = OneWoW_GUI.Constants

local tinsert = tinsert

local DEFAULT_THEME_ICON = Constants.DEFAULT_THEME_ICON

-- Language list comes from the Locale service (ns.Locale.SUPPORTED), the single
-- source of supported locales + native names. Resolve lazily at click time.
local function LangNative(code)
    for _, e in ipairs(ns.Locale.SUPPORTED) do
        if e.code == code then return e.native end
    end
    return code
end

local function CrestLabel(key)
    if key == "seasonal" then return ns.L["ICON_THEME_SEASONAL"] end
    local labels = {
        horde = FACTION_HORDE, alliance = FACTION_ALLIANCE, neutral = FACTION_NEUTRAL,
        silver = ns.L["ICON_THEME_SILVER"], black = ns.L["ICON_THEME_BLACK"],
    }
    local faction, variant = key:gsub("2$", "")
    return (labels[faction] or FACTION_HORDE) .. (variant == 1 and " 2" or " 1")
end

local THEMES = Constants.THEMES
local THEME_SPECIAL_OPTIONS = Constants.THEME_SPECIAL_OPTIONS
local THEME_MENU_GROUPS = Constants.THEME_MENU_GROUPS

local RANDOM_SWATCH = { 0.55, 0.45, 0.95 }

--- Display and Debug share the brand setting, never a free-form design slot.
---@param parent Frame
---@param onOpen fun(picker: Frame)|nil
---@return Button
function UI:CreateThemeIconButton(parent, onOpen)
    local function CurrentKey()
        return OneWoW_GUI:GetSetting("minimap.theme") or DEFAULT_THEME_ICON
    end
    local button = OneWoW_GUI:CreateFitTextButton(parent, {
        text = CrestLabel(CurrentKey()),
        paddingX = 48,
        onClick = function()
            local picker = OneWoW_GUI:ShowIconPickerDialog({
                crestOnly = true,
                currentCrest = CurrentKey(),
                onAccept = function(key)
                    if Constants.ICON_TEXTURES[key] then
                        OneWoW_GUI:SetSetting("minimap.theme", key)
                    end
                end,
            })
            if onOpen then onOpen(picker) end
        end,
    })
    local icon = button:CreateTexture(nil, "OVERLAY")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", button, "LEFT", 8, 0)
    icon:SetTexture(OneWoW_GUI:GetBrandIcon(CurrentKey()))
    button.text:ClearAllPoints()
    button.text:SetPoint("LEFT", button, "LEFT", 32, 0)
    button.text:SetPoint("RIGHT", button, "RIGHT", -8, 0)
    button.text:SetJustifyH("LEFT")
    button.text:SetWordWrap(false)
    if onOpen then
        -- Unlike the hub page, the Debug dialog survives a crest change.
        OneWoW_GUI:RegisterSettingsCallback("OnIconThemeChanged", button, function(myself, key)
            icon:SetTexture(OneWoW_GUI:GetBrandIcon(key))
            myself.text:SetText(CrestLabel(key))
        end)
    end
    return button
end

local function SectionTitle(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 16)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, -12)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return fs
end

local function SectionBody(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, -38)
    fs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -15, -38)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

local function CurrentLine(parent, y)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, y)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return fs
end

local function ShiftDropdownText(dropdown, text, left)
    text:ClearAllPoints()
    text:SetPoint("TOPLEFT", dropdown, "TOPLEFT", left, -2)
    text:SetPoint("BOTTOMRIGHT", dropdown, "BOTTOMRIGHT", -20, 2)
    text:SetJustifyH("LEFT")
    text:SetJustifyV("MIDDLE")
    text:SetWordWrap(false)
end

function UI:BuildSharedSettingsPanel(parent)
    local L = ns.L
    local function Current(value)
        return string.format(L["CURRENT_VALUE"], value)
    end

    local settingLang = OneWoW_GUI:GetSetting("language")
    local currentLang = type(settingLang) == "string" and settingLang or "enUS"
    local currentIconTheme = OneWoW_GUI:GetSetting("minimap.theme") or DEFAULT_THEME_ICON
    local currentFontKey = OneWoW_GUI:GetSetting("font") or "default"
    local currentFontData = OneWoW_GUI:GetFontInfoByKey(currentFontKey)
    local currentFontLabel = currentFontData and currentFontData.label or currentFontKey
    local currentOffset = OneWoW_GUI:GetSetting("fontSizeOffset") or 0

    local isMinimapHidden = OneWoW_GUI:GetSetting("minimap.hide")
    local cards = {}
    local layingOut = false

    local function LineHeight(fs)
        local h = fs:GetStringHeight() or 0
        if h < 1 then
            local _, size = fs:GetFont()
            h = (size or 12) + 2
        end
        return h
    end

    local function MakeCard(span)
        local card = OneWoW_GUI:CreateFrame(parent, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            shadow = true,
        })
        card._span = span or "half"
        tinsert(cards, card)
        return card
    end

    -- Dropdown text is 10px plus the font offset. Grow the control with a
    -- positive offset so the high end of the slider still fits.
    local function DropdownHeight()
        local offset = OneWoW_GUI:GetFontSizeOffset() or 0
        local h = 30 + offset
        if h < 22 then h = 22 end
        return h
    end

    local function FitDropdown(dropdown)
        local h = DropdownHeight()
        dropdown:SetHeight(h)
        dropdown.round:Layout(h >= 26 and 7 or 6, 0, 0)
        return h
    end

    local function Flow(card, rows)
        local y = -14
        for _, row in ipairs(rows) do
            if row.fs then
                row.fs:ClearAllPoints()
                if row.wrap then
                    local width = (card:GetWidth() or 0) - 30
                    if width < 40 then width = 180 end
                    row.fs:SetWidth(width)
                    local text = row.fs:GetText()
                    if text then row.fs:SetText(text) end
                end
                row.fs:SetPoint("TOPLEFT", card, "TOPLEFT", 15, y)
                local h = LineHeight(row.fs)
                if row.rightFs then
                    row.rightFs:ClearAllPoints()
                    row.rightFs:SetPoint("TOPRIGHT", card, "TOPRIGHT", -15, y)
                    local rightH = LineHeight(row.rightFs)
                    if rightH > h then h = rightH end
                end
                y = y - h - (row.gap or 8)
            else
                row.widget:ClearAllPoints()
                row.widget:SetPoint("TOPLEFT", card, "TOPLEFT", row.x or 15, y)
                local h = row.height
                if not h then
                    h = row.widget:GetHeight() or 28
                end
                if row.extra then
                    h = h + row.extra()
                end
                y = y - h - (row.gap or 10)
            end
        end
        return math.abs(y) + 8
    end

    local function Relayout()
        if layingOut then return end
        layingOut = true
        local gap = OneWoW_GUI:SettingsPageGap()
        local y = 0
        local i = 1
        while i <= #cards do
            local card = cards[i]
            local nxt = cards[i + 1]
            local third = cards[i + 2]
            -- Two left panels stacked beside one right panel. The row is as
            -- tall as the right panel, and the lower left panel fills whatever
            -- is left under the upper one.
            local stack = card._span == "stack" and nxt and nxt._span == "stack"
                and third and third._span ~= "full"
            card:ClearAllPoints()
            if stack then
                nxt:ClearAllPoints()
                third:ClearAllPoints()
                card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
                card:SetPoint("TOPRIGHT", parent, "TOP", -gap / 2, y)
                nxt:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
                nxt:SetPoint("TOPRIGHT", parent, "TOP", -gap / 2, y)
                third:SetPoint("TOPLEFT", parent, "TOP", gap / 2, y)
                third:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y)
                local hTop = card.Measure and card:Measure() or 48
                local hBot = nxt.Measure and nxt:Measure() or 48
                local hRight = third.Measure and third:Measure() or 48
                if hTop < 48 then hTop = 48 end
                if hBot < 48 then hBot = 48 end
                if hRight < 48 then hRight = 48 end
                local stackH = hTop + gap + hBot
                local rowH = math.max(stackH, hRight)
                if rowH > stackH then
                    hBot = hBot + (rowH - stackH)
                else
                    hRight = rowH
                end
                card:SetHeight(hTop)
                nxt:ClearAllPoints()
                nxt:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -gap)
                nxt:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -gap)
                nxt:SetHeight(hBot)
                third:SetHeight(hRight)
                y = y - rowH - gap
                i = i + 3
            elseif card._span ~= "full" and nxt and nxt._span ~= "full" and nxt._span ~= "stack" then
                nxt:ClearAllPoints()
                card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
                card:SetPoint("TOPRIGHT", parent, "TOP", -gap / 2, y)
                nxt:SetPoint("TOPLEFT", parent, "TOP", gap / 2, y)
                nxt:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y)
                local h1 = card.Measure and card:Measure() or 48
                local h2 = nxt.Measure and nxt:Measure() or 48
                local h = math.max(h1, h2, 48)
                card:SetHeight(h)
                nxt:SetHeight(h)
                y = y - h - gap
                i = i + 2
            else
                card:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
                card:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, y)
                local h = card.Measure and card:Measure() or 48
                if h < 48 then h = 48 end
                card:SetHeight(h)
                y = y - h - gap
                i = i + 1
            end
        end
        parent:SetHeight(math.abs(y) + 16)
        layingOut = false
    end

    local langCard = MakeCard("stack")
    local langTitle = SectionTitle(langCard, LANGUAGE)
    local langDesc = SectionBody(langCard, L["LANGUAGE_DESC"])
    local currentLangLabel = CurrentLine(langCard, -90)
    currentLangLabel:SetText(Current(LangNative(currentLang)))

    local langDropdown, langDropText = OneWoW_GUI:CreateDropdown(langCard, {
        width = 190,
        height = 30,
        text = LangNative(currentLang),
    })
    langDropdown:SetPoint("TOPLEFT", langCard, "TOPLEFT", 15, -115)
    OneWoW_GUI:AttachFilterMenu(langDropdown, {
        searchable = false,
        menuWidth = 220,
        buildItems = function()
            local items = {}
            for _, lang in ipairs(ns.Locale.SUPPORTED) do
                local face = lang.font
                if not face and lang.script then
                    face = OneWoW_GUI:GetFallbackFace(lang.script)
                end
                tinsert(items, { text = lang.native, value = lang.code, fontPath = face })
            end
            return items
        end,
        onSelect = function(value, text)
            langDropText:SetText(text)
            currentLangLabel:SetText(Current(LangNative(value)))
            OneWoW_GUI:SetSetting("language", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("language") or "enUS"
        end,
    })
    function langCard:Measure()
        local code = OneWoW_GUI:GetSetting("language") or "enUS"
        local face
        for _, lang in ipairs(ns.Locale.SUPPORTED) do
            if lang.code == code then
                face = lang.font
                break
            end
        end
        if face then
            OneWoW_GUI:SafeSetFont(langDropText, face, 10)
            OneWoW_GUI:SafeSetFont(currentLangLabel, face, 12)
        end
        local controlW = (self:GetWidth() or 0) - 30
        if controlW >= 80 then
            langDropdown:SetWidth(controlW)
        end
        local dropH = FitDropdown(langDropdown)
        return Flow(self, {
            { fs = langTitle },
            { fs = langDesc, wrap = true },
            { fs = currentLangLabel },
            { widget = langDropdown, height = dropH, gap = 14 },
        })
    end

    local function HubNavLabel(value)
        if value == "tabs" then return L["HUB_NAV_TABS"] end
        return L["HUB_NAV_DROPDOWNS"]
    end

    local navCard = MakeCard("stack")
    local hubNavTitle = SectionTitle(navCard, L["HUB_NAV"])
    local hubNavDesc = SectionBody(navCard, L["HUB_NAV_DESC"])
    local hubNavDropdown, hubNavDropText = OneWoW_GUI:CreateDropdown(navCard, {
        width = 210,
        height = 30,
        text = HubNavLabel(OneWoW_GUI:GetSetting("hubNav")),
    })
    OneWoW_GUI:AttachFilterMenu(hubNavDropdown, {
        searchable = false,
        menuWidth = 220,
        buildItems = function()
            return {
                { value = "dropdown", text = L["HUB_NAV_DROPDOWNS"] },
                { value = "tabs", text = L["HUB_NAV_TABS"] },
            }
        end,
        onSelect = function(value)
            if value ~= "tabs" then value = "dropdown" end
            hubNavDropText:SetText(HubNavLabel(value))
            OneWoW_GUI:SetSetting("hubNav", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("hubNav")
        end,
    })
    local designerMenu = OneWoW_GUI:CreateDropdown(navCard, {
        width = 210,
        height = 30,
        text = L["ICON_DESIGNER"],
    })
    OneWoW_GUI:AttachFilterMenu(designerMenu, {
        searchable = true,
        menuWidth = 320,
        menuHeight = 360,
        buildItems = function()
            local items = UI:BuildNavigationIconItems()
            tinsert(items, { type = "header", text = L["HOME_TAB"] })
            for _, entry in ipairs(ns.FirstRun.CATALOG) do
                tinsert(items, { value = "feature:" .. entry.addonName, text = L[entry.labelKey] })
            end
            tinsert(items, { type = "header", text = L["TOAST_ALERTS_SUBTAB"] })
            tinsert(items, { value = "core:toast:loot", text = L["TOAST_DETECTIONTYPES_TITLE"] })
            tinsert(items, { value = "core:toast:notes", text = L["TOAST_NOTEALERTS_TITLE"] })
            tinsert(items, { value = "core:toast:upgrade", text = L["TOAST_UPGRADES_TITLE"] })
            tinsert(items, { value = "core:toast:instance", text = L["TOAST_INSTANCES_TITLE"] })
            return items
        end,
        onSelect = function(slot)
            OneWoW_GUI:ShowIconSlotPicker(slot, { allowClear = true })
        end,
    })
    function navCard:Measure()
        local controlW = (self:GetWidth() or 0) - 30
        if controlW >= 80 then
            hubNavDropdown:SetWidth(controlW)
            designerMenu:SetWidth(controlW)
        end
        local dropH = FitDropdown(hubNavDropdown)
        return Flow(self, {
            { fs = hubNavTitle },
            { fs = hubNavDesc, wrap = true },
            { widget = hubNavDropdown, height = dropH, gap = 14 },
            { widget = designerMenu, height = FitDropdown(designerMenu) },
        })
    end

    local themeCard = MakeCard()
    local themeTitle = SectionTitle(themeCard, L["THEME_SECTION"])
    local themeDesc = SectionBody(themeCard, L["THEME_DESC"])
    OneWoW_GUI:ApplyTheme()
    local currentThemeName = OneWoW_GUI:GetThemeDisplayName()
    local currentThemeLabel = CurrentLine(themeCard, -90)
    currentThemeLabel:SetText(Current(currentThemeName))

    local themeDropdown, themeDropText = OneWoW_GUI:CreateDropdown(themeCard, {
        width = 210,
        height = 30,
        text = currentThemeName,
    })
    themeDropdown:SetPoint("TOPLEFT", themeCard, "TOPLEFT", 15, -115)
    local themeColorPreview = themeDropdown:CreateTexture(nil, "OVERLAY")
    themeColorPreview:SetSize(14, 14)
    themeColorPreview:SetPoint("LEFT", themeDropdown, "LEFT", 8, 0)
    OneWoW_GUI:BindThemeColor(themeColorPreview, "texture", "ACCENT_PRIMARY")
    ShiftDropdownText(themeDropdown, themeDropText, 28)

    local function BuildThemeItems()
        local items = {}
        tinsert(items, { type = "header", text = SPECIAL })
        for _, opt in ipairs(THEME_SPECIAL_OPTIONS or {}) do
            tinsert(items, {
                text = (opt.labelKey and L[opt.labelKey]) or opt.label,
                value = opt.key,
                swatchRGB = RANDOM_SWATCH,
            })
        end
        for _, group in ipairs(THEME_MENU_GROUPS or {}) do
            tinsert(items, {
                type = "header",
                text = (group.titleKey and L[group.titleKey]) or group.title,
            })
            for _, themeKey in ipairs(group.keys) do
                if THEMES[themeKey] then
                    tinsert(items, {
                        text = OneWoW_GUI:GetThemeName(themeKey),
                        value = themeKey,
                        swatchTheme = themeKey,
                    })
                end
            end
        end
        return items
    end

    OneWoW_GUI:AttachFilterMenu(themeDropdown, {
        searchable = true,
        menuWidth = 268,
        menuHeight = 400,
        buildItems = BuildThemeItems,
        onSelect = function(value)
            if value == "random" then
                Constants.SESSION_RANDOM_THEME_KEY = nil
            end
            OneWoW_GUI:SetSetting("theme", value)
            local name = OneWoW_GUI:GetThemeDisplayName()
            currentThemeLabel:SetText(Current(name))
            themeDropText:SetText(name)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("theme")
        end,
    })

    local trimBox = OneWoW_GUI:CreateCheckbox(themeCard, {
        label = L["POPUP_TRIM"],
        checked = OneWoW_GUI:GetSetting("popupTrim") ~= false,
        onClick = function(self)
            OneWoW_GUI:SetSetting("popupTrim", self:GetChecked() and true or false)
        end,
    })
    trimBox:SetPoint("TOPLEFT", themeCard, "TOPLEFT", 12, -156)

    local shadowBox = OneWoW_GUI:CreateCheckbox(themeCard, {
        label = L["DROP_SHADOW"],
        checked = OneWoW_GUI:GetSetting("dropShadow") ~= false,
        onClick = function(self)
            OneWoW_GUI:SetSetting("dropShadow", self:GetChecked() and true or false)
        end,
    })

    local fillBox = OneWoW_GUI:CreateCheckbox(themeCard, {
        label = L["TITLE_BAR_FILL"],
        checked = OneWoW_GUI:GetSetting("titleBarFill") == true,
        onClick = function(self)
            OneWoW_GUI:SetSetting("titleBarFill", self:GetChecked() and true or false)
        end,
    })

    local settingsTitle = SectionTitle(themeCard, L["THEME_SETTINGS"])

    local function TitleBarModeLabel(mode)
        if mode == "normal" then return L["TITLE_BAR_NORMAL"] end
        if mode == "none" then return NONE end
        return L["TITLE_BAR_THIN"]
    end

    local barStyleLabel = OneWoW_GUI:CreateFS(themeCard, 12)
    barStyleLabel:SetJustifyH("LEFT")
    barStyleLabel:SetText(L["TITLE_BAR_STYLE"])
    OneWoW_GUI:BindThemeColor(barStyleLabel, "text", "TEXT_PRIMARY")

    local barModeDrop, barModeText = OneWoW_GUI:CreateDropdown(themeCard, {
        width = 190,
        height = 30,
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

    local barStyleNotice = SectionBody(themeCard, L["TITLE_BAR_STYLE_NOTICE"])

    local function CheckHeight(cb)
        local box = cb:GetHeight() or 24
        local text = cb.label and (cb.label:GetStringHeight() or 0) or 0
        if text < 1 then text = 16 end
        if text > box then return text end
        return box
    end

    local function FitCheck(card, cb)
        local width = (card:GetWidth() or 0) - 62
        if width < 40 then width = 140 end
        cb.label:SetWidth(width)
        cb.label:SetWordWrap(true)
        local text = cb.label:GetText()
        if text then cb.label:SetText(text) end
    end

    local iconTitle = SectionTitle(themeCard, L["MINIMAP_ICON_SECTION"])
    local iconDesc = SectionBody(themeCard, L["MINIMAP_ICON_DESC"])
    local mmCurrentLabel = CurrentLine(themeCard, -90)
    mmCurrentLabel:SetText(Current(CrestLabel(currentIconTheme)))
    local iconButton = UI:CreateThemeIconButton(themeCard)

    function themeCard:Measure()
        FitCheck(self, trimBox)
        FitCheck(self, shadowBox)
        FitCheck(self, fillBox)
        local sliderW = (self:GetWidth() or 0) - 30
        if sliderW >= 80 then
            themeDropdown:SetWidth(sliderW)
            iconButton:SetWidth(sliderW)
            barModeDrop:SetWidth(sliderW)
        end
        local dropH = FitDropdown(themeDropdown)
        iconButton:SetHeight(DropdownHeight())
        return Flow(self, {
            { fs = themeTitle },
            { fs = themeDesc, wrap = true },
            { fs = currentThemeLabel },
            { widget = themeDropdown, height = dropH, gap = 16 },
            { fs = iconTitle },
            { fs = iconDesc, wrap = true },
            { fs = mmCurrentLabel },
            { widget = iconButton, gap = 16 },
            { fs = settingsTitle },
            { widget = trimBox, height = CheckHeight(trimBox) },
            { widget = shadowBox, height = CheckHeight(shadowBox) },
            { widget = fillBox, height = CheckHeight(fillBox) },
            { fs = barStyleLabel },
            { widget = barModeDrop, height = FitDropdown(barModeDrop) },
            { fs = barStyleNotice, wrap = true, gap = 14 },
        })
    end

    local fontCard = MakeCard()
    local fontTitle = SectionTitle(fontCard, L["FONT_SECTION"])
    local fontDesc = SectionBody(fontCard, L["FONT_DESC"])
    local fontCurrentLabel = CurrentLine(fontCard, -90)
    fontCurrentLabel:SetText(Current(currentFontLabel))

    local fontDropdown = OneWoW_GUI:CreateDropdown(fontCard, {
        width = 210,
        height = 30,
        text = currentFontLabel,
    })
    local fsTitle = SectionTitle(fontCard, L["FONT_SIZE_SECTION"])

    local fontPreview = OneWoW_GUI:CreateFS(fontCard, 14)
    fontPreview._sampleFont = (currentFontData and currentFontData.file) or false
    OneWoW_GUI:SafeSetFont(fontPreview, currentFontData and currentFontData.file, 14)
    fontPreview:SetText("AaBbCc 123")
    OneWoW_GUI:BindThemeColor(fontPreview, "text", "TEXT_PRIMARY")

    local fsDesc = OneWoW_GUI:CreateFS(fontCard, 12)
    fsDesc:SetJustifyH("LEFT")
    fsDesc:SetWordWrap(true)
    fsDesc:SetText(L["FONT_SIZE_DESC"])
    OneWoW_GUI:BindThemeColor(fsDesc, "text", "TEXT_SECONDARY")

    local fsWarning = OneWoW_GUI:CreateFS(fontCard, 12)
    fsWarning:SetJustifyH("LEFT")
    fsWarning:SetWordWrap(true)
    fsWarning:SetText(L["FONT_SIZE_WARNING"])
    OneWoW_GUI:BindThemeColor(fsWarning, "text", "TEXT_WARNING")

    local function FormatOffset(v)
        if v > 0 then return "+" .. v
        elseif v == 0 then return "0"
        else return tostring(v) end
    end

    -- -10 through +32. Zero stays marked on the track. The number tracks the
    -- thumb; the size applies on release so the page does not rebuild under the cursor.
    local fontSizeSlider = OneWoW_GUI:CreateRoundSlider(fontCard, 210, -10, 32, 0)
    fontSizeSlider.formatValue = FormatOffset
    fontSizeSlider.onChange = function(value)
        if fontSizeSlider.held then
            fontSizeSlider._dragValue = math.floor(value + 0.5)
        end
    end
    fontSizeSlider:HookScript("OnMouseUp", function(myself)
        local val = myself._dragValue
        myself._dragValue = nil
        if val == nil or val == OneWoW_GUI:GetSetting("fontSizeOffset") then return end
        OneWoW_GUI:SetSetting("fontSizeOffset", val)
    end)
    fontSizeSlider:SetValue(currentOffset)
    function fontCard:Measure()
        local function labelExtra()
            local h = fontSizeSlider.Low and fontSizeSlider.Low:GetStringHeight() or 0
            if h < 1 then h = 14 end
            return h + 6
        end
        local sliderW = (self:GetWidth() or 0) - 30
        if sliderW < 80 then sliderW = 160 end
        fontDropdown:SetWidth(sliderW)
        fontSizeSlider:SetWidth(sliderW)
        local dropH = FitDropdown(fontDropdown)
        return Flow(self, {
            { fs = fontTitle },
            { fs = fontDesc, wrap = true },
            { fs = fontCurrentLabel },
            { widget = fontDropdown, height = dropH, gap = 16 },
            { fs = fsTitle, rightFs = fontPreview },
            { widget = fontSizeSlider, height = 18, extra = labelExtra, gap = 8 },
            { fs = fsDesc, wrap = true },
            { fs = fsWarning, wrap = true, gap = 14 },
        })
    end

    OneWoW_GUI:AttachFilterMenu(fontDropdown, {
        searchable = true,
        buildItems = function()
            local items = {}
            for _, fontInfo in ipairs(OneWoW_GUI:GetFontList()) do
                local face = fontInfo.file
                if not face then
                    face = OneWoW_GUI:GetStockFontPath()
                end
                tinsert(items, {
                    text = fontInfo.label,
                    value = fontInfo.key,
                    fontPath = face,
                    fontSize = 13,
                })
            end
            return items
        end,
        onSelect = function(value, text)
            fontDropdown._text:SetText(text)
            fontCurrentLabel:SetText(Current(text))
            local info = OneWoW_GUI:GetFontInfoByKey(value)
            fontPreview._sampleFont = (info and info.file) or false
            OneWoW_GUI:SafeSetFont(fontPreview, info and info.file, 14)
            OneWoW_GUI:BindThemeColor(fontPreview, "text", "TEXT_PRIMARY")
            OneWoW_GUI:SetSetting("font", value)
        end,
        getActiveValue = function() return OneWoW_GUI:GetSetting("font") or "default" end,
    })

    local mmCard = MakeCard()
    local mmTitle = SectionTitle(mmCard, L["MINIMAP_SECTION"])
    local mmDesc = SectionBody(mmCard, L["MINIMAP_SECTION_DESC"])

    local mmCheckbox = OneWoW_GUI:CreateCheckbox(mmCard, {
        label = L["MINIMAP_SHOW_BTN"],
        checked = not isMinimapHidden,
        onClick = function(cb)
            OneWoW_GUI:SetSetting("minimap.hide", not cb:GetChecked())
        end,
    })
    function mmCard:Measure()
        FitCheck(self, mmCheckbox)
        return Flow(self, {
            { fs = mmTitle },
            { fs = mmDesc, wrap = true },
            { widget = mmCheckbox, height = CheckHeight(mmCheckbox), gap = 14 },
        })
    end

    local valueCard = MakeCard()
    local valueTitle = SectionTitle(valueCard, L["VALUE_DISPLAY_SECTION"])
    local valueDesc = SectionBody(valueCard, L["VALUE_DISPLAY_DESC"])

    local VALUE_PREVIEW_COPPER = 123456 * 10000 + 78 * 100 + 90

    local lettersChecked = OneWoW_GUI:GetSetting("moneyDisplay.useLetters") and true or false
    local groupingChecked = OneWoW_GUI:GetSetting("moneyDisplay.useGrouping") ~= false
    local regionalChecked = OneWoW_GUI:GetSetting("moneyDisplay.useRegionalNumbers") ~= false
    local whiteValuesChecked = OneWoW_GUI:GetSetting("moneyDisplay.useWhiteValues") and true or false

    local RefreshValuePreview

    local lettersCb = OneWoW_GUI:CreateCheckbox(valueCard, {
        label = L["VALUE_DISPLAY_LETTERS"],
        checked = lettersChecked,
        onClick = function(cb)
            OneWoW_GUI:SetSetting("moneyDisplay.useLetters", cb:GetChecked())
            RefreshValuePreview()
        end,
    })

    local groupingCb = OneWoW_GUI:CreateCheckbox(valueCard, {
        label = L["VALUE_DISPLAY_GROUPING"],
        checked = groupingChecked,
        onClick = function(cb)
            OneWoW_GUI:SetSetting("moneyDisplay.useGrouping", cb:GetChecked())
            RefreshValuePreview()
        end,
    })

    local regionalCb = OneWoW_GUI:CreateCheckbox(valueCard, {
        label = L["VALUE_DISPLAY_REGIONAL"],
        checked = regionalChecked,
        onClick = function(cb)
            OneWoW_GUI:SetSetting("moneyDisplay.useRegionalNumbers", cb:GetChecked())
            RefreshValuePreview()
        end,
    })

    local whiteValuesCb = OneWoW_GUI:CreateCheckbox(valueCard, {
        label = L["VALUE_DISPLAY_WHITE"],
        checked = whiteValuesChecked,
        onClick = function(cb)
            OneWoW_GUI:SetSetting("moneyDisplay.useWhiteValues", cb:GetChecked())
            RefreshValuePreview()
        end,
    })

    local previewLabel = OneWoW_GUI:CreateFS(valueCard, 12)
    previewLabel:SetText(PREVIEW)
    OneWoW_GUI:BindThemeColor(previewLabel, "text", "TEXT_SECONDARY")

    local previewGold = OneWoW_GUI:CreateFS(valueCard, 12)

    function RefreshValuePreview()
        previewGold:SetText(OneWoW.Format.FormatGold(VALUE_PREVIEW_COPPER))
        local groupingOn = OneWoW_GUI:GetSetting("moneyDisplay.useGrouping")
        if groupingOn then
            regionalCb:Enable()
            OneWoW_GUI:BindThemeColor(regionalCb.label, "text", "TEXT_PRIMARY")
        else
            regionalCb:Disable()
            OneWoW_GUI:BindThemeColor(regionalCb.label, "text", "TEXT_MUTED")
        end
    end
    RefreshValuePreview()

    function valueCard:Measure()
        FitCheck(self, lettersCb)
        FitCheck(self, groupingCb)
        FitCheck(self, regionalCb)
        FitCheck(self, whiteValuesCb)
        local h = Flow(self, {
            { fs = valueTitle, wrap = true },
            { fs = valueDesc, wrap = true },
            { widget = lettersCb, height = CheckHeight(lettersCb), gap = 6 },
            { widget = groupingCb, height = CheckHeight(groupingCb), gap = 6 },
            { widget = regionalCb, height = CheckHeight(regionalCb), gap = 6 },
            { widget = whiteValuesCb, height = CheckHeight(whiteValuesCb), gap = 8 },
            { fs = previewLabel, gap = 14 },
        })
        previewGold:ClearAllPoints()
        previewGold:SetPoint("LEFT", previewLabel, "RIGHT", 8, 0)
        return h
    end

    parent._displayCards = cards
    parent._displayRelayout = Relayout

    local function refreshThemePickerLabels()
        OneWoW_GUI:ApplyTheme()
        local name = OneWoW_GUI:GetThemeDisplayName()
        currentThemeLabel:SetText(Current(name))
        themeDropText:SetText(name)
        C_Timer.After(0, Relayout)
    end
    local function reflowFonts()
        C_Timer.After(0, Relayout)
    end
    OneWoW_GUI:RegisterSettingsCallback("OnThemeChanged", parent, refreshThemePickerLabels)
    OneWoW_GUI:RegisterSettingsCallback("OnFontChanged", parent, reflowFonts)
    OneWoW_GUI:RegisterSettingsCallback("OnFontSizeChanged", parent, reflowFonts)
    parent:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and parent._displayWidth and math.abs(w - parent._displayWidth) < 1 then
            return
        end
        parent._displayWidth = w
        C_Timer.After(0, Relayout)
    end)

    C_Timer.After(0, Relayout)
end
