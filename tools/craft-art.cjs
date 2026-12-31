'use strict'

// BonkBay. Original vector illustrations for iPeel, drawn directly in SVG.
// With Sharp 0.35.5 on NODE_PATH run node tools/craft-art.cjs [--check] [--proof=path.png].
// The proof is optional. It reads exported textures back at several phone sizes.
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const sharp = require('sharp')

const dir = path.resolve(__dirname, '../iPeel/Media/Craft')
const berry = '#24113e', pearl = '#fffce9', sun = '#ffd655'
const stroke = (width, color = berry) => width ? `stroke="${color}" stroke-width="${width}"` : ''
const fill = c => c[0] === '#' || c === 'none' ? c : `url(#${c})`
const p = (c, d, w, s) => `<path d="${d}" fill="${fill(c)}" ${stroke(w,s)}/>`
const l = (c, w, d) => p('none', d, w, c)
const oval = (c, x, y, a, b = a, w, s) =>
  `<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${fill(c)}" ${stroke(w,s)}/>`
const box = (c, x, y, a, b, r, w, s) =>
  `<rect x="${x}" y="${y}" width="${a}" height="${b}" rx="${r}" fill="${fill(c)}" ${stroke(w,s)}/>`
const g = (transform, body, opacity = 1) => `<g transform="${transform}" opacity="${opacity}">${body}</g>`
const at = (x, y, k, body, angle = 0) => g(`translate(${x} ${y}) rotate(${angle}) scale(${k})`, body)
const times = (n, fn) => Array.from({length:n}, (_,i) => fn(i)).join('')
const gradient = (id, colors, axes = 'x2="0" y2="1"') => {
  const type = axes === 'radial' ? 'radialGradient' : 'linearGradient'
  const stops = colors.map((c,i) => {
    const [color, alpha = 1] = c.split('/')
    return `<stop offset="${i/(colors.length-1)}" stop-color="${color}" stop-opacity="${alpha}"/>`
  })
  return `<${type} id="${id}" ${axes === 'radial' ? '' : axes}>${stops.join('')}</${type}>`
}
const defs =
  gradient('nickel', ['#faffff','#d6f2ff','#abcff9','#857ed0','#d7bfff']) +
  gradient('rim', ['#fffcff','#a5e7fc','#84a7e8','#6560ac','#45336e','#b490e6']) +
  gradient('gold', ['#fff8ac','#ffdc5a','#ffa01c','#d95724','#ffb236']) +
  gradient('ribbon', ['#ffae2c','#ff543e','#b81958']) +
  gradient('lilac', ['#ffcfff','#ed88ff','#a14dff','#5e1ce1','#371395']) +
  gradient('berry', ['#ba68ff','#8328ed','#5a13aa','#39096e','#270855'], 'x2="0.28" y2="1"') +
  gradient('glaze', ['#8cfeff','#37bdfc','#4935af']) +
  gradient('ember', ['#ffffbb','#ffb637','#ee395a']) +
  gradient('forge', ['#381958','#6e265d','#d54969']) +
  gradient('bench', ['#ee8a43','#ba334d','#471a49']) +
  gradient('ink', ['#211135','#341752','#1b112e']) +
  gradient('rays', ['#ffffff/.6','#f59fff/0']) +
  gradient('aura', ['#f879ff/.8','#dd60ff/.4','#c84aff/0'], 'radial') +
  gradient('heat', ['#fff8b6','#ff8928/.7','#ec4262/0'], 'radial') +
  gradient('shade', ['#25143f','#281144/.99','#2b134b/.96','#31134f/.05','#35174e/0'], 'x2="1" y2="0"') +
  '<clipPath id="tile">' + box('#fff', 0,0,256,256,59) + '</clipPath>' +
  '<clipPath id="banner">' + box('#fff', 0,0,512,256,29) + '</clipPath>'
const star = (x,y,k,c = pearl,w = 0) => at(x,y,k,
  p(c, 'M0 -1 Q.14 -.14 .82 0 Q.14 .14 0 1 Q-.14 .14 -.82 0 Q-.14 -.14 0 -1',w))
const crown = p('gold','M-38 -5 L-19 -28 H18 L38 -5 L0 34 Z',5) +
  p('lilac','M-30 -5 L-16 -22 H15 L30 -5 L0 25 Z',3,'#70235a') +
  p('#ffc7ff','M-30 -5 L-16 -22 H-6 L-15 -5 Z') +
  p('#fff6ff','M-15 -5 L-6 -22 L9 -22 Z') +
  p('#ec70ff','M-15 -5 L15 -5 L0 25 Z') +
  p('#a627ea','M0 25 L15 -5 L30 -5 Z') + star(10,-5,11)
const coin = oval('gold',0,0,16,18,4) + oval('#eca023',0,0,10,12,2,'#964127') +
  p('#fff594','M0 -10 L7 0 L0 10 L-7 0 Z') + l(pearl,3,'M-11 -7 Q-9 -12 -4 -13')
const sleeve = p('ribbon','M133 173 Q157 131 197 165 Q225 185 245 149 Q246 205 217 204 L224 220 Q187 207 184 192 Q168 168 143 192Z',6) +
  l(sun,5,'M159 165 Q172 156 192 169 T235 175')
const grip =
  box('rim',106,133,44,107,14,6) +
  box('#623f94',110,162,36,60,5,4) +
  times(3,i => at(108,174+14*i,1,p('lilac','M0 3 L40 -10 V3 L0 16 Z',3))) +
  box('gold',99,151,58,23,8,5) + l(pearl,4,'M107 158 H140') +
  p('gold','M105 216 H151 L156 230 L141 243 H115 L100 230 Z',5) +
  at(128,228,.49,crown)
const cheek = oval('#ff7b91',0,0,12,6) + l('#ffcecb',2,'M-4 -2 L-6 2 M2 -2 L0 2')
const eye = oval(berry,0,0,13,20) + oval('glaze',0,7,9,9) + oval(berry,1,-1,8,12) +
  oval('#fff',-3,-8,5.5) + oval('#fff',5,5,2.5)
const smile =
  p('#481637','M102 122 Q123 131 154 117 C151 156 112 159 102 122 Z',4) +
  p('#fa586d','M114 139 Q125 129 142 137 Q131 150 114 139') +
  p('#fff','M107 126 Q122 130 143 124 L141 130 Q116 138 110 132 Z') +
  l(berry,4,'M97 125 Q98 120 105 119 M150 114 Q157 114 158 120')
const happy =
  at(99,97,.94,eye,-4) + at(158,94,.94,eye,5) +
  l(berry,5,'M84 75 Q93 66 104 71 M148 73 Q160 61 171 70') + at(1,5,.99,smile)
const sold =
  at(99,96,.94,eye) + l(berry,7,'M171 87 Q159 90 149 103 Q163 98 171 103') +
  l(berry,5,'M84 72 Q96 63 110 70 M148 74 Q156 64 171 73') +
  at(-9,-5,1.07,smile)
const sleepy =
  l(berry,6,'M82 98 Q96 113 111 102 M143 102 Q158 113 172 98') +
  l(berry,4,'M85 102 L78 104 M168 102 L175 104 M92 81 Q98 84 107 80 M147 80 Q154 84 162 81') +
  oval(berry,129,131,9,12) + oval('#fa7096',129,137,5,3)
const flange =
  p('rim','M55 52 H26 L15 65 V136 L29 149 H53 L63 136 V64 Z',6) +
  p('nickel','M26 57 L44 57 L42 139 L27 139 L23 130 V68 Z') +
  p('#e8f9ff','M24 64 L42 59 V83 L23 105 Z') +
  p('#9394da','M25 111 L42 96 L41 111 L26 126 Z') +
  p('gold','M43 53 L54 44 H69 L75 56 V146 L66 157 H54 L43 147 Z',5) +
  l(pearl,4,'M49 75 V56 L56 50 H64') + l('#ac4528',3,'M52 131 V140 L59 147') +
  oval('#8b3e33',57,103,7,8) + oval('#fff689',57,101,5,5)
function head(face) {
  return p('rim','M58 59 L76 39 H179 L198 59 V141 L181 161 H75 L58 141 Z',6) +
    p('nickel','M62 58 Q116 38 192 56 V134 Q178 158 128 155 Q75 158 62 135Z') +
    p('#edfbff','M63 59 Q112 42 174 57 Q100 62 65 107Z') +
    l('#fff',5,'M72 57 Q104 47 126 49 M163 50 L181 53') +
    flange + g('translate(256 0) scale(-1 1)',flange) +
    at(128,38,.89,crown) + at(85,119,.94,cheek) + at(172,118,.94,cheek) + face
}
const clink = g('rotate(-10 128 114)',g('translate(16 0) scale(.87 1)',sleeve) + grip + head(happy)) +
  star(19,51,17,sun,.16) + star(195,21,12,pearl,.18) + star(57,204,21,sun,.13) +
  star(79,218,9,'#fb9bff',.23) + star(214,151,12,pearl,.18)
const glove =
  box('gold',-32,7,53,32,8,5) + l(pearl,4,'M-23 33 H5') +
  p('nickel','M-30 18 Q-43 2 -26 -20 Q-16 -33 -16 -44 Q-13 -54 -3 -50 Q9 -43 2 -24 L18 -24 Q29 -20 24 -10 Q31 -5 24 3 Q27 13 13 19 Q-10 23 -30 18Z',5) +
  l('#fff',8,'M-26 -4 Q-6 -27 -9 -42 M18 -16 H7') +
  l('#6753a0',3,'M23 -10 H11 M24 2 L12 3')
const deal = at(-5,1,.97,g('rotate(8 128 117)',sleeve + grip + head(sold))) +
  at(190,184,1.24,glove,11) + at(48,191,1.05,coin,-28) + at(83,198,.61,coin,23) +
  at(201,40,.85,coin,28) + star(61,27,16,pearl,.17) + star(234,86,14,sun,.18) +
  star(72,172,12,sun,.16) + star(29,216,10,pearl,.24) + star(215,99,16,pearl)
const nap =
  p('lilac','M49 195 Q-2 180 22 227 Q99 247 230 229 Q253 197 223 191 Q141 156 49 195Z',5) +
  p('#f49aff','M34 205 Q101 197 225 212 L214 219 Q92 216 34 205') +
  g('rotate(8 128 136)',at(1,40,.97,head(sleepy))) +
  g('',oval('glaze',153,171,14,14,3) + oval('#fff',157,165,4),.82) +
  p('gold','M86 13 Q49 48 98 56 C46 88 23 7 86 13Z',4) +
  star(113,29,12,'#fffad7',.2) + star(34,70,10,sun,.21) + star(213,75,12,pearl,.17) +
  oval('#dd9aff',192,51,6,6,3) + oval('#8ceaff',215,31,10,10,3) + oval('#fff',218,28,4)
const tile =
  '<g clip-path="url(#tile)">' + box('berry',0,0,256,256,0) + oval('aura',120,100,160) +
  g('translate(128 132)',times(12,i=>at(0,0,1,p('rays','M-38 -200 L9 -200 L0 0Z'),i*30)),.36) +
  g('rotate(-12 128 128)',at(-1,25,1.02,g('translate(0 20)',grip) + head(happy))) +
  star(34,51,21,'#fff692') + star(199,35,12) + star(218,200,26,sun) + star(192,218,9) +
  box('none',3,3,250,250,56,6,'#dca2ff') + '</g>'

const enchant =
  oval('aura',140,119,108) +
  p('lilac','M54 209 Q-42 71 173 63 Q16 91 54 209Z',5) +
  at(81,165,1,g('rotate(43)',box('gold',-14,-88,28,184,12,6) +
    box('#8a32d2',-10,-11,20,87,3,4) +
    times(4,i=>l('#eb90ff',6,`M-8 ${i*18+5}l16 -9`)) + box('gold',-20,-40,40,25,8,5))) +
  at(161,76,1.13,p('gold','M-26 28 L-67 18 L-46 61 L0 67 L55 16 L44 -18 L18 27Z',6) +
    p('lilac','M25 -52 L48 -14 L14 34 L-32 44 L-34 -4Z',6) +
    p('#f796fd','M25 -45 L14 -7 L-30 37 L-31 -2Z') + p('#fff6fc','M-31 -2 L-14 -3 L25 -45Z') +
    p('#8f20dd','M14 -7 L44 -15 L14 30 L-26 40Z') + p('#ee6dff','M14 -7 L25 -45 L44 -15Z') +
    star(15,-9,17) + at(-6,42,.7,crown),4) +
  p('glaze','M84 76 Q231 34 237 113 Q245 183 77 201 Q53 203 20 192 Q194 187 220 122 Q240 69 84 76Z',4) +
  l('#fffbe2',5,'M108 193 Q189 180 219 145') + star(68,69,31,sun,.12) +
  star(113,34,17,'#ffb3ff',.18) + star(188,194,29,pearl,.14) +
  oval('#e484ff',119,218,8,8,4) + star(221,164,11,sun,.24)
const shield =
  p('gold','M128 14 Q154 42 222 40 Q244 176 128 237 Q12 176 34 40 Q102 42 128 14Z',7) +
  p('rim','M128 39 Q170 66 204 59 Q214 164 128 212 Q42 164 52 59 Q86 66 128 39Z',6) +
  p('#6841a2','M128 45 L128 206 Q205 159 200 65 Q164 66 128 45') +
  l('#ffffc3',6,'M41 80 L42 49 Q89 48 128 24 L148 35') +
  oval('gold',123,119,49,49,5) + oval('#845794',123,119,39,39,4) +
  p('nickel','M33 59 L139 96 Q161 110 132 142 Q117 157 103 143Z',6) +
  p('#f9ffff','M48 68 L135 99 L132 113Z') + p('#7a71c1','M48 68 L132 113 L114 142Z') +
  oval(pearl,195,84,6) + oval(sun,129,184,6)
const spur =
  p('gold','M-101 -6 Q-85 44 -19 20 L-11 3 Q-42 16 -81 -24 Z',6) +
  p('gold',times(16,i=>{
    const a = Math.PI*i/8, r = i%2 ? 27 : 52
    return (i ? 'L' : 'M') + r*Math.cos(a) + ' ' + r*Math.sin(a)
  })+'Z',6) + oval('rim',0,0,20,20,4) + oval('#662d8a',0,0,9)
const smith = at(-2,3,.95,shield,-3) + at(183,185,1.12,spur,15) +
  star(66,43,25,pearl,.14) + star(221,63,15,sun,.21) + star(48,178,13,sun,.2)
const find =
  g('rotate(-42 104 100)',box('gold',84,164,40,118,13,7) +
    box('ribbon',86,197,36,68,6,5) + l(sun,5,'M93 204 V248') +
    box('gold',77,181,54,23,8,6)) +
  oval('gold',104,100,87,87,7) + oval('glaze',104,100,66,66,5) +
  at(102,103,1.55,crown,-9) +
  l(pearl,6,'M30 110 Q26 55 75 32 M89 28 L96 27 M59 79 Q65 64 80 57') +
  star(180,47,29,pearl,.12) + star(46,183,21,sun,.17) + star(192,135,14,'#ff9cff',.25)
const stall =
  box('rim',35,79,186,145,9,7) + box('ink',55,96,146,114,4,5) +
  at(84,161,.93,crown) + at(154,152,1.3,coin,-18) +
  box('gold',23,169,210,33,6,7) + l(pearl,6,'M35 178 H143') +
  box('berry',30,201,196,28,6,6) + at(128,204,1.1,crown) +
  times(5,i=>{
    const x = 58 + i*28, base = 13 + 46*i
    return p(i%2 ? 'gold' : 'lilac',
      `M${x} 37 h28 L${base+46} 88 v15 c0 30 -46 30 -46 0 V88 Z`,6) +
      l(i%2 ? '#fff5a5' : '#ffdfff',5,`M${x+7} 50 L${base+8} 85 H${base+36}`)
  }) +
  box('gold',48,25,160,18,8,5) + star(206,39,25,pearl,.12) + star(42,150,17,sun,.17)

function lantern(x,y,s) {
  return at(x,y,s,l(berry,6,'M0 -100 V-28') + oval('heat',0,0,51) +
    p('gold','M-16 -18 H16 L13 14 L0 27 L-13 14Z',5) +
    p('#fffdba','M-8 -13 H6 L1 13 L-5 7Z') +
    p('#762d75','M-21 -17 L0 -36 L21 -17Z',5) + l(berry,4,'M-15 14 H15'))
}
const scenery =
  '<g clip-path="url(#banner)">' + box('forge',0,0,512,256,0) +
  times(6,i=>l('#461949',3,`M200 ${i*36} h324 M${286+i%2*39} ${i*36} v36 M${451+i%2*39} ${i*36} v36`)) +
  p('#281539','M254 213 V138 A131 131 0 0 1 516 138 V213 Z') +
  times(11,i=>at(385,138,1,p('rim','M-14 -126 H14 L11 -89 H-11 Z',3),-82+16.4*i)) +
  g('',box('#792552',246,0,266,210,0),.68) +
  p('ink','M299 222 V135 A86 88 0 0 1 471 135 V222 Z') +
  oval('heat',392,179,146) +
  p('ember','M300 202 Q292 168 326 127 Q316 163 340 174 Q364 140 367 97 Q397 118 398 148 Q435 105 430 85 Q461 145 453 174 L476 148 L466 203Z') +
  l('#ffc367',5,'M292 195 V136 A93 93 0 0 1 478 136 V195') +
  box('bench',0,198,512,58,0) + l('#ffdc87',5,'M0 199 H512') +
  l('#76304f',8,'M0 219 H512 M486 220 L507 199 M263 220 L286 198') +
  box('#2b143d',0,237,512,22,0) +
  at(222,190,.85,p('#361547','M-26 -17 L-9 -40 V-72 H10 V-40 L26 -17 V8 H-26 Z',4) +
    box('gold',-15,-72,30,10,3,4) + p('lilac','M-22 -15 Q0 -5 22 -15 V3 H-22Z')) +
  lantern(270,58,.92) + lantern(474,51,1.2) +
  box('shade',0,0,512,256,0) +
  g('',l('#723578',3,'M9 178 V36 Q9 10 34 10 H203 M12 225 Q14 245 35 245 H186'),.45) +
  star(30,20,10,'#b97ade') + star(236,227,9,'#ab63c1') +
  star(467,140,9,sun) + star(244,100,8,'#ef9afa') + star(318,25,8,pearl) +
  '</g>'

const images = [
  ['BonkBay',tile,128], ['Clink',clink,256], ['Deal',deal,256], ['Nap',nap,256],
  ['Enchant',enchant,128], ['Smith',smith,128], ['Find',find,128], ['Stall',stall,128],
  ['Backdrop',scenery,512,256],
]
async function render(body,width,height) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${width*4}" height="${height*4}"
    viewBox="0 0 ${256*width/height} 256" stroke-linecap="round" stroke-linejoin="round">
    <defs>${defs}</defs>${body}</svg>`
  const raw = await sharp(Buffer.from(svg)).resize(width,height,{kernel:'linear'}).ensureAlpha().raw().toBuffer()
  // Uncompressed 32-bit TGA. The first scanline is the bottom row.
  const data = Buffer.alloc(18 + width*height*4)
  data[2] = 2
  data.writeUInt16LE(width,12)
  data.writeUInt16LE(height,14)
  data[16] = 32
  data[17] = 8
  for (let i=0; i<width*height; i++) {
    const offset = ((height-1-Math.floor(i/width))*width + i%width)*4
    const out = 18+i*4
    data[out] = raw[offset+2]
    data[out+1] = raw[offset+1]
    data[out+2] = raw[offset]
    data[out+3] = raw[offset+3]
  }
  return data
}
function texture(key) {
  const data = fs.readFileSync(path.join(dir,key+'.tga'))
  const width = data.readUInt16LE(12), height = data.readUInt16LE(14)
  const raw = Buffer.alloc(width*height*4)
  for (let y=0; y<height; y++) {
    for (let x=0; x<width; x++) {
      const i=(y*width+x)*4
      const pos=18+((height-y-1)*width+x)*4
      raw[i]=data[pos+2]
      raw[i+1]=data[pos+1]
      raw[i+2]=data[pos]
      raw[i+3]=data[pos+3]
    }
  }
  return sharp(raw,{raw:{width,height,channels:4}})
}
async function proof(filename) {
  const layers = []
  const place = async (id,left,top,width) =>
    layers.push({input:await texture(id).resize(width).png().toBuffer(),left,top})
  const bg = {width:1112,height:422,channels:4,background:'#f5f4ff'}
  layers.push({input:await sharp({create:bg}).png().toBuffer(),left:0,top:bg.height})
  for (const y of [0,bg.height]) {
    for (const [i,key] of ['Clink','Nap','Deal'].entries()) {
      await place(key,12+i*264,y+8,256)
      await place(key,20+i*85,y+308,76)
    }
    await place('Backdrop',808,y+8,292)
    await place('Clink',956,y+12,138)
    await place('BonkBay',810,y+176,128)
    await place('BonkBay',957,y+185,68)
    await place('BonkBay',1046,y+196,36)
    await place('BonkBay',1054,y+265,20)
    for (const [i,key] of ['Enchant','Smith','Find','Stall'].entries()) {
      await place(key,282+i*128,y+278,128)
      await place(key,814+i*72,y+315,58)
      await place(key,825+i*72,y+382,28)
    }
  }
  await sharp({create:{...bg,height:bg.height*2,background:'#15152a'}}).composite(layers).png().toFile(filename)
}
async function main() {
  const args = process.argv.slice(2)
  assert(args.every(a=>a==='--check' || /^--proof=.+\.png$/.test(a)), 'Expected --check or --proof=path.png')
  const check = args.includes('--check')
  if (!check) fs.mkdirSync(dir,{recursive:true})
  for (const [key,body,w,h=w] of images) {
    const file=path.join(dir,key+'.tga')
    const data=await render(body,w,h)
    if (!check) fs.writeFileSync(file,data)
    assert(fs.readFileSync(file).equals(data), 'Texture diverged from source: '+key)
    if (key!=='BonkBay' && key!=='Backdrop') {
      for (let i=0; i<w*h; i++) {
        if (i<w || i>=w*(h-1) || i%w===0 || i%w===w-1)
          assert(data[21+4*i]===0, 'Clipped illustration: '+key)
      }
    }
    const {channels}=await texture(key).stats()
    assert(channels[3].min===0 && channels[3].max===255, 'Missing alpha range: '+key)
  }
  for (const arg of args) if (arg.startsWith('--proof=')) await proof(arg.slice(8))
  console.log('Verified '+images.length+' BonkBay textures from source.')
}
main().catch(error=>{console.error(error); process.exitCode=1})
