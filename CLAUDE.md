<!-- gerado por cursor2claude: edite à vontade; rodar o conversor de novo não sobrescreve se você remover esta linha -->
# turnwise-tcg

- Contexto de produto/design: `PRODUCT.md` (leia antes de trabalho visual)
- Contexto de produto/design: `DESIGN.md` (leia antes de trabalho visual)

## Comandos

- Dependências: `flutter pub get`
- Análise estática: `flutter analyze`
- Testes: `flutter test`
- Formatação: `dart format lib test`
- Flutter global (sem FVM), estável mais recente; mínimo de SDK em `environment` do `pubspec.yaml`

## Regras (migradas de `.cursor/rules`)

Sob demanda, como skills (Claude carrega pela descrição; você pode chamar com `/nome`): `engineering-review`, `feature-engineer`, `qa-engineering`, `technical-feature-analysis`, `ui-ux-layout-planner`, `ui-ux-reviewer`.

## Skills e comandos

- `/impeccable` — Use when the user wants to design, redesign, shape, critique, audit, polish, clarify, distill, harden, optimize, adapt, animate, colorize, extract, or otherwise

## Como trabalhar aqui

- Antes de criar código, procure implementações parecidas no repositório e reutilize o que existe.
- Ao terminar uma mudança, rode a análise/testes relevantes da seção Comandos e informe o resultado real (nunca invente).
- Arquivos editados são formatados automaticamente por hook (`.claude/hooks/format-on-edit.mjs`).
- `.env`, keystores e chaves estão bloqueados para leitura em `.claude/settings.json`; não peça nem exponha segredos.

