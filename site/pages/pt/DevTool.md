**OneWoW DevTools** é um **inspetor de desenvolvedor** opcional. Serve para trabalho de addon, fuçar a interface e resolver problemas — não é preciso para jogar.

**Requer:** núcleo [OneWoW](Home). Ative **DevTools** em [Gerenciar funcionalidades](Getting-Started) (fica no grupo de utilitários, não na lista habitual de funcionalidades).

**Abrir:** `/1wdt` (veja [Comandos](Slash-Commands))

A janela é redimensionável. Tamanho e posição são lembrados. Ela **fecha quando você entra em combate**.

---

## Para quem é

* Autores de addon que precisam inspecionar frames, eventos ou erros de Lua
* Quem fuça texturas, fontes e cores
* Quem está atrás de um conflito ou de um erro de Lua

Se você só quer Bags, QoL e o resto da suite de jogador, deixe DevTools desligado.

---

## O que você pode fazer

Abas, nesta ordem: **Frame**, **Events**, **Errors**, **Monitor**, **Globals**, **Textures**, **Fonts**, **Sounds**, **Colors**, **Layout**, **Editor**, **Settings**.

### Frame

Escolha um frame sob o cursor, percorra a árvore pai/filho, busque por nome e copie detalhes. Segredos de combate (12.0+) ficam mascarados quando não dá para ler.

### Events

Inicie, pause e filtre um registro de eventos ao vivo. Mangueira opcional (todos os eventos — barulhenta).

### Errors

Erros de Lua da sessão com rastros e cópia. Lista flutuante DEVMODE opcional (`/1wdt devmode`). Se **!BugGrabber** estiver instalado, as mesmas capturas aparecem aqui.

### Monitor

Memória por addon e colunas opcionais de CPU / profiler do motor.

### Globals

Percorra globais, tabelas `Enum` e dados de addon. Favoritos e ajudas de cópia. Segredos continuam mascarados.

### Textures, Fonts, Sounds, Colors, Layout

Percorra atlas, objetos de fonte, sons, seletores de cor e uma grade na tela.

### Editor

Trechos de Lua dentro do jogo. **Run** executa Lua no nível do addon — só rode código que você entende.

### Settings

Tema, idioma (os 11 idiomas da suite) e botão do minimapa.

---

## Dicas

* Ative só quando precisar. É um utilitário, não parte do conjunto padrão de jogador.
* A janela não fica aberta em combate.
* Erros e detalhes de frame são mais seguros de copiar daqui do que do spam do chat.

## Relacionado

* [Primeiros passos](Getting-Started)
* [Comandos](Slash-Commands)
* [Developers](Developers)
