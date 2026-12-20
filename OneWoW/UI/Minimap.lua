local _, ns = ...

ns.Minimap = {}
local MinimapMod = ns.Minimap

local contextMenu
local minimapBtn
local position

local OneWoW_GUI = OneWoW_GUI

local function EnsureContextMenu()
    if contextMenu then return contextMenu end
    contextMenu = OneWoW_GUI:CreateTreeMenu()
    return contextMenu
end

local function ShowContextMenu(anchorFrame)
    local entries = ns._minimapEntries or {}
    local oneWoWEntry
    local otherEntries = {}
    for _, item in ipairs(entries) do
        if item.addon == "OneWoW" then
            oneWoWEntry = item
        elseif _G[item.addon] ~= nil then
            tinsert(otherEntries, item)
        end
    end
    sort(otherEntries, function(a, b) return (a.label or "") < (b.label or "") end)

    local menuEntries = {}
    if oneWoWEntry then
        local run = oneWoWEntry.callback or function() ns.UI:Show() end
        tinsert(menuEntries, {
            label = oneWoWEntry.label,
            action = function()
                run()
            end,
        })
    end
    for _, item in ipairs(otherEntries) do
        local action = item.callback
        if not action and item.tabKey then
            local tabKey, subTabKey = item.tabKey, item.subTabKey
            action = function() ns.UI:Show(tabKey, subTabKey) end
        end
        if action then
            local hasErrorAlert = item.addon == "OneWoW_Utility_DevTool"
                and OneWoW_Utility_DevTool_API ~= nil
                and OneWoW_Utility_DevTool_API.HasCurrentSessionErrors()
            local run = action
            tinsert(menuEntries, {
                label = item.label,
                alert = hasErrorAlert or nil,
                action = function()
                    run()
                end,
            })
        end
    end

    if #menuEntries == 0 then return end
    EnsureContextMenu():Show(anchorFrame, menuEntries)
end

local function GetCurrentIcon()
    return OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"), true)
end

local function ShowMinimapTooltip(owner)
    GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
    local ar, ag, ab = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
    local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
    local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
    local L = ns.L
    GameTooltip:AddLine(L["ADDON_TITLE"], ar, ag, ab)
    GameTooltip:AddLine(L["MINIMAP_TOOLTIP_HINT"], sr, sg, sb, true)
    GameTooltip:AddLine(L["MINIMAP_RIGHT_CLICK"], mr, mg, mb, true)
    GameTooltip:Show()
end

local function HideMinimapTooltip()
    GameTooltip:Hide()
end

local function OnMinimapClick(self, button)
    if button == "LeftButton" then
        ns.UI:Toggle()
    elseif button == "RightButton" then
        ShowContextMenu(self)
    end
end

local function UpdatePosition(self)
    local angle = math.rad(position)
    local x, y = math.cos(angle), math.sin(angle)
    local width = Minimap:GetWidth() * 0.5
    local height = Minimap:GetHeight() * 0.5
    self:ClearAllPoints()
    self:SetPoint("CENTER", Minimap, "CENTER", math.floor(x * width), math.floor(y * height))
end

local function CreateMinimapButton()
    if minimapBtn then return end
    position = ns.db.global.minimap.minimapPos

    minimapBtn = OneWoW_GUI:CreateRoundIcon(Minimap, {
        size = 35,
        texture = GetCurrentIcon(),
    })
    OneWoW_MinimapButton = minimapBtn
    minimapBtn:SetFrameStrata("MEDIUM")
    minimapBtn:SetMovable(true)
    minimapBtn:EnableMouse(true)
    minimapBtn:RegisterForDrag("LeftButton", "RightButton")

    OneWoW_GUI:HandleButton(minimapBtn, {
        clicks = { "LeftButtonUp", "RightButtonUp" },
        onEnter = ShowMinimapTooltip,
        onLeave = HideMinimapTooltip,
        onClick = OnMinimapClick,
    })
    minimapBtn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function(myself)
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            position = math.deg(math.atan2((py / scale) - my, (px / scale) - mx)) % 360
            ns.db.global.minimap.minimapPos = position
            myself:Raise()
            UpdatePosition(myself)
        end)
    end)
    minimapBtn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    minimapBtn:SetScript("OnEvent", function(self)
        UpdatePosition(self)
    end)
    minimapBtn:RegisterEvent("LOADING_SCREEN_DISABLED")

    UpdatePosition(minimapBtn)
    minimapBtn:Show()
end

function MinimapMod:UpdateIcon()
    if minimapBtn then
        minimapBtn:SetRoundIcon({ texture = GetCurrentIcon() })
    end
    if MinimapMod._ldbPlugin then
        MinimapMod._ldbPlugin.icon = GetCurrentIcon()
    end
end

function MinimapMod:Initialize()
    local ldb = LibStub:GetLibrary("LibDataBroker-1.1")
    local plugin = ldb:NewDataObject("OneWoW", {
        type = "launcher",
        icon = GetCurrentIcon(),
        OnClick = OnMinimapClick,
        OnEnter = ShowMinimapTooltip,
        OnLeave = HideMinimapTooltip,
    })
    MinimapMod._ldbPlugin = plugin

    if OneWoW_GUI:GetSetting("minimap.hide") then return end

    CreateMinimapButton()
end

function MinimapMod:Show()
    if not minimapBtn then
        CreateMinimapButton()
    else
        minimapBtn:Show()
    end
end

function MinimapMod:Hide()
    if minimapBtn then minimapBtn:Hide() end
end

function MinimapMod:Toggle()
    OneWoW_GUI:SetSetting("minimap.hide", not OneWoW_GUI:GetSetting("minimap.hide"))
end

function MinimapMod:IsShown()
    return minimapBtn and minimapBtn:IsShown()
end

--- Opens the hub menu beside anchor. The minimap button passes itself.
---@param anchor Frame|nil
function MinimapMod:ShowMenu(anchor)
    ShowContextMenu(anchor or Minimap)
end

--- Hub minimap button frame (for badges / attachments). Suite units no longer
--- create their own LibDBIcon launchers.
---@return Frame|nil
function OneWoW_GUI:GetMinimapButton()
    return minimapBtn
end

ns:RegisterCoreLoginHandler("Minimap", function()
    MinimapMod:Initialize()
end, "early")
