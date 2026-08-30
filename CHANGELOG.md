# Changelog

All notable changes to TurnWise are documented in this file.

## [1.1.0+7] — 2026-06-20

### Added
- **Learn Hub** — guias introdutórios por TCG (`assets/learn/`, rota `/home/learn/:gameId`)
- Prompt "Aprender primeiro?" ao tocar num jogo pela primeira vez
- **Long-press** nos cards do Home abre o Learn Hub a qualquer momento
- Ícone de ajuda na partida abre folha de regras básicas
- Analytics de learning (`learning_*` events)
- **Efeitos sonoros** — 8 SFX via `audioplayers`, toggle em Definições

### Changed
- `MatchBody` refactorizado — side-effects, fases e tabuleiro em widgets dedicados
- iPad: `UIRequiresFullScreen` para portrait-only com suporte multitasking

### Release
- iOS TestFlight build **7** (1.1.0)

### Technical
- 393 testes automatizados

## [1.1.0] — 2026-06-18

### Added
- Life tracker (prêmios/vida) em todos os TCGs com contadores configuráveis por jogo
- Modo **Ajustar turno** no setup — edita formato/ordem sem resetar contadores ao vivo
- Tabuleiro expande automaticamente na primeira utilização por jogo
- Snackbar com **Desfazer** ao remover slot do tabuleiro
- Testes de integração cross-game para checkups e efeitos

### Fixed
- **Confusion** (e outros checkups) apareciam sem efeito ativo ao avançar fase
- Checkups `before_attack` limitados à fase de ataque
- Seletor de alvo do tabuleiro não abre quando a ação já está bloqueada (ex.: ataque turno 1)
- Copy One Piece: "Draw Phase" → "fase de compra"

### Changed
- Polish UX da ecrã de partida (touch targets 44pt, scroll em sheets, `withValues`)
- App bloqueado em **portrait** (Android + iOS)
- Tooltips de ações: "Mantém pressionado" (PT correto)

### Technical
- `CheckupDefinition.shouldFire()` — gate único para lembretes condicionados a efeitos
- `ActionEnforcement.shouldPromptForTarget()` — skip do picker quando bloqueado
- 390 testes automatizados

## [1.0.0] — baseline

- Tracker de turnos para 7 TCGs (Pokémon, Magic, Yu-Gi-Oh!, Lorcana, One Piece, FAB, Riftbound)
- Motor de regras JSON, efeitos, tabuleiro simplificado, timer de partida
- Auth Firebase, histórico local, sync cloud
