-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local tinsert = tinsert
local sort = sort

-- Registered UI checks. Each addon adds rows as its screens are reviewed.
-- A row opens a screen, a popup, or a confirmation preview.
local tests = {}
local sink

local GROUP_KEY = {
    screens = "UITEST_SCREENS",
    popups = "UITEST_POPUPS",
    confirms = "UITEST_CONFIRMS",
}

local function HubL()
    return OneWoW.Locale:GetTable("OneWoW")
end

local function Park()
    if not sink then
        sink = CreateFrame("Frame", nil, UIParent)
        sink:Hide()
    end
    return sink
end

local function Retire(frame)
    if not frame then return end
    OneWoW_GUI:UnbindThemeSubtree(frame)
    frame:Hide()
    frame:SetParent(Park())
end

--- Register one clickable check.
--- `group` is "screens", "popups", or "confirms".
--- `label` and `addonLabel` are functions so they follow the current language.
---@param entry table
function OneWoW_GUI:RegisterUITest(entry)
    tests[#tests + 1] = entry
end

--- Open a confirm dialog with the real title, message, and buttons.
--- Every button only closes the dialog.
---@param config table
function OneWoW_GUI:ShowPreviewConfirm(config)
    config = config or {}
    local buttons = {}
    for i, def in ipairs(config.buttons or {}) do
        buttons[i] = {
            text = def.text,
            danger = def.danger == true,
            onClick = function(dialog) dialog:Hide() end,
        }
    end
    local preview = {}
    for key, value in pairs(config) do
        preview[key] = value
    end
    preview.buttons = buttons
    preview.onClose = nil
    preview.name = nil
    local result = self:CreateConfirmDialog(preview)
    result.frame:Show()
    result.frame:Raise()
end

local function WalkPreview(root, popup, seen)
    if not root or seen[root] then return end
    seen[root] = true
    if root.IsObjectType and root:IsObjectType("EditBox") then
        root:SetScript("OnEnterPressed", function(myself) myself:ClearFocus() end)
    end
    if root.IsObjectType and root:IsObjectType("Button")
        and not root:IsObjectType("CheckButton")
        and not root._arrow then
        root:SetScript("OnClick", function() popup:Hide() end)
    end
    for _, child in ipairs({ root:GetChildren() }) do
        WalkPreview(child, popup, seen)
    end
end

--- Buttons on a dialog opened from the UI Test list only close it.
--- Checkboxes and dropdowns stay usable. Edit boxes do not submit.
---@param popup Frame
function OneWoW_GUI:DisarmPreviewPopup(popup)
    if not popup then return end
    WalkPreview(popup, popup, {})
end

--- Run `fn` while dialogs it creates are disarmed.
--- The real window is what opens, so theme, language, font, and size still apply.
---@param fn fun()
function OneWoW_GUI:Preview(fn)
    self._uiTestPreview = true
    fn()
    self._uiTestPreview = false
end

local function Header(parent, text)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(22)
    local fs = OneWoW_GUI:CreateFS(row, 16)
    fs:SetPoint("LEFT", row, "LEFT", 0, 0)
    fs:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return row
end

local function Hint(parent, text)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(32)
    local fs = OneWoW_GUI:CreateFS(row, 12)
    fs:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    fs:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return row
end

local function AddonKeys()
    local seen = {}
    local list = {}
    for _, entry in ipairs(tests) do
        local key = entry.addon or "core"
        local row = seen[key]
        if not row then
            row = {
                key = key,
                order = entry.addonOrder or 100,
                label = entry.addonLabel,
            }
            seen[key] = row
            list[#list + 1] = row
        elseif (entry.addonOrder or 100) < row.order then
            row.order = entry.addonOrder
        end
    end
    sort(list, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.key < b.key
    end)
    return list
end

local function Fill(content, addonKey)
    if content._rows then
        for _, row in ipairs(content._rows) do
            Retire(row)
        end
    end
    local rows = {}
    content._rows = rows
    local L = HubL()
    local gap = OneWoW_GUI:SettingsPageGap()
    rows[#rows + 1] = Hint(content, L["UITEST_HINT"])

    local grouped = { screens = {}, popups = {}, confirms = {} }
    for _, entry in ipairs(tests) do
        if (entry.addon or "core") == addonKey and grouped[entry.group] then
            tinsert(grouped[entry.group], entry)
        end
    end

    local first = true
    for _, group in ipairs({ "screens", "popups", "confirms" }) do
        local items = grouped[group]
        if #items > 0 then
            sort(items, function(a, b) return (a.order or 0) < (b.order or 0) end)
            if not first then
                rows[#rows + 1] = OneWoW_GUI:CreateStackDivider(content)
            end
            first = false
            rows[#rows + 1] = Header(content, L[GROUP_KEY[group]])
            for _, entry in ipairs(items) do
                local label = entry.label and entry.label() or entry.addon
                rows[#rows + 1] = OneWoW_GUI:CreateFitTextButton(content, {
                    text = label,
                    height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT,
                    onClick = entry.run,
                })
            end
        end
    end

    OneWoW_GUI:StackVertically(content, rows, {
        gap = gap,
        topPadding = gap,
        sidePadding = gap,
    })
end

local function PaintTabs(host, selected, onPick)
    if host._tabs then
        for _, tab in ipairs(host._tabs) do
            Retire(tab)
        end
    end
    host._tabs = {}
    local addons = AddonKeys()
    if #addons == 0 then return nil end
    local picked = selected
    local found = false
    for _, addon in ipairs(addons) do
        if addon.key == picked then found = true end
    end
    if not found then picked = addons[1].key end

    local previous
    for _, addon in ipairs(addons) do
        local key = addon.key
        local tab = OneWoW_GUI:CreateFitTextButton(host, {
            text = addon.label and addon.label() or key,
            height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT,
            toggleable = true,
            onClick = function()
                C_Timer.After(0, function() onPick(key) end)
            end,
        })
        tab:SetActive(key == picked)
        local gap = OneWoW_GUI:GetSpacing("XS")
        if previous then
            tab:SetPoint("LEFT", previous, "RIGHT", gap, 0)
        else
            tab:SetPoint("LEFT", host, "LEFT", 0, 0)
        end
        previous = tab
        host._tabs[#host._tabs + 1] = tab
    end
    return picked
end

--- Addon sections and their buttons, parented to `parent`.
--- DevTool's UI Test tab hosts this directly. No second window.
---@param parent Frame
---@return Frame browser
function OneWoW_GUI:CreateUITestBrowser(parent)
    local pad = self:GetSpacing("SM")
    local xs = self:GetSpacing("XS")
    local btnH = self.Constants.GUI.BUTTON_HEIGHT

    local browser = self:CreateLayoutFrame(parent)
    browser:SetAllPoints(parent)

    local tabHost = CreateFrame("Frame", nil, browser)
    tabHost:SetPoint("TOPLEFT", browser, "TOPLEFT", pad, -pad)
    tabHost:SetPoint("TOPRIGHT", browser, "TOPRIGHT", -pad, -pad)
    tabHost:SetHeight(btnH)

    local scroll, content = self:CreateScrollFrame(browser)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", tabHost, "BOTTOMLEFT", 0, -xs)
    scroll:SetPoint("BOTTOMRIGHT", browser, "BOTTOMRIGHT", -pad, pad)

    local function ShowAddon(key)
        local picked = PaintTabs(tabHost, key, ShowAddon)
        browser._addon = picked
        if picked then
            Fill(content, picked)
        end
    end

    function browser:Refresh()
        if self._refreshing then return end
        self._refreshing = true
        ShowAddon(self._addon)
        self._refreshing = false
    end

    function browser:Reflow()
        self:Refresh()
    end

    browser:HookScript("OnShow", function(self)
        local names = {
            "OneWoW_AltTracker",
            "OneWoW_QoL",
            "OneWoW_Bags",
            "OneWoW_Mail",
            "OneWoW_ShoppingList",
            "OneWoW_DirectDeposit",
            "OneWoW_Notes",
            "OneWoW_Catalog",
            "OneWoW_Trackers",
        }
        for i = 1, #names do
            OneWoW:EnsureLoaded(names[i])
        end
        self:Refresh()
    end)
    browser:Refresh()
    return browser
end

OneWoW_GUI._fromSuite = true
