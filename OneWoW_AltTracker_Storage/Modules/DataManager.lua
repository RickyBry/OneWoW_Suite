local _, ns = ...

ns.DataManager = {}
local DataManager = ns.DataManager

local Inventory = OneWoW.Inventory

local eventFrame = nil
local initialized = false
local inventoryArmed = false
local inboxTimer

-- Post-write storage-change subscribers (ItemIndex, the AltTracker Items tab).
local storageListeners = {}

local INVENTORY_OWNER = "AltTracker_Storage"

function DataManager:Initialize()
    if initialized then return end
    initialized = true
end

-- Bag/bank/guild WoW events route through OneWoW.Inventory. Mail / logout stay
-- on a local frame (not Inventory-owned yet).
function DataManager:RegisterEvents()
    if not inventoryArmed then
        inventoryArmed = true
        Inventory.RegisterDelayedCallback(INVENTORY_OWNER, function()
            DataManager:OnInventoryDelayed()
        end)
        Inventory.RegisterBankOpenCallback(INVENTORY_OWNER, function()
            DataManager:OnBankOpened()
        end)
        Inventory.RegisterGuildOpenCallback(INVENTORY_OWNER, function()
            DataManager:OnGuildBankOpened()
        end)
        Inventory.RegisterGuildTabsCallback(INVENTORY_OWNER, function()
            DataManager:OnGuildBankTabsUpdated()
        end)
        Inventory.RegisterGuildSlotsCallback(INVENTORY_OWNER, function()
            DataManager:OnGuildBankSlotsChanged()
        end)
    end

    if not eventFrame then
        eventFrame = CreateFrame("Frame")
    end

    local events = {
        "MAIL_SHOW",
        "MAIL_CLOSED",
        "MAIL_INBOX_UPDATE",
        "MAIL_SEND_SUCCESS",
        "MAIL_FAILED",
        "UPDATE_PENDING_MAIL",
        "PLAYER_LOGOUT",
    }

    for _, event in ipairs(events) do
        eventFrame:RegisterEvent(event)
    end

    eventFrame:SetScript("OnEvent", function(_, event, ...)
        DataManager:HandleEvent(event, ...)
    end)
end

function DataManager:OnEnteringWorld()
    -- On login / reload / zone, make sure the current character's mail flag reflects
    -- reality before the UI reads it. HasNewMail() is ready by this point.
    C_Timer.After(1, function()
        self:UpdateMailFlag()
    end)
end

--- Inventory delayed channel: bags always; personal/warband when those banks are usable.
function DataManager:OnInventoryDelayed()
    self:CollectBags()

    if C_Bank.CanUseBank(Enum.BankType.Character) then
        C_Timer.After(0.3, function()
            self:CollectPersonalBank()
        end)
    end

    if C_Bank.CanUseBank(Enum.BankType.Account) then
        C_Timer.After(0.3, function()
            self:CollectWarbandBank()
        end)
    end
end

--- Inventory bank-open channel: full personal (+ warband when usable) collect.
function DataManager:OnBankOpened()
    C_Timer.After(0.5, function()
        self:CollectPersonalBank()
    end)

    if C_Bank.CanUseBank(Enum.BankType.Account) then
        C_Timer.After(0.5, function()
            self:CollectWarbandBank()
        end)
    end
end

--- Inventory guild-open channel.
function DataManager:OnGuildBankOpened()
    C_Timer.After(0.5, function()
        self:CollectGuildBank()
    end)
end

--- Inventory guild-tabs channel.
function DataManager:OnGuildBankTabsUpdated()
    C_Timer.After(0.2, function()
        self:CollectGuildBank()
    end)
end

--- Inventory guild-slots channel (already coalesced ~0.2s in Inventory).
function DataManager:OnGuildBankSlotsChanged()
    C_Timer.After(0.1, function()
        self:CollectGuildBank()
    end)
end

local function CancelInboxTimer()
    if inboxTimer then
        inboxTimer:Cancel()
        inboxTimer = nil
    end
end

function DataManager:HandleEvent(event)
    if event == "MAIL_SEND_SUCCESS" or event == "MAIL_FAILED" then
        ns.Mail:FinishSend(event == "MAIL_SEND_SUCCESS")

    elseif event == "MAIL_SHOW" or event == "MAIL_INBOX_UPDATE" then
        CancelInboxTimer()
        local updated = event == "MAIL_INBOX_UPDATE"
        -- Capture confirmed changes before a quick close makes headers unavailable.
        -- Retry incomplete headers once, or pick up an already-loaded mailbox.
        if updated and self:CollectMail(true) then return end
        inboxTimer = C_Timer.NewTimer(updated and 0.2 or 0.5, function()
            inboxTimer = nil
            self:CollectMail(updated)
        end)

    elseif event == "UPDATE_PENDING_MAIL" then
        C_Timer.After(0.2, function()
            self:UpdateMailFlag()
        end)

    elseif event == "MAIL_CLOSED" or event == "PLAYER_LOGOUT" then
        CancelInboxTimer()
        self:UpdateMailFlag()
    end
end

function DataManager:CollectBags()
    local charKey = ns:GetCharacterKey()
    if not charKey then return false end

    local charData = ns:GetCharacterData(charKey)
    if not charData then return false end

    if OneWoW_AltTracker_Storage_DB.settings.trackBags then
        ns.Bags:CollectData(charKey, charData)
        self:NotifyStorageChanged("bags", charKey)
    end

    if OneWoW_AltTracker and OneWoW_AltTracker.UI and OneWoW_AltTracker.UI.BankTab then
        local bankTab = OneWoW_AltTracker.UI.BankTab
        if bankTab and bankTab:IsVisible() and OneWoW_AltTracker.UI.RefreshBankDisplay then
            C_Timer.After(0.1, function()
                OneWoW_AltTracker.UI.RefreshBankDisplay(bankTab)
            end)
        end
    end

    return true
end

function DataManager:CollectPersonalBank()
    local charKey = ns:GetCharacterKey()
    if not charKey then return false end

    local charData = ns:GetCharacterData(charKey)
    if not charData then return false end

    if OneWoW_AltTracker_Storage_DB.settings.trackPersonalBank then
        ns.PersonalBank:CollectData(charKey, charData)
        self:NotifyStorageChanged("personal", charKey)
    end

    if OneWoW_AltTracker and OneWoW_AltTracker.UI and OneWoW_AltTracker.UI.BankTab then
        local bankTab = OneWoW_AltTracker.UI.BankTab
        if bankTab and bankTab:IsVisible() and OneWoW_AltTracker.UI.RefreshBankDisplay then
            C_Timer.After(0.1, function()
                OneWoW_AltTracker.UI.RefreshBankDisplay(bankTab)
            end)
        end
    end

    return true
end

function DataManager:CollectWarbandBank()
    local charKey = ns:GetCharacterKey()
    if not charKey then return false end

    local charData = ns:GetCharacterData(charKey)
    if not charData then return false end

    if OneWoW_AltTracker_Storage_DB.settings.trackWarbandBank then
        ns.WarbandBank:CollectData(charKey, charData)
        self:NotifyStorageChanged("warband", charKey)
    end

    if OneWoW_AltTracker and OneWoW_AltTracker.UI and OneWoW_AltTracker.UI.BankTab then
        local bankTab = OneWoW_AltTracker.UI.BankTab
        if bankTab and bankTab:IsVisible() and OneWoW_AltTracker.UI.RefreshBankDisplay then
            C_Timer.After(0.1, function()
                OneWoW_AltTracker.UI.RefreshBankDisplay(bankTab)
            end)
        end
    end

    return true
end

function DataManager:CollectGuildBank()
    local charKey = ns:GetCharacterKey()
    if not charKey then return false end

    local charData = ns:GetCharacterData(charKey)
    if not charData then return false end

    if OneWoW_AltTracker_Storage_DB.settings.trackGuildBank then
        ns.GuildBank:CollectData(charKey, charData)
        self:NotifyStorageChanged("guild", charKey)
    end

    if OneWoW_AltTracker and OneWoW_AltTracker.UI and OneWoW_AltTracker.UI.BankTab then
        local bankTab = OneWoW_AltTracker.UI.BankTab
        if bankTab and bankTab:IsVisible() and OneWoW_AltTracker.UI.RefreshBankDisplay then
            C_Timer.After(0.1, function()
                OneWoW_AltTracker.UI.RefreshBankDisplay(bankTab)
            end)
        end
    end

    return true
end

function DataManager:CollectMail(inboxUpdated)
    if not OneWoW_AltTracker_Storage_DB.settings.trackMail then return false end
    local charKey = ns:GetCharacterKey()
    if not charKey then return false end

    local charData = ns:GetCharacterData(charKey)
    if not charData then return false end

    if not ns.Mail:CollectData(charKey, charData, inboxUpdated) then return false end
    self:NotifyStorageChanged("mail", charKey)
    return true
end

function DataManager:UpdateMailFlag()
    if not OneWoW_AltTracker_Storage_DB.settings.trackMail then return false end
    local charKey = ns:GetCharacterKey()
    if not charKey then return false end

    local charData = ns:GetCharacterData(charKey)
    if not charData then return false end

    if not ns.Mail:UpdateHasNewMailFlag(charKey, charData) then return false end
    self:NotifyStorageChanged("mail", charKey)
    return true
end

-- Subscribe to post-write storage-change signals. Listeners receive a
-- { scope, charKey } table. DataManager owns the guild/mail WoW events and the
-- post-write bus; bag/bank WoW events come from OneWoW.Inventory.
function DataManager:RegisterStorageChanged(fn)
    if type(fn) == "function" then
        storageListeners[#storageListeners + 1] = fn
    end
end

-- Fired by each Collect* after its SavedVariables write. One bad listener must
-- not stop the rest, so each call is isolated.
function DataManager:NotifyStorageChanged(scope, charKey)
    if #storageListeners == 0 then return end
    local info = { scope = scope, charKey = charKey }
    for _, fn in ipairs(storageListeners) do
        local ok, err = pcall(fn, info)
        if not ok then geterrorhandler()(err) end
    end
end

function DataManager:CollectAllData()
    self:CollectBags()

    return true
end

function DataManager:GetCharacterData(charKey)
    return ns:GetCharacterData(charKey)
end

function DataManager:GetAllCharacters()
    return ns:GetAllCharacters()
end

function DataManager:DeleteCharacter(charKey)
    return ns:DeleteCharacter(charKey)
end
