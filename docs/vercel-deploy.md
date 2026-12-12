# Deploy do Front — Vercel

TurnWise Events Hub (`apps/web`) no Vercel.

> **MCP Vercel:** configurado em [`.cursor/mcp.json`](../.cursor/mcp.json). Autentique em **Settings → Tools & MCP → vercel → Connect**. Guia completo: [vercel-mcp-setup.md](./vercel-mcp-setup.md).

## 1. Conectar repositório

1. [vercel.com/new](https://vercel.com/new) → Import Git Repository
2. Selecione `turnwise-tcg`
3. **Root Directory:** `apps/web` (obrigatório — monorepo)
4. Framework Preset: **Other** (o `vercel.json` define o resto)
5. Node.js: **22** (`.nvmrc`)

O Vercel detecta automaticamente:

| Campo | Valor |
|-------|--------|
| Install | `npm ci` |
| Build | `npm run build:vercel` |
| Output | `dist/turnwise-events/browser` |

## 2. Variáveis de ambiente (Vercel → Settings → Environment Variables)

### Deploy inicial (só front, mocks)

| Variável | Valor | Ambiente |
|----------|--------|----------|
| `TURNWISE_USE_MOCKS` | `true` | Production, Preview |

Sem `TURNWISE_API_URL`, o build usa mocks automaticamente.

### HMG com API (Railway)

| Variável | Valor | Ambiente |
|----------|--------|----------|
| `TURNWISE_API_URL` | `https://api-events-hmg.SEUDOMINIO.com/api` | Production |
| `TURNWISE_USE_MOCKS` | `false` | Production |
| `TURNWISE_API_URL` | `https://api-events-hmg.SEUDOMINIO.com/api` | Preview (opcional) |

Na API (Railway), configure:

```env
FRONTEND_ORIGIN=https://SEU-PROJETO.vercel.app
```

(use a URL exata do Vercel, com `https`)

## 3. Deploy via CLI (opcional)

```bash
cd apps/web
npx vercel login
npx vercel link          # associa ao projeto Vercel
npx vercel               # preview
npx vercel --prod        # production
```

Com variáveis locais para testar o build:

```bash
TURNWISE_USE_MOCKS=true npm run build:vercel
TURNWISE_API_URL=https://sua-api.com/api TURNWISE_USE_MOCKS=false npm run build:vercel
```

## 4. Verificar deploy

1. Abra a URL `*.vercel.app`
2. Home → links de eventos demo (funcionam com mocks)
3. Login loja demo: `admin@taverna-turno-extra.demo` / `demo1234`
4. Com API real: criar evento, OAuth MP, inscrição

## 5. Domínio custom (opcional)

Vercel → Project → Settings → Domains → ex.: `events-hmg.turnwise.app`

Atualize `FRONTEND_ORIGIN` na API e redirect URLs do Mercado Pago.

## 6. Troubleshooting

| Problema | Solução |
|----------|---------|
| 404 ao recarregar rota Angular | `vercel.json` rewrites já configurados |
| API CORS | `FRONTEND_ORIGIN` na API = URL exata do Vercel |
| Build usa mocks em prod | Defina `TURNWISE_API_URL` + `TURNWISE_USE_MOCKS=false` |
| `environment.prod.ts` alterado no build | Normal — é regenerado por `write-build-env.mjs`; não commitar diff de deploy |

## Arquivos relevantes

- [`apps/web/vercel.json`](../apps/web/vercel.json)
- [`apps/web/scripts/write-build-env.mjs`](../apps/web/scripts/write-build-env.mjs)
- [`docs/hmg-deploy.md`](hmg-deploy.md) — visão completa HMG
