
// Queue laboratory. Synthetic profiles are isolated from game data, review notes and match callouts.
const qBoard=$('#qBoard');
const qFactions=[
 ['Silverwing Sentinels','The League of Arathor','Theramore Expeditionary Force','Stormpike Guard'],
 ['Warsong Outriders','The Defilers','Darkspear Raiders','Frostwolf Clan']
];
const qRanks=['Neutral','Friendly','Honored','Revered','Exalted'];
const qSteps=[0,3000,9000,21000,42000];
const qFmt=new Intl.NumberFormat('en-US');
const qNum=n=>qFmt.format(n);
const qDec=(n,d=1)=>n.toLocaleString('en-US',{minimumFractionDigits:d,maximumFractionDigits:d});
const qPct=n=>n==null?'N/A':qDec(n*100)+'%';
const qDur=sec=>sec>=3600?Math.floor(sec/3600)+' h '+String(Math.floor(sec%3600/60)).padStart(2,'0'):Math.floor(sec/60)+' min';
const qClock=n=>[...(n>=3600?[Math.floor(n/3600)]:[]),Math.floor(n%3600/60),n%60].map(i=>String(i).padStart(2,'0')).join(':');
const qSum=(a,key)=>a.reduce((s,e)=>s+e[key],0);
const qRate=(n,d)=>d?n/d:null;
const qRatio=(k,d)=>d?qDec(k/d,2):k?'Deathless':'N/A';
const qBadge='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 20h18M5 16v-5h2v5zM11 16V4h2v12zM17 16V8h2v8z"/></svg>';
const qCup='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 3h12v6a6 6 0 0 1-12 0zM6 5H2q0 7 5 7m11-7h4q0 7-5 7M12 15v5M7 21h10"/></svg>';
const qButton=(act,val,body,on=false,desc='',attrs='')=>`<button type="button" data-q="${act}" data-i="${val}" class="${on?'qOn':''}" ${desc?attr(desc):''} ${attrs}>${body}</button>`;
const qChoice=(a,i,label,on,hint='')=>qButton(a,i,label,on,hint,'aria-pressed="'+on+'"');
const qVs=['Loss','Win','Draw'];
function qSeed(camp){
 let seed=62099+camp*1977;
 const rand=n=>{seed=seed*16807%2147483647;return Math.floor(n*seed/2147483647)};
 const rows=[];
 for(let i=0;i<148;i++){
  const map=(i*3+Math.floor(i/9))%4;
  const result=rand(100)<[66,54,58,48][map]?1:0;
  const k=rand(13)+result*3,d=rand(6)+1-result;
  rows.push({map,result,k,d,hk:k+rand(31)+1,honor:rand(400)+98,minutes:[12,15,13,22][map]+rand(11),rep:(result?[295,363,254,460]:[98,163,117,210])[map]+rand(64)})
 }
 for(const [map,result,k,d,hk,honor,minutes,rep] of [[1,1,8,2,28,375,16,370],[0,0,4,4,16,117,14,105],[3,1,14,3,42,501,24,545],[2,0,6,5,18,150,13,142],[0,1,9,1,31,319,11,330],[1,1,11,2,35,381,18,395]]){
  rows.push({map,result,k:k+camp,d,hk,honor,minutes,rep})
 }
 return {rows,start:148,rep:camp?[31480,19020,23500,41200]:[37560,28640,17400,40050],change:null}
}
const qProfiles=[qSeed(0),qSeed(1)],qProfile=()=>qProfiles[side];
const qRows=(filter=-1,session=false)=>qProfile().rows.slice(session?qProfile().start:0).filter(e=>filter===-1||filter===e.map);
function qStats(a){
 const w=a.filter(r=>r.result===1).length,l=a.filter(r=>r.result===0).length,k=qSum(a,'k'),d=qSum(a,'d'),n=a.length;
 let streak=0,best=0;
 for(const g of a){streak=g.result===1?streak+1:0;best=Math.max(streak,best)}
 return {w,l,t:n-w-l,k,d,n,wr:qRate(w,n),kd:qRatio(k,d),hk:qSum(a,'hk'),mins:qSum(a,'minutes'),honor:qSum(a,'honor'),rep:qSum(a,'rep'),streak,best}
}
// Picking a queue changes the simulated invitation and minimized clock.
// It never filters statistics or modifies the profile's match history.
const qQueues=new Map(),qAverages=[252,202,null,491];
let qSession=null,qTimer=0,qPage='board',qFilter=-1,qRep=0,qMetric='k',qPick=-1,qGoal=null;
function qJoin(map,join=Date.now()){
 if(!names[map]||qQueues.has(map))return;
 const entry={map,join,avg:qAverages[map]};
 qQueues.set(map,entry);qSession??=entry
}
function qRemove(map){
 qQueues.delete(map);
 if(qSession?.map===map)qSession=qQueues.values().next().value??null
}
function queueLaunch(){
 const many=qQueues.size>1;
 const icon=many?'<b class="qCount">'+qQueues.size+'</b>':qBadge;
 const title=many?'View '+qQueues.size+' queues · timer for '+names[qSession.map]:qSession?'Review queue statistics':'Simulate a PvP queue and view stats';
 return b('lineup',0,icon+'<span>'+(qSession?qElapsed():'PvP queue')+'</span>','lineup',title,prepare>Date.now()?'disabled':'')
}
function qElapsed(entry=qSession,now=Date.now()){return entry?qClock(Math.max(0,Math.floor((now-entry.join)/1000))):'00:00'}
function qTick(){
 clearTimeout(qTimer);if(!qSession||document.hidden)return;
 const now=Date.now(),label=$('.lineup span'),t=qElapsed(qSession,now);
 if(label&&label.textContent!==t)label.textContent=t;
 let delay=1001-(now-qSession.join)%1000;
 if(qBoard.open)for(const el of all('#qBoard [data-clock]')){
  const entry=qQueues.get(+el.dataset.clock);
  if(!entry)continue;
  const value=qElapsed(entry,now);
  if(el.textContent!==value)el.textContent=value;
  delay=Math.min(delay,1001-(now-entry.join)%1000)
 }
 qTimer=setTimeout(qTick,delay)
}
function qMinimize(){
 qBoard.close();$('.lineup')?.focus({preventScroll:true});qTick()
}
function qResetClock(){qQueues.clear();qSession=null;clearTimeout(qTimer)}
function qExit(invite){
 const title=names[qSession.map],count=qQueues.size;
 if(invite)qRemove(qSession.map);else qResetClock();
 qMinimize();
 $('.lineup').outerHTML=queueLaunch();$('.lineup').focus({preventScroll:true});
 const left=qQueues.size;
 toast(invite?'Simulated invite · '+title+' · '+(left?left===1?'1 queue active':left+' queues active':'panel closed'):count===1?'Simulated queue ended':'Simulated queues ended')
}
function startQueue(){
 if(prepare||sheet.open||qBoard.open)return;
 endKo(true);stageFX.replaceChildren();$('#localBubble')?.remove();
 if(!qSession){
  qJoin(m);
  qRep=m;qFilter=-1;qPick=-1;qGoal=null;qPage='board';
  $('.lineup').outerHTML=queueLaunch()
 }
 if(qPage==='log')qPage='session';
 qDraw();qBoard.showModal();qBoard.scrollTop=0;qTick()
}
document.addEventListener('visibilitychange',qTick);
qBoard.addEventListener('cancel',e=>{
 e.preventDefault();
 if(!$('#qChooser').hidden)qToggleChooser(false);
 else qMinimize()
});
function qTimes(entry){
 const id=entry===qSession?'id="qElapsed"':'';
 const avg=entry.avg==null?'<span aria-label="Unavailable">N/A</span>':qClock(entry.avg);
 return `<div class="qTiming" id="qTimes${entry.map}"><div><small>Wait</small><strong ${id} data-clock="${entry.map}">${qElapsed(entry)}</strong></div><div><small>Average</small><strong>${avg}</strong></div></div>`
}
function qTicket(entry){
 const i=entry.map,selected=entry===qSession;
 const label=`<b><span>${names[i]}</span><em>${ids[i]}</em></b>`+qTimes(entry);
 const choose=qButton('queue',i,label,selected,'Select '+names[i]+' for an invite',`aria-pressed="${selected}" aria-describedby="qTimes${i}"`);
 return `<div class="qSlot">${choose+qButton('remove',i,svg('close'),false,'Leave queue for '+names[i])}</div>`
}
function qMast(){
 const f=qSession.map,n=qQueues.size,full=n===names.length;
 const missing=names.map((_,i)=>i).filter(i=>!qQueues.has(i));
 const add=i=>qButton('add',i,face(i)+'<span>+ '+names[i]+'</span>',false,'Add '+names[i]);
 const tickets=n===1?`<div class="qTicket"><div class="qOpponent"><small><i></i> Queued</small><b>${names[f]}</b></div>${qTimes(qSession)}</div>`:
 `<div class="qTickets" role="group" aria-label="${n} queues · choose an invite">${Array.from(qQueues.values(),qTicket).join('')}</div>`;
 const button=full?'<b class="qFull">4 queues</b>':qButton('queues',0,'+ Queue',false,'Add queue · '+n+' of 4','aria-expanded="false" aria-controls="qChooser"');
 return `<div class="qHeader"><div class="qMast">
 <div class="qId"><button type="button" class="qLock"></button><div class="qArt">${face(f)}</div><div><small>${teams[side]} <i>✦</i> Simulation</small><h2 id="qTitle"><em>PvP</em> Report</h2></div></div>
 ${tickets}
 <div class="qTopBtns">${qButton('min',0,'<span>−</span>',false,n===1?'Minimize and keep the timer':'Minimize and stay queued')+qButton('leave',0,svg('close'),false,n===1?'End simulated queue':'End '+n+' simulated queues')+button}</div></div>
 <div id="qChooser" hidden role="group" aria-label="Add queue">
 ${missing.map(add).join('')}${missing.length>1?qButton('all',0,'All 4 BGs',false,'Join all remaining queues'):''}</div></div>`
}
function qToggleChooser(open){
 const chooser=$('#qChooser'),button=$('#qBoard [data-q=queues]');
 chooser.hidden=!open;
 button.setAttribute('aria-expanded',String(open));
 (open?chooser.querySelector('button'):button).focus({preventScroll:true})
}
function qFoot(){
 const multi=qQueues.size>1;
 const note=Array.from(qQueues.values()).some(e=>e.avg==null)?multi?'N/A means the average is unavailable.':'Average wait unavailable.':'The average is not a countdown.';
 const label='Simulate invite'+(multi?' · '+ids[qSession.map]:'')+' '+svg('arrow');
 return `<div class="qFoot"><small>${svg('time')}Sample data · ${note}</small><div>${qButton('log',0,'+ Add result')+qButton('invite',0,label,false,multi?'Simulate invite · '+names[qSession.map]:'')}</div><button type="button" class="qGrip" aria-label="Resize report" title="Drag to resize or use the arrow keys"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 18L18 4M11 18l7-7"/></svg></button></div>`
}
function qRefreshQueues(key){
 // Leave the chart, scroll position, log form and in-progress forecast untouched.
 qBoard.classList.add('qStill');
 $('#qBoard .qHeader').outerHTML=qMast();
 $('#qBoard .qFoot').outerHTML=qFoot();
 $('.lineup').outerHTML=queueLaunch();
 const strip=$('#qBoard .qStrip');
 if(strip&&qFilter===-1)strip.innerHTML=qRepStrip(qSession.map);
 const focus=key==='queue'?null:$('#qBoard [data-q=queues]');
 (focus||$('#qBoard [data-q=queue].qOn'))?.focus({preventScroll:true});
 qTick()
}
function qDraw(keep=false){
 qBoard.classList.toggle('qStill',keep);
 const y=keep?qBoard.scrollTop:0,focus=qBoard.contains(document.activeElement)?document.activeElement:null;
 const key=focus?.dataset.q,idx=focus?.dataset.i;
 const tabs=[['board','Overview',qBadge],['session','Session',svg('time')],['best','Records',qCup],['rep','Reputation',svg('flag')]];
 qBoard.innerHTML=qMast()+`<div class="qTabs">${tabs.map(([k,v,ic])=>qChoice('tab',k,ic+'<span>'+v+'</span>',qPage===k||qPage==='log'&&k==='session')).join('')}</div>
 <div class="qContent">${({board:qOverview,session:qSessionView,best:qRecords,rep:qReputation,log:qLog})[qPage]()}</div>`+qFoot();
 if(qBoard.open){
  const target=key&&all('#qBoard [data-q]').find(el=>el.dataset.q===key&&el.dataset.i===idx);
  (target||$('#qBoard .qTabs .qOn'))?.focus({preventScroll:true});
  qBoard.scrollTop=y
 }
}
function qHeading(t,n=''){return `<div class="qHeading"><h3>${t}</h3>${n}</div>`}
const qPill=s=>`<span class="qPill">${s}</span>`;
const qCaption=(name,n,c='')=>`<div class="qNumber ${c} ${String(n).length>6?'long':''}"><strong>${typeof n==='number'?qNum(n):n}</strong><small>${name}</small></div>`;
function qRadar(s){
 const part=(s.wr||0)*100;
 return `<div class="qRadar">
 <svg viewBox="0 0 120 120" role="img" aria-label="${qPct(s.wr)} win rate">
 <circle cx="60" cy="60" r="54" fill="#170d27" stroke="#443257" stroke-width="1.5"/>
 <circle cx="60" cy="60" r="46" fill="none" stroke="${s.n?'#fa418c':'#4d3559'}" stroke-width="12"/>
 <circle cx="60" cy="60" r="46" fill="none" stroke="#82789f" stroke-width="12" pathLength="100" stroke-dasharray="${100*(s.t+s.w)/(s.n||1)} 100" transform="rotate(-90 60 60)"/>
 <circle class="qScore" cx="60" cy="60" r="46" fill="none" stroke="#49f3dd" stroke-width="12" pathLength="100" stroke-dasharray="${part} 100" transform="rotate(-90 60 60)"/>
 <circle cx="60" cy="60" r="54" fill="none" stroke="#fffbe1" stroke-opacity=".55" stroke-width="2" pathLength="100" stroke-dasharray=".35 2.15"/>
 </svg><div><strong>${s.wr==null?'N/A':qDec(part)+'<em>%</em>'}</strong><small>Wins</small></div></div>`
}
function qSplit(s){return `<div class="qSplit" aria-hidden="true"><i style="width:${100*s.w/(s.n||1)}%"></i><b style="width:${100*s.l/(s.n||1)}%"></b></div>`}
function qFilterList(){
 return `<div class="qFilters">${[-1,0,1,2,3].map(i=>qChoice('filter',i,i<0?'All BGs':ids[i],qFilter===i,i<0?'All maps':names[i])).join('')}</div>`
}
function qMapCompare(){
 const s=qStats(qRows(qFilter));
 return `<section class="qPane qCompare">${qHeading('Win rate',qChoice('filter',-1,'All BGs',qFilter===-1))}
 <div class="qTotal">${qRadar(s)}<div><small>${qFilter<0?'Since tracking began':names[qFilter]}</small>
 <div class="qWins">${qCaption('Wins',s.w,'win')+qCaption('Losses',s.l,'loss')+qCaption('Matches',s.n)}</div>
 <p>${s.t?s.t+' draws · ':''}${s.n?qNum(s.k)+' KO  ·  '+qNum(s.d)+' deaths  ·  '+s.kd+' K/D':'No results yet'}</p></div></div>
 <div class="qRails">${names.map((n,i)=>{
 const a=qStats(qRows(i));
 return qChoice('filter',i,face(i)+`<div><div class="qMapLine"><b>${n}</b><span>${a.w} W · ${a.l} L${a.t?' · '+a.t+' D':''}</span></div>${qSplit(a)}</div><strong>${qPct(a.wr)}</strong>`,i===qFilter,'Filter results · '+n)
 }).join('')}</div></section>`
}
const qFields={k:'KO',d:'Deaths',honor:'Honor',rep:'Rep.'};
function qGraph(){
 const a=qRows(qFilter).slice(-12),z=qMetric;
 if(!a.length)return '<p>No matches to plot.</p>';
 const high=Math.max(1,...a.map(o=>o[z])),peak=high<20?Math.ceil(high/4)*4:Math.ceil(high/40)*40;
 const pick=qPick>=0&&qPick<a.length?qPick:a.length-1;
 const pts=a.map((r,i)=>[24+i*412/Math.max(a.length-1,1),109-r[z]*98/peak]);
 const linePath=pts.map(([x,y],i)=>(i?'L':'M')+x+' '+y).join('');
 const row=a[pick];
 const last=qRows(qFilter).slice(-24,-12);
 const mean=qSum(a,z)/a.length;
 const diff=last.length===a.length?mean-qSum(last,z)/last.length:null;
 return `<div class="qGraph"><div class="qMetrics">${Object.keys(qFields).map(k=>qChoice('metric',k,qFields[k],z===k)).join('')}</div>
 <div class="qPlot"><div class="qTicks">${[peak,peak/2,0].map(v=>'<small>'+v+'</small>').join('')}</div>
 <div class="qGrid"><svg viewBox="0 0 460 120" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="qFill" x1="0" x2="0" y1="0" y2="1"><stop stop-color="#ffdd00" stop-opacity=".57"/><stop offset="1" stop-color="#ff5a12" stop-opacity=".04"/></linearGradient></defs>
 <path d="M0 11H460M0 60H460M0 109H460" stroke="#f4c8ff48" fill="none" stroke-dasharray="4 4"/>
 <path fill="url(#qFill)" d="${linePath}L${pts.at(-1)[0]} 109H24Z"/>
 <path class="qStroke" d="${linePath}" stroke="#ffe734" stroke-linejoin="round" fill="none" stroke-width="3.6" pathLength="1"/></svg>
 ${pts.map(([x,y],i)=>qButton('pick',i,'<i></i><small>'+['L','W','D'][a[i].result]+'</small>',pick===i,names[a[i].map]+' · '+qVs[a[i].result]+' · '+a[i][z]+' '+qFields[z],`style="left:${x/4.6}%;--val:${y/120}" data-result="${a[i].result}" aria-pressed="${pick===i}"`)).join('')}</div></div>
 <div class="qTooltip" aria-live="polite"><b>${ids[row.map]} · ${qVs[row.result]}</b><span>${qNum(row[z])} ${qFields[z]} · ${qDur(row.minutes*60)}</span></div>
 <div class="qTrend"><span>Average <b>${qDec(mean)} ${qFields[z]}</b></span>${diff==null?'':`<span><b class="${Math.abs(diff)<.05?'':(diff>0)!==(z==='d')?'win':'loss'}">${diff>0?'+':''}${qDec(diff)}</b> vs. previous 12</span>`}</div></div>`
}
function qOverview(){
 const a=qStats(qRows(qFilter,true)),b=qRows(qFilter).slice(-12),i=qFilter===-1?qSession.map:qFilter;
 return `<div class="qOverview">${qMapCompare()}<section class="qPane qRecent">
 <div class="qFlash">${move(1)}<div><small>Session · ${qFilter===-1?'All BGs':ids[qFilter]}</small><b>${a.n} ${a.n===1?'match':'matches'} · ${a.w} W / ${a.l} L${a.t?' / '+a.t+' D':''}</b></div>${qCaption('KO',a.k)+qCaption('Deaths',a.d)+qCaption('K/D',a.kd)}</div>
 ${qHeading('Recent form',qPill(b.length+' recent matches'))}${qGraph()}</section>
 <section class="qPane qStrip">${qRepStrip(i)}</section></div>`
}

function qSessionView(){
 const list=qRows(qFilter,true),a=qStats(list);
 return `<section class="qPane qSessionView">${qHeading('Current session',qFilterList())}
 <div class="qMosaic">${qCaption('Matches',a.n)+qCaption('Wins',a.w,'win')+qCaption('Losses',a.l,'loss')+qCaption('Win rate',qPct(a.wr))+qCaption('KO',a.k)+qCaption('Deaths',a.d)+qCaption('K/D',a.kd,'gold')}</div>
 <div class="qRibbon">${qCaption('Honorable kills',a.hk)+qCaption('Honor',a.honor)+qCaption('Honor / BG hour',a.mins?Math.round(a.honor*60/a.mins):'N/A')+qCaption('Reputation',qNum(a.rep)+' pts')+qCaption('Time in BGs',qDur(a.mins*60))+qCaption('Win streak',a.streak)}</div>
 <div class="qSub"><b>Newest first</b><span>${a.t?a.t+' draws · ':''}KO = personal killing blows</span></div>
 ${list.length?`<div class="qTable" tabindex="0" aria-label="Session matches"><table><thead><tr>${['Map','Result','KO','Deaths','K/D','HK','Honor','Rep.','Duration'].map(t=>'<th>'+t+'</th>').join('')}</tr></thead><tbody>
 ${list.reverse().map(r=>`<tr><th>${face(r.map)}${names[r.map]}</th><td class="${['loss','win',''][r.result]}">${qVs[r.result]}</td><td>${r.k}</td><td>${r.d}</td><td>${qRatio(r.k,r.d)}</td><td>${r.hk}</td><td>${qNum(r.honor)}</td><td>+${qNum(r.rep)}</td><td>${qDur(r.minutes*60)}</td></tr>`).join('')}</tbody></table></div>`:'<p class="qEmpty">No completed matches for this filter. Add a sample result or change the filter.</p>'}
 <div class="qSub"><span>${qProfile().change||'Your session spans queues. Records are tracked separately.'}</span>${qButton('new',0,'New session',false,'Reset simulated session totals only')}</div>
 </section>`
}
function qRecords(){
 return `<section class="qPane qRecords">${qHeading('Personal bests',qPill('Since tracking began'))}
 <div class="qLaurels">${names.map((name,i)=>{
  const a=qRows(i),s=qStats(a);
  const ratio=a.filter(r=>r.d>0).sort((a,b)=>b.k/b.d-a.k/a.d||b.k-a.k)[0];
  const max=Math.max(0,...a.map(r=>r.k));
  const clean=a.filter(r=>!r.d&&r.k).sort((a,b)=>b.k-a.k)[0];
  return `<div class="qCard"><div class="qPortrait">${face(i)}<div>${qCup}<small>${s.n} matches</small></div></div><h4>${name}</h4>
  <div class="qBest"><small>Best K/D</small><strong>${ratio?qRatio(ratio.k,ratio.d):'N/A'}</strong><span>${ratio?ratio.k+' KO / '+ratio.d+' death'+(ratio.d===1?'':'s'):'No data'}</span></div>
  ${[['Most KOs',max],['Deathless',clean?clean.k+' KO':'N/A'],['Overall K/D',s.kd],['Win streak',s.best],['Honor in one BG',qNum(Math.max(...a.map(r=>r.honor),0))]].map(([t,n])=>`<div class="qFact"><span>${t}</span><b>${n}</b></div>`).join('')}</div>`
 }).join('')}</div>
 <p class="qNote">Best K/D counts matches with at least one death. Deathless matches have their own record. Overall K/D divides total killing blows by total deaths.</p></section>`
}
function qRepInfo(i){
 const n=qProfile().rep[i],rank=qSteps.filter(s=>n>=s).length-1;
 const played=qRows(i),sample=played.slice(-20),a=qStats(sample),toGo=42000-n;
 const avg=k=>{const list=sample.filter(x=>x.result===k);return qRate(qSum(list,'rep'),list.length)};
 const gainV=avg(1),gainD=avg(0),rate=qRate(a.w,a.w+a.l);
 const nLeft=g=>!toGo?0:g>0?Math.ceil(toGo/g):null;
 const gain=qRate(a.rep,a.n);
 return {n,rank,toGo,a,rate,gainV,gainD,gain,nLeft,v:nLeft(gainV),d:nLeft(gainD),mixed:nLeft(gain)}
}
function qTrack(i,s){
 return `<div class="qProgress"><div class="qRepLabel"><b>${qFactions[side][i]}</b><span>Total · ${qNum(s.n)} / 42,000</span></div>
 <div class="qGauge" role="meter" aria-label="Road to Exalted" aria-valuemin="0" aria-valuemax="42000" aria-valuenow="${s.n}"><i style="width:${s.n/420}%"></i></div></div>`
}
function qRepStrip(i){
 const s=qRepInfo(i);
 return `<div class="qSeal">${move(2)}<div><small>${qRanks[s.rank]} · ${ids[i]}</small><b>${s.toGo?'Exalted':'Exalted!'}</b></div></div>${qTrack(i,s)}
 ${qCaption('Points left',s.toGo)}${qCaption('Est. matches',s.mixed??'N/A','gold')}${qButton('detail',i,'Forecast '+svg('arrow'))}`
}
function qModel(i,s){
 const target=qGoal??Math.round(s.rate*100);
 const p=target/100;
 if(s.gainV==null&&p>0||s.gainD==null&&p<1)return 'Not enough data';
 const n=s.nLeft(p*s.gainV+(1-p)*s.gainD);
 if(n==null)return 'No gain recorded';
 const wins=Math.round(n*p);
 return `<strong>≈ ${qNum(n)} matches</strong> <span>${qNum(wins)} W · ${qNum(n-wins)} L</span>`
}
function qReputation(){
 const i=qRep,s=qRepInfo(i);
 const progress=s.rank===4?'Goal reached':qRanks[s.rank]+' · '+qNum(s.n-qSteps[s.rank])+' / '+qNum(qSteps[s.rank+1]-qSteps[s.rank])+' pts';
 return `<div class="qRepGrid"><section class="qPane qFactions">${qHeading('Reputation',qPill(teams[side]))}${names.map((label,j)=>{
 const r=qRepInfo(j);
 return qChoice('faction',j,face(j)+`<div><b>${label}</b><span>${qRanks[r.rank]} · ${qNum(r.toGo)} pts left</span><div class="qGauge"><i style="width:${r.n/420}%"></i></div></div>`,j===i,label+' · '+qFactions[side][j])
 }).join('')}</section>
 <section class="qPane qRepDetails">${qHeading('Road to Exalted',qPill(ids[i]))}
 ${qTrack(i,s)}<div class="qSub"><span>${progress}</span><b>${qNum(s.toGo)} pts left</b></div>
 ${s.toGo?`<div class="qScenarios">${[['Wins only',s.v,s.gainV,'win'],['Current pace',s.mixed,s.gain,'gold'],['Losses only',s.d,s.gainD,'loss']].map(([t,g,n,c])=>`<div class="${c}"><small>${t}</small><strong>${g==null?'N/A':'≈ '+qNum(g)}</strong><span>${n==null?'No data':qDec(n)+' pts / BG'}</span></div>`).join('')}</div>
 <div class="qModel"><label for="qForecast">If I win <output id="qTarget">${qGoal??Math.round(s.rate*100)}%</output> of decisive matches</label>
 <input type="range" id="qForecast" min="0" max="100" value="${qGoal??Math.round(s.rate*100)}">
 <div id="qPrediction" aria-live="polite">${qModel(i,s)}</div></div>`:'<div class="qAchieved">'+qCup+'<b>Exalted!</b><span>Goal reached · 0 matches left</span></div>'}
 <p class="qNote">Sample of ${s.a.n} matches · ${s.a.w} W / ${s.a.l} L${s.a.t?' / '+s.a.t+' D':''}. Estimates use average gains. The slider excludes draws. Quests and bonuses may change the outcome.</p>
 </section></div>`
}
function qLog(){
 const opt=(a,v)=>a.map((n,j)=>`<option value="${j}" ${v===j?'selected':''}>${n}</option>`).join('');
 return `<form class="qPane qLog" id="qTest">${qHeading('Add match',qPill('Local simulation'))}
 <p>See how a match changes your session, records and forecasts. Reloading the page restores the original sample.</p>
 <div class="qForm"><label>Map<select name="map">${opt(names,qFilter<0?qSession.map:qFilter)}</select></label>
 <label>Result<select name="result">${opt(qVs,1)}</select></label>
 ${[['k','Personal KOs',15,0,999],['d','Deaths',2,0,999],['hk','Honorable kills',28,0,9999],['honor','Honor',390,0,99999],['rep','Reputation gained',340,0,42000],['minutes','Minutes played',16,1,1440]].map(([id,label,val,min,max])=>`<label>${label}<input required type="number" min="${min}" max="${max}" step="1" name="${id}" value="${val}"></label>`).join('')}
 </div><div class="qFormActions">${qButton('tab','session','Cancel')}<button type="submit">Add to session ${svg('arrow')}</button></div></form>`
}
function qShowPoint(i){
 const a=qRows(qFilter).slice(-12),r=a[i<0?a.length-1:i],tip=$('.qTooltip');
 if(!tip||!r)return;
 tip.querySelector('b').textContent=ids[r.map]+' · '+qVs[r.result];
 tip.querySelector('span').textContent=qNum(r[qMetric])+' '+qFields[qMetric]+' · '+qDur(r.minutes*60)
}
for(const action of ['pointerover','focusin','pointerout','focusout'])qBoard.addEventListener(action,e=>{
 const point=e.target.closest('[data-q=pick]');
 if(point)qShowPoint(action==='pointerover'||action==='focusin'?+point.dataset.i:qPick)
});
qBoard.addEventListener('submit',e=>{
 e.preventDefault();if(e.target.id!=='qTest'||!e.target.reportValidity())return;
 const rec=Object.fromEntries(Array.from(new FormData(e.target),([k,v])=>[k,+v]));
 const pf=qProfile(),previous=qRows(rec.map);
 const medals=[];
 if(previous.length&&rec.k>Math.max(...previous.map(r=>r.k)))medals.push('KO');
 if(rec.d&&rec.k/rec.d>Math.max(0,...previous.filter(r=>r.d).map(r=>r.k/r.d)))medals.push('K/D');
 if(!rec.d&&rec.k>Math.max(0,...previous.filter(r=>!r.d).map(r=>r.k)))medals.push('deathless');
 rec.rep=Math.min(rec.rep,42000-pf.rep[rec.map]);
 pf.rep[rec.map]+=rec.rep;pf.rows.push(rec);pf.change=names[rec.map]+' · '+qVs[rec.result]+' · +'+qNum(rec.rep)+' pts'+(medals.length?' · ★ New record '+medals.join(' and '):'');
 qPage='session';qFilter=-1;qGoal=null;qPick=-1;qRep=rec.map;play('Call');qDraw()
});
qBoard.addEventListener('input',e=>{
 if(e.target.id!=='qForecast')return;
 qGoal=+e.target.value;$('#qTarget').textContent=qGoal+'%';$('#qPrediction').innerHTML=qModel(qRep,qRepInfo(qRep))
});
qBoard.addEventListener('click',e=>{
 const hit=e.target.closest('button[data-q]');if(!hit)return;
 const key=hit.dataset.q,v=hit.dataset.i,i=+v;
 play('Tap');
 switch(key){
 case 'queues':return qToggleChooser($('#qChooser').hidden);
 case 'add':qJoin(i);return qRefreshQueues(key);
 case 'all':{
  const now=Date.now();
  names.forEach((_,j)=>qJoin(j,now));return qRefreshQueues(key)
 }
 case 'queue':qSession=qQueues.get(i);return qRefreshQueues(key);
 case 'remove':
  if(qQueues.size===1)return qExit(false);
  qRemove(i);return qRefreshQueues(key);
 case 'invite':return qExit(true);
 case 'leave':return qExit(false);
 case 'min':return qMinimize();
 case 'tab':qPage=v;break;
 case 'filter':qFilter=i;qPick=-1;qRep=i===-1?qSession.map:i;qGoal=null;break;
 case 'metric':qMetric=v;break;
 case 'pick':qPick=i;
  for(const b of all('.qGrid button')){const selected=+b.dataset.i===i;b.classList.toggle('qOn',selected);b.setAttribute('aria-pressed',String(selected))}
  qShowPoint(i);return;
 case 'detail':qPage='rep';qRep=i;qGoal=null;break;
 case 'faction':qRep=i;qGoal=null;break;
 case 'new':qProfile().start=qProfile().rows.length;qProfile().change='New session · records and reputation kept';qFilter=-1;break;
 case 'log':qPage='log';break;
 default:return
 }
 qDraw(!['tab','detail','log'].includes(key))
});
