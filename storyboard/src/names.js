// Offline identity desk. A vote only changes the existing review notebook.
let brandAt=0,brandGroup='all',brandPin=-1;
const brandVote=x=>'brand-'+x.cmd;
const brandNote=x=>'Identity • '+x.title;
const brandTitle=x=>x.title+' - PvP Battlegrounds';
const brandStar=x=>notes.votes[brandVote(x)]===0;
const brandCheck=x=>'https://www.curseforge.com/wow/search?page=1&pageSize=20&sortBy=relevancy&class=addons&search='+encodeURIComponent(x.title);
const brandReport=()=>brands.items.map((x,i)=>({title:brandTitle(x),concept:x.line,repositoryIdea:x.id,slashIdea:'/'+x.cmd,slugIdea:x.slug,group:brands.labels[Math.floor(i/6)],favorite:brandStar(x),note:notes.notes[brandNote(x)]||''}));
const brandPool=()=>brands.items.map((_,i)=>i).filter(i=>brandGroup==='all'||(brandGroup==='fav'?brandStar(brands.items[i]):Math.floor(i/6)===Number(brandGroup)));
const brandButton=(v,t,tip,on=false,cls='',more='')=>b('brand',v,t,cls+(on?' on':''),'','data-tip="'+esc(tip)+'" '+more);
const brandStarToggle=(i)=>{
 const x=brands.items[i],yes=brandStar(x);
 return brandButton('star'+i,yes?'★ Favorite':'☆ Favorite',yes?'Remove favorite':'Save favorite',yes,'','aria-pressed="'+yes+'"')
};
function brandTile(i){
 const x=brands.items[i],sideArt=x.icon>=100?mark(x.icon-100):move(x.icon);
 const style=`--word:${Math.min(16,128/(x.title.length+.35)).toFixed(2)}cqw;--hue:${['#812699','#184a86','#197664','#a32260','#814419','#2b469c'][i%6]}`;
 return `<div class="npPitch"><div class="npArt" style="${style}">
  <div class="npBadge">${sideArt}</div>
  <div class="npWord"><strong>${esc(x.title)}</strong><span>PvP Battlegrounds</span></div>
  <div class="npLine" lang="en">${esc(x.line)}</div></div>
  <div class="npMeta"><span>${esc(brandTitle(x))}</span><small>BG Callouts, Maps &amp; Stats</small></div>
  <p>${esc(x.why)}</p>
  <div class="npSpec"><div><small>ID</small><code>${x.id}</code></div><div><small>Command</small><code>/${x.cmd}</code></div><div><small>Proposed slug</small><code>${x.slug}</code></div></div>
  <p class="npWarn"><b>Trade-off</b> ${esc(x.risk)}</p>
  <div class="npActions">${brandStarToggle(i)}${brandButton('pin'+i,brandPin===i?'Unpin':'Compare',brandPin===i?'Unpin reference':'Pin as reference',brandPin===i,'','aria-pressed="'+(brandPin===i)+'"')}${link('CurseForge',brandCheck(x))}</div>
  <textarea class="npMemo" rows="2" maxlength="10000" data-np="${i}" aria-label="My notes on ${esc(x.title)}" placeholder="My notes on ${esc(x.title)}…">${esc(notes.notes[brandNote(x)])}</textarea>
 </div>`
}
function brandView(){
 const fav=brands.items.filter(brandStar).length;
 if(!fav&&brandGroup==='fav')brandGroup='all';
 const pool=brandPool();
 if(!pool.includes(brandAt))brandAt=pool[0];
 const pinned=brandPin!==-1&&brandPin!==brandAt;
 const idx=pool.indexOf(brandAt);
 const catalog=pool.map((i,k)=>{
  const x=brands.items[i];
  const label='<small>'+String(i+1).padStart(2,'0')+'</small><span>'+esc(x.title)+'</span>'+(brandStar(x)?'<b>★</b>':'')+(brandPin===i?'<u>REF</u>':'');
  const section=brandGroup==='all'&&i%6===0?'<div class="npSection">'+brands.labels[i/6]+'</div>':'';
  return section+brandButton('item'+i,label,'View '+x.title,i===brandAt,'npItem','aria-pressed="'+(brandAt===i)+'"')
 }).join('');
 const menu=`<div class="npNav"><select id="npGroup" aria-label="Filter names">${[['all','All 36 names'],...brands.labels.map((s,i)=>[String(i),s]),['fav','★ Favorites ('+fav+')']].map(([v,l])=>'<option value="'+v+'" '+(v===brandGroup?'selected ':'')+(v==='fav'&&!fav?'disabled':'')+'>'+esc(l)+'</option>').join('')}</select>
 <div>${brandButton('prev',svg('arrow'),'Previous name',false,'npJump','aria-label="Previous name" '+(pool.length===1?'disabled':''))}<strong>${idx+1} / ${pool.length}</strong>${brandButton('next',svg('arrow'),'Next name',false,'npJump','aria-label="Next name" '+(pool.length===1?'disabled':''))}</div>
 ${brandButton('fav','★ '+fav,brandGroup==='fav'?'View all 36 names':'View favorites',brandGroup==='fav','npFav','aria-label="Favorites" aria-pressed="'+(brandGroup==='fav')+'" '+(!fav?'disabled':''))}</div>`;
 const board=`<div class="npBoard"><div id="npList">${catalog}</div><div class="npCards${pinned?' duoPitch':''}">${pinned?brandTile(brandPin):''}${brandTile(brandAt)}</div></div>`;
 const foot=`<div class="npFoot">${brandPin===brandAt?'Reference pinned. Pick another name.':pinned?'Reference and candidate · '+esc(brands.items[brandPin].title)+' / '+esc(brands.items[brandAt].title):'Select Compare to pin this name, then choose another.'}${b('open','notes','My notes · Export','','Import or export review')}</div>
 <details id="npStudy"><summary>Name checks and exclusions</summary>
 <p>We chose Pingfist after narrowing 116 ideas to 36 finalists. We checked indexed CurseForge titles for WoW, names without spaces and the proposed commands. None of the 36 names or long aliases turned up in the 171 add-on folders we first reviewed.</p>
 <p>Unindexed projects and commands registered in the game may escape those checks. Pingfist now names the project and its repository. Check the listing URL and command conflicts again before release.</p>
 <div class="npSources">${brands.sources.map(([n,s,a])=>'<div>'+link(n,'https://www.curseforge.com/wow/addons/'+s)+(a?'<code>'+esc(a)+'</code>':'')+'</div>').join('')}</div>
 <p>Leave shared game commands such as /bg alone. ${link('Command directory', 'https://addonstudio.org/wiki/WoW%3ASlash_commands')}</p></details>`;
 return menu+board+foot
}
function brandScroll(y){
 const list=$('#npList'),el=$('.npItem.on');
 if(!list||!el)return;
 if(y!=null)list.scrollTop=y;
 const r=el.getBoundingClientRect(),box=list.getBoundingClientRect();
 if(r.bottom>box.bottom-3)list.scrollTop+=r.bottom-box.bottom+5;
 else if(r.top<box.top+3)list.scrollTop-=box.top-r.top+5
}
function brandRefresh(focus,y){
 const board=sheet.querySelector('article'),scroll=sheet.scrollTop;
 board.innerHTML=brandView();
 brandScroll(y);
 (board.querySelector(focus)||board.querySelector('.npItem.on'))?.focus({preventScroll:true});
 sheet.scrollTop=scroll;
 if(innerWidth<=715&&sheet.scrollTop>60)sheet.scrollTop=0
}
function brandAct(v,el){
 const n=Number(v.match(/\d+$/)?.[0]),k=v.replace(/\d+$/,''),pool=brandPool();
 const pos=$('#npList').scrollTop;
 if(k==='item')brandAt=n;
 if(k==='star'){
  const x=brands.items[n];if(brandStar(x))delete notes.votes[brandVote(x)];else notes.votes[brandVote(x)]=0;
  save()
 }
 if(k==='prev'||k==='next')brandAt=pool[(pool.indexOf(brandAt)+pool.length+(k==='prev'?-1:1))%pool.length];
 if(k==='fav')brandGroup=brandGroup==='fav'?'all':'fav';
 if(k==='pin'){
  if(brandPin===n)brandPin=-1;
  else{
   brandPin=n;
   if(pool.length===1){brandGroup='all';brandAt=(n+1)%brands.items.length}
   else if(brandAt===n)brandAt=pool[(pool.indexOf(n)+1)%pool.length]
  }
 }
 brandRefresh('[data-do=brand][data-val="'+v+'"]',pos)
}
sheet.addEventListener('change',e=>{
 if(e.target.id!=='npGroup')return;
 brandGroup=e.target.value;
 brandAt=brandPool()[0]??0;brandRefresh('#npGroup',0);play('Tap')
});
sheet.addEventListener('input',e=>{
 if(!e.target.hasAttribute('data-np'))return;
 const name=brandNote(brands.items[+e.target.dataset.np]);
 if(e.target.value.trim())notes.notes[name]=e.target.value;else delete notes.notes[name];save()
});
