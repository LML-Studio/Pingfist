'use strict';
// Run node tools/music-controls.cjs [--check]. No browser or font dependency.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const dir = path.join(__dirname, '../iPeel/Media/Phone');
const size = 64, samples = 8;
const white = [255, 255, 255], mint = [54, 226, 123], ink = [16, 25, 43];

// Draw in a 64 unit square around the origin. The pill ends and the soft
// triangle corners remain distinct even at the phone's compact scale.
const dot = (x, y, r) => x*x + y*y <= r*r;
const bar = (x, y, h, r) => dot(x, Math.max(0, Math.abs(y) - h), r);
function triangle(x, y) {
  y = Math.abs(y);
  if (bar(x + 7, y, 10, 2)) return true;
  if (x >= -7 && x <= 10 && 10*x + 17*y <= 100) return true;
  const t = Math.max(0, Math.min(1, (17*(x+7) + 10*(10-y))/389));
  return dot(x+7-17*t, y-10+10*t, 2);
}
function skip(x, y) {
  return bar(x-12, y, 11, 2.5) || triangle((x+4)/1.1, y/1.12);
}
function power(x, y) {
  const rim = Math.abs(Math.hypot(x, y) - 13) <= 2.25 && y >= -1.3*Math.abs(x);
  return rim || dot(Math.abs(x)-7.93, y+10.3, 2.25) || bar(x, y+9, 6.5, 2.25);
}
const shapes = {
  sfPrevious: (x, y) => skip(-x, y),
  sfNext: skip,
  sfPower: power,
  sfPlay: (x, y) => triangle(x-1, y),
  sfStop: (x, y) => dot(Math.max(0, Math.abs(x)-7), Math.max(0, Math.abs(y)-7), 3)
};

function render(shape, disc) {
  const bytes = Buffer.alloc(18 + size*size*4);
  bytes[2] = 2;
  bytes.writeUInt16LE(size, 12);
  bytes.writeUInt16LE(size, 14);
  bytes[16] = 32;
  bytes[17] = 8; // Straight BGRA, bottom row first.
  let offset = 18;
  for (let y = size-1; y >= 0; y--) {
    for (let x = 0; x < size; x++) {
      let mask = 0, glyph = 0;
      for (let j = 0; j < samples; j++) {
        for (let i = 0; i < samples; i++) {
          const u = x - size/2 + (i+.5)/samples, v = y - size/2 + (j+.5)/samples;
          if (disc && dot(u, v, 28)) mask++;
          if (shape(u, v)) glyph++;
        }
      }
      // Keep the rim colour in transparent pixels for bilinear sampling.
      const weight = glyph/(samples*samples);
      for (let c = 2; c >= 0; c--) {
        bytes[offset++] = disc ? Math.round(mint[c] + weight*(ink[c]-mint[c])) : white[c];
      }
      bytes[offset++] = Math.round(255 * (disc ? mask : glyph)/(samples*samples));
    }
  }
  return bytes;
}

const check = process.argv[2] === '--check';
assert(process.argv.length === (check ? 3 : 2), 'Usage: node tools/music-controls.cjs [--check]');
for (const [key, shape] of Object.entries(shapes)) {
  const bytes = render(shape, key === 'sfPlay' || key === 'sfStop');
  const file = path.join(dir, key+'.tga');
  if (!check) fs.writeFileSync(file, bytes);
  assert(fs.readFileSync(file).equals(bytes), 'Unexpected pixels in '+key);
}
console.log('Verified five 64 x 64 SpotiFight transport controls.');
