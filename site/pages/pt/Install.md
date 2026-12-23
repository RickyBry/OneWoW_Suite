Instale **OneWoW** (obrigatório) e só as pastas `OneWoW_*` opcionais que quiser. Você não precisa copiar todos os addons do pacote.

## Obter o pacote

| Origem | Notas |
|--------|--------|
| **CurseForge** | Instale e atualize como qualquer outro addon |
| **Discord** | O bot da comunidade entrega um zip no mesmo formato do CurseForge |
| **GitHub** | Serve se você já clona repositórios — esta página não ensina git |

Site e comunidade: [https://onewow.net/](https://onewow.net/)

## Coloque as pastas em AddOns

1. Extraia o zip até ver pastas chamadas `OneWoW`, `OneWoW_Bags`, `OneWoW_QoL` — sem uma pasta extra envolvendo tudo.
2. Copie essas pastas para:

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. Na tela de seleção de personagem, abra **AddOns** e ative `OneWoW` mais os módulos opcionais que você instalou.
4. Entre (ou `/reload` se já estava no mundo).
5. Digite `/1w` para abrir o hub.
6. Use **Gerenciar funcionalidades** para ativar ou desativar módulos opcionais. Desativar uma funcionalidade a **descarrega** — não só esconde.

## O que cada pasta significa

| Tipo | Exemplos | Notas |
|------|----------|--------|
| **Obrigatório** | `OneWoW` | Hub central e interface compartilhada |
| **Módulos de funcionalidade** | `OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_AltTracker`, `OneWoW_Catalog`, `OneWoW_Trackers`, `OneWoW_Notes`, `OneWoW_ShoppingList`, `OneWoW_Mail`, `OneWoW_DirectDeposit` | Ative em Gerenciar funcionalidades |
| **Dados do Catalog** | `OneWoW_CatDB_*` | Pacotes CatDB (um addon por expansao, Outros e profissoes) — ative junto com o Catalog|
| **Dados do AltTracker** | `OneWoW_AltTracker_*` | Dados companheiros do AltTracker — ative junto com o AltTracker |
| **Ferramentas** | `OneWoW_Utility_DevTool` | Inspetor opcional de desenvolvedor, dentro do jogo |

Se uma funcionalidade parecer vazia depois de ativar, confirme que as pastas de dados companheiras também estão em `AddOns` e ativadas.

## Relacionado

* [Primeiros passos](Getting-Started)
* [FAQ](FAQ)
