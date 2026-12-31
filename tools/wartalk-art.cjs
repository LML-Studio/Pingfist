// Rebuild the KekTok Lua keyframes and bottom-up, BGRA phone textures.
// Run with node tools/wartalk-art.cjs from the checkout. No external artwork.
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const {chromium}=require('playwright-core');
const source=fs.readFileSync('storyboard/phone/wartalk-art.js','utf8');
const clips=vm.runInNewContext(source+'\nwarArt.clips');
const lua=v=>Array.isArray(v)?'{'+v.map(lua).join(',')+'}':typeof v==='number'?String(+v.toFixed(2)):JSON.stringify(v);
const number=i=>String(i+1).padStart(2,'0');
function data(){
 const file='iPeel/WarTalk.lua';
 const text=fs.readFileSync(file,'utf8');
 const block=clips.map(c=>{
  const cols=['name','place','line','reply','seconds','poster'].map(k=>k+'='+lua(c[k]));
  return '    {'+cols.join(',')+',tracks={\n        '+c.tracks.map(lua).join(',\n        ')+'\n    }}';
 }).join(',\n');
 if(!text.includes('-- BEGIN CLIPS')||!text.includes('-- END CLIPS'))throw Error(file);
 fs.writeFileSync(file,text.replace(/-- BEGIN CLIPS[\s\S]*?-- END CLIPS/,'-- BEGIN CLIPS\nclips={\n'+block+'\n}\n-- END CLIPS'));
}
async function texture(page,name,tag){
 const {w,h,pixels}=await page.evaluate(t=>{
  let c;
  if(typeof t==='number')c=warArt.background(t);
  else if(t==='Cast'||t==='Props')c=warArt.sheet(t);
  else{
   c=document.createElement('canvas');c.width=c.height=128;
   const g=c.getContext('2d');g.scale(1.28,1.28);warArt.badge(g,t==='media');
  }
  const w=c.width,h=c.height,d=c.getContext('2d').getImageData(0,0,w,h).data;
  const out=new Uint8Array(d.length);
  let q=0;
  for(let y=h-1;y>=0;y--)for(let x=0;x<w;x++){
   const p=4*(y*w+x);
   out[q++]=d[p+2];out[q++]=d[p+1];out[q++]=d[p];out[q++]=d[p+3];
  }
  let binary='';
  for(let i=0;i<out.length;i+=16384)binary+=String.fromCharCode(...out.subarray(i,i+16384));
  return {w,h,pixels:btoa(binary)};
 },tag);
 const header=Buffer.alloc(18);
 header[2]=2;header.writeUInt16LE(w,12);header.writeUInt16LE(h,14);header[16]=32;header[17]=8;
 fs.writeFileSync('iPeel/Media/'+name+'.tga',Buffer.concat([header,Buffer.from(pixels,'base64')]));
}
async function proof(page,dir){
 // Optional portable GIF previews. The client uses the same keyframes with its own texture renderer.
 const {spawnSync}=require('node:child_process');
 fs.mkdirSync(dir,{recursive:true});
 await page.evaluate(()=>{window.paint=warArt.player()});
 const contact=await page.evaluate(()=>{
  const c=document.createElement('canvas'),cell=document.createElement('canvas');
  cell.width=226;cell.height=384;c.width=cell.width*5;c.height=cell.height*4;
  const g=c.getContext('2d');
  warArt.clips.forEach(({poster,name},i)=>{
   const x=i%5*cell.width,y=Math.floor(i/5)*cell.height;
   paint(cell.getContext('2d'),i,poster);
   g.drawImage(cell,x,y);g.font='bold 15px sans-serif';g.fillStyle='white';
   g.fillText((i+1)+'   @'+name,x+14,y+345);
  });
  return c.toDataURL().split(',')[1];
 });
 fs.writeFileSync(path.join(dir,'war-talk.png'),Buffer.from(contact,'base64'));
 if(!process.argv.includes('--gifs'))return;
 for(let i=0;i<clips.length;i++){
  const fps=16,count=Math.round(clips[i].seconds*fps);
  const bytes=await page.evaluate(({i,count})=>{
   const c=document.createElement('canvas');c.width=235;c.height=400;
   const g=c.getContext('2d');
   return Array.from({length:count},(_,n)=>{paint(g,i,100*n/count);return c.toDataURL().split(',')[1]});
  },{i,count});
  const file=path.join(dir,number(i)+'-'+clips[i].name+'.gif');
  const r=spawnSync('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate',String(fps),'-i','pipe:0','-filter_complex','split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=bayer:bayer_scale=4','-loop','0',file],{input:Buffer.concat(bytes.map(s=>Buffer.from(s,'base64')))});
  if(r.error||r.status)throw r.error||Error(String(r.stderr));
 }
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome')});
 try{
  const page=await browser.newPage();
  await page.addScriptTag({content:source+'\nwindow.warArt=warArt'});
  await page.addScriptTag({path:'storyboard/phone/kektok-scenes.js'});
  if(process.argv.includes('--media-only')){
   await texture(page,'Phone/media','media');
   return;
  }
  if(!process.argv.includes('--proof-only')){
   fs.mkdirSync('iPeel/Media/WarTalk',{recursive:true});
   data();
   for(const tag of ['Cast','Props'])await texture(page,'WarTalk/'+tag,tag);
   for(const tag of ['media','wartalk'])await texture(page,'Phone/'+tag,tag);
   for(let i=0;i<clips.length;i++)await texture(page,'WarTalk/'+number(i),i);
  }
  if(process.argv.includes('--proof')||process.argv.includes('--proof-only'))await proof(page,'../../overhaul-tools/wartalk-proof');
  console.log('KekTok metadata and icons complete. Run node tools/kektok-art.cjs for the four films.');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
