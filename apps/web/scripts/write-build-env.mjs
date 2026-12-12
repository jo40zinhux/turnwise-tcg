import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const target = path.join(__dirname, '../src/environments/environment.prod.ts');

const apiBaseUrl = process.env.TURNWISE_API_URL?.trim() || '/api';

let useMocks;
if (process.env.TURNWISE_USE_MOCKS === 'true') {
  useMocks = true;
} else if (process.env.TURNWISE_USE_MOCKS === 'false') {
  useMocks = false;
} else {
  // Sem URL da API → mocks (deploy inicial). Com URL → API real.
  useMocks = !process.env.TURNWISE_API_URL?.trim();
}

const contents = `// Gerado por scripts/write-build-env.mjs — não editar manualmente no deploy.
export const environment = {
  production: true,
  useMocks: ${useMocks},
  apiBaseUrl: '${apiBaseUrl.replace(/'/g, "\\'")}',
  appName: 'TurnWise Events',
};
`;

fs.writeFileSync(target, contents, 'utf8');
console.log(
  `[build-env] useMocks=${useMocks} apiBaseUrl=${apiBaseUrl}`,
);
