local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["FISHING_TITLE"] = "Outils de peche",
    ["FISHING_DESC"] = "Un bouton securise equipe une canne depuis vos sacs, applique un appât depuis vos sacs et lance le sort. Musique, ambiance et dialogues sont baisses pendant la peche puis retablis quand vous arretez. Rien ne s'execute en combat, et l'arret est laisse tel quel.",
    ["FISHING_CAST"] = "Lancer la peche",
    ["FISHING_CAST_DESC"] = "Chaque clic fait l'etape suivante : equiper une canne a peche depuis vos sacs, appliquer un appât si cette option est active, puis lancer. Un seul clic ne peut pas finir un appât et commencer a pecher.",
    ["FISHING_LURE"] = "Appliquer un appât",
    ["FISHING_LURE_DESC"] = "Si la canne n'a pas d'enchantement, le bouton de lancer applique un appât de peche de vos sacs avant de lancer.",
    ["FISHING_REEL"] = "Ferrer le bouchon",
    ["FISHING_REEL_DESC"] = "Le code d'un addon ne peut pas cliquer le bouchon de facon securisee, donc ceci ne l'enfonce pas pour vous.",
    ["FISHING_SOUNDS"] = "Baisser les autres sons",
    ["FISHING_SOUNDS_DESC"] = "Pendant la peche, baisse musique, ambiance et dialogues, puis les retablit quand vous arretez. Les effets sonores restent pour entendre le bouchon.",
})
