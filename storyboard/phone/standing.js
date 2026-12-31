// Browser-only ledger, shared by EQuestFax and the full tablet. Same inputs as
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

// Synthetic world standings. The four PvP entries come from the tablet fixture,
// so a change of side updates both the names and their drill-downs together.
function sampleEQuestFax(fields){
 const cities=team==='H'?['Orgrimmar','Thunder Bluff','Undercity','Stormwind']:
  ['Stormwind','Ironforge','Darnassus','Undercity'];
 const tiers=['Hated','Hostile','Unfriendly',...standingRanks];
 const thresholds=[-42000,-6000,-3000,...standingPoints];
 const entries=[
  [cities[0],28265],[cities[1],42000],[cities[2],40100],[cities[3],-39550],
  ['Argent Dawn',42000],['Booty Bay',15010],['Ratchet',13999],['Steamwheedle Cartel',15010],
  ['Bloodsail Buccaneers',-42000],['Cenarion Circle',0],['Darkmoon Faire',0],
  ['Thorium Brotherhood',3250],['Gadgetzan',5520],['Ravenholdt',-1130],
  ['Timbermaw Hold',-5950],['The Hydraxian Waterlords',5720]
 ].map(([name,points])=>{
  const tier=thresholds.findLastIndex(n=>points>=n);
  const current=points-thresholds[tier],total=tier===7?0:thresholds[tier+1]-thresholds[tier];
  return {name,standing:tiers[tier],rank:tier+1,toNext:tier===7?0:total-current,nextRank:tiers[tier+1],
   current,total,progress:tier===7?1:current/total};
 });
 fields.forEach((s,i)=>entries.push({...s,field:i}));
 entries.sort((a,b)=>b.rank-a.rank||a.name.localeCompare(b.name,'en'));
 const counts=tiers.map((_,i)=>entries.filter(s=>s.rank===i+1).length);
 const rated=counts.reduce((sum,n)=>sum+n,0);
 const points=counts.reduce((sum,n,i)=>sum+n*i,0);
 const credit=votes=>300+Math.round(550*votes/(7*rated));
 return {tiers,entries,counts,points,score:credit(points),rated,credit};
}

function standingView(){
 const fields=window.sampleReputations();
 const {tiers,entries,counts,points,score,rated,credit}=sampleEQuestFax(fields);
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
 let screen='home',filter=0,offset=0,origin,file;
 const pageSize=7;
 const chevron=symbol('next',18);
 const collections=entries.filter(s=>s.rank<=3).sort((a,b)=>a.rank-b.rank);
 const report=()=>filter==='collections'?collections:filter?entries.filter(s=>s.rank===filter):entries;
 function scoreCard(interactive){
  const bar=tiers.map((_,i)=>'<i data-rank="'+(i+1)+'"></i>').join('');
  return (interactive?'<button data-st="score"':'<div tabindex="-1"')+
   ' class="eqScore"><img src="'+appArt.note+'" alt="">'+symbol('mark',88)+
   '<span>Azeroth credit score</span><strong>'+score+'<small> / 850</small></strong>'+
   '<span class="eqScale" aria-hidden="true">'+bar+'<b style="left:'+((score-300)/550*100)+'%"></b></span>'+
   '<span>Fictional · Private</span>'+(interactive?'<span>How it works '+chevron+'</span></button>':'</div>');
 }
 function navigation(){
  const sections={home:'Report',list:'Factions',pvp:'Battlegrounds'};
  return '<nav class="eqNav" aria-label="EQuestFax">'+Object.entries(sections).map(([key,label])=>
   '<button data-st="'+key+'" aria-pressed="'+(key===screen)+'">'+label+'</button>').join('')+'</nav>';
 }
 function overview(){
  const peak=Math.max(...counts);
  const totals=tiers.map((tier,i)=>
   '<button data-st="tier" data-i="'+(i+1)+'" data-rank="'+(i+1)+'"><span>'+tier+'</span>'+track(counts[i]/peak)+
   '<b>'+counts[i]+'</b>'+chevron+'</button>').reverse().join('');
  const badge=(key,icon,count,label)=>'<button class="eqBadge" data-st="'+key+'">'+symbol(icon,47)+
   '<b>'+count+'</b><span>'+label+'</span>'+chevron+'</button>';
  return scoreCard(true)+'<div class="eqBadges">'+badge('honors','laurel',counts[7],'Exalted')+
    badge('collections','wanted',collections.length,'Debt collectors')+'</div>'+
   '<div class="stPair eqHeading"><b>Standings</b><small>'+rated+' rated · '+(entries.length-rated)+' unrated</small></div>'+
   '<div class="eqCounts">'+totals+'</div><p>Tap a standing to inspect its factions.</p>';
 }
 function scoreInfo(){
  return scoreCard(false)+'<section class="eqNote"><h3>How the score works</h3>'+
   '<p>Each faction gets one vote. Hated starts at 0 points. Each step adds 1, up to 7 for Exalted.</p>'+
   '<div class="stPair"><b>Standing points</b><b>'+points+' / '+7*rated+'</b></div>'+track(points/(7*rated))+
   '<div class="stPair"><b>300 · Hated</b><b>Exalted · 850</b></div>'+
   '<strong>300 + 550 × '+points+' / '+7*rated+' = '+score+'</strong>'+
   '<p>All rated factions count equally. Unrated files and progress within a standing add no points.</p>'+
   '<p>Just for fun. No effect in WoW. EQuestFax shares nothing, even under goblin subpoena.</p></section>'+
   '<button class="eqBack" data-st="return">Back</button>';
 }
 const seal=s=>s.rank===8?'laurel':s.rank<=3?'wanted':null;
 function roster(){
  const list=report(),end=Math.min(offset+pageSize,list.length);
  const title=filter==='collections'?'Debt collectors':filter?tiers[filter-1]:'Factions';
  const hint=filter==='collections'?'Hated, Hostile and Unfriendly. No real debts.':
   filter===8?'Top marks. Even the goblins are impressed.':'Tap a faction to open its file.';
  const rows=list.slice(offset,end).map((s,i)=>
   '<button data-st="file" data-rank="'+(s.rank||0)+'" data-i="'+(offset+i)+'">'+(seal(s)?symbol(seal(s),34):'')+
   '<b>'+esc(s.name)+'</b><span>'+s.standing+(s.code?' · '+s.code:'')+'</span>'+
   '<small>'+(s.rank===8?'Goal reached':s.rank?number(s.current)+' / '+number(s.total):'No reading')+'</small>'+
   chevron+(s.rank?track(s.progress):'')+'</button>').join('');
  return '<div class="stPair eqHeading"><div><b>'+title+'</b><small>'+(offset+1)+' to '+end+' of '+list.length+
   '</small></div>'+(filter?'<button data-st="all">All</button>':'')+'</div>'+
   '<div class="eqList">'+rows+'</div>'+
   (list.length>pageSize?'<div class="stPages"><button data-st="prev" '+(offset?'':'disabled')+'>Previous</button>'+
    '<span>Page '+(1+offset/pageSize)+' of '+Math.ceil(list.length/pageSize)+'</span>'+
    '<button data-st="next" '+(end===list.length?'disabled':'')+'>Next</button></div>':'<p class="eqHint">'+hint+'</p>');
 }
 const comments=[
  'No readable standing. This file stays out of your score.',
  'Your face is on every tavern wall. The bounty is entirely imaginary.',
  'Collections sent a second notice. This one came with an axe.',
  'Your tab is under review. The innkeeper has stopped smiling.',
  'They know your name. The tab still needs a deposit.',
  'You get a nod at the door. The clerk calls that progress.',
  'Your references checked out. Even the one signed in crayon.',
  'They stand when you enter. One more tier and they might clap.',
  'They gave you a standing ovation. Then they named a chair after you.'
 ];
 function factionFile(){
  const s=report()[file],rank=s.rank||0;
  const label=rank===8?'Hall of fame':rank===1?'WANTED':rank&&rank<=3?'Debt collections':'Faction file';
  // The sample uses regular standing thresholds. Preview a single rank gain, leaving the report untouched.
  const projected=rank&&rank<8?credit(points+1):null;
  const ticks=tiers.slice(1).map((_,i)=>'<i data-rank="'+(i+2)+'" class="'+(i+1<rank?'filled':'')+'"></i>').join('');
  return '<div class="eqFile" tabindex="-1" data-rank="'+rank+'">'+symbol(seal(s)||'mark',84)+
   '<strong>'+label+'</strong><h2>'+esc(s.name)+'</h2><p>'+comments[rank]+'</p></div>'+
   '<section class="eqNote" data-rank="'+rank+'"><div class="stPair"><b>'+s.standing+'</b><span>'+
    (rank===8?'Complete':rank?Math.round(s.progress*100)+'%':'No reading')+'</span></div>'+
   (rank?track(s.progress)+'<p>'+(s.toNext?number(s.current)+' / '+number(s.total)+' rep · '+number(s.toNext)+' to '+s.nextRank:'Exalted! They wave first now.')+'</p>':'')+
   (projected?'<div class="stPair eqForecast"><span>Forecast · Azeroth credit score</span><b>'+projected+' (+'+(projected-score)+')</b></div>':'')+
   '<div class="stPair"><span>Standing points</span><b>'+(rank?rank-1+' / 7':'Unrated')+'</b></div>'+
   '<div class="eqVotes" aria-hidden="true">'+ticks+'</div></section>'+
   (s.code?'<button class="stTablet" data-st="open" data-i="'+s.field+'">'+maps[s.field]+' · PvP details '+chevron+'</button>':'')+
   '<button class="eqBack" data-st="return">Back</button>';
 }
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
   fields.map(card).join('')+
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
  const views={home:overview,score:scoreInfo,list:roster,file:factionFile,pvp:summary};
  el('title').textContent=detail?'Faction details':'EQuestFax';
  const s=fields[field];
  root.dataset.screen=detail?'field':screen;
  root.dataset.detail=String(detail);
  root.innerHTML='<small class="stSample">Sample data · '+teams+'</small>'+
   (detail?nav(fields.map(f=>f.code),'field',field,'Battleground')+card(s,field)+nav(tabs,'tab',tab,'View')+[progress,forecast,history][tab](s):views[screen]())+
   (!detail&&['home','list','pvp'].includes(screen)?navigation():'');
  const panel=root.querySelector('.eqFile');
  if(panel)panel.style.backgroundImage='url("'+appArt.files+'")';
  if(focus)root.querySelector(focus)?.focus({preventScroll:true});
 }
 function resetView(){milestone=older=selected=0}
 function moveTo(index){
  field=(index+fields.length)%fields.length;
  scenario=1;
  resetView();
 }
 function turn(direction){
  const next=offset+direction*pageSize;
  if(next>=0&&next<report().length)offset=next;
  draw('[data-st="file"]');
 }
 root.goBack=()=>{
  if(detail){
   detail=false;
   draw(screen==='file'?'[data-st="open"]':'[data-area="'+fields[field].code+'"]');
  }else if(screen==='file'){
   screen='list';
   draw('[data-st="file"][data-i="'+file+'"]');
  }else if(screen!=='home'){
   screen='home';
   draw(origin);
  }else return false;
  return true;
 };
 root.onclick=e=>{
  const b=e.target.closest('[data-st]');
  if(!b||!root.isConnected||!root.contains(b))return;
  const key=b.dataset.st,i=Number(b.dataset.i);
  let focus='[data-st="'+key+'"]'+(Number.isFinite(i)?'[data-i="'+i+'"]':'');
  switch(key){
   case 'return':return root.goBack();
   case 'score':case 'pvp':
    origin=focus;screen=key;focus=key==='score'?'.eqScore':'[data-st="goal"][aria-pressed="true"]';break;
   case 'home':screen='home';focus='[data-st="score"]';break;
   case 'honors':case 'collections':case 'tier':case 'list':case 'all':
    origin=key==='all'?'[data-st="list"]':focus;screen='list';offset=0;
    filter=key==='collections'?key:key==='honors'?8:i||0;
    focus='[data-st="file"]';break;
   case 'next':case 'prev':return turn(key==='next'?1:-1);
   case 'file':file=i;screen='file';focus='.eqFile';break;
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
  const b=e.target.closest('[data-st="cycle"],[data-st="file"]');
  if(!b||!e.isPrimary||e.button)return;
  start=[e.clientX,e.clientY];b.setPointerCapture(e.pointerId);
 };
 root.onpointercancel=root.onlostpointercapture=()=>{start=null};
 root.onpointerup=e=>{
  if(!start||!e.isPrimary)return;
  const dx=e.clientX-start[0],dy=e.clientY-start[1];
  start=null;
  if(Math.abs(dx)<root.getBoundingClientRect().width*.125||Math.abs(dx)<=Math.abs(dy))return;
  if(screen==='list')return turn(dx<0?1:-1);
  moveTo(field+(dx<0?1:-1));
  draw('[data-st="cycle"]');
 };
 draw();
}
