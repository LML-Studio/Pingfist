'use strict';

// Only the storyboard owns sample scores. Both sizes use the same source,
// field order, recorded session, rank arithmetic and per-game drill-down.
function pvpSample(){
 const codes=['WSG','AB','DS','AV'],remaining=960,nextRank=team==='A'?'Knight':'Stone Guard';
 const keys=['rp','k','d','honor','rep'];
 const objectives=[
  {'Flags captured':16,'Flags returned':10},
  {'Bases assaulted':23,'Bases defended':37},
  {'Bases assaulted':15,'Bases defended':22,'Flags captured':9},
  {'Towers captured':20,'Towers defended':8}
 ];
 const log=[
  [3,0,20,6,4,82,60],[1,0,40,4,2,68,35],[0,1,150,8,2,172,85],[2,1,120,8,4,162,135],
  [0,1,140,4,1,162,90],[2,0,20,1,2,93,50],[1,1,160,8,2,190,150],
  [0,0,40,2,2,127,50],[3,1,180,12,4,220,220],[1,1,180,9,0,220,160]
 ].map(([map,win,rp,k,d,honor,rep],i)=>({map,win,rp,k,d,honor,rep,hk:10+k+i,minutes:9+i,i}));
 const rows=(scope,field=-1)=>(scope===0?log.slice(-6):log).filter(m=>field<0||m.map===field);
 const native=[[286,98,1680],[220,87,1230],[169,62,987],[113,103,1840]];
 const ratio=(k,d)=>d?(k/d).toFixed(2):k?'Clean':'N/A';
 function summary(scope,field=-1){
  let played=0,won=0,k=0,d=0,hk=0,honor=0,rep=0,minutes=0,best=0,streak=0,run=0;
  if(scope===2){
   scores.forEach(([n,w],i)=>{
    if(field>=0&&i!==field)return;
    played+=n;won+=w;k+=native[i][0];d+=native[i][1];hk+=native[i][2];
   });
  }else for(const row of rows(scope,field)){
   played++;won+=row.win;k+=row.k;d+=row.d;hk+=row.hk;honor+=row.honor;rep+=row.rep;minutes+=row.minutes;
   run=row.win?run+1:0;streak=Math.max(streak,run);best=Math.max(best,row.k);
  }
  return {played,won,lost:played-won,k,d,hk,honor,rep,minutes,best,streak,kd:ratio(k,d),rate:100*won/played};
 }
 function pace(field){
  const {played,won,lost,minutes,rate}=summary(0,field);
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
 const photo=i=>'<span class="pvPhoto">'+streetScene({map:i,index:[5,2,0,9][i],owner:'N'})+'</span>';
 return {rows,summary,pace,spread,keys,codes,remaining,nextRank,photo,chips,objectives,ratio};
}

// The phone stays mounted under the modal. Closing the report restores the
// previous app, selected field and tab. No game or network requests here.
window.openTablet=function(start='board',code,source=1){
 if(el('peelTablet'))return;
 const {rows,summary,pace,spread,codes,photo,chips,objectives,ratio,remaining,nextRank}=pvpSample();
 const reputations=window.sampleReputations();
 const labels={board:'Overview',session:'Session',best:'Records',rep:'Reputations',rank:'PvP Rank'};
 const icons=['stats','clock','regalia','reputation','signal'];
 const metrics={k:'K.O.',d:'Deaths',honor:'Honor',rep:'Rep',rp:'RP'};
 const columns={k:'KO',d:'Deaths',hk:'HK',honor:'Honor',rep:'Rep',minutes:'Duration',rp:'RP'};
 const tablet=document.createElement('dialog');
 tablet.id='peelTablet';
 tablet.setAttribute('aria-label','iPeel PvP Report');
 let tab=Object.hasOwn(labels,start)?start:'board',field=codes.indexOf(code),selected=field<0?1:field,scope=source===2?2:1;
 let history=0,metric='k',picked=-1,order='',ascending=false,offset=0,goal,inspect=-1;
 const number=n=>n===null?'N/A':n.toLocaleString('en-US',{maximumFractionDigits:1});
 const controls=(key,items,active)=>items.map(([i,label])=>'<button data-pt="'+key+'" data-val="'+i+'" aria-pressed="'+(active===i)+'">'+label+'</button>').join('');
 const track=(rate,extra='')=>'<i class="ptTrack '+extra+'" style="--fill:'+rate+'%"></i>';
 const scene=i=>'<span class="ptScene">'+photo(i)+'</span>';
 const side=team==='A'?'Alliance':'Horde';
 const filter=()=>controls('field',[[-1,'All BGs'],...codes.map((name,i)=>[i,name])],field);
 function overview(){
  const s=summary(scope,field),r=reputations[selected];
  const left='<section><div class="ptHead"><h3>Win rate</h3><div>'+controls('scope',[[2,'Forever'],[1,'iPeel']],scope)+
   controls('field',[[-1,'All BGs']],field)+'</div></div>'+
   '<div class="ptSummary"><div class="ptRing" style="--fill:'+s.rate+'%"><b>'+s.rate.toFixed(1)+'%<small>Win rate</small></b></div>'+
   '<div><span>'+(scope===2?'Character totals':'Tracked here')+' / '+(codes[field]||'All BGs')+'</span><div class="ptKpi ptRates">'+
   chips({Wins:s.won,Losses:s.lost,Matches:s.played})+'</div><span>'+s.k+' KO · '+s.d+' deaths · '+s.kd+' K/D</span><small>Draws count as losses</small></div></div>'+
   '<div class="ptList">'+maps.map((name,i)=>{
    const m=summary(scope,i);
    return '<button data-pt="field" data-val="'+i+'" aria-pressed="'+(i===field)+'">'+scene(i)+'<span><b>'+name+'</b><small>'+m.won+' W / '+m.lost+' L</small>'+track(m.rate,'ptSplit')+'</span><strong>'+m.rate.toFixed(1)+'%</strong></button>';
   }).join('')+'</div></section>';
  const bottom='<section class="ptBottom">'+symbol('regalia',34)+'<div><span>'+r.standing+' / '+r.code+'</span><b>Exalted</b></div>'+
   '<div><b>'+esc(r.name)+'</b><span>'+number(42000-r.remaining)+' / 42,000</span>'+track((1-r.remaining/42000)*100)+'</div>'+
   '<div class="ptKpi">'+chips({'Points left':number(r.remaining),'Est. matches':number(r.mixed)})+'</div><button data-pt="tab" data-val="rep">Projection '+symbol('next',17)+'</button></section>';
  return '<div class="ptOverview">'+left+'<section>'+(scope===2?native(s):graph())+'</section></div>'+bottom;
 }
 function native(s){
  return '<div class="ptHero"><span><small>PvP rank</small><b>5 / '+remaining+' RP left</b></span>'+
   '<button data-pt="tab" data-val="rank">Next rank '+symbol('next',15)+'</button></div>'+
   '<div class="ptHead"><h3>Objectives</h3><span>4/4 maps</span></div>'+
   objectives.map((cells,i)=>'<button class="ptObjective" data-pt="field" data-val="'+i+'" aria-pressed="'+(i===field)+'">'+scene(i)+
    '<strong>'+codes[i]+'</strong><span class="ptKpi">'+chips(cells)+'</span></button>').join('')+
   '<p>Honorable kills '+number(s.hk)+' / Forever · '+(codes[field]||'All BGs')+'</p>';
 }
 function graph(){
  const list=rows(1,field),s=summary(0,field);
  const hi=Math.max(...list.map(r=>r[metric]),1),avg=list.reduce((n,r)=>n+r[metric],0)/list.length;
  const i=picked>=0?picked:list.length-1,m=list[i];
  const xy=list.map((r,j)=>[450*(j+.5)/list.length,112-112*r[metric]/hi]);
  const path='M'+xy.map(a=>a.join(',')).join('L');
  const svg='<svg viewBox="0 0 450 112" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="ptFlow" x2="0" y2="1"><stop stop-color="#50e4dd" stop-opacity=".48"/><stop offset="1" stop-color="#4db6f1" stop-opacity="0"/></linearGradient></defs>'+
   '<path d="'+path+'V112H'+xy[0][0]+'Z" fill="url(#ptFlow)"/><path d="'+path+'" stroke="#83ccff" stroke-width="3" fill="none"/></svg>';
  return '<div class="ptHero"><span><small>Session / '+(codes[field]||'All BGs')+'</small><b>'+s.played+' played · '+s.won+' W / '+s.lost+' L</b></span>'+
   '<div class="ptKpi">'+chips({KO:s.k,Deaths:s.d,'K/D':s.kd})+'</div></div>'+
   '<div class="ptHead"><h3>iPeel · Recent form</h3><span>'+list.length+' measured</span></div>'+
   '<div class="ptSegments">'+controls('metric',Object.entries(metrics),metric)+'</div>'+
   '<div class="ptGraph"><div><span>'+hi+'</span><span>'+hi/2+'</span><span>0</span></div><div>'+svg+
   xy.map((p,j)=>'<button data-pt="point" data-val="'+j+'" aria-pressed="'+(i===j)+'" aria-label="'+maps[list[j].map]+' · '+list[j][metric]+' '+metrics[metric]+
    '" style="--y:'+p[1]/112*100+'%;color:var(--'+(list[j].win?'win':'loss')+')"><span><i></i><b>'+(list[j].win?'W':'L')+'</b></span></button>').join('')+'</div></div>'+
   '<div class="ptReadout"><b>'+codes[m.map]+' / '+(m.win?'Win':'Loss')+'</b><span>'+m[metric]+' '+metrics[metric]+' · '+m.minutes+' min</span></div>'+
   '<p>Average '+avg.toFixed(1)+' '+metrics[metric]+'  ·  Last '+list.length+' tracked</p>';
 }
 function session(){
  const list=rows(history,field).reverse(),s=summary(history,field);
  const total=list.length;
  if(order)list.sort((a,b)=>ascending?a[order]-b[order]:b[order]-a[order]);
  const key=order||'honor',hi=Math.max(1,...list.map(r=>r[key]));
  const head=col=>'<th aria-sort="'+(order===col?(ascending?'ascending':'descending'):'none')+'"><button data-pt="sort" data-val="'+col+'">'+columns[col]+(order===col?(ascending?' ↑':' ↓'):'')+'</button></th>';
  const cell=(r,col)=>'<td>'+r[col]+(col==='minutes'?' min':'')+(col===key?track(100*r[key]/hi):'')+'</td>';
  return '<section><div class="ptHead"><h3>'+(history?'Tracked history':'Current session')+'</h3><div>'+controls('history',[[0,'Session'],[1,'History']],history)+'</div><div>'+filter()+'</div></div>'+
   '<div class="ptKpi ptStats">'+chips({Matches:s.played,Wins:s.won,Losses:s.lost,'Win rate':s.rate.toFixed(1)+'%',KO:s.k,Deaths:s.d,'K/D':s.kd})+'</div>'+
   '<div class="ptKpi">'+chips({'Honorable kills':s.hk,Honor:number(s.honor),'Honor / BG hour':number(Math.round(s.honor*60/s.minutes)),Reputation:number(s.rep),'Time in BG':s.minutes+' min','Win streak':s.streak})+'</div>'+
   '<p>'+(order?columns[order]+(ascending?' low':' high'):'Newest')+' first · Select a blue header to sort. Draws count as losses.</p>'+
   '<div class="ptScroll"><table><thead><tr><th>Battleground</th><th>Result</th>'+head('k')+head('d')+'<th>K/D</th>'+['hk','honor','rep','minutes','rp'].map(head).join('')+'</tr></thead>'+
   '<tbody>'+list.slice(offset,offset+6).map(r=>'<tr><td>'+maps[r.map]+'</td><td class="'+(r.win?'ptWin':'ptLoss')+'">'+(r.win?'Win':'Loss')+'</td>'+
    cell(r,'k')+cell(r,'d')+'<td>'+ratio(r.k,r.d)+'</td>'+['hk','honor','rep','minutes','rp'].map(col=>cell(r,col)).join('')+'</tr>').join('')+'</tbody></table></div>'+
   '<div class="ptHead"><span>'+(offset+1)+'-'+Math.min(offset+6,total)+' of '+total+' · HK includes assists</span><div>'+
   (offset?'<button data-pt="page" data-val="0">Previous</button>':'')+(total>6&&offset===0?'<button data-pt="page" data-val="6">Next</button>':'')+'</div></div></section>';
 }
 function records(){
  return '<section><div class="ptHead"><h3>Personal records</h3><span>Since tracking began</span></div><div class="ptRecords">'+maps.map((name,i)=>{
   const s=summary(1,i),list=rows(1,i),best=list.filter(r=>r.d).sort((a,b)=>b.k/b.d-a.k/a.d)[0];
   const clean=Math.max(0,...list.filter(r=>!r.d).map(r=>r.k));
   const details={'Most KO':s.best,'Deathless':clean||'N/A','Overall K/D':s.kd,'Win streak':s.streak,'Honor in one BG':Math.max(...list.map(r=>r.honor))};
   return '<button data-pt="record" data-val="'+i+'">'+photo(i)+'<b>'+name+'</b><small>Best K/D</small><strong>'+(best?ratio(best.k,best.d):'N/A')+'</strong>'+
    '<small>'+(best?best.k+' KO / '+best.d+' deaths':'No finite ratio yet')+'</small>'+Object.entries(details).map(([k,v])=>'<span>'+k+'<b>'+v+'</b></span>').join('')+'</button>';
  }).join('')+'</div><p>Open a card for field history. Best K/D requires a death. Deathless games have a separate record.</p></section>';
 }
 function reputation(){
  const r=reputations[selected];
  if(goal==null)goal=r.n?Math.round(100*r.w/r.n):50;
  return '<div class="ptRep"><section><div class="ptHead"><h3>Reputations</h3><b>'+side+'</b></div>'+
    reputations.map((m,i)=>'<button data-pt="rep" data-val="'+i+'" aria-pressed="'+(selected===i)+'">'+photo(i)+'<span><b>'+maps[i]+'</b><small>'+m.standing+' / '+number(m.remaining)+' left</small>'+track(100*(1-m.remaining/42000))+'</span></button>').join('')+
   '</section><section><div class="ptHead"><h3>Road to Exalted</h3><b>'+r.code+'</b></div><div class="ptHead"><b>'+esc(r.name)+'</b><span>'+number(42000-r.remaining)+' / 42,000</span></div>'+
   track(100*(1-r.remaining/42000))+'<p>'+r.standing+' · '+number(r.remaining)+' points left</p>'+
   '<div class="ptEstimates">'+r.plans.map((p,i)=>'<div><small>'+['Wins only','Observed pace','Losses only'][i]+'</small><b>'+number(p.exalted)+'</b><span>'+number(p.gain)+' pts / BG</span></div>').join('')+'</div>'+
   '<div class="ptSlider"><output aria-live="polite"></output><input type="range" aria-label="Estimated win rate" min="0" max="100" value="'+goal+'"></div>'+
   '<p>'+r.n+' measured · '+r.w+' W / '+r.l+' L<br>Last 20 on this map. Quests and bonuses can change the result.</p></section></div>';
 }
 function updateGoal(){
  const r=reputations[selected];
  const w=r.w||1,l=r.l||1,weighted=goal*r.sumV*l+(100-goal)*r.sumD*w;
  let count=!r.remaining?0:goal>0&&!r.w||goal<100&&!r.l||!weighted?null:Math.ceil(100*r.remaining*w*l/weighted);
  // A rounded split can fall just short of the target. Match Ledger:Forecast.
  let wins=0;
  if(count!==null){
   const first=count;
   for(;count<=first+50;count++){
    wins=Math.floor((count*goal+50)/100);
    if(wins*r.sumV*l+(count-wins)*r.sumD*w>=r.remaining*w*l)break;
   }
  }
  tablet.querySelector('output').textContent='If I win '+goal+'% · '+(count===null?'Need measured gains':count+' matches · '+wins+' W / '+(count-wins)+' L');
 }
 function rank(){
  const p=pace(inspect);
  return '<section class="ptRank"><div class="ptHero"><span><small>PvP rank</small><b>5</b></span><div><b>Next rank · '+nextRank+' · '+remaining+' RP left</b>'+track(36)+'<span>540 / 1,500 RP</span></div>'+
   '<span><b>1,500 RP</b><small>Weekly headroom</small></span></div>'+
   '<p>'+ (codes[inspect]||'All BGs')+' / Session pace · ~'+p.matches+' BGs · '+p.wins+' W / '+p.losses+' L · ~'+p.time+' min in play</p></section>'+
   '<section><div class="ptHead"><h3>Matches to next rank</h3><span>Tap a row for session pace.</span></div>'+
   '<div class="ptRankRow"><span>Battleground</span><span>Win rate</span><span>Wins only</span><span>At this rate</span><span>Losses only</span></div>'+
   maps.map((name,i)=>{
    const rate=Math.round(summary(2,i).rate);
    return '<button class="ptRankRow" data-pt="inspect" data-val="'+i+'" aria-pressed="'+(inspect===i)+'"><span>'+name+'</span><b>'+rate+'%'+track(rate,'ptSplit')+
    '</b><b>'+spread(i,1)+'</b><b>'+spread(i,rate/100)+'</b><b>'+spread(i,0)+'</b></button>';
   }).join('')+'<p>Win rates use Forever totals. RP comes from the iPeel log. A tilde marks estimates with assumed gains.</p></section>';
 }
 const pages={board:overview,session,best:records,rep:reputation,rank};
 const actions={
  tab:v=>tab=v,field:v=>{field=+v;selected=field<0?1:field;picked=-1;offset=0;goal=null},
  scope:v=>scope=+v,metric:v=>metric=v,point:v=>picked=+v,history:v=>{history=+v;offset=0},
  page:v=>offset=+v,sort:v=>{
   if(order===v&&ascending)order='';
   else {ascending=order===v;order=v}
   offset=0;
  },
  record:v=>{actions.field(v);tab='session';history=1;order=''},
  rep:v=>{selected=+v;goal=null},inspect:v=>inspect=inspect===+v?-1:+v
 };
 const all=summary(1);
 tablet.innerHTML='<div class="ptLead" aria-hidden="true"></div><div class="ptCase"><div class="ptScreen">'+
  '<header>'+emblem(brands[peelIndex][6])+'<div><small>TEL’ABIM / MOBILE</small><h2>PvP Report</h2><span>'+side+' / iPeel</span></div>'+
  '<div class="ptHero"><span><small>Sample data</small><b>Match history · '+all.played+'</b></span><div class="ptKpi">'+chips({Wins:all.won,Losses:all.lost})+'</div></div>'+
  '<button data-pt="close" aria-label="Close report">'+symbol('cross',26)+'</button></header>'+
  '<nav aria-label="Tablet report"></nav><div class="ptPage"></div><footer><small>Storyboard · Estimates use sample matches</small>'+
  '<button data-pt="return">Return to phone '+symbol('next',17)+'</button></footer></div>'+
  '<button data-pt="home" aria-label="Return to phone" title="Return to phone"></button></div>'+
  '<div class="ptBuds" aria-hidden="true"></div>';
 const screen=tablet.querySelector('.ptScreen');
 function paint(trigger){
  const items=Object.entries(labels).map(([key,label],i)=>[key,icons[i]?symbol(icons[i],21)+label:label]);
  tablet.querySelector('nav').innerHTML=controls('tab',items,tab);
  const panel=tablet.querySelector('.ptPage');
  panel.innerHTML=pages[tab]();
  const range=panel.querySelector('input');
  if(range){range.oninput=()=>{goal=+range.value;updateGoal()};updateGoal()}
  if(trigger){
   const focus=[...tablet.querySelectorAll('[data-pt]')].find(b=>b.dataset.pt===trigger.pt&&b.dataset.val===trigger.val);
   (focus||tablet.querySelector('nav [aria-pressed=true]')).focus({preventScroll:true});
   if(trigger.pt==='tab'||trigger.pt==='record')screen.scrollTop=0;
  }
 }
 tablet.onclick=e=>{
  const button=e.target.closest('[data-pt]');
  if(!button)return;
  const {pt,val}=button.dataset;
  if(pt==='close'||pt==='return'||pt==='home'){tablet.close();return}
  actions[pt](val);
  paint({pt,val});
 };
 const close=()=>tablet.close();
 tablet.onclose=()=>{window.removeEventListener('hashchange',close);tablet.remove()};
 window.addEventListener('hashchange',close);
 document.body.append(tablet);
 paint();
 tablet.showModal();
};
