# Handoff — Revisão de produto e Sprint 1 (08/12/2026)

Contexto trazido de uma conversa no app do Claude. Leia este arquivo inteiro antes de começar.
Material de apoio (para humanos): Doc "TurnWise TCG — Revisão de Produto, Roadmap e Plano de Publicação"
e Whiteboard "TurnWise — Bloqueios, Preocupações e Próximos Passos" (links no histórico do Claude).

## Estado validado (Windows, 08/12)

- `flutter analyze`: 0 erros, 0 warnings, 100 infos (~70 `withOpacity` obsoleto, 1 `onPopInvoked`, ~29 `prefer_const_constructors`).
- `flutter test`: 363 testes passando.
- Flutter: FVM removido em 11/12; o projeto usa o Flutter global (estável mais recente).

## Decisões já tomadas

- Contas de desenvolvedor (Apple e Google) são **pessoais** → teste fechado na Play obrigatório: 12 testers por 14 dias seguidos antes de pedir produção. Começar a recrutar testers já.
- **Pode atualizar o Flutter** e dependências.
- Monetização: freemium + assinatura **TurnWise Pro** via billing das lojas (RevenueCat). Anúncios (AdMob + UMP) só fora da tela de partida. Mercado Pago **não** entra no app.
- `apps/web` e `apps/api` (TurnWise Events) estão no mesmo repo mas são outro produto: não mexer neles no Sprint 1; planejar separação.
- Público principal: Brasil → textos em **pt-BR** (hoje estão em pt-PT).

## Sprint 1 — bugs, CI e upgrade (fazer nesta ordem, um PR por item)

1. **Wakelock na partida.** Não há wakelock em `lib/`. Adicionar `wakelock_plus`, ativar só na tela de partida (`lib/features/match/presentation/match_screen.dart`), desligar ao sair; opção em Configurações.
2. **Timer baseado em relógio.** `lib/features/timer/presentation/providers/match_timer_providers.dart` usa `Timer.periodic` e `match_timer_engine.dart` soma +1 por tick → para em segundo plano. Guardar `startedAt`/pausas e calcular o decorrido por `DateTime.now()`; o tick só redesenha. Cobrir com testes (inclusive retomar sessão persistida).
3. **Dados por usuário no Hive.** `lib/features/match_history/data/hive_initializer.dart` abre caixas fixas (`match_history`, `achievements`) e `signOut()` em `lib/features/auth/data/firebase_auth_repository.dart` não limpa nada → contas diferentes no mesmo aparelho misturam dados. Caixas com sufixo do `uid` (ou limpar após sync confirmado) e migração dos dados atuais.
4. **Convidado ao sair.** Em `lib/features/settings/presentation/settings_screen.dart`, se o usuário for anônimo: avisar que perde o histórico e oferecer vincular Google/Apple antes.
5. **`credential-already-in-use`.** Em `_signInOrLink` (`firebase_auth_repository.dart`), quando o link falhar por conta existente: entrar na conta existente e mesclar os dados locais do convidado.
6. **CI.** GitHub Actions com `flutter analyze` e `flutter test` em cada PR (não há `.github/`).
7. **Assinatura de release.** `android/app/build.gradle` cai para assinatura debug se `key.properties` não existir → falhar o build de release nesse caso. Não ler keystore nem `key.properties`.
8. **Upgrade.** Flutter estável mais recente (Flutter global, sem FVM), `targetSdk = 36` em `android/app/build.gradle` (Play exige API 36 para apps novos), Firebase; depois `google_sign_in` 7 (API de login muda), `flutter_riverpod` 3, `go_router` 18. Trocar `withOpacity` → `withValues` e `onPopInvoked` → `onPopInvokedWithResult`. Rodar analyze + test a cada passo.

## Sprint 2 — conformidade com as lojas (próximo)

Excluir conta no app (Auth + `users/{uid}` com subcoleções + revogar token Apple) e página web de exclusão; política de privacidade e termos com link no app; `ios/Runner/PrivacyInfo.xcprivacy`; aviso de não afiliação aos TCGs; nome "TurnWise" no lugar de "TW TCG" (AndroidManifest, Info.plist, `CFBundleName`); e-mail de suporte próprio; remover toggle "Sons (em breve)"; textos em ARB com pt-BR; tela Sobre (versão, licenças, links legais).

## Sprint 3 e depois

Sprint 3: RevenueCat + paywall Pro, AdMob + UMP fora da partida, Remote Config para flags, materiais de loja, envio. v1.2: decks, oponente/matchup, estatísticas avançadas, card de compartilhamento, mais conquistas. v1.3: regras remotas + reportar regra, modo mesa, ferramentas, notas, exportar, en/es. v2.0: integrar com TurnWise Events.

## Como trabalhar

- Siga o `CLAUDE.md` (comandos via `flutter …`, reutilizar padrões existentes, informar resultados reais de analyze/test).
- Clean Architecture por feature (`presentation → domain → data`), Riverpod. Skills úteis: `feature-engineer`, `engineering-review`, `qa-engineering`.
- Commits e pushes só com confirmação.
