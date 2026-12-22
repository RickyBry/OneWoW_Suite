local _, ns = ...

-- Public, cross-addon read surface for the Bags hub. ns stays private.
OneWoW_Bags_API = {}

--- Register a callback invoked when Bags item buttons are painted.
---@param name string unique callback id
---@param callback fun(button: table, bagID: number, slotID: number)
function OneWoW_Bags_API.RegisterItemButtonCallback(name, callback)
    ns:RegisterItemButtonCallback(name, callback)
end

--- Remove a previously registered item-button callback.
---@param name string
function OneWoW_Bags_API.UnregisterItemButtonCallback(name)
    ns:UnregisterItemButtonCallback(name)
end

--- Repaint overlays on all visible inventory item buttons.
function OneWoW_Bags_API.FireCallbacksOnAllButtons()
    ns:FireCallbacksOnAllButtons()
end

--- Repaint overlays on all visible bank item buttons (gated by bank overlay toggle).
function OneWoW_Bags_API.FireCallbacksOnBankButtons()
    ns:FireCallbacksOnBankButtons()
end

--- Repaint overlays on all visible guild bank item buttons (gated by enableGuildBankOverlays).
function OneWoW_Bags_API.FireCallbacksOnGuildBankButtons()
    ns:FireCallbacksOnGuildBankButtons()
end

--- True when Masque is loaded and enabled for OneWoW_Bags.
---@return boolean
function OneWoW_Bags_API.IsMasqueActive()
    return ns.Masque and ns.Masque:IsActive() == true
end

--- Optional profiler module for PredicateEngine integration.
---@return table|nil
function OneWoW_Bags_API.GetProfile()
    return ns.Profile
end

--- Live searchExpression for a custom search-mode category (display name).
--- Nil when missing, type-mode, pin-only, or builtin.
---@param name string|nil
---@return string|nil expression
---@return string|nil displayName
function OneWoW_Bags_API.GetCategorySearchExpression(name)
    return ns.CategoryRefs:FindSearchExpression(name)
end

--- Notify when custom category search rules may have changed.
---@param id string
---@param callback fun()
function OneWoW_Bags_API.RegisterCategoryRulesChanged(id, callback)
    ns.CategoryRefs:RegisterRulesChanged(id, callback)
end

---@param id string
function OneWoW_Bags_API.UnregisterCategoryRulesChanged(id)
    ns.CategoryRefs:UnregisterRulesChanged(id)
end

--- Open a saved inventory in Explorer mode.
---@param opts table { charKey?, container, guildName?, tab?, highlightItemID? }
function OneWoW_Bags_API.OpenInventory(opts)
    ns.Explorer:OpenInventory(opts)
end

--- Toggle the main Bags window.
function OneWoW_Bags_API.Toggle()
    if ns.GUI and ns.GUI.Toggle then
        ns.GUI:Toggle()
    end
end

--- Show the main Bags window.
function OneWoW_Bags_API.Show()
    if ns.GUI and ns.GUI.Show then
        ns.GUI:Show()
    end
end

--- Hide the main Bags window.
function OneWoW_Bags_API.Hide()
    if ns.GUI and ns.GUI.Hide then
        ns.GUI:Hide()
    end
end

--- Open the Custom Category Manager, optionally selecting a custom category by id
--- (the `customCategoriesV2` key / SearchCatalog category entry id).
---@param catId string|nil
function OneWoW_Bags_API.OpenCategoryManager(catId)
    local ui = ns.CategoryManagerUI
    if not ui then return end
    if type(catId) == "string" and catId ~= "" then
        ui:ShowAndSelect(catId)
    else
        ui:Show()
    end
end
--- Return the current Bags view mode ("category", "list", or "bag").
---@return string
function OneWoW_Bags_API.GetViewMode()
    if ns.BagsController and ns.BagsController.GetViewMode then
        return ns.BagsController:GetViewMode()
    end
    return "category"
end

--- Switch the Bags view mode ("category", "list", or "bag").
---@param mode string
function OneWoW_Bags_API.SetViewMode(mode)
    if ns.BagsController and ns.BagsController.SetViewMode then
        ns.BagsController:SetViewMode(mode)
    end
end

--- Return the current Bank view mode ("category" or "tab").
---@return string
function OneWoW_Bags_API.GetBankViewMode()
    if ns.BankController and ns.BankController.GetViewMode then
        return ns.BankController:GetViewMode()
    end
    return "category"
end

--- Open the Bank window (live when at a bank, otherwise offline Explorer view) in the given viewMode.
---@param viewMode string|nil "category" | "tab"
function OneWoW_Bags_API.ShowBankView(viewMode)
    if viewMode and ns.BankController and ns.BankController.SetViewMode then
        ns.BankController:SetViewMode(viewMode)
    end
    if ns.BankSet and ns.BankSet.isBankOpen and ns.BankGUI and ns.BankGUI.Show then
        ns.BankGUI:Show()
    elseif ns.Explorer and ns.Explorer.OpenInventory then
        ns.Explorer:OpenInventory({ container = "personal", panel = "bank" })
    elseif ns.BankGUI and ns.BankGUI.Show then
        ns.BankGUI:Show()
    end
end

--- Close the Bank window and clear any offline Explorer state.
function OneWoW_Bags_API.HideBank()
    if ns.Explorer then
        ns.Explorer.bankActive = false
        ns.Explorer.bankTarget = nil
    end
    if ns.BankGUI and ns.BankGUI.Hide then
        ns.BankGUI:Hide()
    end
end

--- Close the Custom Category Manager if open.
function OneWoW_Bags_API.CloseCategoryManager()
    local ui = ns.CategoryManagerUI
    if ui and ui.IsOpen and ui:IsOpen() then
        ui:Toggle()
    end
end

--- Show the Bags Settings dialog.
function OneWoW_Bags_API.ShowSettings()
    if ns.Settings and ns.Settings.Toggle then
        if not ns.Settings:IsShown() then
            ns.Settings:Toggle()
        end
    end
end

--- Hide the Bags Settings dialog.
function OneWoW_Bags_API.HideSettings()
    if ns.Settings and ns.Settings.Hide then
        ns.Settings:Hide()
    end
end
