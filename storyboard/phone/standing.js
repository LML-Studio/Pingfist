// Browser-only ledger, shared by Factions and the full tablet. Same inputs as
// tests/factions.lua, newest first. An unmatched faction is a gap, not zero.
const standingRanks=['Neutral','Friendly','Honored','Revered','Exalted'];
const standingPoints=[0,3000,9000,21000,42000];
function standingGames(left,sum,n){
 return left===0?0:sum&&n?Math.ceil(left*n/sum):null;
}
window.sampleReputations=function(){
 const rounds=[
  [[245,1],[450,1],[0,0]],
  [[255,1,998],[330,1,866],[0,0,730],...Array.from({length:17},(_,j)=>{
   const i=21-j;
   return [i===19?null:i%3===0?50:225,i%3===0?2:1,870+i];
  })],
  [[null,1],[240,1]],
  [[0,1]]
 ];
 return ['WSG','AB','DS','AV'].map((code,i)=>{
  const points=[36035,16500,4200,42000][i];
  const step=standingPoints.findLastIndex(x=>x<=points),rank=step+4;
  const remaining=42000-points,toNext=(standingPoints[step+1]??42000)-points;
  const current=points-standingPoints[step],total=current+toNext;
  const rows=rounds[i].map(([gain,result,seconds],j)=>({
   win:result===1,draw:result===2,gain,other:i===1&&gain===null,seconds,ended:1800096000-j*4000
  }));
  const plans=[true,null,false].map(side=>{
   const sample=rows.filter(r=>r.gain!==null&&(side===null||r.win===side));
   const n=sample.length,sum=sample.reduce((a,r)=>a+r.gain,0);
   return {n,sum,gain:n?sum/n:null,next:standingGames(toNext,sum,n),exalted:standingGames(remaining,sum,n),
    timed:sample.filter(r=>r.seconds).length,seconds:sample.reduce((a,r)=>a+(r.seconds||0),0)};
  });
  const [win,all,loss]=plans;
  return {code,name:phFactions[team==='H'?1:0][i],rank,standing:standingRanks[step],nextRank:standingRanks[step+1]||'Exalted',
   current,total,remaining,toNext,progress:remaining?current/total:1,rows,plans,played:rows.length,
   gainV:win.gain,gainD:loss.gain,gain:all.gain,n:all.n,w:win.n,l:loss.n,sumV:win.sum,sumD:loss.sum,sum:all.sum,
   v:win.exalted,d:loss.exalted,mixed:all.exalted};
 });
};

function standingView(){
 const fields=window.sampleReputations();
 const root=document.createElement('section');
 root.className='standing';
 el('page').replaceChildren(root);
 const tabs=['Progress','Forecast','History'];
 const scenarios=['Wins only','My pace','Losses only'];
 const number=n=>n.toLocaleString('en-US',{maximumFractionDigits:1});
 const average=n=>n===null?'N/A':number(n);
 const games=n=>n===null?'N/A':n===0?'Done':'~'+number(n)+(n===1?' BG':' BGs');
 const duration=s=>s>=3600?Math.floor(s/3600)+'h '+Math.floor(s/60)%60+'m':Math.floor(s/60)+':'+String(s%60).padStart(2,'0');
 const track=ratio=>'<i class="stTrack" aria-hidden="true"><i style="width:'+ratio*100+'%"></i></i>';
 const teams=team==='H'?'Horde':'Alliance';
 let goal=0,field=map,detail=false,tab=0,scenario=1,older=0,selected=0,milestone=0;
 function nav(labels,key,current,label){
  return '<nav aria-label="'+label+'">'+labels.map((n,i)=>'<button data-st="'+key+'" data-i="'+i+'" aria-pressed="'+(i===current)+'">'+n+'</button>').join('')+'</nav>';
 }
 function card(s,i){
  const target=goal?s.remaining:s.toNext;
  const progress=goal?1-s.remaining/42000:s.progress;
  const image=streetScene({map:i,index:[5,2,0,9][i],owner:'N'});
  const status=s.remaining?number(s.current)+' / '+number(s.total)+' rep':'Goal reached';
  const estimate=goal?s.mixed:s.plans[1].next;
  return '<button class="stCard" data-st="'+(detail?'cycle':'open')+'" data-i="'+i+'" data-area="'+s.code+'"'+
   (detail?' title="Swipe to compare fields or tap for '+tabs[(tab+1)%3]+'"':'')+'>'+
   image+'<b>'+maps[i]+'</b><span>'+s.name+'</span><span class="stPair"><strong>'+s.standing+
   (!detail&&target?' · '+number(target)+' rep left':'')+'</strong><b>'+(detail?status:games(estimate))+'</b></span>'+
   (detail?'':track(progress))+'</button>';
 }
 function summary(){
  return nav(['Next standing','Exalted'],'goal',goal,'Overview goal')+
   fields.map(card).join('')+'<p>Tap a field for gains and estimates.</p>'+
   '<button class="stTablet" data-st="tablet">Open full PvP report '+symbol('next',17)+'</button>';
 }
 function progress(s){
  const target=milestone?standingRanks[milestone]:goal?'Exalted':s.nextRank;
  const threshold=milestone?standingPoints[milestone]:42000;
  const remaining=Math.max(0,s.remaining-42000+threshold);
  const fraction=milestone||goal?1-remaining/threshold:s.progress;
  const needed=goal||milestone?remaining:s.toNext;
  const complete=!s.remaining&&!milestone;
  const amount=standingGames(needed,s.sum,s.n);
  const steps=standingPoints.slice(1).map((limit,i)=>{
   const gap=Math.max(0,s.remaining-42000+limit);
   const fill=Math.max(0,1-gap/(limit-standingPoints[i]));
   return '<button data-st="step" data-i="'+(i+1)+'" aria-pressed="'+(milestone===i+1)+'" class="'+(gap?'':'stDone')+'"><span>'+standingRanks[i+1]+'</span>'+
    track(fill)+'<strong>'+(gap?number(gap):'Done')+'</strong></button>';
  }).join('');
  return '<button class="stProgress" data-st="toggle"><span class="stDial" style="--fraction:'+fraction*100+'%"><span><b>'+Math.round(fraction*100)+'%</b>'+
   (goal||milestone?'Overall':'This tier')+'</span></span><span><strong>'+(complete?'EXALTED':'To '+target)+'</strong>'+
   '<b>'+(complete?'Complete':games(amount))+'</b><span>'+number(needed)+' rep left</span><em>'+(milestone?'Reset goal':'Change goal')+'</em></span></button>'+
   '<div class="stRows"><div class="stPair"><b>Road to Exalted</b><small>Rep left</small></div>'+steps+'</div>'+
   '<p>'+(s.remaining?s.n+' of '+s.played+' BGs measured · '+average(s.gain)+' rep / BG':'Exalted! No more games needed.')+'</p>'+
   (s.remaining?'<p>Tap a standing to see the full journey.</p>':'');
 }
 function forecast(s){
  const plan=s.plans[scenario],peak=Math.max(s.gainV||0,s.gainD||0,1);
  function target(name,n,points){
   const timed=n&&plan.timed;
   return '<div><strong>'+name+'</strong><b>'+games(n)+'</b><span>'+number(points)+' rep left</span>'+
    (timed?'<small>~'+duration(Math.ceil(n*plan.seconds/plan.timed))+' in BGs</small>':'')+'</div>';
  }
  const charts=s.plans.map((p,i)=>'<button data-st="pace" data-i="'+i+'" aria-pressed="'+(i===scenario)+'"><span>'+['Wins','My pace','Losses'][i]+'</span>'+
   track(p.gain/peak)+'<strong>'+average(p.gain)+'</strong><span>'+p.n+'</span></button>').join('');
  let hint=s.n+' of '+s.played+' BGs measured · '+average(s.gain)+' rep / BG';
  if(!s.remaining)hint='Exalted! No more games needed.';
  else if(!plan.n)hint='Need a '+(scenario===0?'win':'loss')+' with readable gains.';
  else if(!plan.sum)hint='This pace earns no reputation.';
  else if(plan.timed)hint=plan.timed+' timed · '+duration(Math.ceil(plan.seconds/plan.timed))+' per BG, queue excluded';
  return '<div class="stTargets" data-pace="'+scenario+'">'+(s.rank<7?target(s.nextRank,plan.next,s.toNext)+target('Exalted',plan.exalted,s.remaining):
   target('Exalted',plan.exalted,s.remaining)+'<div><strong>Rep per BG</strong><b>'+average(plan.gain)+'</b><span>'+plan.n+' measured</span></div>')+'</div>'+
   nav(scenarios,'scenario',scenario,'Forecast scenario')+
   '<div class="stRows stPaces"><div class="stPair"><b>Rep per BG</b><small>Sample</small></div>'+charts+'</div>'+
   '<p>'+hint+'</p><p>'+s.n+' of '+s.played+' measured · Draws count as losses.</p>';
 }
 function history(){
  const s=fields[field],rows=s.rows.slice(older,older+8),n=rows.length;
  const high=Math.max(...s.rows.map(r=>r.gain),1);
  const chart=rows.map((r,j)=>{
   const outcome=r.draw?'Draw (loss)':r.win?'Victory':'Defeat';
   const value=r.gain===null?'?':number(r.gain);
   return '<button data-st="round" data-i="'+j+'" aria-label="Game '+(s.played-older-j)+', '+outcome+', '+(r.gain===null?'no reading':value+' rep')+
    '" aria-pressed="'+(j===selected)+'" class="'+(r.win?'stWin':'stLoss')+'"><b>'+value+'</b><i style="height:'+(r.gain===null?31:Math.max(3,84*r.gain/high))+
    'px"'+(r.gain===null?' class="stGap"':'')+'></i>'+(r.win?'W':'L')+'</button>';
  }).reverse().join('');
  const r=rows[selected],gain=r.gain===null?(r.other?'Other faction':'Gain unknown'):'+'+number(r.gain)+' rep';
  const stamp=new Date(r.ended*1000).toLocaleString('en-GB',{day:'2-digit',month:'short',hour:'2-digit',minute:'2-digit',timeZone:'UTC'});
  return '<div class="stPair"><b>Reputation earned</b><small>'+s.n+' of '+s.played+' measured</small></div>'+
   '<div class="stHistory">'+chart+'</div><div class="stPages">'+
   (older+n<s.played?'<button data-st="older">Older</button>':'<span></span>')+
   '<span>'+(s.played-older-n+1)+' to '+(s.played-older)+' of '+s.played+'</span>'+
   (older?'<button data-st="newer">Newer</button>':'<span></span>')+'</div>'+
   '<div class="stReceipt '+(r.win?'stWin':'stLoss')+'"><strong>'+(r.draw?'Draw (loss)':r.win?'Victory':'Defeat')+'</strong>'+
   '<time>'+stamp+'</time><b>'+gain+'</b><span>'+(r.seconds?duration(r.seconds):'N/A')+'</span></div><p>Tap a result. ? = no matching reading</p>';
 }
 function draw(focus){
  el('title').textContent=detail?'Faction details':'Factions';
  const s=fields[field];
  root.dataset.detail=String(detail);
  root.innerHTML='<small class="stSample">Sample data · '+teams+'</small>'+
   (detail?nav(fields.map(f=>f.code),'field',field,'Battleground')+card(s,field)+nav(tabs,'tab',tab,'View')+[progress,forecast,history][tab](s):summary());
  if(focus)root.querySelector(focus)?.focus({preventScroll:true});
 }
 function resetView(){milestone=older=selected=0}
 function moveTo(index){
  field=(index+fields.length)%fields.length;
  scenario=1;
  resetView();
 }
 root.goBack=()=>{
  if(!detail)return false;
  detail=false;
  draw('[data-area="'+fields[field].code+'"]');
  return true;
 };
 root.onclick=e=>{
  const b=e.target.closest('[data-st]');
  if(!b||!root.isConnected||!root.contains(b))return;
  const key=b.dataset.st,i=Number(b.dataset.i);
  let focus='[data-st="'+key+'"]'+(Number.isFinite(i)?'[data-i="'+i+'"]':'');
  switch(key){
   case 'open': detail=true;moveTo(i);tab=0;focus='[data-st="tab"][aria-pressed="true"]';break;
   case 'field':moveTo(i);break;
   case 'goal':goal=i;break;
   case 'cycle':tab=(tab+1)%3;resetView();break;
   case 'tab':tab=i;resetView();break;
   case 'toggle':if(milestone)milestone=0;else goal=1-goal;break;
   case 'step':milestone=milestone===i?0:i;break;
   case 'pace':case 'scenario':scenario=i;break;
   case 'round':selected=i;break;
   case 'older':case 'newer':
    older+=key==='older'?8:-8;selected=0;
    focus='[data-st="round"][aria-pressed="true"]';break;
   case 'tablet':return window.openTablet('rep',fields[field].code);
  }
  draw(focus);
 };
 let start;
 root.onpointerdown=e=>{
  const b=e.target.closest('[data-st="cycle"]');
  if(!b||!e.isPrimary||e.button)return;
  start=[e.clientX,e.clientY];b.setPointerCapture(e.pointerId);
 };
 root.onpointercancel=()=>{start=null};
 root.onpointerup=e=>{
  if(!start||!e.isPrimary)return;
  const dx=e.clientX-start[0],dy=e.clientY-start[1];
  start=null;
  if(Math.abs(dx)<root.getBoundingClientRect().width*.125||Math.abs(dx)<=Math.abs(dy))return;
  moveTo(field+(dx<0?1:-1));
  draw('[data-st="cycle"]');
 };
 draw();
}
