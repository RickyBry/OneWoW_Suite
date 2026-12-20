local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {
    ["ICONBROWSER_TITLE"] = "Bouton Créateur d'icônes",
    ["ICONBROWSER_DESC"] = "Ajoute le bouton Créateur d'icônes au sélecteur d'icônes des macros, des onglets de banque et de banque de guilde, des ensembles d'équipement et des tenues de transmogrification. Le sélecteur par défaut reste disponible. Cette fonction reste inactive si l'addon IconBrowser est chargé.",

    ["ICONBROWSER_CULTURE"] = "Culture",

    ["ICONBROWSER_ELVEN"] = "Elfique",
    ["ICONBROWSER_DWARVEN"] = "Nain",
    ["ICONBROWSER_GNOMISH"] = "Gnome",
    ["ICONBROWSER_ORCISH"] = "Orc",
    ["ICONBROWSER_HARANIR"] = "Haranir",
    ["ICONBROWSER_DRACTHYR"] = "Dracthyr",
    ["ICONBROWSER_DRAENEI"] = "Draeneï",
    ["ICONBROWSER_GOBLIN"] = "Gobelin",
    ["ICONBROWSER_HUMAN"] = "Humain",
    ["ICONBROWSER_PANDAREN"] = "Pandaren",
    ["ICONBROWSER_TAUREN"] = "Tauren",
    ["ICONBROWSER_TROLL"] = "Troll",
    ["ICONBROWSER_UNDEAD"] = "Mort-vivant",
    ["ICONBROWSER_VULPERA"] = "Vulpérin",
    ["ICONBROWSER_WORGEN"] = "Worgen",

    ["ICONBROWSER_VOID"] = "Vide",
    ["ICONBROWSER_JEWELRY"] = "Joaillerie",
    ["ICONBROWSER_DRINK"] = "Boisson",
    ["ICONBROWSER_POTION"] = "Potion",

    ["ICONBROWSER_AXE"] = "Hache",
    ["ICONBROWSER_DAGGER"] = "Dague",
    ["ICONBROWSER_FIST"] = "Arme de pugilat",
    ["ICONBROWSER_MACE"] = "Masse",
    ["ICONBROWSER_POLEARM"] = "Arme d’hast",
    ["ICONBROWSER_STAFF"] = "Bâton",
    ["ICONBROWSER_SWORD"] = "Épée",
    ["ICONBROWSER_WAND"] = "Baguette",
    ["ICONBROWSER_WARGLAIVE"] = "Glaive de guerre",
    ["ICONBROWSER_BOW"] = "Arc",
    ["ICONBROWSER_CROSSBOW"] = "Arbalète",
    ["ICONBROWSER_GUN"] = "Arme à feu",
    ["ICONBROWSER_THROWN"] = "Arme de jet",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Archéologie",
    ["ICONBROWSER_FIRST_AID"] = "Secourisme",

    ["ICONBROWSER_CLOTH"] = "Tissu",
    ["ICONBROWSER_LEATHER"] = "Cuir",
    ["ICONBROWSER_MAIL_ARMOR"] = "Armure de mailles",
    ["ICONBROWSER_PLATE"] = "Plaques",
})
