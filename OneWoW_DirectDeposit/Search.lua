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

local function DD()
    return ns.db.global.directDeposit
end

Search:RegisterSettings({
    {
        id = "dd:warbound",
        title = "WARBOUND_ENABLE",
        description = "WARBOUND_ENABLE_DESC",
        scope = "OneWoW_DirectDeposit",
        tags = { "warbound", "auto deposit" },
        addonKey = "OneWoW_DirectDeposit",
        path = PathFor("WARBOUND_ENABLE"),
        nav = nav,
        get = function()
            return DD().warboundAutoDeposit == true
        end,
        set = function(on)
            DD().warboundAutoDeposit = on and true or false
        end,
    },
    {
        id = "dd:reagent",
        title = "REAGENT_ENABLE",
        description = "REAGENT_ENABLE_DESC",
        scope = "OneWoW_DirectDeposit",
        tags = { "reagents", "auto deposit" },
        addonKey = "OneWoW_DirectDeposit",
        path = PathFor("REAGENT_ENABLE"),
        nav = nav,
        get = function()
            return DD().reagentAutoDeposit == true
        end,
        set = function(on)
            DD().reagentAutoDeposit = on and true or false
        end,
    },
    {
        id = "dd:item-deposit",
        title = "ITEM_DEPOSIT_ENABLE",
        description = "ITEM_DEPOSIT_ENABLE_DESC",
        scope = "OneWoW_DirectDeposit",
        tags = { "item deposit", "auto deposit" },
        addonKey = "OneWoW_DirectDeposit",
        path = PathFor("ITEM_DEPOSIT_ENABLE"),
        nav = nav,
        get = function()
            return DD().itemDepositEnabled == true
        end,
        set = function(on)
            DD().itemDepositEnabled = on and true or false
        end,
    },
    {
        id = "dd:tooltip",
        title = "TOOLTIP_ENABLE",
        description = "TOOLTIP_ENABLE_DESC",
        scope = "OneWoW_DirectDeposit",
        tags = { "deposit tooltip" },
        addonKey = "OneWoW_DirectDeposit",
        path = PathFor("TOOLTIP_ENABLE"),
        nav = nav,
        get = function()
            return DD().tooltipEnabled == true
        end,
        set = function(on)
            DD().tooltipEnabled = on and true or false
        end,
    },
})
