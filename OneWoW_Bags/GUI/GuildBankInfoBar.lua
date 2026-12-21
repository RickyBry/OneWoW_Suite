local _, ns = ...

ns.GuildBankInfoBar = ns.InfoBarFactory:Create({
    controllerKey = "GuildBankController",
    guiTargetKey = "GuildBankGUI",
    hideScrollBarKey = "bankHideScrollBar",
    viewModeDBKey = "guildBankViewMode",
    showHeaderFn = function() return ns:GetDB().global.showBankHeaderBar ~= false end,
    showSearchFn = function() return ns:GetDB().global.showBankSearchBar ~= false end,
    searchName = "OneWoW_GuildBankSearch",
    savedSearches = true,
    viewModes = {
        { mode = "list",     labelKey = "VIEW_LIST" },
        { mode = "category", labelKey = "VIEW_CATEGORY" },
        { mode = "tab",      labelKey = "VIEW_TAB" },
    },
    categoryManagerCallback = function()
        ns.BankController:ToggleCategoryManager()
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
            ns.Explorer:OpenInventory({
                container = "guild",
                guildName = GetGuildInfo("player"),
            })
        end
    end,
})
