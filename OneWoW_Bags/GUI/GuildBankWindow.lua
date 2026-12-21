local _, ns = ...

-- Guild bank is a source on the Bank window. This facade keeps existing
-- GuildBankGUI call sites pointed at that shared window.

ns.GuildBankGUI = ns.GuildBankGUI or {}
local GuildBankGUI = ns.GuildBankGUI

local function Bank()
    return ns.BankGUI
end

function GuildBankGUI:InitMainWindow()
    Bank():InitMainWindow()
end

function GuildBankGUI:Show()
    ns.bankWindowSource = "guild"
    Bank():Show()
end

function GuildBankGUI:Hide()
    Bank():Hide()
end

function GuildBankGUI:Toggle()
    if self:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function GuildBankGUI:IsShown()
    return Bank():IsShown() and (ns.guildBankOpen == true or ns.bankWindowSource == "guild")
end

function GuildBankGUI:RefreshLayout()
    Bank():RefreshLayout()
end

function GuildBankGUI:CleanupAllViews()
    Bank():CleanupAllViews()
end

function GuildBankGUI:UpdateWindowWidth()
    Bank():UpdateWindowWidth()
end

function GuildBankGUI:OnSearchChanged(text)
    Bank():OnSearchChanged(text)
end

function GuildBankGUI:FullReset()
    Bank():FullReset()
end

function GuildBankGUI:ApplyTheme()
    Bank():ApplyTheme()
end

function GuildBankGUI:GetMainWindow()
    return Bank():GetMainWindow()
end
