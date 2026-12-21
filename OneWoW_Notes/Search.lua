-- ============================================================================
-- Notes search
-- ============================================================================
-- Names the player saved: notes, items, zones, players, NPCs, and map pins.
-- ============================================================================

local _, ns = ...

local tinsert = tinsert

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
