# Arquitetura do projeto

Este documento registra a organização atual e as convenções para ampliar o jogo sem transformar a entrada do LÖVE em um ponto de acoplamento.

## Limites do projeto

- `main.lua` e `conf.lua` ficam na raiz: são os pontos de entrada/configuração esperados pelo LÖVE.
- `src/` contém código executado pelo jogo.
- `assets/` contém recursos carregados em runtime.
- `scripts/` contém ferramentas de desenvolvimento, como o gerador de sprites. Esses arquivos não devem ser carregados pelo jogo.
- `temp_sprite_gen/` é um experimento separado; não é parte da execução normal do jogo. Antes de consolidá-lo ou removê-lo, compare o comportamento com o gerador em `scripts/`.

## Módulos atuais

| Área | Módulos | Responsabilidade |
|---|---|---|
| Coordenação | `src/game.lua` | Estado da partida e integração dos sistemas |
| Entidades e combate | `src/player.lua`, `src/enemy.lua`, `src/projectile.lua` | Jogador, inimigos e objetos de combate |
| Mundo | `src/world.lua`, `src/camera.lua` | Mapa, colisões, entidades e câmera |
| Interface e entrada | `src/menu.lua`, `src/input.lua` | Menus e abstração de teclado/gamepad |
| Recursos | `src/asset_manager.lua`, `src/sprite_loader.lua`, `src/particles.lua` | Carregamento/fallback de assets e efeitos |
| Configuração e idioma | `src/settings.lua`, `src/i18n.lua` | Preferências persistentes e traduções |

A pasta `src/` ainda é pequena; por isso, os módulos existentes ficam no mesmo nível nesta etapa. Evite criar subpastas vazias ou mover tudo de uma vez apenas para impor uma estrutura antecipada.

## Convenções para crescer

1. Um módulo deve ter uma responsabilidade principal e expor uma API pequena. `game.lua` coordena; regras específicas ficam nos módulos do domínio.
2. Use nomes em `snake_case` para arquivos e módulos. Uma dependência via `require` usa o caminho desde a raiz do projeto, trocando `/` por `.`: `src/entities/player.lua` seria carregado como `require 'src.entities.player'`.
3. Ao adicionar uma segunda ou terceira implementação de uma área (por exemplo, vários tipos de inimigos ou telas), agrupe os módulos novos por domínio. Mova os antigos apenas como uma alteração deliberada, atualizando todos os `require` e validando a inicialização no mesmo passo.
4. Mantenha dados de conteúdo (configurações de inimigos, itens e áreas) separados da lógica quando começarem a se multiplicar. Não introduza um sistema genérico de plugins antes de haver casos concretos.
5. Código de ferramenta não deve ser importado por módulos de runtime. Para novas ferramentas, prefira uma pasta/nome que indique claramente a finalidade e documente como executá-las.
6. Ao mover um asset, atualize o caminho no carregador e a especificação em `SPRITES.md` juntos.

## Dependências principais

- `main.lua` inicializa configurações e recursos e encaminha callbacks do LÖVE para `game.lua`.
- `game.lua` coordena `world`, `player`, `menu`, `input`, `camera`, `particles`, configurações, recursos e idioma.
- `player.lua` usa o sistema de projéteis; `world.lua` cria e atualiza inimigos.
- `asset_manager.lua` usa `sprite_loader.lua`; os arquivos de imagem são resolvidos a partir de `assets/sprites/`.
- `settings.lua` persiste no diretório de gravação do LÖVE; `settings.json` não precisa ficar na raiz do repositório.

## Plano de evolução

Faça a organização por etapas, guiada pelo crescimento real:

1. Manter a raiz e o fluxo de inicialização estáveis.
2. Extrair responsabilidades quando um módulo ficar difícil de navegar (por exemplo, HUD/debug de `game.lua` ou tipos de inimigo de `enemy.lua`).
3. Criar subpastas por domínio no momento da extração e atualizar imports/caminhos no mesmo commit.
4. Rodar a task **Executar LÖVE** e verificar menu, início da partida, controles e carregamento de assets após cada etapa.

A estrutura de módulos e seus nomes atuais estão listados em [README.md](README.md#estrutura-do-projeto).
