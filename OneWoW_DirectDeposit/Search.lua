local _, ns = ...

local Search = OneWoW.Search

local function ShowDD()
    OneWoW_DirectDeposit_API.Show()
end

local nav = { open = ShowDD }

local function PathFor(titleKey)
    return {
        function() return ns.L["ADDON_TITLE"] end,
        function() return ns.L[titleKey] end,
    }
end

Search:Register({
    id = "dd:enable",
    title = "DIRECT_DEPOSIT_ENABLE",
    description = "DIRECT_DEPOSIT_ENABLE_DESC",
    scope = "OneWoW_DirectDeposit",
    tags = { "direct deposit", "enable", "warband gold" },
    addonKey = "OneWoW_DirectDeposit",
    path = PathFor("DIRECT_DEPOSIT_ENABLE"),
    nav = nav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.db.global.directDeposit.enabled == true
        end,
        set = function(on)
            ns.db.global.directDeposit.enabled = on and true or false
        end,
    },
})

Search:Register({
    id = "dd:deposit",
    title = "DEPOSIT_ENABLE",
    description = "DEPOSIT_ENABLE_DESC",
    scope = "OneWoW_DirectDeposit",
    tags = { "deposit gold", "warband" },
    addonKey = "OneWoW_DirectDeposit",
    path = PathFor("DEPOSIT_ENABLE"),
    nav = nav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.DirectDeposit:GetActiveSettings().depositEnabled and true or false
        end,
        set = function(on)
            ns.DirectDeposit:GetActiveSettings().depositEnabled = on and true or false
        end,
    },
})

Search:Register({
    id = "dd:withdraw",
    title = "WITHDRAW_ENABLE",
    description = "WITHDRAW_ENABLE_DESC",
    scope = "OneWoW_DirectDeposit",
    tags = { "withdraw gold", "warband" },
    addonKey = "OneWoW_DirectDeposit",
    path = PathFor("WITHDRAW_ENABLE"),
    nav = nav,
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.DirectDeposit:GetActiveSettings().withdrawEnabled and true or false
        end,
        set = function(on)
            ns.DirectDeposit:GetActiveSettings().withdrawEnabled = on and true or false
        end,
    },
})
