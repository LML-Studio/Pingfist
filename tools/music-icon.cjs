'use strict';
// Original SpotiFight mark. Run node tools/music-icon.cjs [--check].
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');

// A pennant becomes a lightning bolt at the tip of the eighth note.
const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="512" height="512">
  <defs>
    <linearGradient id="sf-shell" x1="25%" y1="0%" x2="65%" y2="99%">
      <stop stop-color="#303f38"/><stop offset=".5" stop-color="#101917"/><stop offset="1" stop-color="#08110e"/>
    </linearGradient>
    <linearGradient id="sf-note" gradientUnits="userSpaceOnUse" x1="25" y1="0" x2="65" y2="99">
      <stop stop-color="#90ffab"/><stop offset=".5" stop-color="#4df790"/><stop offset="1" stop-color="#13d981"/>
    </linearGradient>
  </defs>
  <rect x=".6" y=".6" width="98.8" height="98.8" rx="24.4" fill="url(#sf-shell)" stroke="#49665a" stroke-width="1.2"/>
  <path fill="url(#sf-note)" d="M43 17L59 13L57 21C70 24 79 23 89 16L72 46L87 41L58 70L68 50L56 54L65 38L54 37L46 70C43 85 19 93 14 79C9 65 26 57 35 58Z"/>
  <path fill="#ccffd6" opacity=".52" d="M43 17L59 13L57 21C70 24 79 23 89 16L73 32L52 29L35 58Z M14 79C9 65 26 57 35 58Z"/>
  <path fill="#ffdf58" d="M23 22L26 31L35 34L26 37L23 46L20 37L11 34L20 31Z"/>
</svg>`;
module.exports = {svg};

async function render() {
  const {chromium} = require('playwright-core');
  const channel = process.env.PF_BROWSER || (process.platform === 'win32' ? 'msedge' : 'chrome');
  const browser = await chromium.launch({channel, headless: true});
  try {
    const page = await browser.newPage();
    const pixels = await page.evaluate(async source => {
      const image = new Image();
      image.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(source);
      await image.decode();
      const canvas = document.createElement('canvas');
      canvas.width = canvas.height = 512;
      const context = canvas.getContext('2d');
      context.drawImage(image, 0, 0);
      const rgba = context.getImageData(0, 0, 512, 512).data;
      // Downsample with alpha weighting, then export straight BGRA, bottom row first.
      const out = [];
      for (let y = 508; y >= 0; y -= 4) {
        for (let x = 0; x < 512; x += 4) {
          let r = 0, g = 0, b = 0, a = 0;
          for (let j = y; j < y + 4; j++) {
            for (let i = x; i < x + 4; i++) {
              const k = (j * 512 + i) * 4, alpha = rgba[k + 3];
              r += rgba[k] * alpha;
              g += rgba[k + 1] * alpha;
              b += rgba[k + 2] * alpha;
              a += alpha;
            }
          }
          // Extend the rim colour into transparent pixels for bilinear filtering.
          if (a) out.push(Math.round(b / a), Math.round(g / a), Math.round(r / a), Math.round(a / 16));
          else out.push(0x5a, 0x66, 0x49, 0);
        }
      }
      return out;
    }, svg);
    const header = Buffer.alloc(18);
    header[2] = 2;
    header.writeUInt16LE(128, 12);
    header.writeUInt16LE(128, 14);
    header[16] = 32;
    header[17] = 8;
    assert.equal(pixels.length, 128 * 128 * 4);
    return Buffer.concat([header, Buffer.from(pixels)]);
  } finally {
    await browser.close();
  }
}

if (require.main === module) {
  const file = path.join(__dirname, '../iPeel/Media/Phone/music.tga');
  const check = process.argv[2] === '--check';
  assert(process.argv.length === (check ? 3 : 2), 'Usage: node tools/music-icon.cjs [--check]');
  render().then(bytes => {
    if (!check) fs.writeFileSync(file, bytes);
    assert(fs.readFileSync(file).equals(bytes), 'SpotiFight texture differs from the rendered mark');
    console.log('Verified SpotiFight 128 x 128 RGBA');
  }).catch(error => { console.error(error); process.exitCode = 1; });
}
