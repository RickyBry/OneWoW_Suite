-- ============================================================================
-- Notes search
-- ============================================================================
-- Names the player saved: notes, items, zones, players, NPCs, and map pins.
-- ============================================================================

local _, ns = ...

local tinsert, sort, pairs = tinsert, sort, pairs

local CAP = 8

local function Hit(id, name, desc, press, hintKey, tipKind, tipID)
    return {
        entry = {
            id = id,
            tipKind = tipKind,
            tipID = tipID,
            hintKey = hintKey,
            control = { kind = "press", press = press },
        },
        score = 108,
        installed = true,
        path = name,
        title = name,
        desc = desc,
    }
end

local function Take(hits, id, name, desc, press, hintKey, tipKind, tipID)
    if not name or name == "" or #hits >= CAP then
        return
    end
    tinsert(hits, Hit(id, name, desc, press, hintKey, tipKind, tipID))
end

OneWoW.SearchRegistry:RegisterProvider({
    id = "notes",
    always = true,
    rows = function(_, content)
        if #content == 0 then
            return nil
        end
        local match = OneWoW.SearchRegistry.TextMatches
        local hits = {}
        local L = OneWoW.L

        for noteID, data in pairs(ns.NotesData:GetAllNotes()) do
            if #hits >= CAP then
                break
            end
            local title = type(data) == "table" and data.title or nil
            if title and match(OneWoW.SearchRegistry, title, content) then
                local id = noteID
                Take(hits, "note:" .. tostring(id), title, L["SEARCH_LINE_NOTE"], function()
                    OneWoW_Notes_API.OpenJournalNote(id)
                end, "SEARCH_HINT_NOTE")
            end
        end

        for itemID, data in pairs(ns.Items:GetAll()) do
            if #hits >= CAP then
                break
            end
            local name = type(data) == "table" and data.name or nil
            if name and match(OneWoW.SearchRegistry, name, content) then
                local id = itemID
                Take(hits, "noteitem:" .. tostring(id), name, L["SEARCH_LINE_NOTE"], function()
                    OneWoW_Notes_API.OpenItem(id)
                end, "SEARCH_HINT_NOTE", "item", id)
            end
        end

        for noteID, data in pairs(ns.Zones:GetAll()) do
            if #hits >= CAP then
                break
            end
            local title = ns.Zones:FormatTitleFromData(data)
            if title ~= "" and match(OneWoW.SearchRegistry, title, content) then
                local id = noteID
                Take(hits, "notezone:" .. tostring(id), title, L["SEARCH_LINE_NOTE"], function()
                    OneWoW_Notes_API.OpenZone(id)
                end, "SEARCH_HINT_NOTE")
            end
        end

        for fullName, data in pairs(ns.Players:GetAll()) do
            if #hits >= CAP then
                break
            end
            local name = (type(data) == "table" and data.name) or fullName
            if match(OneWoW.SearchRegistry, name, content) or match(OneWoW.SearchRegistry, fullName, content) then
                local who = fullName
                Take(hits, "noteplayer:" .. tostring(who), name, L["SEARCH_LINE_NOTE"], function()
                    OneWoW_Notes_API.OpenPlayer(who)
                end, "SEARCH_HINT_NOTE")
            end
        end

        for npcID, data in pairs(ns.NPCs:GetAllNPCs()) do
            if #hits >= CAP then
                break
            end
            local name = type(data) == "table" and data.name or nil
            if name and match(OneWoW.SearchRegistry, name, content) then
                local id = npcID
                Take(hits, "notenpc:" .. tostring(id), name, L["SEARCH_LINE_NOTE"], function()
                    OneWoW_Notes_API.OpenNPC(id)
                end, "SEARCH_HINT_NOTE")
            end
        end

        for pinID, pin in pairs(ns.WayPins:GetAll()) do
            if #hits >= CAP then
                break
            end
            local title = type(pin) == "table" and pin.title or nil
            if title and match(OneWoW.SearchRegistry, title, content) then
                local id = pinID
                Take(hits, "pin:" .. tostring(id), title, L["SEARCH_LINE_PIN"], function()
                    OneWoW_Notes_API.OpenWayPin(id)
                end, "SEARCH_HINT_PIN")
            end
        end

        local packs = ns.WayPinPacks:GetAllPacks()
        for i = 1, #packs do
            if #hits >= CAP then
                break
            end
            local pack = packs[i]
            if pack.name and match(OneWoW.SearchRegistry, pack.name, content) then
                local name = pack.name
                Take(hits, "pinpack:" .. tostring(pack.id or i), name, L["SEARCH_LINE_PIN"], function()
                    OneWoW_Notes_API.OpenNotes()
                end, "SEARCH_HINT_PIN")
            end
            local pins = pack.pins
            if pins then
                for p = 1, #pins do
                    if #hits >= CAP then
                        break
                    end
                    local pin = pins[p]
                    if pin.title and match(OneWoW.SearchRegistry, pin.title, content) then
                        local title = pin.title
                        local id = pin.id
                        Take(hits, "packpin:" .. tostring(id or p), title, L["SEARCH_LINE_PIN"], function()
                            if id then
                                OneWoW_Notes_API.OpenWayPin(id)
                            else
                                OneWoW_Notes_API.OpenNotes()
                            end
                        end, "SEARCH_HINT_PIN")
                    end
                end
            end
        end

        if #hits == 0 then
            return nil
        end
        return hits
    end,
})

local Search = OneWoW.Search
local settingsNav = { module = "settings", subtab = "notes" }

Search:Register({
    id = "notes:zone-alerts",
    title = "SETTINGS_ZONE_ALERTS",
    description = "SETTINGS_ZONE_ALERTS_DESC",
    scope = "OneWoW_Notes",
    tags = { "zone alerts", "zone notes" },
    addonKey = "OneWoW_Notes",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L["SETTINGS_ZONE_ALERTS"] end,
    },
    nav = settingsNav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.Zones:IsScanning()
        end,
        set = function(on)
            if on then
                ns.Zones:EnableScanning()
            else
                ns.Zones:DisableScanning()
            end
        end,
    },
})

Search:Register({
    id = "notes:zone-window",
    title = "SETTINGS_ZONE_PINNED_WINDOW",
    description = "SETTINGS_ZONE_PINNED_WINDOW_DESC",
    scope = "OneWoW_Notes",
    tags = { "zone window", "pinned zone" },
    addonKey = "OneWoW_Notes",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L["SETTINGS_ZONE_PINNED_WINDOW"] end,
    },
    nav = settingsNav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.Zones:IsPinnedWindowEnabled()
        end,
        set = function(on)
            ns.Zones:SetPinnedWindowEnabled(on and true or false)
        end,
    },
})

Search:Register({
    id = "notes:autodelete",
    title = "SETTINGS_AUTODELETE",
    description = "SETTINGS_AUTODELETE_DESC",
    scope = "OneWoW_Notes",
    tags = { "auto delete", "collectibles" },
    addonKey = "OneWoW_Notes",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L["SETTINGS_AUTODELETE"] end,
    },
    nav = settingsNav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.Collectibles:IsAutoDeleteEnabled()
        end,
        set = function(on)
            ns.Collectibles:SetAutoDeleteEnabled(on and true or false)
        end,
    },
})

Search:Register({
    id = "notes:pin-scale",
    title = "SETTINGS_PINNED_SCALE",
    description = "SETTINGS_PINNED_SCALE_DESC",
    scope = "OneWoW_Notes",
    tags = { "pin scale", "pinned window" },
    addonKey = "OneWoW_Notes",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L["SETTINGS_PINNED_SCALE"] end,
    },
    nav = settingsNav,
    hintKey = "SEARCH_HINT_SLIDER",
    control = {
        kind = "slider",
        min = 50,
        max = 200,
        step = 5,
        fmt = "%d%%",
        get = function()
            return ns.PinSupport.ClampScalePercent(ns.db.global.pinnedScale)
        end,
        set = function(value)
            ns.db.global.pinnedScale = ns.PinSupport.ClampScalePercent(value)
            ns.PinSupport.ApplyAllPinScales()
        end,
    },
})

local waypinNav = {
    module = "settings",
    subtab = "notes",
    open = function()
        ns.UI.OpenWayPinSettings()
    end,
}

local function NotesPath(leafKey)
    return {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L[leafKey] end,
    }
end

local function WayPinPath(leafKey)
    return {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L["WAYPINS_SETTINGS_TITLE"] end,
        function() return ns.L[leafKey] end,
    }
end

local function RefreshMap()
    ns.WayPinsMap:Refresh()
end

local function SyncCompanion()
    ns.WayPinsCompanion:Sync()
end

Search:RegisterSettings({
    {
        id = "notes:collectible-capture",
        title = "SETTINGS_COLLECTIBLE_CAPTURE",
        description = "SETTINGS_COLLECTIBLE_CAPTURE_DESC",
        scope = "OneWoW_Notes",
        tags = { "collectible capture", "vendor", "want list" },
        addonKey = "OneWoW_Notes",
        path = NotesPath("SETTINGS_COLLECTIBLE_CAPTURE"),
        nav = settingsNav,
        kind = "dropdown",
        get = function()
            return ns.CollectiblesMerchant:GetCaptureMode()
        end,
        set = function(value)
            ns.CollectiblesMerchant:SetCaptureMode(value)
        end,
        options = function()
            return {
                { value = "off", text = OFF },
                { value = "prompt", text = ns.L["COLLECTIBLE_CAPTURE_PROMPT"] },
                { value = "auto", text = ns.L["COLLECTIBLE_CAPTURE_AUTO"] },
            }
        end,
        valueLabel = function(value)
            if value == "prompt" then
                return ns.L["COLLECTIBLE_CAPTURE_PROMPT"]
            end
            if value == "auto" then
                return ns.L["COLLECTIBLE_CAPTURE_AUTO"]
            end
            return OFF
        end,
    },
    {
        id = "notes:autodelete-ttl",
        title = "SETTINGS_AUTODELETE_TTL",
        scope = "OneWoW_Notes",
        tags = { "auto delete", "purge", "collectibles" },
        addonKey = "OneWoW_Notes",
        path = NotesPath("SETTINGS_AUTODELETE_TTL"),
        nav = settingsNav,
        kind = "dropdown",
        get = function()
            return ns.Collectibles:GetPurgeTTLDays()
        end,
        set = function(value)
            ns.Collectibles:SetPurgeTTLDays(value)
        end,
        options = function()
            return {
                { value = 0, text = ns.L["COLLECTIBLE_TTL_IMMEDIATE"] },
                { value = 1, text = string.format(D_DAYS, 1) },
                { value = 7, text = string.format(D_DAYS, 7) },
                { value = 14, text = string.format(D_DAYS, 14) },
            }
        end,
        valueLabel = function(value)
            if value == 0 then
                return ns.L["COLLECTIBLE_TTL_IMMEDIATE"]
            end
            return string.format(D_DAYS, value)
        end,
    },
    {
        id = "notes:waypins-enabled",
        title = "TAB_WAYPINS",
        description = "SETTINGS_WAYPINS_ENABLED_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "oneway pins", "map pins" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("TAB_WAYPINS"),
        nav = waypinNav,
        get = function()
            return ns.WayPinsVisual.Enabled()
        end,
        set = function(on)
            OneWoW_Notes_API.SetWayPinsEnabled(on and true or false)
        end,
    },
    {
        id = "notes:waypins-world",
        title = "WAYPINS_SHOW_WORLD",
        description = "SETTINGS_WAYPINS_WORLD_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "world map" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_SHOW_WORLD"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinShowWorld ~= false
        end,
        set = function(on)
            ns.db.global.waypinShowWorld = on and true or false
            RefreshMap()
        end,
    },
    {
        id = "notes:waypins-minimap",
        title = "WAYPINS_SHOW_MINIMAP",
        description = "SETTINGS_WAYPINS_MINIMAP_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "minimap" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_SHOW_MINIMAP"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinShowMinimap ~= false
        end,
        set = function(on)
            ns.db.global.waypinShowMinimap = on and true or false
            RefreshMap()
        end,
    },
    {
        id = "notes:waypins-map-panel",
        title = "WAYPINS_SHOW_MAP_PANEL",
        description = "SETTINGS_WAYPINS_MAP_PANEL_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "map legend" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_SHOW_MAP_PANEL"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinShowMapPanel ~= false
        end,
        set = function(on)
            ns.db.global.waypinShowMapPanel = on and true or false
            ns.WayPinsMapPanel:Sync()
        end,
    },
    {
        id = "notes:waypins-zone-list",
        title = "WAYPINS_SHOW_ZONE_LIST",
        description = "SETTINGS_WAYPINS_ZONE_LIST_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "zone list" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_SHOW_ZONE_LIST"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinShowZoneList ~= false
        end,
        set = function(on)
            ns.db.global.waypinShowZoneList = on and true or false
            SyncCompanion()
        end,
    },
    {
        id = "notes:waypins-dialog-color",
        title = "WAYPINS_DIALOG_COLOR",
        description = "WAYPINS_DIALOG_COLOR_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "dialog color" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_DIALOG_COLOR"),
        nav = waypinNav,
        kind = "dropdown",
        get = function()
            return ns.db.global.waypinDialogColor or "theme"
        end,
        set = function(value)
            ns.db.global.waypinDialogColor = value
            ns.WayPinsCompanion:ApplyTheme()
        end,
        options = function()
            return {
                { value = "theme", text = ns.L["WAYPINS_DIALOG_COLOR_THEME"] },
                { value = "zone", text = ns.L["WAYPINS_DIALOG_COLOR_ZONE"] },
                { value = "custom", text = ns.L["WAYPINS_DIALOG_COLOR_CUSTOM"] },
            }
        end,
        valueLabel = function(value)
            if value == "zone" then
                return ns.L["WAYPINS_DIALOG_COLOR_ZONE"]
            end
            if value == "custom" then
                return ns.L["WAYPINS_DIALOG_COLOR_CUSTOM"]
            end
            return ns.L["WAYPINS_DIALOG_COLOR_THEME"]
        end,
    },
    {
        id = "notes:waypins-dialog-color-key",
        title = "WAYPINS_DIALOG_COLOR_CUSTOM",
        scope = "OneWoW_Notes",
        tags = { "way pins", "custom color" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_DIALOG_COLOR_CUSTOM"),
        nav = waypinNav,
        kind = "dropdown",
        get = function()
            return ns.db.global.waypinDialogColorKey or "hunter"
        end,
        set = function(value)
            ns.db.global.waypinDialogColorKey = value
            ns.WayPinsCompanion:ApplyTheme()
        end,
        options = function()
            local items = {}
            for key, colorData in pairs(ns.Config.PIN_COLORS) do
                if key ~= "sync" then
                    tinsert(items, { value = key, text = colorData.name })
                end
            end
            sort(items, function(a, b) return a.text < b.text end)
            return items
        end,
        valueLabel = function(value)
            local colorData = ns.Config.PIN_COLORS[value]
            return colorData and colorData.name or value
        end,
    },
    {
        id = "notes:waypins-hide-instances",
        title = "WAYPINS_HIDE_IN_INSTANCES",
        description = "SETTINGS_WAYPINS_HIDE_INSTANCES_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "instances" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_HIDE_IN_INSTANCES"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinHideInInstances ~= false
        end,
        set = function(on)
            ns.db.global.waypinHideInInstances = on and true or false
            SyncCompanion()
        end,
    },
    {
        id = "notes:waypins-hide-delves",
        title = "WAYPINS_HIDE_IN_DELVES",
        description = "SETTINGS_WAYPINS_HIDE_DELVES_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "delves" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_HIDE_IN_DELVES"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinHideInDelves ~= false
        end,
        set = function(on)
            ns.db.global.waypinHideInDelves = on and true or false
            SyncCompanion()
        end,
    },
    {
        id = "notes:waypins-hide-pet-battles",
        title = "WAYPINS_HIDE_IN_PET_BATTLES",
        description = "SETTINGS_WAYPINS_HIDE_PET_BATTLES_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "pet battles" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_HIDE_IN_PET_BATTLES"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinHideInPetBattles ~= false
        end,
        set = function(on)
            ns.db.global.waypinHideInPetBattles = on and true or false
            SyncCompanion()
        end,
    },
    {
        id = "notes:waypins-hide-battlegrounds",
        title = "WAYPINS_HIDE_IN_BATTLEGROUNDS",
        description = "SETTINGS_WAYPINS_HIDE_BATTLEGROUNDS_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "battlegrounds" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_HIDE_IN_BATTLEGROUNDS"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinHideInBattlegrounds ~= false
        end,
        set = function(on)
            ns.db.global.waypinHideInBattlegrounds = on and true or false
            SyncCompanion()
        end,
    },
    {
        id = "notes:waypins-map-click-menu",
        title = "WAYPINS_MAP_CLICK_MENU",
        description = "SETTINGS_WAYPINS_MAP_CLICK_MENU_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "map click" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_MAP_CLICK_MENU"),
        nav = waypinNav,
        get = function()
            return ns.WayPinsVisual.MapClickMenu()
        end,
        set = function(on)
            ns.db.global.waypinMapClickEnabled = on and true or false
        end,
    },
    {
        id = "notes:waypins-map-click",
        title = "WAYPINS_MAP_CLICK",
        description = "SETTINGS_WAYPINS_MAP_CLICK_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "map click" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_MAP_CLICK"),
        nav = waypinNav,
        kind = "dropdown",
        get = function()
            return ns.WayPinsVisual.MapClick()
        end,
        set = function(value)
            ns.db.global.waypinMapClick = value
            ns.UI.SyncWaypinMapClick()
        end,
        options = function()
            return {
                { value = "ctrlRight", text = ns.L["WAYPINS_MAP_CLICK_CTRL"] },
                { value = "right", text = ns.L["WAYPINS_MAP_CLICK_RIGHT"] },
            }
        end,
        valueLabel = function(value)
            if value == "right" then
                return ns.L["WAYPINS_MAP_CLICK_RIGHT"]
            end
            return ns.L["WAYPINS_MAP_CLICK_CTRL"]
        end,
    },
    {
        id = "notes:waypins-world-size",
        title = "WAYPINS_SIZE_WORLD",
        scope = "OneWoW_Notes",
        tags = { "way pins", "world map size" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_SIZE_WORLD"),
        nav = waypinNav,
        kind = "slider",
        min = 12,
        max = 96,
        step = 1,
        get = function()
            return ns.WayPinsVisual.WorldDefault()
        end,
        set = function(value)
            ns.db.global.waypinWorldSize = value
            RefreshMap()
        end,
    },
    {
        id = "notes:waypins-minimap-size",
        title = "WAYPINS_SIZE_MINIMAP",
        scope = "OneWoW_Notes",
        tags = { "way pins", "minimap size" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_SIZE_MINIMAP"),
        nav = waypinNav,
        kind = "slider",
        min = 10,
        max = 96,
        step = 1,
        get = function()
            return ns.WayPinsVisual.MinimapDefault()
        end,
        set = function(value)
            ns.db.global.waypinMinimapSize = value
            RefreshMap()
        end,
    },
    {
        id = "notes:waypins-minimap-anim",
        title = "WAYPINS_MINIMAP_ANIM",
        description = "SETTINGS_WAYPINS_MINIMAP_ANIM_DESC",
        scope = "OneWoW_Notes",
        tags = { "way pins", "minimap animation" },
        addonKey = "OneWoW_Notes",
        path = WayPinPath("WAYPINS_MINIMAP_ANIM"),
        nav = waypinNav,
        get = function()
            return ns.db.global.waypinMinimapAnimate == true
        end,
        set = function(on)
            ns.db.global.waypinMinimapAnimate = on and true or false
            RefreshMap()
        end,
    },
})
