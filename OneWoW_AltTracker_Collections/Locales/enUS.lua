local ADDON_NAME, ns = ...

OneWoW.Locale:Register(ADDON_NAME, "enUS", {
    ["DB_KEYS_MERGED"] = "consolidated %d duplicate character key(s) in collections data.",
})

ns.L = OneWoW.Locale:GetTable(ADDON_NAME)
