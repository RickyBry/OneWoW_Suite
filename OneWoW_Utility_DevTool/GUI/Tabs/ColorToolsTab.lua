local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local GUI = OneWoW_GUI.Constants.GUI
local L = ns.L

local fontSize = 12

local function stringHeight(fs)
    local h = fs:GetStringHeight()
    if not h or h < 1 then
        return fontSize
    end
    return h
end

local function channelByte(value)
    local byte = math.floor(value + 0.5)
    if byte < 0 then
        byte = 0
    elseif byte > 255 then
        byte = 255
    end
    return byte
end

local function formatChannel(value)
    return tostring(channelByte(value))
end

local function bindCopyTooltip(btn)
    btn:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(L["COLOR_TOOLS_CLICK_TO_COPY"], r, g, b)
        GameTooltip:Show()
    end)
    btn:HookScript("OnLeave", GameTooltip_Hide)
end

function ns.UI:CreateColorToolsTab(parent)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local barW = GUI.SCROLLBAR_WIDTH
    local btnH = GUI.BUTTON_HEIGHT
    local pickerW = ns.Constants.DEVTOOL_UI.COLOR_PICKER_PANEL_WIDTH

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local ColorTools = ns.ColorTools

    local panelOpts = {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    }

    local pickerPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
        width = pickerW,
    })
    pickerPanel:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    pickerPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
    pickerPanel:SetWidth(pickerW)

    local pickerTitle = OneWoW_GUI:CreateFS(pickerPanel, fontSize)
    pickerTitle:SetPoint("TOPLEFT", pickerPanel, "TOPLEFT", pad, -pad)
    pickerTitle:SetJustifyH("LEFT")
    pickerTitle:SetWordWrap(true)
    pickerTitle:SetText(L["COLOR_TOOLS_TITLE_PICKER"])
    OneWoW_GUI:BindThemeColor(pickerTitle, "text", "TEXT_PRIMARY")

    local preview = OneWoW_GUI:CreateFrame(pickerPanel, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
    })
    preview:SetPoint("TOPLEFT", pickerPanel, "TOPLEFT", pad, -pad)
    preview:SetPoint("TOPRIGHT", pickerPanel, "TOPRIGHT", -pad, -pad)
    preview:SetHeight(pad * 2)
    local previewSwatch = preview:CreateTexture(nil, "ARTWORK")
    previewSwatch:SetPoint("TOPLEFT", preview, "TOPLEFT", pad, -pad)
    previewSwatch:SetPoint("BOTTOMRIGHT", preview, "BOTTOMRIGHT", -pad, pad)
    previewSwatch:SetColorTexture(1, 1, 1, 1)
    preview.swatch = previewSwatch
    tab.colorPreview = preview

    local channels = {}
    local function addChannel(labelText)
        local slider = OneWoW_GUI:CreateRoundSlider(pickerPanel, pickerW, 0, 255, 255)
        slider.formatValue = formatChannel
        slider:SetPoint("TOPLEFT", pickerPanel, "TOPLEFT", pad, -pad)
        local label = OneWoW_GUI:CreateFS(pickerPanel, fontSize)
        label:SetJustifyH("RIGHT")
        label:SetText(labelText)
        label:SetPoint("RIGHT", slider, "LEFT", -xs, 0)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")
        tinsert(channels, { label = label, slider = slider })
        return slider
    end

    tab.rSlider = addChannel(L["COLOR_TOOLS_LABEL_R"])
    tab.gSlider = addChannel(L["COLOR_TOOLS_LABEL_G"])
    tab.bSlider = addChannel(L["COLOR_TOOLS_LABEL_B"])

    local copyBtn = OneWoW_GUI:CreateFitTextButton(pickerPanel, {
        text = "FFFFFF",
        height = btnH,
        onClick = function()
            if tab.currentColorCode then
                ns:CopyToClipboard(tab.currentColorCode)
            end
        end,
    })
    copyBtn:SetPoint("BOTTOM", pickerPanel, "BOTTOM", 0, pad)
    bindCopyTooltip(copyBtn)
    tab.copyHexBtn = copyBtn

    local classPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
    })
    classPanel:SetPoint("TOPLEFT", pickerPanel, "TOPRIGHT", pad, 0)
    classPanel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad)

    local classTitle = OneWoW_GUI:CreateFS(classPanel, fontSize)
    classTitle:SetPoint("TOPLEFT", classPanel, "TOPLEFT", pad, -pad)
    classTitle:SetJustifyH("LEFT")
    classTitle:SetWordWrap(true)
    classTitle:SetText(CLASS_COLORS)
    OneWoW_GUI:BindThemeColor(classTitle, "text", "TEXT_PRIMARY")

    local scrollFrame, scrollChild = OneWoW_GUI:CreateScrollFrame(classPanel, {})
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", classTitle, "BOTTOMLEFT", 0, -xs)
    scrollFrame:SetPoint("BOTTOMRIGHT", classPanel, "BOTTOMRIGHT", -pad, pad)

    local function makeRow(name, hex, r, g, b)
        local row = OneWoW_GUI:CreateLayoutFrame(scrollChild)
        row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, 0)
        row.labelText = name

        local swatch = row:CreateTexture(nil, "ARTWORK")
        swatch:SetPoint("LEFT", row, "LEFT", 0, 0)
        swatch:SetSize(fontSize, fontSize)
        swatch:SetColorTexture(r, g, b, 1)
        row.swatch = swatch

        local rowBtn = OneWoW_GUI:CreateFitTextButton(row, {
            text = hex,
            height = btnH,
            onClick = function()
                ns:CopyToClipboard(hex)
            end,
        })
        rowBtn:SetPoint("RIGHT", row, "RIGHT", -xs, 0)
        bindCopyTooltip(rowBtn)
        row.copyBtn = rowBtn

        local nameText = OneWoW_GUI:CreateFS(row, fontSize)
        nameText:SetPoint("LEFT", swatch, "RIGHT", xs, 0)
        nameText:SetJustifyH("LEFT")
        nameText:SetJustifyV("MIDDLE")
        nameText:SetWordWrap(true)
        nameText:SetText(name)
        OneWoW_GUI:BindThemeColor(nameText, "text", "TEXT_PRIMARY")
        row.nameText = nameText
        return row
    end

    local classRows = {}
    for _, data in ipairs(ColorTools:GetClassColorRows()) do
        local mixin = data.colorMixin
        local r, g, b = mixin:GetRGB()
        tinsert(classRows, makeRow(data.className, mixin:GenerateHexColorNoAlpha(), r, g, b))
    end

    local commonTitle = OneWoW_GUI:CreateFS(scrollChild, fontSize)
    commonTitle:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, 0)
    commonTitle:SetJustifyH("LEFT")
    commonTitle:SetWordWrap(true)
    commonTitle:SetText(L["COLOR_TOOLS_TITLE_COMMON"])
    OneWoW_GUI:BindThemeColor(commonTitle, "text", "TEXT_PRIMARY")

    local commonRows = {}
    for _, entry in ipairs(ns.Constants.COLOR_TOOLS_COMMON) do
        local hex = entry.hex
        local r, g, b = ColorTools:HexToRGB(hex)
        tinsert(commonRows, makeRow(L[entry.nameKey], hex, r, g, b))
    end

    local function sliderHang(slider)
        local hangLabel = slider.Low or slider.valueLabel
        if not hangLabel then
            return fontSize
        end
        return stringHeight(hangLabel)
    end

    local function updateColor()
        local rByte = channelByte(tab.rSlider:GetValue())
        local gByte = channelByte(tab.gSlider:GetValue())
        local bByte = channelByte(tab.bSlider:GetValue())
        previewSwatch:SetColorTexture(rByte / 255, gByte / 255, bByte / 255, 1)
        tab.currentColorCode = string.format("%02X%02X%02X", rByte, gByte, bByte)
        copyBtn:SetFitText(tab.currentColorCode)
    end

    local function layoutPicker()
        local panelW = pickerPanel:GetWidth()
        local panelH = pickerPanel:GetHeight()
        if not panelW or panelW < 1 or not panelH or panelH < 1 then
            return
        end

        pickerTitle:SetWidth(math.max(1, panelW - pad * 2))
        pickerTitle:SetText(L["COLOR_TOOLS_TITLE_PICKER"])
        local titleH = stringHeight(pickerTitle)

        copyBtn:SetFitText(tab.currentColorCode or "FFFFFF")
        local buttonH = copyBtn:GetHeight()

        local labelW = 0
        for _, channel in ipairs(channels) do
            local w = channel.label:GetStringWidth() or 0
            if w > labelW then
                labelW = w
            end
        end
        labelW = math.ceil(labelW)
        local sliderW = panelW - pad * 2 - labelW - xs
        if sliderW < 1 then
            sliderW = 1
        end

        local heights = {}
        local sliderHeights = 0
        for i, channel in ipairs(channels) do
            local track = channel.slider:GetHeight()
            if not track or track < 1 then
                track = fontSize
            end
            local h = math.max(stringHeight(channel.label), track) + sliderHang(channel.slider)
            heights[i] = h
            sliderHeights = sliderHeights + h
        end

        local sliderGaps = xs * (#channels - 1)
        local fixed = pad + titleH + xs + sliderHeights + sliderGaps + xs + buttonH + pad
        local room = panelH - fixed
        local maxPreview = math.floor((panelW - pad * 2) / 2)
        if maxPreview < buttonH then
            maxPreview = buttonH
        end
        local previewH = room
        if previewH > maxPreview then
            previewH = maxPreview
        end
        local showPreview = previewH > pad * 2

        local y = pad + titleH + xs
        preview:ClearAllPoints()
        preview:SetPoint("TOPLEFT", pickerPanel, "TOPLEFT", pad, -y)
        preview:SetPoint("TOPRIGHT", pickerPanel, "TOPRIGHT", -pad, -y)
        if showPreview then
            preview:SetHeight(previewH)
            preview:Show()
            y = y + previewH + xs
        else
            preview:SetHeight(pad * 2)
            preview:Hide()
        end

        for i, channel in ipairs(channels) do
            local h = heights[i]
            channel.slider:ClearAllPoints()
            channel.slider:SetPoint("TOPLEFT", pickerPanel, "TOPLEFT", pad + labelW + xs, -y)
            channel.slider:SetWidth(sliderW)
            channel.label:ClearAllPoints()
            channel.label:SetPoint("RIGHT", channel.slider, "LEFT", -xs, 0)
            y = y + h
            if i < #channels then
                y = y + xs
            end
        end

        y = y + xs
        copyBtn:ClearAllPoints()
        copyBtn:SetPoint("TOP", pickerPanel, "TOP", 0, -y)
    end

    local lastScrollTop
    local function layoutList()
        local panelW = classPanel:GetWidth()
        local headerH = fontSize
        if panelW and panelW > 0 then
            classTitle:SetWidth(math.max(1, panelW - pad * 2))
            classTitle:SetText(CLASS_COLORS)
            headerH = stringHeight(classTitle)
        end
        local scrollTop = pad + headerH + xs
        if lastScrollTop ~= scrollTop then
            lastScrollTop = scrollTop
            scrollFrame:ClearAllPoints()
            scrollFrame:SetPoint("TOPLEFT", classPanel, "TOPLEFT", pad, -scrollTop)
            scrollFrame:SetPoint("BOTTOMRIGHT", classPanel, "BOTTOMRIGHT", -pad, pad)
        end

        local contentW = scrollChild:GetWidth() or 0
        if contentW < barW + xs then
            return
        end

        local probe = classRows[1] or commonRows[1]
        local swatchSize = btnH
        if probe then
            local prevText = probe.nameText:GetText()
            probe.nameText:SetWordWrap(false)
            probe.nameText:SetText("Ag")
            swatchSize = math.ceil(stringHeight(probe.nameText))
            probe.nameText:SetWordWrap(true)
            probe.nameText:SetText(prevText or "")
        end

        local titleW = math.max(1, contentW - barW)
        local y = 0

        local function placeRow(row)
            row.copyBtn:SetFitText(row.copyBtn.text:GetText() or "")
            row.swatch:SetSize(swatchSize, swatchSize)
            local nameW = contentW - barW - swatchSize - row.copyBtn:GetWidth() - xs * 3
            if nameW < 1 then
                nameW = 1
            end
            row.nameText:SetWidth(nameW)
            row.nameText:SetText(row.labelText)
            local textH = row.nameText:GetStringHeight()
            if not textH or textH < 1 then
                textH = swatchSize
            end
            local h = math.ceil(math.max(textH, row.copyBtn:GetHeight(), swatchSize) + xs)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -y)
            row:SetPoint("RIGHT", scrollChild, "RIGHT", -barW, 0)
            row:SetHeight(h)
            y = y + h
        end

        for _, row in ipairs(classRows) do
            placeRow(row)
        end

        y = y + pad
        commonTitle:SetWidth(titleW)
        commonTitle:SetText(L["COLOR_TOOLS_TITLE_COMMON"])
        local titleH = stringHeight(commonTitle)
        commonTitle:ClearAllPoints()
        commonTitle:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -y)
        y = y + titleH + xs

        for _, row in ipairs(commonRows) do
            placeRow(row)
        end

        y = y + pad
        local viewH = scrollFrame:GetHeight() or 0
        if y < viewH then
            y = viewH
        end
        scrollChild:SetHeight(y)
    end

    function tab:Reflow()
        if self._reflowing then
            return
        end
        self._reflowing = true
        layoutPicker()
        layoutList()
        self._reflowing = false
    end

    for _, channel in ipairs(channels) do
        channel.slider:SetValue(255)
    end
    for _, channel in ipairs(channels) do
        channel.slider.onChange = updateColor
    end
    updateColor()
    tab:Reflow()

    tab:HookScript("OnShow", function()
        tab:Reflow()
    end)
    tab:HookScript("OnSizeChanged", function()
        tab:Reflow()
    end)
    scrollFrame:HookScript("OnSizeChanged", function()
        tab:Reflow()
    end)

    return tab
end
