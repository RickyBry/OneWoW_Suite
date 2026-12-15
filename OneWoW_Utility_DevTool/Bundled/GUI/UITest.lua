-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local tinsert = tinsert
local sort = sort
local format = string.format
local max = math.max

-- ============================================================================
-- UI Test
-- ============================================================================
-- Dev Tools hosts one browser: addon, file, category. Each row is registered
-- by the file that owns the surface. Buttons and controls draw the real
-- widget. Dialogs and confirmations open the real window with Preview.
--
-- Categories: main, dialogs, confirmations, buttons, controls.
-- An id is unique across the suite (`AT-actionbars-04`).
-- ============================================================================

local tests = {}
local seenId = {}
local seq = {}
local sink

local CATEGORY_ORDER = { "main", "dialogs", "confirmations", "buttons", "controls" }
local CATEGORY_KEY = {
    main = "UITEST_CAT_MAIN",
    dialogs = "UITEST_CAT_DIALOGS",
    confirmations = "UITEST_CAT_CONFIRMATIONS",
    buttons = "UITEST_CAT_BUTTONS",
    controls = "UITEST_CAT_CONTROLS",
}
local GROUP_TO_CAT = {
    screens = "main",
    popups = "dialogs",
    confirms = "confirmations",
}
local CATEGORY_RANK = {}
for i = 1, #CATEGORY_ORDER do
    CATEGORY_RANK[CATEGORY_ORDER[i]] = i
end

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

local REGISTRAR_SUFFIX = "Test/Register.lua"

local function IsRegistrar(rel)
    return rel == "GUI/UITest.lua"
        or rel == "Bundled/GUI/UITest.lua"
        or rel:sub(-#REGISTRAR_SUFFIX) == REGISTRAR_SUFFIX
end

local function PathFromLevel(level)
    local line = debugstack(level, 1, 0)
    if not line or line == "" then return nil end
    local raw = line:match("@([^\"%]]+%.lua)")
        or line:match("%[string \"([^\"]+%.lua)\"%]")
        or line:match("(Interface[/\\]AddOns[/\\][^:%]]+%.lua)")
    if not raw then return nil end
    raw = raw:gsub("\\", "/")
    return raw:match("^[Ii]nterface/[Aa]dd[Oo]ns/[^/]+/(.+)$") or raw
end

--- Relative path of the feature file that asked to register.
--- Skips this file and each addon's `Test/Register.lua`.
---@return string
function OneWoW_GUI:UITestCallerFile()
    for level = 3, 18 do
        local rel = PathFromLevel(level)
        if not rel then break end
        if not IsRegistrar(rel) then
            return rel
        end
    end
    return "unknown.lua"
end

--- Register one UI Test row.
--- `category` is main, dialogs, confirmations, buttons, or controls.
--- `label` is a function. `open` runs for a surface. `show(parent)` builds a
--- button or control specimen. Legacy `group` (screens, popups, confirms)
--- and `run` still list under the file that called this.
---@param entry table
function OneWoW_GUI:RegisterUITest(entry)
    if not entry.category and entry.group then
        entry.category = GROUP_TO_CAT[entry.group] or entry.group
    end
    entry.category = entry.category or "main"
    if not entry.file or entry.file == "" then
        entry.file = self:UITestCallerFile()
    end
    entry.file = entry.file:gsub("\\", "/")
    local addon = entry.addon or "core"
    entry.addon = addon
    seq[addon] = (seq[addon] or 0) + 1
    if not entry.order then
        entry.order = seq[addon]
    end
    if not entry.id or entry.id == "" then
        entry.id = format("legacy-%s-%03d", addon, seq[addon])
    end
    if seenId[entry.id] then
        error(format("UI Test id %q is already registered", entry.id), 2)
    end
    seenId[entry.id] = true
    tests[#tests + 1] = entry
end

local CAPTURE_ORDER = {
    core = 1,
    devtool = 2,
    alttracker = 3,
    qol = 4,
    bags = 5,
    mail = 6,
    shoppinglist = 7,
    directdeposit = 8,
    notes = 9,
    catalog = 10,
    trackers = 11,
}
local captureSeen = {}
local captureCount = {}
local captureLabel = {}

local function FrameSite(level)
    local trace = debugstack(level, 1, 0)
    if not trace or trace == "" then return nil end
    local raw = trace:match("@([^\"%]]+%.lua)")
        or trace:match("%[string \"([^\"]+%.lua)\"%]")
        or trace:match("(Interface[/\\]AddOns[/\\][^:%]]+%.lua)")
    if not raw then return nil end
    raw = raw:gsub("\\", "/")
    local addon, rel = raw:match("^[Ii]nterface/[Aa]dd[Oo]ns/([^/]+)/(.+%.lua)$")
    if not addon then return nil end
    local lineNo = tonumber(trace:match("%.lua\"?%]:(%d+)") or trace:match("%.lua:(%d+)"))
    return addon, rel, lineNo
end

local function IsSkippedSite(addon, rel)
    if IsRegistrar(rel) or rel:find("/Test/Catalog.lua", 1, true) then return true end
    if addon == "OneWoW" and rel:sub(1, 4) == "GUI/" then return true end
    if rel:sub(1, 12) == "Bundled/GUI/" then return true end
    return false
end

local function AddonKey(folder)
    if folder == "OneWoW" then return "core" end
    if folder == "OneWoW_Utility_DevTool" then return "devtool" end
    local rest = folder:match("^OneWoW_(.+)$")
    if not rest then return nil end
    return rest:lower()
end

local function AddonLabel(folder)
    local fn = captureLabel[folder]
    if fn then return fn end
    fn = function()
        local view = OneWoW.Locale:GetTable(folder)
        local short = view["ADDON_TITLE_SHORT"]
        if short ~= "ADDON_TITLE_SHORT" then return short end
        local title = view["ADDON_TITLE"]
        if title ~= "ADDON_TITLE" then return title end
        return folder
    end
    captureLabel[folder] = fn
    return fn
end

--- Record a widget built by addon code. Library frames are skipped so the row
--- names the feature file. The same file, line, category, and label is kept once.
---@param category string
---@param labelText string
---@param show fun(parent: Frame): Frame|nil
---@param open fun()|nil
function OneWoW_GUI:NoteBuiltWidget(category, labelText, show, open)
    if self._suppressUITest or self._uiTestPreview then return end
    if type(labelText) ~= "string" or labelText == "" or labelText == " " then return end
    local addonFolder, file, lineNo
    for level = 4, 28 do
        local folder, rel, line = FrameSite(level)
        if not folder then break end
        if not IsSkippedSite(folder, rel) then
            addonFolder, file, lineNo = folder, rel, line
            break
        end
    end
    local addon = addonFolder and AddonKey(addonFolder)
    if not addon or not file then return end
    local key = addon .. "|" .. file .. "|" .. tostring(lineNo or 0) .. "|" .. category .. "|" .. labelText
    if captureSeen[key] then return end
    captureSeen[key] = true
    captureCount[addon] = (captureCount[addon] or 0) + 1
    local captured = labelText
    local wrappedShow
    if show then
        wrappedShow = function(parent)
            local prev = self._suppressUITest
            self._suppressUITest = true
            local ok, result = pcall(show, parent)
            self._suppressUITest = prev
            if not ok then error(result, 2) end
            return result
        end
    end
    self:RegisterUITest({
        addon = addon,
        addonOrder = CAPTURE_ORDER[addon] or 80,
        addonLabel = AddonLabel(addonFolder),
        id = format("%s-file-%03d", addon, captureCount[addon]),
        category = category,
        file = file,
        label = function() return captured end,
        show = wrappedShow,
        open = open,
    })
    local browser = self._uiTestBrowser
    if browser and browser:IsShown() and not browser._refreshing and not self._uiTestNoteQueued then
        self._uiTestNoteQueued = true
        C_Timer.After(0, function()
            self._uiTestNoteQueued = false
            if browser:IsShown() then browser:Refresh() end
        end)
    end
end

--- Bind an addon's `ns.UITest` to one addon key.
--- The returned function is `(id, category, label, spec)`.
---@param addon string
---@param addonOrder number
---@param addonLabel fun(): string
---@return function
function OneWoW_GUI:DefineUITest(addon, addonOrder, addonLabel)
    return function(id, category, label, spec)
        spec = spec or {}
        self:RegisterUITest({
            addon = addon,
            addonOrder = addonOrder,
            addonLabel = addonLabel,
            id = id,
            category = category,
            label = label,
            file = spec.file,
            open = spec.open,
            show = spec.show,
            order = spec.order,
            preview = spec.preview,
            group = spec.group,
            run = spec.run,
        })
    end
end

--- Specimen builder for a fit-text button. The row locks the mouse afterward.
--- Options are the ones the addon passed: text, height, danger, toggle face.
---@param label fun(): string
---@param options table|nil
---@return table spec
function OneWoW_GUI:UITestButtonSpec(label, options)
    options = options or {}
    return {
        show = function(parent)
            local text = options.text
            if type(text) == "function" then
                text = text()
            else
                text = label()
            end
            return self:CreateFitTextButton(parent, {
                text = text,
                height = options.height,
                minWidth = options.minWidth,
                paddingX = options.paddingX,
                danger = options.danger == true,
                toggleable = options.toggleable == true,
                onClick = function() end,
            })
        end,
    }
end

--- Specimen builder for a checkbox. The click does not save.
---@param label fun(): string
---@param options table|nil
---@return table spec
function OneWoW_GUI:UITestCheckSpec(label, options)
    options = options or {}
    return {
        show = function(parent)
            local text = options.label
            if type(text) == "function" then
                text = text()
            else
                text = label()
            end
            return self:CreateCheckbox(parent, {
                label = text,
                checked = options.checked and true or false,
                onClick = function() end,
            })
        end,
    }
end

--- Specimen builder for a dropdown face.
---@param label fun(): string
---@param options table|nil
---@return table spec
function OneWoW_GUI:UITestDropdownSpec(label, options)
    options = options or {}
    return {
        show = function(parent)
            local text = options.text
            if type(text) == "function" then
                text = text()
            else
                text = label()
            end
            return self:CreateDropdown(parent, {
                text = text,
                width = options.width or 220,
                height = options.height or 26,
            })
        end,
    }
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

local function ShouldPreview(entry)
    if entry.preview ~= nil then return entry.preview end
    if entry.run and not entry.open then return false end
    local category = entry.category
    return category == "dialogs" or category == "confirmations"
end

local function CategoryLabel(category)
    local key = CATEGORY_KEY[category]
    if key then return HubL()[key] end
    return category
end

local function AddonRows()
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

local function FilesFor(addonKey)
    local seen = {}
    local list = {}
    for _, entry in ipairs(tests) do
        if (entry.addon or "core") == addonKey and not seen[entry.file] then
            seen[entry.file] = true
            list[#list + 1] = entry.file
        end
    end
    sort(list)
    return list
end

local function CategoriesFor(addonKey, file)
    local seen = {}
    local list = {}
    for _, entry in ipairs(tests) do
        if (entry.addon or "core") == addonKey and entry.file == file and not seen[entry.category] then
            seen[entry.category] = true
            list[#list + 1] = entry.category
        end
    end
    sort(list, function(a, b)
        local ra = CATEGORY_RANK[a] or 100
        local rb = CATEGORY_RANK[b] or 100
        if ra ~= rb then return ra < rb end
        return a < b
    end)
    return list
end

local function EntriesFor(addonKey, file, category)
    local list = {}
    for _, entry in ipairs(tests) do
        if (entry.addon or "core") == addonKey and entry.file == file and entry.category == category then
            tinsert(list, entry)
        end
    end
    sort(list, function(a, b)
        if a.order ~= b.order then return (a.order or 0) < (b.order or 0) end
        return (a.id or "") < (b.id or "")
    end)
    return list
end

local function Hint(parent, text)
    local row = CreateFrame("Frame", nil, parent)
    local fs = OneWoW_GUI:CreateFS(row, 12)
    fs:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    fs:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    row:SetHeight(36)
    function row:_relayout()
        local width = self:GetWidth() or 0
        if width > 1 then
            fs:SetWidth(width)
            self:SetHeight((fs:GetStringHeight() or 14) + 2)
        end
    end
    return row
end

local function IdWidth(fs, id)
    fs:SetText(id)
    local width = fs:GetStringWidth() or 0
    if width < 8 then
        width = #id * 7
    end
    return width + 12
end

local function LookOnly(widget, seen)
    if not widget or seen[widget] then return end
    seen[widget] = true
    if widget.EnableMouse then
        widget:EnableMouse(false)
    end
    if widget.SetScript then
        widget:SetScript("OnClick", nil)
        widget:SetScript("OnMouseDown", nil)
        widget:SetScript("OnMouseUp", nil)
        widget:SetScript("OnEnter", nil)
        widget:SetScript("OnLeave", nil)
    end
    if widget.GetChildren then
        for _, child in ipairs({ widget:GetChildren() }) do
            LookOnly(child, seen)
        end
    end
end

local function ViewCaption(category)
    local L = HubL()
    if category == "controls" then
        return L["UITEST_CONTROL_VIEW"]
    end
    return L["UITEST_BUTTON_VIEW"]
end

local function WithTestLang(fn)
    local lang = OneWoW_GUI._uiTestLang
    if not lang then
        return fn()
    end
    return OneWoW.Locale:WithPreview(lang, fn)
end

local function RunEntry(entry)
    local fn = entry.open or entry.run
    if not fn then return end
    WithTestLang(function()
        if ShouldPreview(entry) then
            OneWoW_GUI:Preview(fn)
        else
            fn()
        end
    end)
end

local function BuildRow(parent, entry)
    local row = CreateFrame("Frame", nil, parent)
    local idText = OneWoW_GUI:CreateFS(row, 12)
    idText:SetPoint("LEFT", row, "LEFT", 0, 0)
    idText:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(idText, "text", "TEXT_MUTED")
    local idW = IdWidth(idText, entry.id)
    local gap = OneWoW_GUI:GetSpacing("XS")
    local widget
    local left = idW + gap
    local gallery = (entry.category == "buttons" or entry.category == "controls") and entry.show
    if gallery then
        local caption = OneWoW_GUI:CreateFS(row, 12)
        caption:SetJustifyH("LEFT")
        OneWoW_GUI:BindThemeColor(caption, "text", "TEXT_PRIMARY")
        local captionW = IdWidth(caption, ViewCaption(entry.category) .. ":")
        caption:SetPoint("LEFT", row, "LEFT", left, 0)
        left = left + captionW + gap
        widget = WithTestLang(function()
            local prev = OneWoW_GUI._suppressUITest
            OneWoW_GUI._suppressUITest = true
            local ok, result = pcall(entry.show, row)
            OneWoW_GUI._suppressUITest = prev
            if not ok then error(result, 2) end
            return result
        end)
        LookOnly(widget, {})
    else
        widget = WithTestLang(function()
            local text = entry.label and entry.label() or entry.id
            local prev = OneWoW_GUI._suppressUITest
            OneWoW_GUI._suppressUITest = true
            local button = OneWoW_GUI:CreateFitTextButton(row, {
                text = text,
                height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT,
                onClick = function()
                    RunEntry(entry)
                end,
            })
            OneWoW_GUI._suppressUITest = prev
            return button
        end)
    end
    widget:ClearAllPoints()
    widget:SetPoint("LEFT", row, "LEFT", left, 0)
    local widgetH = widget:GetHeight() or 0
    if widgetH < 1 then widgetH = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT end
    local textH = idText:GetStringHeight() or 14
    row:SetHeight(max(widgetH, textH))
    return row
end

local function SyncDrop(drop, text, value)
    drop._text:SetText(text or "")
    drop._activeValue = value
end

local function Fill(content, addonKey, file, category)
    if content._rows then
        for _, row in ipairs(content._rows) do
            Retire(row)
        end
    end
    local rows = {}
    content._rows = rows
    local gap = OneWoW_GUI:SettingsPageGap()
    rows[#rows + 1] = Hint(content, HubL()["UITEST_HINT"])
    if addonKey and file and category then
        local items = EntriesFor(addonKey, file, category)
        for i = 1, #items do
            rows[#rows + 1] = BuildRow(content, items[i])
        end
    end
    OneWoW_GUI:StackVertically(content, rows, {
        gap = gap,
        topPadding = gap,
        sidePadding = gap,
    })
end

--- Addon, file, and category dropdowns, parented to `parent`.
--- DevTool's UI Test tab hosts this directly. No second window.
---@param parent Frame
---@return Frame browser
function OneWoW_GUI:CreateUITestBrowser(parent)
    local pad = self:GetSpacing("SM")
    local xs = self:GetSpacing("XS")
    local dropH = 26

    local browser = self:CreateLayoutFrame(parent)
    browser:SetAllPoints(parent)

    local dropRow = CreateFrame("Frame", nil, browser)
    dropRow:SetPoint("TOPLEFT", browser, "TOPLEFT", pad, -pad)
    dropRow:SetPoint("TOPRIGHT", browser, "TOPRIGHT", -pad, -pad)
    dropRow:SetHeight(dropH)

    local addonDrop = self:CreateDropdown(dropRow, { height = dropH })
    local fileDrop = self:CreateDropdown(dropRow, { height = dropH })
    local catDrop = self:CreateDropdown(dropRow, { height = dropH })

    local function LayoutDrops()
        local width = dropRow:GetWidth() or 0
        if width < 10 then return end
        local dw = (width - xs * 2) / 3
        addonDrop:ClearAllPoints()
        fileDrop:ClearAllPoints()
        catDrop:ClearAllPoints()
        addonDrop:SetPoint("LEFT", dropRow, "LEFT", 0, 0)
        addonDrop:SetSize(dw, dropH)
        fileDrop:SetPoint("LEFT", addonDrop, "RIGHT", xs, 0)
        fileDrop:SetSize(dw, dropH)
        catDrop:SetPoint("LEFT", fileDrop, "RIGHT", xs, 0)
        catDrop:SetSize(dw, dropH)
    end
    dropRow:SetScript("OnSizeChanged", LayoutDrops)

    local langRow = CreateFrame("Frame", nil, browser)
    langRow:SetPoint("BOTTOMLEFT", browser, "BOTTOMLEFT", pad, pad)
    langRow:SetPoint("BOTTOMRIGHT", browser, "BOTTOMRIGHT", -pad, pad)
    langRow:SetHeight(dropH)

    local langCaption = self:CreateFS(langRow, 12)
    langCaption:SetPoint("LEFT", langRow, "LEFT", 0, 0)
    langCaption:SetJustifyH("LEFT")
    self:BindThemeColor(langCaption, "text", "TEXT_SECONDARY")

    local langDrop = self:CreateDropdown(langRow, { height = dropH })

    local function LayoutLang()
        local caption = HubL()["UITEST_PREVIEW_LANG"]
        local captionW = IdWidth(langCaption, caption)
        langCaption:SetPoint("LEFT", langRow, "LEFT", 0, 0)
        langDrop:ClearAllPoints()
        langDrop:SetPoint("LEFT", langRow, "LEFT", captionW + xs, 0)
        langDrop:SetPoint("RIGHT", langRow, "RIGHT", 0, 0)
        langDrop:SetHeight(dropH)
    end
    langRow:SetScript("OnSizeChanged", LayoutLang)

    local scroll, content = self:CreateScrollFrame(browser)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", dropRow, "BOTTOMLEFT", 0, -xs)
    scroll:SetPoint("BOTTOMRIGHT", langRow, "TOPRIGHT", 0, xs)

    local function Resolve()
        local addons = AddonRows()
        if #addons == 0 then
            browser._addon = nil
            browser._file = nil
            browser._category = nil
            return
        end
        local addon = browser._addon
        local found = false
        for i = 1, #addons do
            if addons[i].key == addon then found = true end
        end
        if not found then addon = addons[1].key end
        browser._addon = addon

        local files = FilesFor(addon)
        local file = browser._file
        found = false
        for i = 1, #files do
            if files[i] == file then found = true end
        end
        if not found then file = files[1] end
        browser._file = file

        local cats = CategoriesFor(addon, file)
        local category = browser._category
        found = false
        for i = 1, #cats do
            if cats[i] == category then found = true end
        end
        if not found then category = cats[1] end
        browser._category = category
    end

    local function LangByCode(code)
        local list = OneWoW.Locale.SUPPORTED
        for i = 1, #list do
            if list[i].code == code then return list[i] end
        end
    end

    local function TestLangCode()
        return OneWoW_GUI._uiTestLang or OneWoW.Locale:GetLanguage()
    end

    local function PaintLang()
        LayoutLang()
        local code = TestLangCode()
        local entry = LangByCode(code)
        SyncDrop(langDrop, entry and entry.native or code, code)
        local face = entry and entry.font
        if not face and entry and entry.script then
            face = self:GetFallbackFace(entry.script)
        end
        if face then
            self:SafeSetFont(langDrop._text, face, 10)
        else
            self:SafeSetFont(langDrop._text, self:GetFont(), 10)
        end
    end

    local function AddonText()
        local addons = AddonRows()
        for i = 1, #addons do
            if addons[i].key == browser._addon then
                local row = addons[i]
                return row.label and row.label() or row.key
            end
        end
        return ""
    end

    function browser:Refresh()
        if self._refreshing then return end
        self._refreshing = true
        Resolve()
        LayoutDrops()
        SyncDrop(addonDrop, AddonText(), self._addon)
        SyncDrop(fileDrop, self._file or "", self._file)
        SyncDrop(catDrop, self._category and CategoryLabel(self._category) or "", self._category)
        PaintLang()
        Fill(content, self._addon, self._file, self._category)
        self._refreshing = false
    end

    function browser:Reflow()
        self:Refresh()
    end

    self:AttachFilterMenu(addonDrop, {
        searchable = true,
        menuHeight = 280,
        menuWidth = 260,
        getActiveValue = function() return browser._addon end,
        buildItems = function()
            local items = {}
            local addons = AddonRows()
            for i = 1, #addons do
                local row = addons[i]
                items[#items + 1] = {
                    text = row.label and row.label() or row.key,
                    value = row.key,
                }
            end
            return items
        end,
        onSelect = function(value)
            browser._addon = value
            browser._file = nil
            browser._category = nil
            browser:Refresh()
        end,
    })
    self:AttachFilterMenu(fileDrop, {
        searchable = true,
        menuHeight = 320,
        menuWidth = 360,
        getActiveValue = function() return browser._file end,
        buildItems = function()
            local items = {}
            local files = FilesFor(browser._addon)
            for i = 1, #files do
                items[#items + 1] = { text = files[i], value = files[i] }
            end
            return items
        end,
        onSelect = function(value)
            browser._file = value
            browser._category = nil
            browser:Refresh()
        end,
    })
    self:AttachFilterMenu(catDrop, {
        searchable = false,
        menuHeight = 220,
        menuWidth = 220,
        getActiveValue = function() return browser._category end,
        buildItems = function()
            local items = {}
            local cats = CategoriesFor(browser._addon, browser._file)
            for i = 1, #cats do
                items[#items + 1] = {
                    text = CategoryLabel(cats[i]),
                    value = cats[i],
                }
            end
            return items
        end,
        onSelect = function(value)
            browser._category = value
            browser:Refresh()
        end,
    })
    self:AttachFilterMenu(langDrop, {
        searchable = false,
        menuHeight = 280,
        menuWidth = 220,
        getActiveValue = TestLangCode,
        buildItems = function()
            local items = {}
            local list = OneWoW.Locale.SUPPORTED
            for i = 1, #list do
                local lang = list[i]
                local face = lang.font
                if not face and lang.script then
                    face = OneWoW_GUI:GetFallbackFace(lang.script)
                end
                items[#items + 1] = {
                    text = lang.native,
                    value = lang.code,
                    fontPath = face,
                }
            end
            return items
        end,
        onSelect = function(value)
            if value == OneWoW.Locale:GetLanguage() then
                OneWoW_GUI._uiTestLang = nil
            else
                OneWoW_GUI._uiTestLang = value
            end
            browser:Refresh()
        end,
    })

    self._uiTestBrowser = browser

    browser:HookScript("OnShow", function(self)
        local names = {
            "OneWoW_AltTracker",
            "OneWoW_AltTracker_Accounting",
            "OneWoW_AltTracker_Auctions",
            "OneWoW_AltTracker_Character",
            "OneWoW_AltTracker_Collections",
            "OneWoW_AltTracker_Endgame",
            "OneWoW_AltTracker_Professions",
            "OneWoW_AltTracker_Storage",
            "OneWoW_QoL",
            "OneWoW_Bags",
            "OneWoW_Mail",
            "OneWoW_ShoppingList",
            "OneWoW_DirectDeposit",
            "OneWoW_Notes",
            "OneWoW_Catalog",
            "OneWoW_CatDB_BattleforAzeroth",
            "OneWoW_CatDB_BurningCrusade",
            "OneWoW_CatDB_Cataclysm",
            "OneWoW_CatDB_Classic",
            "OneWoW_CatDB_Dragonflight",
            "OneWoW_CatDB_Legion",
            "OneWoW_CatDB_Midnight",
            "OneWoW_CatDB_MistsofPandaria",
            "OneWoW_CatDB_Other",
            "OneWoW_CatDB_Shadowlands",
            "OneWoW_CatDB_TheWarWithin",
            "OneWoW_CatDB_TradeSkillDB",
            "OneWoW_CatDB_WarlordsofDraenor",
            "OneWoW_CatDB_WrathoftheLichKing",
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
