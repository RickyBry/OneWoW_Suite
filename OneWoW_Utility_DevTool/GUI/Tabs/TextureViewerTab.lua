local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local L = ns.L

local format = format
local abs = math.abs
local ceil = math.ceil
local floor = math.floor
local max = math.max
local min = math.min
local tinsert = tinsert
local tremove = tremove
local wipe = wipe

-- GetDoubleClickTime is not present on Retail 12.x; match Notes/Trackers title-bar timing.
local COLLECT_DOUBLE_CLICK = 0.4

local BR = ns.TextureAtlasBrowser

-- Forward declaration: refreshSheetOverlays (above) calls this from overlay OnClick.
local selectAtlasFromOverlay
local applySheetFrameLayout
local updateSheetOverlayStyles
local setCopyButtonEnabled

local function getDU()
    return ns.Constants.DEVTOOL_UI
end

local BOOKMARK_ICON_PATH = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\fav.png"

--- Solo atlas preview: fit atlas pixel aspect ratio inside a max square of (base * zoom).
local function layoutAtlasSoloFrame(tab, atlasName, textureKey)
    if not tab or not tab.atlasSoloFrame then return end
    atlasName = atlasName or tab.selectedAtlasName
    textureKey = textureKey or tab.selectedTextureKey
    local DU = getDU()
    local base = DU.TEXTURE_PREVIEW_BASE_SIZE or 256
    local zmin = DU.TEXTURE_ZOOM_MIN or 0.03
    local zmax = DU.TEXTURE_ZOOM_MAX or 4
    local z = max(zmin, min(zmax, tab.zoomLevel or 1))
    tab.zoomLevel = z
    local maxDim = base * z
    local iw, ih = base, base
    if atlasName then
        local info = BR:ResolveAtlasInfo(atlasName, textureKey)
        tab._cachedAtlasInfo = info
        tab._cachedAtlasName = atlasName
        if info and info.width and info.height and info.width > 0 and info.height > 0 then
            iw, ih = info.width, info.height
        end
    end
    local longest = max(iw, ih)
    if longest < 1 then longest = 1 end
    local scale = maxDim / longest
    tab.atlasSoloFrame:SetSize(max(1, floor(iw * scale + 0.5)), max(1, floor(ih * scale + 0.5)))
end

local function scheduleFilterRefresh(tab)
    if tab._filterTicker then
        tab._filterTicker:Cancel()
        tab._filterTicker = nil
    end
    tab._filterTicker = C_Timer.NewTimer(0.12, function()
        tab._filterTicker = nil
        if not tab.searchBox then return end
        BR:SetFilterText(tab.searchBox:GetSearchText())
        ns.UI.TextureTab_RefreshList(tab)
    end)
end

function ns.UI.TextureTab_RefreshList(tab)
    if not tab or not tab.virtualizedList then return end
    tab.virtualizedList.Refresh()
end

local function placeListBookmarkIcon(btn, rowH)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local DU = getDU()
    local sz = DU.TEXTURE_BROWSER_BOOKMARK_ICON_SIZE or 14
    if not rowH or rowH < 1 then
        rowH = btn:GetHeight()
    end
    if not rowH or rowH < 1 then
        rowH = sz
    end
    if not btn.bookmarkIcon then
        local tex = btn:CreateTexture(nil, "OVERLAY")
        tex:SetTexCoord(0, 1, 0, 1)
        btn.bookmarkIcon = tex
    end
    local topInset = -floor((rowH - sz) / 2 + 0.5)
    local tex = btn.bookmarkIcon
    tex:ClearAllPoints()
    tex:SetSize(sz, sz)
    tex:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -pad, topInset)
end

local function styleListButtonText(btn)
    local fs = btn:GetFontString()
    if not fs then return end
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local gap = getDU().TEXTURE_BROWSER_BOOKMARK_ICON_TEXT_GAP or xs
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("MIDDLE")
    fs:SetWordWrap(false)
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", btn, "LEFT", xs, 0)
    if btn.bookmarkIcon and btn.bookmarkIcon:IsShown() then
        fs:SetPoint("RIGHT", btn.bookmarkIcon, "LEFT", -gap, 0)
    else
        fs:SetPoint("RIGHT", btn, "RIGHT", -pad, 0)
    end
end

local function releaseOverlays(tab)
    local active = tab.sheetOverlays
    if not active then return end
    local free = tab.sheetOverlayFree
    for i = #active, 1, -1 do
        local overlay = active[i]
        overlay:Hide()
        overlay:ClearAllPoints()
        active[i] = nil
        tinsert(free, overlay)
    end
end

local function stopPreviewInteraction(tab)
    if not tab or not tab.previewClip then
        return
    end
    tab._sheetPanActive = false
    tab.previewClip:SetScript("OnUpdate", nil)
    if tab.uvCursorLabel then
        tab.uvCursorLabel:SetText("")
    end
end

local function syncPreviewInteraction(tab)
    if not tab or not tab.previewClip then
        return
    end
    if not tab:IsShown() or not tab.selectedTextureKey or not tab.previewSheetHost or not tab.previewSheetHost:IsShown() then
        stopPreviewInteraction(tab)
        return
    end
    if tab.previewAtlasHost and tab.previewAtlasHost:IsShown() then
        stopPreviewInteraction(tab)
        return
    end
    if tab.previewClip:GetScript("OnUpdate") then
        return
    end

    local uvLabel = tab.uvCursorLabel
    tab.previewClip:SetScript("OnUpdate", function(self)
        local DU = getDU()
        local panThresh = DU.TEXTURE_SHEET_PAN_CLICK_THRESHOLD or 4

        if tab._sheetPanActive then
            if IsMouseButtonDown("LeftButton") then
                local x, y = GetCursorPosition()
                local sc = UIParent:GetEffectiveScale()
                local cx, cy = x / sc, y / sc
                if abs(cx - tab._sheetPanStartCX) + abs(cy - tab._sheetPanStartCY) > panThresh then
                    tab._sheetPanDragged = true
                end
                local dx = cx - tab._sheetPanLastCX
                local dy = cy - tab._sheetPanLastCY
                tab._sheetPanLastCX = cx
                tab._sheetPanLastCY = cy
                if dx ~= 0 or dy ~= 0 then
                    tab.sheetPanX = (tab.sheetPanX or 0) + dx
                    tab.sheetPanY = (tab.sheetPanY or 0) + dy
                    applySheetFrameLayout(tab)
                end
            else
                tab._sheetPanActive = false
            end
        end

        if not self:IsMouseOver() then
            uvLabel:SetText("")
            return
        end
        local x, y = GetCursorPosition()
        local sc = UIParent:GetEffectiveScale()
        x = x / sc
        y = y / sc
        local l, t = self:GetLeft(), self:GetTop()
        local w, h = self:GetWidth(), self:GetHeight()
        if not w or w <= 0 or not h or h <= 0 then return end
        local nx = (x - l) / w
        local ny = (t - y) / h
        nx = max(0, min(1, nx))
        ny = max(0, min(1, ny))
        uvLabel:SetText(format(L["TEXTURE_UV_CURSOR"], nx, ny))
    end)
end

local function beginSheetPanDrag(tab, button)
    if button ~= "LeftButton" then return end
    if BR:GetViewMode() ~= BR.VIEW_TEXTURE then return end
    if not tab.selectedTextureKey then return end
    local x, y = GetCursorPosition()
    local sc = UIParent:GetEffectiveScale()
    tab._sheetPanActive = true
    tab._sheetPanDragged = false
    tab._sheetPanStartCX = x / sc
    tab._sheetPanStartCY = y / sc
    tab._sheetPanLastCX = tab._sheetPanStartCX
    tab._sheetPanLastCY = tab._sheetPanStartCY
end

local function ensureSheetOverlayBookmarkIcon(overlay)
    if overlay._sheetBookmarkTex then
        return overlay._sheetBookmarkTex
    end
    local tex = overlay:CreateTexture(nil, "OVERLAY", nil, 1)
    overlay._sheetBookmarkTex = tex
    return tex
end

local function layoutOverlayEdges(overlay, thick)
    local top, bottom = overlay.edgeTop, overlay.edgeBottom
    local left, right = overlay.edgeLeft, overlay.edgeRight
    top:ClearAllPoints()
    top:SetPoint("TOPLEFT", overlay, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", overlay, "TOPRIGHT", 0, 0)
    top:SetHeight(thick)
    bottom:ClearAllPoints()
    bottom:SetPoint("BOTTOMLEFT", overlay, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", overlay, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(thick)
    left:ClearAllPoints()
    left:SetPoint("TOPLEFT", top, "BOTTOMLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", bottom, "TOPLEFT", 0, 0)
    left:SetWidth(thick)
    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT", top, "BOTTOMRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT", 0, 0)
    right:SetWidth(thick)
end

local function paintOverlayEdges(overlay, r, g, b, a)
    overlay.edgeTop:SetColorTexture(r, g, b, a)
    overlay.edgeBottom:SetColorTexture(r, g, b, a)
    overlay.edgeLeft:SetColorTexture(r, g, b, a)
    overlay.edgeRight:SetColorTexture(r, g, b, a)
end

--- Apply selection/bookmark visual state to a single overlay without rebuilding geometry.
local function styleSheetOverlay(tab, overlay, DU)
    local atlasName = overlay.atlasName
    local highlightVisible = not tab.sheetSelectionHighlightSuppressed
    local isSel = highlightVisible and atlasName and tab.selectedAtlasName == atlasName

    local edgeNormal = DU.TEXTURE_SHEET_OVERLAY_EDGE_NORMAL or 1
    local edgeSelected = DU.TEXTURE_SHEET_OVERLAY_EDGE_SELECTED or 3
    local fillAlpha = DU.TEXTURE_SHEET_OVERLAY_SELECTED_FILL_ALPHA or 0.26
    local borderMutedA = DU.TEXTURE_SHEET_OVERLAY_UNSELECTED_BORDER_ALPHA or 0.55
    local levelBoostSel = DU.TEXTURE_SHEET_OVERLAY_SELECTED_LEVEL_OFFSET or 10
    local levelBoostNorm = DU.TEXTURE_SHEET_OVERLAY_NORMAL_LEVEL_OFFSET or 1

    local baseLevel = tab.sheetFrame:GetFrameLevel() or 0
    overlay:SetFrameLevel(baseLevel + (isSel and levelBoostSel or levelBoostNorm))
    layoutOverlayEdges(overlay, isSel and edgeSelected or edgeNormal)
    local isCollected = atlasName and tab.collectedSet and tab.collectedSet[atlasName]
    if isSel then
        local fr, fg, fb = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        overlay.fill:SetColorTexture(fr, fg, fb, fillAlpha)
        paintOverlayEdges(overlay, fr, fg, fb, 0.98)
    elseif isCollected then
        local cr, cg, cb = OneWoW_GUI:GetThemeColor("ACCENT_SECONDARY")
        local collectedFill = DU.TEXTURE_SHEET_OVERLAY_COLLECTED_FILL_ALPHA or 0.16
        local collectedBorderA = DU.TEXTURE_SHEET_OVERLAY_COLLECTED_BORDER_ALPHA or 0.9
        overlay.fill:SetColorTexture(cr, cg, cb, collectedFill)
        paintOverlayEdges(overlay, cr, cg, cb, collectedBorderA)
    else
        overlay.fill:SetColorTexture(0, 0, 0, 0)
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
        paintOverlayEdges(overlay, r, g, b, borderMutedA)
    end

    local bookmarks = ns.db.global.textureBookmarks
    local bmTex = ensureSheetOverlayBookmarkIcon(overlay)
    if atlasName and bookmarks[atlasName] then
        bmTex:SetTexture(BOOKMARK_ICON_PATH)
        bmTex:Show()
    else
        bmTex:Hide()
    end
end

local function acquireSheetOverlay(tab)
    if not tab.sheetOverlays then
        tab.sheetOverlays = {}
        tab.sheetOverlayFree = {}
    end
    local overlay = tremove(tab.sheetOverlayFree)
    if not overlay then
        overlay = CreateFrame("Button", nil, tab.sheetFrame)
        overlay._ownerTab = tab
        overlay:RegisterForClicks("LeftButtonUp")
        local fill = overlay:CreateTexture(nil, "BACKGROUND")
        fill:SetAllPoints()
        overlay.fill = fill
        overlay.edgeTop = overlay:CreateTexture(nil, "BORDER")
        overlay.edgeBottom = overlay:CreateTexture(nil, "BORDER")
        overlay.edgeLeft = overlay:CreateTexture(nil, "BORDER")
        overlay.edgeRight = overlay:CreateTexture(nil, "BORDER")
        OneWoW_GUI:BindThemePainter(overlay, function(region)
            styleSheetOverlay(region._ownerTab, region, getDU())
        end)
    end
    tinsert(tab.sheetOverlays, overlay)
    overlay:Show()
    return overlay
end

-- ============================================================================
-- Collected atlas names
-- ============================================================================
-- Double-click a sheet region (or the solo atlas preview) to add/remove a name.
-- The listing lives in the collected pane; Copy dumps every name, one per line.

local function fitScrollText(fs, content, scroll, text)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    local w = (content:GetWidth() or 0) - barW
    if w < 1 then
        w = (scroll:GetWidth() or 0) - barW
    end
    if w < 1 then
        w = 1
    end
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    fs:SetWidth(w)
    fs:SetText(text)
    local h = fs:GetStringHeight()
    if not h or h < 1 then
        h = 1
    end
    content:SetHeight(max(h + pad, scroll:GetHeight() or 0))
end

local function refreshCollectedPanel(tab)
    if not tab or not tab.collectedText then
        return
    end
    if tab._fittingCollected then
        return
    end
    tab._fittingCollected = true
    local names = tab.collectedNames
    local n = names and #names or 0
    if tab.collectedHeader then
        if n > 0 then
            tab.collectedHeader:SetText(format("%s (%d)", COLLECTED, n))
        else
            tab.collectedHeader:SetText(COLLECTED)
        end
    end
    local text
    if n == 0 then
        text = L["TEXTURE_MSG_COLLECT_HINT"]
        OneWoW_GUI:BindThemeColor(tab.collectedText, "text", "TEXT_MUTED")
    else
        text = table.concat(names, "\n")
        OneWoW_GUI:BindThemeColor(tab.collectedText, "text", "TEXT_PRIMARY")
    end
    fitScrollText(tab.collectedText, tab.collectedScroll:GetScrollChild(), tab.collectedScroll, text)
    setCopyButtonEnabled(tab.collectedCopyBtn, n > 0)
    setCopyButtonEnabled(tab.collectedClearBtn, n > 0)
    tab._fittingCollected = false
end

local function toggleCollectedName(tab, atlasName)
    if not tab or not atlasName or atlasName == "" then
        return
    end
    if not tab.collectedNames then
        tab.collectedNames = {}
        tab.collectedSet = {}
    end
    if tab.collectedSet[atlasName] then
        tab.collectedSet[atlasName] = nil
        for i = 1, #tab.collectedNames do
            if tab.collectedNames[i] == atlasName then
                tremove(tab.collectedNames, i)
                break
            end
        end
    else
        tab.collectedSet[atlasName] = true
        tinsert(tab.collectedNames, atlasName)
    end
    refreshCollectedPanel(tab)
    if BR:GetViewMode() == BR.VIEW_TEXTURE and tab.selectedTextureKey and tab.previewSheetHost and tab.previewSheetHost:IsShown() then
        updateSheetOverlayStyles(tab)
    end
end

local function clearCollectedNames(tab)
    if tab.collectedNames then
        wipe(tab.collectedNames)
    end
    if tab.collectedSet then
        wipe(tab.collectedSet)
    end
    refreshCollectedPanel(tab)
    if BR:GetViewMode() == BR.VIEW_TEXTURE and tab.selectedTextureKey and tab.previewSheetHost and tab.previewSheetHost:IsShown() then
        updateSheetOverlayStyles(tab)
    end
end

local function copyCollectedNames(tab)
    local names = tab.collectedNames
    if not names or #names == 0 then
        return
    end
    ns:CopyToClipboard(table.concat(names, "\n"), L["COPY_DEFAULT_TITLE"])
end

--- Second click inside the OS double-click window is collect, not highlight-toggle.
local function consumeOverlayDoubleClick(tab, atlasName)
    local now = GetTime()
    if tab._lastOverlayClickName == atlasName and (now - (tab._lastOverlayClickTime or 0)) <= COLLECT_DOUBLE_CLICK then
        tab._lastOverlayClickTime = 0
        tab._lastOverlayClickName = nil
        return true
    end
    tab._lastOverlayClickTime = now
    tab._lastOverlayClickName = atlasName
    return false
end

--- Light-weight restyle: update selection highlight and bookmark icons on existing overlays.
updateSheetOverlayStyles = function(tab)
    if not tab.sheetFrame or not tab.sheetOverlays then return end
    local DU = getDU()
    for _, overlay in ipairs(tab.sheetOverlays) do
        styleSheetOverlay(tab, overlay, DU)
    end
end

--- Full rebuild: releases all overlays and re-creates them from atlas data.
--- Call only when the texture key or sheet geometry changes.
local function refreshSheetOverlays(tab)
    releaseOverlays(tab)
    if not tab.sheetFrame or not tab.selectedTextureKey then return end
    if BR:GetViewMode() ~= BR.VIEW_TEXTURE then return end

    local DU = getDU()
    local bmSize = DU.TEXTURE_SHEET_PREVIEW_BOOKMARK_ICON_SIZE or 12
    local bmInset = DU.TEXTURE_SHEET_PREVIEW_BOOKMARK_ICON_INSET or 2

    local w, h = tab.sheetFrame:GetWidth(), tab.sheetFrame:GetHeight()
    if not w or not h or w <= 0 or h <= 0 then return end

    local atlases = BR:GetAtlasesForTexture(tab.selectedTextureKey)
    for _, row in ipairs(atlases) do
        local info = row.info
        if info then
            local du = (info.rightTexCoord or 0) - (info.leftTexCoord or 0)
            local dv = (info.bottomTexCoord or 0) - (info.topTexCoord or 0)
            if du > 0 and dv > 0 then
                local overlay = acquireSheetOverlay(tab)
                overlay:ClearAllPoints()
                overlay.atlasName = row.atlasName
                overlay:SetPoint("TOPLEFT", tab.sheetFrame, (info.leftTexCoord or 0) * w, -(info.topTexCoord or 0) * h)
                overlay:SetPoint("BOTTOMRIGHT", tab.sheetFrame, -(1 - (info.rightTexCoord or 1)) * w, (1 - (info.bottomTexCoord or 1)) * h)

                styleSheetOverlay(tab, overlay, DU)

                local bmTex = overlay._sheetBookmarkTex
                if bmTex then
                    bmTex:ClearAllPoints()
                    bmTex:SetSize(bmSize, bmSize)
                    bmTex:SetPoint("TOPRIGHT", overlay, "TOPRIGHT", -bmInset, -bmInset)
                    bmTex:SetTexCoord(0, 1, 0, 1)
                end

                OneWoW_GUI:HandleButton(overlay, {
                onMouseDown = function(_, btn)
                    beginSheetPanDrag(tab, btn)
                end,
                onClick = function(self)
                    if tab._sheetPanDragged then
                        tab._sheetPanDragged = false
                        return
                    end
                    if consumeOverlayDoubleClick(tab, self.atlasName) then
                        toggleCollectedName(tab, self.atlasName)
                        return
                    end
                    selectAtlasFromOverlay(tab, self.atlasName)
                end,
                })
                overlay:Show()
            end
        end
    end
end

local function computeFitZoom(tab)
    local DU = getDU()
    local bw, bh = tab.baseSheetW, tab.baseSheetH
    if not bw or not bh or bw <= 0 or bh <= 0 then
        return nil
    end
    if not tab.previewClip then
        return nil
    end
    local cw, ch = tab.previewClip:GetWidth(), tab.previewClip:GetHeight()
    if not cw or cw < 8 or not ch or ch < 8 then
        return nil
    end
    local z = min(cw / bw, ch / bh)
    local zmin = DU.TEXTURE_ZOOM_MIN or 0.03
    local zmax = DU.TEXTURE_ZOOM_MAX or 4
    return max(zmin, min(z, zmax))
end

local function applyDefaultSheetZoom(tab)
    local z = computeFitZoom(tab)
    if not z then return end
    local DU = getDU()
    local mult = DU.TEXTURE_SHEET_INITIAL_ZOOM_MULTIPLIER or 0.8
    local zmin = DU.TEXTURE_ZOOM_MIN or 0.03
    local zmax = DU.TEXTURE_ZOOM_MAX or 4
    tab.zoomLevel = max(zmin, min(z * mult, zmax))
end

local function refreshZoomPercentDisplay(tab)
    if not tab or not tab.zoomPctLabel then return end
    if BR:GetViewMode() == BR.VIEW_TEXTURE and tab.selectedTextureKey then
        local z = tab.zoomLevel or 1
        local zFit = computeFitZoom(tab)
        local pct
        if zFit and zFit > 0 then
            pct = floor((z / zFit) * 100 + 0.5)
        else
            pct = floor(z * 100 + 0.5)
        end
        tab.zoomPctLabel:SetText(format(L["TEXTURE_ZOOM_PERCENT"], pct))
        tab.zoomPctLabel:Show()
    elseif BR:GetViewMode() == BR.VIEW_ATLAS then
        local z = tab.zoomLevel or 1
        tab.zoomPctLabel:SetText(format(L["TEXTURE_ZOOM_PERCENT"], floor(z * 100 + 0.5)))
        tab.zoomPctLabel:Show()
    else
        tab.zoomPctLabel:Hide()
    end
end

applySheetFrameLayout = function(tab)
    local DU = getDU()
    local z = tab.zoomLevel or 1
    local zmin = DU.TEXTURE_ZOOM_MIN or 0.03
    local zmax = DU.TEXTURE_ZOOM_MAX or 4
    z = max(zmin, min(zmax, z))
    tab.zoomLevel = z
    if tab.baseSheetW and tab.baseSheetH and tab.sheetFrame and tab.previewSheetHost then
        local sw = tab.baseSheetW * z
        local sh = tab.baseSheetH * z
        tab.sheetFrame:SetSize(sw, sh)
        tab.sheetFrame:ClearAllPoints()
        tab.sheetFrame:SetPoint("CENTER", tab.previewSheetHost, "CENTER", tab.sheetPanX or 0, tab.sheetPanY or 0)
    end
end

local function layoutSheetPreview(tab)
    applySheetFrameLayout(tab)
    if tab.baseSheetW and tab.baseSheetH and tab.sheetFrame and tab.selectedTextureKey then
        refreshSheetOverlays(tab)
    end
    refreshZoomPercentDisplay(tab)
    tab._lastFitZoom = computeFitZoom(tab)
end

local function setPreviewTitle(tab, text)
    if not tab or not tab.nameText then
        return
    end
    tab.nameText:SetText(text or "")
    if tab.SyncPreviewHeader then
        tab:SyncPreviewHeader()
    end
end

local function showTextureSheet(tab, textureKey)
    tab.previewAtlasHost:Hide()
    tab.previewSheetHost:Show()

    tab.sheetSelectionHighlightSuppressed = false
    tab.textureUserZoomed = false
    tab.sheetPanX, tab.sheetPanY = 0, 0
    tab._sheetPanActive = false
    tab._sheetPanDragged = false
    tab.selectedTextureKey = textureKey
    tab.baseSheetW, tab.baseSheetH = BR:ComputeSheetPixelSize(textureKey)
    local apiKey = BR:TextureKeyForAPI(textureKey)

    tab.sheetTexture:SetTexture(apiKey)
    tab.sheetTexture:SetTexCoord(0, 1, 0, 1)
    tab.sheetTexture:SetVertexColor(1, 1, 1, 1)
    tab.sheetTexture:Show()

    local function fitLayoutAndOverlays()
        if not tab.textureUserZoomed then
            applyDefaultSheetZoom(tab)
        end
        layoutSheetPreview(tab)
    end
    -- Deferred: frames may not have valid sizes until the next layout pass.
    C_Timer.After(0, fitLayoutAndOverlays)

    setPreviewTitle(tab, tostring(textureKey))
    syncPreviewInteraction(tab)
end

local function showAtlasSolo(tab, atlasName, textureKey)
    tab.previewSheetHost:Hide()
    tab.previewAtlasHost:Show()
    releaseOverlays(tab)

    tab.selectedAtlasName = atlasName
    tab.selectedTextureKey = textureKey
    tab.sheetSelectionHighlightSuppressed = false
    tab.atlasSoloTexture:SetAtlas(atlasName)
    tab.atlasSoloTexture:Show()
    setPreviewTitle(tab, atlasName)

    layoutAtlasSoloFrame(tab, atlasName, textureKey)
    refreshZoomPercentDisplay(tab)
    syncPreviewInteraction(tab)
end

local function updateDetailPanel(tab)
    if not tab.infoText then return end
    if tab._fittingDetail then return end
    tab._fittingDetail = true

    local lines = {}
    local atlasName = tab.selectedAtlasName
    local texKey = tab.selectedTextureKey

    if BR:GetViewMode() == BR.VIEW_TEXTURE and texKey and not atlasName then
        tinsert(lines, L["TEXTURE_MSG_CLICK_REGION"])
        tinsert(lines, "")
        tinsert(lines, (L["FILE"]) .. " " .. tostring(texKey))
        local w, h = BR:ComputeSheetPixelSize(texKey)
        tinsert(lines, (L["TEXTURE_LABEL_SHEET_SIZE"]) .. " " .. format("%.0f x %.0f", w, h))
    elseif atlasName then
        local info = tab._cachedAtlasInfo
        if not info or tab._cachedAtlasName ~= atlasName then
            info = BR:ResolveAtlasInfo(atlasName, texKey)
            tab._cachedAtlasInfo = info
            tab._cachedAtlasName = atlasName
        end
        for _, line in ipairs(BR:FormatDetailLines(atlasName, info, texKey)) do
            tinsert(lines, line)
        end

        local bm = ns.db.global.textureBookmarks[atlasName]
        if bm then
            tinsert(lines, "")
            tinsert(lines, L["LABEL_BOOKMARKED"])
        end
    else
        tinsert(lines, L["TEXTURE_MSG_SELECT_ITEM"])
    end

    fitScrollText(tab.infoText, tab.infoScroll:GetScrollChild(), tab.infoScroll, table.concat(lines, "\n"))
    tab._fittingDetail = false
end

local function applyListSelection(tab, entryIndex)
    local entry = BR:GetFilteredEntry(entryIndex)
    if not entry then return end

    tab.selectedListIndex = entryIndex

    if entry.kind == "texture" then
        tab.selectedAtlasName = nil
        showTextureSheet(tab, entry.textureKey)
        -- Favorites + By sheet lists whole textures; pick first bookmarked atlas so detail + overlay match that slice.
        if BR.favoritesOnly then
            for _, row in ipairs(BR:GetAtlasesForTexture(entry.textureKey)) do
                if ns.db.global.textureBookmarks[row.atlasName] then
                    selectAtlasFromOverlay(tab, row.atlasName)
                    break
                end
            end
        end
    else
        tab.zoomLevel = 1
        showAtlasSolo(tab, entry.atlasName, entry.textureKey)
    end

    updateDetailPanel(tab)
    ns.UI.TextureTab_RefreshToolbarButtons(tab)
end

--- After toggling textureBookmarks; favorites view must rebuild the filtered list.
local function textureTabAfterBookmarkToggle(tab)
    if BR.favoritesOnly then
        BR:RebuildFiltered()
        ns.UI.TextureTab_RefreshList(tab)
        local n = BR:GetFilteredCount()
        if n == 0 then
            tab.selectedListIndex = nil
            tab.selectedAtlasName = nil
            tab.selectedTextureKey = nil
            tab.sheetSelectionHighlightSuppressed = false
            tab.previewSheetHost:Hide()
            tab.previewAtlasHost:Hide()
            syncPreviewInteraction(tab)
            releaseOverlays(tab)
            setPreviewTitle(tab, "")
            updateDetailPanel(tab)
            if tab.virtualizedList then tab.virtualizedList.SetSelectedIndex(nil) end
            ns.UI.TextureTab_RefreshToolbarButtons(tab)
        else
            local pick = nil
            for i = 1, n do
                local e = BR:GetFilteredEntry(i)
                if e.kind == "atlas" and tab.selectedAtlasName and e.atlasName == tab.selectedAtlasName then
                    pick = i
                    break
                end
                if e.kind == "texture" and tab.selectedTextureKey and e.textureKey == tab.selectedTextureKey then
                    pick = i
                    break
                end
            end
            if tab.virtualizedList then tab.virtualizedList.SetSelectedIndex(pick or 1) end
        end
    else
        updateDetailPanel(tab)
        if tab.virtualizedList then tab.virtualizedList.Refresh() end
        ns.UI.TextureTab_RefreshToolbarButtons(tab)
    end
    if BR:GetViewMode() == BR.VIEW_TEXTURE and tab.selectedTextureKey and tab.previewSheetHost and tab.previewSheetHost:IsShown() then
        updateSheetOverlayStyles(tab)
    end
end

selectAtlasFromOverlay = function(tab, atlasName)
    if not atlasName or not tab.selectedTextureKey then return end
    if tab.selectedAtlasName == atlasName then
        tab.sheetSelectionHighlightSuppressed = not tab.sheetSelectionHighlightSuppressed
    else
        tab.selectedAtlasName = atlasName
        tab.sheetSelectionHighlightSuppressed = false
    end
    updateSheetOverlayStyles(tab)
    updateDetailPanel(tab)
    ns.UI.TextureTab_RefreshToolbarButtons(tab)
end

setCopyButtonEnabled = function(btn, enabled)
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

function ns.UI.TextureTab_RefreshToolbarButtons(tab)
    if not tab or not tab.btnByTexture then return end
    setBarActive(tab.btnByTexture, BR:GetViewMode() == BR.VIEW_TEXTURE)
    setBarActive(tab.btnByAtlas, BR:GetViewMode() == BR.VIEW_ATLAS)
    setBarActive(tab.favsBtn, BR.favoritesOnly)
    local bookmarked = tab.selectedAtlasName and ns.db.global.textureBookmarks[tab.selectedAtlasName]
    if tab.selectedAtlasName then
        if bookmarked then
            tab.bookmarkBtn:SetFitText(L["BTN_REMOVE_BOOKMARK"])
        else
            tab.bookmarkBtn:SetFitText(L["BTN_BOOKMARK"])
        end
    else
        tab.bookmarkBtn:SetFitText(L["BTN_BOOKMARK"])
    end
    setBarActive(tab.bookmarkBtn, bookmarked and true or false)
    setBarActive(tab.manualToggle, tab.manualPanel and tab.manualPanel:IsShown() or false)

    local hasSelection = tab.selectedAtlasName or tab.selectedTextureKey
    local hasAtlas = tab.selectedAtlasName ~= nil
    setCopyButtonEnabled(tab.copyNameBtn, hasSelection)
    setCopyButtonEnabled(tab.copySnippetBtn, hasAtlas)
    setCopyButtonEnabled(tab.copyCoordBtn, hasAtlas)
end

function ns.UI:CreateTextureTab(parent)
    local DU = getDU()
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local btnH = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT
    local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    local NUM_ROWS = DU.TEXTURE_BROWSER_LIST_VISIBLE_ROWS or 40
    local ZOOM_IN = DU.TEXTURE_ZOOM_IN_FACTOR or 1.2
    local ZOOM_OUT = DU.TEXTURE_ZOOM_OUT_FACTOR or 0.8

    BR:ResetFilterState()
    BR:RebuildFiltered()

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()
    tab.zoomLevel = 1
    tab.collectedNames = {}
    tab.collectedSet = {}

    local searchBox = OneWoW_GUI:CreateEditBox(tab, {
        width = 160,
        height = btnH,
        placeholderText = L["FILTER"],
        onTextChanged = function()
            scheduleFilterRefresh(tab)
        end,
    })
    searchBox:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)

    if not BR:IsDataAvailable() then
        local warn = OneWoW_GUI:CreateFS(tab, 12)
        warn:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -pad)
        warn:SetJustifyH("LEFT")
        warn:SetJustifyV("TOP")
        warn:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(warn, "text", "TEXT_SECONDARY")
        local unloadOn = self:GetUnloadOnDisable("textures")
        local msg
        if unloadOn then
            msg = L["TEXTURE_MSG_UNLOADED"]
        elseif ns._DevToolTextureAssetsPurgedSession then
            msg = L["TEXTURE_MSG_RELOAD_RESTORE"]
        else
            msg = L["TEXTURE_MSG_NO_DATA"]
        end
        local function reflowWarn()
            local w = (tab:GetWidth() or 0) - pad * 2
            if w < 1 then
                w = 1
            end
            warn:SetWidth(w)
            warn:SetText(msg)
        end
        function tab:Reflow()
            reflowWarn()
        end
        reflowWarn()
        ns.TextureBrowserTab = tab
        return tab
    end

    local btnByTexture = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["TEXTURE_VIEW_BY_SHEET"],
        height = btnH,
        toggleable = true,
        onClick = function()
        BR:SetViewMode(BR.VIEW_TEXTURE)
        BR:SetFilterText(searchBox:GetSearchText())
        tab.selectedListIndex = nil
        tab.selectedTextureKey = nil
        tab.selectedAtlasName = nil
        tab.sheetSelectionHighlightSuppressed = false
        ns.UI.TextureTab_RefreshList(tab)
        if BR:GetFilteredCount() > 0 then
            tab.virtualizedList.SetSelectedIndex(1)
        else
            tab.previewSheetHost:Hide()
            tab.previewAtlasHost:Hide()
            syncPreviewInteraction(tab)
            setPreviewTitle(tab, "")
            updateDetailPanel(tab)
        end
        ns.UI.TextureTab_RefreshToolbarButtons(tab)
    end,
    })
    btnByTexture:SetPoint("LEFT", searchBox, "RIGHT", pad, 0)

    local btnByAtlas = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["TEXTURE_VIEW_BY_ATLAS"],
        height = btnH,
        toggleable = true,
        onClick = function()
        BR:SetViewMode(BR.VIEW_ATLAS)
        BR:SetFilterText(searchBox:GetSearchText())
        tab.selectedListIndex = nil
        tab.selectedTextureKey = nil
        tab.selectedAtlasName = nil
        tab.sheetSelectionHighlightSuppressed = false
        ns.UI.TextureTab_RefreshList(tab)
        if BR:GetFilteredCount() > 0 then
            tab.virtualizedList.SetSelectedIndex(1)
        else
            tab.previewSheetHost:Hide()
            tab.previewAtlasHost:Hide()
            syncPreviewInteraction(tab)
            setPreviewTitle(tab, "")
            updateDetailPanel(tab)
        end
        ns.UI.TextureTab_RefreshToolbarButtons(tab)
    end,
    })
    btnByAtlas:SetPoint("LEFT", btnByTexture, "RIGHT", xs, 0)

    local favsBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = FAVORITES,
        height = btnH,
        toggleable = true,
        onClick = function()
        BR:SetFavoritesOnly(not BR.favoritesOnly)
        BR:SetFilterText(searchBox:GetSearchText())
        tab.selectedListIndex = nil
        tab.selectedTextureKey = nil
        tab.selectedAtlasName = nil
        tab.sheetSelectionHighlightSuppressed = false
        ns.UI.TextureTab_RefreshList(tab)
        if BR:GetFilteredCount() > 0 then
            tab.virtualizedList.SetSelectedIndex(1)
        else
            tab.previewSheetHost:Hide()
            tab.previewAtlasHost:Hide()
            syncPreviewInteraction(tab)
            updateDetailPanel(tab)
        end
        ns.UI.TextureTab_RefreshToolbarButtons(tab)
    end,
    })
    favsBtn:SetPoint("LEFT", btnByAtlas, "RIGHT", pad, 0)

    local bookmarkBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_BOOKMARK"],
        height = btnH,
        toggleable = true,
        onClick = function()
        if not tab.selectedAtlasName then
            ns:Print(L["MSG_SELECT_ATLAS"])
            ns.UI.TextureTab_RefreshToolbarButtons(tab)
            return
        end
        local name = tab.selectedAtlasName
        if ns.db.global.textureBookmarks[name] then
            ns.db.global.textureBookmarks[name] = nil
            ns:Print((L["MSG_REMOVED_BOOKMARK"]):gsub("{name}", name))
        else
            ns.db.global.textureBookmarks[name] = true
            ns:Print((L["MSG_BOOKMARKED"]):gsub("{name}", name))
        end
        textureTabAfterBookmarkToggle(tab)
    end,
    })
    bookmarkBtn:SetPoint("LEFT", favsBtn, "RIGHT", xs, 0)

    local layoutBottomPanels
    local manualToggle = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["TEXTURE_BTN_MANUAL"],
        height = btnH,
        toggleable = true,
        onClick = function()
            if tab.manualPanel:IsShown() then
                tab.manualPanel:Hide()
            else
                tab.manualPanel:Show()
            end
            layoutBottomPanels()
            ns.UI.TextureTab_RefreshToolbarButtons(tab)
        end,
    })
    manualToggle:SetPoint("LEFT", bookmarkBtn, "RIGHT", pad, 0)

    tab.btnByTexture = btnByTexture
    tab.btnByAtlas = btnByAtlas
    tab.favsBtn = favsBtn
    tab.bookmarkBtn = bookmarkBtn
    tab.manualToggle = manualToggle

    local LEFT_DEFAULT = DU.TEXTURE_BROWSER_LEFT_PANE_DEFAULT_WIDTH or 300
    local LEFT_MIN = DU.TEXTURE_BROWSER_LEFT_PANE_MIN_WIDTH or 200
    local RIGHT_MIN = DU.TEXTURE_BROWSER_RIGHT_PANE_MIN_WIDTH or 260
    local DIV_W = DU.FRAME_INSPECTOR_DIVIDER_WIDTH or 6
    local SPLIT_PAD = DU.TEXTURE_BROWSER_SPLIT_PADDING
    if SPLIT_PAD == nil then
        SPLIT_PAD = DIV_W + pad
    end

    local savedListW = ns.db.global.textureBrowserLeftPaneWidth
    local initListW = LEFT_DEFAULT
    if type(savedListW) == "number" and savedListW >= LEFT_MIN then
        initListW = savedListW
    end

    local leftPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = initListW,
        height = 100,
    })
    leftPanel:ClearAllPoints()
    leftPanel:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -xs)
    leftPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
    leftPanel:SetWidth(initListW)

    local rowProbe = OneWoW_GUI:CreateFS(tab, 12)
    rowProbe:SetAlpha(0)
    rowProbe:SetWordWrap(false)
    rowProbe:SetWidth(40)
    rowProbe:SetPoint("TOPLEFT", tab, "TOPLEFT", 0, 0)
    tab._rowProbe = rowProbe

    local function measureListRow()
        local probe = tab._rowProbe
        local prev = probe:GetText()
        probe:SetText("Ag")
        local h = probe:GetStringHeight()
        probe:SetText(prev or "")
        if not h or h < 1 then
            return tab.listRowH or btnH
        end
        return ceil(h + xs)
    end
    tab.listRowH = measureListRow()
    tab.measureListRow = measureListRow

    local listAPI = OneWoW_GUI:CreateVirtualizer(leftPanel, {
        name = "TextureTabListScroll",
        rowHeight = tab.listRowH,
        getRowHeight = function()
            return tab.listRowH
        end,
        minRowHeight = 12,
        numVisibleRows = NUM_ROWS,
        getCount = function() return BR:GetFilteredCount() end,
        getEntry = function(idx) return BR:GetFilteredEntry(idx) end,
        onSelect = function(idx) applyListSelection(tab, idx) end,
        rowInset = barW,
        createRow = function(content)
            local btn = CreateFrame("Button", nil, content)
            btn:SetHeight(tab.listRowH)
            local fs = OneWoW_GUI:CreateFS(btn, 12)
            btn:SetFontString(fs)
            fs:SetJustifyH("LEFT")
            fs:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
            placeListBookmarkIcon(btn, tab.listRowH)
            return btn
        end,
        bindRow = function(btn, _, entry, state)
            local label = entry.displayName or entry.atlasName or "-"
            if entry.kind == "atlas" and entry.textureKey then
                label = entry.atlasName
            end
            local bookmarks = ns.db.global.textureBookmarks
            local showBm = false
            if entry.kind == "atlas" and entry.atlasName and bookmarks[entry.atlasName] then
                showBm = true
            elseif entry.kind == "texture" and entry.textureKey and BR:TextureHasBookmarkedAtlas(entry.textureKey, bookmarks) then
                showBm = true
            end
            placeListBookmarkIcon(btn, tab.listRowH)
            if showBm then
                btn.bookmarkIcon:SetTexture(BOOKMARK_ICON_PATH)
                btn.bookmarkIcon:Show()
            else
                btn.bookmarkIcon:Hide()
            end
            btn:SetText(label)
            local fs = btn:GetFontString()
            if fs then
                OneWoW_GUI:ApplyFont(fs, 12)
                OneWoW_GUI:BindThemeColor(fs, "text", state.selected and "TEXT_ACCENT" or "TEXT_PRIMARY")
            end
            btn._tooltipFullText = label
            styleListButtonText(btn)
        end,
        enableKeyboardNav = true,
        focusCompetitor = searchBox,
    })
    tab.virtualizedList = listAPI
    tab.listScroll = listAPI.listScroll
    tab.searchBox = searchBox

    local rightPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    tab.rightPanel = rightPanel

    OneWoW_GUI:CreateVerticalPaneResizer({
        parent = tab,
        leftPanel = leftPanel,
        rightPanel = rightPanel,
        dividerWidth = DIV_W,
        leftMinWidth = LEFT_MIN,
        rightMinWidth = RIGHT_MIN,
        splitPadding = SPLIT_PAD,
        bottomOuterInset = pad,
        rightOuterInset = pad,
        resizeCap = DU.MAIN_FRAME_RESIZE_CAP or 0.95,
        mainFrame = ns.UI.mainFrame,
        onWidthChanged = function(w)
            ns.db.global.textureBrowserLeftPaneWidth = w
        end,
    })

    local previewHeader = OneWoW_GUI:CreateLayoutFrame(rightPanel)
    previewHeader:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -pad)
    previewHeader:SetPoint("TOPRIGHT", rightPanel, "TOPRIGHT", -pad, -pad)
    previewHeader:SetHeight(btnH)
    tab.previewHeader = previewHeader

    local zoomInBtn = OneWoW_GUI:CreateFitTextButton(previewHeader, {
        text = L["BTN_ZOOM_IN"],
        height = btnH,
        onClick = function()
            if BR:GetViewMode() == BR.VIEW_TEXTURE then
                tab.textureUserZoomed = true
            end
            tab.zoomLevel = (tab.zoomLevel or 1) * ZOOM_IN
            if BR:GetViewMode() == BR.VIEW_TEXTURE then
                layoutSheetPreview(tab)
            else
                layoutAtlasSoloFrame(tab)
                refreshZoomPercentDisplay(tab)
            end
        end,
    })
    zoomInBtn:SetPoint("TOPRIGHT", previewHeader, "TOPRIGHT", 0, 0)

    local zoomOutBtn = OneWoW_GUI:CreateFitTextButton(previewHeader, {
        text = L["BTN_ZOOM_OUT"],
        height = btnH,
        onClick = function()
        if BR:GetViewMode() == BR.VIEW_TEXTURE then
            tab.textureUserZoomed = true
        end
        tab.zoomLevel = (tab.zoomLevel or 1) * ZOOM_OUT
        local zmin = DU.TEXTURE_ZOOM_MIN or 0.03
        tab.zoomLevel = max(zmin, tab.zoomLevel)
        if BR:GetViewMode() == BR.VIEW_TEXTURE then
            layoutSheetPreview(tab)
        else
            layoutAtlasSoloFrame(tab)
            refreshZoomPercentDisplay(tab)
        end
    end,
    })
    zoomOutBtn:SetPoint("RIGHT", zoomInBtn, "LEFT", -xs, 0)

    local resetBtn = OneWoW_GUI:CreateFitTextButton(previewHeader, {
        text = RESET,
        height = btnH,
        onClick = function()
        if BR:GetViewMode() == BR.VIEW_TEXTURE then
            tab.textureUserZoomed = false
            tab.sheetPanX, tab.sheetPanY = 0, 0
            tab._sheetPanActive = false
            tab._sheetPanDragged = false
            local z = computeFitZoom(tab)
            if z then
                tab.zoomLevel = z
            else
                tab.zoomLevel = 1
            end
            layoutSheetPreview(tab)
        else
            tab.zoomLevel = 1
            layoutAtlasSoloFrame(tab)
            refreshZoomPercentDisplay(tab)
        end
    end,
    })
    resetBtn:SetPoint("RIGHT", zoomOutBtn, "LEFT", -xs, 0)
    tab.resetBtn = resetBtn
    tab.zoomInBtn = zoomInBtn
    tab.zoomOutBtn = zoomOutBtn

    tab.nameText = OneWoW_GUI:CreateFS(previewHeader, 16)
    tab.nameText:SetPoint("TOPLEFT", previewHeader, "TOPLEFT", 0, 0)
    tab.nameText:SetPoint("TOPRIGHT", resetBtn, "TOPLEFT", -pad, 0)
    tab.nameText:SetJustifyH("LEFT")
    tab.nameText:SetJustifyV("TOP")
    tab.nameText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(tab.nameText, "text", "TEXT_PRIMARY")

    function tab:SyncPreviewHeader()
        local textH = self.nameText:GetStringHeight()
        if not textH or textH < 1 then
            textH = btnH
        end
        local buttonH = zoomInBtn:GetHeight() or btnH
        local h = max(textH, buttonH)
        if abs((previewHeader:GetHeight() or 0) - h) > 0.5 then
            previewHeader:SetHeight(h)
        end
    end
    previewHeader:HookScript("OnSizeChanged", function()
        if tab._syncingHeader then return end
        tab._syncingHeader = true
        tab:SyncPreviewHeader()
        tab._syncingHeader = false
    end)
    setPreviewTitle(tab, "")

    local previewWell = OneWoW_GUI:CreateFrame(rightPanel, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    tab.previewWell = previewWell

    local previewClip = OneWoW_GUI:CreateLayoutFrame(previewWell)
    previewClip:SetPoint("TOPLEFT", previewWell, "TOPLEFT", pad, -pad)
    previewClip:SetPoint("BOTTOMRIGHT", previewWell, "BOTTOMRIGHT", -pad, pad)
    previewClip:SetClipsChildren(true)
    tab.previewClip = previewClip
    previewClip:HookScript("OnSizeChanged", function()
        if BR:GetViewMode() ~= BR.VIEW_TEXTURE then return end
        if not tab.selectedTextureKey then return end
        local oldFit = tab._lastFitZoom
        local newFit = computeFitZoom(tab)
        if oldFit and newFit and oldFit > 0 and tab.zoomLevel then
            tab.zoomLevel = tab.zoomLevel * (newFit / oldFit)
        elseif newFit then
            local mult = DU.TEXTURE_SHEET_INITIAL_ZOOM_MULTIPLIER or 0.8
            tab.zoomLevel = newFit * mult
        end
        tab._lastFitZoom = newFit
        layoutSheetPreview(tab)
    end)

    tab.previewSheetHost = OneWoW_GUI:CreateLayoutFrame(previewClip)
    tab.previewSheetHost:SetAllPoints(previewClip)
    tab.previewSheetHost:EnableMouse(true)
    tab.previewSheetHost:SetScript("OnMouseDown", function(_, btn)
        beginSheetPanDrag(tab, btn)
    end)

    tab.sheetFrame = OneWoW_GUI:CreateLayoutFrame(tab.previewSheetHost)
    tab.sheetFrame:SetPoint("CENTER", tab.previewSheetHost, "CENTER", 0, 0)
    tab.sheetFrame:EnableMouse(true)
    tab.sheetFrame:SetScript("OnMouseDown", function(_, btn)
        beginSheetPanDrag(tab, btn)
    end)

    tab.sheetTexture = tab.sheetFrame:CreateTexture(nil, "ARTWORK")
    tab.sheetTexture:SetAllPoints()
    tab.sheetOverlays = {}
    tab.sheetOverlayFree = {}

    tab.previewSheetHost:EnableMouseWheel(true)
    tab.previewSheetHost:SetScript("OnMouseWheel", function(_, delta)
        tab.textureUserZoomed = true
        if delta > 0 then
            tab.zoomLevel = (tab.zoomLevel or 1) * ZOOM_IN
        else
            tab.zoomLevel = (tab.zoomLevel or 1) * ZOOM_OUT
            tab.zoomLevel = max(DU.TEXTURE_ZOOM_MIN or 0.03, tab.zoomLevel)
        end
        layoutSheetPreview(tab)
    end)

    tab.previewAtlasHost = OneWoW_GUI:CreateLayoutFrame(previewClip)
    -- Match sheet host geometry so the solo preview has a non-zero layout rect (CENTER-only parent can size to 0).
    tab.previewAtlasHost:SetAllPoints(previewClip)
    tab.previewAtlasHost:Hide()
    tab.atlasSoloFrame = OneWoW_GUI:CreateLayoutFrame(tab.previewAtlasHost)
    tab.atlasSoloFrame:SetSize(DU.TEXTURE_PREVIEW_BASE_SIZE or 256, DU.TEXTURE_PREVIEW_BASE_SIZE or 256)
    tab.atlasSoloFrame:SetPoint("CENTER", tab.previewAtlasHost, "CENTER", 0, 0)
    tab.atlasSoloTexture = tab.atlasSoloFrame:CreateTexture(nil, "ARTWORK")
    tab.atlasSoloTexture:SetAllPoints()

    tab.previewAtlasHost:EnableMouse(true)
    tab.previewAtlasHost:SetScript("OnMouseUp", function(_, button)
        if button ~= "LeftButton" then
            return
        end
        local now = GetTime()
        if (now - (tab._atlasSoloClickTime or 0)) <= COLLECT_DOUBLE_CLICK then
            if tab.selectedAtlasName then
                toggleCollectedName(tab, tab.selectedAtlasName)
            end
            tab._atlasSoloClickTime = 0
        else
            tab._atlasSoloClickTime = now
        end
    end)
    tab.previewAtlasHost:EnableMouseWheel(true)
    tab.previewAtlasHost:SetScript("OnMouseWheel", function(_, delta)
        if delta > 0 then
            tab.zoomLevel = (tab.zoomLevel or 1) * ZOOM_IN
        else
            tab.zoomLevel = (tab.zoomLevel or 1) * ZOOM_OUT
            tab.zoomLevel = max(DU.TEXTURE_ZOOM_MIN or 0.03, tab.zoomLevel)
        end
        layoutAtlasSoloFrame(tab)
        refreshZoomPercentDisplay(tab)
    end)

    local labelHost = OneWoW_GUI:CreateLayoutFrame(previewWell)
    labelHost:SetAllPoints(previewClip)
    labelHost:EnableMouse(false)
    labelHost:SetFrameLevel(previewClip:GetFrameLevel() + 30)

    local uvLabel = OneWoW_GUI:CreateFS(labelHost, 12)
    uvLabel:SetPoint("BOTTOMLEFT", labelHost, "BOTTOMLEFT", pad, xs)
    OneWoW_GUI:BindThemeColor(uvLabel, "text", "TEXT_MUTED")
    tab.uvCursorLabel = uvLabel

    tab.zoomPctLabel = OneWoW_GUI:CreateFS(labelHost, 12)
    tab.zoomPctLabel:SetPoint("BOTTOMRIGHT", labelHost, "BOTTOMRIGHT", -pad, xs)
    tab.zoomPctLabel:SetJustifyH("RIGHT")
    OneWoW_GUI:BindThemeColor(tab.zoomPctLabel, "text", "TEXT_MUTED")
    tab.zoomPctLabel:SetText("")

    tab.manualPanel = OneWoW_GUI:CreateLayoutFrame(rightPanel)
    tab.manualPanel:SetHeight(btnH)
    tab.manualPanel:Hide()

    local manualEdit = OneWoW_GUI:CreateEditBox(tab.manualPanel, {
        width = OneWoW_GUI.Constants.GUI.SEARCH_WIDTH,
        height = btnH,
        placeholderText = L["TEXTURE_MANUAL_PLACEHOLDER"],
    })

    local manualApply = OneWoW_GUI:CreateFitTextButton(tab.manualPanel, {
        text = APPLY,
        height = btnH,
        onClick = function()
        local path = strtrim(manualEdit:GetSearchText() or "")
        if path == "" then return end

        BR:EnsureIndices()
        tab.atlasSoloTexture:ClearAllPoints()
        tab.atlasSoloTexture:SetAllPoints(tab.atlasSoloFrame)

        if tab.atlasSoloTexture:SetAtlas(path, true) then
            tab.previewSheetHost:Hide()
            tab.previewAtlasHost:Show()
            syncPreviewInteraction(tab)
            releaseOverlays(tab)
            setPreviewTitle(tab, path)
            tab.selectedAtlasName = path
            tab.sheetSelectionHighlightSuppressed = false
            tab.selectedTextureKey = BR.atlasPrimaryTexture and BR.atlasPrimaryTexture[path] or nil
            tab.selectedListIndex = nil
            tab.zoomLevel = tab.zoomLevel or 1
            layoutAtlasSoloFrame(tab)
            if tab.virtualizedList then tab.virtualizedList.SetSelectedIndex(nil) end
            updateDetailPanel(tab)
            return
        end

        -- Texture path / file id string: use the same sheet preview as "By sheet" (solo quad was easy to miss or parent-sized to 0).
        tab.previewAtlasHost:Hide()
        tab.previewSheetHost:Show()
        tab.selectedAtlasName = nil
        tab.selectedListIndex = nil
        local texKey = path:gsub("\\", "/")
        showTextureSheet(tab, texKey)
        if tab.virtualizedList then tab.virtualizedList.SetSelectedIndex(nil) end
        updateDetailPanel(tab)
    end,
    })
    manualApply:SetPoint("TOPRIGHT", tab.manualPanel, "TOPRIGHT", 0, 0)
    manualEdit:SetPoint("TOPLEFT", tab.manualPanel, "TOPLEFT", 0, 0)
    manualEdit:SetPoint("RIGHT", manualApply, "LEFT", -xs, 0)

    local COLLECT_H = DU.TEXTURE_COLLECTED_PANE_HEIGHT or 96

    local collectedPanel = OneWoW_GUI:CreateFrame(rightPanel, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = COLLECT_H,
    })
    tab.collectedPanel = collectedPanel

    tab.collectedHeader = OneWoW_GUI:CreateFS(collectedPanel, 12)
    tab.collectedHeader:SetJustifyH("LEFT")
    tab.collectedHeader:SetJustifyV("MIDDLE")
    tab.collectedHeader:SetWordWrap(false)
    tab.collectedHeader:SetText(COLLECTED)
    OneWoW_GUI:BindThemeColor(tab.collectedHeader, "text", "TEXT_PRIMARY")

    local collectedClearBtn = OneWoW_GUI:CreateFitTextButton(collectedPanel, {
        text = L["CLEAR"],
        height = btnH,
        onClick = function()
            if not tab._clearCollectedConfirm then
                tab._clearCollectedConfirm = OneWoW_GUI:CreateConfirmDialog({
                    name = "OneWoW_DevTool_ClearCollected",
                    title = L["ADDON_TITLE"],
                    message = L["DEVTOOL_CONFIRM_CLEAR_COLLECTED"],
                    buttons = {
                        {
                            text = L["CLEAR"],
                            danger = true,
                            onClick = function(d)
                                d:Hide()
                                clearCollectedNames(tab)
                            end,
                        },
                        { text = CANCEL, onClick = function(d) d:Hide() end },
                    },
                })
            end
            tab._clearCollectedConfirm.frame:Show()
        end,
    })

    local collectedCopyBtn = OneWoW_GUI:CreateFitTextButton(collectedPanel, {
        text = L["COPY_DEFAULT_TITLE"],
        height = btnH,
        onClick = function()
            copyCollectedNames(tab)
        end,
    })

    tab.collectedCopyBtn = collectedCopyBtn
    tab.collectedClearBtn = collectedClearBtn

    local collectedScroll, collectedContent = OneWoW_GUI:CreateScrollFrame(collectedPanel, {})
    collectedScroll:ClearAllPoints()
    collectedScroll:HookScript("OnSizeChanged", function(_, w)
        collectedContent:SetWidth(w)
        refreshCollectedPanel(tab)
    end)

    tab.collectedScroll = collectedScroll
    tab.collectedText = OneWoW_GUI:CreateFS(collectedContent, 12)
    tab.collectedText:SetPoint("TOPLEFT", collectedContent, "TOPLEFT", 0, 0)
    tab.collectedText:SetJustifyH("LEFT")
    tab.collectedText:SetJustifyV("TOP")
    tab.collectedText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(tab.collectedText, "text", "TEXT_MUTED")

    local infoPanel = OneWoW_GUI:CreateFrame(rightPanel, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    tab.infoPanel = infoPanel

    local infoScroll, infoContent = OneWoW_GUI:CreateScrollFrame(infoPanel, {})
    infoScroll:ClearAllPoints()
    infoScroll:SetPoint("TOPLEFT", infoPanel, "TOPLEFT", barW, -pad)
    infoScroll:SetPoint("BOTTOMRIGHT", infoPanel, "BOTTOMRIGHT", 0, pad)
    infoScroll:HookScript("OnSizeChanged", function(_, w)
        infoContent:SetWidth(w)
        updateDetailPanel(tab)
    end)

    tab.infoScroll = infoScroll
    tab.infoText = OneWoW_GUI:CreateFS(infoContent, 12)
    tab.infoText:SetPoint("TOPLEFT", infoContent, "TOPLEFT", 0, 0)
    tab.infoText:SetJustifyH("LEFT")
    tab.infoText:SetJustifyV("TOP")
    tab.infoText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(tab.infoText, "text", "TEXT_PRIMARY")

    local copyRowLabel = OneWoW_GUI:CreateFS(rightPanel, 14)
    copyRowLabel:SetText(L["FONT_COPY_ROW_LABEL"])
    copyRowLabel:SetJustifyH("LEFT")
    copyRowLabel:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(copyRowLabel, "text", "TEXT_ACCENT")

    local copyNameBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = NAME,
        height = btnH,
        onClick = function()
            local s = tab.selectedAtlasName or tab.selectedTextureKey
            if s then
                ns:CopyToClipboard(tostring(s))
            end
        end,
    })

    local copySnippetBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["FONT_BTN_COPY_SNIPPET"],
        height = btnH,
        onClick = function()
            if tab.selectedAtlasName then
                ns:CopyToClipboard(BR:GetSetAtlasSnippet(tab.selectedAtlasName))
            end
        end,
    })

    local copyCoordBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
        text = L["TEXTURE_BTN_COPY_COORDS"],
        height = btnH,
        onClick = function()
            if not tab.selectedAtlasName then return end
            local info = BR:ResolveAtlasInfo(tab.selectedAtlasName, tab.selectedTextureKey)
            if info then
                ns:CopyToClipboard(BR:GetCoordsCopyLine(info))
            end
        end,
    })

    tab.copyNameBtn = copyNameBtn
    tab.copySnippetBtn = copySnippetBtn
    tab.copyCoordBtn = copyCoordBtn

    local function blockHeight(title, button)
        local textH = title:GetStringHeight()
        if not textH or textH < 1 then
            textH = 14
        end
        local buttonH = button:GetHeight() or btnH
        return max(textH, buttonH) + pad * 2
    end

    layoutBottomPanels = function()
        tab:SyncPreviewHeader()
        local manualH = max(manualEdit:GetHeight() or btnH, manualApply:GetHeight() or btnH)
        tab.manualPanel:SetHeight(manualH)
        tab.manualPanel:ClearAllPoints()
        tab.manualPanel:SetPoint("TOPLEFT", previewWell, "BOTTOMLEFT", 0, -pad)
        tab.manualPanel:SetPoint("TOPRIGHT", previewWell, "BOTTOMRIGHT", 0, -pad)

        local copyH = blockHeight(copyRowLabel, copyNameBtn)
        copyRowLabel:ClearAllPoints()
        copyRowLabel:SetPoint("BOTTOMLEFT", rightPanel, "BOTTOMLEFT", pad, pad)
        copyNameBtn:ClearAllPoints()
        copyNameBtn:SetPoint("BOTTOMLEFT", copyRowLabel, "BOTTOMRIGHT", xs, 0)
        copySnippetBtn:ClearAllPoints()
        copySnippetBtn:SetPoint("LEFT", copyNameBtn, "RIGHT", xs, 0)
        copyCoordBtn:ClearAllPoints()
        copyCoordBtn:SetPoint("LEFT", copySnippetBtn, "RIGHT", xs, 0)

        tab.collectedHeader:ClearAllPoints()
        tab.collectedHeader:SetPoint("TOPLEFT", collectedPanel, "TOPLEFT", pad, -pad)
        collectedClearBtn:ClearAllPoints()
        collectedClearBtn:SetPoint("TOPRIGHT", collectedPanel, "TOPRIGHT", -pad, -pad)
        collectedCopyBtn:ClearAllPoints()
        collectedCopyBtn:SetPoint("RIGHT", collectedClearBtn, "LEFT", -xs, 0)
        tab.collectedHeader:SetPoint("RIGHT", collectedCopyBtn, "LEFT", -xs, 0)

        local headerH = blockHeight(tab.collectedHeader, collectedClearBtn)
        local collectH = max(COLLECT_H, headerH + (tab.listRowH or btnH) + pad)
        local infoMin = (tab.listRowH or btnH) * 4 + pad * 2
        local stack = copyH + collectH + pad + infoMin + pad
        local designed = DU.TEXTURE_PREVIEW_BOTTOM_RESERVE
        local reserve = stack
        if type(designed) == "number" and designed > reserve then
            reserve = designed
        end

        previewWell:ClearAllPoints()
        previewWell:SetPoint("TOPLEFT", previewHeader, "BOTTOMLEFT", 0, -pad)
        previewWell:SetPoint("TOPRIGHT", previewHeader, "BOTTOMRIGHT", 0, -pad)
        previewWell:SetPoint("BOTTOM", rightPanel, "BOTTOM", 0, reserve)

        collectedPanel:ClearAllPoints()
        collectedPanel:SetPoint("LEFT", previewWell, "LEFT", 0, 0)
        collectedPanel:SetPoint("RIGHT", previewWell, "RIGHT", 0, 0)
        collectedPanel:SetPoint("BOTTOM", rightPanel, "BOTTOM", 0, copyH)
        collectedPanel:SetHeight(collectH)

        collectedScroll:ClearAllPoints()
        collectedScroll:SetPoint("TOPLEFT", collectedPanel, "TOPLEFT", barW, -headerH)
        collectedScroll:SetPoint("BOTTOMRIGHT", collectedPanel, "BOTTOMRIGHT", 0, pad)

        infoPanel:ClearAllPoints()
        if tab.manualPanel:IsShown() then
            infoPanel:SetPoint("TOPLEFT", tab.manualPanel, "BOTTOMLEFT", 0, -pad)
            infoPanel:SetPoint("TOPRIGHT", tab.manualPanel, "BOTTOMRIGHT", 0, -pad)
        else
            infoPanel:SetPoint("TOPLEFT", previewWell, "BOTTOMLEFT", 0, -pad)
            infoPanel:SetPoint("TOPRIGHT", previewWell, "BOTTOMRIGHT", 0, -pad)
        end
        infoPanel:SetPoint("BOTTOMLEFT", collectedPanel, "TOPLEFT", 0, pad)
        infoPanel:SetPoint("BOTTOMRIGHT", collectedPanel, "TOPRIGHT", 0, pad)
    end

    layoutBottomPanels()
    refreshCollectedPanel(tab)

    tab:SetScript("OnShow", function()
        local rowH = measureListRow()
        if rowH ~= tab.listRowH then
            tab.listRowH = rowH
            if tab.virtualizedList then
                tab.virtualizedList.Refresh()
            end
        end
        layoutBottomPanels()
        syncPreviewInteraction(tab)
    end)

    tab:SetScript("OnHide", function()
        stopPreviewInteraction(tab)
        if tab._filterTicker then
            tab._filterTicker:Cancel()
            tab._filterTicker = nil
        end
    end)

    function tab:Reflow()
        self.listRowH = self.measureListRow()
        if self.virtualizedList then
            self.virtualizedList.Refresh()
        end
        setPreviewTitle(self, self.nameText:GetText() or "")
        layoutBottomPanels()
        refreshCollectedPanel(self)
        updateDetailPanel(self)
    end

    function tab:Teardown()
        stopPreviewInteraction(self)
        if self._filterTicker then
            self._filterTicker:Cancel()
            self._filterTicker = nil
        end
        if ns.TextureBrowserTab == self then
            ns.TextureBrowserTab = nil
        end
    end

    ns.TextureBrowserTab = tab

    ns.UI.TextureTab_RefreshList(tab)
    if BR:GetFilteredCount() > 0 then
        tab.virtualizedList.SetSelectedIndex(1)
    else
        updateDetailPanel(tab)
    end
    syncPreviewInteraction(tab)
    ns.UI.TextureTab_RefreshToolbarButtons(tab)

    return tab
end
