local ADDON_NAME, ns = ...

OneWoW.Locale:Register(ADDON_NAME, "enUS", {
    ["DB_KEYS_MERGED"] = "consolidated %d duplicate character key(s) in auctions data.",
    ["AH_CACHE_RESET"] = "Previous AH price cache format was discarded. Run a full AH scan to rebuild prices.",
    ["AH_CACHE_PURGED"] = "Cleaned %d expired AH price entries (>%d days old).",
})

ns.L = OneWoW.Locale:GetTable(ADDON_NAME)
