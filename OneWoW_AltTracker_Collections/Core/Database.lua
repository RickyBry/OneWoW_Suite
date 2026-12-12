local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local DB = OneWoW_GUI.DB

ns.DatabaseDefaults = {
    characters = {},
    settings = {
        enableDataCollection = true,
    },
}

-- Defaults applied by BootStore (MergeMissing) before this runs, so only the
-- char-key normalizer remains here.
function ns:InitializeDatabase()
    local migrated = DB:ConsolidateCharacterKeys(OneWoW_AltTracker_Collections_DB.characters)
    if migrated > 0 then
        C_Timer.After(5, function()
            local hub = OneWoW.Locale:GetTable("OneWoW_AltTracker")
            print(hub["ADDON_CHAT_PREFIX"] .. " " .. string.format(ns.L["DB_KEYS_MERGED"], migrated))
        end)
    end
end
