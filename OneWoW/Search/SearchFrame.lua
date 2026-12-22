-- ============================================================================
-- SearchFrame
-- ============================================================================
-- Hub title-bar search, and the keybind palette that uses the same list.
-- The palette is a rounded search field. Right-click the faction icon to keep it shown,
-- dimmed, or hidden until the keybind. Clicking a row selects it and shows
-- the description. A toggle, slider, or value changes only when that control
-- is clicked. Alt-click still opens the section.
-- Catalog providers stay out of the section scan until a trigger word.
-- ============================================================================

local _, ns = ...

ns.Search = {}
local Search = ns.Search

local OneWoW_GUI = OneWoW_GUI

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
local AbandonIfIdle
local CloseAfterNav
local ShowPlaceholder
local ApplyPaletteIdle
local ShowPalettePlaceholder
local PaintFilterButtons
local rowPool = {}
local activeRows = {}
local shownRows = {}
local selectedIndex = 1
local pendingSearch = nil
local GroupOf
local PaintDetail
local PaintSelection
local WatchMenu
local PALETTE_W = 360
local PALETTE_H = 32
local IDLE_DIM = 0.45
local VISIBLE_ROWS = 9
local TEXT_PAD = 8
local TEXT_GAP = 2
local ICON_SIZE = 32
local ROW_H = 46
local HEADER_H = 22
local DETAIL_H = 86
local PAD = 6
local LIST_W = 560
local SCREEN_PAD = 8
local DISMISS_DELAY = 1.2
local CTRL_W = 118
local DEBOUNCE = 0.05
local MIN_CHARS = 2
local SETTINGS_ICON = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\GoldRound\\icon-gears.png"
local GROUP_ORDER = { "options", "item", "mount", "collectible", "spell", "npc", "location", "quest", "saved" }
local GROUP_LABEL = {
    options = "SEARCH_FILTER_OPTIONS",
    item = "SEARCH_FILTER_ITEM",
    mount = "SEARCH_FILTER_MOUNT",
    collectible = "SEARCH_FILTER_COLLECTIBLE",
    spell = "SEARCH_FILTER_SPELL",
    npc = "SEARCH_FILTER_NPC",
    location = "SEARCH_FILTER_LOCATION",
    quest = "SEARCH_FILTER_QUEST",
    saved = "SEARCH_FILTER_SAVED",
}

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

local HideRowChrome

local function ReleaseRows()
    for i = 1, #activeRows do
        local row = activeRows[i]
        row:Hide()
        row:EnableMouse(false)
        row:SetScript("OnMouseDown", nil)
        row:SetScript("OnEnter", nil)
        row:SetScript("OnLeave", nil)
        HideRowChrome(row)
        if row.highlight then
            row.highlight:SetShown(false)
        end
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

HideRowChrome = function(row)
    if row.check then
        row.check:Hide()
    end
    if row.stepBack then
        row.stepBack:Hide()
        row.stepFwd:Hide()
        row.stepValue:Hide()
    end
    if row.dropBtn then
        row.dropBtn:Hide()
    end
    if row.headerText then
        row.headerText:Hide()
    end
end

local function AcquireRow(parent)
    local row = tremove(rowPool)
    if row then
        row:SetParent(parent)
        HideRowChrome(row)
        tinsert(activeRows, row)
        return row
    end

    row = OneWoW_GUI:CreateLayoutFrame(parent)
    row.highlight = OneWoW_GUI:CreateFrame(row, {
        bgColor = "BG_ACTIVE",
        borderColor = "BG_ACTIVE",
        shadow = false,
    })
    row.highlight:SetAllPoints()
    row.highlight:EnableMouse(false)
    row.highlight:SetShown(false)

    -- Child frames draw above the row's own regions. Keep labels and the icon
    -- on a layer above the highlight so a selected row still shows its text.
    row.body = OneWoW_GUI:CreateLayoutFrame(row)
    row.body:SetAllPoints()
    row.body:EnableMouse(false)
    row.body:SetFrameLevel((row.highlight:GetFrameLevel() or 1) + 4)

    row.pathText = OneWoW_GUI:CreateFS(row.body, 12)
    row.pathText:SetJustifyH("LEFT")
    row.pathText:SetJustifyV("TOP")
    row.pathText:SetWordWrap(false)

    row.badge = OneWoW_GUI:CreateFS(row.body, 10)
    row.badge:SetJustifyH("RIGHT")
    row.badge:SetJustifyV("MIDDLE")

    row.descText = OneWoW_GUI:CreateFS(row.body, 10)
    row.descText:SetJustifyH("LEFT")
    row.descText:SetJustifyV("TOP")
    row.descText:SetWordWrap(false)

    row.headerText = OneWoW_GUI:CreateFS(row.body, 10)
    row.headerText:SetJustifyH("LEFT")
    row.headerText:SetJustifyV("MIDDLE")
    row.headerText:Hide()

    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", OnWheel)

    row.icon = row.body:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(ICON_SIZE, ICON_SIZE)
    row.icon:Hide()

    row.check = OneWoW_GUI:CreateCheckbox(row.body, { label = "" })
    row.check:SetSize(20, 20)
    row.check.label:Hide()
    row.check:Hide()
    row.check:SetScript("OnClick", function(myself)
        local entry = myself._entry
        if entry and entry.control and entry.control.kind == "check" then
            entry.control.set(myself:GetChecked() and true or false)
        end
        if resultsFrame then
            resultsFrame._hold = GetTime() + 0.3
        end
        PaintSelection()
    end)

    row.stepBack = OneWoW_GUI:CreateButton(row.body, { text = "-", height = 20, width = 22 })
    row.stepFwd = OneWoW_GUI:CreateButton(row.body, { text = "+", height = 20, width = 22 })
    row.stepValue = OneWoW_GUI:CreateFS(row.body, 10)
    row.stepValue:SetJustifyH("CENTER")
    row.stepBack:Hide()
    row.stepFwd:Hide()
    row.stepValue:Hide()

    row.dropBtn = OneWoW_GUI:CreateFitTextButton(row.body, { text = "", height = 20 })
    row.dropBtn:Hide()

    row.sep = OneWoW_GUI:CreateDivider(row.body)
    row.sep:ClearAllPoints()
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

local function PlainLine(text)
    return (text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end

local function DescLines(text)
    local lines = {}
    if not text or text == "" then
        return lines
    end
    local rest = text
    while rest ~= "" do
        local nl = rest:find("\n", 1, true)
        local line = nl and rest:sub(1, nl - 1) or rest
        rest = nl and rest:sub(nl + 1) or ""
        if line ~= "" then
            lines[#lines + 1] = line
        end
    end
    return lines
end

--- Type word for the second line. Nil for settings and other prose results.
local function KindLabel(entry, itemID)
    local id = entry and entry.id or ""
    if id:sub(1, 6) == "mount:" then
        return MOUNT
    end
    if id:sub(1, 8) == "housing:" then
        return ns.L["SEARCH_LINE_HOUSING"]
    end
    if id:sub(1, 4) == "toy:" then
        return ns.L["SEARCH_LINE_TOY"]
    end
    if id:sub(1, 4) == "pet:" then
        return ns.L["SEARCH_LINE_PET"]
    end
    if id:sub(1, 6) == "spell:" then
        return ns.L["SEARCH_LINE_SPELL"]
    end
    if id:sub(1, 6) == "title:" then
        return ns.L["SEARCH_LINE_TITLE"]
    end
    if id:sub(1, 4) == "ach:" then
        return ns.L["SEARCH_LINE_ACHIEVEMENT"]
    end
    if id:sub(1, 7) == "recipe:" then
        return ns.L["SEARCH_LINE_RECIPE"]
    end
    if id:sub(1, 5) == "tmog:" then
        return ns.L["SEARCH_LINE_TRANSMOG"]
    end
    if id:sub(1, 6) == "store:" then
        return ns.L["SEARCH_LINE_STORAGE"]
    end
    if type(itemID) == "number" and itemID > 0 then
        local _, itemType, itemSubType = C_Item.GetItemInfoInstant(itemID)
        if itemSubType and itemSubType ~= "" and itemSubType ~= itemType then
            return itemSubType
        end
        if itemType and itemType ~= "" then
            return itemType
        end
    end
end

--- One vendor from Catalog, when that addon is enabled.
local function VendorLine(itemID)
    local npcs = OneWoW_CatDB_NPCDB_API
    if not npcs or type(itemID) ~= "number" then
        return nil
    end
    local vendors = npcs.GetVendorsByItem(itemID)
    local vendor = vendors and vendors[1]
    if vendor and vendor.name and vendor.name ~= "" then
        return format(ns.L["SEARCH_LINE_VENDOR"], vendor.name)
    end
end

--- One line: type, then where it comes from. Extra lines stay on the tooltip.
local function RowSubtitle(entry, full, itemID)
    local kind = KindLabel(entry, itemID)
    if not kind then
        return FirstLine(full)
    end
    local source
    local lines = DescLines(full)
    for i = 1, #lines do
        if PlainLine(lines[i]) ~= kind then
            source = lines[i]
            break
        end
    end
    if not source then
        source = VendorLine(itemID)
    end
    if source and source ~= "" then
        return kind .. " - " .. source
    end
    return kind
end

--- One storage place: the same character (or guild, or warband) and locationType.
--- Bag slots of one character are one place. The name is that character, the
--- guild, or the warband bank title.
local function PlaceOf(loc)
    local kind = loc.locationType
    if kind == "warband" then
        return "warband", ACCOUNT_BANK_PANEL_TITLE
    end
    if kind == "guild" then
        local guild = loc.guildName
        if type(guild) ~= "string" or guild == "" then
            return "guild", GUILD_BANK
        end
        return "guild:" .. guild, guild
    end
    local who = loc.name
    if type(who) ~= "string" or who == "" then
        who = loc.charKey
    end
    if type(who) ~= "string" or who == "" then
        return nil
    end
    return (loc.charKey or who) .. ":" .. (kind or ""), who
end

local function CharLabel(charKey)
    local api = OneWoW_AltTracker_Character_API
    if api then
        local meta = api.GetCharacterData(charKey)
        if meta and meta.name and meta.name ~= "" then
            return meta.name
        end
    end
    local name = charKey and charKey:match("^(.+)-(.+)$")
    return name or charKey
end

local function FindRecipeSet(charData, profName)
    if not charData or not charData.recipes or not profName then
        return nil
    end
    if charData.recipes[profName] then
        return charData.recipes[profName]
    end
    local suffix = " " .. profName
    for key, recipes in pairs(charData.recipes) do
        if key:sub(-#suffix) == suffix then
            return recipes
        end
    end
    return nil
end

local function CharKnowsRecipe(charKey, charData, recipeID, profName, recipeItemID)
    local currentKey = OneWoW_GUI:BuildCharKey()
    if charKey == currentKey then
        if recipeID and C_SpellBook.IsSpellKnown(recipeID) then
            return true
        end
        if recipeItemID and OneWoW.RecipeKnownUtil:IsRecipeKnown(recipeItemID, { light = true }) then
            return true
        end
    end
    local recipeSet = FindRecipeSet(charData, profName)
    if recipeSet and recipeID and recipeSet[recipeID] then
        return true
    end
    if recipeSet and recipeItemID and OneWoW.RecipeKnownUtil:IsAltRecipeKnown(recipeSet, recipeItemID, { light = true }) then
        return true
    end
    return false
end

local function ProfessionLabel(recipe, fallback)
    if recipe and recipe.pid then
        local name = C_TradeSkillUI.GetTradeSkillDisplayName(recipe.pid)
        if name and name ~= "" then
            return name
        end
    end
    return fallback
end

local function AddCrafter(list, seen, charKey, profName)
    if not charKey or seen[charKey] then
        return
    end
    seen[charKey] = true
    local name = CharLabel(charKey)
    if profName and profName ~= "" then
        tinsert(list, format(ns.L["SEARCH_LINE_CRAFTER"], name, profName))
    else
        tinsert(list, name)
    end
end

--- Who on the roster can make this recipe or crafted item.
local function CrafterFact(itemID, entry)
    if type(itemID) ~= "number" or itemID <= 0 then
        return nil
    end
    local profsAPI = OneWoW_AltTracker_Professions_API
    if not profsAPI then
        return nil
    end

    local recipeIDs = {}
    local recipeItems = {}
    local profName
    local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(itemID)
    local util = OneWoW.RecipeKnownUtil
    if classID == Enum.ItemClass.Recipe then
        profName = util:GetRecipeProfessionName(itemID)
        local spellID = util:GetRecipeSpellID(itemID, { light = true })
        if spellID then
            tinsert(recipeIDs, spellID)
            recipeItems[spellID] = itemID
        end
    end
    local ts = OneWoW_CatDB_TradeSkillDB_API
    if ts then
        local recipes = ts.GetRecipesByItem(itemID)
        for i = 1, #recipes do
            local recipe = recipes[i]
            if recipe and recipe.id then
                tinsert(recipeIDs, recipe.id)
                if recipe.prof and recipe.prof ~= "" then
                    profName = profName or ProfessionLabel(recipe, recipe.prof)
                end
            end
        end
        local id = entry and entry.id or ""
        if id:sub(1, 7) == "recipe:" then
            local recipeID = tonumber(id:match("^recipe:(%d+)"))
            if recipeID then
                tinsert(recipeIDs, recipeID)
                local recipe = ts.GetRecipe(recipeID)
                if recipe and recipe.prof then
                    profName = ProfessionLabel(recipe, recipe.prof)
                end
            end
        end
    end
    if #recipeIDs == 0 and not profName then
        return nil
    end

    local crafters = {}
    local seen = {}
    local chars = profsAPI.GetAllCharacters()
    for charKey, charData in pairs(chars) do
        local knows = false
        for i = 1, #recipeIDs do
            local recipeID = recipeIDs[i]
            local recipeProf = profName
            if ts then
                local recipe = ts.GetRecipe(recipeID)
                if recipe and recipe.prof then
                    recipeProf = ProfessionLabel(recipe, recipe.prof)
                end
            end
            if CharKnowsRecipe(charKey, charData, recipeID, recipeProf, recipeItems[recipeID]) then
                knows = true
                profName = recipeProf or profName
                break
            end
        end
        if knows then
            AddCrafter(crafters, seen, charKey, profName)
        end
    end
    if #crafters == 0 then
        return nil
    end
    local who = crafters[1]
    if #crafters > 1 then
        who = who .. " +" .. tostring(#crafters - 1)
    end
    return format(ns.L["SEARCH_LINE_MADE_BY"], who)
end

--- Short right-hand fact. Nil when Storage is not loaded or the item is not owned.
--- One place is its name. Several places is the count.
local function ItemPlaceFact(itemID)
    if not itemID or itemID <= 0 then
        return nil
    end
    if not OneWoW_AltTracker_Storage_API then
        return nil
    end
    local locs = OneWoW_AltTracker_Storage_API.GetItemIndex():GetFamilyLocations(itemID)
    if not locs then
        return nil
    end

    local seen = {}
    local count = 0
    local firstName
    for i = 1, #locs do
        local loc = locs[i]
        if (loc.count or 1) > 0 then
            local key, name = PlaceOf(loc)
            if key and not seen[key] then
                seen[key] = true
                count = count + 1
                if not firstName and type(name) == "string" and name ~= "" then
                    firstName = name
                end
            end
        end
    end
    if count == 0 or not firstName then
        return nil
    end
    if count == 1 then
        return firstName
    end
    return firstName .. " +" .. tostring(count - 1)
end

local function QualityFromLink(link)
    local q = C_Item.GetItemQualityByID(link)
    if type(q) == "number" then
        return q
    end
    -- Retail item links use |cnIQn| (optional colon). Older links use |cAARRGGBB.
    local fromPrefix = link:match("|cnIQ(%d+):?|")
    if fromPrefix then
        return tonumber(fromPrefix)
    end
    local hex = link:lower():match("|c%x%x(%x%x%x%x%x%x)")
    if not hex then
        return nil
    end
    local i = 0
    local color = ITEM_QUALITY_COLORS[i]
    while color do
        if type(color.hex) == "string" and color.hex:sub(-6):lower() == hex then
            return i
        end
        i = i + 1
        color = ITEM_QUALITY_COLORS[i]
    end
    return nil
end

local function ResolveQuality(quality, itemID)
    if type(quality) == "number" then
        return quality
    end
    if type(quality) == "string" and quality ~= "" then
        local fromLink = QualityFromLink(quality)
        if type(fromLink) == "number" then
            return fromLink
        end
    end
    if type(itemID) == "number" and itemID > 0 then
        return C_Item.GetItemQualityByID(itemID)
    end
    return nil
end

--- Quality color for an item name. Returns false when this row stays on the theme.
local function PaintItemName(fs, itemID, quality)
    if not itemID then
        return false
    end
    local q = ResolveQuality(quality, itemID)
    if type(q) ~= "number" or not ITEM_QUALITY_COLORS[q] then
        return false
    end
    OneWoW_GUI:UnbindThemeSubtree(fs)
    fs:SetTextColor(OneWoW_GUI:GetItemQualityColor(q))
    return true
end

--- Right-side collection word. Nil for settings, spells, achievements, and ordinary items.
--- Spells in the spell book are already known, so a Known badge would not say anything.
local function CollectionBadge(entry)
    if not entry then
        return nil
    end
    local id = entry.id or ""
    if id:sub(1, 6) == "spell:" or id:sub(1, 4) == "ach:" then
        return nil
    end
    if id:sub(1, 6) == "title:" then
        local titleID = tonumber(id:match("^title:(%d+)"))
        if not titleID then
            return nil
        end
        if IsTitleKnown(titleID) then
            return ns.L["SEARCH_KNOWN"], "TEXT_FEATURES_ENABLED"
        end
        return ns.L["SEARCH_NOT_KNOWN"], "TEXT_FEATURES_DISABLED"
    end
    if id:sub(1, 6) == "mount:" or id:sub(1, 5) == "tmog:" then
        if entry.owned then
            return COLLECTED, "TEXT_FEATURES_ENABLED"
        end
        return NOT_COLLECTED, "TEXT_FEATURES_DISABLED"
    end
    if entry.tipKind == "battlepet" and type(entry.tipID) == "number" then
        local num = C_PetJournal.GetNumCollectedInfo(entry.tipID) or 0
        if num > 0 then
            return COLLECTED, "TEXT_FEATURES_ENABLED"
        end
        return NOT_COLLECTED, "TEXT_FEATURES_DISABLED"
    end
    if entry.tipKind == "item" and type(entry.tipID) == "number" and entry.tipID > 0 then
        local status = OneWoW.Collectibles.GetItemCollectionStatus(entry.tipID)
        if status and status.applicable then
            if status.collected then
                return COLLECTED, "TEXT_FEATURES_ENABLED"
            end
            if status.type == "recipe" and status.collectedByAlt then
                return ns.L["SEARCH_ALT_COLLECTED"], "TEXT_WARNING"
            end
            return NOT_COLLECTED, "TEXT_FEATURES_DISABLED"
        end
    end
    return nil
end

--- Item id and optional quality (number or item link) from the hit.
local function HitItem(data)
    local entry = data.entry
    local itemID = data.itemID
    if (type(itemID) ~= "number" or itemID <= 0) and entry and entry.tipKind == "item" then
        itemID = entry.tipID
    end
    if type(itemID) ~= "number" or itemID <= 0 then
        itemID = nil
    end
    local quality = data.quality
    if quality == nil and entry then
        quality = entry.quality
    end
    if quality == nil then
        local link = data.itemLink
        if type(link) ~= "string" and entry then
            link = entry.itemLink
        end
        quality = link
    end
    return itemID, quality
end

local function FormatSliderValue(control, value)
    if control.fmt then
        return format(control.fmt, value)
    end
    if type(value) == "number" and value ~= math.floor(value) then
        return format("%.2f", value)
    end
    return tostring(value)
end

local function DropdownLabel(control)
    local value = control.get()
    if control.label then
        return control.label(value) or tostring(value or "")
    end
    local options = control.options and control.options() or {}
    for i = 1, #options do
        if options[i].value == value then
            return options[i].text
        end
    end
    return tostring(value or "")
end

local function ClampSlider(control, value)
    local step = control.step or 1
    local minV = control.min or 0
    local maxV = control.max or 1
    if step > 0 then
        value = minV + math.floor((value - minV) / step + 0.5) * step
    end
    if value < minV then
        value = minV
    elseif value > maxV then
        value = maxV
    end
    return value
end

local function PaintSlider(row, control)
    local value = ClampSlider(control, control.get())
    row.stepValue:SetText(FormatSliderValue(control, value))
end

local function BindSlider(row, entry)
    local control = entry.control
    row.stepBack:Show()
    row.stepFwd:Show()
    row.stepValue:Show()
    row.stepBack:ClearAllPoints()
    row.stepFwd:ClearAllPoints()
    row.stepValue:ClearAllPoints()
    row.stepFwd:SetPoint("RIGHT", row, "RIGHT", -TEXT_PAD, 0)
    row.stepValue:SetPoint("RIGHT", row.stepFwd, "LEFT", -4, 0)
    row.stepValue:SetWidth(48)
    row.stepBack:SetPoint("RIGHT", row.stepValue, "LEFT", -4, 0)
    PaintSlider(row, control)
    row.stepBack:SetScript("OnClick", function()
        control.set(ClampSlider(control, control.get() - (control.step or 1)))
        PaintSlider(row, control)
        if resultsFrame then
            resultsFrame._hold = GetTime() + 0.3
        end
    end)
    row.stepFwd:SetScript("OnClick", function()
        control.set(ClampSlider(control, control.get() + (control.step or 1)))
        PaintSlider(row, control)
        if resultsFrame then
            resultsFrame._hold = GetTime() + 0.3
        end
    end)
end

local function BindDropdown(row, entry)
    local control = entry.control
    row.dropBtn:Show()
    row.dropBtn:ClearAllPoints()
    row.dropBtn:SetPoint("RIGHT", row, "RIGHT", -TEXT_PAD, 0)
    row.dropBtn:SetFitText(DropdownLabel(control))
    row.dropBtn:SetScript("OnClick", function(myself)
        local items = {}
        local options = control.options and control.options() or {}
        for i = 1, #options do
            local opt = options[i]
            tinsert(items, {
                kind = "check",
                label = opt.text,
                checked = control.get() == opt.value,
                action = function()
                    control.set(opt.value)
                    myself:SetFitText(opt.text)
                end,
            })
        end
        local menu = OneWoW_GUI:ShowContextMenu(myself, items)
        if WatchMenu then
            WatchMenu(menu)
        end
        if resultsFrame then
            resultsFrame._hold = GetTime() + 0.3
        end
    end)
end

--- Paint a result row: title, meta, icon, and the live control or fact on the right.
---@param row Frame
---@param title string
---@param desc string|nil
---@param installed boolean
---@param icon any
---@param itemID number|nil
---@param statusText string|nil
---@param statusKey string|nil
---@param entry table
local function FitRow(row, title, desc, installed, icon, itemID, statusText, statusKey, entry)
    HideRowChrome(row)
    row.headerText:Hide()
    row.pathText:Show()

    local control = entry and entry.control
    local rightW = 0
    if installed and control and control.kind == "check" then
        row.check._entry = entry
        row.check:SetChecked(control.get() and true or false)
        row.check:ClearAllPoints()
        row.check:SetPoint("RIGHT", row, "RIGHT", -TEXT_PAD, 0)
        row.check:Show()
        rightW = 28
    elseif installed and control and control.kind == "slider" then
        BindSlider(row, entry)
        rightW = CTRL_W
    elseif installed and control and control.kind == "dropdown" then
        BindDropdown(row, entry)
        rightW = math.max(90, (row.dropBtn:GetWidth() or 90) + 8)
    else
        if statusText then
            row.badge:SetText(statusText)
            row.badge:Show()
            OneWoW_GUI:BindThemeColor(row.badge, "text", statusKey or "TEXT_SECONDARY")
        elseif installed then
            row.badge:SetText("")
            row.badge:Hide()
        else
            row.badge:SetText(ADDON_MISSING)
            row.badge:Show()
            PaintMuted(row.badge)
        end
        if row.badge:IsShown() then
            rightW = (row.badge:GetStringWidth() or 0) + TEXT_PAD
        end
    end

    if not (control and (control.kind == "check" or control.kind == "slider" or control.kind == "dropdown")) then
        -- badge already handled
    else
        row.badge:SetText("")
        row.badge:Hide()
    end

    local textLeft = TEXT_PAD
    if icon then
        row.icon:SetTexture(icon)
        row.icon:ClearAllPoints()
        row.icon:SetSize(ICON_SIZE, ICON_SIZE)
        row.icon:SetPoint("LEFT", row, "LEFT", TEXT_PAD, 0)
        row.icon:Show()
        textLeft = TEXT_PAD + ICON_SIZE + 8
    else
        row.icon:SetTexture(nil)
        row.icon:Hide()
    end

    local innerW = resultsContent:GetWidth() - textLeft - TEXT_PAD - rightW
    if innerW < 12 then
        innerW = 12
    end

    row.pathText:ClearAllPoints()
    row.pathText:SetPoint("TOPLEFT", row, "TOPLEFT", textLeft, -7)
    row.pathText:SetWidth(innerW)
    local cut = Ellipsize(row.pathText, title or "", innerW)

    row.badge:ClearAllPoints()
    row.badge:SetPoint("RIGHT", row, "RIGHT", -TEXT_PAD, 0)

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

local function FitHeader(row, text)
    HideRowChrome(row)
    row.pathText:Hide()
    row.descText:Hide()
    row.badge:Hide()
    row.icon:Hide()
    row.headerText:Show()
    row.headerText:ClearAllPoints()
    row.headerText:SetPoint("LEFT", row, "LEFT", TEXT_PAD, 0)
    row.headerText:SetPoint("RIGHT", row, "RIGHT", -TEXT_PAD, 0)
    row.headerText:SetText(text)
    OneWoW_GUI:BindThemeColor(row.headerText, "text", "TEXT_MUTED")
    row:SetHeight(HEADER_H)
    row:EnableMouse(false)
    row.sep:Hide()
end

local function PaintRow(row, selected, hovered)
    if selected then
        OneWoW_GUI:BindThemeColor(row.highlight, "bg", "BG_ACTIVE")
        OneWoW_GUI:BindThemeColor(row.highlight, "border", "BG_ACTIVE")
        row.highlight:SetShown(true)
    elseif hovered then
        OneWoW_GUI:BindThemeColor(row.highlight, "bg", "BG_HOVER")
        OneWoW_GUI:BindThemeColor(row.highlight, "border", "BG_HOVER")
        row.highlight:SetShown(true)
    else
        row.highlight:SetShown(false)
    end
end

local function RevealSelected()
    if not resultsScroll or selectedIndex < 1 then
        return
    end
    local hit = shownRows[selectedIndex]
    if not hit or not hit.row then
        return
    end
    local top = -(hit.row:GetTop() and (resultsContent:GetTop() - hit.row:GetTop()) or 0)
    if hit.offset then
        top = hit.offset
    end
    local y = resultsScroll:GetVerticalScroll()
    local view = resultsScroll:GetHeight()
    if view < 1 then
        return
    end
    local height = hit.row:GetHeight() or ROW_H
    if top < y then
        resultsScroll:SetVerticalScroll(top)
    elseif top + height > y + view then
        resultsScroll:SetVerticalScroll(math.max(0, top + height - view))
    end
end

PaintSelection = function()
    for i = 1, #shownRows do
        PaintRow(shownRows[i].row, i == selectedIndex, false)
    end
    RevealSelected()
    if PaintDetail then
        PaintDetail(shownRows[selectedIndex])
    end
end

local function ResultAnchor()
    if paletteBox and paletteBox:HasFocus() then
        anchorBox = paletteBox
    elseif searchBox and searchBox:HasFocus() then
        anchorBox = searchBox
    end
    local box = anchorBox or searchBox
    if palette and box == paletteBox then
        return palette, true
    end
    return box, false
end

local function PlaceResults(width)
    local anchor, onPalette = ResultAnchor()
    if not resultsFrame or not anchor or not width then
        return
    end
    if not resultsFrame._anchoredUi then
        resultsFrame:SetParent(UIParent)
        -- SetParent clears strata. The hub window would cover the list again.
        resultsFrame:SetFrameStrata("FULLSCREEN_DIALOG")
        resultsFrame:SetToplevel(true)
        resultsFrame._anchoredUi = true
    end
    if onPalette then
        resultsFrame:SetFrameLevel((palette:GetFrameLevel() or 200) + 30)
    else
        resultsFrame:SetFrameLevel(400)
    end
    local gap = onPalette and 1 or 4
    local dropH = resultsFrame:GetHeight() or 0
    local screenW = UIParent:GetWidth() or width
    local maxW = math.max(40, screenW - SCREEN_PAD * 2)
    if width > maxW then
        width = maxW
    end
    local anchorRight = anchor:GetRight() or width
    local left = anchorRight - width
    if left < SCREEN_PAD then
        left = SCREEN_PAD
    end
    if left + width > screenW - SCREEN_PAD then
        left = screenW - SCREEN_PAD - width
    end
    local bottom = anchor:GetBottom()
    local top = anchor:GetTop()
    resultsFrame:ClearAllPoints()
    resultsFrame:SetWidth(width)
    if bottom and bottom < dropH + 12 then
        resultsFrame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, (top or 0) + gap)
    else
        resultsFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, (bottom or 0) - gap)
    end
    if onPalette then
        OneWoW_GUI:BindThemeColor(resultsFrame, "border", "BORDER_DEFAULT")
    else
        OneWoW_GUI:BindThemeColor(resultsFrame, "border", "BORDER_FOCUS")
    end
end

local function PrepareCard(rowCount)
    local anchor, onPalette = ResultAnchor()
    if not resultsFrame or not anchor then
        return
    end

    local width = anchor:GetWidth()
    if not onPalette then
        if not width or width < 40 then
            width = 200
        end
        -- The hub box is narrow so the toolbar still fits. The list needs room
        -- for the option name, its description, and the On/Off badge.
        if width < LIST_W then
            width = LIST_W
        end
    end
    if onPalette and (not width or width < LIST_W) then
        width = LIST_W
    end
    if not width or width < 40 then
        width = LIST_W
    end
    local screenW = UIParent:GetWidth() or width
    local maxW = math.max(40, screenW - SCREEN_PAD * 2)
    if width > maxW then
        width = maxW
    end
    resultsFrame._listWidth = width
    local gutter = 0
    if rowCount > VISIBLE_ROWS then
        gutter = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    end
    resultsContent:SetWidth(math.max(40, width - 2 - gutter))

    local contentH = resultsFrame._contentH or (rowCount * ROW_H + PAD * 2)
    local viewH = resultsFrame._viewH or (math.min(rowCount, VISIBLE_ROWS) * ROW_H + PAD * 2)
    resultsContent:SetHeight(contentH)
    resultsFrame:SetHeight(viewH + DETAIL_H + 6)
    PlaceResults(width)
end

local function ShowEmpty()
    ReleaseRows()
    resultsFrame._contentH = ROW_H + PAD * 2
    resultsFrame._viewH = ROW_H + PAD * 2
    PrepareCard(1)
    local row = AcquireRow(resultsContent)
    AnchorRow(row, resultsContent, -PAD)
    row:Show()
    FitRow(row, ns.L["SEARCH_NO_RESULTS"], "", true, nil, nil, nil, nil, {})
    PaintMuted(row.pathText)
    row.sep:Hide()
    resultsScroll:SetVerticalScroll(0)
    if PaintDetail then
        PaintDetail(nil)
    end
    resultsFrame:Show()
    resultsFrame:Raise()
    ApplyPaletteIdle()
end

local function HintText(entry)
    if entry.hintKey then
        return ns.L[entry.hintKey]
    end
    if entry.control and entry.control.kind == "check" then
        return ns.L["SEARCH_HINT_CHECK"]
    end
    if entry.control and entry.control.kind == "slider" then
        return ns.L["SEARCH_HINT_SLIDER"]
    end
    if entry.control and entry.control.kind == "dropdown" then
        return ns.L["SEARCH_HINT_DROPDOWN"]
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
        -- Row click only selects. The checkbox on the row is the toggle.
        return
    end
    if control.kind == "slider" or control.kind == "dropdown" then
        NavigateTo(entry)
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
        local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        local first = true
        for line in textTip:gmatch("[^\n]+") do
            if first then
                GameTooltip:SetText(line, pr, pg, pb, 1, true)
                first = false
            else
                GameTooltip:AddLine(line, sr, sg, sb, true)
            end
        end
        shown = true
    end
    local hint = HintText(entry)
    if hint and hint ~= "" then
        local ar, ag, ab = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
        GameTooltip:AddLine(hint, ar, ag, ab, true)
        shown = true
    end
    if shown then
        GameTooltip:Show()
    end
end

local function OnSearchEnter()
    local hit = shownRows[selectedIndex]
    if hit and resultsFrame and resultsFrame:IsShown() then
        if hit.entry and hit.entry.control and hit.entry.control.kind == "check" then
            NavigateTo(hit.entry)
            return
        end
        ActivateEntry(hit.entry, hit.row)
    end
end

local function CrumbMeta(data)
    local title = data.title or ""
    local path = data.path or ""
    if path == "" or path == title then
        return ""
    end
    local last = path:match(" > ([^>]+)$")
    if last and title ~= "" and last == title then
        path = path:gsub(" > [^>]+$", "")
    end
    return path
end

local function RowMeta(data, entry, itemID)
    local kind = KindLabel(entry, itemID)
    local crumbs = CrumbMeta(data)
    local sub = RowSubtitle(entry, data.desc, itemID)
    local parts = {}
    if kind and kind ~= "" then
        tinsert(parts, kind)
    end
    if crumbs ~= "" then
        tinsert(parts, crumbs)
    elseif sub and sub ~= "" and sub ~= kind then
        tinsert(parts, sub)
    end
    if itemID then
        local place = ItemPlaceFact(itemID)
        if place then
            tinsert(parts, place)
        end
        local crafter = CrafterFact(itemID, entry)
        if crafter then
            tinsert(parts, crafter)
        end
    elseif entry and (entry.id or ""):sub(1, 7) == "recipe:" then
        local recipeID = tonumber((entry.id):match("^recipe:(%d+)"))
        local ts = OneWoW_CatDB_TradeSkillDB_API
        local recipe = ts and recipeID and ts.GetRecipe(recipeID)
        local crafted = recipe and recipe.item
        if type(crafted) == "number" and crafted > 0 then
            local crafter = CrafterFact(crafted, entry)
            if crafter then
                tinsert(parts, crafter)
            end
        end
    end
    if #parts == 0 then
        return sub or ""
    end
    return table.concat(parts, " | ")
end

local function RowIcon(data, entry)
    if data.icon then
        return data.icon
    end
    local group = GroupOf and GroupOf(entry) or "options"
    if group == "options" then
        return SETTINGS_ICON
    end
    return nil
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

    local buckets = {}
    for i = 1, #GROUP_ORDER do
        buckets[GROUP_ORDER[i]] = {}
    end
    for i = 1, #hits do
        local group = GroupOf(hits[i].entry)
        tinsert(buckets[group] or buckets.options, hits[i])
    end

    local displayCount = 0
    local contentH = PAD * 2
    for i = 1, #GROUP_ORDER do
        local list = buckets[GROUP_ORDER[i]]
        if #list > 0 then
            displayCount = displayCount + 1 + #list
            contentH = contentH + HEADER_H + #list * ROW_H
        end
    end
    local viewRows = displayCount
    if viewRows > VISIBLE_ROWS + 3 then
        viewRows = VISIBLE_ROWS + 3
    end
    resultsFrame._contentH = contentH
    resultsFrame._viewH = math.min(contentH, PAD * 2 + VISIBLE_ROWS * ROW_H + 3 * HEADER_H)
    PrepareCard(displayCount)

    local y = -PAD
    local hitIndex = 0
    for g = 1, #GROUP_ORDER do
        local group = GROUP_ORDER[g]
        local list = buckets[group]
        if #list > 0 then
            local header = AcquireRow(resultsContent)
            AnchorRow(header, resultsContent, y)
            header:Show()
            FitHeader(header, ns.L[GROUP_LABEL[group]])
            y = y - HEADER_H

            for i = 1, #list do
                local data = list[i]
                local entry = data.entry
                local installed = data.installed
                local row = AcquireRow(resultsContent)
                AnchorRow(row, resultsContent, y)
                row:Show()

                hitIndex = hitIndex + 1
                local hint = HintText(entry)
                local full = data.desc
                local itemID, quality = HitItem(data)
                local title = data.title
                if not title or title == "" then
                    title = data.path
                end
                local desc = RowMeta(data, entry, itemID)
                if (not desc or desc == "") and hint then
                    desc = hint
                end
                local statusText, statusKey = CollectionBadge(entry)
                local cut = FitRow(row, title, desc, installed, RowIcon(data, entry), itemID, statusText, statusKey, entry)
                local tip = nil
                local more = full and full ~= "" and PlainLine(full) ~= PlainLine(desc)
                if cut or more then
                    tip = title or ""
                    if full and full ~= "" and full ~= title then
                        tip = tip .. "\n" .. full
                    end
                    if hint and hint ~= desc and hint ~= tip then
                        tip = tip .. "\n" .. hint
                    end
                elseif hint and hint ~= desc then
                    tip = hint
                end
                if installed then
                    if not PaintItemName(row.pathText, itemID, quality) then
                        OneWoW_GUI:BindThemeColor(row.pathText, "text", "ACCENT_PRIMARY")
                    end
                    OneWoW_GUI:BindThemeColor(row.descText, "text", "TEXT_SECONDARY")
                else
                    PaintMuted(row.pathText)
                    PaintMuted(row.descText)
                end

                if i < #list then
                    OneWoW_GUI:BindThemeColor(row.sep, "texture", "BORDER_SUBTLE")
                    row.sep:Show()
                else
                    row.sep:Hide()
                end

                local index = hitIndex
                if installed then
                    row:EnableMouse(true)
                    row:SetScript("OnEnter", function(myself)
                        PaintRow(myself, index == selectedIndex, true)
                        ShowRowTip(myself, entry, tip)
                    end)
                    row:SetScript("OnLeave", function(myself)
                        PaintRow(myself, index == selectedIndex, false)
                        GameTooltip:Hide()
                    end)
                    row:SetScript("OnMouseDown", function(myself, button)
                        if button ~= "LeftButton" then
                            return
                        end
                        if myself.check and myself.check:IsShown() and myself.check:IsMouseOver() then
                            selectedIndex = index
                            PaintSelection()
                            return
                        end
                        if myself.stepBack and myself.stepBack:IsShown() and (myself.stepBack:IsMouseOver() or myself.stepFwd:IsMouseOver()) then
                            selectedIndex = index
                            PaintSelection()
                            return
                        end
                        if myself.dropBtn and myself.dropBtn:IsShown() and myself.dropBtn:IsMouseOver() then
                            selectedIndex = index
                            PaintSelection()
                            return
                        end
                        if resultsFrame then
                            resultsFrame._hold = GetTime() + 0.3
                        end
                        selectedIndex = index
                        PaintSelection()
                        if IsAltKeyDown() or not (entry.control and entry.control.kind == "check") then
                            ActivateEntry(entry, row)
                        end
                    end)
                end

                tinsert(shownRows, { entry = entry, row = row, data = data, offset = -y })
                y = y - ROW_H
            end
        end
    end

    selectedIndex = 1
    resultsScroll:SetVerticalScroll(0)
    PaintSelection()
    resultsFrame:Show()
    resultsFrame:Raise()
    ApplyPaletteIdle()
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

    local drop = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoWSearchResults",
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_FOCUS",
        role = "menu",
        shadow = true,
    })
    drop:SetFrameStrata("FULLSCREEN_DIALOG")
    drop:SetFrameLevel(400)
    drop:EnableMouseWheel(true)
    drop:SetScript("OnMouseWheel", OnWheel)
    drop:SetScript("OnMouseDown", function(myself)
        myself._hold = GetTime() + 0.3
    end)
    drop:Hide()

    local scroll, content = OneWoW_GUI:CreateScrollFrame(drop, { width = 40 })
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", drop, "TOPLEFT", 1, -1)
    scroll:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", -1, DETAIL_H + 2)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", OnWheel)
    scroll:SetFrameLevel(drop:GetFrameLevel() + 4)

    local detail = OneWoW_GUI:CreateLayoutFrame(drop)
    detail:SetPoint("BOTTOMLEFT", drop, "BOTTOMLEFT", 8, 6)
    detail:SetPoint("BOTTOMRIGHT", drop, "BOTTOMRIGHT", -8, 6)
    detail:SetHeight(DETAIL_H - 8)
    local detailTitle = OneWoW_GUI:CreateFS(detail, 11)
    detailTitle:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 0)
    detailTitle:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, 0)
    detailTitle:SetJustifyH("LEFT")
    detailTitle:SetWordWrap(false)
    local detailBody = OneWoW_GUI:CreateFS(detail, 10)
    detailBody:SetPoint("TOPLEFT", detailTitle, "BOTTOMLEFT", 0, -2)
    detailBody:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", 0, 0)
    detailBody:SetJustifyH("LEFT")
    detailBody:SetJustifyV("TOP")
    detailBody:SetWordWrap(true)
    drop.detailTitle = detailTitle
    drop.detailBody = detailBody

    resultsScroll = scroll
    OneWoW_GUI:RegisterFontRoot(drop)
    resultsContent = content
    resultsFrame = drop
    OneWoW_GUI:BindThemeColor(resultsFrame, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(resultsFrame, "border", "BORDER_FOCUS")
end

PaintDetail = function(hit)
    if not resultsFrame or not resultsFrame.detailTitle then
        return
    end
    if not hit then
        resultsFrame.detailTitle:SetText("")
        resultsFrame.detailBody:SetText("")
        return
    end
    local data = hit.data or {}
    local entry = hit.entry
    local title = data.title or data.path or ""
    resultsFrame.detailTitle:SetText(title)
    OneWoW_GUI:BindThemeColor(resultsFrame.detailTitle, "text", "TEXT_PRIMARY")
    local lines = {}
    local crumbs = data.path
    if crumbs and crumbs ~= "" and crumbs ~= title then
        tinsert(lines, crumbs)
    end
    if data.desc and data.desc ~= "" then
        tinsert(lines, data.desc)
    end
    local itemID = HitItem(data)
    if itemID then
        local place = ItemPlaceFact(itemID)
        if place then
            tinsert(lines, place)
        end
        local crafter = CrafterFact(itemID, entry)
        if crafter then
            tinsert(lines, crafter)
        end
        local ilvl = C_Item.GetDetailedItemLevelInfo(itemID)
        if type(ilvl) ~= "number" then
            local link = select(2, C_Item.GetItemInfo(itemID))
            if link then
                ilvl = C_Item.GetDetailedItemLevelInfo(link)
            end
        end
        if type(ilvl) == "number" and ilvl > 0 then
            tinsert(lines, format(ns.L["SEARCH_LINE_ILVL"], ilvl))
        end
    end
    local hint = HintText(entry)
    if hint and hint ~= "" then
        tinsert(lines, hint)
    end
    resultsFrame.detailBody:SetText(table.concat(lines, "\n"))
    OneWoW_GUI:BindThemeColor(resultsFrame.detailBody, "text", "TEXT_SECONDARY")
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

GroupOf = function(entry)
    local head = (entry.id or ""):match("^([^:]+)")
    if head == "mount" then
        return "mount"
    end
    if head == "toy" or head == "pet" or head == "ach" or head == "title" or head == "tmog" then
        return "collectible"
    end
    if head == "spell" then
        return "spell"
    end
    if head == "item" or head == "bag" or head == "store" or head == "recipe" or head == "farm" or head == "listitem" or head == "noteitem" then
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
        local speciesID = tonumber(rest)
        if speciesID then
            return (C_PetJournal.GetNumCollectedInfo(speciesID) or 0) > 0
        end
        return true
    elseif head == "tmog" then
        return entry.owned and true or false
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
    ShowResults(ApplyFilters(ns.SearchRegistry:Query(query, 80)))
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

local function ScheduleSearch(query, owner)
    CancelPending()
    if owner then
        anchorBox = owner
    end
    pendingSearch = C_Timer.After(DEBOUNCE, function()
        pendingSearch = nil
        if owner then
            anchorBox = owner
        end
        DoSearch(query)
    end)
end

local function HideResults()
    CancelPending()
    if resultsFrame then
        resultsFrame:Hide()
        resultsFrame:SetScript("OnUpdate", nil)
    end
    ApplyPaletteIdle()
end

CloseAfterNav = function()
    HideResults()
    if searchBox then
        searchBox:ClearFocus()
        searchBox:SetText("")
    end
    if paletteBox then
        ShowPalettePlaceholder()
        paletteBox:ClearFocus()
    end
    if searchBox and searchBox:GetText() == "" then
        ShowPlaceholder()
    end
    ApplyPaletteIdle()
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
        if resultsFrame._listWidth then
            PlaceResults(resultsFrame._listWidth)
        end
        if not overBox and not overPalette and not overResults then
            if not myself.timeOutside then
                myself.timeOutside = 0
            end
            myself.timeOutside = myself.timeOutside + elapsed
            if myself.timeOutside > DISMISS_DELAY then
                myself.timeOutside = nil
                if AbandonIfIdle then
                    AbandonIfIdle(box)
                else
                    HideResults()
                end
            end
        else
            myself.timeOutside = nil
        end
    end)
end

local isPlaceholder = true

function ShowPlaceholder()
    isPlaceholder = true
    searchBox:SetText(searchBox.placeholderText)
    OneWoW_GUI:BindThemeColor(searchBox, "text", "TEXT_MUTED")
end

local filterButtons = {}

local function FiltersNarrowed()
    local bar = SearchBarDB()
    if (bar.owned or "all") ~= "all" then
        return true
    end
    local groups = bar.groups
    for i = 1, #FILTER_GROUPS do
        if groups[FILTER_GROUPS[i].id] == false then
            return true
        end
    end
    return false
end

function PaintFilterButtons()
    local key = FiltersNarrowed() and "ACCENT_PRIMARY" or "TEXT_MUTED"
    for i = 1, #filterButtons do
        OneWoW_GUI:BindThemeColor(filterButtons[i].icon, "vertex", key)
    end
end

--- The bar stays up while its own menu is open. Focus already left the box
--- on the click that opened it, so idle runs again once the menu closes.
local heldMenus = {}
local watchedMenus = {}

local function SearchMenuOpen()
    for menu in pairs(heldMenus) do
        if menu:IsShown() then
            return true
        end
    end
    return false
end

WatchMenu = function(menu)
    if not menu or not menu.HookScript or not menu.IsShown then
        return
    end
    heldMenus[menu] = true
    if watchedMenus[menu] then
        return
    end
    watchedMenus[menu] = true
    menu:HookScript("OnHide", function(myself)
        heldMenus[myself] = nil
        C_Timer.After(0, ApplyPaletteIdle)
    end)
end

local function PaletteEngaged()
    if paletteBox and paletteBox:HasFocus() then
        return true
    end
    if palette and palette:IsShown() and palette:IsMouseOver() then
        return true
    end
    if resultsFrame and resultsFrame:IsShown() and anchorBox == paletteBox then
        return true
    end
    if SearchMenuOpen() then
        return true
    end
    for i = 1, #filterButtons do
        local menu = filterButtons[i]._menu
        if menu and menu:IsShown() then
            return true
        end
    end
    return false
end

function ApplyPaletteIdle()
    if not palette then
        return
    end
    local mode = ns.db.global.searchBar.idle
    local engaged = PaletteEngaged()
    if mode == "hide" and not engaged then
        if palette:IsShown() then
            palette:Hide()
        end
        return
    end
    if not palette:IsShown() then
        if mode == "hide" then
            return
        end
        palette:Show()
    end
    if mode == "dim" and not engaged then
        palette:SetAlpha(IDLE_DIM)
    else
        palette:SetAlpha(1)
    end
end

function ShowPalettePlaceholder()
    if not paletteBox then
        return
    end
    paletteBox.placeholderText = ns.L["SEARCH"]
    paletteBox:SetText(paletteBox.placeholderText)
    OneWoW_GUI:BindThemeColor(paletteBox, "text", "TEXT_MUTED")
    if paletteBox.UpdateClearButton then
        paletteBox:UpdateClearButton()
    end
end

local function KeepingSearch(box)
    if box and box:HasFocus() then
        return true
    end
    if resultsFrame and resultsFrame._hold and GetTime() < resultsFrame._hold then
        return true
    end
    if resultsFrame and resultsFrame:IsShown() and resultsFrame:IsMouseOver() then
        return true
    end
    if box and box:IsMouseOver() then
        return true
    end
    if box == paletteBox and palette and palette:IsShown() and palette:IsMouseOver() then
        return true
    end
    if SearchMenuOpen() then
        return true
    end
    return false
end

local function ResetSearchBox(box)
    if box == paletteBox then
        local text = paletteBox:GetText()
        if text ~= "" and text ~= paletteBox.placeholderText then
            ShowPalettePlaceholder()
        end
    elseif box == searchBox and not isPlaceholder then
        ShowPlaceholder()
    end
end

function AbandonIfIdle(box)
    if not box or KeepingSearch(box) then
        return
    end
    HideResults()
    ResetSearchBox(box)
end

local function ScheduleAbandon(box)
    C_Timer.After(DISMISS_DELAY, function()
        if not box or box:HasFocus() then
            return
        end
        AbandonIfIdle(box)
    end)
end

local function BindingPressLine()
    local first, second = GetBindingKey("ONEWOW_SEARCH")
    if not first or first == "" then
        return format(ns.L["SEARCH_IDLE_UNBOUND"], KEY_BINDINGS)
    end
    local firstText = GetBindingText(first)
    if second and second ~= "" then
        return format(ns.L["SEARCH_IDLE_PRESS_TWO"], firstText, GetBindingText(second))
    end
    return format(ns.L["SEARCH_IDLE_PRESS"], firstText)
end

local function OpenIdleMenu(owner)
    local entries = {}
    local function addMode(mode, key)
        tinsert(entries, {
            kind = "check",
            label = ns.L[key],
            checked = ns.db.global.searchBar.idle == mode,
            action = function()
                ns.db.global.searchBar.idle = mode
                C_Timer.After(0, ApplyPaletteIdle)
            end,
        })
    end
    addMode("show", "SEARCH_IDLE_SHOW")
    addMode("dim", "SEARCH_IDLE_DIM")
    addMode("hide", "SEARCH_IDLE_HIDE")
    tinsert(entries, { kind = "divider" })
    tinsert(entries, { kind = "title", label = BindingPressLine() })
    OneWoW_GUI:ShowContextMenu(owner, entries)
end

local function SetOwnedMode(mode)
    SearchBarDB().owned = mode
    PaintFilterButtons()
    if Search.RefreshQuery then
        Search:RefreshQuery()
    end
end

local function BuildFilterItems()
    local items = {}
    items[#items + 1] = { type = "header", text = ns.L["SEARCH_FILTER_SHOW"] }
    for i = 1, #FILTER_GROUPS do
        local group = FILTER_GROUPS[i]
        local id = group.id
        items[#items + 1] = {
            type = "checkbox",
            text = ns.L[group.key],
            checked = GroupOn(id),
            onToggle = function(on)
                SearchBarDB().groups[id] = on and true or false
                PaintFilterButtons()
                if Search.RefreshQuery then
                    Search:RefreshQuery()
                end
            end,
        }
    end
    items[#items + 1] = { type = "divider" }
    items[#items + 1] = { type = "header", text = ns.L["SEARCH_FILTER_ONLY"] }
    local modeBoxes = {}
    local function addMode(mode, key)
        items[#items + 1] = {
            type = "checkbox",
            text = ns.L[key],
            checked = (SearchBarDB().owned or "all") == mode,
            onBind = function(cb)
                modeBoxes[mode] = cb
            end,
            onToggle = function(on)
                local box = modeBoxes[mode]
                if not on then
                    if box then box:SetChecked(true) end
                    return
                end
                SetOwnedMode(mode)
                for other, otherBox in pairs(modeBoxes) do
                    if other ~= mode then
                        otherBox:SetChecked(false)
                    end
                end
            end,
        }
    end
    addMode("all", "SEARCH_FILTER_ALL")
    addMode("owned", "SEARCH_FILTER_OWNED")
    addMode("missing", "SEARCH_FILTER_MISSING")
    return items
end

local function AttachSearchFilter(btn)
    OneWoW_GUI:AttachFilterMenu(btn, {
        searchable = false,
        menuWidth = 240,
        menuHeight = 420,
        buildItems = BuildFilterItems,
    })
    btn:HookScript("OnClick", function(myself)
        local menu = myself._menu
        if menu and not menu._oneWoWSearchIdle then
            menu._oneWoWSearchIdle = true
            menu:HookScript("OnHide", function()
                C_Timer.After(0, ApplyPaletteIdle)
            end)
        end
    end)
end

local function ShowFilterTip(myself)
    local key = FiltersNarrowed() and "ACCENT_HIGHLIGHT" or "TEXT_PRIMARY"
    OneWoW_GUI:BindThemeColor(myself.icon, "vertex", key)
    GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
    local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
    GameTooltip:SetText(ns.L["SEARCH_FILTER"], r, g, b)
    GameTooltip:Show()
end

local function HideFilterTip()
    PaintFilterButtons()
    GameTooltip:Hide()
end

local FILTER_ICON = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\_1wUsed\\window-filter.png"

local function FilterIcon(btn)
    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetSize(14, 14)
    tex:SetPoint("CENTER")
    tex:SetTexture(FILTER_ICON)
    btn.icon = tex
end

local function AttachFilterButton(box)
    local btn = OneWoW_GUI:CreateChromeButton(box, {
        chrome = false,
        width = 14,
        height = 14,
        onEnter = ShowFilterTip,
        onLeave = HideFilterTip,
    })
    btn:SetPoint("RIGHT", box, "RIGHT", -4, 0)
    btn:SetFrameLevel((box:GetFrameLevel() or 0) + 6)
    FilterIcon(btn)
    tinsert(filterButtons, btn)
    if box.clearButton then
        box.clearButton:ClearAllPoints()
        box.clearButton:SetPoint("RIGHT", btn, "LEFT", -2, 0)
    end
    local left, _, top, bottom = box:GetTextInsets()
    box:SetTextInsets(left, 40, top, bottom)
    AttachSearchFilter(btn)
    PaintFilterButtons()
end

local function Build(parent)
    local gui = OneWoW_GUI.Constants.GUI
    local box = OneWoW_GUI:CreateEditBox(parent, {
        name = "OneWoWSearchBox",
        width = gui.SEARCH_WIDTH,
        height = gui.SEARCH_HEIGHT,
        fontSize = 10,
        placeholderText = ns.L["SEARCH"],
        maxLetters = 80,
        onEnterPressed = OnSearchEnter,
        onEscapePressed = function(myself)
            isPlaceholder = true
            myself:SetText("")
            HideResults()
            ShowPlaceholder()
        end,
        onClear = function()
            isPlaceholder = true
            HideResults()
        end,
        onKeyDown = OnSearchKey,
        onFocusGained = function(myself)
            if isPlaceholder then
                if myself:GetText() ~= "" then
                    myself:SetText("")
                end
                OneWoW_GUI:BindThemeColor(myself, "text", "TEXT_PRIMARY")
                isPlaceholder = false
            end
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_FOCUS")
        end,
        onFocusLost = function(myself)
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_DEFAULT")
            ScheduleAbandon(myself)
        end,
        onTextChanged = function(text, userInput)
            if not userInput or isPlaceholder then
                return
            end
            anchorBox = box
            if #text >= MIN_CHARS then
                ScheduleSearch(text, box)
                StartDismissWatcher()
            else
                HideResults()
            end
        end,
    })

    AttachFilterButton(box)

    searchBox = box
    box:HookScript("OnHide", function()
        if isPlaceholder then
            return
        end
        HideResults()
        ShowPlaceholder()
    end)

    EnsureResults()
end

local function Paint()
    OneWoW_GUI:BindThemeColor(searchBox, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(searchBox, "border", "BORDER_DEFAULT")
    OneWoW_GUI:ApplyFont(searchBox, 10)
    OneWoW_GUI:BindThemeColor(resultsFrame, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(resultsFrame, "border", "BORDER_FOCUS")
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

--- The search field uses the same round panel as the rest of the suite.
local function PaintPill(focused)
    if not palette or not palette._roundChrome then
        return
    end
    OneWoW_GUI:BindThemeColor(palette, "bg", "BG_SECONDARY")
    OneWoW_GUI:BindThemeColor(palette, "border", focused and "BORDER_FOCUS" or "BORDER_SUBTLE")
end

local function EnsurePalette()
    if palette then
        return
    end

    palette = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoWSearchPalette",
        width = PALETTE_W,
        height = PALETTE_H,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    palette:SetFrameStrata("FULLSCREEN_DIALOG")
    palette:SetFrameLevel(200)
    palette:Hide()
    palette:SetScript("OnEnter", function()
        if palette:GetAlpha() < 1 then
            palette:SetAlpha(1)
        end
    end)
    palette:SetScript("OnLeave", function(myself)
        -- Crossing onto the text box or icon also fires OnLeave. Recheck the
        -- strip bounds after the mouse focus settles.
        C_Timer.After(0, function()
            if myself:IsMouseOver() then
                return
            end
            ApplyPaletteIdle()
        end)
    end)
    if not OneWoW_GUI:RestoreWindowPosition(palette, ns.db.global.searchBar) then
        palette:SetPoint("TOP", UIParent, "TOP", 0, -20)
    end
    palette:SetSize(PALETTE_W, PALETTE_H)
    palette:Hide()

    local grip = OneWoW_GUI:CreateChromeButton(palette, {
        chrome = false,
        clicks = { "LeftButtonUp", "RightButtonUp" },
        onClick = function(myself, button)
            if button == "RightButton" then
                OpenIdleMenu(myself)
                return
            end
            paletteBox:SetFocus()
        end,
        onEnter = function(myself)
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:SetText(ns.L["SEARCH_DRAG"], tr, tg, tb)
            GameTooltip:AddLine(ns.L["SEARCH_GRIP_MENU"], sr, sg, sb, true)
            GameTooltip:Show()
        end,
        onLeave = function()
            GameTooltip:Hide()
        end,
    })
    grip:SetPoint("TOPLEFT", palette, "TOPLEFT", 8, 0)
    grip:SetPoint("BOTTOMLEFT", palette, "BOTTOMLEFT", 8, 0)
    grip:SetWidth(PALETTE_H)
    grip:SetFrameLevel(palette:GetFrameLevel() + 6)
    local gripTex = grip:CreateTexture(nil, "OVERLAY")
    gripTex:SetSize(18, 18)
    gripTex:SetPoint("CENTER", 1, 0)
    local function PaintGrip()
        gripTex:SetTexture(OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme") or "horde"))
    end
    PaintGrip()
    OneWoW_GUI:RegisterSettingsCallback("OnIconThemeChanged", grip, PaintGrip)

    local filterBtn = OneWoW_GUI:CreateChromeButton(palette, {
        chrome = false,
        width = PALETTE_H,
        onEnter = ShowFilterTip,
        onLeave = HideFilterTip,
    })
    filterBtn:SetPoint("TOPRIGHT", palette, "TOPRIGHT", 0, 0)
    filterBtn:SetPoint("BOTTOMRIGHT", palette, "BOTTOMRIGHT", 0, 0)
    filterBtn:SetFrameLevel(palette:GetFrameLevel() + 6)
    FilterIcon(filterBtn)
    tinsert(filterButtons, filterBtn)
    OneWoW_GUI:BindWindowDrag(palette, {
        handles = { palette, grip, filterBtn },
        onStop = function(myself)
            OneWoW_GUI:SaveWindowPosition(myself, ns.db.global.searchBar)
        end,
    })
    AttachSearchFilter(filterBtn)
    PaintFilterButtons()

    local box = OneWoW_GUI:CreateEditBox(palette, {
        chrome = false,
        height = 26,
        fontSize = 13,
        textInsets = { 2, 18, 0, 0 },
        maxLetters = 80,
        placeholderText = ns.L["SEARCH"],
        showClear = true,
        onClear = function()
            HideResults()
        end,
        onEnterPressed = OnSearchEnter,
        onEscapePressed = function()
            HideResults()
            ShowPalettePlaceholder()
            if ns.db.global.searchBar.idle == "hide" then
                palette:Hide()
            end
        end,
        onKeyDown = OnSearchKey,
        onFocusGained = function()
            PaintPill(true)
            palette:SetAlpha(1)
        end,
        onFocusLost = function()
            PaintPill(false)
            ApplyPaletteIdle()
            ScheduleAbandon(box)
        end,
        onTextChanged = function(text, userInput)
            if not userInput then
                return
            end
            if text == "" then
                HideResults()
                return
            end
            anchorBox = box
            if #text >= MIN_CHARS then
                ScheduleSearch(text, box)
                StartDismissWatcher()
            else
                HideResults()
            end
        end,
    })
    box:SetPoint("LEFT", grip, "RIGHT", 0, 0)
    box:SetPoint("RIGHT", filterBtn, "LEFT", -2, 0)
    box:SetFrameLevel(palette:GetFrameLevel() + 8)
    box:SetShadowColor(0, 0, 0, 0.9)
    box:SetShadowOffset(1, -1)
    if box.clearButton then
        box.clearButton:ClearAllPoints()
        box.clearButton:SetPoint("RIGHT", box, "RIGHT", -1, 0)
    end
    paletteBox = box
    palette:HookScript("OnHide", function()
        if anchorBox == paletteBox and resultsFrame and resultsFrame:IsShown() then
            resultsFrame:Hide()
            resultsFrame:SetScript("OnUpdate", nil)
        end
        ShowPalettePlaceholder()
    end)
    ShowPalettePlaceholder()
    OneWoW_GUI:BindThemePainter(palette, function()
        PaintPill(paletteBox:HasFocus())
    end)
    local function FitPalette()
        if paletteBox.FitTextInside then
            paletteBox:FitTextInside()
        end
        local textH = paletteBox:GetHeight() or 26
        local barH = textH + 6
        if barH < PALETTE_H then barH = PALETTE_H end
        if math.abs((palette:GetHeight() or 0) - barH) > 0.5 then
            palette:SetHeight(barH)
        end
    end
    OneWoW_GUI:AddFontReflow(palette, FitPalette)
    OneWoW_GUI:RegisterFontRoot(palette)
    FitPalette()
end

--- Open the search palette, or hide it when it is already focused in hide mode.
--- Bound from Bindings.xml.
function Search:Open()
    EnsurePalette()
    EnsureResults()
    local idle = ns.db.global.searchBar.idle
    if idle == "hide" and palette:IsShown() and paletteBox:HasFocus() then
        ShowPalettePlaceholder()
        paletteBox:ClearFocus()
        HideResults()
        palette:Hide()
        return
    end
    anchorBox = paletteBox
    palette:Show()
    palette:SetAlpha(1)
    paletteBox:SetFocus()
    local text = paletteBox:GetText()
    if text ~= "" and text ~= paletteBox.placeholderText then
        paletteBox:HighlightText()
    end
end

ns.Locale:OnApply(function()
    if searchBox then
        searchBox.placeholderText = ns.L["SEARCH"]
        if isPlaceholder then
            searchBox:SetText(searchBox.placeholderText)
        end
    end
    if paletteBox then
        local previous = paletteBox.placeholderText
        paletteBox.placeholderText = ns.L["SEARCH"]
        local text = paletteBox:GetText()
        if text == previous or text == "" then
            ShowPalettePlaceholder()
        end
    end
end)

ns:RegisterCoreLoginHandler("SearchPalette", function()
    if ns.db.global.searchBar.idle == "hide" then
        return
    end
    EnsurePalette()
    ShowPalettePlaceholder()
    palette:Show()
    ApplyPaletteIdle()
end)
--- Open the floating search bar with a live query so results render on screen.
---@param query string
function Search:DemoQuery(query)
    EnsurePalette()
    EnsureResults()
    anchorBox = paletteBox
    palette:Show()
    palette:SetAlpha(1)
    paletteBox:SetText(query or "OneWoW")
    paletteBox:SetCursorPosition(#(query or "OneWoW"))
    paletteBox:SetFocus()
    self:RefreshQuery()
end

--- Clear and close any demo query on the floating search bar, restoring idle state.
function Search:CloseDemo()
    if not palette or not paletteBox then
        return
    end
    ShowPalettePlaceholder()
    paletteBox:ClearFocus()
    HideResults()
    if ns.db.global.searchBar.idle == "hide" then
        palette:Hide()
    else
        ApplyPaletteIdle()
    end
end
