local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

function ns.UI:CreateLayoutTab(parent)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    -- Two small steps keep the size and opacity tracks on one row.
    local colGap = pad * 2
    local sliderW = 200
    local defaultSize = 50
    local defaultOpacity = 0.3
    -- Floor when a font string has not reported a height yet.
    local minTextH = 12

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local function gridSizeText(value)
        return (L["LABEL_GRID_SIZE"]) .. " " .. value
    end

    local function opacityValueText(value)
        return (L["LABEL_OPACITY"]) .. " " .. string.format("%.1f", value)
    end

    local function reflowIfTaller(fs, key)
        local h = fs:GetStringHeight()
        if not h or h < 1 then
            h = minTextH
        end
        h = math.ceil(h)
        if h ~= tab[key] then
            tab:Reflow()
        end
    end

    local function measuredHeight(fs, width)
        if width and width > 1 then
            fs:SetWidth(width)
        end
        local text = fs:GetText() or ""
        fs:SetText(text)
        local h = fs:GetStringHeight()
        if not h or h < 1 then
            h = minTextH
        end
        return math.ceil(h)
    end

    local function halfPast(hostH, textH)
        local past = math.ceil((textH - hostH) / 2)
        if past < 0 then
            return 0
        end
        return past
    end

    local function place(region, point, relative, relativePoint, x, y)
        region:ClearAllPoints()
        region:SetPoint(point, relative, relativePoint, x, y)
    end

    local card = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    })
    card:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    card:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad)

    local gridLabel = OneWoW_GUI:CreateFS(card, 16)
    gridLabel:SetJustifyH("LEFT")
    gridLabel:SetJustifyV("TOP")
    gridLabel:SetWordWrap(true)
    gridLabel:SetText(L["LABEL_GRID_OVERLAY"])
    OneWoW_GUI:BindThemeColor(gridLabel, "text", "TEXT_PRIMARY")

    local sizeLabel = OneWoW_GUI:CreateFS(card, 12)
    sizeLabel:SetJustifyH("LEFT")
    sizeLabel:SetJustifyV("BOTTOM")
    sizeLabel:SetWordWrap(true)
    sizeLabel:SetWidth(sliderW)
    sizeLabel:SetText(gridSizeText(defaultSize))
    OneWoW_GUI:BindThemeColor(sizeLabel, "text", "TEXT_PRIMARY")

    local opacityLabel = OneWoW_GUI:CreateFS(card, 12)
    opacityLabel:SetJustifyH("LEFT")
    opacityLabel:SetJustifyV("BOTTOM")
    opacityLabel:SetWordWrap(true)
    opacityLabel:SetWidth(sliderW)
    opacityLabel:SetText(opacityValueText(defaultOpacity))
    OneWoW_GUI:BindThemeColor(opacityLabel, "text", "TEXT_PRIMARY")

    local sizeContainer = OneWoW_GUI:CreateSlider(card, {
        minVal = 10,
        maxVal = 200,
        step = 10,
        currentVal = defaultSize,
        width = sliderW,
        fmt = "%.0f",
        onChange = function(value)
            sizeLabel:SetText(gridSizeText(value))
            tab.gridSize = value
            if tab.gridActive then
                ns.UI:UpdateGridOverlay()
            end
            reflowIfTaller(sizeLabel, "_sizeLabelH")
        end,
    })

    local opacityContainer = OneWoW_GUI:CreateSlider(card, {
        minVal = 0.1,
        maxVal = 1.0,
        step = 0.1,
        currentVal = defaultOpacity,
        width = sliderW,
        fmt = "%.1f",
        onChange = function(value)
            opacityLabel:SetText(opacityValueText(value))
            tab.gridOpacity = value
            if tab.gridActive then
                ns.UI:UpdateGridOverlay()
            end
            reflowIfTaller(opacityLabel, "_opacityLabelH")
        end,
    })
    -- The label is narrower than the track, so the second slider shares the track row.
    opacityContainer:SetPoint("TOPLEFT", sizeContainer, "TOPRIGHT", colGap, 0)

    local toggleBtn = OneWoW_GUI:CreateFitTextButton(card, {
        text = L["BTN_TOGGLE_GRID"],
        toggleable = true,
        onClick = function()
            ns.UI:ToggleGrid()
        end,
    })
    tab.toggleBtn = toggleBtn

    local centerBtn = OneWoW_GUI:CreateFitTextButton(card, {
        text = L["BTN_TOGGLE_CENTER"],
        toggleable = true,
        onClick = function()
            ns.UI:ToggleCenterLines()
        end,
    })
    tab.centerBtn = centerBtn

    tab.gridSize = defaultSize
    tab.gridOpacity = defaultOpacity
    tab.gridActive = false
    tab.centerActive = false

    function tab:Reflow()
        if self._reflowing then return end
        self._reflowing = true

        toggleBtn:SetFitText(toggleBtn.text:GetText() or "")
        centerBtn:SetFitText(centerBtn.text:GetText() or "")

        local tabW = card:GetWidth() or 0
        local titleH = measuredHeight(gridLabel, tabW - pad * 2)
        local sizeH = measuredHeight(sizeLabel, sliderW)
        local opacityH = measuredHeight(opacityLabel, sliderW)
        self._sizeLabelH = sizeH
        self._opacityLabelH = opacityH
        local labelH = math.max(sizeH, opacityH)

        local btnH = toggleBtn:GetHeight()
        local centerH = centerBtn:GetHeight()
        local containerH = sizeContainer:GetHeight()
        local sliderH = sizeContainer.slider:GetHeight()
        local captionH = math.max(
            measuredHeight(sizeContainer.slider.Low),
            measuredHeight(sizeContainer.slider.High),
            measuredHeight(opacityContainer.slider.Low),
            measuredHeight(opacityContainer.slider.High)
        )
        local valueH = math.max(
            measuredHeight(sizeContainer.valLabel),
            measuredHeight(opacityContainer.valLabel)
        )
        local toggleInk = measuredHeight(toggleBtn.text)
        local centerInk = measuredHeight(centerBtn.text)

        local valuePast = halfPast(sliderH, valueH)
        local labelGap = xs
        if valuePast > 0 then
            labelGap = valuePast + xs
        end

        local stackH = labelH + labelGap + containerH
        local titleTop = pad
        local controlsTop = titleTop + titleH + pad
        local stackInset = (stackH - btnH) / 2
        local togglePast = halfPast(btnH, toggleInk)
        if togglePast > stackInset then
            controlsTop = controlsTop + math.ceil(togglePast - stackInset)
        end

        local containerTop = controlsTop + labelH + labelGap
        local toggleTop = controlsTop + stackInset
        local captionBottom = sliderH + xs + captionH
        local captionPast = captionBottom - containerH
        if captionPast < 0 then
            captionPast = 0
        end
        -- Resting gap under the track. A larger font grows it from the captions.
        local below = pad * 3
        local centerPast = halfPast(centerH, centerInk)
        local need = math.ceil(captionPast) + xs + centerPast
        if need > below then
            below = need
        end
        local centerTop = containerTop + containerH + below
        local toggleInkBottom = toggleTop + btnH + togglePast
        if centerTop - centerPast < toggleInkBottom + xs then
            centerTop = toggleInkBottom + xs + centerPast
        end

        place(gridLabel, "TOPLEFT", card, "TOPLEFT", pad, -titleTop)
        place(sizeContainer, "TOPLEFT", card, "TOPLEFT", pad + toggleBtn:GetWidth() + colGap, -containerTop)
        place(sizeLabel, "BOTTOMLEFT", sizeContainer, "TOPLEFT", 0, labelGap)
        place(opacityLabel, "BOTTOMLEFT", opacityContainer, "TOPLEFT", 0, labelGap)
        place(toggleBtn, "TOPLEFT", card, "TOPLEFT", pad, -toggleTop)
        place(centerBtn, "TOPLEFT", card, "TOPLEFT", pad, -centerTop)

        self._reflowing = false
    end

    tab:HookScript("OnSizeChanged", function(myself)
        myself:Reflow()
    end)
    tab:HookScript("OnShow", function(myself)
        myself:Reflow()
    end)
    tab:Reflow()

    ns.LayoutToolsTab = tab
    return tab
end

function ns.UI:ToggleGrid()
    local tab = ns.LayoutToolsTab

    if not tab.gridActive then
        if not self.gridFrame then
            -- Full-screen layout host. No backdrop: the lines are the ruler marks.
            self.gridFrame = OneWoW_GUI:CreateLayoutFrame(UIParent)
            self.gridFrame:SetAllPoints()
            self.gridFrame:SetFrameStrata("BACKGROUND")
            self.gridFrame:EnableMouse(false)
            self.gridFrame.lines = {}
        end

        self:UpdateGridOverlay()
        self.gridFrame:Show()
        tab.gridActive = true
        tab.toggleBtn:SetActive(true)
        ns:Print(L["MSG_GRID_ENABLED"])
    else
        if self.gridFrame then
            for _, line in ipairs(self.gridFrame.lines) do
                line:Hide()
            end
            self.gridFrame:Hide()
        end
        tab.gridActive = false
        tab.toggleBtn:SetActive(false)
        ns:Print(L["MSG_GRID_DISABLED"])
    end
end

function ns.UI:UpdateGridOverlay()
    if not self.gridFrame then return end

    local tab = ns.LayoutToolsTab
    if not tab then return end

    for _, line in ipairs(self.gridFrame.lines) do
        line:Hide()
    end

    local width = GetScreenWidth()
    local height = GetScreenHeight()
    local gridSize = tab.gridSize or 50
    local opacity = tab.gridOpacity or 0.3
    local lineIndex = 1
    local host = self.gridFrame

    for x = 0, width, gridSize do
        if lineIndex > #self.gridFrame.lines then
            local line = host:CreateTexture(nil, "ARTWORK")
            line:SetColorTexture(1, 1, 1, opacity)
            tinsert(self.gridFrame.lines, line)
        end

        local line = self.gridFrame.lines[lineIndex]
        line:SetColorTexture(1, 1, 1, opacity)
        line:SetSize(1, height)
        line:ClearAllPoints()
        line:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", x, 0)
        line:Show()
        lineIndex = lineIndex + 1
    end

    for y = 0, height, gridSize do
        if lineIndex > #self.gridFrame.lines then
            local line = host:CreateTexture(nil, "ARTWORK")
            line:SetColorTexture(1, 1, 1, opacity)
            tinsert(self.gridFrame.lines, line)
        end

        local line = self.gridFrame.lines[lineIndex]
        line:SetColorTexture(1, 1, 1, opacity)
        line:SetSize(width, 1)
        line:ClearAllPoints()
        line:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, y)
        line:Show()
        lineIndex = lineIndex + 1
    end
end

function ns.UI:ToggleCenterLines()
    local tab = ns.LayoutToolsTab

    if not tab.centerActive then
        if not self.centerFrame then
            -- Full-screen layout host for the center cross. Same pixel space as the grid.
            self.centerFrame = OneWoW_GUI:CreateLayoutFrame(UIParent)
            self.centerFrame:SetAllPoints()
            self.centerFrame:SetFrameStrata("BACKGROUND")
            self.centerFrame:EnableMouse(false)

            self.centerV = self.centerFrame:CreateTexture(nil, "ARTWORK")
            self.centerV:SetSize(2, GetScreenHeight())
            self.centerV:SetPoint("CENTER", self.centerFrame, "CENTER", 0, 0)

            self.centerH = self.centerFrame:CreateTexture(nil, "ARTWORK")
            self.centerH:SetSize(GetScreenWidth(), 2)
            self.centerH:SetPoint("CENTER", self.centerFrame, "CENTER", 0, 0)

            local function paintCross(tex)
                local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
                tex:SetColorTexture(r, g, b, 0.5)
            end
            OneWoW_GUI:BindThemePainter(self.centerV, paintCross)
            OneWoW_GUI:BindThemePainter(self.centerH, paintCross)
        end

        self.centerFrame:Show()
        tab.centerActive = true
        tab.centerBtn:SetActive(true)
        ns:Print(L["MSG_CENTER_LINES_ENABLED"])
    else
        if self.centerFrame then
            self.centerFrame:Hide()
        end
        tab.centerActive = false
        tab.centerBtn:SetActive(false)
        ns:Print(L["MSG_CENTER_LINES_DISABLED"])
    end
end
