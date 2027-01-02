'use strict';
// Run node tools/phone-masks.cjs to rebuild only these four tintable surfaces.
// The original radii scale with the artwork. Lua still owns the layout.
const fs = require('node:fs');
const path = require('node:path');
const dir = path.resolve(__dirname, '../iPeel/Media/Phone');
const masks = [
  ['App', 512, 512, 124],
  ['Row', 512, 128, 28],
  ['Card', 512, 256, 44],
  ['Pill', 512, 256, 124],
];

// Integrate coverage on a 64 by 64 grid only for pixels crossing the arc.
function coverage(dx, dy, radius) {
  const rr = radius * radius;
  if (dx * dx + dy * dy <= rr) return 255;
  if ((dx - 1) ** 2 + (dy - 1) ** 2 >= rr) return 0;
  const n = 64;
  let inside = 0;
  for (let i = 0; i < n; i++) {
    const x = dx - (i + 0.5) / n;
    for (let j = 0; j < n; j++) {
      const y = dy - (j + 0.5) / n;
      if (x * x + y * y <= rr) inside++;
    }
  }
  return Math.round(255 * inside / (n * n));
}

function roundedRect(width, height, radius) {
  const header = Buffer.alloc(18);
  header[2] = 2;
  header.writeUInt16LE(width, 12);
  header.writeUInt16LE(height, 14);
  header[16] = 32;
  header[17] = 8;
  // Straight alpha. Even fully transparent pixels stay white when filtered.
  const bgra = Buffer.alloc(width * height * 4, 255);
  for (let y = 0; y < radius; y++) {
    for (let x = 0; x < radius; x++) {
      const a = coverage(radius - x, radius - y, radius);
      const left = y * width + x;
      const right = (y + 1) * width - 1 - x;
      for (const i of [left, right, width * height - 1 - left, width * height - 1 - right]) {
        bgra[4 * i + 3] = a;
      }
    }
  }
  return Buffer.concat([header, bgra]);
}

function buildMasks(check = false) {
  for (const [name, width, height, radius] of masks) {
    const file = path.join(dir, name + '.tga');
    const data = roundedRect(width, height, radius);
    if (!check) fs.writeFileSync(file, data);
    if (!fs.readFileSync(file).equals(data)) throw Error('Unexpected phone mask: ' + name);
  }
}

module.exports = buildMasks;
if (require.main === module) buildMasks(process.argv.includes('--check'));
