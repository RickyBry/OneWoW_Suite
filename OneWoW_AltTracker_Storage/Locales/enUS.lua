local ADDON_NAME, ns = ...

OneWoW.Locale:Register(ADDON_NAME, "enUS", {
    ["DB_KEYS_MERGED"] = "consolidated %d duplicate character key(s) in storage data.",
    ["DB_MAIL_CLEANED"] = "Cleaned %d corrupted or stale mail entries.",
})

ns.L = OneWoW.Locale:GetTable(ADDON_NAME)
