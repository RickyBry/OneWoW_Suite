local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local ipairs, pairs = ipairs, pairs
local tinsert = tinsert
local abs, floor = math.abs, math.floor

local L = ns.L
local WH = ns.WindowHelpers

ns.Settings = {}
local Settings = ns.Settings
local settingsFrame = nil
local isCreated = false
local COMPACT_GAP_STEPS = { 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.5, 2, 2.5, 3 }

local function GetDB()
    return ns:GetDB()
end

local function ApplySetting(settingKey, value)
    if ns.SettingsController then
        ns.SettingsController:Apply(settingKey, value)
    end
end

local function CompactGapToIndex(val)
    for i, v in ipairs(COMPACT_GAP_STEPS) do
        if abs(v - val) < 0.01 then return i end
    end
    return 10
end

local function CompactGapFromIndex(idx)
    return COMPACT_GAP_STEPS[idx] or 1
end

local SETTINGS_SECTION_KEYS = { "TAB_USAGE", "TAB_DISPLAY", "TAB_CHROME", "ITEMS", "TAB_CATEGORIES", "TAB_INTEGRATIONS" }
local activeSettingsSection = 1
local settingsSectionDropdownText = nil

local tabContents = {}

local function SwitchTab(n)
    for i, content in ipairs(tabContents) do
        content:SetShown(i == n)
    end
    activeSettingsSection = n
    if settingsSectionDropdownText then
        local sectionKey = SETTINGS_SECTION_KEYS[n]
        settingsSectionDropdownText:SetText(sectionKey == "ITEMS" and ITEMS or L[sectionKey])
    end
end

local function BuildSliderRow(container, label, yOffset, options)
    local padX = options.padX or 15
    local contentWidth = tonumber(options.contentWidth) or 0

    local lbl = container:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("TOPLEFT", container, "TOPLEFT", padX, yOffset)
    lbl:SetText(label)
    lbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    if contentWidth > 40 then
        lbl:SetWidth(contentWidth - padX * 2)
        lbl:SetJustifyH("LEFT")
        lbl:SetWordWrap(true)
    end
    yOffset = yOffset - lbl:GetStringHeight() - 4

    if options.description then
        local desc = container:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        desc:SetPoint("TOPLEFT", container, "TOPLEFT", padX, yOffset)
        desc:SetJustifyH("LEFT")
        desc:SetWordWrap(true)
        if contentWidth > 40 then
            desc:SetWidth(contentWidth - padX * 2)
        else
            desc:SetPoint("RIGHT", container, "RIGHT", -padX, 0)
        end
        desc:SetText(options.description)
        desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
        yOffset = yOffset - desc:GetStringHeight() - 6
    end

    local sliderOpts = {}
    for k, v in pairs(options) do
        sliderOpts[k] = v
    end
    if contentWidth > 40 and not options.width then
        sliderOpts.width = math.max(140, contentWidth - padX * 2)
    end
    local slider = OneWoW_GUI:CreateSlider(container, sliderOpts)
    slider:SetPoint("TOPLEFT", container, "TOPLEFT", padX, yOffset)
    yOffset = yOffset - 40

    return yOffset, slider, lbl
end

local collapsedSettingsCards = {}

local function BeginSettingsCardStack(sc)
    return OneWoW_GUI:CreateCardStack(sc, {
        getCollapsed = function(key) return collapsedSettingsCards[key] end,
        setCollapsed = function(key, collapsed) collapsedSettingsCards[key] = collapsed end,
    })
end

local function PlaceLabeledDropdown(content, y, labelText, dropdownWidth)
    local lbl = OneWoW_GUI:CreateFS(content, 12)
    lbl:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    lbl:SetJustifyH("LEFT")
    lbl:SetText(labelText)
    lbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    y = y - 18

    local dd, ddText = OneWoW_GUI:CreateDropdown(content, {
        width = dropdownWidth,
        text = "",
    })
    dd:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    return y - 34, dd, ddText
end

local function BuildCompactGapSlider(parent, y, contentWidth, currentGap, onChange)
    local padX = 12
    local lbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("TOPLEFT", parent, "TOPLEFT", padX, y)
    lbl:SetJustifyH("LEFT")
    lbl:SetText(L["SETTING_COMPACT_GAP"])
    lbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    y = y - lbl:GetStringHeight() - 4

    local curIdx = CompactGapToIndex(currentGap)
    local width = math.max(140, (contentWidth or 200) - padX * 2)
    local wrap = OneWoW_GUI:CreateSlider(parent, {
        width = width,
        minVal = 1,
        maxVal = #COMPACT_GAP_STEPS,
        step = 1,
        currentVal = curIdx,
        getLabel = function(pos) return string.format("%.1f", CompactGapFromIndex(pos)) end,
        getValue = function(pos) return CompactGapFromIndex(pos) end,
        onChange = function(value)
            onChange(value)
        end,
    })
    wrap:SetPoint("TOPLEFT", parent, "TOPLEFT", padX, y)
    return y - 40, wrap, lbl
end

local function BuildPairedToggle(content, y, w, spec)
    -- Captions sit above the Bags/Bank/Explorer toggles. Reserve that band first so
    -- the captions stay inside this row and do not cover the previous control.
    local captionH = 14
    y = y - captionH

    local explorerBtn
    if spec.onExplorer then
        explorerBtn = OneWoW_GUI:CreateOnOffToggleButtons(content, {
            onLabel = L["TOGGLE_ON"],
            offLabel = L["TOGGLE_OFF"],
            isEnabled = true,
            value = spec.explorerValue,
            onValueChange = spec.onExplorer,
        })
        explorerBtn:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
    end

    local bankBtn = OneWoW_GUI:CreateOnOffToggleButtons(content, {
        onLabel = L["TOGGLE_ON"],
        offLabel = L["TOGGLE_OFF"],
        isEnabled = true,
        value = spec.bankValue,
        onValueChange = spec.onBank,
    })
    if explorerBtn then
        bankBtn:SetPoint("RIGHT", explorerBtn, "LEFT", -8, 0)
    else
        bankBtn:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
    end

    local bagsBtn = OneWoW_GUI:CreateOnOffToggleButtons(content, {
        onLabel = L["TOGGLE_ON"],
        offLabel = L["TOGGLE_OFF"],
        isEnabled = true,
        value = spec.bagsValue,
        onValueChange = spec.onBags,
    })
    bagsBtn:SetPoint("RIGHT", bankBtn, "LEFT", -8, 0)

    local function Cap(btn, text)
        local cap = OneWoW_GUI:CreateFS(content, 10)
        cap:SetPoint("BOTTOM", btn, "TOP", 0, 2)
        cap:SetWidth(btn:GetWidth() or 50)
        cap:SetJustifyH("CENTER")
        cap:SetText(text)
        cap:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    end
    Cap(bankBtn, BANK)
    Cap(bagsBtn, L["TAB_BAGS"])
    if explorerBtn then
        Cap(explorerBtn, L["EXPLORER"])
    end

    local textRight = (bagsBtn:GetWidth() or 50) + (bankBtn:GetWidth() or 50) + 36
    if explorerBtn then
        textRight = textRight + (explorerBtn:GetWidth() or 50) + 8
    end
    local textColW = math.max(120, (w or 200) - 24 - textRight)

    local labelFs = OneWoW_GUI:CreateFS(content, 12)
    labelFs:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    labelFs:SetWidth(textColW)
    labelFs:SetJustifyH("LEFT")
    labelFs:SetWordWrap(true)
    labelFs:SetText(spec.label)
    labelFs:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

    local descFs = OneWoW_GUI:CreateFS(content, 10)
    descFs:SetPoint("TOPLEFT", labelFs, "BOTTOMLEFT", 0, -3)
    descFs:SetWidth(textColW)
    descFs:SetJustifyH("LEFT")
    descFs:SetWordWrap(true)
    descFs:SetText(spec.description or "")
    descFs:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    local textH = (labelFs:GetStringHeight() or 14) + 3 + (descFs:GetStringHeight() or 12)
    local btnH = bagsBtn:GetHeight() or 22
    return y - math.max(textH, btnH) - 12
end

local function BuildScopedToggle(content, y, w, spec)
    local captionH = 14
    y = y - captionH

    local btn = OneWoW_GUI:CreateOnOffToggleButtons(content, {
        onLabel = L["TOGGLE_ON"],
        offLabel = L["TOGGLE_OFF"],
        isEnabled = true,
        value = spec.value,
        onValueChange = spec.onValueChange,
    })
    btn:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)

    local cap = OneWoW_GUI:CreateFS(content, 10)
    cap:SetPoint("BOTTOM", btn, "TOP", 0, 2)
    cap:SetWidth(btn:GetWidth() or 50)
    cap:SetJustifyH("CENTER")
    cap:SetText(spec.scope)
    cap:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    local textRight = (btn:GetWidth() or 50) + 28
    local textColW = math.max(120, (w or 200) - 24 - textRight)

    local labelFs = OneWoW_GUI:CreateFS(content, 12)
    labelFs:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    labelFs:SetWidth(textColW)
    labelFs:SetJustifyH("LEFT")
    labelFs:SetWordWrap(true)
    labelFs:SetText(spec.label)
    labelFs:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

    local descFs = OneWoW_GUI:CreateFS(content, 10)
    descFs:SetPoint("TOPLEFT", labelFs, "BOTTOMLEFT", 0, -3)
    descFs:SetWidth(textColW)
    descFs:SetJustifyH("LEFT")
    descFs:SetWordWrap(true)
    descFs:SetText(spec.description or "")
    descFs:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    local textH = (labelFs:GetStringHeight() or 14) + 3 + (descFs:GetStringHeight() or 12)
    local btnH = btn:GetHeight() or 22
    return y - math.max(textH, btnH) - 12
end

local function BuildUsageTab(sc, db)
    local stack = BeginSettingsCardStack(sc)

    stack:AddCard("bags:general:replacement", L["SECTION_REPLACEMENT_WINDOWS"], function(content, w)
        local y = 0

        local presetY, presetDD, presetDDText = PlaceLabeledDropdown(content, y, L["SETTING_USAGE_PRESET"], math.max(160, (w or 200) - 24))
        local function UsagePresetLabel(preset)
            if preset == "explorer" then return L["USAGE_EXPLORER_ONLY"] end
            if preset == "custom" then return CUSTOM end
            return L["USAGE_FULL"]
        end
        presetDDText:SetText(UsagePresetLabel(db.global.usagePreset))
        OneWoW_GUI:AttachFilterMenu(presetDD, {
            searchable = false,
            buildItems = function()
                return {
                    { value = "full", text = L["USAGE_FULL"] },
                    { value = "explorer", text = L["USAGE_EXPLORER_ONLY"] },
                    { value = "custom", text = CUSTOM },
                }
            end,
            onSelect = function(value, text)
                presetDDText:SetText(text)
                ApplySetting("usagePreset", value)
            end,
            getActiveValue = function()
                return GetDB().global.usagePreset
            end,
        })
        y = presetY - 8

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_ENABLE_BAGS"],
            description = L["DESC_ENABLE_BAGS"],
            isEnabled = true,
            value = db.global.enableBagsUI,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("enableBagsUI", newVal)
            end,
        })

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_ENABLE_BANK"],
            description = L["DESC_ENABLE_BANK"],
            isEnabled = true,
            value = db.global.enableBankUI,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("enableBankUI", newVal)
            end,
        })

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_ENABLE_GUILD_BANK"],
            description = L["DESC_ENABLE_GUILD_BANK"],
            isEnabled = true,
            value = db.global.enableGuildBankUI,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("enableGuildBankUI", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_AUTO_OPEN"],
            description = L["DESC_AUTO_OPEN"],
            value = db.global.autoOpen,
            onValueChange = function(newVal) ApplySetting("autoOpen", newVal) end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_AUTO_CLOSE"],
            description = L["DESC_AUTO_CLOSE"],
            value = db.global.autoClose,
            onValueChange = function(newVal) ApplySetting("autoClose", newVal) end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_AUTO_OPEN_WITH_BANK"],
            description = L["DESC_AUTO_OPEN_WITH_BANK"],
            value = db.global.autoOpenWithBank,
            onValueChange = function(newVal) ApplySetting("autoOpenWithBank", newVal) end,
        })

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_LOCK"],
            description = L["DESC_LOCK"],
            bagsValue = db.global.locked,
            bankValue = db.global.bankLocked,
            onBags = function(newVal) ApplySetting("locked", newVal) end,
            onBank = function(newVal) ApplySetting("bankLocked", newVal) end,
        })

        return math.max(1, abs(y))
    end)

    stack:Finish()
end

local function BuildDisplayTab(sc, db)
    local stack = BeginSettingsCardStack(sc)

    local ICON_SIZE_OPTIONS = {
        { value = 1, text = SMALL },
        { value = 2, text = L["ICON_SIZE_M"] },
        { value = 3, text = LARGE },
        { value = 4, text = L["ICON_SIZE_XL"] },
    }
    local function GetIconSizeLabel(val)
        for _, o in ipairs(ICON_SIZE_OPTIONS) do
            if o.value == val then return o.text end
        end
        return LARGE
    end

    local ITEM_SORT_OPTIONS = {
        { value = "none",    text = OFF },
        { value = "default", text = L["SORT_DEFAULT"] },
        { value = "name",    text = NAME },
        { value = "rarity",  text = RARITY },
        { value = "ilvl",    text = L["SORT_ITEM_LEVEL"] },
        { value = "type",    text = TYPE },
    }
    local function GetItemSortLabel(val)
        for _, o in ipairs(ITEM_SORT_OPTIONS) do
            if o.value == val then return o.text end
        end
        return OFF
    end

    stack:AddCard("bags:display:items", L["SECTION_ITEM_DISPLAY"], function(content, w)
        local y = 0
        local controlWidth = math.max(160, (w or 200) - 24)

        local iconY, iconDD, iconDDText = PlaceLabeledDropdown(content, y, L["SETTING_ICON_SIZE"], controlWidth)
        iconDDText:SetText(GetIconSizeLabel(db.global.iconSize))
        OneWoW_GUI:AttachFilterMenu(iconDD, {
            searchable = false,
            buildItems = function() return ICON_SIZE_OPTIONS end,
            onSelect = function(value, text)
                iconDDText:SetText(text)
                ApplySetting("iconSize", value)
            end,
            getActiveValue = function()
                return GetDB().global.iconSize
            end,
        })
        Settings.iconSizeDDText = iconDDText
        y = iconY - 8

        local sortY, sortDD, sortDDText = PlaceLabeledDropdown(content, y, L["SETTING_ITEM_SORT"], controlWidth)
        sortDDText:SetText(GetItemSortLabel(db.global.itemSort))
        OneWoW_GUI:AttachFilterMenu(sortDD, {
            searchable = false,
            buildItems = function() return ITEM_SORT_OPTIONS end,
            onSelect = function(value, text)
                sortDDText:SetText(text)
                ApplySetting("itemSort", value)
            end,
            getActiveValue = function()
                return GetDB().global.itemSort
            end,
        })
        Settings.itemSortDDText = sortDDText
        y = sortY - 8

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_SHORT_EXPAC_NAMES"],
            description = L["DESC_SHORT_EXPAC_NAMES"],
            value = db.global.useShortExpansionNames,
            onValueChange = function(newVal)
                ApplySetting("useShortExpansionNames", newVal)
            end,
        })

        y = BuildSliderRow(content, L["SETTING_SCALE"], y, {
            padX = 12,
            contentWidth = w,
            minVal = WH.SCALE_MIN, maxVal = WH.SCALE_MAX, step = WH.SCALE_STEP,
            currentVal = db.global.bagScale,
            onChange = function(val)
                ApplySetting("bagScale", val)
                ApplySetting("bankScale", val)
                ApplySetting("warbandBankScale", val)
                ApplySetting("guildBankScale", val)
            end,
            fmt = "%d%%",
        })

        y = BuildSliderRow(content, L["SETTING_BAG_COLUMNS"], y, {
            padX = 12,
            contentWidth = w,
            minVal = 10, maxVal = 30, step = 1, currentVal = db.global.bagColumns,
            onChange = function(val)
                ApplySetting("bagColumns", val)
                ApplySetting("bankColumns", val)
                ApplySetting("warbandBankColumns", val)
            end,
            fmt = "%d",
        })

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_SHOW_EMPTY_SLOTS"],
            description = L["DESC_SHOW_EMPTY_SLOTS"],
            bagsValue = db.global.showEmptySlots,
            bankValue = db.global.bankShowEmptySlots,
            onBags = function(newVal) ApplySetting("showEmptySlots", newVal) end,
            onBank = function(newVal)
                ApplySetting("showBankEmptySlots", newVal)
                ApplySetting("showWarbandBankEmptySlots", newVal)
                ApplySetting("showGuildBankEmptySlots", newVal)
            end,
            explorerValue = db.global.showExplorerEmptySlots ~= false,
            onExplorer = function(newVal) ApplySetting("showExplorerEmptySlots", newVal) end,
        })

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_SHOW_SCROLLBAR"],
            description = L["DESC_SHOW_SCROLLBAR"],
            bagsValue = not db.global.hideScrollBar,
            bankValue = not db.global.bankHideScrollBar,
            onBags = function(newVal) ApplySetting("showScrollBar", newVal) end,
            onBank = function(newVal)
                ApplySetting("showBankScrollBar", newVal)
                ApplySetting("showWarbandBankScrollBar", newVal)
            end,
        })

        return math.max(1, abs(y))
    end)

    stack:AddCard("bags:display:categories", L["SECTION_CAT_PLACEMENT"], function(content, w)
        local y = 0

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_COMPACT_CATEGORIES"],
            description = L["DESC_COMPACT_CATEGORIES"],
            bagsValue = db.global.compactCategories,
            bankValue = db.global.bankCompactCategories,
            onBags = function(newVal) ApplySetting("compactCategories", newVal) end,
            onBank = function(newVal)
                ApplySetting("bankCompactCategories", newVal)
                ApplySetting("warbandBankCompactCategories", newVal)
            end,
        })

        y = BuildCompactGapSlider(content, y, w, db.global.compactGap, function(realVal)
            ApplySetting("compactGap", realVal)
        end)

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_SHOW_CAT_HEADERS"],
            description = L["DESC_SHOW_CAT_HEADERS"],
            bagsValue = db.global.showCategoryHeaders,
            bankValue = db.global.showBankCategoryHeaders,
            onBags = function(newVal) ApplySetting("showCategoryHeaders", newVal) end,
            onBank = function(newVal)
                ApplySetting("showBankCategoryHeaders", newVal)
                ApplySetting("showWarbandBankCategoryHeaders", newVal)
            end,
        })

        y = BuildSliderRow(content, L["SETTING_CATEGORY_SPACING"], y, {
            padX = 12,
            contentWidth = w,
            minVal = 0.1, maxVal = 2.0, step = 0.1, currentVal = db.global.categorySpacing,
            onChange = function(val)
                ApplySetting("categorySpacing", val)
                ApplySetting("bankCategorySpacing", val)
                ApplySetting("warbandBankCategorySpacing", val)
            end,
            fmt = "%.1f",
        })

        return math.max(1, abs(y))
    end)

    stack:Finish()
end

local function BuildCategoriesTab(sc, db)
    local stack = BeginSettingsCardStack(sc)

    stack:AddCard("bags:general:integration", L["SECTION_INTEGRATION"], function(content, w)
        local y = 0

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_ENABLE_JUNK_CAT"],
            description = L["DESC_ENABLE_JUNK_CAT"],
            value = db.global.enableJunkCategory,
            onValueChange = function(newVal)
                ApplySetting("enableJunkCategory", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_ENABLE_UPGRADE_CAT"],
            description = L["DESC_ENABLE_UPGRADE_CAT"],
            value = db.global.enableUpgradeCategory,
            onValueChange = function(newVal)
                ApplySetting("enableUpgradeCategory", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_SHOW_KEYWORDS_TOOLTIP"],
            description = L["DESC_SHOW_KEYWORDS_TOOLTIP"],
            value = db.global.showKeywordsInTooltips,
            onValueChange = function(newVal)
                ApplySetting("showKeywordsInTooltips", newVal)
            end,
        })

        return math.max(1, abs(y))
    end)

    stack:AddCard("bags:general:placement", L["SECTION_CAT_PLACEMENT"], function(content, w)
        local y = 0

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_MOVE_UPGRADES_TOP"],
            description = L["DESC_MOVE_UPGRADES_TOP"],
            value = db.global.moveRecentToTop,
            onValueChange = function(newVal)
                ApplySetting("moveRecentToTop", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_MOVE_OTHER_BOTTOM"],
            description = L["DESC_MOVE_OTHER_BOTTOM"],
            value = db.global.moveOtherToBottom,
            onValueChange = function(newVal)
                ApplySetting("moveOtherToBottom", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_PINNED_CATEGORY_SHOWS_WHEN_DISABLED"],
            description = L["DESC_PINNED_CATEGORY_SHOWS_WHEN_DISABLED"],
            value = db.global.pinnedCategoryShowsWhenDisabled,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("pinnedCategoryShowsWhenDisabled", newVal)
            end,
        })

        y = BuildSliderRow(content, L["SETTING_RECENT_DURATION"], y, {
            padX = 12,
            contentWidth = w,
            minVal = 15, maxVal = 600, step = 15, currentVal = db.global.recentItemDuration,
            onChange = function(val)
                ApplySetting("recentItemDuration", val)
            end,
            fmt = "%d",
        })

        return math.max(1, abs(y))
    end)

    stack:AddCard("bags:general:search", SEARCH, function(content, w)
        local y = BuildSliderRow(content, L["SETTING_SEARCH_HISTORY_LIMIT"], 0, {
            padX = 12,
            contentWidth = w,
            description = L["DESC_SEARCH_HISTORY_LIMIT"],
            minVal = 0, maxVal = 50, step = 1, currentVal = db.global.searchHistoryLimit,
            onChange = function(val)
                ApplySetting("searchHistoryLimit", val)
            end,
            fmt = "%d",
        })

        y = y - 8
        local crumbDesc = OneWoW_GUI:CreateFS(content, 12)
        crumbDesc:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
        crumbDesc:SetJustifyH("LEFT")
        crumbDesc:SetWordWrap(true)
        if w and w > 40 then
            crumbDesc:SetWidth(w - 24)
        else
            crumbDesc:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
        end
        crumbDesc:SetText(L["SEARCH_SHORTCUTS_BREADCRUMB_DESC"])
        crumbDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
        y = y - (crumbDesc:GetStringHeight() or 14) - 10

        local openLink = OneWoW_GUI:CreateTextLink(content, {
            text = L["SEARCH_SHORTCUTS_OPEN_HUB"],
            fontSize = 12,
            nav = true,
            onClick = function()
                if OneWoW.UI and OneWoW.UI.OpenSearchShortcuts then
                    OneWoW.UI:OpenSearchShortcuts()
                end
            end,
        })
        openLink:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
        y = y - (openLink:GetHeight() or 14) - 4

        return math.max(1, abs(y))
    end)

    stack:Finish()
end

local function BuildIntegrationsTab(sc, db)
    local stack = BeginSettingsCardStack(sc)

    if ns.Masque and ns.Masque.available then
        stack:AddCard("bags:general:masque", L["SECTION_MASQUE"], function(content, w)
            local y = BuildScopedToggle(content, 0, w, {
                scope = ALL,
                label = L["SETTING_USE_MASQUE"],
                description = L["DESC_USE_MASQUE"],
                value = db.global.useMasque ~= false,
                onValueChange = function(newVal)
                    ApplySetting("useMasque", newVal)
                end,
            })
            return math.max(1, abs(y))
        end)
    end

    stack:Finish()
end

local function BuildChromeTab(sc, db)
    local stack = BeginSettingsCardStack(sc)

    stack:AddCard("bags:chrome:bars", L["TAB_CHROME"], function(content, w)
        local y = 0

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_SHOW_SEARCH_BAR"],
            description = L["DESC_SHOW_SEARCH_BAR"],
            bagsValue = db.global.showSearchBar,
            bankValue = db.global.showBankSearchBar,
            onBags = function(newVal) ApplySetting("showSearchBar", newVal) end,
            onBank = function(newVal)
                ApplySetting("showBankSearchBar", newVal)
                ApplySetting("showWarbandBankSearchBar", newVal)
            end,
            explorerValue = db.global.showExplorerSearchBar,
            onExplorer = function(newVal) ApplySetting("showExplorerSearchBar", newVal) end,
        })

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_SHOW_HEADER_BAR"],
            description = L["DESC_SHOW_HEADER_BAR"],
            bagsValue = db.global.showHeaderBar,
            bankValue = db.global.showBankHeaderBar,
            onBags = function(newVal) ApplySetting("showHeaderBar", newVal) end,
            onBank = function(newVal)
                ApplySetting("showBankHeaderBar", newVal)
                ApplySetting("showWarbandBankHeaderBar", newVal)
            end,
            explorerValue = db.global.showExplorerHeaderBar,
            onExplorer = function(newVal) ApplySetting("showExplorerHeaderBar", newVal) end,
        })

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_SHOW_BAGS_BAR"],
            description = L["DESC_SHOW_BAGS_BAR"],
            bagsValue = db.global.showBagsBar,
            bankValue = db.global.showBankBagsBar,
            onBags = function(newVal) ApplySetting("showBagsBar", newVal) end,
            onBank = function(newVal)
                ApplySetting("showBankBagsBar", newVal)
                ApplySetting("showWarbandBankBagsBar", newVal)
            end,
        })

        y = BuildPairedToggle(content, y, w, {
            label = L["SETTING_ENABLE_EXPAC_FILTER"],
            description = L["DESC_ENABLE_EXPAC_FILTER"],
            bagsValue = db.global.enableExpansionFilter,
            bankValue = db.global.enableBankExpansionFilter,
            onBags = function(newVal) ApplySetting("enableExpansionFilter", newVal) end,
            onBank = function(newVal) ApplySetting("enableBankExpansionFilter", newVal) end,
            explorerValue = db.global.enableExplorerExpansionFilter,
            onExplorer = function(newVal) ApplySetting("enableExplorerExpansionFilter", newVal) end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = L["EXPLORER"],
            label = L["SETTING_SHOW_EXPLORER_SIDEBAR"],
            description = L["DESC_SHOW_EXPLORER_SIDEBAR"],
            value = db.global.showExplorerSidebar ~= false,
            onValueChange = function(newVal)
                ApplySetting("showExplorerSidebar", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = L["TAB_BAGS"],
            label = L["SETTING_SHOW_MONEY_BAR"],
            description = L["DESC_SHOW_MONEY_BAR"],
            value = db.global.showMoneyBar,
            onValueChange = function(newVal)
                ApplySetting("showMoneyBar", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = L["TAB_BAGS"],
            label = L["SETTING_ALT_TO_SHOW"],
            description = L["DESC_ALT_TO_SHOW"],
            value = db.global.altToShow,
            onValueChange = function(newVal) ApplySetting("altToShow", newVal) end,
        })

        return math.max(1, abs(y))
    end)

    stack:Finish()
end

local function BuildItemsTab(sc, db)
    local stack = BeginSettingsCardStack(sc)

    stack:AddCard("bags:items:paint", ITEMS, function(content, w)
        local y = 0

        y = BuildPairedToggle(content, y, w, {
            label = L["OVERLAY_SECTION"],
            description = L["DESC_OVERLAY"],
            bagsValue = db.global.enableBagsOverlays ~= false,
            bankValue = db.global.enableBankOverlays ~= false,
            onBags = function(newVal) ApplySetting("overlaysEnabled", newVal) end,
            onBank = function(newVal) ApplySetting("enableBankOverlays", newVal) end,
            explorerValue = db.global.enableExplorerOverlays ~= false,
            onExplorer = function(newVal) ApplySetting("enableExplorerOverlays", newVal) end,
        })

        y = BuildPairedToggle(content, y, w, {
            label = OneWoW.Locale:GetTable("shared")["OVR_QUALITYBORDER_TITLE"],
            description = L["DESC_QUALITY_BORDER"],
            bagsValue = db.global.enableBagsQualityBorder ~= false,
            bankValue = db.global.enableBankQualityBorder ~= false,
            onBags = function(newVal) ApplySetting("enableBagsQualityBorder", newVal) end,
            onBank = function(newVal) ApplySetting("enableBankQualityBorder", newVal) end,
            explorerValue = db.global.enableExplorerQualityBorder ~= false,
            onExplorer = function(newVal) ApplySetting("enableExplorerQualityBorder", newVal) end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_UNUSABLE_OVERLAY"],
            description = L["DESC_UNUSABLE_OVERLAY"],
            value = db.global.showUnusableOverlay,
            onValueChange = function(newVal)
                ApplySetting("showUnusableOverlay", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_DIM_JUNK"],
            description = L["DESC_DIM_JUNK"],
            value = db.global.dimJunkItems,
            onValueChange = function(newVal)
                ApplySetting("dimJunkItems", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_STRIP_JUNK_OVERLAYS"],
            description = L["DESC_STRIP_JUNK_OVERLAYS"],
            value = db.global.stripJunkOverlays,
            onValueChange = function(newVal)
                ApplySetting("stripJunkOverlays", newVal)
            end,
        })

        return math.max(1, abs(y))
    end)

    stack:AddCard("bags:items:bags", L["TAB_BAGS"], function(content, w)
        local y = 0

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_SHOW_NEW"],
            description = L["DESC_SHOW_NEW"],
            isEnabled = true,
            value = db.global.showNewItems,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("showNewItems", newVal)
            end,
        })

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_HIDE_BLIZZARD_BAGS_BAR"],
            description = L["DESC_HIDE_BLIZZARD_BAGS_BAR"],
            isEnabled = true,
            value = db.global.hideBlizzardBagsBar,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("hideBlizzardBagsBar", newVal)
            end,
        })

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_TRACKER_CAP_HIGHLIGHT"],
            description = L["DESC_TRACKER_CAP_HIGHLIGHT"],
            isEnabled = true,
            value = db.global.showCurrencyTrackerCapHighlight,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("showCurrencyTrackerCapHighlight", newVal)
            end,
        })

        y = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = y,
            contentWidth = w,
            label = L["SETTING_INVENTORY_SLOTS"],
            description = L["DESC_INVENTORY_SLOTS"],
            isEnabled = true,
            value = db.global.enableInventorySlots,
            onLabel = L["TOGGLE_ON"], offLabel = L["TOGGLE_OFF"],
            onValueChange = function(newVal)
                ApplySetting("enableInventorySlots", newVal)
            end,
        })

        y = BuildScopedToggle(content, y, w, {
            scope = ALL,
            label = L["SETTING_STACK_ITEMS"],
            description = L["DESC_STACK_ITEMS"],
            value = db.global.stackItems,
            onValueChange = function(newVal)
                ApplySetting("stackItems", newVal)
            end,
        })

        return math.max(1, abs(y))
    end)

    stack:Finish()
end

function Settings:Create()
    if isCreated then return settingsFrame end

    local db = GetDB()

    local dialog = OneWoW_GUI:CreateDialog({
        name = "OneWoW_BagsSettingsWindow",
        title = L["SETTINGS_TITLE"],
        width = 640,
        height = 820,
        strata = "DIALOG",
        movable = true,
        escClose = true,
    })

    settingsFrame = dialog.frame
    local contentFrame = dialog.contentFrame

    local tabRow = OneWoW_GUI:CreateFrame(contentFrame, {
        height = 34, shadow = true, bgColor = "BG_TERTIARY", borderColor = "BORDER_SUBTLE",
    })
    local pageHost = OneWoW_GUI:CreatePageHost(contentFrame, { tabs = tabRow })

    local sectionDropH = 22
    local sectionDropY = -floor((34 - sectionDropH) / 2)
    local sectionDropdown, sectionDropdownText = OneWoW_GUI:CreateDropdown(tabRow, {
        width = 200,
        height = sectionDropH,
        text = L["TAB_USAGE"],
    })
    sectionDropdown:SetPoint("TOPLEFT", tabRow, "TOPLEFT", 6, sectionDropY)
    settingsSectionDropdownText = sectionDropdownText
    OneWoW_GUI:AttachFilterMenu(sectionDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for i = 1, #SETTINGS_SECTION_KEYS do
                local key = SETTINGS_SECTION_KEYS[i]
                tinsert(items, { text = key == "ITEMS" and ITEMS or L[key], value = i })
            end
            return items
        end,
        getActiveValue = function()
            return activeSettingsSection
        end,
        onSelect = function(value)
            SwitchTab(value)
        end,
    })

    for i = 1, #SETTINGS_SECTION_KEYS do
        local scroll, content = OneWoW_GUI:CreateSettingsPage(pageHost)
        scroll.scrollContent = content
        tabContents[i] = scroll
        scroll:Hide()
    end

    BuildUsageTab(tabContents[1].scrollContent, db)
    BuildDisplayTab(tabContents[2].scrollContent, db)
    BuildChromeTab(tabContents[3].scrollContent, db)
    BuildItemsTab(tabContents[4].scrollContent, db)
    BuildCategoriesTab(tabContents[5].scrollContent, db)
    BuildIntegrationsTab(tabContents[6].scrollContent, db)

    SwitchTab(1)

    isCreated = true
    return settingsFrame
end

function Settings:UpdateSizeButtons()
    local db = GetDB()
    if Settings.iconSizeDDText then
        local map = {
            [1] = SMALL,
            [2] = L["ICON_SIZE_M"],
            [3] = LARGE,
            [4] = L["ICON_SIZE_XL"],
        }
        Settings.iconSizeDDText:SetText(map[db.global.iconSize] or LARGE)
    end
end

function Settings:UpdateItemSortButtons()
    if not Settings.itemSortDDText then return end
    local sort = GetDB().global.itemSort
    local map = {
        none = OFF,
        default = L["SORT_DEFAULT"],
        name = NAME,
        rarity = RARITY,
        ilvl = L["SORT_ITEM_LEVEL"],
        type = TYPE,
    }
    Settings.itemSortDDText:SetText(map[sort] or OFF)
end

function Settings:Toggle()
    if not settingsFrame then self:Create() end
    if not settingsFrame then return end
    if settingsFrame:IsShown() then
        settingsFrame:Hide()
    else
        settingsFrame:Show()
    end
end

function Settings:Hide()
    if settingsFrame then settingsFrame:Hide() end
end

function Settings:IsShown()
    return settingsFrame and settingsFrame:IsShown()
end

function Settings:Reset()
    if settingsFrame then
        settingsFrame:Hide()
    end
    settingsFrame = nil
    isCreated = false
    tabContents = {}
    settingsSectionDropdownText = nil
    Settings.iconSizeDDText = nil
    Settings.itemSortDDText = nil
    activeSettingsSection = 1
end
