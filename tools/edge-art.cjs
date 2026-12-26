'use strict';
// Author the header hardware and mirrored edge grips in a single 4x4 atlas.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {chromium} = require('playwright-core');
const media = path.resolve(__dirname, '../Pingfist/Media');


function draw() {
  const el=document.createElement('canvas');
  el.width=el.height=512;
  const c=el.getContext('2d'), ink='#170728', gold='#ffe037', pink='#f33c99', ice='#56edff';
  const path=(p,fill,stroke,w=2)=>{
    const l=new Path2D(p);
    if(fill){c.fillStyle=fill;c.fill(l)}
    if(stroke){c.strokeStyle=stroke;c.lineWidth=w;c.stroke(l)}
  };
  const dot=(x,y,r,color)=>{c.beginPath();c.arc(x,y,r,0,2*Math.PI);c.fillStyle=color;c.fill()};
  function tile(i,w,h,draw) {
    c.save();
    c.translate((i%4)*128,Math.floor(i/4)*128);
    c.scale(128/w,128/h);
    c.beginPath();c.rect(0,0,w,h);c.clip();c.lineJoin='round';c.lineCap='round';
    draw();
    c.restore();
  }
  for(let i=0;i<2;i++) tile(i,36,36,()=>{
    const key=i?'#72ffd6':gold;
    const shackle=i?'M12 18V11C12 1 27 1 27 10':'M10 18V12C10 1 26 1 26 12V18';
    path(shackle,null,ink,8);
    path(shackle,null,'#fff6d0',4);
    path('M6 15L30 13L29 31L5 33Z',key,ink,3);
    path('M8 17L27 15L8 20Z','#fffec2');
    path('M7 28L28 26L28 30L7 31Z',i?'#29d6cf':'#ff9b32');
    dot(18,21,3,ink);path('M16 21H20L21 28H15Z',ink);
  });
  tile(2,36,36,()=>{
    c.translate(18,18);c.rotate(-.14);
    const points=[];
    for(let i=0;i<8;i++)for(const [angle,r] of [[-.45,11.6],[-.24,11.6],[-.18,15.5],[.18,15.5],[.24,11.6]]) {
      const a=(i+angle)*Math.PI/4;
      points.push(r*Math.cos(a)+','+r*Math.sin(a));
    }
    const gear='M'+points.join(' L')+'Z';
    path(gear,ice,ink,3);
    c.save();c.clip(new Path2D(gear));path('M-18 -16H18V-4L-18 7Z','#eeffff');c.restore();
    dot(0,0,7,ink);dot(0,0,3.7,'#854bd4');
  });
  tile(3,36,36,()=>{
    path('M4 13L13 4L32 5L33 24L24 32L4 30Z','#ff415d',ink,3);
    path('M6 15L14 6L29 7L6 21Z','#ff8193');
    for(const [w,col] of [[6,ink],[3.2,'#fff9ec']])path('M11 12L25 24M25 11L11 25',null,col,w);
  });
  for(let i=0;i<2;i++){
    tile(4+i,28,74,()=>{
      if(i){c.translate(28,0);c.scale(-1,1)}
      path('M2 2Q27 11 26 37Q26 61 2 72L2 2Z',ink,gold,2);
      path('M4 8Q23 16 23 36Q23 54 4 66Z','#613297');
      path('M4 12L15 23L4 26ZM4 62L15 50L4 53Z',pink);
      for(const [w,col] of [[9,ink],[5,gold]])path('M16 28L8 37L16 45',null,col,w);
      path('M15 27L8 35',null,'#fffbc4',1.5);
    });
    tile(6+i,44,92,()=>{
      if(i){c.translate(44,0);c.scale(-1,1)}
      path('M-1 2L26 2L41 17V70L23 90H-1Z',ink,gold,2);
      path('M1 6H24L38 19V66L22 84H1Z','#542579');
      path('M1 6H24L38 19L38 26L1 49Z',pink);
      path('M2 43L37 34V54L2 62Z',ink);
      for(let j=0;j<3;j++)for(let k=0;k<2;k++)dot(6+k*5,66+j*5,1.35,ice);
      for(const [w,col] of [[9,ink],[5,gold]])path('M20 62L29 69L20 77',null,col,w);
    });
  }
  const pixels=c.getImageData(0,0,512,512).data;
  let data='';
  for(let j=0;j<pixels.length;j+=8192)data+=String.fromCharCode(...pixels.subarray(j,j+8192));
  return {width:512,height:512,pixels:btoa(data)};
}
function encode({width, height, pixels}) {
  const rgba = Buffer.from(pixels, 'base64');
  assert.equal(rgba.length, width * height * 4);
  const tga = Buffer.alloc(18 + rgba.length);
  tga[2] = 2;
  tga.writeUInt16LE(width, 12);
  tga.writeUInt16LE(height, 14);
  tga[16] = 32;
  tga[17] = 8;
  let j = 18;
  for (let y = height-1; y >= 0; --y) {
    for (let i = y*width*4; i < (y+1)*width*4; i += 4) {
      tga[j++] = rgba[i+2];
      tga[j++] = rgba[i+1];
      tga[j++] = rgba[i];
      tga[j++] = rgba[i+3];
    }
  }
  return tga;
}


async function main() {
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try {
    const page=await browser.newPage();
    const tga=encode(await page.evaluate(draw));
    const file=path.join(media,'Edge.tga');
    if(!process.argv.includes('--check'))fs.writeFileSync(file,tga);
    assert.ok(fs.readFileSync(file).equals(tga));
  } finally {await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
