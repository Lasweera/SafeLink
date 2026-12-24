// Usage: npm run grant:moderator -- someone@example.com [moderator|support|admin|user]
require('dotenv/config');
const { PrismaClient } = require('@prisma/client');

const db = new PrismaClient();
const email = (process.argv[2] ?? '').toLowerCase();
const role = process.argv[3] ?? 'moderator';

if (!['moderator', 'support', 'admin', 'user'].includes(role)) throw new Error('Unknown role');

db.user
  .updateMany({ where: { email, verifiedAt: { not: null } }, data: { role } })
  .then(({ count }) => console.log(count ? `${email} now has the role ${role}` : 'No verified account with that address'))
  .finally(() => db.$disconnect());
