-- ============================================================================
-- Icon Designer Review
-- ============================================================================
-- Debug list of every Icon Designer launcher. Click a row to open that screen.
-- Keep / Delete writes the choice to SavedVariables. This panel does not
-- remove any launcher.
-- ============================================================================

local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local DB = OneWoW_GUI.DB

local Review = {}
ns.IconDesignerReview = Review

local dialog
local scrollFrame
local listHost
local statusFS
local countFS
local filterDrop
local filterText
local filter = "all"
local rows = {}
local rebuilding = false
local Rebuild

local PRELOAD = {
    "OneWoW_Notes",
    "OneWoW_Trackers",
    "OneWoW_QoL",
    "OneWoW_Bags",
    "OneWoW_Mail",
    "OneWoW_ShoppingList",
}

local function Preload()
    for i = 1, #PRELOAD do
        OneWoW:EnsureLoaded(PRELOAD[i])
    end
end

local function Shared()
    return OneWoW.Locale:GetTable("shared")
end

local function Scope(addon, scope)
    return OneWoW.Locale:GetTable(scope or addon)
end

local function Join(a, b)
    return a .. " - " .. b
end

local function Store()
    return DB:Ensure(ns.db, "global", "iconDesignerReview")
end

local function Mark(id)
    return Store()[id]
end

local function SetMark(id, value)
    Store()[id] = value
end

local function Hub(moduleName, subTab)
    OneWoW.UI:Show(moduleName, subTab)
end

local function NotesTab(tabName)
    OneWoW:EnsureLoaded("OneWoW_Notes")
    Hub("notes", tabName)
    OneWoW_Notes_API.SelectFirstInTab(tabName)
end

local function QoLFeature(moduleId)
    OneWoW:EnsureLoaded("OneWoW_QoL")
    OneWoW_QoL_API.SelectFeature(moduleId)
end

local function Hint(key)
    if statusFS then
        statusFS:SetText(ns.L[key])
    end
end

local ENTRIES = {
    {
        id = "core.searchshortcuts",
        addon = function() return ns.L["ADDON_TITLE"] end,
        tab = function() return ns.L["SEARCH_SHORTCUTS_SUBTAB"] end,
        location = function() return Shared()["ICON_DESIGNER"] end,
        does = "DEBUG_IDR_DOES_SHORTCUT",
        open = function()
            Hub("settings", "searchshortcuts")
            Hint("DEBUG_IDR_HINT_SHORTCUT")
        end,
    },
    {
        id = "core.debug",
        addon = function() return ns.L["ADDON_TITLE"] end,
        tab = function() return ns.L["DEBUG_PANEL_TITLE"] end,
        location = function() return Shared()["ICON_DESIGNER"] end,
        does = "DEBUG_IDR_DOES_STANDALONE",
        open = function()
            ns.DebugPanel:Show()
        end,
    },
}

local function AddNotes()
    local function Notes()
        return Scope("OneWoW_Notes", "OneWoW_Notes")
    end
    local function notesAddon()
        return Notes()["ADDON_TITLE_SHORT"]
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "notes.add",
        addon = notesAddon,
        tab = function() return Notes()["TAB_NOTES"] end,
        location = function() return Notes()["DIALOG_ADD_NOTE_TITLE"] end,
        does = "DEBUG_IDR_DOES_NOTE",
        open = function()
            NotesTab("notes")
            Hint("DEBUG_IDR_HINT_ADD_NOTE")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "notes.properties",
        addon = notesAddon,
        tab = function() return Notes()["TAB_NOTES"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_NOTE_PROPS"] end,
        does = "DEBUG_IDR_DOES_NOTE",
        open = function()
            NotesTab("notes")
            Hint("DEBUG_IDR_HINT_NOTE_PROPS")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "notes.todo",
        addon = notesAddon,
        tab = function() return Notes()["TAB_NOTES"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_TODO"] end,
        does = "DEBUG_IDR_DOES_TODO",
        open = function() NotesTab("notes") end,
    }
    local cats = {
        { "notes", "TAB_NOTES" },
        { "players", "TAB_PLAYERS" },
        { "npcs", "TAB_NPCS" },
        { "zones", "TAB_ZONES" },
        { "items", "TAB_ITEMS" },
        { "collectibles", "TAB_COLLECTIBLES" },
    }
    for i = 1, #cats do
        local spec = cats[i]
        ENTRIES[#ENTRIES + 1] = {
            id = "notes.cat." .. spec[1],
            addon = notesAddon,
            tab = function() return Notes()[spec[2]] end,
            location = function() return Notes()["CATMGR_TITLE"] end,
            does = "DEBUG_IDR_DOES_CATEGORY",
            open = function()
                NotesTab(spec[1])
                Hint("DEBUG_IDR_HINT_NOTE_CAT")
            end,
        }
    end
    local details = {
        { "players", "TAB_PLAYERS" },
        { "npcs", "TAB_NPCS" },
        { "zones", "TAB_ZONES" },
        { "items", "TAB_ITEMS" },
        { "collectibles", "TAB_COLLECTIBLES" },
    }
    for i = 1, #details do
        local spec = details[i]
        ENTRIES[#ENTRIES + 1] = {
            id = "notes." .. spec[1],
            addon = notesAddon,
            tab = function() return Notes()[spec[2]] end,
            location = function() return Shared()["ICON_DESIGNER"] end,
            does = "DEBUG_IDR_DOES_NOTE",
            open = function() NotesTab(spec[1]) end,
        }
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "notes.zones.todo",
        addon = notesAddon,
        tab = function() return Notes()["TAB_ZONES"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_TODO"] end,
        does = "DEBUG_IDR_DOES_TODO",
        open = function() NotesTab("zones") end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "notes.waypin",
        addon = notesAddon,
        tab = function() return Notes()["TAB_WAYPINS"] end,
        location = function() return Notes()["WAYPINS_DIALOG_EDIT"] end,
        does = "DEBUG_IDR_DOES_PIN",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_Notes")
            if not OneWoW_Notes_API.IsWayPinsEnabled() then
                Hint("DEBUG_IDR_HINT_WAYPINS_OFF")
                return
            end
            Hub("notes", "waypins")
            OneWoW_Notes_API.OpenWayPinEditor()
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "notes.packlook",
        addon = notesAddon,
        tab = function() return Notes()["TAB_WAYPINS"] end,
        location = function() return Notes()["WAYPINS_PACK_LOOK"] end,
        does = "DEBUG_IDR_DOES_PACK",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_Notes")
            Hub("notes", "waypins")
            Hint("DEBUG_IDR_HINT_PACK_LOOK")
        end,
    }
end

local function AddTrackers()
    local function TR()
        return Scope("OneWoW_Trackers", "OneWoW_Trackers")
    end
    local function addon()
        return TR()["ADDON_TITLE_SHORT"]
    end
    local function openList()
        OneWoW:EnsureLoaded("OneWoW_Trackers")
        OneWoW_Trackers_API.Show()
        OneWoW_Trackers_API.SelectFirstList()
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "tr.editlist",
        addon = addon,
        tab = function() return TR()["TAB_TRACKER"] end,
        location = function() return TR()["TRACKER_EDIT_LIST"] end,
        does = "DEBUG_IDR_DOES_TRACKER_LIST",
        open = function()
            openList()
            Hint("DEBUG_IDR_HINT_EDIT_LIST")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "tr.section.dialog",
        addon = addon,
        tab = function() return TR()["TAB_TRACKER"] end,
        location = function() return TR()["TRACKER_EDIT_SECTION"] end,
        does = "DEBUG_IDR_DOES_TRACKER_SECTION",
        open = function()
            openList()
            Hint("DEBUG_IDR_HINT_EDIT_SECTION")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "tr.section.menu",
        addon = addon,
        tab = function() return TR()["TAB_TRACKER"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_SECTION_MENU"] end,
        does = "DEBUG_IDR_DOES_TRACKER_SECTION",
        open = function()
            openList()
            Hint("DEBUG_IDR_HINT_RIGHT_CLICK")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "tr.step.dialog",
        addon = addon,
        tab = function() return TR()["TAB_TRACKER"] end,
        location = function() return TR()["TRACKER_EDIT_STEP"] end,
        does = "DEBUG_IDR_DOES_TRACKER_STEP",
        open = function()
            openList()
            Hint("DEBUG_IDR_HINT_EDIT_STEP")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "tr.step.menu",
        addon = addon,
        tab = function() return TR()["TAB_TRACKER"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_STEP_MENU"] end,
        does = "DEBUG_IDR_DOES_TRACKER_STEP",
        open = function()
            openList()
            Hint("DEBUG_IDR_HINT_RIGHT_CLICK")
        end,
    }
end

local function AddQoL()
    local function QoL()
        return Scope("OneWoW_QoL", "OneWoW_QoL")
    end
    local function addon()
        return QoL()["ADDON_TITLE_SHORT"]
    end
    local function Mod(scope)
        return Scope("OneWoW_QoL", scope)
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "qol.cursor.marker",
        addon = addon,
        tab = function() return QoL()["TAB_FEATURES"] end,
        location = function()
            local M = Mod("OneWoW_QoL.cursorenhancer")
            return Join(M["CURSORENHANCER_SECTION_GLOBAL"], M["CURSORENHANCER_THING_MARKER"])
        end,
        does = "DEBUG_IDR_DOES_CURSOR",
        open = function() QoLFeature("cursorenhancer") end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "qol.overlays.upgrade",
        addon = addon,
        tab = function() return QoL()["OVERLAYS_SUBTAB"] end,
        location = function() return Shared()["OVR_UPGRADE_TITLE"] end,
        does = "DEBUG_IDR_DOES_OVERLAY",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_QoL")
            Hub("qol", "overlays")
            Hint("DEBUG_IDR_HINT_OVERLAY_UPGRADE")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "qol.overlays.user",
        addon = addon,
        tab = function() return QoL()["OVERLAYS_SUBTAB"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_USER_OVERLAY"] end,
        does = "DEBUG_IDR_DOES_OVERLAY",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_QoL")
            Hub("qol", "overlays")
            Hint("DEBUG_IDR_HINT_OVERLAY_USER")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "qol.iconbrowser",
        addon = addon,
        tab = function() return Mod("OneWoW_QoL.iconbrowser")["ICONBROWSER_TITLE"] end,
        location = function() return MACROS end,
        does = "DEBUG_IDR_DOES_BLIZZARD",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_QoL")
            OneWoW:EnsureLoaded("Blizzard_MacroUI")
            MacroFrame_Show()
            Hint("DEBUG_IDR_HINT_MACROS")
        end,
    }
end

local function AddBags()
    local function Bags()
        return Scope("OneWoW_Bags", "OneWoW_Bags")
    end
    local function addon()
        return Bags()["ADDON_TITLE"]
    end
    local function openMgr()
        OneWoW:EnsureLoaded("OneWoW_Bags")
        OneWoW_Bags_API.Show()
        OneWoW_Bags_API.OpenCategoryManager()
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "bags.section",
        addon = addon,
        tab = function() return Bags()["CATEGORY_MANAGER_TITLE"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_SECTION"] end,
        does = "DEBUG_IDR_DOES_BAG_SECTION",
        open = openMgr,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "bags.category",
        addon = addon,
        tab = function() return Bags()["CATEGORY_MANAGER_TITLE"] end,
        location = function() return CATEGORY end,
        does = "DEBUG_IDR_DOES_BAG_CATEGORY",
        open = openMgr,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "bags.group",
        addon = addon,
        tab = function() return Bags()["CATEGORY_MANAGER_TITLE"] end,
        location = function() return ns.L["DEBUG_IDR_LOC_GROUP"] end,
        does = "DEBUG_IDR_DOES_BAG_GROUP",
        open = function()
            openMgr()
            Hint("DEBUG_IDR_HINT_GROUP_BY")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "bags.banktab",
        addon = addon,
        tab = function() return BANK end,
        location = function() return SETTINGS end,
        does = "DEBUG_IDR_DOES_BANK_TAB",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_Bags")
            OneWoW_Bags_API.ShowBankView()
            Hint("DEBUG_IDR_HINT_BANK_TAB")
        end,
    }
end

local function AddMail()
    local function Mail()
        return Scope("OneWoW_Mail", "OneWoW_Mail")
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "mail.shipment",
        addon = function() return Mail()["ADDON_TITLE"] end,
        tab = function() return Shared()["TAB_SHIPMENTS"] end,
        location = function() return Shared()["ICON_DESIGNER"] end,
        does = "DEBUG_IDR_DOES_SHIPMENT",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_Mail")
            OneWoW_Mail_API.ShowTab("shipments")
            Hint("DEBUG_IDR_HINT_SHIPMENT")
        end,
    }
end

local function AddShopping()
    local function SL()
        return Scope("OneWoW_ShoppingList", "OneWoW_ShoppingList")
    end
    local function addon()
        return SL()["OWSL_WINDOW_TITLE"]
    end
    ENTRIES[#ENTRIES + 1] = {
        id = "sl.list",
        addon = addon,
        tab = function() return SL()["OWSL_TAB_SHOPPING"] end,
        location = function() return SL()["OWSL_LIST_ICON"] end,
        does = "DEBUG_IDR_DOES_SHOP_LIST",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_ShoppingList")
            OneWoW_ShoppingList_API.ShowShopping()
            Hint("DEBUG_IDR_HINT_SHOP_LIST")
        end,
    }
    ENTRIES[#ENTRIES + 1] = {
        id = "sl.farm",
        addon = addon,
        tab = function() return Shared()["FARMING"] end,
        location = function() return SL()["OWSL_GROUP_ICON"] end,
        does = "DEBUG_IDR_DOES_FARM_GROUP",
        open = function()
            OneWoW:EnsureLoaded("OneWoW_ShoppingList")
            OneWoW_ShoppingList_API.ShowFarming()
            Hint("DEBUG_IDR_HINT_FARM")
        end,
    }
end

AddNotes()
AddTrackers()
AddQoL()
AddBags()
AddMail()
AddShopping()

local function StatusText(id)
    local mark = Mark(id)
    if mark == "keep" then
        return Shared()["KEEP"]
    end
    if mark == "delete" then
        return DELETE
    end
    return ns.L["DEBUG_IDR_UNMARKED"]
end

local function MatchesFilter(id)
    local mark = Mark(id)
    if filter == "keep" then
        return mark == "keep"
    end
    if filter == "delete" then
        return mark == "delete"
    end
    if filter == "unmarked" then
        return mark ~= "keep" and mark ~= "delete"
    end
    return true
end

local function RefreshCounts()
    local keep, delete, unmarked = 0, 0, 0
    for i = 1, #ENTRIES do
        local mark = Mark(ENTRIES[i].id)
        if mark == "keep" then
            keep = keep + 1
        elseif mark == "delete" then
            delete = delete + 1
        else
            unmarked = unmarked + 1
        end
    end
    if countFS then
        countFS:SetText(string.format(ns.L["DEBUG_IDR_COUNTS"], keep, delete, unmarked))
    end
end

local function SyncListWidth()
    if not scrollFrame or not listHost then
        return 640
    end
    local width = scrollFrame:GetWidth()
    if not width or width < 80 then
        width = 640
    end
    listHost:SetWidth(width)
    return width
end

local function PaintMark(row, id)
    local mark = Mark(id)
    if mark == "keep" then
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED")
        row:SetFrameStyle({ background = { r, g, b }, hover = { r, g, b } })
        OneWoW_GUI:BindThemeColor(row.texts[3], "text", "TEXT_FEATURES_ENABLED")
        return
    end
    if mark == "delete" then
        local r, g, b = OneWoW_GUI:GetThemeColor("BTN_DANGER_BORDER")
        row:SetFrameStyle({ background = { r, g, b }, hover = { r, g, b } })
        OneWoW_GUI:BindThemeColor(row.texts[3], "text", "BTN_DANGER_BORDER")
        return
    end
    row:SetFrameStyle(nil)
    OneWoW_GUI:BindThemeColor(row.texts[3], "text", "TEXT_SECONDARY")
end

local function AcquireRow(index)
    local row = rows[index]
    if row then
        return row
    end
    row = OneWoW_GUI:CreateListingRow(listHost, {
        linesSize = 3,
        optionalIcons = {
            {
                id = "keep",
                iconTexture = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\_1wUsed\\edit.png",
                tint = true,
                tooltipTitle = Shared()["KEEP"],
                onClick = function(btn)
                    SetMark(btn.entryId, "keep")
                    Rebuild()
                end,
            },
            {
                id = "delete",
                iconTexture = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\_1wUsed\\trash.png",
                tint = true,
                tooltipTitle = DELETE,
                onClick = function(btn)
                    SetMark(btn.entryId, "delete")
                    Rebuild()
                end,
            },
        },
    })
    row:SetScript("OnClick", function(myself)
        local entry = myself.entry
        entry.open()
        if dialog then
            dialog:Raise()
        end
    end)
    rows[index] = row
    return row
end

Rebuild = function()
    if rebuilding or not listHost then
        return
    end
    rebuilding = true
    Preload()
    local width = SyncListWidth()
    local y = 0
    local shown = 0
    for i = 1, #ENTRIES do
        local entry = ENTRIES[i]
        if MatchesFilter(entry.id) then
            shown = shown + 1
            local row = AcquireRow(shown)
            row.entry = entry
            row.entryId = entry.id
            row.optionalIcons.keep.entryId = entry.id
            row.optionalIcons.delete.entryId = entry.id
            row:SetText(1, entry.addon() .. " | " .. entry.tab() .. " | " .. entry.location())
            row:SetText(2, ns.L[entry.does])
            row:SetText(3, StatusText(entry.id))
            PaintMark(row, entry.id)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", listHost, "TOPLEFT", 0, -y)
            row:SetWidth(width)
            row:Layout()
            row:Show()
            y = y + row:GetHeight() + 4
        end
    end
    for i = shown + 1, #rows do
        rows[i]:Hide()
    end
    listHost:SetHeight(math.max(y, 1))
    RefreshCounts()
    rebuilding = false
end

local function CopyDecisions()
    local lines = {}
    for i = 1, #ENTRIES do
        local entry = ENTRIES[i]
        local mark = Mark(entry.id)
        local keep = YES
        if mark == "delete" then
            keep = NO
        elseif mark ~= "keep" then
            keep = ns.L["DEBUG_IDR_UNMARKED"]
        end
        lines[#lines + 1] = entry.addon()
        lines[#lines + 1] = entry.tab() .. "{} " .. entry.location()
        lines[#lines + 1] = ns.L[entry.does]
        lines[#lines + 1] = Shared()["KEEP"] .. " = " .. keep
        lines[#lines + 1] = ""
    end
    ns.CopyPaste:Copy(ns.L["UITEST_COPY_TEXT"], table.concat(lines, "\n"), {
        readOnly = true,
        autoHide = false,
    })
end

local function Build(frame)
    local L = ns.L
    countFS = OneWoW_GUI:CreateFS(frame, 12)
    countFS:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -8)
    countFS:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(countFS, "text", "TEXT_SECONDARY")

    filterDrop, filterText = OneWoW_GUI:CreateDropdown(frame, {
        width = 160,
        height = 24,
        text = L["DEBUG_IDR_FILTER_ALL"],
    })
    filterDrop:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -12, -6)
    OneWoW_GUI:AttachFilterMenu(filterDrop, {
        searchable = false,
        menuWidth = 160,
        buildItems = function()
            return {
                { text = L["DEBUG_IDR_FILTER_ALL"], value = "all" },
                { text = L["DEBUG_IDR_UNMARKED"], value = "unmarked" },
                { text = Shared()["KEEP"], value = "keep" },
                { text = DELETE, value = "delete" },
            }
        end,
        onSelect = function(value, text)
            filter = value
            filterText:SetText(text)
            Rebuild()
        end,
        getActiveValue = function()
            return filter
        end,
    })

    statusFS = OneWoW_GUI:CreateFS(frame, 11)
    statusFS:SetPoint("TOPLEFT", countFS, "BOTTOMLEFT", 0, -6)
    statusFS:SetPoint("RIGHT", frame, "RIGHT", -12, 0)
    statusFS:SetJustifyH("LEFT")
    statusFS:SetWordWrap(true)
    statusFS:SetText(L["DEBUG_IDR_HINT"])
    OneWoW_GUI:BindThemeColor(statusFS, "text", "TEXT_MUTED")

    local scroll, content = OneWoW_GUI:CreateScrollFrame(frame, { name = "OneWoW_IconDesignerReviewScroll" })
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", statusFS, "BOTTOMLEFT", 0, -8)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 8)
    scrollFrame = scroll
    listHost = content

    local function Layout()
        Rebuild()
    end
    scroll:HookScript("OnShow", Layout)
    OneWoW_GUI:AddFontReflow(content, Layout)
    Layout()
end

function Review:Show()
    if dialog and dialog:IsShown() then
        dialog:Raise()
        Rebuild()
        return
    end
    if not dialog then
        local result = OneWoW_GUI:CreateDialog({
            name = "OneWoW_IconDesignerReview",
            title = ns.L["DEBUG_IDR_TITLE"],
            width = 760,
            height = 640,
            movable = true,
            showBrand = true,
            buttons = {
                {
                    text = ns.L["UITEST_COPY_TEXT"],
                    onClick = CopyDecisions,
                },
            },
        })
        dialog = result.frame
        Build(result.contentFrame)
        local function SavePosition()
            local g = ns.db.global
            g.iconDesignerReviewPosition = g.iconDesignerReviewPosition or {}
            OneWoW_GUI:SaveWindowPosition(dialog, g.iconDesignerReviewPosition)
        end
        dialog:HookScript("OnDragStop", SavePosition)
        dialog:HookScript("OnHide", SavePosition)
        result.titleBar:HookScript("OnDragStop", SavePosition)
        local saved = ns.db.global.iconDesignerReviewPosition
        if not saved or not OneWoW_GUI:RestoreWindowPosition(dialog, saved) then
            dialog:ClearAllPoints()
            dialog:SetPoint("CENTER")
        end
    end
    dialog:Show()
    dialog:Raise()
    rebuilding = false
    Rebuild()
    C_Timer.After(0, Rebuild)
end

SLASH_ONEWOW_ICONREVIEW1 = "/1wicons"
SlashCmdList["ONEWOW_ICONREVIEW"] = function()
    Review:Show()
end
