// Writes the protocols bundled into the app, so checks can be started offline.
const fs = require('fs');
const path = require('path');
const { protocolsView } = require('../dist/protocols/protocols.view');

const out = path.join(__dirname, '../../app/assets');
fs.mkdirSync(out, { recursive: true });
const all = Object.fromEntries(['en', 'si', 'ta'].map((l) => [l, protocolsView(l)]));
fs.writeFileSync(path.join(out, 'protocols.json'), JSON.stringify(all, null, 1) + '\n');

// The lesson and recovery text has one source, here; the app bundles a copy for offline use.
for (const name of ['lessons.json', 'recovery.json']) {
  fs.copyFileSync(path.join(__dirname, '../content', name), path.join(out, name));
}
