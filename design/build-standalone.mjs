/* Finalises the browser-rendered board into one self-contained, Figma-importable HTML.
   Run from design/:  node build-standalone.mjs

   veltory-rendered.html is an export of the live board after Lucide has replaced every
   <i data-lucide> with an inline <svg> — that is why the output needs no JS at all.      */
import fs from 'node:fs';

const read = (p) => fs.readFileSync(p, 'utf8');
let html = read('veltory-rendered.html');
const css = read('assets/board.css');

/* CSS inline */
html = html.replace(
  /<link rel="stylesheet" href="assets\/board\.css"\s*\/?>/,
  `<style>\n${css}\n</style>`
);

/* Figma import wants true 1440 × 900 / 390 × 844 frames, not the board's fit zoom. */
html = html.replace('</style>', '.board { zoom: 1 !important; }\n.chrome { display: none !important; }\n</style>');

/* No runtime JS needed: icons are already inline SVG and the board is static. */
html = html.replace(/<script[^>]*src="[^"]*"[^>]*><\/script>/g, '');

/* Logos inline as data URIs (supplied PNG artwork + the early SVG concepts) */
for (const name of ['logo-mark', 'app-icon', 'logo-wordmark', 'logo-mono']) {
  const uri = 'data:image/svg+xml;base64,' +
    Buffer.from(read(`assets/${name}.svg`), 'utf8').toString('base64');
  html = html.split(`src="assets/${name}.svg"`).join(`src="${uri}"`);
  html = html.split(`href="assets/${name}.svg"`).join(`href="${uri}"`);
}
for (const name of ['logo-veltory', 'logo-veltory-mark']) {
  const uri = 'data:image/png;base64,' +
    fs.readFileSync(`assets/${name}.png`).toString('base64');
  html = html.split(`src="assets/${name}.png"`).join(`src="${uri}"`);
  html = html.split(`href="assets/${name}.png"`).join(`href="${uri}"`);
}

/* 1:1 frames for Figma — the live board's auto-fit zoom is not wanted in the import. */
html = html.replace(/(\sclass="board"[^>]*?)\sstyle="[^"]*--zoom:[^"]*"/, '$1');

fs.writeFileSync('veltory-design-kit.html', html);
console.log(`Wrote veltory-design-kit.html (${Math.round(fs.statSync('veltory-design-kit.html').size / 1024)} KB)`);
