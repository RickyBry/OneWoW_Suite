local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "shoppinglist",
        addonOrder = 7,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local screenOrder, popupOrder, confirmOrder = 10, 10, 10

local function Screen(label, run)
    Reg("screens", screenOrder, label, run)
    screenOrder = screenOrder + 10
end

local function Popup(label, run)
    Reg("popups", popupOrder, label, function()
        OneWoW_GUI:Preview(run)
    end)
    popupOrder = popupOrder + 10
end

local function Confirm(label, run)
    Reg("confirms", confirmOrder, label, function()
        OneWoW_GUI:Preview(run)
    end)
    confirmOrder = confirmOrder + 10
end

Screen(function() return L()["OWSL_TAB_SHOPPING"] end, function()
    ns.MainWindow:Show()
    ns.MainWindow:SetWindowMode("shopping")
end)
Screen(function() return L()["FARMING"] end, function()
    ns.MainWindow:Show()
    ns.MainWindow:SetWindowMode("farming")
end)
Screen(function() return L()["TAB_SHIPMENTS"] end, function()
    ns.MainWindow:Show()
    ns.MainWindow:SetWindowMode("shipments")
end)
Screen(function() return SETTINGS end, function()
    ns.MainWindow:Show()
    ns.MainWindow:ShowSettings()
end)

Popup(function() return L()["OWSL_DIALOG_NEW_LIST"] end, function()
    ns.Dialogs:InputDialog(L()["OWSL_DIALOG_NEW_LIST"], "", function() end)
end)
Popup(function() return L()["OWSL_DIALOG_ADD_BY_ID"] end, function()
    ns.Dialogs:InputDialog(L()["OWSL_DIALOG_ADD_BY_ID"], "", function() end)
end)
Popup(function() return L()["OWSL_DIALOG_SELECT_RECIPE"] end, function()
    local itemID = 7080
    local recipes = ns.ShoppingList:GetCraftableRecipes(itemID)
    local quantity = 3
    local choices = ns.ShoppingList:GetRecipeChoices(recipes, quantity)
    -- Keep the material layout testable without the Tradeskills pack.
    if #choices == 0 then
        itemID = 118
        choices[1] = {
            recipe = { name = ns.GetShoppingItemName(itemID) or L()["OWSL_ITEM_PREFIX"]:format(itemID) },
            details = C_TradeSkillUI.GetTradeSkillDisplayName(171) or "",
            crafters = {},
            materials = {
                { itemID = 2447, quantity = quantity },
                { itemID = 765, quantity = quantity },
                { itemID = 3371, quantity = quantity },
            },
        }
    end
    local item = {
        itemID = itemID, displayName = ns.GetShoppingItemName(itemID) or L()["OWSL_ITEM_PREFIX"]:format(itemID),
        icon = C_Item.GetItemIconByID(itemID), quantity = quantity,
    }
    ns.Dialogs:RecipeSelectDialog(item, choices, { searchAlts = true }, function() end)
end)
Popup(function() return L()["OWSL_CRAFTABLES_TITLE"]:format(L()["OWSL_WINDOW_TITLE"]) end, function()
    ns.Dialogs:CraftablesDialog({}, L()["OWSL_WINDOW_TITLE"], function() end)
end)
Popup(function() return L()["OWSL_EXPORT_TITLE"]:format(L()["OWSL_WINDOW_TITLE"]) end, function()
    ns.Dialogs:ExportDialog(L()["OWSL_EXPORT_TITLE"]:format(L()["OWSL_WINDOW_TITLE"]), "")
end)
Popup(function() return L()["OWSL_IMPORT_TITLE"] end, function()
    ns.Dialogs:ImportDialog(function() end)
end)

Confirm(function() return L()["OWSL_DIALOG_DELETE_CONFIRM"]:format(L()["OWSL_WINDOW_TITLE"]) end, function()
    local loc = L()
    ns.Dialogs:ConfirmDialog(
        loc["OWSL_DIALOG_DELETE_CONFIRM"]:format(loc["OWSL_WINDOW_TITLE"]),
        loc["OWSL_DIALOG_DELETE_CONFIRM2"],
        function() end,
        DELETE
    )
end)
