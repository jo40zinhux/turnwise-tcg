# Vercel MCP — Cursor + TurnWise Events

Integração oficial do [Vercel MCP](https://vercel.com/docs/agent-resources/vercel-mcp) para gerenciar deploys, logs e variáveis de ambiente pelo Agent do Cursor.

## 1. Configuração já no repositório

O projeto inclui o servidor em [`.cursor/mcp.json`](../.cursor/mcp.json):

```json
{
  "mcpServers": {
    "vercel": {
      "url": "https://mcp.vercel.com"
    }
  }
}
```

Isso é compartilhado com o time via git. Cada pessoa autoriza com a **própria** conta Vercel (OAuth).

## 2. Autenticar no Cursor (obrigatório)

**Status nesta sessão:** MCP **autenticado** na conta Vercel (team **cubit** / `cubit1`).

Se precisar reconectar:

1. **Reload Window** no Cursor (`Cmd+Shift+P` → *Developer: Reload Window*)
2. Abra **Settings → Tools & MCP** (ou *Customize → MCPs*)
3. Localize **vercel** — deve aparecer **Needs login** / **Connect**
4. Clique e complete o login OAuth na Vercel
5. Confirme que o status fica **Connected** (não *loading*)

> Se o botão **Open** não reabrir o Cursor após login, clique em **Yes** na pergunta sobre URL Handler e tente de novo ([issue conhecida](https://github.com/cursor/cursor/issues/3623)).

## 2b. Conectar GitHub na Vercel (para deploy via Git)

O MCP tentou criar o projeto `turnwise-events` ligado a `jo40zinhux/turnwise-tcg`, mas a Vercel ainda **não tem GitHub conectado**:

1. [Vercel → Account → Login Connections](https://vercel.com/account/settings/authentication)
2. Conecte **GitHub** e autorize o repositório `turnwise-tcg`
3. Faça **push** de `apps/web/vercel.json`, `build:vercel` e docs para `main`
4. No chat, peça: *“Crie o projeto Vercel turnwise-events com root apps/web”* (o Agent usa `create_git_project`)

Enquanto o GitHub não estiver ligado, use deploy manual: `./scripts/vercel-setup.sh` ou import no [vercel.com/new](https://vercel.com/new).

## 3. MCP escopado ao projeto (opcional)

Depois de linkar o app no Vercel (`apps/web/.vercel/project.json`), use a URL por projeto:

```json
{
  "mcpServers": {
    "vercel": {
      "url": "https://mcp.vercel.com/<team>/<project>"
    }
  }
}
```

Ou via CLI (com login Vercel feito):

```bash
cd apps/web
npx vercel login
npx vercel link
npx vercel mcp --clients Cursor --project
```

## 4. O que o Agent pode fazer (após auth)

| Área | Exemplos |
|------|----------|
| Docs | Buscar documentação Vercel |
| Projetos | Listar, inspecionar config |
| Deploys | Criar preview/production, ver status |
| Logs | Analisar build/runtime |
| Env vars | Sugerir/ajustar variáveis no dashboard |

Peça no chat, por exemplo:

- *“Liste meus projetos Vercel”*
- *“Faça deploy preview do TurnWise Events”*
- *“Configure `TURNWISE_USE_MOCKS=true` no projeto”*

## 5. Deploy manual (alternativa ao MCP)

```bash
./scripts/vercel-setup.sh
# ou
cd apps/web && npx vercel login && npx vercel link && npx vercel --prod
```

Ver [vercel-deploy.md](./vercel-deploy.md) para Root Directory (`apps/web`), variáveis e checklist HMG.

## 6. Variáveis iniciais (Dashboard ou MCP)

| Variável | Valor | Quando |
|----------|--------|--------|
| `TURNWISE_USE_MOCKS` | `true` | Deploy inicial (sem API) |
| `TURNWISE_API_URL` | `https://…/api` | Com API Railway |
| `TURNWISE_USE_MOCKS` | `false` | Com API Railway |

Build local de validação:

```bash
cd apps/web
TURNWISE_USE_MOCKS=true npm run build:vercel
```

## 7. Arquivos relacionados

- [`apps/web/vercel.json`](../apps/web/vercel.json) — build, SPA rewrites, cache
- [`apps/web/scripts/write-build-env.mjs`](../apps/web/scripts/write-build-env.mjs) — env no build
- [`scripts/vercel-setup.sh`](../scripts/vercel-setup.sh) — login + link + preview
- [`docs/hmg-deploy.md`](./hmg-deploy.md) — visão HMG completa
