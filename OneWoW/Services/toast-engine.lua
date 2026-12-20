local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local tinsert, tremove = tinsert, tremove

ns.Toasts = ns.Toasts or {}
local Toasts = ns.Toasts

local MAX_ACTIVE    = 3
local TOAST_WIDTH   = 360
local TOAST_H_SM    = 56
local TOAST_H_LG    = 74
local ICON_SIZE     = 44
local TEXT_LEFT     = 16
local TEXT_W        = TOAST_WIDTH - TEXT_LEFT - 8 - ICON_SIZE - 10
local INST_WIDTH    = 375
local INST_HEIGHT   = 130
local INST_TEXT_W   = INST_WIDTH - 16
local STAT_COLS     = 3
local STAT_COL_W    = 120
local STAT_ROW_H    = 18
local STAT_TOP      = 52
local STAT_COL_X    = { 8, 128, 248 }
local STACK_GAP     = 8
local ANCHOR_HEIGHT = 88
local PAD           = 10
local LINE_GAP      = 4

local DELAY_LOOT     = 5
local DELAY_NOTES    = 6
local DELAY_INSTANCE = 8
local ANIM_IN_DUR    = 0.2
local ANIM_SLIDE_PX  = 20
local ANIM_OUT_DUR   = 0.8

Toasts.activeToasts  = {}
Toasts.pendingQueue  = {}
Toasts.smallPool     = {}
Toasts.largePool     = {}
Toasts.anchorFrame   = nil
Toasts.anchorVisible = false

-- "anchor" is a storage-only id under the toastalerts tab — never registered
-- in the SettingsFeatureRegistry catalog, so it has no GUI row; ResolveStorage
-- falls through to (tab, id) untouched.
local function GetAnchorCfg()
    return ns.SettingsFeatureRegistry:GetFeatureSettings("toastalerts", "anchor")
end

local function IsEnabled()
    return ns.SettingsFeatureRegistry:IsEnabled("toastalerts", "general")
end

local function IndexOf(t, val)
    for i, v in ipairs(t) do
        if v == val then return i end
    end
    return nil
end

local function RepositionToasts()
    if not Toasts.anchorFrame then return end
    local anchor  = Toasts.anchorFrame
    local screenH = GetScreenHeight()
    local stackUp = (anchor:GetBottom() or 0) < screenH * 0.25

    for i, toast in ipairs(Toasts.activeToasts) do
        toast:ClearAllPoints()
        if i == 1 then
            if stackUp then
                toast:SetPoint("BOTTOM", anchor, "TOP", 0, STACK_GAP)
            else
                toast:SetPoint("TOP", anchor, "BOTTOM", 0, -STACK_GAP)
            end
        else
            local prev = Toasts.activeToasts[i - 1]
            if stackUp then
                toast:SetPoint("BOTTOM", prev, "TOP", 0, STACK_GAP)
            else
                toast:SetPoint("TOP", prev, "BOTTOM", 0, -STACK_GAP)
            end
        end
    end
end

local function ReleaseToast(toast)
    local idx = IndexOf(Toasts.activeToasts, toast)
    if idx then
        tremove(Toasts.activeToasts, idx)
    end
    toast:Hide()
    toast:SetAlpha(1)
    if toast._isLarge then
        tinsert(Toasts.largePool, toast)
    else
        tinsert(Toasts.smallPool, toast)
    end
    RepositionToasts()
    C_Timer.After(0, function()
        Toasts.ProcessQueue()
    end)
end

-- Width first, then the same text again, then the wrapped height. A miss
-- falls back to the live font size so a hidden pool frame still grows.
local function StringHeight(fs, width, fallback)
    fs:ClearAllPoints()
    if width and width > 0 then
        fs:SetWidth(width)
    end
    fs:SetText(fs:GetText() or "")
    local h = fs:GetStringHeight()
    if h and h >= 1 then
        return math.ceil(h)
    end
    local _, fontSize = fs:GetFont()
    if fontSize and fontSize > 0 then
        return math.ceil(fontSize * 1.25)
    end
    return fallback
end

local function RelayoutActive(toast)
    if IndexOf(Toasts.activeToasts, toast) then
        RepositionToasts()
    end
end

local function LayoutSmallToast(toast)
    local title = toast._title
    local sub = toast._subtitle
    local titleH = StringHeight(title, TEXT_W, 16)
    local hasSub = sub:IsShown()
    local subH = 0
    if hasSub then
        subH = StringHeight(sub, TEXT_W, 12)
    end
    local block = titleH
    if hasSub then
        block = titleH + LINE_GAP + subH
    end
    local minH = hasSub and TOAST_H_LG or TOAST_H_SM
    local h = math.max(minH, PAD + block + PAD, ICON_SIZE + PAD)
    local top = math.floor((h - block) / 2)
    title:SetPoint("TOPLEFT", toast, "TOPLEFT", TEXT_LEFT, -top)
    if hasSub then
        sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -LINE_GAP)
    end
    toast:SetHeight(h)
    RelayoutActive(toast)
end

local function LayoutLargeToast(toast)
    local title = toast._title
    local sub = toast._subtitle
    local inset = toast._instanceIcon and (ICON_SIZE + PAD) or 0
    local titleH = StringHeight(title, INST_TEXT_W - inset, 18)
    local subH = StringHeight(sub, INST_TEXT_W - inset, 12)
    local headerBottom = PAD + titleH + LINE_GAP + subH + LINE_GAP
    local statsTop = math.max(STAT_TOP, headerBottom)
    if toast._instanceIcon then
        statsTop = math.max(statsTop, PAD + ICON_SIZE + LINE_GAP)
    end
    title:SetPoint("TOP", toast, "TOP", -inset / 2, -PAD)
    sub:SetPoint("TOP", title, "BOTTOM", 0, -LINE_GAP)

    local wide = toast._wideStat
    local cells = toast._statCells
    local rowStep = {}
    local rowCount = 0
    for i, cell in ipairs(cells) do
        local text = cell:GetText() or ""
        if cell:IsShown() and text ~= "" then
            local row = wide and 0 or math.floor((i - 1) / STAT_COLS)
            local w = wide and INST_TEXT_W or (STAT_COL_W - 2)
            local textH = StringHeight(cell, w, 10)
            local step = math.max(STAT_ROW_H, textH + LINE_GAP)
            rowStep[row] = math.max(rowStep[row] or 0, step)
            if row + 1 > rowCount then
                rowCount = row + 1
            end
        end
    end

    local rowPos = {}
    local y = statsTop
    for row = 0, rowCount - 1 do
        rowPos[row] = y
        y = y + (rowStep[row] or STAT_ROW_H)
    end

    for i, cell in ipairs(cells) do
        local row = wide and 0 or math.floor((i - 1) / STAT_COLS)
        local col = wide and 1 or (((i - 1) % STAT_COLS) + 1)
        local x = wide and STAT_COL_X[1] or STAT_COL_X[col]
        local w = wide and INST_TEXT_W or (STAT_COL_W - 2)
        local text = cell:GetText() or ""
        if not cell:IsShown() or text == "" then
            cell:ClearAllPoints()
            cell:SetWidth(w)
        end
        cell:SetPoint("TOPLEFT", toast, "TOPLEFT", x, -(rowPos[row] or statsTop))
    end

    local bottom = statsTop
    if rowCount > 0 then
        bottom = y
    end
    toast:SetHeight(math.max(INST_HEIGHT, bottom + PAD))
    RelayoutActive(toast)
end

local function StopToastAnims(toast)
    if toast._animIn then toast._animIn:Stop() end
    if toast._animOut then toast._animOut:Stop() end
end

local function DismissToast(toast)
    StopToastAnims(toast)
    ReleaseToast(toast)
end

local function PauseToast(toast)
    if toast._animOut then
        toast._animOut:Stop()
    end
    toast:SetAlpha(1)
end

local function ResumeToast(toast)
    if toast._fadeOut then
        toast._fadeOut:SetStartDelay(2)
    end
    if toast._animOut then
        toast._animOut:Stop()
        toast._animOut:Play()
    end
end

local function OnSmallMouseUp(myself, button)
    if button == "RightButton" then
        DismissToast(myself)
    end
end

local function OnSmallEnter(myself)
    PauseToast(myself)
end

local function OnSmallLeave(myself)
    ResumeToast(myself)
end

local function OnLargeMouseUp(myself, button)
    if button == "LeftButton" and myself._instanceMapID then
        StopToastAnims(myself)
        local mapID = myself._instanceMapID
        ReleaseToast(myself)
        local cat = OneWoW_Catalog
        if cat and cat.UI and cat.UI.OpenToInstance then
            cat.UI.OpenToInstance(mapID)
        end
    elseif button == "RightButton" then
        DismissToast(myself)
    end
end

local function OnLargeEnter(myself)
    PauseToast(myself)
    if myself._instanceMapID then
        GameTooltip:SetOwner(myself, "ANCHOR_LEFT")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(ns.L["TOAST_INSTANCE_CLICK"], tr, tg, tb)
        GameTooltip:Show()
    end
end

local function OnLargeLeave(myself)
    ResumeToast(myself)
    GameTooltip:Hide()
end

local function BuildAnimations(toast, delay)
    if toast._animIn then
        toast._animIn:Stop()
    end
    if toast._animOut then
        toast._animOut:Stop()
    end

    local animIn = toast:CreateAnimationGroup()
    toast._animIn = animIn

    local slide = animIn:CreateAnimation("Translation")
    slide:SetOffset(ANIM_SLIDE_PX, 0)
    slide:SetDuration(ANIM_IN_DUR)
    slide:SetOrder(1)
    slide:SetSmoothing("OUT")

    local fadeIn = animIn:CreateAnimation("Alpha")
    fadeIn:SetFromAlpha(0)
    fadeIn:SetToAlpha(1)
    fadeIn:SetDuration(ANIM_IN_DUR)
    fadeIn:SetOrder(1)

    local animOut = toast:CreateAnimationGroup()
    toast._animOut = animOut
    animOut:SetScript("OnFinished", function()
        ReleaseToast(toast)
    end)

    local fadeOut = animOut:CreateAnimation("Alpha")
    fadeOut:SetFromAlpha(1)
    fadeOut:SetToAlpha(0)
    fadeOut:SetStartDelay(delay)
    fadeOut:SetDuration(ANIM_OUT_DUR)
    fadeOut:SetOrder(1)
    toast._fadeOut = fadeOut

    animIn:SetScript("OnFinished", function()
        toast:SetAlpha(1)
        toast._animOut:Play()
    end)
end

local function CreateSmallToast()
    local f = OneWoW_GUI:CreateFrame(UIParent, {
        width = TOAST_WIDTH,
        height = TOAST_H_SM,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    f:SetFrameStrata("HIGH")
    f:EnableMouse(true)

    local iconBg = OneWoW_GUI:CreateFrame(f, {
        width = ICON_SIZE,
        height = ICON_SIZE,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_DEFAULT",
    })
    iconBg:SetPoint("RIGHT", f, "RIGHT", -10, 0)

    local icon = iconBg:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(iconBg)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    f._icon = icon

    local title = OneWoW_GUI:CreateFS(f, 16)
    title:SetWidth(TEXT_W)
    title:SetJustifyH("LEFT")
    title:SetJustifyV("TOP")
    title:SetWordWrap(true)
    f._title = title

    local subtitle = OneWoW_GUI:CreateFS(f, 12)
    subtitle:SetWidth(TEXT_W)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetJustifyV("TOP")
    subtitle:SetWordWrap(true)
    subtitle:Hide()
    f._subtitle = subtitle

    f:SetScript("OnMouseUp", OnSmallMouseUp)
    f:SetScript("OnEnter", OnSmallEnter)
    f:SetScript("OnLeave", OnSmallLeave)

    f._isLarge = false
    f:Hide()
    OneWoW_GUI:RegisterFontRoot(f, function()
        LayoutSmallToast(f)
    end)
    return f
end

local function BuildLargeToastAnimations(toast)
    if toast._animIn  then toast._animIn:Stop()  end
    if toast._animOut then toast._animOut:Stop() end

    local animIn = toast:CreateAnimationGroup()
    toast._animIn = animIn

    local fadeIn1 = animIn:CreateAnimation("Alpha")
    fadeIn1:SetFromAlpha(1)
    fadeIn1:SetToAlpha(0)
    fadeIn1:SetDuration(0)
    fadeIn1:SetOrder(1)

    local fadeIn2 = animIn:CreateAnimation("Alpha")
    fadeIn2:SetFromAlpha(0)
    fadeIn2:SetToAlpha(1)
    fadeIn2:SetDuration(0.5)
    fadeIn2:SetOrder(2)

    local animOut = toast:CreateAnimationGroup()
    toast._animOut = animOut
    animOut:SetScript("OnFinished", function()
        ReleaseToast(toast)
    end)

    local fadeOut = animOut:CreateAnimation("Alpha")
    fadeOut:SetFromAlpha(1)
    fadeOut:SetToAlpha(0)
    fadeOut:SetStartDelay(DELAY_INSTANCE)
    fadeOut:SetDuration(2.0)
    fadeOut:SetOrder(1)
    toast._fadeOut = fadeOut

    animIn:SetScript("OnFinished", function()
        toast:SetAlpha(1)
        toast._animOut:Play()
    end)
end

local function CreateLargeToast()
    local f = OneWoW_GUI:CreateLayoutFrame(UIParent, {
        width = INST_WIDTH,
        height = INST_HEIGHT,
    })
    f:SetFrameStrata("HIGH")
    f:EnableMouse(true)

    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAtlas("GarrMissionLocation-Maw-bg-01")
    bg:SetAllPoints(f)

    local title = OneWoW_GUI:CreateFS(f, 18)
    title:SetWidth(INST_TEXT_W)
    title:SetJustifyH("CENTER")
    title:SetJustifyV("TOP")
    title:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(title, "text", "TEXT_PRIMARY")
    title:SetShadowColor(0, 0, 0, 1)
    title:SetShadowOffset(2, -2)
    f._title = title

    local subtitle = OneWoW_GUI:CreateFS(f, 12)
    subtitle:SetWidth(INST_TEXT_W)
    subtitle:SetJustifyH("CENTER")
    subtitle:SetJustifyV("TOP")
    subtitle:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(subtitle, "text", "TEXT_SECONDARY")
    subtitle:SetShadowColor(0, 0, 0, 1)
    subtitle:SetShadowOffset(1, -1)
    f._subtitle = subtitle

    local statCells = {}
    for i = 1, 7 do
        local cell = OneWoW_GUI:CreateFS(f, 10)
        cell:SetWidth(STAT_COL_W - 2)
        cell:SetJustifyH("LEFT")
        cell:SetJustifyV("TOP")
        cell:SetWordWrap(true)
        cell:SetShadowColor(0, 0, 0, 1)
        cell:SetShadowOffset(1, -1)
        cell:Hide()
        statCells[i] = cell
    end
    f._statCells = statCells
    f._wideStat = false

    f:SetScript("OnMouseUp", OnLargeMouseUp)
    f:SetScript("OnEnter", OnLargeEnter)
    f:SetScript("OnLeave", OnLargeLeave)

    f._isLarge = true
    f:Hide()
    OneWoW_GUI:RegisterFontRoot(f, function()
        LayoutLargeToast(f)
    end)
    return f
end

local function GetToast(large)
    local pool = large and Toasts.largePool or Toasts.smallPool
    if #pool > 0 then
        return tremove(pool)
    end
    return large and CreateLargeToast() or CreateSmallToast()
end

local function PaintToastIcon(toast)
    local design = OneWoW_GUI:GetIconSlot(toast._iconSlot)
    if toast._isLarge then
        -- Instance toasts normally have a full-width header and no icon well.
        local canvas = OneWoW_GUI:ApplyIconDesign(toast, design, ICON_SIZE)
        toast._instanceIcon = canvas
        if canvas then
            canvas:ClearAllPoints()
            canvas:SetPoint("TOPRIGHT", toast, "TOPRIGHT", -PAD, -PAD)
        end
    else
        local canvas = OneWoW_GUI:ApplyIconDesign(toast._icon:GetParent(), design, ICON_SIZE)
        toast._icon:SetShown(not canvas)
    end
end

OneWoW_GUI:RegisterIconDesignCallback(Toasts, function(owner)
    for _, toast in ipairs(owner.activeToasts) do
        PaintToastIcon(toast)
        if toast._isLarge then LayoutLargeToast(toast) end
    end
end)

local function ShowSmallToast(data)
    local toast = GetToast(false)

    local delay = DELAY_LOOT
    if data.toastType == "notes" then delay = DELAY_NOTES end

    toast._iconSlot = "core:toast:" .. (data.toastType or "loot")
    toast._icon:SetTexture(data.icon)
    PaintToastIcon(toast)

    toast._title:SetText(data.title or "")
    OneWoW_GUI:BindThemeColor(toast._title, "text", "TEXT_PRIMARY")

    if data.subtitle and data.subtitle ~= "" then
        toast._subtitle:SetText(data.subtitle)
        OneWoW_GUI:BindThemeColor(toast._subtitle, "text", "TEXT_MUTED")
        toast._subtitle:Show()
    else
        toast._subtitle:SetText("")
        toast._subtitle:Hide()
    end

    toast:SetAlpha(0)
    toast:Show()
    LayoutSmallToast(toast)

    tinsert(Toasts.activeToasts, toast)
    RepositionToasts()

    BuildAnimations(toast, delay)
    toast._animIn:Play()
end

local function ShowLargeToast(data)
    local toast = GetToast(true)

    toast._iconSlot = "core:toast:instance"
    PaintToastIcon(toast)
    toast._instanceMapID = data.instanceMapID
    toast._title:SetText(data.title or "")
    toast._subtitle:SetText(data.subtitle or "")

    local grid = data.grid
    toast._wideStat = data.packHint and not grid and true or false
    if toast._wideStat then
        local cell = toast._statCells[1]
        cell:SetText(data.packHint)
        OneWoW_GUI:BindThemeColor(cell, "text", "TEXT_MUTED")
        cell:Show()
        for i = 2, #toast._statCells do
            toast._statCells[i]:SetText("")
            toast._statCells[i]:Hide()
        end
    else
        for i, cell in ipairs(toast._statCells) do
            local entry = grid and grid[i]
            if entry then
                local current = entry.current or 0
                local total   = entry.total   or 0
                local text, colorKey
                if entry.totalOnly then
                    text = entry.label .. ": " .. total
                    colorKey = "TEXT_MUTED"
                else
                    text = entry.label .. " " .. current .. "/" .. total
                    if total > 0 and current >= total then
                        colorKey = "TEXT_FEATURES_ENABLED"
                    elseif current > 0 then
                        colorKey = "ACCENT_PRIMARY"
                    else
                        colorKey = "TEXT_MUTED"
                    end
                end
                cell:SetText(text)
                OneWoW_GUI:BindThemeColor(cell, "text", colorKey)
                cell:Show()
            else
                cell:SetText("")
                cell:Hide()
            end
        end
    end

    toast:SetAlpha(0)
    toast:Show()
    LayoutLargeToast(toast)

    tinsert(Toasts.activeToasts, toast)
    RepositionToasts()

    BuildLargeToastAnimations(toast)
    toast._animIn:Play()
end

function Toasts.ProcessQueue()
    local enabled = IsEnabled()
    while #Toasts.activeToasts < MAX_ACTIVE and #Toasts.pendingQueue > 0 do
        if not enabled and not Toasts.pendingQueue[1]._preview then return end
        local data = tremove(Toasts.pendingQueue, 1)
        if data._isLarge then
            ShowLargeToast(data)
        else
            ShowSmallToast(data)
        end
        if not data._preview then
            Toasts.PlayToastSound(data.toastType or "loot")
        end
    end
end

function Toasts.Preview(data)
    data._preview = true
    data._isLarge = (data.toastType == "instance")
    tinsert(Toasts.pendingQueue, data)
    Toasts.ProcessQueue()
end

function Toasts.FireToast(data)
    if not IsEnabled() then return end
    data._isLarge = (data.toastType == "instance")
    tinsert(Toasts.pendingQueue, data)
    Toasts.ProcessQueue()
end

-- toastType -> settings feature id holding that category's sound key.
local SOUND_FEATURE = { loot = "detectiontypes", notes = "notealerts", instance = "instances", upgrade = "upgrades" }

function Toasts.PlayToastSound(category)
    local featureId = SOUND_FEATURE[category]
    if not featureId then return end
    local sound = ns.SettingsFeatureRegistry:GetSetting("toastalerts", featureId, "sound")
    if sound and sound > 0 then
        PlaySound(sound, "Master")
    end
end

local function LayoutAnchor(anchor)
    local textW = TOAST_WIDTH - PAD * 2
    local title = anchor._titleText
    local controls = anchor._controlsText
    local titleH = StringHeight(title, textW, 12)
    local controlsH = StringHeight(controls, textW, 10)
    local divY = math.max(30, PAD + titleH + 6)
    local controlsY = divY + 8
    title:SetPoint("TOPLEFT", anchor, "TOPLEFT", PAD, -PAD)
    anchor._divider:ClearAllPoints()
    anchor._divider:SetPoint("TOPLEFT", anchor, "TOPLEFT", 6, -divY)
    anchor._divider:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -6, -divY)
    controls:SetPoint("TOPLEFT", anchor, "TOPLEFT", PAD, -controlsY)
    anchor:SetHeight(math.max(ANCHOR_HEIGHT, controlsY + controlsH + PAD))
end

local function UpdateAnchorDisplay(anchor)
    local L = ns.L
    local locked = GetAnchorCfg().locked
    if locked then
        anchor._titleText:SetText(L["TOAST_ANCHOR_LOCKED"])
        OneWoW_GUI:BindThemeColor(anchor._titleText, "text", "TEXT_WARNING")
        OneWoW_GUI:BindThemeColor(anchor, "border", "TEXT_WARNING")
    else
        anchor._titleText:SetText(L["TOAST_ANCHOR_TITLE"])
        OneWoW_GUI:BindThemeColor(anchor._titleText, "text", "ACCENT_PRIMARY")
        OneWoW_GUI:BindThemeColor(anchor, "border", "ACCENT_PRIMARY")
    end
    LayoutAnchor(anchor)
end

local function BuildAnchor()
    if Toasts.anchorFrame then return end

    local anchor = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_ToastAnchor",
        width = TOAST_WIDTH,
        height = ANCHOR_HEIGHT,
        bgColor = "BG_PRIMARY",
        borderColor = "ACCENT_PRIMARY",
        shadow = true,
    })
    anchor:SetFrameStrata("HIGH")
    anchor:EnableMouse(true)
    anchor:SetMovable(true)

    local titleText = OneWoW_GUI:CreateFS(anchor, 12)
    titleText:SetWidth(TOAST_WIDTH - PAD * 2)
    titleText:SetJustifyH("CENTER")
    titleText:SetJustifyV("TOP")
    titleText:SetWordWrap(true)
    titleText:SetText(ns.L["TOAST_ANCHOR_TITLE"])
    OneWoW_GUI:BindThemeColor(titleText, "text", "ACCENT_PRIMARY")
    anchor._titleText = titleText

    local divider = OneWoW_GUI:CreateDivider(anchor)
    OneWoW_GUI:BindThemeColor(divider, "texture", "ACCENT_MUTED")
    anchor._divider = divider

    local controlsText = OneWoW_GUI:CreateFS(anchor, 10)
    controlsText:SetWidth(TOAST_WIDTH - PAD * 2)
    controlsText:SetJustifyH("CENTER")
    controlsText:SetJustifyV("TOP")
    controlsText:SetWordWrap(true)
    controlsText:SetText(ns.L["TOAST_ANCHOR_CONTROLS"])
    OneWoW_GUI:BindThemeColor(controlsText, "text", "TEXT_MUTED")
    anchor._controlsText = controlsText

    anchor:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -20)

    anchor:SetScript("OnMouseDown", function(myself, button)
        if button == "LeftButton" and IsAltKeyDown() and not IsShiftKeyDown() and not IsControlKeyDown() then
            if GetAnchorCfg().locked then return end
            myself:StartMoving()
            myself._wasDragged = true
        end
    end)

    anchor:SetScript("OnMouseUp", function(myself, button)
        if button == "LeftButton" then
            local reg = ns.SettingsFeatureRegistry
            if myself._wasDragged then
                myself:StopMovingOrSizing()
                myself._wasDragged = false
                reg:SetSetting("toastalerts", "anchor", "x", myself:GetLeft())
                reg:SetSetting("toastalerts", "anchor", "y", myself:GetTop())
            else
                if IsShiftKeyDown() then
                    reg:SetSetting("toastalerts", "anchor", "locked", not GetAnchorCfg().locked)
                    UpdateAnchorDisplay(myself)
                elseif IsControlKeyDown() and IsAltKeyDown() then
                    Toasts.HideAnchor()
                end
            end
        end
    end)

    anchor:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local L = ns.L
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
        GameTooltip:SetText(L["TOAST_ANCHOR_TOOLTIP"])
        GameTooltip:AddLine(L["TOAST_ANCHOR_TIP_MOVE"], r, g, b)
        GameTooltip:AddLine(L["TOAST_ANCHOR_TIP_LOCK"], r, g, b)
        GameTooltip:AddLine(L["TOAST_ANCHOR_TIP_HIDE"], r, g, b)
        GameTooltip:Show()
    end)
    anchor:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    anchor:Hide()
    Toasts.anchorFrame = anchor
    LayoutAnchor(anchor)
    OneWoW_GUI:RegisterFontRoot(anchor, function()
        LayoutAnchor(anchor)
    end)

    C_Timer.After(0.1, function()
        local cfg = GetAnchorCfg()
        if cfg.x and cfg.y then
            anchor:ClearAllPoints()
            anchor:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", cfg.x, cfg.y)
        end
        UpdateAnchorDisplay(anchor)
        if cfg.visible then
            Toasts.ShowAnchor()
        end
    end)
end

function Toasts.ShowAnchor()
    BuildAnchor()
    local anchor = Toasts.anchorFrame
    anchor:Show()
    UpdateAnchorDisplay(anchor)
    Toasts.anchorVisible = true
    ns.SettingsFeatureRegistry:SetSetting("toastalerts", "anchor", "visible", true)
end

function Toasts.HideAnchor()
    if Toasts.anchorFrame then
        Toasts.anchorFrame:Hide()
        Toasts.anchorVisible = false
        ns.SettingsFeatureRegistry:SetSetting("toastalerts", "anchor", "visible", false)
    end
end

-- ============================================================================
-- Notes alert wrappers
-- ============================================================================
-- Thin Fire*Alert formatting wrappers over FireToast. They live on the
-- resident engine — not in OneWoW_QoL with the other toast types — because
-- OneWoW_Notes calls FireZoneAlert / FireItemLootAlert cross-unit and must
-- not depend on QoL being loaded.

local function NotesEnabled()
    return ns.SettingsFeatureRegistry:IsEnabled("toastalerts", "notealerts")
end

local function NoteCategoryEnabled(category)
    return ns.SettingsFeatureRegistry:GetFeatureSettings("toastalerts", "notealerts")[category] ~= false
end

function Toasts.FireNPCAlert(npcName, npcTexture, location)
    if not NotesEnabled() or not NoteCategoryEnabled("npcs") then return end
    if not npcName or npcName == "" then return end
    Toasts.FireToast({
        toastType = "notes",
        category  = "npc",
        title     = npcName,
        subtitle  = location or nil,
        icon      = npcTexture or "Interface\\Icons\\INV_Misc_QuestionMark",
    })
end

function Toasts.FirePlayerAlert(playerName, playerClass, location)
    if not NotesEnabled() or not NoteCategoryEnabled("players") then return end
    if not playerName or playerName == "" then return end
    local icon = "Interface\\Icons\\INV_Misc_QuestionMark"
    if playerClass then
        icon = "Interface\\Icons\\ClassIcon_" .. playerClass
    end
    Toasts.FireToast({
        toastType = "notes",
        category  = "player",
        title     = playerName,
        subtitle  = location or nil,
        icon      = icon,
    })
end

function Toasts.FireZoneAlert(zoneName, notePreview)
    if not NotesEnabled() or not NoteCategoryEnabled("zones") then return end
    if not zoneName or zoneName == "" then return end
    Toasts.FireToast({
        toastType = "notes",
        category  = "zone",
        title     = zoneName,
        subtitle  = notePreview or nil,
        icon      = "Interface\\Icons\\INV_Misc_Map_01",
    })
end

function Toasts.FireItemLootAlert(itemName, itemTexture, count)
    if not NotesEnabled() or not NoteCategoryEnabled("items") then return end
    if not itemName or itemName == "" then return end
    local subtitle = nil
    if count and count > 1 then subtitle = "x" .. count end
    Toasts.FireToast({
        toastType = "notes",
        category  = "item",
        title     = itemName,
        subtitle  = subtitle,
        icon      = itemTexture or "Interface\\Icons\\INV_Misc_QuestionMark",
    })
end

ns:RegisterCoreLoginHandler("toast-engine.BuildAnchor", function()
    BuildAnchor()
end)
