# Homologação (HMG) — TurnWise Events Hub

> **Repositórios dedicados (desde ago/2026):**
> - Front: [`turnwise-hub-events`](https://github.com/jo40zinhux/turnwise-hub-events) → Vercel
> - API: [`turnwise-hub-events-api`](https://github.com/jo40zinhux/turnwise-hub-events-api) → Railway
>
> O conteúdo abaixo descreve o HUB; paths `apps/web` e `apps/api` referem-se ao monorepo legado. Prefira os repos dedicados.

Plano para subir o HUB (`apps/web` + `apps/api`) em ambiente de testes.

## Plataformas recomendadas

| Camada | Plataforma | Por quê |
|--------|------------|---------|
| **Frontend** (Angular) | **[Vercel](https://vercel.com)** | Deploy estático simples, preview por branch, HTTPS e domínio custom fáceis |
| **Backend** (NestJS) | **[Railway](https://railway.app)** | Dockerfile pronto, Postgres gerenciado no mesmo projeto, variáveis de ambiente |
| **Banco** | **Railway Postgres** | Mesmo ecossistema da API; Prisma `migrate deploy` no start (já no Dockerfile) |

### Alternativa válida

| Camada | Alternativa |
|--------|-------------|
| Front | Cloudflare Pages |
| Back + DB | Render |

### O que **não** usar para o HUB

| Serviço | Uso atual no repo |
|---------|-------------------|
| **Firebase Hosting** | Só a **landing** do app Flutter (`web-page/` → turnwise-tcg.web.app) |
| **Supabase** | Não é o banco do Events Hub (usamos Postgres + Prisma) |

### URLs sugeridas em HMG

```
https://events-hmg.turnwise.app          → Vercel (Angular)
https://api-events-hmg.turnwise.app      → Railway (NestJS)
```

(Os subdomínios são exemplo — ajuste ao domínio que tiver.)

---

## Erro OAuth Mercado Pago (`DXT40-MTF4IAXM`)

Mensagem genérica do MP na tela de autorização. Causas comuns:

| Causa | O que fazer |
|-------|-------------|
| **Rate limit** (429) | Esperar **15–30 min** após várias tentativas ou criação de usuários teste (MCP retornou `423 Locked`) |
| **App incompleta** | [Painel turnwise-hub-event](https://www.mercadopago.com.br/developers/panel/app/7352144051942861) → concluir setup / credenciais de teste |
| **`MP_CLIENT_SECRET` vazio** | Copiar **Client Secret** em Credenciais de teste → `apps/api/.env` |
| **Redirect URL divergente** | No painel e no `.env`, **mesma URL byte a byte**: `http://localhost:3000/api/mercadopago/oauth/callback` |
| **PKCE** | No painel: habilitar *Authorization code + PKCE* (o código envia `code_challenge`) |
| **Credenciais prod vs teste** | Em dev: `MP_USE_SANDBOX=true` + secret de **teste** |

Ordem sugerida agora:

1. Aguardar ~30 min (rate limit)
2. Confirmar `MP_CLIENT_SECRET` no `.env`
3. Confirmar redirect URL no painel MP
4. Habilitar PKCE na app
5. Reiniciar API e tentar **Conectar** de novo em `/app/settings`

Em **HMG**, o redirect passa a ser HTTPS:

```
https://api-events-hmg.turnwise.app/api/mercadopago/oauth/callback
```

(cadastrar essa URL **também** no painel MP — pode ter várias redirect URLs).

---

## Checklist antes do deploy HMG

### Código / config

- [ ] `apps/web/src/environments/environment.prod.ts` → `useMocks: false`
- [ ] `apiBaseUrl: 'https://api-events-hmg.<seu-dominio>/api'` (URL absoluta da API)
- [ ] `apps/api/.env` (Railway) — ver seção variáveis abaixo
- [ ] `JWT_SECRET` forte (32+ chars aleatórios)
- [ ] `ALLOW_SANDBOX_NOTIFICATIONS=false` em HMG (webhook real)
- [ ] Migration aplicada (`prisma migrate deploy` — automático no Docker)

### Mercado Pago

- [ ] App `turnwise-hub-event` — credenciais de teste ativas
- [ ] Redirect URL de **HMG** no painel
- [ ] Webhook sandbox: `https://api-events-hmg.<dominio>/api/mercadopago/webhooks` (via MCP `save_webhook` ou painel)
- [ ] Loja conectada via OAuth no ambiente HMG
- [ ] Pagamento teste Checkout Pro aprovado

### Railway (API)

1. Novo projeto → **Deploy from repo** → root `apps/api` ou Dockerfile path
2. Add **PostgreSQL** plugin → copiar `DATABASE_URL`
3. Variáveis de ambiente:

```env
PORT=3000
DATABASE_URL=<railway postgres>
JWT_SECRET=<gerar>
JWT_EXPIRES_IN=7d
FRONTEND_ORIGIN=https://events-hmg.<seu-dominio>
API_PUBLIC_URL=https://api-events-hmg.<seu-dominio>/api
ALLOW_SANDBOX_NOTIFICATIONS=false
MP_CLIENT_ID=7352144051942861
MP_CLIENT_SECRET=<secret teste ou prod>
MP_REDIRECT_URI=https://api-events-hmg.<seu-dominio>/api/mercadopago/oauth/callback
MP_USE_SANDBOX=true
```

4. Domínio custom → `api-events-hmg...`

### Vercel (Frontend)

Guia detalhado: [`docs/vercel-deploy.md`](vercel-deploy.md) · MCP: [`docs/vercel-mcp-setup.md`](vercel-mcp-setup.md)

1. Import repo → **Root Directory:** `apps/web`
2. Variáveis iniciais: `TURNWISE_USE_MOCKS=true`
3. Deploy

Ou via CLI: `./scripts/vercel-setup.sh`

### Pós-deploy

- [ ] `GET https://api.../api/health` → OK
- [ ] Login loja demo
- [ ] Conectar Mercado Pago
- [ ] Inscrição + checkout
- [ ] Webhook recebido (MCP `notifications_history`)

---

## Ordem de execução

```
1. Railway (API + Postgres) + domínio
2. Vercel (Front) + domínio + environment.prod
3. Mercado Pago (redirect + webhook HMG)
4. Seed demo (opcional): npx prisma db seed
5. Teste E2E manual
```

---

## Local enquanto HMG não sobe

- API: `npm run start:dev` (porta 3000)
- Web: `useMocks: false` + `npm start` (4200)
- MP OAuth: redirect `localhost:3000` (já documentado)
- Pagamentos: stub `/payments/checkout/:id` se webhook HTTPS indisponível
