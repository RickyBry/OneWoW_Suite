-- ============================================================================
-- Icon designer
-- ============================================================================
-- Local drafts and old picker selections get defaults. Shared designs must
-- supply every field in range. Neither path retains the source tables.

local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local DB = OneWoW_GUI.DB

ns.IconDesigner = {}
local Designer = ns.IconDesigner

local layers = { "background", "icon", "frame" }
local defaults = {
    background = "atlas:bags-glow-blue",
    icon = "atlas:VignetteEvent-SuperTracked",
    frame = "atlas:Azerite-Trait-RingGlow",
}
local formats = { blp = true, png = true, tga = true }

-- Old picker keys used folders that moved. Rewrite them onto the shipped files.
local function RemapMediaPath(path)
    local files = OneWoW_GUI.MediaFiles
    if files[path] then
        return path
    end
    -- Media-root icon-*.png names now live in Icons/GoldRound.
    local gold = path:match("^(icon%-[%w%-]+%.png)$")
    if gold then
        path = "icons\\goldround\\" .. gold
        if files[path] then
            return path
        end
    end
    -- The icon library used to sit under Icons/pngs.
    path = path:gsub("^icons\\pngs\\", "icons\\")
    local png2 = path:match("^icons\\symbols\\png2\\(.+)$")
    if png2 then
        local chrome = "icons\\_1wused\\" .. png2
        if files[chrome] then
            return chrome
        end
        path = "icons\\_1wused\\others\\" .. png2
    else
        path = path:gsub("^icons\\symbols\\", "icons\\_1wused\\")
        path = path:gsub("^icons\\others\\", "icons\\_1wused\\others\\")
        path = path:gsub("^icons\\faction\\", "icons\\_1wused\\faction\\")
        path = path:gsub("^icons\\gold\\", "icons\\goldround\\")
        local letter, style = path:match("^icons\\letters\\alpha%-([a-z])%-(%a+)%.png$")
        if letter then
            path = "icons\\letters\\letter-" .. letter .. "-silver-" .. style .. ".png"
        else
            local digit = path:match("^icons\\letters\\num_(%d)%.png$")
            if digit then
                path = "icons\\numbers\\number-" .. digit .. "-white-digital.png"
            else
                local number, ornate = path:match("^icons\\letters\\number%-(%d)(%-ornate)%.png$")
                if number then
                    path = "icons\\numbers\\number-" .. number .. "-silver-ornate.png"
                else
                    number = path:match("^icons\\letters\\number%-(%d)%.png$")
                    if number then
                        path = "icons\\numbers\\number-" .. number .. "-silver-bold.png"
                    end
                end
            end
        end
    end
    if files[path] then
        return path
    end
    return nil
end

function Designer.ArtworkKey(key)
    if type(key) ~= "string" or #key > 256 or key:find("[;|%c]") then return nil end
    if key == "none" then return key end
    local kind, path = key:match("^(%a+):(.+)$")
    if not path or path:find("..", 1, true) then return nil end
    if kind == "atlas" then
        return path:match("^[%w_!~%.%-]+$") and key or nil
    elseif kind == "id" then
        return #path <= 10 and path:match("^[1-9]%d*$") and tonumber(path) <= 4294967295 and key or nil
    end

    -- Byte-wise lowercasing in a localized Lua runtime can corrupt UTF-8 names.
    path = path:gsub("[A-Z]", string.lower):gsub("/", "\\")
    local extension = path:match("%.([a-z]+)$")
    local custom = kind == "media" and path:match("^customoverlays\\(.+)$")
    if kind == "file" or custom then
        -- User artwork need not be in the shipped manifest. Only one filename
        -- is allowed under Picker or the original CustomOverlays directory.
        -- Older overlays could omit the texture extension.
        local extensionless = custom and not custom:find(".", 1, true)
        if (formats[extension] or extensionless)
            and (custom or path):match("^[%w_\128-\255%-][%w_\128-\255%. ()%-]*$") then
            return kind .. ":" .. path
        end
    elseif kind == "media" then
        if formats[extension] then
            path = RemapMediaPath(path)
            if path then
                return "media:" .. path
            end
        end
    elseif kind == "texture" then
        -- Addon textures must go through the registered media or picker roots.
        local folder = path:match("^interface\\([^\\]+)\\.")
        if not folder or folder == "addons" or path:find("\\\\", 1, true) then return nil end
        if extension and not formats[extension] then return nil end
        local stem = path:gsub("%.[a-z]+$", "")
        if not stem:match("^[%w_\\ %-]+$") or stem:find(" \\") or stem:find("\\ ")
            or stem:find("[\\ ]$") then return nil end
        return "texture:" .. path
    end
    return nil
end

-- V1: semicolon-separated version, then one key and these ordered fields
-- per layer. Each row is { key, default, min, max } or { key, default, set }.
-- Numeric keys address the three components of style.tint.
local version = "1WID:1"
local placement = {
    { "mapSize", 22, 12, 96 },
    { "minimapSize", 16, 10, 96 },
    { "position", "TOPRIGHT", {
        TOPLEFT = true, TOP = true, TOPRIGHT = true,
        LEFT = true, CENTER = true, RIGHT = true,
        BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
        ["Outer-Top-Left"] = true, ["Outer-Top-Middle"] = true, ["Outer-Top-Right"] = true,
        ["Outer-Bottom-Left"] = true, ["Outer-Bottom-Middle"] = true, ["Outer-Bottom-Right"] = true,
    } },
}
local fields = {
    { "visible", true },
    { "scale", 1, 0.25, 2 },
    { "alpha", 1, 0.1, 1 },
    { "x", 0, -50, 50 },
    { "y", 0, -50, 50 },
    { "angle", 0, -180, 180 },
    { "flipX", false },
    { "flipY", false },
    { "shape", "original", { original = true, circle = true, square = true } },
    { "blend", "BLEND", { BLEND = true, ADD = true } },
    { "color", "original", {
        original = true, custom = true, theme = true, theme2 = true, class = true,
        quality = true, faction = true, note = true, rarity = true,
    } },
    { 1, 1, 0, 1 },
    { 2, 1, 0, 1 },
    { 3, 1, 0, 1 },
    { "effect", "none", {
        none = true, spinning = true, zooming = true, both = true, pulse = true,
        fade = true, flash = true, bounce = true, shake = true, float = true,
        breathe = true, orbit = true, sparkle = true, shimmer = true,
    } },
    { "speed", 1, 0.25, 3 },
    { "intensity", 0.5, 0, 1 },
    { "reverse", false },
    { "delay", 0, 0, 5 },
    { "thickness", 1, 0.5, 2 },
}

local function NormalizeValue(field, value)
    local default = field[2]
    if type(value) ~= type(default) then return default end
    if type(value) == "number" then
        if value ~= value then return default end
        return math.max(field[3], math.min(field[4], value))
    elseif type(value) == "string" and not field[3][value] then
        return default
    end
    return value
end

local function AsTable(value)
    return type(value) == "table" and value or {}
end

--- Return an independent editable design, including for a key-only selection.
---@param input table|nil
---@return table design
function Designer.Normalize(input)
    input = AsTable(input)
    local styles = AsTable(input.style)
    local design = { style = {} }
    for _, field in ipairs(placement) do
        design[field[1]] = NormalizeValue(field, input[field[1]])
    end
    for _, layer in ipairs(layers) do
        local artwork = Designer.ArtworkKey(input[layer])
        design[layer] = artwork or defaults[layer]
        local source = AsTable(styles[layer])
        local tint = AsTable(source.tint)
        local style = { tint = {} }
        for _, field in ipairs(fields) do
            local key = field[1]
            if type(key) == "number" then
                style.tint[key] = NormalizeValue(field, tint[key])
            else
                style[key] = NormalizeValue(field, source[key])
            end
        end
        -- Keep supplied artwork visible in key-only presets and legacy looks.
        -- A fresh design keeps the starter frame and glow ready but switched off.
        if layer ~= "icon" and source.visible == nil then
            style.visible = artwork ~= nil and artwork ~= "none"
        end
        design.style[layer] = style
    end
    return design
end

local function Encode(value)
    if type(value) == "boolean" then return value and "1" or "0" end
    if type(value) == "number" then return string.format("%.17g", value) end
    return value
end

--- Serialize the design alone, never the library or its user-supplied names.
---@param design table
---@return string text
function Designer.Export(design)
    design = Designer.Normalize(design)
    local parts = { version }
    for _, field in ipairs(placement) do
        tinsert(parts, Encode(design[field[1]]))
    end
    for _, layer in ipairs(layers) do
        tinsert(parts, design[layer])
        local style = design.style[layer]
        for _, field in ipairs(fields) do
            local key = field[1]
            local source = type(key) == "number" and style.tint or style
            tinsert(parts, Encode(source[key]))
        end
    end
    return table.concat(parts, ";")
end

local function Decode(field, token)
    if not token or #token > 32 then return nil end
    local kind = type(field[2])
    if kind == "boolean" then
        if token == "0" then return false end
        if token == "1" then return true end
    elseif kind == "number" then
        local mantissa = token:gsub("e[+-]?%d+$", "")
        if not mantissa:match("^%-?%d+$") and not mantissa:match("^%-?%d+%.%d+$") then return nil end
        local value = tonumber(token)
        if value and value >= field[3] and value <= field[4] then return value end
    elseif field[3][token] then
        return token
    end
    return nil
end

--- Reject incomplete, extra, or invalid fields without changing saved state.
---@param text string
---@return table|nil design
function Designer.Import(text)
    if type(text) ~= "string" or #text > 2048 then return nil end
    local nextToken = (text .. ";"):gmatch("([^;]*);")
    if nextToken() ~= version then return nil end
    local design = { style = {} }
    for _, field in ipairs(placement) do
        local value = Decode(field, nextToken())
        if value == nil then return nil end
        design[field[1]] = value
    end
    for _, layer in ipairs(layers) do
        local key = Designer.ArtworkKey(nextToken())
        if not key then return nil end
        design[layer] = key
        local style = { tint = {} }
        for _, field in ipairs(fields) do
            local value = Decode(field, nextToken())
            if value == nil then return nil end
            local target = type(field[1]) == "number" and style.tint or style
            target[field[1]] = value
        end
        design.style[layer] = style
    end
    if nextToken() ~= nil then return nil end
    return design
end

--- Live account-wide library. Normalize a saved look before editing it.
---@return {presets: table<string, table>, presetNames: table<number, string>, nextPresetId: number, retired: table<number, table>, customFiles: table<string, boolean>, recent: string[], paused: boolean, last?: table}
function Designer.Store()
    return DB:Read(ns.db, "global", "iconDesigner")
end

-- Allocate identity only when a preset is linked. Display names can be reused
-- without reconnecting old icons, including ones in unloaded addons.
function Designer.PresetId(name, create)
    local store = Designer.Store()
    if not store.presets[name] then return nil end
    for id, saved in pairs(store.presetNames) do
        if saved == name then return id end
    end
    if create then
        local id = store.nextPresetId
        store.nextPresetId = id + 1
        store.presetNames[id] = name
        return id
    end
end

local function Preset(label, background, icon, frame, style)
    return {
        label = label,
        design = Designer.Normalize({ background = background, icon = icon, frame = frame, style = style }),
    }
end

Designer.Presets = {
    Preset("PICKER_PRESET_GOLD", "atlas:bags-glow-orange", "atlas:Bonus-Objective-Star",
        "atlas:Artifacts-PerkRing-GoldMedal", { background = { effect = "shimmer" } }),
    Preset("PICKER_PRESET_RARE", "atlas:bags-glow-blue", "atlas:Rare-Elite-Star",
        "atlas:PowerSwirlAnimation-BlueRing", { frame = { effect = "spinning", speed = 0.5 } }),
    Preset("PICKER_PRESET_DANGER", "atlas:bags-glow-white", "texture:interface\\targetingframe\\ui-targetingframe-skull",
        "atlas:Artifacts-PerkRing-Small", {
            background = { color = "custom", tint = { 1, 0.08, 0.04 }, effect = "pulse" },
            frame = { color = "custom", tint = { 1, 0.25, 0.15 } },
        }),
    Preset("PICKER_PRESET_QUEST", "atlas:UI-QuestPoiImportant-OuterGlow", "atlas:Quest-Campaign-Available",
        "none", { icon = { effect = "bounce", intensity = 0.25, delay = 2 } }),
    Preset("PICKER_PRESET_TREASURE", "atlas:ArtifactsFX-StarBurst", "atlas:greatvault-dragonflight-32x32",
        "atlas:Artifacts-PerkRing-GoldMedal", { background = { effect = "sparkle", blend = "ADD" } }),
    Preset("PICKER_PRESET_NOTE", "media:ui\\tga\\ui-round-soft.tga", "media:icons\\goldround\\icon-alert.png",
        "atlas:Azerite-Trait-RingGlow", { background = { color = "note" } }),
    Preset("PICKER_PRESET_COLLECT", "atlas:bags-glow-purple", "atlas:transmog-icon-warning",
        "atlas:auctionhouse-itemicon-border-purple", { icon = { effect = "breathe" } }),
    Preset("PICKER_PRESET_UPGRADE", "atlas:bags-glow-green", "atlas:poi-door-arrow-up",
        "atlas:auctionhouse-itemicon-border-green", { icon = { effect = "float", intensity = 0.3 } }),
}
