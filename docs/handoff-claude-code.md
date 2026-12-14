# Handoff — TurnWise TCG (atualizado em 13/12/2026)

Leia este arquivo inteiro e o `CLAUDE.md` antes de começar. Ele resume o que já foi feito, as decisões tomadas e o que vem a seguir, na ordem.

**A partir daqui o trabalho segue no Mac** (até agora era no Windows). Comece pela seção "Primeira sessão no Mac".

Material de apoio (para humanos): Doc "TurnWise TCG — Revisão de Produto, Roadmap e Plano de Publicação" e Whiteboard "TurnWise — Bloqueios, Preocupações e Próximos Passos".

## Primeira sessão no Mac

1. **Mergear o PR #14** (upgrades de pacotes), se ainda estiver aberto, e atualizar a `main` local (`git pull`).
2. **Ambiente:**
   - Flutter global **3.50.3** (Dart 3.14.3), **sem FVM**. Confira com `flutter --version` e `flutter doctor -v`.
   - **JDK 21** para o Android. No Windows, o Flutter usava o JDK 17 e o `flutter build apk --release` quebrava no `lintVitalAnalyzeRelease` (`NoSuchMethodError: List.removeLast`, que é API do Java 21). Se o `flutter doctor -v` mostrar outro JDK, aponte com `flutter config --jdk-dir <caminho do JDK 21>`.
   - Xcode e CocoaPods atualizados.
   - `gh` autenticado (`gh auth status`).
3. **Dependências e iOS:**
   - `flutter pub get`.
   - `cd ios && pod install --repo-update`. O `Podfile.lock` está **desatualizado** depois dos upgrades de Firebase e `sign_in_with_apple` do PR #14.
   - Commitar o `ios/Podfile.lock` atualizado.
4. **Arquivos locais que não estão no Git** (copiar com segurança, nunca por chat):
   - `android/key.properties` e o keystore de upload, para o build de release Android.
   - `ios/Runner/GoogleService-Info.plist` e `android/app/google-services.json` já estão versionados.
5. **Validar o que ficou pendente no Windows:**
   - `flutter build ios` (e rodar no iPhone);
   - `flutter build apk --release` assinado (fecha a validação do item 7, PR #11);
   - o smoke test no aparelho (veja "Próximos passos").

## Estado atual

`main` em `1801296` (PR #13). O **PR #14 está aberto** com os upgrades de pacotes. Os números abaixo valem para a `main` com o PR #14.

- **Flutter 3.50.3** (Dart 3.14.3), instalação global, **sem FVM**.
- **Android:** Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20 com **Kotlin embutido do AGP** (`android.builtInKotlin=true`), `minSdk` 24, `targetSdk`/`compileSdk` 36. iOS: deployment target 15.0.
- **Pacotes principais:**

  | Pacote | Versão |
  |---|---|
  | `flutter_riverpod` | 3.5.0 |
  | `go_router` | 18.2.0 |
  | `google_sign_in` | 7.2.0 |
  | `firebase_core` / `firebase_auth` / `cloud_firestore` | 5.2.0 / 7.1.0 / 7.2.0 |
  | `firebase_analytics` / `firebase_crashlytics` | 13.1.0 / 6.1.0 |
  | `sign_in_with_apple` | 8.2.0 |
  | Firebase BoM (Android) | 35.2.0 |

- **`flutter analyze`:** 0 erros e 0 warnings, com **151 infos**:
  - 116 de `package:flutter/material.dart` obsoleto (o Flutter recomenda `material_ui`);
  - 1 de `GlobalMaterialLocalizations` no código gerado de l10n e 1 de `axisAlignment` em `learning_section_card.dart` (os dois saem junto com o `material_ui`);
  - 33 de `prefer_const`.
- **`flutter test`:** **448 testes** passando.
- **CI** (`.github/workflows/flutter-ci.yml`): roda em cada PR e em todo push na `main`.
  - Passos: `dart format --set-exit-if-changed lib test` → `flutter analyze --no-fatal-infos` → `flutter test`.
  - **Não faz build** Android nem iOS.
  - **Não roda** quando o PR só muda `**.md`, `apps/**` ou `web-page/**` (`paths-ignore`).
- **Textos:** pt-BR via ARB (`lib/l10n/app_pt.arb`; código gerado e versionado em `lib/l10n/generated/`). Nenhum texto fixo no código.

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
- **Upgrades que quebram API foram juntos num PR só (#14)**, porque foram validados em conjunto.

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
| — | Handoff | #9, #10 | Estado do Sprint 1 e correções |
| 7 | Assinatura de release | #11 | Sem `key.properties`, o build de release falha em `validateReleaseSigning` (antes assinava com a chave debug). Debug e profile não mudam |
| — | Learn no ARB | #12 | 9 chaves (`learn*`, `commonClose`), plural ICU em "N tópicos" |
| 8 | `withOpacity` → `withValues`, `onPopInvoked` → `onPopInvokedWithResult` | #13 | 74 + 1 ocorrências; analyze 226 → 151 infos |
| 8 | Upgrades de pacotes | **#14 (aberto)** | `google_sign_in` 7, Riverpod 3, `go_router` 18, Kotlin embutido + Firebase 5/7/13/6 e `sign_in_with_apple` 8 |

## Próximos passos (em ordem; um PR por item)

### Fechar o Sprint 1

1. **Setup do Mac** (seção acima), incluindo o `pod install` e o build iOS.
2. **Smoke test num aparelho de verdade** (Android e iPhone). Tudo até aqui só foi validado com testes automatizados e build debug Android:
   - **Google** no Android (agora via Credential Manager): login novo, cancelar o seletor e sair.
   - **Apple** no iPhone: primeiro login (pede nome e e-mail), segundo login, cancelamento. No Android também, se for usado.
   - **Convidado:** vincular uma conta nova e uma já existente, e sair. O banner deve sumir e a navegação não deve reiniciar.
   - **Troca de conta:** o histórico e as conquistas da conta certa devem aparecer.
   - **Partida com a tela bloqueada e em segundo plano:** timer correto, wakelock e banner de retomar.
   - **Modo avião:** o erro aparece uma vez só, sem piscar, e "Tentar novamente" funciona.
   - **Navegação:** cold start (login, onboarding ou home), Learn e voltar, resumo da partida e voltar para a Home.
   - **Visual:** bordas e fundos translúcidos iguais a antes do `withValues`.
   - **Firebase:** crash de teste no Crashlytics, eventos no DebugView do Analytics, leitura e escrita no Firestore.
3. **Build de release Android assinado**, com o JDK 21. Fecha a validação do item 7.
4. **`material.dart` → `material_ui`** (116 infos), incluindo o `axisAlignment` em `learning_section_card.dart` (trocar por `alignment` muda a semântica: conferir) e o `GlobalMaterialLocalizations`.
5. **Zerar os 33 `prefer_const`** e então **remover `--no-fatal-infos`** do CI.
6. **Considerar build no CI** (pelo menos `flutter build apk --debug`): hoje uma quebra de Gradle ou de plugin nativo passa pelo CI.

### Sprint 2 — conformidade com as lojas

- **Excluir conta dentro do app:** Auth + `users/{uid}` com subcoleções + revogar o token da Apple. Também uma página web de exclusão.
  - Para revogar o token da Apple, o app precisa guardar o `authorizationCode` do Sign in with Apple. Hoje o `_signInWithAppleNative` descarta esse valor.
- **Política de privacidade e termos**, com link no app.
- `ios/Runner/PrivacyInfo.xcprivacy`.
- **Aviso de que o app não é afiliado aos TCGs.**
- **Nome "TurnWise"** no lugar de "TW TCG":
  - Android: `android:label` em `android/app/src/main/AndroidManifest.xml`;
  - iOS: `CFBundleDisplayName` em `ios/Runner/Info.plist` (é ele que mostra "TW TCG"; o `CFBundleName` hoje é `turnwise_tcg`).
- **E-mail de suporte próprio.**
- **Tela Sobre:** versão, licenças e links legais.

### Sprint 3 e depois

- **Sprint 3:** RevenueCat + paywall Pro, AdMob + UMP fora da partida, Remote Config para flags, materiais de loja e envio.
- **v1.2:** decks, oponente/matchup, estatísticas avançadas, card de compartilhamento, mais conquistas.
- **v1.3:** regras remotas + reportar regra, modo mesa, ferramentas, notas, exportar, en/es.
- **v2.0:** integração com o TurnWise Events.

## Pontos técnicos para não quebrar

- **Roteador × auth.** O `routerProvider` (`lib/core/router/app_router.dart`) recria o `GoRouter` sempre que `authStateProvider` muda.
  - Para a interface do convidado, use `authUserProvider`/`isGuestProvider` (stream `userChanges`), que percebem o vínculo sem recriar o roteador.
  - `AuthUser` tem `==` por `uid` + `isAnonymous`. No Riverpod 3 todos os providers filtram por `==`, então emissões repetidas do mesmo usuário não recriam o roteador.
- **Ações que trocam de conta** (`GuestAccountActions`) usam o `ProviderContainer` do app, porque a tela que começou a ação é descartada no meio dela.
- **Riverpod 3.**
  - `StateNotifier`, `StateNotifierProvider` e `StateProvider` vêm de `package:flutter_riverpod/legacy.dart`. Código novo deve usar `Notifier`/`AsyncNotifier`.
  - Use `.value` (o antigo `valueOrNull`): devolve o valor anterior ou `null` em loading e erro, sem lançar exceção.
  - O **retry automático está desligado** no `ProviderScope` de `lib/main.dart`, para manter o erro fixo com "Tentar novamente". Não remover sem rever a UX de erro.
  - Usar um `Ref` depois do dispose lança exceção. Cheque `ref.mounted` em código que roda depois de um `await` ou no `dispose` (exemplo: `MatchSessionPersistCoordinator`).
  - Em testes, `Override` vem de `package:flutter_riverpod/misc.dart`.
- **Google Sign-In 7.** Sempre obtenha a instância com `await GoogleSignInGateway.ready()`: o `initialize` tem que rodar uma única vez antes de qualquer chamada, inclusive `signOut`. O cancelamento chega como `GoogleSignInException` com `code == canceled`. Só o `idToken` vai para o Firebase.
- **Kotlin embutido.** Mantenha `android.builtInKotlin=true` explícito em `android/gradle.properties`: se a linha sumir, o Flutter recoloca `false`. Não reaplique o plugin `kotlin-android` no app.
- **Assinatura de release.** Sem `android/key.properties`, o build de release falha de propósito em `validateReleaseSigning`. Nunca leia o `key.properties` nem o keystore.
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
  - quando mexer em Gradle, plugins nativos ou dependências, rode também `flutter build apk --debug` e `flutter build ios --no-codesign`;
  - diga como testar no aparelho.
- **Commit, push e PR só com pedido explícito.**
- Nunca usar `--no-verify`, `push --force` ou `reset --hard`.
- **GitHub:** repositório `jo40zinhux/turnwise-tcg`, via `gh`.
- **PRs:** um PR por item, **a partir da `main`**. Evite PRs empilhados: no Sprint 1, eles foram mergeados cada um na branch de baixo e não chegaram à `main`.
- **Limpeza pendente:** branches remotas já mergeadas que podem ser apagadas:
  - `chore/claude-config`, `chore/flutter-upgrade`, `ci/github-actions`;
  - `docs/handoff-fixes`, `docs/handoff-sprint1`;
  - `feat/guest-account-link`, `feat/hive-per-user`, `feat/learn-arb`, `feat/match-wakelock`, `feat/pt-br-arb`;
  - `fix/release-signing`, `fix/timer-wall-clock`, `refactor/color-with-values`;
  - depois dos merges: `chore/package-upgrades` e `docs/handoff-mac`.
