#!/usr/bin/env bash
# Setup e deploy preview do TurnWise Events Hub no Vercel.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WEB="$ROOT/apps/web"

cd "$WEB"

echo "→ TurnWise Events — Vercel"
echo "  Root do projeto Vercel: apps/web"
echo ""

if ! command -v node >/dev/null; then
  echo "Node.js não encontrado." >&2
  exit 1
fi

echo "→ Testando build Vercel (mocks)..."
TURNWISE_USE_MOCKS=true npm run build:vercel

echo ""
echo "→ Login Vercel (abre o browser se necessário)..."
npx vercel login

echo ""
echo "→ Associando pasta apps/web ao projeto Vercel..."
npx vercel link

echo ""
echo "→ Deploy preview..."
npx vercel

echo ""
echo "Pronto. Para production: cd apps/web && npx vercel --prod"
echo "Variáveis: Vercel Dashboard → Settings → Environment Variables"
echo "  TURNWISE_USE_MOCKS=true   (deploy inicial)"
echo "  TURNWISE_API_URL=https://.../api + TURNWISE_USE_MOCKS=false (com API)"
