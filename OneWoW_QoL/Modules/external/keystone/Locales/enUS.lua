local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["KEYSTONE_TITLE"] = "Mythic+ Keystone",
    ["KEYSTONE_DESC"] = "Slots your Mythic+ keystone when the receptacle opens, if the slot is empty and the keystone is in your bags.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Auto slot",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Places your keystone into the receptacle when it opens and the slot is empty.",
})
