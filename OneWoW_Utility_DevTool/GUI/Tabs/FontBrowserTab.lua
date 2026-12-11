local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local L = ns.L

local format = format
local floor = math.floor
local ceil = math.ceil
local max = math.max
local tinsert = tinsert
local pcall = pcall
local tonumber = tonumber
local tostring = tostring

local FB

local GUI = OneWoW_GUI.Constants.GUI
local BOOKMARK_ICON_PATH = OneWoW_GUI.Constants.MEDIA_BASE .. "icon-fav.png"

local function devUI()
    return ns.Constants.DEVTOOL_UI
end

local function themeWrap(key, text)
    local r, g, b = OneWoW_GUI:GetThemeColor(key)
    return format("|cff%02x%02x%02x%s|r", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5), text)
end

local function getEffectivePreviewBg()
    local dbColor = ns.db.global.fontBrowserPreviewBg
    if type(dbColor) == "table" and type(dbColor[1]) == "number" and type(dbColor[2]) == "number" and type(dbColor[3]) == "number" then
        return dbColor[1], dbColor[2], dbColor[3], (dbColor[4] or 1)
    end
    local prevBg = devUI().FONT_BROWSER_PREVIEW_BG
    if prevBg and type(prevBg[1]) == "number" then
        return prevBg[1], prevBg[2], prevBg[3], prevBg[4] or 1
    end
    return OneWoW_GUI:GetThemeColor("BG_TERTIARY")
end

local SAMPLE_TEXT_DEFAULT = "The quick brown fox jumps over the lazy dog\nABCDEFGHIJKLMNOPQRSTUVWXYZ\n0123456789 !@#$%^&*()"

local function scheduleFilterRefresh(tab)
    if tab._filterTicker then
        tab._filterTicker:Cancel()
        tab._filterTicker = nil
    end
    tab._filterTicker = C_Timer.NewTimer(0.12, function()
        tab._filterTicker = nil
        if not tab.searchBox then return end
        FB:SetFilterText(tab.searchBox:GetSearchText())
        ns.UI.FontTab_RefreshList(tab)
    end)
end

-- Virtualized list: position rows based on scroll offset
local function ensureListRowBookmarkIcon(btn)
    if btn._fontBookmarkIcon then return end
    local tex = btn:CreateTexture(nil, "OVERLAY")
    tex:SetTexCoord(0, 1, 0, 1)
    btn._fontBookmarkIcon = tex
end

local function placeBookmarkIcon(btn, rowH)
    local tex = btn._fontBookmarkIcon
    if not tex then return end
    local DU = devUI()
    local sz = DU.FONT_BROWSER_BOOKMARK_ICON_SIZE
    local rightPad = DU.FONT_BROWSER_BOOKMARK_ICON_RIGHT_PAD
    local topInset = -floor((rowH - sz) / 2 + 0.5)
    tex:ClearAllPoints()
    tex:SetSize(sz, sz)
    tex:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -rightPad, topInset)
end

local function styleListButtonText(btn)
    local fs = btn:GetFontString()
    if not fs then return end
    local DU = devUI()
    local gap = DU.FONT_BROWSER_BOOKMARK_ICON_TEXT_GAP
    local rightPad = DU.FONT_BROWSER_BOOKMARK_ICON_RIGHT_PAD
    local xs = OneWoW_GUI:GetSpacing("XS")
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("MIDDLE")
    fs:SetWordWrap(false)
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", btn, "LEFT", xs, 0)
    if btn._fontBookmarkIcon and btn._fontBookmarkIcon:IsShown() then
        fs:SetPoint("RIGHT", btn._fontBookmarkIcon, "LEFT", -gap, 0)
    else
        fs:SetPoint("RIGHT", btn, "RIGHT", -rightPad, 0)
    end
end

function ns.UI.FontTab_RefreshList(tab)
    if not tab or not tab.virtualizedList then return end
    tab.virtualizedList.Refresh()
end

local function refreshWidgetSizeDropdownLabel(tab)
    local dd = tab.widgetSizeDropdown
    if not dd or not dd._text then return end
    local v = tab.widgetPresetActiveValue or "none"
    dd._activeValue = v
    if v == "none" then
        dd:SetText(L["FONT_WIDGET_SIZE_NONE"])
    else
        local n = tonumber(v)
        local label = (n ~= nil) and L["FONT_WIDGET_SIZE_" .. tostring(n)] or tostring(v)
        dd:SetText(label)
    end
end

local function applyFontSelection(tab, idx)
    local name = FB:GetFilteredEntry(idx)
    if not name then return end

    tab.selectedFontName = name
    tab.selectedListIndex = idx
    tab.overrides = {}
    tab.widgetPresetActiveValue = "none"

    if tab.nameText then tab.nameText:SetText(name) end

    ns.UI.FontTab_UpdatePreview(tab)
    ns.UI.FontTab_UpdateDetails(tab)
    ns.UI.FontTab_UpdateCopyButtons(tab)
    ns.UI.FontTab_UpdateWorkspaceFromFont(tab)
    refreshWidgetSizeDropdownLabel(tab)
end

local function buildFlagsString(outline, thickOutline, monochrome)
    local parts = {}
    if thickOutline then
        tinsert(parts, "THICKOUTLINE")
    elseif outline then
        tinsert(parts, "OUTLINE")
    end
    if monochrome then
        tinsert(parts, "MONOCHROME")
    end
    return table.concat(parts, ", ")
end

local function parseFlagsString(flags)
    flags = (flags or ""):upper()
    return {
        outline = flags:find("OUTLINE", 1, true) and not flags:find("THICKOUTLINE", 1, true),
        thickOutline = flags:find("THICKOUTLINE", 1, true) ~= nil,
        monochrome = flags:find("MONOCHROME", 1, true) ~= nil,
    }
end

local function getEffectiveOverrides(tab)
    local ov = tab.overrides or {}
    local result = {}
    local name = tab.selectedFontName
    if not name then return result end

    local info = FB:GetFontInfo(name)
    if not info then return result end

    if ov.height and ov.height ~= info.height then
        result.height = ov.height
        result.path = info.path
    end
    if ov.flags and ov.flags ~= (info.flags or "") then
        result.flags = ov.flags
        result.path = result.path or info.path
    end
    if ov.textColor then result.textColor = ov.textColor end
    if ov.shadowColor then result.shadowColor = ov.shadowColor end
    if ov.shadowOffset then result.shadowOffset = ov.shadowOffset end
    if ov.justifyH then result.justifyH = ov.justifyH end
    if ov.justifyV then result.justifyV = ov.justifyV end
    if ov.spacing then result.spacing = ov.spacing end
    if ov.alpha then result.alpha = ov.alpha end

    return result
end

-- After SetFontObject, optional SetFont(path,h,flags) replaces rasterization but clears template-derived
-- text/shadow colors on FontStrings. Re-apply properties from GetFontInfo unless the workspace overrides them.
-- Justify is NOT handled here — it is applied in FontTab_UpdatePreview using values captured from the FontString.
local function applyFontStringVisualState(fs, info, ov)
    if not fs then return end
    ov = ov or {}
    info = info or {}

    local tc = ov.textColor or info.textColor
    if tc then
        pcall(fs.SetTextColor, fs, tc.r or 1, tc.g or 1, tc.b or 1, tc.a or 1)
    end

    local sc = ov.shadowColor or info.shadowColor
    if sc then
        pcall(fs.SetShadowColor, fs, sc.r or 0, sc.g or 0, sc.b or 0, sc.a or 1)
    end

    local so = ov.shadowOffset or info.shadowOffset
    if so then
        pcall(fs.SetShadowOffset, fs, so.x or 0, so.y or 0)
    end

    local sp
    if ov.spacing ~= nil then
        sp = ov.spacing
    else
        sp = info.spacing
    end
    if sp ~= nil then pcall(fs.SetSpacing, fs, sp) end

    local al
    if ov.alpha ~= nil then
        al = ov.alpha
    else
        al = info.alpha
    end
    if al ~= nil then pcall(fs.SetAlpha, fs, al) end

    if info.indentedWordWrap ~= nil and fs.SetIndentedWordWrap then
        pcall(fs.SetIndentedWordWrap, fs, info.indentedWordWrap)
    end
end

-- Sample strings show the selected font object. A new string is made when the suite
-- face changes (ApplyFontToFrame overwrites the sample) or a direct SetFont is cleared.
local function recreateFontString(tab, key, fresh)
    local fs = tab[key]
    if fs and not fresh then return fs end
    if fs then fs:Hide() end
    fs = tab.previewClip:CreateFontString(nil, "ARTWORK")
    fs:SetWordWrap(true)
    tab[key] = fs
    return fs
end

function ns.UI.FontTab_UpdatePreview(tab)
    if not tab.selectedFontName then
        if tab.previewFS then tab.previewFS:Hide() end
        if tab.previewPrompt then tab.previewPrompt:Show() end
        if tab.templateFS then tab.templateFS:Hide() end
        if tab.templateLabel then tab.templateLabel:Hide() end
        if tab.previewLabel then tab.previewLabel:Hide() end
        ns.UI.FontTab_LayoutPreview(tab)
        return
    end

    if tab.previewPrompt then tab.previewPrompt:Hide() end

    local fontObj = _G[tab.selectedFontName]
    if not fontObj then return end

    local sampleText = tab.sampleText or SAMPLE_TEXT_DEFAULT
    local ov = tab.overrides or {}
    local info = FB:GetFontInfo(tab.selectedFontName)

    local forced = (ov.height or ov.flags) and true or false
    local stamp = tostring(OneWoW_GUI:GetFont() or "") .. "|" .. tostring(OneWoW_GUI:GetFontSizeOffset() or 0)
    local fresh = stamp ~= tab._previewStamp or ((not forced) and tab._previewForcedFont)
    tab._previewStamp = stamp
    tab._previewForcedFont = forced
    local fs = recreateFontString(tab, "previewFS", fresh)
    fs:SetFontObject(fontObj)

    if ov.height or ov.flags then
        local path = (info and info.path) or "Fonts\\FRIZQT__.TTF"
        local h = ov.height or (info and info.height) or 12
        local f = ov.flags or (info and info.flags) or ""
        pcall(fs.SetFont, fs, path, h, f)
    end

    fs:SetText(sampleText)
    applyFontStringVisualState(fs, info, ov)
    if ov.justifyH then fs:SetJustifyH(ov.justifyH) end
    if ov.justifyV then fs:SetJustifyV(ov.justifyV) end
    fs:Show()

    if tab.compareMode then
        local tfs = recreateFontString(tab, "templateFS", fresh)
        tfs:SetFontObject(fontObj)
        tfs:SetText(sampleText)
        applyFontStringVisualState(tfs, info, nil)
        tfs:Show()
        if tab.templateLabel then tab.templateLabel:Show() end
        if tab.previewLabel then tab.previewLabel:Show() end
    else
        if tab.templateFS then tab.templateFS:Hide() end
        if tab.templateLabel then tab.templateLabel:Hide() end
        if tab.previewLabel then tab.previewLabel:Hide() end
    end

    ns.UI.FontTab_LayoutPreview(tab)
end

local function commitInfoText(tab, text)
    local content = tab.infoScroll:GetScrollChild()
    local w = content:GetWidth()
    if not w or w < 1 then
        w = tab.infoScroll:GetWidth()
    end
    if not w or w < 1 then w = 1 end
    local pad = OneWoW_GUI:GetSpacing("SM")
    tab.infoText:SetWidth(max(1, w - GUI.SCROLLBAR_WIDTH))
    tab.infoText:SetText(text)
    local h = tab.infoText:GetStringHeight()
    if not h or h < 1 then h = pad end
    content:SetHeight(max(h + pad * 2, tab.infoScroll:GetHeight()))
end

function ns.UI.FontTab_UpdateDetails(tab)
    if not tab.infoText or tab._measuring then return end
    tab._measuring = true

    local lines = {}
    local name = tab.selectedFontName

    if not name then
        commitInfoText(tab, L["FONT_MSG_SELECT_FONT"])
        tab._measuring = false
        return
    end

    local info = FB:GetFontInfo(name)

    tinsert(lines, themeWrap("TEXT_WARNING", L["SUMMARY"]))
    tinsert(lines, (L["FONT_LABEL_FONT_NAME"]) .. " " .. name)
    if info then
        tinsert(lines, (L["FILE"]) .. " " .. (info.path or "?"))
        tinsert(lines, (L["LABEL_HEIGHT"]) .. " " .. tostring(info.height or "?"))
        tinsert(lines, (L["FONT_LABEL_FLAGS"]) .. " " .. (info.flags ~= "" and info.flags or (NONE)))
    end

    -- Inheritance chain
    local chain = FB:GetInheritanceChain(name)
    if #chain > 0 then
        tinsert(lines, "")
        tinsert(lines, themeWrap("TEXT_WARNING", L["FONT_SECTION_INHERITANCE"]))
        tinsert(lines, name .. " -> " .. table.concat(chain, " -> "))
    end

    -- Colors & Shadow
    if info then
        tinsert(lines, "")
        tinsert(lines, themeWrap("TEXT_WARNING", L["FONT_SECTION_COLORS"]))
        if info.textColor then
            tinsert(lines, (L["FONT_LABEL_TEXT_COLOR"]) .. " " .. FB:FormatRGBA(info.textColor))
        end
        if info.shadowColor then
            tinsert(lines, (L["FONT_LABEL_SHADOW_COLOR"]) .. " " .. FB:FormatRGBA(info.shadowColor))
        end
        if info.shadowOffset then
            tinsert(lines, (L["FONT_LABEL_SHADOW_OFFSET"]) .. " " .. format("%.1f, %.1f", info.shadowOffset.x or 0, info.shadowOffset.y or 0))
        end

        -- Layout
        tinsert(lines, "")
        tinsert(lines, themeWrap("TEXT_WARNING", L["FONT_SECTION_LAYOUT"]))
        tinsert(lines, (L["FONT_LABEL_JUSTIFY_H"]) .. " " .. (info.justifyH or "?"))
        tinsert(lines, (L["FONT_LABEL_JUSTIFY_V"]) .. " " .. (info.justifyV or "?"))
        if info.spacing and info.spacing ~= 0 then
            tinsert(lines, (L["FONT_LABEL_SPACING"]) .. " " .. tostring(info.spacing))
        end
        if info.alpha and info.alpha < 1 then
            tinsert(lines, (L["FONT_LABEL_ALPHA"]) .. " " .. format("%.2f", info.alpha))
        end
    end

    -- Active overrides
    local ov = getEffectiveOverrides(tab)
    local hasOv = false
    for _ in pairs(ov) do hasOv = true; break end
    if hasOv then
        tinsert(lines, "")
        tinsert(lines, themeWrap("TEXT_WARNING", L["FONT_SECTION_OVERRIDES"]))
        if ov.height then tinsert(lines, "  height = " .. tostring(ov.height)) end
        if ov.flags then tinsert(lines, "  flags = " .. ov.flags) end
        if ov.textColor then tinsert(lines, "  textColor = " .. FB:FormatRGBA(ov.textColor)) end
        if ov.shadowColor then tinsert(lines, "  shadowColor = " .. FB:FormatRGBA(ov.shadowColor)) end
        if ov.shadowOffset then tinsert(lines, "  shadowOffset = " .. format("%.1f, %.1f", ov.shadowOffset.x, ov.shadowOffset.y)) end
        if ov.justifyH then tinsert(lines, '  justifyH = "' .. ov.justifyH .. '"') end
        if ov.justifyV then tinsert(lines, '  justifyV = "' .. ov.justifyV .. '"') end
        if ov.spacing then tinsert(lines, "  spacing = " .. tostring(ov.spacing)) end
        if ov.alpha then tinsert(lines, "  alpha = " .. format("%.2f", ov.alpha)) end
    end

    -- Bookmark status
    if FB:IsBookmarked(name) then
        tinsert(lines, "")
        tinsert(lines, themeWrap("TEXT_FEATURES_ENABLED", L["LABEL_BOOKMARKED"]))
    end

    commitInfoText(tab, table.concat(lines, "\n"))
    tab._measuring = false
end

local function setCopyButtonEnabled(btn, enabled)
    if not btn then return end
    if enabled then
        btn:Enable()
    else
        btn:Disable()
    end
end

local function setBarActive(btn, active)
    if not btn then return end
    btn:Enable()
    btn:SetActive(active and true or false)
end

function ns.UI.FontTab_UpdateCopyButtons(tab)
    local hasSel = tab.selectedFontName ~= nil
    setCopyButtonEnabled(tab.copyNameBtn, hasSel)
    setCopyButtonEnabled(tab.copySetFontBtn, hasSel)
    setCopyButtonEnabled(tab.copySnippetBtn, hasSel)
    setCopyButtonEnabled(tab.copyCreateFontBtn, hasSel)
end

local function refreshToolbarState(tab)
    if tab.favsBtn then
        setBarActive(tab.favsBtn, FB.favoritesOnly)
    end
    if tab.bookmarkBtn then
        local bookmarked = tab.selectedFontName and FB:IsBookmarked(tab.selectedFontName)
        if tab.bookmarkBtn.SetFitText then
            tab.bookmarkBtn:SetFitText(bookmarked and (L["BTN_REMOVE_BOOKMARK"]) or (L["BTN_BOOKMARK"]))
        end
        setBarActive(tab.bookmarkBtn, bookmarked and true or false)
    end
    if tab.compareBtn then
        setBarActive(tab.compareBtn, tab.compareMode or false)
    end
end

function ns.UI.FontTab_UpdateWorkspaceFromFont(tab)
    if not tab.selectedFontName then return end
    local info = FB:GetFontInfo(tab.selectedFontName)
    if not info then return end

    if tab.sizeEdit then tab.sizeEdit:SetText(tostring(floor((info.height or 12) + 0.5))) end

    local flags = parseFlagsString(info.flags)
    if tab.outlineBtn then
        setBarActive(tab.outlineBtn, flags.outline)
    end
    if tab.thickBtn then
        setBarActive(tab.thickBtn, flags.thickOutline)
    end
    if tab.monoBtn then
        setBarActive(tab.monoBtn, flags.monochrome)
    end

    if info.textColor and tab.textREdit then
        tab.textREdit:SetText(format("%.2f", info.textColor.r or 1))
        tab.textGEdit:SetText(format("%.2f", info.textColor.g or 1))
        tab.textBEdit:SetText(format("%.2f", info.textColor.b or 1))
        tab.textAEdit:SetText(format("%.2f", info.textColor.a or 1))
    end
    if info.shadowColor and tab.shadREdit then
        tab.shadREdit:SetText(format("%.2f", info.shadowColor.r or 0))
        tab.shadGEdit:SetText(format("%.2f", info.shadowColor.g or 0))
        tab.shadBEdit:SetText(format("%.2f", info.shadowColor.b or 0))
        tab.shadAEdit:SetText(format("%.2f", info.shadowColor.a or 1))
    end
    if info.shadowOffset and tab.shadXEdit then
        tab.shadXEdit:SetText(format("%.1f", info.shadowOffset.x or 0))
        tab.shadYEdit:SetText(format("%.1f", info.shadowOffset.y or 0))
    end
    if tab.spacingEdit then
        tab.spacingEdit:SetText(tostring(info.spacing or 0))
    end
    if tab.alphaEdit then
        tab.alphaEdit:SetText(format("%.2f", info.alpha or 1))
    end
end

local function collectOverridesFromUI(tab)
    local ov = {}
    local name = tab.selectedFontName
    if not name then return ov end
    local info = FB:GetFontInfo(name)
    if not info then return ov end

    local sizeVal = tonumber(tab.sizeEdit and tab.sizeEdit:GetText())
    if sizeVal and sizeVal > 0 and sizeVal ~= floor((info.height or 12) + 0.5) then
        ov.height = sizeVal
    end

    local outline = tab.outlineBtn and tab.outlineBtn.isActive
    local thick = tab.thickBtn and tab.thickBtn.isActive
    local mono = tab.monoBtn and tab.monoBtn.isActive
    local flagsStr = buildFlagsString(outline, thick, mono)
    if flagsStr ~= (info.flags or "") then
        ov.flags = flagsStr
    end

    local tr = tonumber(tab.textREdit and tab.textREdit:GetText())
    local tg = tonumber(tab.textGEdit and tab.textGEdit:GetText())
    local tb = tonumber(tab.textBEdit and tab.textBEdit:GetText())
    local ta = tonumber(tab.textAEdit and tab.textAEdit:GetText())
    if tr and tg and tb and ta and info.textColor then
        local tc = info.textColor
        if math.abs(tr - tc.r) > 0.005 or math.abs(tg - tc.g) > 0.005 or math.abs(tb - tc.b) > 0.005 or math.abs(ta - tc.a) > 0.005 then
            ov.textColor = { r = tr, g = tg, b = tb, a = ta }
        end
    end

    local sr = tonumber(tab.shadREdit and tab.shadREdit:GetText())
    local sg = tonumber(tab.shadGEdit and tab.shadGEdit:GetText())
    local sb = tonumber(tab.shadBEdit and tab.shadBEdit:GetText())
    local sa = tonumber(tab.shadAEdit and tab.shadAEdit:GetText())
    if sr and sg and sb and sa and info.shadowColor then
        local sc = info.shadowColor
        if math.abs(sr - sc.r) > 0.005 or math.abs(sg - sc.g) > 0.005 or math.abs(sb - sc.b) > 0.005 or math.abs(sa - sc.a) > 0.005 then
            ov.shadowColor = { r = sr, g = sg, b = sb, a = sa }
        end
    end

    local sx = tonumber(tab.shadXEdit and tab.shadXEdit:GetText())
    local sy = tonumber(tab.shadYEdit and tab.shadYEdit:GetText())
    if sx and sy and info.shadowOffset then
        if math.abs(sx - info.shadowOffset.x) > 0.05 or math.abs(sy - info.shadowOffset.y) > 0.05 then
            ov.shadowOffset = { x = sx, y = sy }
        end
    end

    local sp = tonumber(tab.spacingEdit and tab.spacingEdit:GetText())
    if sp and sp ~= (info.spacing or 0) then
        ov.spacing = sp
    end

    local al = tonumber(tab.alphaEdit and tab.alphaEdit:GetText())
    if al and info.alpha and math.abs(al - info.alpha) > 0.005 then
        ov.alpha = al
    end

    return ov
end

local function applyWorkspaceOverrides(tab)
    tab.overrides = collectOverridesFromUI(tab)
    ns.UI.FontTab_UpdatePreview(tab)
    ns.UI.FontTab_UpdateDetails(tab)
end

local function createMiniEdit(parent, width, onEnter)
    local edit = OneWoW_GUI:CreateEditBox(parent, {
        width = width or 42,
        height = 18,
        showClear = false,
        onEnterPressed = onEnter or function(myself)
            myself:ClearFocus()
        end,
    })
    edit:SetJustifyH("CENTER")
    edit:HookScript("OnTextChanged", function(myself)
        if myself:GetText() ~= "" then
            OneWoW_GUI:BindThemeColor(myself, "text", "TEXT_PRIMARY")
        end
    end)
    return edit
end

local function createMiniLabel(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

-- Right-aligned label in a fixed-width band. Width is set here so a later
-- measure can read the wrapped height. The row layout anchors it.
local function createWorkspaceLabel(parent, text, bandWidth)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetWidth(bandWidth)
    fs:SetText(text)
    fs:SetJustifyH("RIGHT")
    fs:SetJustifyV("TOP")
    fs:SetWordWrap(true)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

function ns.UI:CreateFontBrowserTab(parent)
    FB = ns.FontBrowser
    if not FB then return OneWoW_GUI:CreateLayoutFrame(parent) end

    FB:BuildCatalog()

    local DU = devUI()
    local ROW_H = DU.FONT_BROWSER_LIST_ROW_HEIGHT
    local NUM_ROWS = DU.FONT_BROWSER_LIST_VISIBLE_ROWS
    local LEFT_DEFAULT = DU.FONT_BROWSER_LEFT_PANE_DEFAULT_WIDTH
    local LEFT_MIN = DU.FONT_BROWSER_LEFT_PANE_MIN_WIDTH
    local RIGHT_MIN = DU.FONT_BROWSER_RIGHT_PANE_MIN_WIDTH
    local DIV_W = DU.FRAME_INSPECTOR_DIVIDER_WIDTH
    local PREVIEW_BG_H = DU.FONT_BROWSER_PREVIEW_BG_HEIGHT
    local WS_EXTRA_H = DU.FONT_BROWSER_WORKSPACE_EXTRA_HEIGHT
    local WS_LABEL_COL = DU.FONT_BROWSER_LABEL_COLUMN_WIDTH
    local SAMPLE_ROW_MIN = 24
    local MID_ROW_MIN = 22
    local WIDGET_ROW_MIN = 24
    local MINI_EDIT_H = 18

    local tab
    local function commitEdit(myself)
        myself:ClearFocus()
        applyWorkspaceOverrides(tab)
    end

    tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()
    tab.compareMode = false
    tab.overrides = {}
    tab.widgetPresetActiveValue = "none"
    tab.sampleText = SAMPLE_TEXT_DEFAULT
    tab.listRowHeight = ROW_H

    local listProbe = OneWoW_GUI:CreateFS(tab, 12)
    listProbe:SetAlpha(0)
    listProbe:SetWordWrap(false)
    listProbe:SetPoint("TOPLEFT", tab, "TOPLEFT", 0, 0)
    listProbe:SetText("Ag")

    local function measureAg()
        local prev = listProbe:GetText()
        listProbe:SetText("Ag")
        local h = listProbe:GetStringHeight()
        if prev and prev ~= "Ag" then
            listProbe:SetText(prev)
        end
        if not h or h < 1 then return nil end
        return h
    end

    -- Top toolbar: search + buttons
    local searchBox = OneWoW_GUI:CreateEditBox(tab, {
        width = 160,
        height = GUI.SEARCH_HEIGHT,
        placeholderText = L["FONT_SEARCH_PLACEHOLDER"],
        onTextChanged = function()
            scheduleFilterRefresh(tab)
        end,
    })
    searchBox:SetPoint("TOPLEFT", tab, "TOPLEFT", OneWoW_GUI:GetSpacing("SM"), -OneWoW_GUI:GetSpacing("SM"))
    tab.searchBox = searchBox

    local favsBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = FAVORITES,
        height = GUI.SEARCH_HEIGHT,
        toggleable = true,
        onClick = function()
        FB:SetFavoritesOnly(not FB.favoritesOnly)
        tab.selectedFontName = nil
        tab.selectedListIndex = nil
        ns.UI.FontTab_RefreshList(tab)
        if FB:GetFilteredCount() > 0 then
            if tab.virtualizedList then tab.virtualizedList.SetSelectedIndex(1) end
        else
            ns.UI.FontTab_UpdatePreview(tab)
            ns.UI.FontTab_UpdateDetails(tab)
            ns.UI.FontTab_UpdateCopyButtons(tab)
        end
        refreshToolbarState(tab)
    end,
    })
    favsBtn:SetPoint("LEFT", searchBox, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
    tab.favsBtn = favsBtn

    local bookmarkBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_BOOKMARK"],
        height = GUI.SEARCH_HEIGHT,
        toggleable = true,
        onClick = function()
        if not tab.selectedFontName then return end
        local added = FB:ToggleBookmark(tab.selectedFontName)
        local name = tab.selectedFontName
        if added then
            ns:Print((L["MSG_BOOKMARKED"]):gsub("{name}", name))
        else
            ns:Print((L["MSG_REMOVED_BOOKMARK"]):gsub("{name}", name))
        end
        if FB.favoritesOnly then
            FB:RebuildFiltered()
            ns.UI.FontTab_RefreshList(tab)
            if FB:GetFilteredCount() > 0 then
                if tab.virtualizedList then tab.virtualizedList.SetSelectedIndex(1) end
            else
                tab.selectedFontName = nil
                ns.UI.FontTab_UpdatePreview(tab)
                ns.UI.FontTab_UpdateDetails(tab)
            end
        else
            if tab.virtualizedList then tab.virtualizedList.Refresh() end
            ns.UI.FontTab_UpdateDetails(tab)
        end
        refreshToolbarState(tab)
    end,
    })
    bookmarkBtn:SetPoint("LEFT", favsBtn, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
    tab.bookmarkBtn = bookmarkBtn

    local compareBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["FONT_BTN_COMPARE"],
        height = GUI.SEARCH_HEIGHT,
        toggleable = true,
        onClick = function()
            tab.compareMode = not tab.compareMode
            ns.UI.FontTab_LayoutPreview(tab)
            ns.UI.FontTab_UpdatePreview(tab)
            refreshToolbarState(tab)
        end,
    })
    compareBtn:SetPoint("LEFT", bookmarkBtn, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
    tab.compareBtn = compareBtn

    -- Left panel: virtualized font list
    local savedW = ns.db.global.fontBrowserLeftPaneWidth
    local initW = LEFT_DEFAULT
    if type(savedW) == "number" and savedW >= LEFT_MIN then
        initW = savedW
    end

    local leftPanel = OneWoW_GUI:CreateFrame(tab, {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = initW,
        height = 100,
    })
    leftPanel:ClearAllPoints()
    leftPanel:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    leftPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", OneWoW_GUI:GetSpacing("SM"), OneWoW_GUI:GetSpacing("SM"))
    leftPanel:SetWidth(initW)

    local listAPI = OneWoW_GUI:CreateVirtualizer(leftPanel, {
        name = "FontBrowserListScroll",
        rowHeight = ROW_H,
        minRowHeight = 12,
        getRowHeight = function()
            return tab.listRowHeight
        end,
        numVisibleRows = NUM_ROWS,
        getCount = function() return FB:GetFilteredCount() end,
        getEntry = function(idx) return FB:GetFilteredEntry(idx) end,
        onSelect = function(idx)
            applyFontSelection(tab, idx)
            refreshToolbarState(tab)
        end,
        rowInset = GUI.SCROLLBAR_WIDTH,
        createRow = function(content)
            local btn = CreateFrame("Button", nil, content)
            btn:SetHeight(tab.listRowHeight)
            local fs = OneWoW_GUI:CreateFS(btn, 12)
            btn:SetFontString(fs)
            fs:SetJustifyH("LEFT")
            fs:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
            ensureListRowBookmarkIcon(btn)
            return btn
        end,
        bindRow = function(btn, _, name, state)
            placeBookmarkIcon(btn, tab.listRowHeight)
            if FB:IsBookmarked(name) then
                btn._fontBookmarkIcon:SetTexture(BOOKMARK_ICON_PATH)
                btn._fontBookmarkIcon:Show()
            else
                btn._fontBookmarkIcon:Hide()
            end
            btn:SetText(name)
            local fs = btn:GetFontString()
            if fs then
                OneWoW_GUI:ApplyFont(fs, 12)
                OneWoW_GUI:BindThemeColor(fs, "text", state.selected and "TEXT_ACCENT" or "TEXT_PRIMARY")
            end
            btn._tooltipFullText = name
            styleListButtonText(btn)
        end,
        enableKeyboardNav = true,
        focusCompetitor = searchBox,
    })
    tab.virtualizedList = listAPI
    tab.listScroll = listAPI.listScroll

    -- Right panel
    local rightPanel = OneWoW_GUI:CreateFrame(tab, {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })

    OneWoW_GUI:CreateVerticalPaneResizer({
        parent = tab,
        leftPanel = leftPanel,
        rightPanel = rightPanel,
        dividerWidth = DIV_W,
        leftMinWidth = LEFT_MIN,
        rightMinWidth = RIGHT_MIN,
        splitPadding = DIV_W + OneWoW_GUI:GetSpacing("SM"),
        bottomOuterInset = OneWoW_GUI:GetSpacing("SM"),
        rightOuterInset = OneWoW_GUI:GetSpacing("SM"),
        resizeCap = DU.MAIN_FRAME_RESIZE_CAP,
        mainFrame = ns.UI.mainFrame,
        onWidthChanged = function(w)
            ns.db.global.fontBrowserLeftPaneWidth = w
        end,
    })

    -- Right panel: font name header + preview background color swatch.
    -- The swatch keeps right-click reset and opacity cancel, which CreateColorSwatch does not.
    local swatchSize = DU.FONT_BROWSER_PREVIEW_SWATCH_SIZE
    local swatchHost = OneWoW_GUI:CreateFrame(rightPanel, {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        width = swatchSize,
        height = swatchSize,
    })
    swatchHost:SetPoint("TOPRIGHT", rightPanel, "TOPRIGHT", -OneWoW_GUI:GetSpacing("SM"), -OneWoW_GUI:GetSpacing("SM"))
    swatchHost:EnableMouse(false)
    local swatchFill = swatchHost:CreateTexture(nil, "ARTWORK")
    swatchFill:SetPoint("TOPLEFT", swatchHost, "TOPLEFT", 1, -1)
    swatchFill:SetPoint("BOTTOMRIGHT", swatchHost, "BOTTOMRIGHT", -1, 1)

    local previewBgSwatch = CreateFrame("Button", nil, swatchHost)
    previewBgSwatch:SetAllPoints(swatchHost)

    tab.nameText = OneWoW_GUI:CreateFS(rightPanel, 16)
    tab.nameText:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", OneWoW_GUI:GetSpacing("SM"), -OneWoW_GUI:GetSpacing("SM"))
    tab.nameText:SetPoint("TOPRIGHT", swatchHost, "TOPLEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
    tab.nameText:SetJustifyH("LEFT")
    tab.nameText:SetJustifyV("TOP")
    tab.nameText:SetWordWrap(true)
    tab.nameText:SetText("")
    OneWoW_GUI:BindThemeColor(tab.nameText, "text", "TEXT_PRIMARY")

    -- Preview well. The clip is a layout host so the sample can scroll inside a fixed viewport.
    local previewWell = OneWoW_GUI:CreateFrame(rightPanel, {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
    })
    previewWell:SetPoint("TOP", tab.nameText, "BOTTOM", 0, -OneWoW_GUI:GetSpacing("XS"))
    previewWell:SetPoint("LEFT", rightPanel, "LEFT", OneWoW_GUI:GetSpacing("SM"), 0)
    previewWell:SetPoint("RIGHT", rightPanel, "RIGHT", -OneWoW_GUI:GetSpacing("SM"), 0)
    previewWell:SetHeight(PREVIEW_BG_H + 2)

    local previewClip = CreateFrame("Frame", nil, previewWell)
    previewClip:SetPoint("TOPLEFT", previewWell, "TOPLEFT", 1, -1)
    previewClip:SetPoint("BOTTOMRIGHT", previewWell, "BOTTOMRIGHT", -1, 1)
    previewClip:SetClipsChildren(true)
    tab.previewClip = previewClip

    local previewBg = previewClip:CreateTexture(nil, "BACKGROUND")
    previewBg:SetAllPoints(previewClip)
    tab.previewBg = previewBg

    local function paintPreviewBg()
        local rr, gg, bb, aa = getEffectivePreviewBg()
        swatchFill:SetColorTexture(rr, gg, bb, 1)
        previewBg:SetColorTexture(rr, gg, bb, aa)
    end
    previewBgSwatch.UpdateColor = paintPreviewBg
    OneWoW_GUI:BindThemePainter(swatchFill, paintPreviewBg)

    previewBgSwatch:SetScript("OnClick", function()
        local pr, pg, pb, pa = getEffectivePreviewBg()
        local prev = ns.db.global.fontBrowserPreviewBg
        ColorPickerFrame:SetupColorPickerAndShow({
            r = pr, g = pg, b = pb, opacity = pa, hasOpacity = true,
            swatchFunc = function()
                local rr, gg, bb = ColorPickerFrame:GetColorRGB()
                local oo = ColorPickerFrame:GetColorAlpha() or 1
                ns.db.global.fontBrowserPreviewBg = { rr, gg, bb, oo }
                paintPreviewBg()
            end,
            opacityFunc = function()
                local rr, gg, bb = ColorPickerFrame:GetColorRGB()
                local oo = ColorPickerFrame:GetColorAlpha() or 1
                ns.db.global.fontBrowserPreviewBg = { rr, gg, bb, oo }
                paintPreviewBg()
            end,
            cancelFunc = function()
                ns.db.global.fontBrowserPreviewBg = prev
                paintPreviewBg()
            end,
        })
    end)
    previewBgSwatch:SetScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            ns.db.global.fontBrowserPreviewBg = nil
            paintPreviewBg()
        end
    end)
    previewBgSwatch:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(L["FONT_PREVIEW_BG_SWATCH"], tr, tg, tb, nil, true)
        GameTooltip:Show()
    end)
    previewBgSwatch:SetScript("OnLeave", GameTooltip_Hide)

    tab.templateLabel = OneWoW_GUI:CreateFS(previewClip, 12)
    tab.templateLabel:SetText(L["FONT_COMPARE_TEMPLATE"])
    tab.templateLabel:SetJustifyH("LEFT")
    tab.templateLabel:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(tab.templateLabel, "text", "TEXT_MUTED")
    tab.templateLabel:SetPoint("TOPLEFT", previewClip, "TOPLEFT", OneWoW_GUI:GetSpacing("XS"), -OneWoW_GUI:GetSpacing("XS"))
    tab.templateLabel:Hide()

    tab.previewLabel = OneWoW_GUI:CreateFS(previewClip, 12)
    tab.previewLabel:SetText(PREVIEW)
    tab.previewLabel:SetJustifyH("LEFT")
    tab.previewLabel:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(tab.previewLabel, "text", "TEXT_MUTED")
    tab.previewLabel:SetPoint("TOPLEFT", previewClip, "TOP", OneWoW_GUI:GetSpacing("XS"), -OneWoW_GUI:GetSpacing("XS"))
    tab.previewLabel:Hide()

    tab.previewPrompt = OneWoW_GUI:CreateFS(previewClip, 12)
    tab.previewPrompt:SetText(L["FONT_MSG_SELECT_FONT"])
    tab.previewPrompt:SetJustifyH("LEFT")
    tab.previewPrompt:SetJustifyV("TOP")
    tab.previewPrompt:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(tab.previewPrompt, "text", "TEXT_PRIMARY")

    local function anchorPreview(fs, point, rel, x, y, point2, rel2, x2, y2)
        if not fs then return end
        fs:ClearAllPoints()
        fs:SetPoint(point, fs:GetParent(), rel, x, y)
        fs:SetPoint(point2, fs:GetParent(), rel2, x2, y2)
        fs:SetWordWrap(true)
    end

    function ns.UI.FontTab_LayoutPreview(t)
        if not t.previewClip then return end
        local xs = OneWoW_GUI:GetSpacing("XS")
        local function lineHeight(fs, width)
            if width and width > 1 then
                fs:SetWidth(width)
            end
            fs:SetText(fs:GetText() or "")
            local h = fs:GetStringHeight()
            if not h or h < 1 then h = xs end
            return ceil(h)
        end
        if t.compareMode and t.templateFS and t.templateLabel and t.previewLabel and t.previewFS then
            local clipW = t.previewClip:GetWidth() or 0
            local half = (clipW > 0) and (clipW * 0.5) or 0
            local labelW = (half > xs * 2) and (half - xs * 2) or nil
            local labelH = lineHeight(t.templateLabel, labelW)
            lineHeight(t.previewLabel, labelW)
            local top = -(xs + labelH)
            t.templateLabel:ClearAllPoints()
            t.templateLabel:SetPoint("TOPLEFT", t.previewClip, "TOPLEFT", xs, -xs)
            t.previewLabel:ClearAllPoints()
            t.previewLabel:SetPoint("TOPLEFT", t.previewClip, "TOP", xs, -xs)
            anchorPreview(t.templateFS, "TOPLEFT", "TOPLEFT", xs, top, "BOTTOMRIGHT", "BOTTOM", -xs, xs)
            anchorPreview(t.previewFS, "TOPLEFT", "TOP", xs, top, "BOTTOMRIGHT", "BOTTOMRIGHT", -xs, xs)
        else
            anchorPreview(t.previewFS, "TOPLEFT", "TOPLEFT", xs, -xs, "BOTTOMRIGHT", "BOTTOMRIGHT", -xs, xs)
            anchorPreview(t.previewPrompt, "TOPLEFT", "TOPLEFT", xs, -xs, "BOTTOMRIGHT", "BOTTOMRIGHT", -xs, xs)
        end
    end
    ns.UI.FontTab_LayoutPreview(tab)

    -- Workspace controls. A layout host; row positions are measured in Reflow.
    local wsFrame = CreateFrame("Frame", nil, rightPanel)
    wsFrame:SetPoint("TOPLEFT", previewWell, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    wsFrame:SetPoint("RIGHT", rightPanel, "RIGHT", -OneWoW_GUI:GetSpacing("SM"), 0)

    local sampleEdit
    local sampleLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_SAMPLE_TEXT"], WS_LABEL_COL)
    local labelGap = OneWoW_GUI:GetSpacing("XS")

    local presetNum = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_SAMPLE_NUMBERS"],
        height = 20,
        onClick = function()
            tab.sampleText = "0123456789\n1,234,567.89\n$99.99  100%"
            sampleEdit:SetText(tab.sampleText)
            OneWoW_GUI:BindThemeColor(sampleEdit, "text", "TEXT_PRIMARY")
            ns.UI.FontTab_UpdatePreview(tab)
        end,
    })
    presetNum:SetPoint("TOPRIGHT", wsFrame, "TOPRIGHT", 0, 0)

    local presetLong = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_SAMPLE_LONG"],
        height = 20,
        onClick = function()
            tab.sampleText = SAMPLE_TEXT_DEFAULT
            sampleEdit:SetText(tab.sampleText)
            OneWoW_GUI:BindThemeColor(sampleEdit, "text", "TEXT_PRIMARY")
            ns.UI.FontTab_UpdatePreview(tab)
        end,
    })
    presetLong:SetPoint("RIGHT", presetNum, "LEFT", -labelGap, 0)

    local presetLatin = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_SAMPLE_LATIN"],
        height = 20,
        onClick = function()
            tab.sampleText = "ABCDEFGHIJKLMNOPQRSTUVWXYZ\nabcdefghijklmnopqrstuvwxyz\n0123456789"
            sampleEdit:SetText(tab.sampleText)
            OneWoW_GUI:BindThemeColor(sampleEdit, "text", "TEXT_PRIMARY")
            ns.UI.FontTab_UpdatePreview(tab)
        end,
    })
    presetLatin:SetPoint("RIGHT", presetLong, "LEFT", -labelGap, 0)

    sampleEdit = OneWoW_GUI:CreateEditBox(wsFrame, {
        height = GUI.SEARCH_HEIGHT,
        showClear = false,
        onEnterPressed = function(myself)
            myself:ClearFocus()
            local text = strtrim(myself:GetText())
            if text ~= "" then
                tab.sampleText = text
            else
                tab.sampleText = SAMPLE_TEXT_DEFAULT
            end
            ns.UI.FontTab_UpdatePreview(tab)
        end,
    })
    sampleEdit:SetPoint("LEFT", sampleLabel, "RIGHT", labelGap, 0)
    sampleEdit:SetText("")
    OneWoW_GUI:BindThemeColor(sampleEdit, "text", "TEXT_PRIMARY")

    -- Spacing + Alpha row
    local spacingAlphaLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_SPACING"], WS_LABEL_COL)
    local spacingEdit = createMiniEdit(wsFrame, 32, commitEdit)
    spacingEdit:SetPoint("LEFT", spacingAlphaLabel, "RIGHT", labelGap, 0)
    spacingEdit:SetText("0")
    tab.spacingEdit = spacingEdit

    local alphaLabel = createMiniLabel(wsFrame, L["FONT_LABEL_ALPHA"])
    alphaLabel:SetPoint("LEFT", spacingEdit, "RIGHT", OneWoW_GUI:GetSpacing("SM"), 0)
    local alphaEdit = createMiniEdit(wsFrame, 36, commitEdit)
    alphaEdit:SetPoint("LEFT", alphaLabel, "RIGHT", labelGap, 0)
    alphaEdit:SetText("1.00")
    tab.alphaEdit = alphaEdit

    -- Size + Flags row
    local sizeLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_SIZE"], WS_LABEL_COL)

    local sizeEdit = createMiniEdit(wsFrame, 40, commitEdit)
    sizeEdit:SetPoint("LEFT", sizeLabel, "RIGHT", labelGap, 0)
    sizeEdit:SetText("12")
    tab.sizeEdit = sizeEdit

    local flagsLabel = createMiniLabel(wsFrame, L["FONT_LABEL_FLAGS"])
    flagsLabel:SetPoint("LEFT", sizeEdit, "RIGHT", OneWoW_GUI:GetSpacing("SM"), 0)

    local outlineBtn = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_FLAG_OUTLINE"],
        height = 18,
        toggleable = true,
        onClick = function(myself)
            local on = not myself.isActive
            myself:SetActive(on)
            if on and tab.thickBtn then
                tab.thickBtn:SetActive(false)
            end
            applyWorkspaceOverrides(tab)
        end,
    })
    outlineBtn:SetPoint("LEFT", flagsLabel, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
    tab.outlineBtn = outlineBtn

    local thickBtn = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_FLAG_THICK"],
        height = 18,
        toggleable = true,
        onClick = function(myself)
            local on = not myself.isActive
            myself:SetActive(on)
            if on and tab.outlineBtn then
                tab.outlineBtn:SetActive(false)
            end
            applyWorkspaceOverrides(tab)
        end,
    })
    thickBtn:SetPoint("LEFT", outlineBtn, "RIGHT", labelGap, 0)
    tab.thickBtn = thickBtn

    local monoBtn = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_FLAG_MONO"],
        height = 18,
        toggleable = true,
        onClick = function(myself)
            myself:SetActive(not myself.isActive)
            applyWorkspaceOverrides(tab)
        end,
    })
    monoBtn:SetPoint("LEFT", thickBtn, "RIGHT", labelGap, 0)
    tab.monoBtn = monoBtn

    -- Text Color row: R G B A
    local textColorLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_TEXT_COLOR"], WS_LABEL_COL)

    local textRLabel = createMiniLabel(wsFrame, "R")
    textRLabel:SetPoint("LEFT", textColorLabel, "RIGHT", labelGap, 0)
    local textREdit = createMiniEdit(wsFrame, 36, commitEdit)
    textREdit:SetPoint("LEFT", textRLabel, "RIGHT", 2, 0)
    textREdit:SetText("1.00")
    tab.textREdit = textREdit

    local textGLabel = createMiniLabel(wsFrame, "G")
    textGLabel:SetPoint("LEFT", textREdit, "RIGHT", labelGap, 0)
    local textGEdit = createMiniEdit(wsFrame, 36, commitEdit)
    textGEdit:SetPoint("LEFT", textGLabel, "RIGHT", 2, 0)
    textGEdit:SetText("1.00")
    tab.textGEdit = textGEdit

    local textBLabel = createMiniLabel(wsFrame, "B")
    textBLabel:SetPoint("LEFT", textGEdit, "RIGHT", labelGap, 0)
    local textBEdit = createMiniEdit(wsFrame, 36, commitEdit)
    textBEdit:SetPoint("LEFT", textBLabel, "RIGHT", 2, 0)
    textBEdit:SetText("1.00")
    tab.textBEdit = textBEdit

    local textALabel = createMiniLabel(wsFrame, "A")
    textALabel:SetPoint("LEFT", textBEdit, "RIGHT", labelGap, 0)
    local textAEdit = createMiniEdit(wsFrame, 36, commitEdit)
    textAEdit:SetPoint("LEFT", textALabel, "RIGHT", 2, 0)
    textAEdit:SetText("1.00")
    tab.textAEdit = textAEdit

    -- Shadow Color row: R G B A
    local shadColorLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_SHADOW_COLOR"], WS_LABEL_COL)

    local shadRLabel = createMiniLabel(wsFrame, "R")
    shadRLabel:SetPoint("LEFT", shadColorLabel, "RIGHT", labelGap, 0)
    local shadREdit = createMiniEdit(wsFrame, 36, commitEdit)
    shadREdit:SetPoint("LEFT", shadRLabel, "RIGHT", 2, 0)
    shadREdit:SetText("0.00")
    tab.shadREdit = shadREdit

    local shadGLabel = createMiniLabel(wsFrame, "G")
    shadGLabel:SetPoint("LEFT", shadREdit, "RIGHT", labelGap, 0)
    local shadGEdit = createMiniEdit(wsFrame, 36, commitEdit)
    shadGEdit:SetPoint("LEFT", shadGLabel, "RIGHT", 2, 0)
    shadGEdit:SetText("0.00")
    tab.shadGEdit = shadGEdit

    local shadBLabel = createMiniLabel(wsFrame, "B")
    shadBLabel:SetPoint("LEFT", shadGEdit, "RIGHT", labelGap, 0)
    local shadBEdit = createMiniEdit(wsFrame, 36, commitEdit)
    shadBEdit:SetPoint("LEFT", shadBLabel, "RIGHT", 2, 0)
    shadBEdit:SetText("0.00")
    tab.shadBEdit = shadBEdit

    local shadALabel = createMiniLabel(wsFrame, "A")
    shadALabel:SetPoint("LEFT", shadBEdit, "RIGHT", labelGap, 0)
    local shadAEdit = createMiniEdit(wsFrame, 36, commitEdit)
    shadAEdit:SetPoint("LEFT", shadALabel, "RIGHT", 2, 0)
    shadAEdit:SetText("1.00")
    tab.shadAEdit = shadAEdit

    -- Shadow Offset row (X, Y)
    local shadOffLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_SHADOW_OFFSET"], WS_LABEL_COL)

    local xLabel = createMiniLabel(wsFrame, "X")
    xLabel:SetPoint("LEFT", shadOffLabel, "RIGHT", labelGap, 0)
    local shadXEdit = createMiniEdit(wsFrame, 32, commitEdit)
    shadXEdit:SetPoint("LEFT", xLabel, "RIGHT", 2, 0)
    shadXEdit:SetText("0")
    tab.shadXEdit = shadXEdit

    local yLabel = createMiniLabel(wsFrame, "Y")
    yLabel:SetPoint("LEFT", shadXEdit, "RIGHT", labelGap, 0)
    local shadYEdit = createMiniEdit(wsFrame, 32, commitEdit)
    shadYEdit:SetPoint("LEFT", yLabel, "RIGHT", 2, 0)
    shadYEdit:SetText("0")
    tab.shadYEdit = shadYEdit

    local widgetLabel = createWorkspaceLabel(wsFrame, L["FONT_LABEL_WIDGET_SIZE"], WS_LABEL_COL)

    local resetBtn = OneWoW_GUI:CreateFitTextButton(wsFrame, {
        text = L["FONT_BTN_RESET"],
        height = MINI_EDIT_H,
        onClick = function()
            tab.overrides = {}
            tab.widgetPresetActiveValue = "none"
            refreshWidgetSizeDropdownLabel(tab)
            if tab.selectedFontName then
                ns.UI.FontTab_UpdateWorkspaceFromFont(tab)
            end
            ns.UI.FontTab_UpdatePreview(tab)
            ns.UI.FontTab_UpdateDetails(tab)
        end,
    })
    resetBtn:SetPoint("TOPRIGHT", wsFrame, "TOPRIGHT", 0, 0)

    local widgetSizeDrop = OneWoW_GUI:CreateDropdown(wsFrame, { width = 160, height = WIDGET_ROW_MIN, text = "" })
    function widgetSizeDrop:SetText(text)
        self._text:SetText(text or "")
    end
    widgetSizeDrop:SetPoint("LEFT", widgetLabel, "RIGHT", labelGap, 0)
    widgetSizeDrop:SetPoint("RIGHT", resetBtn, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    widgetSizeDrop:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(L["FONT_WIDGET_SIZE_DISCLAIMER"], tr, tg, tb, nil, true)
        GameTooltip:Show()
    end)
    widgetSizeDrop:HookScript("OnLeave", GameTooltip_Hide)

    OneWoW_GUI:AttachFilterMenu(widgetSizeDrop, {
        searchable = false,
        menuHeight = 196,
        getActiveValue = function()
            return tab.widgetPresetActiveValue or "none"
        end,
        buildItems = function()
            local items = {}
            for enumVal = 0, 4 do
                tinsert(items, {
                    value = tostring(enumVal),
                    text = L["FONT_WIDGET_SIZE_" .. tostring(enumVal)],
                })
            end
            tinsert(items, { value = "none", text = L["FONT_WIDGET_SIZE_NONE"] })
            return items
        end,
        onSelect = function(value)
            tab.widgetPresetActiveValue = value
            refreshWidgetSizeDropdownLabel(tab)
            if value ~= "none" then
                local n = tonumber(value)
                if n ~= nil then
                    local pt = FB.WIDGET_SIZE_PT[n] or 12
                    tab.sizeEdit:SetText(tostring(pt))
                    applyWorkspaceOverrides(tab)
                end
            end
        end,
    })

    tab.widgetSizeDropdown = widgetSizeDrop
    refreshWidgetSizeDropdownLabel(tab)

    local infoPanel = OneWoW_GUI:CreateFrame(rightPanel, {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    infoPanel:ClearAllPoints()
    infoPanel:SetPoint("TOPLEFT", wsFrame, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    infoPanel:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -OneWoW_GUI:GetSpacing("SM"), OneWoW_GUI:GetSpacing("SM"))

    local infoScroll, infoContent = OneWoW_GUI:CreateScrollFrame(infoPanel, {})
    infoScroll:ClearAllPoints()
    infoScroll:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", GUI.SCROLLBAR_WIDTH, -OneWoW_GUI:GetSpacing("SM"))
    infoScroll:SetPoint("BOTTOMRIGHT", infoPanel, "BOTTOMRIGHT", 0, OneWoW_GUI:GetSpacing("SM"))
    tab.infoScroll = infoScroll

    tab.infoText = OneWoW_GUI:CreateFS(infoContent, 12)
    tab.infoText:SetPoint("TOPLEFT", infoContent, "TOPLEFT", 0, 0)
    tab.infoText:SetJustifyH("LEFT")
    tab.infoText:SetJustifyV("TOP")
    tab.infoText:SetWordWrap(true)
    tab.infoText:SetText("")
    OneWoW_GUI:BindThemeColor(tab.infoText, "text", "TEXT_PRIMARY")

    local copyRowLabel = OneWoW_GUI:CreateFS(rightPanel, 14)
    copyRowLabel:SetText(L["FONT_COPY_ROW_LABEL"])
    OneWoW_GUI:BindThemeColor(copyRowLabel, "text", "TEXT_ACCENT")

    local copyNameBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = NAME,
        height = GUI.SEARCH_HEIGHT,
        onClick = function()
            if tab.selectedFontName then
                ns:CopyToClipboard(FB:GenerateCopyName(tab.selectedFontName))
            end
        end,
    })
    tab.copyNameBtn = copyNameBtn

    local copySetFontBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["FONT_BTN_COPY_SET_FONT"],
        height = GUI.SEARCH_HEIGHT,
        onClick = function()
            if tab.selectedFontName then
                ns:CopyToClipboard(FB:GenerateSetFont(tab.selectedFontName, getEffectiveOverrides(tab)))
            end
        end,
    })
    tab.copySetFontBtn = copySetFontBtn

    local copySnippetBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["FONT_BTN_COPY_SNIPPET"],
        height = GUI.SEARCH_HEIGHT,
        onClick = function()
            if tab.selectedFontName then
                ns:CopyToClipboard(FB:GenerateSnippet(tab.selectedFontName, getEffectiveOverrides(tab)))
            end
        end,
    })
    tab.copySnippetBtn = copySnippetBtn

    local copyCreateFontBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["FONT_BTN_COPY_CREATE_FONT"],
        height = GUI.SEARCH_HEIGHT,
        onClick = function()
            if tab.selectedFontName then
                ns:CopyToClipboard(FB:GenerateCreateFont(tab.selectedFontName, getEffectiveOverrides(tab)))
            end
        end,
    })
    tab.copyCreateFontBtn = copyCreateFontBtn
    copyRowLabel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", OneWoW_GUI:GetSpacing("SM"), OneWoW_GUI:GetSpacing("SM"))
    copyNameBtn:SetPoint("BOTTOMLEFT", copyRowLabel, "BOTTOMRIGHT", labelGap, 0)
    copySetFontBtn:SetPoint("BOTTOMLEFT", copyNameBtn, "BOTTOMRIGHT", labelGap, 0)
    copySnippetBtn:SetPoint("BOTTOMLEFT", copySetFontBtn, "BOTTOMRIGHT", labelGap, 0)
    copyCreateFontBtn:SetPoint("BOTTOMLEFT", copySnippetBtn, "BOTTOMRIGHT", labelGap, 0)

    local function textBlockHeight(fs, width)
        fs:SetWidth(width)
        fs:SetText(fs:GetText() or "")
        local h = fs:GetStringHeight()
        if not h or h < 1 then h = 1 end
        return ceil(h)
    end

    local function plateHeight(widget)
        local h = widget:GetHeight() or 0
        if widget.text and widget.text.GetStringHeight then
            local th = widget.text:GetStringHeight()
            if th and th > h then h = th end
        end
        return ceil(h)
    end

    local function fitEdit(edit, minH, lineH, xs)
        local h = ceil(lineH + xs)
        if h < minH then h = minH end
        if edit:GetHeight() ~= h then
            edit:SetHeight(h)
        end
        return edit:GetHeight()
    end

    local function layoutWorkspace()
        local pad = OneWoW_GUI:GetSpacing("SM")
        local xs = OneWoW_GUI:GetSpacing("XS")
        local lineH = measureAg()
        local gap = pad + floor(WS_EXTRA_H / 6 + 0.5)
        if lineH then
            fitEdit(sampleEdit, GUI.SEARCH_HEIGHT, lineH, xs)
            local miniEdits = {
                spacingEdit, alphaEdit, sizeEdit,
                textREdit, textGEdit, textBEdit, textAEdit,
                shadREdit, shadGEdit, shadBEdit, shadAEdit,
                shadXEdit, shadYEdit,
            }
            for i = 1, #miniEdits do
                fitEdit(miniEdits[i], MINI_EDIT_H, lineH, xs)
            end
        end

        local function rowHeight(minSlot, label, a, b, c, d, e, f)
            local h = minSlot
            local lh = textBlockHeight(label, WS_LABEL_COL)
            if lh > h then h = lh end
            local widgets = { a, b, c, d, e, f }
            for i = 1, #widgets do
                local widget = widgets[i]
                if widget then
                    local wh = plateHeight(widget)
                    if wh > h then h = wh end
                end
            end
            return h
        end

        local sampleH = rowHeight(SAMPLE_ROW_MIN, sampleLabel, sampleEdit, presetNum, presetLong, presetLatin)
        local spacingH = rowHeight(MID_ROW_MIN, spacingAlphaLabel, spacingEdit, alphaEdit)
        local sizeH = rowHeight(MID_ROW_MIN, sizeLabel, sizeEdit, outlineBtn, thickBtn, monoBtn)
        local textH = rowHeight(MID_ROW_MIN, textColorLabel, textREdit, textGEdit, textBEdit, textAEdit)
        local shadH = rowHeight(MID_ROW_MIN, shadColorLabel, shadREdit, shadGEdit, shadBEdit, shadAEdit)
        local offH = rowHeight(MID_ROW_MIN, shadOffLabel, shadXEdit, shadYEdit)
        local widgetH = rowHeight(WIDGET_ROW_MIN, widgetLabel, widgetSizeDrop, resetBtn)

        local y = 0
        local function take(rowH)
            local top = y
            y = y - rowH - gap
            return top
        end
        local sampleTop = take(sampleH)
        local spacingTop = take(spacingH)
        local sizeTop = take(sizeH)
        local textTop = take(textH)
        local shadTop = take(shadH)
        local offTop = take(offH)
        local widgetTop = take(widgetH)
        local wsHeight = -y - gap + pad
        if wsHeight < 1 then wsHeight = 1 end
        wsFrame:SetHeight(wsHeight)

        local function placeLabel(label, top, rowH)
            local lh = textBlockHeight(label, WS_LABEL_COL)
            label:ClearAllPoints()
            label:SetPoint("TOPLEFT", wsFrame, "TOPLEFT", 0, top - (rowH - lh) / 2)
        end
        placeLabel(sampleLabel, sampleTop, sampleH)
        placeLabel(spacingAlphaLabel, spacingTop, spacingH)
        placeLabel(sizeLabel, sizeTop, sizeH)
        placeLabel(textColorLabel, textTop, textH)
        placeLabel(shadColorLabel, shadTop, shadH)
        placeLabel(shadOffLabel, offTop, offH)
        placeLabel(widgetLabel, widgetTop, widgetH)

        presetNum:ClearAllPoints()
        presetNum:SetPoint("TOPRIGHT", wsFrame, "TOPRIGHT", 0, sampleTop - (sampleH - presetNum:GetHeight()) / 2)
        presetLong:SetPoint("RIGHT", presetNum, "LEFT", -xs, 0)
        presetLatin:SetPoint("RIGHT", presetLong, "LEFT", -xs, 0)

        local frameW = wsFrame:GetWidth() or 0
        if frameW > 1 then
            local presetsW = presetNum:GetWidth() + presetLong:GetWidth() + presetLatin:GetWidth() + xs * 2
            local editW = frameW - WS_LABEL_COL - xs - presetsW - xs
            if editW < 1 then editW = 1 end
            sampleEdit:SetWidth(editW)
        end

        resetBtn:ClearAllPoints()
        resetBtn:SetPoint("TOPRIGHT", wsFrame, "TOPRIGHT", 0, widgetTop - (widgetH - resetBtn:GetHeight()) / 2)
    end

    local function layoutCopyRow()
        local pad = OneWoW_GUI:GetSpacing("SM")
        local xs = OneWoW_GUI:GetSpacing("XS")
        copyRowLabel:SetWordWrap(false)
        copyRowLabel:SetText(L["FONT_COPY_ROW_LABEL"])
        local labelH = copyRowLabel:GetStringHeight()
        if not labelH or labelH < 1 then labelH = pad end
        local btnH = copyNameBtn:GetHeight() or GUI.SEARCH_HEIGHT
        local rowH = max(ceil(labelH), btnH)
        copyRowLabel:ClearAllPoints()
        copyRowLabel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, pad + (rowH - labelH) / 2)
        copyNameBtn:ClearAllPoints()
        copyNameBtn:SetPoint("BOTTOMLEFT", copyRowLabel, "BOTTOMRIGHT", xs, (labelH - btnH) / 2)
        copySetFontBtn:ClearAllPoints()
        copySetFontBtn:SetPoint("BOTTOMLEFT", copyNameBtn, "BOTTOMRIGHT", xs, 0)
        copySnippetBtn:ClearAllPoints()
        copySnippetBtn:SetPoint("BOTTOMLEFT", copySetFontBtn, "BOTTOMRIGHT", xs, 0)
        copyCreateFontBtn:ClearAllPoints()
        copyCreateFontBtn:SetPoint("BOTTOMLEFT", copySnippetBtn, "BOTTOMRIGHT", xs, 0)
        infoPanel:SetPoint("TOPLEFT", wsFrame, "BOTTOMLEFT", 0, -xs)
        infoPanel:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -pad, pad + rowH + pad)
    end

    function tab:Reflow()
        if self._reflowing then return end
        self._reflowing = true
        local pad = OneWoW_GUI:GetSpacing("SM")
        local xs = OneWoW_GUI:GetSpacing("XS")
        local lineH = measureAg()
        local searchH = GUI.SEARCH_HEIGHT
        local rowH = ROW_H
        if lineH then
            searchH = ceil(lineH + xs)
            if searchH < GUI.SEARCH_HEIGHT then searchH = GUI.SEARCH_HEIGHT end
            rowH = ceil(lineH + xs)
            if rowH < DU.FONT_BROWSER_BOOKMARK_ICON_SIZE then
                rowH = DU.FONT_BROWSER_BOOKMARK_ICON_SIZE
            end
        end
        if searchBox:GetHeight() ~= searchH then
            searchBox:SetHeight(searchH)
        end
        self.listRowHeight = rowH
        searchBox:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
        leftPanel:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -xs)
        leftPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
        swatchHost:SetPoint("TOPRIGHT", rightPanel, "TOPRIGHT", -pad, -pad)
        self.nameText:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -pad)
        self.nameText:SetPoint("TOPRIGHT", swatchHost, "TOPLEFT", -xs, 0)
        previewWell:SetPoint("TOP", self.nameText, "BOTTOM", 0, -xs)
        previewWell:SetPoint("LEFT", rightPanel, "LEFT", pad, 0)
        previewWell:SetPoint("RIGHT", rightPanel, "RIGHT", -pad, 0)
        wsFrame:SetPoint("TOPLEFT", previewWell, "BOTTOMLEFT", 0, -xs)
        wsFrame:SetPoint("RIGHT", rightPanel, "RIGHT", -pad, 0)
        layoutWorkspace()
        layoutCopyRow()
        ns.UI.FontTab_UpdatePreview(self)
        ns.UI.FontTab_UpdateDetails(self)
        if self.virtualizedList then
            self.virtualizedList.Refresh()
        end
        self._reflowing = false
    end

    infoScroll:HookScript("OnSizeChanged", function(_, w)
        infoContent:SetWidth(w)
        if tab._reflowing or tab._measuring then return end
        ns.UI.FontTab_UpdateDetails(tab)
    end)
    rightPanel:HookScript("OnSizeChanged", function()
        if tab._reflowing then return end
        tab:Reflow()
    end)
    OneWoW_GUI:BindThemePainter(tab.infoText, function()
        if tab._reflowing or tab._measuring then return end
        ns.UI.FontTab_UpdateDetails(tab)
    end)

    tab:SetScript("OnShow", function()
        FB:BuildCatalog()
        FB:SetFilterText(searchBox:GetSearchText())
        if tab.selectedFontName then
            tab.nameText:SetText(tab.selectedFontName)
        end
        ns.UI.FontTab_UpdateCopyButtons(tab)
        refreshToolbarState(tab)
        tab:Reflow()
    end)

    if FB:GetFilteredCount() > 0 then
        tab.virtualizedList.SetSelectedIndex(1)
    else
        ns.UI.FontTab_UpdatePreview(tab)
        ns.UI.FontTab_UpdateDetails(tab)
    end
    ns.UI.FontTab_UpdateCopyButtons(tab)
    refreshToolbarState(tab)
    tab:Reflow()

    return tab
end
