local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

--- Optional search and category data for the shared Icon Designer.
---@return OneWoWIconCatalog|nil catalog
function OneWoW_QoL_API.GetIconCatalog()
    if M.active and M.Catalog.GetNumIcons() > 0 then
        return M.Catalog
    end
    return nil
end
