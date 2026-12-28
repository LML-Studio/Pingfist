'use strict';
// The old map and 140 studies keep their own routes. Phone is also a portable single file.
const fs=require('node:fs'),path=require('node:path');
module.exports=function(dist,web,include){
 const dir=path.join(dist,'phone'),file=name=>fs.readFileSync(path.join(__dirname,'phone',name),'utf8');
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
 const css=['screen','dial','atlas','social','launchers','identity','partner-art','feedback','timepiece','cheers','romance','album','device','migration','review'].map(name=>file(name+'.css')).join('\n');
 const js='const partnerAssets='+JSON.stringify(album)+';\n'+['icons','wall','dial','scenic','atlas','social','proposals','world','identity','cheers','album','romance','model','launchers','desktop','feedback','timepiece','apps','migration','review','shell'].map(name=>file(name+'.js')).join('\n;\n');
 const html=file('index.html').replace('/* style */',()=>art(css)).replace('/* run */',()=>js);
 fs.writeFileSync(path.join(dir,'index.html'),html);
};
