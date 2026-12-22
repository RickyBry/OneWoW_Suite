local _, ns = ...

local L = ns.L

-- ============================================================================
-- ScreenshotTour
-- ============================================================================
-- Backs /1wshots for consistent manual or automated showcase screenshots across
-- every loaded OneWoW window, tab, overlay, and visual feature. Restores user
-- view modes and closes all preview frames cleanly between steps, on stop, and
-- on combat.
-- ============================================================================

local Tour = {}
ns.ScreenshotTour = Tour

local ipairs = ipairs
local max = math.max
local tonumber = tonumber
local tostring = tostring
local type = type
local format = string.format
local lower = string.lower
local match = string.match
local gsub = string.gsub
local sub = string.sub
local tinsert = tinsert

local DEFAULT_INTERVAL_SECONDS = 2.5
local MIN_INTERVAL_SECONDS = 1.2
local CAPTURE_SETTLE_SECONDS = 0.8

local currentIndex = 0
local activeFilter = nil
local runToken = 0
local isRunning = false

local savedBagViewMode = nil
local savedBankViewMode = nil
local openedWorldMap = false
local activeIconDesignerFrame = nil
local showingDemoTooltip = false

local MODULE_ALIASES = {
    alt = "alttracker",
    alts = "alttracker",
    bag = "bags",
    bank = "bags",
    cat = "catalog",
    dd = "directdeposit",
    deposit = "directdeposit",
    dev = "devtools",
    devtool = "devtools",
    dt = "devtools",
    hub = "core",
    note = "notes",
    pin = "notes",
    pins = "notes",
    shop = "shoppinglist",
    shopping = "shoppinglist",
    sl = "shoppinglist",
    tracker = "trackers",
    waypin = "notes",
    waypins = "notes",
}

local function isInCombat()
    if OneWoW._devToolStandalone then
        return false
    end
    return OneWoW.Restriction.IsInCombat()
end

local function trim(text)
    if type(text) ~= "string" then
        return ""
    end
    return (gsub(gsub(text, "^%s+", ""), "%s+$", ""))
end

local function resolveDisplayName(value, fallback)
    if type(value) == "function" then
        local resolved = value()
        if type(resolved) == "string" and resolved ~= "" then
            return resolved
        end
    elseif type(value) == "string" and value ~= "" then
        return value
    end
    return tostring(fallback or "")
end

local function runsOnCurrentFlavor(games)
    if type(games) ~= "table" or #games == 0 then
        return true
    end
    local flavor = ns.Flavor
    for _, game in ipairs(games) do
        if game == flavor then
            return true
        end
    end
    return false
end

local function isTabHidden(tabInfo)
    local hidden = tabInfo.hidden
    if type(hidden) == "function" then
        return hidden() == true
    end
    return hidden == true
end

local function findSampleItemLink()
    for bag = 0, 4 do
        local numSlots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, numSlots do
            local link = C_Container.GetContainerItemLink(bag, slot)
            if link then
                return link
            end
        end
    end
    for slotID = 1, 17 do
        local link = GetInventoryItemLink("player", slotID)
        if link then
            return link
        end
    end
    return "item:6948"
end

local function restoreSavedViewModes()
    if savedBagViewMode and OneWoW_Bags_API and OneWoW_Bags_API.SetViewMode then
        OneWoW_Bags_API.SetViewMode(savedBagViewMode)
        savedBagViewMode = nil
    end
    if savedBankViewMode and OneWoW_Bags_API and OneWoW_Bags_API.ShowBankView then
        if OneWoW_Bags_API.GetBankViewMode and OneWoW_Bags_API.GetBankViewMode() ~= savedBankViewMode then
            OneWoW_Bags_API.ShowBankView(savedBankViewMode)
            OneWoW_Bags_API.HideBank()
        end
        savedBankViewMode = nil
    end
end

local function closeAllWindows(restoreModes)
    if showingDemoTooltip then
        showingDemoTooltip = false
        GameTooltip:Hide()
    end
    if activeIconDesignerFrame then
        activeIconDesignerFrame:Hide()
        activeIconDesignerFrame = nil
    end
    if openedWorldMap then
        openedWorldMap = false
        if WorldMapFrame and WorldMapFrame:IsShown() then
            ToggleWorldMap()
        end
    end
    if not OneWoW._devToolStandalone then
        if OneWoW.Search and OneWoW.Search.CloseDemo then
            OneWoW.Search:CloseDemo()
        end
        if OneWoW.Toasts and OneWoW.Toasts.DismissAll then
            OneWoW.Toasts.DismissAll()
        end
        if OneWoW.WhatsNew and OneWoW.WhatsNew.Hide then
            OneWoW.WhatsNew:Hide()
        end
        if OneWoW.UI then
            OneWoW.UI:Hide()
        end
    end
    if OneWoW_QoL_API and OneWoW_QoL_API.HideAllPreviews then
        OneWoW_QoL_API.HideAllPreviews()
    end
    if OneWoW_Notes_API then
        if OneWoW_Notes_API.CloseHelpPanel then
            OneWoW_Notes_API.CloseHelpPanel()
        end
        if OneWoW_Notes_API.HidePreviewPinnedNote then
            OneWoW_Notes_API.HidePreviewPinnedNote()
        end
        if OneWoW_Notes_API.CloseWayPinEditor then
            OneWoW_Notes_API.CloseWayPinEditor()
        end
    end
    if OneWoW_Trackers_API and OneWoW_Trackers_API.HideAllPreviews then
        OneWoW_Trackers_API.HideAllPreviews()
    end
    if OneWoW_Bags_API then
        OneWoW_Bags_API.Hide()
        if OneWoW_Bags_API.HideBank then
            OneWoW_Bags_API.HideBank()
        end
        if OneWoW_Bags_API.CloseCategoryManager then
            OneWoW_Bags_API.CloseCategoryManager()
        end
        if OneWoW_Bags_API.HideSettings then
            OneWoW_Bags_API.HideSettings()
        end
    end
    if OneWoW_DirectDeposit_API then
        OneWoW_DirectDeposit_API.Hide()
    end
    if OneWoW_Mail_API then
        OneWoW_Mail_API.Hide()
    end
    if OneWoW_ShoppingList_API then
        OneWoW_ShoppingList_API.Hide()
    end
    if ns.UI then
        ns.UI:Hide()
    end
    if restoreModes then
        restoreSavedViewModes()
    end
end

local function buildAllShots()
    local shots = {}

    if not OneWoW._devToolStandalone and OneWoW.UI and OneWoW.ModuleRegistry then
        local coreLabel = OneWoW.L["MODULE_ONEWOW"]
        tinsert(shots, {
            moduleKey = "core",
            label = coreLabel .. " - " .. HOME,
            open = function()
                OneWoW.UI:Show("home")
            end,
        })
        if OneWoW.Search and OneWoW.Search.DemoQuery then
            tinsert(shots, {
                moduleKey = "core",
                label = coreLabel .. " - " .. L["SHOTS_VIEW_SEARCH_BAR"],
                open = function()
                    OneWoW.Search:DemoQuery("OneWoW")
                end,
            })
        end
        tinsert(shots, {
            moduleKey = "core",
            label = coreLabel .. " - " .. L["SHOTS_VIEW_ICON_DESIGNER"],
            open = function()
                activeIconDesignerFrame = OneWoW_GUI:ShowIconSlotPicker("minimap", { context = "minimap" })
            end,
        })
        if OneWoW.WhatsNew and OneWoW.WhatsNew.Show then
            tinsert(shots, {
                moduleKey = "core",
                label = coreLabel .. " - " .. L["SHOTS_VIEW_WHATS_NEW"],
                open = function()
                    OneWoW.WhatsNew:Show(true)
                end,
            })
        end

        for _, mod in ipairs(OneWoW.ModuleRegistry:GetModules()) do
            local modKey = lower(mod.name)
            local modLabel = resolveDisplayName(mod.displayName, mod.name)
            local addedTab = false
            if type(mod.tabs) == "table" and #mod.tabs > 0 then
                for _, tabInfo in ipairs(mod.tabs) do
                    if runsOnCurrentFlavor(tabInfo.games) and not isTabHidden(tabInfo) then
                        local tabName = tabInfo.name
                        local tabLabel = resolveDisplayName(tabInfo.displayName, tabName)
                        local modName = mod.name
                        tinsert(shots, {
                            moduleKey = modKey,
                            label = modLabel .. " - " .. tabLabel,
                            open = function()
                                OneWoW.UI:Show(modName, tabName)
                                if modKey == "notes" and OneWoW_Notes_API and OneWoW_Notes_API.SelectFirstInTab then
                                    OneWoW_Notes_API.SelectFirstInTab(tabName)
                                elseif modKey == "trackers" and OneWoW_Trackers_API and OneWoW_Trackers_API.SelectFirstList then
                                    OneWoW_Trackers_API.SelectFirstList()
                                end
                            end,
                        })
                        addedTab = true
                    end
                end
            end
            if not addedTab then
                local modName = mod.name
                tinsert(shots, {
                    moduleKey = modKey,
                    label = modLabel,
                    open = function()
                        OneWoW.UI:Show(modName)
                    end,
                })
            end

            if modKey == "notes" and OneWoW_Notes_API then
                if OneWoW_Notes_API.ShowHelpPanel then
                    tinsert(shots, {
                        moduleKey = "notes",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_NOTES_HELP"],
                        open = function()
                            OneWoW.UI:Show("notes", "notes")
                            if OneWoW_Notes_API.SelectFirstInTab then
                                OneWoW_Notes_API.SelectFirstInTab("notes")
                            end
                            OneWoW_Notes_API.ShowHelpPanel()
                        end,
                    })
                end
                if OneWoW_Notes_API.ShowFirstPinnedNote then
                    tinsert(shots, {
                        moduleKey = "notes",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_NOTES_PINNED"],
                        open = function()
                            OneWoW_Notes_API.ShowFirstPinnedNote()
                        end,
                    })
                end
                if OneWoW_Notes_API.OpenWayPinEditor then
                    tinsert(shots, {
                        moduleKey = "notes",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_WAYPIN_EDITOR"],
                        open = function()
                            OneWoW_Notes_API.OpenWayPinEditor()
                        end,
                    })
                end
                tinsert(shots, {
                    moduleKey = "notes",
                    label = modLabel .. " - " .. L["SHOTS_VIEW_WAYPIN_WORLDMAP"],
                    open = function()
                        if not WorldMapFrame:IsShown() then
                            openedWorldMap = true
                            ToggleWorldMap()
                        end
                    end,
                })
            elseif modKey == "qol" and OneWoW_QoL_API then
                tinsert(shots, {
                    moduleKey = "qol",
                    label = modLabel .. " - " .. L["SHOTS_VIEW_LIVE_TOOLTIP"],
                    open = function()
                        local link = findSampleItemLink()
                        GameTooltip:SetOwner(UIParent, "ANCHOR_NONE")
                        GameTooltip:ClearAllPoints()
                        GameTooltip:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
                        GameTooltip:SetHyperlink(link)
                        GameTooltip:Show()
                        showingDemoTooltip = true
                    end,
                })
                if OneWoW_Bags_API then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_LIVE_OVERLAYS"],
                        open = function()
                            if not savedBagViewMode and OneWoW_Bags_API.GetViewMode then
                                savedBagViewMode = OneWoW_Bags_API.GetViewMode()
                            end
                            if OneWoW_Bags_API.SetViewMode then
                                OneWoW_Bags_API.SetViewMode("category")
                            end
                            OneWoW_Bags_API.Show()
                        end,
                    })
                end
                if OneWoW.Toasts and OneWoW.Toasts.Preview then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_LIVE_TOAST"],
                        open = function()
                            OneWoW.Toasts.Preview({
                                toastType = "loot",
                                category = "loot",
                                title = OneWoW.L["MODULE_ONEWOW"],
                                subtitle = L["SHOTS_VIEW_LIVE_TOAST"],
                                icon = "Interface\\Icons\\INV_Misc_Bag_08",
                            })
                        end,
                    })
                end
                if OneWoW_QoL_API.ShowAFKPreview then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_AFK_PANEL"],
                        open = function()
                            OneWoW_QoL_API.ShowAFKPreview()
                        end,
                    })
                end
                if OneWoW_QoL_API.ShowESCPanel then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_ESC_PORTALS"],
                        open = function()
                            OneWoW_QoL_API.ShowESCPanel()
                        end,
                    })
                end
                if OneWoW_QoL_API.ShowLFGPanel then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_LFG_PANEL"],
                        open = function()
                            OneWoW_QoL_API.ShowLFGPanel()
                        end,
                    })
                end
                if OneWoW_QoL_API.ShowVendorPanel then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_VENDOR_SELL"],
                        open = function()
                            OneWoW_QoL_API.ShowVendorPanel("sell")
                        end,
                    })
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_VENDOR_ADD"],
                        open = function()
                            OneWoW_QoL_API.ShowVendorPanel("add")
                        end,
                    })
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_VENDOR_OPTIONS"],
                        open = function()
                            OneWoW_QoL_API.ShowVendorPanel("options")
                        end,
                    })
                end
                if OneWoW_QoL_API.ShowQuestItemBarPreview then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_QUEST_ITEM_BAR"],
                        open = function()
                            OneWoW_QoL_API.ShowQuestItemBarPreview()
                        end,
                    })
                end
                if OneWoW_QoL_API.ShowBagBarPreview then
                    tinsert(shots, {
                        moduleKey = "qol",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_BAG_BAR"],
                        open = function()
                            OneWoW_QoL_API.ShowBagBarPreview()
                        end,
                    })
                end
            elseif modKey == "trackers" and OneWoW_Trackers_API then
                if OneWoW_Trackers_API.ShowPinnedPreview then
                    tinsert(shots, {
                        moduleKey = "trackers",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_TRACKER_PINNED"],
                        open = function()
                            OneWoW_Trackers_API.ShowPinnedPreview()
                        end,
                    })
                end
                if OneWoW_Trackers_API.ShowNewListPreview then
                    tinsert(shots, {
                        moduleKey = "trackers",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_TRACKER_PRESETS"],
                        open = function()
                            OneWoW_Trackers_API.ShowNewListPreview()
                        end,
                    })
                end
                if OneWoW_Trackers_API.ShowCustomEditorPreview then
                    tinsert(shots, {
                        moduleKey = "trackers",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_TRACKER_EDITOR"],
                        open = function()
                            OneWoW_Trackers_API.ShowCustomEditorPreview()
                        end,
                    })
                end
                if OneWoW_Trackers_API.ShowWaypointListPreview then
                    tinsert(shots, {
                        moduleKey = "trackers",
                        label = modLabel .. " - " .. L["SHOTS_VIEW_TRACKER_WAYPOINTS"],
                        open = function()
                            OneWoW_Trackers_API.ShowWaypointListPreview()
                        end,
                    })
                end
            end
        end

        tinsert(shots, {
            moduleKey = "core",
            label = coreLabel .. " - " .. SETTINGS,
            open = function()
                OneWoW.UI:Show("settings")
            end,
        })
        for _, panel in ipairs(OneWoW.ModuleRegistry:GetSettingsPanels()) do
            local panelName = panel.name
            local panelLabel = resolveDisplayName(panel.displayName, panelName)
            tinsert(shots, {
                moduleKey = "core",
                label = SETTINGS .. " - " .. panelLabel,
                open = function()
                    OneWoW.UI:Show("settings", panelName)
                end,
            })
        end
    end

    if OneWoW_Bags_API then
        local bagsLabel = OneWoW.L["MODULE_BAGS"]
        local bagModes = {
            { mode = "category", label = L["SHOTS_VIEW_BAGS_CATEGORY"] },
            { mode = "list", label = L["SHOTS_VIEW_BAGS_LIST"] },
            { mode = "bag", label = L["SHOTS_VIEW_BAGS_BAG"] },
        }
        for _, entry in ipairs(bagModes) do
            local mode = entry.mode
            tinsert(shots, {
                moduleKey = "bags",
                label = bagsLabel .. " - " .. entry.label,
                open = function()
                    if not savedBagViewMode and OneWoW_Bags_API.GetViewMode then
                        savedBagViewMode = OneWoW_Bags_API.GetViewMode()
                    end
                    if OneWoW_Bags_API.SetViewMode then
                        OneWoW_Bags_API.SetViewMode(mode)
                    end
                    OneWoW_Bags_API.Show()
                end,
            })
        end
        if OneWoW_Bags_API.ShowBankView then
            local bankModes = {
                { mode = "category", label = L["SHOTS_VIEW_BANK_CATEGORY"] },
                { mode = "tab", label = L["SHOTS_VIEW_BANK_TAB"] },
            }
            for _, entry in ipairs(bankModes) do
                local mode = entry.mode
                tinsert(shots, {
                    moduleKey = "bags",
                    label = bagsLabel .. " - " .. entry.label,
                    open = function()
                        if not savedBankViewMode and OneWoW_Bags_API.GetBankViewMode then
                            savedBankViewMode = OneWoW_Bags_API.GetBankViewMode()
                        end
                        OneWoW_Bags_API.ShowBankView(mode)
                    end,
                })
            end
        end
        if OneWoW_Bags_API.OpenCategoryManager then
            tinsert(shots, {
                moduleKey = "bags",
                label = bagsLabel .. " - " .. L["SHOTS_VIEW_BAGS_CATMGR"],
                open = function()
                    OneWoW_Bags_API.OpenCategoryManager()
                end,
            })
        end
        if OneWoW_Bags_API.ShowSettings then
            tinsert(shots, {
                moduleKey = "bags",
                label = bagsLabel .. " - " .. SETTINGS,
                open = function()
                    OneWoW_Bags_API.ShowSettings()
                end,
            })
        end
    end

    if OneWoW_DirectDeposit_API then
        local ddLabel = OneWoW.L["MODULE_DIRECTDEPOSIT"]
        if OneWoW_DirectDeposit_API.ShowTab then
            tinsert(shots, {
                moduleKey = "directdeposit",
                label = ddLabel .. " - " .. L["SHOTS_VIEW_DD_GOLD"],
                open = function()
                    OneWoW_DirectDeposit_API.ShowTab(1)
                end,
            })
            tinsert(shots, {
                moduleKey = "directdeposit",
                label = ddLabel .. " - " .. ITEMS,
                open = function()
                    OneWoW_DirectDeposit_API.ShowTab(2)
                end,
            })
            tinsert(shots, {
                moduleKey = "directdeposit",
                label = ddLabel .. " - " .. KEY_BINDINGS,
                open = function()
                    OneWoW_DirectDeposit_API.ShowTab(3)
                end,
            })
        else
            tinsert(shots, {
                moduleKey = "directdeposit",
                label = ddLabel,
                open = function()
                    OneWoW_DirectDeposit_API.Show()
                end,
            })
        end
    end

    if OneWoW_Mail_API then
        local mailLabel = L["MAIL"]
        if OneWoW_Mail_API.ShowTab then
            tinsert(shots, {
                moduleKey = "mail",
                label = mailLabel .. " - " .. INBOX,
                open = function()
                    OneWoW_Mail_API.ShowTab("inbox")
                end,
            })
            tinsert(shots, {
                moduleKey = "mail",
                label = mailLabel .. " - " .. L["SHOTS_VIEW_MAIL_COMPOSE"],
                open = function()
                    OneWoW_Mail_API.ShowTab("compose")
                end,
            })
            tinsert(shots, {
                moduleKey = "mail",
                label = mailLabel .. " - " .. L["SHOTS_VIEW_SHIPMENTS"],
                open = function()
                    OneWoW_Mail_API.ShowTab("shipments")
                end,
            })
        else
            tinsert(shots, {
                moduleKey = "mail",
                label = mailLabel,
                open = function()
                    OneWoW_Mail_API.Show()
                end,
            })
        end
    end

    if OneWoW_ShoppingList_API then
        local slLabel = OneWoW.L["MODULE_SHOPPINGLIST"]
        tinsert(shots, {
            moduleKey = "shoppinglist",
            label = slLabel,
            open = function()
                if OneWoW_ShoppingList_API.ShowShopping then
                    OneWoW_ShoppingList_API.ShowShopping()
                else
                    OneWoW_ShoppingList_API.Show()
                end
            end,
        })
        if OneWoW_ShoppingList_API.ShowFarming then
            tinsert(shots, {
                moduleKey = "shoppinglist",
                label = slLabel .. " - " .. L["SHOTS_LABEL_FARMING"],
                open = function()
                    OneWoW_ShoppingList_API.ShowFarming()
                end,
            })
        end
        if OneWoW_ShoppingList_API.ShowShipments then
            tinsert(shots, {
                moduleKey = "shoppinglist",
                label = slLabel .. " - " .. L["SHOTS_VIEW_SHIPMENTS"],
                open = function()
                    OneWoW_ShoppingList_API.ShowShipments()
                end,
            })
        end
        if OneWoW_ShoppingList_API.ShowSettings then
            tinsert(shots, {
                moduleKey = "shoppinglist",
                label = slLabel .. " - " .. SETTINGS,
                open = function()
                    OneWoW_ShoppingList_API.ShowSettings()
                end,
            })
        end
    end

    if ns.UI then
        local _, orderedKeys = ns.UI:GetTabDefinitions()
        local dtLabel = L["ADDON_TITLE"]
        for _, tabKey in ipairs(orderedKeys) do
            if ns.UI:IsTabEnabled(tabKey) then
                local key = tabKey
                local tabLabel = ns.UI:GetTabLabel(key)
                tinsert(shots, {
                    moduleKey = "devtools",
                    label = dtLabel .. " - " .. tabLabel,
                    open = function()
                        ns.UI:Show()
                        ns.UI:SelectTab(key)
                    end,
                })
            end
        end
    end

    return shots
end

local function resolveModuleFilter(rawFilter, allShots)
    if not rawFilter or rawFilter == "" then
        return nil
    end
    local needle = lower(rawFilter)
    needle = MODULE_ALIASES[needle] or needle

    for _, shot in ipairs(allShots) do
        if shot.moduleKey == needle then
            return needle
        end
    end

    local matchedKey = nil
    for _, shot in ipairs(allShots) do
        if sub(shot.moduleKey, 1, #needle) == needle then
            if matchedKey and matchedKey ~= shot.moduleKey then
                return nil
            end
            matchedKey = shot.moduleKey
        end
    end
    return matchedKey
end

local function filterShots(allShots, moduleKey)
    if not moduleKey then
        return allShots
    end
    local filtered = {}
    for _, shot in ipairs(allShots) do
        if shot.moduleKey == moduleKey then
            tinsert(filtered, shot)
        end
    end
    return filtered
end

local function showShot(shots, index)
    if isInCombat() then
        ns:Print(L["SHOTS_IN_COMBAT"])
        return false
    end
    local shot = shots[index]
    if not shot then
        return false
    end
    closeAllWindows(false)
    shot.open()
    currentIndex = index
    ns:Print(format(L["SHOTS_STEP_FMT"], index, #shots, shot.label))
    return true
end

function Tour:Stop(silent)
    local wasRunning = isRunning
    runToken = runToken + 1
    isRunning = false
    closeAllWindows(true)
    if not silent then
        if wasRunning then
            ns:Print(L["SHOTS_STOPPED"])
        else
            ns:Print(L["SHOTS_NOT_RUNNING"])
        end
    end
end

function Tour:PrintHelp()
    ns:Print(L["SHOTS_HELP_HEADER"])
    ns:Print(L["SHOTS_HELP_COMMANDS"])
end

function Tour:PrintList(moduleKey)
    local allShots = buildAllShots()
    local resolved = moduleKey and resolveModuleFilter(moduleKey, allShots) or nil
    if moduleKey and not resolved then
        ns:Print(format(L["SHOTS_NO_MATCH"], moduleKey))
        return
    end
    local shots = filterShots(allShots, resolved)
    if #shots == 0 then
        ns:Print(L["SHOTS_NO_SHOTS"])
        return
    end
    ns:Print(format(L["SHOTS_LIST_HEADER"], #shots))
    for i, shot in ipairs(shots) do
        ns:Print(format("  %d. %s", i, shot.label))
    end
end

function Tour:StartCycle(shots, intervalSeconds, captureMode)
    if isInCombat() then
        ns:Print(L["SHOTS_IN_COMBAT"])
        return
    end
    if #shots == 0 then
        ns:Print(L["SHOTS_NO_SHOTS"])
        return
    end

    local interval = tonumber(intervalSeconds) or DEFAULT_INTERVAL_SECONDS
    if interval < MIN_INTERVAL_SECONDS then
        interval = MIN_INTERVAL_SECONDS
    end

    runToken = runToken + 1
    local myToken = runToken
    isRunning = true

    if captureMode then
        ns:Print(format(L["SHOTS_CAPTURE_START"], #shots, interval))
    else
        ns:Print(format(L["SHOTS_AUTO_START"], #shots, interval))
    end

    local function runStep(index)
        if myToken ~= runToken then
            return
        end
        if isInCombat() then
            isRunning = false
            closeAllWindows(true)
            ns:Print(L["SHOTS_COMBAT_STOPPED"])
            return
        end
        if index > #shots then
            isRunning = false
            closeAllWindows(true)
            if captureMode then
                ns:Print(format(L["SHOTS_CAPTURE_DONE"], #shots))
            else
                ns:Print(format(L["SHOTS_AUTO_DONE"], #shots))
            end
            return
        end

        showShot(shots, index)

        if captureMode then
            C_Timer.After(CAPTURE_SETTLE_SECONDS, function()
                if myToken ~= runToken then
                    return
                end
                if isInCombat() then
                    isRunning = false
                    closeAllWindows(true)
                    ns:Print(L["SHOTS_COMBAT_STOPPED"])
                    return
                end
                Screenshot()
                local remainder = max(0.4, interval - CAPTURE_SETTLE_SECONDS)
                C_Timer.After(remainder, function()
                    runStep(index + 1)
                end)
            end)
        else
            C_Timer.After(interval, function()
                runStep(index + 1)
            end)
        end
    end

    runStep(1)
end

function Tour:HandleSlash(rawMsg)
    local msg = lower(trim(rawMsg))
    if msg == "" or msg == "help" or msg == "?" then
        self:PrintHelp()
        return
    end

    if msg == "stop" then
        self:Stop(false)
        return
    end

    local cmd, arg1, arg2 = match(msg, "^(%S+)%s*(%S*)%s*(%S*)")
    if not cmd then
        self:PrintHelp()
        return
    end

    if cmd == "list" then
        self:PrintList(arg1 ~= "" and arg1 or nil)
        return
    end

    if cmd == "auto" or cmd == "capture" then
        local allShots = buildAllShots()
        local shots = filterShots(allShots, activeFilter)
        self:StartCycle(shots, arg1 ~= "" and arg1 or nil, cmd == "capture")
        return
    end

    if cmd == "next" or cmd == "prev" then
        if isRunning then
            self:Stop(true)
        end
        local allShots = buildAllShots()
        local shots = filterShots(allShots, activeFilter)
        if #shots == 0 then
            ns:Print(L["SHOTS_NO_SHOTS"])
            return
        end
        local target
        if cmd == "next" then
            target = currentIndex + 1
            if target > #shots then
                target = 1
            end
        else
            target = currentIndex - 1
            if target < 1 then
                target = #shots
            end
        end
        showShot(shots, target)
        return
    end

    local numericIndex = tonumber(cmd)
    if numericIndex then
        if isRunning then
            self:Stop(true)
        end
        local allShots = buildAllShots()
        local shots = filterShots(allShots, activeFilter)
        if numericIndex < 1 or numericIndex > #shots then
            ns:Print(format(L["SHOTS_OUT_OF_RANGE"], #shots))
            return
        end
        showShot(shots, numericIndex)
        return
    end

    if cmd == "all" then
        activeFilter = nil
        currentIndex = 0
        if arg1 == "auto" or arg1 == "capture" then
            self:StartCycle(buildAllShots(), arg2 ~= "" and arg2 or nil, arg1 == "capture")
            return
        end
        self:PrintList(nil)
        return
    end

    local allShots = buildAllShots()
    local resolved = resolveModuleFilter(cmd, allShots)
    if not resolved then
        ns:Print(format(L["SHOTS_NO_MATCH"], cmd))
        return
    end

    activeFilter = resolved
    local shots = filterShots(allShots, resolved)
    if arg1 == "list" then
        self:PrintList(resolved)
        return
    end
    if arg1 == "auto" or arg1 == "capture" then
        self:StartCycle(shots, arg2 ~= "" and arg2 or nil, arg1 == "capture")
        return
    end
    if isRunning then
        self:Stop(true)
    end
    showShot(shots, 1)
end
