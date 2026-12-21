-- ============================================================================
-- Search settings helper
-- ============================================================================
-- One declared row registers a player-facing setting for hub search.
-- Boolean settings use kind "toggle" (search still paints the On/Off check).
-- Sliders and dropdowns keep their own kinds. Locale keys stay on the row.
-- ============================================================================

local _, ns = ...

local Search = ns.Search
local ipairs = ipairs

local HINT = {
    toggle = "SEARCH_HINT_CHECK",
    check = "SEARCH_HINT_CHECK",
    slider = "SEARCH_HINT_SLIDER",
    dropdown = "SEARCH_HINT_DROPDOWN",
}

local function ControlKind(kind)
    if kind == "toggle" or kind == "check" or kind == nil then
        return "check"
    end
    return kind
end

--- Register one settings row. `kind` is toggle, slider, or dropdown.
---@param spec table
function Search:RegisterSetting(spec)
    local kind = spec.kind or "toggle"
    local control = spec.control
    if not control and spec.get then
        control = {
            kind = ControlKind(kind),
            get = spec.get,
            set = spec.set,
            min = spec.min,
            max = spec.max,
            step = spec.step,
            fmt = spec.fmt,
            options = spec.options,
            label = spec.valueLabel,
        }
    elseif control and control.kind == "toggle" then
        control.kind = "check"
    end
    Search:Register({
        id = spec.id,
        title = spec.title,
        description = spec.description,
        scope = spec.scope,
        tags = spec.tags,
        addonKey = spec.addonKey,
        path = spec.path,
        nav = spec.nav,
        hintKey = spec.hintKey or HINT[kind] or HINT.toggle,
        control = control,
    })
end

--- Register a list of settings rows.
---@param rows table
function Search:RegisterSettings(rows)
    for i = 1, #rows do
        self:RegisterSetting(rows[i])
    end
end
