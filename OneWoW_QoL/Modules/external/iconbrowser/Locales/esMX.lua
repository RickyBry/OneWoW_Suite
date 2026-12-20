local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {
    ["ICONBROWSER_TITLE"] = "Botón del Diseñador de iconos",
    ["ICONBROWSER_DESC"] = "Añade el botón del Diseñador de iconos al selector de iconos de macros, pestañas del banco y del banco de hermandad, conjuntos de equipamiento y atuendos de transfiguración. El selector predeterminado sigue disponible. Esta función se desactiva si se carga el addon IconBrowser.",

    ["ICONBROWSER_CULTURE"] = "Cultura",

    ["ICONBROWSER_ELVEN"] = "Élfico",
    ["ICONBROWSER_DWARVEN"] = "Enano",
    ["ICONBROWSER_GNOMISH"] = "Gnomo",
    ["ICONBROWSER_ORCISH"] = "Orco",
    ["ICONBROWSER_HARANIR"] = "Haranir",
    ["ICONBROWSER_DRACTHYR"] = "Dracthyr",
    ["ICONBROWSER_DRAENEI"] = "Draenei",
    ["ICONBROWSER_GOBLIN"] = "Goblin",
    ["ICONBROWSER_HUMAN"] = "Humano",
    ["ICONBROWSER_PANDAREN"] = "Pandaren",
    ["ICONBROWSER_TAUREN"] = "Tauren",
    ["ICONBROWSER_TROLL"] = "Trol",
    ["ICONBROWSER_UNDEAD"] = "No-muerto",
    ["ICONBROWSER_VULPERA"] = "Vulpera",
    ["ICONBROWSER_WORGEN"] = "Huargen",

    ["ICONBROWSER_VOID"] = "Vacío",
    ["ICONBROWSER_JEWELRY"] = "Joyería",
    ["ICONBROWSER_DRINK"] = "Bebida",
    ["ICONBROWSER_POTION"] = "Poción",

    ["ICONBROWSER_AXE"] = "Hacha",
    ["ICONBROWSER_DAGGER"] = "Daga",
    ["ICONBROWSER_FIST"] = "Arma de puño",
    ["ICONBROWSER_MACE"] = "Maza",
    ["ICONBROWSER_POLEARM"] = "Arma de asta",
    ["ICONBROWSER_STAFF"] = "Bastón",
    ["ICONBROWSER_SWORD"] = "Espada",
    ["ICONBROWSER_WAND"] = "Varita",
    ["ICONBROWSER_WARGLAIVE"] = "Guja de guerra",
    ["ICONBROWSER_BOW"] = "Arco",
    ["ICONBROWSER_CROSSBOW"] = "Ballesta",
    ["ICONBROWSER_GUN"] = "Arma de fuego",
    ["ICONBROWSER_THROWN"] = "Arma arrojadiza",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Arqueología",
    ["ICONBROWSER_FIRST_AID"] = "Primeros auxilios",

    ["ICONBROWSER_CLOTH"] = "Tela",
    ["ICONBROWSER_LEATHER"] = "Cuero",
    ["ICONBROWSER_MAIL_ARMOR"] = "Armadura de malla",
    ["ICONBROWSER_PLATE"] = "Placas",
})
