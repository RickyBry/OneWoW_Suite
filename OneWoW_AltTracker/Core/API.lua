local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

-- Public, cross-addon read surface for the AltTracker hub. Endgame (RequiredDeps:
-- OneWoW_AltTracker) and hub UI call these dot-functions; ns stays private.
-- Most other AltTracker stores no longer TOC-depend on this hub.
OneWoW_AltTracker_API = {}

--- Effective progress override list. trackedCurrencyIDs is season defaults
--- minus player offs, plus extras (empty is allowed). Other keys: user copy
--- when non-empty, else the static baseline.
---@param key string "trackedCurrencyIDs" | "worldBossQuestIDs" | "weeklyActivityQuests"
---@return table|nil list
function OneWoW_AltTracker_API.GetProgressList(key)
    return ns:GetProgressList(key)
end

--- Shared season definition (raids, dungeons, difficulties) from Data/d-season.lua.
---@return table seasonData
function OneWoW_AltTracker_API.GetSeasonData()
    return ns.SeasonData
end

--- Every character known to any OneWoW database, with the stores each was found
--- in. Drives the core Roles & Alts tab's character list + purge. Sorted by last
--- login (most recent first), then name.
---@return table[] characters
function OneWoW_AltTracker_API.CollectAllCharacters()
    return ns.CharacterCleanup:CollectAll()
end

--- Permanently remove a character from every OneWoW database. A UI reload should
--- follow so stale in-memory views are dropped.
---@param charKey string
---@return string[] purgedFrom labels of stores the character was removed from
function OneWoW_AltTracker_API.PurgeCharacter(charKey)
    return ns.CharacterCleanup:Purge(charKey)
end

--- Toggle the AltTracker module in the suite hub (keybinding entry).
function OneWoW_AltTracker_API.Toggle()
    local mw = OneWoW.UI:GetMainWindow()
    local global = OneWoW:GetCoreGlobal()
    if mw and mw:IsShown() and global.lastModuleTab == "alttracker" then
        OneWoW.UI:Hide()
    else
        OneWoW.UI:Show("alttracker")
    end
end

--- Open Roles & Alts setup in suite settings (keybinding entry; former standalone setup).
function OneWoW_AltTracker_API.OpenSetup()
    OneWoW.UI:Show("settings")
    OneWoW.UI:SelectSubTab("settings", "rolesandalts")
end

local SOLD_PREFIX = (AUCTION_HOUSE_AUCTION_SOLD_PREFIX or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
local EXPIRED_PATTERN = (AUCTION_EXPIRED_MAIL_SUBJECT or ""):gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"):gsub("%%%%s", ".*")
local REMOVED_PATTERN = (AUCTION_REMOVED_MAIL_SUBJECT or ""):gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"):gsub("%%%%s", ".*")

local function MailLooksLikeAuction(mailData)
    if mailData.invoiceType == "seller" or mailData.invoiceType == "seller_temp_invoice"
        or mailData.invoiceType == "buyer" or mailData.sender == "Auction House" or mailData.sender == "The Auction House" then
        return true
    end
    local subject = mailData.subject
    if type(subject) ~= "string" or subject == "" then
        return false
    end
    if SOLD_PREFIX ~= "" and subject:find(SOLD_PREFIX, 1, true) then
        return true
    end
    if EXPIRED_PATTERN ~= "" and subject:find(EXPIRED_PATTERN) then
        return true
    end
    if REMOVED_PATTERN ~= "" and subject:find(REMOVED_PATTERN) then
        return true
    end
    return false
end

local function MailLooksLikeExpired(mailData)
    local subject = mailData.subject
    if type(subject) ~= "string" or subject == "" or EXPIRED_PATTERN == "" then
        return false
    end
    return subject:find(EXPIRED_PATTERN) ~= nil
end

local function AddAuctionGold(byCharacter, charKey, mail)
    local pickup = byCharacter[charKey]
    if not pickup then
        pickup = { gold = 0, byItem = {} }
        byCharacter[charKey] = pickup
    end
    pickup.gold = pickup.gold + mail.money
    local name = mail.invoiceItemName
    if not name and mail.subject and SOLD_PREFIX ~= "" then
        local _, last = mail.subject:find(SOLD_PREFIX, 1, true)
        if last then
            name = mail.subject:sub(last + 1):gsub("^[:%s]+", ""):gsub("%s*%(%d+%)$", "")
        end
    end
    if name and name ~= "" then
        pickup.byItem[name] = (pickup.byItem[name] or 0) + mail.money
    end
end

--- Roster auction / mail attention for ESC and AFK alert cards.
--- Expired is outstanding pickups only (ended listings still on the AH, or
--- expired return mail), not the lifetime auctionHistory ledger.
---@param includePickups boolean|nil Include per-character and per-item gold for the Auctions tab.
---@param onItemLoaded function|nil Request card previews and refresh them when an uncached name resolves.
---@return { expiring: number, expired: number, goldWaiting: number, altsWithMail: number, altsWithInbox: number, playerMailStatus: string|nil, playerInTransit: number|nil, transitCount: number, transitPreview: string[]|nil, pickups: table|nil }
function OneWoW_AltTracker_API.GetAttentionSummary(includePickups, onItemLoaded)
    local summary = { expiring = 0, expired = 0, goldWaiting = 0, altsWithMail = 0, altsWithInbox = 0, transitCount = 0 }
    local shipments = onItemLoaded and {}
    if includePickups then summary.pickups = {} end
    if OneWoW:IsAddonEnabled("OneWoW_AltTracker_Auctions") then
        OneWoW:BringUp("OneWoW_AltTracker_Auctions")
    end
    local storageEnabled = OneWoW:IsAddonEnabled("OneWoW_AltTracker_Storage")
    if storageEnabled then
        OneWoW:BringUp("OneWoW_AltTracker_Storage")
    end

    local auctionsAPI = OneWoW_AltTracker_Auctions_API
    if auctionsAPI and auctionsAPI.GetCharacters then
        local serverTime = GetServerTime()
        local twoHours = 7200
        for _, auctionData in pairs(auctionsAPI.GetCharacters()) do
            for _, auction in ipairs(auctionData.activeAuctions or {}) do
                if auction.endsAt then
                    local timeLeft = auction.endsAt - serverTime
                    if timeLeft <= 0 then
                        summary.expired = summary.expired + 1
                    elseif timeLeft < twoHours then
                        summary.expiring = summary.expiring + 1
                    end
                end
            end
        end
    end

    local storageAPI = OneWoW_AltTracker_Storage_API
    if storageEnabled and storageAPI then
        local selfKey = OneWoW_GUI:GetCharacterKey() or ""
        summary.playerMailStatus = "unknown"
        for charKey in pairs(storageAPI.GetCharacters()) do
            local mail = storageAPI.GetMailSummary(charKey)
            if mail then
                if charKey == selfKey then
                    summary.playerMailStatus = mail.status
                    summary.playerInTransit = mail.inTransitCount
                elseif mail.hasAnyMail then
                    summary.altsWithMail = summary.altsWithMail + 1
                    if mail.count > 0 or mail.hasNewMail then
                        summary.altsWithInbox = summary.altsWithInbox + 1
                    end
                end
                summary.transitCount = summary.transitCount + mail.inTransitCount
                if shipments then
                    for _, ship in ipairs(mail.inTransit) do
                        tinsert(shipments, { recipient = charKey, mail = ship })
                    end
                end
                for _, row in pairs(mail.mails) do
                    if (row.money or 0) > 0 and MailLooksLikeAuction(row) then
                        summary.goldWaiting = summary.goldWaiting + row.money
                        if includePickups then AddAuctionGold(summary.pickups, charKey, row) end
                    end
                    local hasItems = (row.hasItem and row.hasItem ~= 0) or (row.items and next(row.items))
                    if hasItems and MailLooksLikeExpired(row) then
                        summary.expired = summary.expired + 1
                    end
                end
            end
        end
    end
    if shipments and #shipments > 0 then
        sort(shipments, function(a, b)
            return (a.mail.sentAt or 0) > (b.mail.sentAt or 0)
        end)
        summary.transitPreview = {}
        for i = 1, math.min(3, #shipments) do
            local entry = shipments[i]
            tinsert(summary.transitPreview, ns.UI.MailPreview(entry.mail, entry.recipient, onItemLoaded))
        end
    end
    return summary
end
