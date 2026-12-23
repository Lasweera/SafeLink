// Usage: npm run grant:moderator -- someone@example.com
require('dotenv/config');
const { PrismaClient } = require('@prisma/client');

const db = new PrismaClient();
const email = (process.argv[2] ?? '').toLowerCase();

db.user
  .updateMany({ where: { email, verifiedAt: { not: null } }, data: { role: 'moderator' } })
  .then(({ count }) => console.log(count ? `${email} is now a moderator` : 'No verified account with that address'))
  .finally(() => db.$disconnect());
