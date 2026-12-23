local _, ns = ...

local L = ns.L

ns.ShipmentEvaluator = {}
local ShipmentEvaluator = ns.ShipmentEvaluator

local PE = OneWoW.PredicateEngine
local SE = OneWoW.SearchExpand

local MT = ns.MailTrace
local function Trace(event, fields)
    if MT.enabled then
        MT:Record("eval", event, fields)
    end
end

local LinkHasVisibleName = ns.ItemLabel.LinkHasVisibleName

local DISTRIBUTE_FILL = "fill_first"
local DISTRIBUTE_RR = "round_robin"
local DISTRIBUTE_EQUAL = "equal_split"

local function CrossRealmMode(shipment)
    local mode = shipment and shipment.crossRealm
    if mode == "cancel" or mode == "warbound" then
        return mode
    end
    return "send"
end

--- "full" shares this realm group. "warbound" is a known alt outside it.
--- "none" is anyone else outside the group.
local function RealmTier(target)
    if ns.AddressBook:IsSameRealmGroup(target) then
        return "full"
    end
    if ns.AddressBook:IsSuiteAlt(target) then
        return "warbound"
    end
    return "none"
end

local function SlotStackCount(slot)
    return slot.stackCount or slot.count or slot.quantity or 1
end

--- Bags: bags[bagID] = { slots = { [slot] = rec }, numSlots = N }.
local function CountInBagSlots(bags, itemID)
    local total = 0
    if not bags then
        return 0
    end
    for _, bagData in pairs(bags) do
        if type(bagData) == "table" and type(bagData.slots) == "table" then
            for _, slot in pairs(bagData.slots) do
                if type(slot) == "table" and slot.itemID == itemID then
                    total = total + SlotStackCount(slot)
                end
            end
        end
    end
    return total
end

--- Personal / guild / warband-style tabs: *.tabs[n] = { items|slots = { ... } }.
local function CountInBankTabs(bank, itemID)
    local total = 0
    if not bank or type(bank.tabs) ~= "table" then
        return 0
    end
    for _, tab in pairs(bank.tabs) do
        local slots = tab and (tab.items or tab.slots)
        if type(slots) == "table" then
            for _, slot in pairs(slots) do
                if type(slot) == "table" and slot.itemID == itemID then
                    total = total + SlotStackCount(slot)
                end
            end
        end
    end
    return total
end

--- Recipient-owned stock for restock (not sender pull). Missing warband counts as on.
local function SourceEnabled(sources, key, defaultOn)
    if not sources then
        return defaultOn
    end
    local v = sources[key]
    if v == nil then
        return defaultOn
    end
    return v and true or false
end

-- Storage retires transit records on arrival, not on collection. Keep counting
-- those items while they're in the inbox, before they move into bags.
local function CountMailItems(letters, itemID)
    local count = 0
    for _, letter in pairs(letters) do
        if (letter.CODAmount or 0) == 0 then
            for _, item in pairs(letter.items or {}) do
                if item.itemID == itemID then
                    count = count + SlotStackCount(item)
                end
            end
        end
    end
    return count
end

local function CountTargetHave(charKey, itemID, sources)
    local API = OneWoW_AltTracker_Storage_API
    if not API or not charKey then
        return 0
    end
    local total = 0
    if SourceEnabled(sources, "bags", true) then
        total = total + CountInBagSlots(API.GetBags(charKey), itemID)
    end
    if SourceEnabled(sources, "bank", true) then
        total = total + CountInBankTabs(API.GetPersonalBank(charKey), itemID)
    end
    if SourceEnabled(sources, "warband", true) then
        total = total + CountInBankTabs(API.GetWarbandBank(), itemID)
    end
    if SourceEnabled(sources, "guild", false) then
        total = total + CountInBankTabs(API.GetGuildBank(charKey), itemID)
    end
    local mail = API.GetMailSummary(charKey)
    if mail then
        total = total + CountMailItems(mail.mails, itemID) + CountMailItems(mail.inTransit, itemID)
    end
    return total
end

--- An Until Filled top-up can finish without a send if the alt obtained the item.
---@param shipment table
---@param item table
---@return boolean
function ShipmentEvaluator:HasStock(shipment, item)
    local key = ns.AddressBook:ResolveCharKey(shipment.target)
    return key ~= nil and CountTargetHave(key, item.itemID, shipment.restockSources) >= item.quantity
end

--- Only unallocated units of a physical stack can be offered to another rule.
---@param pred? fun(props: table): boolean
---@param blacklist table
---@param exclusions table
---@param specific table|nil
---@param reservedSlots table
---@return table slots
local function ScanMatchingSlots(pred, blacklist, exclusions, specific, reservedSlots)
    local out = {}
    for bag = 0, Enum.BagIndex.ReagentBag do
        local num = C_Container.GetContainerNumSlots(bag)
        local used = reservedSlots[bag]
        for slot = 1, num do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and not info.isLocked then
                local itemID = info.itemID
                local count = (info.stackCount or 1) - (used and used[slot] or 0)
                if count > 0 and (not specific or specific[itemID]) and not blacklist[itemID] and not exclusions[itemID] then
                    local link = info.hyperlink or C_Container.GetContainerItemLink(bag, slot)
                    ns.ItemLabel.RequestLoadIfNeeded(itemID, link)
                    local props = PE:BuildProps(itemID, bag, slot)
                    if props and not props.isSoulbound and (specific or pred(props)) then
                        local bindKnown = rawget(props, "currentbind") ~= nil
                        tinsert(out, {
                            bag = bag,
                            slot = slot,
                            itemID = itemID,
                            count = count,
                            link = link,
                            isWarbound = bindKnown and props.isWarbound and true or false,
                            bindKnown = bindKnown,
                        })
                    end
                end
            end
        end
    end
    return out
end

---@param match string|nil
---@return string
local function BuildMatchExpr(match)
    return "(" .. strtrim(match) .. ") & !#soulbound"
end

--- Keep an alt transfer in the restock total between inbox scan and collection.
local function CountTargetGold(charKey)
    local charAPI = OneWoW_AltTracker_Character_API
    if not charAPI or not charAPI.GetCharacterData or not charKey then
        return 0
    end
    local data = charAPI.GetCharacterData(charKey)
    local total = (data and data.money) or 0
    local storageAPI = OneWoW_AltTracker_Storage_API
    local mail = storageAPI and storageAPI.GetMailSummary(charKey)
    if mail then
        for _, ship in ipairs(mail.inTransit) do
            total = total + (ship.money or 0)
        end
        local _, realm = strsplit("-", charKey, 2)
        for _, letter in pairs(mail.mails) do
            if (letter.money or 0) > 0 and letter.sender and not letter.invoiceType and not letter.wasReturned then
                local sender = letter.sender
                if not strfind(sender, "-", 1, true) then sender = sender .. "-" .. realm end
                if ns.AddressBook:IsSuiteAlt(sender) then total = total + letter.money end
            end
        end
    end
    return total
end

local function RoleDistributeMode(shipment)
    local mode = shipment.roleDistribute or DISTRIBUTE_FILL
    if mode == DISTRIBUTE_RR or mode == DISTRIBUTE_EQUAL then
        return mode
    end
    return DISTRIBUTE_FILL
end

--- Expand shipment to mail targets (charKeys or typed names). skipSet keyed by charKey.
---@return table|nil targets
---@return string|nil err
---@return string|nil roleId
local function ExpandTargets(shipment, skipSet, review)
    skipSet = skipSet or {}
    if (shipment.targetKind or "char") == "role" then
        local roleId = shipment.targetRoleId
        if not roleId or roleId == "" then
            return nil, "no target"
        end
        local role = OneWoW.AltScope:GetRole(roleId)
        if not role then
            return nil, "no target"
        end
        local members = {}
        local anyMember = false
        for charKey in pairs(role.members or {}) do
            if not ns.AddressBook:IsSelfRecipient(charKey) then
                anyMember = true
                if not skipSet[charKey] and (not review or review[charKey]) then
                    tinsert(members, charKey)
                end
            end
        end
        if not anyMember then
            return nil, "empty role"
        end
        sort(members)
        return members, nil, roleId
    end

    local target = shipment.target
    if not target or target == "" then
        return nil, "no target"
    end
    if ns.AddressBook:IsSelfRecipient(target) then
        return nil, "to self"
    end
    local _, charKey = ns.AddressBook:IsSuiteAlt(target)
    local skipKey = charKey or target
    if skipSet[skipKey] or (review and not review[target]) then
        return {}
    end
    return { target }
end

--- Earlier letters in this preview aren't visible to Storage yet.
---@param reserved table
---@param charKey string
---@param key number|string
---@return number
local function Incoming(reserved, charKey, key)
    local incoming = reserved.incoming[charKey]
    return incoming and incoming[key] or 0
end

--- A fresh Activity plan may shrink a reviewed amount, never expand it.
---@param review table|nil
---@param target string
---@param key number|string
---@return number
local function ReviewLimit(review, target, key)
    if not review then return math.huge end
    return review[target] and review[target][key] or 0
end

--- How much gold this target still wants this run (0 = satisfied / nothing to send).
local function GoldNeed(shipment, target, reserved)
    local _, charKey = ns.AddressBook:IsSuiteAlt(target)
    if not shipment.maxCopperEnabled then
        return math.huge, nil
    end
    local cap = shipment.maxCopper or 0
    if shipment.restock and charKey then
        local have = CountTargetGold(charKey) + Incoming(reserved, charKey, "money")
        local need = (shipment.restockCopper or 0) - have
        if need < 0 then
            need = 0
        end
        return math.min(need, cap), have
    end
    return cap, nil
end

--- Allocate a shared copper pool across targets.
---@return table alloc [target] = sendCopper
---@return table meta [target] = { have, need, skipReason }
local function AllocateGold(shipment, targets, pool, reserved, review)
    local mode = RoleDistributeMode(shipment)
    local needs = {}
    local meta = {}
    local eligible = {}
    for _, target in ipairs(targets) do
        local need, have = GoldNeed(shipment, target, reserved)
        need = math.min(need, ReviewLimit(review, target, "money"))
        needs[target] = need
        meta[target] = { have = have, need = need }
        if need == 0 and shipment.restock and have ~= nil then
            meta[target].skipReason = "restock-met"
        elseif need > 0 then
            tinsert(eligible, target)
        elseif shipment.maxCopperEnabled and (shipment.maxCopper or 0) == 0 then
            meta[target].skipReason = "cap-zero"
        end
    end

    local alloc = {}
    for _, target in ipairs(targets) do
        alloc[target] = 0
    end

    if #eligible == 0 or pool <= 0 then
        return alloc, meta
    end

    if mode == DISTRIBUTE_EQUAL then
        local share = math.floor(pool / #eligible)
        for _, target in ipairs(eligible) do
            local take = math.min(share, needs[target])
            if take == math.huge then
                take = share
            end
            alloc[target] = take
        end
    elseif mode == DISTRIBUTE_RR then
        local remaining = {}
        for _, target in ipairs(eligible) do
            remaining[target] = needs[target]
        end
        local left = pool
        local progress = true
        while left > 0 and progress do
            progress = false
            for _, target in ipairs(eligible) do
                local want = remaining[target]
                if want and want > 0 and left > 0 then
                    local sliceCap = shipment.maxCopperEnabled and (shipment.maxCopper or 0) or want
                    if sliceCap <= 0 or sliceCap == math.huge then
                        sliceCap = want
                    end
                    local take = math.min(sliceCap, want, left)
                    if take > 0 and take ~= math.huge then
                        alloc[target] = alloc[target] + take
                        remaining[target] = want - take
                        left = left - take
                        progress = true
                    end
                end
            end
        end
    else
        -- fill_first
        local left = pool
        for _, target in ipairs(eligible) do
            local want = needs[target]
            local take = math.min(want, left)
            if take == math.huge then
                take = left
            end
            if take > 0 then
                alloc[target] = take
                left = left - take
            end
            if left <= 0 then
                break
            end
        end
    end

    return alloc, meta
end

local function EmptyPlan(shipment, target, skipReason, skipDetail)
    return {
        shipment = shipment,
        target = target,
        entries = {},
        jobs = {},
        error = nil,
        skipReason = skipReason,
        skipDetail = skipDetail,
    }
end

local function PlanGoldShipment(shipment, reserved, skipSet, review)
    local targets, err = ExpandTargets(shipment, skipSet, review)
    if err then
        return { {
            shipment = shipment,
            target = shipment.target,
            entries = {},
            jobs = {},
            error = err,
        } }
    end
    if #targets == 0 then
        return {}
    end

    local keep = math.max(shipment.keepCopper or 0, reserved.keepCopper)
    local postage = reserved.postage
    local pool = GetMoney() - keep - reserved.copper
    if pool < 0 then
        pool = 0
    end

    local plans = {}
    local goldTargets = targets
    if CrossRealmMode(shipment) == "warbound" then
        goldTargets = {}
        for _, target in ipairs(targets) do
            if RealmTier(target) == "full" then
                tinsert(goldTargets, target)
            end
        end
    end
    local alloc, meta = AllocateGold(shipment, goldTargets, pool, reserved, review)

    -- Re-walk: each successful send costs postage; shrink later if pool can't cover.
    local remainingPool = pool
    for _, target in ipairs(targets) do
        if CrossRealmMode(shipment) == "warbound" and RealmTier(target) ~= "full" then
            local need, have = GoldNeed(shipment, target, reserved)
            local reason = "cross-realm-gold"
            local detail
            if RealmTier(target) == "none" then
                reason = "cross-realm-other"
            end
            if need == 0 and shipment.restock and have ~= nil then
                reason = "restock-met"
                detail = string.format(
                    ns.L["LOG_SKIP_RESTOCK_DETAIL"],
                    OneWoW.Format.FormatGold(have),
                    OneWoW.Format.FormatGold(shipment.restockCopper or 0)
                )
            elseif shipment.maxCopperEnabled and (shipment.maxCopper or 0) == 0 then
                reason = "cap-zero"
            elseif need == 0 then
                reason = "nothing"
            end
            tinsert(plans, EmptyPlan(shipment, target, reason, detail))
        else
        local info = meta[target] or {}
        local want = alloc[target] or 0
        if want > 0 then
            local maxSend = remainingPool - postage
            if maxSend < 0 then
                maxSend = 0
            end
            local send = math.min(want, maxSend)
            if send > 0 then
                local subject = L["MAIL_SUBJECT_PREFIX"] .. (shipment.name or shipment.id or L["CROSS_REALM_BLOCK_GOLD"])
                local plan = {
                    shipment = shipment,
                    target = target,
                    entries = { { money = send, quantity = nil, slots = {} } },
                    jobs = { {
                        target = target,
                        subject = subject,
                        money = send,
                        slots = {},
                        shipmentId = shipment.id,
                    } },
                    error = nil,
                }
                tinsert(plans, plan)
                remainingPool = remainingPool - send - postage
            elseif info.skipReason then
                local detail
                if info.skipReason == "restock-met" and info.have ~= nil then
                    detail = string.format(
                        ns.L["LOG_SKIP_RESTOCK_DETAIL"],
                        OneWoW.Format.FormatGold(info.have),
                        OneWoW.Format.FormatGold(shipment.restockCopper or 0)
                    )
                end
                tinsert(plans, EmptyPlan(shipment, target, info.skipReason, detail))
            else
                -- Postage ate the remainder, or equal-split share was below 1c.
                tinsert(plans, EmptyPlan(shipment, target, "underfunded"))
            end
        elseif info.skipReason then
            local detail
            if info.skipReason == "restock-met" and info.have ~= nil then
                detail = string.format(
                    ns.L["LOG_SKIP_RESTOCK_DETAIL"],
                    OneWoW.Format.FormatGold(info.have),
                    OneWoW.Format.FormatGold(shipment.restockCopper or 0)
                )
            end
            tinsert(plans, EmptyPlan(shipment, target, info.skipReason, detail))
        else
            local reason = "underfunded"
            if pool == 0 and keep > 0 then
                reason = "keep-holds"
            elseif shipment.maxCopperEnabled and (shipment.maxCopper or 0) == 0 then
                reason = "cap-zero"
            elseif (info.need or 0) == 0 and not shipment.restock then
                reason = "nothing"
            end
            tinsert(plans, EmptyPlan(shipment, target, reason))
        end
        end
    end

    return plans
end

--- Lifetime progress limits the whole order; restock measures each recipient.
---@param shipment table
---@param target string
---@param row table
---@param reserved table
---@param review table|nil
---@return number
local function ItemNeed(shipment, target, row, reserved, review)
    local limit = ReviewLimit(review, target, row.itemID)
    if not row.item and not shipment.maxQtyEnabled then return limit end
    local cap = row.item and row.item.quantity or shipment.maxQty or 0
    if shipment.restock then
        local _, charKey = ns.AddressBook:IsSuiteAlt(target)
        if charKey then
            local have = CountTargetHave(charKey, row.itemID, shipment.restockSources)
            cap = cap - have - Incoming(reserved, charKey, row.itemID)
        end
    end
    return math.max(0, math.min(cap, limit))
end

local function AllocateItem(shipment, targets, available, needs)
    local mode = RoleDistributeMode(shipment)
    local eligible = {}
    for _, target in ipairs(targets) do
        if needs[target] > 0 then
            tinsert(eligible, target)
        end
    end

    local alloc = {}
    for _, target in ipairs(targets) do
        alloc[target] = 0
    end
    if #eligible == 0 or available <= 0 then
        return alloc
    end

    if mode == DISTRIBUTE_EQUAL then
        local share = math.floor(available / #eligible)
        for _, target in ipairs(eligible) do
            local want = needs[target]
            local take = math.min(share, want == math.huge and share or want)
            alloc[target] = take
        end
    elseif mode == DISTRIBUTE_RR then
        local remaining = {}
        for _, target in ipairs(eligible) do
            remaining[target] = needs[target]
        end
        local left = available
        local progress = true
        while left > 0 and progress do
            progress = false
            for _, target in ipairs(eligible) do
                local want = remaining[target]
                if want and want > 0 and left > 0 then
                    local take = math.min(want, left)
                    if take > 0 then
                        alloc[target] = alloc[target] + take
                        if want ~= math.huge then
                            remaining[target] = want - take
                        else
                            remaining[target] = 0
                        end
                        left = left - take
                        progress = true
                    end
                end
            end
        end
    else
        local left = available
        for _, target in ipairs(eligible) do
            local want = needs[target]
            local take = math.min(want == math.huge and left or want, left)
            if take > 0 then
                alloc[target] = take
                left = left - take
            end
            if left <= 0 then
                break
            end
        end
    end
    return alloc
end

local function PackItemJobs(shipment, target, entries)
    local jobs = {}
    local subject = L["MAIL_SUBJECT_PREFIX"] .. (shipment.name or shipment.id or L["MAIL_SUBJECT_FALLBACK"])
    local current = { target = target, subject = subject, slots = {}, shipmentId = shipment.id }
    local function flush()
        if #current.slots > 0 then
            tinsert(jobs, current)
            current = { target = target, subject = subject, slots = {}, shipmentId = shipment.id }
        end
    end
    local maxSlots = ns.Constants.SEND_ATTACH_SLOTS
    for _, entry in ipairs(entries) do
        for _, loc in ipairs(entry.slots) do
            if #current.slots >= maxSlots then
                flush()
            end
            tinsert(current.slots, loc)
        end
    end
    flush()
    return jobs
end

local function PlanItemsShipment(shipment, reserved, skipSet, review)
    local targets, err = ExpandTargets(shipment, skipSet, review)
    if err then
        return { {
            shipment = shipment,
            target = shipment.target,
            entries = {},
            jobs = {},
            error = err,
        } }
    end
    if #targets == 0 then
        return {}
    end

    local pred, compileErr, specific
    local order = {}
    if shipment.matchMode == "specific" then
        specific = {}
        for _, item in ipairs(shipment.items) do
            specific[item.itemID] = item
            tinsert(order, item.itemID)
        end
    else
        pred, compileErr = SE:Compile(BuildMatchExpr(shipment.match))
    end
    if not specific and not pred then
        return { {
            shipment = shipment,
            target = targets[1],
            entries = {},
            jobs = {},
            error = compileErr or "bad match",
        } }
    end

    local blacklist = ns.db.global.mail.blacklistItemIDs
    local exclusions = shipment.exclusions or {}
    local slots = ScanMatchingSlots(pred, blacklist, exclusions, specific, reserved.slots)

    local byItem = {}
    for _, loc in ipairs(slots) do
        local row = byItem[loc.itemID]
        if not row then
            row = { itemID = loc.itemID, total = 0, slots = {}, isWarbound = true, bindKnown = true }
            byItem[loc.itemID] = row
            if specific then
                row.item = specific[loc.itemID]
            else
                tinsert(order, loc.itemID)
            end
        end
        if not loc.bindKnown then
            row.bindKnown = false
            row.isWarbound = false
        elseif not loc.isWarbound then
            row.isWarbound = false
        end
        row.total = row.total + loc.count
        tinsert(row.slots, loc)
    end

    local perTarget = {}
    for _, target in ipairs(targets) do
        perTarget[target] = { entries = {} }
    end

    local untilFilled = shipment.repeatUntilStopped == false
    local anyAfterKeep = false
    for _, itemID in ipairs(order) do
        local row = byItem[itemID]
        if row then
            local keep = math.max(shipment.keepQty or 0, reserved.keep[itemID] or 0)
            local available = math.max(0, row.total - keep)
            if available > 0 then anyAfterKeep = true end
            if row.item and untilFilled then
                available = math.min(available, math.max(0, row.item.quantity - (row.item.sent or 0)))
            end

            local needs = {}
            for _, target in ipairs(targets) do
                needs[target] = ItemNeed(shipment, target, row, reserved, review)
                if needs[target] > 0 then perTarget[target].stillNeeds = true end
            end
            local allocTargets = targets
            if CrossRealmMode(shipment) == "warbound" then
                allocTargets = {}
                local deliverable = row.bindKnown and row.isWarbound
                for _, target in ipairs(targets) do
                    local tier = RealmTier(target)
                    if tier == "full" or (tier == "warbound" and deliverable) then
                        tinsert(allocTargets, target)
                    elseif tier == "warbound" and available > 0 and needs[target] > 0 then
                        local bucket = perTarget[target]
                        bucket.held = true
                        if not row.bindKnown then bucket.unknown = true end
                    end
                end
            end

            local alloc = AllocateItem(shipment, allocTargets, available, needs)
            local index = 1
            for _, target in ipairs(targets) do
                local sendQty = alloc[target] or 0
                if sendQty > 0 then
                    local left = sendQty
                    local used = {}
                    while left > 0 do
                        local loc = row.slots[index]
                        local take = math.min(loc.count, left)
                        tinsert(used, {
                            bag = loc.bag,
                            slot = loc.slot,
                            count = take,
                            itemID = itemID,
                            link = loc.link,
                            isWarbound = loc.isWarbound,
                            bindKnown = loc.bindKnown,
                        })
                        loc.count = loc.count - take
                        if loc.count == 0 then index = index + 1 end
                        left = left - take
                    end
                    tinsert(perTarget[target].entries, { itemID = itemID, quantity = sendQty, slots = used })
                end
            end
        end
    end

    local plans = {}
    for _, target in ipairs(targets) do
        local bucket = perTarget[target]
        local jobs = PackItemJobs(shipment, target, bucket.entries)
        local plan = {
            shipment = shipment,
            target = target,
            entries = bucket.entries,
            jobs = jobs,
            error = nil,
        }
        if #jobs == 0 then
            if not next(byItem) then
                plan.skipReason = "no-match"
            elseif not specific and shipment.maxQtyEnabled and (shipment.maxQty or 0) == 0 then
                plan.skipReason = "cap-zero"
            elseif shipment.restock and not bucket.stillNeeds then
                plan.skipReason = "restock-met"
            elseif not anyAfterKeep then
                plan.skipReason = "keep-holds"
            else
                plan.skipReason = "underfunded"
            end
        end
        if CrossRealmMode(shipment) == "warbound" then
            local tier = RealmTier(target)
            local held = bucket.held
            if #jobs == 0 and (plan.skipReason == "underfunded" or plan.skipReason == "nothing") then
                if tier == "none" then
                    plan.skipReason = "cross-realm-other"
                elseif tier == "warbound" and held then
                    plan.skipReason = "cross-realm-warbound"
                end
            elseif #jobs > 0 and held then
                plan.omitDetail = ns.L["LOG_OMIT_CROSS_REALM_ITEMS"]
                if bucket.unknown then
                    plan.omitDetail = ns.L["LOG_OMIT_CROSS_REALM_UNKNOWN"]
                end
            end
        end
        tinsert(plans, plan)
    end
    return plans
end

local function BlockerBits(plan)
    local gold, item, unknown = false, false, false
    for _, job in ipairs(plan.jobs or {}) do
        if (job.money or 0) > 0 then
            gold = true
        end
        for _, loc in ipairs(job.slots or {}) do
            if not loc.bindKnown then
                unknown = true
            elseif not loc.isWarbound then
                item = true
            end
        end
    end
    return gold, item, unknown
end

local function FormatBlocker(target, gold, item, unknown)
    local why = {}
    if gold then
        tinsert(why, ns.L["CROSS_REALM_BLOCK_GOLD"])
    end
    if item then
        tinsert(why, ns.L["CROSS_REALM_BLOCK_ITEM"])
    end
    if unknown then
        tinsert(why, ns.L["CROSS_REALM_BLOCK_UNKNOWN"])
    end
    local name = target or "?"
    return string.format("%s (%s)", name, table.concat(why, ", "))
end

--- Cancel mode: if any off-group recipient would get gold, a non-Warbound
--- item, or an unread bind, drop every job and leave one skip for Activity.
local function ApplyCrossRealmCancel(shipment, plans)
    if CrossRealmMode(shipment) ~= "cancel" then
        return plans
    end
    local lines = {}
    local firstTarget
    for _, plan in ipairs(plans) do
        if #(plan.jobs or {}) > 0 and not ns.AddressBook:IsSameRealmGroup(plan.target) then
            local gold, item, unknown = BlockerBits(plan)
            if gold or item or unknown then
                if not firstTarget then
                    firstTarget = plan.target
                end
                tinsert(lines, FormatBlocker(plan.target, gold, item, unknown))
            end
        end
    end
    if #lines == 0 then
        return plans
    end
    return { EmptyPlan(shipment, firstTarget, "cross-realm-cancel", table.concat(lines, "\n")) }
end

--- Commit only accepted plans, so a cancelled rule can't starve the next one.
---@param plan table
---@param reserved table
local function ReservePlan(plan, reserved)
    if #plan.jobs == 0 then return end
    local shipment = plan.shipment
    local _, charKey = ns.AddressBook:IsSuiteAlt(plan.target)
    reserved.copper = reserved.copper + #plan.jobs * reserved.postage
    for _, entry in ipairs(plan.entries) do
        if charKey then
            local incoming = reserved.incoming[charKey] or {}
            reserved.incoming[charKey] = incoming
            local key = entry.itemID or "money"
            incoming[key] = (incoming[key] or 0) + (entry.quantity or entry.money)
        end
        if entry.money then
            reserved.copper = reserved.copper + entry.money
            reserved.keepCopper = math.max(reserved.keepCopper, shipment.keepCopper or 0)
        else
            reserved.keep[entry.itemID] = math.max(reserved.keep[entry.itemID] or 0, shipment.keepQty or 0)
            for _, loc in ipairs(entry.slots) do
                local bag = reserved.slots[loc.bag] or {}
                reserved.slots[loc.bag] = bag
                bag[loc.slot] = (bag[loc.slot] or 0) + loc.count
            end
        end
    end
end

--- Build plan(s) for one shipment. Role targets yield one plan per member.
---@param shipment table
---@param reserved table
---@param skipSet table|nil
---@param review table|nil
---@return table plans
local function PlanShipment(shipment, reserved, skipSet, review)
    local allowed, reason = ns.Shipments:CanRun(shipment)
    if not allowed then
        if not reason then return {} end
        local plan = EmptyPlan(shipment, shipment.target)
        plan.error = reason
        return { plan }
    end
    local plans
    if shipment.kind == "gold" then
        plans = PlanGoldShipment(shipment, reserved, skipSet, review)
    else
        plans = PlanItemsShipment(shipment, reserved, skipSet, review)
    end
    return ApplyCrossRealmCancel(shipment, plans)
end

--- Dry-run plan for a selection of shipments.
---@param filter string|{ shipmentId?: string, shipmentIds?: table, mode?: string, skipTargets?: table, review?: table }|nil
---@return table { plans = {}, jobs = {}, errors = {} }
function ShipmentEvaluator:Preview(filter)
    if type(filter) == "string" then
        filter = { shipmentId = filter }
    end
    filter = filter or {}

    local function selected(shipment)
        if filter.shipmentId then
            return shipment.id == filter.shipmentId
        end
        if filter.shipmentIds then
            return filter.shipmentIds[shipment.id] and true or false
        end
        if filter.mode then
            return (shipment.mode or "manual") == filter.mode
        end
        return false
    end

    local reserved = {
        slots = {}, incoming = {}, keep = {},
        copper = 0, keepCopper = 0, postage = GetSendMailPrice() or 30,
    }
    local result = { plans = {}, jobs = {}, errors = {} }
    local skipAll = filter.skipTargets or {}

    Trace("preview_start", {
        shipmentId = filter.shipmentId,
        mode = filter.mode,
        hasIds = filter.shipmentIds and true or false,
    })

    for _, shipment in ipairs(ns.db.global.mail.shipments) do
        if selected(shipment) then
            local skipSet = skipAll[shipment.id]
            local review = filter.review and filter.review[shipment.id]
            local plans = PlanShipment(shipment, reserved, skipSet, review)
            for _, plan in ipairs(plans) do
                ReservePlan(plan, reserved)
                tinsert(result.plans, plan)
                Trace("plan", {
                    shipmentId = shipment.id,
                    target = plan.target,
                    jobs = #(plan.jobs or {}),
                    skipReason = plan.skipReason,
                    error = plan.error,
                })
                if plan.error then
                    local err = plan.error
                    if err == "no target" then
                        err = ns.L["ERR_NO_TARGET"]
                    elseif err == "empty role" then
                        err = ns.L["ERR_EMPTY_ROLE"]
                    elseif err == "to self" then
                        err = ERR_MAIL_TO_SELF
                    end
                    tinsert(result.errors, (shipment.name or shipment.id) .. ": " .. err)
                end
                for _, job in ipairs(plan.jobs) do
                    tinsert(result.jobs, job)
                    if MT.enabled then
                        for _, loc in ipairs(job.slots or {}) do
                            MT:Record("eval", "slot", {
                                bag = loc.bag,
                                slot = loc.slot,
                                itemID = loc.itemID,
                                count = loc.count,
                                hasLink = LinkHasVisibleName(loc.link),
                                target = job.target,
                                shipmentId = job.shipmentId or shipment.id,
                            })
                        end
                    end
                end
            end
        end
    end
    return result
end

--- Evaluate and send.
---@param opts { dryRun?: boolean, shipmentId?: string, mode?: string, stopOnFailure?: boolean }
---@param onDone fun(ok: boolean, result: table, summary: table)|nil
function ShipmentEvaluator:Run(opts, onDone)
    opts = opts or {}
    local result = self:Preview({ shipmentId = opts.shipmentId, mode = opts.mode })
    if not opts.dryRun then
        for _, err in ipairs(result.errors) do
            ns.RunLog:Add("warn", nil, nil, err)
        end
    end
    if opts.dryRun or #result.jobs == 0 then
        if onDone then onDone(#result.errors == 0, result, { sent = 0, failed = {} }) end
        return result
    end
    -- Sending manually supersedes the held Activity review for that shipment.
    if opts.shipmentId and ns.SendQueue:CanStart() and ns.AutoRun:HasPending() then
        ns.AutoRun:Discard({ shipmentId = opts.shipmentId })
    end
    ns.SendQueue:Start(result.jobs, function(ok, summary)
        if onDone then onDone(ok, result, summary) end
    end, { stopOnFailure = opts.stopOnFailure })
    return result
end

--- Current role members excluding self (stable charKey order). Public for AutoRun.
---@param shipment table
---@return table charKeys
function ShipmentEvaluator:GetRoleMembers(shipment)
    local roleId = shipment and shipment.targetRoleId
    if not roleId or roleId == "" then
        return {}
    end
    local role = OneWoW.AltScope:GetRole(roleId)
    if not role then
        return {}
    end
    local members = {}
    for charKey in pairs(role.members or {}) do
        if not ns.AddressBook:IsSelfRecipient(charKey) then
            tinsert(members, charKey)
        end
    end
    sort(members)
    return members
end
