-- Summary column menu rows. The shared data-table menu owns the shell.
local _, ns = ...

local L = ns.L
local OneWoW_GUI = OneWoW_GUI

local menuState = {
    fieldId = nil,
    menu = nil,
    getIds = nil,
    setIds = nil,
    refresh = nil,
}

local function SummaryTab()
    local addon = OneWoW_AltTracker
    local frames = addon and addon.rosterTabFrames
    return frames and frames.summary
end

local function Ids()
    return menuState.getIds and menuState.getIds() or {}
end

local function RefreshRows()
    local tab = SummaryTab()
    if tab and tab.columnsConfig then
        for i = 1, #tab.columnsConfig do
            local col = tab.columnsConfig[i]
            if col.key == "name" then
                col.label = ns.Fields:NameStyle() == "nameSmall" and L["COL_NAME_SMALL"] or CHARACTER
            end
        end
        if tab.dataTable then
            tab.dataTable:ApplyColumnTitles()
        end
    end
    if tab and ns.UI.RefreshSummaryTab then
        ns.UI.RefreshSummaryTab(tab)
    end
    if ns.UI.ApplyProgressNameStyle then
        ns.UI.ApplyProgressNameStyle()
    end
    if menuState.refresh then
        menuState.refresh()
    end
end

local function Apply(ids)
    if menuState.setIds then
        menuState.setIds(ids)
    end
    RefreshRows()
end

local function IndexOf(ids, id)
    for i = 1, #ids do
        if ids[i] == id then
            return i
        end
    end
end

local function ProgressGroup(def)
    local id = def.id
    if def.raidData or id == "vaultRaid" or (type(id) == "string" and id:sub(1, 5) == "raid_") then
        return "raids"
    end
    if def.dungData or id == "bestTime" or id == "keystone" or id == "rating" or id == "vaultDungeon" then
        return "mythic"
    end
    return "other"
end

local function OpenFieldList(parentRow, mode, catId, level, group)
    local entries = {}
    local fields = ns.Fields:InCategory(catId)
    for i = 1, #fields do
        local def = fields[i]
        if not group or ProgressGroup(def) == group then
            local id = def.id
            local entry = {
                label = ns.Fields:MenuLabel(id),
                flyoutLevel = level + 1,
                action = function()
                    local ids = Ids()
                    if mode == "change" then
                        local at = IndexOf(ids, menuState.fieldId)
                        if not at or id == menuState.fieldId then
                            return
                        end
                        local other = IndexOf(ids, id)
                        if other then
                            ids[at], ids[other] = ids[other], ids[at]
                        else
                            ids[at] = id
                        end
                        Apply(ids)
                    else
                        if IndexOf(ids, id) then
                            return
                        end
                        local at = menuState.fieldId and IndexOf(ids, menuState.fieldId) or #ids
                        if not at then
                            at = #ids
                        end
                        table.insert(ids, at + 1, id)
                        Apply(ids)
                    end
                end,
            }
            if mode == "add" and IndexOf(Ids(), id) then
                entry.kind = "check"
                entry.checked = true
            end
            entries[#entries + 1] = entry
        end
    end
    menuState.menu:ShowFlyout(level, parentRow, entries)
end

local function OpenProgressGroups(parentRow, mode, level)
    local groups = {
        { id = "raids", label = RAIDS },
        { id = "mythic", label = L["SUBTAB_MYTHICPLUS"] },
        { id = "other", label = OTHER },
    }
    local fields = ns.Fields:InCategory("progress")
    local entries = {}
    for i = 1, #groups do
        local groupId = groups[i].id
        local count = 0
        for j = 1, #fields do
            if ProgressGroup(fields[j]) == groupId then
                count = count + 1
            end
        end
        if count > 0 then
            entries[#entries + 1] = {
                kind = "submenu",
                label = groups[i].label,
                flyoutLevel = level + 1,
                openSub = function(row)
                    OpenFieldList(row, mode, "progress", level + 1, groupId)
                end,
            }
        end
    end
    menuState.menu:ShowFlyout(level, parentRow, entries)
end

local function OpenCategoryList(parentRow, mode, level)
    if ns.Fields.RegisterRosterColumns then
        ns.Fields:RegisterRosterColumns()
    end
    local entries = {}
    local cats = ns.Fields:Categories()
    for i = 1, #cats do
        local cat = cats[i]
        local fields = ns.Fields:InCategory(cat.id)
        if #fields > 0 then
            local catId = cat.id
            entries[#entries + 1] = {
                kind = "submenu",
                label = cat.label(),
                flyoutLevel = level + 1,
                openSub = function(row)
                    if catId == "progress" then
                        OpenProgressGroups(row, mode, level + 1)
                    else
                        OpenFieldList(row, mode, catId, level + 1)
                    end
                end,
            }
        end
    end
    menuState.menu:ShowFlyout(level, parentRow, entries)
end

local function BuildRootEntries()
    local fieldId = menuState.fieldId
    local lead
    local remove
    local change

    if fieldId == "name" then
        lead = {}
        local function addStyle(style, text)
            lead[#lead + 1] = {
                kind = "check",
                label = text,
                checked = ns.Fields:NameStyle() == style,
                flyoutLevel = 1,
                action = function()
                    ns.Fields:SetNameStyle(style)
                    RefreshRows()
                end,
            }
        end
        addStyle("name", NAME)
        addStyle("nameServer", L["COL_MENU_NAME_SERVER"])
        addStyle("serverName", L["COL_MENU_SERVER_NAME"])
        addStyle("nameSmall", L["COL_MENU_NAME_SMALL"])
        lead[#lead + 1] = {
            kind = "check",
            label = L["COL_MENU_CLASS_COLOR"],
            checked = ns.Fields:NameUsesClassColor(),
            flyoutLevel = 1,
            action = function()
                ns.Fields:SetNameClassColor(not ns.Fields:NameUsesClassColor())
                RefreshRows()
            end,
        }
    elseif fieldId then
        remove = function()
            local ids = Ids()
            local at = IndexOf(ids, fieldId)
            if at then
                table.remove(ids, at)
                Apply(ids)
            end
        end
        change = {
            kind = "submenu",
            label = L["COL_MENU_CHANGE"],
            openSub = function(row)
                OpenCategoryList(row, "change", 1)
            end,
        }
    end

    return {
        lead = lead,
        remove = remove,
        change = change,
        add = {
            kind = "submenu",
            label = L["COL_MENU_ADD"],
            openSub = function(row)
                OpenCategoryList(row, "add", 1)
            end,
        },
    }
end

local function SummarySetIds(ids)
    ns.Fields:SetSummaryIds(ids)
    local tab = SummaryTab()
    if not tab or not tab.dataTable then
        return
    end
    if tab.scrollContent then
        OneWoW_GUI:ClearDataRows(tab.scrollContent)
    end
    tab.dataTable:ClearRows()
    local cols = ns.Fields:SummaryColumnDefs()
    tab.columnsConfig = cols
    tab.dataTable:SetColumns(cols)
end

function ns.UI.RosterColumnMenuEntries(fieldId, menu, hooks)
    hooks = hooks or {}
    if fieldId == "expand" then
        fieldId = nil
    end
    menuState.fieldId = fieldId
    menuState.menu = menu
    menuState.getIds = hooks.getIds or function()
        return ns.Fields:SummaryIds()
    end
    menuState.setIds = hooks.setIds or SummarySetIds
    menuState.refresh = hooks.refresh
    return BuildRootEntries()
end

function ns.UI.SummaryColumnMenuEntries(fieldId, menu)
    return ns.UI.RosterColumnMenuEntries(fieldId, menu, {
        getIds = function()
            return ns.Fields:SummaryIds()
        end,
        setIds = SummarySetIds,
    })
end
