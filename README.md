# Minimal Dungeon Roguelike

Roguelike mobile-first em desenvolvimento com **Godot 4.x** e **GDScript**, com foco em um MVP enxuto, jogavel e facil de expandir.

## Visao Geral

O projeto propoe um roguelike top-down em grid, com:
- runs curtas
- dungeon procedural simples
- combate por turnos leves
- progressao por andar
- interface preparada para mobile
- base de producao organizada para evolucao futura

O escopo atual prioriza um **slice jogavel de MVP**, com sistemas centrais funcionando antes da integracao de arte final e polimento audiovisual.

## Stack

- **Engine:** Godot 4.x
- **Linguagem:** GDScript
- **Target principal:** Android / iOS
- **Resolucao base atual:** `640x360` horizontal

## Estado Atual

Implementado no momento:
- menu inicial
- dungeon procedural simples
- player com movimento em grid
- camera seguindo o jogador com limite nas bordas da dungeon
- 3 inimigos base: `Slime`, `Bat`, `Skeleton`
- spawn procedural com progressao de dificuldade por andar
- combate corpo a corpo por colisao de celula
- HUD com HP, moedas, andar, inimigos restantes e estado da saida
- bau com recompensa simples
- saida destravada ao eliminar todos os inimigos
- reward choice ao fim do andar
- feedback visual minimo de hit, morte e desbloqueio da saida
- controles touch para mobile

Em andamento / proximos passos:
- `TileMapLayer` no lugar do render debug da dungeon
- arte 16x16 definitiva
- audio basico
- balanceamento fino de combate e rewards
- polimento de UI

## Estrutura do Projeto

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

## Como Abrir

1. Instale a **Godot 4.x stable**.
2. Clone este repositorio.
3. Abra a pasta do projeto pela Godot.
4. Rode a cena principal definida em `project.godot`.

## Controles

Desktop:
- `W`, `A`, `S`, `D`
- setas direcionais

Mobile:
- botoes touch na lateral esquerda

Combate:
- mova na direcao de um inimigo adjacente para atacar

## Loop Atual de Jogo

1. Iniciar run
2. Explorar dungeon
3. Derrotar inimigos
4. Abrir bau opcional
5. Destravar a saida
6. Escolher 1 recompensa ao fim do andar
7. Avancar para o proximo andar

## Rewards Atuais

Ao fim do andar, o jogador escolhe 1 entre 3 opcoes:
- `Field Dressing`: cura
- `Sharpen Blade`: +1 ataque
- `Guard Stance`: +1 defesa
- `Extra Rations`: +vida maxima e cura

## Progressao de Inimigos

- **Andar 1:** apenas `Slime`, baixa densidade
- **Andar 2:** `Slime` + primeiros `Bat`
- **Andar 3:** `Slime`, `Bat` e raros `Skeleton`
- **Andar 4+:** densidade maior e `Skeleton` mais frequente

## Objetivo do MVP

Entregar uma base jogavel com:
- loop de run funcional
- combate legivel
- progressao curta
- UI mobile-first
- arquitetura escalavel

## Documentacao

O acompanhamento funcional e de producao do projeto esta em:

- [docs/README.md](docs/README.md)
- [docs/PROJECT_BASELINE.md](docs/PROJECT_BASELINE.md)

## Roadmap Curto

1. Substituir debug draw por `TileMapLayer`
2. Integrar tileset 16x16
3. Adicionar musica e SFX
4. Refinar feedback de combate
5. Balancear densidade, HP e rewards

## Licenca

Ainda nao definida.
