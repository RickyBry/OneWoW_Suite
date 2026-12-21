local ADDON_NAME, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L
local function GetDB()
    return ns:GetDB()
end

local function GetController()
    return ns.CategoryController
end

local function HasBaganator()
    return rawget(_G, "BAGANATOR_CONFIG") ~= nil
end

local db = setmetatable({}, {
    __index = function(_, key)
        local liveDB = GetDB()
        return liveDB and liveDB[key]
    end,
    __newindex = function(_, key, value)
        local liveDB = GetDB()
        if liveDB then
            liveDB[key] = value
        end
    end,
})

local Categories = ns.Categories
local SD = ns.SectionDefaults
local CategoryOrigin = ns.CategoryOrigin

local max, floor = math.max, math.floor
local pairs, ipairs = pairs, ipairs
local strtrim = strtrim
local tonumber, format = tonumber, format
local tinsert = tinsert
local C_Timer = C_Timer
local GameTooltip = GameTooltip

local CatMgrUI = ns.CategoryManagerUI

function CatMgrUI.BuildImportBar(actionBar)
    -- ---- Import / Export / Undo ----
    local Backup = ns.ImportExport and ns.ImportExport.Backup
    local Serializer = ns.ImportExport and ns.ImportExport.Serializer
    local Planner = ns.ImportExport and ns.ImportExport.Planner
    local ImportPreview = ns.ImportPreview
    local CopyPaste = OneWoW.CopyPaste

    -- Undo (icon-only) pinned to the far right
    local undoBtn = OneWoW_GUI:CreateIconButton(actionBar, {
        atlas = "common-icon-undo",
        size = 22,
    })
    undoBtn:SetPoint("RIGHT", actionBar, "RIGHT", -6, 0)
    local undoTex = undoBtn.icon or undoBtn:GetNormalTexture()
    local function refreshUndoBtn()
        if Backup and Backup:HasBackup(GetDB()) then
            undoBtn:Enable()
            undoTex:SetDesaturated(false)
        else
            undoBtn:Disable()
            undoTex:SetDesaturated(true)
        end
    end
    undoBtn:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_BOTTOMRIGHT")
        if myself:IsEnabled() then
            GameTooltip:SetText(L["IMPORT_UNDO_TOOLTIP"])
        else
            GameTooltip:SetText(L["IMPORT_UNDO_TOOLTIP_DISABLED"])
        end
        GameTooltip:Show()
    end)
    undoBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    undoBtn:SetScript("OnClick", function()
        if not Backup or not Backup:HasBackup(GetDB()) then return end
        if not CatMgrUI._undoImportConfirm then
            CatMgrUI._undoImportConfirm = OneWoW_GUI:CreateConfirmDialog({
                name = "OneWoW_BagsUndoImport",
                title = L["IMPORT_UNDO_TOOLTIP"],
                message = L["IMPORT_UNDO_CONFIRM"],
                buttons = {
                    {
                        text = YES,
                        onClick = function(dialog)
                            dialog:Hide()
                            if not Backup then return end
                            Backup:Restore(GetDB(), GetController())
                            Backup:Clear(GetDB())
                            refreshUndoBtn()
                            print("|cFFFFD100" .. L["ADDON_CHAT_PREFIX"] .. "|r " .. (L["IMPORT_UNDO_SUCCESS"]))
                        end,
                    },
                    { text = NO, onClick = function(dialog) dialog:Hide() end },
                },
            })
        end
        CatMgrUI._undoImportConfirm.frame:Show()
    end)

    -- Export button (right of undo)
    local exportBtn = OneWoW_GUI:CreateFitTextButton(actionBar, { text = L["EXPORT_LABEL"], height = 24 })
    exportBtn:SetPoint("RIGHT", undoBtn, "LEFT", -6, 0)
    exportBtn:SetScript("OnClick", function()
        if not Serializer then return end
        local title = L["EXPORT_DIALOG_TITLE"]
        local payload = Serializer:Encode(Serializer:BuildExport(GetDB()))
        CopyPaste:Copy(title, payload, { readOnly = true, frameStrata = "FULLSCREEN_DIALOG" })
    end)

    -- Import pulldown (right of export button)
    local importDropdown = OneWoW_GUI:CreateDropdown(actionBar, {
        text   = L["IMPORT_FROM_LABEL"],
        width  = 160,
        height = 24,
    })
    importDropdown:SetPoint("RIGHT", exportBtn, "LEFT", -6, 0)

    local function doOpenPreview(plan)
        if not plan or not ImportPreview then return end
        ImportPreview:Show(plan, GetController(), GetDB())
    end

    OneWoW_GUI:AttachFilterMenu(importDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            local bagAvailable = HasBaganator()
            local tsm = ns.TSMIntegration
            local tsmAvailable = tsm and tsm.IsAvailable and tsm:IsAvailable()
            local anyDirect = false
            if bagAvailable then
                tinsert(items, { value = "baganator_direct", text = L["IMPORT_SRC_BAGANATOR_DIRECT"] })
                anyDirect = true
            end
            if tsmAvailable then
                tinsert(items, { value = "tsm_direct", text = L["IMPORT_SRC_TSM_DIRECT"] })
                anyDirect = true
            end
            if anyDirect then
                tinsert(items, { type = "divider" })
            end
            tinsert(items, { value = "onewow_string",    text = L["IMPORT_SRC_ONEWOW_PASTE"] })
            tinsert(items, { value = "baganator_string", text = L["IMPORT_SRC_BAGANATOR_PASTE"] })
            return items
        end,
        onSelect = function(value)
            if value == "baganator_direct" then
                if not HasBaganator() then
                    print("|cFFFFD100" .. L["ADDON_CHAT_PREFIX"] .. "|r "
                        .. (L["IMPORT_NOT_AVAILABLE_TOOLTIP"]))
                    return
                end
                doOpenPreview(Planner:FromBaganatorDirect(GetDB()))
            elseif value == "tsm_direct" then
                local tsm = ns.TSMIntegration
                if not tsm or not tsm:IsAvailable() then
                    print("|cFFFFD100" .. L["ADDON_CHAT_PREFIX"] .. "|r "
                        .. (L["IMPORT_NOT_AVAILABLE_TOOLTIP"]))
                    return
                end
                doOpenPreview(Planner:FromTsmDirect(GetDB(), { tsmPrefix = true }))
            elseif value == "onewow_string" then
                local title = L["IMPORT_DIALOG_TITLE"]
                CopyPaste:Paste(title, function(text)
                    doOpenPreview(Planner:FromOneWowString(text, GetDB()))
                end, { frameStrata = "FULLSCREEN_DIALOG" })
            elseif value == "baganator_string" then
                local title = L["IMPORT_DIALOG_TITLE"]
                CopyPaste:Paste(title, function(text)
                    doOpenPreview(Planner:FromBaganatorString(text, GetDB()))
                end, { frameStrata = "FULLSCREEN_DIALOG" })
            end
        end,
    })

    actionBar:HookScript("OnShow", refreshUndoBtn)
    refreshUndoBtn()
    CatMgrUI.RefreshUndoButton = refreshUndoBtn

    -- Find & Fix (orphaned category data) — left of Import dropdown
    local ConfigCleanup = ns.ImportExport and ns.ImportExport.ConfigCleanup
    local CleanupPreview = ns.CleanupPreview

    local findFixBtn = OneWoW_GUI:CreateAtlasIconButton(actionBar, {
        atlas = "communities-icon-searchmagnifyingglass",
        width = 22,
        height = 22,
    })
    findFixBtn:SetPoint("RIGHT", importDropdown, "LEFT", -6, 0)
    findFixBtn:SetScript("OnClick", function()
        if not ConfigCleanup then return end
        local report = ConfigCleanup:Scan(GetDB())
        if not report.hasIssues then
            print("|cFFFFD100" .. L["ADDON_CHAT_PREFIX"] .. "|r " .. L["CLEANUP_PREVIEW_NONE"])
            return
        end
        if CleanupPreview then
            CleanupPreview:Show(report, GetController(), GetDB())
        end
    end)
    findFixBtn:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:SetText(L["CLEANUP_FIND_FIX_TOOLTIP"], 1, 1, 1)
        GameTooltip:Show()
    end)
    findFixBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

end
