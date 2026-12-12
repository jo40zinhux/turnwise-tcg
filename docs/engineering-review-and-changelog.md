# TurnWise — Engineering Review & Changelog

**Data:** 20 junho 2026  
**Versão analisada:** `1.1.0+7`  
**Baseline:** release `1.1.0+6` + Learn Hub + efeitos sonoros + refactor MatchBody  
**Regra aplicada:** `.cursor/rules/engineering-review.mdc`

---

## Executive Summary

O TurnWise consolidou-se como **assistente de mesa presencial** para 7 TCGs: motor JSON offline, tracker honesto (enforcement vs lembrete), life tracker, **Learn Hub**, feedback háptico/sonoro e sync Firebase. A arquitetura **presentation → domain → data** mantém-se sólida; o domain do match é puro e bem testado.

| Dimensão | Avaliação |
|----------|-----------|
| **Production readiness (core match + home + learn)** | Boa para beta pública |
| **Production readiness (iOS TestFlight)** | ✅ Build 7 enviado |
| **Production readiness (Android APK)** | ⚠️ Bloqueado — `upload-keystore.jks` ausente |
| **Arquitetura** | Sólida; Firebase isolado na data layer |
| **Riscos principais** | Keystore Android; labels de tabuleiro parcialmente em Dart; conteúdo Learn vs rulebooks |
| **Testes** | **393** no total; **~270** em `test/features/match/` |
| **Esforço refactor sugerido** | Baixo (board labels → JSON, i18n) |

**Veredicto:** **APPROVED WITH RISKS** — pronto para beta do fluxo principal; restaurar keystore Android antes de distribuir APK assinado.

---

## Planning Alignment

| Requisito | Estado |
|-----------|--------|
| 7 TCGs com regras JSON bundled | ✅ |
| Setup moeda universal + modo **Ajustar turno** | ✅ |
| Life tracker configurável por jogo | ✅ |
| Learn Hub offline por TCG | ✅ |
| Prompt "Aprender primeiro?" + long-press Home | ✅ |
| Enforcement honesto (tracker vs bloqueio) | ✅ |
| Board MVP com undo | ✅ |
| Turno oponente manual | ✅ |
| Feedback háptico centralizado | ✅ |
| Feedback sonoro (8 SFX) | ✅ `AssetSoundPlayer` + toggle respeitado |
| Sync cloud histórico/conquistas | ✅ |
| Portrait-only | ✅ (Android + iOS; `UIRequiresFullScreen` no iPad) |

**Gaps restantes:** i18n (copy PT hardcoded); validação externa de Firestore rules.

---

## Architecture Assessment

### Pontos fortes

- **Domain puro:** `MatchEngine`, `EffectEngine`, evaluators, `MatchTimerEngine` sem Flutter/Firebase.
- **Regras declarativas:** fases, validações, efeitos, coach tips, life tracker via JSON.
- **Learn Hub modular:** feature `learn/` com repositório, use cases e progresso SP — espelha padrão do resto do app.
- **Feedback centralizado:** `MatchFeedbackService` com 8 hooks hápticos + 8 SFX; `SoundPlayer` abstraído e testável.
- **MatchBody refactorizado:** side-effects extraídos para `MatchFeedbackSideEffects`; fases/tabuleiro em slivers dedicados (~310 linhas vs ~430).
- **Offline-first:** regras, learn, sessão activa e Hive funcionam sem rede.

### Desvios / melhorias

| Item | Severidade | Nota |
|------|------------|------|
| `BoardGameConfig` em Dart | MEDIUM | Vocabulário duplicado vs `metadata.board` no JSON |
| Sem UseCase explícito no match | LOW | `MatchNotifier` → engine directo; aceitável no tamanho actual |
| `MatchBody` ainda orquestra acções | LOW | Melhor que antes; coordinator futuro opcional |
| Copy PT hardcoded | MEDIUM | i18n pendente |

**Fluxo actual:**

```
UI → matchStateProvider → MatchEngine / EffectEngine → MatchEffectsState
Rules ← CachedRulesRepository ← assets/rules + effects
Learn ← AssetLearningRepository ← assets/learn
Feedback ← MatchFeedbackService ← HapticsPlayer + AssetSoundPlayer
```

---

## Code Quality

- **Legibilidade:** boa nos evaluators e widgets extraídos.
- **Duplicação:** labels de tabuleiro (Dart vs JSON); copy de setup/coach centralizada.
- **Complexidade:** concentrada em `match_engine.dart` — monitorizar.

---

## Flutter & Riverpod Analysis

| Item | Nota |
|------|------|
| `match_screen` slim | ✅ |
| Providers por `gameId` | ✅ |
| Learn providers | ✅ `gameLearningContentProvider`, `learningProgressProvider` |
| Feedback providers | ✅ `matchFeedbackServiceProvider` com `AssetSoundPlayer` |
| Rebuild scope | ⚠️ `MatchBody` rebuild amplo; melhoria parcial com slivers |
| AsyncValue | ✅ Home, match rules, learn content |
| Portrait lock | ✅ + `UIRequiresFullScreen` para iPad multitasking |

---

## Backend Integration

- **Firestore:** histórico e conquistas via repositórios; sem Firebase na UI (grep em `presentation/` = 0 imports).
- **Regras/Learn:** 100% assets — sem dependência de rede em runtime.
- **REST-ready:** contratos `Repository` permitem novo datasource.

---

## Security Assessment

| Área | Risco |
|------|-------|
| Secrets em código | ✅ Nenhum (credenciais em `key.properties` / `fastlane/.env` locais) |
| Auth flows | ✅ Google, Apple, anónimo |
| Firestore rules | ⚠️ Fora do repo — validar no Console |
| Input validation | ✅ Domain evaluators; JSON parse tipado |
| Logs sensíveis | ✅ Sem PII evidente em analytics |
| Keystore Android | ⚠️ Ficheiro `.jks` não presente no workspace |

---

## Performance Analysis

| Área | Nota |
|------|------|
| Rebuilds match | Aceitável |
| Persistência sessão | Debounce 400 ms — bom |
| Assets bundle | 7 rules + 7 effects + 7 learn JSON + 8 MP3 — tamanho moderado (~46 MB IPA) |
| Sons | `PlayerMode.lowLatency`; erros engolidos (best-effort) — correcto |

---

## Testing Assessment

| Área | Cobertura |
|------|-----------|
| Match engine ×7 | ✅ Smoke + engine rules + board + opponent turn |
| Learn Hub | ✅ Smoke all games, progress, prompt logic, blocks |
| Feedback háptico + sonoro | ✅ `match_feedback_service_test.dart` (12 casos) |
| Widget flows críticos | ✅ Setup, chips, summary, home, learn hub |
| **Total** | **393 testes** — todos passando (20 jun 2026) |

**Gaps:** integração E2E real (Firebase); testes de `AssetSoundPlayer` em device.

---

## Observability Assessment

- **Analytics:** eventos match, life, learn, achievements — cobertura boa.
- **Crashlytics:** activo em release; sync failures registados.
- **Sons:** toggle respeitado; sem métrica de falha de playback (LOW).

---

## Technical Debt

### [MEDIUM] Keystore Android ausente

**Impacto:** Impossível gerar APK assinado para distribuição.  
**Recomendação:** Restaurar `android/upload-keystore.jks` (ou path em `key.properties`).  
**Esforço:** Operacional (minutos).

### [MEDIUM] Board labels em Dart (`BoardGameConfig`)

**Impacto:** Novos TCGs exigem código + JSON.  
**Recomendação:** Migrar labels restantes para `metadata.board`.  
**Esforço:** 1 dia.

### [LOW] i18n

**Impacto:** Mercados não-PT bloqueados.  
**Recomendação:** ARB + `flutter gen-l10n` quando priorizado.  
**Esforço:** 2–3 dias.

### [LOW] Features placeholder (`ai`, `social`, …)

**Impacto:** Ruído no repo.  
**Recomendação:** Documentar como não-produto ou remover.  
**Esforço:** Baixo.

---

## Mandatory Corrections

1. Restaurar keystore Android antes de distribuir APK assinado.
2. Validar Firestore rules em produção (checklist externa ao repo).
3. Aguardar processamento TestFlight build 7 no App Store Connect antes de testadores externos.

---

## Refactoring Recommendations (priorizado)

1. **BoardGameConfig → JSON:** reduzir Dart por TCG.
2. **MatchBody:** extrair coordinator de acções (opcional).
3. **Analytics:** evento quando toggle sons muda (opcional).

---

## Risk Assessment

| Risco | Probabilidade | Impacto |
|-------|---------------|---------|
| Keystore Android perdido | Presente | Alto (release Android) |
| Conteúdo Learn desactualizado vs rulebooks | Média | Médio (credibilidade) |
| Sync cloud falha silenciosa | Baixa | Médio (dados) |
| Regressão match ao crescer features | Baixa | Alto |

---

## Governance Checklist

- [x] Clean Architecture respeitada
- [x] Separação de camadas nas features activas
- [x] Lógica de negócio isolada no domain (match, timer, learn)
- [x] Firebase abstraído em repositórios
- [x] REST migration viável
- [x] Error handling via `MatchFeedback` + AsyncValue
- [x] Offline handling (regras, learn, sessão, Hive)
- [x] Testes cobrem fluxos críticos do match + learn + feedback
- [x] Observabilidade (analytics + crashlytics)
- [x] Sons implementados e testados
- [x] iOS TestFlight build 7 enviado
- [ ] Android APK assinado (keystore ausente)
- [x] Technical debt documentado

---

# Changelog de produto

## v1.1.0+7 (20 jun 2026) — release beta

### Added
- **Learn Hub** — guias introdutórios por TCG (`assets/learn/`)
- Prompt "Aprender primeiro?" + long-press nos cards do Home
- Ícone de ajuda na partida
- **Efeitos sonoros** — 8 SFX via `audioplayers`
- Analytics de learning (`learning_*` events)

### Changed
- `MatchBody` refactorizado — `MatchFeedbackSideEffects`, slivers de fase/tabuleiro
- iPad: `UIRequiresFullScreen` para portrait-only com suporte iPad

### Release
- iOS TestFlight build **7** enviado (1.1.0)
- Android APK assinado: **pendente** (keystore ausente)

### Technical
- 393 testes automatizados (todos passando)

## v1.1.0 (18 jun 2026)

- Life tracker, modo Ajustar turno, fixes checkups, portrait-only, polish UX

## v1.0.0 — baseline

- Tracker de turnos para 7 TCGs, motor JSON, auth Firebase, histórico local

---

## Referências rápidas

| Tema | Ficheiro |
|------|----------|
| Motor de partida | `lib/features/match/domain/match_engine.dart` |
| Feedback háptico/sonoro | `lib/core/feedback/match_feedback_service.dart` |
| Learn Hub | `lib/features/learn/` |
| Life tracker | `lib/features/match/domain/life_tracker_config.dart` |
| Docs produto | `docs/funcionalidades-produto.md` |
| Docs arquitectura | `docs/arquitetura-tecnica.md` |
