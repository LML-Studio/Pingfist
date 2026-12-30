'use strict';
// The old map and 140 studies keep their own routes. Phone is also a portable single file.
const fs=require('node:fs'),path=require('node:path');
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
 const css=['screen','dial','atlas','social','launchers','identity','partner-art','feedback','timepiece','cheers','romance','album','device','migration','review','standing','tablet','pocket'].map(name=>file(name+'.css')).join('\n');
 const js='const peelPaths='+JSON.stringify(peelPaths)+';\nconst matchArt='+JSON.stringify(profiles)+';\nconst partnerAssets='+JSON.stringify(album)+';\n'+['icons','wall','dial','scenic','atlas','social','proposals','world','identity','cheers','album','romance','model','launchers','desktop','feedback','timepiece','apps','migration','review','standing','tablet','pocket','shell'].map(name=>name==='pocket'?file('pocket.js').replace('/* voice bank */{}',()=>JSON.stringify(partnerVoices()).replaceAll('<','\\u003c')):file(name+'.js')).join('\n;\n');
 const html=file('index.html').replace('/* style */',()=>art(css)).replace('/* run */',()=>js);
 fs.writeFileSync(path.join(dir,'index.html'),html);
};
