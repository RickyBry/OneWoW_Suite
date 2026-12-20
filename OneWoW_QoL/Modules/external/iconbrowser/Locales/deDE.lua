local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {
    ["ICONBROWSER_TITLE"] = "Schaltfläche für den Symbol-Designer",
    ["ICONBROWSER_DESC"] = "Fügt der Symbolauswahl für Makros, Bankfächer, Gildenbankfächer, Ausrüstungs-Sets und Transmog-Outfits eine Schaltfläche für den Symbol-Designer hinzu. Die Standardauswahl bleibt verfügbar. Ist das Addon IconBrowser geladen, bleibt diese Funktion deaktiviert.",

    ["ICONBROWSER_CULTURE"] = "Kultur",

    ["ICONBROWSER_ELVEN"] = "Elfisch",
    ["ICONBROWSER_DWARVEN"] = "Zwergisch",
    ["ICONBROWSER_GNOMISH"] = "Gnomisch",
    ["ICONBROWSER_ORCISH"] = "Orcisch",
    ["ICONBROWSER_HARANIR"] = "Haranir",
    ["ICONBROWSER_DRACTHYR"] = "Dracthyr",
    ["ICONBROWSER_DRAENEI"] = "Draenei",
    ["ICONBROWSER_GOBLIN"] = "Goblin",
    ["ICONBROWSER_HUMAN"] = "Mensch",
    ["ICONBROWSER_PANDAREN"] = "Pandaren",
    ["ICONBROWSER_TAUREN"] = "Tauren",
    ["ICONBROWSER_TROLL"] = "Troll",
    ["ICONBROWSER_UNDEAD"] = "Untoter",
    ["ICONBROWSER_VULPERA"] = "Vulpera",
    ["ICONBROWSER_WORGEN"] = "Worgen",

    ["ICONBROWSER_VOID"] = "Leere",
    ["ICONBROWSER_JEWELRY"] = "Schmuck",
    ["ICONBROWSER_DRINK"] = "Getränk",
    ["ICONBROWSER_POTION"] = "Trank",

    ["ICONBROWSER_AXE"] = "Axt",
    ["ICONBROWSER_DAGGER"] = "Dolch",
    ["ICONBROWSER_FIST"] = "Faustwaffe",
    ["ICONBROWSER_MACE"] = "Streitkolben",
    ["ICONBROWSER_POLEARM"] = "Stangenwaffe",
    ["ICONBROWSER_STAFF"] = "Stab",
    ["ICONBROWSER_SWORD"] = "Schwert",
    ["ICONBROWSER_WAND"] = "Zauberstab",
    ["ICONBROWSER_WARGLAIVE"] = "Kriegsgleve",
    ["ICONBROWSER_BOW"] = "Bogen",
    ["ICONBROWSER_CROSSBOW"] = "Armbrust",
    ["ICONBROWSER_GUN"] = "Schusswaffe",
    ["ICONBROWSER_THROWN"] = "Wurfwaffe",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Archäologie",
    ["ICONBROWSER_FIRST_AID"] = "Erste Hilfe",

    ["ICONBROWSER_CLOTH"] = "Stoff",
    ["ICONBROWSER_LEATHER"] = "Leder",
    ["ICONBROWSER_MAIL_ARMOR"] = "Schwere Rüstung",
    ["ICONBROWSER_PLATE"] = "Platte",
})
