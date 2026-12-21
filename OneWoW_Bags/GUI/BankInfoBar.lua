local _, ns = ...

ns.BankInfoBar = ns.InfoBarFactory:Create({
    controllerKey = "BankController",
    guiTargetKey = "BankGUI",
    hideScrollBarFn = function() return ns.BankController:Get("hideScrollBar") end,
    viewModeDBKey = "bankViewMode",
    showHeaderFn = function()
        if ns.Explorer:IsBankActive() then
            return ns:GetDB().global.showExplorerHeaderBar ~= false
        end
        return ns.BankController:Get("showHeaderBar") ~= false
    end,
    showSearchFn = function()
        if ns.Explorer:IsBankActive() then
            return ns:GetDB().global.showExplorerSearchBar ~= false
        end
        return ns.BankController:Get("showSearchBar") ~= false
    end,
    searchName = "OneWoW_BankSearch",
    savedSearches = true,
    searchTransfer = {
        atlas = "hud-backpack",
        direction = "fromBank",
        tooltipKey = "SEARCH_TRANSFER_FROM_BANK",
        emptyTooltipKey = "SEARCH_TRANSFER_FROM_BANK_EMPTY",
    },
    viewModes = {
        { mode = "list",     labelKey = "VIEW_LIST" },
        { mode = "category", labelKey = "VIEW_CATEGORY" },
        { mode = "tab",      labelKey = "VIEW_TAB" },
    },
    expacFilter = {
        filterKey  = "activeBankExpansionFilter",
        settingFn  = function()
            if ns.Explorer:IsBankActive() then
                return ns:GetDB().global.enableExplorerExpansionFilter == true
            end
            return ns.BankController:Get("expansionFilter") == true
        end,
    },
    cleanupCallback = function(controller)
        if controller and controller.SortBank then
            controller:SortBank()
        end
    end,
    categoryManagerCallback = function(controller)
        controller:ToggleCategoryManager()
    end,
    exploreCallback = function()
        if ns.Explorer:IsBankActive() then
            ns.Explorer:LeaveBank()
            if ns.bankOpen or ns.guildBankOpen then
                ns.BankGUI:Show()
            else
                ns.BankGUI:Hide()
            end
        else
            if ns.guildBankOpen or ns.bankWindowSource == "guild" then
                ns.Explorer:OpenInventory({
                    container = "guild",
                    guildName = GetGuildInfo("player"),
                })
            else
                ns.Explorer:OpenInventory({
                    container = ns:GetDB().global.bankShowWarband and "warband" or "personal",
                    charKey = OneWoW_GUI:GetCharacterKey(),
                })
            end
        end
    end,
})
