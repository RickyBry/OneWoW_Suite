local _, ns = ...

-- ============================================================================
-- Util
-- ============================================================================
-- Top-level suite helpers on the OneWoW namespace (alongside
-- RegisterLoadComponent / EnsureLoaded), used across load units.
-- ============================================================================

--- Version string from a load unit's TOC metadata.
---@param addonName string
---@return string|nil version "Unknown" if metadata missing; nil if the addon does not exist
function ns:GetAddonVersion(addonName)
    if not C_AddOns.DoesAddOnExist(addonName) then return nil end
    return C_AddOns.GetAddOnMetadata(addonName, "Version") or "Unknown"
end

-- Pack ids. 0 means no pack. Retail packs are 1-29 (1-12 shipped). Forever
-- packs are 30-59 (30 is Classic). Other is 99 on Retail and 98 on Forever.
-- A row's `le` is the Blizzard level used for the localized name. Ids 1-12
-- overlap that level, so GetExpansionName keeps treating 0-11 as Blizzard
-- levels. GetPackName is the pack lookup. Ids at 30 and above have no
-- Blizzard level of their own, so GetExpansionName resolves those through
-- the pack row (a tooltip passed 30 still says Classic).
ns.ExpansionPacks = {
    [1] = { game = "retail", le = 0 },
    [2] = { game = "retail", le = 1 },
    [3] = { game = "retail", le = 2 },
    [4] = { game = "retail", le = 3 },
    [5] = { game = "retail", le = 4 },
    [6] = { game = "retail", le = 5 },
    [7] = { game = "retail", le = 6 },
    [8] = { game = "retail", le = 7 },
    [9] = { game = "retail", le = 8 },
    [10] = { game = "retail", le = 9 },
    [11] = { game = "retail", le = 10 },
    [12] = { game = "retail", le = 11 },
    [30] = { game = "forever", le = 0 },
    [98] = { game = "forever", other = true },
    [99] = { game = "retail", other = true },
}

--- Blizzard's name for a level, or nil for the "Expansion N" placeholder.
---@param expansionLevel number
---@return string|nil
local function BlizzardExpansionName(expansionLevel)
    if expansionLevel >= 0 and expansionLevel <= LE_EXPANSION_LEVEL_CURRENT then
        local expansionName = GetExpansionName(expansionLevel)
        if expansionName and expansionName:find("^Expansion ") then
            return nil
        end
        return expansionName
    end
    return nil
end

--- Localized name of a Catalog pack id (1-12, 30, 98, 99, and later rows).
---@param packID number
---@return string|nil
function ns:GetPackName(packID)
    local pack = ns.ExpansionPacks[packID]
    if not pack then
        return nil
    end
    if pack.other then
        return ns.L["CAT_MOD_ERA_OTHER"]
    end
    if pack.le ~= nil then
        return BlizzardExpansionName(pack.le)
    end
    return nil
end

--- Localized expansion name. 0-11 are Blizzard levels. 30 and above are pack ids.
---@param expansionID number
---@return string|nil
function ns:GetExpansionName(expansionID)
    if type(expansionID) ~= "number" then
        return nil
    end
    if expansionID >= 30 and ns.ExpansionPacks[expansionID] then
        return ns:GetPackName(expansionID)
    end
    return BlizzardExpansionName(expansionID)
end
