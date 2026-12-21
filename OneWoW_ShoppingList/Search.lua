-- ============================================================================
-- Shopping list search
-- ============================================================================
-- Farming rows and every named list.
-- ============================================================================

local _, ns = ...

local tinsert = tinsert

local CAP = 8

local function Hit(id, name, desc, press, icon, itemID)
    return {
        entry = {
            id = id,
            tipKind = itemID and "item" or nil,
            tipID = itemID,
            hintKey = "SEARCH_HINT_LIST",
            control = { kind = "press", press = press },
        },
        score = 109,
        installed = true,
        path = name,
        title = name,
        desc = desc,
        icon = icon,
    }
end

OneWoW.SearchRegistry:RegisterProvider({
    id = "shopping",
    always = true,
    rows = function(_, content)
        if #content == 0 then
            return nil
        end
        local match = OneWoW.SearchRegistry.TextMatches
        local hits = {}
        local farm = OneWoW_ShoppingList_API.GetFarmItems()
        for i = 1, #farm do
            if #hits >= CAP then
                break
            end
            local row = farm[i]
            if row.name and match(OneWoW.SearchRegistry, row.name, content) then
                local itemID = row.itemID
                local name = row.name
                tinsert(hits, Hit("farm:" .. tostring(itemID), name, OneWoW.L["SEARCH_LINE_LIST"], function()
                    OneWoW_ShoppingList_API.ShowFarming()
                end, C_Item.GetItemIconByID(itemID), itemID))
            end
        end

        local db = ns.db.global.shoppingLists
        local lists = db and db.lists
        if lists then
            for listName, list in pairs(lists) do
                if #hits >= CAP then
                    break
                end
                if match(OneWoW.SearchRegistry, listName, content) then
                    local name = listName
                    tinsert(hits, Hit("list:" .. name, name, OneWoW.L["SEARCH_LINE_LIST"], function()
                        OneWoW_ShoppingList_API.ShowList(name)
                    end))
                end
                local items = type(list) == "table" and list.items or nil
                if items then
                    for itemID in pairs(items) do
                        if #hits >= CAP then
                            break
                        end
                        local name = C_Item.GetItemNameByID(itemID)
                        if name and match(OneWoW.SearchRegistry, name, content) then
                            local id = itemID
                            local listLabel = listName
                            tinsert(hits, Hit("listitem:" .. listLabel .. ":" .. id, name, listLabel, function()
                                OneWoW_ShoppingList_API.ShowList(listLabel)
                            end, C_Item.GetItemIconByID(id), id))
                        end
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

local function GetDB()
    return ns.db
end

local function SLSettings()
    return GetDB().global.settings
end

OneWoW.Search:Register({
    id = "shopping:tooltips",
    title = "OWSL_SETTINGS_ENABLE_TOOLTIP",
    scope = "OneWoW_ShoppingList",
    tags = { "shopping tooltips" },
    addonKey = "OneWoW_ShoppingList",
    path = {
        function() return OneWoW.L["MODULE_SHOPPINGLIST"] end,
        function() return SETTINGS end,
        function() return ns.L["OWSL_SETTINGS_ENABLE_TOOLTIP"] end,
    },
    nav = { open = function() OneWoW_ShoppingList_API.Show() end },
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return SLSettings().enableTooltips and true or false
        end,
        set = function(on)
            SLSettings().enableTooltips = on and true or false
        end,
    },
})

OneWoW.Search:Register({
    id = "shopping:bag-buttons",
    title = "OWSL_SETTINGS_SHOW_BAG_BUTTONS",
    scope = "OneWoW_ShoppingList",
    tags = { "bag overlay", "shopping bag" },
    addonKey = "OneWoW_ShoppingList",
    path = {
        function() return OneWoW.L["MODULE_SHOPPINGLIST"] end,
        function() return SETTINGS end,
        function() return ns.L["OWSL_SETTINGS_SHOW_BAG_BUTTONS"] end,
    },
    nav = { open = function() OneWoW_ShoppingList_API.Show() end },
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return SLSettings().showBagButtons ~= false
        end,
        set = function(on)
            SLSettings().showBagButtons = on and true or false
            ns.BagButton:UpdateVisibility()
        end,
    },
})

local slNav = { open = function() OneWoW_ShoppingList_API.Show() end }

local function SLPath(leafKey)
    return {
        function() return OneWoW.L["MODULE_SHOPPINGLIST"] end,
        function() return SETTINGS end,
        function() return ns.L[leafKey] end,
    }
end

OneWoW.Search:RegisterSettings({
    {
        id = "shopping:prof-buttons",
        title = "OWSL_SETTINGS_SHOW_PROF_BUTTONS",
        scope = "OneWoW_ShoppingList",
        tags = { "profession buttons", "shopping list" },
        addonKey = "OneWoW_ShoppingList",
        path = SLPath("OWSL_SETTINGS_SHOW_PROF_BUTTONS"),
        nav = slNav,
        get = function()
            return SLSettings().showProfessionButtons ~= false
        end,
        set = function(on)
            SLSettings().showProfessionButtons = on and true or false
            ns.ProfessionUI:UpdateVisibility()
        end,
    },
    {
        id = "shopping:orders-buttons",
        title = "OWSL_SETTINGS_SHOW_ORDERS_BUTTONS",
        scope = "OneWoW_ShoppingList",
        tags = { "crafting orders", "shopping list" },
        addonKey = "OneWoW_ShoppingList",
        path = SLPath("OWSL_SETTINGS_SHOW_ORDERS_BUTTONS"),
        nav = slNav,
        get = function()
            return SLSettings().showOrdersButtons ~= false
        end,
        set = function(on)
            SLSettings().showOrdersButtons = on and true or false
            ns.OrdersUI:UpdateVisibility()
        end,
    },
    {
        id = "shopping:ah-button",
        title = "OWSL_SETTINGS_SHOW_AH_BUTTON",
        scope = "OneWoW_ShoppingList",
        tags = { "auction house", "shopping list" },
        addonKey = "OneWoW_ShoppingList",
        path = SLPath("OWSL_SETTINGS_SHOW_AH_BUTTON"),
        nav = slNav,
        get = function()
            return SLSettings().showAHButton ~= false
        end,
        set = function(on)
            SLSettings().showAHButton = on and true or false
            ns.BagButton:UpdateAHVisibility()
        end,
    },
    {
        id = "shopping:confirm-item-delete",
        title = "OWSL_SETTINGS_CONFIRM_ITEM_DELETE",
        scope = "OneWoW_ShoppingList",
        tags = { "confirm delete", "shopping list" },
        addonKey = "OneWoW_ShoppingList",
        path = SLPath("OWSL_SETTINGS_CONFIRM_ITEM_DELETE"),
        nav = slNav,
        get = function()
            return SLSettings().confirmItemDelete ~= false
        end,
        set = function(on)
            SLSettings().confirmItemDelete = on and true or false
        end,
    },
    {
        id = "shopping:confirm-list-delete",
        title = "OWSL_SETTINGS_CONFIRM_LIST_DELETE",
        scope = "OneWoW_ShoppingList",
        tags = { "confirm delete list", "shopping list" },
        addonKey = "OneWoW_ShoppingList",
        path = SLPath("OWSL_SETTINGS_CONFIRM_LIST_DELETE"),
        nav = slNav,
        get = function()
            return SLSettings().confirmListDelete ~= false
        end,
        set = function(on)
            SLSettings().confirmListDelete = on and true or false
        end,
    },
})
