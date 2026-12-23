local _, ns = ...
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local tinsert = tinsert

-- Events whose first payload argument is the displayed message.
local CHAT_EVENTS = {
    "CHAT_MSG_SAY",
    "CHAT_MSG_YELL",
    "CHAT_MSG_EMOTE",
    "CHAT_MSG_TEXT_EMOTE",
    "CHAT_MSG_WHISPER",
    "CHAT_MSG_WHISPER_INFORM",
    "CHAT_MSG_PARTY",
    "CHAT_MSG_PARTY_LEADER",
    "CHAT_MSG_RAID",
    "CHAT_MSG_RAID_LEADER",
    "CHAT_MSG_RAID_WARNING",
    "CHAT_MSG_INSTANCE_CHAT",
    "CHAT_MSG_INSTANCE_CHAT_LEADER",
    "CHAT_MSG_GUILD",
    "CHAT_MSG_OFFICER",
    "CHAT_MSG_GUILD_DISCORD",
    "CHAT_MSG_CHANNEL",
    "CHAT_MSG_COMMUNITIES_CHANNEL",
    "CHAT_MSG_BN_WHISPER",
    "CHAT_MSG_BN_WHISPER_INFORM",
    "CHAT_MSG_LOOT",
    "CHAT_MSG_CURRENCY",
    "CHAT_MSG_OPENING",
    "CHAT_MSG_TRADESKILLS",
    "CHAT_MSG_SYSTEM",
    "CHAT_MSG_ACHIEVEMENT",
    "CHAT_MSG_GUILD_ACHIEVEMENT",
}

local LINK_TYPE = "onewowcopy"
local HOVER_INTERVAL = 0.1

local function CasePrefix(literal)
    local parts = {}
    for i = 1, #literal do
        local c = literal:sub(i, i)
        local lower, upper = c:lower(), c:upper()
        if lower == upper then
            parts[i] = (c == ".") and "%." or c
        else
            parts[i] = "[" .. upper .. lower .. "]"
        end
    end
    return table.concat(parts)
end

local URL_BODY = "[%w%-_%.~%%/#%?:@&=%+]"
local SCHEME_URL = "%f[%w]" .. CasePrefix("http") .. "[Ss]?://" .. URL_BODY .. "+"
local WWW_URL = "%f[%w]" .. CasePrefix("www.") .. URL_BODY .. "+"
local DISCORD_URL = "%f[%w]" .. CasePrefix("discord.gg/") .. "[%w%-_]+"
local TRAIL_PUNCT = "[%.,;:!%?%)]+$"

local requestedItemIDs = {}

local function GetToggle(id)
    return ns.ModuleRegistry:GetToggleValue("copytext", id)
end

local function Report(key)
    print("|cFFFFD100OneWoW QoL:|r " .. L[key])
end

function M:Capture()
    local text, title

    if GetToggle("mode_tooltips") then
        text = self:ExtractTooltipText()
        title = L["COPYTEXT_TOOLTIP_CONTENT"]
    end

    if (not text or #text == 0) and GetToggle("mode_anything") then
        text = self:ExtractAnything()
        title = L["COPYTEXT_UI_CONTENT"]
    end

    if text and #text > 0 then
        self:ShowCopyDialog(title, text)
    else
        Report("COPYTEXT_NO_TEXT")
    end
end

function M:ExtractTooltipText()
    local tooltips = {GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2}
    local tooltipTexts = {}

    for _, tooltip in ipairs(tooltips) do
        if tooltip and tooltip:IsVisible() then
            local lines = {}
            for i = 1, tooltip:NumLines() do
                local leftText  = _G[tooltip:GetName() .. "TextLeft"  .. i]
                local rightText = _G[tooltip:GetName() .. "TextRight" .. i]
                local line = ""
                if leftText then
                    local left = leftText:GetText()
                    if left then line = left end
                end
                if rightText then
                    local right = rightText:GetText()
                    if right and right ~= "" then
                        line = (#line > 0) and (line .. " - " .. right) or right
                    end
                end
                if #line > 0 then table.insert(lines, line) end
            end
            if #lines > 0 then
                table.insert(tooltipTexts, table.concat(lines, "\n"))
            end
        end
    end

    return #tooltipTexts > 0 and table.concat(tooltipTexts, "\n\n") or nil
end

function M:ExtractAnything()
    local fontStrings = {}
    local frame = EnumerateFrames()
    while frame do
        local ok, regions = pcall(function() return {frame:GetRegions()} end)
        if ok and regions then
            for _, region in ipairs(regions) do
                pcall(function()
                    if region:GetObjectType() == "FontString" and region:IsVisible() then
                        if region:IsMouseOver() then
                            table.insert(fontStrings, region)
                        end
                    end
                end)
            end
        end
        frame = EnumerateFrames(frame)
    end

    local texts = {}
    for _, fs in ipairs(fontStrings) do
        local t = fs:GetText()
        if t and #t > 0 then table.insert(texts, t) end
    end
    return #texts > 0 and table.concat(texts, "\n") or nil
end

function M:ShowCopyDialog(title, text)
    local fastCopy = GetToggle("fast_copy")
    OneWoW.CopyPaste:Copy(title or L["COPYTEXT_TITLE"], text, { autoHide = fastCopy, readOnly = fastCopy })
end

local function StripChatMarkup(text)
    text = text:gsub("|H.-|h(.-)|h", function(display)
        return display
    end)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|r", "")
    text = text:gsub("|T.-|t", "")
    text = text:gsub("|A.-|a", "")
    text = text:gsub("|n", "\n")
    return text
end

local function VisualLineCount(plain, charsPerLine)
    if plain == "" then
        return 1
    end
    local count = 0
    local startAt = 1
    local length = #plain
    while startAt <= length do
        local nl = plain:find("\n", startAt, true)
        local stopAt = nl and (nl - 1) or length
        local span = stopAt - startAt + 1
        if span < 1 then
            count = count + 1
        else
            count = count + math.max(math.ceil(span / charsPerLine), 1)
        end
        if not nl then
            break
        end
        startAt = nl + 1
        if startAt > length then
            count = count + 1
            break
        end
    end
    if count < 1 then
        count = 1
    end
    return count
end

-- Lines currently on screen: scroll offset is how far the window is from the bottom.
local function VisibleChatText(frame)
    local num = frame:GetNumMessages()
    if not num or num < 1 then
        return nil
    end
    local offset = frame:GetScrollOffset() or 0
    local bottom = num - offset
    if bottom < 1 then
        return nil
    end
    if bottom > num then
        bottom = num
    end

    local fontHeight = select(2, frame:GetFont()) or 14
    local spacing = frame:GetSpacing() or 0
    local lineHeight = fontHeight + spacing
    if lineHeight < 1 then
        lineHeight = 14
    end
    local width = frame:GetWidth() or 0
    local charsPerLine = math.max(math.floor(width / math.max(fontHeight * 0.5, 1)), 8)
    local budget = frame:GetHeight() or lineHeight

    local lines = {}
    local i = bottom
    while i >= 1 do
        local text = frame:GetMessageInfo(i)
        if text and text ~= "" then
            local plain = StripChatMarkup(text)
            tinsert(lines, 1, plain)
            budget = budget - VisualLineCount(plain, charsPerLine) * lineHeight
            if budget <= 0 then
                break
            end
        end
        i = i - 1
    end
    if #lines == 0 then
        return nil
    end
    return table.concat(lines, "\n")
end

local function FindHoveredChat()
    local best, bestLevel
    local maxWindows = Constants.ChatFrameConstants.MaxChatWindows
    for i = 1, maxWindows do
        local frame = _G["ChatFrame" .. i]
        if frame and frame:IsShown() and frame:IsMouseOver() then
            local level = frame:GetFrameLevel()
            if not best or level >= bestLevel then
                best = frame
                bestLevel = level
            end
        end
    end
    return best
end

function M:CopyHoveredChat()
    local frame = self._hoverChat
    if not frame then
        return
    end
    local text = VisibleChatText(frame)
    if text and #text > 0 then
        self:ShowCopyDialog(L["COPYTEXT_CHAT_TITLE"], text)
    else
        Report("COPYTEXT_CHAT_EMPTY")
    end
end

function M:EnsureChatButton()
    if self._chatButton then
        return
    end
    local btn = OneWoW_GUI:CreateIconButton(UIParent, {
        name = "OneWoWCopyTextChatButton",
        iconTexture = "Interface\\ChatFrame\\UI-ChatConversationIcon",
        size = OneWoW_GUI.Constants.GUI.ICON_BUTTON_SIZE,
        onClick = function()
            M:CopyHoveredChat()
        end,
    })
    btn:Hide()
    btn:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(L["COPYTEXT_TOGGLE_CHAT"], r, g, b)
        local r2, g2, b2 = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        GameTooltip:AddLine(L["COPYTEXT_TOGGLE_CHAT_DESC"], r2, g2, b2, true)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    btn:HookScript("OnHide", function(myself)
        if GameTooltip:GetOwner() == myself then
            GameTooltip:Hide()
        end
    end)
    self._chatButton = btn
end

function M:UpdateChatButton()
    local btn = self._chatButton
    if not btn then
        return
    end
    local chat = FindHoveredChat()
    if not chat and btn:IsShown() and btn:IsMouseOver() then
        chat = self._hoverChat
    end
    if not chat or not chat:IsShown() then
        self._hoverChat = nil
        btn:Hide()
        return
    end
    if self._hoverChat ~= chat or btn:GetParent() ~= chat then
        btn:SetParent(chat)
        btn:SetFrameStrata(chat:GetFrameStrata())
        btn:SetFrameLevel(chat:GetFrameLevel() + 20)
        btn:ClearAllPoints()
        local inset = OneWoW_GUI.Constants.SPACING.XS
        btn:SetPoint("TOPRIGHT", chat, "TOPRIGHT", -inset, -inset)
    end
    self._hoverChat = chat
    btn:Show()
end

function M:StartChatHover()
    if self._chatTicker then
        return
    end
    self:EnsureChatButton()
    self._chatTicker = C_Timer.NewTicker(HOVER_INTERVAL, function()
        M:UpdateChatButton()
    end)
end

function M:StopChatHover()
    if self._chatTicker then
        self._chatTicker:Cancel()
        self._chatTicker = nil
    end
    self._hoverChat = nil
    if self._chatButton then
        self._chatButton:Hide()
    end
end

function M:WatchChatFrames()
    if self._chatFramesWatched then
        return
    end
    self._chatFramesWatched = true
    local maxWindows = Constants.ChatFrameConstants.MaxChatWindows
    for i = 1, maxWindows do
        local frame = _G["ChatFrame" .. i]
        if frame then
            frame:HookScript("OnHide", function(myself)
                if M._hoverChat == myself then
                    M._hoverChat = nil
                    if M._chatButton then
                        M._chatButton:Hide()
                    end
                end
            end)
        end
    end
end

local function WrapUrl(url)
    if url:find("|", 1, true) then
        return url
    end
    local core = url:gsub(TRAIL_PUNCT, "")
    if core == "" then
        return url
    end
    local suffix = url:sub(#core + 1)
    return "|H" .. LINK_TYPE .. ":" .. core .. "|h" .. core .. "|h" .. suffix
end

local function ApplyUrlPattern(message, pattern)
    local saved = {}
    local protected = message:gsub("|H.-|h.-|h", function(chunk)
        local n = #saved + 1
        saved[n] = chunk
        return "\001OWCT" .. n .. "\001"
    end)
    protected = protected:gsub(pattern, WrapUrl)
    return (protected:gsub("\001OWCT(%d+)\001", function(n)
        return saved[tonumber(n)] or ""
    end))
end

local function Linkify(message)
    message = ApplyUrlPattern(message, SCHEME_URL)
    message = ApplyUrlPattern(message, WWW_URL)
    message = ApplyUrlPattern(message, DISCORD_URL)
    return message
end

-- Gear only. Other item links have no equip location, so they stay as written.
local function AppendItemLevels(message)
    if not message:find("|Hitem:", 1, true) then
        return message
    end
    return (message:gsub("(|Hitem:[^|]+|h[^|]-|h)(|r)?", function(link, closer)
        local itemID, _, _, equipLoc = C_Item.GetItemInfoInstant(link)
        closer = closer or ""
        if itemID and (not equipLoc or equipLoc == "") then
            return link .. closer
        end
        local ilvl = C_Item.GetDetailedItemLevelInfo(link)
        if not ilvl or ilvl < 1 then
            if not itemID then
                itemID = tonumber(link:match("|Hitem:(%d+)"))
            end
            if itemID and not requestedItemIDs[itemID] then
                requestedItemIDs[itemID] = true
                C_Item.RequestLoadItemDataByID(itemID)
            end
            return link .. closer
        end
        return link .. closer .. " " .. ilvl
    end))
end

local function OnChatMessage(_, _, msg, ...)
    if type(msg) ~= "string" or msg == "" then
        return
    end
    if not ns.ModuleRegistry:IsEnabled("copytext") then
        return
    end
    local out = msg
    if GetToggle("copyLinks") then
        out = Linkify(out)
    end
    if GetToggle("chatItemLevel") then
        out = AppendItemLevels(out)
    end
    if out ~= msg then
        return false, out, ...
    end
end

function M:AddChatFilters()
    if self._chatFilter then
        return
    end
    self._chatFilter = OnChatMessage
    for i = 1, #CHAT_EVENTS do
        ChatFrameUtil.AddMessageEventFilter(CHAT_EVENTS[i], self._chatFilter)
    end
end

function M:RemoveChatFilters()
    if not self._chatFilter then
        return
    end
    for i = 1, #CHAT_EVENTS do
        ChatFrameUtil.RemoveMessageEventFilter(CHAT_EVENTS[i], self._chatFilter)
    end
    self._chatFilter = nil
end

-- LinkUtil has no unregister. Already-shown addresses still need this handler.
function M:RegisterCopyLink()
    if self._linkHandler then
        return
    end
    self._linkHandler = true
    LinkUtil.RegisterLinkHandler(LINK_TYPE, function(link)
        local url = link:match("^" .. LINK_TYPE .. ":(.*)")
        if not url or url == "" then
            return LinkProcessorResponse.Handled
        end
        if not ns.ModuleRegistry:IsEnabled("copytext") or not GetToggle("copyLinks") then
            return LinkProcessorResponse.Handled
        end
        M:ShowCopyDialog(L["COPYTEXT_LINK_TITLE"], url)
        return LinkProcessorResponse.Handled
    end)
end

function M:OnEnable()
    _G["SLASH_OWCOPYTEXT1"] = "/1wcopytext"
    _G["SLASH_OWCOPYTEXT2"] = "/1wct"
    SlashCmdList["OWCOPYTEXT"] = function()
        self:Capture()
    end

    self:EnsureChatButton()
    self:WatchChatFrames()
    self:RegisterCopyLink()
    self:AddChatFilters()
    if GetToggle("copyChat") then
        self:StartChatHover()
    end
end

function M:OnDisable()
    SlashCmdList["OWCOPYTEXT"] = nil
    _G["SLASH_OWCOPYTEXT1"] = nil
    _G["SLASH_OWCOPYTEXT2"] = nil
    self:StopChatHover()
    self:RemoveChatFilters()
end

function M:OnToggle(toggleId, value)
    if toggleId ~= "copyChat" then
        return
    end
    if value and ns.ModuleRegistry:IsEnabled("copytext") then
        self:StartChatHover()
    else
        self:StopChatHover()
    end
end
