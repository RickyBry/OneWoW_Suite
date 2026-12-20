-- ============================================================================
-- Icon designer paint and account slots
-- ============================================================================
-- Lists keep a stored design, including a preset link. Paint resolves that
-- link, then reuses one canvas on the host.

local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants
local DB = OneWoW_GUI.DB
local Designer = ns.IconDesigner

local probe
local resolved = setmetatable({}, { __mode = "v" })
local crests = {}
local listeners = setmetatable({}, { __mode = "k" })
local linked = setmetatable({}, { __mode = "k" })

for key, path in pairs(C.ICON_TEXTURES) do
    crests["media:" .. path:sub(#C.MEDIA_BASE + 1):lower()] = key
end

local function Probe()
    if not probe then
        probe = UIParent:CreateTexture()
        probe:Hide()
    end
    return probe
end

--- Resolve one artwork key to an atlas or texture the canvas can paint.
---@param layer string
---@param key string
---@return table|nil
function Designer.ResolveArtwork(layer, key)
    if not key or key == "none" then return nil end
    if resolved[key] then return resolved[key] end
    if Designer.ArtworkKey(key) ~= key then return nil end
    local kind, path = key:match("^(%a+):(.+)$")
    local entry
    if kind == "atlas" then
        if not C_Texture.GetAtlasInfo(path) then return nil end
        entry = { atlas = path }
    else
        local texture = path
        if kind == "id" then
            texture = tonumber(path)
        elseif kind == "file" then
            texture = C.MEDIA_BASE .. "Picker\\" .. path
        elseif kind == "media" then
            texture = C.MEDIA_BASE .. path
        end
        local art = Probe()
        if not art:SetTexture(texture) then return nil end
        art:SetTexture(nil)
        if kind == "file" then
            OneWoW_GUI.MediaFiles["picker\\" .. path] = true
        elseif kind == "media" and path:find("^customoverlays\\") then
            OneWoW_GUI.MediaFiles[path] = true
        end
        entry = { texture = texture }
    end
    resolved[key] = entry
    return entry
end

--- Crest key for a media artwork path, or nil when the art is not a crest.
---@param key string|nil
---@return string|nil
function Designer.CrestKey(key)
    return key and crests[key] or nil
end

--- Blizzard file ID for a design that macros and bank tabs can store.
---@param design table|nil
---@return number|nil
function Designer.FileID(design)
    local key = design and design.icon
    if not key or Designer.ArtworkKey(key) ~= key then return nil end
    local id = tonumber(key:match("^id:(%d+)$"))
    local path = key:match("^texture:(interface\\icons\\.+)$")
    if path then id = GetFileIDFromPath(path) end
    if id and id > 0 then return id end
    return nil
end

local function Snapshot(design, presetId)
    local snap = Designer.Normalize(design)
    snap.presetId = presetId
    return snap
end

--- Live look for a stored design. A missing preset keeps the last snapshot.
---@param design table|nil
---@return table|nil
function OneWoW_GUI:ResolveIconDesign(design)
    if type(design) ~= "table" then return nil end
    if design.presetId then
        local store = Designer.Store()
        local name = store.presetNames[design.presetId]
        local live = store.presets[name] or store.retired[design.presetId]
        if live then return Designer.Normalize(live) end
    end
    if design.background or design.icon or design.frame or design.style then
        return Designer.Normalize(design)
    end
    return nil
end

--- Recompute feature-owned placement or decorations when saved artwork changes.
---@param owner table
---@param callback fun(owner: table)
function OneWoW_GUI:RegisterIconDesignCallback(owner, callback)
    listeners[owner] = callback
end

function Designer.Notify(presetId)
    if presetId then
        for canvas, state in pairs(linked) do
            if state.design.presetId == presetId then
                canvas:Apply(OneWoW_GUI:ResolveIconDesign(state.design), Designer.ResolveArtwork, state.context, state.animate)
            end
        end
    end
    for owner, callback in pairs(listeners) do callback(owner) end
end

--- Paint a stored design on a host. Nil design hides the canvas and returns nil.
---@param host Frame
---@param design table|nil
---@param size number
---@param context table|nil
---@param animate boolean|nil
---@return Frame|nil
function OneWoW_GUI:ApplyIconDesign(host, design, size, context, animate)
    local canvas = host._onewowIconDesign
    local resolvedDesign = design and self:ResolveIconDesign(design)
    if resolvedDesign then
        for layer, style in pairs(resolvedDesign.style) do
            local key = resolvedDesign[layer]
            if style.visible and key ~= "none" and not Designer.ResolveArtwork(layer, key) then
                resolvedDesign = nil
                break
            end
        end
    end
    if not resolvedDesign then
        if canvas then
            linked[canvas] = nil
            canvas:Stop()
            canvas:Hide()
        end
        return nil
    end
    if not canvas then
        canvas = self:CreateIconDesign(host, size)
        canvas:SetPoint("CENTER")
        host._onewowIconDesign = canvas
    elseif canvas:GetWidth() ~= size then
        canvas:SetSize(size, size)
    end
    linked[canvas] = design.presetId and { design = design, context = context, animate = animate } or nil
    canvas:SetFrameLevel(host:GetFrameLevel() + 5)
    canvas:Apply(resolvedDesign, Designer.ResolveArtwork, context, animate)
    canvas:Show()
    return canvas
end

local function Slots()
    return DB:Read(ns.db, "global", "iconSlots")
end

--- Account-wide design for a stable slot key.
---@param slot string
---@return table|nil
function OneWoW_GUI:GetIconSlot(slot)
    return Slots()[slot]
end

--- Store or clear an account-wide slot. Linked presets stay linked.
---@param slot string
---@param design table|nil
function OneWoW_GUI:SetIconSlot(slot, design)
    Slots()[slot] = design and Snapshot(design, design.presetId) or nil
    Designer.Notify()
end

--- Open the designer for an account-wide slot.
---@param slot string
---@param options {allowClear?: boolean, defaultNoIcon?: boolean, context?: table, scene?: string, special?: table, onAccept?: fun(design: table|nil)}|nil
---@return Frame
function OneWoW_GUI:ShowIconSlotPicker(slot, options)
    options = options or {}
    return self:ShowIconPickerDialog({
        current = self:GetIconSlot(slot),
        allowClear = options.allowClear,
        defaultNoIcon = options.defaultNoIcon,
        context = options.context,
        scene = options.scene,
        special = options.special,
        onAccept = function(design)
            self:SetIconSlot(slot, design)
            if options.onAccept then options.onAccept(design) end
        end,
    })
end

Designer.SnapshotLink = Snapshot
