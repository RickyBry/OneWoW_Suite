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
