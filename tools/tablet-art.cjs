'use strict';
// One set of original vector drawings for both devices. Run from the repo root.
// Render at 2x before filtering, then write straight-alpha, bottom-up BGRA.
const {writeFileSync,readFileSync}=require('node:fs');
const {join}=require('node:path');
const {chromium}=require('playwright-core');

async function render(){
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{
  const page=await browser.newPage();
  const sizes={Shell:[1024,1024],Lead:[512,1024],Buds:[512,256],Home:[128,128]};
  for(const [key,[w,h]] of Object.entries(sizes)){
   const svg=readFileSync(join(__dirname,'../storyboard/art/tablet-'+key.toLowerCase()+'.svg'),'base64');
   const pixels=await page.evaluate(async ([data,w,h])=>{
    const image=new Image();
    image.src='data:image/svg+xml;base64,'+data;
    await image.decode();
    const buffer=document.createElement('canvas');
    buffer.width=w*2;
    buffer.height=h*2;
    buffer.getContext('2d').drawImage(image,0,0,buffer.width,buffer.height);
    const canvas=document.createElement('canvas');
    canvas.width=w;
    canvas.height=h;
    const ctx=canvas.getContext('2d');
    ctx.imageSmoothingQuality='high';
    ctx.drawImage(buffer,0,0,w,h);
    const a=ctx.getImageData(0,0,w,h).data;
    const raw=new Uint8Array(18+w*h*4);
    raw[2]=2;
    raw.set([w%256,w>>8,h%256,h>>8,32,8],12);
    let j=18;
    for(let y=h-1;y>=0;y--)for(let x=0;x<w;x++){
     const i=(y*w+x)*4;
     raw[j++]=a[i+2];raw[j++]=a[i+1];raw[j++]=a[i];raw[j++]=a[i+3];
    }
    let bytes='';
    for(let i=0;i<raw.length;i+=32768)bytes+=String.fromCharCode(...raw.subarray(i,i+32768));
    return btoa(bytes);
   },[svg,w,h]);
   writeFileSync(join(__dirname,'../iPeel/Media/Tablet/'+key+'.tga'),Buffer.from(pixels,'base64'));
  }
 }finally{await browser.close()}
}
render().catch(err=>{console.error(err);process.exitCode=1});
