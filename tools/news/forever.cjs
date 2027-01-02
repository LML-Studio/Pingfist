'use strict'

// Convert the original two-column illustration sheet to WoW's BGRA textures.
// The last two rows have different heights. Exclude the printed seams.
const fs = require('node:fs')
const path = require('node:path')
const sharp = require('sharp')
const names = ['chili','haste','daggers','bounty','moose','venom','orb','comet','lock','tier']
const cuts = [0, 280, 560, 841, 1097, 1402]
const root = path.resolve(__dirname, '../../iPeel/Media/News')
const sheet = path.join(__dirname,'forever.png')

async function build() {
  const check = process.argv[2] === '--check'
  if (process.argv.length !== (check ? 3 : 2)) throw Error('Use --check or no arguments')
  const {width,height} = await sharp(sheet).metadata()
  if (width !== 1122 || height !== 1402) throw Error('Check the illustration grid')
  const w=512, h=256
  for (const [i,name] of names.entries()) {
    const row = Math.floor(i/2)
    const rgb = await sharp(sheet).extract({
      left:561*(i%2)+3, top:cuts[row]+3, width:555, height:cuts[row+1]-cuts[row]-6
    }).resize(w,h,{fit:'cover'}).removeAlpha().raw().toBuffer()
    const bytes = Buffer.alloc(18+w*h*4)
    bytes[2]=2
    bytes.writeUInt16LE(w,12)
    bytes.writeUInt16LE(h,14)
    bytes[16]=32
    bytes[17]=8
    for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
      const dst=18+((h-y-1)*w+x)*4, src=(y*w+x)*3
      bytes[dst]=rgb[src+2]
      bytes[dst+1]=rgb[src+1]
      bytes[dst+2]=rgb[src]
      bytes[dst+3]=255
    }
    const target=path.join(root,name+'.tga')
    if(!check) fs.writeFileSync(target,bytes)
    if(!fs.readFileSync(target).equals(bytes)) throw Error(name+' art changed')
  }
  console.log('Verified', names.length, 'Forever story textures')
}
build().catch(error=>{ console.error(error.message); process.exitCode=1 })
