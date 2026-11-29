/* Finalises the browser-rendered board into one self-contained, Figma-importable HTML.
   Run from design/:  node build-standalone.mjs

   veltory-rendered.html is an export of the live board after Lucide has replaced every
   <i data-lucide> with an inline <svg> — that is why the output needs no JS at all.
   The PNG artwork is embedded once as a CSS background and reused by every lockup. */
import fs from 'node:fs';

const read = (p) => fs.readFileSync(p, 'utf8');
let html = read('veltory-rendered.html');
let css = read('assets/board.css');

/* CSS inline */
html = html.replace(
  /<link rel="stylesheet" href="assets\/board\.css"\s*\/?>/,
  `<style>\n${css}\n</style>`
);

/* Logo artwork: one embedded copy, reused via CSS background. */
const png = (name) => 'data:image/png;base64,' +
  fs.readFileSync(`assets/${name}.png`).toString('base64');
const fullUri = png('logo-veltory');
const markUri = png('logo-veltory-mark');

html = html.replace(/<img class="brand-full([^"]*)" src="assets\/logo-veltory\.png" alt="[^"]*"\s*\/?>/g,
  (_, extra) => `<span class="brand-full${extra}" role="img" aria-label="Veltory"></span>`);
html = html.replace(/<img class="brand-mark([^"]*)" src="assets\/logo-veltory-mark\.png" alt="[^"]*"\s*\/?>/g,
  (_, extra) => `<span class="brand-mark${extra}" role="img" aria-label="Veltory mark"></span>`);
html = html.split('href="assets/logo-veltory-mark.png"').join(`href="${markUri}"`);
html = html.split('href="assets/logo-veltory.png"').join(`href="${fullUri}"`);

/* SVG concept marks */
for (const name of ['logo-mark', 'app-icon', 'logo-wordmark', 'logo-mono']) {
  const uri = 'data:image/svg+xml;base64,' +
    Buffer.from(read(`assets/${name}.svg`), 'utf8').toString('base64');
  html = html.split(`src="assets/${name}.svg"`).join(`src="${uri}"`);
  html = html.split(`href="assets/${name}.svg"`).join(`href="${uri}"`);
}

/* Figma wants true 1440 × 900 / 390 × 844 frames, no board chrome, one logo payload. */
const overrides = `
.board { zoom: 1 !important; }
.chrome { display: none !important; }
.brand-full { background-image: url("${fullUri}") !important; background-repeat: no-repeat; background-position: center; background-size: contain; }
.brand-mark { background-image: url("${markUri}") !important; background-repeat: no-repeat; background-position: center; background-size: contain; }
</style>`;
html = html.replace('</style>', overrides);

/* No runtime JS needed: icons are already inline SVG and the board is static. */
html = html.replace(/<script[^>]*src="[^"]*"[^>]*><\/script>/g, '');

fs.writeFileSync('veltory-design-kit.html', html);
console.log(`Wrote veltory-design-kit.html (${Math.round(fs.statSync('veltory-design-kit.html').size / 1024)} KB)`);
