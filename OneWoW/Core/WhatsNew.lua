local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

-- ============================================================================
-- What's New dialog
-- ============================================================================
-- Left: installed addons (core, then the feature catalog). Right: that
-- addon's version, its R7 notes, and every changelog line for this cycle.
-- Account map whatsNewSeen stores the TOC version last dismissed per addon.
-- Checking the box writes every installed addon's current version. A later
-- patch on any one addon clears that match and auto-shows, opened on the
-- addon that changed. Home force-opens via Show(true).
-- ============================================================================

local WhatsNew = {}
ns.WhatsNew = WhatsNew

local activeDialog = nil
local ROW_H = 40

local function AddonEntry(addon)
    local data = ns.WhatsNewData
    local byAddon = data and data.byAddon
    local entry = byAddon and byAddon[addon]
    if type(entry) == "table" then
        return entry
    end
    return nil
end

local function NotesFor(addon)
    local entry = AddonEntry(addon)
    local notes = entry and entry.notes
    if type(notes) == "table" then
        return notes
    end
    return {}
end

local function ChangesFor(addon)
    local entry = AddonEntry(addon)
    local changes = entry and entry.changes
    if type(changes) == "table" then
        return changes
    end
    return {}
end

local function ListAddons()
    local L = ns.L
    local list = {
        {
            addon = "OneWoW",
            label = L["ADDON_TITLE"],
            version = ns:GetAddonVersion("OneWoW") or "",
        },
    }
    for _, entry in ipairs(ns.FirstRun.CATALOG) do
        local addon = entry.addonName
        if C_AddOns.DoesAddOnExist(addon) then
            list[#list + 1] = {
                addon = addon,
                label = L[entry.labelKey],
                version = ns:GetAddonVersion(addon) or "",
            }
        end
    end
    return list
end

--- Seen-version map. The first read copies a legacy single-version dismiss
--- onto every addon installed at that moment, so an old "don't show" does
--- not reopen the dialog for the whole suite.
---@return table
local function SeenMap()
    local g = ns.db.global
    if g.whatsNewSeen == nil then
        g.whatsNewSeen = {}
        local core = ns:GetAddonVersion("OneWoW") or ""
        if type(g.whatsNewDismissedVersion) == "string"
            and g.whatsNewDismissedVersion ~= ""
            and g.whatsNewDismissedVersion == core then
            for _, row in ipairs(ListAddons()) do
                if row.version ~= "" and row.version ~= "Unknown" then
                    g.whatsNewSeen[row.addon] = row.version
                end
            end
        end
    end
    return g.whatsNewSeen
end

local function VersionChanged(row, seen)
    if row.version == "" or row.version == "Unknown" then
        return false
    end
    return seen[row.addon] ~= row.version
end

--- First installed addon whose TOC version is not the dismissed one.
---@return string|nil addonName
function WhatsNew:FirstChanged()
    local seen = SeenMap()
    for _, row in ipairs(ListAddons()) do
        if VersionChanged(row, seen) then
            return row.addon
        end
    end
end

--- Auto-show when any installed addon is newer than the version last dismissed.
---@return boolean
function WhatsNew:ShouldAutoShow()
    return self:FirstChanged() ~= nil
end

local function ApplyDismissPreference(checkbox)
    if not checkbox then
        return
    end
    local seen = SeenMap()
    local rows = ListAddons()
    if checkbox:GetChecked() then
        for _, row in ipairs(rows) do
            if row.version ~= "" and row.version ~= "Unknown" then
                seen[row.addon] = row.version
            end
        end
    else
        -- Leave a version that is already behind. Clear only a version that
        -- matches, so unchecking brings the dialog back next login.
        for _, row in ipairs(rows) do
            if seen[row.addon] == row.version then
                seen[row.addon] = nil
            end
        end
    end
end

local function BuildDialog()
    local L = ns.L
    local preferenceApplied = false
    local selected = nil
    local relayoutFn
    local result

    local function FinishDialog()
        if preferenceApplied then
            return
        end
        preferenceApplied = true
        ApplyDismissPreference(result and result.checkbox)
    end

    result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_WhatsNew",
        title = L["HOME_WHATS_NEW"],
        width = 760,
        height = 520,
        movable = true,
        showBrand = true,
        buttons = {
            {
                text = CLOSE,
                onClick = function(dialog)
                    dialog:Hide()
                end,
            },
        },
        relayout = function()
            if relayoutFn then
                relayoutFn()
            end
        end,
    })

    local body = result.contentFrame
    local gap = OneWoW_GUI:GetSpacing("SM")
    local listPanel = OneWoW_GUI:CreateFrame(body, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        shadow = false,
    })
    listPanel:SetPoint("TOPLEFT", body, "TOPLEFT", gap, -gap)
    listPanel:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", gap, gap)
    listPanel:SetWidth(220)

    local detailPanel = OneWoW_GUI:CreateFrame(body, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        shadow = false,
    })
    detailPanel:SetPoint("TOPLEFT", listPanel, "TOPRIGHT", gap, 0)
    detailPanel:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -gap, gap)

    local _, listChild = OneWoW_GUI:CreateScrollFrame(listPanel, { name = "OneWoW_WhatsNewList" })
    local _, detailChild = OneWoW_GUI:CreateScrollFrame(detailPanel, { name = "OneWoW_WhatsNewDetail" })

    local rows = {}
    local detailTitle = OneWoW_GUI:CreateFS(detailChild, 16)
    detailTitle:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(detailTitle, "text", "ACCENT_PRIMARY")
    local detailVersion = OneWoW_GUI:CreateFS(detailChild, 12)
    detailVersion:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(detailVersion, "text", "TEXT_SECONDARY")
    local blocks = {}

    local function AcquireBlock()
        for _, block in ipairs(blocks) do
            if not block._used then
                block._used = true
                block.title:Show()
                block.body:Show()
                return block
            end
        end
        local block = { _used = true }
        block.title = OneWoW_GUI:CreateFS(detailChild, 14)
        block.title:SetJustifyH("LEFT")
        block.title:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(block.title, "text", "TEXT_PRIMARY")
        block.body = OneWoW_GUI:CreateFS(detailChild, 12)
        block.body:SetJustifyH("LEFT")
        block.body:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(block.body, "text", "TEXT_SECONDARY")
        blocks[#blocks + 1] = block
        return block
    end

    local function PaintBlock(block, kind)
        block.kind = kind
        if kind == "line" then
            block.title:Hide()
            block.body:Show()
            OneWoW_GUI:BindThemeColor(block.body, "text", "TEXT_PRIMARY")
        elseif kind == "heading" then
            block.title:Show()
            block.body:Hide()
            OneWoW_GUI:BindThemeColor(block.title, "text", "ACCENT_PRIMARY")
        else
            block.title:Show()
            block.body:Show()
            OneWoW_GUI:BindThemeColor(block.title, "text", "TEXT_PRIMARY")
            OneWoW_GUI:BindThemeColor(block.body, "text", "TEXT_SECONDARY")
        end
    end

    local function HideBlocks()
        for _, block in ipairs(blocks) do
            if not block._used then
                block.title:Hide()
                block.body:Hide()
            end
        end
    end

    local function PaintRow(row, on)
        OneWoW_GUI:BindThemeColor(row, "bg", on and "BG_ACTIVE" or "BG_PRIMARY")
        OneWoW_GUI:BindThemeColor(row.label, "text", on and "TEXT_ACCENT" or "TEXT_PRIMARY")
    end

    local function LayoutDetail(row)
        local width = detailChild:GetWidth() or 0
        if width < 40 then width = 280 end
        local textW = width - 24
        detailTitle:ClearAllPoints()
        detailTitle:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 12, -12)
        detailTitle:SetWidth(textW)
        detailVersion:ClearAllPoints()
        detailVersion:SetPoint("TOPLEFT", detailTitle, "BOTTOMLEFT", 0, -4)
        detailVersion:SetWidth(textW)
        local y = -12 - (detailTitle:GetStringHeight() or 16) - 4 - (detailVersion:GetStringHeight() or 14) - 12
        for _, block in ipairs(blocks) do
            if block._used then
                if block.kind == "line" then
                    block.body:ClearAllPoints()
                    block.body:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 12, y)
                    block.body:SetWidth(textW)
                    local bodyH = block.body:GetStringHeight() or 14
                    y = y - bodyH - 8
                elseif block.kind == "heading" then
                    block.title:ClearAllPoints()
                    block.title:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 12, y)
                    block.title:SetWidth(textW)
                    local titleH = block.title:GetStringHeight() or 14
                    y = y - titleH - 8
                else
                    block.title:ClearAllPoints()
                    block.title:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 12, y)
                    block.title:SetWidth(textW)
                    local titleH = block.title:GetStringHeight() or 14
                    y = y - titleH - 4
                    block.body:ClearAllPoints()
                    block.body:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 12, y)
                    block.body:SetWidth(textW)
                    local bodyH = block.body:GetStringHeight() or 14
                    y = y - bodyH - 12
                end
            end
        end
        local h = math.max(40, math.abs(y) + 8)
        if math.abs((detailChild:GetHeight() or 0) - h) > 0.5 then
            detailChild:SetHeight(h)
        end
    end

    local function ShowAddon(addon)
        selected = addon
        local seen = SeenMap()
        local picked
        for _, row in ipairs(rows) do
            local on = row.addon == addon
            PaintRow(row, on)
            if on then
                picked = row.info
            end
        end
        if not picked then
            return
        end
        detailTitle:SetText(picked.label)
        local version = picked.version
        if version == "" then version = "Unknown" end
        local versionLine = GAME_VERSION_LABEL .. " " .. version
        if VersionChanged(picked, seen) then
            versionLine = L["WHATS_NEW_UPDATED"] .. " - " .. versionLine
        end
        detailVersion:SetText(versionLine)
        for _, block in ipairs(blocks) do
            block._used = false
        end
        local notes = NotesFor(picked.addon)
        local changes = ChangesFor(picked.addon)
        if #notes == 0 and #changes == 0 then
            local block = AcquireBlock()
            PaintBlock(block, "heading")
            block.title:SetText(L["WHATS_NEW_NO_NOTES"])
            block._used = true
        else
            for _, note in ipairs(notes) do
                local block = AcquireBlock()
                PaintBlock(block, "note")
                block.title:SetText(L[note.titleKey] or note.titleKey)
                block.body:SetText(L[note.bodyKey] or note.bodyKey)
            end
            if #changes > 0 then
                local heading = AcquireBlock()
                PaintBlock(heading, "heading")
                heading.title:SetText(L["WHATS_NEW_ALL_CHANGES"])
                heading._used = true
                for _, key in ipairs(changes) do
                    local block = AcquireBlock()
                    PaintBlock(block, "line")
                    block.body:SetText("- " .. L[key])
                end
            end
        end
        HideBlocks()
        LayoutDetail(picked)
    end

    local function RebuildList(selectName)
        local list = ListAddons()
        local seen = SeenMap()
        local width = listChild:GetWidth() or 0
        if width < 40 then width = 190 end
        for i, info in ipairs(list) do
            local row = rows[i]
            if not row then
                row = OneWoW_GUI:CreateFrame(listChild, {
                    height = ROW_H,
                    backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
                    bgColor = "BG_PRIMARY",
                    shadow = false,
                })
                row:EnableMouse(true)
                row.label = OneWoW_GUI:CreateFS(row, 12)
                row.label:SetJustifyH("LEFT")
                row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -6)
                row.label:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -6)
                OneWoW_GUI:BindThemeColor(row.label, "text", "TEXT_PRIMARY")
                row.version = OneWoW_GUI:CreateFS(row, 10)
                row.version:SetJustifyH("LEFT")
                row.version:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -2)
                row.version:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -22)
                OneWoW_GUI:BindThemeColor(row.version, "text", "TEXT_SECONDARY")
                row:SetScript("OnMouseDown", function(myself)
                    ShowAddon(myself.addon)
                end)
                rows[i] = row
            end
            row.info = info
            row.addon = info.addon
            row:Show()
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", listChild, "TOPLEFT", 4, -((i - 1) * (ROW_H + 4) + 4))
            row:SetPoint("TOPRIGHT", listChild, "TOPRIGHT", -4, -((i - 1) * (ROW_H + 4) + 4))
            row.label:SetText(info.label)
            local ver = info.version
            if ver == "" then ver = "Unknown" end
            row.version:SetText(GAME_VERSION_LABEL .. " " .. ver)
            if VersionChanged(info, seen) then
                OneWoW_GUI:BindThemeColor(row.version, "text", "TEXT_WARNING")
            else
                OneWoW_GUI:BindThemeColor(row.version, "text", "TEXT_SECONDARY")
            end
        end
        for i = #list + 1, #rows do
            rows[i]:Hide()
        end
        listChild:SetHeight(#list * (ROW_H + 4) + 8)
        local pick = selectName
        if not pick then
            pick = list[1] and list[1].addon
        end
        ShowAddon(pick)
    end

    relayoutFn = function()
        if selected then
            ShowAddon(selected)
        end
    end

    result.checkbox = OneWoW_GUI:CreateCheckbox(result.frame, {
        label = L["WHATS_NEW_DONT_SHOW"],
        wrap = true,
        labelMaxWidth = 280,
    })
    result.checkbox:SetPoint("BOTTOMLEFT", result.frame, "BOTTOMLEFT", 12, 10)

    local releaseBtn = OneWoW_GUI:CreateFitTextButton(result.frame, {
        text = L["WHATS_NEW_RELEASE_NOTES_BTN"],
        height = 28,
        minWidth = 80,
        onClick = function()
            OneWoW_GUI:ShowCopyURLDialog(L["WHATS_NEW_RELEASE_NOTES_BTN"], L["WHATS_NEW_URL"])
        end,
    })
    if result.buttons[1] then
        releaseBtn:SetPoint("RIGHT", result.buttons[1], "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    end
    result.releaseNotesButton = releaseBtn

    result.frame:HookScript("OnHide", function()
        FinishDialog()
    end)

    function result:Refresh(selectName)
        preferenceApplied = false
        local changed = WhatsNew:FirstChanged()
        result.checkbox:SetChecked(changed == nil)
        RebuildList(selectName or changed)
    end

    listChild:HookScript("OnSizeChanged", function()
        if selected then
            ShowAddon(selected)
        end
    end)
    detailChild:HookScript("OnSizeChanged", function()
        if selected then
            LayoutDetail()
        end
    end)

    return result
end

--- Show the What's New dialog.
---@param force boolean|nil when true, skip the auto-show gate (Home button)
function WhatsNew:Show(force)
    if not force and not self:ShouldAutoShow() then
        return
    end

    if not activeDialog then
        activeDialog = BuildDialog()
    end

    if activeDialog.frame:IsShown() then
        activeDialog.frame:Raise()
        return
    end

    activeDialog:Refresh(self:FirstChanged())
    activeDialog.frame:Show()
    activeDialog.frame:Raise()
end

--- Login-path entry: skip when FirstRun wizard still pending.
function WhatsNew:TryAutoShow()
    if ns.FirstRun:ShouldShowWizard() then
        return
    end
    self:Show(false)
end
--- Hide the What's New dialog if open.
function WhatsNew:Hide()
    if activeDialog and activeDialog.frame then
        activeDialog.frame:Hide()
    end
end
