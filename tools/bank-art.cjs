'use strict'
// ClamCents original vector sources. Run with Sharp 0.35.5 on NODE_PATH.
// node tools/bank-art.cjs [--check]
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const sharp = require('sharp')
const out = path.resolve(__dirname, '../iPeel/Media/Bank')
const check = process.argv[2] === '--check'
assert.equal(process.argv.length, check ? 3 : 2)
const gradient = (name, colors, axis='x2="0" y2="1"') =>
  '<linearGradient id="'+name+'" '+axis+'>'+colors.map((c,i)=>
    '<stop offset="'+i/(colors.length-1)+'" stop-color="#'+c+'"/>').join('')+'</linearGradient>'
const defs = [
  gradient('ocean',['082d42','005757','047665','15a78b'],'x2="1" y2=".22"'),
  gradient('tile',['0cc19e','007969','003144']),
  gradient('shell',['fff6c9','ffb66e','ff706c','c53865']),
  gradient('lip',['ff9891','ee4d68','aa244f']),
  gradient('rim',['fff7ba','ffa627','ca621b']),
  gradient('coin',['ffffa8','fdb52c','ffe155'],'x2=".3" y2="1"'),
  gradient('eye',['fffde8','fff9f1','a6e2d4']),
  gradient('sand',['fff2ab','f4983c','ed6571'])
].join('')
const at = (x,y,s,content,a=0) => '<g transform="translate('+x+' '+y+') rotate('+a+') scale('+s+')">'+content+'</g>'
const disk = (x,y,r,fill,stroke='none',width=1) => '<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+width+'"/>'
const ink = '#072c3f'
const cream = '#fff8da'
const mint = '#adffdf'
const p = (d,fill,edge='none',weight=1) => '<path d="'+d+'" fill="'+fill+'" stroke="'+edge+'" stroke-width="'+weight+'"/>'
const line = (d,color,w=2) => p(d,'none',color,w)
const star = (x,y,s) => at(x,y,s,p('M0 -9 Q1 -1 7 0 Q1 1 0 9 Q-1 1 -7 0 Q-1 -1 0 -9',cream))
const bubble = (x,y,s) => at(x,y,s,disk(0,0,6,'#138e87',mint,1)+disk(-2,-2,1.5,cream))
const ducat = disk(0,1,16,'url(#rim)',ink,2.4)+disk(0,-1,15,'url(#coin)','#ffef94',1.6)+
  disk(0,-1,11.3,'none','#ce7220',1.6)+p('M0 -9L6 -1L0 7L-6 -1Z','#cb6423')+p('M0 -9L6 -1L0 -2Z',cream)+
  line('M-12 -7Q-9 -14 -2 -14',cream,2.3)+star(10,-10,.65)
const eye = (x,y,side,sad) => at(x,y,1,
  disk(0,1,11,'url(#eye)',ink,2.3)+disk(-1.2,2,6.5,ink)+disk(-3.5,-.5,2.3,'white')+
  disk(1.2,5,1,'#79ead4')+(sad ? line('M-9 -9Q0 -6 8 -12',ink,3) : ''),side*8)
function clam(sad) {
  return [
    p('M-38 9 Q-58 -13 -39 -22 Q-39 -36 -24 -35 Q-17 -45 -5 -40 Q5 -48 16 -39 Q30 -42 34 -29 Q51 -27 46 -11 Q54 1 36 13 Q0 38 -38 9Z','url(#shell)',ink,3.4),
    p('M-42 -10Q-46 -18 -35 -20Q-34 -31 -22 -30Q-16 -40 -4 -35Q5 -42 15 -34Q28 -37 31 -25Q42 -25 42 -15Q38 -22 29 -21Q26 -31 15 -30Q6 -36 -3 -31Q-13 -35 -20 -26Q-30 -27 -32 -16Q-40 -16 -42 -10','#fff5cb'),
    p('M-37 -21Q-29 -17 -21 3L-26 1Q-31 -8 -37 -21M-24 -34Q-14 -25 -10 -1L-14 -3Z M-5 -40Q1 -32 1 -7L-2 -10Z M17 -38Q17 -27 9 -9L7 -8Z M34 -29Q33 -19 20 -2L17 -3Z M46 -10Q44 -2 32 4L27 3Z','#ef6167'),
    p('M-40 4Q-1 -12 40 2Q45 19 10 30Q-32 30 -40 4','#801e49',ink,2.8),
    p('M-29 13Q-3 -3 32 14L22 25H-19Z','#ed526c'),
    eye(-20,-11,-1,sad)+eye(6,-13,1,sad),
    p('M-38 -2Q-32 4 -26 -1Q-10 6 2 -1Q16 4 26 -3Q35 -4 43 -9Q44 5 23 6Q12 11 1 6Q-13 12 -24 6Q-40 10 -43 -3Z','#ff976c',ink,2.1),
    line('M-36 1L-31 2M27 0L33 -2','#ffe2bb',2.7),
    p('M-44 10Q1 25 43 9Q40 25 23 30Q20 39 7 37Q-3 43 -15 35Q-27 35 -31 28Q-40 25 -44 10','url(#lip)',ink,3.2),
    line('M-39 14Q-4 28 39 13','#ffc194',3.5),
    p('M-30 21L-18 32L-23 23M-13 25L-3 36L-6 25M10 25L11 35L17 24M26 20L24 28L34 17','#ff9486'),
    at(-4,11,.86,ducat,-13),
    line('M-28 13Q-18 14 -14 21M24 14Q12 14 8 21',ink,7),
    line('M-28 13Q-18 14 -14 21M24 14Q12 14 8 21','#ff997d',4),
    star(34,-21,.83),star(-34,-15,.49),
    sad ? p('M-30 -10Q-40 4 -30 4Q-22 3 -30 -10','#8cf7ff',ink,1.2) : ''
  ].join('')
}
const tile = '<rect x="1" y="1" width="126" height="126" rx="30" fill="url(#tile)" stroke="#74c6ad" stroke-width="2"/>'+
  p('M8 29Q14 7 36 7H93Q114 8 120 28Q91 4 8 29','#62f4c6')+
  at(65,67,1.12,clam(false),-9)+star(18,32,1)+star(112,90,.8)+bubble(102,22,.7)
const kelp = p('M0 0Q-37 -10 -34 -35Q-16 -28 -11 -15Q-20 -44 -10 -53Q1 -45 -4 -20Q12 -36 14 -31Q10 -11 0 0','#02464c')
const scene = '<clipPath id="reef"><rect width="360" height="148" rx="21"/></clipPath><g clip-path="url(#reef)">'+
  '<rect width="360" height="148" fill="url(#ocean)"/>'+
  p('M247 0H274L207 139H206Z M293 0H360L241 148H222Z M354 22L355 48L277 141Z','#5cd9aa','none').replace('<path','<path opacity=".19"')+
  p('M0 119Q69 107 150 126T360 72V148H0Z','#0d7571')+
  p('M0 131Q65 115 142 134T360 105V148H0Z','#095363')+
  p('M0 140Q64 128 119 139T360 122V148H0Z','#063c51')+
  at(354,132,.9,kelp,18)+at(246,131,.68,kelp,-26)+
  bubble(231,38,.72)+bubble(242,22,.44)+bubble(335,21,.6)+bubble(345,35,.32)+star(227,95,.8)+
  at(333,112,.79,ducat,22)+at(242,122,.69,ducat,-23)+star(329,123,.6)
const symbols = {
  Wallet:'M5 9L23 4V9M6 9H27V26H6Q4 26 4 24V11Q4 9 6 9M27 15H20Q16 18 20 21H27',
  Activity:'M3 17H9L13 6L18 26L22 14H29',
  Crew:'M11 18A6 6 0 1 0 10.9 18M2 27Q3 19 11 19T20 27M21 8Q30 13 21 18M22 20Q28 20 30 26',
  Sale:'M7 10L15 2L24 11L16 19ZM20 15L29 24M4 23H16M2 27H18',
  Mail:'M3 7H29V25H3ZM4 8L16 18L28 8',
  Trade:'M4 10H27L21 4M28 22H5L11 28',
  Mob:'M8 21C-1 18 2 4 16 4S33 18 24 21V27H8ZM13 24V27M19 24V27M10 14L12 16M22 14L20 16',
  Loot:'M3 14V10Q3 5 9 5H23Q29 5 29 10V14ZM4 14V26H28V14M13 14V19H19V14',
  Quest:'M10 5Q16 2 22 5L19 19H13ZM14 25A2 2 0 1 0 18 25A2 2 0 1 0 14 25',
  Vendor:'M5 12L7 27H25L27 12ZM10 12Q10 2 16 3Q22 3 22 12M13 18H19',
  In:'M24 8L8 24V11M8 24H21',
  Out:'M8 24L24 8V21M24 8H11',
  Coin:'M16 3A13 13 0 1 0 16.01 3M16 9L21 16L16 23L11 16Z',
  Next:'M12 6L22 16L12 26'
}
const jobs = [['Icon',128,128,128,128,tile]]
for(const [name,sad] of [['Reef',false],['Sigh',true]]){
  jobs.push([name,512,256,360,148,scene+at(287,75,1.15,clam(sad),sad?7:-9)+star(344,54,.87)+'</g>'])
}
for(const [name,d] of Object.entries(symbols)) jobs.push([name,64,64,32,32,line(d,'#fff',2.5)])
jobs.push(['Dot',32,32,32,32,disk(16,16,16,'white')])
async function exportArt([name,w,h,vw,vh,body]) {
  const svg='<svg xmlns="http://www.w3.org/2000/svg" width="'+(w*3)+'" height="'+(h*3)+'" viewBox="0 0 '+vw+' '+vh+'" preserveAspectRatio="none" stroke-linecap="round" stroke-linejoin="round"><defs>'+defs+'</defs>'+body+'</svg>'
  const data=await sharp(Buffer.from(svg)).resize(w,h,{fit:'fill'}).ensureAlpha().raw().toBuffer()
  const tga=Buffer.alloc(18+data.length)
  tga[2]=2
  tga.writeUInt16LE(w,12)
  tga.writeUInt16LE(h,14)
  tga[16]=32
  tga[17]=8
  for(let y=0;y<h;y++) for(let x=0;x<w;x++){
    const off=(y*w+x)*4
    const dest=18+((h-y-1)*w+x)*4
    for(const [i,channel] of [2,1,0,3].entries()) tga[dest+i]=data[off+channel]
  }
  const file=path.join(out,name+'.tga')
  if(check) assert(fs.readFileSync(file).equals(tga),name+' differs')
  else fs.writeFileSync(file,tga)
}
;(async()=>{
  for(const job of jobs) await exportArt(job)
  console.log(jobs.length+' ClamCents textures '+(check?'verified':'written'))
})().catch(e=>{console.error(e);process.exitCode=1})
