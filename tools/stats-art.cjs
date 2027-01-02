'use strict'

// Original vector art for the iPeel phone and PvP Report. No fonts or input images.
// With Sharp 0.35.5 on NODE_PATH, run node tools/stats-art.cjs [--check].
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const sharp = require('sharp')
const output = path.join(__dirname, '../iPeel/Media/Stats')

const ink = '#0a1531'
const cream = '#fffad9'
const gold = 'url(#gold)'
const silver = 'url(#silver)'
const jade = 'url(#jade)'
const coral = 'url(#coral)'
const blue = 'url(#blue)'
const grad = (id, stops, axis = 'x2="0" y2="1"') =>
  `<linearGradient id="${id}" ${axis}>${stops.map(([p,c,a=1]) =>
    `<stop offset="${p}" stop-color="${c}" stop-opacity="${a}"/>`).join('')}</linearGradient>`
const glow = (id,c) => `<radialGradient id="${id}"><stop stop-color="${c}"/>
  <stop offset=".42" stop-opacity=".46" stop-color="${c}"/>
  <stop offset="1" stop-opacity="0" stop-color="${c}"/></radialGradient>`
const outline = (width = 3.2, color = ink) =>
  `stroke="${color}" stroke-width="${width}" paint-order="stroke"`
const shape = (fill,d,extra='') => `<path fill="${fill}" d="${d}" ${extra}/>`
const line = (color,width,d) => shape('none',d,`stroke="${color}" stroke-width="${width}"`)
const framed = (fill,d,w) => shape(fill,d,outline(w))
const circle = (x,y,r,fill,extra='') => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${extra}/>`
const oval = (x,y,w,h,fill,opacity=1) =>
  `<ellipse cx="${x}" cy="${y}" rx="${w}" ry="${h}" fill="${fill}" opacity="${opacity}"/>`
const rect = (x,y,w,h,r,fill,extra='') =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill}" ${extra}/>`
const group = (transform,body) => `<g transform="${transform}">${body}</g>`
const at = (x,y,s,body,angle=0) => group(`translate(${x} ${y}) rotate(${angle}) scale(${s})`,body)
const repeat = (n,fn) => Array.from({length:n},(_,i)=>fn(i)).join('')
const flip = body => group('translate(64 0) scale(-1 1)',body)
const star = (x,y,size,color=cream) => at(x,y,size,shape(color,'M0 -1L.31 -.27 1 0 .31 .27 0 1 -.31 .27 -1 0 -.31 -.27Z'))
const diamond = (x,y,size,color) => at(x,y,size,shape(color,'M0 -1 1 0 0 1 -1 0Z'))

const enamel = [
  grad('gold',[[0,'#ffffc6'],[.32,'#ffe575'],[.73,'#ffba32'],[1,'#f5791d']]),
  grad('jade',[[0,'#c2ffff'],[.45,'#57f2d5'],[1,'#0fa3ad']]),
  grad('coral',[[0,'#ffc582'],[.5,'#ff786e'],[1,'#d22351']]),
  grad('silver',[[0,'#ffffff'],[.46,'#d7f8ff'],[1,'#79a7e9']]),
  grad('blue',[[0,'#88f4ff'],[.48,'#399cff'],[1,'#364bd8']]),
  grad('iris',[[0,'#4c56a4'],[1,'#182246']])
].join('')

// Keep the launcher's two blade facets and sweeping guards on a bare silhouette.
function sword(angle,facet,grip) {
  return at(32,30,1,
    framed(grip,'M-3.6 15H3.6V30H-3.6Z')+
    framed(gold,'M-5 28H5L4 33 0 35 -4 33Z')+
    framed(silver,'M0 -33 6 -23 5 17H-5L-6 -23Z',4)+
    shape(facet,'M0 -32 6 -23 5 17H0Z')+
    shape('white','M0 -31V-8L-3 -23Z')+
    framed(gold,'M-11 12Q0 19 11 12L10 20 0 24 -10 20Z',4)+
    shape(cream,'M-11 12Q0 19 11 12L10 15Q0 22 -10 15Z')+
    diamond(0,20,3,ink)+diamond(0,20,1.9,grip),angle)
}

function dial() {
  return circle(32,35,23,silver,outline(4))+circle(32,35,18,'url(#iris)')+
    shape(blue,'M32 35V19A16 16 0 0 1 48 35Z')+
    line(cream,4,'M32 23V35L41 40')+circle(32,35,3.6,gold)
}

function cup() {
  const ear = 'M17 14H6Q6 33 22 32'
  const handle = line(ink,10,ear)+line(gold,6,ear)
  return handle+flip(handle)+
    framed(gold,'M27 34H37L36 45 43 50H21L28 45Z')+
    framed('url(#iris)','M21 49H43L48 56Q48 58 45 58H19Q16 58 16 56Z')+
    rect(24,51,16,5,1,gold)+
    framed(gold,'M15 8H49L47 24Q46 37 32 41Q18 37 17 24Z')+
    shape('#fff9b6','M19 10H24Q22 24 25 32Q20 29 19 10Z')+
    rect(13,6,38,6,3,gold,outline(3))+star(32,24,8,'#9d451a')+star(32,23,5,cream)
}

function cog() {
  const teeth = repeat(8,i=>group('rotate('+i*45+' 32 32)',shape(silver,'M25 15 27 5H37L39 15Z')))
  const face = teeth+circle(32,32,21,silver)
  return `<g stroke="${ink}" stroke-width="3.8">${face}</g>`+face+
    circle(32,32,14,ink)+circle(32,32,10,gold)+circle(32,32,5.2,'#293961')
}

const glyphs = {
  Results: sword(-44,'#9fb7ec',coral)+sword(44,blue,jade)+star(32,11,7,'#ffdf75'),
  Trends:
    rect(7,39,12,17,2.5,blue,outline())+rect(26,31,12,25,2.5,jade,outline())+
    rect(45,22,12,34,2.5,gold,outline())+
    line(ink,9,'M7 29 22 16 34 20 51 10')+line('#ecffff',5,'M7 29 22 16 34 20 51 10')+
    framed(gold,'M45 6H58L55 18Z',2.6),
  Maps:
    framed(gold,'M5 16 23 10 41 16 59 10V48L41 55 23 49 5 55Z')+
    shape('#b55f2f','M23 10 41 16V55L23 49Z')+shape('#fff6b9','M5 16 23 10V16L5 22Z')+
    shape(jade,'M5 34 16 26 23 31 41 36 51 28 59 29V41L46 44 41 40 23 36 14 41 5 40Z')+
    line(ink,3,'M33 38V7')+oval(33,39,6,3,ink)+
    framed(coral,'M33 7Q40 3 47 8L58 9 52 15 57 22Q48 22 44 20Q39 17 33 21Z')+
    shape('#ffcda0','M34 7Q41 4 47 8L58 9 55 12Q50 12 45 10Q40 8 34 10Z'),
  Rank:
    framed(blue,'M7 6H24L34 22 28 38Z')+framed(jade,'M40 6H57L37 38 30 23Z')+
    circle(32,39,20,gold,outline(4))+circle(32,39,15,'#a64c1e')+
    circle(32,40,13,'url(#iris)')+star(32,39,12,gold)+diamond(32,39,4,cream),
  Report:
    rect(5,8,54,48,7,silver,outline(4))+rect(9,12,46,40,4,ink)+
    rect(12,15,40,29,2,'url(#iris)')+
    rect(17,28,7,12,1,jade)+rect(28,21,7,19,1,gold)+rect(39,31,7,9,1,coral)+
    rect(25,47,14,2,1,cream),
  Filter:
    [16,42,25].map((x,i)=>at(x,13+i*19,1,
      rect(6-x,-3,52,6,3,silver,outline())+circle(0,0,8,i===1?gold:jade,outline(4))+
      circle(-1,-2,3,'#efffff'))).join(''),
  Source:
    rect(9,5,45,54,6,blue,outline(4))+rect(12,44,43,12,5,'#fff3be',outline())+
    shape('url(#iris)','M16 10H49V40H16Z')+line('#bffbff',4,'M23 21H42 M23 29H36')+
    framed(coral,'M33 46H46V60L39.5 56 33 60Z',2.6),
  Trophy: cup(),
  History:
    line(ink,10,'M14 19A23 23 0 1 1 10 40')+line(jade,6.6,'M14 19A23 23 0 1 1 10 40')+
    framed(gold,'M5 10V29L23 25Z')+
    line(ink,9,'M32 19V34L42 39')+line(cream,5,'M32 19V34L42 39'),
  Session:
    rect(27,5,10,12,1,silver,outline())+rect(21,4,22,7,3,gold,outline())+
    at(51,16,1,rect(-6,-4,12,8,2,coral,outline()),43)+dial(),
  Honor:
    framed(gold,'M32 4Q43 12 56 12L54 33Q53 47 32 59Q11 47 10 33L8 12Q21 12 32 4Z')+
    shape(blue,'M32 11Q40 16 50 17L48 33Q46 44 32 52Q18 44 16 33L14 17Q24 16 32 11Z')+
    shape('url(#iris)','M32 11Q40 16 50 17L48 33Q46 44 32 52Z')+
    line(cream,5,'M22 27 32 21 42 27 M23 37 32 31 41 37'),
  Best:
    framed(gold,'M6 17 21 29 32 8 43 29 58 17 52 48H12Z')+
    shape('#f2792c','M8 21 22 32 16 42H12ZM56 21 42 32 48 42H52Z')+
    rect(11,45,42,9,3,gold,outline())+diamond(32,33,9,ink)+diamond(32,33,6,jade)+
    circle(7,17,4,coral,outline(2.8))+circle(57,17,4,coral,outline(2.8))+star(32,9,6,cream),
  Factions:
    line(ink,8,'M19 57 42 8M45 57 22 8')+line(gold,4,'M19 57 42 8M45 57 22 8')+
    framed(coral,'M23 10Q14 9 5 16L11 24 5 34 30 27Z')+
    framed(blue,'M41 10Q50 9 59 16L53 24 59 34 34 27Z')+
    diamond(18,20,5,cream)+diamond(46,20,5,cream)+diamond(32,30,4,gold),
  Settings: cog()
}

const dusk = [
  grad('sky',[[0,'#17295c'],[.2,'#54428d'],[.36,'#fd775c'],[.48,'#ffe892'],[.59,'#c25e53'],[1,'#171338']]),
  grad('shade',[[0,'#0b1931',.88],[.32,'#101f45',.95],[.56,'#15264a',.91],[.65,'#102343',.76],[.765,'#112044',.64],[.835,'#0e1c40',0],[1,'#10264a',.19]],'x2="1" y2="0"'),
  grad('edge',[[0,'#112948',.08],[.57,'#0f1c39',0],[.70,'#0e1b36',.64],[1,'#070f24',.79]]),
  grad('wall',[[0,'#ca6361'],[.18,'#653953'],[.66,'#352242'],[1,'#161739']]),
  grad('ribbon',[[0,'#263c64',.98],[.52,'#192e51',.97],[1,'#111f3b',.96]]),
  grad('rim',[[0,'#94bcff',.37],[.36,'#4f7cba',.31],[1,'#3b76ae',.15]]),
  glow('sun','#ffe583'),glow('light','#ff9226'),glow('beam','#75fff7')
].join('')

function spire(x,y,s) {
  return at(x,y,s,
    shape('#6d3a69','M-9 80V16L-13 10H-6L0 -20 7 10H13L9 16V80Z')+
    shape('#af4d68','M0 -19 7 10H2L-1 16V80H-6V12H-9L-11 10H-6Z')+
    rect(-4,19,2,10,1,'#ffd99a')+rect(2,19,2,10,1,'#ffa06f')+
    line('#592c5b',1,'M0 -17V-29')+shape('#b32050','M0 -29Q7 -29 15 -25L0 -24Z'))
}

function pennant(x,y,s,cloth,hem,angle=0) {
  return at(x,y,s,
    line(ink,5,'M0 -5V108')+line(gold,2.5,'M-1 -6V96')+
    diamond(0,-7,5,'#fff4a1')+diamond(0,-7,3,cloth)+
    shape(ink,'M1 2Q16 11 34 6L53 6 43 18 54 26Q43 23 27 30L23 38 2 35Z')+
    shape(cloth,'M1 1Q17 10 38 5L54 5 42 17 53 25Q43 22 26 29L22 37 1 34Z')+
    shape(hem,'M1 1Q17 9 38 5H54L50 9Q39 7 27 11Q15 14 1 6Z')+
    shape('#211835','M29 8L23 34 26 29Q39 23 44 24L37 21Z','opacity=".42"')+
    shape(hem,'M2 31L20 34 22 37 2 34Z')+
    star(15,21,9,cream)+diamond(15,21,3,cloth),angle)
}

function torch(x,y,s) {
  return at(x,y,s,
    shape('#121333','M-9 5H9L6 46H-6Z')+
    shape('#60284a','M-8 7H-1V37H-6Z')+
    circle(0,-9,34,'url(#light)')+
    shape('#ff7631','M-7 0Q-12 -7 -7 -15Q-6 -9 -4 -9Q-2 -14 -1 -25Q5 -20 5 -11L9 -15Q12 -3 5 1Z')+
    shape('#fff3a8','M-5 0Q-7 -4 -4 -8L-2 -5 1 -15Q7 -7 5 0Z')+
    shape(ink,'M-14 0H14L7 9H-7Z')+rect(-14,-1,28,3,1,gold)+
    rect(-8,8,16,3,1,'#ff7d36')+star(-6,-21,2)+star(5,-27,1.4))
}

// Fixed geometry and a deterministic scatter of tiny lights make the arena repeatable.
function arena() {
  let state = 31
  const next = n => {
    state = state * 16807 % 2147483647
    return state / 2147483647 * n
  }
  const sky = rect(0,0,512,256,0,'url(#sky)')+
    repeat(72,()=>circle(next(512),next(60),.3+next(.8),'#ffdba4'))+
    circle(418,97,115,'url(#sun)')+
    shape('#fff1aa','M408 120 465 0H498Z M409 119 333 0H313Z M407 112 0 1V40Z','opacity=".14"')+
    circle(418,97,24,'#fff8c4')+
    shape('#ffc483','M304 60Q328 55 334 58Q350 64 381 62Q323 68 303 63L262 62Z M438 75L464 70H505L478 74 500 75 427 79Z')+
    shape('#fff6b0','M368 82H424L403 84H372L347 86Z M419 102L452 98H490L456 101Z')+
    repeat(4,i=>at(382+i*13,66+next(13),.65+next(.4),shape('#512957','M-8 -4Q-3 -4 0 -1Q4 -4 8 -3Q2 -2 0 1Q-2 -2 -8 -4'),i*14-17))
  const peaks = shape('#b3546f','M0 106 74 52 152 111 235 81 278 92 308 66 354 110 377 86 393 112 417 104 431 111 459 84 480 100 512 80V163H0Z')+
    shape('#6f426e','M0 65 98 125 150 83 190 110 251 69 322 114 348 95 391 129 418 117 436 124 463 104 471 107 512 67V161H0Z')+
    shape('#d8816a','M251 69 322 114 274 92 289 110Z M348 95 391 129 363 110 369 119Z M463 104 472 107 512 67 500 90 505 82 486 115Z')+
    spire(309,97,1.4)+spire(330,96,.76)+spire(364,111,.86)+spire(375,119,.52)+
    spire(447,116,.61)+spire(462,87,1.42)+spire(485,92,.85)
  const gallery = shape('url(#wall)','M0 129Q174 71 356 130Q434 155 512 93V256H0Z')+
    shape('#472345','M0 129Q174 71 356 130Q434 155 512 93V98Q434 162 356 136Q174 76 0 137Z')+
    line('#ffb66c',2,'M0 129Q174 71 356 130Q434 155 512 93')+
    repeat(17,i=>{
      const x=274+i*15, d=x-390
      return at(x,144-d*d*.0025,1,shape('#311d40','M-5 15V3A5 5 0 1 1 5 3V15Z')+
        rect(-2,6,2,5,1,'#ff9652'),-d*.3)
    })+
    shape('#311e40','M0 148Q156 83 291 140Q413 186 512 132V256H0Z')+
    repeat(315,i=>{
      const x=204+next(308), y=166+next(40)-Math.pow(x-390,2)*.00215
      return circle(x,y,.6+next(1.3),['#a14a5f','#ffb061','#7ca1c9','#ee6b49','#452449'][i%5])
    })+
    shape('#182149','M0 157Q125 139 234 173Q382 234 512 169V256H0Z')+
    line('#ac5457',4,'M0 157Q125 139 234 173Q382 234 512 169')+
    line('#ffb159',2,'M0 155Q125 137 234 171Q382 232 512 167')+
    oval(392,255,142,33,'#44213b')+
    oval(392,253,132,27,'#c6674a')+oval(392,255,118,23,'#a3494e')
  const pennants = pennant(336,72,.79,blue,'#b3fcff',-5)+
    pennant(276,88,.76,coral,'#ffcb6d',5)+group('translate(512 0) scale(-1 1)',pennant(30,42,1.14,coral,'#ffe986',-5))+
    pennant(399,124,.44,jade,'#f3ffec')+
    torch(319,170,1.38)+torch(447,157,.82)+torch(493,139,1.54)+
    shape('#161931','M256 233 292 208 334 243 441 259 512 182V256H256Z')+
    shape('#141733','M0 189L215 207 361 265H0Z')+
    repeat(39,i=>{
      const x=320+next(192), y=98+next(139)
      return at(x,y,.45+next(.86),shape(i%2?'#ffb05a':'#ffe9a6','M-1 2 1 -3 1 1 -1 3Z'),-20+next(75))
    })
  const crowd = repeat(22,i=>{
    const x=350+i*7.6,y=212+next(8)-Math.pow(x-398,2)*.0026
    const arms=i%2?'M-8 -7 -4 1 4 1 9 -9':'M-6 2 6 1'
    return at(x,y,.68+next(.63),line(ink,2.7,arms)+circle(0,-2,3.5,ink)+
      shape(ink,'M-4 0H4L6 15H-5Z')+line('#d27563',.9,'M-3 -4Q-1 -7 2 -5'))
  })+shape(ink,'M328 219Q421 234 512 195V256H327Z')+
    line('#884847',2,'M334 228Q424 237 512 206')
  return sky+peaks+gallery+pennants+crowd+
    rect(0,0,512,256,0,'url(#shade)')+rect(0,0,512,256,0,'url(#edge)')+
    oval(0,252,246,108,'url(#beam)',.10)+
    repeat(16,i=>circle(10+next(275),next(75),.4+next(.7),'#63bfee','opacity=".41"'))+
    star(282,34,3.6,'#496391')+star(323,49,2.1,'#496391')+star(438,24,3.8,'#fffcd5')
}

function ribbon() {
  return '<clipPath id="bar"><rect width="512" height="128" rx="29"/></clipPath>'+
    '<g clip-path="url(#bar)">'+rect(0,0,512,128,0,'url(#ribbon)')+
    oval(44,-89,304,150,'url(#beam)',.15)+oval(429,166,284,116,'url(#beam)',.095)+
    '<g opacity=".075">'+repeat(6,i=>line('#baf6ff',1,
      `M-2 ${77+i*9}Q80 ${113+i*8} 142 131 M375 0Q456 ${15+i*9} 515 ${5+i*8}`))+'</g>'+
    rect(1,1,510,126,28,'none','stroke="url(#rim)" stroke-width="2"')+'</g>'
}

const assets = [
  ...Object.entries(glyphs).map(([name,body])=>({name,body,w:64,h:64})),
  {name:'Arena',body:arena(),w:512,h:256},
  {name:'Ribbon',body:ribbon(),w:512,h:128}
]

async function render({name,body,w,h}) {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${w*4}" height="${h*4}"
    viewBox="0 0 ${w} ${h}" stroke-linecap="round" stroke-linejoin="round">
    <defs>${enamel}${dusk}</defs>${body}</svg>`
  const pixels = await sharp(Buffer.from(svg)).resize(w,h,{kernel:'linear'}).ensureAlpha().raw().toBuffer()
  const tga = Buffer.alloc(18+w*h*4)
  tga[2] = 2
  tga.writeUInt16LE(w,12)
  tga.writeUInt16LE(h,14)
  tga[16] = 32
  tga[17] = 8
  let clear = 0, solid = 0
  // Straight BGRA, bottom row first. Continue the dark ink into clear edges.
  for (let y=0; y<h; ++y) for (let x=0; x<w; ++x) {
    const p = (y*w+x)*4
    const q = 18+((h-y-1)*w+x)*4
    const alpha = pixels[p+3]
    if (!alpha) ++clear
    if (alpha>192) ++solid
    tga[q] = alpha<16 ? 49 : pixels[p+2]
    tga[q+1] = alpha<16 ? 21 : pixels[p+1]
    tga[q+2] = alpha<16 ? 10 : pixels[p]
    tga[q+3] = alpha
  }
  assert(solid>w*h*.14 && (name==='Arena' ? clear===0 : clear>0),name+' coverage')
  return tga
}

async function main(){
  const check = process.argv[2] === '--check'
  assert(process.argv.length === (check ? 3 : 2),'Usage: node tools/stats-art.cjs [--check]')
  if (!check) fs.mkdirSync(output,{recursive:true})
  for (const asset of assets) {
    const file = path.join(output,asset.name+'.tga')
    const bytes = await render(asset)
    if (!check) fs.writeFileSync(file,bytes)
    assert(fs.readFileSync(file).equals(bytes),'Art differs from source: '+asset.name)
  }
  console.log('Verified '+assets.length+' PvP Stats textures, native TGA 32-bit with straight alpha')
}

if (require.main === module) main().catch(error=>{console.error(error);process.exitCode = 1})
