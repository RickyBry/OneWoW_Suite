local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.UI = ns.UI or {}

function ns.UI.CreateSettingsTab(parent)
    local scroll, scrollContent = OneWoW_GUI:CreateSettingsPage(parent)
    local gap = OneWoW_GUI:SettingsPageGap()
    local pad = 15
    local displayHeader = OneWoW_GUI:CreateSectionHeader(scrollContent, { title = DISPLAY })

    local scaleDesc = OneWoW_GUI:CreateFS(scrollContent, 12)
    scaleDesc:SetJustifyH("LEFT")
    scaleDesc:SetWordWrap(true)
    scaleDesc:SetSpacing(3)
    scaleDesc:SetText(L["SETTINGS_PINNED_SCALE_DESC"])
    OneWoW_GUI:BindThemeColor(scaleDesc, "text", "TEXT_SECONDARY")

    local scaleLbl = OneWoW_GUI:CreateFS(scrollContent, 12)
    scaleLbl:SetText(L["SETTINGS_PINNED_SCALE"])
    scaleLbl:SetJustifyH("LEFT")
    scaleLbl:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(scaleLbl, "text", "TEXT_PRIMARY")

    local TP = ns.TrackerPinned
    local slider = OneWoW_GUI:CreateSlider(scrollContent, {
        minVal = TP.SCALE_MIN,
        maxVal = TP.SCALE_MAX,
        step = TP.SCALE_STEP,
        currentVal = TP:ClampScalePercent(ns.db.global.pinnedScale),
        onChange = function(val)
            ns.db.global.pinnedScale = TP:ClampScalePercent(val)
            TP:ApplyAllScales()
        end,
        fmt = "%d%%",
    })
    local TD = ns.TrackerData
    local resetTitle, resetDescText = TD:GetWeeklyResetUIText()

    local resetHeader = OneWoW_GUI:CreateSectionHeader(scrollContent, { title = resetTitle })

    local resetDesc = OneWoW_GUI:CreateFS(scrollContent, 12)
    resetDesc:SetJustifyH("LEFT")
    resetDesc:SetWordWrap(true)
    resetDesc:SetSpacing(3)
    resetDesc:SetText(resetDescText)
    OneWoW_GUI:BindThemeColor(resetDesc, "text", "TEXT_SECONDARY")

    local dropdown = OneWoW_GUI:CreateDropdown(scrollContent, {
        width = 240,
        height = 28,
        text = TD:GetWeeklyResetRegionLabel(),
    })
    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, opt in ipairs(TD:GetWeeklyResetRegionOptions()) do
                items[#items + 1] = { text = opt.label, value = opt.value }
            end
            return items
        end,
        onSelect = function(value, text)
            TD:SetWeeklyResetRegion(value)
            dropdown._text:SetText(text)
        end,
        getActiveValue = function() return TD:GetWeeklyResetRegion() end,
    })

    local function Relayout()
        local width = scrollContent:GetWidth() - 2 * pad
        if width <= 0 then return end
        local y = displayHeader:GetMeasuredHeight() + gap
        local function PlaceText(label)
            label:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", pad, -y)
            label:SetWidth(width)
            y = y + label:GetStringHeight() + gap
        end
        PlaceText(scaleDesc)
        PlaceText(scaleLbl)
        slider:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", pad, -y)
        slider:SetWidth(width)
        y = y + slider:GetHeight() + gap
        resetHeader:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, -y)
        resetHeader:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, -y)
        y = y + resetHeader:GetMeasuredHeight() + gap
        PlaceText(resetDesc)
        dropdown:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", pad, -y)
        dropdown:SetWidth(math.min(240, width))
        scrollContent:SetHeight(y + dropdown:GetHeight())
    end
    OneWoW_GUI:AddFontReflow(scrollContent, Relayout)
    scroll:HookScript("OnSizeChanged", Relayout)
    scroll:HookScript("OnShow", Relayout)
    Relayout()
end
