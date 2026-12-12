# TurnWise Events (Web)

Plataforma web de inscrições e gestão de participantes para eventos TCG.

Frontend Angular em `apps/web`. Backend NestJS em `apps/api`.

Requisito: Node.js 22 (`apps/web/.nvmrc`).

## Rodar (mocks)

```bash
cd apps/web
npm install
npm start
```

Abre `http://localhost:4200`. Com `environment.useMocks: true` não precisa da API.

## Deploy (Vercel)

Guia completo: [`docs/vercel-deploy.md`](../../docs/vercel-deploy.md)

Resumo: importe o repo no Vercel com **Root Directory = `apps/web`**. Variáveis:

- `TURNWISE_USE_MOCKS=true` — deploy inicial com mocks
- `TURNWISE_API_URL=https://.../api` + `TURNWISE_USE_MOCKS=false` — com API Railway

## Rodar com API real (Windows e macOS)

1. Suba o backend com Docker + Postgres — `apps/api/README.md` (`setup.ps1` no Windows, `setup.sh` no macOS).
2. Em `src/environments/environment.ts`, `useMocks: false`.
3. `npm start` — o proxy envia `/api` para `http://localhost:3000`.

Contas demo (mock e seed da API):

- Loja: `admin@taverna-turno-extra.demo` / `demo1234`
- Loja: `admin@ehpow-nerd.demo` / `demo1234`
- Jogador: `ana@player.demo` / `demo1234`

Eventos públicos:

- `/events/arena-nexus/11111111-1111-4111-8111-111111111111` — Mercado Pago
- `/events/dragao-de-aco/22222222-2222-4222-8222-222222222222` — lotado + waitlist
- `/events/arena-nexus/33333333-3333-4333-8333-333333333333` — pagamento no local

## Testes

```bash
npx playwright install chromium
npm run e2e
```

Os e2e atuais usam o mock. Contra a API, rode o seed e ligue `useMocks: false`.

## Arquitetura

UI → services → `API_CLIENT` → `MockApiClient` ou `HttpApiClient`.

Troca: `environment.useMocks`.
