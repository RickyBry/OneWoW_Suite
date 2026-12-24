local _, ns = ...

local pairs = pairs

-- Public, cross-addon read surface for the QoL hub. ns stays private.
OneWoW_QoL_API = {}

--- Enabled state for every registered QoL module. Used by Core bug reports.
---@return { id: string, enabled: boolean }[]
function OneWoW_QoL_API.GetModuleSnapshot()
    local out = {}
    if not ns.ModuleRegistry then
        return out
    end
    local all = ns.ModuleRegistry:GetAll()
    for i = 1, #all do
        local mod = all[i]
        out[#out + 1] = {
            id = mod.id,
            enabled = OneWoW_QoL_API.IsModuleEnabled(mod.id) and true or false,
        }
    end
    return out
end

--- Returns a registered external module table by id.
---@param moduleId string
---@return table|nil module
function OneWoW_QoL_API.GetModule(moduleId)
    if not ns.ModuleRegistry then return nil end
    return ns.ModuleRegistry:GetById(moduleId)
end

--- Whether a QoL module is enabled (saved override or module default).
---@param moduleId string
---@param defaultEnabled boolean|nil
---@return boolean
function OneWoW_QoL_API.IsModuleEnabled(moduleId, defaultEnabled)
    if not ns.db or not ns.ModuleRegistry then
        return defaultEnabled == true
    end
    local modData = ns.db.global.modules[moduleId]
    if modData and modData.enabled ~= nil then
        return modData.enabled
    end
    if defaultEnabled ~= nil then
        return defaultEnabled
    end
    return ns.ModuleRegistry:IsEnabled(moduleId)
end

--- Returns a module toggle value (saved override or toggle default).
---@param moduleId string
---@param toggleId string
---@param defaultValue boolean|nil
---@return boolean
function OneWoW_QoL_API.GetModuleToggle(moduleId, toggleId, defaultValue)
    if not ns.db or not ns.ModuleRegistry then
        return defaultValue ~= false
    end
    local modData = ns.db.global.modules[moduleId]
    if modData and modData.toggles and modData.toggles[toggleId] ~= nil then
        return modData.toggles[toggleId]
    end
    if defaultValue ~= nil then
        return defaultValue
    end
    return ns.ModuleRegistry:GetToggleValue(moduleId, toggleId)
end

--- Enable or disable a QoL module. Runs OnEnable / OnDisable.
---@param moduleId string
---@param enabled boolean
function OneWoW_QoL_API.SetModuleEnabled(moduleId, enabled)
    if not ns.ModuleRegistry then return end
    ns.ModuleRegistry:SetEnabled(moduleId, enabled and true or false)
end

--- Set a module toggle. Runs OnToggle.
---@param moduleId string
---@param toggleId string
---@param value boolean
function OneWoW_QoL_API.SetModuleToggle(moduleId, toggleId, value)
    if not ns.ModuleRegistry then return end
    ns.ModuleRegistry:SetToggleValue(moduleId, toggleId, value and true or false)
end

local function DeepCopy(src)
    if type(src) ~= "table" then return src end
    local dst = {}
    for k, v in pairs(src) do
        dst[k] = type(v) == "table" and DeepCopy(v) or v
    end
    return dst
end

local function DeepMerge(dst, src)
    if type(src) ~= "table" then return end
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then
            DeepMerge(dst[k], v)
        else
            dst[k] = v
        end
    end
end

--- Snapshot QoL global settings for profile export.
---@return table|nil snapshot
function OneWoW_QoL_API.CaptureProfileSettings()
    if not ns.db or not ns.db.global then return nil end
    local q = ns.db.global
    local snapshot = {
        language = q.language,
        theme    = q.theme,
        minimap  = DeepCopy(q.minimap),
        modules  = {},
    }
    if q.modules then
        for id, modData in pairs(q.modules) do
            snapshot.modules[id] = DeepCopy(modData)
        end
    end
    return snapshot
end

--- Apply a QoL profile snapshot produced by CaptureProfileSettings.
---@param snapshot table|nil
function OneWoW_QoL_API.ApplyProfileSettings(snapshot)
    if not snapshot or not ns.db or not ns.db.global then return end
    local q = ns.db.global
    if snapshot.language then q.language = snapshot.language end
    if snapshot.theme    then q.theme    = snapshot.theme    end
    if snapshot.minimap  then DeepMerge(q.minimap, snapshot.minimap) end
    if snapshot.modules then
        for id, modData in pairs(snapshot.modules) do
            if q.modules and q.modules[id] then
                DeepMerge(q.modules[id], modData)
            end
        end
    end
end

--- CVar entries from the QoL Toggles tab (for profile capture).
---@return table|nil list
function OneWoW_QoL_API.GetCVarList()
    if ns.GetCVarList then
        return ns.GetCVarList()
    end
    return nil
end

--- Open QoL → Tooltips and select a feature row (e.g. "value").
---@param featureId string
function OneWoW_QoL_API.SelectTooltipFeature(featureId)
    ns.UI.SelectTooltipFeature(featureId)
end

--- Open QoL → Features on one module, and one of its toggles when given.
---@param moduleId string
---@param toggleId string|nil
function OneWoW_QoL_API.SelectFeature(moduleId, toggleId)
    ns.UI.SelectFeature(moduleId, toggleId)
end

--- Open QoL → Toggles on one CVar row and show its detail.
---@param cvar string
function OneWoW_QoL_API.SelectCVar(cvar)
    ns.UI.SelectCVar(cvar)
end
-- ---------------------------------------------------------------------------
-- Showcase / Preview helpers (used by DevTools /1wshots; always restore state)
-- ---------------------------------------------------------------------------

local previewState = {
    afk = false,
    esc = false,
    lfg = false,
    lfgOpenedPVE = false,
    vendorReparented = false,
    questBar = false,
    bagBar = false,
}

--- Show the AFK Panel overlay as a preview (restored by HideAFKPreview).
function OneWoW_QoL_API.ShowAFKPreview()
    local mod = ns.ModuleRegistry:GetById("afkpanel")
    if not mod or not mod.SetAFK or mod.isAFK then
        return false
    end
    if not mod._afkFrame and mod.SetupFrames then
        mod:SetupFrames()
    end
    if not mod._afkFrame then
        return false
    end
    previewState.afk = true
    mod:SetAFK(true)
    return true
end

--- Hide the AFK Panel preview if it was opened by ShowAFKPreview.
function OneWoW_QoL_API.HideAFKPreview()
    if not previewState.afk then return end
    previewState.afk = false
    local mod = ns.ModuleRegistry:GetById("afkpanel")
    if mod and mod.SetAFK and mod.isAFK then
        mod:SetAFK(false)
    end
end

--- Show the ESC GameMenu with OneWoW ESC Panels and Portals strip.
function OneWoW_QoL_API.ShowESCPanel()
    if OneWoW.Restriction.IsInCombat() then return false end
    if not GameMenuFrame then return false end
    previewState.esc = true
    ShowUIPanel(GameMenuFrame)
    if ns.PortalHubEsc and ns.PortalHubEsc.ShowPortalFrames then
        ns.PortalHubEsc:ShowPortalFrames()
    end
    if ns.EscPanels and ns.EscPanels.Build then
        ns.EscPanels:Build()
    end
    return true
end

--- Hide the ESC GameMenu, ESC Panels, and Portals strip.
function OneWoW_QoL_API.HideESCPanel()
    if not previewState.esc then return end
    previewState.esc = false
    if ns.PortalHubEsc and ns.PortalHubEsc.HidePortalFrames then
        ns.PortalHubEsc:HidePortalFrames()
    end
    if ns.EscPanels and ns.EscPanels.HideAll then
        ns.EscPanels:HideAll()
    end
    if GameMenuFrame and GameMenuFrame:IsShown() then
        HideUIPanel(GameMenuFrame)
    end
end

--- Show the LFG Lockout/Filter panel (opening PVEFrame if needed).
function OneWoW_QoL_API.ShowLFGPanel()
    if OneWoW.Restriction.IsInCombat() then return false end
    if not ns.LFGPanel or not PVEFrame then return false end
    if not PVEFrame:IsShown() then
        previewState.lfgOpenedPVE = true
        PVEFrame_ShowFrame("GroupFinderFrame")
    end
    if ns.LFGPanelUI and ns.LFGPanelUI.OpenPreview and ns.LFGPanelUI:OpenPreview() then
        previewState.lfg = true
        return true
    end
    return false
end

--- Hide the LFG panel (and PVEFrame if opened by ShowLFGPanel).
function OneWoW_QoL_API.HideLFGPanel()
    if not previewState.lfg and not previewState.lfgOpenedPVE then return end
    previewState.lfg = false
    if ns.LFGState and ns.LFGState.dialog then
        ns.LFGState.dialog:Hide()
    end
    if previewState.lfgOpenedPVE then
        previewState.lfgOpenedPVE = false
        if PVEFrame and PVEFrame:IsShown() then
            HideUIPanel(PVEFrame)
        end
    end
end

--- Show the Vendor Panel preview (works even away from a vendor NPC).
---@param tabId string|nil "sell" | "add" | "options"
function OneWoW_QoL_API.ShowVendorPanel(tabId)
    if OneWoW.Restriction.IsInCombat() then return false end
    local vp = ns.VendorPanel
    local state = ns.VPState
    if not vp or not state then return false end
    if not state.junkPreviewPanel then
        vp:CreatePreviewPanel()
    end
    local panel = state.junkPreviewPanel
    if not panel then return false end
    if not MerchantFrame or not MerchantFrame:IsShown() then
        previewState.vendorReparented = true
        panel:SetParent(UIParent)
        panel:ClearAllPoints()
        panel:SetSize(panel:GetWidth() > 100 and panel:GetWidth() or 320, 480)
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    panel.manuallyHidden = false
    panel:Show()
    panel:Raise()
    if tabId and vp.SetVendorTab then
        vp:SetVendorTab(tabId)
    end
    return true
end

--- Hide the Vendor Panel preview and restore MerchantFrame parenting.
function OneWoW_QoL_API.HideVendorPanel()
    local vp = ns.VendorPanel
    local state = ns.VPState
    if not state or not state.junkPreviewPanel then return end
    local panel = state.junkPreviewPanel
    if vp and vp.ClosePreviewPanel then
        vp:ClosePreviewPanel()
    else
        panel:Hide()
    end
    if previewState.vendorReparented then
        previewState.vendorReparented = false
        if MerchantFrame then
            panel:SetParent(MerchantFrame)
            panel:ClearAllPoints()
            panel:SetPoint("TOPLEFT", MerchantFrame, "TOPRIGHT", 0, 0)
            panel:SetPoint("BOTTOMLEFT", MerchantFrame, "BOTTOMRIGHT", 0, 0)
        end
    end
end

--- Show Quest Item Bar preview.
function OneWoW_QoL_API.ShowQuestItemBarPreview()
    local mod = ns.ModuleRegistry:GetById("questitembar")
    if not mod or not mod.ShowPreview then return false end
    previewState.questBar = true
    mod:ShowPreview()
    return true
end

--- Hide Quest Item Bar preview.
function OneWoW_QoL_API.HideQuestItemBarPreview()
    if not previewState.questBar then return end
    previewState.questBar = false
    local mod = ns.ModuleRegistry:GetById("questitembar")
    if mod and mod.HidePreview then
        mod:HidePreview()
    end
end

--- Show Bag Bar preview.
function OneWoW_QoL_API.ShowBagBarPreview()
    local mod = ns.ModuleRegistry:GetById("bagbar")
    if not mod or not mod.ShowPreview then return false end
    previewState.bagBar = true
    mod:ShowPreview()
    return true
end

--- Hide Bag Bar preview.
function OneWoW_QoL_API.HideBagBarPreview()
    if not previewState.bagBar then return end
    previewState.bagBar = false
    local mod = ns.ModuleRegistry:GetById("bagbar")
    if mod and mod.HidePreview then
        mod:HidePreview()
    end
end

--- Dismiss all QoL showcase previews cleanly.
function OneWoW_QoL_API.HideAllPreviews()
    OneWoW_QoL_API.HideAFKPreview()
    OneWoW_QoL_API.HideESCPanel()
    OneWoW_QoL_API.HideLFGPanel()
    OneWoW_QoL_API.HideVendorPanel()
    OneWoW_QoL_API.HideQuestItemBarPreview()
    OneWoW_QoL_API.HideBagBarPreview()
end
