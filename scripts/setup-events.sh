#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> TurnWise Events — setup API + Web"
echo

bash "$ROOT/apps/api/scripts/setup.sh"

echo
echo "==> Instalando dependências do frontend..."
npm --prefix "$ROOT/apps/web" ci

echo
echo "Pronto. Inicie em dois terminais:"
echo "  cd apps/api && npm run start:dev"
echo "  cd apps/web && npm start"
echo
echo "Abra http://localhost:4200"
echo
echo "Lojas demo (senha: demo1234):"
node -e "
const data = require('$ROOT/apps/demo-stores.json');
for (const store of data.stores) {
  console.log('  -', store.name + ':', store.adminEmail);
}
console.log('  - Jogadora: ana@player.demo');
"
