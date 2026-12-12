local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local GUI = OneWoW_GUI.Constants.GUI

function ns.UI:CreateFrameInspectorTab(parent)
    local DU = ns.Constants.DEVTOOL_UI
    local resizeCap = DU.MAIN_FRAME_RESIZE_CAP
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local searchH = GUI.SEARCH_HEIGHT

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local searchBox
    local function doSearch()
        local text = searchBox:GetSearchText()
        if not text or text == "" then return end
        local results = ns:SearchFramesByName(text)
        if #results == 0 then
            ns:Print((L["MSG_NO_FRAMES_MATCHING"]):format(text))
            return
        end
        ns.FrameInspector:InspectFrame(results[1])
        if #results > 1 then
            local firstName = results[1].GetName and results[1]:GetName() or L["LABEL_ANONYMOUS"]
            ns:Print((L["MSG_FOUND_FRAMES_FIRST"]):format(#results, firstName))
        end
    end

    local pickBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_PICK_FRAME"],
        height = searchH,
        onClick = function()
            if not ns.FramePicker then return end
            searchBox:SetText("")
            searchBox:RestorePlaceholder()
            ns.FramePicker:Start()
        end,
    })
    pickBtn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)

    searchBox = OneWoW_GUI:CreateEditBox(tab, {
        width = GUI.SEARCH_WIDTH,
        height = searchH,
        placeholderText = L["LABEL_FRAME_NAME"],
        onEnterPressed = function(myself)
            doSearch()
            myself:ClearFocus()
        end,
    })
    searchBox:SetPoint("LEFT", pickBtn, "RIGHT", pad, 0)

    local searchBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = SEARCH,
        height = searchH,
        onClick = doSearch,
    })
    searchBtn:SetPoint("LEFT", searchBox, "RIGHT", xs, 0)

    local leftWidth = DU.FRAME_INSPECTOR_LEFT_DEFAULT_WIDTH
    local leftMin = DU.FRAME_INSPECTOR_LEFT_MIN_WIDTH
    local rightMin = DU.FRAME_INSPECTOR_RIGHT_MIN_WIDTH
    local dividerW = DU.FRAME_INSPECTOR_DIVIDER_WIDTH
    local splitPadding = dividerW + pad

    local panelOpts = {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    }
    local leftPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
        width = leftWidth,
        height = 100,
    })
    leftPanel:ClearAllPoints()
    leftPanel:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -(pad + searchH + xs))
    leftPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
    leftPanel:SetWidth(leftWidth)

    local leftTitle = OneWoW_GUI:CreateFS(leftPanel, 12)
    leftTitle:SetJustifyH("LEFT")
    leftTitle:SetWordWrap(false)
    leftTitle:SetText(L["LABEL_FRAME_HIERARCHY"])
    OneWoW_GUI:BindThemeColor(leftTitle, "text", "TEXT_PRIMARY")

    local copyHierarchyBtn = OneWoW_GUI:CreateFitTextButton(leftPanel, {
        text = L["BTN_COPY_DETAILS"],
        onClick = function()
            if tab.frameTree then
                ns:CopyToClipboard(tab.frameTree:SerializeToText())
            end
        end,
    })

    local leftScroll, leftContent = OneWoW_GUI:CreateScrollFrame(leftPanel, {})
    leftScroll:ClearAllPoints()
    tab.frameTree = ns.FrameTree:Create(leftContent, leftScroll)

    local rightPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = panelOpts.backdrop,
        bgColor = panelOpts.bgColor,
        borderColor = panelOpts.borderColor,
        width = 100,
        height = 100,
    })

    local rightTitle = OneWoW_GUI:CreateFS(rightPanel, 12)
    rightTitle:SetJustifyH("LEFT")
    rightTitle:SetWordWrap(false)
    rightTitle:SetText(L["LABEL_FRAME_DETAILS"])
    OneWoW_GUI:BindThemeColor(rightTitle, "text", "TEXT_PRIMARY")

    local copyDetailsBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["BTN_COPY_DETAILS"],
        onClick = function()
            if tab.detailsText then
                ns:CopyToClipboard(tab.detailsText:GetText())
            end
        end,
    })

    local parentGoBtn = OneWoW_GUI:CreateButton(rightPanel, {
        text = L["FRAME_INSPECTOR_PARENT_PREFIX"] .. L["FRAME_INSPECTOR_PARENT_TARGET"],
        height = copyDetailsBtn:GetHeight(),
        onClick = function()
            if tab.currentParentRef then
                ns.FrameInspector:InspectFrame(tab.currentParentRef)
            end
        end,
    })
    parentGoBtn.text:SetWordWrap(false)
    parentGoBtn:Hide()
    tab.parentGoBtn = parentGoBtn

    local rightScroll, rightContent = OneWoW_GUI:CreateScrollFrame(rightPanel, {})
    rightScroll:ClearAllPoints()

    tab.detailsText = OneWoW_GUI:CreateFS(rightContent, 12)
    tab.detailsText:SetPoint("TOPLEFT", rightContent, "TOPLEFT", 0, 0)
    tab.detailsText:SetJustifyH("LEFT")
    tab.detailsText:SetJustifyV("TOP")
    tab.detailsText:SetWordWrap(true)
    tab.detailsText:SetText(L["LABEL_NO_FRAME"])
    OneWoW_GUI:BindThemeColor(tab.detailsText, "text", "TEXT_PRIMARY")

    tab.leftScroll = leftScroll
    tab.rightScroll = rightScroll
    tab.rightContent = rightContent

    local function headerHeight(title, button)
        local textH = title:GetStringHeight()
        if not textH or textH < 1 then textH = 14 end
        local buttonH = button:GetHeight() or 0
        return math.max(textH, buttonH) + pad * 2
    end

    local function placeHeader(title, button, mid)
        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", title:GetParent(), "TOPLEFT", pad, -pad)
        button:ClearAllPoints()
        button:SetPoint("TOPRIGHT", button:GetParent(), "TOPRIGHT", -pad, -pad)
        if mid then
            mid:ClearAllPoints()
            mid:SetPoint("TOPLEFT", title, "TOPRIGHT", xs, 0)
            mid:SetPoint("BOTTOMRIGHT", button, "BOTTOMLEFT", -xs, 0)
        end
    end

    local function refit(button)
        button:SetFitText(button.text:GetText() or "")
    end

    function tab:LayoutChrome()
        refit(pickBtn)
        refit(searchBtn)
        refit(copyHierarchyBtn)
        refit(copyDetailsBtn)
        placeHeader(leftTitle, copyHierarchyBtn)
        placeHeader(rightTitle, copyDetailsBtn, parentGoBtn)
        local leftH = headerHeight(leftTitle, copyHierarchyBtn)
        local rightH = headerHeight(rightTitle, copyDetailsBtn)
        local barW = GUI.SCROLLBAR_WIDTH
        leftScroll:ClearAllPoints()
        leftScroll:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", barW, -leftH)
        leftScroll:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", 0, pad)
        rightScroll:ClearAllPoints()
        rightScroll:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", barW, -rightH)
        rightScroll:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", 0, pad)
    end

    local function getNeededRightWidth()
        local dt = tab.detailsText
        if not dt then return rightMin end
        local textWidth = dt:GetUnboundedStringWidth()
        local needed = textWidth + pad * 4
        if needed > rightMin then return needed end
        return rightMin
    end

    OneWoW_GUI:CreateVerticalPaneResizer({
        parent = tab,
        leftPanel = leftPanel,
        rightPanel = rightPanel,
        dividerWidth = dividerW,
        leftMinWidth = leftMin,
        rightMinWidth = rightMin,
        splitPadding = splitPadding,
        bottomOuterInset = pad,
        rightOuterInset = pad,
        resizeCap = resizeCap,
        mainFrame = ns.UI.mainFrame,
        getMinRightWidth = getNeededRightWidth,
    })

    local function boolStr(v)
        if v == nil then return nil end
        return v and YES or NO
    end

    local function fmtNum(v)
        if v == nil then return nil end
        if type(v) == "string" then return v end
        return string.format("%.1f", v)
    end

    local function fmtMulti(vals)
        if not vals then return nil end
        local parts = {}
        for _, v in ipairs(vals) do
            if type(v) == "number" then
                tinsert(parts, string.format("%.2f", v))
            else
                tinsert(parts, tostring(v))
            end
        end
        return table.concat(parts, ", ")
    end

    local function addSection(lines, title, entries)
        local any = false
        for _, entry in ipairs(entries) do
            if entry[2] ~= nil then
                any = true
                break
            end
        end
        if not any then return end
        tinsert(lines, "")
        tinsert(lines, OneWoW_GUI:WrapThemeColor(title, "TEXT_ACCENT"))
        for _, entry in ipairs(entries) do
            if entry[2] ~= nil then
                tinsert(lines, "  " .. entry[1] .. ": " .. tostring(entry[2]))
            end
        end
    end

    local function put(lines, label, value)
        if value == nil or value == "" then return end
        tinsert(lines, "  " .. label .. ": " .. tostring(value))
    end

    function tab:MeasureDetails(grow)
        if self._measuring then return end
        local dt = self.detailsText
        local content = self.rightContent
        if not dt or not content then return end
        local width = content:GetWidth()
        if not width or width < 2 then return end
        self._measuring = true
        local text = dt:GetText() or ""
        dt:SetWidth(math.max(1, width - GUI.SCROLLBAR_WIDTH))
        dt:SetText(text)
        local height = dt:GetStringHeight() or 0
        local viewH = self.rightScroll and self.rightScroll:GetHeight() or 0
        content:SetHeight(math.max(height + xs * 2, viewH))
        self._measuring = false
        if not grow then return end

        local mainFrame = ns.UI.mainFrame
        if not mainFrame then return end
        local neededRightWidth = getNeededRightWidth()
        local currentLeftWidth = leftPanel:GetWidth()
        local neededTabWidth = currentLeftWidth + splitPadding + neededRightWidth
        local tabWidth = tab:GetWidth()
        if neededTabWidth > tabWidth then
            local extraNeeded = neededTabWidth - tabWidth
            local currentMainW = mainFrame:GetWidth()
            local screenMax = math.floor(GetScreenWidth() * resizeCap)
            local newMainW = math.min(currentMainW + extraNeeded, screenMax)
            if newMainW > currentMainW then
                mainFrame:SetWidth(newMainW)
            end
        end
    end

    function tab:PaintDetails(info)
        if info.parent then
            self.currentParentRef = info.parent
            self.parentGoBtn:SetText(L["FRAME_INSPECTOR_PARENT_PREFIX"] .. (info.parentName or L["FRAME_INSPECTOR_PARENT_TARGET"]))
            self.parentGoBtn:Show()
        else
            self.currentParentRef = nil
            self.parentGoBtn:Hide()
        end

        local lines = {}
        local accent = function(text)
            return OneWoW_GUI:WrapThemeColor(text, "TEXT_ACCENT")
        end

        tinsert(lines, accent(L["FI_IDENTITY"]))
        tinsert(lines, "  " .. NAME .. ": " .. (info.name or L["LABEL_ANONYMOUS"]))
        tinsert(lines, "  " .. TYPE .. ": " .. (info.type or UNKNOWN))
        if info.parentName then
            tinsert(lines, "  " .. L["FRAME_INSPECTOR_PARENT_TARGET"] .. ": " .. info.parentName)
        end
        if info.debugName and info.debugName ~= info.name then
            tinsert(lines, "  " .. L["FI_DEBUG_NAME"] .. ": " .. info.debugName)
        end
        if info.ID and info.ID ~= 0 then
            tinsert(lines, "  " .. ID .. ": " .. info.ID)
        end
        if info.parentKey then
            tinsert(lines, "  " .. L["FI_PARENT_KEY"] .. ": " .. info.parentKey)
        end

        if info.protected ~= nil then
            addSection(lines, L["FI_STATE"], {
                { L["FI_PROTECTED"], boolStr(info.protected) },
                { L["FI_FORBIDDEN"], boolStr(info.forbidden) },
            })
        end

        addSection(lines, L["FI_GEOMETRY"], {
            { L["FI_SIZE"], (info.width and info.height) and string.format("%.1f x %.1f", info.width, info.height) or nil },
            { L["FI_LEFT"], fmtNum(info.left) },
            { L["FI_TOP"], fmtNum(info.top) },
            { L["FI_RIGHT"], fmtNum(info.right) },
            { L["FI_BOTTOM"], fmtNum(info.bottom) },
            { L["FI_SCALE"], fmtNum(info.scale) },
            { L["FI_EFFECTIVE_SCALE"], fmtNum(info.effectiveScale) },
            { L["FI_BOUNDS"], fmtMulti(info.boundsRect) },
        })

        if info.screenPos then
            local sp = info.screenPos
            local spEntries = {
                { L["FI_LEFT"], fmtNum(sp.left) },
                { L["FI_RIGHT"], fmtNum(sp.right) },
                { L["FI_BOTTOM"], fmtNum(sp.bottom) },
                { L["FI_TOP"], fmtNum(sp.top) },
                { L["FI_CENTER"], string.format("%.1f, %.1f", sp.centerX, sp.centerY) },
            }
            if info.relativeToParent then
                local rp = info.relativeToParent
                tinsert(spEntries, { L["FI_FROM_LEFT"], fmtNum(rp.fromLeft) })
                tinsert(spEntries, { L["FI_FROM_RIGHT"], fmtNum(rp.fromRight) })
                tinsert(spEntries, { L["FI_FROM_BOTTOM"], fmtNum(rp.fromBottom) })
                tinsert(spEntries, { L["FI_FROM_TOP"], fmtNum(rp.fromTop) })
                tinsert(spEntries, { L["FI_FROM_CENTER"], string.format("%.1f, %.1f", rp.fromCenterX, rp.fromCenterY) })
            end
            addSection(lines, L["FI_SCREEN"], spEntries)
        end

        addSection(lines, L["FI_STRATA"], {
            { L["FI_STRATA_NAME"], info.strata },
            { LEVEL, info.level },
            { L["FI_ALPHA"], fmtNum(info.alpha) },
            { L["FI_EFFECTIVE_ALPHA"], fmtNum(info.effectiveAlpha) },
            { L["FI_SHOWN"], boolStr(info.shown) },
            { L["FI_VISIBLE"], boolStr(info.isVisible) },
            { L["FI_MOUSE"], boolStr(info.mouse) },
            { L["FI_KEYBOARD"], boolStr(info.keyboard) },
            { L["FI_FIXED_LEVEL"], boolStr(info.fixedLevel) },
            { L["FI_FIXED_STRATA"], boolStr(info.fixedStrata) },
            { L["FI_TOP_LEVEL"], boolStr(info.toplevel) },
            { L["FI_PARENT_LEVEL"], boolStr(info.usingParentLevel) },
            { L["FI_RAISED_LEVEL"], info.raisedLevel },
            { L["FI_HIGHEST_LEVEL"], info.highestLevel },
        })

        addSection(lines, L["FI_LAYOUT"], {
            { L["FI_CHILDREN"], info.numChildren },
            { L["FI_REGIONS"], info.numRegions },
            { L["FI_CLIPS_CHILDREN"], boolStr(info.clipsChildren) },
            { L["FI_IGNORE_CHILD_BOUNDS"], boolStr(info.ignoreChildrenBounds) },
            { L["FI_CLAMPED"], boolStr(info.clampedToScreen) },
            { L["FI_CLAMP_INSETS"], fmtMulti(info.clampInsets) },
            { L["FI_HIT_INSETS"], fmtMulti(info.hitRectInsets) },
        })

        addSection(lines, L["FI_BEHAVIOR"], {
            { L["FI_MOVABLE"], boolStr(info.movable) },
            { L["FI_RESIZABLE"], boolStr(info.resizable) },
            { L["FI_RESIZE_BOUNDS"], fmtMulti(info.resizeBounds) },
            { L["FI_USER_PLACED"], boolStr(info.userPlaced) },
            { L["FI_DONT_SAVE"], boolStr(info.dontSavePosition) },
            { L["FI_PROPAGATE_KEYS"], boolStr(info.propagateKeyboard) },
            { L["FI_HYPERLINKS"], boolStr(info.hyperlinksEnabled) },
            { L["FI_HYPERLINK_PROPAGATE"], boolStr(info.hyperlinkPropagate) },
            { L["FI_CAN_CHANGE_ATTRIBUTE"], boolStr(info.canChangeAttribute) },
        })

        addSection(lines, L["FI_RENDER"], {
            { L["FI_FLATTENS"], boolStr(info.flattensRenderLayers) },
            { L["FI_EFFECTIVELY_FLATTENS"], boolStr(info.effectivelyFlattens) },
            { L["FI_FRAME_BUFFER"], boolStr(info.isFrameBuffer) },
            { L["FI_ALPHA_GRADIENT"], boolStr(info.hasAlphaGradient) },
        })

        addSection(lines, L["FI_INPUT"], {
            { L["FI_GAMEPAD_BUTTON"], boolStr(info.gamePadButton) },
            { L["FI_GAMEPAD_STICK"], boolStr(info.gamePadStick) },
        })

        if info.points and #info.points > 0 then
            tinsert(lines, "")
            tinsert(lines, accent(L["FI_ANCHORS"]))
            for i, pt in ipairs(info.points) do
                local x = type(pt.x) == "number" and string.format("%.1f", pt.x) or tostring(pt.x or 0)
                local y = type(pt.y) == "number" and string.format("%.1f", pt.y) or tostring(pt.y or 0)
                tinsert(lines, "  " .. (L["FI_POINT"]):format(i, pt.relativeTo or NONE, pt.relativePoint or "", x, y))
            end
        end

        if info.registeredEvents then
            tinsert(lines, "")
            tinsert(lines, accent(L["FI_EVENTS"]))
            if #info.registeredEvents > 0 then
                for _, event in ipairs(info.registeredEvents) do
                    tinsert(lines, "  " .. event)
                end
            else
                tinsert(lines, "  " .. (L["FI_EVENTS_NONE"]):format(#ns.Constants.COMMON_EVENTS))
            end
        end

        if info.scripts then
            tinsert(lines, "")
            tinsert(lines, accent(L["FI_SCRIPTS"]))
            if #info.scripts > 0 then
                for _, scriptName in ipairs(info.scripts) do
                    tinsert(lines, "  " .. scriptName .. ": " .. L["FI_HANDLER"])
                end
            else
                tinsert(lines, "  " .. L["FI_SCRIPTS_NONE"])
            end
        end

        addSection(lines, L["FI_REGION"], {
            { L["FI_IGNORE_PARENT_ALPHA"], boolStr(info.ignoreParentAlpha) },
            { L["FI_IGNORE_PARENT_SCALE"], boolStr(info.ignoreParentScale) },
            { L["FI_OBJECT_LOADED"], boolStr(info.objectLoaded) },
        })

        addSection(lines, L["FI_DEBUG"], {
            { L["FI_SOURCE"], info.sourceLocation },
            { L["FI_SECRET_VALUES"], boolStr(info.hasSecretValues) },
            { L["FI_SECRET_ASPECT"], boolStr(info.hasAnySecretAspect) },
        })

        local ts = info.typeSpecific
        if ts then
            local tsType = ts._type
            tinsert(lines, "")
            local heading = tsType and (L["FI_TYPE_PROPERTIES"]):format(tsType) or L["FI_TYPE_SPECIFIC"]
            tinsert(lines, accent(heading))

            if tsType == "Texture" or tsType == "MaskTexture" then
                put(lines, L["FI_ATLAS"], ts.atlas)
                put(lines, L["FI_TEXTURE"], ts.texture)
                put(lines, L["FI_FILE_ID"], ts.textureFileID)
                put(lines, L["FI_BLEND_MODE"], ts.blendMode)
                put(lines, L["FI_TEX_COORD"], fmtMulti(ts.texCoord))
                if ts.drawLayer then
                    local layer = tostring(ts.drawLayer)
                    if ts.drawSublevel then
                        layer = layer .. " (" .. ts.drawSublevel .. ")"
                    end
                    put(lines, L["FI_DRAW_LAYER"], layer)
                end
                put(lines, L["FI_VERTEX_COLOR"], fmtMulti(ts.vertexColor))
                put(lines, L["FI_DESATURATION"], fmtNum(ts.desaturation))
                put(lines, L["FI_ROTATION"], fmtNum(ts.rotation))
                if ts.horizTile ~= nil then put(lines, L["FI_HORIZ_TILE"], boolStr(ts.horizTile)) end
                if ts.vertTile ~= nil then put(lines, L["FI_VERT_TILE"], boolStr(ts.vertTile)) end
            elseif tsType == "FontString" then
                put(lines, L["FI_TEXT"], ts.text)
                put(lines, L["FI_FONT"], fmtMulti(ts.font))
                put(lines, L["FI_JUSTIFY_H"], ts.justifyH)
                put(lines, L["FI_JUSTIFY_V"], ts.justifyV)
                put(lines, L["FI_SPACING"], fmtNum(ts.spacing))
                put(lines, L["FI_STRING_WIDTH"], fmtNum(ts.stringWidth))
                put(lines, L["FI_STRING_HEIGHT"], fmtNum(ts.stringHeight))
                put(lines, L["FI_NUM_LINES"], ts.numLines)
                if ts.isTruncated ~= nil then put(lines, L["FI_TRUNCATED"], boolStr(ts.isTruncated)) end
            elseif tsType == "Line" then
                put(lines, L["FI_START_POINT"], fmtMulti(ts.startPoint))
                put(lines, L["FI_END_POINT"], fmtMulti(ts.endPoint))
                put(lines, L["FI_THICKNESS"], fmtNum(ts.thickness))
            elseif tsType == "Button" or tsType == "CheckButton" then
                put(lines, L["FI_BUTTON_STATE"], ts.buttonState)
                put(lines, L["FI_TEXT"], ts.buttonText)
                if ts.enabled ~= nil then put(lines, L["FEATURE_ENABLED"], boolStr(ts.enabled)) end
            elseif tsType == "EditBox" then
                put(lines, L["FI_TEXT"], ts.text)
                put(lines, L["FI_CURSOR"], ts.cursorPosition)
                put(lines, L["FI_NUM_LETTERS"], ts.numLetters)
                put(lines, L["FI_MAX_LETTERS"], ts.maxLetters)
                if ts.isMultiLine ~= nil then put(lines, L["FI_MULTILINE"], boolStr(ts.isMultiLine)) end
                if ts.isAutoFocus ~= nil then put(lines, L["FI_AUTO_FOCUS"], boolStr(ts.isAutoFocus)) end
                if ts.isNumeric ~= nil then put(lines, L["FI_NUMERIC"], boolStr(ts.isNumeric)) end
            elseif tsType == "ScrollFrame" then
                put(lines, L["FI_H_SCROLL"], fmtNum(ts.horizontalScroll))
                put(lines, L["FI_V_SCROLL"], fmtNum(ts.verticalScroll))
            elseif tsType == "Slider" then
                put(lines, L["FI_MIN_MAX"], fmtMulti(ts.minMax))
                put(lines, L["FI_VALUE"], fmtNum(ts.value))
                put(lines, L["FI_VALUE_STEP"], fmtNum(ts.valueStep))
                if ts.obeyStep ~= nil then put(lines, L["FI_OBEY_STEP"], boolStr(ts.obeyStep)) end
            elseif tsType == "StatusBar" then
                put(lines, L["FI_MIN_MAX"], fmtMulti(ts.minMax))
                put(lines, L["FI_VALUE"], fmtNum(ts.value))
                put(lines, COLOR, fmtMulti(ts.statusBarColor))
            elseif tsType == "Cooldown" then
                put(lines, L["FI_COOLDOWN"], fmtMulti(ts.cooldownTimes))
                put(lines, L["FI_DURATION"], fmtNum(ts.cooldownDuration))
            elseif tsType == "ColorSelect" then
                put(lines, L["FI_RGB"], fmtMulti(ts.colorRGB))
                put(lines, L["FI_HSV"], fmtMulti(ts.colorHSV))
            elseif tsType == "Model" or tsType == "PlayerModel" or tsType == "DressUpModel" or tsType == "CinematicModel" then
                put(lines, L["FI_FACING"], fmtNum(ts.facing))
                put(lines, L["FI_POSITION"], fmtMulti(ts.position))
                put(lines, L["FI_MODEL_SCALE"], fmtNum(ts.modelScale))
            end
        end

        self.detailsText:SetText(table.concat(lines, "\n"))
        self:LayoutChrome()
        self:MeasureDetails(true)
    end

    function tab:UpdateFrameDetails(_, info)
        if not info then return end
        self._lastInfo = info
        self:PaintDetails(info)
    end

    function tab:Reflow()
        if self._reflowing then return end
        self._reflowing = true
        self:LayoutChrome()
        if self.frameTree then
            self.frameTree:Render()
        end
        self:MeasureDetails(true)
        self._reflowing = false
    end

    OneWoW_GUI:BindThemePainter(tab.detailsText, function()
        if tab._lastInfo then
            tab:PaintDetails(tab._lastInfo)
        end
    end)

    rightContent:HookScript("OnSizeChanged", function()
        if tab._reflowing or tab._measuring then return end
        tab:MeasureDetails(false)
    end)
    tab:HookScript("OnSizeChanged", function()
        if tab._reflowing or tab._measuring then return end
        tab._reflowing = true
        tab:LayoutChrome()
        tab:MeasureDetails(false)
        tab._reflowing = false
    end)

    tab:LayoutChrome()
    ns.FrameInspectorTab = tab
    return tab
end
