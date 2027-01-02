'use strict';

// The phone stays mounted while the tablet owns focus. The two surfaces read
// the same synthetic ledger. Closing or shrinking the report never joins a BG.
window.openTablet=function(start='board',code,source,onReset){
 if(el('peelTablet')){el('ptMini')?.click();return}
 const data=pvpSample();
 const {rows,summary,pace,spread,codes,chips,objectives,ratio,remaining,nextRank}=data;
 const reputations=window.sampleReputations();
 const labels={board:'Overview',session:'Session',best:'Records',rep:'Reputations',rank:'PvP Rank'};
 const icons={board:'Results',session:'Session',best:'Best',rep:'Factions',rank:'Rank'};
 const metrics={k:'K.O.',d:'Deaths',honor:'Honor',rep:'Rep',rp:'RP'};
 const columns={k:'KO',d:'Deaths',hk:'HK',honor:'Honor',rep:'Rep',minutes:'Duration',rp:'RP'};
 const tablet=document.createElement('dialog');
 tablet.id='peelTablet';
 tablet.setAttribute('aria-label','iPeel PvP Report');
 const art=(name,w=30)=>'<img src="'+cityArt('Stats/'+name)+'" width="'+w+'" height="'+w+'" alt="">';
 const portrait=i=>'<i class="ptFace" aria-hidden="true" style="background-position:'+((i^(team==='H'?2:0))*100/3)+'% '+(i<2?0:100)+'%"></i>';
 const scene=i=>'<img class="ptScene" src="'+cityArt('Atlas/'+['WSG6','AB3','DS1','AV10'][i])+'" alt="">';
 const heading=(name,text)=>'<h3>'+art(name)+text+'</h3>';
 const number=n=>Number.isFinite(n)?n.toLocaleString('en-US',{maximumFractionDigits:1}):'N/A';
 const rate=n=>Number.isFinite(n)?n.toFixed(1)+'%':'N/A';
 const coverage=s=>s.knownKO<s.played?'KO and K/D from '+s.knownKO+'/'+s.played+' matches':'Draws count as losses';
 const controls=(key,items,active)=>items.map(([i,label])=>'<button data-pt="'+key+'" data-val="'+i+'" aria-pressed="'+(active===i)+'">'+label+'</button>').join('');
 const track=(percent,extra='')=>'<i class="ptTrack '+extra+'" style="--fill:'+percent+'%"></i>';
 const side=team==='A'?'Alliance':'Horde';
 const filter=()=>controls('field',[[-1,'All BGs'],...codes.map((name,i)=>[i,name])],field);
 const scopeName=()=>codes[field]||'All BGs';
 let tab=Object.hasOwn(labels,start)?start:'board',field=codes.indexOf(code),selected=field<0?1:field,scope=source==null?data.strongest(field):source===2?2:1;
 let history=0,metric='k',picked=-1,order='',ascending=false,offset=0,goal,inspect=-1;
 let confirmUntil=0,resetTimer,changed=false;

 function overview(){
  const s=summary(scope,field),r=reputations[selected];
  const ring='<div class="ptRing" style="--fill:'+s.rate+'%"><b>'+rate(s.rate)+'<small>Win rate</small></b></div>';
  const left='<section><div class="ptHead">'+heading('Results','Win rate')+'<div>'+controls('scope',[[2,'Forever'],[1,'iPeel']],scope)+
   controls('field',[[-1,'All BGs']],field)+'</div></div>'+
   '<div class="ptSummary">'+ring+'<div><span>'+(scope===2?'Character totals':'Tracked here')+' / '+scopeName()+'</span><div class="ptKpi ptRates">'+
   chips({Wins:s.won,Losses:s.lost,Matches:s.played})+'</div><b>'+number(s.knownKO?s.k:null)+' KO · '+number(s.knownDeaths?s.d:null)+' deaths · '+s.kd+' K/D</b>'+
   '<small>'+coverage(s)+'</small></div></div>'+
   '<div class="ptList">'+maps.map((name,i)=>{
    const m=summary(scope,i);
    return '<button data-pt="field" data-val="'+i+'" aria-pressed="'+(i===field)+'">'+portrait(i)+'<span><b>'+name+'</b><small>'+m.won+' W / '+m.lost+' L</small>'+track(m.rate,'ptSplit')+'</span><strong>'+rate(m.rate)+'</strong></button>';
   }).join('')+'</div></section>';
  const bottom='<section class="ptBottom">'+art('Factions',48)+'<div><small>'+r.standing+' / '+r.code+'</small><b>Exalted</b></div>'+
   '<div><b>'+esc(r.name)+'</b><span>'+number(42000-r.remaining)+' / 42,000</span>'+track((1-r.remaining/42000)*100)+'</div>'+
   '<div class="ptKpi">'+chips({'Points left':number(r.remaining),'Est. matches':number(r.mixed)})+'</div><button data-pt="go" data-val="rep">Projection '+symbol('next',17)+'</button></section>';
  return '<div class="ptOverview">'+left+'<section>'+(scope===2?native(s):graph())+'</section></div>'+bottom;
 }
 function native(s){
  const local=summary(1,field);
  return '<div class="ptHero">'+art('Rank',54)+'<span><small>PvP rank</small><b>5 / '+remaining+' RP left</b></span>'+
   '<button data-pt="go" data-val="rank">Next rank '+symbol('next',15)+'</button></div>'+
   '<div class="ptHead">'+heading('Maps','Objectives')+'<span>4/4 maps</span></div>'+
   objectives.map((cells,i)=>'<button class="ptObjective" data-pt="field" data-val="'+i+'" aria-pressed="'+(i===field)+'">'+scene(i)+
    '<strong>'+codes[i]+'</strong><span class="ptKpi">'+chips(cells)+'</span></button>').join('')+
   '<p>Honorable kills '+number(s.hk)+' / '+scopeName()+' · iPeel '+local.won+' W / '+local.lost+' L</p>';
 }
 // Round up in even steps, as in Dashboard.lua. Missing values retain their
 // own result and hit area, but never become zero or bridge two readings.
 function graph(){
  const list=rows(1,field).slice(-12),s=summary(2,field);
  const known=list.map(r=>r[metric]).filter(Number.isFinite),high=Math.max(...known,1);
  let step=2;
  while(high>step*5)step*=10;
  const max=Math.ceil(high/step)*step;
  const xy=list.map((r,j)=>Number.isFinite(r[metric])?[450*(j+.5)/list.length,110-110*r[metric]/max]:null);
  const lines=xy.map((p,j)=>{
   const prev=xy[j-1];
   if(!p||!prev)return '';
   const line='M'+prev+'L'+p;
   return '<path d="'+line+'V110H'+prev[0]+'Z" fill="url(#ptFlow)"/><path class="ptLine" d="'+line+'" stroke="#8acfff" stroke-width="3.5" fill="none"/>';
  }).join('');
  const svg='<svg viewBox="0 0 450 110" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="ptFlow" x2="0" y2="1"><stop stop-color="#50e4dd" stop-opacity=".46"/><stop offset="1" stop-color="#4db6f1" stop-opacity="0"/></linearGradient></defs>'+lines+'</svg>';
  const avg=known.length?'Average '+(known.reduce((n,r)=>n+r,0)/known.length).toFixed(1)+' '+metrics[metric]:'No readings for this metric yet.';
  const axes=known.length?[max,max/2,0].map(n=>'<span>'+number(n)+'</span>').join(''):'';
  return '<button class="ptHero" data-pt="compare">'+art('History',46)+'<span><small>Forever / '+scopeName()+'</small><b>'+s.played+(s.played===1?' match':' matches')+'<br>'+s.won+' W / '+s.lost+' L</b></span>'+
   symbol('next',16)+'<span class="ptKpi">'+chips({KO:number(s.k),Deaths:number(s.d),'K/D':s.kd})+'</span></button>'+
   '<div class="ptHead">'+heading('Trends','iPeel · Recent form')+'<span>Last '+list.length+' / '+known.length+' measured</span></div>'+
   '<div class="ptSegments">'+controls('metric',Object.entries(metrics),metric)+'</div>'+
   '<div class="ptGraph"><div>'+axes+'</div><div>'+svg+
   list.map((r,j)=>{
    const dot=xy[j],amount=number(r[metric]),result=r.win?'Win':'Loss';
    const caption=maps[r.map]+' / '+result+' / '+amount+' '+metrics[metric];
    const reading=!dot?'?':list.length<=6?amount:'';
    return '<button data-pt="point" data-val="'+j+'" aria-pressed="'+(j===(picked<0?list.length-1:picked))+'" aria-label="'+caption+'" title="'+caption+
     '" style="--y:'+(dot?dot[1]/110*100:50)+'%;color:var(--'+(r.win?'win':'loss')+')"><span>'+
     (dot?'<i></i>':'')+(reading?'<small>'+reading+'</small>':'')+'<b>'+(r.win?'W':'L')+'</b></span></button>';
   }).join('')+'</div></div><div class="ptReadout" aria-live="polite"></div><p>'+avg+'</p>';
 }
 function wireGraph(){
  const points=[...tablet.querySelectorAll('[data-pt=point]')];
  if(!points.length)return;
  const list=rows(1,field).slice(-12);
  const readout=panel.querySelector('.ptReadout');
  const show=i=>{
   const m=list[i];
   readout.innerHTML='<b>'+codes[m.map]+' / '+(m.win?'Win':'Loss')+'</b><span>'+number(m[metric])+' '+metrics[metric]+' · '+m.minutes+' min</span>';
  };
  const restore=()=>show(picked<0?list.length-1:picked);
  points.forEach((b,j)=>{
   b.onmouseenter=b.onfocus=()=>show(j);
   b.onmouseleave=b.onblur=restore;
  });
  restore();
 }
 function session(){
  const list=rows(history,field).slice().reverse(),s=summary(history,field),total=list.length;
  // An empty session has no measured counters. A recorded zero still counts.
  const measured=(n,count=s.played)=>count?number(n):'N/A';
  if(order)list.sort((a,b)=>{
   const av=a[order],bv=b[order];
   if(!Number.isFinite(av)||!Number.isFinite(bv))return Number.isFinite(bv)-Number.isFinite(av);
   return ascending?av-bv:bv-av;
  });
  const key=order||'honor',hi=Math.max(1,...list.map(r=>r[key]).filter(Number.isFinite));
  const head=col=>'<th aria-sort="'+(order===col?(ascending?'ascending':'descending'):'none')+'"><button data-pt="sort" data-val="'+col+'">'+columns[col]+(order===col?(ascending?' ↑':' ↓'):'')+'</button></th>';
  const cell=(r,col)=>'<td>'+number(r[col])+(col==='minutes'?' min':'')+(col===key&&Number.isFinite(r[key])?track(100*r[key]/hi):'')+'</td>';
  const reset=history?'':'<button data-pt="reset"'+(summary(0).played?'':' disabled')+'>New session</button>';
  return '<section class="ptSession"><div class="ptHead">'+heading(history?'Source':'Session',history?'Tracked history':'Current session')+'<div>'+controls('history',[[0,'Session'],[1,'History']],history)+'</div><div>'+filter()+'</div></div>'+
   '<div class="ptKpi ptStats">'+chips({Matches:s.played,Wins:s.won,Losses:s.lost,'Win rate':rate(s.rate),KO:measured(s.k,s.knownKO),Deaths:measured(s.d,s.knownDeaths),'K/D':s.knownKO&&s.knownDeaths?s.kd:'N/A'})+'</div>'+
   '<div class="ptKpi">'+chips({'Honorable kills':measured(s.hk),Honor:measured(s.honor),'Honor / BG hour':s.minutes?measured(Math.round(s.honor*60/s.minutes)):'N/A',Reputation:measured(s.rep),'Time in BG':s.played?s.minutes+' min':'N/A','Win streak':measured(s.streak)})+'</div>'+
   '<p>'+(total?(order?columns[order]+(ascending?' low':' high'):'Newest')+' first · Select a blue header to sort. '+coverage(s)+'.':'No matches in this session. Open History for earlier games.')+'</p>'+
   '<div class="ptScroll"><table><thead><tr><th>Battleground</th><th>Result</th>'+head('k')+head('d')+'<th>K/D</th>'+['hk','honor','rep','minutes','rp'].map(head).join('')+'</tr></thead>'+
   '<tbody>'+list.slice(offset,offset+6).map(r=>'<tr><td>'+portrait(r.map)+maps[r.map]+'</td><td class="'+(r.win?'ptWin':'ptLoss')+'">'+(r.win?'Win':'Loss')+'</td>'+
    cell(r,'k')+cell(r,'d')+'<td>'+ratio(r.k,r.d)+'</td>'+['hk','honor','rep','minutes','rp'].map(col=>cell(r,col)).join('')+'</tr>').join('')+'</tbody></table></div>'+
   '<div class="ptHead"><span>'+(total?(offset+1)+'-'+Math.min(offset+6,total)+' of '+total+' · ':'')+'KO counts personal killing blows. HK includes assists.</span><div>'+
   (offset?'<button data-pt="page" data-val="'+(offset-6)+'">'+(order?'Previous':'Newer')+'</button>':'')+(total>offset+6?'<button data-pt="page" data-val="'+(offset+6)+'">'+(order?'Next':'Older')+'</button>':'')+reset+'</div></div></section>';
 }
 function records(){
  return '<section><div class="ptHead">'+heading('Best','Personal records')+'<span>Since tracking began</span></div><div class="ptRecords">'+maps.map((name,i)=>{
   const s=summary(1,i),list=rows(1,i),best=list.filter(r=>Number.isFinite(r.k)&&r.d>0).sort((a,b)=>b.k/b.d-a.k/a.d)[0];
   const clean=list.filter(r=>r.d===0&&Number.isFinite(r.k)).map(r=>r.k);
   const details={'Most KO':number(s.best),'Deathless':clean.length?Math.max(...clean)+' KO':'N/A','Overall K/D':s.kd,'Win streak':s.streak,'Honor in one BG':number(Math.max(...list.map(r=>r.honor).filter(Number.isFinite)))};
   return '<button data-pt="record" data-val="'+i+'"><span class="ptPoster">'+scene(i)+portrait(i)+art('Trophy',47)+'<b>'+s.played+' BGs</b></span><b>'+name+'</b><small>Best K/D</small><strong>'+(best?ratio(best.k,best.d):'N/A')+'</strong>'+
    '<small>'+(best?best.k+' KO / '+best.d+(best.d===1?' death':' deaths'):'No finite ratio yet')+'</small>'+Object.entries(details).map(([k,v])=>'<span>'+k+'<b>'+v+'</b></span>').join('')+'</button>';
  }).join('')+'</div><p>Open a card for field history. Best K/D requires a death. Deathless games have a separate record.</p></section>';
 }
 function reputation(){
  const r=reputations[selected];
  if(goal==null)goal=r.n?Math.round(100*r.w/r.n):50;
  return '<div class="ptRep"><section><div class="ptHead">'+heading('Factions','Reputations')+'<b>'+side+'</b></div>'+
    reputations.map((m,i)=>'<button data-pt="rep" data-val="'+i+'" aria-pressed="'+(selected===i)+'">'+portrait(i)+'<span><b>'+maps[i]+'</b><small>'+m.standing+' / '+number(m.remaining)+' left</small>'+track(100*(1-m.remaining/42000))+'</span></button>').join('')+
   '</section><section><div class="ptHead">'+heading('Trophy','Road to Exalted')+'<b>'+r.code+'</b></div><div class="ptHead"><b>'+esc(r.name)+'</b><span>'+number(42000-r.remaining)+' / 42,000</span></div>'+
   track(100*(1-r.remaining/42000))+'<p>'+r.standing+' · '+number(r.remaining)+' points left</p>'+
   '<div class="ptEstimates">'+r.plans.map((p,i)=>'<div><small>'+['Wins only','Observed pace','Losses only'][i]+'</small><b>'+number(p.exalted)+'</b><span>'+number(p.gain)+' pts / BG</span></div>').join('')+'</div>'+
   '<div class="ptSlider"><output aria-live="polite"></output><div><button data-pt="adjust" data-val="-1" aria-label="Reduce win rate">−</button><input type="range" aria-label="Estimated win rate" min="0" max="100" value="'+goal+'"><button data-pt="adjust" data-val="1" aria-label="Increase win rate">+</button></div></div>'+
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
  const estimate=p.played&&p.matches?'~'+p.matches+' BGs · '+p.wins+' W / '+p.losses+' L · ~'+p.time+' min in play':'Finish a full match for session pace';
  return '<section class="ptRank"><div class="ptHero"><span><small>PvP rank</small><b>'+art('Rank',58)+'5</b></span><div><b>Next rank · '+nextRank+' · '+remaining+' RP left</b>'+track(36)+'<span>540 / 1,500 RP</span></div>'+
   '<span><b>1,500 RP</b><small>Weekly headroom</small></span></div>'+
   '<p>'+ (codes[inspect]||'All BGs')+' / Session pace · '+estimate+'</p></section>'+
   '<section><div class="ptHead">'+heading('Report','Matches to next rank')+'<span>Tap a row for session pace.</span></div>'+
   '<div class="ptRankRow"><span>Battleground</span><span>Win rate</span><span>Wins only</span><span>At this rate</span><span>Losses only</span><span>Source</span></div>'+
   maps.map((name,i)=>{
    const rate=Math.round(summary(2,i).rate);
    const gains=rows(1,i).filter(m=>Number.isFinite(m.rp));
    const average=win=>{
     const group=gains.filter(m=>m.win===win);
     return group.length?number(group.reduce((n,m)=>n+m.rp,0)/group.length):'N/A';
    };
    return '<button class="ptRankRow" data-pt="inspect" data-val="'+i+'" aria-pressed="'+(inspect===i)+'"><span>'+portrait(i)+name+'</span><b>'+rate+'%<small>Forever</small>'+track(rate,'ptSplit')+
    '</b><b>'+spread(i,1)+'</b><b>'+spread(i,rate/100)+'</b><b>'+spread(i,0)+'</b><span>'+gains.length+' measured<small>'+average(1)+' / '+average(0)+' RP</small></span></button>';
   }).join('')+'<p>Forever win rates · iPeel RP per win / loss · Ranges use assumed gains. No defaults for Alterac.</p></section>';
 }
 const pages={board:overview,session,best:records,rep:reputation,rank};
 const actions={
  tab:v=>tab=v,go:v=>tab=v,field:v=>{field=+v;selected=field<0?1:field;picked=-1;offset=0;goal=null},
  scope:v=>scope=+v,metric:v=>metric=v,point:v=>picked=+v,history:v=>{history=+v;offset=0},
  compare:()=>scope=2,
  page:v=>offset=+v,sort:v=>{
   if(order===v&&ascending)order='';
   else {ascending=order===v;order=v}
   offset=0;
  },
  record:v=>{actions.field(v);tab='session';history=1;order=''},
  rep:v=>{selected=+v;goal=null},inspect:v=>inspect=inspect===+v?-1:+v
 };
 const all=summary(1);
 tablet.style.setProperty('--arena','url("'+cityArt('Stats/Arena')+'")');
 tablet.style.setProperty('--ribbon','url("'+cityArt('Stats/Ribbon')+'")');
 tablet.style.setProperty('--faces','url("'+appArt.heroes+'")');
 const key=(id,label,icon)=>'<button data-pt="'+id+'" title="'+label+'" aria-label="'+label+'">'+icon+'</button>';
 tablet.innerHTML='<div class="ptLead" aria-hidden="true"></div><div class="ptCase"><div class="ptScreen">'+
  '<header><div class="ptTitle"><small>'+emblem(brands[peelIndex][6])+' TEL’ABIM / MOBILE</small><h2>PvP Report</h2><span>'+side+' / 6,120 Lifetime HKs</span></div>'+
  '<button class="ptHero" data-pt="queue" title="Show another sample queue" aria-label="Show another sample queue"></button>'+
  '<div class="ptTools">'+key('shrink','Minimize report','−')+key('close','Close report',symbol('cross',20))+
  key('lock','Unlock to drag and resize',symbol('lock',20))+'<b></b></div></header>'+
  '<nav aria-label="Tablet report"></nav><div class="ptPage"></div><footer><small>Sample data · N/A = unavailable. Average wait is not a countdown.</small>'+
  '<button data-pt="return">'+symbol('stats',22)+' Return to phone</button><button data-pt="minimize">Minimize '+symbol('next',17)+'</button></footer></div>'+
  key('home','Return to phone','')+key('resize','Resize by dragging or using the arrow keys','')+'</div>'+
  '<div class="ptBuds" aria-hidden="true"></div>';
 const screen=tablet.querySelector('.ptScreen'),panel=tablet.querySelector('.ptPage');
 const find=action=>tablet.querySelector('[data-pt="'+action+'"]');
 const title=tablet.querySelector('.ptTitle'),grip=find('resize');
 const queues=[null,1,0,2,3];
 const clockStart=Date.now();
 const mini=document.createElement('button');
 mini.id='ptMini';
 mini.title='Restore PvP report';
 let queue=0,minimized=false,ticker;
 function ticket(tick=false){
  const i=queues[queue],button=find('queue');
  const sec=Math.floor((Date.now()-clockStart)/1000)+73;
  const wait=Math.floor(sec/60)+':'+String(sec%60).padStart(2,'0');
  if(i===null){
   button.innerHTML=art('History',46)+'<span><small>No active queue</small><b>iPeel · '+all.played+' matches</b></span><span class="ptKpi">'+chips({Wins:all.won,Losses:all.lost})+'</span>';
   mini.textContent='Restore PvP report';
  }else{
   if(tick)button.querySelector('.ptKpi b').textContent=wait;
   else button.innerHTML=art('Session',46)+'<span><small>In queue · Sample</small><b>'+maps[i]+'</b></span><span class="ptKpi">'+chips({Waited:wait,Average:['4:12','3:22','N/A','8:11'][i]})+'</span>';
   mini.textContent='Restore · '+codes[i]+' '+wait;
  }
  tablet.querySelector('.ptTools b').textContent=queue+'/4';
 }
 function cycle(){
  queue=(queue+1)%queues.length;
  clearInterval(ticker);ticket();
  if(queue)ticker=setInterval(ticket,1000,true);
 }
 // Keep the whole silhouette reachable, including after a viewport resize.
 let locked=true,x=0,y=0,scale=1,drag;
 function place(){
  const clamp=(a,b)=>Math.max(-b,Math.min(b,a));
  scale=Math.max(.75,Math.min(1,scale));
  x=clamp(x,Math.max(0,(innerWidth-tablet.offsetWidth*scale)/2));
  y=clamp(y,Math.max(0,(innerHeight-tablet.offsetHeight*scale)/2));
  tablet.style.translate=x+'px '+y+'px';tablet.style.scale=String(scale);
 }
 function lock(){
  tablet.dataset.locked=String(locked);
  const b=find('lock');
  b.setAttribute('aria-pressed',String(!locked));
  b.title=locked?'Unlock to drag and resize':'Lock report position and size';
  b.setAttribute('aria-label',b.title);
  grip.hidden=locked;title.tabIndex=locked?-1:0;
  title.title=locked?'':'Drag to move. Scroll to resize. Home resets the layout.';
 }
 for(const node of [title,grip]){
  const resize=node===grip;
  node.onpointerdown=e=>{
   if(locked||e.button||!e.isPrimary)return;
   node.setPointerCapture(e.pointerId);
   drag={x,y,scale,u:e.clientX,v:e.clientY};
  };
  node.onpointermove=e=>{
   if(locked||!drag||!node.hasPointerCapture(e.pointerId))return;
   const dx=e.clientX-drag.u,dy=e.clientY-drag.v;
   if(resize)scale=drag.scale+dx/tablet.offsetWidth+dy/tablet.offsetHeight;
   else{x=drag.x+dx;y=drag.y+dy}
   place();
  };
  node.onlostpointercapture=()=>{drag=null};
  node.onkeydown=e=>{
   if(locked)return;
   const dx=Number(e.key==='ArrowRight')-Number(e.key==='ArrowLeft');
   const dy=Number(e.key==='ArrowDown')-Number(e.key==='ArrowUp');
   if(e.key==='Home'){x=y=0;scale=1}
   else if(!dx&&!dy)return;
   else if(resize)scale+=(dx+dy)*.05;
   else{x+=dx*10;y+=dy*10}
   e.preventDefault();place();
  };
 }
 title.onwheel=e=>{
  if(locked||e.ctrlKey)return;
  e.preventDefault();scale-=Math.sign(e.deltaY)*.05;place();
 };
 function paint(trigger){
  clearTimeout(resetTimer);confirmUntil=0;
  const items=Object.entries(labels).map(([id,label])=>[id,art(icons[id],38)+'<span>'+label+'</span>']);
  tablet.querySelector('nav').innerHTML=controls('tab',items,tab);
  panel.innerHTML=pages[tab]();
  const range=panel.querySelector('input');
  if(range){range.oninput=()=>{goal=+range.value;updateGoal()};updateGoal()}
  wireGraph();
  if(trigger){
   const focus=[...tablet.querySelectorAll('[data-pt]')].find(b=>b.dataset.pt===trigger.pt&&b.dataset.val===trigger.val);
   (focus||tablet.querySelector('nav [aria-pressed=true]')).focus({preventScroll:true});
   if(['tab','go','record'].includes(trigger.pt))screen.scrollTop=0;
  }
 }
 function resetSession(){
  const b=find('reset');
  if(Date.now()>=confirmUntil){
   confirmUntil=Date.now()+4000;
   b.textContent='Reset all BGs?';
   clearTimeout(resetTimer);
   resetTimer=setTimeout(()=>{b.textContent='New session'},4000);
   return;
  }
  data.resetSession();changed=true;
  order='';ascending=false;actions.field(-1);paint({pt:'history',val:'0'});
 }
 tablet.onclick=e=>{
  const button=e.target.closest('[data-pt]');
  if(!button)return;
  const {pt,val}=button.dataset;
  if(pt==='close'||pt==='return'||pt==='home'){tablet.close();return}
  if(pt==='shrink'||pt==='minimize'){
   minimized=true;tablet.close();document.body.append(mini);mini.focus({preventScroll:true});return;
  }
  if(pt==='lock'){locked=!locked;lock();return}
  if(pt==='resize'){if(!e.detail){x=y=0;scale=1;place()}return}
  if(pt==='queue'){cycle();return}
  if(pt==='reset'){resetSession();return}
  if(pt==='adjust'){
   const range=panel.querySelector('input');
   range.value=goal+(+val);range.oninput();return;
  }
  actions[pt](val);
  paint({pt,val});
 };
 const owner=el('page').firstElementChild;
 const watch=new MutationObserver(()=>{if(!owner?.isConnected)close()});
 const close=()=>{
  if(tablet.open)tablet.close();
  watch.disconnect();
  clearTimeout(resetTimer);clearInterval(ticker);
  window.removeEventListener('hashchange',close);
  window.removeEventListener('resize',place);
  mini.remove();tablet.remove();
  if(location.hash.toLowerCase()==='#tablet')window.history.replaceState(null,'','#stats');
  if(changed&&owner?.isConnected)onReset?.();
 };
 tablet.onclose=()=>{if(!minimized&&!tablet.open&&tablet.isConnected)close()};
 mini.onclick=()=>{
  mini.remove();minimized=false;
  tablet.showModal();place();tablet.querySelector('nav [aria-pressed=true]').focus({preventScroll:true});
 };
 watch.observe(el('page'),{childList:true});
 window.addEventListener('hashchange',close);
 window.addEventListener('resize',place);
 document.body.append(tablet);
 ticket();paint();lock();
 tablet.showModal();
 tablet.querySelector('nav [aria-pressed=true]').focus({preventScroll:true});
};
