'use strict'

// Original PvP Stats launcher. Use Sharp 0.35.5 on NODE_PATH as for apps-art.cjs.
// node tools/pvp-mark.cjs [--check]   (run after any old phone-media capture)
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')

function enamel(id, top, middle, bottom) {
  return `<linearGradient id="${id}" x2="0" y2="1">
    <stop stop-color="#${top}"/><stop offset=".5" stop-color="#${middle}"/>
    <stop offset="1" stop-color="#${bottom}"/>
  </linearGradient>`
}

// Leave the top-right tip clear of the red unread dot on a 50-unit cheer.
// The two guards curl away from the winners' podium.
function sword(angle, facet, grip, stone) {
  return `<g transform="translate(50 41) rotate(${angle}) scale(.94)">
    <g fill="url(#gold)" stroke="#121434" stroke-width="5" paint-order="stroke">
      <path d="M-4.5 27H4.5V44Q7 46 5 51L0 54 -5 51Q-7 46 -4.5 44Z"/>
      <path d="M0 -38 9 -25 7.4 28H-7.4L-9 -25Z" fill="url(#ice)"/>
    </g>
    <path d="M-4.5 30H4.5V44H-4.5Z" fill="${grip}"/>
    <path d="M-4 39 4 36V39L-4 42Z" fill="white" opacity=".3"/>
    <path d="M0 -38 9 -25 7.4 28H0Z" fill="url(#${facet})"/>
    <path d="M0 -17 3.5 24H0Z" fill="#152d62" opacity=".22"/>
    <path d="M-12 21Q0 29 12 21L12 29 6 32 0 37 -6 32 -12 29Z"
          fill="url(#gold)" stroke="#121434" stroke-width="4.5" paint-order="stroke"/>
    <path d="M-12 21Q0 29 12 21L12 24Q0 32 -12 24Z" fill="#fff8bb"/>
    <path d="M-4 30 0 26 4 30 0 34Z" fill="#121434"/>
    <path d="M-2.6 30 0 27.4 2.6 30 0 32.6Z" fill="${stone}"/>
  </g>`
}

const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"
    width="512" height="512" stroke-linejoin="round">
  <defs>
    <clipPath id="tile"><rect width="100" height="100" rx="25"/></clipPath>
    ${enamel('night', '375ec8', '201158', '130927')}
    ${enamel('azure', '102473', '2083ff', '0e1545')}
    ${enamel('ember', 'ff5941', 'ee1945', '520c52')}
    ${enamel('gold', 'fff7cc', 'ffcf53', 'ff861b')}
    ${enamel('ice', 'ffffff', 'ffffff', 'c8f8ff')}
    ${enamel('blue', 'c7fdff', '6dd2ff', '2c7cf6')}
    ${enamel('steel', 'fbf8df', 'bdcdea', '829fe5')}
    <linearGradient id="rim" x2="0" y2="1">
      <stop stop-color="white" stop-opacity=".6"/>
      <stop offset=".4" stop-color="white" stop-opacity=".18"/>
      <stop offset="1" stop-color="white" stop-opacity=".08"/>
    </linearGradient>
  </defs>
  <g clip-path="url(#tile)">
    <rect width="100" height="100" fill="url(#night)"/>
    <path d="M0 0H48L43 47 0 68Z" fill="url(#ember)"/>
    <path d="M100 0H52L57 47 100 68Z" fill="url(#azure)"/>
    ${sword(-43, 'steel', '#d91d43', '#ff564a')}
    ${sword(43, 'blue', '#1152ce', '#4eefff')}
    <g transform="translate(50 89)">
      <path d="M-18 0V-15H-5V-22H5V-11H18V0Z" fill="#121434" stroke="#121434" stroke-width="2"/>
      <path d="M-18 0V-15H-9V0Z" fill="#51eaff"/>
      <path d="M-5 0V-22H5V0Z" fill="url(#gold)"/>
      <path d="M9 0V-11H18V0Z" fill="#ff7962"/>
      <path d="M-18 -15H-9V-12H-18Z M-5 -22H5V-19H-5Z M9 -11H18V-8H9Z" fill="white" opacity=".55"/>
    </g>
    <rect x=".6" y=".6" width="98.8" height="98.8" rx="24.4" fill="none" stroke="url(#rim)" stroke-width="1.2"/>
  </g>
</svg>`
module.exports = {svg}

async function main() {
  const check = process.argv[2] === '--check'
  assert(process.argv.length === (check ? 3 : 2), 'Usage: node tools/pvp-mark.cjs [--check]')
  const sharp = require('sharp')
  const size = 128
  const rgba = await sharp(Buffer.from(svg)).resize(size, size, {kernel:'linear'}).ensureAlpha().raw().toBuffer()
  const tga = Buffer.alloc(18 + size * size * 4)
  tga[2] = 2
  tga.writeUInt16LE(size, 12)
  tga.writeUInt16LE(size, 14)
  tga[16] = 32
  tga[17] = 8
  // Straight BGRA, bottom row first. Very low alpha can quantize to black.
  // Bleed the rim color through the corners for bilinear filtering.
  const minAlpha = 32
  let out = 18
  for (let y = size - 1; y >= 0; --y) {
    const row = 4 * y * size
    assert(rgba[row + 4 * (size / 2) + 3] >= minAlpha, 'Missing tile center')
    for (let x = 0; x < size; ++x) {
      const pixel = row + 4 * x
      let color = pixel
      while (rgba[color + 3] < minAlpha) color += x < size / 2 ? 4 : -4
      tga[out++] = rgba[color + 2]
      tga[out++] = rgba[color + 1]
      tga[out++] = rgba[color]
      tga[out++] = rgba[pixel + 3]
    }
  }
  const file = path.join(__dirname, '../iPeel/Media/Phone/stats.tga')
  if (!check) fs.writeFileSync(file, tga)
  assert(fs.readFileSync(file).equals(tga), 'PvP Stats texture differs from the rendered mark')
  console.log('Verified PvP Stats 128 x 128 RGBA')
}

if (require.main === module) main().catch(error => { console.error(error); process.exitCode = 1 })
