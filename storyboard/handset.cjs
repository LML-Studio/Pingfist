'use strict';
// The old map and 140 studies keep their own routes. Phone is also a portable single file.
const fs=require('node:fs'),path=require('node:path');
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
  const cheers=lua.split('voices['+index+'].cheers={')[1]?.split(/\r?\n}/)[0];
  const strings=src=>Array.from(src.matchAll(/"(?:\\.|[^"\\])*"/g),m=>JSON.parse(m[0]));
  if(!intro||!cheers)throw Error('Missing personality '+index);
  const groups={};
  for(const [key,size] of Object.entries({hello:1,welcome:3,match:4,queue:6,results:80,cheers:60})){
   const values=strings(key==='cheers'?cheers:intro.split('        '+key+'=')[1].split(/\r?\n        \w+=/)[0]);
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
 const musicIcon='data:image/svg+xml;base64,'+Buffer.from(require('../tools/music-icon.cjs').svg).toString('base64');
 const css=['screen','dial','atlas','social','launchers','identity','partner-art','feedback','timepiece','cheers','romance','album','device','migration','review','standing','tablet','wartalk','music','pocket'].map(name=>file(name+'.css')).join('\n');
 const manifest=fs.readFileSync(path.join(__dirname,'../iPeel/iPeel.toc'),'utf8');
 const version=manifest.match(/^## Version:[ \t]*([a-zA-Z0-9.+-]+)[ \t]*\r?$/m);
 if(!version)throw Error('Missing or invalid iPeel manifest version');
 const js='const nativeVersion='+JSON.stringify(version[1])+';\n'+
  'const peelPaths='+JSON.stringify(peelPaths)+';\nconst matchArt='+JSON.stringify(profiles)+';\nconst partnerAssets='+JSON.stringify(album)+';\n'+
  'const musicIcon='+JSON.stringify(musicIcon)+';\nconst musicAssets='+JSON.stringify(musicPreviews(dir,web))+';\n'+
  ['icons','wall','dial','scenic','atlas','social','proposals','world','identity','cheers','album','romance','model','launchers','desktop','feedback','timepiece','wartalk-art','kektok-scenes','wartalk','music-player','music','apps','migration','review','standing','tablet','pocket','shell'].map(name=>name==='pocket'?file('pocket.js').replace('/* voice bank */{}',()=>JSON.stringify(partnerVoices()).replaceAll('<','\\u003c')):file(name+'.js')).join('\n;\n');
 const html=file('index.html').replace('/* style */',()=>art(css)).replace('/* run */',()=>js);
 fs.writeFileSync(path.join(dir,'index.html'),html);
};
