/* Splits the self-contained kit into three Figma-importable pages.
   Run from design/:  node build-pages.mjs                                   */
import fs from 'node:fs';

const kit = fs.readFileSync('veltory-design-kit.html', 'utf8');
const bodyStart = kit.indexOf('<body>') + 6;
const bodyEnd = kit.indexOf('</body>');
const body = kit.slice(bodyStart, bodyEnd);

const heads = [...body.matchAll(/<section\b/g)].map(m => m.index);
if (!heads.length) throw new Error('No sections found');
const prefix = body.slice(0, heads[0]);
const sections = heads.map((start, i) => {
  const next = i + 1 < heads.length ? heads[i + 1] : body.indexOf('</main>');
  return body.slice(start, next < 0 ? body.length : next);
});
const ids = sections.map(s => s.startsWith('<section class="cover"')
  ? 'cover'
  : (s.match(/id="([^"]+)"/) || [])[1] || 'cover');
const byId = Object.fromEntries(ids.map((id, i) => [id, sections[i]]));

const pages = [
  ['01-foundations', 'Veltory — 01 Foundations', ['cover', 'foundations']],
  ['02-components',  'Veltory — 02 Components', ['components']],
  ['03-screens',     'Veltory — 03 Screens',    ['screens', 'flows', 'system']],
];

for (const [file, title, keys] of pages) {
  const content = prefix + keys.map(k => byId[k] || '').join('\n');
  const out = kit.slice(0, bodyStart)
    .replace(/<title>[^<]*<\/title>/, `<title>${title}</title>`)
    + content + '</main>\n</body></html>';
  fs.writeFileSync(`figma-${file}.html`, out);
  console.log(`figma-${file}.html — ${Math.round(fs.statSync(`figma-${file}.html`).size / 1024)} KB`);
}
