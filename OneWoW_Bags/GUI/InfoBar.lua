local _, ns = ...

local function BagsChromeOverride(db, key)
    local altReveal = ns:IsAltShowActive()
    return (db.global[key] ~= false) or altReveal
end

ns.InfoBar = ns.InfoBarFactory:Create({
    controllerKey = "BagsController",
    viewModeDBKey = "viewMode",
    searchName = "OneWoW_BagsSearch",
    savedSearches = true,
    searchTransfer = {
        icon = "features\\bags.png",
        direction = "toBank",
        tooltipKey = "SEARCH_TRANSFER_TO_BANK",
        emptyTooltipKey = "SEARCH_TRANSFER_TO_BANK_EMPTY",
        disabledTooltipKey = "SEARCH_TRANSFER_TO_BANK_DISABLED",
    },
    showHeaderFn = function(db)
        if ns.Explorer:IsBagsActive() then
            return db.global.showExplorerHeaderBar ~= false
        end
        return BagsChromeOverride(db, "showHeaderBar")
    end,
    showSearchFn = function(db)
        if ns.Explorer:IsBagsActive() then
            return db.global.showExplorerSearchBar ~= false
        end
        return BagsChromeOverride(db, "showSearchBar")
    end,
    viewModes = {
        { mode = "list",     labelKey = "VIEW_LIST" },
        { mode = "category", labelKey = "VIEW_CATEGORY" },
        { mode = "bag",      labelKey = "VIEW_BAG" },
    },
    expacFilter = {
        filterKey  = "activeExpansionFilter",
        settingFn = function(db)
            if ns.Explorer:IsBagsActive() then
                return db.global.enableExplorerExpansionFilter == true
            end
            return db.global.enableExpansionFilter == true
        end,
    },
    cleanupCallback = function(controller)
        if controller and controller.SortBags then
            controller:SortBags()
        end
    end,
    categoryManagerCallback = function(controller)
        controller:ToggleCategoryManager()
    end,
    exploreCallback = function()
        if ns.Explorer:IsBagsActive() then
            ns.Explorer:LeaveBags()
            if ns:IsBagsUIEnabled() then
                ns.GUI:Show()
            else
                ns.GUI:HideWindow()
            end
        else
            ns.Explorer:ToggleBagsExplorer()
        end
    end,
})
