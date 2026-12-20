local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT, pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {
    ["ICONBROWSER_TITLE"] = "Pulsante del Creatore di icone",
    ["ICONBROWSER_DESC"] = "Aggiunge il pulsante del Creatore di icone al selettore di icone per macro, schede della banca e della banca di gilda, set di equipaggiamenti e completi di trasmogrificazione. Il selettore predefinito rimane disponibile. Questa funzione resta disattivata se l'addon IconBrowser è caricato.",

    ["ICONBROWSER_CULTURE"] = "Cultura",

    ["ICONBROWSER_ELVEN"] = "Elfico",
    ["ICONBROWSER_DWARVEN"] = "Nanico",
    ["ICONBROWSER_GNOMISH"] = "Gnomesco",
    ["ICONBROWSER_ORCISH"] = "Orchesco",
    ["ICONBROWSER_HARANIR"] = "Haranir",
    ["ICONBROWSER_DRACTHYR"] = "Dracthyr",
    ["ICONBROWSER_DRAENEI"] = "Draenei",
    ["ICONBROWSER_GOBLIN"] = "Goblin",
    ["ICONBROWSER_HUMAN"] = "Umano",
    ["ICONBROWSER_PANDAREN"] = "Pandaren",
    ["ICONBROWSER_TAUREN"] = "Tauren",
    ["ICONBROWSER_TROLL"] = "Troll",
    ["ICONBROWSER_UNDEAD"] = "Non morto",
    ["ICONBROWSER_VULPERA"] = "Vulpera",
    ["ICONBROWSER_WORGEN"] = "Worgen",

    ["ICONBROWSER_VOID"] = "Vuoto",
    ["ICONBROWSER_JEWELRY"] = "Gioielli",
    ["ICONBROWSER_DRINK"] = "Bevanda",
    ["ICONBROWSER_POTION"] = "Pozione",

    ["ICONBROWSER_AXE"] = "Ascia",
    ["ICONBROWSER_DAGGER"] = "Pugnale",
    ["ICONBROWSER_FIST"] = "Arma da pugno",
    ["ICONBROWSER_MACE"] = "Mazza",
    ["ICONBROWSER_POLEARM"] = "Arma ad asta",
    ["ICONBROWSER_STAFF"] = "Bastone",
    ["ICONBROWSER_SWORD"] = "Spada",
    ["ICONBROWSER_WAND"] = "Bacchetta",
    ["ICONBROWSER_WARGLAIVE"] = "Lama da guerra",
    ["ICONBROWSER_BOW"] = "Arco",
    ["ICONBROWSER_CROSSBOW"] = "Balestra",
    ["ICONBROWSER_GUN"] = "Arma da fuoco",
    ["ICONBROWSER_THROWN"] = "Arma da lancio",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Archeologia",
    ["ICONBROWSER_FIRST_AID"] = "Primo soccorso",

    ["ICONBROWSER_CLOTH"] = "Stoffa",
    ["ICONBROWSER_LEATHER"] = "Cuoio",
    ["ICONBROWSER_MAIL_ARMOR"] = "Armatura di maglia",
    ["ICONBROWSER_PLATE"] = "Piastre",
})
