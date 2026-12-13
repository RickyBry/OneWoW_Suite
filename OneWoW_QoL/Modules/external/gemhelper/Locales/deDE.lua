local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["GEMHELPER_TITLE"] = "Edelsteinhelfer",
    ["GEMHELPER_DESC"] = "Listet Edelsteine in deinen Taschen auf, die in den offenen Edelsteinsockel passen. Klicke einen Edelstein an, um ihn aufzunehmen.",
    ["GEMHELPER_TOGGLE_LIST"] = "Edelsteinliste anzeigen",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Zeigt passende Edelsteine neben dem Sockelfenster.",
    ["GEMHELPER_EMPTY"] = "Keine passenden Edelsteine in deinen Taschen.",
})
