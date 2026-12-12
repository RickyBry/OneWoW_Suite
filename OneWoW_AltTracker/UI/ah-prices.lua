local _, ns = ...

local format = string.format
local tinsert = tinsert
local table = table
local C_Timer = C_Timer

local L = ns.L

local OneWoW = OneWoW
local OneWoW_GUI = OneWoW_GUI
local ItemPrices = OneWoW.ItemPrices

local C = OneWoW_GUI.Constants
local GUI = C.GUI

ns.AHPrices = ns.AHPrices or {}
local Panel = ns.AHPrices

local PANEL_WIDTH = 320
local initialized = false
local panelFrame = nil
local titleBar = nil
local panelTab = nil
local tabOpts = nil
local contentFrame = nil
local scanBtn = nil
local progressHolder = nil
local progressBar = nil
local progressText = nil
local statusText = nil
local autoScanCheck = nil
local autoScanDesc = nil
local disabledNote = nil
local sourceHolder = nil
local srcCtl = nil
local isScanning = false
local EnsureTab
local RelayoutPanel

local function BrandIcon()
    return OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"))
end

local function AuctionsAPI()
    if not OneWoW:EnsureLoaded("OneWoW_AltTracker_Auctions") then
        return nil
    end
    return OneWoW_AltTracker_Auctions_API
end

local function ApplyCopy()
    if titleBar then
        titleBar:SetTitle(L["AH_PANEL_TITLE"])
    end
    if scanBtn then
        scanBtn:SetFitText(isScanning and L["AH_PANEL_STOP_SCAN"] or L["AH_PANEL_SCAN"])
    end
    if autoScanCheck and autoScanCheck.label then
        autoScanCheck.label:SetText(L["AH_PANEL_AUTO_SCAN"])
    end
    if autoScanDesc then
        autoScanDesc:SetText(L["AH_PANEL_AUTO_SCAN_DESC"])
    end
    if disabledNote then
        disabledNote:SetText(L["AH_PANEL_EXTERNAL_SOURCE"])
    end
    if panelTab then
        panelTab.tooltipText = L["AH_PANEL_TAB_TOOLTIP"]
    end
    if tabOpts then
        tabOpts.icon = BrandIcon()
        if panelTab and panelTab.Icon then
            panelTab.Icon:SetTexture(tabOpts.icon)
        end
    end
end

local function RefreshStatus()
    if not statusText then return end
    local api = AuctionsAPI()
    if not api then return end
    local meta = api.GetScanMeta()
    local lines = {}
    if meta.lastFullScanAt and meta.lastFullScanAt > 0 then
        local ago = GetServerTime() - meta.lastFullScanAt
        local mins = math.floor(ago / 60)
        if mins < 60 then
            tinsert(lines, format(L["AH_PANEL_STATUS_LAST_MIN"], mins))
        else
            tinsert(lines, format(L["AH_PANEL_STATUS_LAST_HOUR"], math.floor(mins / 60)))
        end
        tinsert(lines, format(L["AH_PANEL_STATUS_ENTRIES"], meta.lastFullScanItemCount or 0))
    else
        tinsert(lines, L["AH_PANEL_NEVER_SCANNED"])
    end
    tinsert(lines, format(L["AH_PANEL_STATUS_REALM"], meta.realmID or GetRealmID()))
    local canScan, minsLeft = api.CanFullScan()
    if not canScan and minsLeft and minsLeft > 0 then
        tinsert(lines, format(L["AH_PANEL_STATUS_COOLDOWN"], minsLeft))
    end
    statusText:SetText(table.concat(lines, "\n"))
    statusText:SetWidth(contentFrame:GetWidth() or 0)
end

local function UpdateScanControls()
    local offerScan = ItemPrices:ShouldOfferOneWoWAHScanUI()
    local api = AuctionsAPI()
    local canScan = false
    if api then
        canScan = select(1, api.CanFullScan())
    end

    if scanBtn and not isScanning then
        scanBtn:SetEnabled(offerScan and canScan)
    end
    if autoScanCheck then
        autoScanCheck:SetEnabled(offerScan)
        autoScanCheck:SetAlpha(offerScan and 1 or 0.5)
    end
    if disabledNote then disabledNote:SetShown(not offerScan) end
    if statusText then statusText:SetShown(offerScan) end

    RefreshStatus()
end

local function OnScanCallback(status, progress, extra)
    if not progressBar or not progressText or not scanBtn then return end

    if status == "scanStarted" then
        isScanning = true
        scanBtn:SetFitText(L["AH_PANEL_STOP_SCAN"])
        progressHolder:Show()
        progressBar:SetValue(0)
        progressText:SetText(L["AH_PANEL_SCAN_WAITING"])
    elseif status == "scanWaiting" then
        progressBar:SetValue(0.1)
        progressText:SetText(format(L["AH_PANEL_SCAN_WAITING_SECS"], extra or 0))
    elseif status == "scanProgress" then
        local pct = progress or 0
        progressBar:SetValue(pct)
        progressText:SetText(format(L["AH_PANEL_SCAN_PROCESSING"], math.floor(pct * 100)))
    elseif status == "scanCompleted" then
        isScanning = false
        scanBtn:SetFitText(L["AH_PANEL_SCAN"])
        progressBar:SetValue(1)
        progressText:SetText(format(L["AH_PANEL_SCAN_COMPLETE"], extra or 0))
        C_Timer.After(3, function()
            if progressHolder then
                progressHolder:Hide()
            end
        end)
        UpdateScanControls()
    elseif status == "scanStopped" or status == "scanFailed" then
        isScanning = false
        scanBtn:SetFitText(L["AH_PANEL_SCAN"])
        progressHolder:Hide()
        UpdateScanControls()
    end
end

local function RepositionAuctionSidebar()
    local sidebar = AuctionHouseFrameTabSideBar
    if not sidebar or not AuctionHouseFrame then return end
    OneWoW_GUI:RepositionSideBar(sidebar, {
        hostFrame = AuctionHouseFrame,
        dockedPanel = (panelFrame and panelFrame:IsShown()) and panelFrame or nil,
        anchoredTab = panelTab,
    })
end

local function TogglePanel(show)
    if not panelFrame or not panelTab then return end
    if show then
        panelFrame:Show()
        if RelayoutPanel then RelayoutPanel() end
        RepositionAuctionSidebar()
    else
        panelFrame:Hide()
        if AuctionHouseFrameTabSideBar then
            AuctionHouseFrameTabSideBar.selTab = 0
        end
        RepositionAuctionSidebar()
    end
    UpdateScanControls()
end

local function TryAutoScan()
    local api = AuctionsAPI()
    if not api or not api.GetAutoScanOnOpen() then return end
    if not ItemPrices:ShouldOfferOneWoWAHScanUI() then return end
    if isScanning then return end
    local canScan = select(1, api.CanFullScan())
    if not canScan then return end
    if not AuctionHouseFrame or not AuctionHouseFrame:IsShown() then return end
    api.StartFullScan(OnScanCallback)
end

local function BuildPanel()
    if panelFrame then return end
    if not AuctionHouseFrame then return end

    panelFrame = OneWoW_GUI:CreateFrame(AuctionHouseFrame, {
        name = "OneWoW_AHPricesPanel",
        width = PANEL_WIDTH,
        backdrop = C.BACKDROP_INNER,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
    panelFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 0, 0)
    panelFrame:SetPoint("BOTTOMLEFT", AuctionHouseFrame, "BOTTOMRIGHT", 0, 0)
    panelFrame:SetFrameStrata("MEDIUM")
    panelFrame:SetToplevel(true)
    panelFrame:SetFrameLevel(AuctionHouseFrame:GetFrameLevel() + 5)
    panelFrame:Hide()

    titleBar = OneWoW_GUI:CreateTitleBar(panelFrame, {
        title = L["AH_PANEL_TITLE"],
        onClose = function()
            panelTab:SetChecked(false)
            TogglePanel(false)
        end,
    })

    contentFrame = OneWoW_GUI:CreateLayoutFrame(panelFrame)
    contentFrame:SetPoint("TOPLEFT", panelFrame, "TOPLEFT", 12, -(GUI.TITLEBAR_HEIGHT + 6))
    contentFrame:SetPoint("BOTTOMRIGHT", panelFrame, "BOTTOMRIGHT", -12, 12)

    local PROGRESS_H = 28
    local AUTODESC_FALLBACK_H = 32
    local SOURCE_FALLBACK_H = 110

    scanBtn = OneWoW_GUI:CreateFitTextButton(contentFrame, {
        text = L["AH_PANEL_SCAN"],
        height = GUI.BUTTON_HEIGHT,
        onClick = function()
            local api = AuctionsAPI()
            if isScanning then
                if api then api.StopFullScan() end
                return
            end
            if not api then return end
            local canScan, minsLeft = api.CanFullScan()
            if not canScan then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. format(L["AH_SCAN_COOLDOWN"], minsLeft or 0))
                return
            end
            api.StartFullScan(OnScanCallback)
        end,
    })

    progressHolder = OneWoW_GUI:CreateFrame(contentFrame, {
        height = PROGRESS_H,
        backdrop = C.BACKDROP_SIMPLE,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    })
    progressHolder:Hide()

    progressBar = OneWoW_GUI:CreateProgressBar(progressHolder, {
        min = 0,
        max = 1,
        value = 0,
        height = 8,
    })
    progressBar:SetPoint("TOPLEFT", progressHolder, "TOPLEFT", 4, -4)
    progressBar:SetPoint("TOPRIGHT", progressHolder, "TOPRIGHT", -4, -4)
    if progressBar._text then
        progressBar._text:Hide()
    end
    OneWoW_GUI:BindThemePainter(progressBar, function(bar)
        bar:SetStatusBarColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
    end)

    progressText = OneWoW_GUI:CreateFS(progressHolder, 10)
    progressText:SetPoint("BOTTOMLEFT", progressHolder, "BOTTOMLEFT", 6, 4)
    progressText:SetPoint("BOTTOMRIGHT", progressHolder, "BOTTOMRIGHT", -6, 4)
    OneWoW_GUI:BindThemeColor(progressText, "text", "TEXT_SECONDARY")

    local api = AuctionsAPI()
    autoScanCheck = OneWoW_GUI:CreateCheckbox(contentFrame, {
        label = L["AH_PANEL_AUTO_SCAN"],
        checked = api and api.GetAutoScanOnOpen() or false,
        wrap = true,
        labelMaxWidth = 250,
        onClick = function(myself)
            local live = AuctionsAPI()
            if not live then return end
            live.SetAutoScanOnOpen(myself:GetChecked() and true or false)
        end,
    })

    autoScanDesc = OneWoW_GUI:CreateFS(contentFrame, 10)
    autoScanDesc:SetJustifyH("LEFT")
    autoScanDesc:SetJustifyV("TOP")
    autoScanDesc:SetWordWrap(true)
    autoScanDesc:SetText(L["AH_PANEL_AUTO_SCAN_DESC"])
    OneWoW_GUI:BindThemeColor(autoScanDesc, "text", "TEXT_MUTED")

    sourceHolder = OneWoW_GUI:CreateLayoutFrame(contentFrame)
    srcCtl = ItemPrices:AttachAHSourceControl(sourceHolder, {
        yOffset = 0,
        width = 200,
        onSelect = UpdateScanControls,
    })

    statusText = OneWoW_GUI:CreateFS(contentFrame, 11)
    statusText:SetJustifyH("LEFT")
    statusText:SetJustifyV("TOP")
    statusText:SetWordWrap(true)
    statusText:SetSpacing(3)
    OneWoW_GUI:BindThemeColor(statusText, "text", "TEXT_SECONDARY")

    disabledNote = OneWoW_GUI:CreateFS(contentFrame, 11)
    disabledNote:SetJustifyH("LEFT")
    disabledNote:SetJustifyV("TOP")
    disabledNote:SetWordWrap(true)
    disabledNote:SetText(L["AH_PANEL_EXTERNAL_SOURCE"])
    OneWoW_GUI:BindThemeColor(disabledNote, "text", "TEXT_WARNING")
    disabledNote:Hide()

    RelayoutPanel = function()
        if not contentFrame then return end
        local y = 0
        local btnH = scanBtn:GetHeight() or GUI.BUTTON_HEIGHT

        scanBtn:ClearAllPoints()
        scanBtn:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 0, y)
        y = y - btnH - 10

        progressHolder:ClearAllPoints()
        progressHolder:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 0, y)
        progressHolder:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", 0, y)
        y = y - PROGRESS_H - 10

        autoScanCheck:ClearAllPoints()
        autoScanCheck:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 0, y)
        local checkH = autoScanCheck:GetMeasuredHeight() or autoScanCheck:GetHeight() or GUI.CHECKBOX_SIZE
        y = y - checkH - 4

        autoScanDesc:ClearAllPoints()
        autoScanDesc:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 4, y)
        autoScanDesc:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", 0, y)
        autoScanDesc:SetText(L["AH_PANEL_AUTO_SCAN_DESC"])
        local descH = math.ceil(autoScanDesc:GetStringHeight() or 0)
        if descH < 14 then descH = AUTODESC_FALLBACK_H end
        autoScanDesc:SetHeight(descH)
        y = y - descH - 14

        sourceHolder:ClearAllPoints()
        sourceHolder:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 0, y)
        sourceHolder:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", 0, y)
        local srcLabelH = math.ceil((srcCtl and srcCtl.label and srcCtl.label:GetStringHeight()) or 0)
        local srcDescH = math.ceil((srcCtl and srcCtl.desc and srcCtl.desc:GetStringHeight()) or 0)
        local sourceH
        if srcLabelH > 0 and srcDescH > 0 then
            sourceH = srcLabelH + 4 + 32 + srcDescH + 8
        else
            sourceH = SOURCE_FALLBACK_H
        end
        sourceHolder:SetHeight(sourceH)
        y = y - sourceH - 6

        statusText:ClearAllPoints()
        statusText:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 4, y)
        statusText:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", 0, y)
        statusText:SetText(statusText:GetText() or "")

        disabledNote:ClearAllPoints()
        disabledNote:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 4, y)
        disabledNote:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", 0, y)
        disabledNote:SetText(L["AH_PANEL_EXTERNAL_SOURCE"])
    end

    AuctionHouseFrame:HookScript("OnHide", function()
        if panelTab then panelTab:SetChecked(false) end
        TogglePanel(false)
    end)

    RelayoutPanel()
    C_Timer.After(0, RelayoutPanel)

    OneWoW_GUI:RegisterFontRoot(panelFrame, RelayoutPanel)
    OneWoW_GUI:RegisterSettingsCallback("OnLanguageChanged", panelFrame, function()
        ApplyCopy()
        RefreshStatus()
        if RelayoutPanel then RelayoutPanel() end
    end)

    UpdateScanControls()
end

local ahShowHooked = false
local ensureTabAttempts = 0
local MAX_ENSURE_TAB_ATTEMPTS = 20

local function FinishEnsureTab()
    if not AuctionHouseFrame then
        ensureTabAttempts = ensureTabAttempts + 1
        if ensureTabAttempts < MAX_ENSURE_TAB_ATTEMPTS then
            C_Timer.After(0.1, function()
                OneWoW:WithAddon("Blizzard_AuctionHouseUI", FinishEnsureTab)
            end)
        end
        return
    end
    ensureTabAttempts = 0

    if not ahShowHooked then
        ahShowHooked = true
        AuctionHouseFrame:HookScript("OnShow", function()
            if panelTab then
                RepositionAuctionSidebar()
                panelTab:Show()
            else
                EnsureTab()
            end
            UpdateScanControls()
            TryAutoScan()
        end)
    end

    if panelTab then
        RepositionAuctionSidebar()
        panelTab:Show()
        return
    end

    OneWoW:EnsureLoaded("OneWoW_AltTracker_Auctions")
    BuildPanel()

    local sidebar = OneWoW_GUI:EnsureSideBar(AuctionHouseFrame, "AuctionHouseFrameTabSideBar")
    tabOpts = {
        name = "OneWoW_AHPricesTab",
        icon = BrandIcon(),
        tooltip = L["AH_PANEL_TAB_TOOLTIP"],
        onToggle = function(show)
            TogglePanel(show)
        end,
    }
    panelTab = OneWoW_GUI:CreateSideBarTab(sidebar, tabOpts)
    OneWoW_GUI:RegisterSettingsCallback("OnIconThemeChanged", panelTab, function()
        tabOpts.icon = BrandIcon()
        if panelTab.Icon then
            panelTab.Icon:SetTexture(tabOpts.icon)
        end
    end)
    RepositionAuctionSidebar()
    panelTab:Show()
end

EnsureTab = function()
    OneWoW:WithAddon("Blizzard_AuctionHouseUI", FinishEnsureTab)
end

function Panel:OnAuctionHouseOpen()
    C_Timer.After(0.1, function()
        EnsureTab()
        UpdateScanControls()
        TryAutoScan()
    end)
end

function Panel:Initialize()
    if initialized then return end
    initialized = true

    OneWoW:RegisterAddonLoadedWatcher("Blizzard_AuctionHouseUI", function()
        if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
            Panel:OnAuctionHouseOpen()
        end
    end)

    OneWoW:WithAddon("Blizzard_AuctionHouseUI", function()
        if AuctionHouseFrame and AuctionHouseFrame:IsShown() then
            Panel:OnAuctionHouseOpen()
        end
    end)
end

--- UI Test. Shows the docked price panel, opening the auction house frame when it is hidden.
function Panel:ShowForReview()
    local function Reveal()
        if not AuctionHouseFrame then
            return
        end
        if not AuctionHouseFrame:IsShown() then
            AuctionHouseFrame:Show()
        end
        EnsureTab()
        C_Timer.After(0.2, function()
            if not AuctionHouseFrame then
                return
            end
            if not AuctionHouseFrame:IsShown() then
                AuctionHouseFrame:Show()
            end
            if panelTab and not panelTab.owChecked and panelTab.owToggle then
                panelTab.owToggle()
            else
                TogglePanel(true)
            end
            if panelFrame then
                panelFrame:Raise()
            end
        end)
    end
    OneWoW:WithAddon("Blizzard_AuctionHouseUI", Reveal)
end
