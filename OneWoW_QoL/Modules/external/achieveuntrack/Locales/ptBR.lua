local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["ACHIEVEUNTRACK_TITLE"] = "Parar de rastrear conquistas concluídas",
    ["ACHIEVEUNTRACK_DESC"] = "Procura e para de rastrear automaticamente as conquistas já concluídas quando você entra. Libera espaços de rastreamento ocultos que podem ficar presos após uma falha ou conclusão entre personagens.",

    ["ACHIEVEUNTRACK_UNTRACKED"] = "Conquista concluída deixou de ser rastreada: %s",

})
