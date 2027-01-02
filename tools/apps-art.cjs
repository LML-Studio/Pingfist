'use strict'

// Original vector artwork for the native iPeel folder. Run with Sharp 0.35.5
// on NODE_PATH: node tools/apps-art.cjs [--check]. No browser or fonts required.
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const sharp = require.main === module ? require('sharp') : null

const appDir = path.resolve(__dirname, '../iPeel/Apps/Art')
const proofDir = path.resolve(__dirname, '../design/apps')
const check = process.argv[2] === '--check'
const tabletOnly = process.argv[2] === '--tablet'
if (require.main === module) assert(process.argv.length === (check || tabletOnly ? 3 : 2), 'Usage: node tools/apps-art.cjs [--check|--tablet]')

const rect = (x, y, w, h, r, fill, extra = '') =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill}" ${extra}/>`
const ellipse = (x, y, rx, ry, fill, extra = '') =>
  `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${ry}" fill="${fill}" ${extra}/>`
const dot = (x, y, r, fill, extra = '') => ellipse(x, y, r, r, fill, extra)
const shape = (fill, d, extra = '') => `<path d="${d}" fill="${fill}" ${extra}/>`
const stroke = (color, width) => `stroke="${color}" stroke-width="${width}"`
const line = (color, width, d, extra = '') => shape('none', d, stroke(color, width) + ' ' + extra)
const group = (transform, body, extra = '') => `<g transform="${transform}" ${extra}>${body}</g>`
const at = (x, y, scale, body, angle = 0) => group(`translate(${x} ${y}) rotate(${angle}) scale(${scale})`, body)
const repeat = (count, draw) => Array.from({length: count}, (_, i) => draw(i)).join('')
const ink = name => `url(#${name})`
const ivory = '#fff5d6'
const gold = '#ffcf42'
const spark = (x, y, s, color = ivory) => at(x, y, s,
  shape(color, 'M0 -1Q.15 -.16 .82 0Q.15 .16 0 1Q-.15 .16 -.82 0Q-.15 -.16 0 -1'))
const stops = list => list.map(([p,c,a=1]) => `<stop offset="${p}" stop-color="${c}" stop-opacity="${a}"/>`).join('')
const gradient = (id, list, axes = 'x2="0" y2="1"') =>
  `<linearGradient id="${id}" ${axes}>${stops(list)}</linearGradient>`
const glow = (id, color) => `<radialGradient id="${id}">${stops([[0,color,.92],[1,color,0]])}</radialGradient>`
const dusk = (id, a, b) => gradient(id, [[0,a],[.40,a,.96],[.56,b,.83],[.69,b,0]], 'x2="1" y2="0"')

const defs = [
  gradient('cobalt', [[0,'#389fff'],[.45,'#1355ef'],[1,'#091c88']], 'x2=".45" y2="1"'),
  gradient('paprika', [[0,'#ff8361'],[.52,'#fa4235'],[1,'#c41939']], 'x2=".36" y2="1"'),
  gradient('frost', [[0,'#e6edff'],[.45,'#a2b3df'],[1,'#6c77ad']], 'x2=".3" y2="1"'),
  gradient('honey', [[0,'#fff199'],[.54,'#ffcd45'],[1,'#ff8f2c']]),
  gradient('crust', [[0,'#ffec98'],[.35,'#ffbf4e'],[.78,'#ea7429'],[1,'#aa3928']]),
  gradient('water', [[0,'#c6ffff'],[.29,'#4de8ff'],[.65,'#149aff'],[1,'#4935bf']]),
  gradient('azure', [[0,'#2356c3'],[.47,'#5ebaff'],[.8,'#feecbd'],[1,'#ffc571']]),
  gradient('peach', [[0,'#b73867'],[.35,'#ff7654'],[.7,'#ffc76e'],[1,'#ffe79d']]),
  gradient('plum', [[0,'#2c1e4f'],[.56,'#82416a'],[1,'#df7151']]),
  gradient('velvet', [[0,'#7456ce'],[.45,'#44358c'],[1,'#201945']], 'x2=".82" y2=".46"'),
  glow('lantern', '#ffbd45'), glow('magic', '#46e9ff'),
  dusk('blueHaze', '#09194b', '#132c72'),
  dusk('redHaze', '#461331', '#702038'),
  dusk('shopHaze', '#241735', '#422044'),
  '<mask id="banner" maskUnits="userSpaceOnUse" x="0" y="0" width="352" height="96"><rect width="352" height="96" rx="12" fill="white"/></mask>',
].join('')

// A checker roof light, twin round headlamps and the bonnet of a tiny yellow cab.
// Keep the filename for existing installations and older directory clients.
const night = '#101728'
const taxi =
  rect(.6,.6,98.8,98.8,24.4,night,stroke('#34415a',1.2)) +
  rect(36,11,28,16,5,ink('honey')) +
  repeat(4,i=>rect(40+5*i,14+(i%2)*5,5,5,night)) +
  rect(15,69,15,17,5,'#475368') + rect(70,69,15,17,5,'#475368') +
  rect(6,40,14,9,4,gold) + rect(80,40,14,9,4,gold) +
  shape(ink('honey'),'M10 68V59Q10 54 16 48L24 28Q26 23 33 23H67Q74 23 76 28L84 48Q90 54 90 59V68Q90 77 82 77H18Q10 77 10 68Z') +
  shape('#19334a','M23 47L30 32Q31 29 36 29H64Q69 29 70 32L77 47Z') +
  shape('#74cbe7','M26 44L32 32H68L73 44Z') +
  shape('#d8f9fc','M27 44L33 32H46L37 44ZM42 44L51 32H55L46 44Z') +
  line('#ffe88d',2.8,'M20 51H80') +
  repeat(2,i=>dot(25+50*i,62,8,'#ed8c19')+dot(25+50*i,62,6.1,'#fffdf0')) +
  rect(37,57,26,10,4,night) +
  repeat(3,i=>rect(41+7*i,60,4,4,1,'#50617a')) +
  rect(33,71,34,9,4,night) + rect(41,73,18,4,1,ivory)
const soulber = taxi

// Letter the delivery bag explicitly so the game and browser use identical contours.
const tomato='#ff3008'
const letters={
  D:'M0 0H4C11 0 11 11 4 11H0ZM2.6 2.4V8.6H4C7.7 8.6 7.7 2.4 4 2.4Z',
  O:'M4.8 0C11.2 0 11.2 11 4.8 11C-1.6 11-1.6 0 4.8 0ZM4.8 2.4C1.8 2.4 1.8 8.6 4.8 8.6C7.8 8.6 7.8 2.4 4.8 2.4Z',
  U:'M0 0H2.6V6.3C2.6 9.4 6.4 9.4 6.4 6.3V0H9V6.4C9 12.6 0 12.6 0 6.4Z',
  G:'M9.4 1.9L7.6 3.6C5 1 2.4 2.9 2.4 5.6Q2.4 9.5 7 8.2V6.8H5V4.7H9.5V9.6C5.5 12.5 0 11 0 5.6C0 .3 5.6-1.8 9.4 1.9Z',
  H:'M0 0H2.6V4.3H6.4V0H9V11H6.4V6.7H2.6V11H0Z',
  A:'M0 11L3.9 0H6.4L10.4 11H7.7L7 9H3.3L2.6 11ZM4 6.7H6.3L5.1 3.1Z',
  S:'M8.5 1.6L7 3.4Q5.8 2 3.8 2.3Q1 3.5 5.5 4.5C12 6 8 14 0 9.6L1.4 7.6Q5 10 6.2 8Q6.4 7.1 3 6.5C-3 4.6 .7-3 8.5 1.6Z'
}
const wordmark=at(8.6,72,.82,[...'DOUGHDASH'].map((letter,i)=>
  at(i*11.4,0,1,shape(tomato,letters[letter],'fill-rule="evenodd"'))).join(''))
const dashMark=shape(tomato,
  'M11 20Q8 17 12 17H65A24 24 0 0 1 65 65H51Q49 65 47 63L35 51Q33 48 37 48H65A7 7 0 0 0 65 34H28Q25 34 23 32Z') +
  line('#fffdf8',2.6,'M58 18L54 23M67 18L63 23')
const doughdash=rect(.6,.6,98.8,98.8,24.4,'#fffdf8',stroke('#ffeae4',1.2)) + dashMark + wordmark

// The four miniatures match the position of each app when the folder opens.
const kek=rect(0,0,100,100,24,'#071126') +
  ['#02f4ee','#fb2661','#fff'].map((color,i)=>at([3,-3,0][i],[-2,3,0][i],1,
    shape(color,'M22 21H39V42L59 21H80L54 48L81 79H60L39 55V79H22Z'))).join('')
const waves=rect(0,0,100,100,24,'#121212')+dot(50,50,39.5,'#1ed760')+
  line('#121212',8.2,'M27 37Q50 31 75 44')+line('#121212',7,'M29 50Q50 44 70 56')+line('#121212',5.5,'M31 62Q50 58 66 68')
const folder=rect(.6,.6,98.8,98.8,24.4,ink('frost'),stroke('#dbe7ff',1.2))+
  at(11,11,.36,kek)+at(53,11,.36,waves)+at(11,53,.36,taxi)+at(53,53,.36,doughdash)

// Loading this module from the storyboard requires no native rendering dependency.
const svgIcon=body=>`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="128" height="128" stroke-linecap="round" stroke-linejoin="round"><defs>${defs}</defs>${body}</svg>`
module.exports={icons:{taxi:svgIcon(taxi),doughdash:svgIcon(doughdash),folder:svgIcon(folder)}}

// Monochrome masks share the weight and round ends of the flight icons.
const controls = {
  bag: 'M20 31H80L86 79Q87 88 77 88H23Q13 88 14 79ZM34 42V27A16 16 0 0 1 66 27V42',
  compass: 'M50 10A40 40 0 1 1 50 90A40 40 0 1 1 50 10M70 30L58 58L30 70L42 42Z',
  tram: 'M28 20H72Q83 20 83 31V63Q83 74 72 74H28Q17 74 17 63V31Q17 20 28 20ZM17 49H83M50 21V49M38 10H62M32 61H34M66 61H68M32 76L21 89M68 76L79 89',
  receipt: 'M20 11L30 18L40 11L50 18L60 11L70 18L80 11V89L70 82L60 89L50 82L40 89L30 82L20 89ZM35 37H65M35 51H65M35 65H50',
  cloche: 'M10 71H90M16 70A34 34 0 0 1 84 70M42 22H58M50 23V35M22 84H78',
}

// Bottle, loaf and delivery basket. The same props travel through both food scenes.
const bread =
  shape(ink('crust'),'M5 53C5 36 23 23 51 23Q93 24 95 54Q94 77 51 78Q6 78 5 53Z',stroke('#743139',4)) +
  shape('#ffdc7a','M9 53C13 26 64 16 85 41Q57 26 29 41Q17 46 9 53') +
  shape('#963731','M11 61Q49 76 89 58Q86 74 49 74Q22 74 11 61') +
  [24,42,60].map((x,i) => at(x,[30,25,25][i],1,
    shape('#a74124','M0 0Q16 9 16 30Q6 24 0 0Z') +
    shape('#fff2b3','M0 0Q13 14 16 30Q4 25 0 0Z'))).join('') +
  line('#ffefad',2.5,'M19 53L22 51M27 58L28 59M44 62L46 61M63 59L64 58M80 45L82 47M82 54L83 53')

const water =
  shape(ink('water'),'M39 19H61V31C61 38 82 41 82 63A32 30 0 0 1 18 63C18 41 39 38 39 31Z',stroke('#1c255d',4)) +
  shape('#c7ffff','M22 60Q23 47 39 39L45 35H55Q66 41 76 54Q65 48 52 55Q34 65 22 60') +
  shape('#1453bf','M29 76Q58 87 77 59Q78 77 59 87Q40 91 29 76') +
  shape('#d58a35','M38 20L35 7Q50 2 65 7L62 20Z',stroke('#4e2844',4)) +
  rect(41,8,10,8,2,'#ffcf69') +
  rect(32,17,36,11,4,ink('honey'),stroke('#6d3144',3.5)) +
  line('#fff',4,'M40 20H49M28 66Q27 56 34 50') +
  spark(53,65,16,'#f0ffff') + dot(67,56,3,'#87fdff') + dot(40,76,2,'#aaffff')

const basket =
  group('rotate(-55 25 44)',at(-13,6,.76,bread)) +
  group('rotate(15 70 37)', at(43,0,.56,water)) +
  shape(ink('crust'),'M10 53H90L82 85Q80 93 72 93H28Q19 93 18 86Z',stroke('#642331',4)) +
  line('#b54627',3,'M20 73H80M23 83H77M30 62L34 88M70 62L66 88') +
  rect(6,49,88,12,4,ink('honey'),stroke('#7f3030',4)) +
  shape('#f44232','M37 51H63V77L50 88L37 77Z',stroke('#983029',3)) +
  spark(50,68,11)

// Every banner is drawn in logical screen units. The gradient protects the
// first 56 percent for the Lua copy. Never bake labels into a texture.
function banner(body, haze) {
  const dust = repeat(32,i=>dot((i*71+7)%192,(i*37+8)%96,.3+(i%3)*.24,ivory)) +
    spark(16,12,2.8) + spark(132,84,3.5) + spark(166,21,2.8)
  return `<g mask="url(#banner)">${body}${rect(0,0,352,96,0,ink(haze))}
    <g opacity=".16">${dust}</g></g>`
}

const cloud = shape(ivory,'M-36 0Q-30 -4 -15 -4Q-11 -14 -1 -11Q13 -24 21 -5Q32 -5 40 0Z')
const pine = shape('#0c2456','M0 0L-4 11L-2 10L-8 19L-5 18L-11 28L-6 26L-13 37H13L6 26L11 28L5 18L8 19L2 10L4 11Z')
const tower =
  shape('#fcdeb0','M-6 0H6L8 42H-8Z') +
  shape('#925372','M1 0H6L8 42H1Z') +
  shape('#224691','M-9 2Q-2 -8 0 -25Q2 -8 9 2Z') +
  shape('#4273ca','M-9 2Q-2 -8 0 -25L-1 2Z') +
  line('#e6863c',1,'M-9 2H9M-6 17H6M0 -26V-32') +
  shape('#e74b33','M0 -32Q6 -33 11 -29L0 -28Z') +
  shape('#3c3a70','M-4 13V7L-2 5L0 7V13ZM-4 28V22L-2 20L0 22V28Z')

// A striped airship with fin stabilizers, a viewing deck and an oak keel.
const airship =
  line('#27325b',1.6,'M-26 6L-13 24M-12 12L-6 25M13 12L8 25M26 6L17 23') +
  shape('#9a3b32','M-26 -5L-42 -17H-49L-43 -2L-49 13L-40 13L-26 5Z',stroke('#302049',1.8)) +
  shape(gold,'M-45 -15L-41 -15L-35 -5L-41 -3ZM-40 3L-44 11H-41L-36 3Z') +
  shape('#321e43','M-16 20H21Q17 33 2 33H-8Q-14 30 -16 20Z') +
  shape('#9e4134','M-12 25H16Q3 37 -12 28Z') +
  line('#f5ae52',1.7,'M-18 22H21M-11 28H10') +
  repeat(4,i=>rect(-11+7*i,19,4,5,1,'#ffed95',stroke('#372042',1))) +
  shape(ink('honey'),'M-40 0C-21 -28 31 -30 39 -3Q43 10 24 16Q-14 27 -40 0Z',stroke('#552539',2)) +
  shape('#da4128','M-38 0Q-14 -19 17 -16Q34 -13 38 -3Q15 -16 -38 0M-38 1Q4 14 38 1C28 19 -12 20 -38 1') +
  shape('#984231','M-33 5Q-4 23 31 12Q2 30 -33 5') +
  line('#ab5532',1.8,'M-14 -17Q-24 -2 -14 14M13 -19Q1 1 13 18M29 -13Q20 -2 30 13') +
  line('#fff1a1',1.15,'M-13 -17Q-20 -4 -16 6M14 -19Q9 -11 9 -1M30 -12L28 -9') +
  line('#fff198',1.6,'M-36 0Q-1 -6 39 -2') +
  dot(7,0,7.8,'#122a5c',stroke(gold,1.5)) + spark(7,0,6) +
  shape('#2b3b74','M-44 -2L-21 -3L-33 3L-47 3Z') +
  line('#fff0a7',1.5,'M-46 -2L-27 -3') +
  rect(37,-5,5,8,2,'#65354a') + dot(41,-2,1.6,ivory)

function routes() {
  const city =
    shape('#305396','M264 96L270 87L286 76L307 75L320 60L356 74V96Z') +
    at(294,71,.53,tower) + at(304,63,.69,tower) + at(333,58,.6,tower) +
    at(317,43,1.16,tower) + at(326,61,.84,tower) +
    shape('#e3b6a1','M299 81V68H304V71H309V68H316V71H322V68H327V71H333V68H338V84Z') +
    shape('#815679','M310 84V76Q315 69 320 76V84Z') +
    at(305,72,.47,tower) + at(327,72,.55,tower) +
    shape('#19336d','M264 96L282 91L304 79L317 82L338 72L360 77V99Z')
  return banner(
    rect(0,0,352,96,0,ink('azure')) +
    dot(283,38,54,'#ffe792','opacity=".12"') + dot(283,38,42,'#ffe893','opacity=".22"') +
    dot(283,38,33,'#ffe39b') + dot(283,38,30,ivory) +
    at(210,25,.56,cloud) + at(340,30,.7,cloud) + at(286,57,.54,cloud) +
    shape('#77a8d0','M0 70L165 48L209 60L231 51L268 76L295 63L336 35L354 45V96H0Z') +
    shape('#416fb1','M96 88L185 54L203 65L213 60L243 76L272 82L311 60L327 69L357 51V98H0Z') +
    shape('#235593','M111 91L206 65L240 79L263 83L277 81L308 70L348 67V103H0Z') +
    shape('#69bef0','M200 96L255 79H289L268 96Z') +
    line('#f5eab2',.7,'M251 83H283M259 86H274M237 91H266M232 94H260') +
    city +
    repeat(14,i=>at(122+i*8,51+(i*13%19)+i*1.75,1.5,pine)) +
    at(337,51,1.36,pine) + at(348,30,2,pine) + at(284,80,.55,pine) +
    line('#fff7c4',1.5,'M144 67Q195 101 225 52','stroke-dasharray="3 5"') +
    line('#15376a',1.4,'M278 62Q283 61 285 64Q286 60 289 59M289 55Q292 54 294 56Q295 53 298 52') +
    at(253,32,.94,airship,-11) +
    spark(198,38,4) + spark(230,13,3) + spark(302,26,2.5),
    'blueHaze')
}

const house =
  rect(-10,0,20,26,0,'#cf6a46') +
  rect(0,0,10,26,0,'#843849') +
  rect(-8,-10,3,10,0,'#702344') +
  shape('#73334a','M-14 1L-1 -13L14 1Z') +
  line('#ff9a50',1.5,'M-13 1L-1 -13') +
  rect(-6,4,4,7,2,'#ffd886') + rect(3,4,4,7,2,'#ffa356') +
  rect(-6,15,4,7,2,'#ffcd60')

const wing =
  shape('#ffcd74','M0 0L-7 -9L-32 -18Q-31 -11 -23 -6H-28Q-27 0 -18 3L-21 4Q-18 10 -4 11Z',stroke('#a43b41',1.5)) +
  shape(ivory,'M-2 1Q-29 -5 -31 -17L-10 -10ZM-24 -6L-6 2Q-23 2 -24 -6M-17 3L-4 5Q-10 9 -17 3')

function kitchen() {
  const delivery =
    at(-26,2,.99,wing,16) + group('scale(-1 1)',at(-26,3,.96,wing,20)) +
    at(-36,-36,.72,basket) +
    spark(-20,-27,5) + spark(29,-21,7,'#d6ffff') + spark(35,-10,3)
  return banner(
    rect(0,0,352,96,0,ink('peach')) +
    dot(260,49,57,'#ffca68','opacity=".15"') + dot(260,49,47,'#ffdd95','opacity=".25"') +
    dot(260,49,37,'#ffeaac') +
    at(304,21,.52,cloud) + at(214,38,.69,cloud) +
    shape('#be5160','M0 71L171 47L204 59L233 43L278 79L320 45L350 56V96H0Z') +
    at(207,46,.8,tower) + at(300,58,.6,tower) + at(327,44,1.08,tower) +
    repeat(14,i=>at(147+i*16,64+(i*7%17),.8,house)) +
    shape('#66253f','M136 94L218 72L281 82L355 64V97H136Z') +
    at(207,74,1.4,house) + at(228,86,.96,house) + at(287,86,1.12,house) +
    at(306,72,.88,house) + at(328,65,1.55,house) + at(350,59,1.14,house) +
    shape('#462338','M273 96Q326 82 357 86V96ZM85 96L186 67L216 84L238 96Z') +
    shape('#ffbd56','M101 88Q197 103 251 59Q212 108 101 88') +
    line('#fff5ba',1.3,'M144 91Q223 82 246 56') +
    repeat(18,i=>dot(180+i*4,91+(i*7%11)-i*1.65,.5+(i%5)/5,ivory)) +
    at(263,43,.98,delivery,-10) +
    spark(206,84,4) + spark(232,63,5) + spark(310,44,4) + spark(215,14,3),
    'redHaze')
}

const candle =
  ellipse(0,-20,16,23,ink('lantern')) +
  rect(-3,-15,6,16,1,'#f7924b') +
  rect(-3,-15,3,14,1,ivory) +
  shape('#ffc94b','M1 -26Q8 -15 0 -15Q-7 -16 1 -26Z') + ellipse(0,-18,1.6,3,ivory)
const bottle =
  shape(ink('water'),'M-2 -13V-9Q-9 0 0 0Q9 0 2 -9V-13Z') +
  rect(-3,-15,6,3,.8,'#ffa549') + line(ivory,1,'M-2 -5L-1 -7')

const wizardHat =
  shape('#231536','M-47 0Q-34 -8 -18 -12Q26 -14 48 -1Q49 8 2 10Q-39 9 -47 0Z') +
  shape(ink('velvet'),'M-48 0Q-34 -5 -25 -11Q-8 -56 10 -56Q20 -57 33 -43L12 -47Q17 -26 25 -11Q39 -8 48 -1Q21 9 -12 4Q-28 2 -48 0Z',stroke('#221431',2)) +
  shape('#846bd8','M-24 -11Q-6 -59 10 -55Q3 -55 -5 -41L-9 -30L-14 -27L-9 -26L-13 -15Z') +
  shape('#2c245f','M-5 -41L9 -46L5 -50L24 -46L12 -48L14 -40L0 -35L10 -35L-13 -25Z') +
  shape('#bf4b33','M-24 -16Q-8 -12 20 -21L26 -10Q-2 -1 -29 -7Z',stroke('#281333',2)) +
  shape(gold,'M-10 -16L6 -20L9 -8L-8 -4Z',stroke('#552435',1)) +
  shape('#62234b','M-6 -14L3 -16L5 -10L-5 -8Z') +
  line('#ffb358',1.4,'M-46 -1Q-33 -4 -26 -9L-17 -27L-11 -36M-5 -45Q4 -57 10 -55Q19 -55 32 -43') +
  line(gold,1,'M32 -43L34 -36') + spark(34,-36,5,gold) +
  spark(-3,-30,5,'#ffd973') + spark(7,-40,2.1,ivory) + dot(9,-26,1.4,ivory)

function counter() {
  const window =
    shape('#211633','M-32 72V32Q-31 9 0 -13Q31 9 32 32V72Z',stroke('#e47f43',2)) +
    shape(ink('plum'),'M-26 72V30Q-24 9 0 -6Q24 9 26 30V72Z') +
    shape('#ffefae','M12 15A9 9 0 1 0 22 27Q8 28 12 15Z') +
    spark(4,19,2.5) + spark(11,37,2) + spark(-7,12,1.5) +
    shape('#362650','M0 72V55H8L15 39L24 57L26 50L28 72Z') +
    line('#321e39',2,'M0 4V72M-28 33H27')
  return banner(
    rect(0,0,352,96,0,'#411c32') +
    repeat(9,i=>rect(131+i*26,0,24,96,0,'#602437')) +
    rect(78,0,157,72,0,'#261933') +
    rect(313,0,39,72,0,'#261933') +
    at(276,0,1,window) +
    repeat(4,i=>at(167+i*17,28,1.14,bottle)) +
    at(327,28,.92,bottle) + at(340,28,1.3,bottle) +
    rect(128,28,111,6,1,'#9d4335') + rect(312,28,40,6,1,'#9d4335') +
    line('#d57942',1.4,'M128 28H239M312 28H352') +
    repeat(5,i=>at(159+i*10,71,1,
      rect(-4,-30,9,30,1,['#8a3151','#84459a','#0e6b8f'][i%3]) +
      line('#f3ad55',1.3,'M-3 -27H4M-3 -24H4M-3 -4H4'),i*3-10)) +
    at(220,71,1.24,candle) + at(334,71,1.46,candle) + at(344,71,.96,candle) +
    rect(0,71,352,25,0,'#b85331') +
    line('#ffa854',1.6,'M151 72H352M151 91H352') +
    rect(0,92,352,4,0,'#682438') +
    ellipse(274,81,76,6,'#602235') +
    at(268,67,1.09,wizardHat,-7) +
    dot(311,58,34,ink('magic')) + at(287,36,.49,water) +
    ellipse(265,82,35,5,'#ff9e46') + ellipse(265,81,32,4,'#633146') +
    group('rotate(-8 266 68)',at(234,38,.61,bread)) +
    spark(295,48,5,'#bafcff') + spark(326,58,4) + spark(233,48,3) + spark(251,53,4,gold),
    'shopHaze')
}

// Native assets use straight alpha, with white RGB throughout the masks for tinting.
const assets = [
  ...Object.entries({soulber,doughdash,folder}).map(([key,body])=>({key,body,width:128,height:128})),
  ...Object.entries({routes:routes(), kitchen:kitchen(), counter:counter()}).map(([key,body])=>
    ({key,body,width:512,height:128,banner:true})),
  ...Object.entries({bread:group('rotate(-33 50 50)',bread),water,meal:basket}).map(([key,body])=>
    ({key,body,width:64,height:64})),
  ...Object.entries(controls).map(([key,d])=>({key,body:line('white',7.4,d),width:64,height:64,mask:true})),
]

// The tablet is 1046 by 408 in UI units. Recompose the vector layers at
// that aspect ratio. The left half is reserved for live type, not a logo.
function spread(key, scene, haze) {
  const cut = '<clipPath id="tablet"><rect width="246" height="96" rx="6"/></clipPath>'
  const veil = gradient('veil', [[0,haze],[.44,haze,.98],[.56,haze,.79],[.76,haze,0]], 'x2="1" y2="0"')
  const body = '<defs>'+cut+veil+'</defs><g clip-path="url(#tablet)">'+
    rect(0,0,246,96,0,haze)+group('translate(-72 0)',scene)+rect(0,0,246,96,0,ink('veil'))+
    group('translate(2 4)',repeat(28,i=>dot((i*43+7)%120,(i*37+8)%87,.2+(i%3)*.12,ivory)),'opacity=".17"')+'</g>'
  return {key,body,width:1024,height:512,tablet:true}
}
assets.push(spread('taxiSpread',routes(),'#0b1b4d'),spread('mealSpread',kitchen(),'#461331'))

async function render({body,width,height,banner,mask,tablet}) {
  const source = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${tablet ? '246 96' : banner ? '352 96' : '100 100'}"
    width="${width*4}" height="${height*4}" preserveAspectRatio="none"
    stroke-linecap="round" stroke-linejoin="round"><defs>${defs}</defs>${body}</svg>`
  const rgba = await sharp(Buffer.from(source)).resize(width,height,{kernel:'linear'}).ensureAlpha().raw().toBuffer()
  const tga = Buffer.alloc(18+rgba.length)
  tga[2] = 2
  tga.writeUInt16LE(width,12)
  tga.writeUInt16LE(height,14)
  tga[16] = 32
  tga[17] = 8
  let out = 18
  for (let y=height-1; y>=0; y--) {
    for (let x=0; x<width; x++) {
      const pixel = 4*(y*width+x)
      tga[out++] = mask ? 255 : rgba[pixel+2]
      tga[out++] = mask ? 255 : rgba[pixel+1]
      tga[out++] = mask ? 255 : rgba[pixel]
      tga[out++] = rgba[pixel+3]
    }
  }
  return tga
}

// Read the exported TGA files back for the proof. Use the in-game aspect ratio.
function readTexture(key) {
  const tga = fs.readFileSync(path.join(appDir,key+'.tga'))
  const width = tga.readUInt16LE(12), height = tga.readUInt16LE(14)
  const pixels = Buffer.alloc(width*height*4)
  for (let row=0; row<height; row++) {
    for (let col=0; col<width; col++) {
      const p=18+((height-1-row)*width+col)*4
      const dst=(row*width+col)*4
      pixels[dst]=tga[p+2]
      pixels[dst+1]=tga[p+1]
      pixels[dst+2]=tga[p]
      pixels[dst+3]=tga[p+3]
    }
  }
  return sharp(pixels,{raw:{width,height,channels:4}})
}

async function proof() {
  const layers = []
  async function place(key,left,top,width,height=width) {
    const input = await readTexture(key).resize(width,height,{fit:'fill'}).png().toBuffer()
    layers.push({input,left,top})
  }
  for (const [i,key] of ['routes','kitchen','counter'].entries()) await place(key,24,24+i*216,704,192)
  for (const [i,key] of ['soulber','doughdash','folder'].entries()) {
    await place(key,768+144*i,24,128)
    await place(key,804+144*i,173,56)
  }
  for (const [i,key] of ['bread','water','meal'].entries()) {
    await place(key,784+144*i,273,96)
    await place(key,816+144*i,380,32)
  }
  for (const [i,key] of Object.keys(controls).entries()) await place(key,780+84*i,473,48)
  for (const [i,key] of [...Object.keys(controls),'bread','water','meal'].entries())
    await place(key,783+52*i,576,24)
  return sharp({create:{width:1216,height:672,channels:4,background:'#101726'}})
    .composite(layers).png().toBuffer()
}

function emit(file,bytes) {
  if (!check) fs.writeFileSync(file,bytes)
  assert(fs.readFileSync(file).equals(bytes),`Art differs from source: ${file}`)
}

async function main() {
  if (tabletOnly) {
    for (const asset of assets.filter(a=>a.tablet)) emit(path.join(appDir,asset.key+'.tga'),await render(asset))
    return
  }
  if (!check) {
    fs.mkdirSync(appDir,{recursive:true})
    fs.mkdirSync(proofDir,{recursive:true})
  }
  for (const asset of assets) emit(path.join(appDir,asset.key+'.tga'),await render(asset))
  emit(path.join(proofDir,'art.png'),await proof())
  console.log(`Verified ${assets.length} iPeel Apps textures and design/apps/art.png`)
}

if (require.main === module) main().catch(error=>{ console.error(error); process.exitCode = 1 })
