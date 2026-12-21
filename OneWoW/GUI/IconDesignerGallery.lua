local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants
local Designer = ns.IconDesigner
local columns, maxRows, cell, gap = 15, 4, 44, 6

local function DirectKey(text)
    text = strtrim(text):gsub("/", "\\")
    if text == "" or #text > 256 then return nil end
    local key = text
    if not text:find(":", 1, true) then
        if text:match("^%d+$") then
            key = "id:" .. text
        elseif text:lower():find("^interface\\") then
            key = "texture:" .. text
        elseif text:find("%.%a+$") then
            key = "file:" .. text
        elseif text:match("^[%w_%-]+$") and not C_Texture.GetAtlasInfo(text) then
            if not GetFileIDFromPath("Interface\\Icons\\" .. text) then return nil end
            key = "texture:interface\\icons\\" .. text
        else
            key = "atlas:" .. text
        end
    end
    key = Designer.ArtworkKey(key)
    if key and key:find("^file:") and not Designer.ResolveArtwork("icon", key) then
        return Designer.ArtworkKey("media:customoverlays\\" .. key:sub(6))
    end
    return key
end

-- Blizzard returns file IDs and loose icon names. Keep just their stable
-- keys while browsing, not a texture or frame for each item and spell.
local function GameIcons(dialog, names)
    local list = {}
    GetLooseMacroIcons(list)
    GetLooseMacroItemIcons(list)
    GetMacroIcons(list)
    GetMacroItemIcons(list)
    local keys, ids, seen = {}, {}, {}
    for _, value in ipairs(list) do
        local id = tonumber(value)
        local key = id and "id:" .. id or "texture:interface\\icons\\" .. value:lower()
        if not id then
            id = Designer.FileID({ icon = key })
            if id then
                key = "id:" .. id
                names[key] = value
            end
        end
        if id then
            ids[id] = true
        end
        if (id or not dialog.fileIDOnly) and not seen[key] and Designer.ArtworkKey(key) then
            seen[key] = true
            tinsert(keys, key)
        end
    end
    dialog.gameIDs = ids
    return keys
end

local function FilterEntries(spec, selected, changed, menu)
    local function Check(entries, label, id)
        if not id then return end
        local entry = {
            kind = "check",
            label = label,
            checked = selected[id] == true,
            keepOpen = true,
        }
        entry.action = function()
            selected[id] = not selected[id] or nil
            entry.checked = selected[id] == true
            changed()
        end
        tinsert(entries, entry)
    end
    local entries = {
        { label = RESET, action = function() wipe(selected); changed() end },
        { kind = "divider" },
    }
    Check(entries, SPELLS, spec.ability)
    Check(entries, ACHIEVEMENTS, spec.achievement)
    Check(entries, AUCTION_CATEGORY_HOUSING, spec.housing)
    local function Group(label, items, all, more, heading, firstHeading)
        local sub = {}
        Check(sub, label, all)
        if firstHeading then tinsert(sub, { kind = "title", label = firstHeading }) end
        for _, item in ipairs(items) do Check(sub, item.label, item.category) end
        if more then
            tinsert(sub, { kind = "title", label = heading })
            for _, item in ipairs(more) do Check(sub, item.label, item.category) end
        end
        tinsert(entries, {
            kind = "submenu",
            label = label,
            openSub = function(row)
                menu:ShowFlyout(1, row, sub)
            end,
        })
    end
    Group(CLASS, spec.classes)
    Group(spec.cultureLabel, spec.cultures)
    Group(AUCTION_CATEGORY_WEAPONS, spec.melee, spec.weaponAll, spec.ranged, AUCTION_SUBCATEGORY_RANGED, MELEE)
    Group(AUCTION_CATEGORY_ARMOR, spec.armorTypes, nil, spec.slots, ALL_INVENTORY_SLOTS)
    Group(STRING_SCHOOL_MAGIC, spec.magic)
    Group(FACTION, spec.factions)
    Group(TRADE_SKILLS, spec.professions, spec.professionAll)
    Group(ITEMS, spec.items, spec.itemAll)
    return entries
end

local function Title(key)
    if key == "none" then return NONE end
    local name = key:match(":(.*)$")
    return name:match("([^\\]+)$") or name
end

local function Matches(key, category)
    if category == "all" then return true end
    if category == "effects" then
        return key:find("glow") or key:find("Glow") or key:find("FX") or key:find("Swirl") or key:find("Burst")
    end
    if category == "file" then return key:find("^file:") or key:find("^media:customoverlays\\") end
    return key:find("^" .. category .. ":")
end

local function GalleryKeys(dialog, category, game)
    local store = Designer.Store()
    if category == "recent" then
        local keys, seen = {}, {}
        for _, key in ipairs(store.recent) do
            local canon = Designer.ArtworkKey(key)
            if canon and not seen[canon] then
                seen[canon] = true
                tinsert(keys, canon)
            end
        end
        wipe(store.recent)
        for _, key in ipairs(keys) do
            tinsert(store.recent, key)
        end
        return store.recent
    end
    if category == "game" then return game end
    if category == "all" then
        local keys, seen = { "none" }, { none = true }
        local function Take(list)
            if not list then return end
            for _, key in ipairs(list) do
                local canon = key == "none" and key or Designer.ArtworkKey(key)
                if canon and canon ~= "none" and not seen[canon] then
                    seen[canon] = true
                    tinsert(keys, canon)
                end
            end
        end
        Take(dialog.choices[dialog.layer])
        for _, group in ipairs(ns.PickerCatalog.groups) do
            Take(dialog.choices[group.label])
        end
        for _, folder in ipairs(ns.PickerCatalog.folders) do
            Take(dialog.choices[folder])
        end
        Take(game)
        for key in pairs(store.customFiles) do
            local canon = Designer.ArtworkKey(key)
            if canon and not seen[canon] and dialog.resolve(dialog.layer, canon) then
                seen[canon] = true
                tinsert(keys, canon)
            end
        end
        local rest = {}
        for i = 2, #keys do
            tinsert(rest, keys[i])
        end
        sort(rest)
        for i, key in ipairs(rest) do
            keys[i + 1] = key
        end
        return keys
    end
    if dialog.choices[category] then
        return dialog.choices[category]
    end
    local keys, seen = {}, {}
    for _, id in ipairs({ "icon", "background", "frame" }) do
        for _, key in ipairs(dialog.choices[id]) do
            if not seen[key] and Matches(key, category) then
                seen[key] = true
                tinsert(keys, key)
            end
        end
    end
    if category == "file" then
        for key in pairs(store.customFiles) do
            if not seen[key] and dialog.resolve(dialog.layer, key) then tinsert(keys, key) end
        end
        sort(keys)
    end
    return keys
end

local function CreateArtworkHelp(dialog, instructions)
    local body, text
    local pad = C.GUI.PADDING
    local function Fit()
        text:SetWidth(math.max(1, body:GetWidth() - pad * 2 - C.GUI.SCROLLBAR_CONTENT_GUTTER))
        body:SetHeight(text:GetStringHeight() + pad * 2)
    end
    local help = OneWoW_GUI:CreateDialog({
        name = "OneWoWIconArtworkHelp", title = ns.L["PICKER_CUSTOM_HELP"],
        width = 380, height = 360, showScrollFrame = true, relayout = Fit,
    })
    body = help.scrollContent
    text = OneWoW_GUI:CreateFS(body, 13)
    text:SetPoint("TOPLEFT", pad, -pad)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(true)
    text:SetNonSpaceWrap(true)
    text:SetSpacing(3)
    text:SetText(instructions)
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
    local frame, owner = help.frame, dialog.frame
    frame:HookScript("OnShow", function()
        frame:SetScale(owner:GetScale())
        frame:ClearAllPoints()
        local space = UIParent:GetWidth() / owner:GetScale() - owner:GetRight()
        if space < frame:GetWidth() + gap and owner:GetLeft() > space then
            frame:SetPoint("TOPRIGHT", owner, "TOPLEFT", -gap, 0)
        else
            frame:SetPoint("TOPLEFT", owner, "TOPRIGHT", gap, 0)
        end
        Fit()
        help.scrollFrame:SetVerticalScroll(0)
        frame:Raise()
    end)
    return frame
end

function Designer.BuildGallery(dialog, parent)
    local L = ns.L
    local panel = Designer.Panel(parent)
    local category, page, game, currentLayer
    local perPage = columns * maxRows
    local matches, cells = {}, {}
    local filters = panel:Row(28)
    local grid = panel:Row(maxRows * (cell + gap) - gap)
    local nav = panel:Row(28)
    local direct = panel:Row(28)
    local sources = {
        { "all", ALL },
        { "recent", L["PICKER_RECENT"] },
        { "file", CUSTOM },
        { "media", C.BRAND_NAME },
        { kind = "divider" },
    }
    local rest = {
        { "atlas", L["PICKER_ATLASES"] }, { "game", L["PICKER_GAME"] },
        { "frame", L["PICKER_FRAMES"] }, { "background", L["PICKER_BACKGROUNDS"] },
        { "effects", EFFECTS_SUBHEADER },
    }
    local mergedFolders = {}
    for _, group in ipairs(ns.PickerCatalog.groups) do
        tinsert(rest, { group.label, L[group.label] })
        if group.folders then
            for _, folder in ipairs(group.folders) do
                mergedFolders[folder] = true
            end
        end
    end
    for _, folder in ipairs(ns.PickerCatalog.folders) do
        if folder ~= "_1wUsed" and not mergedFolders[folder] then
            tinsert(rest, { folder, folder })
        end
    end
    sort(rest, function(a, b)
        return a[2]:lower() < b[2]:lower()
    end)
    for _, entry in ipairs(rest) do
        tinsert(sources, entry)
    end
    local menu = Designer.Choice(filters, 240, nil, sources, function(value)
        category, page = value, 1
        panel:Filter()
        dialog:Layout()
    end)
    menu:SetPoint("LEFT")
    menu.filter = function(value)
        if not dialog.static then return true end
        return value == "recent"
            or (dialog.crestOnly and value == "all") or (dialog.fileIDOnly and value == "game")
    end
    local catalog, job, lastQuery
    local categoriesSelected, names = {}, {}
    local function StopSearch()
        if job then job:Cancel(); job = nil end
        lastQuery = nil
    end
    local function Label(key)
        if not key then return "" end
        return names[key] and names[key] .. " (" .. Title(key) .. ")" or Title(key)
    end
    local instructions = string.format(L["PICKER_CUSTOM_STEPS"], C.MEDIA_BASE .. "Picker\\", USE)
        .. "\n\n" .. L["PICKER_CUSTOM_SIZE"]
    local guide = OneWoW_GUI:CreateFS(grid, 12)
    guide:SetPoint("CENTER")
    guide:SetWordWrap(true)
    guide:SetNonSpaceWrap(true)
    guide:SetText(instructions)
    OneWoW_GUI:BindThemeColor(guide, "text", "TEXT_SECONDARY")
    function grid.reflow(width)
        if not guide:IsShown() then return grid.baseHeight end
        guide:SetWidth(math.max(1, width - C.GUI.PADDING * 2))
        return math.max(grid.baseHeight, guide:GetStringHeight() + gap * 2)
    end
    local help
    local helpButton = OneWoW_GUI:CreateIconButton(filters, {
        iconTexture = C.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\help.png", tint = true, size = 28,
        tooltipTitle = L["PICKER_CUSTOM_HELP"], tooltipAnchor = "ANCHOR_TOP",
        onClick = function()
            help = help or CreateArtworkHelp(dialog, instructions)
            help:SetShown(not help:IsShown())
        end,
    })
    helpButton:SetPoint("RIGHT")
    helpButton:HookScript("OnHide", function()
        if help then help:Hide() end
    end)
    local search = OneWoW_GUI:CreateEditBox(filters, {
        placeholderText = L["SEARCH"], maxLetters = 100,
        onTextChanged = function()
            if category then
                page = 1
                panel:Filter()
                if category == "file" then dialog:Layout() end
            end
        end,
    })
    local filter = OneWoW_GUI:CreateFitTextButton(filters, {
        text = FILTER,
        onClick = function(button)
            local menu
            local entries = FilterEntries(catalog.GetFilterSpec(), categoriesSelected, function()
                page, lastQuery = 1, nil
                panel:Filter()
            end, {
                ShowFlyout = function(_, level, row, sub)
                    menu:ShowFlyout(level, row, sub)
                end,
            })
            menu = OneWoW_GUI:ShowContextMenu(button, entries)
        end,
    })
    filter:SetPoint("LEFT", menu, "RIGHT", 10, 0)
    local hint = OneWoW_GUI:CreateFS(nav, 12)
    hint:SetPoint("LEFT")
    hint:SetJustifyH("LEFT")
    hint:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_ACCENT")
    local nextPage = OneWoW_GUI:CreateFitTextButton(nav, {
        text = NEXT, onClick = function() page = page + 1; panel:PaintPage() end,
    })
    nextPage:SetPoint("RIGHT")
    local count = OneWoW_GUI:CreateFS(nav, 12)
    count:SetWidth(98)
    count:SetPoint("RIGHT", nextPage, "LEFT", -4, 0)
    OneWoW_GUI:BindThemeColor(count, "text", "TEXT_SECONDARY")
    local back = OneWoW_GUI:CreateFitTextButton(nav, {
        text = PREVIOUS, onClick = function() page = page - 1; panel:PaintPage() end,
    })
    back:SetPoint("RIGHT", count, "LEFT", -4, 0)
    hint:SetPoint("RIGHT", back, "LEFT", -10, 0)
    local function SelectionText()
        local key = dialog.draft[dialog.layer]
        hint:SetText(job and SEARCH .. "..." or guide:IsShown() and L["PICKER_CUSTOM_HELP"]
            or #matches == 0 and L["PICKER_EMPTY"] or L["PICKER_LAYER"] .. ": " .. Label(key))
    end
    for i = 1, perPage do
        local button = OneWoW_GUI:CreateTextureIconButton(grid, {
            width = cell, height = cell, iconInset = 4,
            iconTexture = C.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\window-clear.png",
            onClick = function(self) dialog:Select(self.key) end,
        })
        button:SetPoint("TOPLEFT", ((i - 1) % columns) * (cell + gap), -math.floor((i - 1) / columns) * (cell + gap))
        button:HookScript("OnEnter", function(self) hint:SetText(Label(self.key)) end)
        button:HookScript("OnLeave", SelectionText)
        cells[i] = button
    end
    local function Use(box)
        local key = DirectKey(box:GetSearchText())
        if key and dialog:Allowed(key) and dialog.resolve(dialog.layer, key) then
            if Matches(key, "file") then
                Designer.Store().customFiles[key] = true
            end
            dialog:Select(key)
            box:ClearFocus()
            hint:SetText(Title(key))
        else
            hint:SetText(L["PICKER_INVALID"])
        end
    end
    local input = OneWoW_GUI:CreateEditBox(direct, {
        placeholderText = L["PICKER_INPUT"], maxLetters = 256, onEnterPressed = Use,
        onTextChanged = function(text, user)
            if not user or text == "" then return end
            local key = DirectKey(text)
            hint:SetText(key and dialog:Allowed(key) and dialog.resolve(dialog.layer, key) and Title(key) or L["PICKER_INVALID"])
        end,
    })
    local use = OneWoW_GUI:CreateFitTextButton(direct, { text = USE, onClick = function() Use(input) end })
    use:SetPoint("RIGHT")
    input:SetPoint("LEFT")
    input:SetPoint("RIGHT", use, "LEFT", -10, 0)

    function panel:PaintPage()
        local enabled = dialog.draft.style[dialog.layer].visible
        local total = math.max(1, math.ceil(#matches / perPage))
        page = math.max(1, math.min(page, total))
        back:SetEnabled(enabled and page > 1)
        nextPage:SetEnabled(enabled and page < total)
        count:SetText(page .. " / " .. total)
        local selected = dialog.draft[dialog.layer]
        guide:SetShown(category == "file" and #matches == 0 and strtrim(search:GetSearchText()) == "")
        for i, button in ipairs(cells) do
            local key = i <= perPage and matches[(page - 1) * perPage + i] or nil
            button.key = key
            button:SetShown(key ~= nil)
            if key then
                local art = key ~= "none" and dialog.resolve(dialog.layer, key)
                if art and art.atlas then
                    button.icon:SetAtlas(art.atlas, false, nil, true)
                else
                    button.icon:SetTexture(art and art.texture or C.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\window-clear.png")
                    button.icon:SetTexCoord(0, 1, 0, 1)
                end
                button:SetEnabled(enabled and (key == "none" or not not art))
                button:SetActive(selected == key)
            end
        end
        SelectionText()
    end
    -- Keep pagination and direct entry in view, even with a taller pin preview
    -- or larger fonts. Preserve the first visible result across size changes.
    function panel:Fit(height)
        local controls = self:Measure() - grid:GetHeight()
        local rows = math.floor((height - controls + gap) / (cell + gap))
        rows = math.max(1, math.min(maxRows, rows))
        if rows * columns == perPage then return end
        local first = (page - 1) * perPage
        perPage = rows * columns
        page = math.floor(first / perPage) + 1
        grid.baseHeight = rows * (cell + gap) - gap
        self:PaintPage()
    end
    -- The optional game catalog supplies names and category bits, never a second picker.
    local function SearchGame(query)
        query = catalog.NormalizeQuery(query)
        if query == lastQuery then return end
        StopSearch()
        lastQuery = query
        local categories = {}
        for id in pairs(categoriesSelected) do tinsert(categories, id) end
        local predicate = catalog.CategoryPredicate(categories)
        local found, seen = {}, {}
        matches = {}
        local provider, ids, filesOnly = catalog, dialog.gameIDs, dialog.fileIDOnly
        job = ns.ChunkedJob.Start({
            budgetMs = 4,
            run = function(shouldYield)
                for index, info in provider.EnumerateIcons() do
                    local file = info.file and info.file > 0 and info.file
                    if file then ids[file] = true end
                    if (file or (not filesOnly and info.atlas and info.name))
                        and (not predicate or predicate(index)) and provider.NameMatches(info, query) then
                        local key = file and "id:" .. file or "atlas:" .. info.name
                        if not seen[key] and (file or (Designer.ArtworkKey(key) and C_Texture.GetAtlasInfo(info.name))) then
                            seen[key] = true
                            if file and info.name then
                                names[key] = info.name
                            end
                            tinsert(found, key)
                        end
                    end
                    ns.ChunkedJob.YieldIfNeeded(shouldYield)
                end
                if not predicate then
                    for _, key in ipairs(game) do
                        if not seen[key] and (query == "" or key:find(query, 1, true)
                            or (names[key] and provider.NormalizeQuery(names[key]):find(query, 1, true))) then
                            tinsert(found, key)
                        end
                        ns.ChunkedJob.YieldIfNeeded(shouldYield)
                    end
                end
            end,
            onComplete = function()
                job, matches = nil, found
                panel:PaintPage()
                dialog:Paint()
            end,
        })
    end
    function panel:Filter()
        if (category == "game" or category == "all" or dialog.fileIDOnly) and not game then
            game = GameIcons(dialog, names)
            catalog = OneWoW_QoL_API and OneWoW_QoL_API.GetIconCatalog()
        end
        local withFilters = category == "game" and catalog ~= nil
        filter:SetShown(withFilters)
        helpButton:SetShown(category == "file")
        search:ClearAllPoints()
        search:SetPoint("LEFT", withFilters and filter or menu, "RIGHT", 10, 0)
        if category == "file" then
            search:SetPoint("RIGHT", helpButton, "LEFT", -10, 0)
        else
            search:SetPoint("RIGHT")
        end
        local query = strtrim(search:GetSearchText()):lower()
        if withFilters then
            filter:SetFitText(next(categoriesSelected) and FILTER .. " *" or FILTER)
            SearchGame(query)
            self:PaintPage()
            return
        end
        StopSearch()
        local keys = GalleryKeys(dialog, category, game)
        local restricted = dialog.static and category ~= "game"
        if query == "" and not restricted then
            matches = keys
        else
            matches = {}
            for _, key in ipairs(keys) do
                if (not restricted or dialog:Allowed(key)) and (key:lower():find(query, 1, true)
                    or (names[key] and names[key]:lower():find(query, 1, true))) then
                    tinsert(matches, key)
                end
            end
        end
        self:PaintPage()
    end
    function panel:Reset()
        StopSearch()
        wipe(categoriesSelected)
        wipe(names)
        category, currentLayer, page = nil, nil, 1
        game, dialog.gameIDs, catalog = nil, nil, nil
        direct:SetShown(not dialog.crestOnly)
        search:SetText("")
        search:RestorePlaceholder()
        input:SetText("")
        input:RestorePlaceholder()
    end
    function panel:Sync()
        local enabled = dialog.draft.style[dialog.layer].visible
        self:SetAlpha(enabled and 1 or 0.4)
        menu:SetEnabled(enabled)
        filter:SetEnabled(enabled)
        use:SetEnabled(enabled)
        if not enabled then
            search:ClearFocus()
            input:ClearFocus()
        end
        search:SetEnabled(enabled)
        search.clearButton:SetEnabled(enabled)
        input:SetEnabled(enabled)
        input.clearButton:SetEnabled(enabled)
        if currentLayer ~= dialog.layer then
            self:Reset()
            currentLayer, category = dialog.layer, dialog.fileIDOnly and "game" or "all"
            menu:Sync(category)
        end
        self:Filter()
    end
    panel:HookScript("OnHide", function()
        StopSearch()
        game, matches, catalog = nil, {}, nil
        wipe(names)
    end)
    return panel
end
