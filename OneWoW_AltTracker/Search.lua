-- ============================================================================
-- Character search
-- ============================================================================
-- Names collected from the AltTracker character list. Built once a session.
-- ============================================================================

local _, ns = ...

local tinsert = tinsert

local CAP = 8
local characters

OneWoW.SearchRegistry:RegisterProvider({
    id = "characters",
    always = true,
    rows = function(_, content)
        if #content == 0 then
            return nil
        end
        if not characters then
            characters = OneWoW_AltTracker_API.CollectAllCharacters()
        end
        local match = OneWoW.SearchRegistry.TextMatches
        local hits = {}
        for i = 1, #characters do
            if #hits >= CAP then
                break
            end
            local char = characters[i]
            local name = char.name or char.key
            if name and (match(OneWoW.SearchRegistry, name, content) or (char.key and match(OneWoW.SearchRegistry, char.key, content))) then
                local label = name
                if char.realm and char.realm ~= "" then
                    label = name .. " - " .. char.realm
                end
                tinsert(hits, {
                    entry = {
                        id = "char:" .. tostring(char.key or name),
                        hintKey = "SEARCH_HINT_CHARACTER",
                        control = {
                            kind = "press",
                            press = function()
                                OneWoW.UI:Show("alttracker")
                            end,
                        },
                    },
                    score = 105,
                    installed = true,
                    path = label,
                    title = label,
                    desc = OneWoW.L["SEARCH_LINE_CHARACTER"],
                })
            end
        end
        if #hits == 0 then
            return nil
        end
        return hits
    end,
})

OneWoW.Search:Register({
    id = "alttracker:pin-current",
    title = "AT_PIN_CURRENT",
    description = "AT_PIN_CURRENT_DESC",
    scope = "OneWoW_AltTracker",
    tags = { "pin current", "character list" },
    addonKey = "OneWoW_AltTracker",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
        function() return ns.L["AT_PIN_CURRENT"] end,
    },
    nav = { module = "settings", subtab = "alttracker" },
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.db.global.altTrackerSettings.pinCurrentCharacter ~= false
        end,
        set = function(on)
            ns.db.global.altTrackerSettings.pinCurrentCharacter = on and true or false
            if ns.UI.RefreshAllFavoriteRosters then
                ns.UI.RefreshAllFavoriteRosters()
            end
        end,
    },
})
