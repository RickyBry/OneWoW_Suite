local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["QUESTTOOLS_TITLE"] = "Ferramentas de missão",
    ["QUESTTOOLS_DESC"] = "Automatiza a aceitação de missões, a entrega, o destaque de recompensa e o diálogo. Com o mesmo modificador, a janela de diálogo escolhe primeiro uma entrega concluída, depois uma missão disponível e então uma única opção de diálogo que o cliente marca como a única escolha. As opções de ignorar deixam missões diárias, semanais, de nível baixo e as que pedem ouro ou uma moeda. O rastreamento de zona limita a lista de rastreamento à zona atual.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Aceitar missões automaticamente",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Aceita missões automaticamente quando o diálogo de missão aparece. As opções de ignorar podem deixar missões diárias, semanais, de nível baixo ou as que pedem ouro ou uma moeda. Automação de missões define o modificador e se segurá-lo pula a auto-aceitação ou é necessário primeiro.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "Ignorar missões diárias",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "Quando a aceitação automática está ligada, missões diárias não são aceitas.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "Ignorar missões semanais",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "Quando a aceitação automática está ligada, missões semanais não são aceitas.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "Ignorar missões que custam ouro ou uma moeda",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "Quando a aceitação automática está ligada, uma missão que exige ouro ou uma moeda não é aceita.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "Ignorar missões de nível baixo",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "Quando a aceitação automática está ligada, missões de nível baixo não são aceitas.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "Rastrear só missões da zona atual",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "Para de rastrear missões que não estão na zona atual e as rastreia de novo quando você entra nessa zona. Clique com o botão direito em uma missão rastreada para fixá-la. Missões fixadas são salvas.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "Manter esta missão rastreada em todas as zonas.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "Rastrear esta missão só enquanto você estiver na zona dela.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Entregar missões automaticamente",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Conclui e entrega missões automaticamente quando você cumpriu todos os requisitos. Se houver várias recompensas disponíveis, espera você escolher.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Destacar a melhor recompensa",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Mostra um ícone de moeda de ouro no item de recompensa de missão com o maior valor de venda ao vendedor.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Auto-diálogo (linhas rotuladas como missão)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Seleciona automaticamente as opções de diálogo marcadas como rotuladas de missão (QuestLabelPrepend), ou seja, as mesmas linhas que a interface mostra com o rótulo no estilo missão. Se mais de uma se qualificar, usa o texto visível da linha para decidir. Automação de missões define o modificador e se segurá-lo pula o auto-diálogo ou é necessário primeiro. Requer suporte a C_GossipInfo e QuestLabelPrepend (FlagsUtil / Enum.GossipOptionRecFlags) no seu cliente.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Atalhos de diálogo",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "Enquanto uma janela de diálogo ou de missão estiver aberta, as teclas 1-9 escolhem a opção ou missão correspondente e a barra de espaço aceita, continua ou conclui a missão. Cada linha mostra seu número. As teclas podem ser alteradas em Teclas de atalho, em OneWoW QoL.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Automação de missões",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Exigir modificador para automatizar",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "Quando ligado, a auto-aceitação, a entrega e o diálogo de missão só ocorrem enquanto o modificador estiver pressionado. Quando desligado, ocorrem a menos que você segure o modificador.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Modificador",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "A tecla que a Automação de missões verifica. Shift, Ctrl ou Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Diálogo: nome da API vs texto do botão da UI",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API ordem %s nome %s icone %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (botoes de rolagem do GossipFrame):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (nenhum - o GossipFrame esta aberto?)",

})
