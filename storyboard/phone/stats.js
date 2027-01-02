'use strict';

// Reloading the demo restores the initial synthetic session. Never read
// character files or reuse a saved identity from another phone feature.
let statsSample='active';
function setStatsSample(value){
 statsSample=value;
 if(el('statsSample'))el('statsSample').value=value;
}
// Only the storyboard owns sample scores. Both sizes use the same source,
// field order, recorded session, rank arithmetic and per-game drill-down.
function pvpSample(){
 const codes=['WSG','AB','DS','AV'],remaining=960,nextRank=team==='A'?'Knight':'Stone Guard';
 const keys=['k','d','honor','rep','rp'];
 const objectives=[
  {'Flags captured':16,'Flags returned':10},
  {'Bases assaulted':23,'Bases defended':37},
  {'Bases assaulted':15,'Bases defended':22,'Flags captured':9},
  {'Towers captured':20,'Towers defended':8}
 ];
 const log=[
  [3,0,20,6,4,82,60],[1,0,40,null,2,68,35],[0,1,150,0,2,172,85],[2,1,120,null,4,162,135],
  [0,1,140,4,1,162,90],[2,0,20,1,2,93,50],[1,1,160,8,2,190,150],
  [0,0,40,2,2,127,50],[3,1,180,12,4,220,220],[1,1,180,9,0,220,160]
 ].map(([map,win,rp,k,d,honor,rep],i)=>({map,win,rp,k,d,honor,rep,hk:10+(k??2)+i,minutes:9+i,i,
  date:'Jan '+(i<4?'14':'15')+' · '+(10+(i<4?i:i-4))+':15'}));
 const rows=(scope,field=-1)=>(scope===0?(statsSample==='active'?log.slice(-6):[]):log).filter(m=>field<0||m.map===field);
 const resetSession=()=>{if(statsSample==='active')setStatsSample('login')};
 const limited=statsSample==='short';
 const games=limited?[[2,1],[1,0],[1,1],[1,1]]:scores;
 const native=limited?[[8,3,21],[4,1,19],[1,2,17],[6,0,22]]:[[286,98,1680],[220,87,1230],[169,62,987],[113,103,1840]];
 const ratio=(k,d)=>k==null||d==null?'N/A':d?(k/d).toFixed(2):k?'Clean':'N/A';
 function summary(scope,field=-1){
  let played=0,won=0,k=0,d=0,hk=0,honor=0,rep=0,minutes=0,best=0,streak=0,run=0;
  let knownKO=0,pairedDeaths=0;
  if(scope===2){
   games.forEach(([n,w],i)=>{
    if(field>=0&&i!==field)return;
    played+=n;won+=w;k+=native[i][0];d+=native[i][1];hk+=native[i][2];
   });
   knownKO=played;pairedDeaths=d;
  }else for(const row of rows(scope,field)){
   played++;won+=row.win;d+=row.d;hk+=row.hk;honor+=row.honor;rep+=row.rep;minutes+=row.minutes;
   if(row.k!==null){knownKO++;k+=row.k;pairedDeaths+=row.d;best=Math.max(best,row.k)}
   run=row.win?run+1:0;streak=Math.max(streak,run);
  }
  return {played,won,lost:played-won,k,d,hk,honor,rep,minutes,best,streak,knownKO,knownDeaths:played,
   kd:knownKO?ratio(k,pairedDeaths):'N/A',rate:played?100*won/played:null};
 }
 function pace(field){
  const {played,won,lost,minutes,rate}=summary(0,field);
  if(!played)return {played,won,lost,points:0,rate,matches:null,wins:0,losses:0,average:null,time:0,victory:null,defeat:null};
  const points=rows(0,field).reduce((a,r)=>a+r.rp,0);
  const fromWins=rows(0,field).reduce((a,r)=>a+r.win*r.rp,0);
  const w=won||1,l=lost||1;
  // Match the ledger. The rounded split still has to reach the target.
  const first=Math.ceil(remaining*played/points);
  let matches=first,wins=0;
  for(;matches<=first+played;matches++){
   wins=Math.round(matches*won/played);
   if(wins*fromWins*l+(matches-wins)*(points-fromWins)*w>=remaining*w*l)break;
  }
  return {played,won,lost,points,rate,matches,wins,losses:matches-wins,average:points/played,
   time:Math.ceil(minutes*matches/played),victory:fromWins/w,defeat:(points-fromWins)/l};
 }
 function spread(field,rate){
  const games=rows(1,field);
  const gain=win=>{
   const m=games.filter(r=>r.win===win);
   return m.length?m.reduce((a,r)=>a+r.rp,0)/m.length:0;
  };
  const w=gain(1),l=gain(0);
  const estimate=(rate>0&&!w)||(rate<1&&!l);
  if(estimate&&field===3)return 'N/A';
  const count=(v,d)=>Math.ceil(remaining/(rate*(w||v)+(1-rate)*(l||d)));
  const low=count(150,35),high=count(100,25);
  return (estimate?'~':'')+low+(low!==high?'-'+high:'');
 }
 const chips=parts=>Object.entries(parts).map(([k,v])=>'<span><b>'+v+'</b><small>'+k+'</small></span>').join('');
 const photo=i=>'<span class="pvPhoto"><img alt="" src="'+cityArt('Atlas/'+codes[i]+[6,3,1,10][i])+'"></span>';
 const strongest=field=>summary(2,field).played>=summary(1,field).played?2:1;
 return {rows,summary,pace,spread,keys,codes,remaining,nextRank,photo,chips,objectives,ratio,strongest,resetSession};
}

// The same 1, 2, 5 tick ladder as the phone. No readings means no axis.
function pvpAxis(values){
 const measured=values.filter(Number.isFinite);
 if(!measured.length)return null;
 const peak=Math.max(...measured);
 let step=1;
 while(peak>4*step){
  if(peak<=8*step){step*=2;break}
  if(peak<=20*step){step*=5;break}
  step*=10;
 }
 const count=Math.max(1,Math.ceil(peak/step));
 return {step,count,top:step*count};
}

function insights(){
 const root=document.createElement('section');
 root.className='insights';
 root.setAttribute('aria-label','Sample PvP Stats');
 el('page').replaceChildren(root);
 const {rows,summary,pace,spread,keys,codes,remaining,nextRank,objectives,photo,strongest}=pvpSample();
 const tabs=['Results','Rank','Trends','Maps'],sources=['Session','iPeel','Forever'];
 const descriptions=['This session since login or reset','Saved across logins','Character totals'];
 const sourceIcons=['Session','Source','History'],measures=['K.O.','Deaths','Honor','Rep','RP'];
 const icon=(key,size=26)=>'<img alt="" width="'+size+'" height="'+size+'" src="'+cityArt('Stats/'+key)+'">';
 const arrow=symbol('next',16);
 const action=(key,label,glyph)=>'<button class="psAction" '+key+'>'+icon(glyph,30)+label+arrow+'</button>';
 const pressed=value=>' aria-pressed="'+value+'"';
 const split=rate=>'<i class="psTrack" style="--rate:'+(rate??0)+'%;'+(rate===null?'--rest:var(--psLine);':'')+'"></i>';
 const pct=value=>value===null?'N/A':value.toFixed(1)+'%';
 const clock=minutes=>minutes>=60?Math.floor(minutes/60)+'h'+minutes%60+'m':minutes+'m';
 const summaryText=s=>s.played+' played · '+s.won+' W · '+s.lost+' L';
 const token=(key,value)=>'[data-'+key+'="'+value+'"]';
 root.style.setProperty('--arena','url("'+cityArt('Stats/Arena')+'")');
 root.style.setProperty('--ribbon','url("'+cityArt('Stats/Ribbon')+'")');
 root.style.setProperty('--aurora','url("'+cityArt('Tablet/Aurora')+'")');
 let field=-1,tab=location.hash.toLowerCase()==='#trends'?2:0,preferred=null,source,drawer='';
 let losses=false,detail=false,compare=false,metric=0,offset=0,picked=null;
 function filters(){
  const filter=(key,art,label,value)=>'<button data-picker="'+key+'" data-active="'+value+'" aria-expanded="'+(drawer===key)+'">'+icon(art)+label+arrow+'</button>';
  return '<div class="psFilters">'+filter('field','Filter',codes[field]||'All',field+1)+
   (tab===1?'':filter('source',sourceIcons[source],sources[source],source))+'</div>';
 }
 function choices(){
  const place=drawer==='field';
  const options=place?['All',...codes].map((name,i)=>[i,name,maps[i-1]||'All battlegrounds',i?photo(i-1):icon('Maps',40)]):
   (tab===2?[1,0]:[1,2,0]).map(i=>[i,sources[i],descriptions[i],icon(sourceIcons[i],40)]);
  return '<div class="psChoices">'+
   '<div class="psArena">'+icon(place?'Maps':'Settings',44)+'<div><b>'+(place?'Select a battleground':'Character')+'</b><span>'+
   (place?'Field':'iPeel · Saved across logins')+'</span></div></div>'+
   options.map(([i,name,description,badge])=>{
    const active=i===(place?field+1:source);
    return '<button data-'+drawer+'="'+i+'"'+pressed(active)+'>'+badge+'<span><b>'+name+'</b><small>'+description+'</small></span>'+
     (active?'<i></i>':arrow)+'</button>';
   }).join('')+
   (!place&&tab===2?'<p>Forever provides totals only.</p>':'')+'<button data-cancel>Back</button></div>';
 }
 function cells(entries){
  return entries.map(([label,value,n])=>'<span><b>'+(value??'N/A')+'</b>'+label+(n?'<small>'+n+'</small>':'')+'</span>').join('');
 }
 function results(){
  const s=summary(source,field),other=source===1?2:1;
  const games=source===2?[]:rows(source,field);
  const ribbon=games.length?'<div class="pvRibbon">'+games.slice(-8).map((m,i,list)=>{
   const index=games.length-list.length+i;
   return '<button data-pick="'+index+'" class="'+(m.win?'won':'lost')+'" aria-label="View match '+(index+1)+' · '+maps[m.map]+' · '+(m.win?'Win':'Loss')+'">'+(m.win?'W':'L')+'</button>';
  }).join('')+'</div>':'<small>'+(s.played?'Tap to flip the chart':'Since login or reset')+'</small>';
  const count=s.knownKO<s.played?s.knownKO+'/'+s.played:'';
  const secondary=detail&&source!==2;
  const values=secondary?[['HKs',s.hk],['Rep',s.rep],['Duration',clock(s.minutes)],['Honor/h',s.minutes?Math.round(s.honor*60/s.minutes):null]]:
   [['K.O.',s.knownKO?s.k:null,count],['Deaths',s.d],['K/D',s.kd,count],source===2?['HKs',s.hk]:['Honor',s.honor]];
  const kpis=!s.played?'<div class="psEmpty"><b>No finished games</b>Choose iPeel for earlier matches.</div>':
   source===2?'<div class="pvKpi">'+cells(values)+'</div>':
    '<button data-details class="pvKpi" aria-label="Switch performance metrics"'+pressed(detail)+'>'+cells(values)+'<i></i></button>';
  const rate=s.rate===null?null:losses?100-s.rate:s.rate;
  const destination=summary(other,field);
  const foot=games.length?'Last '+Math.min(8,games.length)+' · Tap W/L. Draws count as losses.':
   s.played?'Draws count as losses. N/A means unavailable.':'Session starts at login or reset.';
  return '<div class="psResults"><article class="psArena">'+
   '<button id="ring" aria-label="Toggle wins and losses"'+pressed(losses)+(s.played?'':' disabled')+' style="--rate:'+(rate??0)+'%">'+
   '<b>'+pct(rate)+'<small>'+(losses?'Lost':'Win rate')+'</small></b></button>'+
   '<div><strong>'+(maps[field]||'All battlegrounds')+'</strong><h3>'+s.played+' played</h3>'+
   '<div class="psOutcomes"><b>'+s.won+' W</b><b>'+s.lost+' L</b></div>'+ribbon+'</div></article>'+kpis+
   '<button data-next class="rankTile">'+icon('Rank',42)+'<b>Next · Rank 6 · '+nextRank+'</b><span>'+remaining+' RP left</span><strong>View rank '+arrow+'</strong><i class="psGauge"></i></button>'+
   '<button data-other="'+other+'" class="psOther">'+icon(sourceIcons[other],34)+'<span><b>'+sources[other]+' · '+descriptions[other]+'</b>'+summaryText(destination)+'</span>'+arrow+'</button>'+
   '<div class="psNotes">'+(field<0?'<b>'+icon('Honor',20)+' Lifetime HKs 6,120 · Yesterday 32</b>':'')+'<span>'+foot+'</span></div>'+
   action('id="openTablet"','Open full PvP report','Report')+'</div>';
 }
 function rank(){
  const p=pace(field);
  const card='<div class="psArena rankTile"><span>Rank 5</span><b class="'+(nextRank.length>8?'psLong':'')+'">Next · Rank 6 · '+nextRank+'</b>'+icon('Rank',57)+
   '<i class="psGauge"></i><div><span>540 / 1,500 RP</span><span>'+remaining+' RP left</span></div></div>';
  if(compare)return '<div class="psRank">'+card+
   '<div class="psScenarios"><h3>Estimated BGs by win rate</h3><div><span>Field</span><span>100%</span><span>50%</span><span>0%</span></div>'+
   maps.map((name,i)=>'<button data-scenario="'+i+'" aria-label="Session pace for '+name+'"><b>'+photo(i)+codes[i]+'</b>'+
    [1,.5,0].map(r=>'<span>'+spread(i,r)+'</span>').join('')+'</button>').join('')+'</div>'+
   '<div class="psNotes">Based on recent iPeel rank points.<br>~ includes estimated gains.</div>'+
   action('data-compare','Back to session pace','Session')+'</div>';
  const peak=Math.max(1,p.victory,p.defeat);
  return '<div class="psRank">'+card+'<div class="psPace">'+
   '<h3>'+icon('Session')+' Session pace · '+(codes[field]||'All BGs')+'</h3>'+
   '<strong>'+(p.matches?'~'+p.matches+' BGs · '+p.wins+' W / '+p.losses+' L':'Finish a full match')+'</strong>'+split(p.rate)+
   '<b>'+(p.played?p.won+' W · '+p.lost+' L · Win rate '+pct(p.rate):'No eligible session results')+'</b><small>'+p.played+' measured'+(p.matches?' · ~'+clock(p.time)+' in play':'')+'</small></div>'+
   '<div class="psPair">'+['All wins','All losses'].map((label,i)=>{
    const avg=i?p.defeat:p.victory;
    return '<div><b>'+label+'</b><strong>'+(avg?'~'+Math.ceil(remaining/avg)+' BGs':'N/A')+'</strong><small>'+(avg?avg.toFixed(1)+' RP / BG':'No sample')+'</small>'+
     split(avg?100*avg/peak:0)+'</div>';
   }).join('')+'</div><div class="psNotes"><strong>Weekly headroom · 1,500 RP</strong><span>Pace uses matching bonus periods only.</span></div>'+
   action('data-compare','Compare rank scenarios','Trends')+'</div>';
 }
 function mapList(){
  const s=summary(source,field);
  const metrics=source===2?[['Honorable',s.hk],['Deaths',s.d],['K/D',s.kd]]:
   [['Best K.O.',s.knownKO?s.best:null],['Win streak',s.played?s.streak:null],['Honor/h',s.minutes?Math.round(s.honor*60/s.minutes):null]];
  return '<div class="psMaps">'+maps.map((name,i)=>{
   const m=summary(source,i);
   return '<button data-maprow="'+i+'"'+pressed(field===i)+'>'+photo(i)+'<b>'+name+'</b><strong>'+pct(m.rate)+'</strong><small>'+summaryText(m)+'</small>'+
    '<small>'+(m.knownKO?m.k:'N/A')+' K.O.</small>'+split(m.rate)+'</button>';
  }).join('')+'<div class="psObjectives"><h3>'+icon('Trophy')+(codes[field]||'All BGs')+' · '+(source===2?'Character objectives':'Performance')+'</h3>'+
   (field>=0&&source===2?Object.entries(objectives[field]).map(([key,v])=>'<div class="psObjective">'+key+'<b>'+v+'</b></div>').join(''):
    '<div class="pvKpi">'+cells(metrics)+'</div>'+(source!==2?'<small>'+(s.played?clock(s.minutes)+' played · '+s.hk+' HKs':'No finished games')+'</small>':''))+'</div>'+
   '<p>'+(source===2?'Tap a field for its objectives.':'Tap a field to filter all pages.')+'</p></div>';
 }
 function trends(){
  const games=rows(source,field);
  if(!games.length)return '<div class="psEmptyLog"><div class="psArena">'+icon('Trends',68)+'</div><h3>No matches in this view</h3>'+
   '<p>iPeel needs match logs. Boasts don’t count.<br>Forever provides totals only.</p>'+action('data-totals','View Forever totals','History')+'</div>';
  offset=Math.min(offset,Math.floor((games.length-1)/8)*8);
  const last=games.length-offset,first=Math.max(0,last-8);
  const list=games.slice(first,last),key=keys[metric],axis=pvpAxis(list.map(m=>m[key]));
  if(picked===null||picked<first||picked>=last)picked=last-1;
  const r=games[picked],won=list.filter(m=>m.win).length;
  const ticks=axis?Array.from({length:axis.count+1},(_,i)=>'<div class="psTick" style="bottom:'+100*i/axis.count+'%"><span>'+axis.step*i+'</span></div>').join(''):'<p>No readings for this metric yet.</p>';
  const bars=list.map((m,i)=>{
   const v=m[key],measured=Number.isFinite(v),index=i+first;
   const height=measured&&v>0?Math.max(1,Math.round(134*v/axis.top)):0;
   const tag='Match '+(index+1)+' · '+maps[m.map]+' · '+(m.win?'Win':'Loss')+' · '+measures[metric]+' '+(v??'unavailable');
   return '<button data-round="'+index+'" aria-label="'+tag+'"'+pressed(index===picked)+' class="'+(m.win?'won':'lost')+'" style="--bar:'+height+'px">'+
    '<b>'+(v??'?')+'</b>'+(measured?'<i class="'+(v===0?'psZero':'psBar')+'"></i>':'')+'<strong>'+(m.win?'W':'L')+'</strong><small>'+codes[m.map]+'</small></button>';
  }).join('');
  return '<div class="psTrends"><section class="psPlot"><h3>'+icon('Trends',31)+measures[metric]+
   '<span class="psOutcomes"><b>'+won+' W</b><b>'+(list.length-won)+' L</b></span></h3>'+
   '<div class="psGraph"><div class="psGrid">'+ticks+'</div>'+bars+'</div><p>Tap a bar · ? means no reading</p></section>'+
   '<section class="psMatch"><header><strong>'+maps[r.map]+'</strong><small>'+r.date+'</small></header>'+
   '<div><b class="'+(r.win?'won':'lost')+'">'+(r.win?'Win':'Loss')+'</b><span>'+clock(r.minutes)+'</span><span>'+r.hk+' HKs</span></div>'+
   '<div class="psMetrics">'+keys.map((key,i)=>'<button data-metric="'+i+'"'+pressed(metric===i)+'><b>'+(r[key]??'N/A')+'</b>'+measures[i]+'</button>').join('')+'</div></section>'+
   '<footer>'+(first?'<button data-older>Older</button>':'')+'<span>'+(first+1)+'-'+last+' of '+games.length+'</span>'+
   (offset?'<button data-newer>Newer</button>':'')+'</footer></div>';
 }
 function paint(focus){
  const current=preferred??strongest(field);
  source=tab===2&&current===2?1:current;
  root.dataset.view=drawer||tabs[tab].toLowerCase();
  root.innerHTML=filters()+(drawer?choices():[results,rank,trends,mapList][tab]())+
   '<nav aria-label="PvP Stats">'+tabs.map((label,i)=>'<button data-report="'+i+'"'+pressed(i===tab)+'>'+icon(label,34)+label+'</button>').join('')+'</nav>';
  if(focus)(root.querySelector(focus)||root.querySelector('nav [aria-pressed=true]')).focus({preventScroll:true});
 }
 function reset(){picked=null;offset=0}
 root.goBack=()=>{
  if(!drawer&&compare){compare=false;paint('[data-compare]');return true}
  if(!drawer)return false;
  const old=drawer;
  drawer='';paint(token('picker',old));
  return true;
 };
 root.onclick=e=>{
  const b=e.target.closest('button');
  if(!b||!root.contains(b))return;
  const d=b.dataset;
  let focus;
  if(b.id==='openTablet'){
   window.openTablet('board',codes[field],source,()=>{if(root.isConnected)paint('#openTablet')});
   return;
  }
  if(b.id==='ring'){losses=!losses;focus='#ring'}
  else if('report' in d){tab=+d.report;drawer='';compare=false;reset();focus=token('report',tab)}
  else if('picker' in d){
   if(drawer===d.picker)return root.goBack();
   drawer=d.picker;focus='[data-'+drawer+'][aria-pressed=true]';
  }
  else if('cancel' in d)return root.goBack();
  else if('source' in d||'field' in d){
   if('source' in d)preferred=+d.source;
   else{field=+d.field-1;compare=false}
   focus=token('picker',drawer);drawer='';reset();
  }
  else if('other' in d){preferred=+d.other;focus='[data-other]';reset()}
  else if('details' in d){detail=!detail;focus='[data-details]'}
  else if('pick' in d){tab=2;picked=+d.pick;offset=0;focus=token('round',picked)}
  else if('round' in d){picked=+d.round;focus=token('round',picked)}
  else if('metric' in d){metric=+d.metric;focus=token('metric',metric)}
  else if('older' in d||'newer' in d){
   offset+=('older' in d?8:-8);picked=null;focus='[data-round][aria-pressed=true]';
  }
  else if('next' in d){tab=1;compare=false;reset();focus='[data-compare]'}
  else if('compare' in d){compare=!compare;focus='[data-compare]'}
  else if('scenario' in d){field=+d.scenario;compare=false;reset();focus=token('picker','field')}
  else if('maprow' in d){field=field===+d.maprow?-1:+d.maprow;focus=token('maprow',d.maprow);reset()}
  else if('totals' in d){preferred=2;tab=0;reset();focus='#ring'}
  else return;
  paint(focus);
 };
 // A short tap and a horizontal swipe both rotate the selected readout.
 // Replace the old target on swipe so its compatibility click cannot flip back.
 let drag;
 root.onpointerdown=e=>{
  const button=e.target.closest('[data-details],#ring:enabled');
  if(!button||!e.isPrimary||e.button)return;
  drag={id:e.pointerId,x:e.clientX,y:e.clientY,button};
  button.setPointerCapture(drag.id);
 };
 root.onpointercancel=root.onlostpointercapture=()=>{drag=null};
 root.onpointerup=e=>{
  if(drag?.id!==e.pointerId)return;
  const dx=Math.abs(e.clientX-drag.x),dy=Math.abs(e.clientY-drag.y);
  const {button}=drag;
  drag=null;
  if(dx>25&&dx>dy)button.click();
 };
 paint();
}
