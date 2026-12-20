local _, ns = ...

local UI = ns.UI

local OneWoW_GUI = OneWoW_GUI

local STATUS_TEX_OK  = "Interface\\RaidFrame\\ReadyCheck-Ready"
local STATUS_TEX_BAD = "Interface\\RaidFrame\\ReadyCheck-NotReady"

local ATLAS_HUB_TAB    = "common-icon-forwardarrow"
local ATLAS_STANDALONE = "common-icon-exit"

local STANDALONE_SLASH = {
    OneWoW_Bags            = "ONEWOW_BAGS",
    OneWoW_DirectDeposit   = "ONEWOW_DD_TOGGLE",
    OneWoW_ShoppingList    = "ONEWOW_SHOPPINGLIST",
    OneWoW_Mail            = "ONEWOW_MAIL",
    OneWoW_Utility_DevTool = "ONEWOW_DEVTOOL",
}

local STATE_ALL, STATE_SOME, STATE_NOTLOADED, STATE_PENDING_DISABLE, STATE_NONE, STATE_MISSING =
    "all", "some", "notloaded", "pendingdisable", "none", "missing"

local function MapFeatureUnitState(unitState)
    if unitState == "all" then return STATE_ALL
    elseif unitState == "some" then return STATE_SOME
    elseif unitState == "not_loaded" then return STATE_NOTLOADED
    elseif unitState == "pending_disable" then return STATE_PENDING_DISABLE
    elseif unitState == "disabled" then return STATE_NONE
    else return STATE_MISSING end
end

local function IsOpenableState(state)
    return state == STATE_ALL or state == STATE_SOME or state == STATE_PENDING_DISABLE
end

function UI:CreateHomeTab(parent)
    local L = ns.L
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_HomeScroll")

    local rowRefreshers = {}
    local faceRefreshers = {}
    local coreVersion = ns:GetAddonVersion("OneWoW")
    local catalog = ns.FirstRun.CATALOG

    local DISCORD_URL = "https://discord.gg/6vnabDVnDu"
    local WEBSITE_URL = "https://onewow.net/"

    local header = OneWoW_GUI:CreateBrandHeader(content, {
        logo = OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"), true),
        logoSize = 128,
        thanksTitle = L["HOME_SPECIAL_THANKS"],
        thanksNames = L["HOME_THANKS_NAMES"],
        links = {
            {
                text = L["HOME_WHATS_NEW"],
                onClick = function()
                    ns.WhatsNew:Show(true)
                end,
            },
            {
                text = L["LINK_ONEWOW_HOME"],
                side = "right",
                onClick = function()
                    OneWoW_GUI:ShowCopyURLDialog(L["LINK_ONEWOW_HOME"], WEBSITE_URL)
                end,
            },
            {
                text = L["DISCORD"],
                side = "right",
                onClick = function()
                    OneWoW_GUI:ShowCopyURLDialog(L["DISCORD"], DISCORD_URL)
                end,
            },
        },
    })
    local summaryBar = OneWoW_GUI:CreateStatusLine(content)
    summaryBar:SetCenter(coreVersion or "")
    local manageLink = OneWoW_GUI:CreateTextLink(summaryBar, {
        text = L["HOME_MANAGE_LINK"],
        fontSize = 12,
        nav = true,
        onClick = function()
            UI:OpenManageFeatures()
        end,
    })
    manageLink:SetPoint("RIGHT", summaryBar, "RIGHT", -12, 0)

    local gridHost = OneWoW_GUI:CreateCardGrid(content, 3)
    function gridHost:Measure()
        return self:GetMeasuredHeight()
    end

    local function CreateAddonCard(entry)
        local addonName = entry.addonName
        local manifest = ns:GetManifestByAddon(addonName)
        local isHub = manifest and manifest.module ~= nil
        local state

        local function OpenFeature()
            local function fallback()
                if isHub then
                    UI:Show(manifest.module)
                    return
                end
                local slashKey = STANDALONE_SLASH[addonName]
                local handler = slashKey and SlashCmdList[slashKey]
                if handler then
                    handler("")
                end
            end
            OneWoW:ResolveFeatureIconClick(addonName, fallback)()
        end

        local card = OneWoW_GUI:CreateFeatureStatusCard(gridHost, {
            addonName = addonName,
            title = L[entry.labelKey],
            summary = L[entry.summaryKey],
            onClick = function()
                if IsOpenableState(state) then
                    OpenFeature()
                end
            end,
        })

        -- The card's hover paint reapplies its muted/unmuted vertex color.
        local function PaintAlert()
            if IsOpenableState(state) then
                OneWoW:ApplyFeatureIconAlert(card.icon, addonName)
            end
        end
        card:HookScript("OnEnter", PaintAlert)
        card:HookScript("OnLeave", PaintAlert)

        local function PaintFace()
            local openable = IsOpenableState(state)
            -- The red Dev Tools error face takes precedence over custom art.
            local design
            if not OneWoW:FeatureIconHasAlert(addonName) then
                design = OneWoW_GUI:GetIconSlot("feature:" .. addonName)
            end
            local canvas = OneWoW_GUI:ApplyIconDesign(card.featureIcon, design, card.icon:GetWidth(), nil, openable)
            card.icon:SetShown(not canvas)
            if canvas then
                canvas:SetAlpha(openable and 1 or 0.55)
            else
                PaintAlert()
            end
        end

        local function ApplyState()
            state = MapFeatureUnitState(ns:GetFeatureUnitState(addonName))
            local openable = IsOpenableState(state)
            local version = ns:GetAddonVersion(addonName) or ""
            local commands = OneWoW_GUI:GetAddonCommandLines(addonName)

            card:SetHoverable(openable or state == STATE_NONE or state == STATE_NOTLOADED)
            card:SetMuted(not openable)
            card:SetAlert(false)

            local tex, color, tip
            if state == STATE_ALL or state == STATE_PENDING_DISABLE then
                tex, color, tip = STATUS_TEX_OK, "TEXT_FEATURES_ENABLED", L["HOME_STATUS_ALL"]
            elseif state == STATE_SOME then
                tex, color, tip = STATUS_TEX_OK, "TEXT_MUTED", L["HOME_STATUS_SOME"]
            elseif state == STATE_NOTLOADED then
                tex, color, tip = STATUS_TEX_OK, "TEXT_WARNING", L["HOME_STATUS_NOTLOADED"]
            elseif state == STATE_NONE then
                tex, color, tip = STATUS_TEX_BAD, nil, L["HOME_STATUS_NONE"]
            else
                tex, color, tip = STATUS_TEX_BAD, "TEXT_MUTED", L["HOME_STATUS_NOT_FOUND"]
            end
            card:SetStatus(tex, color, tip)

            card:SetCommands(commands)
            if state == STATE_MISSING then
                card:SetAction(nil)
                card:SetMarker(nil)
                card:SetFooter(L["HOME_NOT_INSTALLED"], version)
            elseif not openable then
                card:SetAction(ENABLE, function()
                    UI:OpenManageFeatures()
                end)
                card:SetMarker(nil)
                card:SetFooter(nil, version)
            else
                card:SetAction(nil)
                card:SetMarker(isHub and ATLAS_HUB_TAB or ATLAS_STANDALONE)
                card:SetFooter(nil, version)
            end
            PaintFace()
        end

        ApplyState()
        rowRefreshers[#rowRefreshers + 1] = ApplyState
        faceRefreshers[#faceRefreshers + 1] = PaintFace
        return card
    end

    for _, entry in ipairs(catalog) do
        gridHost:Add(CreateAddonCard(entry))
    end

    local noticeHost = OneWoW_GUI:CreateLayoutFrame(content)
    noticeHost:SetHeight(1)
    function noticeHost:Measure()
        return self:GetHeight() or 1
    end
    local noticeRows = {}

    local laying = false
    local function Relayout()
        if laying then return end
        laying = true
        local stack = { header, summaryBar, gridHost }
        if noticeHost:IsShown() then
            stack[#stack + 1] = noticeHost
        end
        OneWoW_GUI:LayoutSettingsCards(content, stack)
        laying = false
    end

    local function RefreshSummary()
        local items, loaded = ns:EvaluateSuiteAttention()
        local attention = #items
        local fmt = (attention == 1) and L["HOME_SUMMARY_FORMAT_ONE"] or L["HOME_SUMMARY_FORMAT"]
        summaryBar:SetText(string.format(fmt, loaded, attention))
        summaryBar:SetStatus(STATUS_TEX_OK, attention > 0 and "TEXT_WARNING" or "TEXT_FEATURES_ENABLED")

        for _, row in ipairs(noticeRows) do
            row:Hide()
        end
        for i, item in ipairs(items) do
            local row = noticeRows[i]
            if not row then
                row = OneWoW_GUI:CreateNoticeRow(noticeHost)
                noticeRows[i] = row
            end
            local attentionId = item.id
            local canDismiss = item.dismissable
            row:SetNotice(item.text, canDismiss and L["HOME_ATTENTION_DISMISS"] or nil, canDismiss and function()
                ns:DismissFeatureAttention(attentionId)
            end or nil)
            row:Show()
        end
        OneWoW_GUI:LayoutNoticeRows(noticeHost, noticeRows)
        Relayout()
    end

    rowRefreshers[#rowRefreshers + 1] = RefreshSummary
    RefreshSummary()

    local function RefreshAll()
        for _, fn in ipairs(rowRefreshers) do fn() end
    end
    parent.RefreshStatus = RefreshAll
    parent:HookScript("OnShow", RefreshAll)
    OneWoW_GUI:RegisterIconDesignCallback(UI, function()
        if not parent:IsVisible() then return end
        for _, paint in ipairs(faceRefreshers) do paint() end
    end)
    gridHost:HookScript("OnSizeChanged", Relayout)
    EventRegistry:UnregisterCallback(OneWoW:GetFeatureIconAlertEvent(), UI)
    EventRegistry:RegisterCallback(OneWoW:GetFeatureIconAlertEvent(), RefreshAll, UI)
end
