'use strict';

// Keep each posture relative to its safe travel area when the stage changes size.
const handsetLayout=(()=>{
 const key='ipeel.layout.v1';
 // Leave automatic scales unset so a narrow viewport can still use its full width.
 const initial=()=>({locked:true,pocketSize:1,open:{x:0,y:0},dock:{x:0,y:1}});
 const scaleFor=p=>p.scale??(matchMedia('(max-width:700px)').matches?1:.85);
 const clamp=(n,low,high)=>Math.max(low,Math.min(high,n));
 let value=initial(),drag;
 try{
  const data=JSON.parse(localStorage.getItem(key));
  if(data?.locked===false)value.locked=false;
  for(const kind of ['open','dock'])for(const k of ['x','y','scale']){
   const n=data?.[kind]?.[k];
   // Earlier builds wrote the factory 1 even when the user never resized.
   if(k==='scale'&&n===1&&!data.pocketSize)continue;
   if(Number.isFinite(n))value[kind][k]=k==='scale'?clamp(n,.65,1):clamp(n,-1,1);
  }
 }catch{}
 const save=()=>{try{localStorage.setItem(key,JSON.stringify(value))}catch{}};
 function fit(){
  if(mode==='off')return;
  const stage=el('stage'),h=mode==='dock'?410:820,p=value[mode];
  const ratio=Math.max(.1,Math.min(1.14,(stage.clientWidth-44)/430,(stage.clientHeight-8)/h))*scaleFor(p);
  const width=430*ratio,height=h*ratio;
  const dx=Math.max(0,(stage.clientWidth-width-40)/2),dy=Math.max(0,(stage.clientHeight-height-8)/2);
  const frame=el('fit');
  frame.style.cssText='width:'+width+'px;height:'+height+'px;transform:translate('+dx*p.x+'px,'+dy*(p.y-(mode==='dock'?1:0))+'px)';
  phone.style.transform='scale('+ratio+')';
  return {dx,dy};
 }
 function update(){
  const button=el('layoutLock');
  const label=value.locked?'Unlock layout':'Lock layout';
  button.title=label+' · Drag the status bar and use the wheel while unlocked';
  button.setAttribute('aria-label',label);
  button.setAttribute('aria-pressed',String(!value.locked));
  button.innerHTML='<svg viewBox="0 0 20 22" width="16" height="17" aria-hidden="true"><path d="M5 10V7a5 5 0 1 1 10 0'+(value.locked?'v3':'')+'" stroke="currentColor" stroke-width="2.3" fill="none"/><rect x="2" y="9" width="16" height="12" rx="3" fill="currentColor"/></svg>';
  el('head').classList.toggle('unlocked',!value.locked);
  if(el('layoutState'))el('layoutState').textContent=value.locked?'Unlock layout':'Lock layout';
  save();
 }
 function toggle(){
  value.locked=!value.locked;
  update();
  toast(value.locked?'Layout locked':'Drag the status bar · Scroll to resize');
 }
 function resize(step){
  const p=value[mode];
  p.scale=clamp(Math.round(100*scaleFor(p)+step)/100,.65,1);
  save();fit();toast((mode==='dock'?'Dock':'Phone')+' · '+Math.round(p.scale*100)+'%');
 }
 function init(){
  const head=el('head'),lock=el('layoutLock');
  lock.onclick=toggle;
  head.onpointerdown=e=>{
   if(value.locked||!e.isPrimary||e.button||mode==='off'||e.target.closest('#layoutLock'))return;
   drag={...fit(),...value[mode],startX:e.clientX,startY:e.clientY,id:e.pointerId,mode};
   head.setPointerCapture(drag.id);
  };
  head.onpointermove=e=>{
   if(!drag||drag.id!==e.pointerId||mode!==drag.mode||value.locked)return;
   if(drag.dx)value[mode].x=clamp(drag.x+(e.clientX-drag.startX)/drag.dx,-1,1);
   if(drag.dy)value[mode].y=clamp(drag.y+(e.clientY-drag.startY)/drag.dy,-1,1);
   fit();
  };
  head.onlostpointercapture=()=>{if(drag)save();drag=null};
  phone.addEventListener('wheel',e=>{
   if(value.locked||mode==='off'||e.ctrlKey||!e.deltaY||e.target.closest('#page'))return;
   e.preventDefault();resize(e.deltaY<0?5:-5);
  },{passive:false});
  lock.onkeydown=e=>{
   if(value.locked||mode==='off')return;
   const p=value[mode];
   if(['-','+','='].includes(e.key))resize(e.key==='-'?-5:5);
   else if(['ArrowDown','ArrowUp','ArrowLeft','ArrowRight'].includes(e.key)){
    const axis=['ArrowDown','ArrowUp'].includes(e.key)?'y':'x';
    p[axis]=clamp(p[axis]+(['ArrowDown','ArrowRight'].includes(e.key)?.2:-.2),-1,1);save();fit();
   }else return;
   e.preventDefault();
  };
  update();
 }
 return {fit,init,toggle,locked:()=>value.locked,reset(){value=initial();update();fit()}};
})();

function decorateSettings(page){
 const opts=page.querySelector('.options');
 const icon=(key,color)=>'<i class="settingMark" style="background:'+color+'">'+symbol(key,19)+'</i>';
 const section=(name,key,color)=>'<h3>'+icon(key,color)+name+'</h3>';
 const h=opts.querySelectorAll('h3');
 h[0].insertAdjacentHTML('afterbegin',icon('photos','#1977de'));
 h[1].insertAdjacentHTML('afterbegin',icon('call','#0baa68'));
 el('soundPanel').insertAdjacentHTML('beforebegin',section('Sounds','sounds','#eb415a'));
 el('soundPanel').insertAdjacentHTML('afterend','<div class="layoutControls"><button data-app="music">'+
  '<span>'+symbol('music',24)+' SpotiFight · Separate music controls</span></button></div>');
 el('partnerPanel').insertAdjacentHTML('beforebegin',section('Post-match','match','#f02e88'));
 opts.querySelector('.transport').insertAdjacentHTML('beforebegin',section('Add-ons','settings','#858ca1'));
 opts.insertAdjacentHTML('afterbegin',section('Phone layout','settings','#627898')+
  '<div class="layoutControls"><button id="layoutState">'+(handsetLayout.locked()?'Unlock layout':'Lock layout')+'</button><button id="layoutReset">Reset position and size</button></div>');
 el('layoutState').onclick=handsetLayout.toggle;
 el('layoutReset').onclick=handsetLayout.reset;
 if(nameIndex===peelIndex){
  opts.insertAdjacentHTML('beforeend',section('Startup','power','#976914')+
   '<div class="layoutControls" id="bootOptions"><label>Show startup<input type="checkbox" role="switch" id="showStartup"></label>'+
   '<label>Peel lock<input type="checkbox" role="switch" id="peelLock"></label>'+
   '<button id="replayBoot">Replay startup</button><button id="showCase">View back</button></div>'+
   '<p>Reduced motion skips automatic startup and the Peel lock. You can still replay them here.</p>');
  el('showStartup').checked=showStartup;
  el('peelLock').checked=peelLock;
  el('peelLock').disabled=!showStartup;
  el('showStartup').onchange=e=>{
   showStartup=e.target.checked;el('peelLock').disabled=!showStartup;save();
  };
  el('peelLock').onchange=e=>{peelLock=e.target.checked;save()};
  el('replayBoot').onclick=()=>startup(el('gesture'));
  el('showCase').onclick=()=>previewDevice('back',el('gesture'));
 }
}

function insights(){
 const page=el('page');
 let selected=-1,tab=0,losses=false,source=2,metric=1,selectedGame=0,detail=false,compare=false;
 const {rows,summary,pace,spread,keys,codes,remaining,nextRank,photo,chips,objectives}=pvpSample();
 const fieldName=()=>maps[selected]||'All battlegrounds';
 function forecast(){
  const p=pace(selected);
  return '<button data-next class="rankTile"><span>'+symbol('regalia',18)+' Next rank · '+nextRank+
   '<i>'+symbol('next',15)+'</i></span><b>~'+p.matches+' battlegrounds</b>'+
   '<span>'+remaining+' RP left · '+p.wins+' wins / '+p.losses+' losses</span>'+
   '<i class="pvGauge"><i></i></i><span>'+(maps[selected]||'Session')+' · '+Math.round(p.average)+' RP per game</span></button>';
 }
 function overview(){
  const {played,won,lost,k,d,honor,rep,minutes,hk,kd,rate}=summary(source,selected);
  const ribbon=source===2?'<small>Tap the ring for losses</small>':'<span class="pvRibbon">'+rows(source,selected).slice(-8).map((r,i,a)=>
   '<button data-pick="'+(played-a.length+i)+'" class="'+(r.win?'won':'lost')+'" aria-label="View '+maps[r.map]+' '+(r.win?'win':'loss')+'">'+(r.win?'W':'L')+'</button>').join('')+'</span>';
  const cells=source===2?{'K.O.':k,Deaths:d,'K/D':kd,HKs:hk}:detail?{HKs:hk,Rep:rep,Time:minutes+'m','Honor/h':Math.round(honor*60/minutes)}:{'K.O.':k,Deaths:d,'K/D':kd,Honor:honor};
  return '<article><button id="ring" aria-label="Toggle wins and losses" aria-pressed="'+losses+'" style="--rate:'+rate+'%"><b>'+
   (losses?100-rate:rate).toFixed(1)+'%<small>'+(losses?'lost':'won')+'</small></b></button>'+
   '<div><strong>'+fieldName()+'</strong><p>'+played+' played</p><b>'+won+' wins</b> · '+lost+' losses'+ribbon+'</div></article>'+
   (source===2?'<div class="pvKpi">'+chips(cells)+'</div>':'<button data-details class="pvKpi" aria-label="Switch performance metrics" aria-pressed="'+detail+'">'+chips(cells)+'</button>')+
   forecast()+'<p>'+(source===2?'Session pace estimates rank.':'Last '+Math.min(8,rows(source,selected).length)+' · Tap W/L for details.')+' Draws count as losses.</p>'+
   '<button id="openTablet">'+symbol('stats',22)+' Open full PvP report '+symbol('next',17)+'</button>';
 }
 function mapList(){
  const s=summary(source,selected);
  const cells=source===2&&selected>=0?objectives[selected]:source===2?{HKs:s.hk,Deaths:s.d,'K/D':s.kd}:{'Best K.O.':s.best,'Win streak':s.streak,'Honor/h':Math.round(s.honor*60/s.minutes)};
  return '<div class="compare pvMaps">'+maps.map((name,i)=>{
   const {played,won,lost,rate}=summary(source,i);
   return '<button data-maprow="'+i+'" aria-pressed="'+(selected===i)+'">'+photo(i)+'<span>'+name+'</span><strong>'+rate.toFixed(1)+'%</strong><i style="--rate:'+rate+'%"></i><small>'+played+' played · '+won+' wins · '+lost+' losses</small></button>';
  }).join('')+'</div><div class="pvKpi">'+chips(cells)+'</div><p>Tap a battleground to filter the report.</p>';
 }
 function rank(){
  const p=pace(selected);
  const card=forecast();
  if(compare)return card+'<div class="compare"><h3>Estimated BGs by win rate</h3><div class="pvScenarios"><span>Field</span><span>100%</span><span>50%</span><span>0%</span></div>'+
    maps.map((name,i)=>'<button class="pvScenarios" data-scenario="'+i+'" aria-label="Session pace for '+name+'"><b>'+codes[i]+'</b>'+[1,.5,0].map(r=>'<span>'+spread(i,r)+'</span>').join('')+'</button>').join('')+
    '<p>Estimates use this sample log. A tilde marks assumed RP gains.</p><button data-compare>Back to session pace</button></div>';
  return card+'<div class="compare"><h3>Session pace</h3><p>'+p.points+' rank points in '+p.played+' matches</p>'+
   '<div class="pvSplit" style="--rate:'+p.rate+'%"></div><p>'+p.won+' wins · '+p.lost+' losses · ~'+p.time+' min in play</p>'+
   ['Only wins','Only losses'].map((label,i)=>{
    const avg=i?p.defeat:p.victory;
    return '<div class="pace"><b>'+label+'</b>'+(avg?'<span>'+Math.round(avg)+' RP each</span><strong>~'+Math.ceil(remaining/avg)+' games</strong>':'<span>No sample</span>')+'</div>';
   }).join('')+'</div><button data-compare>Compare rank scenarios</button>';
 }
 function nav(labels,group,active){
  return '<nav>'+labels.map((n,i)=>'<button data-'+group+'="'+i+'" aria-pressed="'+(i===active)+'">'+n+'</button>').join('')+'</nav>';
 }
 function trends(){
  const list=rows(source,selected),peak=Math.max(...list.map(m=>m[keys[metric]]),1);
  const r=list[selectedGame];
  return nav(['RP','K.O.','Deaths','Honor','Rep'],'metric',metric)+'<div class="compare"><div class="trends">'+
   list.map((m,j)=>'<button data-round="'+j+'" aria-label="Match '+(j+1)+' · '+maps[m.map]+'" aria-pressed="'+(selectedGame===j)+'">'+m[keys[metric]]+
    '<i style="height:'+Math.max(2,m[keys[metric]]*96/peak)+'px;background:'+(m.win?'#55eed1':'#ff8c9e')+'"></i>'+(m.win?'W':'L')+'</button>').join('')+
   '</div><div class="pace"><b>'+maps[r.map]+'</b><span>'+(r.win?'Win':'Loss')+'</span><strong>+'+r.rp+' RP</strong></div><div class="pvKpi">'+
   chips({'K.O.':r.k,Deaths:r.d,Honor:r.honor,Rep:r.rep})+'</div></div>';
 }
 function paint(){
  page.innerHTML='<div class="pane insights"><small>Sample data · '+(team==='A'?'Alliance':'Horde')+'</small>'+
   nav(['Results','Rank','Trends','Maps'],'report',tab)+nav(['All','WSG','AB','DS','AV'],'field',selected+1)+
   (tab===1?'':nav(tab===2?['Session','iPeel']:['Session','iPeel','Forever'],'source',source))+
   [overview,rank,trends,mapList][tab]()+'</div>';
  if(el('ring'))el('ring').onclick=()=>{losses=!losses;paint();el('ring').focus({preventScroll:true})};
  if(el('openTablet'))el('openTablet').onclick=()=>window.openTablet('board',codes[selected],source);
  const controls={report:n=>{tab=n;if(tab===2&&source===2)source=1},field:n=>selected=n-1,maprow:n=>selected=selected===n?-1:n,
   metric:n=>metric=n,source:n=>source=n,round:n=>selectedGame=n,next:()=>tab=tab===1?0:1,
   details:()=>detail=!detail,pick:n=>{tab=2;selectedGame=n},compare:()=>compare=!compare,scenario:n=>selected=n};
  for(const [key,act] of Object.entries(controls))page.querySelectorAll('[data-'+key+']').forEach(b=>b.onclick=()=>{
   if(key!=='metric')selectedGame=0;
   if(key!=='compare')compare=false;
   act(+b.dataset[key]);paint();page.scrollTop=0;
   (page.querySelector('[data-'+key+'="'+b.dataset[key]+'"]')||page.querySelector('[data-report][aria-pressed=true]'))?.focus({preventScroll:true});
  });
 }
 paint();
}
