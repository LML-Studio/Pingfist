'use strict';

// Keep each posture relative to its safe travel area when the stage changes size.
const handsetLayout=(()=>{
 const key='ipeel.layout.v1';
 const initial=()=>({locked:true,open:{x:0,y:0,scale:1},dock:{x:0,y:1,scale:1}});
 const clamp=(n,low,high)=>Math.max(low,Math.min(high,n));
 let value=initial(),drag;
 try{
  const data=JSON.parse(localStorage.getItem(key));
  if(data?.locked===false)value.locked=false;
  for(const kind of ['open','dock'])for(const k of ['x','y','scale']){
   const n=data?.[kind]?.[k];
   if(Number.isFinite(n))value[kind][k]=k==='scale'?clamp(n,.65,1):clamp(n,-1,1);
  }
 }catch{}
 const save=()=>{try{localStorage.setItem(key,JSON.stringify(value))}catch{}};
 function fit(){
  if(mode==='off')return;
  const stage=el('stage'),h=mode==='dock'?339:820,p=value[mode];
  const ratio=Math.max(.1,Math.min(1.14,(stage.clientWidth-44)/430,(stage.clientHeight-8)/h))*p.scale;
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
  p.scale=clamp(Math.round(100*p.scale+step)/100,.65,1);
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
   if(value.locked||mode==='off'||e.ctrlKey||!e.deltaY)return;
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
 el('soundPanel').insertAdjacentHTML('beforebegin',section('Sounds','music','#eb415a'));
 el('partnerPanel').insertAdjacentHTML('beforebegin',section('Post-match','match','#f02e88'));
 opts.querySelector('.transport').insertAdjacentHTML('beforebegin',section('Add-ons','settings','#858ca1'));
 opts.insertAdjacentHTML('afterbegin',section('Phone layout','settings','#627898')+
  '<div class="layoutControls"><button id="layoutState">'+(handsetLayout.locked()?'Unlock layout':'Lock layout')+'</button><button id="layoutReset">Reset position and size</button></div>');
 el('layoutState').onclick=handsetLayout.toggle;
 el('layoutReset').onclick=handsetLayout.reset;
}

function insights(){
 const page=el('page');
 let selected=-1,tab=0,losses=false,source=2,metric=2,selectedGame=0;
 // The preview has independent native totals, local history and a shorter session.
 const fixtures=[
  [0,1,140,4,1,162,90],[2,0,20,1,2,93,50],[1,1,160,8,2,190,150],
  [0,0,40,2,2,127,50],[3,1,180,12,4,220,220],[1,1,180,9,0,220,160],
  [3,0,20,6,4,82,60],[1,0,40,4,2,68,35],[0,1,150,8,2,172,85],[2,1,120,8,4,162,135]
 ];
 const metrics=['RP','K.O.','Deaths','Honor','Rep'];
 const matches=(n,field=selected)=>fixtures.slice(0,n===0?6:fixtures.length).filter(m=>field<0||m[0]===field);
 function results(i){
  if(source===2)return scores[i];
  const rows=matches(source,i);
  return [rows.length,rows.filter(m=>m[1]).length];
 }
 function forecast(){
  const rows=matches(0),winCount=rows.filter(m=>m[1]).length;
  const points=rows.reduce((s,m)=>s+m[2],0),remaining=960;
  // Match the ledger. A rounded mix must still cover every remaining point.
  const fromWins=rows.reduce((s,m)=>s+(m[1]?m[2]:0),0);
  const w=winCount||1,l=rows.length-winCount||1;
  const first=Math.ceil(remaining*rows.length/points);
  let games=first,wins=0;
  for(;games<=first+rows.length;games++){
   wins=Math.round(games*winCount/rows.length);
   if(wins*fromWins*l+(games-wins)*(points-fromWins)*w>=remaining*w*l)break;
  }
  const label=selected<0?'Session':maps[selected];
  return '<button data-next class="rankTile"><span>Next rank · '+(team==='A'?'Knight':'Stone Guard')+'</span><b>~'+games+' battlegrounds</b><span>'+remaining+' RP left · '+wins+' wins / '+(games-wins)+' losses</span><span>'+label+' · '+Math.round(points/rows.length)+' RP per game</span></button>';
 }
 function overview(){
  const [played,won]=selected<0?maps.reduce(([n,w],_,i)=>{const [a,b]=results(i);return [n+a,w+b]},[0,0]):results(selected);
  const rate=won/played*100;
  return '<article><button id="ring" aria-label="Toggle wins and losses" aria-pressed="'+losses+'" style="--rate:'+rate+'%"><b>'+Math.round(losses?100-rate:rate)+'%<small>'+(losses?'lost':'won')+'</small></b></button><div><strong>'+(selected<0?'All battlegrounds':maps[selected])+'</strong><p>'+played+' played</p><b>'+won+' wins</b> · '+(played-won)+' losses</div></article>'+
   forecast()+'<p>Rank projections use your session pace. Draws count as losses. The current match is separate.</p>';
 }
 function mapList(){
  return '<div class="compare">'+maps.map((name,i)=>{
   const [n,w]=results(i);
   return '<button data-maprow="'+i+'" aria-pressed="'+(selected===i)+'"><span>'+name+'</span><strong>'+Math.round(100*w/n)+'%</strong><i style="--rate:'+w/n*100+'%"></i><small>'+w+' wins · '+(n-w)+' losses</small></button>';
  }).join('')+'</div><p>Tap a battleground to filter the report.</p>';
 }
 function rank(){
  const rows=matches(0),points=rows.reduce((s,m)=>s+m[2],0);
  return forecast()+'<div class="compare"><h3>Session pace</h3><p>'+points+' rank points in '+rows.length+' matches</p>'+
   ['Only wins','Only losses'].map((label,i)=>{
    const rounds=rows.filter(m=>m[1]===1-i),avg=rounds.length?rounds.reduce((s,m)=>s+m[2],0)/rounds.length:0;
    return '<div class="pace"><b>'+label+'</b>'+(avg?'<span>'+Math.round(avg)+' RP each</span><strong>~'+Math.ceil(960/avg)+' games</strong>':'<span>No sample</span>')+'</div>';
   }).join('')+'</div><p>Projected from this sample session. Rank points, honor and reputation are tracked separately.</p>';
 }
 function nav(labels,group,active){
  return '<nav>'+labels.map((n,i)=>'<button data-'+group+'="'+i+'" aria-pressed="'+(i===active)+'">'+n+'</button>').join('')+'</nav>';
 }
 function trends(){
  const rows=matches(source),peak=Math.max(...rows.map(m=>m[metric+2]),1);
  const [i,win,rp,k,d,h,r]=rows[selectedGame];
  return nav(metrics,'metric',metric)+'<div class="compare"><h3>'+metrics[metric]+' by result</h3><div class="trends">'+
   rows.map((m,j)=>'<button data-round="'+j+'" aria-label="Match '+(j+1)+' · '+maps[m[0]]+'" aria-pressed="'+(selectedGame===j)+'">'+m[metric+2]+
    '<i style="height:'+Math.max(2,m[metric+2]*105/peak)+'px;background:'+(m[1]?'#167eeb':'#ff8062')+'"></i>'+(m[1]?'W':'L')+'</button>').join('')+
   '</div><div class="pace"><b>'+maps[i]+'</b><span>'+(win?'Win':'Loss')+'</span><strong>+'+rp+' RP</strong></div><p>'+k+' K.O. · '+d+' deaths · '+h+' honor · '+r+' rep</p></div>';
 }
 function paint(){
  page.innerHTML='<div class="pane insights"><small>Sample data · '+(team==='A'?'Alliance':'Horde')+'</small>'+
   nav(['Results','Rank','Trends','Maps'],'report',tab)+nav(['All','WSG','AB','DS','AV'],'field',selected+1)+
   (tab===1?'':nav(tab===2?['Session','iPeel']:['Session','iPeel','Forever'],'source',source))+
   [overview,rank,trends,mapList][tab]()+'</div>';
  if(el('ring'))el('ring').onclick=()=>{losses=!losses;paint();el('ring').focus({preventScroll:true})};
  const controls={report:n=>{tab=n;if(tab===2&&source===2)source=1},field:n=>selected=n-1,maprow:n=>selected=selected===n?-1:n,
   metric:n=>metric=n,source:n=>source=n,round:n=>selectedGame=n,next:()=>tab=tab===1?0:1};
  for(const [key,act] of Object.entries(controls))page.querySelectorAll('[data-'+key+']').forEach(b=>b.onclick=()=>{
   if(key!=='metric')selectedGame=0;
   act(+b.dataset[key]);paint();page.scrollTop=0;
   page.querySelector('[data-'+key+'="'+b.dataset[key]+'"]')?.focus({preventScroll:true});
  });
 }
 paint();
}
