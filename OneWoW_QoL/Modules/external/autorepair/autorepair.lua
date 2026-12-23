local _, ns = ...
local AutoRepairModule, L = ns.ModuleRegistry:Current()
if not AutoRepairModule then return end

local OneWoW = OneWoW

-- MERCHANT_SHOW was this module's only event, so it subscribes to the core
-- OneWoW.Merchant show channel (single MERCHANT_* owner) instead of owning a
-- frame; module enable/disable maps 1:1 onto subscribe / UnregisterCallback.
local OWNER_ID = "QoL_autorepair"

function AutoRepairModule:OnEnable()
    OneWoW.Merchant.RegisterShowCallback(OWNER_ID, function()
        AutoRepairModule:OnMerchantShow()
    end)
end

function AutoRepairModule:OnDisable()
    OneWoW.Merchant.UnregisterCallback(OWNER_ID)
end

-- Same funds the guild repair button tooltip uses: unlimited withdraw (-1)
-- is the whole bank; otherwise the lesser of today's withdraw and the bank.
local function GuildRepairMoney()
    local withdraw = GetGuildBankWithdrawMoney()
    local guildMoney = GetGuildBankMoney()
    if withdraw == -1 then
        return guildMoney
    end
    if withdraw < guildMoney then
        return withdraw
    end
    return guildMoney
end

local function PrintGuild(cost)
    print(ns.L["ADDON_CHAT_PREFIX"] .. string.format(L["AUTOREPAIR_GUILD"], OneWoW.Format.FormatGold(cost)))
end

local function PrintPersonal(cost)
    print(ns.L["ADDON_CHAT_PREFIX"] .. string.format(L["AUTOREPAIR_DONE"], OneWoW.Format.FormatGold(cost)))
end

local function PrintInsufficient()
    print(ns.L["ADDON_CHAT_PREFIX"] .. L["AUTOREPAIR_NO_FUNDS"])
end

function AutoRepairModule:OnMerchantShow()
    if not CanMerchantRepair() then return end

    local repairAllCost, canRepair = GetRepairAllCost()
    if not canRepair or repairAllCost <= 0 then return end

    local preferGuild = ns.ModuleRegistry:GetToggleValue("autorepair", "use_guild_bank") and CanGuildBankRepair()
    local fallback = ns.ModuleRegistry:GetToggleValue("autorepair", "repairFallback")

    if not fallback then
        if preferGuild then
            RepairAllItems(true)
            PrintGuild(repairAllCost)
        elseif repairAllCost <= GetMoney() then
            RepairAllItems(false)
            PrintPersonal(repairAllCost)
        else
            PrintInsufficient()
        end
        return
    end

    local personalCanPay = repairAllCost <= GetMoney()
    local guildCanPay = CanGuildBankRepair() and repairAllCost <= GuildRepairMoney()

    if preferGuild then
        if guildCanPay then
            RepairAllItems(true)
            PrintGuild(repairAllCost)
        elseif personalCanPay then
            RepairAllItems(false)
            PrintPersonal(repairAllCost)
        else
            PrintInsufficient()
        end
    elseif personalCanPay then
        RepairAllItems(false)
        PrintPersonal(repairAllCost)
    elseif guildCanPay then
        RepairAllItems(true)
        PrintGuild(repairAllCost)
    else
        PrintInsufficient()
    end
end
