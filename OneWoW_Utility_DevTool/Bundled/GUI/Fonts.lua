-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- ============================================================================
-- Font catalog, application, and font-root registry
-- ============================================================================
-- Loads after GUI/Settings.lua (needs RegisterSettingsCallback). Public API
-- stays on OneWoW_GUI (GetFont, SafeSetFont, CreateFS, RegisterFontRoot, …).
-- ============================================================================

local OneWoW_GUI = OneWoW_GUI
local Constants = OneWoW_GUI.Constants

local FONT_BASE = Constants.FONT_BASE

local FONTS = {
    { key = "default",                labelKey = "FONT_FACE_DEFAULT",             file = nil },
    { key = "actionman",              labelKey = "FONT_FACE_ACTIONMAN",           file = FONT_BASE .. "ActionMan.ttf" },
    { key = "adventure",              labelKey = "FONT_FACE_ADVENTURE",           file = FONT_BASE .. "Adventure.ttf" },
    { key = "atkinson hyperlegible",   labelKey = "FONT_FACE_ATKINSON",            file = FONT_BASE .. "AtkinsonHyperlegibleNext-Regular.otf" },
    { key = "bazooka",                labelKey = "FONT_FACE_BAZOOKA",             file = FONT_BASE .. "Bazooka.ttf" },
    { key = "blackchancery",          labelKey = "FONT_FACE_BLACKCHANCERY",       file = FONT_BASE .. "BlackChancery.ttf" },
    { key = "celestia",               labelKey = "FONT_FACE_CELESTIA",            file = FONT_BASE .. "CelestiaMediumRedux1.55.ttf" },
    { key = "continuum",              labelKey = "FONT_FACE_CONTINUUM",           file = FONT_BASE .. "ContinuumMedium.ttf" },
    { key = "dejavusans",             labelKey = "FONT_FACE_DEJAVUSANS",          file = FONT_BASE .. "DejaVuLGCSans.ttf" },
    { key = "dejavuserif",            labelKey = "FONT_FACE_DEJAVUSERIF",         file = FONT_BASE .. "DejaVuLGCSerif.ttf" },
    { key = "diabloheavy",            labelKey = "FONT_FACE_DIABLOHEAVY",         file = FONT_BASE .. "DiabloHeavy.ttf" },
    { key = "diedidie",               labelKey = "FONT_FACE_DIEDIDIE",            file = FONT_BASE .. "DieDieDie.ttf" },
    { key = "dorispp",                labelKey = "FONT_FACE_DORISPP",             file = FONT_BASE .. "DorisPP.ttf" },
    { key = "expressway",             labelKey = "FONT_FACE_EXPRESSWAY",          file = FONT_BASE .. "Expressway.ttf" },
    { key = "fitzgerald",             labelKey = "FONT_FACE_FITZGERALD",          file = FONT_BASE .. "Fitzgerald.ttf" },
    { key = "gentiumplus",            labelKey = "FONT_FACE_GENTIUMPLUS",         file = FONT_BASE .. "GentiumPlus-Regular.ttf" },
    { key = "hack",                   labelKey = "FONT_FACE_HACK",                file = FONT_BASE .. "Hack-Regular.ttf" },
    { key = "homespun",               labelKey = "FONT_FACE_HOMESPUN",            file = FONT_BASE .. "Homespun.ttf" },
    { key = "hookedup",               labelKey = "FONT_FACE_HOOKEDUP",            file = FONT_BASE .. "HookedUp.ttf" },
    { key = "lato",                   labelKey = "FONT_FACE_LATO",                file = FONT_BASE .. "Lato-Regular.ttf" },
    { key = "liberationmono",         labelKey = "FONT_FACE_LIBERATIONMONO",      file = FONT_BASE .. "LiberationMono-Regular.ttf" },
    { key = "liberationsans",         labelKey = "FONT_FACE_LIBERATIONSANS",      file = FONT_BASE .. "LiberationSans-Regular.ttf" },
    { key = "liberationserif",        labelKey = "FONT_FACE_LIBERATIONSERIF",     file = FONT_BASE .. "LiberationSerif-Regular.ttf" },
    { key = "poppinssemibold",        labelKey = "FONT_FACE_POPPINSSEMIBOLD",     file = FONT_BASE .. "Poppins-SemiBold.ttf" },
    { key = "ptsansnarrow",           labelKey = "FONT_FACE_PTSANS",              file = FONT_BASE .. "PTSansNarrow.ttf" },
    { key = "robotocondensedbold",    labelKey = "FONT_FACE_ROBOTOCONDENSED",     file = FONT_BASE .. "RobotoCondensed-Bold.ttf" },
    { key = "sfatarian",              labelKey = "FONT_FACE_SFATARIAN",           file = FONT_BASE .. "SFAtarianSystem.ttf" },
    { key = "sfcovington",            labelKey = "FONT_FACE_SFCOVINGTON",         file = FONT_BASE .. "SFCovington.ttf" },
    { key = "sfmovieposter",          labelKey = "FONT_FACE_SFMOVIEPOSTER",       file = FONT_BASE .. "SFMoviePoster-Bold.ttf" },
    { key = "sfwondercomic",          labelKey = "FONT_FACE_SFWONDERCOMIC",       file = FONT_BASE .. "SFWonderComic.ttf" },
    { key = "swfit",                  labelKey = "FONT_FACE_SWFIT",               file = FONT_BASE .. "SWFIT.ttf" },
    { key = "texgyreadventor",        labelKey = "FONT_FACE_TEXGYRE",             file = FONT_BASE .. "texgyreadventor-regular.otf" },
    { key = "texgyreadventorbold",    labelKey = "FONT_FACE_TEXGYREBOLD",         file = FONT_BASE .. "texgyreadventor-bold.otf" },
    { key = "wenquanyi",              labelKey = "FONT_FACE_WENQUANYI",           file = FONT_BASE .. "wqy-zenhei.ttf" },
    { key = "yellowjacket",           labelKey = "FONT_FACE_YELLOWJACKET",        file = FONT_BASE .. "yellow.ttf" },
}

local function PublishFont(entry)
    if not entry.labelKey then
        return entry
    end
    return {
        key = entry.key,
        label = OneWoW.Locale:GetTable("OneWoW")[entry.labelKey],
        file = entry.file,
    }
end

local FONT_LOOKUP = {}
for _, f in ipairs(FONTS) do
    FONT_LOOKUP[f.key] = f
end

local LSM_NAME_TO_KEY = {
    ["Action Man"]             = "actionman",
    ["Adventure"]              = "adventure",
    ["All Hooked Up"]          = "hookedup",
    ["Atkinson Hyperlegible"]  = "atkinsonhyperlegible",
    ["Bazooka"]                = "bazooka",
    ["Black Chancery"]         = "blackchancery",
    ["Celestia Medium Redux"]  = "celestia",
    ["Continuum Medium"]       = "continuum",
    ["DejaVu Sans"]            = "dejavusans",
    ["DejaVu Serif"]           = "dejavuserif",
    ["Diablo Heavy"]           = "diabloheavy",
    ["DieDieDie"]              = "diedidie",
    ["DorisPP"]                = "dorispp",
    ["Enigmatic"]              = "enigmatic",
    ["Expressway"]             = "expressway",
    ["Fitzgerald"]             = "fitzgerald",
    ["Gentium Plus"]           = "gentiumplus",
    ["Hack"]                   = "hack",
    ["Homespun"]               = "homespun",
    ["Lato"]                   = "lato",
    ["Liberation Mono"]        = "liberationmono",
    ["Liberation Sans"]        = "liberationsans",
    ["Liberation Serif"]       = "liberationserif",
    ["Poppins SemiBold"]       = "poppinssemibold",
    ["PT Sans Narrow"]         = "ptsansnarrow",
    ["Roboto Condensed Bold"]  = "robotocondensedbold",
    ["SF Atarian System"]      = "sfatarian",
    ["SF Covington"]           = "sfcovington",
    ["SF Movie Poster"]        = "sfmovieposter",
    ["SF Wonder Comic"]        = "sfwondercomic",
    ["SWF!T"]                  = "swfit",
    ["TeX Gyre Adventor"]      = "texgyreadventor",
    ["TeX Gyre Adventor Bold"] = "texgyreadventorbold",
    ["WenQuanYi Zen Hei"]      = "wenquanyi",
    ["Yellowjacket"]           = "yellowjacket",
}

-- Resolves an LSM-registered font name to its file path. Returns nil (not the
-- LSM default) when the name isn't registered, so callers can distinguish
-- "unknown font" from "user picked the WoW default".
local function FetchLSMFont(name)
    if not name then return nil end
    local LSM = type(LibStub) == "table" and LibStub("LibSharedMedia-3.0", true) or nil
    if not LSM then return nil end
    return LSM:Fetch("font", name, true)
end

-- Assigned after GetStockFontPath. GetFont runs later, so the forward
-- declaration is enough for the method to close over them.
local SelectedFontPath
local FontForLanguage

function OneWoW_GUI:GetFont()
    return FontForLanguage(SelectedFontPath())
end

-- Returns the unified font list:
--   * "WoW Default" pinned at the top,
--   * then every other hardcoded OneWoW-shipped font + every LSM-registered
--     font that isn't already represented by a hardcoded entry (filtered via
--     LSM_NAME_TO_KEY), all sorted alphabetically by label.
-- LSM-only fonts use the LSM name as both `key` and `label`, so the same
-- string round-trips through dropdowns and SavedVariables.
function OneWoW_GUI:GetFontList()
    local list = {}
    local rest = {}
    for _, entry in ipairs(FONTS) do
        local published = PublishFont(entry)
        if entry.key == "default" then
            tinsert(list, published)
        else
            tinsert(rest, published)
        end
    end
    local LSM = type(LibStub) == "table" and LibStub("LibSharedMedia-3.0", true) or nil
    if LSM then
        for _, name in ipairs(LSM:List("font") or {}) do
            if not LSM_NAME_TO_KEY[name] then
                local path = LSM:Fetch("font", name, true)
                if path then
                    tinsert(rest, { key = name, label = name, file = path })
                end
            end
        end
    end
    sort(rest, function(a, b) return a.label:lower() < b.label:lower() end)
    for _, entry in ipairs(rest) do
        tinsert(list, entry)
    end
    return list
end

function OneWoW_GUI:GetFontByKey(key)
    if not key or key == "default" then return nil end
    local fontData = FONT_LOOKUP[key]
    if fontData and fontData.file then return fontData.file end
    return FetchLSMFont(key)
end

-- Resolves any unified font key (hardcoded key or LSM name) into the same
-- { key, label, file } shape used by GetFontList. Returns nil for unknown
-- keys; "default" returns the WoW Default entry from FONT_LOOKUP.
function OneWoW_GUI:GetFontInfoByKey(key)
    if not key then return nil end
    local fontData = FONT_LOOKUP[key]
    if fontData then return PublishFont(fontData) end
    local path = FetchLSMFont(key)
    if path then
        return { key = key, label = key, file = path }
    end
    return nil
end

function OneWoW_GUI:GetFontSizeOffset()
    return self._settingsDB and self._settingsDB.fontSizeOffset or 0
end

-- Safely apply a font file. Guarantees the fontstring ends with SOME valid font
-- set at the requested size, so callers can safely call SetText/SetFormattedText
-- afterwards without risking a "Font not set" error.
--
-- Mainline FontString:SetFont quirks we work around here:
--  1. SetFont's boolean return value is unreliable. Some valid custom TTFs
--     render correctly yet return false/nil. We cannot simply fall back to
--     SetFontObject(GameFontNormal) on a falsy return, because SetFontObject
--     forces BOTH font face AND size back to the object's baked defaults,
--     silently discarding the caller's size.
--  2. The first SetFont call with an uncached TTF can return nil or false while
--     only loading the file into WoW's font cache; the glyphs do not stick, so
--     button and label text stays blank until some later SetFont. A second
--     immediate call then succeeds. nil is not success here: some valid files
--     also report nil once they do render, so we retry once per file and only
--     treat an explicit false after that retry as unusable.
--  3. A font file may be genuinely missing / corrupt (FONTS entry whose file
--     is not on disk). To avoid leaving the fontstring with no font (which
--     crashes SetText later), we fall back to GameFontNormal's *path* applied
--     at the caller's size - keeping the size slider functional.
local STOCK_FONT_PATH
local function GetStockFontPath()
    if not STOCK_FONT_PATH then
        STOCK_FONT_PATH = select(1, GameFontNormal:GetFont())
    end
    return STOCK_FONT_PATH
end

function OneWoW_GUI:GetStockFontPath()
    return GetStockFontPath()
end

-- The selected face is what the font picker previews. Suite text uses that
-- face only when it can draw the active language. WenQuanYi Zen Hei is the
-- shipped face that covers Hangul, both Chinese sets, Cyrillic, and Latin
-- accents. WoW Default keeps the client font when that client already ships
-- the same script (a Korean client already draws Hangul).
local SCRIPT_FONT = FONT_BASE .. "wqy-zenhei.ttf"

local CYRILLIC_FILES = {
    ["celestiamediumredux1.55.ttf"] = true,
    ["dejavulgcsans.ttf"] = true,
    ["dejavulgcserif.ttf"] = true,
    ["enigmau_2.ttf"] = true,
    ["expressway.ttf"] = true,
    ["gentiumplus-regular.ttf"] = true,
    ["hack-regular.ttf"] = true,
    ["homespun.ttf"] = true,
    ["liberationmono-regular.ttf"] = true,
    ["liberationsans-regular.ttf"] = true,
    ["liberationserif-regular.ttf"] = true,
    ["ptsansnarrow.ttf"] = true,
    ["robotocondensed-bold.ttf"] = true,
    ["swfit.ttf"] = true,
}

-- Display faces that omit Latin accents used by French, German, Spanish,
-- Portuguese, and Italian. Every other shipped file has those letters.
local NO_LATINEXT_FILES = {
    ["adventure.ttf"] = true,
    ["diedidie.ttf"] = true,
    ["sfatariansystem.ttf"] = true,
    ["sfmovieposter-bold.ttf"] = true,
    ["sfwondercomic.ttf"] = true,
}

local LATIN_CLIENT = {
    enUS = true, enGB = true,
    frFR = true, deDE = true,
    esES = true, esMX = true,
    ptBR = true, itIT = true,
}

local function FontFileName(path)
    if not path then return nil end
    local name = path:match("([^\\/]+)$")
    if name then return name:lower() end
end

local function ClientCovers(script)
    local loc = GetLocale()
    if script == "latinext" then return LATIN_CLIENT[loc] == true end
    if script == "cyrillic" then return loc == "ruRU" end
    if script == "hangul" then return loc == "koKR" end
    if script == "hans" then return loc == "zhCN" end
    if script == "hant" then return loc == "zhTW" end
    return false
end

local function FileCovers(path, script)
    local name = FontFileName(path)
    if not name then return false end
    if name == "wqy-zenhei.ttf" then return true end
    if script == "cyrillic" then return CYRILLIC_FILES[name] == true end
    if script == "latinext" then return not NO_LATINEXT_FILES[name] end
    return false
end

local function SelectionCovers(path, script)
    if not path then return ClientCovers(script) end
    return FileCovers(path, script)
end

local function FallbackFile(script)
    if script == "latinext" and ClientCovers("latinext") then
        return nil
    end
    return SCRIPT_FONT
end

local function ActiveScript()
    local locale = OneWoW.Locale
    local lang = locale._previewLang or locale:GetLanguage()
    for _, entry in ipairs(locale.SUPPORTED) do
        if entry.code == lang then
            return entry.script
        end
    end
end

function SelectedFontPath()
    local fontKey = OneWoW_GUI:GetSetting("font") or "default"
    local fontData = FONT_LOOKUP[fontKey]
    if fontData and fontData.file then
        return fontData.file
    end
    if fontKey ~= "default" then
        return FetchLSMFont(fontKey)
    end
end

function FontForLanguage(path)
    local script = ActiveScript()
    if not script or SelectionCovers(path, script) then
        return path
    end
    return FallbackFile(script)
end

--- A file that can draw `script` when the selected face cannot.
--- Nil means GetFont() already can. Used for language names in the picker,
--- which have to render even while the UI language is a different script.
---@param script string|nil "hangul" | "hans" | "hant" | "cyrillic" | "latinext"
---@return string|nil path
function OneWoW_GUI:GetFallbackFace(script)
    if not script then return nil end
    local path = SelectedFontPath()
    if SelectionCovers(path, script) then return nil end
    return FallbackFile(script) or GetStockFontPath()
end

local function TrySetFont(fontString, path, size, flags)
    local ok, success = pcall(fontString.SetFont, fontString, path, size, flags)
    return ok, success
end

-- Paths whose second SetFont was not an explicit failure. Later sets hit the
-- cache and only need one call. The fontstring that warms a path always gets
-- the second call itself, so its own text is not left blank.
local warmedFontPaths = {}

local function ApplyFontFile(fontString, path, size, flags)
    flags = flags or ""
    -- Same file and flags: SetFont keeps the previous size, so a smaller
    -- setting never replaces a larger one. A different flag forces the size,
    -- then the real flags are put back.
    local nudge = (flags == "") and "OUTLINE" or ""
    local ok = pcall(fontString.SetFont, fontString, path, size, nudge)
    if not ok then
        return false
    end
    local success
    ok, success = TrySetFont(fontString, path, size, flags)
    if not ok then
        return false
    end
    if success ~= false then
        warmedFontPaths[path] = true
    end
    return success ~= false
end

--- Live GetFont size already includes the offset once SafeSetFont has run.
--- Subtract it so the stored base stays the design size and can shrink again.
local function DesignSize(liveSize)
    local offset = OneWoW_GUI:GetFontSizeOffset() or 0
    local base = (liveSize or 12) - offset
    if base < 6 then
        return liveSize or 12
    end
    return base
end

local fontMetadata = setmetatable({}, { __mode = "k" })

function OneWoW_GUI:SetFontBaseSize(fontObject, baseSize)
    if not fontObject then return nil end
    local metadata = fontMetadata[fontObject]
    if not metadata then
        metadata = {}
        fontMetadata[fontObject] = metadata
    end
    metadata.baseSize = baseSize
    return metadata
end

function OneWoW_GUI:SetFontCap(fontObject, baseSize, maxOffset)
    local metadata = self:SetFontBaseSize(fontObject, baseSize)
    if metadata then
        metadata.maxOffset = maxOffset
    end
    return metadata
end

function OneWoW_GUI:GetFontMetadata(fontObject)
    if not fontObject then return nil end
    return fontMetadata[fontObject]
end

function OneWoW_GUI:SafeSetFont(fontString, fontPath, size, flags)
    if not fontString then return end
    local offset = self._settingsDB and self._settingsDB.fontSizeOffset or 0
    local adjustedSize = math.max(6, (size or 12) + offset)
    local f = flags or ""
    local stockPath = GetStockFontPath()

    local target = fontPath or stockPath
    if target and ApplyFontFile(fontString, target, adjustedSize, f) then
        return
    end

    -- Target font is unusable (missing file, bad args, etc.). Apply the stock
    -- font at the caller's size so the fontstring is never left without a font.
    if stockPath and stockPath ~= target and ApplyFontFile(fontString, stockPath, adjustedSize, f) then
        return
    end
    fontString:SetFontObject(GameFontNormal)
end

-- Pre-warm every shipped font, plus the active face when it is an LSM path
-- outside that list. Hide() before SetFont skips the cache load, which is why
-- the old warm-up left the first real labels blank. The string stays shown at
-- alpha 0, gets the same two-call apply as live text, then is discarded.
function OneWoW_GUI:PrewarmFonts()
    self:_HookLanguageFont()
    local f = UIParent:CreateFontString(nil, "BACKGROUND")
    f:SetAlpha(0)
    local function warm(path)
        if not path or warmedFontPaths[path] then
            return
        end
        ApplyFontFile(f, path, 12, "")
        f:SetText("A")
        -- Alpha 0 can report a face as set when nothing rasterized. Leave the
        -- path unwarmed so the first visible label still gets the second call.
        if (f:GetStringWidth() or 0) <= 0 then
            warmedFontPaths[path] = nil
        end
    end
    for _, entry in ipairs(FONTS) do
        warm(entry.file)
    end
    warm(self:GetFont())
    f:SetText("")
    OneWoW_GUI:RetireFrame(f)
end

local _measureFS

function OneWoW_GUI:MeasureStringWidth(text, fontSize)
    if not text or text == "" then
        return 0
    end
    if not _measureFS then
        _measureFS = UIParent:CreateFontString(nil, "OVERLAY")
        _measureFS:SetAlpha(0)
        _measureFS:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
    end
    self:SafeSetFont(_measureFS, self:GetFont(), fontSize or 12)
    _measureFS:SetText(text)
    return math.ceil(_measureFS:GetStringWidth() or 0)
end

--- Font string that keeps a caller-chosen face and size. Suite chrome uses CreateFS.
--- The editor gutter and a font preview pass their own face so the sample is not
--- replaced by the suite font.
function OneWoW_GUI:SetFontStringColor(fs, r, g, b, a)
    fs:SetTextColor(r or 1, g or 1, b or 1, a or 1)
end

function OneWoW_GUI:CreateFixedFS(parent, font, size, flags, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    if font and size then
        fs:SetFont(font, size, flags or "")
    end
    if color then
        fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    end
    return fs
end

function OneWoW_GUI:CreateFS(parent, size, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    self:SetFontBaseSize(fs, size or 12)
    self:SafeSetFont(fs, self:GetFont(), size or 12)
    return fs
end

--- Wash sized to the glyphs, not the hit frame. `Refit` hides it when the string has no size.
---@param fontString FontString
---@param options table|nil { parent?: Frame, padX?: number, padY?: number, justifyH?: string, rgba?: table, shown?: boolean }
---@return Texture
function OneWoW_GUI:CreateTextWash(fontString, options)
    options = options or {}
    local parent = options.parent or fontString:GetParent()
    local tex = parent:CreateTexture(nil, "BACKGROUND", nil, -1)

    function tex:Refit(opts)
        opts = opts or {}
        local shown = opts.shown
        if shown == nil then shown = true end
        if not shown then
            self:Hide()
            return
        end
        local padX = opts.padX or 4
        local padY = opts.padY or 2
        local justifyH = opts.justifyH or "CENTER"
        local rgba = opts.rgba
        local tw = fontString.GetUnboundedStringWidth and fontString:GetUnboundedStringWidth()
            or fontString:GetStringWidth()
        local th = fontString:GetStringHeight()
        if not tw or not th or tw <= 0 or th <= 0 then
            self:Hide()
            return
        end
        self:ClearAllPoints()
        if justifyH == "LEFT" then
            self:SetPoint("LEFT", fontString, "LEFT", -padX, 0)
        elseif justifyH == "RIGHT" then
            self:SetPoint("RIGHT", fontString, "RIGHT", padX, 0)
        else
            self:SetPoint("CENTER", fontString, "CENTER", 0, 0)
        end
        self:SetSize(tw + padX * 2, th + padY * 2)
        self:SetColorTexture(rgba and rgba[1] or 0, rgba and rgba[2] or 0, rgba and rgba[3] or 0, rgba and rgba[4] or 0.6)
        self:Show()
    end

    tex:Refit(options)
    return tex
end

function OneWoW_GUI:ApplyFont(fs, size)
    if not fs then return end
    local metadata = self:GetFontMetadata(fs)
    if size then
        metadata = self:SetFontBaseSize(fs, size)
    elseif not metadata and fs.GetFont then
        local _, currentSize = fs:GetFont()
        metadata = self:SetFontBaseSize(fs, DesignSize(currentSize or 13))
    end
    self:SafeSetFont(fs, self:GetFont(), (metadata and metadata.baseSize) or 13)
end

function OneWoW_GUI:ApplyFontCapped(fs, size, maxOffset)
    if not fs then return end
    self:SetFontCap(fs, size, maxOffset)
    local offset = self:GetFontSizeOffset() or 0
    local cappedSize = math.max(6, size + math.min(offset, maxOffset))
    local target = self:GetFont() or GetStockFontPath()
    if target then
        -- Same file + same flags: SetFont keeps the previous size. WoW Default
        -- has no file path, so fall through to the stock face at cappedSize
        -- instead of SetFontObject (that bakes GameFontNormal's size).
        if ApplyFontFile(fs, target, cappedSize, "OUTLINE") then
            ApplyFontFile(fs, target, cappedSize, "")
            return
        end
    end
    fs:SetFontObject(GameFontNormal)
end

function OneWoW_GUI:ApplyFontToFrame(frame)
    if not frame then return end
    local fontPath = self:GetFont()
    for _, region in ipairs({frame:GetRegions()}) do
        if region.GetFont and region.SetFont then
            local metadata = self:GetFontMetadata(region)
            if not metadata then
                local _, sz = region:GetFont()
                if sz and sz > 0 then
                    metadata = self:SetFontBaseSize(region, DesignSize(sz))
                end
            end
            if metadata and metadata.baseSize then
                -- _sampleFont keeps a preview on the face it was given.
                -- false means the client stock face. Nil follows GetFont().
                local sample = region._sampleFont
                local face = fontPath
                if sample ~= nil then
                    face = sample or nil
                end
                if metadata.maxOffset and sample == nil then
                    self:ApplyFontCapped(region, metadata.baseSize, metadata.maxOffset)
                else
                    self:SafeSetFont(region, face, metadata.baseSize)
                end
            end
        end
    end
    for _, child in ipairs({frame:GetChildren()}) do
        if child:GetObjectType() == "EditBox" and child.GetFont then
            local metadata = self:GetFontMetadata(child)
            if not metadata then
                local _, sz = child:GetFont()
                if sz and sz > 0 then
                    metadata = self:SetFontBaseSize(child, DesignSize(sz))
                end
            end
            if metadata and metadata.baseSize then
                local _, _, flags = child:GetFont()
                self:SafeSetFont(child, fontPath, metadata.baseSize, flags)
            end
        end
        if child.GetObjectType and child:GetObjectType() == "ScrollFrame" and child.GetScrollChild then
            local scrollChild = child:GetScrollChild()
            if scrollChild then
                self:ApplyFontToFrame(scrollChild)
            end
        end
        self:ApplyFontToFrame(child)
    end
end

-- ============================================================================
-- Font-root registry
-- ============================================================================
-- A font root is a frame that opts in to automatic font handling: the main
-- OneWoW window, standalone dialogs, and panels docked to Blizzard frames
-- (Auction House, merchant, etc.). Without it their text keeps the size it had
-- at creation until the next /reload. On a
-- font / font-size change the driver below re-applies fonts across the whole
-- subtree (ApplyFontToFrame) and runs an optional re-flow callback so a stack
-- that measures its text can re-space itself. CreateDialog registers every
-- dialog automatically; docked panels call RegisterFontRoot directly.
--
-- Keyed weakly so a frame that's abandoned (never a real concern for the shared
-- reused dialogs, but true for one-shot panels) drops out without leaking.
local fontRoots = setmetatable({}, { __mode = "k" })

--- Register a frame subtree for automatic font updates on font / font-size change.
--- Idempotent: re-registering the same frame just updates its relayout callback.
---@param frame Frame root frame whose subtree gets ApplyFontToFrame on font change
---@param relayout (fun())|nil optional re-flow callback run after fonts re-apply
function OneWoW_GUI:RegisterFontRoot(frame, relayout)
    if not frame then return end
    fontRoots[frame] = relayout or true
end

--- Extra re-flow after the new font size is applied. Several callbacks can
--- share one frame. Children run before their parent.
---@param frame Frame
---@param fn fun()
function OneWoW_GUI:AddFontReflow(frame, fn)
    if not frame or type(fn) ~= "function" then return end
    local list = frame._fontReflows
    if not list then
        list = {}
        frame._fontReflows = list
    end
    list[#list + 1] = fn
end

local function ReflowFontTree(frame)
    if not frame or not frame.GetChildren then return end
    local children = { frame:GetChildren() }
    for i = 1, #children do
        ReflowFontTree(children[i])
    end
    local list = frame._fontReflows
    if not list or frame._inFontReflow then return end
    frame._inFontReflow = true
    for i = 1, #list do
        local ok, err = pcall(list[i])
        if not ok then geterrorhandler()(err) end
    end
    frame._inFontReflow = false
end

--- Stop tracking a frame. Rarely needed thanks to weak keys, but available for
--- panels that are explicitly torn down.
---@param frame Frame
function OneWoW_GUI:UnregisterFontRoot(frame)
    if frame then fontRoots[frame] = nil end
end

-- Re-apply fonts (and re-flow) across every registered root. One misbehaving
-- panel's relayout must not stop the others from updating, so relayouts are
-- isolated via pcall; the error still surfaces through the normal handler.
local function RefreshFontRoots()
    -- Apply every face first, then reflow. A child root that measures its text
    -- has to see the new size even when the parent root is visited later.
    local frames, relayouts, n = {}, {}, 0
    for frame, relayout in pairs(fontRoots) do
        n = n + 1
        frames[n] = frame
        relayouts[n] = relayout
    end
    for i = 1, n do
        OneWoW_GUI:ApplyFontToFrame(frames[i])
    end
    for i = 1, n do
        ReflowFontTree(frames[i])
    end
    for i = 1, n do
        local relayout = relayouts[i]
        if type(relayout) == "function" then
            local ok, err = pcall(relayout)
            if not ok then geterrorhandler()(err) end
        end
    end
end

-- Face changes fire OnFontChanged. Size changes fire OnFontSizeChanged.
-- Both re-apply every registered root.
OneWoW_GUI:RegisterSettingsCallback("OnFontChanged", OneWoW_GUI, RefreshFontRoots)
OneWoW_GUI:RegisterSettingsCallback("OnFontSizeChanged", OneWoW_GUI, RefreshFontRoots)

-- Language is applied through Locale:SetLanguage, which runs OnApply before
-- the hub rebuilds. Refreshing here updates title bars, search, and open
-- dialogs to a face that can draw the new language. Tab content is rebuilt
-- after that and picks up GetFont on its own.
function OneWoW_GUI:_HookLanguageFont()
    if self._languageFontHooked then return end
    self._languageFontHooked = true
    OneWoW.Locale:OnApply(RefreshFontRoots)
end

function OneWoW_GUI:MigrateLSMFontName(lsmName)
    if not lsmName then return nil end
    return LSM_NAME_TO_KEY[lsmName]
end
