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
 const css=['screen','dial','atlas','social','launchers','identity','feedback','timepiece','cheers'].map(name=>file(name+'.css')).join('\n');
 const js=['icons','wall','dial','scenic','atlas','social','identity','cheers','model','launchers','desktop','feedback','timepiece','apps','shell'].map(name=>file(name+'.js')).join('\n;\n');
 const html=file('index.html').replace('/* style */',()=>art(css)).replace('/* run */',()=>js);
 fs.writeFileSync(path.join(dir,'index.html'),html);
};
