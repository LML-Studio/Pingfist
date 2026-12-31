// Bake the four full-frame KekTok cartoons. Keep the same layout as the
// portable clip converter. Node, Playwright and a local Chromium browser.
'use strict';
const fs=require('node:fs');
const path=require('node:path');
const {chromium}=require('playwright-core');
const {createHash}=require('node:crypto');
const destination='iPeel/Media/KekTok';
const controlsOnly=process.argv.includes('--controls-only');
function drawChrome(which) {
 const c=document.createElement('canvas');
 const g=c.getContext('2d');
 if(which==='Veil'){
  c.width=128;c.height=256;
  const bg=g.createLinearGradient(0,0,0,c.height);
  for(const [t,a] of [[0,.8],[.14,.12],[.26,0],[.5,0],[.62,.14],[.75,.67],[.92,.89],[1,.98]])
   bg.addColorStop(t,'rgba(7,5,19,'+a+')');
  g.fillStyle=bg;g.fillRect(0,0,128,256);
  const rail=g.createRadialGradient(135,145,2,135,145,85);
  rail.addColorStop(0,'rgba(8,7,20,.45)');rail.addColorStop(1,'rgba(8,7,20,0)');
  g.fillStyle=rail;g.fillRect(0,0,128,256);
 }else if(which==='Sheet'){
  c.width=c.height=256;
  g.fillStyle='white';g.beginPath();g.roundRect(0,0,256,256,[15,15,0,0]);g.fill();
 }else{
  c.width=c.height=512;
  function symbol(n,d,stroke=false){
   g.save();g.translate(n%4*128,Math.floor(n/4)*128);
   g.fillStyle=g.strokeStyle='#fff';g.lineWidth=12;g.lineJoin=g.lineCap='round';
   const p=new Path2D(d);
   if(stroke)g.stroke(p);else g.fill(p,'evenodd');
   g.restore();
  }
  symbol(0,'M64 113 C42 96 9 73 9 43 C9 12 46 4 64 30 C82 4 119 12 119 43 C119 73 86 96 64 113');
  symbol(1,'M63 12 C31 12 8 31 8 59 Q8 83 33 96 L25 115 Q47 110 59 103 Q119 104 119 58 Q119 12 63 12Z M32 62a7 7 0 1 0 14 0a7 7 0 1 0 -14 0 M57 62a7 7 0 1 0 14 0a7 7 0 1 0 -14 0 M82 62a7 7 0 1 0 14 0a7 7 0 1 0 -14 0');
  symbol(2,'M24 25Q24 12 37 12H91Q104 12 104 25V108Q104 119 95 114L64 91L33 114Q24 119 24 108Z');
  symbol(3,'M27 80L64 43L101 80',true);
  symbol(4,'M27 48L64 85L101 48',true);
  symbol(5,'M64 21V107M21 64H107',true);
  symbol(6,'M21 66L52 96L108 32',true);
  symbol(7,'M25 25L103 103M103 25L25 103',true);
  symbol(8,'M64 2a62 62 0 1 1 0 124a62 62 0 1 1 0 -124');
  symbol(9,'M64 122Q18 77 18 51A46 46 0 1 1 110 51Q110 77 64 122ZM45 51a19 19 0 1 0 38 0a19 19 0 1 0 -38 0');
  symbol(10,'M27 19Q27 6 40 13L113 56Q125 64 113 72L40 115Q27 122 27 109Z');
  // The four new authors use a portrait from their own scene.
  const crops=[[39,129,166,.18],[68,145,126,0],[67,120,182,0],[158,151,114,0]];
  crops.forEach(([x,y,size,phase],slot)=>{
   const face=document.createElement('canvas');
   face.width=376;face.height=640;
   paintKekScene(face.getContext('2d'),slot,phase);
   g.save();g.beginPath();g.arc(slot*128+64,448,62,0,Math.PI*2);g.clip();
   g.drawImage(face,x,y,size,size,slot*128,384,128,128);
   g.restore();
  });
 }
 return c;
}
function drawPage({slot,page}){
 const c=document.createElement('canvas');
 c.width=c.height=1024;
 const g=c.getContext('2d',{alpha:false});
 const cell=document.createElement('canvas');
 cell.width=235;cell.height=400;
 const ctx=cell.getContext('2d',{alpha:false});
 for(let n=0;n<8;n++){
  const x=(n%4)*256+10,y=Math.floor(n/4)*512+56;
  ctx.save();ctx.fillStyle='#18102c';ctx.fillRect(0,0,235,400);
  ctx.scale(235/376,400/640);
  paintKekScene(ctx,slot,(page*8+n)/72);
  ctx.restore();
  g.drawImage(cell,x,y);
  // Extrude every edge so bilinear filtering never samples a neighbouring scene.
  g.drawImage(cell,0,0,1,400,x-10,y,10,400);
  g.drawImage(cell,234,0,1,400,x+235,y,11,400);
  g.drawImage(c,x-10,y,256,1,x-10,y-56,256,56);
  g.drawImage(c,x-10,y+399,256,1,x-10,y+400,256,56);
 }
 return c;
}
async function write(page,name,tag){
 const {w,h,raw}=await page.evaluate(arg=>{
  const c=typeof arg==='string'?drawChrome(arg):drawPage(arg);
  const w=c.width,h=c.height;
  const pixels=c.getContext('2d').getImageData(0,0,w,h).data;
  const parts=[];
  for(let i=0;i<pixels.length;i+=24576)parts.push(btoa(String.fromCharCode(...pixels.subarray(i,i+24576))));
  return {w,h,raw:parts.join('')};
 },tag);
 const pixels=Buffer.from(raw,'base64');
 const dest=Buffer.alloc(18+pixels.length);
 dest[2]=2;dest.writeUInt16LE(w,12);dest.writeUInt16LE(h,14);dest[16]=32;dest[17]=8;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  const a=4*(y*w+x),b=18+4*((h-1-y)*w+x);
  dest[b]=pixels[a+2];dest[b+1]=pixels[a+1];dest[b+2]=pixels[a];dest[b+3]=pixels[a+3];
 }
 fs.writeFileSync(path.join(destination,name+'.tga'),dest);
 return createHash('sha256').update(dest).digest('hex');
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome')});
 try{
  fs.mkdirSync(destination,{recursive:true});
  const page=await browser.newPage();
  await page.addScriptTag({content:drawChrome.toString()+'\n'+drawPage.toString()});
  await page.addScriptTag({path:'storyboard/phone/kektok-scenes.js'});
  for(const name of ['Veil','Sheet','Marks'])await write(page,name,name);
  if(controlsOnly)return;
  const hashes=new Set();
  for(let slot=0;slot<4;slot++){
   for(let i=0;i<9;i++){
    const digest=await write(page,'K0'+(slot+1)+'_0'+(i+1),{slot,page:i});
    if(hashes.has(digest))throw Error('Repeated page in short '+(slot+1));
    hashes.add(digest);
   }
   console.log('KekTok '+(slot+1)+' baked, 72 frames.');
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
