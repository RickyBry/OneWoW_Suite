-- ============================================================================
-- Minimap Addon Collector: addons dialog
-- ============================================================================
-- Right-click on the collector icon opens this window. OneWoW units sit first,
-- then the other addons on this character. Click a row to open that addon.
-- Right-click a row that has a minimap button to send the icon to the
-- collector, the map, or hide it.
-- ============================================================================

local _, ns = ...
local MinimapButtonsModule, L = ns.ModuleRegistry:Current()
if not MinimapButtonsModule then return end

local OneWoW_GUI = OneWoW_GUI

local DIALOG_NAME = "OneWoW_QoL_MMBtnAddons"
local DIALOG_W, DIALOG_H = 500, 600
local SEARCH_H = 26
local FILTER_H = 36
local ROW_GAP = 4
local HEAD_H = 22

local dialog
local searchBox
local filterBar
local filterChecks = {}
local listContent
local scrollFrame
local rowPool = {}
local headerPool = {}
local dividerPool = {}
local searchFilter = ""
local emptyText

local function CleanText(s)
    s = tostring(s or "")
    s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", "")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    return s
end

local function MatchesFilter(entry, filter)
    if filter == "" then
        return true
    end
    local hay = (entry.title or "") .. " " .. (entry.name or "") .. " " .. (entry.notes or "")
    return hay:lower():find(filter, 1, true) ~= nil
end

local function IsDatabaseAddon(name)
    if name:sub(1, 13) == "OneWoW_CatDB_" then
        return true
    end
    if name:sub(1, 18) == "OneWoW_AltTracker_" then
        return true
    end
    local pack = C_AddOns.GetAddOnMetadata(name, "X-OneWoW-CatDB")
    return pack ~= nil and pack ~= ""
end

local function PanelShows(entry)
    local s = MinimapButtonsModule.GetSettings()
    if entry.database then
        if s.panelShow1WDatabase ~= true then
            return false
        end
    elseif entry.suite then
        if s.panelShow1W == false then
            return false
        end
    end
    if s.panelShowDisabled ~= true and not entry.enabled and not entry.loadError then
        return false
    end
    return true
end

local function ButtonForAddon(addonName)
    local known = MinimapButtonsModule:GetKnownButtons()
    local ldb = "LibDBIcon10_" .. addonName
    local fallback
    for _, info in ipairs(known) do
        if info.seen then
            if info.name == ldb then
                return info
            end
            if not fallback then
                local display = (info.displayName or ""):lower()
                local frame = (info.name or ""):lower()
                local key = addonName:lower()
                if display == key or frame:find(key, 1, true) then
                    fallback = info
                end
            end
        end
    end
    return fallback
end

local function PlacementLabel(pref)
    if pref == "map" then
        return L["MMBTNS_ICONS_MAP"]
    end
    if pref == "hide" then
        return HIDE
    end
    if pref == "mini" then
        return L["MMBTNS_ICONS_MINI"]
    end
    return L["MMBTNS_PANEL_NO_BUTTON"]
end

local function StatusLabel(entry)
    if entry.loadError then
        return L["MMBTNS_PANEL_LOAD_ERROR"]
    end
    if entry.outOfDate then
        return L["MMBTNS_PANEL_OUT_OF_DATE"]
    end
    if entry.loaded then
        return L["FEATURE_ENABLED"]
    end
    return L["FEATURE_DISABLED"]
end

local function SuiteIcon(addonName)
    if addonName == "OneWoW" then
        return OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"))
    end
    local info = OneWoW:GetFeatureIcon(addonName)
    if info and info.texture then
        return info.texture
    end
    return OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"))
end

local function AddonIcon(name, buttonInfo)
    local meta = C_AddOns.GetAddOnMetadata(name, "IconTexture")
    if meta and meta ~= "" then
        return meta
    end
    if buttonInfo then
        local frame = MinimapButtonsModule:FindButtonFrame(buttonInfo.name)
        if frame then
            local tex = frame.icon or frame._icon
            if tex and tex.GetTexture then
                local art = tex:GetTexture()
                if art then
                    return art
                end
            end
        end
    end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function OpenSuiteAddon(addonName)
    if addonName == "OneWoW" then
        OneWoW.UI:Toggle()
        return true
    end
    local entries = OneWoW:GetMinimapEntries()
    for _, item in ipairs(entries) do
        if item.addon == addonName then
            if item.callback then
                item.callback()
                return true
            end
            if item.tabKey then
                OneWoW.UI:Show(item.tabKey, item.subTabKey)
                return true
            end
        end
    end
    local companions = OneWoW:GetLoadedComponents()
    for _, comp in ipairs(companions) do
        if comp.addon == addonName and comp.cmd then
            local want = comp.cmd:lower()
            for key in pairs(SlashCmdList) do
                for i = 1, 10 do
                    local slash = SlashCmdList[key] and _G["SLASH_" .. key .. i]
                    if slash and slash:lower() == want then
                        SlashCmdList[key]("")
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function OpenOtherAddon(entry)
    if entry.button then
        local frame = MinimapButtonsModule:FindButtonFrame(entry.button.name)
        if frame then
            MinimapButtonsModule:ClickButtonFrame(frame, "LeftButton")
            return true
        end
    end
    local compartment = C_AddOns.GetAddOnMetadata(entry.name, "AddonCompartmentFunc")
    if compartment and compartment ~= "" then
        local fn = _G[compartment]
        if type(fn) == "function" then
            fn("LeftButton")
            return true
        end
    end
    return false
end

local function CollectEntries()
    local suite, other = {}, {}
    local player = UnitName("player")
    local count = C_AddOns.GetNumAddOns()
    for i = 1, count do
        local name = C_AddOns.GetAddOnName(i)
        if name and name:sub(1, 9) ~= "Blizzard_" then
            local _, title, notes, _, reason = C_AddOns.GetAddOnInfo(name)
            local _, loaded = C_AddOns.IsAddOnLoaded(name)
            local enabled = C_AddOns.GetAddOnEnableState(name, player) ~= Enum.AddOnEnableState.None
            local button = ButtonForAddon(name)
            local entry = {
                name = name,
                title = CleanText(title ~= "" and title or name),
                notes = CleanText(notes),
                version = C_AddOns.GetAddOnMetadata(name, "Version") or "",
                loaded = loaded == true,
                enabled = enabled,
                loadError = C_AddOns.DoesAddOnHaveLoadError(name),
                outOfDate = reason == "INTERFACE_VERSION",
                button = button,
                suite = name == "OneWoW" or name:sub(1, 7) == "OneWoW_",
                database = IsDatabaseAddon(name),
            }
            if entry.suite then
                entry.icon = SuiteIcon(name)
                suite[#suite + 1] = entry
            else
                entry.icon = AddonIcon(name, button)
                other[#other + 1] = entry
            end
        end
    end
    local function byTitle(a, b)
        local at, bt = a.title:lower(), b.title:lower()
        if at == bt then
            return a.name < b.name
        end
        return at < bt
    end
    sort(suite, byTitle)
    sort(other, byTitle)
    return suite, other
end

local function HideUnused(pool, used)
    for i = used + 1, #pool do
        pool[i]:Hide()
    end
end

local function EnsureHeader(i)
    if headerPool[i] then
        return headerPool[i]
    end
    local fs = OneWoW_GUI:CreateFS(listContent, 12)
    fs:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_SECONDARY")
    headerPool[i] = fs
    return fs
end

local function EnsureDivider(i)
    if dividerPool[i] then
        return dividerPool[i]
    end
    local line = listContent:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    OneWoW_GUI:BindThemeColor(line, "texture", "BORDER_SUBTLE")
    dividerPool[i] = line
    return line
end

local function ShowRowTip(row)
    local entry = row._entry
    if not entry then
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    local ar, ag, ab = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
    local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
    local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
    GameTooltip:AddLine(entry.title, ar, ag, ab)
    if entry.version ~= "" then
        GameTooltip:AddLine(entry.version, sr, sg, sb)
    end
    GameTooltip:AddLine(StatusLabel(entry), sr, sg, sb)
    if entry.notes ~= "" then
        GameTooltip:AddLine(entry.notes, mr, mg, mb, true)
    end
    if entry.button then
        GameTooltip:AddLine(PlacementLabel(entry.button.pref), mr, mg, mb)
        GameTooltip:AddLine(L["MMBTNS_PANEL_ROW_HINT_BUTTON"], mr, mg, mb, true)
    else
        GameTooltip:AddLine(L["MMBTNS_PANEL_ROW_HINT"], mr, mg, mb, true)
    end
    GameTooltip:Show()
end

local function OpenEntry(entry)
    local opened
    if entry.suite then
        opened = OpenSuiteAddon(entry.name)
    else
        opened = OpenOtherAddon(entry)
    end
    if opened then
        MinimapButtonsModule:HideAddonPanel()
        return
    end
    GameTooltip:Hide()
    if dialog and dialog.frame then
        GameTooltip:SetOwner(dialog.frame, "ANCHOR_TOP")
        local wr, wg, wb = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
        GameTooltip:AddLine(L["MMBTNS_PANEL_NOTHING"], wr, wg, wb, true)
        GameTooltip:Show()
    end
end

local function RowMenu(row)
    local entry = row._entry
    if not entry or not entry.button then
        return
    end
    local frameName = entry.button.name
    OneWoW_GUI:ShowContextMenu(row, {
        { kind = "title", label = entry.title },
        { label = L["MMBTNS_ICONS_MINI"], action = function()
            MinimapButtonsModule:ApplyButtonPref(frameName, "mini")
            MinimapButtonsModule:RefreshAddonPanel()
        end },
        { label = L["MMBTNS_ICONS_MAP"], action = function()
            MinimapButtonsModule:ApplyButtonPref(frameName, "map")
            MinimapButtonsModule:RefreshAddonPanel()
        end },
        { label = HIDE, action = function()
            MinimapButtonsModule:ApplyButtonPref(frameName, "hide")
            MinimapButtonsModule:RefreshAddonPanel()
        end },
    })
end

local function EnsureRow(i)
    if rowPool[i] then
        return rowPool[i]
    end
    local row = OneWoW_GUI:CreateListingRow(listContent, {
        linesSize = 2,
        texts = { "", "" },
        iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark",
        statusDot = true,
        rightText = " ",
        zebraIndex = i,
        onClick = function(myself, button)
            if button == "RightButton" then
                return
            end
            OpenEntry(myself._entry)
        end,
        contextMenu = RowMenu,
        onEnter = ShowRowTip,
        onLeave = function()
            GameTooltip:Hide()
        end,
    })
    rowPool[i] = row
    return row
end

local function PlaceHeader(index, y, text)
    local fs = EnsureHeader(index)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", listContent, "TOPLEFT", 4, y)
    fs:SetText(text)
    fs:Show()
    local line = EnsureDivider(index)
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", listContent, "TOPLEFT", 4, y - 16)
    line:SetPoint("TOPRIGHT", listContent, "TOPRIGHT", -4, y - 16)
    line:Show()
    return y - HEAD_H
end

local function PaintRow(row, entry, y)
    row._entry = entry
    row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, y)
    row:SetPoint("TOPRIGHT", listContent, "TOPRIGHT", 0, y)
    row:SetText(1, entry.title)
    local detail = StatusLabel(entry)
    if entry.button then
        detail = detail .. "  |  " .. PlacementLabel(entry.button.pref)
    end
    row:SetText(2, detail)
    row:SetIcon(entry.icon)
    row:SetDot(entry.loaded and not entry.loadError)
    row:SetRightText(entry.version ~= "" and entry.version or "")
    row:Show()
end

function MinimapButtonsModule:RefreshAddonPanel()
    if not dialog or not dialog.frame:IsShown() or not listContent then
        return
    end
    local suite, other = CollectEntries()
    local filter = searchFilter:lower()
    local y = -4
    local rowIndex, headIndex = 0, 0
    local rowH = OneWoW_GUI:ListingRowCreateHeight({
        linesSize = 2,
        iconTexture = true,
    })

    local function addSection(title, list)
        local shown = {}
        for _, entry in ipairs(list) do
            if PanelShows(entry) and MatchesFilter(entry, filter) then
                shown[#shown + 1] = entry
            end
        end
        if #shown == 0 then
            return
        end
        headIndex = headIndex + 1
        y = PlaceHeader(headIndex, y, title)
        for _, entry in ipairs(shown) do
            rowIndex = rowIndex + 1
            local row = EnsureRow(rowIndex)
            row:ClearAllPoints()
            PaintRow(row, entry, y)
            y = y - rowH - ROW_GAP
        end
        y = y - 8
    end

    addSection(L["MMBTNS_PANEL_ONEWOW"], suite)
    addSection(ADDONS, other)
    HideUnused(rowPool, rowIndex)
    HideUnused(headerPool, headIndex)
    HideUnused(dividerPool, headIndex)
    if emptyText then
        emptyText:SetShown(rowIndex == 0)
        if rowIndex == 0 then
            y = y - 28
        end
    end
    listContent:SetHeight(math.max(1, math.abs(y) + 8))
end

local function SyncFilterChecks()
    local s = MinimapButtonsModule.GetSettings()
    if filterChecks.show1W then
        filterChecks.show1W:SetChecked(s.panelShow1W ~= false)
    end
    if filterChecks.showDatabase then
        filterChecks.showDatabase:SetChecked(s.panelShow1WDatabase == true)
    end
    if filterChecks.showDisabled then
        filterChecks.showDisabled:SetChecked(s.panelShowDisabled == true)
    end
end

local function LayoutFilterBar()
    if not filterBar then
        return
    end
    local pad = 10
    local gap = 14
    local inner = (filterBar:GetWidth() or DIALOG_W) - pad * 2
    local checks = { filterChecks.show1W, filterChecks.showDatabase, filterChecks.showDisabled }
    local widths = {}
    local total = 0
    for i, cb in ipairs(checks) do
        if cb then
            widths[i] = cb:GetMeasuredWidth()
            total = total + widths[i]
        end
    end
    total = total + gap * 2
    local rows = 1
    if total > inner then
        rows = 2
    end
    local wantH = rows == 1 and FILTER_H or (FILTER_H + 26)
    if math.abs((filterBar:GetHeight() or 0) - wantH) > 0.5 then
        filterBar:SetHeight(wantH)
    end
    local x = pad
    local y = -6
    for i, cb in ipairs(checks) do
        if cb then
            if rows == 2 and i == 3 then
                x = pad
                y = -32
            end
            cb:ClearAllPoints()
            cb:SetPoint("TOPLEFT", filterBar, "TOPLEFT", x, y)
            x = x + widths[i] + gap
        end
    end
    if scrollFrame and searchBox then
        scrollFrame:ClearAllPoints()
        scrollFrame:SetPoint("TOPLEFT", filterBar, "BOTTOMLEFT", 0, -8)
        scrollFrame:SetPoint("BOTTOMRIGHT", dialog.contentFrame, "BOTTOMRIGHT", -10, 10)
    end
end

local function PlaceDialog()
    local frame = dialog.frame
    frame:ClearAllPoints()
    local hub = MinimapButtonsModule:GetHubButton()
    if hub and hub:IsShown() then
        frame:SetPoint("RIGHT", hub, "LEFT", -12, 0)
    else
        frame:SetPoint("CENTER")
    end
end

local function BuildDialog()
    dialog = OneWoW_GUI:GetOrCreateDialog({
        name = DIALOG_NAME,
        title = ADDONS,
        width = DIALOG_W,
        height = DIALOG_H,
        showBrand = true,
        buttons = {
            {
                text = L["OPEN_SETTINGS"],
                onClick = function()
                    MinimapButtonsModule:HideAddonPanel()
                    MinimapButtonsModule:OpenSettings()
                end,
            },
            {
                text = REFRESH,
                onClick = function()
                    MinimapButtonsModule:CollectAll()
                    MinimapButtonsModule:RefreshAddonPanel()
                end,
            },
            {
                text = L["MMBTNS_CONTEXT_LOCK"],
                onClick = function()
                    local s = MinimapButtonsModule.GetSettings()
                    s.locked = not s.locked
                    local lockBtn = dialog.buttons and dialog.buttons[3]
                    if lockBtn then
                        lockBtn:SetFitText(s.locked and L["UNLOCK_POSITION"] or L["MMBTNS_CONTEXT_LOCK"])
                    end
                end,
            },
        },
        relayout = function()
            LayoutFilterBar()
            MinimapButtonsModule:RefreshAddonPanel()
        end,
    }, function(result)
        local content = result.contentFrame
        searchBox = OneWoW_GUI:CreateEditBox(content, {
            height = SEARCH_H,
            placeholderText = L["SEARCH"],
            maxLetters = 40,
            onTextChanged = function(text)
                searchFilter = text or ""
                MinimapButtonsModule:RefreshAddonPanel()
            end,
        })
        searchBox:SetPoint("TOPLEFT", content, "TOPLEFT", 10, -10)
        searchBox:SetPoint("TOPRIGHT", content, "TOPRIGHT", -10, -10)

        filterBar = OneWoW_GUI:CreateFilterBar(content, {
            height = FILTER_H,
            anchorBelow = searchBox,
            offset = -8,
        })

        local function MakeFilterCheck(key, label, tip, settingKey)
            local cb = OneWoW_GUI:CreateCheckbox(filterBar, {
                label = label,
                checked = false,
                tooltipTitle = label,
                tooltipText = tip,
                onClick = function(myself)
                    MinimapButtonsModule.GetSettings()[settingKey] = myself:GetChecked() and true or false
                    MinimapButtonsModule:RefreshAddonPanel()
                end,
            })
            filterChecks[key] = cb
            return cb
        end

        MakeFilterCheck("show1W", L["MMBTNS_PANEL_SHOW_1W"], L["MMBTNS_PANEL_SHOW_1W_TIP"], "panelShow1W")
        MakeFilterCheck("showDatabase", L["MMBTNS_PANEL_SHOW_1W_DB"], L["MMBTNS_PANEL_SHOW_1W_DB_TIP"], "panelShow1WDatabase")
        MakeFilterCheck("showDisabled", L["MMBTNS_PANEL_SHOW_DISABLED"], L["MMBTNS_PANEL_SHOW_DISABLED_TIP"], "panelShowDisabled")
        filterBar:HookScript("OnSizeChanged", LayoutFilterBar)

        local createdScroll, scrollContent = OneWoW_GUI:CreateScrollFrame(content, {
            place = false,
        })
        scrollFrame = createdScroll
        scrollFrame:SetPoint("TOPLEFT", filterBar, "BOTTOMLEFT", 0, -8)
        scrollFrame:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -10, 10)
        listContent = scrollContent
        result.scrollFrame = scrollFrame

        emptyText = OneWoW_GUI:CreateFS(listContent, 12)
        emptyText:SetPoint("TOPLEFT", listContent, "TOPLEFT", 8, -12)
        emptyText:SetPoint("TOPRIGHT", listContent, "TOPRIGHT", -8, -12)
        emptyText:SetJustifyH("LEFT")
        emptyText:SetWordWrap(true)
        emptyText:SetText(L["MMBTNS_PANEL_EMPTY"])
        OneWoW_GUI:BindThemeColor(emptyText, "text", "TEXT_MUTED")
        emptyText:Hide()
    end)
end

function MinimapButtonsModule:HideAddonPanel()
    if dialog and dialog.frame then
        dialog.frame:Hide()
    end
    GameTooltip:Hide()
end

function MinimapButtonsModule:ShowAddonPanel()
    BuildDialog()
    MinimapButtonsModule:HideFlyouts()
    PlaceDialog()
    dialog.frame:Show()
    dialog.frame:Raise()
    local lockBtn = dialog.buttons and dialog.buttons[3]
    if lockBtn then
        local locked = MinimapButtonsModule.GetSettings().locked
        lockBtn:SetFitText(locked and L["UNLOCK_POSITION"] or L["MMBTNS_CONTEXT_LOCK"])
    end
    SyncFilterChecks()
    LayoutFilterBar()
    MinimapButtonsModule:CollectAll()
    MinimapButtonsModule:RefreshAddonPanel()
end

function MinimapButtonsModule:ToggleAddonPanel()
    if dialog and dialog.frame:IsShown() then
        MinimapButtonsModule:HideAddonPanel()
    else
        MinimapButtonsModule:ShowAddonPanel()
    end
end
