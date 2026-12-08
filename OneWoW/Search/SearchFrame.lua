-- ============================================================================
-- SearchFrame
-- ============================================================================
-- Hub title-bar search, and the keybind palette that uses the same list.
-- A row with a control acts on click. Alt-click still opens the section.
-- Catalog providers stay out of the section scan until a trigger word.
-- ============================================================================

local _, ns = ...

ns.Search = {}
local Search = ns.Search

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_SIMPLE = OneWoW_GUI.Constants.BACKDROP_SIMPLE
local BACKDROP_INNER = OneWoW_GUI.Constants.BACKDROP_INNER

local CreateFrame = CreateFrame
local ipairs = ipairs
local format = format
local tinsert, tremove, wipe = tinsert, tremove, wipe

local searchBox = nil
local resultsFrame = nil
local resultsScroll = nil
local resultsContent = nil
local palette = nil
local paletteBox = nil
local anchorBox = nil
local CloseAfterNav
local ShowPlaceholder
local rowPool = {}
local activeRows = {}
local shownRows = {}
local selectedIndex = 1
local pendingSearch = nil
local accentBar = nil

local PALETTE_W = 340
local VISIBLE_ROWS = 6
local TEXT_PAD = 6
local TEXT_GAP = 2
local ICON_SIZE = OneWoW_GUI.Constants.GUI.ENTRY_LIST_ICON_SIZE
local ROW_H = 36
local PAD = 4
local DEBOUNCE = 0.05
local MIN_CHARS = 2

--- Add or replace a leftover search row. Features that already RegisterModule /
--- Define do not need this.
---@param entry table
function Search:Register(entry)
    ns.SearchRegistry:Register(entry)
end

local function NavigateTo(entry)
    if CloseAfterNav then
        CloseAfterNav()
    end

    local nav = entry.nav
    if not nav then
        return
    end

    if nav.module then
        local gui = ns.UI
        gui:Show()
        C_Timer.After(DEBOUNCE, function()
            gui:SelectModuleTab(nav.module, nav.subtab)
            if nav.open then
                nav.open()
            end
        end)
        return
    end

    if nav.open then
        nav.open()
    end
end

local function ReleaseRows()
    for i = 1, #activeRows do
        local row = activeRows[i]
        row:Hide()
        row:EnableMouse(false)
        row:SetScript("OnMouseDown", nil)
        row:SetScript("OnEnter", nil)
        row:SetScript("OnLeave", nil)
        row:SetBackdropColor(0, 0, 0, 0)
        tinsert(rowPool, row)
    end
    wipe(activeRows)
    wipe(shownRows)
end

local function PaintMuted(fs)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_MUTED")
end

local function OnWheel(_, delta)
    if not resultsScroll then
        return
    end
    local range = resultsScroll:GetVerticalScrollRange()
    local y = resultsScroll:GetVerticalScroll() - delta * ROW_H
    if y < 0 then
        y = 0
    elseif y > range then
        y = range
    end
    resultsScroll:SetVerticalScroll(y)
end

local function AcquireRow(parent)
    local row = tremove(rowPool)
    if row then
        row:SetParent(parent)
        tinsert(activeRows, row)
        return row
    end

    row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetBackdrop(BACKDROP_SIMPLE)
    row:SetBackdropColor(0, 0, 0, 0)

    row.pathText = OneWoW_GUI:CreateFS(row, 10)
    row.pathText:SetJustifyH("LEFT")
    row.pathText:SetJustifyV("TOP")
    row.pathText:SetWordWrap(false)

    row.badge = OneWoW_GUI:CreateFS(row, 10)
    row.badge:SetJustifyH("RIGHT")
    row.badge:SetJustifyV("TOP")

    row.descText = OneWoW_GUI:CreateFS(row, 10)
    row.descText:SetJustifyH("LEFT")
    row.descText:SetJustifyV("TOP")
    row.descText:SetWordWrap(false)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", OnWheel)

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(ICON_SIZE, ICON_SIZE)
    row.icon:Hide()

    row.sep = row:CreateTexture(nil, "ARTWORK")
    row.sep:SetHeight(1)
    row.sep:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 4, 0)
    row.sep:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 0)

    tinsert(activeRows, row)
    return row
end

local function AnchorRow(row, parent, y)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, y)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, y)
end

local function Utf8Prefix(text, count)
    if count < 1 then
        return "", 0
    end
    local i = 1
    local n = 0
    local len = #text
    while i <= len and n < count do
        local b = text:byte(i)
        local size = 1
        if b >= 240 then
            size = 4
        elseif b >= 224 then
            size = 3
        elseif b >= 192 then
            size = 2
        end
        if i + size - 1 > len then
            break
        end
        i = i + size
        n = n + 1
    end
    return text:sub(1, i - 1), n
end

local function Ellipsize(fs, text, width)
    text = text or ""
    fs:SetText(text)
    if width < 12 or fs:GetStringWidth() <= width then
        return false
    end
    local _, len = Utf8Prefix(text, 100000)
    if len < 1 then
        fs:SetText("...")
        return
    end
    local lo, hi = 0, len
    while lo < hi do
        local mid = math.ceil((lo + hi) / 2)
        local piece = Utf8Prefix(text, mid)
        fs:SetText(piece .. "...")
        if fs:GetStringWidth() <= width then
            lo = mid
        else
            hi = mid - 1
        end
    end
    if lo < 1 then
        fs:SetText("...")
        return true
    end
    fs:SetText(Utf8Prefix(text, lo) .. "...")
    return true
end

local function FirstLine(text)
    if not text or text == "" then
        return ""
    end
    local nl = text:find("\n", 1, true)
    if not nl then
        return text
    end
    return text:sub(1, nl - 1)
end

---@param row Frame
---@param path string
---@param desc string|nil
---@param installed boolean
---@param state string|nil
---@param icon number|nil file id
local function FitRow(row, path, desc, installed, state, icon)
    if state and state ~= "" then
        row.badge:SetText(state)
        row.badge:Show()
        OneWoW_GUI:BindThemeColor(row.badge, "text", "TEXT_ACCENT")
    elseif installed then
        row.badge:SetText("")
        row.badge:Hide()
    else
        row.badge:SetText(ADDON_MISSING)
        row.badge:Show()
        PaintMuted(row.badge)
    end

    local textLeft = TEXT_PAD
    if icon then
        row.icon:SetTexture(icon)
        row.icon:ClearAllPoints()
        row.icon:SetSize(ICON_SIZE, ICON_SIZE)
        row.icon:SetPoint("LEFT", row, "LEFT", TEXT_PAD, 0)
        row.icon:Show()
        textLeft = TEXT_PAD + ICON_SIZE + TEXT_GAP
    else
        row.icon:SetTexture(nil)
        row.icon:Hide()
    end

    local innerW = resultsContent:GetWidth() - textLeft - TEXT_PAD
    if not installed or (state and state ~= "") then
        innerW = innerW - (row.badge:GetStringWidth() or 0) - TEXT_PAD
    end
    if innerW < 12 then
        innerW = 12
    end

    row.pathText:ClearAllPoints()
    row.pathText:SetPoint("TOPLEFT", row, "TOPLEFT", textLeft, -TEXT_PAD)
    row.pathText:SetWidth(innerW)
    local cut = Ellipsize(row.pathText, path or "", innerW)

    row.badge:ClearAllPoints()
    row.badge:SetPoint("TOPRIGHT", row, "TOPRIGHT", -TEXT_PAD, -TEXT_PAD)

    if desc and desc ~= "" then
        row.descText:Show()
        row.descText:ClearAllPoints()
        row.descText:SetPoint("TOPLEFT", row.pathText, "BOTTOMLEFT", 0, -TEXT_GAP)
        row.descText:SetWidth(innerW)
        if Ellipsize(row.descText, desc, innerW) then
            cut = true
        end
    else
        row.descText:SetText("")
        row.descText:Hide()
    end

    row:SetHeight(ROW_H)
    return cut
end

local function PaintRow(row, hot)
    if hot then
        local r, g, b, a = OneWoW_GUI:GetThemeColor("BG_HOVER")
        row:SetBackdropColor(r, g, b, a or 1)
    else
        row:SetBackdropColor(0, 0, 0, 0)
    end
end

local function RevealSelected()
    if not resultsScroll or selectedIndex < 1 then
        return
    end
    local top = PAD + (selectedIndex - 1) * ROW_H
    local y = resultsScroll:GetVerticalScroll()
    local view = resultsScroll:GetHeight()
    if view < 1 then
        return
    end
    if top < y then
        resultsScroll:SetVerticalScroll(top)
    elseif top + ROW_H > y + view then
        resultsScroll:SetVerticalScroll(math.max(0, top + ROW_H - view))
    end
end

local function PaintSelection()
    for i = 1, #shownRows do
        PaintRow(shownRows[i].row, i == selectedIndex)
    end
    RevealSelected()
end

local function PrepareCard(rowCount)
    local box = anchorBox or searchBox
    if not resultsFrame or not box then
        return
    end
    local host = UIParent
    if palette and box == paletteBox and palette:IsShown() then
        host = palette
    end
    resultsFrame:SetParent(host)
    -- SetParent clears strata. The hub window would cover the list again.
    resultsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    if host == palette then
        resultsFrame:SetFrameLevel(palette:GetFrameLevel() + 30)
    else
        resultsFrame:SetFrameLevel(400)
    end
    resultsFrame:SetToplevel(true)

    local width = box:GetWidth()
    if not width or width < 40 then
        width = (box == paletteBox) and PALETTE_W or 200
    end
    -- The hub box is narrow so the toolbar still fits. The list needs room
    -- for the option name, its description, and the On/Off badge.
    local cardW = width
    if cardW < 480 then
        cardW = 480
    end
    local right = box:GetRight()
    if right and right < cardW + 12 then
        cardW = math.max(width, right - 12)
    end
    width = cardW
    local gutter = 0
    if rowCount > VISIBLE_ROWS then
        gutter = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    end
    resultsContent:SetWidth(math.max(40, width - 2 - gutter))

    local count = rowCount
    if count < 1 then
        count = 1
    end
    local view = count
    if view > VISIBLE_ROWS then
        view = VISIBLE_ROWS
    end
    resultsContent:SetHeight(count * ROW_H + PAD * 2)
    resultsFrame:SetHeight(view * ROW_H + PAD * 2 + 6)

    resultsFrame:ClearAllPoints()
    local bottom = box:GetBottom()
    if bottom and bottom < resultsFrame:GetHeight() + 12 then
        resultsFrame:SetPoint("BOTTOMRIGHT", box, "TOPRIGHT", 0, 2)
        resultsFrame:SetPoint("BOTTOMLEFT", box, "TOPRIGHT", -width, 2)
    else
        resultsFrame:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -2)
        resultsFrame:SetPoint("TOPLEFT", box, "BOTTOMRIGHT", -width, -2)
    end
end

local function ShowEmpty()
    ReleaseRows()
    PrepareCard(1)
    local row = AcquireRow(resultsContent)
    AnchorRow(row, resultsContent, -PAD)
    row:Show()
    FitRow(row, ns.L["SEARCH_NO_RESULTS"], "", true)
    PaintMuted(row.pathText)
    row.sep:Hide()
    resultsScroll:SetVerticalScroll(0)
    resultsFrame:Show()
    resultsFrame:Raise()
end

local function HintText(entry)
    if entry.hintKey then
        return ns.L[entry.hintKey]
    end
    if entry.control and entry.control.kind == "check" then
        return ns.L["SEARCH_HINT_CHECK"]
    end
    if entry.nav then
        return ns.L["SEARCH_HINT_OPEN"]
    end
    return nil
end

local function CheckState(entry)
    local control = entry.control
    if control and control.kind == "check" and control.get then
        if control.get() then
            return ns.L["SEARCH_STATE_ON"]
        end
        return ns.L["SEARCH_STATE_OFF"]
    end
    return nil
end

local function ActivateEntry(entry, row)
    if not entry then
        return
    end
    local control = entry.control
    if IsAltKeyDown() or not control then
        NavigateTo(entry)
        return
    end
    if control.kind == "check" then
        control.set(not control.get())
        if row then
            local state = CheckState(entry)
            if state then
                row.badge:SetText(state)
                row.badge:Show()
            end
        end
        return
    end
    if control.kind == "press" then
        control.press()
        NavigateTo(entry)
    end
end

local function MoveSelection(step)
    if #shownRows == 0 then
        return false
    end
    local nextIndex = selectedIndex + step
    if nextIndex < 1 then
        nextIndex = 1
    elseif nextIndex > #shownRows then
        nextIndex = #shownRows
    end
    selectedIndex = nextIndex
    PaintSelection()
    return true
end

local function OnSearchKey(box, key)
    -- While this box has focus, the key stays here. Passing it on runs keybinds.
    if not box:HasFocus() then
        box:SetPropagateKeyboardInput(true)
        return
    end
    if resultsFrame and resultsFrame:IsShown() and #shownRows > 0 then
        if key == "DOWN" then
            MoveSelection(1)
        elseif key == "UP" then
            MoveSelection(-1)
        end
    end
    box:SetPropagateKeyboardInput(false)
end

local function ApplyEntityTip(entry)
    local kind = entry.tipKind
    local id = entry.tipID
    if kind == "item" and id then
        GameTooltip:SetItemByID(id)
        return true
    end
    if kind == "spell" and id then
        GameTooltip:SetSpellByID(id)
        return true
    end
    if kind == "achievement" and id then
        local link = GetAchievementLink(id)
        if link then
            GameTooltip:SetHyperlink(link)
            return true
        end
    end
    if kind == "quest" and id then
        GameTooltip:SetHyperlink("quest:" .. id)
        return true
    end
    if kind == "npc" and id then
        GameTooltip:SetHyperlink(format("unit:Creature-0-0-0-0-%d-0000000000", id))
        return true
    end
    if kind == "battlepet" and id then
        local name = C_PetJournal.GetPetInfoBySpeciesID(id)
        GameTooltip:SetHyperlink(format("|cffffffff|Hbattlepet:%d:1:3:1:0:0:0:0:0|h[%s]|h|r", id, name or ""))
        return true
    end
    return false
end

local function ShowRowTip(owner, entry, textTip)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local shown = ApplyEntityTip(entry)
    if not shown and textTip and textTip ~= "" then
        local first = true
        for line in textTip:gmatch("[^\n]+") do
            if first then
                GameTooltip:SetText(line, 1, 1, 1, 1, true)
                first = false
            else
                GameTooltip:AddLine(line, 0.85, 0.85, 0.85, true)
            end
        end
        shown = true
    end
    local hint = HintText(entry)
    if hint and hint ~= "" then
        GameTooltip:AddLine(hint, 1, 0.82, 0, true)
        shown = true
    end
    if shown then
        GameTooltip:Show()
    end
end

local function OnSearchEnter()
    local hit = shownRows[selectedIndex]
    if hit and resultsFrame and resultsFrame:IsShown() then
        ActivateEntry(hit.entry, hit.row)
    end
end

local function ShowResults(hits)
    if not resultsFrame then
        return
    end

    ReleaseRows()

    if #hits == 0 then
        ShowEmpty()
        return
    end

    PrepareCard(#hits)

    local y = -PAD
    for i, data in ipairs(hits) do
        local entry = data.entry
        local installed = data.installed
        local row = AcquireRow(resultsContent)
        AnchorRow(row, resultsContent, y)
        row:Show()

        local hint = HintText(entry)
        local full = data.desc
        local desc = FirstLine(full)
        if (not desc or desc == "") and hint then
            desc = hint
        end
        local cut = FitRow(row, data.path, desc, installed, CheckState(entry), data.icon)
        local tip = nil
        if cut then
            tip = data.path or ""
            if full and full ~= "" and full ~= data.path then
                tip = tip .. "\n" .. full
            end
            if hint and hint ~= desc and hint ~= tip then
                tip = tip .. "\n" .. hint
            end
        elseif hint and hint ~= desc then
            tip = hint
        end
        if installed then
            OneWoW_GUI:BindThemeColor(row.pathText, "text", "ACCENT_PRIMARY")
            OneWoW_GUI:BindThemeColor(row.descText, "text", "TEXT_SECONDARY")
        else
            PaintMuted(row.pathText)
            PaintMuted(row.descText)
        end

        if i < #hits then
            OneWoW_GUI:BindThemeColor(row.sep, "texture", "BORDER_SUBTLE")
            row.sep:Show()
        else
            row.sep:Hide()
        end

        local index = i
        if installed then
            row:EnableMouse(true)
            row:SetScript("OnEnter", function(myself)
                PaintRow(myself, true)
                ShowRowTip(myself, entry, tip)
            end)
            row:SetScript("OnLeave", function(myself)
                PaintRow(myself, index == selectedIndex)
                GameTooltip:Hide()
            end)
            row:SetScript("OnMouseDown", function(_, button)
                if button ~= "LeftButton" then
                    return
                end
                selectedIndex = index
                PaintSelection()
                ActivateEntry(entry, row)
            end)
        end

        tinsert(shownRows, { entry = entry, row = row })
        y = y - ROW_H
    end

    selectedIndex = 1
    resultsScroll:SetVerticalScroll(0)
    PaintSelection()
    resultsFrame:Show()
    resultsFrame:Raise()
end

local function ActiveBox()
    if anchorBox and anchorBox:IsShown() then
        return anchorBox
    end
    return searchBox
end

local function EnsureResults()
    if resultsFrame then
        return
    end

    local drop = CreateFrame("Frame", "OneWoWSearchResults", UIParent, "BackdropTemplate")
    drop:SetFrameStrata("FULLSCREEN_DIALOG")
    drop:SetFrameLevel(400)
    drop:SetBackdrop(BACKDROP_INNER)
    drop:SetClipsChildren(true)
    drop:EnableMouseWheel(true)
    drop:SetScript("OnMouseWheel", OnWheel)

    accentBar = drop:CreateTexture(nil, "OVERLAY")
    accentBar:SetHeight(2)
    accentBar:SetPoint("TOPLEFT", drop, "TOPLEFT", 1, -1)
    accentBar:SetPoint("TOPRIGHT", drop, "TOPRIGHT", -1, -1)
    drop:Hide()

    local scroll = CreateFrame("ScrollFrame", nil, drop, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", drop, "TOPLEFT", 1, -3)
    scroll:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", -1, 1)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", OnWheel)
    OneWoW_GUI:ApplyScrollBarStyle(scroll.ScrollBar, scroll, 0)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetHeight(1)
    content:SetWidth(40)
    scroll:SetScrollChild(content)

    resultsScroll = scroll
    resultsContent = content
    resultsFrame = drop
    OneWoW_GUI:BindThemeColor(resultsFrame, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(resultsFrame, "border", "ACCENT_PRIMARY")
    OneWoW_GUI:BindThemeColor(accentBar, "texture", "ACCENT_PRIMARY")
end

local lastQuery

local FILTER_GROUPS = {
    { id = "options", key = "SEARCH_FILTER_OPTIONS" },
    { id = "npc", key = "SEARCH_FILTER_NPC" },
    { id = "location", key = "SEARCH_FILTER_LOCATION" },
    { id = "item", key = "SEARCH_FILTER_ITEM" },
    { id = "quest", key = "SEARCH_FILTER_QUEST" },
    { id = "mount", key = "SEARCH_FILTER_MOUNT" },
    { id = "collectible", key = "SEARCH_FILTER_COLLECTIBLE" },
    { id = "spell", key = "SEARCH_FILTER_SPELL" },
    { id = "saved", key = "SEARCH_FILTER_SAVED" },
}

local function SearchBarDB()
    local bar = ns.db.global.searchBar
    if not bar.groups then
        bar.groups = {}
    end
    return bar
end

local function GroupOn(id)
    local value = SearchBarDB().groups[id]
    if value == nil then
        return true
    end
    return value and true or false
end

local function GroupOf(entry)
    local head = (entry.id or ""):match("^([^:]+)")
    if head == "mount" then
        return "mount"
    end
    if head == "toy" or head == "pet" or head == "ach" or head == "title" then
        return "collectible"
    end
    if head == "spell" then
        return "spell"
    end
    if head == "item" or head == "bag" or head == "recipe" or head == "farm" or head == "listitem" or head == "noteitem" then
        return "item"
    end
    if head == "npc" or head == "notenpc" then
        return "npc"
    end
    if head == "place" or head == "boss" or head == "notezone" or head == "pin" or head == "pinpack" or head == "packpin" or head == "housing" then
        return "location"
    end
    if head == "quest" then
        return "quest"
    end
    if head == "note" or head == "noteplayer" or head == "tracker" or head == "trackerstep" or head == "char" or head == "mail" or head == "list" then
        return "saved"
    end
    return "options"
end

local function OwnedOf(entry)
    if entry.owned ~= nil then
        return entry.owned
    end
    local head, rest = (entry.id or ""):match("^([^:]+):(.*)$")
    if head == "toy" then
        local n = tonumber(rest)
        if n then
            return PlayerHasToy(n) and true or false
        end
    elseif head == "ach" then
        local n = tonumber(rest)
        if n then
            local _, _, _, done = GetAchievementInfo(n)
            return done and true or false
        end
    elseif head == "title" then
        local n = tonumber(rest)
        if n then
            return IsTitleKnown(n) and true or false
        end
    elseif head == "pet" then
        return tonumber(rest) == nil
    elseif head == "quest" then
        local n = tonumber(rest)
        if n then
            return C_QuestLog.IsQuestFlaggedCompleted(n) and true or false
        end
    end
    return nil
end

local function PassesFilter(entry)
    if not GroupOn(GroupOf(entry)) then
        return false
    end
    local mode = SearchBarDB().owned or "all"
    if mode == "all" then
        return true
    end
    local owned = OwnedOf(entry)
    if owned == nil then
        return true
    end
    if mode == "owned" then
        return owned
    end
    return not owned
end

local function ApplyFilters(hits)
    local kept = {}
    for i = 1, #hits do
        if PassesFilter(hits[i].entry) then
            tinsert(kept, hits[i])
        end
    end
    return kept
end

local function DoSearch(query)
    lastQuery = query
    EnsureResults()
    ShowResults(ApplyFilters(ns.SearchRegistry:Query(query, 40)))
end

--- Catalog name indexes finish on a later frame. Paint again if the box
--- still holds the query that started them.
function Search:RefreshQuery()
    local box = ActiveBox()
    if not box or not lastQuery or lastQuery == "" then
        return
    end
    if box:GetText() ~= lastQuery then
        return
    end
    DoSearch(lastQuery)
end

local function CancelPending()
    if pendingSearch then
        pendingSearch:Cancel()
        pendingSearch = nil
    end
end

local function ScheduleSearch(query)
    CancelPending()
    pendingSearch = C_Timer.After(DEBOUNCE, function()
        pendingSearch = nil
        DoSearch(query)
    end)
end

local function HideResults()
    CancelPending()
    if resultsFrame then
        resultsFrame:Hide()
        resultsFrame:SetScript("OnUpdate", nil)
    end
end

CloseAfterNav = function()
    HideResults()
    if palette then
        palette:Hide()
    end
    if searchBox then
        searchBox:ClearFocus()
        searchBox:SetText("")
    end
    if paletteBox then
        paletteBox:ClearFocus()
        paletteBox:SetText("")
    end
    if searchBox and searchBox:GetText() == "" then
        ShowPlaceholder()
    end
end

local function StartDismissWatcher()
    if not resultsFrame then
        return
    end
    resultsFrame:SetScript("OnUpdate", function(myself, elapsed)
        local box = ActiveBox()
        if not box then
            return
        end
        if box:HasFocus() then
            myself.timeOutside = nil
            return
        end
        local overBox = box:IsMouseOver()
        local overPalette = palette and palette:IsShown() and palette:IsMouseOver()
        local overResults = myself:IsMouseOver()
        if not overBox and not overPalette and not overResults then
            if not myself.timeOutside then
                myself.timeOutside = 0
            end
            myself.timeOutside = myself.timeOutside + elapsed
            if myself.timeOutside > 0.4 then
                myself:Hide()
                myself:SetScript("OnUpdate", nil)
                myself.timeOutside = nil
            end
        else
            myself.timeOutside = nil
        end
    end)
end

local isPlaceholder = true

function ShowPlaceholder()
    searchBox:SetText(searchBox.placeholderText)
    OneWoW_GUI:BindThemeColor(searchBox, "text", "TEXT_MUTED")
    isPlaceholder = true
end

local function SetOwnedMode(mode)
    SearchBarDB().owned = mode
    if Search.RefreshQuery then
        Search:RefreshQuery()
    end
end

local function OpenFilterMenu(owner)
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle(ns.L["SEARCH_FILTER_SHOW"])
        for i = 1, #FILTER_GROUPS do
            local group = FILTER_GROUPS[i]
            root:CreateCheckbox(ns.L[group.key], function()
                return GroupOn(group.id)
            end, function()
                local groups = SearchBarDB().groups
                groups[group.id] = not GroupOn(group.id)
                Search:RefreshQuery()
            end)
        end
        root:CreateTitle(ns.L["SEARCH_FILTER_ONLY"])
        local function modeBox(mode, key)
            root:CreateCheckbox(ns.L[key], function()
                return (SearchBarDB().owned or "all") == mode
            end, function()
                SetOwnedMode(mode)
            end)
        end
        modeBox("all", "SEARCH_FILTER_ALL")
        modeBox("owned", "SEARCH_FILTER_OWNED")
        modeBox("missing", "SEARCH_FILTER_MISSING")
    end)
end

local function AttachFilterButton(box)
    local btn = CreateFrame("Button", nil, box)
    btn:SetSize(14, 14)
    btn:SetPoint("RIGHT", box, "RIGHT", -20, 0)
    btn:SetFrameLevel((box:GetFrameLevel() or 0) + 6)
    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    tex:SetAtlas("shop-header-arrow-disabled")
    local left, _, top, bottom = box:GetTextInsets()
    box:SetTextInsets(left, 38, top, bottom)
    btn:SetScript("OnClick", function(myself)
        OpenFilterMenu(myself)
    end)
    btn:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        GameTooltip:SetText(ns.L["SEARCH_FILTER"], 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

local function Build(parent)
    local box = CreateFrame("EditBox", "OneWoWSearchBox", parent, "BackdropTemplate")
    box:SetSize(200, 22)
    box:SetBackdrop(BACKDROP_INNER)
    box:SetTextInsets(6, 6, 0, 0)
    box:SetAutoFocus(false)
    box:EnableMouse(true)
    box:SetMaxLetters(80)
    box.placeholderText = ns.L["SEARCH"]

    box:SetScript("OnEditFocusGained", function(myself)
        if isPlaceholder then
            myself:SetText("")
            OneWoW_GUI:BindThemeColor(myself, "text", "TEXT_PRIMARY")
            isPlaceholder = false
        end
        OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_FOCUS")
    end)

    box:SetScript("OnEditFocusLost", function(myself)
        OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_DEFAULT")
        if myself:GetText() == "" then
            ShowPlaceholder()
        end
    end)

    box:SetScript("OnEscapePressed", function(myself)
        myself:SetText("")
        OneWoW_GUI:BindThemeColor(myself, "text", "TEXT_MUTED")
        isPlaceholder = true
        myself:ClearFocus()
        HideResults()
    end)

    box:SetScript("OnKeyDown", OnSearchKey)
    box:SetScript("OnEnterPressed", OnSearchEnter)

    box:SetScript("OnTextChanged", function(myself, userInput)
        if not userInput then
            return
        end
        if isPlaceholder then
            return
        end
        anchorBox = myself
        local q = myself:GetText()
        if #q >= MIN_CHARS then
            ScheduleSearch(q)
            StartDismissWatcher()
        else
            HideResults()
        end
    end)

    OneWoW_GUI:AttachClearButton(box, {
        onClear = function()
            isPlaceholder = true
            HideResults()
        end,
    })
    AttachFilterButton(box)

    searchBox = box

    EnsureResults()
end

local function Paint()
    OneWoW_GUI:BindThemeColor(searchBox, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(searchBox, "border", "BORDER_DEFAULT")
    OneWoW_GUI:ApplyFont(searchBox, 10)
    OneWoW_GUI:BindThemeColor(resultsFrame, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(resultsFrame, "border", "ACCENT_PRIMARY")
    OneWoW_GUI:BindThemeColor(accentBar, "texture", "ACCENT_PRIMARY")
end

--- Parent is the hub toolbar; search anchors to the right edge of rightAnchor (defaults to parent).
--- The box and results frame are built once; later calls (window rebuilds)
--- reparent, re-anchor, repaint and reset them.
function Search:Init(parent, rightAnchor)
    if not searchBox then
        Build(parent)
    end
    HideResults()
    searchBox:ClearFocus()
    searchBox:SetParent(parent)
    searchBox:ClearAllPoints()
    searchBox:SetPoint("RIGHT", rightAnchor or parent, "RIGHT", -OneWoW_GUI:GetSpacing("SM"), 0)
    searchBox:Show()
    Paint()
    ShowPlaceholder()
    return searchBox
end

local function EnsurePalette()
    if palette then
        return
    end

    palette = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoWSearchPalette",
        width = PALETTE_W,
        height = 36,
        backdrop = BACKDROP_INNER,
    })
    palette:SetFrameStrata("FULLSCREEN_DIALOG")
    palette:SetFrameLevel(200)
    palette:SetMovable(true)
    palette:SetClampedToScreen(true)
    palette:EnableMouse(true)
    palette:RegisterForDrag("LeftButton")
    palette:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    palette:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        OneWoW_GUI:SaveWindowPosition(self, ns.db.global.searchBar)
    end)
    if not OneWoW_GUI:RestoreWindowPosition(palette, ns.db.global.searchBar) then
        palette:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    end
    palette:Hide()

    local grip = CreateFrame("Button", nil, palette)
    grip:SetSize(22, 22)
    grip:SetPoint("LEFT", palette, "LEFT", 6, 0)
    grip:RegisterForDrag("LeftButton")
    local gripTex = grip:CreateTexture(nil, "ARTWORK")
    gripTex:SetAllPoints()
    local function PaintGrip()
        gripTex:SetTexture(OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme") or "horde"))
    end
    PaintGrip()
    OneWoW_GUI:RegisterSettingsCallback("OnIconThemeChanged", grip, PaintGrip)
    grip:SetScript("OnDragStart", function()
        palette:StartMoving()
    end)
    grip:SetScript("OnDragStop", function()
        palette:StopMovingOrSizing()
        OneWoW_GUI:SaveWindowPosition(palette, ns.db.global.searchBar)
    end)
    grip:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        GameTooltip:SetText(ns.L["SEARCH_DRAG"], 1, 1, 1)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local box = CreateFrame("EditBox", nil, palette, "BackdropTemplate")
    box:SetHeight(22)
    box:SetPoint("LEFT", grip, "RIGHT", 4, 0)
    box:SetPoint("RIGHT", palette, "RIGHT", -6, 0)
    box:SetAutoFocus(false)
    box:SetMaxLetters(80)
    box:SetTextInsets(4, 38, 0, 0)
    OneWoW_GUI:ApplyFont(box, 12)
    OneWoW_GUI:BindThemeColor(box, "text", "TEXT_PRIMARY")

    box:SetScript("OnEscapePressed", function(myself)
        myself:SetText("")
        myself:ClearFocus()
        HideResults()
        palette:Hide()
    end)

    box:SetScript("OnKeyDown", OnSearchKey)
    box:SetScript("OnEnterPressed", OnSearchEnter)

    box:SetScript("OnTextChanged", function(myself, userInput)
        if not userInput then
            return
        end
        anchorBox = myself
        local q = myself:GetText()
        if #q >= MIN_CHARS then
            ScheduleSearch(q)
            StartDismissWatcher()
        else
            HideResults()
        end
    end)

    box:SetScript("OnEditFocusLost", function()
        if palette:IsShown() and not palette:IsMouseOver() and resultsFrame and not resultsFrame:IsShown() then
            palette:Hide()
        end
    end)

    AttachFilterButton(box)

    paletteBox = box
end

--- Open or close the search palette. Bound from Bindings.xml.
function Search:Open()
    EnsurePalette()
    EnsureResults()
    if palette:IsShown() then
        paletteBox:ClearFocus()
        palette:Hide()
        HideResults()
        return
    end
    anchorBox = paletteBox
    palette:Show()
    paletteBox:SetText("")
    paletteBox:SetFocus()
end

ns.Locale:OnApply(function()
    if not searchBox then
        return
    end
    searchBox.placeholderText = ns.L["SEARCH"]
    if isPlaceholder then
        searchBox:SetText(searchBox.placeholderText)
    end
end)
