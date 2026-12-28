'use strict';
// Export white alpha masks for SetVertexColor. Only write to design/ipeel.
const {chromium}=require('playwright-core');
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const dir=path.resolve(__dirname,'../design/ipeel');
const mark=fs.readFileSync(path.join(dir,'mark.svg'),'utf8').match(/\bd="(M[^"]+)"/)[1];
assert.ok(fs.readFileSync(path.join(dir,'../../storyboard/phone/world.js'),'utf8').includes('"'+mark+'"'));
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{
  const page=await browser.newPage();
  for(const size of [64,256]){
   const alpha=await page.evaluate(({size,mark})=>{
    const canvas=document.createElement('canvas');
    canvas.width=canvas.height=size*4;
    const g=canvas.getContext('2d');
    g.scale(size*4/100,size*4/100);
    g.fill(new Path2D(mark),'evenodd');
    const rgba=g.getImageData(0,0,size*4,size*4).data;
    const output=[];
    for(let y=size-1;y>=0;y--)for(let x=0;x<size;x++){
     let sum=0;
     for(let j=0;j<4;j++)for(let i=0;i<4;i++)sum+=rgba[4*((4*y+j)*4*size+4*x+i)+3];
     output.push(Math.round(sum/16));
    }
    return output;
   },{size,mark});
   const out=Buffer.alloc(18+size*size*4);
   out[2]=2;
   out.writeUInt16LE(size,12);out.writeUInt16LE(size,14);out[16]=32;out[17]=8;
   out.fill(255,18);
   alpha.forEach((a,i)=>out[21+i*4]=a);
   assert.ok(alpha.includes(0)&&alpha.includes(255)&&alpha.some(a=>a>0&&a<255));
   const target=path.join(dir,'Peel'+size+'.tga');
   fs.writeFileSync(target,out);
   assert.deepEqual(fs.readFileSync(target),out);
   console.log('Exported '+size+'px · '+out.length+' bytes');
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
