local _, ns = ...

local Search = OneWoW.Search

local function ShowMail()
    OneWoW_Mail_API.Show()
end

local nav = { open = ShowMail }

local function PathFor(titleKey)
    return {
        function() return ns.L["ADDON_TITLE"] end,
        function() return SETTINGS end,
        function() return ns.L[titleKey] end,
    }
end

Search:Register({
    id = "mail:wow-ui",
    title = "SETTINGS_USE_WOWUI",
    description = "TT_USE_WOWUI",
    scope = "OneWoW_Mail",
    tags = { "wow mailbox", "blizzard mail" },
    addonKey = "OneWoW_Mail",
    path = PathFor("SETTINGS_USE_WOWUI"),
    nav = nav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.Shell:UsesBlizzardUI()
        end,
        set = function(on)
            ns.Shell:SetUseBlizzardUI(on and true or false)
        end,
    },
})

Search:Register({
    id = "mail:auto-gold",
    title = "FILTER_GOLD",
    description = "TT_AUTO_COLLECT_GOLD",
    scope = "OneWoW_Mail",
    tags = { "auto collect gold", "mail gold" },
    addonKey = "OneWoW_Mail",
    path = PathFor("FILTER_GOLD"),
    nav = nav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.db.global.mail.autoCollectGold and true or false
        end,
        set = function(on)
            ns.db.global.mail.autoCollectGold = on and true or false
        end,
    },
})

Search:Register({
    id = "mail:auto-items",
    title = "FILTER_ITEMS",
    description = "TT_AUTO_COLLECT_ITEMS",
    scope = "OneWoW_Mail",
    tags = { "auto collect items", "mail items" },
    addonKey = "OneWoW_Mail",
    path = PathFor("FILTER_ITEMS"),
    nav = nav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.db.global.mail.autoCollectItems and true or false
        end,
        set = function(on)
            ns.db.global.mail.autoCollectItems = on and true or false
        end,
    },
})

Search:RegisterSettings({
    {
        id = "mail:log-mirror-chat",
        title = "LOG_MIRROR_CHAT",
        description = "TT_LOG_MIRROR_CHAT",
        scope = "OneWoW_Mail",
        tags = { "mail log", "chat" },
        addonKey = "OneWoW_Mail",
        path = PathFor("LOG_MIRROR_CHAT"),
        nav = nav,
        get = function()
            return ns.db.global.mail.mirrorLogToChat == true
        end,
        set = function(on)
            ns.db.global.mail.mirrorLogToChat = on and true or false
        end,
    },
    {
        id = "mail:sort-by-expiry",
        title = "SORT_BY_EXPIRY",
        description = "TT_SORT_BY_EXPIRY",
        scope = "OneWoW_Mail",
        tags = { "mail", "expiry sort" },
        addonKey = "OneWoW_Mail",
        path = PathFor("SORT_BY_EXPIRY"),
        nav = nav,
        get = function()
            return ns.db.global.mail.sortByExpiry == true
        end,
        set = function(on)
            ns.db.global.mail.sortByExpiry = on and true or false
        end,
    },
    {
        id = "mail:safe-mode",
        title = "SAFE_MODE",
        description = "TT_SAFE_MODE",
        scope = "OneWoW_Mail",
        tags = { "mail", "safe mode", "confirm send" },
        addonKey = "OneWoW_Mail",
        path = PathFor("SAFE_MODE"),
        nav = nav,
        get = function()
            return ns.db.global.mail.safeMode == true
        end,
        set = function(on)
            ns.db.global.mail.safeMode = on and true or false
        end,
    },
    {
        id = "mail:ack-timeout",
        title = "SETTINGS_SEND_ACK_TIMEOUT",
        description = "TT_SETTINGS_SEND_ACK_TIMEOUT",
        scope = "OneWoW_Mail",
        tags = { "mail", "send confirmation", "timeout" },
        addonKey = "OneWoW_Mail",
        path = PathFor("SETTINGS_SEND_ACK_TIMEOUT"),
        nav = nav,
        kind = "slider",
        min = ns.Constants.SEND_ACK_TIMEOUT_MIN,
        max = ns.Constants.SEND_ACK_TIMEOUT_MAX,
        step = 1,
        fmt = "%ds",
        get = function()
            return ns.SendResult:GetAckTimeout()
        end,
        set = function(value)
            ns.db.global.mail.sendAckTimeout = value
        end,
    },
})
