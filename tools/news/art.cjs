'use strict'

// The Daily Crit. Original vector cuts for seven stories, launcher and masthead.
// Fixed art board, deterministic ink grain, no fonts or third-party imagery.
const fs = require('node:fs')
const path = require('node:path')
const sharp = require('sharp')
const root = path.resolve(__dirname, '../../iPeel/Media/News')
const ink = '#101a36', paper = '#fff5ce', scarlet = '#f33b36', gold = '#ffc747', sea = '#40dfd0'
const p = (color, d, extra = '') => '<path fill="'+color+'" d="'+d+'" '+extra+'/>'
const l = (color, width, d) => p('none',d,'stroke="'+color+'" stroke-width="'+width+'" stroke-linecap="round" stroke-linejoin="round"')
const e = (c,x,y,rx,ry=rx) => '<ellipse fill="'+c+'" cx="'+x+'" cy="'+y+'" rx="'+rx+'" ry="'+ry+'"/>'
const r = (c,x,y,w,h,a=0) => '<rect fill="'+c+'" x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+a+'"/>'
const g = (attr,s) => '<g '+attr+'>'+s+'</g>'
const at = (x,y,s,body,t=0) => g('transform="translate('+x+' '+y+') rotate('+t+') scale('+s+')"',body)
const series = (n,f) => Array.from({length:n},(_,i)=>f(i)).join('')
const grad = (a,b) => '<linearGradient id="sky" x2="0" y2="1"><stop stop-color="'+a+'"/><stop offset="1" stop-color="'+b+'"/></linearGradient>'
const sky = (a,b) => grad(a,b)+r('url(#sky)',0,0,512,256)
const star = (x,y,s,c=paper) => at(x,y,s,p(c,'M0 -1Q.09 -.09 .8 0Q.09 .09 0 1Q-.09 .09 -.8 0Q-.09 -.09 0 -1'))
const stars = n => series(n,i=>star((i*142+51)%503,(i*57+19)%128,i%6+1))
const spark = (color,x,y,s) => at(x,y,s,p(color,'M0 -48L7 -15L33 -34L20 -7L46 -4L20 6L35 28L10 18L5 48L-6 19L-34 35L-20 7L-47 1L-18 -7L-33 -32L-5 -18Z'))
const pine = (x,y,s,c) => at(x,y,s,p(c,'M0 -100L-15 -56L-7 -60L-28 -24L-14 -28L-41 6L-4 2V14H4V2L41 6L16 -27L27 -24L9 -59L15 -56Z'))
const range = (color,a) => p(color,'M0 150L68 86L100 100L146 69L202 116L278 59L345 123L407 92L462 112L512 57V256H0Z')+
    p(a,'M50 103L68 86L90 96L70 94L69 104L64 97ZM112 92L146 69L175 93L146 81L129 94L132 86ZM236 91L278 59L306 86L281 78L277 86L269 77ZM480 91L512 57V77L505 86V75Z')
const forest = (y,col,k) => series(19,i=>pine(i*29,y+(i*41)%18,.27*k+(i%4)*.084*k,col))
const burst = (x,y,c) => at(x,y,1,series(22,i=>at(0,0,1,p(c,'M0 -30L-17 -360H24Z'),i*360/22)))
const paperIcon = at(64,64,1,
    p(ink,'M-44 -32H28V-23H44V32Q44 44 32 44H-34Q-44 44 -44 34Z')+
    p(paper,'M-41 -39H28V26Q28 35 33 35Q39 35 39 26V-16H33V26H30V-24H46V30Q46 40 35 40H-31Q-41 40 -41 30Z')+
    p('#e0b87f','M-41 30Q-40 40 -31 40H35Q44 40 46 30Q43 34 33 34H-30Z')+
    r(ink,-33,-30,49,10,1)+r(ink,-33,-13,44,4)+r('#29456a',-33,-3,23,20)+r(ink,-33,22,47,5)+
    r(ink,-5,-3,20,5)+r(ink,-5,6,17,5)+star(-21,7,8,gold),-10)
const badge = grad('#ff7543','#c5113a')+r('url(#sky)',0,0,128,128,30)+
    p('#ff9963','M6 30Q7 5 31 4H95Q116 4 122 24Q112 9 98 9H35Q14 9 6 30')+
    paperIcon+spark(ink,91,35,.83)+spark(gold,91,35,.72)+star(91,35,17,ink)

// Hand-lettered, reusable monochrome imprint, tinted by the native theme.
const caps = {
  D:[35,'M0 0H18Q34 0 34 21T18 42H0V38L4 37V5L0 4ZM15 5V37H17Q23 37 23 21T17 5Z'],
  A:[35,'M0 42V38L4 37L14 0H23L32 37L35 38V42H16V38L20 37L19 31H10L9 37L13 38V42ZM11 26H18L15 11Z'],
  I:[19,'M0 0H19V4L15 5V37L19 38V42H0V38L4 37V5L0 4Z'],
  L:[30,'M0 0H20V4L15 5V37H21L26 26H30V42H0V38L4 37V5L0 4Z'],
  Y:[34,'M0 0H18V4L15 5L20 18L25 5L22 4V0H34V4L31 5L22 25V37L26 38V42H7V38L11 37V25L3 5L0 4Z'],
  C:[32,'M31 0V17H26L22 7Q12 -2 12 21Q12 43 22 35L26 25H31V41L27 40Q0 50 0 21Q0 -6 26 2Z'],
  R:[36,'M0 0H20Q33 0 33 11Q33 19 25 21Q32 22 32 32V37L36 38V42H23Q21 40 21 32Q21 23 17 23H15V37L18 38V42H0V38L4 37V5L0 4ZM15 5V18H17Q22 18 22 11T17 5Z'],
  T:[32,'M0 0H32V15H28L24 5H22V37L26 38V42H6V38L10 37V5H8L4 15H0Z'],
  H:[37,'M0 0H18V4L15 5V18H22V5L19 4V0H37V4L33 5V37L37 38V42H19V38L22 37V23H15V37L18 38V42H0V38L4 37V5L0 4Z'],
  E:[30,'M0 0H30V14H25L22 5H15V18H18L20 14H23V28H20L18 23H15V37H22L26 28H30V42H0V38L4 37V5L0 4Z']
}
function word(s) {
  let x=0
  return [...s].map(k=>{
    if (k===' ') { x+=11; return '' }
    const [width,d]=caps[k]
    const glyph=at(x,0,1,p('white',d,'fill-rule="evenodd"'))
    x+=width+1
    return glyph
  }).join('')
}
const masthead = at(4,8,.38,word('THE'))+r('white',4,29,38,4)+r('white',4,36,38,2)+at(49,3,1,word('DAILY CRIT'))

// A clear ring of firelight framed by two banks of cold pines.
const camp = sky('#0e2051','#6ee2d3')+e('#ffe99b',398,74,47)+stars(43)+
    range('#366194','#83d7dc')+forest(168,'#1f4063',1.25)+
    p('#172945','M0 116Q106 172 251 158T512 139V256H0Z')+
    pine(9,167,1.86,ink)+pine(492,164,1.54,ink)+pine(453,155,.86,ink)+
    e('#723349',251,205,218,37)+e('#db5136',248,204,165,23)+e('#ff9f34',247,204,101,16)+
    p('#9f3739','M49 183L152 71L196 184Z')+p('#ff9140','M152 71L211 175L125 185Z')+
    p('#ffe883','M152 71L159 86L131 185H124Z')+p(ink,'M155 100L187 180L143 183Z')+
    l(ink,5,'M123 186L159 57M141 57L215 181')+l('#ffcb65',2,'M152 71L44 182')+
    p(ink,'M365 119L413 124L399 171L422 194H406L392 178L375 195H361L383 169L349 157L345 151L366 151Z')+
    l('#dd6241',5,'M348 152L389 159L410 123')+
    p('#ec3828','M209 186Q176 168 206 119L212 142Q235 111 226 63L249 91Q276 58 251 16Q307 50 278 124Q299 122 302 80Q344 160 295 186Z')+
    p('#ff9633','M230 193Q189 167 217 140Q214 163 234 156Q222 129 260 78L267 104Q289 64 268 48Q301 83 276 141Q293 147 303 118Q312 177 274 193Z')+
    p('#ffef89','M244 193Q219 170 246 134L251 148L267 101Q262 147 280 153L289 141Q293 173 269 193Z')+
    p(paper,'M250 189Q237 168 262 147Q255 159 273 170L269 189Z')+
    series(15,i=>star(193+i*19%126,19+i*23%107,(i%5)+2,gold))+
    at(254,192,1,r(ink,-62,-12,124,24,9)+r('#9d3231',-51,-12,109,6,3)+e('#ee8041',55,0,10,12)+e(ink,54,0,5,7),-10)+
    at(256,195,1,r(ink,-61,-12,122,24,8)+r('#c1472d',-51,-11,103,6,3)+e('#ffad47',-54,0,11,12)+e('#81332d',-53,0,5,7),15)+
    p(ink,'M0 179L33 194L44 181L46 200L82 225L159 222L234 248L365 231L459 198L480 173L476 194L512 165V256H0Z')+
    l('#f37237',2,'M104 230L150 225L169 230M366 241L411 224M110 210L154 210')

// Lanterns, winter bunting and a fantastical port swept with snow.
const house = (x,y,s,c) => at(x,y,s,
    r(ink,-34,-46,68,49)+p(c,'M-38 -46L-5 -97L40 -46Z')+
    p(paper,'M-42 -43L-5 -100L41 -44L30 -46L-5 -86L-29 -46Z')+
    r(ink,12,-87,10,28)+r(gold,-19,-34,10,18)+r(gold,0,-34,10,18)+e(ink,-3,-64,8)+e(gold,-3,-64,4))
const port = sky('#40348e','#ff996f')+stars(49)+e('#ffe29b',238,119,77)+
    range('#b25d8e','#f6aec7')+forest(149,'#363d75',.95)+
    house(114,164,1.15,scarlet)+house(179,165,.76,'#27a1ae')+house(77,169,.84,'#3356af')+
    house(427,166,1.28,'#dd432d')+house(374,168,.82,'#278ca9')+r('#227aab',0,165,512,91)+
    series(37,i=>r(i%3===0?'#ffba70':'#44dbe0',90+i*81%299,169+i*11%79,8+i%21,2,1))+
    at(270,185,1,
       l(ink,5,'M-66 -4L0 -114L62 -4M0 -132V8')+
       p(scarlet,'M0 -133Q32 -142 56 -117L27 -119L0 -109Z')+
       p(ink,'M-98 -28Q-75 -1 88 -18L110 -37L80 12L-62 16Z')+
       p('#ac3455','M-79 -16Q0 1 92 -11L83 0Q13 9 -66 -5Z')+
       p(paper,'M-6 -112Q-35 -79 -65 -31L-8 -24ZM5 -107Q55 -90 56 -35L6 -24Z')+
       p('#f34035','M5 -107Q23 -99 41 -71L36 -48L23 -55L6 -24Z')+star(20,-74,10))+
    series(45,i=>e(paper,(i*73)%512,(i*39)%165,(i%4)*.55+1))+
    l(ink,4,'M0 2Q265 77 512 4')+
    series(13,i=>at(15+i*40,7+36*Math.sin(Math.PI*(i+.4)/12.8),1,r(ink,-3,0,6,8)+e([scarlet,gold,sea][i%3],0,11,6)+e(paper,-2,9,2)))+
    p(ink,'M0 175L162 207L190 256H0ZM512 171L372 216L346 256H512Z')+
    p(paper,'M0 172L88 184L156 206L102 201ZM512 166L407 194L370 216L446 197Z')+
    series(2,i=>at(i?455:41,i?213:198,1,r(ink,-14,-117,28,157)+r(paper,-16,-122,32,10,4)+r('#914260',-10,-99,6,133)+
       r(ink,-24,-166,48,40,8)+r(gold,-15,-157,30,25)+p(ink,'M-31 -165L0 -182L31 -165Z')+star(0,-144,16)))
const gate = sky('#151b47','#137684')+e('#16bbbb',256,114,132)+e('#5bffdb',256,125,118)+
    p(ink,'M0 0H512V256H365V132A109 109 0 0 0 147 132V256H0Z')+
    series(11,i=>at(256,132,1,p('#363e74','M-13 -108L-17 -142H17L13 -108Z')+
    p('#7abeda','M-13 -108L-14 -116H14L13 -108Z'),(i-5)*16.35))+
    series(2,i=>at(i?385:127,135,1,r('#363e74',-20,-6,40,116)+r('#656097',-24,-7,48,11)+
    r('#73839d',i?-20:15,-6,5,104)+p('#558bc7','M0 14L9 40L0 67L-9 40Z')+star(0,40,14,sea)))+
    series(6,i=>r(i%2?'#3e4b80':'#506fa1',146-11*i,189+12*i,220+22*i,10))+
    pine(50,234,2, '#080e24')+pine(490,259,2.5,'#080e24')+
    p('#3099bc','M198 208Q216 193 213 151L188 157L212 111L217 81L236 51L261 35L268 55L295 71L305 122L329 158L300 146Q288 185 315 201L279 195L303 218L251 199L239 222L229 193Z')+
    p('#d9fff1','M210 195L224 136L193 155L221 110Q225 73 259 42L288 75L301 116L320 150L286 132L298 192L266 165L264 205L242 175L235 202L227 166Z')+
    p('#1b3261','M227 100L252 65L280 91L271 115L252 125L232 115Z')+
    l(sea,5,'M236 96L246 101M260 101L270 96')+
    p('#44cfcf','M218 118L252 126L288 114L276 135L263 161L241 145Z')+
    star(253,133,17,paper)+l(ink,5,'M312 196L335 69')+p('#264c82','M334 93L315 61L339 37L353 64Z')+
    star(335,64,18,sea)+stars(18)+l(sea,3,'M174 223Q252 196 325 217Q360 224 321 233M302 237Q212 247 188 231')

// Satire spreads. A sheep in charge, a trophy angler, a very needy chest.
const sheep = sky('#e1a038','#ffeb87')+burst(258,149,'#ffcc49')+
    range('#ce6a40','#ffca6d')+forest(185,'#7f4354',1.5)+
    p('#267571','M0 167L139 179L314 218L512 161V256H0Z')+
    p('#162640','M0 197L204 222L512 192V256H0Z')+
    at(273,153,1,
       e(ink,-26,79,136,13)+r(ink,-100,17,19,61,6)+r(ink,-47,30,19,51,6)+r(ink,8,8,19,71,6)+r(ink,53,8,19,66,6)+
       e('#d88454',-33,5,113,59)+
       series(11,i=>e('#ffd395',-32+87*Math.cos(i*.571),-4+40*Math.sin(i*.571),32))+
       e(paper,-31,-11,103,49)+
       series(7,i=>e(paper,-32+86*Math.cos(-i*.52),-11+34*Math.sin(-i*.52),32))+
       p(scarlet,'M5 0L16 46L74 22L81 -5Z')+e(ink,37,38,17)+e(gold,37,38,13)+star(37,38,12,ink)+
       at(65,-19,1,e(ink,0,0,52,54)+e(ink,-52,-27,30,16)+e(ink,49,-25,28,15)+
          e('#ba5355',-60,-26,12,7)+e('#ba5355',60,-26,10,6)+
          e(paper,-28,-51,22)+e(paper,1,-57,28)+e(paper,29,-48,22)+
          e('white',-21,-8,17,21)+e('white',19,-8,17,21)+
          e(ink,-16,-9,8,13)+e(ink,24,-9,8,13)+e(paper,-13,-14,3)+e(paper,27,-14,3)+
          e('#ed8974',1,20,27,16)+e(ink,-8,19,3,5)+e(ink,10,19,3,5)+
          l('#84c96c',4,'M3 39Q25 45 43 31L63 25M37 35L67 42M39 34L64 15'),-9))+
    at(215,55,.83,e(ink,0,0,45)+e('#1da775',0,0,39)+l('white',12,'M-21 0L-4 15L24 -15'),-10)+
    series(20,i=>at(i*29,253-i%5*5,1,p(i%2?'#288779':'#8cb745','M0 7L-16 -27L3 -11L12 -36L13 -14L29 -19L15 7Z')))+
    star(89,118,22)+star(425,53,19)+star(152,39,12)
const fish = sky('#31cec5','#1c3971')+burst(227,134,'#36b9b7')+
    series(39,i=>e('#70e6cf',(i*97)%512,(i*43)%247,1+i%7))+
    at(217,133,1,
       p(ink,'M-117 -6L-172 -60L-177 50L-110 10L-26 50L-66 88L40 65L143 27L155 -6L60 -73L-2 -107L-73 -87L-45 -46Z')+
       p('#f3403b','M-112 -9L-164 -46L-167 35L-104 7L-26 36L-51 78L32 58L109 20L137 -5L38 -62L-4 -99L-62 -85L-32 -48Z')+
       e(ink,5,-2,126,70)+e(gold,5,-4,118,63)+e('#ff8436',-6,-13,107,51)+
       p(paper,'M-82 21Q-8 75 97 27L86 41Q-12 93 -82 21')+
       series(3,j=>series(4,i=>at(-86+i*20+j*8,-28+j*18,1,l('#c94437',4,'M7 0Q0 8 7 13'))))+
       p(ink,'M16 -2L-51 21L-15 30L38 14Z')+p(scarlet,'M3 6L-34 19L-14 23L25 14Z')+
       e(ink,62,-23,40)+e(paper,62,-23,33)+e(ink,70,-23,22)+e('white',78,-33,8)+
       l(ink,6,'M63 25Q95 36 122 6M56 17Q51 22 54 27')+
       l(ink,7,'M109 38Q162 14 201 -87')+l(paper,2,'M201 -87L210 -3'),-4)+
    at(429,126,1,e(ink,0,6,52,15)+e('#8a42d8',0,3,46,11)+p(ink,'M-34 5L-16 -35L18 -38L35 6Z')+
       p('#b67aff','M-28 0L-13 -29L13 -33L26 -2Z')+r(gold,-29,-7,57,8)+star(10,-5,12),9)+
    star(375,89,12)+star(467,80,17)+star(361,158,9)+
    series(12,i=>at(i*53,265,1,p(ink,'M0 0Q28 -55 -15 -75Q40 -61 25 0Q32 -32 53 -38L30 0Z')))
const chest = sky('#362151','#dd3957')+burst(256,91,'#a5365f')+
    spark('#ff8737',256,123,3.45)+spark(gold,256,124,2.34)+
    at(244,119,1,r(ink,-117,-85,234,81,25)+r(gold,-110,-79,220,66,20)+r('#ad3024',-98,-68,196,45,15)+
       l('#631d30',5,'M-96 -46H96')+r(ink,-114,-24,228,55,5)+
       series(8,i=>at(-99+i*28,-24,1,p(paper,'M0 0L12 27L25 0Z')))+
       r(ink,-116,19,232,90,9)+r(gold,-109,24,218,78,4)+r('#ae392a',-101,36,202,59)+
       l('#761b30',5,'M-101 65H101')+
       series(2,i=>at(i?80:-80,0,1,r(ink,-13,-84,26,65,4)+r(gold,-9,-82,18,59)+r(ink,-13,24,26,80)+
          r(gold,-9,27,18,74)+e(ink,0,39,4)+e(ink,0,87,4)))+
       r(ink,-28,21,56,54,7)+r(gold,-22,26,44,44,7)+e(ink,0,43,10)+r(ink,-5,48,10,16)+
       at(65,-9,1,r('#6845ae',-44,0,84,11,4)+p('#9056d2','M32 -37L36 -13L61 0L56 10L29 8L13 -37Z')+r(gold,9,-42,27,8),-23),-7)+
    at(384,170,1,r(ink,-48,-48,96,96,12)+r(paper,-42,-42,84,84,8)+
       series(5,i=>e(scarlet,[-24,24,0,-24,24][i],[-24,-24,0,24,24][i],8)),15)+
    stars(17)+star(84,171,22)+star(341,58,17)+star(171,103,17)
const press = sky('#217da2','#153254')+burst(256,128,'#377f9c')+
    at(256,128,1.9,at(-64,-64,1,paperIcon))+spark(scarlet,321,73,1.37)+spark(gold,321,73,1.06)+
    star(321,73,23,ink)+stars(18)

async function exportTga(name,art,w=512,h=256,view=[w,h]) {
  const svg='<svg xmlns="http://www.w3.org/2000/svg" width="'+w*3+'" height="'+h*3+'" preserveAspectRatio="none" viewBox="0 0 '+view.join(' ')+'">'+art+'</svg>'
  const data=await sharp(Buffer.from(svg)).resize(w,h).ensureAlpha().raw().toBuffer()
  const hdr=Buffer.alloc(18)
  hdr[2]=2
  hdr.writeUInt16LE(w,12)
  hdr.writeUInt16LE(h,14)
  hdr[16]=32
  hdr[17]=8
  const pixels=Buffer.alloc(w*h*4)
  let seed=1367
  for (let y=0;y<h;y++) for (let x=0;x<w;x++) {
    const src=(y*w+x)*4, dst=((h-1-y)*w+x)*4
    seed=(seed*16807)%2147483647
    const grain=h===256 && w===512 ? Math.round(seed/2147483647*15-7)-(x%5===y%5 && !(x%2)?14:0) : 0
    for(let c=0;c<3;c++) pixels[dst+c]=Math.max(0,Math.min(255,data[src+2-c]+grain))
    pixels[dst+3]=data[src+3]
  }
  const target=path.join(root,name+'.tga'), bytes=Buffer.concat([hdr,pixels])
  if(process.argv[2]==='--check') {
    if(!fs.readFileSync(target).equals(bytes)) throw Error(name+' art changed')
  } else fs.writeFileSync(target,bytes)
}

async function build(){
  if(process.argv.length>2 && (process.argv.length!==3 || process.argv[2]!=='--check')) throw Error('Use --check or no arguments')
  if (!process.argv[2]) fs.mkdirSync(root,{recursive:true})
  await exportTga('Paper',r('white',0,0,128,256,6),128,256)
  await exportTga('Icon',badge,128,128)
  await exportTga('Mast',masthead,512,128,[336,48])
  for(const [name,art] of Object.entries({forge:camp,harbor:port,gate,sheep,fish,chest,press})) await exportTga(name,art)
}
build().catch(error=>{ console.error(error.message); process.exitCode=1 })
