'use strict'

// Original atlas marker. The dark sign leaves room for a live group count.
// With Sharp 0.35.5 on NODE_PATH, run node tools/worldmap_pin.cjs [--check].
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const sharp = require('sharp')
const target = path.resolve(__dirname, '../iPeel/Media/WorldMap/Cab.tga')
const svg = `<svg width="512" height="512" viewBox="0 0 128 128" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="lit" x2="0" y2="1">
      <stop stop-color="#fff894"/><stop offset=".6" stop-color="#ffce32"/>
      <stop offset="1" stop-color="#ff9420"/>
    </linearGradient>
    <linearGradient id="glass" x2=".7" y2="1">
      <stop stop-color="#9df7ff"/><stop offset="1" stop-color="#3c9ce1"/>
    </linearGradient>
  </defs>
  <g stroke-linejoin="round">
    <path fill="#17233b" stroke="#fffdf0" stroke-width="6"
      d="M14 37Q14 9 43 9H85Q114 9 114 37V75Q114 98 90 98H82L64 122L46 98H38Q14 98 14 75Z"/>
    <path fill="url(#lit)" d="M50 21Q50 17 54 17H74Q78 17 78 21V31H50Z"/>
    <path fill="#15253b" d="M54 20h5v5h-5zm5 5h5v5h-5zm5-5h5v5h-5zm5 5h5v5h-5z"/>
    <path fill="url(#lit)" d="M24 71V62Q24 56 31 52L38 35Q40 29 48 29H80Q88 29 90 35L97 52Q104 56 104 62V71Q104 79 96 79H32Q24 79 24 71Z"/>
    <path fill="#132b48" d="M38 53L45 36H83L90 53Z"/>
    <path fill="url(#glass)" d="M42 50L47 38H81L86 50Z"/>
    <path fill="#e6feff" d="M43 50L48 38H61L52 50ZM56 50L65 38H70L61 50Z"/>
    <path fill="#fff5b4" d="M34 55H94L90 59H38Z"/>
    <path fill="#1b273e" d="M51 63H77L72 73H56Z"/>
    <circle cx="38" cy="67" r="7" fill="#fffcf0"/><circle cx="90" cy="67" r="7" fill="#fffcf0"/>
    <path d="M28 80h15v6H28zM85 80h15v6H85zM53 82h22v6H53z" fill="#c7e4ea"/>
    <path fill="#ffd142" d="M55 96H73L64 109Z"/>
  </g>
</svg>`
async function main() {
  const px = await sharp(Buffer.from(svg)).resize(128,128).ensureAlpha().raw().toBuffer()
  const data = Buffer.alloc(18+px.length)
  data[2]=2
  data.writeUInt16LE(128,12)
  data.writeUInt16LE(128,14)
  data[16]=32
  data[17]=8
  for (let y=0;y<128;y++) for (let x=0;x<128;x++) {
    const i=4*(128*y+x), j=18+4*(128*(127-y)+x)
    data[j]=px[i+2]
    data[j+1]=px[i+1]
    data[j+2]=px[i]
    data[j+3]=px[i+3]
  }
  if (process.argv[2]==='--check') assert(data.equals(fs.readFileSync(target)))
  else {
    assert(process.argv.length===2)
    fs.mkdirSync(path.dirname(target),{recursive:true})
    fs.writeFileSync(target,data)
  }
  console.log('PASS 128 x 128 Taxi marker')
}
main().catch(error=>{console.error(error);process.exitCode=1})
