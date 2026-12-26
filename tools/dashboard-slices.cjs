// Dynamic chart primitives. Render each 90 degree sector independently so
// the client can composite wins, draws and losses with just eight UV swaps.
'use strict';
const fs = require('node:fs'), path = require('node:path');
const size=1024, out=Buffer.alloc(18+size*size*4);
out[2]=2;
out.writeUInt16LE(size,12);
out.writeUInt16LE(size,14);
out[16]=32; out[17]=8;
function pixel(x,y,r,g,b,a) {
  const i=18+((size-1-y)*size+x)*4;
  out.set([b,g,r,Math.round(255*a)],i);
}
for(let q=0;q<4;q++) for(let n=1;n<=25;n++){
  const index=q*26+n, limit=n*Math.PI/50;
  for(let y=0;y<80;y++)for(let x=0;x<80;x++){
    let count=0;
    for(let j=0;j<4;j++)for(let i=0;i<4;i++){
      const u=((q===0||q===1)?x+(i+.5)/4:80-x-(i+.5)/4)*.75;
      const v=((q===1||q===2)?y+(j+.5)/4:80-y-(j+.5)/4)*.75;
      const r=u*u+v*v;
      if(r>=40*40 && r<52*52 && (q%2?Math.atan2(v,u):Math.atan2(u,v))<=limit)count++;
    }
    pixel(index%12*80+x,Math.floor(index/12)*80+y,255,255,255,count/16);
  }
}
// Fill below each measured line segment, clipped against a common baseline.
for(let y=0;y<128;y++) for(let x=0;x<24;x++){
  const t=y/127;
  pixel(8+x,768+y,255,Math.round(221-131*t),Math.round(18*t),.04+.53*(1-t));
}
fs.writeFileSync(path.join(__dirname,'../Pingfist/Media/DashSlices.tga'),out);
