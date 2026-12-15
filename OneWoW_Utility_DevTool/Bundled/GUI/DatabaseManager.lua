-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local Constants = OneWoW_GUI.Constants

local function SharedL()
    return OneWoW.Locale:GetTable("shared")
end

local function CanResetAddon(addonKey)
    local state = OneWoW:GetFeatureUnitState(addonKey)
    return state == "all" or state == "some" or state == "pending_disable"
end

---@class OneWoW_GUI_DatabaseManagerRowOptions
---@field name string
---@field description string
---@field addonKey string
---@field yOffset number
---@field getEntryCount fun(): number|nil  nil when the SV is not loaded

--- Database Manager row: name + description left; Entries + Reset right-aligned column.
--- Used by Catalog and AltTracker settings (identical chrome and layout).
--- The row grows with the font. Call GetMeasuredHeight after a font change.
---@param parent Frame
---@param options OneWoW_GUI_DatabaseManagerRowOptions
---@return Frame row
function OneWoW_GUI:CreateDatabaseManagerRow(parent, options)
    options = options or {}
    local name = options.name or ""
    local description = options.description or ""
    local addonKey = options.addonKey
    local yOffset = options.yOffset or 0
    local getEntryCount = options.getEntryCount
    local L = SharedL()

    local container = OneWoW_GUI:CreateFrame(parent, {
        height = 60,
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
    container:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, yOffset)
    container:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -15, yOffset)

    local resetEnabled = addonKey and CanResetAddon(addonKey)
    local resetBtn = OneWoW_GUI:CreateFitTextButton(container, {
        text = RESET,
        height = 28,
        danger = true,
        onClick = resetEnabled and function()
            local confirmResult = OneWoW_GUI:CreateConfirmDialog({
                title = string.format(L["DATABASE_MANAGER_RESET_TITLE"], name),
                message = string.format(L["DATABASE_MANAGER_RESET_TEXT"], name),
                showBrand = true,
                buttons = {
                    { text = RESET, onClick = function()
                        if addonKey then
                            _G[addonKey .. "_DB"] = nil
                        end
                        OneWoW_GUI:ReloadUI()
                    end },
                    { text = CANCEL, onClick = function(f) f:Hide() end },
                },
            })
            OneWoW_GUI:ApplyFontToFrame(confirmResult.frame)
            confirmResult.frame:Show()
        end or nil,
    })
    resetBtn:SetPoint("RIGHT", container, "RIGHT", -12, 0)

    local sizeText = OneWoW_GUI:CreateFS(container, 10)
    sizeText:SetJustifyH("RIGHT")
    sizeText:SetPoint("RIGHT", resetBtn, "LEFT", -12, 0)
    OneWoW_GUI:BindThemeColor(sizeText, "text", "TEXT_SECONDARY")

    local nameText = OneWoW_GUI:CreateFS(container, 12)
    nameText:SetJustifyH("LEFT")
    nameText:SetWordWrap(true)
    nameText:SetText(name)
    OneWoW_GUI:BindThemeColor(nameText, "text", "TEXT_PRIMARY")

    local descText = OneWoW_GUI:CreateFS(container, 10)
    descText:SetJustifyH("LEFT")
    descText:SetWordWrap(true)
    descText:SetText(description)
    OneWoW_GUI:BindThemeColor(descText, "text", "TEXT_SECONDARY")

    local function Reflow()
        local width = container:GetWidth() or 0
        if width < 80 then
            container:SetHeight(60)
            return 60
        end
        local resetW = resetBtn:GetWidth() or 40
        local sizeW = sizeText:GetStringWidth() or 0
        if sizeW < 8 then sizeW = 48 end
        local inlineW = width - sizeW - resetW - 48
        local stacked = inlineW < 80
        local textW = stacked and (width - 24) or inlineW
        if textW < 40 then textW = 40 end

        nameText:ClearAllPoints()
        nameText:SetPoint("TOPLEFT", container, "TOPLEFT", 12, -10)
        nameText:SetWidth(textW)
        local nameRaw = nameText:GetText()
        if nameRaw then nameText:SetText(nameRaw) end
        local nameH = nameText:GetStringHeight() or 0
        if nameH < 12 then nameH = 14 end

        local descTop = 10 + nameH + 4
        descText:ClearAllPoints()
        descText:SetPoint("TOPLEFT", container, "TOPLEFT", 12, -descTop)
        descText:SetWidth(textW)
        local descRaw = descText:GetText()
        if descRaw then descText:SetText(descRaw) end
        local descH = descText:GetStringHeight() or 0
        if descH < 10 then descH = 12 end

        local textBottom = descTop + descH
        resetBtn:ClearAllPoints()
        sizeText:ClearAllPoints()
        local h
        if stacked then
            local btnTop = textBottom + 8
            resetBtn:SetPoint("TOPRIGHT", container, "TOPRIGHT", -12, -btnTop)
            sizeText:SetPoint("RIGHT", resetBtn, "LEFT", -12, 0)
            h = btnTop + (resetBtn:GetHeight() or 28) + 12
        else
            resetBtn:SetPoint("RIGHT", container, "RIGHT", -12, 0)
            sizeText:SetPoint("RIGHT", resetBtn, "LEFT", -12, 0)
            h = textBottom + 12
            local btnH = (resetBtn:GetHeight() or 28) + 20
            if btnH > h then h = btnH end
        end
        if h < 48 then h = 48 end
        container:SetHeight(h)
        return h
    end

    function container:GetMeasuredHeight()
        return Reflow()
    end
    OneWoW_GUI:AddFontReflow(container, Reflow)
    container:HookScript("OnSizeChanged", function()
        if container._measuring then return end
        container._measuring = true
        Reflow()
        container._measuring = false
    end)

    local function UpdateSize()
        local count = getEntryCount and getEntryCount()
        if count ~= nil then
            sizeText:SetText(string.format(L["DATABASE_MANAGER_ENTRIES"], count))
            OneWoW_GUI:BindThemeColor(sizeText, "text", "TEXT_SECONDARY")
        else
            sizeText:SetText(L["DATABASE_MANAGER_NOT_LOADED"])
            OneWoW_GUI:BindThemeColor(sizeText, "text", "TEXT_WARNING")
        end
    end
    UpdateSize()

    if not resetEnabled then
        if resetBtn.text then
            OneWoW_GUI:BindThemeColor(resetBtn.text, "text", "TEXT_MUTED")
        end
        resetBtn:SetScript("OnEnter", function(myself)
            GameTooltip:SetOwner(myself, "ANCHOR_LEFT")
            GameTooltip:SetText(L["DATABASE_MANAGER_RESET_DISABLED"], nil, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        resetBtn:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end

    Reflow()
    return container
end
