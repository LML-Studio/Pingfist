'use strict';
// The old map and 140 studies keep their own routes. Phone is also a portable single file.
const fs=require('node:fs'),path=require('node:path');
const {deflateSync,crc32}=require('node:zlib');
// The phone textures are uncompressed bottom-up BGRA. Package the exact pixels
// in PNG rows so both demos can use the game's art without a graphics dependency.
function phoneImage(file,width=128,height=128){
 const input=path.join(__dirname,'../iPeel',file+'.tga');
 if(!fs.lstatSync(input).isFile())throw Error('Expected bundled texture '+file);
 const source=fs.readFileSync(input);
 if(source.length!==18+width*height*4||source.readUInt32LE(0)!==0x20000||
    source.readUInt16LE(12)!==width||source.readUInt16LE(14)!==height||
    source[16]!==32||source[17]!==8)throw Error('Unexpected phone texture '+file);
 const scan=Buffer.alloc((width*4+1)*height);
 for(let y=0;y<height;y++){
  let p=18+(height-y-1)*width*4,q=y*(width*4+1)+1;
  for(let x=0;x<width;x++,p+=4,q+=4){
   scan[q]=source[p+2];scan[q+1]=source[p+1];scan[q+2]=source[p];scan[q+3]=source[p+3];
  }
 }
 const header=Buffer.alloc(13);
 header.writeUInt32BE(width);header.writeUInt32BE(height,4);header[8]=8;header[9]=6;
 function chunk(type,data){
  const bytes=Buffer.alloc(12+data.length);
  bytes.writeUInt32BE(data.length);bytes.write(type,4);data.copy(bytes,8);
  bytes.writeUInt32BE(crc32(bytes.subarray(4,-4)),bytes.length-4);
  return bytes;
 }
 const png=Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',header),
  chunk('IDAT',deflateSync(scan)),chunk('IEND',Buffer.alloc(0))]);
 return 'data:image/png;base64,'+png.toString('base64');
}
// Keep this list explicit. Neither a personal media folder nor a local paper
// edition should ever be enumerated or published by the web build.
const critArt='gate forge harbor fish chest sheep press chili haste daggers bounty moose venom orb comet lock tier'.split(' ');
function cityImages(dist,web,edition){
 const art={},folder=path.join(dist,'art');
 if(web)fs.mkdirSync(folder,{recursive:true});
 function add(group,names,width=128,height=width){
  for(const name of names.split(' ')){
   const id=group+'/'+name,src=phoneImage('Media/'+id,width,height);
   if(web){
    const file='city-'+group+'-'+name+'.png';
    fs.writeFileSync(path.join(folder,file),Buffer.from(src.split(',')[1],'base64'));
    art[id]='../art/'+file;
   }else art[id]=src;
  }
 }
 add('Phone','stats');
 add('Phone','Ridge',512,256);
 add('Phone','Key',64);
 add('Phone','Peel256',256);
 add('KekTok','Creators',512,128);
 for(const id of [5,6,7]){
  const bytes=fs.readFileSync(path.join(__dirname,'phone/films/'+id+'.webp'));
  if(bytes.toString('ascii',8,12)!=='WEBP')throw Error('Missing KekTok film '+id);
  const name='city-KekTok-'+id+'.webp';
  if(web)fs.writeFileSync(path.join(folder,name),bytes);
  art['KekTok/'+id]=web?'../art/'+name:'data:image/webp;base64,'+bytes.toString('base64');
 }
 add('Stats','Arena',512,256);
 add('Stats','Ribbon',512,128);
 add('Tablet','Aurora',512,128);
 add('Stats','Best Factions Filter History Honor Maps Rank Report Results Session Settings Source Trends Trophy',64);
 add('Atlas','WSG6 AB3 DS1 AV10',512,256);
 add('Craft','BonkBay Enchant Smith Find Stall');
 add('Craft','Clink Deal Nap',256);
 add('Craft','Backdrop',512,256);
 // Parallel native work may not have supplied its art on an older checkout.
 // Use the public illustrated map samples in that case.
 for(const [scene,fallback] of Object.entries({Wanted:'WSG6',Alarm:'AB3',Hound:'AV10',Clue:'DS1',Witness:'Backdrop'})){
  if(fs.existsSync(path.join(__dirname,'../iPeel/Media/DailyCrit',scene+'.tga')))add('DailyCrit',scene,512,256);
  else art['DailyCrit/'+scene]=fallback==='Backdrop'?art['Craft/Backdrop']:art['Atlas/'+fallback];
 }
 add('News','Icon');
 add('News','Mast',512,128);
 add('News',critArt.filter(name=>edition.stories.some(story=>story.art===name)).join(' '),512,256);
 add('Bank','Icon');
 add('Bank','Reef',512,256);
 add('Bank','Activity Crew Wallet Sale Vendor Quest Mob Trade Coin',64);
 add('WorldMap','Day Night',2048);
 add('WorldMap','Cab');
 return art;
}
function cityEdition(){
 const input=name=>{
  const file=path.join(__dirname,'../tools/news',name);
  if(!fs.lstatSync(file).isFile())throw Error('Missing official edition '+name);
  return fs.readFileSync(file,'utf8').replace(/^\uFEFF/,'');
 };
 const updated=input('updated.txt').trim();
 const day=value=>typeof value==='string'&&/^\d{4}-\d\d-\d\d$/.test(value)&&
  Number.isFinite(Date.parse(value))&&new Date(value).toISOString().slice(0,10)===value;
 if(!day(updated))throw Error('Invalid edition date');
 const ids=new Set();
 const plain=text=>typeof text==='string'&&text.trim()&&!/(?:\/\/|www\.|(?:https?|ftp|file|mailto|javascript|data):)/i.test(text);
 const stories=['news','satire'].flatMap(kind=>{
  const items=JSON.parse(input('edition/'+kind+'.json'));
  if(!Array.isArray(items)||!items.length)throw Error('Empty desk '+kind);
  return items.map(({id,date,published,kind:desk,art,title,body,source})=>{
   if(desk!==kind||!critArt.includes(art)||typeof id!=='string'||!/^([a-z0-9]+-)*[a-z0-9]+$/.test(id)||
    ids.has(id)||!day(date)||date>updated||!plain(title)||!Array.isArray(body)||body.length<2||!body.every(plain))
    throw Error('Invalid edition '+kind);
   ids.add(id);
   const credit=/^https:\/\/www\.wowhead\.com\/forever\/news\/[a-z0-9-]+-\d{5,10}\/?$/.test(source)?'Wowhead':
    /^https:\/\/(?:worldofwarcraft\.blizzard\.com\/[a-z]{2}-[a-z]{2}\/news|news\.blizzard\.com\/[a-z]{2}-[a-z]{2}\/(?:article|world-of-warcraft))\/\d{5,10}(?:\/[a-z0-9-]+)?\/?$/.test(source)?'Blizzard':'';
   const timed=published!==undefined;
   if(kind==='news'){
    if(typeof source!=='string'||!credit)throw Error('Missing news credit '+id);
    if(timed&&(typeof published!=='string'||!/^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d$/.test(published)))
     throw Error('Invalid publication time '+id);
   }else if(source!==undefined||timed)throw Error('Unexpected story attribution '+id);
   return {id,date,published:published||'',kind,art,title,body,credit};
  });
 });
 // ISO dates and newsroom times share one offset. Preserve the native reader's tie break.
 stories.sort((a,b)=>b.date.localeCompare(a.date)||b.published.localeCompare(a.published)||(a.id<b.id?-1:a.id>b.id?1:0));
 return {updated,stories};
}
// Bundled demos only. Never scan the library or read a player's LocalMusic.lua.
function musicPreviews(dir,web){
 const target=path.join(dir,'music');
 if(web)fs.mkdirSync(target,{recursive:true});
 return [['Chill','Rested XP',24],['Battle','Pull First',20],['Fanfare','Loot Window',4.8]].map(([kind,title,duration])=>{
  const name=kind+'.ogg',source=path.join(__dirname,'../iPeel/Media/Music',name);
  if(!fs.lstatSync(source).isFile())throw Error('Expected bundled track '+name);
  const bytes=fs.readFileSync(source);
  if(bytes.toString('ascii',0,4)!=='OggS'||bytes.toString('ascii',29,35)!=='vorbis')throw Error('Expected Vorbis '+name);
  if(web)fs.writeFileSync(path.join(target,name),bytes);
  return {kind,title,duration,artist:'The Innkeepers',album:'One More Pull',
   src:web?'music/'+name:'data:audio/ogg;base64,'+bytes.toString('base64')};
 });
}
// Read only JSON-quoted string literals, never load Lua in the website.
// Validate each group so that an edit cannot silently swap the two voices.
function partnerVoices(){
 const lua=fs.readFileSync(path.join(__dirname,'../iPeel/Courtship.lua'),'utf8');
 function extract(index){
  const intro=lua.split('    ['+index+']={')[1]?.split(/\r?\n    }/)[0];
  const strings=src=>Array.from(src.matchAll(/"(?:\\.|[^"\\])*"/g),m=>JSON.parse(m[0]));
  if(!intro)throw Error('Missing personality '+index);
  const groups={};
  for(const [key,size] of Object.entries({hello:1,welcome:3,match:4,queue:6,results:80})){
   const values=strings(intro.split('        '+key+'=')[1].split(/\r?\n        \w+=/)[0]);
   if(new Set(values).size!==size||values.length!==size)throw Error('Invalid personality '+index+' '+key);
   groups[key]=values;
  }
  groups.results=Object.fromEntries(['breakup','unimpressed','impressed','swooning'].map((key,i)=>[key,groups.results.slice(i*20,i*20+20)]));
  return groups;
 }
 return {Feminine:extract(2),Masculine:extract(1)};
}
module.exports=function(dist,web,include){
 const dir=path.join(dist,'phone'),file=name=>fs.readFileSync(path.join(__dirname,'phone',name),'utf8');
 // Keep the three overlapping shapes separate so evenodd cuts only the peel slit.
 const mark=fs.readFileSync(path.join(__dirname,'../design/ipeel/mark.svg'),'utf8');
 const peelPaths=Array.from(mark.matchAll(/\bd="(M[MLCQZ0-9 .,-]+)"/g),m=>m[1]);
 if(peelPaths.length!==3)throw Error('Expected three paths in the iPeel mark');
 fs.mkdirSync(dir,{recursive:true});
 const art=s=>s.replace(/url\((['"]?)\.\.\/art\/([\w-]+\.(?:png|svg))\1\)/g,(_,q,name)=>{
   if(web)return 'url("../'+include('art/'+name)+'")';
   const mime=name.endsWith('.svg')?'image/svg+xml':'image/png';
   return 'url("data:'+mime+';base64,'+fs.readFileSync(path.join(__dirname,'art',name),'base64')+'")';
 });
 // Each scene is fetched on demand on the site. The portable copy carries the same bytes.
 const album={};
 const source=path.join(__dirname,'art','partners');
 const target=path.join(dist,'art','partners');
 if(web)fs.mkdirSync(target,{recursive:true});
 for(const name of fs.readdirSync(source).sort()){
  if(!/^[a-z]+-(?:0[0-9]|1[01])\.webp$/.test(name))throw Error('Unexpected album file '+name);
  const bytes=fs.readFileSync(path.join(source,name));
  if(bytes.toString('ascii',8,12)!=='WEBP')throw Error('Invalid album photo '+name);
  if(web)fs.writeFileSync(path.join(target,name),bytes);
  album[path.parse(name).name]=web?'../art/partners/'+name:'data:image/webp;base64,'+bytes.toString('base64');
 }
 if(Object.keys(album).length!==192)throw Error('Expected 16 albums of 12 photos each');
 // Bonus scenes use the same portrait identities, outside the public 12-photo preview.
 const dates=path.join(__dirname,'art','dates'),bonus=path.join(dist,'art','dates');
 const people=Object.keys(album).filter(key=>key.endsWith('-00')).map(key=>key.slice(0,-3));
 if(people.length!==16||fs.readdirSync(dates).length!==160)throw Error('Expected 16 sets of 10 bonus photos');
 if(web)fs.mkdirSync(bonus,{recursive:true});
 for(const person of people)for(let scene=12;scene<=21;scene++){
  const key=person+'-'+scene,name=key+'.webp';
  const bytes=fs.readFileSync(path.join(dates,name));
  if(bytes.toString('ascii',8,12)!=='WEBP')throw Error('Invalid bonus photo '+name);
  if(web)fs.writeFileSync(path.join(bonus,name),bytes);
  album[key]=web?'../art/dates/'+name:'data:image/webp;base64,'+bytes.toString('base64');
 }
 const profiles=[];
 const artDir=path.join(dist,'art','match');
 if(web)fs.mkdirSync(artDir,{recursive:true});
 for(let i=0;i<25;i++){
  const name=String(i).padStart(2,'0')+'.webp';
  const bytes=fs.readFileSync(path.join(__dirname,'art','match',name));
  if(bytes.toString('ascii',8,12)!=='WEBP')throw Error('Invalid Match sheet');
  if(web)fs.writeFileSync(path.join(artDir,name),bytes);
  profiles.push(web?'../art/match/'+name:'data:image/webp;base64,'+bytes.toString('base64'));
 }
 const svgURI=svg=>'data:image/svg+xml;base64,'+Buffer.from(svg).toString('base64');
 const musicIcon=svgURI(require('../tools/music-icon.cjs').svg);
 const {icons}=require('../tools/apps-art.cjs');
 const appArt={
  heroes:phoneImage('Media/DashHeroes',1024,512),
  moves:phoneImage('Media/Moves',256,256),
  media:svgURI(icons.folder),taxi:svgURI(icons.taxi),doughdash:svgURI(icons.doughdash),
  routes:phoneImage('Apps/Art/routes',512,128),kitchen:phoneImage('Apps/Art/kitchen',512,128),
  water:phoneImage('Apps/Art/water',64,64),
  bread:phoneImage('Apps/Art/bread',64,64),reputation:phoneImage('Media/Phone/reputation'),
  mark:phoneImage('Media/EQuestFax/Mark'),laurel:phoneImage('Media/EQuestFax/Laurel'),
  wanted:phoneImage('Media/EQuestFax/Wanted'),note:phoneImage('Media/EQuestFax/Note',512,256),
  files:phoneImage('Media/EQuestFax/Files',512,1024)
 };
 for(const [scene,fallback] of [['mealSpread','kitchen'],['taxiSpread','routes']]){
  appArt[scene]=fs.existsSync(path.join(__dirname,'../iPeel/Apps/Art',scene+'.tga'))?
   phoneImage('Apps/Art/'+scene,1024,512):appArt[fallback];
 }
 const css=['screen','dial','atlas','social','launchers','identity','partner-art','feedback','timepiece','cheers','romance','album','device','migration','review','standing','tablet','stats','wartalk','dispatch','music','pocket','city','streets','shops','updates'].map(name=>file(name+'.css')).join('\n');
 const manifest=fs.readFileSync(path.join(__dirname,'../iPeel/iPeel.toc'),'utf8');
 const version=manifest.match(/^## Version:[ \t]*([a-zA-Z0-9.+-]+)[ \t]*\r?$/m);
 if(!version)throw Error('Missing or invalid iPeel manifest version');
 const edition=cityEdition();
 const js='const nativeVersion='+JSON.stringify(version[1])+';\n'+
  'const peelPaths='+JSON.stringify(peelPaths)+';\nconst matchArt='+JSON.stringify(profiles)+';\nconst partnerAssets='+JSON.stringify(album)+';\n'+
  'const musicIcon='+JSON.stringify(musicIcon)+';\nconst musicAssets='+JSON.stringify(musicPreviews(dir,web))+';\n'+
  'const appArt='+JSON.stringify(appArt)+';\n'+
  'const cityImages='+JSON.stringify(cityImages(dist,web,edition))+';\nconst cityNews='+JSON.stringify(edition).replaceAll('<','\\u003c')+';\n'+
  ['icons','wall','dial','scenic','atlas','social','proposals','world','identity','cheers','album','romance','model','launchers','desktop','feedback','timepiece','wartalk-art','kektok-scenes','films','wartalk','dispatch','music-player','music','city','streets','shops','apps','migration','review','standing','tablet','stats','pocket','updates','shell'].map(name=>name==='pocket'?file('pocket.js').replace('/* voice bank */{}',()=>JSON.stringify(partnerVoices()).replaceAll('<','\\u003c')):file(name+'.js')).join('\n;\n');
 const html=file('index.html').replace('/* style */',()=>art(css)).replace('/* run */',()=>js);
 fs.writeFileSync(path.join(dir,'index.html'),html);
};
