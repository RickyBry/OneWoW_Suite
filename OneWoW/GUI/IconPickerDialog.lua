local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants
local Designer = ns.IconDesigner
local D = OneWoW_GUI:RegisterGUIConstants({
    WIDTH = 820, HEIGHT = 754, MIN_HEIGHT = 668, GAP = 8,
})

local layers = { "background", "frame", "icon" }

-- Unset records have no artwork, but every layer is ready for a first selection.
-- Only the standalone designer starts with the sample design.
local emptyDesign = {
    background = "none", frame = "none", icon = "none",
    style = { background = { visible = true }, frame = { visible = true } },
}

local function SetUpCatalog(dialog)
    dialog.choices = {}
    for _, layer in ipairs(layers) do
        local source = ns.PickerCatalog[layer]
        local list, seen = {}, {}
        dialog.choices[layer] = list
        local function Add(key)
            if seen[key] or not Designer.ArtworkKey(key) then return end
            seen[key] = true
            tinsert(list, key)
        end
        local function AddAtlases(atlases, groupKeys)
            for _, atlas in ipairs(atlases) do
                local key = "atlas:" .. atlas
                if C_Texture.GetAtlasInfo(atlas) then
                    Add(key)
                    if groupKeys and seen[key] then tinsert(groupKeys, key) end
                end
            end
        end
        Add("none")
        AddAtlases(source.atlases)
        for _, group in ipairs(ns.PickerCatalog.groups) do
            if group.layer == layer then
                dialog.choices[group.label] = {}
                AddAtlases(group.atlases, dialog.choices[group.label])
            end
        end
        for _, path in ipairs(source.media) do Add("media:" .. path:lower()) end
        for _, path in ipairs(source.textures or {}) do Add("texture:" .. path:lower()) end
        for _, name in ipairs(source.files) do
            local key = type(name) == "string" and Designer.ArtworkKey("file:" .. name)
            if key and Designer.ResolveArtwork(layer, key) then Add(key) end
        end
        local extras = {}
        if layer == "icon" then
            for class in pairs(RAID_CLASS_COLORS) do
                local atlas = "classicon-" .. class:lower()
                if C_Texture.GetAtlasInfo(atlas) then tinsert(extras, "atlas:" .. atlas) end
            end
            for _, path in pairs(C.ICON_TEXTURES) do tinsert(extras, "media:" .. path:sub(#C.MEDIA_BASE + 1):lower()) end
            for path in pairs(OneWoW_GUI.MediaFiles) do
                if path:find("^customoverlays\\") then tinsert(extras, "media:" .. path) end
            end
        end
        for path in pairs(OneWoW_GUI.MediaFiles) do
            if path:find("^icons\\pngs\\") and not path:find("^icons\\pngs\\features\\old\\") then
                tinsert(extras, "media:" .. path)
            end
        end
        sort(extras)
        for _, key in ipairs(extras) do Add(key) end
    end
    local folderLookup = {}
    for _, name in ipairs(ns.PickerCatalog.folders) do
        folderLookup[name:lower()] = name
        dialog.choices[name] = {}
    end
    local folderKeys = {}
    for path in pairs(OneWoW_GUI.MediaFiles) do
        if path:find("^icons\\pngs\\") and not path:find("^icons\\pngs\\features\\old\\") then
            tinsert(folderKeys, path)
        end
    end
    sort(folderKeys)
    for _, path in ipairs(folderKeys) do
        local key = Designer.ArtworkKey("media:" .. path)
        if key then
            local top = path:match("^icons\\pngs\\([^\\]+)\\")
            local folder = top and folderLookup[top]
            if folder then
                tinsert(dialog.choices[folder], key)
            end
        end
    end
    for _, group in ipairs(ns.PickerCatalog.groups) do
        local list = dialog.choices[group.label]
        if list and group.folders then
            local seen = {}
            for _, key in ipairs(list) do
                seen[key] = true
            end
            for _, folder in ipairs(group.folders) do
                for _, key in ipairs(dialog.choices[folder]) do
                    if not seen[key] then
                        seen[key] = true
                        tinsert(list, key)
                    end
                end
            end
        end
    end
    dialog.resolve = Designer.ResolveArtwork
    function dialog:Allowed(key)
        if self.crestOnly then
            local crest = Designer.CrestKey(key)
            return crest ~= nil and crest ~= self.excludeCrest
        end
        if self.fileIDOnly then
            local id = Designer.FileID({ icon = key })
            return id and self.gameIDs and self.gameIDs[id] == true
        end
        return true
    end
    function dialog:Available(design)
        if not self:Allowed(design.icon) then return false end
        for _, id in ipairs(layers) do
            if design.style[id].visible and design[id] ~= "none" and not self.resolve(id, design[id]) then return false end
        end
        return true
    end
    function dialog:HasVisibleArtwork()
        for _, id in ipairs(layers) do
            if self.draft.style[id].visible and self.draft[id] ~= "none" then return true end
        end
        return false
    end
end

local function Editor(dialog)
    dialog.history = {}
    dialog.layer = "icon"
    dialog.draft = Designer.Normalize(emptyDesign)

    function dialog:EmptyDraft()
        return self.startedEmpty and not self.saved and self.draft.icon == "none"
            and self.draft.background == "none" and self.draft.frame == "none"
    end

    function dialog:Record(field)
        if self.tintPicker then self.tintPicker:Hide() end
        local now = GetTime()
        if not field or field ~= self.drag or now - self.changed > 0.45 then
            if #self.history == 40 then tremove(self.history, 1) end
            tinsert(self.history, { design = Designer.Normalize(self.draft), saved = self.saved, link = self.link })
        end
        self.link = nil
        self.drag, self.changed, self.comparing = field, now, false
    end

    function dialog:Edit(key, value, sliding, scene)
        local style = scene and self.draft or self.draft.style[self.layer]
        if self.static or self.refreshing or style[key] == value then return end
        if not scene and key ~= "visible" and not style.visible then return end
        self:Record(sliding and key)
        style[key] = value
        if scene and scene ~= self.scene then
            self.scene = scene
            self:Layout()
        end
        if sliding then self:Paint() else self:Refresh() end
    end

    function dialog:Replace(design, saved, link)
        if self.static then return end
        self:Record()
        self.draft, self.saved, self.link = Designer.Normalize(design), saved, link
        self:Refresh()
    end

    function dialog:Select(key)
        if not self.draft.style[self.layer].visible then return end
        if not self:Allowed(key) or (key ~= "none" and not self.resolve(self.layer, key)) then return end
        if key ~= "none" then
            local recent = Designer.Store().recent
            for i = #recent, 1, -1 do
                if recent[i] == key then tremove(recent, i) end
            end
            tinsert(recent, 1, key)
            if #recent > 36 then tremove(recent) end
        end
        if self.draft[self.layer] == key then return end
        self:Record()
        self.draft[self.layer] = key
        self:Refresh()
    end
end

local function Build(dialog)
    local L, frame = ns.L, dialog.frame
    local content = OneWoW_GUI:CreatePageHost(dialog.contentFrame)
    SetUpCatalog(dialog)
    Editor(dialog)
    local preview = Designer.BuildPreview(dialog, content)

    local tabs = OneWoW_GUI:CreatePackedTabBar(content, {
        fill = true, height = D.TAB_BUTTON_HEIGHT,
        onSelect = function(id) dialog:Navigate(id) end,
    })
    local sections = {
        { id = "art", label = L["PICKER_ARTWORK"] },
        { id = "advanced", label = L["PICKER_ADVANCED"] },
        { id = "presets", label = L["PICKER_PRESETS"] },
    }
    local specialTab = { id = "special", label = L["PICKER_SPECIAL"] }
    local restriction = OneWoW_GUI:CreateFS(content, 13)
    restriction:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(restriction, "text", "TEXT_PRIMARY")
    local scrollHost = OneWoW_GUI:CreateLayoutFrame(content)
    local scroll, child = OneWoW_GUI:CreateSettingsPage(scrollHost)
    local layerBar, styleBar, advanced, special = Designer.BuildStyle(dialog, child, content)
    local gallery = Designer.BuildGallery(dialog, child)
    local library = Designer.BuildLibrary(dialog, child)
    local pages = {
        art = { gallery }, advanced = { advanced }, presets = { library },
        special = { special }, static = { gallery },
    }

    local undo = OneWoW_GUI:CreateFitTextButton(frame, {
        text = GAMEPAD_EDIT_FRAME_EDIT_CROSSBARS_INFO_FRAME_UNDO_PROMPT, height = 28,
        onClick = function()
            local old = tremove(dialog.history)
            if not old then return end
            dialog.draft, dialog.saved, dialog.link = old.design, old.saved, old.link
            dialog.drag, dialog.comparing = nil, false
            dialog:Refresh()
        end,
    })
    undo:SetPoint("BOTTOMLEFT", D.PADDING, 10)
    local reset = OneWoW_GUI:CreateFitTextButton(frame, {
        text = L["PICKER_RESET_ALL"], height = 28,
        onClick = function()
            local link = dialog.originalLink
            dialog:Replace(dialog.original, Designer.Store().presetNames[link], link)
        end,
    })
    reset:SetPoint("LEFT", undo, "RIGHT", D.GAP, 0)
    local restore = OneWoW_GUI:CreateFitTextButton(frame, {
        text = L["PICKER_RESTORE"], height = 28,
        onClick = function()
            if dialog.standalone then
                dialog:Replace(Designer.Normalize())
                return
            end
            local callback = dialog.onAccept
            if not dialog.allowClear or not callback then return end
            frame:Hide()
            callback(nil)
        end,
    })
    restore:SetPoint("LEFT", reset, "RIGHT", D.GAP, 0)
    local favorite = OneWoW_GUI:CreateFitTextButton(frame, {
        text = ADD_FAVORITE_STATUS, height = 28,
        onClick = function() library:StartFavorite() end,
    })
    local footer = { undo, reset, restore, favorite, dialog.buttons[1], dialog.buttons[2] }
    local function FitFooter()
        local width, height = 0, 28
        for _, button in ipairs(footer) do
            if button:IsShown() then
                width = width + button:GetWidth() + D.GAP
                height = math.max(height, button:GetHeight())
            end
        end
        local scale = math.min(1, (frame:GetWidth() - D.PADDING * 2) / width, 36 / height)
        for _, button in ipairs(footer) do button:SetScale(scale) end
    end

    function dialog:Paint()
        preview:Render()
        undo:SetEnabled(#self.history > 0)
        local available = self:Available(self.draft)
        favorite:SetEnabled(available and not self.static and self:HasVisibleArtwork())
        self.buttons[1]:SetEnabled(available)
    end
    -- Measure from the content box, not from children whose anchors WoW
    -- hasn't resolved yet. Only the current page scrolls.
    local function Place(widget, width, y, height)
        widget:ClearAllPoints()
        widget:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
        widget:SetSize(width, height)
        return y + height + D.GAP
    end
    function dialog:Layout()
        if not self.page or not frame:IsVisible() then return end
        local width = content:GetWidth()
        local height = content:GetHeight()
        if width <= 2 * D.PADDING or height <= 2 * D.PADDING then return end
        FitFooter()
        local y = 0
        if not self.static then
            y = Place(layerBar, width, y, layerBar:Measure(width))
            y = Place(tabs, width, y, D.TAB_BUTTON_HEIGHT)
        end
        y = Place(preview, width, y, preview:Measure(width))
        if self.static then
            restriction:SetWidth(width)
            y = Place(restriction, width, y, math.max(D.BUTTON_HEIGHT, restriction:GetStringHeight()))
        elseif styleBar:IsShown() then
            y = Place(styleBar, width, y, styleBar:Measure(width))
        end
        local available = math.max(1, height - y)
        Place(scrollHost, width, y, available)
        if gallery:IsShown() then gallery:Fit(available) end
        OneWoW_GUI:LayoutSettingsCards(child, pages[self.page])
    end
    frame:HookScript("OnShow", function() dialog:Layout() end)
    content:HookScript("OnSizeChanged", function() dialog:Layout() end)
    function dialog:Refresh()
        if self.tintPicker then self.tintPicker:Hide() end
        -- Undo and Reset restore snapshots, even if Save replaced the linked preset.
        if self.link then
            local live = Designer.Store().presets[self.saved]
            if not live or Designer.Export(live) ~= Designer.Export(self.draft) then self.link = nil end
        end
        self.refreshing = true
        if not self.static then layerBar:Sync() end
        if styleBar:IsShown() then styleBar:Sync() end
        for _, card in ipairs(pages[self.page]) do card:Sync() end
        self.refreshing = false
        self:Paint()
        self:Layout()
    end
    function dialog:Navigate(page)
        if self.static then page = "static" end
        if page == "special" and not sections[4] then page = "art" end
        self.page, self.drag = page, nil
        layerBar:SetShown(not self.static)
        tabs:SetShown(not self.static)
        if not self.static then tabs:SetState({ tabs = sections, selected = page }) end
        styleBar:SetShown(page == "art" or page == "advanced")
        gallery:SetShown(page == "art" or page == "static")
        advanced:SetShown(page == "advanced")
        library:SetShown(page == "presets")
        special:SetShown(page == "special")
        self:Refresh()
        scroll:SetVerticalScroll(0)
    end
    function dialog:Load(options)
        self.standalone = options == nil
        options = options or {}
        local store = Designer.Store()
        local current = self.standalone and store.last or options.current
        self.crestOnly = options.crestOnly == true
        self.excludeCrest = options.excludeCrest
        self.fileIDOnly = not self.crestOnly and options.fileIDOnly == true
        self.static = self.fileIDOnly or self.crestOnly
        self.titleBar:SetTitle(self.static and L["PICKER_TITLE"] or L["ICON_DESIGNER"])
        if self.static then
            local path = self.crestOnly and C.ICON_TEXTURES[options.currentCrest]
            local key = path and "media:" .. path:sub(#C.MEDIA_BASE + 1):lower()
            if self.fileIDOnly and options.currentFileID then
                key = Designer.ArtworkKey("id:" .. options.currentFileID)
            end
            current = { icon = key or "none", background = "none", frame = "none",
                style = { icon = { scale = 1 / C.ICON_DESIGN_FOREGROUND } } }
            restriction:SetText(self.crestOnly and L["PICKER_CREST_ONLY"] or L["PICKER_GAME_ONLY"])
        end
        self.special = self.standalone and { pins = true, position = true } or options.special or {}
        sections[4] = (self.special.pins or self.special.position) and specialTab or nil
        self.scene = options.scene or "notes"
        local resolved = OneWoW_GUI:ResolveIconDesign(current)
        self.startedEmpty = not resolved and not self.standalone
        self.original = resolved or Designer.Normalize(self.startedEmpty and emptyDesign or nil)
        self.draft = Designer.Normalize(self.original)
        self.saved = resolved and store.presetNames[current.presetId]
        self.link = self.saved and current.presetId
        self.originalLink = self.link
        self.layer, self.comparing = "icon", false
        self.context = options.context or (self.standalone and Designer.SampleColors() or {})
        self.motion = not self.static and options.animate ~= false
        self.onAccept = options.onAccept
        self.allowClear = not self.static and options.allowClear == true
        self.emptyLabel = options.defaultNoIcon and L["PICKER_NO_ICON"] or L["PICKER_NO_CUSTOM_ICON"]
        restore:SetFitText(options.defaultNoIcon and L["PICKER_NO_ICON"] or L["PICKER_RESTORE"])
        restore:SetShown(self.allowClear or self.standalone)
        favorite:ClearAllPoints()
        favorite:SetPoint("LEFT", restore:IsShown() and restore or reset, "RIGHT", D.GAP, 0)
        favorite:SetShown(not self.static)
        reset:SetShown(not self.static)
        restriction:SetShown(self.static)
        wipe(self.history)
        gallery:Reset()
        library:Reset()
        self:Navigate("art")
    end
    frame:HookScript("OnHide", function()
        dialog.onAccept, dialog.gameIDs = nil, nil
        preview:Stop()
    end)
    frame.designer = dialog
end

local function Accept(frame)
    local dialog = frame.designer
    if not frame:IsShown() or not dialog:Available(dialog.draft) then return end
    -- Only an explicit restore may clear a record or trigger its save callback.
    if dialog:EmptyDraft() then
        frame:Hide()
        return
    end
    local callback, selection = dialog.onAccept
    if dialog.fileIDOnly then
        selection = Designer.FileID(dialog.draft)
    elseif dialog.crestOnly then
        selection = Designer.CrestKey(dialog.draft.icon)
    else
        selection = Designer.SnapshotLink(dialog.draft, dialog.link)
    end
    if dialog.standalone then Designer.Store().last = selection end
    frame:Hide()
    if callback then callback(selection) end
end

--- Edit a draft or choose a single Blizzard file ID / OneWoW crest key.
--- Cancel and accepting an unset draft leave the caller untouched. Restore passes nil.
--- Set defaultNoIcon when the caller has no native fallback artwork.
---@param options {current?: table, context?: table, animate?: boolean, scene?: string, special?: {pins?: boolean, position?: boolean}, allowClear?: boolean, defaultNoIcon?: boolean, fileIDOnly?: boolean, currentFileID?: number, crestOnly?: boolean, currentCrest?: string, excludeCrest?: string, onAccept?: fun(selection: table|number|string|nil)}|nil
---@return Frame
function OneWoW_GUI:ShowIconPickerDialog(options)
    local dialog
    dialog = self:GetOrCreateDialog({
        name = "OneWoWIconPickerDialog", title = ns.L["ICON_DESIGNER"],
        width = D.WIDTH, height = D.HEIGHT,
        buttons = {
            { text = OKAY, onClick = Accept },
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
        },
        relayout = function() dialog:Layout() end,
    }, Build)
    local frame = dialog.frame
    local scale = math.min(1, (UIParent:GetWidth() - 24) / D.WIDTH, (UIParent:GetHeight() - 24) / D.MIN_HEIGHT)
    frame:SetScale(scale)
    frame:SetHeight(math.min(D.HEIGHT, (UIParent:GetHeight() - 24) / scale))
    dialog:Load(options)
    frame:Show()
    frame:Raise()
    return frame
end
