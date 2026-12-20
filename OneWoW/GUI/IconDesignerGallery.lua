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
    return Designer.ArtworkKey(key)
end

-- Blizzard returns file IDs and loose icon names. Keep just their stable
-- keys while browsing, not a texture or frame for each item and spell.
local function GameIcons(dialog)
    local list = {}
    GetLooseMacroIcons(list)
    GetLooseMacroItemIcons(list)
    GetMacroIcons(list)
    GetMacroItemIcons(list)
    local keys, seen = {}, {}
    local ids = dialog.fileIDOnly and {} or nil
    for _, value in ipairs(list) do
        local key = tonumber(value) and "id:" .. value or "texture:interface\\icons\\" .. value:lower()
        if not seen[key] and Designer.ArtworkKey(key) then
            seen[key] = true
            if ids then
                local id = tonumber(value) or Designer.FileID({ icon = key })
                if id and not ids[id] then
                    ids[id] = true
                    tinsert(keys, "id:" .. id)
                end
            else
                tinsert(keys, key)
            end
        end
    end
    dialog.gameIDs = ids
    return keys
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
    if category == "shapes" then
        return key:find("round") or key:find("Circle") or key:find("white8x8")
            or key:find("Square") or key:find("RaidTargetingIcon")
    end
    return key:find("^" .. category .. ":")
end

local function GalleryKeys(dialog, category, game)
    local store = Designer.Store()
    if category == "recent" then return store.recent end
    if category == "game" then return game end
    if category == "favorites" then
        local keys = {}
        for key in pairs(store.favorites) do tinsert(keys, key) end
        sort(keys)
        return keys
    end
    if category == "all" or dialog.choices[category] then
        return dialog.choices[category] or dialog.choices[dialog.layer]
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
    return keys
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
    local menu = Designer.Choice(filters, 196, nil, {
        { "all", ALL }, { "favorites", FAVORITES }, { "recent", L["PICKER_RECENT"] },
        { "media", C.BRAND_NAME }, { "atlas", L["PICKER_ATLASES"] }, { "game", L["PICKER_GAME"] },
        { "file", CUSTOM }, { "shapes", L["OVR_ICON_CAT_SHAPES"] },
        { "frame", L["PICKER_FRAMES"] }, { "background", L["PICKER_BACKGROUNDS"] },
        { "effects", EFFECTS_SUBHEADER },
    }, function(value)
        category, page = value, 1
        panel:Filter()
    end)
    menu:SetPoint("LEFT")
    menu.filter = function(value)
        if not dialog.static then return true end
        return value == "favorites" or value == "recent"
            or (dialog.crestOnly and value == "all") or (dialog.fileIDOnly and value == "game")
    end
    local favorite = OneWoW_GUI:CreateIconButton(filters, {
        size = 24, check = true, tint = true, iconTexture = C.MEDIA_BASE .. "icon-fav.png",
        tooltipTitle = SOCIAL_UI_FRIENDS_LIST_FAVORITE_TOOLTIP,
        onToggle = function(active)
            local key = dialog.draft[dialog.layer]
            if key ~= "none" then Designer.Store().favorites[key] = active or nil end
            panel:Filter()
        end,
    })
    favorite:SetPoint("RIGHT")
    local search = OneWoW_GUI:CreateEditBox(filters, {
        placeholderText = L["SEARCH"], maxLetters = 100,
        onTextChanged = function()
            if category then
                page = 1
                panel:Filter()
            end
        end,
    })
    search:SetPoint("LEFT", menu, "RIGHT", 10, 0)
    search:SetPoint("RIGHT", favorite, "LEFT", -10, 0)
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
        hint:SetText(#matches == 0 and L["PICKER_EMPTY"] or L["PICKER_LAYER"] .. ": " .. Title(key))
    end
    for i = 1, perPage do
        local button = OneWoW_GUI:CreateTextureIconButton(grid, {
            width = cell, height = cell, iconInset = 4,
            iconTexture = C.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-clear.png",
            onClick = function(self) dialog:Select(self.key) end,
        })
        button:SetPoint("TOPLEFT", ((i - 1) % columns) * (cell + gap), -math.floor((i - 1) / columns) * (cell + gap))
        button:HookScript("OnEnter", function(self) hint:SetText(Title(self.key)) end)
        button:HookScript("OnLeave", SelectionText)
        cells[i] = button
    end
    local function Use(box)
        local key = DirectKey(box:GetSearchText())
        if key and dialog:Allowed(key) and dialog.resolve(dialog.layer, key) then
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
        favorite:SetEnabled(enabled and selected ~= "none" and not not dialog:Allowed(selected))
        favorite:SetActiveVisual(Designer.Store().favorites[selected] == true)
        for i, button in ipairs(cells) do
            local key = i <= perPage and matches[(page - 1) * perPage + i] or nil
            button.key = key
            button:SetShown(key ~= nil)
            if key then
                local art = key ~= "none" and dialog.resolve(dialog.layer, key)
                if art and art.atlas then
                    button.icon:SetAtlas(art.atlas, false, nil, true)
                else
                    button.icon:SetTexture(art and art.texture or C.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-clear.png")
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
    function panel:Filter()
        if (category == "game" or dialog.fileIDOnly) and not game then game = GameIcons(dialog) end
        local keys = GalleryKeys(dialog, category, game)
        local query = strtrim(search:GetSearchText()):lower()
        local restricted = dialog.static and category ~= "game"
        if query == "" and not restricted then
            matches = keys
        else
            matches = {}
            for _, key in ipairs(keys) do
                if (not restricted or dialog:Allowed(key)) and key:lower():find(query, 1, true) then
                    tinsert(matches, key)
                end
            end
        end
        self:PaintPage()
    end
    function panel:Reset()
        category, currentLayer, page = nil, nil, 1
        game, dialog.gameIDs = nil, nil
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
    panel:HookScript("OnHide", function() game, matches = nil, {} end)
    return panel
end
