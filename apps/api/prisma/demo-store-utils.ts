import * as fs from 'fs';
import * as path from 'path';

export type DemoStoreRecord = {
  id: string;
  name: string;
  slug: string;
  city: string;
  state: string;
  locationName: string;
  address: string;
  phone: string;
  whatsapp: string;
  adminEmail: string;
  adminFullName: string;
  adminDisplayName: string;
  refundEnabled?: boolean;
  refundFeePercent?: number;
  refundNote?: string;
};

export type DemoStoresFile = {
  defaultPassword: string;
  stores: DemoStoreRecord[];
};

const DEMO_STORES_PATH = path.join(__dirname, '../../demo-stores.json');
const DEMO_STORES_MOCK_PATH = path.join(
  __dirname,
  '../../web/src/app/core/api/mock/demo-stores.json',
);

export function phoneToWhatsapp(phone: string): string {
  const digits = phone.replace(/\D/g, '');
  return digits.startsWith('55') ? digits : `55${digits}`;
}

export function slugify(value: string): string {
  return value
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
}

export function storeIdFromSlug(slug: string): string {
  return `store_${slug.replace(/-/g, '_')}`;
}

export function userIdFromSlug(slug: string): string {
  return `user_${slug.replace(/-/g, '_')}_admin`;
}

export function memberIdFromSlug(slug: string): string {
  return `mem_${slug.replace(/-/g, '_')}`;
}

export function adminEmailFromSlug(slug: string): string {
  return `admin@${slug}.demo`;
}

export function readDemoStoresFile(): DemoStoresFile {
  return JSON.parse(fs.readFileSync(DEMO_STORES_PATH, 'utf8')) as DemoStoresFile;
}

export function writeDemoStoresFile(data: DemoStoresFile): void {
  const payload = `${JSON.stringify(data, null, 2)}\n`;
  fs.writeFileSync(DEMO_STORES_PATH, payload, 'utf8');
  fs.writeFileSync(DEMO_STORES_MOCK_PATH, payload, 'utf8');
}

export function buildStoreRecord(input: {
  name: string;
  slug: string;
  city: string;
  state: string;
  address: string;
  phone: string;
  locationName?: string;
  adminFullName?: string;
  adminDisplayName?: string;
  refundEnabled?: boolean;
  refundFeePercent?: number;
  refundNote?: string;
}): DemoStoreRecord {
  const slug = slugify(input.slug || input.name);
  return {
    id: storeIdFromSlug(slug),
    name: input.name.trim(),
    slug,
    city: input.city.trim(),
    state: input.state.trim().toUpperCase(),
    locationName: (input.locationName ?? input.name).trim(),
    address: input.address.trim(),
    phone: input.phone.trim(),
    whatsapp: phoneToWhatsapp(input.phone),
    adminEmail: adminEmailFromSlug(slug),
    adminFullName: (input.adminFullName ?? `Admin ${input.name}`).trim(),
    adminDisplayName: (input.adminDisplayName ?? 'Admin').trim(),
    refundEnabled: input.refundEnabled ?? true,
    refundFeePercent: input.refundFeePercent ?? 20,
    refundNote:
      input.refundNote ??
      'Reembolso somente via WhatsApp da loja, após pagamento aprovado no Mercado Pago.',
  };
}

export function listPendingAfterStoreAdd(store: DemoStoreRecord): string[] {
  const pending = [
    'Criar pelo menos 1 evento demo no painel da loja (/app) ou adicionar no prisma/seed.ts',
    'Opcional: link público na home (apps/web/src/app/features/auth/home.page.ts)',
    'Opcional: credencial nos e2e (apps/web/e2e/helpers.ts) se for loja de teste',
  ];

  if (!fs.existsSync(DEMO_STORES_MOCK_PATH)) {
    pending.unshift(
      'Sincronizar mock Angular: apps/web/src/app/core/api/mock/demo-stores.json',
    );
  }

  return pending;
}
