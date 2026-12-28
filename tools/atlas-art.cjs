'use strict';
// Local compilation of the approved iPeel charts, landmarks and Explore studies.
// Regenerate with node tools/atlas-art.cjs, or use --check for a read-only audit.
const {chromium}=require('playwright-core');
const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const root=path.resolve(__dirname,'..');
const phone=name=>fs.readFileSync(path.join(root,'storyboard/phone',name+'.js'),'utf8').replaceAll('\r','');
const runtime=path.join(root,'iPeel'), out=path.join(runtime,'Media/Atlas');
const check=process.argv.includes('--check');
const files=new Set();
function write(name,width,height,rgba){
 const pixels=Buffer.from(rgba,'base64');
 assert.equal(pixels.length,width*height*4);
 const bytes=Buffer.alloc(18+pixels.length);
 bytes[2]=2;bytes.writeUInt16LE(width,12);bytes.writeUInt16LE(height,14);bytes[16]=32;bytes[17]=8;
 for(let y=height-1,i=18;y>=0;y--)for(let x=0;x<width;x++,i+=4){
  const j=4*(width*y+x);
  bytes[i]=pixels[j+2];bytes[i+1]=pixels[j+1];bytes[i+2]=pixels[j];bytes[i+3]=pixels[j+3];
 }
 const dest=path.join(out,name+'.tga');
 files.add(name+'.tga');
 if(!check)fs.writeFileSync(dest,bytes);
 assert.ok(fs.readFileSync(dest).equals(bytes),'Texture drift in '+name);
}
const charts=['WSG','AB','DS','AV'];
const symbols=['INC','Help','Clear','Attack','Defend','efc','Hold','Take Mid','Cap Now','sent','next','layers','eye','list',
 'flag','grave','steps','roof','tunnel','top','ramp','hut','stable','wood','forge','farm','mine','ship','tent','ruins','fort','lord'];
const code=fs.readFileSync(path.join(runtime,'Calls.lua'),'utf8').replaceAll('\r','').split('P.nodes = {')[1].split('\n}')[0];
const labels=charts.map(field=>[...code.split('    '+field+' = {')[1].split('\n    }')[0].matchAll(/\b(?:spot|site)\((?:(true|false|nil),\s*)?"([^"]+)"/g)]
 .map(([,north,label])=>(north==='true'?'North ':north==='false'?'South ':'')+({'second level':'second floor',ToT:'top of tunnel'}[label]||label)));
async function main(){
 // Use the same software rasterizer for all exports and repeat checks.
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true,
    args:['--disable-gpu','--disable-accelerated-2d-canvas']});
 try{
  const page=await browser.newPage();
  await page.addScriptTag({content:phone('model').split('const brands=')[0]+'\nwindow.names=full;'});
  await page.addScriptTag({content:phone('atlas').replace('const viewAt=i=>','window.table={pins,nearby,iconPaths}; const viewAt=i=>')});
  await page.addScriptTag({content:phone('dial').replace('const icon=(key,size=24)=>','window.drawing=drawing; const icon=(key,size=24)=>')});
  await page.addScriptTag({content:phone('scenic')});
  assert.deepEqual(await page.evaluate(()=>window.names),labels,'Native field and side order');
  await page.evaluate(()=>{
   window.raster=async function(url,w,h){
    const image=new Image();image.src=url;await image.decode();
    const c=document.createElement('canvas');c.width=w;c.height=h;
    const g=c.getContext('2d',{willReadFrequently:true});g.imageSmoothingQuality='high';g.drawImage(image,0,0,w,h);
    const a=g.getImageData(0,0,w,h).data;
    let s='';
    for(let j=0;j<a.length;j+=8192)s+=String.fromCharCode(...a.subarray(j,j+8192));
    return btoa(s);
   };
   window.svg=(source,w,h)=>raster('data:image/svg+xml;charset=utf-8,'+encodeURIComponent(source),w,h);
  });
  if(!check)fs.mkdirSync(out,{recursive:true});
  let data='-- BEGIN storyboard sites (tools/atlas-art.cjs)\nlocal sites={\n';
  for(const [map,field] of charts.entries()){
   const {pins,nearby}=await page.evaluate(map=>{
    const names=window.names[map],team='A',owners=names.map(()=>'N');
    const args={map,names,short:names,team,owners};
    dialView(args);
    window.chart=atlasView(args).querySelector('.atlasTerrain');
    return window.table;
   },map);
   data+='    '+field+'={\n';
   assert.equal(pins.length,labels[map].length);
   for(const [i,[x,y,icon,short]] of pins.entries()){
    const [a,b]=nearby[i];assert.ok(symbols.includes(icon)&&pins[a]&&pins[b]);
    data+='        {'+[x,y,symbols.indexOf(icon),JSON.stringify(short||labels[map][i]),a+1,b+1].join(',')+'},\n';
    // Neutral banners are decorative. Only the live UI supplies ownership.
    const rgba=await page.evaluate(async({map,index})=>{
     const image=streetScene({map,index,owner:map===0?(index===5?'N':index<5||index>=11&&index<=13?'H':'A'):'N'});
     return raster(image.match(/href="([^"]+)"/)[1],512,256);
    },{map,index:i});
    write(field+(i+1),512,256,rgba);
   }
   data+='    },\n';
   for(const simple of [false,true]){
    const rgba=await page.evaluate(simple=>{
     const t=window.chart.cloneNode(true);
     if(simple)t.querySelectorAll('.atlasClose,.atlasDetail').forEach(node=>node.remove());
     t.setAttribute('width','1024');t.setAttribute('height','1024');t.setAttribute('preserveAspectRatio','none');
     t.querySelectorAll('text').forEach(node=>node.style.fontFamily='"Segoe UI", sans-serif');
     return svg(new XMLSerializer().serializeToString(t),512,512);
    },simple);
    write(field+(simple?'Simple':''),512,512,rgba);
   }
  }
  data+='}\n-- END storyboard sites';
  const filename=path.join(runtime,'Atlas.lua');
  const lua=fs.readFileSync(filename,'utf8').replaceAll('\r','');
  const part=/-- BEGIN storyboard sites[^]*?-- END storyboard sites/;
  assert.match(lua,part);
  if(!check)fs.writeFileSync(filename,lua.replace(part,data));
  assert.equal(fs.readFileSync(filename,'utf8').replaceAll('\r','').match(part)[0],data);
  const masks=await page.evaluate(symbols=>{
   const body=symbols.map((key,i)=>{
    const d=window.drawing[key]||window.table.iconPaths[key];
    if(!d)throw new Error(key);
    return '<path d="'+d+'" transform="translate('+(i%8*24)+','+Math.floor(i/8)*24+')"/>';
   }).join('');
   return svg('<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="512" viewBox="0 0 192 96" stroke="white" fill="none" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+body+'</svg>',512,256);
  },symbols);
  write('Glyphs',512,256,masks);
  assert.deepEqual(new Set(fs.readdirSync(out)),files);
  assert.equal(files.size,57);
  console.log('PASS 4 illustrated fields x 2 layers, 48 Explore scenes, 32 icons, 48 pin IDs and 96 neighboring views');
 }finally{await browser.close()}
}
main().catch(error=>{console.error(error);process.exitCode=1});
