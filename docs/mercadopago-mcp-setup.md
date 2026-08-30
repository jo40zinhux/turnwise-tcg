# Mercado Pago — TurnWise Events Hub

## Aplicação configurada

| Campo | Valor |
|-------|--------|
| Nome | `turnwise-hub-event` |
| App ID / Client ID | `7352144051942861` |
| Painel | [Abrir no Mercado Pago](https://www.mercadopago.com.br/developers/panel/app/7352144051942861) |
| Produto | Checkout Pro |
| Modelo | Marketplace OAuth (cada loja conecta a própria conta) |

## Passo que falta (manual no painel)

O MCP retornou credenciais de **produção ainda não ativadas**. Para OAuth funcionar, você precisa do **Client Secret**:

1. Abra o [painel da app](https://www.mercadopago.com.br/developers/panel/app/7352144051942861)
2. Em **Credenciais de teste** (ou produção, quando ativar), copie o **Client Secret**
3. Cole em `apps/api/.env`:

```env
MP_CLIENT_ID=7352144051942861
MP_CLIENT_SECRET=<cole aqui>
```

4. Em **Detalhes da aplicação → URLs de redirecionamento**, adicione **exatamente**:

```
http://localhost:3000/api/mercadopago/oauth/callback
```

5. Habilite **Authorization code + PKCE** se a opção existir no painel.

> **Nunca** commite o `MP_CLIENT_SECRET` no git.

## Fluxo local

```bash
# API
cd apps/api && npm run start:dev

# Web (useMocks: false)
cd apps/web && npm start
```

1. Login loja demo → **Configurações** → **Conectar conta Mercado Pago**
2. Autorize com sua conta MP (ou usuário teste vendedor)
3. Crie evento com pagamento online → inscreva jogador → **Pagar com Mercado Pago**

## Webhooks

- Endpoint implementado: `POST /api/mercadopago/webhooks`
- Em **localhost**, o MP exige URL **HTTPS pública** para webhooks no painel.
- Opções:
  - **Dev:** continuar com stub `/payments/checkout/:id` + `ALLOW_SANDBOX_NOTIFICATIONS=true`
  - **Homolog:** ngrok/cloudflare tunnel → configurar via MCP `save_webhook` ou painel

Exemplo ngrok:

```bash
ngrok http 3000
# callback_sandbox: https://xxxx.ngrok-free.app/api/mercadopago/webhooks
```

## MCP conectado — tools úteis

| Tool | Uso |
|------|-----|
| `application_list` | Listar apps |
| `get_credentials` | Ver credenciais teste/prod |
| `save_webhook` | Configurar URL de notificação (HTTPS) |
| `create_test_user` | Criar vendedor/comprador teste |
| `search_documentation` | Consultar docs Checkout Pro / OAuth |
| `quality_checklist` | Itens pendentes na integração |

## Usuário teste vendedor (sandbox)

Criado via MCP para simular loja:

- **User ID:** `3650499962`
- **Nickname:** `TESTUSER6079814854660631319`
- Credenciais completas: [painel test users](https://www.mercadopago.com.br/developers/panel/app/6976463205131838/test-users)

Use essa conta MP para conectar uma loja demo em `/app/settings` durante testes.

## Checklist homolog

- [ ] `MP_CLIENT_SECRET` no `.env`
- [ ] Redirect URL no painel MP
- [ ] Loja conectada via OAuth em `/app/settings`
- [ ] Pagamento teste Checkout Pro aprovado
- [ ] Webhook HTTPS (ou stub em dev)
- [ ] `environment.prod.ts` → `useMocks: false` no deploy
