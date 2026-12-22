-- OneWoW/Core/FirstRunWizard.lua
-- First-login feature picker + a reusable "Manage Features" panel that the
-- Settings tab exposes. Two ways to turn features off/on:
--   * Apply (soft) - writes OneWoW's opt-out layer only; the addon stays
--     Blizzard-enabled (so the built-in list shows it with a "Load Addon"
--     button) while OneWoW skips loading it. Reload-free: a per-row Load Addon
--     button (or re-checking + Apply) loads it back this session.
--   * Apply & Reload (hard) - writes Blizzard's Enable/DisableAddOn flags and
--     reloads (the only way to truly evict a loaded addon, or to re-enable a
--     Blizzard-disabled one).
-- Shared/dependency datastores follow the consumer graph (and BringUp pulls).
-- Parent-required stores (Endgame and Catalog packs) still TOC-require their owning hub.

local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants.GUI

local L = ns.L

local C_AddOns = C_AddOns
local UnitName = UnitName

ns.FirstRun = ns.FirstRun or {}
local FirstRun = ns.FirstRun

-- Authoritative feature catalog. Each entry:
--   addonName      - the WoW addon folder / TOC name (what DisableAddOn sees)
--   labelKey       - localized display name key
--   summaryKey     - localized short description key
--   group          - "feature" | "standalone" | "utility" - grouping in the UI
--   datastores     - list of sibling data addons this feature needs loaded
-- Feature faces come from OneWoW:GetFeatureIcon(addonName) (Core/FeatureIcons.lua).
-- Datastores are "pulled in" if any checked feature needs them.
FirstRun.CATALOG = {
    -- Core features
    {
        addonName   = "OneWoW_AltTracker",
        labelKey    = "WIZARD_FEATURE_ALTTRACKER",
        summaryKey  = "WIZARD_FEATURE_ALTTRACKER_DESC",
        group       = "feature",
        datastores  = {},
    },
    {
        addonName   = "OneWoW_Catalog",
        labelKey    = "WIZARD_FEATURE_CATALOG",
        summaryKey  = "WIZARD_FEATURE_CATALOG_DESC",
        group       = "feature",
        datastores  = {
            "OneWoW_AltTracker_Storage",
        },
    },
    {
        addonName   = "OneWoW_Notes",
        labelKey    = "WIZARD_FEATURE_NOTES",
        summaryKey  = "WIZARD_FEATURE_NOTES_DESC",
        group       = "feature",
        datastores  = {},
        -- In-unit toggles use the same inheritance as load units, but no TOC.
        inUnitFeatures = {
            {
                id         = "waypins",
                labelKey   = "WIZARD_FEATURE_WAYPINS",
                summaryKey = "WIZARD_FEATURE_WAYPINS_DESC",
                iconKey    = "OneWoW_Notes_WayPins",
                refresh = function()
                    if OneWoW_Notes_API then
                        OneWoW_Notes_API.RefreshWayPinsEnabled()
                    end
                end,
            },
        },
    },
    {
        addonName   = "OneWoW_Trackers",
        labelKey    = "WIZARD_FEATURE_TRACKERS",
        summaryKey  = "WIZARD_FEATURE_TRACKERS_DESC",
        group       = "feature",
        datastores  = {},
    },
    {
        addonName   = "OneWoW_QoL",
        labelKey    = "WIZARD_FEATURE_QOL",
        summaryKey  = "WIZARD_FEATURE_QOL_DESC",
        group       = "feature",
        datastores  = {},
    },

    -- Standalone addons
    {
        addonName   = "OneWoW_Bags",
        labelKey    = "WIZARD_FEATURE_BAGS",
        summaryKey  = "WIZARD_FEATURE_BAGS_DESC",
        group       = "standalone",
        datastores  = {
            "OneWoW_AltTracker_Storage",
            "OneWoW_AltTracker_Character",
        },
    },
    {
        addonName   = "OneWoW_ShoppingList",
        labelKey    = "WIZARD_FEATURE_SHOPPINGLIST",
        summaryKey  = "WIZARD_FEATURE_SHOPPINGLIST_DESC",
        group       = "standalone",
        datastores  = {
            "OneWoW_AltTracker_Storage",
            "OneWoW_CatDB_TradeSkillDB",
        },
    },
    {
        addonName   = "OneWoW_DirectDeposit",
        labelKey    = "WIZARD_FEATURE_DIRECTDEPOSIT",
        summaryKey  = "WIZARD_FEATURE_DIRECTDEPOSIT_DESC",
        group       = "standalone",
        datastores  = {},
    },
    {
        addonName   = "OneWoW_Mail",
        labelKey    = "WIZARD_FEATURE_MAIL",
        summaryKey  = "WIZARD_FEATURE_MAIL_DESC",
        group       = "standalone",
        datastores  = {
            "OneWoW_AltTracker_Storage",
            "OneWoW_AltTracker_Character",
        },
    },

    -- Utilities
    {
        addonName   = "OneWoW_Utility_DevTool",
        labelKey    = "WIZARD_FEATURE_DEVTOOL",
        summaryKey  = "WIZARD_FEATURE_DEVTOOL_DESC",
        group       = "utility",
        datastores  = {},
    },
}

-- Per-data-module icons (numeric file IDs) so sub-rows mirror the parent's icon slot.
local STORE_ICONS = {
    OneWoW_CatDB_TradeSkillDB       = 136241,
    OneWoW_AltTracker_Accounting    = 413573,   -- achievement_guildperk_cashflow_rank2
    OneWoW_AltTracker_Auctions      = 413570,   -- achievement_guildperk_bartering
    OneWoW_AltTracker_Character     = 134148,   -- inv_misc_grouplooking
    OneWoW_AltTracker_Collections   = 1418621,  -- item_shop_giftbox01
    OneWoW_AltTracker_Endgame       = 255347,   -- achievement_dungeon_heroic_gloryoftheraider
    OneWoW_AltTracker_Professions   = 4624728,  -- inv_10_specialization_professionbook_engineering_color1
    OneWoW_AltTracker_Storage       = 1542852,  -- inv_misc_treasurechest03b
}

-- Sub-row copy and "What's affected?" modal keys (Catalog optional stores only).
local STORE_DESC_KEYS = {
    OneWoW_CatDB_TradeSkillDB      = "WIZARD_CAT_DATA_TRADESKILLS_DESC",
}

local function ForEachInUnitFeature(fn)
    for _, entry in ipairs(FirstRun.CATALOG) do
        local feats = entry.inUnitFeatures
        if feats then
            for _, feat in ipairs(feats) do
                fn(entry, feat)
            end
        end
    end
end

function FirstRun:GetInUnitFeatureSelections(target, inheritedOnly)
    local selections = {}
    ForEachInUnitFeature(function(_, feat)
        selections[feat.id] = not ns:ResolveFeatureOptOut(feat.iconKey, target, inheritedOnly)
    end)
    return selections
end

local STORE_AFFECTED_KEYS = {
    OneWoW_Catalog = {
        title = "WIZARD_AFFECTED_CATALOG_TITLE",
        body  = "WIZARD_AFFECTED_CATALOG_BODY",
    },
    OneWoW_CatDB_TradeSkillDB = {
        title = "WIZARD_AFFECTED_TRADESKILLS_TITLE",
        body  = "WIZARD_AFFECTED_TRADESKILLS_BODY",
    },
}

local TOPIC_LABEL_KEYS = {
    hubs = "CAT_MOD_TOPIC_HUBS",
    zone = "CAT_MOD_TOPIC_ZONE",
    zone_extra = "CAT_MOD_TOPIC_ZONE_EXTRA",
    npc = "CAT_MOD_TOPIC_NPC",
    quest = "CAT_MOD_TOPIC_QUEST",
    item = "CAT_MOD_TOPIC_ITEM",
    achievement = "CAT_MOD_TOPIC_ACHIEVEMENT",
    mappin = "CAT_MOD_TOPIC_MAPPIN",
}

local function StoreTitle(store)
    local title = ns.CatalogData:GetStoreTitle(store)
    if title and title ~= "" then
        return title
    end
    local labelKey = ns:GetStoreLabelKey(store)
    return labelKey and L[labelKey] or store
end

local function AddonNotes(addonName)
    if not addonName or not C_AddOns.DoesAddOnExist(addonName) then return nil end
    local _, _, notes = C_AddOns.GetAddOnInfo(addonName)
    if type(notes) ~= "string" or notes == "" then return nil end
    notes = notes:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    if notes == "" then return nil end
    return notes
end

local function Describe(localeKey, addonName)
    if localeKey then
        return L[localeKey]
    end
    return AddonNotes(addonName)
end

local function StoreDescKey(store)
    if STORE_DESC_KEYS[store] then
        return STORE_DESC_KEYS[store]
    end
    if store == "OneWoW_CatDB_Other" then
        return "WIZARD_CAT_DATA_OTHER_DESC"
    end
    if ns.CatalogData:IsEraAddon(store) then
        return "WIZARD_CAT_DATA_ERA_DESC"
    end
    return nil
end

local function TopicLabel(topic)
    if topic == "item" then
        return ITEMS
    end
    if topic == "achievement" then
        return ACHIEVEMENTS
    end
    local key = TOPIC_LABEL_KEYS[topic]
    return key and L[key] or topic
end

-- CATALOG.datastores may name a pack role or CatDB folder.
-- Resolve at consume time so ShoppingList always pulls TradeSkillDB.
local function ResolveCatalogDatastore(name)
    return ns:ResolveCatalogPack(name) or name
end

local PARENT_MODULE_LABEL_KEYS = {
    OneWoW_Catalog    = "MODULE_CATALOG",
    OneWoW_AltTracker = "MODULE_ALTTRACKER",
}

local PARENT_DATA_TOOLTIP_KEYS = {
    OneWoW_Catalog    = "WIZARD_DATA_TOOLTIP_CATALOG",
    OneWoW_AltTracker = "WIZARD_DATA_TOOLTIP_ALTTRACKER",
}

local function BuildDatastoreAddonList()
    local seen = {}
    local list = {}
    local function add(name)
        if name and not seen[name] then
            seen[name] = true
            list[#list + 1] = name
        end
    end
    for _, entry in ipairs(ns.ModuleManifest) do
        if entry.stores then
            for _, store in ipairs(entry.stores) do
                add(store)
            end
        end
    end
    for _, entry in ipairs(FirstRun.CATALOG) do
        for _, ds in ipairs(entry.datastores) do
            add(ds)
        end
    end
    return list
end

local DATASTORE_ADDONS = BuildDatastoreAddonList()

-- Loads a feature module and its manifest data stores now, so a reload-free enable
-- arms this session. ns:BringUp loads the whole set (OnAddonLoaded each) before
-- a single OnPlayerLogin pass and a mid-session entering-world catch-up, matching
-- the cold-start orchestrator's ordering.
local function LoadFeatureNow(addonName)
    ns:BringUp(addonName)
end

-- Consumer feature that forces a store on. Parent soft-opt-out only blocks
-- stores that still TOC-require their owner (StoreRequiresParent); other stores
-- can be consumer-pulled with the owning hub off. Uses staged checkbox
-- selections (not live IsFeatureWanted) for Apply preview.
local function GetStoreConsumerForced(storeAddon, selections)
    local owner = ns:GetManifestStoreOwner(storeAddon)
    if owner and ns:StoreRequiresParent(storeAddon) and not selections[owner.addon] then
        return nil
    end
    for _, entry in ipairs(FirstRun.CATALOG) do
        if selections[entry.addonName] then
            for _, ds in ipairs(entry.datastores) do
                if ResolveCatalogDatastore(ds) == storeAddon then
                    if owner and owner.addon ~= entry.addonName then
                        return entry.addonName
                    end
                end
            end
        end
    end
    return nil
end

-- Denominator pool: owned stores visible under a selected parent, independent
-- (non-parent-required) stores always, plus consumer pulls.
local function ComputeEligibleDatastorePool(selections)
    local pool = {}
    for _, entry in ipairs(ns.ModuleManifest) do
        if entry.stores then
            for _, store in ipairs(entry.stores) do
                if selections[entry.addon] or not ns:StoreRequiresParent(store) then
                    pool[store] = true
                end
            end
        end
    end
    for _, entry in ipairs(FirstRun.CATALOG) do
        if selections[entry.addonName] then
            for _, ds in ipairs(entry.datastores) do
                ds = ResolveCatalogDatastore(ds)
                local owner = ns:GetManifestStoreOwner(ds)
                if not owner
                    or selections[owner.addon]
                    or not ns:StoreRequiresParent(ds) then
                    pool[ds] = true
                end
            end
        end
    end
    return pool
end

-- Effective wanted set: consumer graph + optional storeSelections.
-- Parent-required stores (Endgame, Catalog packs) only count when the hub is on.
-- Other AltTracker stores follow storeSelections even with the hub off.
local function ComputeDatastoreState(selections, storeSelections)
    storeSelections = storeSelections or {}
    local wanted = {}
    for _, ds in ipairs(DATASTORE_ADDONS) do
        wanted[ds] = false
    end
    for _, entry in ipairs(FirstRun.CATALOG) do
        if selections[entry.addonName] then
            for _, ds in ipairs(entry.datastores) do
                ds = ResolveCatalogDatastore(ds)
                local owner = ns:GetManifestStoreOwner(ds)
                if not owner
                    or selections[owner.addon]
                    or not ns:StoreRequiresParent(ds) then
                    wanted[ds] = true
                end
            end
        end
    end
    for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
        if manifest.storePolicy == "optional" then
            for _, store in ipairs(manifest.stores) do
                if storeSelections[store] then
                    if not ns:StoreRequiresParent(store) or selections[manifest.addon] then
                        wanted[store] = true
                    end
                end
            end
        elseif manifest.storePolicy == "bundled" and selections[manifest.addon] then
            for _, store in ipairs(manifest.stores) do
                wanted[store] = true
            end
        end
    end
    return wanted
end

-- Resolve consumer pulls at read time. A role can enable a consumer without
-- owning the store, and disabling that consumer must restore the store choice.
---@param name string
---@param target boolean|string
---@return boolean
function FirstRun:IsRequiredStore(name, target)
    local owner = ns:GetManifestStoreOwner(name)
    if not owner then return false end
    if ns:StoreRequiresParent(name) and ns:ResolveFeatureOptOut(owner.addon, target) then return false end
    for _, entry in ipairs(self.CATALOG) do
        for _, ds in ipairs(entry.datastores) do
            if ResolveCatalogDatastore(ds) == name and not ns:ResolveFeatureOptOut(entry.addonName, target) then
                if target == true then
                    if ns:IsAddonEnabled(entry.addonName, true) then return true end
                elseif ns:IsFeatureWantedForCharKey(entry.addonName, target) then
                    return true
                end
            end
        end
    end
    return false
end

local function IsLiveTarget(target)
    return type(target) == "boolean"
end

-- Offline rows express intent, not the current session's Blizzard load flags.
local function Selected(name, target, inheritedOnly)
    if IsLiveTarget(target) and not ns:IsAddonEnabled(name, target) then return false end
    return not ns:ResolveFeatureOptOut(name, target, inheritedOnly)
end

function FirstRun:GetCurrentSelections(target, inheritedOnly)
    local selections = {}
    for _, entry in ipairs(FirstRun.CATALOG) do
        selections[entry.addonName] = Selected(entry.addonName, target, inheritedOnly)
    end
    return selections
end

function FirstRun:GetCurrentStoreSelections(target, inheritedOnly)
    local selections = {}
    for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
        if manifest.storePolicy == "optional" then
            for _, store in ipairs(manifest.stores) do
                if ns:IsHiddenStore(store) then
                    selections[store] = true
                else
                    selections[store] = Selected(store, target, inheritedOnly)
                end
            end
        end
    end
    return selections
end

-- Save explicit edits only. Effective dependencies are calculated after
-- inheritance; saving a whole resolved snapshot would freeze unrelated rows.
function FirstRun:Apply(selections, target, hard, storeSelections, original, originalStores)
    local live = IsLiveTarget(target)
    local function Save(name, want, baseline)
        if baseline and baseline[name] == want then return end
        -- An account-wide hard disable would prevent every character and
        -- role from opting back in through OneWoW.
        if hard and live and (target or want) and C_AddOns.DoesAddOnExist(name) then
            ns:SetAddonEnabled(name, want, target)
        end
        ns:SetFeatureOptOut(name, not want, target)
    end
    for name, want in pairs(selections) do Save(name, want, original) end
    for name, want in pairs(storeSelections) do
        if not ns:IsHiddenStore(name) then Save(name, want, originalStores) end
    end
    if not live then return end
    if hard then
        local reloadDialog = OneWoW_GUI:CreateConfirmDialog({
            title = L["WIZARD_APPLY_RELOAD"],
            message = L["WIZARD_RELOAD_TEXT"],
            buttons = {
                { text = L["WIZARD_RELOAD_NOW"], onClick = function()
                    OneWoW_GUI:ReloadUI()
                end },
                { text = LATER, onClick = function(d) d:Hide() end },
            },
        })
        reloadDialog.frame:Show()
        return true
    end

    local datastoreState = ComputeDatastoreState(selections, storeSelections)
    for _, entry in ipairs(FirstRun.CATALOG) do
        local name = entry.addonName
        if selections[name] and ns:IsFeatureWanted(name, true)
            and not C_AddOns.IsAddOnLoaded(name) then
            LoadFeatureNow(name)
        end
    end
    -- Wanted consumer-pulled stores when the feature was already loaded (BringUp
    -- skipped): EnsureLoaded each datastore that Apply just opted in.
    -- Catalog lazyStores stay unloaded until a tab / quest event / Item Search
    -- source asks; ShoppingList still BringUp-pulls the resolved tradeskills pack.
    for _, ds in ipairs(DATASTORE_ADDONS) do
        if datastoreState[ds] and not C_AddOns.IsAddOnLoaded(ds) and not ns:IsLazyStore(ds) and ns:IsFeatureWanted(ds, true) then
            ns:EnsureLoaded(ds)
        end
    end
    return false
end

--- Soft-opt-out CATALOG utility addons on a fresh account (DevTools today).
--- Account-wide; leaves the Blizzard enable flag alone so Manage Features can
--- LoadAddOn later this session. Not a MergeMissing default: account "wanted"
--- is stored as absence of the key.
function FirstRun:SeedUtilityOptOuts()
    for _, entry in ipairs(FirstRun.CATALOG) do
        if entry.group == "utility" then
            ns:SetFeatureOptOut(entry.addonName, true, false)
        end
    end
end

-- Apply a "recommended set": every feature except utility entries. Account-wide,
-- soft (reload-free).
function FirstRun:ApplyRecommended()
    local sel = {}
    for _, entry in ipairs(FirstRun.CATALOG) do
        sel[entry.addonName] = (entry.group ~= "utility")
    end
    local storeSel = {}
    for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
        if manifest.storePolicy == "optional" then
            for _, store in ipairs(manifest.stores) do
                storeSel[store] = sel[manifest.addon] and true or false
            end
        end
    end
    self:Apply(sel, false, false, storeSel)
end

function FirstRun:ShowStoreAffectedDialog(storeAddon)
    local keys = STORE_AFFECTED_KEYS[storeAddon]
    if not keys then return end

    local function ReflowAffected(dialog)
        if not dialog or not dialog.body then return end
        local shown = dialog.body:GetText()
        if shown then dialog.body:SetText(shown) end
        dialog.scrollContent:SetHeight(math.max(40, (dialog.body:GetStringHeight() or 0) + 24))
    end

    local result
    result = OneWoW_GUI:GetOrCreateDialog({
        name            = "OneWoW_StoreAffectedDialog",
        width           = 480,
        height          = 360,
        showScrollFrame = true,
        buttons         = {
            { text = CLOSE, onClick = function(frame) frame:Hide() end },
        },
        relayout = function()
            ReflowAffected(result)
        end,
    }, function(built)
        local body = OneWoW_GUI:CreateFS(built.scrollContent, 12)
        body:SetPoint("TOPLEFT", built.scrollContent, "TOPLEFT", 12, -12)
        body:SetPoint("TOPRIGHT", built.scrollContent, "TOPRIGHT", -12, -12)
        body:SetJustifyH("LEFT")
        body:SetWordWrap(true)
        built.body = body
    end)

    result.titleBar:SetTitle(L[keys.title])
    result.body:SetText(L[keys.body])
    ReflowAffected(result)

    result.frame:Show()
    result.frame:Raise()
end

-- Build the Manage Features panel into `parent`. The Settings tab passes the
-- hub page, so that path starts a settings scroll. The first-run wizard passes
-- the dialog scroll (`opts.inDialog`) and does not wrap the dialog in a settings page.
function FirstRun:BuildPanel(parent, opts)
    local content = parent
    if not (opts and opts.inDialog) then
        local _
        _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_ManageFeaturesScroll")
    end
    local pageGap = OneWoW_GUI:SettingsPageGap()
    content:SetHeight(1)

    -- Scope of every read/write in this panel. First-run defaults to account-wide
    -- (initial setup intent); the Settings sub-tab defaults to the current
    -- character (mirrors Blizzard's addon list). Owned here, read by Apply.
    local target = not (opts and opts.defaultScope == "all")
    local currentKey = OneWoW_GUI:BuildCharKey()
    local resetPending = false
    local function RoleMissing()
        return type(target) == "table" and ns.AltScope:GetRole(target.id) ~= target
    end
    local function Customized(scope)
        local map = scope and ns:GetFeatureOverrides(scope)
        return map and next(map) ~= nil
    end
    local function ScopeText(scope)
        if not scope then return L["MANAGE_SCOPE_ALL"] end
        if scope == true then return format(L["MANAGE_CURRENT"], UnitName("player")) end
        if type(scope) == "table" then return format(L["MANAGE_ROLE_PREFIX"], scope.name) end
        return scope
    end

    local selections = FirstRun:GetCurrentSelections(target)
    local storeSelections = FirstRun:GetCurrentStoreSelections(target)
    for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
        if manifest.storePolicy == "optional" then
            for _, store in ipairs(manifest.stores) do
                if storeSelections[store] == nil then
                    storeSelections[store] = false
                end
            end
        end
    end
    local originalSelections = {}
    for _, entry in ipairs(FirstRun.CATALOG) do
        originalSelections[entry.addonName] = selections[entry.addonName] and true or false
    end
    local originalStoreSelections = {}
    for store, wanted in pairs(storeSelections) do
        originalStoreSelections[store] = wanted and true or false
    end
    for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
        if manifest.storePolicy == "optional" then
            for _, store in ipairs(manifest.stores) do
                if originalStoreSelections[store] == nil then
                    originalStoreSelections[store] = storeSelections[store] and true or false
                end
            end
        end
    end

    local featureSelections = FirstRun:GetInUnitFeatureSelections(target)
    local originalFeatureSelections = {}
    ForEachInUnitFeature(function(_, feat)
        originalFeatureSelections[feat.id] = featureSelections[feat.id] and true or false
    end)

    local cards = {}
    local storeCards = {}
    local storeMeta = {}
    local featureCards = {}
    local featureMeta = {}
    local topicSelections = {}
    local originalTopics = {}
    local topicRows = {}

    for _, era in ipairs(ns.CatalogData:GetEras()) do
        topicSelections[era.addon] = {}
        originalTopics[era.addon] = {}
        for _, topic in ipairs(ns.CatalogData:GetTopics()) do
            local on = ns.CatalogData:IsTopicEnabled(era.addon, topic, target)
            topicSelections[era.addon][topic] = on
            originalTopics[era.addon][topic] = on
        end
    end

    local function CommitDetails()
        ForEachInUnitFeature(function(_, feat)
            local on = featureSelections[feat.id]
            if on ~= originalFeatureSelections[feat.id] then
                if not target and feat.id == "waypins" then ns.db.global.featureOptOut.wayPinsConfigured = true end
                ns:SetFeatureOptOut(feat.iconKey, not on, target)
            end
        end)
        for addon, topics in pairs(topicSelections) do
            for topic, on in pairs(topics) do
                if originalTopics[addon][topic] ~= on then
                    ns.CatalogData:SetTopicEnabled(addon, topic, on, target)
                end
            end
        end
    end

    local function TopicsChanged()
        for addon, topics in pairs(topicSelections) do
            local orig = originalTopics[addon]
            if orig then
                for topic, on in pairs(topics) do
                    if (on and true or false) ~= (orig[topic] and true or false) then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function CountSelected()
        local count = 0
        for _, entry in ipairs(FirstRun.CATALOG) do
            if selections[entry.addonName] then
                count = count + 1
            end
        end
        return count
    end

    local function CountWantedDatastores()
        local effective = ComputeDatastoreState(selections, storeSelections)
        local pool = ComputeEligibleDatastorePool(selections)
        local enabled, total = 0, 0
        for store in pairs(pool) do
            if not ns:IsHiddenStore(store) then
                total = total + 1
                if effective[store] then
                    enabled = enabled + 1
                end
            end
        end
        return enabled, total
    end

    local function HasChanges()
        if resetPending then return true end
        for _, entry in ipairs(FirstRun.CATALOG) do
            local addonName = entry.addonName
            if (selections[addonName] and true or false) ~= originalSelections[addonName] then
                return true
            end
        end
        for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
            if manifest.storePolicy == "optional" then
                for _, store in ipairs(manifest.stores) do
                    if not ns:IsHiddenStore(store) then
                        local cur = storeSelections[store] and true or false
                        local orig = originalStoreSelections[store] and true or false
                        if cur ~= orig then
                            return true
                        end
                    end
                end
            end
        end
        local featureChanged = false
        ForEachInUnitFeature(function(_, feat)
            local cur = featureSelections[feat.id] and true or false
            local orig = originalFeatureSelections[feat.id] and true or false
            if cur ~= orig then
                featureChanged = true
            end
        end)
        if featureChanged then
            return true
        end
        return TopicsChanged()
    end

    local hero = OneWoW_GUI:CreateHeroPanel(content, {
        title = L["WIZARD_HERO_TITLE"],
        subtitle = L["WIZARD_HERO_SUBTITLE"],
        description = L["WIZARD_HERO_DESC"],
        calloutText = L["WIZARD_HERO_CALLOUT"],
        onCalloutClick = function()
            FirstRun:ShowWizard()
        end,
        iconTexture = OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme")),
        yOffset = 0,
        insetX = 0,
    })

    local summary = OneWoW_GUI:CreateSummaryStrip(content, {
        yOffset = hero.bottomY - 8,
        shadow = true,
        items = {
            { label = L["WIZARD_SUMMARY_SELECTED"] },
            { label = L["WIZARD_SUMMARY_DATA"] },
            { label = L["WIZARD_SUMMARY_RELOAD"] },
        },
    })

    local actionBar = OneWoW_GUI:CreateActionBar(content, {
        yOffset  = summary.bottomY - 8,
        insetX   = 12,
        gap      = OneWoW_GUI:GetSpacing("MD"),
        rowHeight = C.ACTION_BAR_HEIGHT,
    })

    local ApplyPreset
    local presetItems = {
        { text = RECOMMENDED, value = "recommended" },
        { text = L["WIZARD_PRESET_MINIMAL"],     value = "minimal" },
        { text = L["WIZARD_PRESET_MANUAL"],      value = "manual", isActive = true },
    }
    local presetGap = OneWoW_GUI:GetSpacing("XS")
    local presetHeight = 26
    local presetButtons = {}

    local maxBtnWidth = 0
    for i, item in ipairs(presetItems) do
        local itemValue = item.value
        local btn = OneWoW_GUI:CreateFitTextButton(actionBar.left, {
            text = item.text,
            height = presetHeight,
            minWidth = 80,
            toggleable = true,
            onClick = function()
                presetButtons.SetActiveByValue(itemValue)
                if itemValue ~= "manual" then
                    ApplyPreset(itemValue)
                end
            end,
        })
        btn.itemValue = itemValue
        btn:SetActive(item.isActive or false)
        local w = btn:GetWidth() or 0
        if w > maxBtnWidth then maxBtnWidth = w end
        presetButtons[i] = btn
    end

    local prevBtn
    for _, btn in ipairs(presetButtons) do
        btn:SetWidth(maxBtnWidth)
        if prevBtn then
            btn:SetPoint("LEFT", prevBtn, "RIGHT", presetGap, 0)
        else
            btn:SetPoint("TOPLEFT", actionBar.left, "TOPLEFT", 0, 0)
        end
        prevBtn = btn
    end
    local clusterWidth = (#presetButtons * maxBtnWidth) + ((#presetButtons - 1) * presetGap)

    function presetButtons.SetActiveByValue(value)
        for _, btn in ipairs(presetButtons) do
            btn:SetActive(btn.itemValue == value)
        end
    end

    actionBar.left:SetWidth(clusterWidth)
    actionBar.left:SetHeight(presetHeight)

    -- Two commit buttons: soft "Apply" (reload-free; writes only OneWoW's opt-out)
    -- and hard "Apply & Reload" (writes Blizzard flags + reload). Soft Apply greys
    -- out when the only way to satisfy the edit is a reload (re-enabling a
    -- Blizzard-disabled unit), which the soft path cannot do.
    local btnGap = OneWoW_GUI:GetSpacing("XS")
    local CommitSoftApply, CommitHardApply

    local hardApplyBtn = OneWoW_GUI:CreateFitTextButton(actionBar.right, {
        text = L["WIZARD_APPLY_RELOAD"],
        height = 26,
        minWidth = 130,
        onClick = function() CommitHardApply() end,
    })
    hardApplyBtn:SetPoint("TOPRIGHT", actionBar.right, "TOPRIGHT", 0, 0)
    hardApplyBtn._enabled = false
    hardApplyBtn._hasChanges = false
    hardApplyBtn:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_TOP")
        local key
        if myself._enabled then
            key = "WIZARD_APPLY_RELOAD_TOOLTIP"
        elseif myself._hasChanges then
            key = "WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"
        else
            key = "WIZARD_APPLY_NO_CHANGES_TOOLTIP"
        end
        GameTooltip:SetText(L[key], nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    hardApplyBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

    local softApplyBtn = OneWoW_GUI:CreateFitTextButton(actionBar.right, {
        text = APPLY,
        height = 26,
        minWidth = 80,
        onClick = function() CommitSoftApply() end,
    })
    softApplyBtn:SetPoint("TOPRIGHT", hardApplyBtn, "TOPLEFT", -btnGap, 0)
    softApplyBtn._enabled = false
    softApplyBtn._blocked = false
    softApplyBtn:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_TOP")
        local key
        if not myself._enabled and not myself._blocked then
            key = "WIZARD_APPLY_NO_CHANGES_TOOLTIP"
        elseif not myself._enabled then
            key = "WIZARD_APPLY_BLOCKED_TOOLTIP"
        elseif not IsLiveTarget(target) then
            key = type(target) == "table" and "MANAGE_ROLE_HINT" or "MANAGE_OFFLINE_HINT"
        else
            key = "WIZARD_APPLY_TOOLTIP"
        end
        GameTooltip:SetText(L[key], nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    softApplyBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

    local function SetHardApplyEnabled(enabled)
        hardApplyBtn._enabled = enabled and true or false
        hardApplyBtn:SetAlpha(enabled and 1 or 0.4)
    end

    -- Greys/un-greys the soft Apply button and gates its click.
    local function SetSoftApplyEnabled(enabled, blocked)
        softApplyBtn._enabled = enabled and true or false
        softApplyBtn._blocked = blocked and true or false
        softApplyBtn:SetAlpha(enabled and 1 or 0.4)
    end

    actionBar.right:SetWidth(hardApplyBtn:GetWidth() + btnGap + softApplyBtn:GetWidth())
    actionBar:Refresh()

    -- One row: "Do not show again" on the left, the scope selector on the right
    -- (across from the checkbox). The scope menu is attached later (after the
    -- refresh helpers it drives are defined).
    local initialDontShow = ns.db.global.wizardShown ~= false
    ns.db.global.wizardShown = initialDontShow
    local dontShowRow = CreateFrame("Frame", nil, content)
    local dontShowCB = OneWoW_GUI:CreateCheckbox(dontShowRow, {
        label   = L["WIZARD_DONT_SHOW_AGAIN"],
        checked = initialDontShow,
        onClick = function(myself)
            ns.db.global.wizardShown = myself:GetChecked() and true or false
        end,
    })
    dontShowCB:SetPoint("LEFT", dontShowRow, "LEFT", 0, 0)

    local scopeDD, scopeDDText = OneWoW_GUI:CreateDropdown(dontShowRow, {
        width = 232,
        height = 28,
        text = ScopeText(target),
    })
    scopeDD:SetPoint("RIGHT", dontShowRow, "RIGHT", 0, 0)

    local scopeLabel = OneWoW_GUI:CreateFS(dontShowRow, 12)
    scopeLabel:SetText(L["MANAGE_SCOPE_LABEL"])
    OneWoW_GUI:BindThemeColor(scopeLabel, "text", "TEXT_SECONDARY")
    scopeLabel:SetPoint("RIGHT", scopeDD, "LEFT", -8, 0)
    local StageReset
    local resetBtn = OneWoW_GUI:CreateFitTextButton(dontShowRow, {
        text = L["MANAGE_INHERIT"],
        height = 26,
        onClick = function() StageReset() end,
    })
    resetBtn:SetPoint("BOTTOMRIGHT", dontShowRow, "BOTTOMRIGHT")
    local scopeHint = OneWoW_GUI:CreateFS(dontShowRow, 12)
    scopeHint:SetJustifyH("LEFT")
    scopeHint:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(scopeHint, "text", "TEXT_SECONDARY")
    function dontShowRow:_relayout()
        local gap = OneWoW_GUI:GetSpacing("SM")
        local w = self:GetWidth()
        local h = math.max(dontShowCB:GetMeasuredHeight() or 28, scopeDD:GetHeight())
        local stacked = w < scopeDD:GetWidth() + scopeLabel:GetStringWidth() + dontShowCB:GetMeasuredWidth() + 3 * gap
        dontShowCB:ClearAllPoints()
        dontShowCB:SetPoint("TOPLEFT", self)
        scopeDD:ClearAllPoints()
        scopeDD:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, stacked and -h - gap or 0)
        if stacked then h = h * 2 + gap end
        scopeHint:ClearAllPoints()
        scopeHint:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -h - gap)
        scopeHint:SetWidth(math.max(80, w - (resetBtn:IsShown() and resetBtn:GetWidth() + gap or 0)))
        self:SetHeight(h + gap + math.max(26, scopeHint:GetStringHeight()))
    end
    function dontShowRow:GetMeasuredHeight()
        self:_relayout()
        return self:GetHeight() or 28
    end

    local listContainer = OneWoW_GUI:CreateLayoutFrame(content, {})
    listContainer:SetHeight(1)

    local groupLabels = {
        feature = L["WIZARD_GROUP_FEATURES"],
        standalone = L["HOME_STANDALONE_ADDONS"],
        utility = L["HOME_UTILITIES"],
    }
    local groupOrder  = { "feature", "standalone", "utility" }

    -- Forward-declared; closures below capture these.
    local RefreshRow, RefreshAllRows, RefreshStoreRow, RefreshStoreRowsForParent, RefreshAllStoreRows, RefreshTopicRow, RefreshAllTopicRows, RefreshFeatureRow, RefreshFeatureRowsForParent, RefreshAllFeatureRows, RefreshActions
    local listStack

    local function GetCatalogLabel(addonName)
        for _, entry in ipairs(FirstRun.CATALOG) do
            if entry.addonName == addonName then
                return L[entry.labelKey]
            end
        end
        return addonName
    end

    local function BuildDataSummaryTooltip()
        local effective = ComputeDatastoreState(selections, storeSelections)
        local pool = ComputeEligibleDatastorePool(selections)
        local lines = {}
        for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
            local tooltipKey = PARENT_DATA_TOOLTIP_KEYS[manifest.addon]
            if tooltipKey then
                local enabled, total = 0, 0
                for _, store in ipairs(manifest.stores) do
                    if pool[store] then
                        total = total + 1
                        if effective[store] then
                            enabled = enabled + 1
                        end
                    end
                end
                if total > 0 then
                    local parentLabel = L[PARENT_MODULE_LABEL_KEYS[manifest.addon]]
                    lines[#lines + 1] = format("%s: %s", parentLabel, format(L[tooltipKey], enabled, total))
                end
            end
        end
        local alsoRequired = {}
        for _, ds in ipairs(DATASTORE_ADDONS) do
            if effective[ds] and not pool[ds] then
                local consumer = GetStoreConsumerForced(ds, selections)
                if consumer then
                    local storeLabel = L[ns:GetStoreLabelKey(ds)]
                    alsoRequired[#alsoRequired + 1] = format("%s (%s)", storeLabel, GetCatalogLabel(consumer))
                end
            end
        end
        if #alsoRequired > 0 then
            lines[#lines + 1] = format(L["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"], table.concat(alsoRequired, ", "))
        end
        return table.concat(lines, "\n")
    end

    local function RefreshSummary()
        local enabled, total = CountWantedDatastores()
        summary:SetItemValue(1, format(L["WIZARD_SUMMARY_SELECTED_FORMAT"], CountSelected(), #FirstRun.CATALOG))
        summary:SetItemValue(2, format(L["WIZARD_SUMMARY_DATA_FORMAT"], enabled, total))
        summary:SetItemValue(3, HasChanges() and L["WIZARD_SUMMARY_PENDING"] or READY)
    end

    local dataSummaryBox = summary.itemBoxes[2]
    dataSummaryBox:EnableMouse(true)
    local function ShowDataSummaryTip(box)
        GameTooltip:SetOwner(box, "ANCHOR_BOTTOM")
        GameTooltip:SetText(BuildDataSummaryTooltip(), nil, nil, nil, nil, true)
        GameTooltip:Show()
    end
    local function HideDataSummaryTip()
        GameTooltip:Hide()
    end
    if dataSummaryBox:GetScript("OnEnter") then
        dataSummaryBox:HookScript("OnEnter", ShowDataSummaryTip)
        dataSummaryBox:HookScript("OnLeave", HideDataSummaryTip)
    else
        dataSummaryBox:SetScript("OnEnter", ShowDataSummaryTip)
        dataSummaryBox:SetScript("OnLeave", HideDataSummaryTip)
    end

    ApplyPreset = function(preset)
        for _, entry in ipairs(FirstRun.CATALOG) do
            local want = false
            if not C_AddOns.DoesAddOnExist(entry.addonName) then
                want = false
            elseif preset == "recommended" then
                want = (entry.group ~= "utility")
            elseif preset == "minimal" then
                want = false
            else
                want = selections[entry.addonName] and true or false
            end
            selections[entry.addonName] = want
            if cards[entry.addonName] then
                cards[entry.addonName]:SetChecked(want, true)
            end
        end
        for _, manifest in ipairs(ns:GetManifestParentsWithStores()) do
            if manifest.storePolicy == "optional" then
                for _, store in ipairs(manifest.stores) do
                    if not C_AddOns.DoesAddOnExist(store) then
                        storeSelections[store] = false
                    elseif preset == "recommended" then
                        storeSelections[store] = selections[manifest.addon] and true or false
                    elseif preset == "minimal" then
                        storeSelections[store] = false
                    end
                end
            end
        end
        ForEachInUnitFeature(function(entry, feat)
            if preset == "recommended" then
                featureSelections[feat.id] = selections[entry.addonName] and true or false
            elseif preset == "minimal" then
                featureSelections[feat.id] = false
            end
        end)
        for addon, topics in pairs(topicSelections) do
            for topic in pairs(topics) do
                if preset == "recommended" then
                    topicSelections[addon][topic] = ns.CatalogData:GetDefaultTopicEnabled(addon, topic)
                elseif preset == "minimal" then
                    topicSelections[addon][topic] = false
                end
            end
        end
        RefreshSummary()
        RefreshAllRows()
        RefreshAllStoreRows()
        RefreshAllTopicRows()
        RefreshAllFeatureRows()
        RefreshActions()
    end

    local listItems = {}
    local subRowTightAfter = {}
    local parentToSubs = {}
    local extraGapForHeader = OneWoW_GUI:GetSpacing("MD")
    local headerIndices = {}

    local function MakeGroupTitle(text)
        local holder = CreateFrame("Frame", nil, listContainer)
        local fs = OneWoW_GUI:CreateFS(holder, 16)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        fs:SetText(text)
        OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
        fs:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
        fs:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
        function holder:_relayout()
            local w = holder:GetWidth() or 0
            if w < 40 then w = 200 end
            fs:SetWidth(w)
            local shown = fs:GetText()
            if shown then fs:SetText(shown) end
            local h = fs:GetStringHeight() or 16
            if h < 16 then h = 16 end
            holder:SetHeight(h)
        end
        function holder:GetMeasuredHeight()
            self:_relayout()
            return self:GetHeight() or 16
        end
        return holder
    end

    for _, group in ipairs(groupOrder) do
        local groupHeader = MakeGroupTitle(groupLabels[group])
        tinsert(listItems, groupHeader)
        headerIndices[#listItems] = true
        local pairGrid = nil
        local featurePlaced = false
        local function FlushPair()
            if pairGrid and #pairGrid._chips > 0 then
                tinsert(listItems, pairGrid)
                pairGrid = nil
            end
        end

        for _, entry in ipairs(FirstRun.CATALOG) do
            if entry.group == group then
                local addon = entry.addonName
                local iconInfo = ns:GetFeatureIcon(addon) or {}
                local affectedKeys = STORE_AFFECTED_KEYS[addon]
                local childGrid = nil
                local function AddChip(chip)
                    if not childGrid then
                        childGrid = OneWoW_GUI:CreateCardGrid(listContainer)
                    end
                    childGrid:Add(chip)
                end

                local card = OneWoW_GUI:CreateSelectableCard(listContainer, {
                    title = L[entry.labelKey],
                    summary = L[entry.summaryKey],
                    tooltipTitle = L[entry.labelKey],
                    tooltipText = Describe(entry.summaryKey, addon),
                    iconTexture = iconInfo.texture,
                    iconAtlas = iconInfo.atlas,
                    iconTexCoords = iconInfo.texCoords,
                    iconPlate = false,
                    iconSize = 36,
                    height = OneWoW_GUI:StandardListRowHeight(2),
                    checked = selections[addon],
                    affectedText = affectedKeys and L["WIZARD_WHATS_AFFECTED"] or nil,
                    onAffectedClick = affectedKeys and function()
                        FirstRun:ShowStoreAffectedDialog(addon)
                    end or nil,
                    onToggle = function(_, checked)
                        if not C_AddOns.DoesAddOnExist(addon) then
                            card:SetChecked(false, true)
                            selections[addon] = false
                            ns:ShowFeatureGetDialog(addon)
                            return
                        end
                        selections[addon] = checked and true or false
                        -- Parent requirements mute children without turning
                        -- inherited store choices into character overrides.
                        presetButtons.SetActiveByValue("manual")
                        RefreshRow(addon)
                        RefreshAllStoreRows()
                        RefreshFeatureRowsForParent(addon)
                        RefreshActions()
                        RefreshSummary()
                    end,
                })
                card:ClearAllPoints()

                -- Blizzard-style per-row "Load Addon" button. Shown only when the
                -- card is checked + Blizzard-enabled + not yet loaded (RefreshRow).
                -- Clicking loads it reload-free and commits the opt-in for scope.
                local loadBtn = OneWoW_GUI:CreateFitTextButton(card, {
                    text = L["WIZARD_LOAD_ADDON"],
                    height = 20,
                    minWidth = 60,
                    paddingX = 14,
                    onClick = function()
                    if not IsLiveTarget(target) or resetPending then return end
                    ns:SetFeatureOptOut(addon, false, target)
                    -- Clear soft opt-out on owned stores and CATALOG consumer pulls
                    -- so BringUp's EnsureLoaded can load them.
                    local effective = ComputeDatastoreState(selections, storeSelections)
                    local manifest = ns:GetManifestByAddon(addon)
                    if manifest and manifest.stores then
                        for _, store in ipairs(manifest.stores) do
                            if effective[store] then
                                ns:SetFeatureOptOut(store, false, target)
                                originalStoreSelections[store] = storeSelections[store] and true or false
                            end
                        end
                    end
                    for _, catalogEntry in ipairs(FirstRun.CATALOG) do
                        if catalogEntry.addonName == addon then
                            for _, ds in ipairs(catalogEntry.datastores) do
                                ds = ResolveCatalogDatastore(ds)
                                if effective[ds] then
                                    ns:SetFeatureOptOut(ds, false, target)
                                end
                            end
                            break
                        end
                    end
                    LoadFeatureNow(addon)
                    originalSelections[addon] = true
                    RefreshRow(addon)
                    RefreshStoreRowsForParent(addon)
                    RefreshAllStoreRows()
                    RefreshFeatureRowsForParent(addon)
                    RefreshActions()
                    RefreshSummary()
                    end,
                })
                loadBtn:SetPoint("RIGHT", card.checkbox, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
                if card.affectedBtn then
                    card.affectedBtn:ClearAllPoints()
                    card.affectedBtn:SetPoint("RIGHT", loadBtn, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
                end
                loadBtn:Hide()
                loadBtn.tooltipText = L["WIZARD_LOAD_ADDON_TOOLTIP"]
                loadBtn:HookScript("OnEnter", function(myself)
                    GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                    GameTooltip:SetText(myself.tooltipText, nil, nil, nil, nil, true)
                    GameTooltip:Show()
                end)
                loadBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
                card.loadBtn = loadBtn

                cards[addon] = card
                if not C_AddOns.DoesAddOnExist(addon) then
                    card:SetChecked(false, true)
                    card:SetMuted(true)
                    card:SetBadgeText(L["HOME_NOT_INSTALLED"])
                    selections[addon] = false
                end

                local manifest = ns:GetManifestByAddon(addon)
                if manifest and manifest.stores then
                    local visibleStores = {}
                    for _, store in ipairs(manifest.stores) do
                        if not C_AddOns.DoesAddOnExist(store) then
                            visibleStores[#visibleStores + 1] = store
                        elseif not ns:IsHiddenStore(store) then
                            visibleStores[#visibleStores + 1] = store
                        end
                    end
                    for si, store in ipairs(visibleStores) do
                        local title = StoreTitle(store)
                        local isOptional = manifest.storePolicy == "optional"

                        local sub = OneWoW_GUI:CreateSelectableSubCard(listContainer, {
                            title = title,
                            compact = true,
                            indent = 0,
                            tooltipTitle = title,
                            tooltipText = Describe(StoreDescKey(store), store),
                            iconTexture = STORE_ICONS[store] or 5341597,
                            checked = storeSelections[store] and true or false,
                            interactive = isOptional,
                            onToggle = function(_, checked)
                                if not C_AddOns.DoesAddOnExist(store) then
                                    sub:SetChecked(false, true)
                                    storeSelections[store] = false
                                    ns:ShowFeatureGetDialog(store)
                                    return
                                end
                                if not isOptional then
                                    RefreshStoreRow(store)
                                    return
                                end
                                storeSelections[store] = checked and true or false
                                if checked and not selections[addon] and ns:StoreRequiresParent(store) then
                                    selections[addon] = true
                                    if cards[addon] then
                                        cards[addon]:SetChecked(true, true)
                                    end
                                    RefreshStoreRowsForParent(addon)
                                end
                                presetButtons.SetActiveByValue("manual")
                                RefreshStoreRow(store)
                                RefreshTopicRow(store)
                                RefreshRow(addon)
                                RefreshActions()
                                RefreshSummary()
                            end,
                        })
                        sub:ClearAllPoints()
                        storeCards[store] = sub
                        storeMeta[store] = { parent = addon, optional = isOptional }
                        AddChip(sub)

                        if ns.CatalogData:IsEraAddon(store) then
                            local era = store
                            local topicBody = CreateFrame("Frame", nil, sub)
                            topicBody:Hide()
                            local topicEntry = {
                                card = sub,
                                body = topicBody,
                                byTopic = {},
                                open = false,
                            }
                            local topics = ns.CatalogData:GetTopics()
                            for ti = 1, #topics do
                                local topic = topics[ti]
                                local cb = OneWoW_GUI:CreateCheckbox(topicBody, {
                                    label = TopicLabel(topic),
                                    checked = topicSelections[era] and topicSelections[era][topic],
                                    onClick = function(myself)
                                        local on = myself:GetChecked() and true or false
                                        topicSelections[era] = topicSelections[era] or {}
                                        topicSelections[era][topic] = on
                                        if on and not storeSelections[era] then
                                            storeSelections[era] = true
                                            if storeCards[era] then
                                                storeCards[era]:SetChecked(true, true)
                                            end
                                            RefreshStoreRow(era)
                                            RefreshRow(addon)
                                        end
                                        presetButtons.SetActiveByValue("manual")
                                        RefreshActions()
                                        RefreshSummary()
                                    end,
                                })
                                topicEntry.byTopic[topic] = cb
                            end
                            local function LayoutTopicBody(width)
                                local gap = OneWoW_GUI:GetSpacing("XS")
                                local y = 0
                                local order = ns.CatalogData:GetTopics()
                                for i = 1, #order do
                                    local box = topicEntry.byTopic[order[i]]
                                    local textW = math.max(20, width - (box:GetWidth() or 24) - (box._labelGap or 4))
                                    box.label:SetWidth(textW)
                                    box.label:SetWordWrap(true)
                                    box:SetHitRectInsets(0, -(box._labelGap + textW), 0, 0)
                                    local h = box:GetMeasuredHeight() or 24
                                    box:ClearAllPoints()
                                    box:SetPoint("TOPLEFT", topicBody, "TOPLEFT", 0, -y)
                                    y = y + h
                                    if i < #order then
                                        y = y + gap
                                    end
                                end
                                topicBody:SetHeight(math.max(1, y))
                            end
                            sub:SetDetail(topicBody, LayoutTopicBody)

                            local toggle = OneWoW_GUI:CreateIconButton(sub, {
                                atlas = "common-icon-forwardarrow",
                                size = 16,
                                onClick = function()
                                    topicEntry.open = not topicEntry.open
                                    RefreshTopicRow(era)
                                end,
                                onEnter = function(myself)
                                    local tip = Describe(StoreDescKey(era), era)
                                    if not tip or tip == "" then return end
                                    GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
                                    local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                                    GameTooltip:SetText(tip, r, g, b, 1, true)
                                    GameTooltip:Show()
                                    OneWoW_GUI:BindThemeColor(myself.icon, "vertex", "TEXT_ACCENT")
                                end,
                                onLeave = function(myself)
                                    GameTooltip:Hide()
                                    OneWoW_GUI:BindThemeColor(myself.icon, "vertex", "ACCENT_PRIMARY")
                                end,
                            })
                            toggle:SetFrameLevel(sub:GetFrameLevel() + 5)
                            local function DressArrow(tex)
                                if not tex then return end
                                tex:ClearAllPoints()
                                tex:SetPoint("CENTER", toggle, "CENTER")
                                tex:SetSize(10, 10)
                                tex:SetDesaturated(true)
                            end
                            DressArrow(toggle:GetNormalTexture())
                            DressArrow(toggle:GetPushedTexture())
                            local highlight = toggle:GetHighlightTexture()
                            DressArrow(highlight)
                            if highlight then highlight:SetAlpha(0) end
                            function toggle:SetArrowRotation(radians)
                                local faces = { self:GetNormalTexture(), self:GetPushedTexture(), self:GetHighlightTexture() }
                                for i = 1, #faces do
                                    if faces[i] then faces[i]:SetRotation(radians) end
                                end
                            end
                            toggle:SetArrowRotation(-math.pi / 2)
                            OneWoW_GUI:BindThemeColor(toggle.icon, "vertex", "ACCENT_PRIMARY")
                            toggle:Hide()
                            topicEntry.toggle = toggle
                            sub:SetDetailToggle(toggle)
                            topicRows[era] = topicEntry
                        elseif si < #visibleStores then
                            subRowTightAfter[#listItems] = true
                        end
                    end
                end

                if entry.inUnitFeatures then
                    for _, feat in ipairs(entry.inUnitFeatures) do
                        local featIconInfo = ns:GetFeatureIcon(feat.iconKey) or {}
                        local sub = OneWoW_GUI:CreateSelectableSubCard(listContainer, {
                            title = L[feat.labelKey],
                            compact = true,
                            indent = 0,
                            tooltipTitle = L[feat.labelKey],
                            tooltipText = Describe(feat.summaryKey, nil),
                            iconTexture = featIconInfo.texture,
                            iconAtlas = featIconInfo.atlas,
                            iconTexCoords = featIconInfo.texCoords,
                            iconPlate = featIconInfo.plate,
                            checked = featureSelections[feat.id] and true or false,
                            interactive = true,
                            onToggle = function(_, checked)
                                featureSelections[feat.id] = checked and true or false
                                presetButtons.SetActiveByValue("manual")
                                RefreshFeatureRow(feat.id)
                                RefreshActions()
                                RefreshSummary()
                            end,
                        })
                        sub:ClearAllPoints()
                        featureCards[feat.id] = sub
                        featureMeta[feat.id] = { parent = addon, feat = feat }
                        AddChip(sub)
                    end
                end
                local hasChildren = childGrid ~= nil
                if group == "standalone" and not hasChildren then
                    if not pairGrid then
                        pairGrid = OneWoW_GUI:CreateCardGrid(listContainer, 2)
                    end
                    pairGrid:Add(card)
                else
                    FlushPair()
                    if group == "feature" and featurePlaced then
                        tinsert(listItems, OneWoW_GUI:CreateStackDivider(listContainer))
                    end
                    if group == "feature" then
                        featurePlaced = true
                    end
                    tinsert(listItems, card)
                    if childGrid then
                        parentToSubs[#listItems] = true
                        tinsert(listItems, childGrid)
                    end
                end
            end
        end
        FlushPair()
    end

    -- True when a unit is checked + Blizzard-enabled but not actually loaded in this
    -- session (never loaded, or soft-opted-out so it was skipped at startup).
    local function NeedsSoftLoad(unit)
        return ns:IsAddonEnabled(unit, target)
            and (
                not C_AddOns.IsAddOnLoaded(unit)
                or ns:IsFeatureOptedOutInScope(unit, target)
            )
    end

    -- Per-row Load button. Shows when the feature itself needs a soft load, or when
    -- it owns wanted-but-unloaded data stores (a parent-only control that pulls its
    -- children). Relabels to "Load Data Addons" whenever children are what's pending.
    RefreshRow = function(addonName)
        local card = cards[addonName]
        if not card or not card.loadBtn then return end
        if not IsLiveTarget(target) or resetPending then
            card.loadBtn:Hide()
            return
        end

        local parentNeedsLoad = card._checked and NeedsSoftLoad(addonName)

        local childNeedsLoad = false
        if card._checked and ns:IsAddonEnabled(addonName, target) then
            local effective = ComputeDatastoreState(selections, storeSelections)
            local manifest = ns:GetManifestByAddon(addonName)
            if manifest and manifest.stores then
                for _, store in ipairs(manifest.stores) do
                    if effective[store] and not ns:IsLazyStore(store) and NeedsSoftLoad(store) then
                        childNeedsLoad = true
                        break
                    end
                end
            end
            if not childNeedsLoad then
                for _, entry in ipairs(FirstRun.CATALOG) do
                    if entry.addonName == addonName then
                        for _, ds in ipairs(entry.datastores) do
                            ds = ResolveCatalogDatastore(ds)
                            if effective[ds] and NeedsSoftLoad(ds) then
                                childNeedsLoad = true
                                break
                            end
                        end
                        break
                    end
                end
            end
        end

        card.loadBtn:SetShown(parentNeedsLoad or childNeedsLoad)
        if parentNeedsLoad or childNeedsLoad then
            if childNeedsLoad then
                card.loadBtn:SetFitText(L["WIZARD_LOAD_DATA_ADDONS"])
                card.loadBtn.tooltipText = L["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"]
            else
                card.loadBtn:SetFitText(L["WIZARD_LOAD_ADDON"])
                card.loadBtn.tooltipText = L["WIZARD_LOAD_ADDON_TOOLTIP"]
            end
        end
    end

    RefreshAllRows = function()
        for _, entry in ipairs(FirstRun.CATALOG) do
            local addonName = entry.addonName
            local card = cards[addonName]
            if card and not C_AddOns.DoesAddOnExist(addonName) then
                selections[addonName] = false
                card:SetChecked(false, true)
                card:SetMuted(true)
                card:SetBadgeText(L["HOME_NOT_INSTALLED"])
            elseif card then
                card:SetMuted(false)
            end
            RefreshRow(addonName)
        end
    end

    RefreshStoreRow = function(storeAddon)
        local sub = storeCards[storeAddon]
        local meta = storeMeta[storeAddon]
        if not sub or not meta then return end

        local manifest = ns:GetManifestByAddon(meta.parent)
        if not manifest then return end

        local parentWanted = selections[meta.parent] and true or false
        local effective = ComputeDatastoreState(selections, storeSelections)
        local forcedConsumer = GetStoreConsumerForced(storeAddon, selections)
        local requiresParent = ns:StoreRequiresParent(storeAddon)
        local checked, muted, interactive, badgeText

        if not C_AddOns.DoesAddOnExist(storeAddon) then
            storeSelections[storeAddon] = false
            checked = false
            muted = true
            interactive = true
            badgeText = L["HOME_NOT_INSTALLED"]
        elseif requiresParent and not parentWanted then
            -- Endgame / Catalog packs: dead without their hub.
            checked = false
            muted = true
            interactive = false
            badgeText = nil
        elseif forcedConsumer and not (parentWanted and storeSelections[storeAddon]) then
            -- Bags/ShoppingList (etc.) force the store on.
            checked = effective[storeAddon] and true or false
            muted = false
            interactive = false
            badgeText = format(L["WIZARD_STORE_REQUIRED_BY"], GetCatalogLabel(forcedConsumer))
        elseif manifest.storePolicy == "bundled" then
            checked = parentWanted
            muted = not parentWanted
            interactive = false
            badgeText = parentWanted and L["WIZARD_STORE_BUNDLED"] or nil
        else
            -- Independent optional store (most AltTracker packs): toggle with or
            -- without the owning hub.
            checked = storeSelections[storeAddon] and true or false
            muted = false
            interactive = true
            badgeText = nil
        end

        sub:SetChecked(checked, true)
        sub:SetMuted(muted)
        sub:SetInteractive(interactive)
        sub:SetBadgeText(badgeText)
        RefreshTopicRow(storeAddon)
    end

    RefreshTopicRow = function(storeAddon)
        local row = topicRows[storeAddon]
        if not row then
            return
        end
        local eraOn = row.card:GetChecked() and true or false
        if not eraOn then
            row.open = false
        end
        local topics = topicSelections[storeAddon]
        for topic, cb in pairs(row.byTopic) do
            local on = topics and topics[topic]
            cb:SetChecked(on and true or false)
            cb:Enable()
        end
        row.toggle:SetShown(eraOn)
        row.toggle:SetArrowRotation(row.open and (math.pi / 2) or (-math.pi / 2))
        row.card:SetDetailShown(eraOn and row.open)
        if listStack then
            listStack:Layout()
        end
    end

    RefreshAllTopicRows = function()
        for store in pairs(topicRows) do
            RefreshTopicRow(store)
        end
    end

    RefreshStoreRowsForParent = function(parentAddon)
        local manifest = ns:GetManifestByAddon(parentAddon)
        if not manifest or not manifest.stores then return end
        for _, store in ipairs(manifest.stores) do
            RefreshStoreRow(store)
        end
    end

    RefreshAllStoreRows = function()
        for store in pairs(storeCards) do
            RefreshStoreRow(store)
        end
    end

    RefreshFeatureRow = function(featureId)
        local sub = featureCards[featureId]
        local meta = featureMeta[featureId]
        if not sub or not meta then return end
        local parentWanted = selections[meta.parent] and true or false
        sub:SetChecked(featureSelections[featureId] and true or false, true)
        sub:SetMuted(not parentWanted)
        sub:SetInteractive(parentWanted)
    end

    RefreshFeatureRowsForParent = function(parentAddon)
        ForEachInUnitFeature(function(entry, feat)
            if entry.addonName == parentAddon then
                RefreshFeatureRow(feat.id)
            end
        end)
    end

    RefreshAllFeatureRows = function()
        for featureId in pairs(featureCards) do
            RefreshFeatureRow(featureId)
        end
    end

    -- Commit buttons: soft Apply for opt-out toggles; Apply & Reload when a pending
    -- change needs a Blizzard flag write (hard disable or re-enable). Soft re-enable
    -- alone greys out Apply & Reload; Blizzard-disabled re-enable greys out Apply.
    RefreshActions = function()
        local live = IsLiveTarget(target)
        local missing = RoleMissing()
        local hasChanges = not missing and HasChanges()
        local hint = not target and "MANAGE_ACCOUNT_HINT"
            or type(target) == "table" and "MANAGE_ROLE_HINT"
            or live and "MANAGE_SCOPE_HELP" or "MANAGE_OFFLINE_HINT"
        if missing then hint = "MANAGE_ROLE_MISSING"
        elseif resetPending then hint = "MANAGE_RESET_PENDING" end
        scopeHint:SetText(L[hint])
        resetBtn:SetShown(not missing and not resetPending and Customized(target) or false)
        hardApplyBtn:SetShown(live)
        actionBar.right:SetWidth(softApplyBtn:GetWidth() + (live and hardApplyBtn:GetWidth() + btnGap or 0))
        softApplyBtn:ClearAllPoints()
        if live then
            softApplyBtn:SetPoint("TOPRIGHT", hardApplyBtn, "TOPLEFT", -btnGap, 0)
        else
            softApplyBtn:SetPoint("TOPRIGHT", actionBar.right)
        end
        local needsHardApply = false
        local softApplyBlocked = false
        if live and hasChanges then
            local function CheckFlags(values, baseline)
                for name, want in pairs(values) do
                    if (target or want) and want ~= baseline[name] and C_AddOns.DoesAddOnExist(name)
                        and want ~= ns:IsAddonEnabled(name, target) then
                        needsHardApply = true
                        if want then softApplyBlocked = true end
                    end
                end
            end
            CheckFlags(selections, originalSelections)
            CheckFlags(storeSelections, originalStoreSelections)
        end
        hardApplyBtn._hasChanges = hasChanges
        SetHardApplyEnabled(needsHardApply)
        SetSoftApplyEnabled(hasChanges and not softApplyBlocked, softApplyBlocked)
    end

    local stackGaps = {}
    for i = 1, #listItems do
        if headerIndices[i + 1] then
            stackGaps[i] = extraGapForHeader
        elseif parentToSubs[i] then
            stackGaps[i] = pageGap
        elseif subRowTightAfter[i] then
            stackGaps[i] = pageGap
        else
            stackGaps[i] = pageGap
        end
    end

    local function RelayoutGrids()
        local width = listContainer:GetWidth() or 0
        if width < 80 then
            width = content:GetWidth() or 0
        end
        for i = 1, #listItems do
            local item = listItems[i]
            if item._chips and item._relayout then
                item:_relayout(width)
            end
        end
        if listStack then
            listStack:Layout()
        end
    end

    listStack = OneWoW_GUI:StackVertically(listContainer, listItems, {
        gap = OneWoW_GUI:GetSpacing("XS"),
        gaps = stackGaps,
        topPadding = 0,
        sidePadding = 0,
        autoHeight = true,
    })

    local mainStackGap = OneWoW_GUI:GetSpacing("SM")
    local mainStackGaps = {
        [1] = mainStackGap,                 -- hero -> summary
        [2] = mainStackGap,                 -- summary -> actionBar
        [3] = OneWoW_GUI:GetSpacing("XS"),  -- actionBar -> dontShowRow
        [4] = OneWoW_GUI:GetSpacing("MD"),  -- dontShowRow -> listContainer
    }
    local mainStack = OneWoW_GUI:StackVertically(content, {
        hero,
        summary,
        actionBar,
        dontShowRow,
        listContainer,
    }, {
        gap = mainStackGap,
        gaps = mainStackGaps,
        topPadding = 0,
        sidePadding = 0,
        autoHeight = true,
    })

    local function RelayoutPanel()
        actionBar:Refresh()
        RelayoutGrids()
        mainStack:Layout()
    end

    -- Carry deltas only, never the source character's untouched settings.
    -- Reset is staged, and cannot be transferred to another target.
    local function LoadTarget(newTarget, keepChanges, reset)
        target = newTarget
        resetPending = reset == true
        local function Load(values, baseline, fresh)
            for key, on in pairs(fresh) do
                if not keepChanges or values[key] == baseline[key] then values[key] = on end
                baseline[key] = on
            end
        end
        Load(selections, originalSelections, FirstRun:GetCurrentSelections(target, reset))
        Load(storeSelections, originalStoreSelections, FirstRun:GetCurrentStoreSelections(target, reset))
        Load(featureSelections, originalFeatureSelections, FirstRun:GetInUnitFeatureSelections(target, reset))
        for addon, topics in pairs(topicSelections) do
            local fresh = {}
            for topic in pairs(topics) do
                fresh[topic] = ns.CatalogData:IsTopicEnabled(addon, topic, target, reset)
            end
            Load(topics, originalTopics[addon], fresh)
        end
        for _, entry in ipairs(FirstRun.CATALOG) do
            if cards[entry.addonName] then
                if not C_AddOns.DoesAddOnExist(entry.addonName) then
                    selections[entry.addonName] = false
                end
                cards[entry.addonName]:SetChecked(selections[entry.addonName], true)
            end
        end
        scopeDDText:SetText(ScopeText(target))
        presetButtons.SetActiveByValue("manual")
        RefreshAllRows()
        RefreshAllStoreRows()
        RefreshAllFeatureRows()
        RefreshActions()
        RefreshSummary()
        RelayoutPanel()
    end

    StageReset = function()
        if target and not RoleMissing() then LoadTarget(target, false, true) end
    end

    local function ConfirmScopeSwitch(newTarget)
        local confirm = OneWoW_GUI:CreateConfirmDialog({
            title = L["MANAGE_SCOPE_LABEL"],
            shortBrand = true,
            message = L["MANAGE_KEEP_EDITS"],
            buttons = {
                { text = L["KEEP"], onClick = function(d)
                    d:Hide()
                    LoadTarget(newTarget, true)
                end },
                { text = L["DISCARD"], onClick = function(d)
                    d:Hide()
                    LoadTarget(newTarget, false)
                end },
                { text = CANCEL, onClick = function(d) d:Hide() end },
            },
        })
        confirm.frame:Show()
    end

    local function MenuItem(value, text)
        return {
            value = value, text = text,
            filterKey = type(value) == "string" and value or text,
            rightText = Customized(value) and L["MANAGE_CUSTOMIZED"] or nil,
        }
    end
    OneWoW_GUI:AttachCharacterPicker(scopeDD, {
        menuWidth = 360,
        getActiveValue = function()
            if target == true then return currentKey end
            return target or "all"
        end,
        prefixItems = function()
            local items = { { value = "all", text = L["MANAGE_SCOPE_ALL"] } }
            for _, role in ipairs(ns.AltScope:GetRolesByPriority()) do
                tinsert(items, MenuItem(role, ScopeText(role)))
            end
            return items
        end,
        makeItem = function(row)
            local text = row.key == currentKey and format(L["MANAGE_CURRENT"], row.text) or row.text
            return MenuItem(row.key, text)
        end,
        onSelect = function(value)
            scopeDDText:SetText(ScopeText(target))
            if value == currentKey then value = true elseif value == "all" then value = false end
            if value == target then return end
            if HasChanges() then
                ConfirmScopeSwitch(value)
            else
                LoadTarget(value, false)
            end
        end,
    })

    local function Commit(hard)
        if RoleMissing() then RefreshActions(); return end
        if resetPending then ns:ResetFeatureOverrides(target) end
        CommitDetails()
        FirstRun:Apply(selections, target, hard, storeSelections, originalSelections, originalStoreSelections)
        if IsLiveTarget(target) then
            ForEachInUnitFeature(function(_, feat)
                if resetPending or originalFeatureSelections[feat.id] ~= featureSelections[feat.id] then feat.refresh() end
            end)
            for addon, topics in pairs(topicSelections) do
                if C_AddOns.IsAddOnLoaded(addon) then
                    for topic, on in pairs(topics) do
                        if (resetPending or on ~= originalTopics[addon][topic]) and ns.CatalogData:IsTopicEnabled(addon, topic) then
                            ns.CatalogData:ActivateTopic(addon, topic)
                        end
                    end
                end
            end
        end
        LoadTarget(target, false)
    end

    CommitSoftApply = function()
        if softApplyBtn._enabled then Commit(false) end
    end
    CommitHardApply = function()
        if hardApplyBtn._enabled and IsLiveTarget(target) then Commit(true) end
    end

    parent:HookScript("OnShow", function()
        if not RoleMissing() and not HasChanges() then LoadTarget(target, false) else RefreshActions() end
    end)
    RefreshAllRows()
    RefreshAllStoreRows()
    RefreshAllTopicRows()
    RefreshAllFeatureRows()
    RefreshActions()
    RefreshSummary()
    return RelayoutPanel
end

function FirstRun:ShouldShowWizard()
    return not ns.db.global.wizardShown
end

-- First-run popup: a themed dialog that wraps BuildPanel. Triggered from
-- OneWoW's PLAYER_LOGIN init sequence when wizardShown is false.
function FirstRun:ShowWizard()
    if FirstRun._activeDialog and FirstRun._activeDialog:IsShown() then
        FirstRun._activeDialog:Raise()
        return
    end

    local relayoutPanel
    local result = OneWoW_GUI:CreateDialog({
        name            = "OneWoW_FirstRunWizard",
        shortBrand      = true,
        title           = ns.L["WIZARD_TITLE"],
        width           = C.WIZARD_DIALOG_WIDTH,
        height          = C.WIZARD_DIALOG_HEIGHT,
        showBrand       = true,
        showScrollFrame = true,
        buttons         = nil,
        relayout        = function()
            if relayoutPanel then relayoutPanel() end
        end,
    })
    local dialog = result.frame
    FirstRun._activeDialog = dialog

    relayoutPanel = FirstRun:BuildPanel(result.scrollContent, {
        defaultScope = "all",
        inDialog = true,
    })

    dialog:SetFrameStrata("DIALOG")
    dialog:Show()
    dialog:Raise()
end
