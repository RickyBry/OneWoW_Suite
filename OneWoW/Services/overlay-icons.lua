local _, ns = ...
ns.OverlayIcons = {}
local OverlayIcons = ns.OverlayIcons

--- Decode a saved pin or overlay without rewriting the player's original settings.
---@param name string|nil
---@param kind string|nil
---@return string
function OverlayIcons:ArtworkKey(name, kind)
    if not name or name == "" or name == "BLANK" then return "none" end
    if kind == "file" then
        return ns.IconDesigner.ArtworkKey("media:customoverlays\\" .. strtrim(name)) or "none"
    elseif kind ~= "atlas" and name:match("^icon%-") then
        if name == "icon-trash" then return "media:icons\\pngs\\_1wused\\trash.png" end
        return ns.IconDesigner.ArtworkKey("media:" .. name .. ".png") or "none"
    end
    return "atlas:" .. name
end

---@param texture Texture
---@param name string|nil
---@param kind string|nil
---@return boolean
function OverlayIcons:ApplyToTexture(texture, name, kind)
    local art = ns.IconDesigner.ResolveArtwork("icon", self:ArtworkKey(name, kind))
    if not art then
        texture:SetTexture(nil)
        texture:SetAlpha(0)
        return false
    end
    texture:SetAlpha(1)
    if art.atlas then
        texture:SetAtlas(art.atlas, false, nil, true)
    else
        texture:SetTexture(art.texture)
        texture:SetTexCoord(0, 1, 0, 1)
    end
    return true
end

--- Apply an icon spec to a texture. Returns false when the spec renders
--- nothing (BLANK or unresolvable), true otherwise. Always resets vertex
--- color, then applies the spec tint when present.
---@param texture Texture
---@param spec table|nil
---@return boolean visible
function OverlayIcons:ApplyIconSpec(texture, spec)
    texture:SetVertexColor(1, 1, 1)
    if not self:ApplyToTexture(texture, spec and spec.value, spec and spec.kind) then return false end
    local tint = spec.tint
    if tint then
        texture:SetVertexColor(tint[1] or 1, tint[2] or 1, tint[3] or 1)
    end
    return true
end
