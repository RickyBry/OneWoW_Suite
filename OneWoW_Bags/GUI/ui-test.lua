local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "bags",
        addonOrder = 5,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local order = 10
local function Screen(label, run)
    Reg("screens", order, label, run)
    order = order + 10
end

Screen(function() return L()["ADDON_TITLE_SHORT"] end, function() ns.GUI:Show() end)
Screen(function() return BANK end, function() ns.BankGUI:Show() end)
Screen(function() return GUILD_BANK end, function() ns.GuildBankGUI:Show() end)
Screen(function() return L()["EXPLORER"] end, function() ns.Explorer:ToggleBagsExplorer() end)
Screen(function() return L()["EXPLORER"] .. " " .. BANK end, function()
    ns.Explorer:OpenInventory({
        container = "personal",
        charKey = OneWoW_GUI:GetCharacterKey(),
    })
end)
Screen(function() return SETTINGS end, function()
    if not ns.Settings:IsShown() then
        ns.Settings:Toggle()
    end
end)
Screen(function() return L()["CATEGORY_MANAGER_TITLE"] end, function()
    ns.CategoryManagerUI:Show()
end)
Screen(function() return GUILD_BANK_LOG end, function()
    ns.GuildBankLog:ShowItems()
end)
Screen(function() return GUILD_BANK_MONEY_LOG end, function()
    ns.GuildBankLog:ShowGold()
end)
