-- Quest plates.
-- Tooltip quest titles pick the log entry (GetLogIndexForQuestID). Progress
-- comes from C_QuestLog.GetQuestObjectives. A finished objective hides the plate.
local _, ns = ...
---@diagnostic disable-next-line: unused-local
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local ICON_ATLAS = "ui-questtracker-objective-nub"
local ICON_SIZE = 16

M._byPlate = {}
M._byUnit = {}
M._all = {}

local function StillCounts(objective)
    return not objective.finished and objective.type ~= "player"
end

local function PercentText(objective, questID)
    local fromText = objective.text and (string.match(objective.text, "%((%d+)%%%)") or string.match(objective.text, "(%d+)%%"))
    if fromText then
        return fromText .. "%"
    end
    if objective.type == "progressbar" and questID then
        local pct = C_TaskQuest.GetQuestProgressBarInfo(questID)
        if type(pct) == "number" then
            return math.floor(pct + 0.5) .. "%"
        end
    end
end

local function ProgressPiece(objective, questID)
    local percent = PercentText(objective, questID)
    if percent then
        return percent
    end
    if objective.numRequired > 0 then
        return objective.numFulfilled .. "/" .. objective.numRequired
    end
    if objective.text ~= "" then
        return objective.text
    end
end

local function AddPiece(parts, objective, questID)
    local piece = ProgressPiece(objective, questID)
    if piece then
        tinsert(parts, piece)
    end
end

-- nil: tooltip could not be read. Otherwise quest ids in tooltip order.
local function ReadUnitQuests(unit)
    local data = C_TooltipInfo.GetUnit(unit)
    if not data or OneWoW.Restriction.IsSecretTable(data) then
        return nil
    end
    local lines = data.lines
    if not lines or OneWoW.Restriction.IsSecretTable(lines) then
        return nil
    end

    local order = {}
    local info = {}
    local questID
    for i = 1, #lines do
        local line = lines[i]
        if line and not OneWoW.Restriction.IsSecretTable(line) then
            local lineType = line.type
            if not OneWoW.Restriction.IsSecretValue(lineType) and lineType == Enum.TooltipDataLineType.QuestTitle then
                local id = line.id
                if id and not OneWoW.Restriction.IsSecretValue(id) and id > 0 then
                    questID = id
                    if not info[id] then
                        info[id] = { open = {}, sawObjective = false, sawOpen = false }
                        tinsert(order, id)
                    end
                else
                    questID = nil
                end
            elseif not OneWoW.Restriction.IsSecretValue(lineType) and lineType == Enum.TooltipDataLineType.QuestObjective and questID then
                local bucket = info[questID]
                bucket.sawObjective = true
                local done = line.completed
                local open = OneWoW.Restriction.IsSecretValue(done) or not done
                if open then
                    bucket.sawOpen = true
                    local text = line.leftText
                    if text and not OneWoW.Restriction.IsSecretValue(text) and text ~= "" then
                        bucket.open[text] = true
                    end
                end
            end
        end
    end
    return order, info
end

-- nil: this unit no longer counts. "" : icon only. string: progress line.
local function ProgressForUnit(unit)
    local order, info = ReadUnitQuests(unit)
    if not order or #order == 0 then
        return ""
    end

    local parts = {}
    local counted = false
    local sawLogQuest = false
    for i = 1, #order do
        local questID = order[i]
        if C_QuestLog.GetLogIndexForQuestID(questID) then
            sawLogQuest = true
            local bucket = info[questID]
            local finishedOnUnit = bucket.sawObjective and not bucket.sawOpen
            if not finishedOnUnit and not C_QuestLog.IsComplete(questID) and not C_QuestLog.IsFailed(questID) then
                local objectives = C_QuestLog.GetQuestObjectives(questID)
                if objectives then
                    local hasOpenText = next(bucket.open) ~= nil
                    local used = false
                    for j = 1, #objectives do
                        local objective = objectives[j]
                        if StillCounts(objective) and (not hasOpenText or bucket.open[objective.text]) then
                            used = true
                            counted = true
                            AddPiece(parts, objective, questID)
                        end
                    end
                    if not used and hasOpenText then
                        for j = 1, #objectives do
                            local objective = objectives[j]
                            if StillCounts(objective) then
                                counted = true
                                AddPiece(parts, objective, questID)
                            end
                        end
                    end
                end
            end
        end
    end

    if counted then
        return table.concat(parts, " | ")
    end
    if not sawLogQuest then
        return ""
    end
    return nil
end

local function PlateAnchor(namePlate)
    local unitFrame = namePlate.UnitFrame
    if unitFrame then
        return unitFrame.name or unitFrame.healthBar or unitFrame
    end
    return namePlate
end

local function PlaceWidget(widget, namePlate)
    local anchor = PlateAnchor(namePlate)
    widget:ClearAllPoints()
    widget:SetPoint("BOTTOM", anchor, "TOP", 0, 6)
    widget:SetFrameLevel((anchor.GetFrameLevel and anchor:GetFrameLevel() or namePlate:GetFrameLevel()) + 5)
end

local function CreateWidget(namePlate)
    local widget = OneWoW_GUI:CreateLayoutFrame(namePlate, {
        width = ICON_SIZE,
        height = ICON_SIZE,
    })
    PlaceWidget(widget, namePlate)

    local icon = widget:CreateTexture(nil, "OVERLAY")
    icon:SetAtlas(ICON_ATLAS, false)
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("CENTER")

    local text = OneWoW_GUI:CreateFS(widget, 12, "OVERLAY")
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
    text:SetJustifyH("LEFT")
    text:SetJustifyV("MIDDLE")
    text:SetWordWrap(false)
    text:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    widget.text = text

    OneWoW_GUI:RegisterFontRoot(widget)
    widget:Hide()
    return widget
end

function M:WidgetFor(namePlate)
    local widget = self._byPlate[namePlate]
    if widget then
        return widget
    end
    widget = CreateWidget(namePlate)
    self._byPlate[namePlate] = widget
    tinsert(self._all, widget)
    return widget
end

function M:HideUnit(unit)
    local widget = self._byUnit[unit]
    if not widget then
        return
    end
    self._byUnit[unit] = nil
    if widget.unit == unit then
        widget.unit = nil
        widget:Hide()
    end
end

local function ApplyProgress(widget, progress)
    if progress ~= "" and ns.ModuleRegistry:GetToggleValue("questplates", "showProgress") then
        widget.text:SetText(progress)
        widget.text:Show()
    else
        widget.text:SetText("")
        widget.text:Hide()
    end
end

function M:UpdateUnit(unit)
    if UnitIsPlayer(unit) then
        self:HideUnit(unit)
        return
    end
    local progress = ProgressForUnit(unit)
    local related = C_QuestLog.UnitIsRelatedToActiveQuest(unit)
    if progress == nil or (progress == "" and not related) then
        self:HideUnit(unit)
        return
    end
    local namePlate = C_NamePlate.GetNamePlateForUnit(unit)
    if not namePlate or namePlate:IsForbidden() then
        return
    end
    local widget = self:WidgetFor(namePlate)
    PlaceWidget(widget, namePlate)
    if widget.unit and widget.unit ~= unit then
        self._byUnit[widget.unit] = nil
    end
    widget.unit = unit
    self._byUnit[unit] = widget
    ApplyProgress(widget, progress)
    widget:Show()
end

function M:RefreshShown()
    local plates = C_NamePlate.GetNamePlates()
    for i = 1, #plates do
        local plate = plates[i]
        if not plate:IsForbidden() then
            local unit = plate.unitToken
            if unit then
                self:UpdateUnit(unit)
            end
        end
    end
end

function M:OnEnable()
    if not self._frame then
        self._frame = CreateFrame("Frame", "OneWoW_QoL_QuestPlates")
        self._frame:SetScript("OnEvent", function(_, event, unit)
            if event == "NAME_PLATE_UNIT_REMOVED" then
                self:HideUnit(unit)
            elseif event == "NAME_PLATE_UNIT_ADDED" then
                self:UpdateUnit(unit)
            else
                self:RefreshShown()
            end
        end)
    end
    self._frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    self._frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    self._frame:RegisterEvent("QUEST_LOG_UPDATE")
    self._frame:RegisterEvent("UNIT_QUEST_LOG_CHANGED")
    self._ticker = C_Timer.NewTicker(0.4, function()
        if ns.ModuleRegistry:IsEnabled("questplates") then
            self:RefreshShown()
        end
    end)
    self:RefreshShown()
end

function M:OnDisable()
    if self._ticker then
        self._ticker:Cancel()
        self._ticker = nil
    end
    if self._frame then
        self._frame:UnregisterAllEvents()
    end
    for i = 1, #self._all do
        local widget = self._all[i]
        widget.unit = nil
        widget:Hide()
    end
    wipe(self._byUnit)
end

function M:OnToggle(toggleId)
    if toggleId ~= "showProgress" then
        return
    end
    if not ns.ModuleRegistry:IsEnabled("questplates") then
        return
    end
    self:RefreshShown()
end
