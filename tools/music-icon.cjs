'use strict';
// SpotiFight phone mark. Run node tools/music-icon.cjs [--check].
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');

// Three descending waves on the green disc from the supplied phone reference.
const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="512" height="512">
  <rect width="100" height="100" rx="23.5" fill="#121212"/>
  <circle cx="50" cy="50" r="39.5" fill="#1ed760"/>
  <g fill="none" stroke="#121212" stroke-linecap="round">
    <path stroke-width="8.2" d="M26.8 37.5 C41 33.8 60.2 35.8 75.5 44.1"/>
    <path stroke-width="7" d="M28.8 50 C41 46.9 58 48.8 70.4 56.2"/>
    <path stroke-width="5.5" d="M31 62.2 C42.6 59.6 54.9 61.6 65.8 67.7"/>
  </g>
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
          else out.push(0x12, 0x12, 0x12, 0);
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
