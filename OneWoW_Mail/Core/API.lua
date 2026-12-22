local _, ns = ...

OneWoW_Mail_API = {}

function OneWoW_Mail_API.Toggle()
    if ns.Shell and ns.Shell.Toggle then
        ns.Shell:Toggle()
    end
end

function OneWoW_Mail_API.Show()
    if ns.Shell and ns.Shell.Show then
        ns.Shell:Show()
    end
end

function OneWoW_Mail_API.Hide()
    if ns.Shell and ns.Shell.Hide then
        ns.Shell:Hide()
    end
end

--- Open a Quick Shipment draft without opening the mailbox or sending items.
---@param itemID number
---@param quantity number|nil
---@param parent Frame|nil
---@return boolean opened
function OneWoW_Mail_API.OpenQuickShipment(itemID, quantity, parent)
    return ns.QuickShipment:Open(itemID, quantity, parent)
end

--- Mount the Mail shipment browser with an independent selection and editor.
---@param parent Frame
---@return Frame panel
function OneWoW_Mail_API.CreateShipmentsPanel(parent)
    return ns.ShipmentsUI:CreatePanel(parent)
end

--- Preview what a shipment would send (dry-run).
---@param filter string|{ shipmentId?: string, mode?: string }|nil id selects one shipment; mode selects all with that auto-run mode; nil selects nothing
---@return table|nil result { plans, jobs, errors }
function OneWoW_Mail_API.PreviewShipment(filter)
    if ns.ShipmentEvaluator then
        return ns.ShipmentEvaluator:Preview(filter)
    end
    return nil
end
--- Show Mail on a specific tab ("inbox", "compose", "shipments").
---@param tabId string
function OneWoW_Mail_API.ShowTab(tabId)
    if ns.Shell and ns.Shell.Show then
        ns.Shell:Show()
        if ns.Shell.SelectTab and tabId then
            ns.Shell:SelectTab(tabId)
        end
    end
end
