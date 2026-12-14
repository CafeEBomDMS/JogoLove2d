# Hyper Light Drifter - LÖVE Edition

Um RPG de ação em pixel art inspirado em **Hyper Light Drifter**, desenvolvido com **LÖVE (Love2D)** e **Lua**.

## 🎮 Controles Padrão

### Teclado
| Ação | Tecla |
|------|-------|
| Mover Cima | `W` |
| Mover Baixo | `S` |
| Mover Esquerda | `A` |
| Mover Direita | `D` |
| Dash / Esquiva | `Shift Esquerdo` |
| Atacar (Espada/Tiro) | `J` |
| Interagir | `K` |
| Menu / Pausar | `Escape` |
| Pausar Jogo | `P` |

### Gamepad (Xbox/Genérico)
| Ação | Botão |
|------|-------|
| Mover | Analógico Esquerdo / D-Pad |
| Dash / Esquiva | `A` (Xbox) / `Cross` (PS) |
| Atacar | `X` (Xbox) / `Square` (PS) |
| Interagir | `Y` (Xbox) / `Triangle` (PS) |
| Menu | `Start` (Xbox) / `Options` (PS) |
| Pausar | `Back` (Xbox) / `Create` (PS) |

> **Nota**: Todos os controles podem ser remapeados no menu **Configurações → Controles**.

---

## 🎯 Mecânicas de Jogo

### Movimento
- Movimento livre em 8 direções (WASD + diagonais)
- Velocidade base: 120 px/s
- Normalização de diagonais para velocidade consistente

### Dash (Esquiva)
- **Custo**: 1 ponto de Energia
- **Velocidade**: 400 px/s
- **Duração**: 0.15s
- **Cooldown**: 0.3s
- **Invencibilidade**: Durante o dash + 0.5s após
- Direção baseada na última entrada de movimento

### Combate
#### Espada (Corpo a Corpo)
- Alcance: ~20px
- Dano base: 1
- Sistema de **Combo** (até 3 golpes)
- Janela de combo: 0.5s
- Cada golpe do combo tem animação/rotação única

#### Arma de Energia (Distância)
- Projéteis rápidos (500 px/s)
- Custo: 0.5 Energia por tiro
- Dano base: 1
- Perfuração: Não (para no primeiro inimigo)

### Sistema de Energia
- **Máximo**: 3 pontos
- **Regeneração**: 0.5/s (após 1s sem gastar)
- Usada para: Dash, Tiros de arma

### Sistema de Vida
- **Máximo**: 5 corações
- Recuperação via itens/upgrades
- Game Over ao chegar a 0

---

## ⚙️ Menu de Configurações

### Controles
- Remapeamento completo de teclado e gamepad
- Pressione a tecla/botão desejado durante a configuração
- `ESC` cancela o remapeamento

### Áudio
- **Volume Geral**: 0-100%
- **Volume Música**: 0-100%
- **Volume SFX**: 0-100%

### Vídeo
- **Tela Cheia**: Ligado/Desligado
- **VSync**: Ligado/Desligado
- **Escala**: 1x a 5x (pixel perfect)

### Jogabilidade
- **Mostrar Hitboxes**: Debug de colisão
- **Mostrar FPS**: Contador de performance
- **Idioma**: Português / Inglês

---

## 🏗️ Estrutura do Projeto

```
luaProjeto/
├── main.lua, conf.lua       # Entrada e configuração do LÖVE
├── src/                     # Código de runtime do jogo
│   ├── game.lua             # Coordenação da partida
│   ├── player.lua, enemy.lua, projectile.lua
│   ├── world.lua, camera.lua
│   ├── menu.lua, input.lua
│   ├── asset_manager.lua, sprite_loader.lua, particles.lua
│   └── settings.lua, i18n.lua
├── assets/sprites/          # Sprites por domínio (player, enemies, UI etc.)
├── scripts/                 # Ferramentas de desenvolvimento
├── temp_sprite_gen/         # Experimento separado, não usado pelo jogo
├── .vscode/                 # Configuração e task do VS Code
├── ARCHITECTURE.md          # Responsabilidades e regras para evoluir a estrutura
└── SPRITES.md               # Convenções dos arquivos de sprite
```

As configurações salvas são gravadas pelo LÖVE no diretório de dados do aplicativo, não necessariamente na raiz do projeto. Consulte [ARCHITECTURE.md](ARCHITECTURE.md) antes de adicionar ou mover módulos; mantenha `main.lua` e `conf.lua` na raiz e faça mudanças de imports junto com cada movimentação.

---

## 🛠️ Desenvolvimento

### Requisitos
- **LÖVE 11.x** (testado com LovePortable)
- **VS Code** com extensão **Lua** (sumneko.lua)

### Executando
```bash
# Via terminal
love .

# Ou use a task do VS Code (Ctrl+Shift+B → "Executar LÖVE")
```

### Debug
- `F3`: Toggle debug info (FPS, contadores, posição)
- `F11`: Toggle fullscreen
- Menu **Configurações → Jogabilidade → Mostrar Hitboxes/FPS**

### Hot Reload (Desenvolvimento)
LÖVE não tem hot reload nativo. Para desenvolvimento rápido:
1. Mantenha o jogo rodando
2. Edite arquivos em `src/`
3. Pressione `Ctrl+R` no jogo (se habilitado) ou reinicie

---

## 🎨 Assets Procedurais

Todos os gráficos são **gerados por código** em `asset_manager.lua`:
- Sprites do jogador (idle, walk, dash, attack)
- Armas (espada, arma de energia)
- Inimigos
- Tiles do mundo
- Backgrounds em parallax (3 camadas)
- Partículas e efeitos
- UI (vida, energia)

> Para usar assets reais: substitua as funções `create*Sprite` por `love.graphics.newImage('path/to/image.png')`

---

## 📦 Próximos Passos (Roadmap)

### Fase 1 - Core Completo ✅
- [x] Movimento + Dash com invencibilidade
- [x] Combate: Espada (combo) + Arma de energia
- [x] Inimigos básicos com IA (wander/chase/attack)
- [x] Sistema de partículas
- [x] Menu completo com configurações persistentes
- [x] Câmera com shake, bounds, suavização

### Fase 2 - Sistemas RPG
- [ ] Sistema de itens/upgrades (pickups, loja)
- [ ] Árvore de habilidades
- [ ] Inventário e equipamentos
- [ ] Stats: vida max, energia max, dano, velocidade

### Fase 3 - Mundo & Progressão
- [ ] Múltiplas áreas/biomas
- [ ] Sistema de salas (lock/unlock portas)
- [ ] Chefes (boss fights)
- [ ] Checkpoints / Save points
- [ ] Mapa / Minimapa

### Fase 4 - Polimento
- [ ] Animações suaves (tweening)
- [ ] Shaders: bloom, CRT, screen shake
- [ ] Trilha sonora e SFX
- [ ] Efeitos de screen transition
- [ ] Localização completa (PT/EN)

### Fase 5 - Features Avançadas
- [ ] New Game+
- [ ] Modo foto
- [ ] Speedrun timer
- [ ] Modding support (data-driven enemies/items)

---

## 📝 Licença

Projeto educacional / estudo de game dev. Assets procedurais são livres para uso.

---

## 🤝 Créditos

- **Engine**: [LÖVE Framework](https://love2d.org/)
- **Inspiração**: *Hyper Light Drifter* por Heart Machine
- **Desenvolvido com**: Lua 5.1 / LuaJIT

---

## 🐛 Troubleshooting

### Jogo não abre
- Verifique se `C:\LovePortable\love.exe` existe
- Ou instale LÖVE globalmente e use `love .` no terminal

### Erro "module not found"
- Certifique-se de rodar a partir da pasta do projeto (`luaProjeto/`)
- VS Code: abra a pasta como workspace

### Controles não funcionam
- Verifique se o gamepad é detectado: `love.joystick.getJoysticks()`
- Reconfigure em Configurações → Controles

### Performance baixa
- Desative VSync no menu de vídeo
- Reduza a escala (1x-2x para máquinas antigas)
- Desative "Mostrar Hitboxes" e "Mostrar FPS"

---

*Última atualização: Dezembro 2024*