local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI

ns.Mail = {}
local Module = ns.Mail
local pendingSend

local SECONDS_PER_DAY = 86400
local DELIVERY_ALLOWANCE = 3600
local MAX_INBOX_SIZE = 100 -- Blizzard InboxMixin:Update requests more headers below this limit.

-- Compute live seconds-until-expiry for a stored mail entry. Returns nil if the
-- entry is missing the data needed to compute it (e.g. a legacy/incomplete row).
local function ComputeRemainingSeconds(mail, now)
    if not mail then return nil end
    local daysLeft = mail.daysLeft
    local collectedAt = mail.collectedAt
    if not daysLeft or not collectedAt then return nil end
    return (daysLeft * SECONDS_PER_DAY) - (now - collectedAt)
end

-- Older saves timestamped every envelope check. Only a captured header can
-- establish a scan time for those saves; an empty legacy table proves nothing.
local function LastScan(mailbox)
    if not mailbox then return nil end
    if mailbox.lastScan then return mailbox.lastScan end
    local latest
    for _, mail in pairs(mailbox.mails or {}) do
        if mail.collectedAt and (not latest or mail.collectedAt > latest) then
            latest = mail.collectedAt
        end
    end
    return latest
end

--- Keep in-flight mail for its return window plus the delivery delay.
---@param shipments table[]|nil
---@return table[] active
function Module:GetInTransit(shipments)
    local active = {}
    if not shipments then return active end
    local now = time()
    for _, entry in ipairs(shipments) do
        local days = (entry.CODAmount or 0) > 0 and 3 or 30
        if entry.sentAt and now - entry.sentAt < days * SECONDS_PER_DAY + DELIVERY_ALLOWANCE then
            tinsert(active, entry)
        end
    end
    return active
end

--- Read-only view of received mail and shipments. Transit is not proof of delivery.
---@param mailbox table|nil
---@param shipments table|nil
---@return OneWoWStorageMailSummary
function Module:GetSummary(mailbox, shipments)
    local now = time()
    local active = self:GetInTransit(shipments)
    local summary = {
        mails = {},
        remainingSeconds = {},
        lastScan = LastScan(mailbox),
        hasNewMail = mailbox ~= nil and mailbox.hasNewMail == true,
        inTransit = active,
        inTransitCount = #active,
        count = 0,
        oldestExpirySeconds = nil,
        hasUnread = false,
        hasCOD = false,
        hasReturned = false,
        hasAttachment = false,
    }
    for id, mail in pairs(mailbox and mailbox.mails or {}) do
        local remaining = ComputeRemainingSeconds(mail, now)
        if not remaining or remaining > 0 then
            summary.mails[id] = mail
            summary.remainingSeconds[id] = remaining
            summary.count = summary.count + 1
            if remaining and (not summary.oldestExpirySeconds or remaining < summary.oldestExpirySeconds) then
                summary.oldestExpirySeconds = remaining
            end
            if not mail.wasRead then summary.hasUnread = true end
            if mail.CODAmount and mail.CODAmount > 0 then summary.hasCOD = true end
            if mail.wasReturned then summary.hasReturned = true end
            if (mail.hasItem and mail.hasItem ~= 0) or (mail.items and next(mail.items)) then
                summary.hasAttachment = true
            end
        end
    end

    -- Old scans also set hasNewMail for unread headers. Don't let an expired
    -- header keep the icon lit, but retain genuine flag-only notifications.
    if summary.count == 0 and summary.lastScan and not mailbox.lastScan then
        summary.hasNewMail = false
    end
    summary.hasAnyMail = summary.count > 0 or summary.hasNewMail or summary.inTransitCount > 0
    if summary.count > 0 then
        summary.status = "waiting"
    elseif summary.hasNewMail then
        summary.status = "new"
    elseif summary.inTransitCount > 0 then
        summary.status = "transit"
    elseif summary.lastScan then
        summary.status = "empty"
    else
        summary.status = "unknown"
    end
    return summary
end

-- Drop entries whose computed expiry has already passed. Returns true if any
-- entries were removed. Safe to call repeatedly; on incomplete entries (no
-- collectedAt / daysLeft) it leaves the entry alone.
local function PruneExpired(mailbox)
    if not mailbox or not mailbox.mails then return false end
    local removed = false
    local now = time()
    for mailID, mail in pairs(mailbox.mails) do
        local remaining = ComputeRemainingSeconds(mail, now)
        if remaining and remaining <= 0 then
            mailbox.mails[mailID] = nil
            removed = true
        end
    end
    return removed
end

-- A bare address always means the local realm, never the only same-name alt
-- on another realm. Inbox senders are relative to the recipient's realm.
local function AddressKey(address, localRealm)
    if not address then return nil end
    local name, realm = strsplit("-", strtrim(address), 2)
    local key = OneWoW_GUI:GetCharacterKey(strtrim(name), realm or localRealm)
    return key and strlower(key)
end

local function TrackedRecipient(address)
    local wanted = AddressKey(address)
    if not wanted then return nil end
    for _, row in ipairs(OneWoW_GUI:GetCharacterRows()) do
        if strlower(row.key) == wanted then return row.key end
    end
end

-- The server confirms one send at a time, without a recipient or message ID.
-- Snapshot the native slots here, before MAIL_SEND_SUCCESS resets the form.
local function SnapshotSend(address, subject)
    pendingSend = nil
    if not OneWoW_AltTracker_Storage_API.IsMailTrackingEnabled(false) then return end
    local recipient = TrackedRecipient(address)
    local sender = ns:GetCharacterKey()
    if not recipient or not sender or recipient == sender then return end

    local items = {}
    for slot = 1, ATTACHMENTS_MAX_SEND do
        if HasSendMailItem(slot) then
            local _, itemID, _, count = GetSendMailItem(slot)
            local link = GetSendMailItemLink(slot)
            tinsert(items, {
                itemID = itemID or (link and tonumber(link:match("item:(%d+)"))),
                itemLink = link,
                count = count or 1,
            })
        end
    end

    local entry = {
        recipient = recipient,
        sender = sender,
        subject = subject or "",
        money = GetSendMailMoney() or 0,
        CODAmount = GetSendMailCOD() or 0,
        items = items,
    }
    pendingSend = entry
    -- Local rejections can lack MAIL_FAILED. Never expire a subsequent send.
    C_Timer.After(30, function()
        if pendingSend == entry then pendingSend = nil end
    end)
end

--- Publish a single shipment only on the dedicated send acknowledgement.
---@param success boolean
function Module:FinishSend(success)
    local entry = pendingSend
    pendingSend = nil
    if not success or not entry then return end
    local data = ns:GetCharacterData(entry.recipient)
    entry.sentAt = time()
    local shipments = self:GetInTransit(data.inTransitShipments)
    tinsert(shipments, entry)
    data.inTransitShipments = shipments
    if data.mail then data.mail.hasAnyMail = true end
    ns.DataManager:NotifyStorageChanged("mail", entry.recipient)
end

-- Slots can move between send and receipt, and links can be localized.
-- Compare the complete multiset of item IDs and stack counts instead.
local function LetterKey(letter, realm)
    if letter.wasReturned or letter.isGM then return nil end
    local sender = AddressKey(letter.sender, realm)
    if not sender then return nil end
    local stacks = {}
    for _, item in pairs(letter.items or {}) do
        if not item.itemID then return nil end
        tinsert(stacks, string.format("%d:%d", item.itemID, item.count or 1))
    end
    sort(stacks)
    return table.concat({ sender, letter.subject or "", letter.money or 0,
        letter.CODAmount or 0, table.concat(stacks, ",") }, "\031")
end

-- Inbox indexes are not IDs. Only newly observed copies of a letter may
-- retire pending copies, even after repeated scans or a reload.
local function Reconcile(charKey, data, mailbox, previous)
    local shipments = data.inTransitShipments
    if not shipments or #shipments == 0 then return end
    local _, realm = strsplit("-", charKey, 2)
    local arrivals = {}
    local function CountHeaders(snapshot, delta)
        for _, mail in pairs(snapshot.mails or {}) do
            local key = LetterKey(mail, realm)
            if key then arrivals[key] = (arrivals[key] or 0) + delta end
        end
    end
    CountHeaders(mailbox, 1)
    if previous then CountHeaders(previous, -1) end

    local remaining = {}
    local scannedAt = LastScan(mailbox)
    for _, entry in ipairs(Module:GetInTransit(shipments)) do
        local key = LetterKey(entry, realm)
        if scannedAt and entry.sentAt <= scannedAt and (arrivals[key] or 0) > 0 then
            arrivals[key] = arrivals[key] - 1
        else
            tinsert(remaining, entry)
        end
    end
    data.inTransitShipments = remaining
end

local function RecordMail(index)
    local Accounting = OneWoW_AltTracker_Accounting_API
    if not index or not Accounting or not Accounting.IsReady() then
        return false
    end

    local _, _, sender, subject, money, CODAmount = GetInboxHeaderInfo(index)
    if not subject then return false end
    local invoiceType, itemName, buyer, bid, _, deposit, consignment, _, _, _, count = GetInboxInvoiceInfo(index)
    local quantity = count or 1

    if invoiceType == "seller" or invoiceType == "seller_temp_invoice" then
        if not money or money == 0 then return true end
        local fee = consignment or 0
        local dep = deposit or 0
        -- Blizzard: money = bid + deposit - consignment. Prefer bid; reconstruct if missing.
        local sale = bid or 0
        if sale <= 0 then
            sale = money - dep + fee
        end
        local ok = Accounting.RecordIncome(
            "auction_sale", sale, buyer or "Auction House", nil, itemName, quantity, "Auction sold")
        if dep > 0 then
            Accounting.RecordIncome(
                "auction_deposit", dep, "Auction House", nil, itemName, quantity, "AH deposit refund")
        end
        if fee > 0 then
            Accounting.RecordExpense(
                "auction_fee", fee, "Auction House", nil, itemName, quantity, "AH house cut")
        end
        -- Net mail gold is what PLAYER_MONEY sees; claim it so GoldWatcher
        -- does not also write uncategorized / re-claim the sale (including fee == 0).
        Accounting.ClaimAmount(money)
        return ok

    elseif invoiceType == "buyer" then
        if money and money > 0 then
            local ok = Accounting.RecordIncome("auction_refund", money, "Auction House", nil, itemName or "Auction Item", quantity, "AH refund")
            Accounting.ClaimAmount(money)
            return ok
        end
        return true

    elseif money and money > 0 and CODAmount and CODAmount > 0 then
        local itemLink = GetInboxItemLink(index, 1)
        local itemInfoName = itemLink and select(1, C_Item.GetItemInfo(itemLink)) or itemName
        Accounting.RecordExpense("mail_cod_send", CODAmount, sender or "Unknown", itemLink, itemInfoName or "Item", nil, "COD payment")
        return true

    elseif money and money > 0 and not invoiceType then
        local ok = Accounting.RecordIncome("money_transfer_in", money, sender or "Unknown", nil, "Gold Transfer", nil, "Received via mail")
        Accounting.ClaimAmount(money)
        return ok
    end

    return true
end

function Module:Initialize()
    if self.initialized then return end
    self.initialized = true

    -- Legacy trackers kept delivered shipments until the mail was looted.
    for key, data in pairs(ns:GetAllCharacters()) do
        local mailbox = data.mail
        if mailbox and not mailbox.transitReconciled then
            Reconcile(key, data, mailbox)
            mailbox.transitReconciled = true
        end
    end

    hooksecurefunc("SendMail", SnapshotSend)
    -- Inbox takes are asynchronous. Claim the amount during dispatch, before
    -- the server's PLAYER_MONEY and MAIL_INBOX_UPDATE change the gold and slots.
    hooksecurefunc("TakeInboxItem", RecordMail)
    hooksecurefunc("TakeInboxMoney", RecordMail)
    hooksecurefunc("AutoLootMailItem", RecordMail)
end

-- The minimap envelope can change away from the mailbox. It cannot confirm
-- an empty inbox, invalidate read mail, or advance the scan timestamp.
function Module:UpdateHasNewMailFlag(charKey, charData)
    if not charKey or not charData then return false end

    local hasNew = HasNewMail() == true
    if not charData.mail and not hasNew then return false end
    charData.mail = charData.mail or { mails = {} }
    local mailbox = charData.mail
    mailbox.lastScan = LastScan(mailbox)
    local removed = PruneExpired(mailbox)
    if not removed and mailbox.hasNewMail == hasNew then return false end
    mailbox.hasNewMail = hasNew
    local summary = self:GetSummary(mailbox, charData.inTransitShipments)
    mailbox.numMails = summary.count
    mailbox.hasAnyMail = summary.hasAnyMail
    return true
end

local function CollectAttachments(mailID, items, expected)
    local found = 0
    for slot = 1, ATTACHMENTS_MAX_RECEIVE do
        local name, itemID, texture, count, quality, canUse, isCurrency = GetInboxItem(mailID, slot)
        if name or itemID then
            found = found + 1
            local link = GetInboxItemLink(mailID, slot)
            itemID = itemID or (link and tonumber(link:match("item:(%d+)")))
            if not isCurrency and (not itemID or not count) then return false end
            local sellPrice = link and select(11, C_Item.GetItemInfo(link))
            items[slot] = {
                name = name,
                itemLink = link,
                itemID = itemID,
                itemName = name,
                texture = texture,
                sellPrice = sellPrice or 0,
                count = count,
                quality = quality,
                canUse = canUse,
            }
        end
    end
    return found > 0 and (expected == true or found == expected)
end

function Module:CollectData(charKey, charData, inboxUpdated)
    if not charKey or not charData or not MailFrame:IsShown() then return false end

    -- MAIL_SHOW can precede the inbox response. Do not replace a known snapshot
    -- with a loading zero or a shorter partial page. Slots shift after collection.
    local numItems, total = GetInboxNumItems()
    if numItems == 0 and not inboxUpdated then return false end
    if total and numItems < total and numItems < MAX_INBOX_SIZE then return false end
    local now = time()
    local mailbox = { mails = {}, lastScan = now, hasNewMail = false, transitReconciled = true }
    for mailID = 1, numItems do
        local _, _, sender, subject, money, CODAmount, daysLeft, itemCount,
              wasRead, wasReturned, _, canReply, isGM = GetInboxHeaderInfo(mailID)

        if not subject or not daysLeft then return false end
        local mail = {
            sender = sender,
            subject = subject,
            money = money,
            CODAmount = CODAmount,
            daysLeft = daysLeft,
            hasItem = itemCount == true or (itemCount or 0) > 0,
            wasRead = wasRead == true,
            wasReturned = wasReturned,
            canReply = canReply,
            isGM = isGM,
            items = {},
            collectedAt = now,
        }
        if money and money > 0 then
            mail.invoiceType, mail.invoiceItemName = GetInboxInvoiceInfo(mailID)
        end
        if mail.hasItem and not CollectAttachments(mailID, mail.items, itemCount) then return false end
        mailbox.mails[mailID] = mail
    end

    PruneExpired(mailbox)
    Reconcile(charKey, charData, mailbox, charData.mail)
    local summary = self:GetSummary(mailbox, charData.inTransitShipments)
    mailbox.numMails = summary.count
    mailbox.hasAnyMail = summary.hasAnyMail
    charData.mail = mailbox
    charData.mailLastUpdate = now
    return true
end
