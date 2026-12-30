'use strict';
// Export the approved iPeel vector in both tintable and full-colour forms.
const {chromium}=require('playwright-core');
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const dir=path.resolve(__dirname,'../design/ipeel');
const media=path.resolve(__dirname,'../iPeel/Media');
const read=name=>fs.readFileSync(path.join(dir,name+'.svg'),'utf8');
const paths=svg=>Array.from(svg.matchAll(/\bd="(M[^"]+)"/g),m=>m[1]);
const mark=paths(read('mark')),symbol=read('symbol');
assert.equal(mark.length,3);
assert.deepEqual(paths(symbol),mark);
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{
  const page=await browser.newPage();
  for(const [size,colour] of [[64,false],[256,false],[64,true]]){
   const pixels=await page.evaluate(async({size,mark,symbol,colour})=>{
    const canvas=document.createElement('canvas');
    canvas.width=canvas.height=size*4;
    const g=canvas.getContext('2d');
    g.scale(size*4/100,size*4/100);
    if(colour){
     const ring=g.createLinearGradient(0,0,75,100);
     ring.addColorStop(0,'#fff3ae');ring.addColorStop(.6,'#9e753d');ring.addColorStop(1,'#f1c773');
     const face=g.createRadialGradient(42,6,0,50,52,75);
     face.addColorStop(0,'#393648');face.addColorStop(.8,'#15121b');
     for(const [radius,ink] of [[49,ring],[47,face]]){
      g.fillStyle=ink;g.beginPath();g.arc(50,50,radius,0,2*Math.PI);g.fill();
     }
     const image=new Image();
     image.src='data:image/svg+xml;charset=utf-8,'+encodeURIComponent(symbol);
     await image.decode();
     g.drawImage(image,12,13,74,74);
    }else{
     for(const d of mark)g.fill(new Path2D(d),'evenodd');
    }
    const rgba=g.getImageData(0,0,size*4,size*4).data;
    const output=[];
    for(let y=size-1;y>=0;y--)for(let x=0;x<size;x++){
     let a=0,r=0,b=0,t=0;
     for(let j=0;j<4;j++)for(let i=0;i<4;i++){
      const k=4*((4*y+j)*4*size+4*x+i),v=rgba[k+3];
      a+=v;r+=rgba[k]*v;t+=rgba[k+1]*v;b+=rgba[k+2]*v;
     }
     const c=v=>colour&&a?Math.round(v/a):255;
     output.push(c(b),c(t),c(r),Math.round(a/16));
    }
    return output;
   },{size,mark,colour,symbol});
   const out=Buffer.alloc(18+size*size*4);
   out[2]=2;
   out.writeUInt16LE(size,12);out.writeUInt16LE(size,14);out[16]=32;out[17]=8;
   Buffer.from(pixels).copy(out,18);
   const alpha=pixels.filter((_,i)=>i%4===3);
   assert.ok(alpha.includes(0)&&alpha.includes(255)&&alpha.some(a=>a>0&&a<255));
   const name='Peel'+size+'.tga';
   const targets=colour?[path.join(media,'Phone/Key.tga'),path.join(media,'Logo.tga')]:
    [path.join(dir,name),path.join(media,'Phone',name)];
   for(const target of targets){
    fs.writeFileSync(target,out);
    assert.deepEqual(fs.readFileSync(target),out);
    console.log('Exported '+path.basename(target)+' '+out.length+' bytes');
   }
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
