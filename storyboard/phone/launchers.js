'use strict';
// Browser design study. The catalog contains public examples and original illustrations.
// It does not inspect installed add-ons, call third-party code or dispatch game input.
const launcherView=(()=>{
 const catalog=[
  ['dbm','DBM','Deadly Boss Mods','Settings'],
  ['atlasloot','AtlasLoot','AtlasLoot','Browse','Favorites','Options'],
  ['auctionator','Auctionator','Auctionator','Shopping'],
  ['details','Details!','Details!','Meter'],
  ['questie','Questie','Questie','Quests'],
  ['tomtom','TomTom','TomTom','Waypoints'],
  ['bagnon','Bagnon','Bagnon','Bags'],
  ['plater','Plater','Plater','Nameplates'],
  ['gathermate','GatherMate2','GatherMate 2','Tracking'],
  ['prat','Prat','Prat','Chat'],
  ['leatrix','Leatrix Plus','Leatrix Plus'],
  ['wuber','Wuber','Wuber','Ride','Drive']
 ].map(([id,name,title,main,right,shift])=>({id,name,title,main,right,shift,icon:id==='leatrix'?null:id}));
 const icons={
  dbm:['#ff8662','#dc1436',
    '<g fill="none" stroke="#ffdddd" stroke-width="3" stroke-linecap="round"><path d="M15 17q-5 4-5 12M49 17q5 4 5 12"/><path d="M20 20q-4 4-4 9M44 20q4 4 4 9"/></g><circle cx="32" cy="47" r="6" fill="#ffe49a"/><path fill="#fff" d="M29 15a3 3 0 0 1 6 0v2q9 2 10 15 0 8 6 11v2H13v-2q6-3 6-11 1-13 10-15Z"/><path fill="#e53840" d="M30 22h4l-1 12h-2Z"/><circle cx="32" cy="38" r="1.9" fill="#e53840"/>'],
  atlasloot:['#bf92ff','#6533d8',
    '<path fill="#412078" d="M8 27q0-11 11-11h26q11 0 11 11v23H8Z"/><path fill="#feb441" d="M8 27q0-11 11-11h26q11 0 11 11v4H8ZM8 34h48v16H8Z"/><path fill="#e06235" d="M19 19h26v11H19ZM19 35h26v12H19Z"/><path fill="#ffe388" d="M8 28h48v3H8ZM8 47h48v3H8Z"/><path fill="#fff1b5" d="m32 22 10 10-10 11-10-11Z"/><path fill="#9651e0" d="m32 26 6 6-6 7-6-7Z"/><path fill="#fff" d="m46 6 2 7 7 2-7 2-2 7-2-7-7-2 7-2Z"/>'],
  auctionator:['#ffcb57','#ef6b13',
    '<circle cx="43" cy="38" r="14" fill="#ffc937" stroke="#fff199" stroke-width="3"/><path d="m43 30 5 8-5 8-5-8Z" fill="#eb8b16"/><g transform="rotate(-42 28 28)"><rect x="8" y="26" width="29" height="7" rx="3" fill="#6a3439"/><rect x="27" y="16" width="16" height="28" rx="3" fill="#703645"/><path stroke="white" stroke-width="5" stroke-linecap="round" d="M27 17h16m-16 25h16"/><path stroke="#b96b4c" stroke-width="3" d="M29 21v17"/></g>'],
  details:['#4a64a2','#13233f',
    '<rect x="11" y="32" width="10" height="19" rx="3" fill="#60e7e7"/><rect x="27" y="24" width="10" height="27" rx="3" fill="#b192ff"/><rect x="43" y="15" width="10" height="36" rx="3" fill="#ff8fb4"/><path d="M9 26 25 13l8 3 9-7" stroke="#fff" fill="none" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>'],
  questie:['#fff0a7','#ffb221',
    '<path d="M13 53V25L26 10h20l6 7v35Z" fill="#dc8417" opacity=".44"/><path d="M28 13q4-6 10 0l-3 25h-5Z" stroke="#6b3615" fill="#6b3615" stroke-width="4"/><circle cx="32" cy="47" r="5" fill="#6b3615"/><path fill="#fff" d="m47 10 1 5 5 2-5 1-1 5-2-5-5-1 5-2Z"/>'],
  tomtom:['#3adcb2','#09787f',
    '<circle cx="32" cy="32" r="23" fill="#fff"/><circle cx="32" cy="32" r="18" fill="#d6f5ee" stroke="#16bcb4"/><path d="m32 32 17-17-11 23-12-12 23-11Z" fill="#fb524d"/><path d="m15 49 11-23 12 12Z" fill="#124263"/><circle cx="32" cy="32" r="3" fill="#fff"/>'],
  bagnon:['#4ed69a','#00714e',
    '<path d="M22 19Q22 2 42 10v9" fill="none" stroke="#16524d" stroke-width="5"/><path d="M12 29Q12 15 28 15h8q16 0 16 14v19q0 6-8 6H20q-8 0-8-6Z" fill="#fff0ae"/><path d="M10 31q0-15 15-15h14q15 0 15 15v3H10Z" fill="#dc873c"/><path d="M12 32h40v3H12Z" fill="#8e5533"/><path stroke="#6a4636" stroke-width="6" d="M21 24v19m22-19v19"/><path stroke="#ffe372" stroke-width="7" d="M21 34v5m22-5v5"/>'],
  plater:['#258df4','#2247c8',
    '<g fill="#102b59"><rect x="8" y="13" width="48" height="14" rx="7"/><rect x="8" y="35" width="48" height="14" rx="7"/></g><rect x="11" y="16" width="38" height="8" rx="4" fill="#67f9b2"/><rect x="11" y="38" width="24" height="8" rx="4" fill="#ff829d"/><path d="m43 44 13 9-6 1-1 5Z" fill="#fff"/>'],
  gathermate:['#bade58','#278b47',
    '<path d="M32 55C-3 49 5 20 14 20q23 5 18 35Z" fill="#f9fac0"/><path d="M32 48Q23 11 54 9q9 34-22 39Z" fill="#b7fbbe"/><path stroke="#127744" stroke-width="3" d="M30 57q3-16 16-34M31 54 17 34" fill="none" stroke-linecap="round"/><path d="m19 7 2 5 5 2-5 2-2 5-2-5-5-2 5-2Z" fill="#fff"/>'],
  prat:['#879bff','#5740d9',
    '<path d="M23 22h20q12 0 12 13v2q0 9-6 12l2 7-12-5H27Z" fill="#bfc7ff"/><path d="M10 24q0-12 12-12h12q14 0 14 13v3q0 12-12 12h-9l-13 6 1-9q-5-3-5-13Z" fill="white"/><path stroke="#665ed7" stroke-width="4" stroke-linecap="round" d="M21 26h.1m7.5 0h.1m7.5 0h.1"/>'],
  wuber:['#303848','#050509',
    '<path d="m12 18 9 29 11-26 11 26 9-29" fill="none" stroke="white" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>']
 };
 const line=(d,size=22)=>'<svg aria-hidden="true" viewBox="0 0 24 24" width="'+size+'" height="'+size+'" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="'+d+'"/></svg>';
 const search=line('M17 17l4 4M3 11a8 8 0 1 0 16 0a8 8 0 0 0-16 0',19);
 const cross=line('M6 6l12 12M6 18 18 6',20);
 const hand=line('M8 12V4a1.5 1.5 0 1 1 3 0v8-3a1.5 1.5 0 1 1 3 0v3-2a1.5 1.5 0 1 1 3 0v3-2a1.5 1.5 0 1 1 3 0v5q0 6-6 6H12q-3 0-5-3l-4-6a2 2 0 0 1 3-1l2 2Z',24);
 const xml=s=>String(s??'').replace(/[&<>"']/g,k=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[k]));
 const cleanLabel=t=>typeof t==='string'?t.replace(/\|c[0-9a-f]{8}|\|r/ig,'').replace(/[\p{Cf}\p{Cc}]/gu,'').replaceAll(String.fromCharCode(8212),'-').trim().slice(0,80):'';
 // Input is display data only. Unknown icons become initials. No URL, command or
 // code provided by an entry can be executed or resolved over the network.
 function sampleEntries(entries,wuber){
  const used=new Set(),out=[];
  for(const raw of entries){
   if(!raw||typeof raw!=='object')continue;
   const id=cleanLabel(raw.id).toLowerCase();
   if(!/^[a-z0-9_-]+$/.test(id)||used.has(id)||(id==='wuber'&&!wuber))continue;
   const sample=catalog.find(x=>x.id===id);
   const name=cleanLabel(raw.name)||cleanLabel(raw.title)||id;
   const title=cleanLabel(raw.title)||name;
   const icon=typeof raw.icon==='string'&&Object.hasOwn(icons,raw.icon)?raw.icon:null;
   used.add(id);
   out.push({...sample,id,name,title,icon});
  }
  return out;
 }
 const initials=item=>item.name.split(/\s+/).slice(0,2).map(s=>Array.from(s)[0]).join('').toUpperCase();
 function badge(item){
  const graphic=icons[item.icon];
  const [c1,c2,shape]=graphic||['#73869f','#354961',''];
  const mark=graphic?'<svg viewBox="0 0 64 64">'+shape+'</svg>':xml(initials(item));
  return '<span aria-hidden="true" class="lxIcon" data-art="'+(graphic?'original':'fallback')+'" style="--lxA:'+c1+';--lxB:'+c2+'">'+mark+'</span>';
 }
 const settings={
  dbm:['Boss warnings','Countdown bars','Special alerts'],
  questie:['Quest markers','Completed quests','Level range'],
  plater:['Health bars','Class colors','Cast bars'],
  gathermate:['Herbs','Ore','Fishing pools'],
  prat:['Timestamps','Class colors','Channel names'],
  atlasloot:['Item levels','Compact list','Show source']
 };
 const goods={
  atlasloot:[['Moonlit clasp','Neck','Tower Keep',54],['Tideglass ring','Finger','Coral Vault',58],['Obsidian crest','Shield','Ember Hall',62],
             ['Stormcaller','Staff','Sky Spire',67],['Cloudwalkers','Feet','Gale Pass',65],['Dawnthread','Cloak','Sunwell Gate',70]],
  auctionator:[['Silk cloth',6],['Mithril bar',31],['Rune thread',48]],
  bagnon:[['Bandages',12,4,9],['Potions',5,2,3],['Food',8,0,24]],
  tomtom:[['North watch','45, 28',120,-25],['Crossroads','50, 54',31,180],['South camp','43, 79',214,200]]
 };
 const fights=[
  {name:'Storm tower',time:'1:32',damage:[87,77,56],healing:[34,95,64]},
  {name:'South gate',time:'2:45',damage:[111,97,146],healing:[50,129,93]}
 ];
 const combatants=[['Vesper','Shadow Bolt','Healthstone'],['Lyra','Smite','Flash Heal'],['Sable','Lightning Bolt','Chain Heal']];
 const cue=(key,body,title='',cls='')=>'<button type="button" data-lx="'+key+'" class="'+cls+'"'+(title?' aria-label="'+xml(title)+'"':'')+'>'+body+'</button>';
 const itemGlyphs={
  atlasloot:['M12 3 3 10l9 11 9-11Z M3 10h18M8 10l4 11 4-11','M4 12a8 8 0 1 0 16 0 8 8 0 1 0-16 0M6 7h12M8 4l4 4L16 4','M4 6 12 3l8 3v6q0 5-8 9-8-4-8-9Z',
    'M3 21 15 9 M15 3h6v6l-6 3-3-3Z','M13 3h7v16H4v-5l9-4ZM5 16h15','M12 3 6 6 3 20h18L18 6ZM8 18l2-7m4 0 2 7'],
  auctionator:['M5 3h14v18H5ZM8 8h8M8 12h8M8 16h8','M2 16 6 8h12l4 8Zm4-8 3 8m5 0 4-8','M6 4h12M6 20h12M8 5v14m8-14v14M8 8l8 3-8 3 8 2'],
  bagnon:['M3 14 14 3q7-2 7 6L10 21q-9 2-7-7ZM8 10l6 6m-3-9 6 6','M8 3h8M10 4v5a6 6 0 1 0 4 0V4M6 14h12','M12 7q11-5 8 7t-8 5q-7 6-8-5T12 7ZM12 7q0-5 5-5'],
  tomtom:Array(3).fill('M12 22Q4 14 4 9a8 8 0 1 1 16 0q0 5-8 13ZM9 9a3 3 0 1 1 6 0a3 3 0 1 1-6 0')
 };
 const itemMark=(id,i,selected)=>'<span class="lxGem g'+i%3+'">'+line(selected?'M4 12l5 5 11-11':itemGlyphs[id][i])+'</span>';
 const pinned=line('m12 2 3.1 6.4L22 9.5l-5 5 1.2 7-6.2-3.4-6.2 3.4 1.2-7-5-5 6.9-1.1Z');

 // The desktop remounts on page turns. Keep only simulated add-on choices for
 // this document's lifetime, with a fresh search and closed preview each time.
 const toggles=new Map(),favorites=new Set([0]),selected=new Map();
 const enabled=(id,i)=>toggles.get(id+i)??(id==='dbm'||i!==1);
 const silver=value=>value<100?value+'s':Math.floor(value/100)+'g '+value%100+'s';
 function launcherView({wuber=false,entries=catalog}={}){
  const apps=sampleEntries(Array.isArray(entries)?entries:catalog,wuber);
  const page=document.createElement('section');
  page.className='launcherPage';
  page.setAttribute('aria-label','Minimap shortcuts');
  page.innerHTML='<div class="lxLanding"><div class="lxHeader"><strong>Minimap</strong><span aria-live="polite"></span></div>'+
   '<label class="lxSearch" data-no-page>'+search+'<input type="search" aria-label="Find an add-on" placeholder="Search add-ons" autocomplete="off" maxlength="80" spellcheck="false"></label>'+
   '<div class="launcherGrid"></div><div class="lxEmpty" hidden><b>No add-ons found</b>Try another name.'+cue('clear','Clear search')+'</div>'+
   '<div class="lxHint">'+hand+'<div><strong>Tap to open</strong><small>Hold or right-click for more actions.</small></div></div></div>'+
   '<div class="lxSheet" role="dialog" aria-label="Preview" data-no-page hidden></div>';
  const q=s=>page.querySelector(s);
  const input=q('input'),grid=q('.launcherGrid'),sheet=q('.lxSheet'),landing=q('.lxLanding');
  let active,mode,source,drag,spoken='',held=false;
  let deadline=0,tick,external=false;
  function display(){
   const query=input.value.trim().toLowerCase();
   const visible=apps.filter(a=>[a.id,a.name,a.title,a.icon?'':initials(a)].join(' ').toLowerCase().includes(query));
   q('.lxHeader span').textContent=visible.length+(visible.length===1?' demo app':' demo apps');
   q('.lxEmpty').hidden=!!visible.length;
   grid.hidden=!visible.length;
   grid.toggleAttribute('data-no-page',visible.length>12);
   grid.innerHTML=visible.map(a=>{
    const hints=[a.title,a.right?'Right-click for '+a.right:'',a.shift?'Shift-click for '+a.shift:''].filter(Boolean);
    return '<button type="button" data-launcher="'+a.id+'" aria-label="'+xml(a.name)+'" title="'+xml(hints.join(' · '))+'">'+badge(a)+'<span class="lxName">'+xml(a.name).replace(/([a-z])(?=[A-Z])/g,'$1<wbr>')+'</span></button>';
   }).join('');
   grid.scrollTop=0;
  }
  function timerPreview(){
   const n=deadline?remaining():8,running=deadline&&n>0,warn=enabled('dbm',0),bars=enabled('dbm',1),alerts=enabled('dbm',2);
   const title=warn?'Storm burst':'Boss warnings off';
   const caption=running?(alerts?(n<=3?'Move out!':'Watch your feet'):'Special alerts off'):(deadline?'Rehearsal complete':'8-second rehearsal');
   return '<div class="lxRehearsal" data-urgent="'+(running&&alerts&&n<=3)+'"><div class="lxReadout">'+
    '<b>'+title+'</b><span>'+caption+'</span></div><strong>'+String(n).padStart(2,'0')+'</strong>'+
    (bars?'<span class="lxTrack"><i style="width:'+n*12.5+'%"></i></span>':'')+'</div>';
  }
  function remaining(){
   return Math.max(0,Math.ceil((deadline-Date.now())/1000));
  }
  function scheduleTick(){
   clearTimeout(tick);
   if(!remaining())return;
   tick=setTimeout(()=>{
    const out=q('.lxTimer');
    if(!out?.getClientRects().length){deadline=0;return}
    out.innerHTML=timerPreview();
    if(remaining())scheduleTick();
    else{
     deadline=0;
     q('[data-lx=test]').textContent='Run again';
     q('.lxResult').textContent='Demo finished.';
    }
   },Math.max(25,(deadline-Date.now())%1000+4));
  }
  function example(id){
   const [first,second,third]=[0,1,2].map(i=>enabled(id,i));
   if(id==='dbm')return '<div class="lxTimer">'+timerPreview()+'</div>'+cue('test',remaining()?'Stop rehearsal':'Test alerts','','lxPrimary');
   if(id==='atlasloot')return '<p>Choose which item details appear in Browse and Favorites.</p>';
   let output='';
   if(id==='prat')output=(first?'[12:45] ':'')+(third?'[Party] ':'')+'<b'+(second?' class="lxPriest"':'')+'>Lyra</b>  Need a dispel!';
   if(id==='plater')output='<b'+(second?' class="lxPriest"':'')+'>Lyra, priest</b>'+
    (first?'<span class="lxHealth">76%</span>':'')+(third?'<span class="lxCast">Flash Heal</span>':'');
   if(id==='questie')output=(first?'<b class="lxMarker">!</b> ':'')+(third?'[57] ':'')+'Guard the pass'+
    (second?'<br><small>✓ Cleared the way</small>':'');
   if(id==='gathermate')output=(first?'<span>'+line('M5 18Q0 5 20 3 21 20 5 18L15 8M5 18l-3 4',18)+' Herbs</span>':'')+
    (second?'<span>◆ Ore</span>':'')+(third?'<span>≈ Fishing</span>':'');
   return '<div class="lxExample">'+(output||'No tracking markers')+'</div><p>Sample view · Tap a switch to compare.</p>';
  }
  function preferences(id){
   return '<div class="lxRows lxSettings">'+settings[id].map((name,i)=>{
    const on=enabled(id,i);
    return '<button type="button" data-lx="switch'+i+'" role="switch" aria-checked="'+on+'"><span>'+name+'</span><i></i></button>';
   }).join('')+'</div>'+example(id);
  }
  function itemInfo(id,i){
   if(i==null)return '<p>Tap a row to inspect a sample '+({auctionator:'listing',bagnon:'item',tomtom:'waypoint'})[id]+'.</p>';
   const [name,a,b,c]=goods[id][i];
   if(id==='auctionator'){
    const count=selected.get('quantity')||1;
    const step=(key,n,limit,title)=>'<button type="button" data-lx="'+key+'" aria-label="'+title+'"'+(count===limit?' disabled':'')+'>'+n+'</button>';
    return '<div class="lxQuantity"><span><small>Stack cost</small><strong>'+silver(count*a)+'</strong></span>'+
     step('less','−',1,'One fewer')+'<b>'+count+'</b>'+step('more','+',20,'One more')+'</div><p>Sample prices · No purchase.</p>';
   }
   if(id==='bagnon')return '<div class="lxInventory">'+[['In bags',a],['In bank',b],['On alts',c]].map(([label,n])=>
    '<span><b>'+n+'</b><small>'+label+'</small></span>').join('')+'</div><p>'+name+' across characters · '+(a+b+c)+' total</p>';
   return '<div class="lxCompass"><span style="transform:rotate('+c+'deg)">'+line('m12 3 8 17-8-4-8 4Z',32)+'</span>'+
    '<div><strong>'+name+'</strong><small>'+b+' yd · '+a+'</small></div>'+cue('clearPin','Clear','Clear waypoint')+'</div>';
  }
  function items(id){
   const atlas=id==='atlasloot',raid=selected.get('raid'),compact=atlas&&enabled(id,1);
   const rows=goods[id].map(([name,primary,origin,level],i)=>{
    const on=atlas?favorites.has(i):selected.get(id)===i;
    if(mode==='Favorites'&&!on)return '';
    if(atlas&&mode==='Browse'&&(i>=3)!==!!raid)return '';
    const detail=atlas?[enabled(id,0)?'Lv. '+level:'',primary,enabled(id,2)?origin:''].filter(Boolean).join(' · '):
     id==='auctionator'?silver(primary)+' each':id==='bagnon'?primary+' in bags':primary;
    const label=(atlas?(on?'Remove from favorites':'Add to favorites'):'Select')+' · '+name;
    return cue('item'+i,itemMark(id,i,!atlas&&on)+'<span><strong>'+name+'</strong><small>'+detail+'</small></span>'+
     (atlas?pinned:''),label,on?'picked':'');
   }).join('');
   const picker=atlas&&mode==='Browse'?cue('lootset','<strong>'+(raid?'Raids':'Dungeons')+'</strong><span>Show '+(raid?'dungeons':'raids')+' '+line('m9 6 6 6-6 6',17)+'</span>','','lxNext'):'';
   const list=rows?'<div class="lxRows lxItems'+(compact?' lxCompact':'')+'">'+rows+'</div>':'';
   const note=rows?(mode==='Favorites'?(favorites.size>3?'Scroll to see all '+favorites.size+' favorites.':'Tap a star to remove an item.'):'Star an item to keep it in Favorites.'):'No favorites yet. Open Browse to star an item.';
   return picker+list+(atlas?'<p>'+note+'</p>':itemInfo(id,selected.get(id)));
  }
  function meters(){
   const heals=!!selected.get('details'),fight=fights[selected.get('fight')||0];
   const values=heals?fight.healing:fight.damage,total=values.reduce((a,b)=>a+b,0);
   const ranked=values.map((n,i)=>({n,i})).sort((a,b)=>b.n-a.n);
   const player=selected.get('actor')??ranked[0].i;
   const rows=ranked.map(({n,i})=>'<button type="button" data-lx="actor'+i+'" aria-pressed="'+(player===i)+'" style="--lxValue:'+
    n/ranked[0].n*100+'%"><b>'+combatants[i][0]+'</b><span>'+n+'k</span></button>').join('');
   return cue('encounter','<strong>'+fight.name+' · '+fight.time+'</strong><span>Next fight '+line('m9 6 6 6-6 6',17)+'</span>','','lxNext')+
    '<div class="lxMeter">'+rows+'</div><div class="lxBreakdown"><b>'+combatants[player][0]+' · '+Math.round(values[player]/total*100)+
    '% of '+(heals?'healing':'damage')+'</b><small>Top ability · '+combatants[player][heals?2:1]+'</small></div>'+
    cue('meter',heals?'Show damage':'Show healing','','lxPrimary');
  }
  function ridePanel(){
   const driver=mode==='Drive';
   const route=driver?['South harbor','Market gate']:['Market gate','South harbor'];
   if(!external)return '<div class="lxRoute"><div><i></i>'+route[0]+'</div><div><i></i>'+route[1]+'</div></div>'+
    cue('trip','Preview Wuber '+mode+' '+line('M7 17 17 7M7 7h10v10',19),'Preview Wuber '+mode,'lxPrimary')+
    '<p>See the switch to Wuber. This sample sends no request.</p>';
   return '<section class="lxExternal"><div class="lxRouteMap"><svg aria-hidden="true" viewBox="0 0 320 110">'+
    '<path stroke="#3b5775" stroke-width="16" fill="none" d="m-5 81 195-40 31-60M185 124 360 84M-10 5 240 125M75-15l32 147M264-19l-10 150"/>'+
    '<path stroke="#92ffe2" stroke-linecap="round" stroke-width="5" fill="none" d="M34 73 136 53 216 94 256 85 260 25"/>'+
    '<circle fill="#1d354a" stroke="#92ffe2" stroke-width="5" r="9" cx="'+(driver?260:34)+'" cy="'+(driver?25:73)+'"/>'+
    '<rect fill="#fff" width="13" height="13" rx="2" x="'+(driver?28:254)+'" y="'+(driver?67:19)+'"/></svg></div>'+
    '<div><b>Wuber · '+(driver?'Driver':'Rider')+' preview</b><small>'+route.join(' → ')+'</small></div></section>'+
    cue('trip','Return to Pingfist','','lxPrimary')+'<p>Simulated handoff · No request sent.</p>';
  }
  function panel(a){
   if(!a.main)return '<div class="lxMissing">'+line('M12 3a9 9 0 1 0 0 18 9 9 0 1 0 0-18M12 11v6M12 7v.3',42)+
    '<strong>Shortcut unavailable</strong><p>This sample has no compatible launcher. Use the add-on’s own controls.</p></div>';
   if(a.id==='wuber')return ridePanel();
   if(a.id==='details')return meters();
   if(mode==='Options'||!goods[a.id])return preferences(a.id);
   return items(a.id);
  }
  function render(focusKey='close'){
   const a=active;
   const actions=[a.main,a.right,a.shift].filter(Boolean);
   const controls=actions.length>1?'<div class="lxModes">'+actions.map((title,i)=>'<button type="button" data-lx="mode'+i+'" aria-pressed="'+(mode===title)+'">'+title+'</button>').join('')+'</div>':'';
   let tip=a.id==='wuber'?'Handoff demo':a.main?'In-phone demo':'Practice preview';
   if(a.right)tip+=' · Right-click for '+a.right;
   if(a.shift)tip+=' · Shift-click for '+a.shift;
   sheet.dataset.mode=mode;
   sheet.dataset.id=a.id;
   sheet.dataset.surface=external?'handoff':a.main?'phone':'unavailable';
   sheet.setAttribute('aria-label',a.title+' · '+mode);
   sheet.innerHTML='<div class="lxTop">'+badge(a)+'<div><strong>'+xml(a.title)+'</strong><small>'+mode+'</small></div>'+
    cue('close',cross,'Close preview','lxClose')+'</div>'+controls+'<div class="lxContent">'+panel(a)+'</div>'+
    '<div class="lxResult" role="status">'+xml(spoken)+'</div><small class="lxHelp">'+tip+'</small>';
   (q('[data-lx="'+focusKey+'"]')||q('[data-lx="close"]')).focus({preventScroll:true});
   const focused=q('[data-lx="'+focusKey+'"]');
   if(focused?.closest('.lxItems'))focused.scrollIntoView({block:'nearest'});
   scheduleTick();
  }
  function stop(){
   if(drag)clearTimeout(drag.timer);
   drag=null;
  }
  function launch(tile,gesture='main'){
   stop();
   if(!sheet.hidden||!grid.contains(tile))return;
   const a=apps.find(x=>x.id===tile.dataset.launcher);
   if(!a)return;
   active=a;source=tile;external=false;
   mode=a[gesture]||a.main||'No action';
   spoken=a.main&&!a[gesture]?'No extra shortcut in this preview.':'';
   landing.inert=true;sheet.hidden=false;
   render();
  }
  function close(){
   stop();clearTimeout(tick);deadline=0;external=false;sheet.hidden=true;sheet.replaceChildren();
   landing.inert=false;source?.focus({preventScroll:true});
  }
  function respond(key){
   if(key==='close'){close();return}
   const id=active.id,i=Number(key.at(-1));
   spoken='';
   if(key.startsWith('mode')){mode=[active.main,active.right,active.shift][i];external=false}
   else if(key.startsWith('switch'))toggles.set(id+i,!enabled(id,i));
   else if(key==='test')deadline=remaining()?0:Date.now()+8000;
   else if(key==='lootset')selected.set('raid',!selected.get('raid'));
   else if(key==='less'||key==='more')selected.set('quantity',Math.max(1,Math.min(20,(selected.get('quantity')||1)+(key==='less'?-1:1))));
   else if(key==='clearPin'){key='item'+selected.get(id);selected.delete(id)}
   else if(key==='encounter')selected.set('fight',selected.get('fight')?0:1);
   else if(key.startsWith('actor'))selected.set('actor',i);
   else if(key.startsWith('item')){
    if(id==='atlasloot'){
     if(favorites.has(i))favorites.delete(i);else favorites.add(i);
     spoken=favorites.has(i)?'Added to Favorites.':'Removed from Favorites.';
     if(mode==='Favorites')key='mode1';
    }else{
     selected.set(id,i);
     spoken=goods[id][i][0]+' selected.';
    }
   }else if(key==='meter')selected.set(id,!selected.get(id));
   else if(key==='trip')external=!external;
   render(key);
  }
  input.addEventListener('input',display);
  // Some touch devices synthesize a click on whichever sheet control appears
  // under a held finger. The next fresh press or keyboard action is deliberate.
  page.addEventListener('pointerdown',()=>{held=false},true);
  page.addEventListener('touchend',e=>{
   if(held&&e.cancelable)e.preventDefault();
  },{capture:true,passive:false});
  page.addEventListener('click',e=>{
   if(held&&e.detail){held=false;e.preventDefault();e.stopPropagation();return}
   const tile=e.target.closest('[data-launcher]'),key=e.target.closest('[data-lx]')?.dataset.lx;
   if(tile)launch(tile,e.shiftKey?'shift':'main');
   else if(key==='clear'){input.value='';display();input.focus()}
   else if(key&&active)respond(key);
  });
  page.addEventListener('contextmenu',e=>{
   const tile=e.target.closest('[data-launcher]');
   if(!tile)return;
   if(e.pointerType==='touch')held=true;
   e.preventDefault();launch(tile,'right');
  });
  page.addEventListener('keydown',e=>{
   held=false;
   const tile=e.target.closest('[data-launcher]');
   if(e.key==='Escape'){
    if(!sheet.hidden)close();
    else if(input.value){input.value='';display();input.focus()}
    else return;
    e.preventDefault();e.stopPropagation();
   }else if(tile&&(e.key==='ContextMenu'||(e.shiftKey&&e.key==='F10'))){
    e.preventDefault();launch(tile,'right');
   }else if(tile&&e.shiftKey&&e.key==='Enter'){
    e.preventDefault();if(!e.repeat)launch(tile,'shift');
   }else if(e.target===input&&e.key==='Enter'){
    e.preventDefault();q('[data-launcher]')?.focus();
   }
  });
  // Allow a horizontal page turn to win over the hold gesture. No pointer capture
  // here since page navigation belongs to the phone.
  grid.addEventListener('pointerdown',e=>{
   stop();
   const tile=e.target.closest('[data-launcher]');
   if(!tile||e.button||!e.isPrimary)return;
   drag={x:e.clientX,y:e.clientY,id:e.pointerId,timer:setTimeout(()=>{
    if(page.isConnected&&tile.getClientRects().length&&!document.hidden){held=true;launch(tile,'right')}
    else stop();
   },550)};
  });
  page.addEventListener('pointermove',e=>{
   if(drag?.id===e.pointerId&&Math.hypot(e.clientX-drag.x,e.clientY-drag.y)>8)stop();
  });
  for(const type of ['pointerup','pointercancel','pointerleave','lostpointercapture'])page.addEventListener(type,stop);
  display();
  return page;
 }
 return launcherView;
})();
