local _, ns = ...
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local GUI = OneWoW_GUI.Constants.GUI
local PIN_SIZE = GUI.CHECKBOX_SIZE
local TRANSPORT_ATLAS = { "taxi", "flight", "boat", "zeppelin", "ship", "tram", "transport", "dock" }

local pins = {}
local pinCount = 0
local installed = false
local zoneHolder
local zoneFS
local zoneWash
local zoneColorKey
local labels = {}
local labelMapID
local levelCache = {}

local function GetToggle(id)
    return ns.ModuleRegistry:GetToggleValue("map_world_tools", id)
end

local function ModuleOn()
    return ns.ModuleRegistry:IsEnabled("map_world_tools")
end

local function Coords(position)
    if not position then return nil end
    if position.GetXY then
        return position:GetXY()
    end
    return position.x, position.y
end

local function IsTransportAtlas(atlas)
    if not atlas or atlas == "" then return false end
    local lower = atlas:lower()
    for i = 1, #TRANSPORT_ATLAS do
        if lower:find(TRANSPORT_ATLAS[i], 1, true) then
            return true
        end
    end
    return false
end

local function FactionVisible(nodeFaction)
    if nodeFaction == nil or nodeFaction == Enum.FlightPathFaction.Neutral then
        return true
    end
    local player = UnitFactionGroup("player")
    if player == "Horde" then
        return nodeFaction == Enum.FlightPathFaction.Horde
    end
    if player == "Alliance" then
        return nodeFaction == Enum.FlightPathFaction.Alliance
    end
    return true
end

local function HidePins()
    for i = 1, #pins do
        pins[i]:Hide()
    end
    pinCount = 0
end

local function AcquirePin(canvas)
    pinCount = pinCount + 1
    local pin = pins[pinCount]
    if not pin then
        pin = CreateFrame("Frame", nil, canvas)
        pin:SetSize(PIN_SIZE, PIN_SIZE)
        pin:EnableMouse(false)
        pin.icon = pin:CreateTexture(nil, "OVERLAY")
        pin.icon:SetAllPoints()
        pins[pinCount] = pin
    end
    pin:SetParent(canvas)
    pin:Show()
    return pin
end

local function LayoutPin(pin)
    local canvas = WorldMapFrame:GetCanvas()
    if not canvas or not pin.nx or not pin.ny then return end
    local width, height = canvas:GetSize()
    if not width or width <= 0 or not height or height <= 0 then return end
    pin:ClearAllPoints()
    pin:SetPoint("CENTER", canvas, "TOPLEFT", pin.nx * width, -(pin.ny * height))
end

local function LayoutPins()
    for i = 1, pinCount do
        LayoutPin(pins[i])
    end
end

local function AddPin(canvas, seen, x, y, atlas)
    if not x or not y then return end
    local key = math.floor(x * 1000 + 0.5) .. ":" .. math.floor(y * 1000 + 0.5)
    if seen[key] then return end
    seen[key] = true
    local pin = AcquirePin(canvas)
    pin.nx, pin.ny = x, y
    if atlas and atlas ~= "" then
        pin.icon:SetAtlas(atlas)
    else
        pin.icon:SetAtlas("TaxiNode_Neutral")
    end
    LayoutPin(pin)
end

-- GetAllTaxiNodes only returns nodes while a flight master window is open.
-- World-map pins use GetTaxiNodesForMap plus transport map links from the client.
function M:RefreshTravelPins()
    if not WorldMapFrame then return end
    local canvas = WorldMapFrame:GetCanvas()
    if not canvas then return end
    HidePins()
    if not ModuleOn() or not GetToggle("travelPins") then return end
    local mapID = WorldMapFrame:GetMapID()
    if not mapID then return end

    local seen = {}
    local nodes = C_TaxiMap.GetTaxiNodesForMap(mapID)
    if nodes then
        for i = 1, #nodes do
            local node = nodes[i]
            if FactionVisible(node.faction) then
                local x, y = Coords(node.position)
                AddPin(canvas, seen, x, y, node.atlasName)
            end
        end
    end

    local links = C_Map.GetMapLinksForMap(mapID)
    if links then
        for i = 1, #links do
            local link = links[i]
            if IsTransportAtlas(link.atlasName) then
                local x, y = Coords(link.position)
                AddPin(canvas, seen, x, y, link.atlasName)
            end
        end
    end
end

local function HideZoneLine()
    if zoneHolder then
        zoneHolder:Hide()
    end
end

local function LevelsFor(mapID)
    local cached = levelCache[mapID]
    if cached ~= nil then
        if cached == false then return nil end
        return cached.minLevel, cached.maxLevel
    end
    local minLevel, maxLevel = C_Map.GetMapLevels(mapID)
    if type(minLevel) ~= "number" or type(maxLevel) ~= "number" then
        levelCache[mapID] = false
        return nil
    end
    levelCache[mapID] = { minLevel = minLevel, maxLevel = maxLevel }
    return minLevel, maxLevel
end

local function WalkLabels(frame)
    if not frame or not frame.GetRegions then return end
    local regions = { frame:GetRegions() }
    for i = 1, #regions do
        local region = regions[i]
        if region ~= zoneFS and region.GetText and region:IsObjectType("FontString") then
            tinsert(labels, region)
        end
    end
    if not frame.GetChildren then return end
    local children = { frame:GetChildren() }
    for i = 1, #children do
        WalkLabels(children[i])
    end
end

local function RebuildLabels()
    wipe(labels)
    local canvas = WorldMapFrame:GetCanvas()
    WalkLabels(canvas)
    WalkLabels(WorldMapFrame.ScrollContainer)
    labelMapID = WorldMapFrame:GetMapID()
end

local function FindZoneLabel(name)
    if not name or name == "" then return nil end
    for i = 1, #labels do
        local fs = labels[i]
        if fs:IsShown() and fs:GetText() == name then
            return fs
        end
    end
end

local function RefitZoneLine(shown)
    zoneWash:Refit({
        padX = 4,
        padY = 2,
        justifyH = "CENTER",
        shown = shown,
    })
end

local function EnsureZoneLine(canvas)
    if zoneHolder then return end
    zoneHolder = OneWoW_GUI:CreateLayoutFrame(canvas, {
        width = 1,
        height = 1,
    })
    zoneHolder:EnableMouse(false)
    zoneFS = OneWoW_GUI:CreateFS(zoneHolder, 12, "OVERLAY")
    zoneFS:SetPoint("TOP", zoneHolder, "TOP", 0, 0)
    zoneFS:SetJustifyH("CENTER")
    OneWoW_GUI:BindThemeColor(zoneFS, "text", "TEXT_PRIMARY")
    zoneColorKey = "TEXT_PRIMARY"
    zoneWash = OneWoW_GUI:CreateTextWash(zoneFS, {
        parent = zoneHolder,
        padX = 4,
        padY = 2,
        justifyH = "CENTER",
        shown = false,
    })
    OneWoW_GUI:RegisterFontRoot(zoneHolder, function()
        RefitZoneLine(zoneHolder:IsShown())
    end)
    zoneHolder:Hide()
end

local function LevelColorKey(minLevel, maxLevel)
    local playerLevel = UnitLevel("player")
    if playerLevel < minLevel then
        return "TEXT_WARNING"
    end
    if playerLevel > maxLevel then
        return "TEXT_MUTED"
    end
    return "TEXT_FEATURES_ENABLED"
end

function M:UpdateZoneLevel()
    if not ModuleOn() or not GetToggle("zoneLevels") or not WorldMapFrame or not WorldMapFrame:IsShown() then
        HideZoneLine()
        return
    end
    local mapID = WorldMapFrame:GetMapID()
    local info = mapID and C_Map.GetMapInfo(mapID)
    if not info or info.mapType ~= Enum.UIMapType.Continent then
        HideZoneLine()
        return
    end
    local x, y = WorldMapFrame:GetNormalizedCursorPosition()
    if not x or not y then
        HideZoneLine()
        return
    end
    local hovered = C_Map.GetMapInfoAtPosition(mapID, x, y)
    if not hovered or not hovered.mapID or hovered.mapID == mapID then
        HideZoneLine()
        return
    end
    local minLevel, maxLevel = LevelsFor(hovered.mapID)
    if not minLevel or maxLevel < 1 then
        HideZoneLine()
        return
    end

    local canvas = WorldMapFrame:GetCanvas()
    if not canvas then return end
    EnsureZoneLine(canvas)
    if labelMapID ~= mapID then
        RebuildLabels()
    end

    local key = LevelColorKey(minLevel, maxLevel)
    if key ~= zoneColorKey then
        zoneColorKey = key
        OneWoW_GUI:BindThemeColor(zoneFS, "text", key)
    end
    zoneFS:SetText(string.format(L["MAPWORLD_ZONE_LEVEL"], minLevel, maxLevel))
    RefitZoneLine(true)

    local label = FindZoneLabel(hovered.name)
    zoneHolder:ClearAllPoints()
    if label then
        zoneHolder:SetParent(label:GetParent() or canvas)
        zoneHolder:SetPoint("TOP", label, "BOTTOM", 0, -2)
    else
        local width, height = canvas:GetSize()
        zoneHolder:SetParent(canvas)
        zoneHolder:SetPoint("TOP", canvas, "TOPLEFT", x * width, -(y * height) - GUI.PADDING)
    end
    zoneHolder:Show()
end

local function OnMapChanged()
    labelMapID = nil
    M:RefreshTravelPins()
end

local function Install()
    if installed or not WorldMapFrame then return end
    local canvas = WorldMapFrame:GetCanvas()
    if not canvas then return end
    installed = true
    hooksecurefunc(WorldMapFrame, "OnMapChanged", OnMapChanged)
    WorldMapFrame:HookScript("OnShow", OnMapChanged)
    canvas:HookScript("OnSizeChanged", LayoutPins)
    EnsureZoneLine(canvas)
    local watcher = CreateFrame("Frame", nil, WorldMapFrame)
    watcher:SetAllPoints(WorldMapFrame)
    watcher:EnableMouse(false)
    watcher:SetScript("OnUpdate", function()
        M:UpdateZoneLevel()
    end)
end

function M:StartForeverMap()
    if C_AddOns.IsAddOnLoaded("Blizzard_WorldMap") then
        Install()
        M:RefreshTravelPins()
    end
    if not M._foreverMapWatch then
        M._foreverMapWatch = true
        OneWoW:RegisterAddonLoadedWatcher("Blizzard_WorldMap", function()
            Install()
            M:RefreshTravelPins()
        end)
    end
end

function M:StopForeverMap()
    HidePins()
    HideZoneLine()
end

local prevEnable = M.OnEnable
local prevDisable = M.OnDisable
local prevToggle = M.OnToggle

function M:OnEnable()
    if prevEnable then
        prevEnable(self)
    end
    self:StartForeverMap()
end

function M:OnDisable()
    if prevDisable then
        prevDisable(self)
    end
    self:StopForeverMap()
end

function M:OnToggle(toggleId, value)
    if prevToggle then
        prevToggle(self, toggleId, value)
    end
    if toggleId == "travelPins" or toggleId == "zoneLevels" then
        self:RefreshTravelPins()
        if toggleId == "zoneLevels" and not value then
            HideZoneLine()
        end
    end
end
