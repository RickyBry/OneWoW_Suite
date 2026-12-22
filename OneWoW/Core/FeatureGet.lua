-- OneWoW/Core/FeatureGet.lua
-- Home and Manage Features call this when a catalog addon cannot open yet.
-- Missing folders get copy links. Installed-but-off units get Enable:
-- load now when WoW allows it, otherwise a reload prompt with a Reload UI button.

local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local C_AddOns = C_AddOns
local format = string.format
local IsMacClient = IsMacClient

local STATUS_TEX_OK  = "Interface\\RaidFrame\\ReadyCheck-Ready"
local STATUS_TEX_BAD = "Interface\\RaidFrame\\ReadyCheck-NotReady"

local CF_ALTTRACKER = "https://www.curseforge.com/wow/addons/onewow-alt-tracker"
local CF_BAGS = "https://www.curseforge.com/wow/addons/onewow-bags"
local CF_CATALOG = "https://www.curseforge.com/wow/addons/onewow-catalog"
local CF_DIRECTDEPOSIT = "https://www.curseforge.com/wow/addons/onewow-direct-deposit"
local CF_MAIL = "https://www.curseforge.com/wow/addons/onewow-mail"
local CF_NOTES = "https://www.curseforge.com/wow/addons/onewow-notes"
local CF_QOL = "https://www.curseforge.com/wow/addons/onewow-qol"
local CF_SHOPPINGLIST = "https://www.curseforge.com/wow/addons/onewow-shopping-list"
local CF_TRACKERS = "https://www.curseforge.com/wow/addons/onewow-trackers"
local CF_DEVTOOL = "https://www.curseforge.com/wow/addons/onewow-dev-tools"

-- Wago and WoWInterface stay empty until those project pages exist.
local LINKS_BY_ADDON = {
    OneWoW_AltTracker = { curseforge = CF_ALTTRACKER },
    OneWoW_Bags = { curseforge = CF_BAGS },
    OneWoW_Catalog = { curseforge = CF_CATALOG },
    OneWoW_DirectDeposit = { curseforge = CF_DIRECTDEPOSIT },
    OneWoW_Mail = { curseforge = CF_MAIL },
    OneWoW_Notes = { curseforge = CF_NOTES },
    OneWoW_QoL = { curseforge = CF_QOL },
    OneWoW_ShoppingList = { curseforge = CF_SHOPPINGLIST },
    OneWoW_Trackers = { curseforge = CF_TRACKERS },
    OneWoW_Utility_DevTool = { curseforge = CF_DEVTOOL },
}

local SITE_ORDER = {
    { key = "curseforge", labelKey = "FEATURE_GET_SITE_CURSEFORGE" },
    { key = "wago", labelKey = "FEATURE_GET_SITE_WAGO" },
    { key = "wowinterface", labelKey = "FEATURE_GET_SITE_WOWINTERFACE" },
}

local DIALOG_NAME = "OneWoW_FeatureGetDialog"
local DIALOG_WIDTH = 520
local dialog

local function ProjectKey(addonName)
    if LINKS_BY_ADDON[addonName] then
        return addonName
    end
    if addonName:find("^OneWoW_AltTracker", 1, true) == 1 then
        return "OneWoW_AltTracker"
    end
    if addonName:find("^OneWoW_CatDB", 1, true) == 1 then
        return "OneWoW_Catalog"
    end
    return nil
end

--- CurseForge project page for a suite load unit, including companion stores.
---@param addonName string
---@return string|nil
function ns:GetFeatureProjectURL(addonName)
    local links = ns:GetFeatureProjectLinks(addonName)
    return links and links.curseforge or nil
end

--- Download pages for a suite load unit. Missing sites stay nil.
---@param addonName string
---@return table|nil links { curseforge?: string, wago?: string, wowinterface?: string }
function ns:GetFeatureProjectLinks(addonName)
    if not addonName then return nil end
    local key = ProjectKey(addonName)
    return key and LINKS_BY_ADDON[key] or nil
end

--- Player-facing name for a catalog feature or companion store.
---@param addonName string
---@return string
function ns:GetFeatureDisplayName(addonName)
    local L = ns.L
    for _, entry in ipairs(ns.FirstRun.CATALOG) do
        if entry.addonName == addonName then
            return L[entry.labelKey]
        end
    end
    local storeTitle = ns.CatalogData:GetStoreTitle(addonName)
    if storeTitle and storeTitle ~= "" then
        return storeTitle
    end
    local storeKey = ns:GetStoreLabelKey(addonName)
    if storeKey then
        return L[storeKey]
    end
    local manifest = ns:GetManifestByAddon(addonName)
    if manifest and manifest.display then
        return manifest.display
    end
    return addonName
end

--- Short catalog or store description for the get-addon popup.
---@param addonName string
---@return string
function ns:GetFeatureDescription(addonName)
    local L = ns.L
    for _, entry in ipairs(ns.FirstRun.CATALOG) do
        if entry.addonName == addonName then
            return L[entry.summaryKey]
        end
    end
    if addonName == "OneWoW_CatDB_TradeSkillDB" then
        return L["WIZARD_CAT_DATA_TRADESKILLS_DESC"]
    end
    if addonName == "OneWoW_CatDB_Other" then
        return L["WIZARD_CAT_DATA_OTHER_DESC"]
    end
    if ns.CatalogData:IsEraAddon(addonName) then
        return L["WIZARD_CAT_DATA_ERA_DESC"]
    end
    local owner = ns:GetManifestStoreOwner(addonName)
    if owner then
        return ns:GetFeatureDescription(owner.addon)
    end
    return ns:GetFeatureDisplayName(addonName)
end

local function FaceAddon(addonName)
    if ns:GetFeatureIcon(addonName) then
        return addonName
    end
    local owner = ns:GetManifestStoreOwner(addonName)
    if owner then
        return owner.addon
    end
    if addonName:find("^OneWoW_AltTracker", 1, true) == 1 then
        return "OneWoW_AltTracker"
    end
    if addonName:find("^OneWoW_CatDB", 1, true) == 1 then
        return "OneWoW_Catalog"
    end
    return addonName
end

local function ParentProjectName(addonName)
    local owner = ns:GetManifestStoreOwner(addonName)
    if owner then
        return ns:GetFeatureDisplayName(owner.addon)
    end
    if addonName:find("^OneWoW_AltTracker_", 1, true) == 1 then
        return ns:GetFeatureDisplayName("OneWoW_AltTracker")
    end
    if addonName:find("^OneWoW_CatDB", 1, true) == 1 then
        return ns:GetFeatureDisplayName("OneWoW_Catalog")
    end
    return nil
end

local function EnableOwnedParent(addonName)
    local owner = ns:GetManifestStoreOwner(addonName)
    if not owner or not ns:StoreRequiresParent(addonName) then
        return false
    end
    local parent = owner.addon
    if not C_AddOns.DoesAddOnExist(parent) then
        return false
    end
    if not ns:IsAddonEnabled(parent, true) then
        ns:SetAddonEnabled(parent, true, true)
        if not ns:IsAddonEnabled(parent, true) then
            ns:SetAddonEnabled(parent, true, false)
        end
    end
    ns:SetFeatureOptOut(parent, false, true)
end

--- Ask the player to reload so a hard-enabled unit can load.
function ns:ShowFeatureReloadPrompt(addonName)
    local L = ns.L
    local label = addonName and ns:GetFeatureDisplayName(addonName) or L["ADDON_TITLE"]
    local reloadDialog = OneWoW_GUI:CreateConfirmDialog({
        title = RELOADUI,
        message = format(L["HOME_ATTENTION_RELOAD"], label),
        buttons = {
            { text = RELOADUI, onClick = function()
                OneWoW_GUI:ReloadUI()
            end },
            { text = LATER, onClick = function(d) d:Hide() end },
        },
    })
    reloadDialog.frame:Show()
end

--- Turn a unit on for this character and load it when WoW allows that now.
--- If the unit was disabled in the AddOns list and still cannot load, ask
--- for a reload instead of sending the player to Manage Features.
---@param addonName string
---@param onReady fun()?
function ns:EnableOrLoadFeature(addonName, onReady)
    if not addonName or not C_AddOns.DoesAddOnExist(addonName) then
        return
    end
    EnableOwnedParent(addonName)
    if not ns:IsAddonEnabled(addonName, true) then
        ns:SetAddonEnabled(addonName, true, true)
        if not ns:IsAddonEnabled(addonName, true) then
            ns:SetAddonEnabled(addonName, true, false)
        end
    end
    ns:SetFeatureOptOut(addonName, false, true)
    ns:BringUp(addonName)
    if C_AddOns.IsAddOnLoaded(addonName) then
        if onReady then onReady() end
        return
    end
    local _, reason = ns:EnsureLoaded(addonName)
    if C_AddOns.IsAddOnLoaded(addonName) then
        if onReady then onReady() end
        return
    end
    if reason == "DISABLED" or ns:FeatureNeedsReload(addonName) then
        ns:ShowFeatureReloadPrompt(addonName)
        return
    end
    ns:ShowFeatureGetDialog(addonName, {
        onReady = onReady,
        failReason = reason,
    })
end

local function PaintChip(chip, active)
    if active then
        chip.mark:SetMark(STATUS_TEX_BAD, "TEXT_WARNING", chip.label:GetText())
        OneWoW_GUI:BindThemeColor(chip.label, "text", "TEXT_PRIMARY")
    else
        chip.mark:SetMark(STATUS_TEX_OK, "TEXT_MUTED", chip.label:GetText())
        OneWoW_GUI:BindThemeColor(chip.label, "text", "TEXT_MUTED")
    end
end

local function MakeChip(parent, text)
    local chip = OneWoW_GUI:CreateLayoutFrame(parent, { height = 22 })
    chip.mark = OneWoW_GUI:CreateStatusMark(chip, { size = 14 })
    chip.mark:SetPoint("LEFT", chip, "LEFT", 0, 0)
    chip.label = OneWoW_GUI:CreateFS(chip, 12)
    chip.label:SetPoint("LEFT", chip.mark, "RIGHT", 6, 0)
    chip.label:SetPoint("RIGHT", chip, "RIGHT", 0, 0)
    chip.label:SetJustifyH("LEFT")
    chip.label:SetText(text)
    return chip
end

local function BindURLBox(box, frame)
    box:SetAutoFocus(false)
    box:SetScript("OnEditFocusGained", function(myself)
        myself:HighlightText()
        OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_ACCENT")
    end)
    box:SetScript("OnEditFocusLost", function(myself)
        myself:HighlightText(0, 0)
        OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_SUBTLE")
    end)
    box:SetScript("OnMouseDown", function(myself)
        myself:SetFocus()
        myself:HighlightText()
    end)
    box:SetScript("OnEscapePressed", function(myself)
        myself:ClearFocus()
        frame:Hide()
    end)
end

local function RelayoutDialog()
    if not dialog then return end
    local content = dialog.contentFrame
    local width = content:GetWidth() or (DIALOG_WIDTH - 8)
    if width < 80 then width = DIALOG_WIDTH - 8 end
    local inner = width - 24
    local y = -10

    dialog._logo:ClearAllPoints()
    dialog._logo:SetPoint("TOP", content, "TOP", 0, y)
    y = y - 72

    local info = dialog._info
    info:ClearAllPoints()
    info:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    info:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
    local descW = inner - 56
    dialog._desc:SetWidth(descW)
    dialog._note:SetWidth(descW)
    local descH = dialog._desc:GetStringHeight() or 14
    local noteH = 0
    if dialog._note:IsShown() then
        noteH = (dialog._note:GetStringHeight() or 14) + 6
    end
    local infoH = math.max(56, 16 + descH + noteH + 16)
    info:SetHeight(infoH)
    y = y - infoH - 8

    local status = dialog._status
    status:ClearAllPoints()
    status:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    status:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
    status:SetHeight(58)
    y = y - 66

    local links = dialog._links
    links:ClearAllPoints()
    links:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
    links:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
    local linkY = -28
    for i = 1, #dialog._linkRows do
        local row = dialog._linkRows[i]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", links, "TOPLEFT", 10, linkY)
        row:SetPoint("TOPRIGHT", links, "TOPRIGHT", -10, linkY)
        row:SetHeight(46)
        linkY = linkY - 50
    end
    local hintH = dialog._hint:GetStringHeight() or 14
    dialog._hint:ClearAllPoints()
    dialog._hint:SetPoint("TOPLEFT", links, "TOPLEFT", 10, linkY)
    dialog._hint:SetPoint("TOPRIGHT", links, "TOPRIGHT", -10, linkY)
    dialog._hint:SetWidth(inner)
    local linksH = 28 + (#dialog._linkRows * 50) + hintH + 12
    links:SetHeight(linksH)
    y = y - linksH - 8

    local titleH = dialog.titleBar and dialog.titleBar:GetHeight() or 28
    dialog.frame:SetHeight(titleH + 12 + (-y) + 50)
end

local function EnsureDialog()
    if dialog then return dialog end
    dialog = OneWoW_GUI:GetOrCreateDialog({
        name = DIALOG_NAME,
        title = "",
        width = DIALOG_WIDTH,
        height = 460,
        movable = true,
        escClose = true,
        showBrand = true,
        relayout = RelayoutDialog,
        buttons = {
            {
                text = ENABLE,
                onClick = function(frame)
                    if frame._reloadOnly then
                        OneWoW_GUI:ReloadUI()
                        return
                    end
                    local addonName = frame._addonName
                    local onReady = frame._onReady
                    frame:Hide()
                    ns:EnableOrLoadFeature(addonName, onReady)
                end,
            },
            { text = CLOSE, onClick = function(frame) frame:Hide() end },
        },
    }, function(built)
        local L = ns.L
        local content = built.contentFrame

        local logo = content:CreateTexture(nil, "ARTWORK")
        logo:SetSize(64, 64)
        built._logo = logo

        local info = OneWoW_GUI:CreateFrame(content, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            shadow = true,
        })
        built._info = info
        built._icon = OneWoW_GUI:CreateFeatureIcon(info, { size = 36, plate = false })
        built._icon:SetPoint("TOPLEFT", info, "TOPLEFT", 10, -10)
        built._name = OneWoW_GUI:CreateFS(info, 13)
        built._name:SetPoint("TOPLEFT", built._icon, "TOPRIGHT", 10, 0)
        built._name:SetPoint("RIGHT", info, "RIGHT", -10, 0)
        built._name:SetJustifyH("LEFT")
        OneWoW_GUI:BindThemeColor(built._name, "text", "ACCENT_PRIMARY")
        built._desc = OneWoW_GUI:CreateFS(info, 12)
        built._desc:SetPoint("TOPLEFT", built._name, "BOTTOMLEFT", 0, -4)
        built._desc:SetJustifyH("LEFT")
        built._desc:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(built._desc, "text", "TEXT_SECONDARY")
        built._note = OneWoW_GUI:CreateFS(info, 12)
        built._note:SetPoint("TOPLEFT", built._desc, "BOTTOMLEFT", 0, -6)
        built._note:SetJustifyH("LEFT")
        built._note:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(built._note, "text", "TEXT_PRIMARY")

        local status = OneWoW_GUI:CreateFrame(content, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            shadow = true,
        })
        built._status = status
        local statusTitle = OneWoW_GUI:CreateFS(status, 12)
        statusTitle:SetPoint("TOPLEFT", status, "TOPLEFT", 10, -8)
        statusTitle:SetText(STATUS)
        OneWoW_GUI:BindThemeColor(statusTitle, "text", "ACCENT_PRIMARY")
        built._chipMissing = MakeChip(status, L["HOME_NOT_INSTALLED"])
        built._chipMissing:SetPoint("TOPLEFT", status, "TOPLEFT", 10, -28)
        built._chipMissing:SetWidth(220)
        built._chipOff = MakeChip(status, L["FEATURE_UNIT_STATUS_DISABLED"])
        built._chipOff:SetPoint("TOPRIGHT", status, "TOPRIGHT", -10, -28)
        built._chipOff:SetWidth(220)

        local links = OneWoW_GUI:CreateFrame(content, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            shadow = true,
        })
        built._links = links
        local linksTitle = OneWoW_GUI:CreateFS(links, 12)
        linksTitle:SetPoint("TOPLEFT", links, "TOPLEFT", 10, -8)
        linksTitle:SetText(L["FEATURE_GET_LINKS"])
        OneWoW_GUI:BindThemeColor(linksTitle, "text", "ACCENT_PRIMARY")

        built._linkRows = {}
        for i = 1, #SITE_ORDER do
            local site = SITE_ORDER[i]
            local row = OneWoW_GUI:CreateLayoutFrame(links, { height = 46 })
            row.label = OneWoW_GUI:CreateFS(row, 11)
            row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
            row.label:SetText(L[site.labelKey])
            OneWoW_GUI:BindThemeColor(row.label, "text", "TEXT_SECONDARY")
            row.copy = OneWoW_GUI:CreateFitTextButton(row, {
                text = L["FEATURE_GET_COPY"],
                height = 22,
                minWidth = 52,
                paddingX = 12,
                onClick = function()
                    if not row._url or row._url == "" then return end
                    row.box:SetFocus()
                    row.box:HighlightText()
                end,
            })
            row.copy:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
            row.box = OneWoW_GUI:CreateEditBox(row, {
                height = 22,
                showClear = false,
            })
            row.box:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
            row.box:SetPoint("RIGHT", row.copy, "LEFT", -8, 0)
            BindURLBox(row.box, built.frame)
            row.siteKey = site.key
            built._linkRows[i] = row
        end

        built._hint = OneWoW_GUI:CreateFS(links, 11)
        built._hint:SetJustifyH("LEFT")
        built._hint:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(built._hint, "text", "TEXT_MUTED")
    end)
    return dialog
end

--- Popup for a catalog unit that is missing, disabled, or not loaded.
--- Loaded units call `opts.onReady` and skip the dialog unless `opts.previewMissing`.
---@param addonName string
---@param opts? { onReady?: fun(), previewMissing?: boolean, failReason?: string }
function ns:ShowFeatureGetDialog(addonName, opts)
    opts = opts or {}
    if not addonName then return end
    local L = ns.L
    local exists = C_AddOns.DoesAddOnExist(addonName)
    local state = ns:GetFeatureUnitState(addonName)
    if not opts.previewMissing and not opts.failReason
        and (state == "all" or state == "some" or state == "pending_disable") then
        if opts.onReady then opts.onReady() end
        return
    end

    local built = EnsureDialog()
    local label = ns:GetFeatureDisplayName(addonName)
    local links = ns:GetFeatureProjectLinks(addonName) or {}
    local missing = opts.previewMissing or not exists
    local hardOff = exists and not ns:IsAddonEnabled(addonName, true)
    local notLoaded = exists and not hardOff and not C_AddOns.IsAddOnLoaded(addonName)
    local needsReload = notLoaded and ns:FeatureNeedsReload(addonName)
    local parentName = ParentProjectName(addonName)

    built.frame._addonName = addonName
    built.frame._onReady = opts.onReady
    built.frame._reloadOnly = needsReload and true or false
    if built.titleBar and built.titleBar._titleText then
        built.titleBar._titleText:SetText(label)
    end

    built._logo:SetTexture(OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"), true))
    built._icon:SetFeatureFace(ns:GetFeatureIcon(FaceAddon(addonName)) or {
        texture = OneWoW_GUI:GetBrandIcon(),
    })
    built._name:SetText(label)
    built._desc:SetText(ns:GetFeatureDescription(addonName))

    local note
    if needsReload or opts.failReason == "DISABLED" then
        note = format(L["HOME_ATTENTION_RELOAD"], label)
        built.frame._reloadOnly = true
        needsReload = true
    elseif opts.failReason then
        note = format(L["FEATURE_GET_LOAD_FAILED"], label, ns:GetLoadFailureText(opts.failReason))
    elseif missing and parentName then
        note = format(L["FEATURE_GET_PACK_MISSING"], label, parentName)
    elseif missing then
        note = L["FEATURE_GET_RELOAD_HINT"]
    elseif hardOff then
        note = format(L["FEATURE_GET_HARD_DISABLED"], label)
    elseif not ns:IsFeatureWanted(addonName, true) then
        note = format(L["FEATURE_GET_DISABLED"], label)
    elseif notLoaded then
        note = format(L["FEATURE_GET_NOT_LOADED"], label)
    end
    if note then
        built._note:SetText(note)
        built._note:Show()
    else
        built._note:Hide()
    end

    PaintChip(built._chipMissing, missing)
    PaintChip(built._chipOff, (not missing) and (hardOff or not ns:IsFeatureWanted(addonName, true) or notLoaded))

    for i = 1, #built._linkRows do
        local row = built._linkRows[i]
        local url = links[row.siteKey]
        row._url = url
        if url and url ~= "" then
            row.box:SetText(url)
            row.copy:SetEnabled(true)
        else
            row.box:SetText(L["FEATURE_GET_NO_LINK"])
            row.copy:SetEnabled(false)
        end
        row.box:SetCursorPosition(0)
    end
    built._hint:SetText(IsMacClient() and L["COPYPASTE_HINT_COPY_MAC"] or L["COPYPASTE_HINT_COPY"])

    local enableBtn = built.buttons[1]
    if missing and not opts.failReason then
        enableBtn:Hide()
    else
        enableBtn:Show()
        if needsReload then
            enableBtn:SetFitText(RELOADUI)
        elseif notLoaded or opts.failReason then
            enableBtn:SetFitText(L["WIZARD_LOAD_ADDON"])
        else
            enableBtn:SetFitText(ENABLE)
        end
    end

    built.frame:Show()
    built.frame:Raise()
    RelayoutDialog()
end
