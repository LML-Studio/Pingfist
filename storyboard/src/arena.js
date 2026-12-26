// Pingfist studio. All observations and actions are local examples.
const $=s=>document.querySelector(s),all=s=>Array.from(document.querySelectorAll(s));
const esc=v=>String(v??'').replace(/[<>&"']/g,c=>({'<':'&lt;','>':'&gt;','&':'&amp;','"':'&quot;',"'":'&#39;'}[c]));
const names=['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'];
const zone=['gulch','basin','isles','pass'];
const teams=['Alliance','Horde'];
const ids=['WSG','AB','DS','AV'];
const startLines=[['Stack mid at the start! Let’s take control together!'],['1 Stables, 2 Mine, everyone else Blacksmith!','1 Farm, 2 Lumber Mill, everyone else Blacksmith!'],['Secure our bases, then take mid together!'],['Together on Galv! Secure the towers, then Relief Hut.','Together on Balinda! Secure the bunkers, then Aid Station.']];
const targets=[
['Their roof','Their tunnel','Their ramp','Their graveyard','Their Berserker Hut','Midfield','Our Berserker Hut','Our graveyard','Our ramp','Our tunnel','Our roof','Their flag room','Their second level','Their ToT','Our flag room','Our second level','Our ToT'],
['Stables','Lumber Mill','Blacksmith','Mine','Farm'],['Shipwreck Cove','Abandoned Tower','Camp','Ruins','Midfield'],
['Stormpike Aid Station','Dun Baldar North Bunker','Dun Baldar South Bunker','Irondeep Mine','Stormpike Graveyard','Icewing Bunker','Stonehearth Graveyard','Stonehearth Bunker','Snowfall Graveyard','Iceblood Tower','Iceblood Graveyard','Tower Point','Coldtooth Mine','Frostwolf Graveyard','East Frostwolf Tower','West Frostwolf Tower','Frostwolf Relief Hut','Balinda','Galvangar','Vanndar','Drek’Thar']];
const shortAV=['Aid Station','North bunker','South bunker','Irondeep','Stormpike GY','Icewing','Stonehearth GY','Stonehearth','Snowfall','Iceblood','Iceblood GY','Tower Point','Coldtooth','Frostwolf GY','East Tower','West Tower','Relief Hut','Balinda','Galvangar','Vanndar','Drek’Thar'];
const layout=[
[[62,16],[44,29],[83,24],[16,18],[76,38],[50,50],[24,62],[84,82],[17,76],[44,71],[62,84],[38,16],[50,16],[56,29],[38,84],[50,84],[56,71]],
[[21,21,0],[20,72,4],[48,48,2],[80,26,1],[78,73,3]],
[[19,24,5],[81,24,6],[19,76,7],[81,76,8],[50,50,9]],
[[13,18,14],[37,7,13],[34,18,13],[84,7,1],[67,14,14],[61,24,13],[81,32,14],[65,39,13],[18,41,14],[47,50,12],[76,52,14],[56,61,12],[16,65,1],[73,69,14],[59,78,12],[32,76,12],[51,95,15],[35,31,11],[23,53,10],[17,8,11],[36,87,10]]];
const spots=['Roof','Tunnel','Ramp','GY','Berserk','Mid','Berserk','GY','Ramp','Tunnel','Roof','Flag','2F','ToT','Flag','2F','ToT'];
const acts={inc:['Inc',0],help:['Help',1],clear:['Clear',2],attack:['Attack',3],defend:['Defend',4],mid:['Take mid',5],hold:['Hold',6],cap:['Cap now',7],protect:['Protect',4],offense:['Offense',3],efc:['EFC',8],fc:['Our FC',4],target:['Target',5],open:['Go!',11]};
const stateNames=['Allied','Contested','Enemy','Neutral'], sides=['allied','fight','enemy','neutral'];
const bands=['1–2','3–5','5–10','10+'];
const controls=[[],[0,0,1,2,0],[0,2,0,1,0],[]];
const baseActions=[['inc','help','clear'],['inc','help','clear','attack'],['attack'],['attack']];
const choices=['Keep','Test','Pass'];
const keyStore='pingfist-review-v1',prefsKey='pingfist-controls-v1';
const get=(key)=>{try{return JSON.parse(localStorage.getItem(key)||'{}')||{}}catch{return {}}};
function sanitize(v){
 const result={votes:{},notes:{},parts:{},phrases:{}};
 for(const kind of Object.keys(result)){
  for(const [k,x] of Object.entries(v?.[kind]||{}).slice(0,400)){
   if(k.length>120||['constructor','prototype','__proto__'].includes(k))continue;
   if(kind==='parts'||kind==='votes'){if(Number.isInteger(x)&&x>=0&&x<=(kind==='parts'?31:2))result[kind][k]=x}
   else if(typeof x==='string')result[kind][k]=x.slice(0,kind==='notes'?10000:255)
  }
 }
 return result
}
let notes=sanitize(get(keyStore)),prefs=get(prefsKey);
const limit=(n,a,b,d=a)=>typeof n==='number'&&isFinite(n)?Math.max(a,Math.min(n,b)):d;
let m=0,selected=-1,side=0,direction=0,role=0,mode=false,active=true,smb=false,quiet=prefs.silent===true,mutedMotion=!!prefs.quiet;
let volume=limit(prefs.volume,0,1,.35);
let scale=limit(prefs.size,304,480,350),opacity=limit(prefs.alpha,60,100,100),visible=prefs.show!==false,offX=limit(prefs.x,0,1,.97),offY=limit(prefs.y,0,1,.4),lx=limit(prefs.lx,0,1,.97),ly=limit(prefs.ly,0,1,.02),binding=['F6','F7','F8'].includes(prefs.binding)?prefs.binding:'';
let limits=[],reports=[null,null],forecast=0,tab='',currentBoost=0,called='',warn='',lock=0,showList=false,track=-1,prepare=0,fan=false,extra='',origin='',shift=false,currentTip=null,toastHandle,selectedStyle=26,routeId=0,controlsHidden=false;
let runtime=null,holding=null,dragged=0,muting=false,ideaFilter=-1;
const root=$('#floor'),sheet=$('#sheet'),start=[-1,4,4,9];
const boostNames=[['Berserker · Horde','Berserker · Alliance'],targets[1],['Restoration · Alliance','Berserker · Alliance','Restoration · Horde','Berserker · Horde'],[]];
const boosts=boostNames.map((set,k)=>set.map((n,i)=>({n,icon:k===2?(i%2?8:9):k===1?[9,8,10,9,8][i]:8,state:k===1?0:i===1?0:1,sec:k===0?43:k===2?[19,0,37,63][i]:31,until:0})));
function save(){try{localStorage.setItem(keyStore,JSON.stringify(notes));localStorage.setItem(prefsKey,JSON.stringify({volume,size:scale,show:visible,alpha:opacity,x:offX,y:offY,lx,ly,binding,quiet:mutedMotion,silent:quiet,...mix,bubbles,koDuration,arcade:arcadeOn,ambient}))}catch{toast('Storage unavailable. Export your notes before leaving.')}}
function toast(t){const el=$('#toast');el.textContent=t;el.hidden=false;el.classList.add('show');clearTimeout(toastHandle);toastHandle=setTimeout(()=>el.classList.remove('show'),2700)}
const at=(x,y)=>`left:${x}%;top:${y}%`;
const attr=(t)=>`aria-label="${esc(t)}" title="${esc(t)}"`;
const b=(code,v,content,cl='',txt='',more='')=>`<button type="button" data-do="${code}" data-val="${esc(v)}" class="${cl}" ${txt?attr(txt):''} ${more}>${content}</button>`;
const bit=(code,v,content,sel=false,txt='')=>b(code,v,content,sel?'on':'',txt,`aria-pressed="${!!sel}"`);
const token=(kind,i)=>`<i aria-hidden="true" class="ink ${kind}" style="--sx:${kind==='site'?[7.56,35.78,63.55,92.63][i%4]:(i%4)*100/3}%;--sy:${kind==='site'?[7.27,35.57,63.41,91.9][Math.floor(i/4)]:Math.floor(i/4)*50}%"></i>`;
const mark=i=>token('site',i),move=i=>token('move',i);
const face=i=>`<i class="face f${i}${(i<2)===!!side?' altFace':''}" aria-hidden="true"></i>`;
const ridge=i=>`<div aria-hidden="true" class="ridge r${i}"></div>`;
const paths={stairs:'M2 20h6v-5h5v-5h5V5h5 M4 11l7-7M4 4h7v7',sound:'M4 9h4l5-4v14l-5-4H4z M16 8q4 4 0 8 M19 5q6 7 0 14',mute:'M3 9h5l5-4v14l-5-4H3z M17 10l5 5m0-5-5 5',reset:'M4 10A8 8 0 1 1 6 18M4 4v6h6',close:'M5 5l14 14M19 5 5 19',cfg:'M4 6h5m4 0h7M4 18h10m4 0h2m-16-6h1m4 0h11M9 4h4v4H9zM5 10h4v4H5zM14 16h4v4h-4z',book:'M3 5q5-2 9 1 4-3 9-1v14q-5-2-9 1-4-3-9-1ZM12 6v14',flag:'M5 21V3q3-2 7 0t7 0v10q-3 2-7 0t-7 0',corner:'M3 4h18v16H3ZM12 7h6v5h-6z',arrow:'M5 12h14m-6-6 6 6-6 6',target:'M12 2v6m0 8v6M2 12h6m8 0h6M12 4a8 8 0 1 0 .01 0',note:'M4 4h16v12l-4 4H4zM8 9h8m-8 4h6',roof:'M2 13 12 4l10 9M5 11v9h14v-9',tunnel:'M4 21V10a8 8 0 1 1 16 0v11h-5V10a3 3 0 1 0-6 0v11z',top:'M2 21v-2a10 7 0 1 1 20 0v2M4 8h16M8 5l4-3 4 3',ramp:'M3 20h18V6zM4 14 14 5M8 5h6v6',time:'M12 4a9 9 0 1 0 .1 0M12 8v5l4 2M10 2h4',swap:'M3 7h17l-4-4M21 17H4l4 4',grid:'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z',more:'M5 9l7 7 7-7',grab:'M6 7h12M6 12h12M6 17h12'};
const svg=k=>`<svg aria-hidden="true" viewBox="0 0 24 24"><path d="${paths[k]||paths.arrow}"/></svg>`;
const siteName=(i=selected)=>m?targets[m][i]:spotName(i);
const brief=i=>m===3?shortAV[i]:siteName(i);
const north=i=>i<=4||[11,12,13].includes(i);
const our=i=>north(i)===!!side;
function spotName(i){return i===-1?'Warsong Gulch':i===5?'Midfield':targets[0][i].replace(/their|our/i,our(i)?'our':'their')}
// A location never owns a carrier. The input decides which independent flag to check.
// Order: our flag in enemy hands (EFC), then their flag in friendly hands (Our FC).
const carrierNames=['EFC','Our FC'];
const flagStates=['Carried','At base','Dropped','Unknown','Carried · unavailable to target'];
const presets=[[0,0],[1,0],[0,1],[1,1],[3,3]];
let flags=[0,0];
const canReport=i=>flags[i]===0||flags[i]===4;
const canTarget=i=>flags[i]===0;
const canAttempt=i=>canReport(i)||flags[i]===3;
const carrierCount=()=>Number(canReport(0))+Number(canReport(1));
const flagSummary=()=>carrierCount()===2?'2 carriers':carrierCount()?canReport(0)?'EFC only':'Our FC only':flags.includes(3)?'Unknown state':'No carriers';
const noCarrier=i=>carrierNames[i]+' · '+['','Flag at base','Flag dropped','Unknown state','Target unavailable'][flags[i]];
const latestReport=()=>reports[0]&&(!reports[1]||reports[0].at>reports[1].at)?reports[0]:reports[1];
function changeFlags(next){
 flags=next.slice();
 for(let i=0;i<2;i++)if(!canAttempt(i))reports[i]=null;
 selected=latestReport()?.i??-1;
}
function speakSpot(i,who){
 const n=spotName(i),pre=direction?'heading to':i===5?'at':[1,9,11,14].includes(i)?'in':[3,4,6,7].includes(i)?'near':'on';
 return fieldText(who?'ffc':'efc',{position:pre+' '+n})
}
function reportHelp(i){
 return [0,1].map(k=>(k?'Right · ':'Left · ')+(canReport(k)?speakSpot(i,k):noCarrier(k))).join('\n')+
  '\nEnter or Shift + Enter · Tap or hold on touchscreens'+([13,16].includes(i)?'\nToT · Top of Tunnel · above the tunnel entrance':'')
}
function aim(i){
 if(m||!canTarget(i)||prepare)return;
 if(sheet.open)sheet.close();
 play('Focus');called='Simulated target · '+carrierNames[i];route='Target only · no call';warn='';lock=performance.now()+1200;currentTip=null;
 showReceipt();toast(called);
}
function reportSpot(i,who){
 clearStamp();
 if(m||sheet.open||prepare||mode&&!active||!Number.isInteger(i)||!spots[i])return;
 if(!checkCarrier('report',i,who))return;
 if(!canAttempt(who)){
  play('Blocked');called=noCarrier(who);route='No call · simulation';warn='stop';lock=performance.now()+1100;currentTip=null;showReceipt();toast(called);return
 }
 send(speakSpot(i,who),who?'fc':'efc',i,who);
 if(warn!=='stop')markClick($('.spot[data-val="'+i+'"]'))
}
function aimTile(i){
 const ready=canTarget(i),title=ready?'Target '+carrierNames[i]+' without a call':noCarrier(i);
 const reticle=svg('target').replace('</svg>',i?'<path d="M10 12h4m-2-2v4"/></svg>':'<path d="M10 11l2 2 2-2"/></svg>');
 return b('aim',i,'<span class="color">'+reticle+'<b><span>Target </span>'+carrierNames[i]+'</b></span>',
 'cmd aim hot '+(i?'friend':'foe'),title,ready?'':'disabled')
}
function introText(){return notes.phrases[m+'-'+side]??startLines[m][side]??startLines[m][0]}
function message(a,i=selected,count='',s=shift){
 const support=s?'2':extra;
 const type=a==='inc'&&support?'reinforce':a==='offense'?(canReport(0)?'intercept':flags[1]===1?'push':'offense'):a;
 return a==='open'?introText():fieldText(type,{site:m?siteName(i):'',count,support})
}
const available=(i=selected)=>m===0?['offense','aimEnemy','aimFriend','protect']:m===3?['inc','help','clear','attack','defend']:m===2&&i===4?['hold','mid','cap']:baseActions[controls[m][i]];
const disabled=a=>!m&&a==='protect'&&!canAttempt(1);
const clipTime=s=>Math.floor(s/60)+':'+String(s%60).padStart(2,'0');
const clockText=k=>k.state===0?'?':k.state===3?'OK':(k.state===2?'~':'')+(k.until?Date.now()<k.until?clipTime(Math.ceil((k.until-Date.now())/1000)):'?':clipTime(k.sec));
const controlStyle=(i)=>m===3?i===8?'neutral':(i<8||i===17||i===19)!==!!side?'allied':'enemy':sides[controls[m][i]];
function alive(){
 limits=limits.filter(t=>Date.now()-t<5000);return 2-limits.length
}

function stageTop(){
 $('#top').innerHTML=`<div class="brand"><i>Pingfist</i>${b('open','names','<strong>NAMES</strong><small>ARCHIVE</small>','toNames','Explore the name archive')}</div><nav aria-label="Battlegrounds">${names.map((n,i)=>b('map',i,face(i)+`<strong>${n}</strong><abbr>${ids[i]}</abbr>`,i===m?'chosen':'',n,`aria-pressed="${m===i}"`)).join('')}</nav><div class="utilities">${alarmButton()}${koButton()}${b('snd','',svg(quiet?'mute':'sound'),'','Sound '+(quiet?'off':'on'))}${b('open','notes',svg('note'),'','My notes')}${b('open','config',svg('cfg'),'','Settings and integration')}</div>`;
 $('#bottom').innerHTML=`<div class="footgroup">${queueLaunch()}${b('open','book',svg('book')+'<span>Fieldbook</span>','','Research, ideas and sources')}${b('open','looks',svg('grid')+'<span>Styles</span>','','40 styles • Counterattack 26')}</div><div class="modes">${bit('mode',0,'Studio',!mode)}${bit('mode',1,svg('corner')+'Game size',mode)}</div><div class="footgroup">${b('open','setup',svg('flag')+`<span>${teams[side]}</span>`,'','Scenario and faction')}${b('open','intro',svg('time')+'<span>Opening</span>','','Match preparation')}</div>`
}
function boostPin(i,x,y,small=false){
 const p=boosts[m][i];
 return b('boost',i,(m===1&&!p.state?'<i>?</i>':move(p.icon))+`<small data-tick="${i}">${clockText(p)}</small>`,'pickup '+(small?'slim ':'')+(p.icon===9?'regen':''),p.n+' · Record pickup',`style="${at(x,y)}"`)
}
function flagMap(){
 return ridge(0)+ridge(1)+layout[0].map(([x,y],i)=>{
 const home=our(i),slot=spots[i],h=i===4||i===6,r=h?boosts[0][i===4?0:1]:null;
 let pic=h?move(8):slot==='GY'?mark(14):slot==='2F'?svg('stairs'):slot==='Mid'?move(3):svg(slot==='ToT'?'top':slot.toLowerCase());
 return b('report',i,pic+'<span>'+slot+'</span>'+(h?`<small data-tick="${i===4?0:1}">${clockText(r)}</small>`:''),'spot '+(i===5?'center':home?'allied':'enemy')+' '+(i===selected?'lit ':'')+slot.toLowerCase(),reportHelp(i),`style="${at(x,y)}" aria-keyshortcuts="Enter Shift+Enter" ${!canAttempt(0)&&!canAttempt(1)?'disabled':''}`)
 }).join('')+[[24,38],[76,62]].map(([x,y])=>`<span class="leaf" role="img" aria-label="Restoration Hut" data-tip="Restoration · ${y<50?'Horde':'Alliance'}" style="${at(x,y)}">${move(9)}</span>`).join('')
}
function miniMove(a,i){
 return b('move',a+':'+i,move(acts[a][1]),'fast '+a,acts[a][0]+' · '+siteName(i))
}
function nodeMap(){
 let n=m===1?5:4;
 let deco=m===2?ridge(2):'';
 for(let i=0;i<n;i++){
  const [x,y,k]=layout[m][i],st=controls[m][i],label=siteName(i);
  deco+=`<div class="station ${controlStyle(i)} ${selected===i?'picked':''}" style="${at(x,y)}">${b('node',i,`<em></em>${mark(k)}<strong>${label}</strong>${st===1?'<small>0:24</small>':''}`,'place',label+' · '+stateNames[st])}<div class="shortcuts">${available(i).map(a=>miniMove(a,i)).join('')}</div></div>`
 }
 if(m===2){
  deco+=`<div class="river">${available(4).map(a=>miniMove(a,4)).join('')}</div>`;
  deco+=boostPin(0,34,37)+boostPin(1,43,14)+boostPin(2,66,62)+boostPin(3,57,86)
 }else{
  deco+=[[36,16],[35,68],[63,45],[65,20],[63,69]].map(([x,y],i)=>boostPin(i,x,y,true)).join('')
 }
 return deco
}
function avMap(){
 return ridge(3)+layout[3].map(([x,y,k],i)=>{
  const t=shortAV[i],cd=i===5?'1:42':i===11?'0:35':'';
  return b('node',i,mark(k)+(i>16?'<i class="crown"></i>':'')+(cd?`<small>${cd}</small>`:'')+(i===selected||[3,12,16,19,20].includes(i)?`<b>${t}</b>`:''),'avkey '+controlStyle(i)+(selected===i?' lit':''),siteName(i),`style="${at(x,y)}"`)
 }).join('')
}
function dial(){
 if(m===3)return b('open','sites',svg('grid')+'21 objectives '+svg('more'),'tableSelect','Select a site');
 if(m===0)return `<div class="scores"><b>ALLIANCE</b><i>1</i><span>VS</span><i>2</i><b>HORDE</b></div>`;
 const scores=m===1?[1430,1290]:[940,860];
 return b('open','score',`<b>ALLIANCE</b><i>${scores[0]}</i><span>VS</span><i>${scores[1]}</i><b>HORDE</b>`,'scores','Score and forecast')
}
function mapPlate(){
 const art=m===0?flagMap():m===3?avMap():nodeMap();
 return `<section class="plate" aria-label="${names[m]}"><div class="inkMap ${zone[m]}"><div class="ground"></div>${art}${track<0?'':`<svg class="track" viewBox="0 0 ${m===3?400:600} 600"><path d="${book.maps[m].trace[track][2]}"/></svg>`}</div>${track<0?'':b('path',-1,'× '+book.maps[m].trace[track][0],'trackLabel')}</section>`
}

// Observations belong to the player. No selection, mouseover, call or timer updates this model.
const samples=[[8,1],[5,5],[4,6],[3,9]], tiers=['Low','Even','High','Critical','Partial','Unknown'];
let nearby={friends:5,foes:5,quality:0};
const requestText={heal:'Could I get a heal, please?',dispel:'Could I get a dispel, please?'};
function localBalance(){
 const {friends:a,foes:e,quality:q}=nearby;
 const tier=q?3+q:e>=2*a?3:e/a>1.2?2:e/a>=.8?1:0;
 const segments=q?0:tier===3?8:Math.max(1,Math.min(7,Math.round(e/(a+e)*8)));
 return {tier,segments,a,e}
}
function nearbyBar(){
 const {tier,segments,a,e}=localBalance(),known=tier<4;
 const help=known?a+' allies, including you, and '+e+' enemies. '+['Allied advantage','Even','High pressure','Critical pressure'][tier]+'.':'Pressure '+(tier===4?'partially known':'unknown')+'.';
 return b('open','nearby','<span class="balanceLabel">Nearby pressure <em>'+tiers[tier]+'</em></span><span class="trackPower" aria-hidden="true">'+Array.from({length:8},(_,k)=>'<s class="'+(k<segments?'fill':'')+'"></s>').join('')+'</span>','balance t'+tier,'Near you · '+help+' Sample data. Click to adjust the counts.')
}
const localArt={heal:'<path fill="currentColor" d="M8 3h8v5h5v8h-5v5H8v-5H3V8h5z"/><path stroke="#064631" d="M6 12h3l2-3 2 6 2-3h3"/>',dispel:'<path fill="currentColor" d="M13 2l2.6 7 6.5 3-6.5 2.1L13 22l-2.3-7.9L4 12l6.7-3z"/><path d="M4 2v5M1.5 4.5h5M20 17v5M17.5 19.5h5"/>'};
const careArt=kind=>'<svg viewBox="0 0 24 24" aria-hidden="true">'+localArt[kind]+'</svg>';
function portraitCalls(){
 return '<div class="selfCare" role="group" aria-label="Nearby requests in Say">'+['heal','dispel'].map(k=>b('local',k,careArt(k)+'<span>'+(k==='heal'?'Heal':'Dispel')+'</span>',k,'/say · '+requestText[k])).join('')+'</div>'
}
function actionTile(a,index,total){
 if(a==='aimEnemy'||a==='aimFriend')return aimTile(Number(a==='aimFriend'));
 const [t,i]=acts[a],primary=total===1||index===1;
 return b('move',a+':'+selected,`<span class="color">${move(i)}<b>${t}</b></span>`,'cmd '+a+(primary?' hot':''),a==='inc'?'Choose enemy count':message(a),' '+(disabled(a)?'disabled':''))
}
function scene(){
 const st=mode?'compact':'full',time=Number(prepare>Date.now());
 clearLocalSpeech();closeAlarm();clearConfirmation();stageTop();
 document.body.className=(mutedMotion?'quiet ':'')+st;
 root.innerHTML=`<div class="stage ${zone[m]}" id="rig" style="--alpha:${mode?opacity/100:1};--size:${scale}px" ${!fieldVisible()?'hidden':''}>
 ${playerHUD()}${mapPlate()}${time?`<div class="briefing"><h2>${teams[side]} <small id="timer"></small></h2><p>${esc(introText())}</p>${b('move','open:0',move(11)+' Opening call','send',introText(),introText().trim()?'':'disabled')}${b('skip',0,'Skip','')}<span id="result"></span></div>`:''}</div>
 ${edgeControl()}${mode?`${visible&&!smb?b('launch',0,move(1),'launcher','Left · Toggle   Right · Settings   Drag · Move','data-tip="Left · Toggle   Right · Settings   Drag · Move"'):''}
 <div class="recovery">${b('recover',0,'Center')}${b('open','config','Options')}${b('slash',0,'Command')}${b('reset',0,svg('reset'),'','Reset launcher and panel')}</div>`:''}`;
 if(time)all('#rig > :not(.briefing)').forEach(el=>el.inert=true);
 currentTip=null;refreshFx();decorateBonus();setPos();placeKo();showReceipt();tick();
 if(time)$('#rig .send')?.focus({preventScroll:true})
}
function dockLauncher(){
 const rig=$('#rig'),ball=$('.launcher');if(!mode||!ball||!fieldVisible()||!rig)return;
 const r=rig.getBoundingClientRect(),f=root.getBoundingClientRect(),l=ball.getBoundingClientRect();
 const top=f.width<=750?$('#rig .miniTop').getBoundingClientRect().top:r.top;
 if(l.top<r.bottom+9&&l.bottom>top-9&&l.left<r.right+13&&l.right>r.left-13){
  if(r.left>=f.left+l.width+52)ball.style.left=(r.left-f.left-l.width-48)+'px';
  else if(r.right+l.width+52<f.right)ball.style.left=(r.right-f.left+46)+'px';
  else ball.style.top='4px'
 }
}
function setPos(){
 if(!mode){alignEdge();return}
 const r=root.getBoundingClientRect(),pad=6;
 for(const [el,x,y] of [[$('#rig'),offX,offY],[$('.launcher'),lx,ly]]){
  if(!el)continue;
  el.style.left=pad+x*Math.max(0,r.width-el.offsetWidth-pad*2)+'px';
  el.style.top=pad+y*Math.max(0,r.height-el.offsetHeight-pad*2)+'px';
 }
 alignEdge();dockLauncher();placeKo();
}
// The call result stays available to assistive technology. Tips belong to tips.js.
function showReceipt(){
 const node=$('#text');if(node&&node.textContent!==called)node.textContent=called;
 if($('#result'))$('#result').textContent=called
}
let route='',qleft=2,frame=0;
function tick(){
 clearTimeout(runtime);
 if(document.hidden)return;
 expireSightings();
 if(prepare&&Date.now()>=prepare){prepare=0;called='Match started · no opening sent.';route='Simulation';warn='';scene();return}
 if(prepare&&$('#timer'))$('#timer').textContent=clipTime(Math.ceil((prepare-Date.now())/1000));
 const n=alive();
 if($('#stocks')&&$('#stocks').textContent!==String(n))$('#stocks').textContent=String(n);
 if(n!==qleft){
  qleft=n;
  if(n&&warn==='stop'){called='';warn='';showReceipt()}
 }

 const onScreen=fieldVisible();
 if(onScreen){
  all('[data-tick]').forEach(x=>{let t=clockText(boosts[m][+x.dataset.tick]);if(x.textContent!==t){x.textContent=t;x.parentElement.dataset.heat=touchBonus(boosts[m][+x.dataset.tick])}});
 }
 if(prepare||limits.length||onScreen&&!m&&reports.some(Boolean)||onScreen&&boosts[m].some(p=>p.until>Date.now())){
 const wait=Math.min(1000,...limits.map(t=>t+5000-Date.now()),prepare?Math.max(1,(prepare-Date.now()-1)%1000+1):1000);
 runtime=setTimeout(tick,Math.max(1,wait))}
}
document.addEventListener('visibilitychange',tick);
function cancel(){
 if(!fan)return;
 $('.testKO').disabled=false;
 fan=false;extra='';$('#picker')?.remove();currentTip=null;showReceipt();
}
function setMap(i){
 endKo(true);startField(i);
 cancel();selected=start[i];currentBoost=0;m=i;track=-1;warn=called='';prepare=0;reports=[null,null];scene()
}
function nFocus(key){const el=all('[data-do]').find(x=>x.dataset.do+':'+x.dataset.val+':'+x.classList[0]===key);if(el&&!el.disabled)el.focus({preventScroll:true})}
function select(i){
 cancel();if(m===1)field.manual=true;selected=i;called=warn='';scene()
}
function send(msg,a,i=null,who=null){
 if(!msg?.trim()||!fieldVisible())return;
 const n=alive(),personal=Object.hasOwn(requestText,a);
 if(!n||role===3){called=n?'Channel unavailable · nothing sent.':'Two calls in five seconds. Try again shortly.';route=personal?'Say · /say blocked · simulation':'Blocked · simulation';warn='stop'}
 else{
  limits.push(Date.now());
  called=msg;route=personal?'Say · /say · simulation':(role===1?'Raid warning':role===2?'BG chat · fallback':'BG chat')+' · simulation';warn=a;
  if(i!==null){
   reports[who]={i,who,at:Date.now(),moving:direction};selected=i;
   drawSightings()
  }
  fieldCue(a)
 }
 if(warn==='stop')play('Blocked');
 lock=performance.now()+1200;currentTip=null;
 showReceipt();tick()
 if(warn==='stop')toast(called);
 else fieldSpeak(msg,a);
}
function pickOpen(i,source){
 cancel();if(m===1&&selected!==i)field.manual=true;selected=i;origin=source.dataset.do+':'+source.dataset.val+':'+source.classList[0];called=warn='';scene();
 $('.testKO').disabled=true;
 fan=true;extra='';lock=0;
 const gui=`<div id="picker" role="dialog" aria-label="Enemy count"><div class="label"><b>${esc(brief(i))} <em>INC</em></b>${b('cancel',0,svg('close'),'','Cancel')}</div>
 <div class="ranges">${(m===1?bands:['1–2','3–5','6–9','10+']).map(k=>b('count',k,k)).join('')}</div>
 <div class="label"><strong>Send help</strong><small>Shift = 2</small></div><div class="choices">${['','1','2','1–2','3','4'].map(n=>bit('assist',n,n||'None',!n)).join('')}</div>
 <div class="exact"><label>Exact count <input type="number" id="qty" min="1" max="${m===3?40:15}" value="12"></label>${b('count','x','Call exact')}</div><p id="say"></p></div>`;
 $('.combo').insertAdjacentHTML('beforeend',gui);$('#picker .ranges button').focus({preventScroll:true});if($('#picker').getBoundingClientRect().bottom>innerHeight-40)$('#picker').scrollIntoView({block:'center'});
}
function pickMsg(v){
 const how=v==='x'?Number($('#qty')?.value):v;
 if(v==='x'&&(!Number.isInteger(how)||how<1||how>(m===3?40:15)))return '';
 return message('inc',selected,how)
}
let priorCount='';
function hint(el,keys=false){
 if(!el||el.disabled||sheet.open||prepare)return;
 const {do:a,val:v}=el.dataset;
 currentTip=el;
 if(fan){
  if(a==='count')priorCount=v;
  if(a==='assist')priorCount='x';
  if(!priorCount)priorCount='x';
  $('#say').textContent=pickMsg(priorCount)||'Choose a valid number.';
  return
 }
}
function modifier(next){
 if(shift===next)return;
 shift=next;
 if(currentTip?.dataset.do==='report'&&currentTip===document.activeElement&&currentTip.matches(':focus-visible'))hint(currentTip,true);
 if(fan&&$('#say'))$('#say').textContent=pickMsg(priorCount||'x')||'Choose a valid number.'
}
for(const kind of ['pointerover','focusin'])document.addEventListener(kind,e=>{
 const el=e.target.closest('[data-do]');if(!el||el.contains(e.relatedTarget))return;
 if(kind==='pointerover')modifier(e.shiftKey);
 hint(el,kind==='focusin'&&el.matches(':focus-visible'))
});
for(const kind of ['pointerout','focusout'])document.addEventListener(kind,e=>{
 if(currentTip&&currentTip.contains(e.target)&&!currentTip.contains(e.relatedTarget)){currentTip=null;if(!fan)showReceipt()}
});
window.addEventListener('blur',()=>modifier(false));
document.addEventListener('input',e=>{if(e.target.id==='qty'){priorCount='x';$('#say').textContent=pickMsg('x')||'Invalid number.'}});
function exitFan(){
 const k=origin;cancel();nFocus(k);called='Call canceled.';warn='';route='Simulation';showReceipt()
}
function adjust(z){
 if(!z)endKo(true);
 field.folded=false;
 cancel();active=z;prepare=0;called=warn='';scene()
}
function go(a,v,control,e){
 if(a!=='ko'&&a!=='tryko')clearStamp();
 if(a!=='report'&&!(a==='move'&&v.startsWith('protect:')))clearConfirmation();
 if(fieldAction(a,v,control,e))return;
 const i=Number(v);
 if(a==='count'){
  if(!fan)return;shift=e.shiftKey;const t=pickMsg(v);if(!t){$('#qty').focus();return}
  cancel();send(t,'inc');nFocus(origin);return
 }
 if(a==='assist'){
  extra=v;all('[data-do=assist]').forEach(x=>{x.classList.toggle('on',x.dataset.val===v);x.setAttribute('aria-pressed',x.dataset.val===v)});hint(control);return
 }
 if(a==='cancel'){exitFan();return}
 if(a==='move'){
  const [k,d]=v.split(':'),point=+d;if(disabled(k)||k!=='open'&&!available(point).includes(k))return;
  if(k==='protect'&&!checkCarrier('protect',point,1))return;
  if(k==='inc'){priorCount='';pickOpen(point,control);return}

  if(point!==selected&&k!=='open')select(point);else cancel();
  send(message(k,point),k);return
 }
 cancel();
 switch(a){
 case 'local':if(Object.hasOwn(requestText,v))send(requestText[v],v);return;
 case 'report':reportSpot(i,Number(e.detail===0&&e.shiftKey));return;
 case 'aim':aim(i);return;
 case 'map':setMap(i);return;
 case 'node':if(sheet.open)sheet.close();select(i);if(!e.detail)$('#rig .cmd')?.focus({preventScroll:true});return;
 case 'boost':currentBoost=i;openSheet('buffs');return;
 case 'mode':mode=!!i;adjust(true);return;
 case 'hide':adjust(false);return;
 case 'recover':case 'reset':offX=.97;offY=.4;if(a==='reset'){visible=true;lx=.97;ly=.02;scale=350;opacity=100}save();adjust(true);return;
 case 'launch':if(e.detail&&performance.now()<dragged)return;play('Tap');if(field.disabled)openSheet('config');else adjust(!fieldVisible());return;
 case 'slash':adjust(true);toast('/pingfist · simulation only');return;
 case 'snd':soundSwitch(quiet);toast(quiet?'Sound off':'Sound on');return;
 case 'lineup':startQueue();return;
 case 'ko':knockout();return;
 case 'tryko':sheet.close();if(mode&&!active)adjust(true);knockout();return;
 case 'tryfire':readyBonus();return;
 case 'skip':prepare=0;scene();return;
 case 'open':clearLocalSpeech();openSheet(v);return;
 case 'path':track=i;if(sheet.open)sheet.close();scene();return;
 default:toolEvent(a,v,control,e)
 }
}
// Restrict secondary gestures to the 17 spots. Ignore canceled and cross-spot releases.
// Touch: resolve on release, suppress any subsequent compatibility click.
let spotPress=null,touchClick=null;
const spotFor=e=>e.target.closest('.gulch button[data-do="report"]');
root.addEventListener('contextmenu',e=>{if(spotFor(e))e.preventDefault()});
root.addEventListener('pointerdown',e=>{
 const el=spotFor(e);
 touchClick=null;spotPress=null;
 if(!el||el.disabled||!e.isPrimary||prepare||sheet.open)return;
 const touch=e.pointerType==='touch'||e.pointerType==='pen'&&e.button===0;
 if(!touch&&e.button!==2)return;
 spotPress={el,touch,id:e.pointerId,start:performance.now(),x:e.clientX,y:e.clientY}
});
function abortSpot(){spotPress=null}
window.addEventListener('blur',abortSpot);
window.addEventListener('blur',clearConfirmation);
document.addEventListener('visibilitychange',clearConfirmation);
document.addEventListener('visibilitychange',abortSpot);
document.addEventListener('pointercancel',abortSpot);
document.addEventListener('pointerup',e=>{
 const p=spotPress;if(!p||e.pointerId!==p.id)return;
 spotPress=null;
 if(p.touch)touchClick={el:p.el,at:performance.now()};
 if(!p.el.isConnected||p.el.disabled||!p.el.contains(document.elementFromPoint(e.clientX,e.clientY)))return;
 if(p.touch&&Math.hypot(e.clientX-p.x,e.clientY-p.y)>12||!p.touch&&e.button!==2)return;
 reportSpot(+p.el.dataset.val,p.touch&&performance.now()-p.start<460?0:1)
});
document.addEventListener('click',e=>{
 const el=e.target.closest('button[data-do]');if(!el||el.disabled)return;
 if(el.dataset.do==='report'&&(e.button!==0||e.detail&&(e.pointerType==='touch'||touchClick?.el===el&&performance.now()-touchClick.at<1200)))return;
 if(fan&&el.dataset.do==='ko')return;
 if(prepare&&!el.closest('.briefing')&&el.closest('#rig'))return;
 const a=el.dataset.do,old=stamp;
 go(a,el.dataset.val,el,e);
 if(!['report','listen','snd','ko','tryko','launch'].includes(a)){
  if(stamp===old)play('Tap');
  if(!qBoard.open&&(!['move','local'].includes(a)||warn!=='stop'))markClick(el,e)
 }
});
document.addEventListener('keydown',e=>{
 modifier(e.shiftKey);
 if(e.repeat&&['Enter',' '].includes(e.key)&&!e.target.closest('input,textarea')){e.preventDefault();return}
 if(sheet.open||qBoard.open)return;
 if(e.key.toLowerCase()==='k'&&!e.repeat&&!e.ctrlKey&&!e.metaKey&&!e.altKey&&!e.target.closest('input,textarea,select,[contenteditable]')&&!fan&&!prepare){
  e.preventDefault();knockout();return
 }
 if(!prepare&&spotFor(e)&&e.key==='Enter'){
  e.preventDefault();if(!e.repeat&&!spotFor(e).disabled)reportSpot(+spotFor(e).dataset.val,Number(e.shiftKey));return
 }
 if(e.key==='Escape'){
  if(fan)exitFan();else if(prepare){prepare=0;scene()}else if(track>=0){track=-1;scene()}else if(mode)adjust(false);return
 }
 if(prepare&&e.key==='Tab'){e.preventDefault();const pair=all('.briefing button');(document.activeElement===pair[0]?pair[1]:pair[0]).focus();return}
 if(fan&&e.key==='Tab'){
  const t=all('#picker button,#picker input'),j=t.indexOf(document.activeElement);e.preventDefault();t[(j+(e.shiftKey?-1:1)+t.length)%t.length].focus();return
 }
 if(fan&&e.target.id==='qty'&&e.key==='Enter'){e.preventDefault();if(!e.repeat)go('count','x',e.target,e);return}
 if(mode&&binding&&e.key===binding&&!e.repeat&&!e.ctrlKey&&!e.altKey&&!e.shiftKey){e.preventDefault();adjust(!active)}
});
document.addEventListener('keyup',e=>modifier(e.shiftKey));
root.addEventListener('pointerdown',e=>{
 if(!mode||e.button!==0||fan)return;
 const launcher=e.target.closest('.launcher'),grip=e.target.closest('.miniTop');
 if(!launcher&&(field.locked||!grip||e.target.closest('button')))return;
 const el=launcher||grip;el.setPointerCapture(e.pointerId);
 holding={el,launcher:!!launcher,sx:e.clientX,sy:e.clientY,x:launcher?lx:offX,y:launcher?ly:offY}
});
root.addEventListener('pointermove',e=>{
 if(!holding)return;
 const p=holding,l=p.launcher,o=l?p.el:$('#rig'),x=e.clientX-p.sx,y=e.clientY-p.sy;
 if(!p.drag&&Math.hypot(x,y)<5)return;p.drag=true;
 const xx=limit(p.x+x/Math.max(1,root.clientWidth-o.offsetWidth-12),0,1),yy=limit(p.y+y/Math.max(1,root.clientHeight-o.offsetHeight-12),0,1);
 if(l){lx=xx;ly=yy}else{offX=xx;offY=yy}setPos()
});
function drop(){if(holding?.drag){dragged=performance.now()+300;save()}holding=null}
for(const ev of ['pointerup','pointercancel','lostpointercapture'])root.addEventListener(ev,drop);
window.addEventListener('resize',()=>{if(fan)exitFan();setPos()});
