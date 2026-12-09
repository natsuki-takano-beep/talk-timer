// リポジトリ直下のWeb版（index.html など）を www/ にコピーする。Web版が正本。
import { cpSync, mkdirSync, rmSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..', '..');
const www = join(here, '..', 'www');
rmSync(www, { recursive: true, force: true });
mkdirSync(www, { recursive: true });
for (const f of ['index.html', 'manifest.json', 'icon-180.png', 'icon-192.png', 'icon-512.png']) {
  cpSync(join(root, f), join(www, f));
}
console.log('copied web files to', www);
