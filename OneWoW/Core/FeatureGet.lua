-- OneWoW/Core/FeatureGet.lua
-- Home and Manage Features call this when a catalog addon cannot open yet.
-- Missing folders get a CurseForge copy link. Installed-but-off units get Enable
-- (reload when Blizzard has the addon disabled; load now when it is only opted out).

local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local C_AddOns = C_AddOns
local format = string.format
local IsMacClient = IsMacClient

local URL_ALTTRACKER = "https://www.curseforge.com/wow/addons/onewow-alt-tracker"
local URL_BAGS = "https://www.curseforge.com/wow/addons/onewow-bags"
local URL_CATALOG = "https://www.curseforge.com/wow/addons/onewow-catalog"
local URL_DIRECTDEPOSIT = "https://www.curseforge.com/wow/addons/onewow-direct-deposit"
local URL_MAIL = "https://www.curseforge.com/wow/addons/onewow-mail"
local URL_NOTES = "https://www.curseforge.com/wow/addons/onewow-notes"
local URL_QOL = "https://www.curseforge.com/wow/addons/onewow-qol"
local URL_SHOPPINGLIST = "https://www.curseforge.com/wow/addons/onewow-shopping-list"
local URL_TRACKERS = "https://www.curseforge.com/wow/addons/onewow-trackers"
local URL_DEVTOOL = "https://www.curseforge.com/wow/addons/onewow-dev-tools"

local URL_BY_ADDON = {
    OneWoW_AltTracker = URL_ALTTRACKER,
    OneWoW_Bags = URL_BAGS,
    OneWoW_Catalog = URL_CATALOG,
    OneWoW_DirectDeposit = URL_DIRECTDEPOSIT,
    OneWoW_Mail = URL_MAIL,
    OneWoW_Notes = URL_NOTES,
    OneWoW_QoL = URL_QOL,
    OneWoW_ShoppingList = URL_SHOPPINGLIST,
    OneWoW_Trackers = URL_TRACKERS,
    OneWoW_Utility_DevTool = URL_DEVTOOL,
}

local DIALOG_NAME = "OneWoW_FeatureGetDialog"
local dialog

--- CurseForge project page for a suite load unit, including companion stores.
---@param addonName string
---@return string|nil
function ns:GetFeatureProjectURL(addonName)
    if not addonName then return nil end
    local url = URL_BY_ADDON[addonName]
    if url then return url end
    if addonName:find("^OneWoW_AltTracker", 1, true) == 1 then
        return URL_ALTTRACKER
    end
    if addonName:find("^OneWoW_CatDB", 1, true) == 1 then
        return URL_CATALOG
    end
    return nil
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
    local needsReload = false
    if not ns:IsAddonEnabled(parent, true) then
        ns:SetAddonEnabled(parent, true, true)
        if not ns:IsAddonEnabled(parent, true) then
            ns:SetAddonEnabled(parent, true, false)
        end
        needsReload = true
    end
    ns:SetFeatureOptOut(parent, false, true)
    return needsReload
end

--- Turn a unit on for this character and load it when WoW allows that now.
--- Hard-disabled addons need a reload; opted-out addons load in this session.
---@param addonName string
---@param onReady fun()?
function ns:EnableOrLoadFeature(addonName, onReady)
    if not addonName or not C_AddOns.DoesAddOnExist(addonName) then
        return
    end
    local needsReload = EnableOwnedParent(addonName)
    if not ns:IsAddonEnabled(addonName, true) then
        ns:SetAddonEnabled(addonName, true, true)
        if not ns:IsAddonEnabled(addonName, true) then
            ns:SetAddonEnabled(addonName, true, false)
        end
        needsReload = true
    end
    ns:SetFeatureOptOut(addonName, false, true)
    if needsReload then
        OneWoW_GUI:ReloadUI()
        return
    end
    ns:BringUp(addonName)
    if C_AddOns.IsAddOnLoaded(addonName) then
        if onReady then onReady() end
        return
    end
    local _, reason = ns:EnsureLoaded(addonName)
    ns:ShowFeatureGetDialog(addonName, {
        onReady = onReady,
        failReason = reason,
    })
end

local function RelayoutDialog()
    if not dialog then return end
    local body = dialog._body
    local hint = dialog._hint
    local box = dialog._urlBox
    local width = (dialog.contentFrame:GetWidth() or 400) - 30
    if width < 40 then width = 370 end
    body:SetWidth(width)
    hint:SetWidth(width)
    local y = -12
    body:ClearAllPoints()
    body:SetPoint("TOPLEFT", dialog.contentFrame, "TOPLEFT", 15, y)
    body:SetPoint("TOPRIGHT", dialog.contentFrame, "TOPRIGHT", -15, y)
    y = y - (body:GetStringHeight() or 16) - 10
    if hint:IsShown() then
        hint:ClearAllPoints()
        hint:SetPoint("TOPLEFT", dialog.contentFrame, "TOPLEFT", 15, y)
        hint:SetPoint("TOPRIGHT", dialog.contentFrame, "TOPRIGHT", -15, y)
        y = y - (hint:GetStringHeight() or 14) - 8
    end
    if box:IsShown() then
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", dialog.contentFrame, "TOPLEFT", 15, y)
        box:SetPoint("TOPRIGHT", dialog.contentFrame, "TOPRIGHT", -15, y)
        y = y - 32
    end
    local titleH = dialog.titleBar and dialog.titleBar:GetHeight() or 28
    dialog.frame:SetHeight(titleH + 12 + (-y) + 50)
end

local function EnsureDialog()
    if dialog then return dialog end
    dialog = OneWoW_GUI:GetOrCreateDialog({
        name = DIALOG_NAME,
        title = "",
        width = 440,
        height = 220,
        movable = false,
        escClose = true,
        showBrand = true,
        relayout = RelayoutDialog,
        buttons = {
            {
                text = ENABLE,
                onClick = function(frame)
                    local addonName = frame._addonName
                    local onReady = frame._onReady
                    frame:Hide()
                    ns:EnableOrLoadFeature(addonName, onReady)
                end,
            },
            { text = CLOSE, onClick = function(frame) frame:Hide() end },
        },
    }, function(built)
        local body = OneWoW_GUI:CreateFS(built.contentFrame, 12)
        body:SetJustifyH("LEFT")
        body:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(body, "text", "TEXT_PRIMARY")
        built._body = body

        local hint = OneWoW_GUI:CreateFS(built.contentFrame, 12)
        hint:SetJustifyH("LEFT")
        hint:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(hint, "text", "TEXT_SECONDARY")
        built._hint = hint

        local box = OneWoW_GUI:CreateEditBox(built.contentFrame, {
            height = 24,
            showClear = false,
        })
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
            built.frame:Hide()
        end)
        built._urlBox = box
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
    local url = ns:GetFeatureProjectURL(addonName)
    local missing = opts.previewMissing or not exists
    local hardOff = exists and not ns:IsAddonEnabled(addonName, true)
    local notLoaded = exists and not hardOff and not C_AddOns.IsAddOnLoaded(addonName)
    local parentName = ParentProjectName(addonName)

    built.frame._addonName = addonName
    built.frame._onReady = opts.onReady
    if built.titleBar and built.titleBar._titleText then
        built.titleBar._titleText:SetText(label)
    end

    local body
    if opts.failReason then
        body = format(L["FEATURE_GET_LOAD_FAILED"], label, ns:GetLoadFailureText(opts.failReason))
    elseif missing and parentName then
        body = format(L["FEATURE_GET_PACK_MISSING"], label, parentName)
    elseif missing then
        body = format(L["FEATURE_GET_MISSING"], label)
    elseif hardOff then
        body = format(L["FEATURE_GET_HARD_DISABLED"], label)
    elseif not ns:IsFeatureWanted(addonName, true) then
        body = format(L["FEATURE_GET_DISABLED"], label)
    elseif notLoaded then
        body = format(L["FEATURE_GET_NOT_LOADED"], label)
    else
        body = format(L["FEATURE_GET_DISABLED"], label)
    end
    built._body:SetText(body)

    local showURL = missing or hardOff
    if showURL and url then
        built._hint:SetText(IsMacClient() and L["COPYPASTE_HINT_COPY_MAC"] or L["COPYPASTE_HINT_COPY"])
        built._hint:Show()
        built._urlBox:SetText(url)
        built._urlBox:SetCursorPosition(0)
        built._urlBox:Show()
    else
        built._hint:Hide()
        built._urlBox:Hide()
    end

    local enableBtn = built.buttons[1]
    if missing and not opts.failReason then
        enableBtn:Hide()
    else
        enableBtn:Show()
        if notLoaded or opts.failReason then
            enableBtn:SetFitText(L["WIZARD_LOAD_ADDON"])
        else
            enableBtn:SetFitText(ENABLE)
        end
    end

    built.frame:Show()
    built.frame:Raise()
    RelayoutDialog()
    if showURL and url then
        built._urlBox:SetFocus()
        built._urlBox:HighlightText()
    end
end
