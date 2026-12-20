local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {
    ["ICONBROWSER_TITLE"] = "Icon Designer Button",
    ["ICONBROWSER_DESC"] = "Adds an Icon Designer button to the icon picker for macros, bank tabs, guild bank tabs, equipment sets, and transmog outfits. The default picker stays available. This feature stays off if the IconBrowser addon is loaded.",

    ["ICONBROWSER_CULTURE"] = "Culture",

    ["ICONBROWSER_ELVEN"] = "Elven",
    ["ICONBROWSER_DWARVEN"] = "Dwarven",
    ["ICONBROWSER_GNOMISH"] = "Gnomish",
    ["ICONBROWSER_ORCISH"] = "Orcish",
    ["ICONBROWSER_HARANIR"] = "Haranir",
    ["ICONBROWSER_DRACTHYR"] = "Dracthyr",
    ["ICONBROWSER_DRAENEI"] = "Draenei",
    ["ICONBROWSER_GOBLIN"] = "Goblin",
    ["ICONBROWSER_HUMAN"] = "Human",
    ["ICONBROWSER_PANDAREN"] = "Pandaren",
    ["ICONBROWSER_TAUREN"] = "Tauren",
    ["ICONBROWSER_TROLL"] = "Troll",
    ["ICONBROWSER_UNDEAD"] = "Undead",
    ["ICONBROWSER_VULPERA"] = "Vulpera",
    ["ICONBROWSER_WORGEN"] = "Worgen",

    ["ICONBROWSER_VOID"] = "Void",
    ["ICONBROWSER_JEWELRY"] = "Jewelry",
    ["ICONBROWSER_DRINK"] = "Drink",
    ["ICONBROWSER_POTION"] = "Potion",

    ["ICONBROWSER_AXE"] = "Axe",
    ["ICONBROWSER_DAGGER"] = "Dagger",
    ["ICONBROWSER_FIST"] = "Fist",
    ["ICONBROWSER_MACE"] = "Mace",
    ["ICONBROWSER_POLEARM"] = "Polearm",
    ["ICONBROWSER_STAFF"] = "Staff",
    ["ICONBROWSER_SWORD"] = "Sword",
    ["ICONBROWSER_WAND"] = "Wand",
    ["ICONBROWSER_WARGLAIVE"] = "Warglaive",
    ["ICONBROWSER_BOW"] = "Bow",
    ["ICONBROWSER_CROSSBOW"] = "Crossbow",
    ["ICONBROWSER_GUN"] = "Gun",
    ["ICONBROWSER_THROWN"] = "Thrown",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Archaeology",
    ["ICONBROWSER_FIRST_AID"] = "First Aid",

    ["ICONBROWSER_CLOTH"] = "Cloth",
    ["ICONBROWSER_LEATHER"] = "Leather",
    ["ICONBROWSER_MAIL_ARMOR"] = "Mail Armor",
    ["ICONBROWSER_PLATE"] = "Plate",
})
