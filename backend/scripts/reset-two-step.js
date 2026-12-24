// For someone who lost both their authenticator and backup codes. Check who is asking first.
// Usage: npm run reset:two-step -- someone@example.com
require('dotenv/config');
const { PrismaClient } = require('@prisma/client');

const db = new PrismaClient();
const email = (process.argv[2] ?? '').toLowerCase();

async function main() {
  const user = await db.user.findUnique({ where: { email }, include: { twoStep: true } });
  if (!user?.twoStep) return console.log('No two-step sign-in for that address');
  await db.$transaction([
    db.twoStep.delete({ where: { userId: user.id } }),
    db.session.updateMany({ where: { userId: user.id, revokedAt: null }, data: { revokedAt: new Date() } }),
    db.sessionEvent.create({ data: { userId: user.id, type: 'two_step_off' } }),
    db.auditEvent.create({ data: { actorId: user.id, type: 'two_step.reset_by_operator', subjectId: user.id } }),
  ]);
  console.log(`Two-step sign-in removed for ${email}; every device is signed out`);
}

main().finally(() => db.$disconnect());
