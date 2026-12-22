local _, ns = ...

local L = ns.L

-- ============================================================================
-- ScreenshotTour
-- ============================================================================
-- Backs /1wshots for consistent manual or automated screenshots across every
-- loaded OneWoW window and tab. Discovers hub modules from OneWoW.ModuleRegistry,
-- optional standalone windows from their public *_API tables, and DevTools tabs
-- from ns.UI, closing open OneWoW windows between steps so frames never overlap.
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
local MIN_INTERVAL_SECONDS = 0.8
local CAPTURE_SETTLE_SECONDS = 0.5

local currentIndex = 0
local activeFilter = nil
local runToken = 0
local isRunning = false

local MODULE_ALIASES = {
    alt = "alttracker",
    alts = "alttracker",
    bag = "bags",
    cat = "catalog",
    dd = "directdeposit",
    deposit = "directdeposit",
    dev = "devtools",
    devtool = "devtools",
    dt = "devtools",
    hub = "core",
    note = "notes",
    shop = "shoppinglist",
    shopping = "shoppinglist",
    sl = "shoppinglist",
    tracker = "trackers",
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

local function closeAllWindows()
    if not OneWoW._devToolStandalone and OneWoW.UI then
        OneWoW.UI:Hide()
    end
    if OneWoW_Bags_API then
        OneWoW_Bags_API.Hide()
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
        tinsert(shots, {
            moduleKey = "bags",
            label = OneWoW.L["MODULE_BAGS"],
            open = function()
                OneWoW_Bags_API.Show()
            end,
        })
    end

    if OneWoW_DirectDeposit_API then
        tinsert(shots, {
            moduleKey = "directdeposit",
            label = OneWoW.L["MODULE_DIRECTDEPOSIT"],
            open = function()
                OneWoW_DirectDeposit_API.Show()
            end,
        })
    end

    if OneWoW_Mail_API then
        tinsert(shots, {
            moduleKey = "mail",
            label = L["MAIL"],
            open = function()
                OneWoW_Mail_API.Show()
            end,
        })
    end

    if OneWoW_ShoppingList_API then
        tinsert(shots, {
            moduleKey = "shoppinglist",
            label = OneWoW.L["MODULE_SHOPPINGLIST"],
            open = function()
                OneWoW_ShoppingList_API.Show()
            end,
        })
        if OneWoW_ShoppingList_API.ShowFarming then
            tinsert(shots, {
                moduleKey = "shoppinglist",
                label = OneWoW.L["MODULE_SHOPPINGLIST"] .. " - " .. L["SHOTS_LABEL_FARMING"],
                open = function()
                    OneWoW_ShoppingList_API.ShowFarming()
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
    closeAllWindows()
    shot.open()
    currentIndex = index
    ns:Print(format(L["SHOTS_STEP_FMT"], index, #shots, shot.label))
    return true
end

function Tour:Stop(silent)
    local wasRunning = isRunning
    runToken = runToken + 1
    isRunning = false
    closeAllWindows()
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
            closeAllWindows()
            ns:Print(L["SHOTS_COMBAT_STOPPED"])
            return
        end
        if index > #shots then
            isRunning = false
            closeAllWindows()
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
                    closeAllWindows()
                    ns:Print(L["SHOTS_COMBAT_STOPPED"])
                    return
                end
                Screenshot()
                local remainder = max(0.3, interval - CAPTURE_SETTLE_SECONDS)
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
