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
        bronze = ns.L["ICON_THEME_BRONZE"], gold = ns.L["ICON_THEME_GOLD"],
        green = ns.L["ICON_THEME_GREEN"], purple = ns.L["ICON_THEME_PURPLE"],
        fel = ns.L["ICON_THEME_FEL"], fire = ns.L["ICON_THEME_FIRE"],
        frost = ns.L["ICON_THEME_FROST"],
    }
    local faction, variant = key:gsub("2$", "")
    local name = labels[faction] or FACTION_HORDE
    if faction == "bronze" or faction == "gold" or faction == "green" or faction == "purple"
        or faction == "fel" or faction == "fire" or faction == "frost" then
        return name
    end
    return name .. (variant == 1 and " 2" or " 1")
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

local function RegionLabel(key)
    if key == "us" then return ns.L["SEASONAL_REGION_US"] end
    if key == "eu" then return ns.L["SEASONAL_REGION_EU"] end
    if key == "asia" then return ns.L["SEASONAL_REGION_ASIA"] end
    return ns.L["SEASONAL_REGION_AUTO"]
end

--- Backup crest for Seasonal quiet days. Seasonal itself is not a backup.
---@param parent Frame
---@return Button
function UI:CreateSeasonalBackupButton(parent)
    local function CurrentKey()
        local key = OneWoW_GUI:GetSetting("minimap.seasonalBackup") or DEFAULT_THEME_ICON
        if key == "seasonal" or not Constants.ICON_TEXTURES[key] then
            return DEFAULT_THEME_ICON
        end
        return key
    end
    local button = OneWoW_GUI:CreateFitTextButton(parent, {
        text = CrestLabel(CurrentKey()),
        paddingX = 48,
        onClick = function()
            OneWoW_GUI:ShowIconPickerDialog({
                crestOnly = true,
                excludeCrest = "seasonal",
                currentCrest = CurrentKey(),
                onAccept = function(key)
                    if key ~= "seasonal" and Constants.ICON_TEXTURES[key] then
                        OneWoW_GUI:SetSetting("minimap.seasonalBackup", key)
                    end
                end,
            })
        end,
    })
    local icon = button:CreateTexture(nil, "OVERLAY")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", button, "LEFT", 8, 0)
    icon:SetTexture(Constants.ICON_TEXTURES[CurrentKey()])
    button.text:ClearAllPoints()
    button.text:SetPoint("LEFT", button, "LEFT", 32, 0)
    button.text:SetPoint("RIGHT", button, "RIGHT", -8, 0)
    button.text:SetJustifyH("LEFT")
    button.text:SetWordWrap(false)
    OneWoW_GUI:RegisterSettingsCallback("OnIconThemeChanged", button, function(myself)
        local key = CurrentKey()
        icon:SetTexture(Constants.ICON_TEXTURES[key])
        myself.text:SetText(CrestLabel(key))
    end)
    return button
end

local function SectionText(parent, text, size, color)
    local fs = OneWoW_GUI:CreateFS(parent, size)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", color)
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

function UI:BuildSharedSettingsPanel(parent, resetContainer)
    local L = ns.L
    local settingLang = OneWoW_GUI:GetSetting("language")
    local currentLang = type(settingLang) == "string" and settingLang or "enUS"
    local currentFontKey = OneWoW_GUI:GetSetting("font") or "default"
    local currentFontData = OneWoW_GUI:GetFontInfoByKey(currentFontKey)
    local currentFontLabel = currentFontData and currentFontData.label or currentFontKey
    local currentOffset = OneWoW_GUI:GetSetting("fontSizeOffset") or 0

    local isMinimapHidden = OneWoW_GUI:GetSetting("minimap.hide")
    local grid = OneWoW_GUI:CreateCardGrid(parent, 2)
    local leftStack = OneWoW_GUI:CreateLayoutFrame(grid)
    local cards = { grid, resetContainer }
    local layingOut = false

    local function Relayout()
        if layingOut then return end
        layingOut = true
        OneWoW_GUI:LayoutSettingsCards(parent, cards)
        layingOut = false
    end

    local function MakeCard(host, title, description)
        local card = OneWoW_GUI:CreateFrame(host, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            shadow = true,
        })
        card.heading = SectionText(card, title, 16, "ACCENT_PRIMARY")
        if description then
            card.description = SectionText(card, description, 12, "TEXT_SECONDARY")
        end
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

    local function Flow(card, rows)
        local width = card:GetWidth() - 30
        local y = 14
        local function TextLine(fs, gap)
            fs:ClearAllPoints()
            fs:SetWidth(width)
            fs:SetText(fs:GetText())
            fs:SetPoint("TOPLEFT", card, "TOPLEFT", 15, -y)
            y = y + fs:GetStringHeight() + gap
        end
        TextLine(card.heading, 6)
        if card.description then
            TextLine(card.description, 10)
        end
        for _, row in ipairs(rows) do
            local gap = row.gap or 8
            if row.fs then
                TextLine(row.fs, gap)
            elseif row.check then
                local cb = row.check
                cb.label:SetWordWrap(true)
                cb:SetLabelWidth(width - cb:GetWidth() - cb._labelGap)
                local h = cb:GetMeasuredHeight()
                cb:ClearAllPoints()
                cb:SetPoint("LEFT", card, "TOPLEFT", 15, -y - h / 2)
                y = y + h + gap
            elseif row.toggle then
                local refs = row.toggle.refs
                local btn = refs and refs.button
                local labelFs = refs and refs.label
                if btn then
                    btn:ClearAllPoints()
                    btn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -y)
                end
                if labelFs then
                    labelFs:ClearAllPoints()
                    labelFs:SetPoint("TOPLEFT", card, "TOPLEFT", 15, -y)
                    labelFs:SetPoint("RIGHT", btn, "LEFT", -8, 0)
                end
                local h = (btn and btn:GetHeight()) or 22
                y = y + h + gap
            else
                local widget = row.dropdown or row.widget
                widget:ClearAllPoints()
                widget:SetWidth(width)
                widget:SetPoint("TOPLEFT", card, "TOPLEFT", 15, -y)
                if row.dropdown then
                    local h = DropdownHeight()
                    widget:SetHeight(h)
                    widget.round:Layout(h >= 26 and 7 or 6, 0, 0)
                end
                y = y + widget:GetHeight() + (row.extra or 0) + gap
            end
        end
        return y - (rows[#rows].gap or 8) + 14
    end

    local langCard = MakeCard(leftStack, LANGUAGE, L["LANGUAGE_DESC"])

    local langDropdown, langDropText = OneWoW_GUI:CreateDropdown(langCard, {
        width = 190,
        height = 30,
        text = LangNative(currentLang),
    })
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
            OneWoW_GUI:SetSetting("language", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("language") or "enUS"
        end,
    })
    function langCard:GetMeasuredHeight()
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
        end
        return Flow(self, { { dropdown = langDropdown } })
    end

    local function HubNavLabel(value)
        if value == "tabs" then return L["HUB_NAV_TABS"] end
        return L["HUB_NAV_DROPDOWNS"]
    end

    local navCard = MakeCard(leftStack, L["HUB_NAV"], L["HUB_NAV_DESC"])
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
    function navCard:GetMeasuredHeight()
        return Flow(self, { { dropdown = hubNavDropdown } })
    end

    local mmCard = MakeCard(leftStack, L["MINIMAP_SECTION"])
    local _, mmRefresh, mmRefs = OneWoW_GUI:CreateToggleRow(mmCard, {
        yOffset = -14,
        label = L["MINIMAP_SHOW_BTN"],
        value = not isMinimapHidden,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("minimap.hide", not on)
        end,
    })
    function mmCard:GetMeasuredHeight()
        mmRefresh(true, OneWoW_GUI:GetSetting("minimap.hide") ~= true)
        return Flow(self, { { toggle = { refs = mmRefs } } })
    end

    local themeCard = MakeCard(grid, L["THEME_SECTION"], L["THEME_DESC"])
    OneWoW_GUI:ApplyTheme()
    local currentThemeName = OneWoW_GUI:GetThemeDisplayName()

    local lookLabel = SectionText(themeCard, L["LOOK_SECTION"], 12, "TEXT_PRIMARY")
    local lookDesc = SectionText(themeCard, L["LOOK_DESC"], 12, "TEXT_SECONDARY")
    local lookDropdown, lookDropText = OneWoW_GUI:CreateDropdown(themeCard, {
        width = 210,
        height = 30,
        text = OneWoW_GUI:GetLookDisplayName(),
    })
    OneWoW_GUI:AttachFilterMenu(lookDropdown, {
        searchable = false,
        menuWidth = 220,
        buildItems = function()
            local items = {}
            for _, look in ipairs(Constants.LOOKS) do
                tinsert(items, {
                    text = OneWoW_GUI:GetLookName(look.key),
                    value = look.key,
                })
            end
            return items
        end,
        onSelect = function(value)
            OneWoW_GUI:ApplyLook(value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetActiveLookKey()
        end,
    })

    local themeDropdown, themeDropText = OneWoW_GUI:CreateDropdown(themeCard, {
        width = 210,
        height = 30,
        text = currentThemeName,
    })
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
            themeDropText:SetText(OneWoW_GUI:GetThemeDisplayName())
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("theme")
        end,
    })

    local _, trimRefresh, trimRefs = OneWoW_GUI:CreateToggleRow(themeCard, {
        yOffset = -14,
        label = L["POPUP_TRIM"],
        value = OneWoW_GUI:GetSetting("popupTrim") ~= false,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("popupTrim", on and true or false)
        end,
    })

    local _, shadowRefresh, shadowRefs = OneWoW_GUI:CreateToggleRow(themeCard, {
        yOffset = -14,
        label = L["DROP_SHADOW"],
        value = OneWoW_GUI:GetSetting("dropShadow") ~= false,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("dropShadow", on and true or false)
        end,
    })

    local _, fillRefresh, fillRefs = OneWoW_GUI:CreateToggleRow(themeCard, {
        yOffset = -14,
        label = L["TITLE_BAR_FILL"],
        value = OneWoW_GUI:GetSetting("titleBarFill") == true,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("titleBarFill", on and true or false)
        end,
    })

    local settingsTitle = SectionText(themeCard, L["THEME_SETTINGS"], 16, "ACCENT_PRIMARY")

    local function TitleBarModeLabel(mode)
        if mode == "normal" then return L["TITLE_BAR_NORMAL"] end
        if mode == "none" then return NONE end
        return L["TITLE_BAR_THIN"]
    end

    local barStyleLabel = SectionText(themeCard, L["TITLE_BAR_STYLE"], 12, "TEXT_PRIMARY")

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

    local barStyleNotice = SectionText(themeCard, L["TITLE_BAR_STYLE_NOTICE"], 12, "TEXT_SECONDARY")
    local iconTitle = SectionText(themeCard, L["MINIMAP_ICON_SECTION"], 16, "ACCENT_PRIMARY")
    local iconDesc = SectionText(themeCard, L["MINIMAP_ICON_DESC"], 12, "TEXT_SECONDARY")
    local iconButton = UI:CreateThemeIconButton(themeCard)

    local seasonalRegionLabel = SectionText(themeCard, L["SEASONAL_REGION"], 12, "TEXT_PRIMARY")
    local seasonalRegionDrop, seasonalRegionText = OneWoW_GUI:CreateDropdown(themeCard, {
        width = 190,
        height = 30,
        text = RegionLabel(OneWoW_GUI:GetSetting("minimap.seasonalRegion")),
    })
    OneWoW_GUI:AttachFilterMenu(seasonalRegionDrop, {
        searchable = false,
        menuWidth = 180,
        buildItems = function()
            return {
                { text = L["SEASONAL_REGION_AUTO"], value = "auto" },
                { text = L["SEASONAL_REGION_US"], value = "us" },
                { text = L["SEASONAL_REGION_EU"], value = "eu" },
                { text = L["SEASONAL_REGION_ASIA"], value = "asia" },
            }
        end,
        onSelect = function(value)
            seasonalRegionText:SetText(RegionLabel(value))
            OneWoW_GUI:SetSetting("minimap.seasonalRegion", value)
        end,
        getActiveValue = function()
            return OneWoW_GUI:GetSetting("minimap.seasonalRegion")
        end,
    })
    local seasonalCalDesc = SectionText(themeCard, L["SEASONAL_CALENDAR_DESC"], 12, "TEXT_SECONDARY")
    local _, seasonalCalRefresh, seasonalCalRefs = OneWoW_GUI:CreateToggleRow(themeCard, {
        yOffset = -14,
        label = L["SEASONAL_CALENDAR"],
        value = OneWoW_GUI:GetSetting("minimap.seasonalCalendar") ~= false,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("minimap.seasonalCalendar", on and true or false)
        end,
    })
    local seasonalBackupLabel = SectionText(themeCard, L["SEASONAL_BACKUP"], 12, "TEXT_PRIMARY")
    local seasonalBackupDesc = SectionText(themeCard, L["SEASONAL_BACKUP_DESC"], 12, "TEXT_SECONDARY")
    local seasonalBackupButton = UI:CreateSeasonalBackupButton(themeCard)

    local function SeasonalOn()
        return OneWoW_GUI:GetSetting("minimap.theme") == "seasonal"
    end

    function themeCard:GetMeasuredHeight()
        iconButton:SetHeight(DropdownHeight())
        seasonalBackupButton:SetHeight(DropdownHeight())
        local seasonal = SeasonalOn()
        seasonalRegionLabel:SetShown(seasonal)
        seasonalRegionDrop:SetShown(seasonal)
        seasonalBackupLabel:SetShown(seasonal)
        seasonalBackupDesc:SetShown(seasonal)
        seasonalBackupButton:SetShown(seasonal)
        seasonalCalDesc:SetShown(seasonal)
        if seasonalCalRefs.button then seasonalCalRefs.button:SetShown(seasonal) end
        if seasonalCalRefs.label then seasonalCalRefs.label:SetShown(seasonal) end
        seasonalCalRefresh(true, OneWoW_GUI:GetSetting("minimap.seasonalCalendar") ~= false)
        lookDropdown:SetHeight(DropdownHeight())
        local rows = {
            { fs = lookLabel, gap = 6 },
            { fs = lookDesc, gap = 10 },
            { dropdown = lookDropdown, gap = 18 },
            { dropdown = themeDropdown, gap = 18 },
            { fs = iconTitle, gap = 6 },
            { fs = iconDesc, gap = 10 },
            { widget = iconButton, gap = 18 },
        }
        if seasonal then
            tinsert(rows, { fs = seasonalRegionLabel, gap = 6 })
            tinsert(rows, { dropdown = seasonalRegionDrop, gap = 10 })
            tinsert(rows, { toggle = { refs = seasonalCalRefs }, gap = 6 })
            tinsert(rows, { fs = seasonalCalDesc, gap = 10 })
            tinsert(rows, { fs = seasonalBackupLabel, gap = 6 })
            tinsert(rows, { fs = seasonalBackupDesc, gap = 10 })
            tinsert(rows, { widget = seasonalBackupButton, gap = 18 })
        end
        tinsert(rows, { fs = settingsTitle })
        tinsert(rows, { toggle = { refs = trimRefs } })
        tinsert(rows, { toggle = { refs = shadowRefs } })
        tinsert(rows, { toggle = { refs = fillRefs }, gap = 14 })
        tinsert(rows, { fs = barStyleLabel, gap = 6 })
        tinsert(rows, { dropdown = barModeDrop })
        tinsert(rows, { fs = barStyleNotice })
        return Flow(self, rows)
    end

    local fontCard = MakeCard(grid, L["FONT_SECTION"], L["FONT_DESC"])

    local fontDropdown = OneWoW_GUI:CreateDropdown(fontCard, {
        width = 210,
        height = 30,
        text = currentFontLabel,
    })
    local fsTitle = SectionText(fontCard, L["FONT_SIZE_SECTION"], 16, "ACCENT_PRIMARY")

    local fontPreview = SectionText(fontCard, "AaBbCc 123", 14, "TEXT_PRIMARY")
    fontPreview._sampleFont = (currentFontData and currentFontData.file) or false
    OneWoW_GUI:SafeSetFont(fontPreview, currentFontData and currentFontData.file, 14)
    local fsDesc = SectionText(fontCard, L["FONT_SIZE_DESC"], 12, "TEXT_SECONDARY")
    local fsWarning = SectionText(fontCard, L["FONT_SIZE_WARNING"], 12, "TEXT_WARNING")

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
    function fontCard:GetMeasuredHeight()
        return Flow(self, {
            { dropdown = fontDropdown },
            { fs = fontPreview, gap = 18 },
            { fs = fsTitle, gap = 6 },
            { fs = fsDesc, gap = 10 },
            { widget = fontSizeSlider, extra = fontSizeSlider.Low:GetStringHeight() + 6 },
            { fs = fsWarning },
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
            local info = OneWoW_GUI:GetFontInfoByKey(value)
            fontPreview._sampleFont = (info and info.file) or false
            OneWoW_GUI:SafeSetFont(fontPreview, info and info.file, 14)
            OneWoW_GUI:BindThemeColor(fontPreview, "text", "TEXT_PRIMARY")
            OneWoW_GUI:SetSetting("font", value)
        end,
        getActiveValue = function() return OneWoW_GUI:GetSetting("font") or "default" end,
    })

    local valueCard = MakeCard(grid, L["VALUE_DISPLAY_SECTION"], L["VALUE_DISPLAY_DESC"])

    local VALUE_PREVIEW_COPPER = 123456 * 10000 + 78 * 100 + 90

    local lettersChecked = OneWoW_GUI:GetSetting("moneyDisplay.useLetters") and true or false
    local groupingChecked = OneWoW_GUI:GetSetting("moneyDisplay.useGrouping") ~= false
    local regionalChecked = OneWoW_GUI:GetSetting("moneyDisplay.useRegionalNumbers") ~= false
    local whiteValuesChecked = OneWoW_GUI:GetSetting("moneyDisplay.useWhiteValues") and true or false

    local RefreshValuePreview

    local _, lettersRefresh, lettersRefs = OneWoW_GUI:CreateToggleRow(valueCard, {
        yOffset = -14,
        label = L["VALUE_DISPLAY_LETTERS"],
        value = lettersChecked,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("moneyDisplay.useLetters", on and true or false)
            RefreshValuePreview()
        end,
    })

    local _, groupingRefresh, groupingRefs = OneWoW_GUI:CreateToggleRow(valueCard, {
        yOffset = -14,
        label = L["VALUE_DISPLAY_GROUPING"],
        value = groupingChecked,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("moneyDisplay.useGrouping", on and true or false)
            RefreshValuePreview()
        end,
    })

    local _, regionalRefresh, regionalRefs = OneWoW_GUI:CreateToggleRow(valueCard, {
        yOffset = -14,
        label = L["VALUE_DISPLAY_REGIONAL"],
        value = regionalChecked,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("moneyDisplay.useRegionalNumbers", on and true or false)
            RefreshValuePreview()
        end,
    })

    local _, whiteRefresh, whiteRefs = OneWoW_GUI:CreateToggleRow(valueCard, {
        yOffset = -14,
        label = L["VALUE_DISPLAY_WHITE"],
        value = whiteValuesChecked,
        onValueChange = function(on)
            OneWoW_GUI:SetSetting("moneyDisplay.useWhiteValues", on and true or false)
            RefreshValuePreview()
        end,
    })

    local previewLabel = SectionText(valueCard, PREVIEW, 12, "TEXT_SECONDARY")
    local previewGold = SectionText(valueCard, "", 14, "TEXT_PRIMARY")

    function RefreshValuePreview()
        previewGold:SetText(OneWoW.Format.FormatGold(VALUE_PREVIEW_COPPER))
        local groupingOn = OneWoW_GUI:GetSetting("moneyDisplay.useGrouping")
        regionalRefresh(groupingOn and true or false, OneWoW_GUI:GetSetting("moneyDisplay.useRegionalNumbers") ~= false)
        Relayout()
    end

    function valueCard:GetMeasuredHeight()
        return Flow(self, {
            { toggle = { refs = lettersRefs } },
            { toggle = { refs = groupingRefs } },
            { toggle = { refs = regionalRefs } },
            { toggle = { refs = whiteRefs }, gap = 18 },
            { fs = previewLabel, gap = 6 },
            { fs = previewGold },
        })
    end

    -- The grid sizes the whole left stack as one cell opposite Theme.
    local leftCards = { langCard, navCard, mmCard }
    local gap = OneWoW_GUI:SettingsPageGap()
    local heights = {}
    local stackHeight = 0
    function leftStack:GetMeasuredHeight()
        stackHeight = (#leftCards - 1) * gap
        for i, card in ipairs(leftCards) do
            card:SetWidth(self:GetWidth())
            heights[i] = card:GetMeasuredHeight()
            stackHeight = stackHeight + heights[i]
        end
        return stackHeight
    end

    grid:Add(leftStack)
    grid:Add(themeCard)
    grid:Add(fontCard)
    grid:Add(valueCard)
    function grid:Measure()
        local height = self:GetMeasuredHeight()
        if stackHeight == 0 then return height end
        local extra = (leftStack:GetHeight() - stackHeight) / #leftCards
        local y = 0
        for i, card in ipairs(leftCards) do
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", leftStack, "TOPLEFT", 0, -y)
            card:SetHeight(heights[i] + extra)
            y = y + heights[i] + extra + gap
        end
        return height
    end

    local function refreshThemePickerLabels()
        OneWoW_GUI:ApplyTheme()
        themeDropText:SetText(OneWoW_GUI:GetThemeDisplayName())
        lookDropText:SetText(OneWoW_GUI:GetLookDisplayName())
        trimRefresh(true, OneWoW_GUI:GetSetting("popupTrim") ~= false)
        shadowRefresh(true, OneWoW_GUI:GetSetting("dropShadow") ~= false)
        fillRefresh(true, OneWoW_GUI:GetSetting("titleBarFill") == true)
        local titleBarMode = OneWoW_GUI:GetSetting("titleBarMode")
        barModeText:SetText(TitleBarModeLabel(titleBarMode))
    end
    OneWoW_GUI:RegisterSettingsCallback("OnThemeChanged", parent, refreshThemePickerLabels)
    OneWoW_GUI:RegisterSettingsCallback("OnLookChanged", parent, refreshThemePickerLabels)
    OneWoW_GUI:RegisterSettingsCallback("OnTitleBarModeChanged", parent, refreshThemePickerLabels)
    OneWoW_GUI:RegisterSettingsCallback("OnTitleBarFillChanged", parent, refreshThemePickerLabels)
    OneWoW_GUI:RegisterSettingsCallback("OnPopupTrimChanged", parent, refreshThemePickerLabels)
    OneWoW_GUI:RegisterSettingsCallback("OnDropShadowChanged", parent, refreshThemePickerLabels)
    parent:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and parent._displayWidth and math.abs(w - parent._displayWidth) < 1 then
            return
        end
        parent._displayWidth = w
        C_Timer.After(0, Relayout)
    end)

    RefreshValuePreview()
end
