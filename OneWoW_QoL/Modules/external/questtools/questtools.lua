local _, ns = ...
local OneWoW_GUI = OneWoW_GUI

local QuestToolsModule, L = ns.ModuleRegistry:Current()
if not QuestToolsModule then return end

local collapsedCards = {}

local MODIFIER_FNS = {
    SHIFT = IsShiftKeyDown,
    CTRL = IsControlKeyDown,
    ALT = IsAltKeyDown,
}

local function GetToggle(id)
    return ns.ModuleRegistry:GetToggleValue("questtools", id)
end

local function GetModifierKey()
    local key = ns.ModuleRegistry:GetModuleBucket("questtools").modifierKey
    if key == "SHIFT" or key == "CTRL" or key == "ALT" then
        return key
    end
    return "SHIFT"
end

local function SetModifierKey(key)
    if key ~= "SHIFT" and key ~= "CTRL" and key ~= "ALT" then return end
    ns.ModuleRegistry:GetModuleBucket("questtools").modifierKey = key
end

local function ModifierLabel(key)
    if key == "CTRL" then return CTRL_KEY_TEXT end
    if key == "ALT" then return ALT_KEY_TEXT end
    return SHIFT_KEY_TEXT
end

local function ModifierHeld()
    local fn = MODIFIER_FNS[GetModifierKey()] or IsShiftKeyDown
    return fn()
end

local function ShouldAutomate()
    local held = ModifierHeld()
    if GetToggle("require_modifier") then
        return held
    end
    return not held
end

-- Gossip and greeting rows know frequency and trivial before the detail window opens.
-- Gold and currency show up only on the offer, so those wait for QUEST_DETAIL.
local function SkipPreview(frequency, isTrivial)
    if GetToggle("skipDailies") and frequency == Enum.QuestFrequency.Daily then
        return true
    end
    if GetToggle("skipWeeklies") and frequency == Enum.QuestFrequency.Weekly then
        return true
    end
    if GetToggle("skipTrivial") and isTrivial then
        return true
    end
    return false
end

local function OfferedQuestCosts()
    local questID = GetQuestID()
    if questID > 0 and C_QuestLog.GetRequiredMoney(questID) > 0 then
        return true
    end
    if GetQuestMoneyToGet() > 0 then
        return true
    end
    local numCurrencies = GetNumQuestCurrencies()
    for i = 1, numCurrencies do
        local info = C_QuestOffer.GetQuestRequiredCurrencyInfo(i)
        if info and info.requiredAmount > 0 then
            return true
        end
    end
    return false
end

local function SkipOfferedQuest()
    if GetToggle("skipDailies") and QuestIsDaily() then
        return true
    end
    if GetToggle("skipWeeklies") and QuestIsWeekly() then
        return true
    end
    if GetToggle("skipTrivial") then
        local questID = GetQuestID()
        if questID > 0 and C_QuestLog.IsQuestTrivial(questID) then
            return true
        end
    end
    if GetToggle("skipCost") and OfferedQuestCosts() then
        return true
    end
    return false
end

-- The game already accepted this quest (item or area discovery). Close the
-- detail window. Do not call AcceptQuest.
local function CloseAcceptedDetail()
    if not ns.ModuleRegistry:IsEnabled("questtools") then return end
    if not QuestFrame:IsShown() or not QuestFrameDetailPanel:IsShown() then return end
    if not QuestGetAutoAccept() then return end
    if QuestFrame.autoQuest then
        AcknowledgeAutoAcceptQuest()
    else
        CloseQuest()
    end
    if QuestFrame:IsShown() then
        HideUIPanel(QuestFrame)
    end
end

local function SelectGossipOption(opt)
    if opt.gossipOptionID ~= nil then
        C_GossipInfo.SelectOption(opt.gossipOptionID)
        return true
    end
    if opt.orderIndex ~= nil then
        C_GossipInfo.SelectOptionByIndex(opt.orderIndex)
        return true
    end
    return false
end

local function ActiveComplete(quests)
    for _, questInfo in ipairs(quests) do
        if questInfo.isComplete == true or questInfo.isComplete == 1 then
            return questInfo
        end
    end
    return nil
end

local function FirstAcceptableAvailable(quests)
    for _, questInfo in ipairs(quests) do
        if not SkipPreview(questInfo.frequency, questInfo.isTrivial) then
            return questInfo
        end
    end
    return nil
end

local function GetDisplayedTextFromGossipButton(btn)
    if not btn then return nil end
    if btn.GetText then
        local t = btn:GetText()
        if type(t) == "string" and t ~= "" then return t end
    end
    local regions = { btn:GetRegions() }
    for _, rr in ipairs(regions) do
        if rr.GetText and rr:GetObjectType() == "FontString" then
            local t = rr:GetText()
            if type(t) == "string" and t ~= "" then return t end
        end
    end
    return nil
end

function QuestToolsModule:GetGossipDisplayedButtonTexts()
    local out = {}
    local gf = GossipFrame
    if not gf or not gf:IsShown() then return out end
    local scrollTarget = gf.GreetingPanel and gf.GreetingPanel.ScrollBox and gf.GreetingPanel.ScrollBox.ScrollTarget
    if not scrollTarget then return out end
    local children = { scrollTarget:GetChildren() }
    for _, child in ipairs(children) do
        if child and child.GetObjectType and child:GetObjectType() == "Button" then
            local t = GetDisplayedTextFromGossipButton(child)
            if t then
                out[#out + 1] = t
            end
        end
    end
    return out
end

function QuestToolsModule:DebugPrintGossipApiVsUi()
    print(L["QUESTTOOLS_DEBUG_HEADER"])

    local opts = C_GossipInfo.GetOptions()
    if opts then
        for _, o in pairs(opts) do
            print(string.format(L["QUESTTOOLS_DEBUG_API_LINE"], tostring(o.orderIndex), tostring(o.name), tostring(o.icon)))
        end
    else
        print(L["QUESTTOOLS_DEBUG_API_NIL"])
    end

    print(L["QUESTTOOLS_DEBUG_UI_HEADER"])
    local lines = self:GetGossipDisplayedButtonTexts()
    if #lines == 0 then
        print(L["QUESTTOOLS_DEBUG_UI_NONE"])
    else
        for i, line in ipairs(lines) do
            print("   ", i, line)
        end
    end
end

local function NormalizeGossipTextForMatch(text)
    if not text then return "" end
    local s = text
    s = s:gsub("|H[^|]+|h([^|]*)|h", "%1")
    for _ = 1, 12 do
        local before = s
        s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        if s == before then break end
    end
    s = s:gsub("|T[^|]+|t", "")
    s = s:gsub("^%s+", "")
    return s
end

local function HasQuestGossipMarker(name)
    if not name or name == "" then return false end
    local plain = "(quest)"
    if string.find(name:lower(), plain, 1, true) then return true end
    local s = NormalizeGossipTextForMatch(name)
    return string.find(s:lower(), plain, 1, true) ~= nil
end

function QuestToolsModule:IsGossipOptionChoosable(opt)
    if not opt then return false end
    if opt.status ~= nil then
        local S = Enum.GossipOptionStatus
        if opt.status == S.Locked or opt.status == S.Unavailable then
            return false
        end
    end
    return true
end

local function HasQuestLabelPrependFlag(opt)
    if not opt or opt.flags == nil then return false end
    return FlagsUtil.IsSet(opt.flags, Enum.GossipOptionRecFlags.QuestLabelPrepend)
end

local function ResolveIndexedGossipHits(hits, texts, byOrder)
    if #hits == 0 then return nil end
    if #hits == 1 then return hits[1].opt end
    local withDisplayQuest = {}
    for _, hit in ipairs(hits) do
        local t = texts[hit.index]
        if t and HasQuestGossipMarker(t) then
            withDisplayQuest[#withDisplayQuest + 1] = hit.opt
        end
    end
    if #withDisplayQuest == 1 then return withDisplayQuest[1] end
    if #withDisplayQuest > 1 then
        table.sort(withDisplayQuest, byOrder)
        return withDisplayQuest[1]
    end
    table.sort(hits, function(a, b)
        return (a.opt.orderIndex or math.huge) < (b.opt.orderIndex or math.huge)
    end)
    return hits[1].opt
end

function QuestToolsModule:PickQuestGossipOption()
    local options = C_GossipInfo.GetOptions()
    if not options then return nil end
    local list = {}
    for _, o in pairs(options) do
        list[#list + 1] = o
    end
    table.sort(list, function(a, b)
        return (a.orderIndex or math.huge) < (b.orderIndex or math.huge)
    end)
    local texts = self:GetGossipDisplayedButtonTexts()
    local byOrder = function(a, b)
        return (a.orderIndex or math.huge) < (b.orderIndex or math.huge)
    end
    local flagHits = {}
    for i, opt in ipairs(list) do
        if self:IsGossipOptionChoosable(opt) and HasQuestLabelPrependFlag(opt) then
            flagHits[#flagHits + 1] = { index = i, opt = opt }
        end
    end
    if #flagHits == 0 then return nil end
    return ResolveIndexedGossipHits(flagHits, texts, byOrder)
end

function QuestToolsModule:TryGossipWindow()
    if not ns.ModuleRegistry:IsEnabled("questtools") then return false end
    if not ShouldAutomate() then return false end
    local gf = GossipFrame
    if gf and not gf:IsShown() then return false end

    local active = C_GossipInfo.GetActiveQuests()
    local available = C_GossipInfo.GetAvailableQuests()

    if GetToggle("auto_turnin") then
        local complete = ActiveComplete(active)
        if complete then
            C_GossipInfo.SelectActiveQuest(complete.questID)
            return true
        end
    end

    if GetToggle("auto_accept") then
        local offer = FirstAcceptableAvailable(available)
        if offer then
            C_GossipInfo.SelectAvailableQuest(offer.questID)
            return true
        end
    end

    if #active == 0 and #available == 0 then
        local options = C_GossipInfo.GetOptions()
        local only = nil
        local count = 0
        for _, opt in pairs(options) do
            count = count + 1
            only = opt
            if count > 1 then
                break
            end
        end
        if count == 1 and only and only.selectOptionWhenOnlyOption and self:IsGossipOptionChoosable(only) then
            return SelectGossipOption(only)
        end
    end
    return false
end

function QuestToolsModule:TryAutoGossip()
    if not ns.ModuleRegistry:IsEnabled("questtools") or not GetToggle("auto_gossip") then return false end
    if not ShouldAutomate() then return false end
    local gf = GossipFrame
    if gf and not gf:IsShown() then return false end

    local opt = self:PickQuestGossipOption()
    if not opt then return false end
    local name = opt.name or opt.title
    if opt.gossipOptionID ~= nil then
        local id = opt.gossipOptionID
        local ok = pcall(C_GossipInfo.SelectOption, id, name)
        if not ok then
            ok = pcall(C_GossipInfo.SelectOption, id)
        end
        return ok
    elseif opt.orderIndex ~= nil then
        local idx = opt.orderIndex
        local ok = pcall(C_GossipInfo.SelectOptionByIndex, idx, name)
        if not ok then
            ok = pcall(C_GossipInfo.SelectOptionByIndex, idx)
        end
        return ok
    end
    return false
end

function QuestToolsModule:ScheduleGossipRetries()
    if not ns.ModuleRegistry:IsEnabled("questtools") then return end
    if not ShouldAutomate() then return end

    self._gossipRetryToken = (self._gossipRetryToken or 0) + 1
    local token = self._gossipRetryToken
    local attempt = 0
    local maxAttempts = 24

    local function step()
        if token ~= self._gossipRetryToken then return end
        if not ns.ModuleRegistry:IsEnabled("questtools") then return end
        if not ShouldAutomate() then return end
        local gf = GossipFrame
        if gf and not gf:IsShown() then return end
        attempt = attempt + 1
        if self:TryGossipWindow() then return end
        if self:TryAutoGossip() then return end
        if attempt < maxAttempts then
            C_Timer.After(0.05, step)
        end
    end

    C_Timer.After(0, step)
end

function QuestToolsModule:OnGossipOpen()
    if not ns.ModuleRegistry:IsEnabled("questtools") then return end
    if not ShouldAutomate() then return end
    self:HookGossipFrameShow()
    self:ScheduleGossipRetries()
end

function QuestToolsModule:HookGossipFrameShow()
    if self._gossipHooked then return end
    local gf = GossipFrame
    if not gf or not gf.HookScript then return end
    self._gossipHooked = true
    gf:HookScript("OnShow", function()
        QuestToolsModule:OnGossipOpen()
    end)
end

function QuestToolsModule:InitGossip()
    if self._gossipFrame then return end
    self._gossipFrame = CreateFrame("Frame", "OneWoW_QoL_QuestGossip")
    self._gossipFrame:SetScript("OnEvent", function(_, event)
        if event == "GOSSIP_SHOW" then
            self:OnGossipOpen()
        end
    end)
    self:HookGossipFrameShow()
end

function QuestToolsModule:RegisterGossipEvents()
    if not self._gossipFrame then return end
    self._gossipFrame:RegisterEvent("GOSSIP_SHOW")
end

function QuestToolsModule:UnregisterGossipEvents()
    if not self._gossipFrame then return end
    self._gossipFrame:UnregisterEvent("GOSSIP_SHOW")
end

function QuestToolsModule:InitAccept()
    if self._acceptFrame then return end
    self._acceptFrame = CreateFrame("Frame", "OneWoW_QoL_QuestAccept")
    self._acceptFrame:SetScript("OnEvent", function(_, event)
        if event == "QUEST_DETAIL" then
            if QuestGetAutoAccept() then
                C_Timer.After(0, CloseAcceptedDetail)
                return
            end
            if not GetToggle("auto_accept") then return end
            if not ShouldAutomate() then return end
            if SkipOfferedQuest() then return end
            AcceptQuest()
        elseif event == "QUEST_GREETING" then
            if not ShouldAutomate() then return end
            if GetToggle("auto_turnin") then
                local numActive = GetNumActiveQuests()
                for i = 1, numActive do
                    local _, isComplete = GetActiveTitle(i)
                    if isComplete == true or isComplete == 1 then
                        SelectActiveQuest(i)
                        return
                    end
                end
            end
            if not GetToggle("auto_accept") then return end
            local numAvail = GetNumAvailableQuests()
            for i = 1, numAvail do
                local isTrivial, frequency = GetAvailableQuestInfo(i)
                if not SkipPreview(frequency, isTrivial) then
                    SelectAvailableQuest(i)
                    return
                end
            end
        end
    end)
end

function QuestToolsModule:InitTurnin()
    if self._turninFrame then return end
    self._turninFrame = CreateFrame("Frame", "OneWoW_QoL_QuestTurnin")
    self._turninFrame:SetScript("OnEvent", function(_, event)
        if event == "QUEST_PROGRESS" then
            if not GetToggle("auto_turnin") then return end
            if not ShouldAutomate() then return end
            if IsQuestCompletable() then CompleteQuest() end
        elseif event == "QUEST_COMPLETE" then
            if not GetToggle("auto_turnin") then return end
            if not ShouldAutomate() then return end
            local numChoices = GetNumQuestChoices()
            if numChoices <= 1 then GetQuestReward(1) end
        end
    end)
end

local function PaintRewardIndicator()
    local host = QuestToolsModule._goldIcon
    if not host then return end
    local design = OneWoW_GUI:GetIconSlot("qol:questtools:reward")
    local canvas = OneWoW_GUI:ApplyIconDesign(host, design, host:GetWidth())
    host.texture:SetShown(not canvas)
end

function QuestToolsModule:InitRewardPicker()
    if self._goldIcon then return end

    self._goldIcon = CreateFrame("Frame", "OneWoW_QoL_QuestRewardPicker", QuestInfoRewardsFrame)
    self._goldIcon:SetSize(20, 20)
    self._goldIcon:SetFrameStrata("DIALOG")
    self._goldIcon:SetFrameLevel(501)
    self._goldIcon:Hide()

    local texture = self._goldIcon:CreateTexture(nil, "OVERLAY")
    texture:SetSize(20, 20)
    texture:SetPoint("CENTER")
    texture:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
    texture:SetDrawLayer("OVERLAY", 7)
    self._goldIcon.texture = texture
    PaintRewardIndicator()

    hooksecurefunc(QuestInfoRewardsFrame, "Show", function()
        C_Timer.After(0.1, function() self:EvaluateRewards() end)
    end)

    if MapQuestInfoRewardsFrame then
        hooksecurefunc(MapQuestInfoRewardsFrame, "Show", function()
            C_Timer.After(0.1, function() self:EvaluateRewards() end)
        end)
    end
end

function QuestToolsModule:EvaluateRewards()
    if not ns.ModuleRegistry:IsEnabled("questtools") or not GetToggle("reward_picker") then
        if self._goldIcon then self._goldIcon:Hide() end
        return
    end

    if self._goldIcon then self._goldIcon:Hide() end

    local choices = {}
    local count = 0

    if QuestFrame and QuestFrame:IsShown() and QuestInfoRewardsFrame:IsShown() then
        local questItemName = "QuestInfoRewardsFrameQuestInfoItem"
        for i = 1, 50 do
            local button = _G[questItemName .. i]
            if button and button:IsShown() and button.type == "choice" then
                local itemLink = GetQuestItemLink("choice", button:GetID())
                if itemLink then
                    count = count + 1
                    choices[count] = {link = itemLink, button = button}
                end
            end
        end
    end

    if WorldMapFrame and WorldMapFrame:IsShown() and QuestMapFrame and QuestMapFrame:IsShown() and MapQuestInfoRewardsFrame and MapQuestInfoRewardsFrame:IsShown() then
        local questItemName = "MapQuestInfoRewardsFrameQuestInfoItem"
        for i = 1, 50 do
            local button = _G[questItemName .. i]
            if button and button:IsShown() and button.type == "choice" then
                local itemLink = GetQuestLogItemLink("choice", button:GetID())
                if itemLink then
                    count = count + 1
                    choices[count] = {link = itemLink, button = button}
                end
            end
        end
    end

    if count <= 1 then return end

    local allCached = true
    for i = 1, count do
        if choices[i] and choices[i].link then
            if not C_Item.GetItemInfo(choices[i].link) then
                allCached = false
                local itemID = GetItemInfoFromHyperlink(choices[i].link)
                if itemID then C_Item.RequestLoadItemDataByID(itemID) end
            end
        end
    end

    if not allCached then
        C_Timer.After(0.3, function() self:EvaluateRewards() end)
        return
    end

    local highestValue = 0
    local highestChoice = nil
    for i = 1, count do
        local choice = choices[i]
        if choice and choice.link then
            local vendorPrice = select(11, C_Item.GetItemInfo(choice.link))
            if vendorPrice and vendorPrice > highestValue then
                highestValue = vendorPrice
                highestChoice = choice
            end
        end
    end

    if highestChoice and highestValue > 0 and highestChoice.button and self._goldIcon then
        self._goldIcon:SetParent(highestChoice.button)
        self._goldIcon:ClearAllPoints()
        self._goldIcon:SetPoint("TOPLEFT", highestChoice.button, "TOPLEFT", -1, 1)
        self._goldIcon:Show()
    end
end

-- Dialog keybinds: number keys pick the Nth line of a gossip or quest greeting
-- list, and the accept key presses Accept / Continue / Complete Quest. Override
-- bindings exist only while one of those panels is open and are dropped when
-- combat starts, so action bar keys are never held during a fight.
local DIALOG_KEY_COUNT = 9
local DIALOG_OWNER = "OneWoW_QoL.questtools.dialogkeys"
local DIALOG_KEY_BUTTON = "OneWoW_QoL_QuestDialogKey"
local DIALOG_ACCEPT_BUTTON = "OneWoW_QoL_QuestDialogKeyAccept"

local dialogFrame = nil
local dialogHooked = false
local dialogSyncQueued = false
local dialogInCombat = false
local dialogLabels = setmetatable({}, { __mode = "k" })

local function DialogKeysActive()
    return ns.ModuleRegistry:IsEnabled("questtools") and GetToggle("dialog_keybinds")
end

local function DialogActionKey(action, defaultKey)
    local key1, key2 = GetBindingKey(action)
    if not key1 and not key2 then
        return defaultKey, nil
    end
    return key1, key2
end

local function GossipElementAt(index)
    local provider = GossipFrame.GreetingPanel.ScrollBox:GetDataProvider()
    if not provider then return nil end
    return provider:FindElementDataByPredicate(function(elementData)
        return elementData.index == index
    end)
end

local function SelectGossipLine(index)
    local elementData = GossipElementAt(index)
    if not elementData then return end
    local info = elementData.info
    if elementData.buttonType == GOSSIP_BUTTON_TYPE_AVAILABLE_QUEST then
        C_GossipInfo.SelectAvailableQuest(info.questID)
    elseif elementData.buttonType == GOSSIP_BUTTON_TYPE_ACTIVE_QUEST then
        C_GossipInfo.SelectActiveQuest(info.questID)
    elseif elementData.buttonType == GOSSIP_BUTTON_TYPE_OPTION then
        C_GossipInfo.SelectOptionByIndex(info.orderIndex)
    end
end

local function SelectGreetingLine(index)
    local numActive = GetNumActiveQuests()
    if index <= numActive then
        SelectActiveQuest(index)
    elseif index <= numActive + GetNumAvailableQuests() then
        SelectAvailableQuest(index - numActive)
    end
end

local function OnDialogNumberKey(index)
    if not DialogKeysActive() then return end
    if GossipFrame:IsShown() then
        SelectGossipLine(index)
    elseif QuestFrame:IsShown() and QuestFrameGreetingPanel:IsShown() then
        SelectGreetingLine(index)
    end
end

local function OnDialogAcceptKey()
    if not DialogKeysActive() or not QuestFrame:IsShown() then return end
    if QuestFrameDetailPanel:IsShown() then
        QuestFrameAcceptButton:Click()
    elseif QuestFrameProgressPanel:IsShown() then
        if QuestFrameCompleteButton:IsEnabled() then QuestFrameCompleteButton:Click() end
    elseif QuestFrameRewardPanel:IsShown() then
        QuestFrameCompleteQuestButton:Click()
    end
end

--- Shows or hides the key label on one dialog line button.
---@param button Button
---@param index number|nil 1-based line index, nil to hide
local function SetDialogLabel(button, index)
    local label = dialogLabels[button]
    if not index or index > DIALOG_KEY_COUNT or not DialogKeysActive() then
        if label then label:Hide() end
        return
    end
    if not label then
        label = OneWoW_GUI:CreateFS(button, 10)
        label:SetPoint("BOTTOMRIGHT", button.Icon, "BOTTOMRIGHT", 3, -2)
        label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        dialogLabels[button] = label
    end
    local key = DialogActionKey("QUESTDIALOG_" .. index, tostring(index))
    label:SetText(GetBindingText(key, true))
    label:Show()
end

local function HideDialogLabels()
    for _, label in pairs(dialogLabels) do
        label:Hide()
    end
end

local function RefreshGreetingLabels()
    local numActive = GetNumActiveQuests()
    for button in QuestFrameGreetingPanel.titleButtonPool:EnumerateActive() do
        local index = button.isActive == 1 and button:GetID() or numActive + button:GetID()
        SetDialogLabel(button, index)
    end
end

local function RefreshGossipLabels()
    GossipFrame.GreetingPanel.ScrollBox:ForEachFrame(function(frame, elementData)
        if frame.Icon then
            SetDialogLabel(frame, elementData.index)
        end
    end)
end

function QuestToolsModule:SyncDialogKeys()
    if not dialogFrame then return end
    if OneWoW.Restriction.IsProtectedActionBlocked() then
        OneWoW.Restriction.RunWhenUnrestricted("protected", DIALOG_OWNER, function()
            QuestToolsModule:SyncDialogKeys()
        end)
        return
    end
    ClearOverrideBindings(dialogFrame)
    if dialogInCombat then return end
    if not DialogKeysActive() then
        HideDialogLabels()
        return
    end
    local gossipOpen = GossipFrame:IsShown()
    local questOpen = QuestFrame:IsShown()
    if gossipOpen or (questOpen and QuestFrameGreetingPanel:IsShown()) then
        for i = 1, DIALOG_KEY_COUNT do
            local key1, key2 = DialogActionKey("QUESTDIALOG_" .. i, tostring(i))
            SetOverrideBindingClick(dialogFrame, true, key1, DIALOG_KEY_BUTTON .. i)
            if key2 then SetOverrideBindingClick(dialogFrame, true, key2, DIALOG_KEY_BUTTON .. i) end
        end
    end
    if questOpen and (QuestFrameDetailPanel:IsShown() or QuestFrameProgressPanel:IsShown() or QuestFrameRewardPanel:IsShown()) then
        local key1, key2 = DialogActionKey("QUESTDIALOG_ACCEPT", "SPACE")
        SetOverrideBindingClick(dialogFrame, true, key1, DIALOG_ACCEPT_BUTTON)
        if key2 then SetOverrideBindingClick(dialogFrame, true, key2, DIALOG_ACCEPT_BUTTON) end
    end
    if gossipOpen then RefreshGossipLabels() end
    if questOpen and QuestFrameGreetingPanel:IsShown() then RefreshGreetingLabels() end
end

-- Panels swap show/hide within one frame (gossip -> quest detail), so sync once afterwards.
local function QueueDialogSync()
    if dialogSyncQueued then return end
    dialogSyncQueued = true
    C_Timer.After(0, function()
        dialogSyncQueued = false
        QuestToolsModule:SyncDialogKeys()
    end)
end

function QuestToolsModule:HookDialogFrames()
    if dialogHooked then return end
    dialogHooked = true
    local panels = { GossipFrame, QuestFrame, QuestFrameGreetingPanel, QuestFrameDetailPanel, QuestFrameProgressPanel, QuestFrameRewardPanel }
    for _, panel in ipairs(panels) do
        panel:HookScript("OnShow", QueueDialogSync)
        panel:HookScript("OnHide", QueueDialogSync)
    end
    local scrollBox = GossipFrame.GreetingPanel.ScrollBox
    ScrollUtil.AddAcquiredFrameCallback(scrollBox, function(_, frame, elementData)
        if frame.Icon then SetDialogLabel(frame, elementData.index) end
    end, dialogFrame)
    ScrollUtil.AddReleasedFrameCallback(scrollBox, function(_, frame)
        SetDialogLabel(frame, nil)
    end, dialogFrame)
end

function QuestToolsModule:InitDialogKeys()
    if dialogFrame then return end
    dialogFrame = CreateFrame("Frame", "OneWoW_QoL_QuestDialogKeys")
    for i = 1, DIALOG_KEY_COUNT do
        local button = CreateFrame("Button", DIALOG_KEY_BUTTON .. i, dialogFrame)
        button:SetScript("OnClick", function()
            OnDialogNumberKey(i)
        end)
    end
    local acceptButton = CreateFrame("Button", DIALOG_ACCEPT_BUTTON, dialogFrame)
    acceptButton:SetScript("OnClick", OnDialogAcceptKey)
    dialogFrame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            -- Lockdown starts after this handler; drop the keys while still allowed.
            dialogInCombat = true
            QuestToolsModule:SyncDialogKeys()
        elseif event == "PLAYER_REGEN_ENABLED" then
            dialogInCombat = false
            QueueDialogSync()
        elseif event == "UPDATE_BINDINGS" then
            QueueDialogSync()
        end
    end)
end

function QuestToolsModule:RegisterDialogKeyEvents()
    self:HookDialogFrames()
    dialogInCombat = UnitAffectingCombat("player")
    dialogFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    dialogFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    dialogFrame:RegisterEvent("UPDATE_BINDINGS")
    QueueDialogSync()
end

function QuestToolsModule:UnregisterDialogKeyEvents()
    if not dialogFrame then return end
    dialogFrame:UnregisterAllEvents()
    OneWoW.Restriction.CancelWhenUnrestricted(DIALOG_OWNER)
    QueueDialogSync()
end

-- Zone watch: untrack quests whose next step is outside the current zone, remember
-- that zone, and track them again on return. Pinned quests stay tracked.
local zoneScanQueued = false

local function ZoneMapForMap(mapID)
    local guard = 0
    while mapID and mapID > 0 and guard < 12 do
        local info = C_Map.GetMapInfo(mapID)
        if not info then return nil end
        local mapType = info.mapType
        if mapType == Enum.UIMapType.Zone or mapType == Enum.UIMapType.Dungeon or mapType == Enum.UIMapType.Orphan then
            return info.mapID
        end
        if mapType == Enum.UIMapType.Micro then
            local parentID = info.parentMapID
            local parent = parentID and parentID > 0 and C_Map.GetMapInfo(parentID)
            if parent and (parent.mapType == Enum.UIMapType.Zone or parent.mapType == Enum.UIMapType.Dungeon) then
                return parent.mapID
            end
            return info.mapID
        end
        mapID = info.parentMapID
        guard = guard + 1
    end
    return nil
end

local function PlayerZoneMap()
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID or mapID == 0 then return nil end
    local info = C_Map.GetMapInfo(mapID)
    if not info then return nil end
    if info.mapType == Enum.UIMapType.Continent or info.mapType == Enum.UIMapType.World or info.mapType == Enum.UIMapType.Cosmic then
        return nil
    end
    return ZoneMapForMap(mapID)
end

local function QuestZoneMap(questID)
    local mapID = C_QuestLog.GetNextWaypoint(questID)
    if not mapID or mapID == 0 then return nil end
    return ZoneMapForMap(mapID)
end

local function Pins()
    local bucket = ns.ModuleRegistry:GetModuleBucket("questtools")
    if type(bucket.pinnedQuests) ~= "table" then
        bucket.pinnedQuests = {}
    end
    return bucket.pinnedQuests
end

local function PlayerHeld()
    local guid = UnitGUID("player")
    if not guid then return nil end
    local bucket = ns.ModuleRegistry:GetModuleBucket("questtools")
    if type(bucket.heldWatches) ~= "table" then
        bucket.heldWatches = {}
    end
    if type(bucket.heldWatches[guid]) ~= "table" then
        bucket.heldWatches[guid] = {}
    end
    return bucket.heldWatches[guid]
end

local function SetPinned(questID, pinnedOn)
    local pins = Pins()
    if pinnedOn then
        pins[questID] = true
    else
        pins[questID] = nil
    end
end

local function WatchedQuestUnderCursor()
    local foci = GetMouseFoci()
    for _, frame in ipairs(foci) do
        local current = frame
        local guard = 0
        while current and guard < 16 do
            local questID = current.id
            if type(questID) == "number" and C_QuestLog.GetQuestWatchType(questID) then
                return questID
            end
            current = current:GetParent()
            guard = guard + 1
        end
    end
    return nil
end

local function MenuQuestID(owner)
    if owner and type(owner.questID) == "number" then
        if C_QuestLog.GetQuestWatchType(owner.questID) then
            return owner.questID
        end
        return nil
    end
    return WatchedQuestUnderCursor()
end

local function AddPinMenu(owner, root)
    if not ns.ModuleRegistry:IsEnabled("questtools") or not GetToggle("zoneTracker") then return end
    local questID = MenuQuestID(owner)
    if not questID then return end
    local pinned = Pins()[questID] and true or false
    local label = pinned and RECENT_ALLIES_MENU_BUTTON_LABEL_UNPIN or RECENT_ALLIES_MENU_BUTTON_LABEL_PIN
    local tip = pinned and L["QUESTTOOLS_UNPIN_TOOLTIP"] or L["QUESTTOOLS_PIN_TOOLTIP"]
    root:CreateDivider()
    local button = root:CreateButton(label, function()
        SetPinned(questID, not pinned)
        QuestToolsModule:ApplyZoneTracking()
    end)
    button:SetTooltip(function(tooltip)
        GameTooltip_SetTitle(tooltip, label)
        GameTooltip_AddNormalLine(tooltip, tip, true)
    end)
end

local function QueueZoneScan()
    if zoneScanQueued or not QuestToolsModule._zoneTrackerOn then return end
    if not GetToggle("zoneTracker") or not ns.ModuleRegistry:IsEnabled("questtools") then return end
    zoneScanQueued = true
    C_Timer.After(0, function()
        zoneScanQueued = false
        QuestToolsModule:ApplyZoneTracking()
    end)
end

function QuestToolsModule:ApplyZoneTracking()
    if not self._zoneTrackerOn then return end
    if not GetToggle("zoneTracker") or not ns.ModuleRegistry:IsEnabled("questtools") then return end
    local playerZone = PlayerZoneMap()
    if not playerZone then return end
    local held = PlayerHeld()
    if not held then return end
    local pins = Pins()

    local watched = {}
    local numWatches = C_QuestLog.GetNumQuestWatches()
    for i = 1, numWatches do
        local questID = C_QuestLog.GetQuestIDForQuestWatchIndex(i)
        if questID and questID > 0 then
            watched[#watched + 1] = questID
        end
    end

    for _, questID in ipairs(watched) do
        if not pins[questID] and not C_QuestLog.IsOnMap(questID) then
            C_QuestLog.RemoveQuestWatch(questID)
            held[questID] = QuestZoneMap(questID) or playerZone or true
        end
    end

    local heldIDs = {}
    for questID in pairs(held) do
        heldIDs[#heldIDs + 1] = questID
    end
    for _, questID in ipairs(heldIDs) do
        if not C_QuestLog.IsOnQuest(questID) then
            held[questID] = nil
        elseif pins[questID] then
            C_QuestLog.AddQuestWatch(questID)
            held[questID] = nil
        else
            if C_QuestLog.IsOnMap(questID) then
                C_QuestLog.AddQuestWatch(questID)
                held[questID] = nil
            else
                local liveZone = QuestZoneMap(questID)
                if liveZone then
                    held[questID] = liveZone
                end
            end
        end
    end

    for questID in pairs(pins) do
        if C_QuestLog.IsOnQuest(questID) and not C_QuestLog.GetQuestWatchType(questID) then
            C_QuestLog.AddQuestWatch(questID)
            held[questID] = nil
        end
    end
end

function QuestToolsModule:RestoreHeldWatches()
    local held = PlayerHeld()
    if not held then return end
    local heldIDs = {}
    for questID in pairs(held) do
        heldIDs[#heldIDs + 1] = questID
    end
    for _, questID in ipairs(heldIDs) do
        if C_QuestLog.IsOnQuest(questID) then
            C_QuestLog.AddQuestWatch(questID)
        end
        held[questID] = nil
    end
end

function QuestToolsModule:EnableZoneTracker()
    if self._zoneTrackerOn then
        QueueZoneScan()
        return
    end
    self._zoneTrackerOn = true
    OneWoW_QoL:RegisterEnteringWorldHandler("questtools.zone", function()
        QueueZoneScan()
    end)
    if not self._zoneFrame then
        self._zoneFrame = OneWoW_GUI:CreateLayoutFrame(UIParent, { name = "OneWoW_QoL_QuestZoneTracker" })
        self._zoneFrame:SetScript("OnEvent", function()
            QueueZoneScan()
        end)
    end
    self._zoneFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    self._zoneFrame:RegisterEvent("QUEST_WATCH_LIST_CHANGED")
    QueueZoneScan()
end

function QuestToolsModule:DisableZoneTracker(restore)
    if self._zoneFrame then
        self._zoneFrame:UnregisterAllEvents()
    end
    OneWoW_QoL:UnregisterEnteringWorldHandler("questtools.zone")
    self._zoneTrackerOn = false
    zoneScanQueued = false
    if restore then
        self:RestoreHeldWatches()
    end
end

function QuestToolsModule:RegisterPinMenus()
    if self._pinMenusRegistered then return end
    self._pinMenusRegistered = true
    OneWoW_GUI:ModifyMenu("MENU_QUEST_OBJECTIVE_TRACKER", function(root, contextData)
        AddPinMenu(contextData or root, root)
    end)
    OneWoW_GUI:ModifyMenu("MENU_QUEST_MAP_LOG_TITLE", function(root, contextData)
        AddPinMenu(contextData or root, root)
    end)
end

function QuestToolsModule:UnregisterPinMenus()
    -- Menu hooks stay installed. AddPinMenu returns when the module or zone tracker is off.
end

function QuestToolsModule:OnEnable()
    self:InitAccept()
    self:InitTurnin()
    self:InitGossip()
    self:InitRewardPicker()
    self:InitDialogKeys()

    C_Timer.After(0, function()
        QuestToolsModule:HookGossipFrameShow()
        if GetToggle("dialog_keybinds") then
            QuestToolsModule:RegisterDialogKeyEvents()
        end
    end)

    self._acceptFrame:RegisterEvent("QUEST_DETAIL")
    self._acceptFrame:RegisterEvent("QUEST_GREETING")
    self._turninFrame:RegisterEvent("QUEST_PROGRESS")
    self._turninFrame:RegisterEvent("QUEST_COMPLETE")
    self:RegisterGossipEvents()
    self:RegisterPinMenus()
    if GetToggle("zoneTracker") then
        self:EnableZoneTracker()
    end
end

function QuestToolsModule:OnDisable()
    if self._acceptFrame then self._acceptFrame:UnregisterAllEvents() end
    if self._turninFrame then self._turninFrame:UnregisterAllEvents() end
    self:UnregisterGossipEvents()
    self:UnregisterDialogKeyEvents()
    self:DisableZoneTracker(true)
    self:UnregisterPinMenus()
    if self._goldIcon then self._goldIcon:Hide() end
end

function QuestToolsModule:OnToggle(toggleId, value)
    if toggleId == "auto_turnin" then
        if self._turninFrame then
            if value then
                self._turninFrame:RegisterEvent("QUEST_PROGRESS")
                self._turninFrame:RegisterEvent("QUEST_COMPLETE")
            else
                self._turninFrame:UnregisterAllEvents()
            end
        end
    elseif toggleId == "reward_picker" then
        if not value and self._goldIcon then
            self._goldIcon:Hide()
        end
    elseif toggleId == "dialog_keybinds" then
        if value then
            self:RegisterDialogKeyEvents()
        else
            self:UnregisterDialogKeyEvents()
        end
    elseif toggleId == "zoneTracker" then
        if value then
            self:EnableZoneTracker()
        else
            self:DisableZoneTracker(true)
        end
    end
end

OneWoW_QoL_DebugGossipDisplayed = function()
    QuestToolsModule:DebugPrintGossipApiVsUi()
end

function QuestToolsModule:CreateCustomDetail(detailScrollChild, yOffset, isEnabled, registerRefresh)
    local cardsHost = CreateFrame("Frame", nil, detailScrollChild)
    cardsHost:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", 0, yOffset)
    cardsHost:SetPoint("TOPRIGHT", detailScrollChild, "TOPRIGHT", 0, yOffset)

    local stack = OneWoW_GUI:CreateCardStack(cardsHost, {
        getCollapsed = function(key) return collapsedCards[key] end,
        setCollapsed = function(key, collapsed) collapsedCards[key] = collapsed end,
    })

    local function applyHostHeight()
        local h = math.max(1, cardsHost:GetHeight())
        if detailScrollChild.UpdateDetailHeight then
            detailScrollChild:SetHeight(h)
            detailScrollChild.UpdateDetailHeight()
        else
            detailScrollChild:SetHeight(math.abs(yOffset) + h + 20)
            if detailScrollChild.updateThumb then
                detailScrollChild.updateThumb()
            end
        end
    end
    stack.OnRelayout = applyHostHeight

    local automationRefresh

    stack:AddCard("questtools:automation", L["QUESTTOOLS_AUTOMATION_HEADER"], function(content, contentWidth)
        local w = tonumber(contentWidth) or 0
        if w < 1 then
            w = content:GetWidth() or 0
        end

        local requireCb = OneWoW_GUI:CreateCheckbox(content, {
            label = L["QUESTTOOLS_REQUIRE_MODIFIER"],
            checked = GetToggle("require_modifier"),
            labelMaxWidth = (w > 40) and (w - 32) or nil,
            wrap = true,
            onClick = function(myself)
                ns.ModuleRegistry:SetToggleValue("questtools", "require_modifier", myself:GetChecked() and true or false)
            end,
        })
        requireCb:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)

        local requireDesc = OneWoW_GUI:CreateFS(content, 11)
        requireDesc:SetPoint("TOPLEFT", requireCb, "BOTTOMLEFT", 0, -4)
        requireDesc:SetJustifyH("LEFT")
        requireDesc:SetWordWrap(true)
        requireDesc:SetSpacing(2)
        if w >= 1 then
            requireDesc:SetWidth(w)
        else
            requireDesc:SetPoint("RIGHT", content, "RIGHT", 0, 0)
        end
        requireDesc:SetText(L["QUESTTOOLS_REQUIRE_MODIFIER_DESC"])
        requireDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

        local keyLabel = OneWoW_GUI:CreateFS(content, 12)
        keyLabel:SetPoint("TOPLEFT", requireDesc, "BOTTOMLEFT", 0, -12)
        keyLabel:SetText(L["QUESTTOOLS_MODIFIER_KEY"])
        keyLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

        local keyDesc = OneWoW_GUI:CreateFS(content, 11)
        keyDesc:SetPoint("TOPLEFT", keyLabel, "BOTTOMLEFT", 0, -4)
        keyDesc:SetJustifyH("LEFT")
        keyDesc:SetWordWrap(true)
        keyDesc:SetSpacing(2)
        if w >= 1 then
            keyDesc:SetWidth(w)
        else
            keyDesc:SetPoint("RIGHT", content, "RIGHT", 0, 0)
        end
        keyDesc:SetText(L["QUESTTOOLS_MODIFIER_KEY_DESC"])
        keyDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

        local modifierDD, modifierDDText = OneWoW_GUI:CreateDropdown(content, {
            width = 220,
            text = ModifierLabel(GetModifierKey()),
        })
        OneWoW_GUI:AttachFilterMenu(modifierDD, {
            searchable = false,
            buildItems = function()
                return {
                    { text = SHIFT_KEY_TEXT, value = "SHIFT" },
                    { text = CTRL_KEY_TEXT, value = "CTRL" },
                    { text = ALT_KEY_TEXT, value = "ALT" },
                }
            end,
            onSelect = function(value, text)
                modifierDDText:SetText(text)
                SetModifierKey(value)
            end,
            getActiveValue = function()
                return GetModifierKey()
            end,
        })
        modifierDD:SetPoint("TOPLEFT", keyDesc, "BOTTOMLEFT", 0, -4)

        local function ApplyEnabled(enabled)
            if enabled then
                requireCb:Enable()
            else
                requireCb:Disable()
            end
            requireCb.label:SetTextColor(OneWoW_GUI:GetThemeColor(enabled and "TEXT_PRIMARY" or "TEXT_MUTED"))
            keyLabel:SetTextColor(OneWoW_GUI:GetThemeColor(enabled and "TEXT_PRIMARY" or "TEXT_MUTED"))
            modifierDD:EnableMouse(enabled)
            modifierDD:SetAlpha(enabled and 1 or 0.45)
        end

        automationRefresh = function()
            requireCb:SetChecked(GetToggle("require_modifier") and true or false)
            modifierDDText:SetText(ModifierLabel(GetModifierKey()))
            ApplyEnabled(ns.ModuleRegistry:IsEnabled("questtools"))
        end
        ApplyEnabled(isEnabled)

        local cbH = requireCb:GetMeasuredHeight()
        local requireDescH = requireDesc:GetStringHeight() or 14
        local keyLabelH = keyLabel:GetStringHeight() or 14
        local keyDescH = keyDesc:GetStringHeight() or 14
        local dropH = modifierDD:GetHeight() or 26
        return math.max(1, cbH + 4 + requireDescH + 12 + keyLabelH + 4 + keyDescH + 4 + dropH)
    end)

    stack:AddCard("questtools:reward", L["QUESTTOOLS_TOGGLE_REWARDS"], function(content)
        local button = OneWoW_GUI:CreateFitTextButton(content, {
            text = L["ICON_DESIGNER"],
            onClick = function()
                OneWoW_GUI:ShowIconSlotPicker("qol:questtools:reward", {
                    allowClear = true,
                    onAccept = function()
                        OneWoW.Restriction.RunWhenUnrestricted("protected", "OneWoW_QoL.questtools.reward", PaintRewardIndicator)
                    end,
                })
            end,
        })
        button:SetPoint("TOPLEFT")
        return button:GetHeight() + 4
    end)
    stack:Finish()
    applyHostHeight()

    if registerRefresh then
        registerRefresh(function()
            if automationRefresh then
                automationRefresh()
            end
        end)
    end

    return yOffset - cardsHost:GetHeight()
end
