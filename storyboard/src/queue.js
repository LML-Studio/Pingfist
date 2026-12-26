
// Queue laboratory. Synthetic profiles are isolated from game data, review notes and match callouts.
const qBoard=$('#qBoard');
const qFactions=[
 ['Silverwing Sentinels','The League of Arathor','Theramore Expeditionary Force','Stormpike Guard'],
 ['Warsong Outriders','The Defilers','Darkspear Raiders','Frostwolf Clan']
];
const qRanks=['Neutre','Amical','Honoré','Révéré','Exalté'];
const qSteps=[0,3000,9000,21000,42000];
const qFmt=new Intl.NumberFormat('fr-CA');
const qNum=n=>qFmt.format(n);
const qDec=(n,d=1)=>n.toLocaleString('fr-CA',{minimumFractionDigits:d,maximumFractionDigits:d});
const qPct=n=>n==null?'N/D':qDec(n*100)+' %';
const qDur=sec=>sec>=3600?Math.floor(sec/3600)+' h '+String(Math.floor(sec%3600/60)).padStart(2,'0'):Math.floor(sec/60)+' min';
const qClock=n=>[...(n>=3600?[Math.floor(n/3600)]:[]),Math.floor(n%3600/60),n%60].map(i=>String(i).padStart(2,'0')).join(':');
const qSum=(a,key)=>a.reduce((s,e)=>s+e[key],0);
const qRate=(n,d)=>d?n/d:null;
const qRatio=(k,d)=>d?qDec(k/d,2):k?'Sans mort':'N/D';
const qBadge='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 20h18M5 16v-5h2v5zM11 16V4h2v12zM17 16V8h2v8z"/></svg>';
const qCup='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 3h12v6a6 6 0 0 1-12 0zM6 5H2q0 7 5 7m11-7h4q0 7-5 7M12 15v5M7 21h10"/></svg>';
const qButton=(act,val,body,on=false,desc='',attrs='')=>`<button type="button" data-q="${act}" data-i="${val}" class="${on?'qOn':''}" ${desc?attr(desc):''} ${attrs}>${body}</button>`;
const qChoice=(a,i,label,on,hint='')=>qButton(a,i,label,on,hint,'aria-pressed="'+on+'"');
const qVs=['Défaite','Victoire','Égalité'];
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
 const title=many?'Revoir les '+qQueues.size+' files · chrono '+names[qSession.map]:qSession?'Revoir les statistiques de la file':'Simuler une file PvP · voir mes statistiques';
 return b('lineup',0,icon+'<span>'+(qSession?qElapsed():'File PvP')+'</span>','lineup',title,prepare>Date.now()?'disabled':'')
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
 toast(invite?'Invitation simulée · '+title+' · '+(left?left===1?'1 file conservée':left+' files conservées':'panneau retiré'):count===1?'File simulée terminée':'Files simulées terminées')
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
 const avg=entry.avg==null?'<span aria-label="Indisponible">N/D</span>':qClock(entry.avg);
 return `<div class="qTiming" id="qTimes${entry.map}"><div><small>Attente</small><strong ${id} data-clock="${entry.map}">${qElapsed(entry)}</strong></div><div><small>Moyenne</small><strong>${avg}</strong></div></div>`
}
function qTicket(entry){
 const i=entry.map,selected=entry===qSession;
 const label=`<b><span>${names[i]}</span><em>${ids[i]}</em></b>`+qTimes(entry);
 const choose=qButton('queue',i,label,selected,'Choisir '+names[i]+' pour l’invitation',`aria-pressed="${selected}" aria-describedby="qTimes${i}"`);
 return `<div class="qSlot">${choose+qButton('remove',i,svg('close'),false,'Retirer la file '+names[i])}</div>`
}
function qMast(){
 const f=qSession.map,n=qQueues.size,full=n===names.length;
 const missing=names.map((_,i)=>i).filter(i=>!qQueues.has(i));
 const add=i=>qButton('add',i,face(i)+'<span>+ '+names[i]+'</span>',false,'Ajouter '+names[i]);
 const tickets=n===1?`<div class="qTicket"><div class="qOpponent"><small><i></i> En file</small><b>${names[f]}</b></div>${qTimes(qSession)}</div>`:
 `<div class="qTickets" role="group" aria-label="${n} files · choisir une invitation">${Array.from(qQueues.values(),qTicket).join('')}</div>`;
 const button=full?'<b class="qFull">4 files</b>':qButton('queues',0,'+ File',false,'Ajouter une file · '+n+' sur 4','aria-expanded="false" aria-controls="qChooser"');
 return `<div class="qHeader"><div class="qMast">
 <div class="qId"><div class="qArt">${face(f)}</div><div><small>${teams[side]} <i>✦</i> Simulation</small><h2 id="qTitle">Bilan <em>PvP</em></h2></div></div>
 ${tickets}
 <div class="qTopBtns">${qButton('min',0,'<span>−</span>',false,n===1?'Réduire et garder le chrono':'Réduire et garder les files')+qButton('leave',0,svg('close'),false,n===1?'Terminer la simulation de file':'Terminer les '+n+' files simulées')+button}</div></div>
 <div id="qChooser" hidden role="group" aria-label="Ajouter une file">
 ${missing.map(add).join('')}${missing.length>1?qButton('all',0,'Les 4 BG',false,'Ajouter toutes les files manquantes'):''}</div></div>`
}
function qToggleChooser(open){
 const chooser=$('#qChooser'),button=$('#qBoard [data-q=queues]');
 chooser.hidden=!open;
 button.setAttribute('aria-expanded',String(open));
 (open?chooser.querySelector('button'):button).focus({preventScroll:true})
}
function qFoot(){
 const multi=qQueues.size>1;
 const note=Array.from(qQueues.values()).some(e=>e.avg==null)?multi?'N/D indique une moyenne indisponible.':'Moyenne de file indisponible.':'La moyenne ne prédit pas le départ.';
 const label='Simuler l’invitation'+(multi?' · '+ids[qSession.map]:'')+' '+svg('arrow');
 return `<div class="qFoot"><small>${svg('time')}Exemples fictifs · ${note}</small><div>${qButton('log',0,'+ Bilan simulé')+qButton('invite',0,label,false,multi?'Simuler l’invitation · '+names[qSession.map]:'')}</div></div>`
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
 const tabs=[['board','Vue d’ensemble',qBadge],['session','Session',svg('time')],['best','Records',qCup],['rep','Réputations',svg('flag')]];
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
 <svg viewBox="0 0 120 120" role="img" aria-label="${qPct(s.wr)} de victoires">
 <circle cx="60" cy="60" r="54" fill="#170d27" stroke="#443257" stroke-width="1.5"/>
 <circle cx="60" cy="60" r="46" fill="none" stroke="${s.n?'#fa418c':'#4d3559'}" stroke-width="12"/>
 <circle cx="60" cy="60" r="46" fill="none" stroke="#82789f" stroke-width="12" pathLength="100" stroke-dasharray="${100*(s.t+s.w)/(s.n||1)} 100" transform="rotate(-90 60 60)"/>
 <circle class="qScore" cx="60" cy="60" r="46" fill="none" stroke="#49f3dd" stroke-width="12" pathLength="100" stroke-dasharray="${part} 100" transform="rotate(-90 60 60)"/>
 <circle cx="60" cy="60" r="54" fill="none" stroke="#fffbe1" stroke-opacity=".55" stroke-width="2" pathLength="100" stroke-dasharray=".35 2.15"/>
 </svg><div><strong>${s.wr==null?'N/D':qDec(part)+'<em>%</em>'}</strong><small>Victoires</small></div></div>`
}
function qSplit(s){return `<div class="qSplit" aria-hidden="true"><i style="width:${100*s.w/(s.n||1)}%"></i><b style="width:${100*s.l/(s.n||1)}%"></b></div>`}
function qFilterList(){
 return `<div class="qFilters">${[-1,0,1,2,3].map(i=>qChoice('filter',i,i<0?'Tous les BG':ids[i],qFilter===i,i<0?'Toutes les cartes':names[i])).join('')}</div>`
}
function qMapCompare(){
 const s=qStats(qRows(qFilter));
 return `<section class="qPane qCompare">${qHeading('Taux de victoire',qChoice('filter',-1,'Tous les BG',qFilter===-1))}
 <div class="qTotal">${qRadar(s)}<div><small>${qFilter<0?'Depuis le début du suivi':names[qFilter]}</small>
 <div class="qWins">${qCaption('Victoires',s.w,'win')+qCaption('Défaites',s.l,'loss')+qCaption('Matchs',s.n)}</div>
 <p>${s.t?s.t+' nul(s) · ':''}${s.n?qNum(s.k)+' KO  ·  '+qNum(s.d)+' morts  ·  '+s.kd+' K/D':'Aucun résultat enregistré'}</p></div></div>
 <div class="qRails">${names.map((n,i)=>{
 const a=qStats(qRows(i));
 return qChoice('filter',i,face(i)+`<div><div class="qMapLine"><b>${n}</b><span>${a.w} V · ${a.l} D${a.t?' · '+a.t+' N':''}</span></div>${qSplit(a)}</div><strong>${qPct(a.wr)}</strong>`,i===qFilter,'Filtrer les résultats · '+n)
 }).join('')}</div></section>`
}
const qFields={k:'KO',d:'Morts',honor:'Honneur',rep:'Réput.'};
function qGraph(){
 const a=qRows(qFilter).slice(-12),z=qMetric;
 if(!a.length)return '<p>Aucune partie à tracer.</p>';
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
 ${pts.map(([x,y],i)=>qButton('pick',i,'<i></i><small>'+['D','V','N'][a[i].result]+'</small>',pick===i,names[a[i].map]+' · '+qVs[a[i].result]+' · '+a[i][z]+' '+qFields[z],`style="left:${x/4.6}%;--val:${y/120}" data-result="${a[i].result}" aria-pressed="${pick===i}"`)).join('')}</div></div>
 <div class="qTooltip" aria-live="polite"><b>${ids[row.map]} · ${qVs[row.result]}</b><span>${qNum(row[z])} ${qFields[z]} · ${qDur(row.minutes*60)}</span></div>
 <div class="qTrend"><span>Moyenne <b>${qDec(mean)} ${qFields[z]}</b></span>${diff==null?'':`<span><b class="${Math.abs(diff)<.05?'':(diff>0)!==(z==='d')?'win':'loss'}">${diff>0?'+':''}${qDec(diff)}</b> vs 12 précédents</span>`}</div></div>`
}
function qOverview(){
 const a=qStats(qRows(qFilter,true)),b=qRows(qFilter).slice(-12),i=qFilter===-1?qSession.map:qFilter;
 return `<div class="qOverview">${qMapCompare()}<section class="qPane qRecent">
 <div class="qFlash">${move(1)}<div><small>Session · ${qFilter===-1?'Tous les BG':ids[qFilter]}</small><b>${a.n} ${a.n===1?'match':'matchs'} · ${a.w} V / ${a.l} D${a.t?' / '+a.t+' N':''}</b></div>${qCaption('KO',a.k)+qCaption('Morts',a.d)+qCaption('K/D',a.kd)}</div>
 ${qHeading('Forme récente',qPill(b.length+' derniers matchs'))}${qGraph()}</section>
 <section class="qPane qStrip">${qRepStrip(i)}</section></div>`
}

function qSessionView(){
 const list=qRows(qFilter,true),a=qStats(list);
 return `<section class="qPane qSessionView">${qHeading('Session en cours',qFilterList())}
 <div class="qMosaic">${qCaption('Matchs',a.n)+qCaption('Victoires',a.w,'win')+qCaption('Défaites',a.l,'loss')+qCaption('Taux de vict.',qPct(a.wr))+qCaption('KO',a.k)+qCaption('Morts',a.d)+qCaption('K/D',a.kd,'gold')}</div>
 <div class="qRibbon">${qCaption('Victoires honorables',a.hk)+qCaption('Honneur',a.honor)+qCaption('Honneur / h de BG',a.mins?Math.round(a.honor*60/a.mins):'N/D')+qCaption('Réputation',qNum(a.rep)+' pts')+qCaption('Temps en BG',qDur(a.mins*60))+qCaption('Victoires de suite',a.streak)}</div>
 <div class="qSub"><b>Le plus récent en premier</b><span>${a.t?a.t+' nul(s) · ':''}KO = coups décisifs personnels</span></div>
 ${list.length?`<div class="qTable" tabindex="0" aria-label="Matchs de cette session"><table><thead><tr>${['Terrain','Résultat','KO','Morts','K/D','VH','Honneur','Réput.','Durée'].map(t=>'<th>'+t+'</th>').join('')}</tr></thead><tbody>
 ${list.reverse().map(r=>`<tr><th>${face(r.map)}${names[r.map]}</th><td class="${['loss','win',''][r.result]}">${qVs[r.result]}</td><td>${r.k}</td><td>${r.d}</td><td>${qRatio(r.k,r.d)}</td><td>${r.hk}</td><td>${qNum(r.honor)}</td><td>+${qNum(r.rep)}</td><td>${qDur(r.minutes*60)}</td></tr>`).join('')}</tbody></table></div>`:'<p class="qEmpty">Aucun match terminé dans cette sélection. Ajoute un bilan simulé ou change de filtre.</p>'}
 <div class="qSub"><span>${qProfile().change||'La session se poursuit d’une file à la suivante. Les records restent séparés.'}</span>${qButton('new',0,'Nouvelle session',false,'Vider uniquement le compteur de session simulée')}</div>
 </section>`
}
function qRecords(){
 return `<section class="qPane qRecords">${qHeading('Records personnels',qPill('Depuis le début du suivi'))}
 <div class="qLaurels">${names.map((name,i)=>{
  const a=qRows(i),s=qStats(a);
  const ratio=a.filter(r=>r.d>0).sort((a,b)=>b.k/b.d-a.k/a.d||b.k-a.k)[0];
  const max=Math.max(0,...a.map(r=>r.k));
  const clean=a.filter(r=>!r.d&&r.k).sort((a,b)=>b.k-a.k)[0];
  return `<div class="qCard"><div class="qPortrait">${face(i)}<div>${qCup}<small>${s.n} matchs</small></div></div><h4>${name}</h4>
  <div class="qBest"><small>Meilleur K/D</small><strong>${ratio?qRatio(ratio.k,ratio.d):'N/D'}</strong><span>${ratio?ratio.k+' KO / '+ratio.d+' mort'+(ratio.d===1?'':'s'):'Sans donnée'}</span></div>
  ${[['Record de KO',max],['Sans mourir',clean?clean.k+' KO':'N/D'],['K/D global',s.kd],['Série de victoires',s.best],['Honneur en un BG',qNum(Math.max(...a.map(r=>r.honor),0))]].map(([t,n])=>`<div class="qFact"><span>${t}</span><b>${n}</b></div>`).join('')}</div>`
 }).join('')}</div>
 <p class="qNote">Meilleur K/D sur un match avec au moins une mort. Les matchs sans mort ont leur propre record. Le K/D global divise le total de KO par le total des morts.</p></section>`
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
 return `<div class="qProgress"><div class="qRepLabel"><b>${qFactions[side][i]}</b><span>Total · ${qNum(s.n)} / 42 000</span></div>
 <div class="qGauge" role="meter" aria-label="Progression vers Exalté" aria-valuemin="0" aria-valuemax="42000" aria-valuenow="${s.n}"><i style="width:${s.n/420}%"></i></div></div>`
}
function qRepStrip(i){
 const s=qRepInfo(i);
 return `<div class="qSeal">${move(2)}<div><small>${qRanks[s.rank]} · ${ids[i]}</small><b>${s.toGo?'Exalté':'Exalté !'}</b></div></div>${qTrack(i,s)}
 ${qCaption('Points restants',s.toGo)}${qCaption('Matchs estimés',s.mixed??'N/D','gold')}${qButton('detail',i,'Projection '+svg('arrow'))}`
}
function qModel(i,s){
 const target=qGoal??Math.round(s.rate*100);
 const p=target/100;
 if(s.gainV==null&&p>0||s.gainD==null&&p<1)return 'Données insuffisantes';
 const n=s.nLeft(p*s.gainV+(1-p)*s.gainD);
 if(n==null)return 'Aucun gain mesuré';
 const wins=Math.round(n*p);
 return `<strong>≈ ${qNum(n)} matchs</strong> <span>${qNum(wins)} V · ${qNum(n-wins)} D</span>`
}
function qReputation(){
 const i=qRep,s=qRepInfo(i);
 const progress=s.rank===4?'Objectif atteint':qRanks[s.rank]+' · '+qNum(s.n-qSteps[s.rank])+' / '+qNum(qSteps[s.rank+1]-qSteps[s.rank])+' pts';
 return `<div class="qRepGrid"><section class="qPane qFactions">${qHeading('Réputations',qPill(teams[side]))}${names.map((label,j)=>{
 const r=qRepInfo(j);
 return qChoice('faction',j,face(j)+`<div><b>${label}</b><span>${qRanks[r.rank]} · ${qNum(r.toGo)} pts restants</span><div class="qGauge"><i style="width:${r.n/420}%"></i></div></div>`,j===i,label+' · '+qFactions[side][j])
 }).join('')}</section>
 <section class="qPane qRepDetails">${qHeading('Cap sur Exalté',qPill(ids[i]))}
 ${qTrack(i,s)}<div class="qSub"><span>${progress}</span><b>${qNum(s.toGo)} pts restants</b></div>
 ${s.toGo?`<div class="qScenarios">${[['Victoires seules',s.v,s.gainV,'win'],['Rythme observé',s.mixed,s.gain,'gold'],['Défaites seules',s.d,s.gainD,'loss']].map(([t,g,n,c])=>`<div class="${c}"><small>${t}</small><strong>${g==null?'N/D':'≈ '+qNum(g)}</strong><span>${n==null?'Sans donnée':qDec(n)+' pts / BG'}</span></div>`).join('')}</div>
 <div class="qModel"><label for="qForecast">Si je gagne <output id="qTarget">${qGoal??Math.round(s.rate*100)} %</output> des matchs décisifs</label>
 <input type="range" id="qForecast" min="0" max="100" value="${qGoal??Math.round(s.rate*100)}">
 <div id="qPrediction" aria-live="polite">${qModel(i,s)}</div></div>`:'<div class="qAchieved">'+qCup+'<b>Exalté !</b><span>Objectif atteint · 0 match restant</span></div>'}
 <p class="qNote">Exemple sur ${s.a.n} matchs · ${s.a.w} V / ${s.a.l} D${s.a.t?' / '+s.a.t+' N':''}. Les colonnes estiment le nombre de matchs selon les gains moyens. Le curseur exclut les nuls. Les quêtes et bonus peuvent changer le résultat.</p>
 </section></div>`
}
function qLog(){
 const opt=(a,v)=>a.map((n,j)=>`<option value="${j}" ${v===j?'selected':''}>${n}</option>`).join('');
 return `<form class="qPane qLog" id="qTest">${qHeading('Ajouter un résultat',qPill('Simulation locale'))}
 <p>Teste l’effet d’un match terminé sur ta session, tes records et tes projections. Les exemples sont remis à zéro à l’actualisation de la page.</p>
 <div class="qForm"><label>Terrain<select name="map">${opt(names,qFilter<0?qSession.map:qFilter)}</select></label>
 <label>Résultat<select name="result">${opt(qVs,1)}</select></label>
 ${[['k','KO personnels',15,0,999],['d','Morts',2,0,999],['hk','Victoires honorables',28,0,9999],['honor','Honneur',390,0,99999],['rep','Réputation gagnée',340,0,42000],['minutes','Durée en minutes',16,1,1440]].map(([id,label,val,min,max])=>`<label>${label}<input required type="number" min="${min}" max="${max}" step="1" name="${id}" value="${val}"></label>`).join('')}
 </div><div class="qFormActions">${qButton('tab','session','Annuler')}<button type="submit">Ajouter à la session ${svg('arrow')}</button></div></form>`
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
 if(!rec.d&&rec.k>Math.max(0,...previous.filter(r=>!r.d).map(r=>r.k)))medals.push('sans mort');
 rec.rep=Math.min(rec.rep,42000-pf.rep[rec.map]);
 pf.rep[rec.map]+=rec.rep;pf.rows.push(rec);pf.change=names[rec.map]+' · '+qVs[rec.result]+' · +'+qNum(rec.rep)+' pts'+(medals.length?' · ★ Nouveau record '+medals.join(' et '):'');
 qPage='session';qFilter=-1;qGoal=null;qPick=-1;qRep=rec.map;play('Call');qDraw()
});
qBoard.addEventListener('input',e=>{
 if(e.target.id!=='qForecast')return;
 qGoal=+e.target.value;$('#qTarget').textContent=qGoal+' %';$('#qPrediction').innerHTML=qModel(qRep,qRepInfo(qRep))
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
 case 'new':qProfile().start=qProfile().rows.length;qProfile().change='Nouvelle session · records et réputations conservés';qFilter=-1;break;
 case 'log':qPage='log';break;
 default:return
 }
 qDraw(!['tab','detail','log'].includes(key))
});
