import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcrypt';
import * as fs from 'fs';
import {
  buildStoreRecord,
  listPendingAfterStoreAdd,
  readDemoStoresFile,
  slugify,
  userIdFromSlug,
  memberIdFromSlug,
  writeDemoStoresFile,
  type DemoStoreRecord,
} from '../prisma/demo-store-utils';

const prisma = new PrismaClient();

type ParsedStoreInput = {
  name: string;
  slug: string;
  city: string;
  state: string;
  address: string;
  phone: string;
  locationName?: string;
  adminFullName?: string;
  adminDisplayName?: string;
};

function usage(): never {
  console.log(`Uso:

  npm run store:add -- \\
    --name "Taverna Turno Extra" \\
    --slug taverna-turno-extra \\
    --city "São Leopoldo" \\
    --state RS \\
    --address "R. Bento Gonçalves, 1382 - Centro, São Leopoldo - RS, 93010-220" \\
    --phone "(51) 98973-3515"

  npm run store:add -- --file loja.txt
  npm run store:add -- --list

Formato do arquivo (--file), um bloco por loja:

name: Taverna Turno Extra
slug: taverna-turno-extra
city: São Leopoldo
state: RS
address: R. Bento Gonçalves, 1382 - Centro, São Leopoldo - RS, 93010-220
phone: (51) 98973-3515
---
name: Ehpow Nerd
slug: ehpow-nerd
city: Esteio
state: RS
address: R. Dom Pedro, 547 - Liberdade, Esteio - RS, 93265-141
phone: (51) 98135-5436

Conta admin criada automaticamente: admin@<slug>.demo / demo1234
`);
  process.exit(1);
}

function parseArgs(argv: string[]): ParsedStoreInput[] {
  if (argv.includes('--help') || argv.includes('-h')) {
    usage();
  }

  if (argv.includes('--list')) {
    const file = readDemoStoresFile();
    console.log('Lojas em apps/demo-stores.json:\n');
    for (const store of file.stores) {
      console.log(`- ${store.name} (${store.slug})`);
      console.log(`  login: ${store.adminEmail} / ${file.defaultPassword}`);
      console.log(`  endereco: ${store.address}`);
      console.log(`  telefone: ${store.phone}`);
      console.log('');
    }
    process.exit(0);
  }

  const fileIndex = argv.indexOf('--file');
  if (fileIndex >= 0) {
    const filePath = argv[fileIndex + 1];
    if (!filePath) {
      usage();
    }
    return parseStoreFile(fs.readFileSync(filePath, 'utf8'));
  }

  const get = (flag: string): string | undefined => {
    const index = argv.indexOf(flag);
    return index >= 0 ? argv[index + 1] : undefined;
  };

  const name = get('--name');
  const slug = get('--slug');
  const city = get('--city');
  const state = get('--state');
  const address = get('--address');
  const phone = get('--phone');

  if (!name || !city || !state || !address || !phone) {
    usage();
  }

  return [
    {
      name,
      slug: slug ?? slugify(name),
      city,
      state,
      address,
      phone,
      locationName: get('--location-name'),
      adminFullName: get('--admin-name'),
      adminDisplayName: get('--admin-display-name'),
    },
  ];
}

function parseStoreFile(raw: string): ParsedStoreInput[] {
  return raw
    .split(/^---$/m)
    .map((block) => block.trim())
    .filter(Boolean)
    .map((block) => {
      const values = new Map<string, string>();
      for (const line of block.split('\n')) {
        const match = line.match(/^([^:]+):\s*(.+)$/);
        if (match) {
          values.set(match[1].trim().toLowerCase(), match[2].trim());
        }
      }

      const name = values.get('name');
      const city = values.get('city');
      const state = values.get('state');
      const address = values.get('address');
      const phone = values.get('phone');
      if (!name || !city || !state || !address || !phone) {
        throw new Error(
          `Bloco incompleto. Campos obrigatórios: name, city, state, address, phone.\n${block}`,
        );
      }

      return {
        name,
        slug: values.get('slug') ?? slugify(name),
        city,
        state,
        address,
        phone,
        locationName: values.get('locationname') ?? values.get('location'),
        adminFullName: values.get('adminname') ?? values.get('admin-full-name'),
        adminDisplayName: values.get('admindisplayname'),
      };
    });
}

async function upsertStore(store: DemoStoreRecord, password: string): Promise<void> {
  const passwordHash = await bcrypt.hash(password, 10);
  const termsAt = new Date('2026-01-10T12:00:00.000Z');
  const userId = userIdFromSlug(store.slug);
  const memberId = memberIdFromSlug(store.slug);

  await prisma.store.upsert({
    where: { id: store.id },
    create: {
      id: store.id,
      name: store.name,
      slug: store.slug,
      city: store.city,
      state: store.state,
      locationName: store.locationName,
      address: store.address,
      whatsapp: store.whatsapp,
      refundEnabled: store.refundEnabled ?? true,
      refundFeePercent: store.refundFeePercent ?? 20,
      refundNote: store.refundNote,
    },
    update: {
      name: store.name,
      slug: store.slug,
      city: store.city,
      state: store.state,
      locationName: store.locationName,
      address: store.address,
      whatsapp: store.whatsapp,
      refundEnabled: store.refundEnabled ?? true,
      refundFeePercent: store.refundFeePercent ?? 20,
      refundNote: store.refundNote,
    },
  });

  await prisma.user.upsert({
    where: { email: store.adminEmail },
    create: {
      id: userId,
      email: store.adminEmail,
      passwordHash,
      fullName: store.adminFullName,
      displayName: store.adminDisplayName,
      phone: store.phone.replace(/\D/g, '').slice(-11),
      role: 'STORE_ADMIN',
      acceptedTermsAt: termsAt,
    },
    update: {
      fullName: store.adminFullName,
      displayName: store.adminDisplayName,
      phone: store.phone.replace(/\D/g, '').slice(-11),
      passwordHash,
      role: 'STORE_ADMIN',
    },
  });

  await prisma.storeMember.upsert({
    where: { storeId_userId: { storeId: store.id, userId } },
    create: {
      id: memberId,
      storeId: store.id,
      userId,
      role: 'OWNER',
    },
    update: {
      role: 'OWNER',
    },
  });
}

function mergeIntoDemoStoresFile(store: DemoStoreRecord): void {
  const file = readDemoStoresFile();
  const index = file.stores.findIndex(
    (item) => item.slug === store.slug || item.id === store.id,
  );
  if (index >= 0) {
    file.stores[index] = store;
  } else {
    file.stores.push(store);
  }
  writeDemoStoresFile(file);
}

async function main() {
  const inputs = parseArgs(process.argv.slice(2));
  const demoFile = readDemoStoresFile();
  const password = demoFile.defaultPassword;

  for (const input of inputs) {
    const store = buildStoreRecord(input);
    await upsertStore(store, password);
    mergeIntoDemoStoresFile(store);

    console.log(`Loja pronta: ${store.name}`);
    console.log(`  slug: ${store.slug}`);
    console.log(`  login: ${store.adminEmail} / ${password}`);
    console.log(`  id: ${store.id}`);
    console.log('');
    console.log('Pendências:');
    for (const item of listPendingAfterStoreAdd(store)) {
      console.log(`  - ${item}`);
    }
    console.log('');
  }
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });
