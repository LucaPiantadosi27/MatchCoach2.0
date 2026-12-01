const { Pool } = require('pg');
const { PrismaPg } = require('@prisma/adapter-pg');
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcrypt');

const email = process.env.ADMIN_EMAIL?.trim() ?? '';
const password = process.env.ADMIN_PASSWORD ?? '';

if (!email || password.length === 0) {
  console.error(
    'ADMIN_EMAIL and ADMIN_PASSWORD must be set to non-empty values before running this script.',
  );
  process.exit(1);
}

const dbUrl =
  process.env.DATABASE_URL?.replace(/\?.*$/, '') ??
  'postgresql://matchcoach:matchcoach_dev@localhost:5434/matchcoach';
const pool = new Pool({ connectionString: dbUrl });
const adapter = new PrismaPg(pool);
const prisma = new PrismaClient({ adapter });

async function main() {
  const existing = await prisma.user.findUnique({ where: { email } });
  if (existing) {
    console.log(`Admin user already exists: ${existing.id}`);
    return;
  }

  const passwordHash = await bcrypt.hash(password, 12);
  const user = await prisma.user.create({
    data: {
      email,
      passwordHash,
      firstName: 'Admin',
      lastName: 'User',
      role: 'ADMIN',
    },
  });

  console.log(`Created admin user: ${user.id}`);
  console.log(`Email: ${email}`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
    await pool.end();
  });
