// Usage: npm run build && npm run retention:dry-run
// Reports what the next cleanup would delete, and deletes nothing.
require('dotenv/config');
const { PrismaService } = require('../dist/prisma/prisma.service');
const { RetentionService } = require('../dist/retention/retention.service');

const db = new PrismaService();
new RetentionService(db)
  .run(new Date(), { dryRun: true })
  .then((result) => console.log(JSON.stringify(result, null, 1)))
  .finally(() => db.$disconnect());
