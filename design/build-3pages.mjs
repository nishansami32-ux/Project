/* Merges the whole kit into ONE importable file with three clearly marked pages.
   Run from design/:  node build-3pages.mjs                                     */
import fs from 'node:fs';

let html = fs.readFileSync('veltory-design-kit.html', 'utf8');

const css = `
.pg-label {
  display: flex; align-items: baseline; gap: 14px; margin: 0 0 22px;
  padding: 12px 18px; border: 1px dashed rgba(129,140,248,.45); border-radius: 14px;
  background: linear-gradient(100deg, rgba(125,211,252,.10), rgba(192,132,252,.06));
}
.pg-label .n {
  font-family: var(--display); font-size: 11px; font-weight: 800; letter-spacing: .2em;
  color: var(--cyan);
}
.pg-label b { font-family: var(--display); font-size: 24px; letter-spacing: -.7px; color: var(--ink); }
.pg-label small { margin-left: auto; font-size: 11px; color: var(--muted); letter-spacing: .1em; text-transform: uppercase; }
</style>`;

html = html.replace('</style>', css);

const bands = [
  ['<section class="cover">', 'PAGE 01', 'Foundations & brand', 'cover + colour + type + motion'],
  ['<section class="sheet" id="components">', 'PAGE 02', 'Component library', 'buttons + inputs + data + states'],
  ['<section class="sheet" id="screens">', 'PAGE 03', 'Screens & flows', '14 frames + journeys + system'],
];
for (const [anchor, n, title, sub] of bands) {
  if (!html.includes(anchor)) throw new Error('Missing anchor: ' + anchor);
  html = html.replace(anchor,
    `<div class="pg-label"><span class="n">${n}</span><b>${title}</b><small>${sub}</small></div>\n` + anchor);
}

fs.writeFileSync('veltory-3-pages.html', html);
console.log(`Wrote veltory-3-pages.html (${Math.round(fs.statSync('veltory-3-pages.html').size / 1024)} KB)`);
