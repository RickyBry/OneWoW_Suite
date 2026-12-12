local _, ns = ...

ns.Transactions = {}
local Transactions = ns.Transactions

local format = string.format

ns.Ledger = {
    SRC_TRANSMOG = "ACCT_SRC_TRANSMOG",
    SRC_VENDOR = "ACCT_SRC_VENDOR",
    SRC_TRAINER = "ACCT_SRC_TRAINER",
    SRC_CRAFTING_ORDER = "FIN_CAT_CRAFTING_ORDER",
    SRC_LOOT = "ACCT_SRC_LOOT",
    SRC_QUEST = "ACCT_SRC_QUEST",
    SRC_GRAVEYARD = "ACCT_SRC_GRAVEYARD",
    SRC_MYTHICPLUS = "ACCT_SRC_MYTHICPLUS",
    SRC_BLACK_MARKET = "ACCT_SRC_BLACK_MARKET",
    SRC_FLIGHT_MASTER = "ACCT_SRC_FLIGHT_MASTER",
    SRC_BARBER = "FIN_CAT_BARBER",
    SRC_POSTMASTER = "ACCT_SRC_POSTMASTER",
    SRC_OFFLINE = "ACCT_SRC_OFFLINE",
    SRC_UNKNOWN = "ACCT_SRC_UNKNOWN",
    SRC_AUCTION_HOUSE = "FIN_CAT_GROUP_AUCTION",
    SRC_WARBAND_BANK = "ACCT_SRC_WARBAND_BANK",
    SRC_GUILD_BANK = "ACCT_SRC_GUILD_BANK",
    SRC_CHARACTER_BANK = "ACCT_SRC_CHARACTER_BANK",
    SRC_DAILY_ROLLUP = "FIN_SOURCE_DAILY_ROLLUP",
    SRC_CUSTOMER = "ACCT_SRC_CUSTOMER",
    ITEM_TRANSMOG = "ACCT_ITEM_TRANSMOG",
    ITEM_JUNK_SALE = "ACCT_ITEM_JUNK_SALE",
    ITEM_VENDOR_SALE = "ACCT_ITEM_VENDOR_SALE",
    ITEM_REPAIR = "ACCT_ITEM_REPAIR",
    ITEM_ITEM = "ITEM",
    ITEM_COMMODITY = "ACCT_ITEM_COMMODITY",
    ITEM_ORDER_COMMISSION = "ACCT_ITEM_ORDER_COMMISSION",
    ITEM_ORDER_REFUND = "ACCT_ITEM_ORDER_REFUND",
    ITEM_CRAFTING_ORDER = "FIN_CAT_CRAFTING_ORDER",
    ITEM_GOLD_TRANSFER = "ACCT_ITEM_GOLD_TRANSFER",
    ITEM_LOOTED_GOLD = "FIN_CAT_LOOT_MONEY",
    ITEM_DEATH_COST = "FIN_CAT_DEATH_COST",
    ITEM_MYTHICPLUS = "ACCT_ITEM_MYTHICPLUS",
    ITEM_BMAH = "ACCT_ITEM_BMAH",
    ITEM_TAXI = "FIN_CAT_TAXI",
    ITEM_APPEARANCE = "ACCT_ITEM_APPEARANCE",
    ITEM_MAIL_GOLD = "ACCT_ITEM_MAIL_GOLD",
    ITEM_POSTAGE = "ACCT_ITEM_POSTAGE",
    ITEM_OFFLINE = "ACCT_ITEM_OFFLINE",
    ITEM_UNCATEGORIZED_INCOME = "ACCT_ITEM_UNCATEGORIZED_INCOME",
    ITEM_UNCATEGORIZED_EXPENSE = "ACCT_ITEM_UNCATEGORIZED_EXPENSE",
    ITEM_CANCEL_FEE = "ACCT_ITEM_CANCEL_FEE",
    ITEM_BANK_TAB = "FIN_CAT_BANK_TAB",
    ITEM_GOLD_WITHDRAWAL = "ACCT_ITEM_GOLD_WITHDRAWAL",
    ITEM_GOLD_DEPOSIT = "ACCT_ITEM_GOLD_DEPOSIT",
    ITEM_LOSS_DETECTED = "ACCT_ITEM_LOSS_DETECTED",
    ITEM_QUEST_REWARD = "FIN_CAT_QUEST_REWARD",
    ITEM_SPELL = "ACCT_ITEM_SPELL",
    ITEM_AUCTION = "ACCT_ITEM_AUCTION",
    NOTE_SELL_JUNK = "ACCT_NOTE_SELL_JUNK",
    NOTE_TRADE_PURCHASE = "ACCT_NOTE_TRADE_PURCHASE",
    NOTE_TRADE_SALE = "ACCT_NOTE_TRADE_SALE",
    NOTE_SENT_TO = "ACCT_NOTE_SENT_TO",
    NOTE_RECEIVED_FROM = "ACCT_NOTE_RECEIVED_FROM",
    NOTE_COD_TO = "ACCT_NOTE_COD_TO",
    NOTE_MAIL_TO = "ACCT_NOTE_MAIL_TO",
    NOTE_AUCTION_SOLD = "ACCT_NOTE_AUCTION_SOLD",
    NOTE_DEPOSIT_REFUND = "ACCT_NOTE_DEPOSIT_REFUND",
    NOTE_HOUSE_CUT = "ACCT_NOTE_HOUSE_CUT",
    NOTE_AH_REFUND = "ACCT_NOTE_AH_REFUND",
    NOTE_OFFLINE = "ACCT_NOTE_OFFLINE",
    NOTE_AUCTION_PURCHASE = "ACCT_NOTE_AUCTION_PURCHASE",
    NOTE_CANCEL = "ACCT_NOTE_CANCEL",
    NOTE_COMMODITY = "ACCT_NOTE_COMMODITY",
    NOTE_POSTING = "ACCT_NOTE_POSTING",
    NOTE_BANK_TAB = "ACCT_NOTE_BANK_TAB",
    NOTE_INCLUDES = "ACCT_NOTE_INCLUDES",
}

local LEGACY = {
    ["Transmogrifier"] = ns.Ledger.SRC_TRANSMOG,
    ["Vendor"] = ns.Ledger.SRC_VENDOR,
    ["Trainer"] = ns.Ledger.SRC_TRAINER,
    ["Crafting Order"] = ns.Ledger.SRC_CRAFTING_ORDER,
    ["Loot"] = ns.Ledger.SRC_LOOT,
    ["Quest"] = ns.Ledger.SRC_QUEST,
    ["Graveyard"] = ns.Ledger.SRC_GRAVEYARD,
    ["Mythic+"] = ns.Ledger.SRC_MYTHICPLUS,
    ["Black Market"] = ns.Ledger.SRC_BLACK_MARKET,
    ["Flight Master"] = ns.Ledger.SRC_FLIGHT_MASTER,
    ["Barber Shop"] = ns.Ledger.SRC_BARBER,
    ["Postmaster"] = ns.Ledger.SRC_POSTMASTER,
    ["Offline"] = ns.Ledger.SRC_OFFLINE,
    ["Unknown"] = ns.Ledger.SRC_UNKNOWN,
    ["Auction House"] = ns.Ledger.SRC_AUCTION_HOUSE,
    ["Warband Bank"] = ns.Ledger.SRC_WARBAND_BANK,
    ["Guild Bank"] = ns.Ledger.SRC_GUILD_BANK,
    ["Character Bank"] = ns.Ledger.SRC_CHARACTER_BANK,
    ["Daily Rollup"] = ns.Ledger.SRC_DAILY_ROLLUP,
    ["Customer"] = ns.Ledger.SRC_CUSTOMER,
    ["Transmog Applied"] = ns.Ledger.ITEM_TRANSMOG,
    ["Junk Sale"] = ns.Ledger.ITEM_JUNK_SALE,
    ["Vendor Sale"] = ns.Ledger.ITEM_VENDOR_SALE,
    ["Armor Repair"] = ns.Ledger.ITEM_REPAIR,
    ["Item"] = ns.Ledger.ITEM_ITEM,
    ["Commodity"] = ns.Ledger.ITEM_COMMODITY,
    ["Order Commission"] = ns.Ledger.ITEM_ORDER_COMMISSION,
    ["Order Cancellation Refund"] = ns.Ledger.ITEM_ORDER_REFUND,
    ["Gold Transfer"] = ns.Ledger.ITEM_GOLD_TRANSFER,
    ["Looted Gold"] = ns.Ledger.ITEM_LOOTED_GOLD,
    ["Death Cost"] = ns.Ledger.ITEM_DEATH_COST,
    ["Mythic+ Completion"] = ns.Ledger.ITEM_MYTHICPLUS,
    ["BMAH Purchase"] = ns.Ledger.ITEM_BMAH,
    ["Taxi Fare"] = ns.Ledger.ITEM_TAXI,
    ["Appearance Change"] = ns.Ledger.ITEM_APPEARANCE,
    ["Gold via Mail"] = ns.Ledger.ITEM_MAIL_GOLD,
    ["Postage Fee"] = ns.Ledger.ITEM_POSTAGE,
    ["Offline Gold Change"] = ns.Ledger.ITEM_OFFLINE,
    ["Uncategorized Income"] = ns.Ledger.ITEM_UNCATEGORIZED_INCOME,
    ["Uncategorized Expense"] = ns.Ledger.ITEM_UNCATEGORIZED_EXPENSE,
    ["Cancel Fee"] = ns.Ledger.ITEM_CANCEL_FEE,
    ["Bank Tab"] = ns.Ledger.ITEM_BANK_TAB,
    ["Gold Withdrawal"] = ns.Ledger.ITEM_GOLD_WITHDRAWAL,
    ["Gold Deposit"] = ns.Ledger.ITEM_GOLD_DEPOSIT,
    ["Loss Detected"] = ns.Ledger.ITEM_LOSS_DETECTED,
    ["Quest Reward"] = ns.Ledger.ITEM_QUEST_REWARD,
    ["Auction Item"] = ns.Ledger.ITEM_AUCTION,
    ["Sell all junk"] = ns.Ledger.NOTE_SELL_JUNK,
    ["Trade purchase"] = ns.Ledger.NOTE_TRADE_PURCHASE,
    ["Trade sale"] = ns.Ledger.NOTE_TRADE_SALE,
    ["Auction sold"] = ns.Ledger.NOTE_AUCTION_SOLD,
    ["AH deposit refund"] = ns.Ledger.NOTE_DEPOSIT_REFUND,
    ["AH house cut"] = ns.Ledger.NOTE_HOUSE_CUT,
    ["AH refund"] = ns.Ledger.NOTE_AH_REFUND,
    ["Gold changed while offline"] = ns.Ledger.NOTE_OFFLINE,
    ["Auction purchase"] = ns.Ledger.NOTE_AUCTION_PURCHASE,
    ["Auction cancellation"] = ns.Ledger.NOTE_CANCEL,
    ["Commodity purchase"] = ns.Ledger.NOTE_COMMODITY,
    ["Posting deposit"] = ns.Ledger.NOTE_POSTING,
    ["Purchased bank tab"] = ns.Ledger.NOTE_BANK_TAB,
}

local function LegacyDynamic(value)
    local name = value:match("^Sent to (.+)$")
    if name then
        return format(ns.L[ns.Ledger.NOTE_SENT_TO], name)
    end
    name = value:match("^Received from (.+)$")
    if name then
        return format(ns.L[ns.Ledger.NOTE_RECEIVED_FROM], name)
    end
    name = value:match("^COD to (.+)$")
    if name then
        return format(ns.L[ns.Ledger.NOTE_COD_TO], name)
    end
    name = value:match("^Mail to (.+)$")
    if name then
        return format(ns.L[ns.Ledger.NOTE_MAIL_TO], name)
    end
    local spellId = value:match("^Spell (%d+)$")
    if spellId then
        return format(ns.L[ns.Ledger.ITEM_SPELL], spellId)
    end
    local included = value:match("^Includes:\n(.+)$")
    if included then
        included = included:gsub("^%- ", ""):gsub("\n%- ", "\n")
        return format(ns.L[ns.Ledger.NOTE_INCLUDES], included)
    end
    return nil
end

function ns.LedgerNote(key, arg)
    if arg == nil or arg == "" then
        return key
    end
    return key .. "\t" .. arg
end

local function LabelForKey(key)
    if key == ns.Ledger.SRC_GUILD_BANK then return GUILD_BANK end
    if key == ns.Ledger.SRC_LOOT then return LOOT end
    if key == ns.Ledger.SRC_UNKNOWN then return UNKNOWN end
    if key == ns.Ledger.ITEM_AUCTION then return AUCTION_ITEM end
    if key == ns.Ledger.ITEM_ITEM then return ns.L["ITEM"] end
    if key:sub(1, 4) == "FIN_" then
        return OneWoW.Locale:GetTable("OneWoW_AltTracker")[key]
    end
    return ns.L[key]
end

function ns.LedgerText(value)
    if type(value) ~= "string" or value == "" then
        return value or ""
    end
    local key, arg = value:match("^([%u%d_]+)\t(.*)$")
    if key == ns.Ledger.NOTE_INCLUDES then
        local parts = {}
        for line in arg:gmatch("[^\n]+") do
            parts[#parts + 1] = ns.LedgerText(line)
        end
        return format(LabelForKey(key), table.concat(parts, "\n"))
    end
    if key and (key:sub(1, 5) == "ACCT_" or key:sub(1, 4) == "FIN_" or key == "ITEM") then
        return format(LabelForKey(key), arg)
    end
    if value:sub(1, 5) == "ACCT_" or value:sub(1, 4) == "FIN_" or value == "ITEM"
        or value == ns.Ledger.SRC_GUILD_BANK or value == ns.Ledger.SRC_LOOT
        or value == ns.Ledger.SRC_UNKNOWN or value == ns.Ledger.ITEM_AUCTION then
        return LabelForKey(value)
    end
    local mapped = LEGACY[value]
    if mapped then
        return LabelForKey(mapped)
    end
    local dynamic = LegacyDynamic(value)
    if dynamic then
        return dynamic
    end
    return value
end

local recentClaims = {}

function Transactions:RecordTransaction(txData)
    if not OneWoW_AltTracker_Accounting_DB or not OneWoW_AltTracker_Accounting_DB.transactions then
        return false
    end

    local charKey = ns:GetCharacterKey()
    if not charKey then
        return false
    end

    txData.character = txData.character or charKey
    txData.timestamp = txData.timestamp or GetServerTime()
    txData.id = ns:GetNextTransactionID()

    table.insert(OneWoW_AltTracker_Accounting_DB.transactions, 1, txData)
    ns:TrimTransactions()

    if txData.category ~= "uncategorized" then
        table.insert(recentClaims, {
            amount = txData.amount,
            time = GetTime(),
        })
    end

    ns:InvalidateStatistics()

    if ns.onNewTransaction then
        ns.onNewTransaction()
    end

    return true
end

-- Claims are FIFO match-and-consume. Each categorized record adds one claim;
-- each PLAYER_MONEY event consumes the first matching claim. CLAIM_LIFETIME
-- only bounds how long a stuck claim lingers before cleanup -- it is NOT a
-- match window, because the user-action -> PLAYER_MONEY gap is server-latency
-- bound and can exceed any reasonable sub-window.
local CLAIM_LIFETIME = 10

-- Claim a gold delta without writing a ledger row (Accountant-style IGNORE, or
-- a safety claim after a split invoice so GoldWatcher does not double-count).
---@param amount number copper (absolute)
---@return boolean claimed
function Transactions:ClaimAmount(amount)
    if not amount or amount <= 0 then
        return false
    end
    table.insert(recentClaims, {
        amount = amount,
        time = GetTime(),
    })
    return true
end

local function pruneExpiredClaims()
    local now = GetTime()
    for i = #recentClaims, 1, -1 do
        if (now - recentClaims[i].time) > CLAIM_LIFETIME then
            table.remove(recentClaims, i)
        end
    end
end

-- True if a matching claim exists, without consuming it. Used by merchant-open
-- income safety nets so they do not steal the claim GoldWatcher still needs.
---@param amount number copper (absolute)
---@return boolean
function Transactions:HasClaimForAmount(amount)
    if not amount or amount <= 0 then
        return false
    end
    pruneExpiredClaims()

    for _, claim in ipairs(recentClaims) do
        if math.abs(claim.amount - amount) <= 1 then
            return true
        end
    end

    local remaining = amount
    for _, claim in ipairs(recentClaims) do
        if claim.amount <= remaining + 1 then
            remaining = remaining - claim.amount
            if remaining <= 1 then
                return true
            end
        end
    end

    return false
end

function Transactions:IsAmountClaimed(amount)
    pruneExpiredClaims()

    for i, claim in ipairs(recentClaims) do
        if math.abs(claim.amount - amount) <= 1 then
            table.remove(recentClaims, i)
            return true
        end
    end

    local remaining = amount
    local matched = {}
    for i, claim in ipairs(recentClaims) do
        if claim.amount <= remaining + 1 then
            table.insert(matched, i)
            remaining = remaining - claim.amount
            if remaining <= 1 then break end
        end
    end

    if remaining <= 1 and #matched > 0 then
        for i = #matched, 1, -1 do
            table.remove(recentClaims, matched[i])
        end
        return true
    end

    return false
end

function Transactions:RecordIncome(category, amount, source, item, itemName, quantity, notes)
    return self:RecordTransaction({
        type = "income",
        category = category,
        amount = amount,
        source = source or ns.Ledger.SRC_UNKNOWN,
        item = item,
        itemName = itemName,
        quantity = quantity,
        notes = notes,
    })
end

function Transactions:RecordExpense(category, amount, source, item, itemName, quantity, notes)
    return self:RecordTransaction({
        type = "expense",
        category = category,
        amount = amount,
        source = source or ns.Ledger.SRC_UNKNOWN,
        item = item,
        itemName = itemName,
        quantity = quantity,
        notes = notes,
    })
end

function Transactions:DeleteTransaction(txId)
    if not OneWoW_AltTracker_Accounting_DB or not OneWoW_AltTracker_Accounting_DB.transactions then
        return false
    end
    for i, tx in ipairs(OneWoW_AltTracker_Accounting_DB.transactions) do
        if tx.id == txId then
            table.remove(OneWoW_AltTracker_Accounting_DB.transactions, i)
            ns:InvalidateStatistics()
            if ns.onNewTransaction then
                ns.onNewTransaction()
            end
            return true
        end
    end
    return false
end

function Transactions:UpdateTransaction(txId, newData)
    if not OneWoW_AltTracker_Accounting_DB or not OneWoW_AltTracker_Accounting_DB.transactions then
        return false
    end
    for _, tx in ipairs(OneWoW_AltTracker_Accounting_DB.transactions) do
        if tx.id == txId then
            if tx.isRollup then
                return false
            end
            if newData.amount ~= nil then tx.amount = newData.amount end
            if newData.itemName ~= nil then tx.itemName = newData.itemName end
            if newData.category ~= nil then tx.category = newData.category end
            if newData.source ~= nil then tx.source = newData.source end
            if newData.notes ~= nil then tx.notes = newData.notes end
            if newData.quantity ~= nil then tx.quantity = newData.quantity end
            ns:InvalidateStatistics()
            if ns.onNewTransaction then
                ns.onNewTransaction()
            end
            return true
        end
    end
    return false
end

function Transactions:RecordTransfer(category, amount, source, item, itemName, quantity, notes)
    return self:RecordTransaction({
        type = "transfer",
        category = category,
        amount = amount,
        source = source or ns.Ledger.SRC_UNKNOWN,
        item = item,
        itemName = itemName,
        quantity = quantity,
        notes = notes,
    })
end

-- Wipe the whole ledger: transactions and cached statistics, then stamp a fresh
-- reset boundary. Backs the Financials "Reset Data" action.
function Transactions:ResetAll()
    local db = OneWoW_AltTracker_Accounting_DB
    if not db then return false end

    db.transactions = {}
    if db.statistics then
        db.statistics.totalIncome = 0
        db.statistics.totalExpense = 0
        db.statistics.netProfit = 0
        db.statistics.lastCalculated = 0
    end
    if db.settings then
        db.settings.resetDate = GetServerTime()
    end

    if ns.onNewTransaction then
        ns.onNewTransaction()
    end
    return true
end

-- Remove every ledger entry belonging to one character. Returns the count
-- removed (drives the AltTracker "Manage Alts" purge report).
function Transactions:PurgeCharacter(charKey)
    local db = OneWoW_AltTracker_Accounting_DB
    if not db or not db.transactions then return 0 end

    local txs = db.transactions
    local removed = 0
    for i = #txs, 1, -1 do
        if txs[i].character == charKey then
            tremove(txs, i)
            removed = removed + 1
        end
    end

    if removed > 0 and ns.onNewTransaction then
        ns.onNewTransaction()
    end
    return removed
end
