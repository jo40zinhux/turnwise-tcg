# Handoff — TurnWise TCG (atualizado em 13/12/2026)

Leia este arquivo inteiro e o `CLAUDE.md` antes de começar. Ele resume o que já foi feito no Sprint 1, as decisões tomadas e o que vem a seguir, na ordem.

Material de apoio (para humanos): Doc "TurnWise TCG — Revisão de Produto, Roadmap e Plano de Publicação" e Whiteboard "TurnWise — Bloqueios, Preocupações e Próximos Passos".

## Estado atual da `main` (13/12, commit `92fa182`)

O último código é o de `d5cb9aa` (PR #8). O PR #9 (`92fa182`) só mudou este handoff.

- **Flutter 3.50.3** (Dart 3.14.3), instalação global, **sem FVM**.
- **Android:** Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, `minSdk` 24, `targetSdk`/`compileSdk` 36.
- **`flutter analyze`:** 0 erros e 0 warnings, com 226 infos:
  - 116 de `package:flutter/material.dart` obsoleto (o Flutter recomenda `material_ui`);
  - 74 de `withOpacity` (trocar por `withValues`);
  - 1 de `onPopInvoked`;
  - 2 outros `deprecated_member_use`;
  - 33 de `prefer_const`.
- **`flutter test`:** 445 testes passando.
- **CI** (`.github/workflows/flutter-ci.yml`): roda em cada PR e em todo push na `main`.
  - Passos: `dart format --set-exit-if-changed lib test` → `flutter analyze --no-fatal-infos` → `flutter test`.
  - O CI passou em todos os merges.
  - **Não roda** quando o PR só muda `**.md`, `apps/**` ou `web-page/**` (`paths-ignore`). Por isso o PR #9 não tem execução de CI.
- **Textos:** pt-BR via ARB (`lib/l10n/app_pt.arb`; código gerado e versionado em `lib/l10n/generated/`).
- **PRs #1 a #9:** todos mergeados. Nenhum PR aberto.

## Decisões já tomadas

- **Contas de desenvolvedor (Apple e Google) são pessoais.** Por isso o teste fechado na Play é obrigatório: 12 testers por 14 dias seguidos antes de pedir produção. Começar a recrutar testers já.
- **Monetização:** freemium + assinatura **TurnWise Pro** pelo billing das lojas (RevenueCat).
  - Anúncios (AdMob + UMP) só fora da tela de partida.
  - Mercado Pago **não** entra no app.
- **`apps/web` e `apps/api` (TurnWise Events)** estão no mesmo repositório, mas são outro produto. Não mexer neles nos sprints do app; planejar a separação.
- **Público principal:** Brasil. Textos em **pt-BR**, no ARB.
- **Hive por usuário:** as caixas antigas compartilhadas foram **descartadas, sem migração**.
  - O que já tinha sido sincronizado volta da nuvem para o dono certo.
  - Pendentes que nunca foram enviados foram perdidos (decisão de produto).
- **Convidado que vincula uma conta que já existe:** o app **pergunta antes** se deve levar as partidas.
- **Convidado que sai:** o app apaga os **dados locais e o usuário anônimo** no Firebase.
- **Convite para vincular conta:** banner na Home depois da 1ª partida (dispensável, uma vez por convidado) e seção fixa em Configurações. Desenho definido com a skill `impeccable`.

## Sprint 1 — o que foi feito

| # | Item | PR | Resumo |
|---|---|---|---|
| — | Upgrade do Flutter e toolchain | #1 | Flutter 3.32 → 3.50.3, Gradle/AGP/Kotlin, target 36, FVM removido |
| — | Configuração do Claude Code | #2 | `CLAUDE.md`, `.claude/` (hooks, skills), este handoff |
| 6 | CI | #3 | Workflow de format + analyze + test |
| — | Textos em pt-BR via ARB | #4 | gen-l10n, cerca de 230 textos, plurais ICU, `AuthFailure` no auth |
| 1 | Wakelock na partida | #5 | `wakelock_plus` atrás de `ScreenWakelock`; switch "Manter tela ligada" |
| 2 | Timer por relógio de parede | #6 | `bankedSeconds` + `runningSince`; corrigida perda de dados no `MatchSessionPersistCoordinator` |
| 3 | Dados por usuário no Hive | #7 | Caixas `match_history_<hash>` e `achievements_<hash>`; `currentUserIdProvider` |
| 4 e 5 | Convidado: vincular, conta existente e sair | #8 | Banner, sheet de provedores, diálogos, junção de dados, exclusão do anônimo |

**Atenção — o que já foi feito do item 8 (upgrade):** Flutter, toolchain e `targetSdk 36`. Ainda falta a parte que quebra API (veja abaixo).

## Próximos passos (em ordem; um PR por item)

### Fechar o Sprint 1

1. **Assinatura de release (item 7).**
   - Hoje `android/app/build.gradle` (linhas ~71–73) usa a assinatura **debug** quando `key.properties` não existe.
   - A tarefa: fazer o build de **release** falhar com uma mensagem clara nesse caso. O build debug não muda.
   - **Não ler o keystore nem o `key.properties`** (estão bloqueados em `.claude/settings.json`).
2. **Learn no ARB.** Há 8 textos escritos direto no código, já em pt-BR. A feature chegou depois da migração para o ARB.
   - `lib/features/learn/presentation/learn_prompt_sheet.dart`: "Você já sabe jogar" + "$gameName?" (um `RichText`; virar uma chave com placeholder), "Podemos mostrar as regras básicas antes da sua primeira partida.", "Não, me ensine!" e "Sim, já sei jogar".
   - `lib/features/learn/presentation/learn_game_screen.dart`: "Regras Básicas", "$sectionCount tópicos · leitura rápida" (usar **plural ICU**) e "Começar partida".
3. **Upgrades que quebram API (resto do item 8).** Um PR por pacote, rodando analyze e test a cada passo:
   1. `withOpacity` → `withValues` (74 ocorrências) e `onPopInvoked` → `onPopInvokedWithResult` (1 ocorrência).
   2. `google_sign_in` 6.2 → 7. A API de login muda; veja `lib/features/auth/data/google_sign_in_gateway.dart` e `signInWithGoogle`.
   3. `flutter_riverpod` 2.6 → 3. Revisar os `StateNotifier`/`StateNotifierProvider` usados no app.
   4. `go_router` 15 → 18.
   5. **Built-in Kotlin.**
      - Hoje há um contorno: `android.builtInKotlin=false` e `android.newDsl=false` em `android/gradle.properties`.
      - Migrar seguindo o guia do Flutter e atualizar os plugins que ainda aplicam o plugin Kotlin: `firebase_*` e `sign_in_with_apple`.
   6. **`material.dart` → `material_ui`** (116 infos).
   7. Quando os infos zerarem, **remover `--no-fatal-infos`** do CI.
4. **Smoke test num aparelho de verdade.** Os itens 1 a 5 só foram validados com testes automatizados:
   - login Google/Apple;
   - partida com a tela bloqueada (timer e wakelock);
   - troca de conta;
   - convidado vinculando uma conta nova e uma já existente;
   - convidado saindo.

### Sprint 2 — conformidade com as lojas

- **Excluir conta dentro do app:** Auth + `users/{uid}` com subcoleções + revogar o token da Apple. Também uma página web de exclusão.
- **Política de privacidade e termos**, com link no app.
- `ios/Runner/PrivacyInfo.xcprivacy`.
- **Aviso de que o app não é afiliado aos TCGs.**
- **Nome "TurnWise"** no lugar de "TW TCG":
  - Android: `android:label` em `android/app/src/main/AndroidManifest.xml`;
  - iOS: `CFBundleDisplayName` em `ios/Runner/Info.plist` (é ele que mostra "TW TCG"; o `CFBundleName` hoje é `turnwise_tcg`).
- **E-mail de suporte próprio.**
- **Tela Sobre:** versão, licenças e links legais.
- **Removido da lista:** o "toggle Sons (em breve)". O som agora existe (`audioplayers`, vindo da `main`), e a descrição já foi atualizada.

### Sprint 3 e depois

- **Sprint 3:** RevenueCat + paywall Pro, AdMob + UMP fora da partida, Remote Config para flags, materiais de loja e envio.
- **v1.2:** decks, oponente/matchup, estatísticas avançadas, card de compartilhamento, mais conquistas.
- **v1.3:** regras remotas + reportar regra, modo mesa, ferramentas, notas, exportar, en/es.
- **v2.0:** integração com o TurnWise Events.

## Pontos técnicos para não quebrar

- **Roteador × auth.** O `routerProvider` (`lib/core/router/app_router.dart`) recria o `GoRouter` sempre que `authStateProvider` muda.
  - Para a interface do convidado, use `authUserProvider`/`isGuestProvider` (stream `userChanges`), que percebem o vínculo sem recriar o roteador.
  - `AuthUser` tem `==` por `uid` + `isAnonymous`.
- **Ações que trocam de conta** (`GuestAccountActions`) usam o `ProviderContainer` do app, porque a tela que começou a ação é descartada no meio dela.
- **Hive por usuário.**
  - Os datasources são criados com `HiveMatchHistoryDataSource.forUser(uid)` e `HiveAchievementsDataSource.forUser(uid)`.
  - O nome da caixa usa um hash do `uid` (`lib/core/storage/user_scoped_box_name.dart`), porque o Hive deixa nomes em minúsculas.
  - Tudo que lê histórico ou conquistas deve usar `ref.watch`, para acompanhar a troca de conta.
- **Timer.**
  - O tempo vem do relógio injetável (`clockProvider`, `lib/core/utils/clock.dart`); o tick só redesenha.
  - A sessão é salva nas mudanças de estado, com `timerRunningSince`.
  - Em testes, troque o `clockProvider` por um relógio fixo.
- **Textos.**
  - Todo texto novo vai em `lib/l10n/app_pt.arb`; depois rode `flutter gen-l10n` e versione `lib/l10n/generated/`.
  - Na interface, use `context.l10n.<chave>`.
  - Nos testes, use `test/support/l10n_test_helpers.dart` (`testL10n`, delegates).
- **Conquistas** são derivadas do histórico (`EvaluateAchievementsUseCase`): podem ser recalculadas a qualquer momento.

## Como trabalhar

- **Siga o `CLAUDE.md`:** comandos `flutter …`, reaproveitar padrões que já existem, informar o resultado real de analyze e test.
- **Arquitetura:** Clean Architecture por feature (`presentation → domain → data`) com Riverpod.
- **Skills úteis:** `feature-engineer`, `engineering-review`, `qa-engineering`; `impeccable` para trabalho visual (leia `PRODUCT.md` e `DESIGN.md` antes).
- **Antes de codar cada item:** mostre o plano e os arquivos que vão mudar.
- **Ao terminar cada item:**
  - rode `dart format lib test`, `flutter analyze --no-fatal-infos` e `flutter test`, e mostre o resultado real;
  - diga como testar no aparelho.
- **Commit, push e PR só com pedido explícito.**
- Nunca usar `--no-verify`, `push --force` ou `reset --hard`.
- **GitHub:** repositório `jo40zinhux/turnwise-tcg`. O `gh` está instalado em `C:\Program Files\GitHub CLI\gh.exe`.
- **PRs empilhados:** prefira um PR por item, **a partir da `main`**.
  - No Sprint 1, PRs empilhados foram mergeados cada um na branch de baixo e não chegaram à `main`.
  - Foi preciso juntar tudo depois, num único PR.
- **Limpeza pendente:** 9 branches remotas já mergeadas ainda existem no GitHub e podem ser apagadas:
  - `chore/claude-config`, `chore/flutter-upgrade`, `ci/github-actions`, `docs/handoff-sprint1`;
  - `feat/guest-account-link`, `feat/hive-per-user`, `feat/match-wakelock`, `feat/pt-br-arb`, `fix/timer-wall-clock`.
