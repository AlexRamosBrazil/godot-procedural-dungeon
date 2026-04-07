# MVP Baseline e Progresso

Este documento e a base de acompanhamento do projeto. Ele consolida a proposta do MVP, a arquitetura tecnica e os checkpoints de producao para medir progresso sem inflar escopo.

## Parte 1. Resumo da proposta do jogo

**Nome de trabalho:** Minimal Dungeon Roguelike

**Pilar do MVP:** um roguelike mobile-first em grid, top-down, com sessoes curtas, progressao simples por run e producao enxuta em pixel art 16x16.

**Balanceamento atual de prototipo:** o jogador inicia a run com `25 HP`, `2 ATK` e `0 DEF`.

**Curva atual de inimigos por andar:**
- Andar 1: apenas `Slime`, com densidade baixa.
- Andar 2: `Slime` dominante e primeiros `Bat`.
- Andar 3: mistura de `Slime`, `Bat` e raros `Skeleton`.
- Andar 4 em diante: densidade maior, com `Skeleton` aparecendo com frequencia.

**Loop principal:**
1. Entrar no menu.
2. Iniciar run.
3. Gerar dungeon simples.
4. Explorar salas.
5. Encontrar e enfrentar inimigos.
6. Escolher uma recompensa de fim de andar.
7. Avancar para a proxima area.
8. Morrer ou concluir objetivo curto.

**Escolha tecnica central:** combate por turnos leves em grid. Cada acao do jogador consome um turno; em seguida os inimigos executam suas acoes. Isso simplifica o input touch, reduz custo de polimento e melhora previsibilidade no mobile.

**Definicao de pronto do MVP:** o jogador consegue iniciar uma run, explorar uma dungeon procedural simples, derrotar pelo menos 3 tipos de inimigos, coletar recompensas, avancar de andar e chegar a game over com HUD, musica e SFX basicos funcionando.

**Status atual:** `Slice jogavel base funcional com movimentacao, combate simples, spawn procedural, progressao entre andares e feedback visual minimo`.

## Parte 2. Arquitetura do projeto

Estrutura adotada:

```text
scenes/
  boot/
  core/
  dungeon/
  entities/
  fx/
  menu/
  ui/
scripts/
  autoload/
  components/
  core/
  data/
  dungeon/
  entities/
  fx/
  systems/
  ui/
resources/
  enemies/
  loot/
  run_modifiers/
art/
audio/
docs/
```

Principios:
- cenas modulares;
- dados configuraveis em `Resource`;
- sistemas desacoplados por sinais;
- componentes simples e reutilizaveis;
- autoloads restritos ao estado global e roteamento.

Autoloads definidos:
- `GameManager`
- `RunState`
- `SceneRouter`
- `AudioManager`

Status:
- [x] Estrutura de pastas criada
- [x] `project.godot` configurado
- [x] Autoloads registrados
- [x] Cena principal com camera seguindo o player
- [x] Fluxo de gameplay centralizado em `scripts/core/game.gd`
- [ ] Convencoes de nomenclatura validadas em equipe

## Parte 3. Lista completa de cenas

Cenas ja scaffoldadas:
- `scenes/boot/Boot.tscn`
- `scenes/core/Main.tscn`
- `scenes/core/Game.tscn`
- `scenes/dungeon/Dungeon.tscn`
- `scenes/entities/Player.tscn`
- `scenes/entities/EnemyBase.tscn`
- `scenes/entities/Slime.tscn`
- `scenes/entities/Bat.tscn`
- `scenes/entities/Skeleton.tscn`
- `scenes/entities/Chest.tscn`
- `scenes/entities/Pickup.tscn`
- `scenes/entities/ExitDoor.tscn`
- `scenes/menu/MainMenu.tscn`
- `scenes/menu/PauseMenu.tscn`
- `scenes/menu/GameOver.tscn`
- `scenes/ui/HUD.tscn`
- `scenes/ui/TouchControls.tscn`
- `scenes/fx/HitFX.tscn`
- `scenes/fx/DeathFX.tscn`

Status:
- [x] Cena de boot
- [x] Cena de menu
- [x] Cena principal de gameplay
- [x] Cenas base de entidades
- [x] Cenas FX placeholder de hit e morte
- [ ] Cenas com sprites reais
- [x] Instanciamento procedural de inimigos e objetos

## Parte 4. Lista completa de scripts

Scripts ja scaffoldados:
- `scripts/autoload/game_manager.gd`
- `scripts/autoload/run_state.gd`
- `scripts/autoload/scene_router.gd`
- `scripts/autoload/audio_manager.gd`
- `scripts/core/boot.gd`
- `scripts/core/game.gd`
- `scripts/dungeon/dungeon_generator.gd`
- `scripts/dungeon/dungeon_map.gd`
- `scripts/dungeon/grid_utils.gd`
- `scripts/components/health_component.gd`
- `scripts/components/stats_component.gd`
- `scripts/components/grid_movement.gd`
- `scripts/entities/player_controller.gd`
- `scripts/entities/enemy_base.gd`
- `scripts/entities/enemy_ai.gd`
- `scripts/entities/chest.gd`
- `scripts/entities/pickup.gd`
- `scripts/entities/exit_door.gd`
- `scripts/fx/hit_fx.gd`
- `scripts/fx/death_fx.gd`
- `scripts/systems/turn_manager.gd`
- `scripts/systems/combat_system.gd`
- `scripts/systems/reward_system.gd`
- `scripts/ui/ui_hud.gd`
- `scripts/ui/main_menu.gd`
- `scripts/ui/game_over.gd`
- `scripts/ui/pause_menu.gd`
- `scripts/ui/touch_controls.gd`
- `scripts/data/enemy_data.gd`
- `scripts/data/loot_data.gd`
- `scripts/data/run_modifier_data.gd`

Status:
- [x] Scripts centrais criados
- [x] Base de movimentacao em grid
- [x] Base de vida e dano
- [x] Base de turnos
- [x] Touch input integrado ao turno
- [x] Spawn procedural de inimigos, baus e saida
- [x] Progressao entre andares
- [x] Feedback visual minimo de combate
- [x] HUD de progresso com inimigos restantes e estado da saida
- [x] Reward choice simples no fim do andar
- [ ] AI refinada

## Parte 5. Lista completa de assets visuais 16x16

Assets planejados para o MVP:

Tileset de cenario:
- piso 2 variacoes
- parede horizontal
- parede vertical
- 4 cantos externos
- 4 cantos internos
- porta fechada
- porta aberta
- escada de saida
- obstaculo simples
- armadilha
- marcador de spawn

Player:
- idle 2 frames
- walk 4 frames
- attack 3 frames
- hit 1 frame
- death 3 frames

Inimigos:
- slime
- bat
- skeleton

Objetos:
- bau fechado
- bau aberto
- pocao
- moeda
- essencia
- icones de upgrade

UI:
- painel
- botao
- barra de vida
- icones de status
- fundo de menu
- fonte pixel

FX:
- slash
- impacto
- morte
- brilho de item
- dano recebido

Status:
- [ ] Tileset base produzido
- [x] Player placeholder produzido
- [x] 3 inimigos placeholders produzidos
- [ ] UI final em pixel art
- [x] FX placeholder de hit e morte produzidos

## Parte 6. Lista completa de assets de audio

Musicas:
- menu loop
- gameplay loop
- game over stinger
- vitoria opcional

SFX:
- click UI
- erro UI
- iniciar run
- passo
- ataque do player
- ataque slime
- ataque bat
- ataque skeleton
- hit
- morte inimigo
- morte player
- abrir bau
- coletar item
- beber pocao
- subir escada
- transicao de sala

Status:
- [ ] Musica de menu
- [ ] Musica de gameplay
- [ ] Pacote minimo de SFX
- [ ] Registro automatico no `AudioManager`

## Parte 7. Plano de implementacao do MVP por etapas

1. Configuracao do projeto
   Criterio: Godot abre sem erro, autoloads registrados, resolucao base definida.
2. Input map e controles
   Criterio: teclado funciona, estrutura touch pronta.
3. Cena base de gameplay
   Criterio: `Game.tscn` carrega dungeon, HUD e player.
4. Player
   Criterio: spawn valido e stats sincronizados.
5. Grid movement
   Criterio: mover celula a celula com bloqueio de parede.
6. Dungeon procedural
   Criterio: gerar salas e corredores simples.
7. Inimigos
   Criterio: instancia base com tomada de turno.
8. Combate
   Criterio: dano, morte e game over funcionam.
9. HUD
   Criterio: HP, andar e moedas atualizam.
10. Loot e progressao
   Criterio: baus, pickups e escolha de bonus simples.
11. Audio
   Criterio: musica e SFX criticos.
12. Polimento
   Criterio: readability, feedback, balance inicial.
13. Export mobile
   Criterio: presets e teste em device.

Status geral:
- [x] Etapa 1 completa
- [x] Etapa 2 completa
- [x] Etapa 3 completa
- [x] Etapa 4 completa
- [x] Etapa 5 completa
- [x] Etapa 6 completa
- [x] Etapa 7 completa
- [x] Etapa 8 completa
- [x] Etapa 9 completa
- [x] Etapa 10 completa
- [ ] Etapa 11 completa
- [x] Etapa 12 parcialmente pronta
- [ ] Etapa 13 completa

## Parte 8. Codigo inicial das partes mais importantes

Referencias ja adicionadas ao scaffold:
- `scripts/components/grid_movement.gd`
- `scripts/dungeon/dungeon_generator.gd`
- `scripts/entities/enemy_base.gd`
- `scripts/components/health_component.gd`
- `scripts/systems/turn_manager.gd`
- `scripts/ui/ui_hud.gd`
- `scripts/autoload/audio_manager.gd`

Status:
- [x] Codigo base criado
- [x] Testado iterativamente no editor
- [x] Ajustado para input touch
- [x] Integrado com placeholders visuais de debug
- [x] Integrado com FX placeholders
- [x] Integrado com reward choice placeholder
- [ ] Integrado com sprites finais e FX finais

## Parte 9. Plano de expansao pos-MVP

Fase 2:
- mais salas
- armadilhas
- miniboss
- mais rewards
- mais variacao visual

Fase 3:
- classes jogaveis
- armas
- reliquias passivas
- loja entre andares
- meta save simples

Fase 4:
- biomas
- chefes completos
- meta progressao
- desafios diarios
- achievements

Status:
- [ ] Roadmap validado
- [ ] Backlog priorizado

## Parte 10. Checklist de producao

Gameplay:
- [x] loop completo basico
- [x] 3 inimigos distintos
- [x] reward choice
- [x] run com inicio, progresso e fim
- [x] curva inicial de dificuldade por andar

Arte:
- [ ] tileset de dungeon
- [x] player placeholder
- [x] 3 inimigos placeholders
- [ ] props
- [ ] UI
- [x] FX placeholders

Audio:
- [ ] menu loop
- [ ] gameplay loop
- [ ] pacote basico de SFX

UI:
- [x] main menu
- [x] HUD
- [x] HUD com progresso de objetivo
- [x] reward modal de fim de andar
- [ ] pause
- [x] game over
- [x] botoes touch grandes

Performance:
- [x] viewport mobile base validado
- [x] grid estavel
- [ ] uso de nos sob controle
- [ ] sem alocacoes desnecessarias em loop critico

Export mobile:
- [ ] preset Android
- [ ] preset iOS
- [ ] safe area revisada
- [ ] teste em aparelho

---

## Proximas acoes sugeridas

1. Trocar retangulos de debug por `TileMapLayer`.
2. Comecar pacote minimo de arte 16x16.
3. Integrar musica e SFX basicos no `AudioManager`.
4. Adicionar barras de vida simples ou popups de dano.
5. Refinar pool de rewards com balanceamento inicial.

## Reward Choice Atual

Opcoes implementadas no fim do andar:
- `Field Dressing`: recupera vida.
- `Sharpen Blade`: aumenta o ataque.
- `Guard Stance`: aumenta a defesa.
- `Extra Rations`: aumenta a vida maxima e cura um pouco.

Fluxo atual:
1. O jogador derrota todos os inimigos.
2. A saida destrava.
3. Ao entrar na saida, abre um modal com 3 opcoes aleatorias sem duplicata.
4. O jogador escolhe 1 bonus.
5. O andar avanca.

## Spawn Progressivo Atual

Regras implementadas:
- `Slime` e o inimigo-base do early game.
- `Bat` entra como ameaca de dano a partir do andar 2.
- `Skeleton` so entra quando o jogador ja teve chance de acumular upgrades.
- A densidade de inimigos no andar 1 e baixa para melhorar onboarding e sobrevivencia.
