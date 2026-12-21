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
