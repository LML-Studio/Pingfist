// Original in-house Match ornaments. Run from the project root with Edge and playwright-core.
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright-core');

function paint([name, width, height]) {
  const canvas=document.createElement('canvas');
  canvas.width=width; canvas.height=height;
  const c=canvas.getContext('2d');
  c.lineCap=c.lineJoin='round';
  const path=(d,fill,stroke,l=1)=>{
    const p=new Path2D(d);
    if(fill) { c.fillStyle=fill; c.fill(p); }
    if(stroke) { c.strokeStyle=stroke; c.lineWidth=l; c.stroke(p); }
  };
  const box=(x,y,w,h,r,fill,stroke,l=1)=>{
    c.beginPath(); c.roundRect(x,y,w,h,r);
    if(fill) { c.fillStyle=fill; c.fill(); }
    if(stroke) { c.strokeStyle=stroke; c.lineWidth=l; c.stroke(); }
  };
  const gradient=(h,stops)=>{
    const g=c.createLinearGradient(0,0,0,h);
    for(const [s,color] of stops)g.addColorStop(s,color);
    return g;
  };
  const glow=(x,y,r,v)=>{
    let g=c.createRadialGradient(x,y,0,x,y,r);
    g.addColorStop(0,v);g.addColorStop(1,v.slice(0,7)+'00');
    box(x-r,y-r,r*2,r*2,0,g);
  };
  const sparkle=(x,y,r,fill)=>{
    c.save(); c.translate(x,y); c.scale(r/9,r/8);
    path('M0 -13Q0 -1 9 0Q0 1 0 13Q0 1 -9 0Q0 -1 0 -13',fill);c.restore();
  };
  if(name==='Bloom'){
    c.scale(width/376,height/638);
    box(0,0,376,638,14,gradient(638,[[0,'#321226'],[.27,'#711944'],[.58,'#371831'],[1,'#211326']]));
    c.clip();
    glow(219,180,195,'#ff39698a'); glow(30,33,200,'#cc49fe45'); glow(368,515,220,'#ff366832');
    for(let i=0;i<5;i++){
      c.beginPath();c.ellipse(188,183,156+i*39,61+i*22,-.36,0,Math.PI*2);
      c.strokeStyle='rgba(255,202,214,'+(.25-.04*i)+')'; c.lineWidth=.9; c.stroke();
    }
    for(const [x,y,r] of [[15,155,4],[305,83,4],[44,226,8],[114,113,6],[365,153,5],[331,241,8],[357,276,4],[16,293,4],[9,466,4],[365,535,4]])sparkle(x,y,r,'#ffd798');
    for(let i=0;i<123;i++)box((i*113)%376,61+((i*27)%235),1.7,1.7,.8,'#ffd3ad65');
  }
  if(name==='Veil'){
    c.scale(width/342,height/388);
    // A single scrim spans the story image and the three text lines under it.
    box(0,0,342,388,16,gradient(388,[[0,'#291325b5'],[.16,'#200c1800'],[.42,'#29142500'],
      [.57,'#2b14289e'],[.652,'#301329'],[1,'#200f22']]));
    box(.9,.9,340.2,386.2,15.4,null,'#f9abc680',1.2);
  }
  if(name==='Marks'){
    const w='#fff';
    const glyph=(index,draw)=>{
      c.save();c.translate((index%4)*64,Math.floor(index/4)*64);draw();c.restore();
    };
    const heart='M32 56C23 48 6 37 6 23C6 6 23 4 32 16C41 4 58 6 58 23C58 37 41 48 32 56Z';
    glyph(0,()=>path('M16 16L48 48M48 16L16 48',null,w,7));
    glyph(1,()=>path(heart,w));
    glyph(2,()=>{
      box(7,7,50,50,25,null,w,5);
      path('M17 47L25 25L47 17L39 39Z',w);
    });
    glyph(3,()=>{
      path('M8 56C8 28 56 28 56 56Z',w);box(19,5,26,26,13,w);
    });
    glyph(4,()=>{
      path('M16 44C-2 29 13 5 33 7C63 7 69 51 32 51L12 59Z',w);
      c.globalCompositeOperation='destination-out';c.translate(18,15);c.scale(.46,.46);path(heart,w);
    });
    glyph(5,()=>{
      path('M32 6L39 23L58 26L44 39L48 58L32 48L16 58L20 39L6 26L25 23Z',w);
    });
    glyph(6,()=>{
      path('M6 32Q32 -5 58 32Q32 69 6 32Z',null,w,5);box(24,24,16,16,8,w);
    });
    glyph(7,()=>{
      const g=gradient(64,[[0,'#ffb571'],[.42,'#ff6471'],[1,'#ed0862']]);
      box(2,2,60,60,30,'#371228','#ffbf72',2);
      c.translate(8,10);c.scale(.75,.75);path(heart,g);
      path('M13 52L49 17M43 17L50 16L49 23M13 45L13 52L20 52',null,w,4);
      sparkle(11,14,6,'#fff3bb');
    });
    glyph(8,()=>{
      path('M25 19V28L10 46Q7 56 18 56H46Q57 56 54 46L39 28V19Z','#ede0ff','#602346',3);
      path('M22 37Q28 30 33 37Q39 41 43 36L51 47Q53 53 46 53H18Q11 53 14 47Z','#cd1365');
      box(21,9,22,10,3,'#a3542a','#602346',3);sparkle(50,21,7,'#602346');
    });
    glyph(9,()=>{
      box(7,6,50,53,25,'#5f1947');box(11,10,42,45,21,'#b661d6');
      path('M46 29C46 15 19 13 19 34S42 50 40 34Q37 26 30 32',null,'#fff4ca',4);sparkle(50,17,9,'#fff0da');
    });
    glyph(10,()=>{
      path('M8 16L32 6L56 16Q56 47 32 59Q8 47 8 16Z','#802041','#55233e',3);
      path('M32 12L51 20Q47 46 32 52Z','#d74a53');sparkle(32,31,12,'#fff4c7');
    });
    glyph(11,()=>{
      path('M9 19H43V52Q42 57 36 57H17Q9 57 9 50Z','#ab5927','#55233e',3);
      path('M45 23C62 23 62 46 45 46M20 28V48M32 28V48',null,'#55233e',4);
      path('M10 24C-2 10 17 7 21 10C28 0 54 10 44 22Q32 20 29 30Q21 26 20 21Z','#fff9d8','#55233e',3);
    });
    glyph(12,()=>path('M11 31H53M38 15L54 31L38 47',null,w,6));
    glyph(13,()=>path('M15 33L26 44L51 19',null,w,7));
    glyph(14,()=>{
      box(24,23,16,31,7,null,w,5);
      path('M15 50C6 27 15 6 32 6C51 6 57 27 49 50',null,w,5);
    });
    glyph(15,()=>sparkle(32,32,18,w));
  }
  if(name==='Voucher'){
    c.scale(width/342,height/48);
    box(0,0,342,48,8,gradient(48,[[0,'#ffebb3'],[1,'#ffbb6b']])); c.clip();
    for(let x=-32;x<390;x+=7){
      path('M'+x+' 48l26 -48',null,'#9f42111b',2);
    }
    box(43,0,256,48,0,gradient(48,[[0,'#ffe6a6'],[1,'#ffcc87']]));
    c.setLineDash([2,3]);path('M299 4V44',null,'#8c4026',1);
    c.globalCompositeOperation='destination-out';
    for(const x of [0,299,342]) for(const y of [0,48])box(x-4,y-4,8,8,4,'#000');
  }
  const input=c.getImageData(0,0,width,height).data;
  const data=new Uint8Array(18+input.length);
  data[2]=2;data[12]=width&255;data[13]=width>>8;data[14]=height&255;data[15]=height>>8;data[16]=32;data[17]=8;
  for(let y=0;y<height;y++)for(let x=0;x<width;x++){
    const src=(y*width+x)*4,dst=18+((height-y-1)*width+x)*4;
    data[dst]=input[src+2];data[dst+1]=input[src+1];data[dst+2]=input[src];data[dst+3]=input[src+3];
  }
  let result='';
  for(let i=0;i<data.length;i+=8192)result+=String.fromCharCode(...data.subarray(i,i+8192));
  return btoa(result);
}

(async()=>{
  const dir=path.resolve('iPeel/Media/MatchUI');
  fs.mkdirSync(dir,{recursive:true});
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const page=await browser.newPage();
    for(const args of [['Bloom',512,1024],['Veil',512,512],['Marks',256,256],['Voucher',512,64]]){
      const out=await page.evaluate(paint,args);
      fs.writeFileSync(path.join(dir,args[0]+'.tga'),Buffer.from(out,'base64'));
    }
  } finally { await browser.close(); }
})().catch(e=>{console.error(e);process.exitCode=1;});
