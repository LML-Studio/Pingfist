// Field view. All calls, scores, game events and peer packets are simulations.
const fieldKey='pingfist-field-v1';
const storedField=get(fieldKey);
const field={
 count:0,manual:true,local:0,folded:false,disabled:false,locked:storedField.locked!==false,
 edge:limit(storedField.edge,0,1,.45),alerts:storedField.alerts!==false,gate:0,
 reportLocked:storedField.reportLocked!==false,reportScale:limit(storedField.reportScale,.58,1.25,1),
 reportX:limit(storedField.reportX,0,1,.5),reportY:limit(storedField.reportY,0,1,.5)
};
function saveField(){
 const {locked,edge,alerts,reportLocked,reportScale,reportX,reportY}=field;
 try{localStorage.setItem(fieldKey,JSON.stringify({locked,edge,alerts,reportLocked,reportScale,reportX,reportY}))}catch{toast('Local storage is unavailable.')}
}
const horn='<svg class="horn" viewBox="0 0 36 32" aria-hidden="true"><path fill="#ffa313" stroke="#1a0925" stroke-width="2" d="M4 24Q16 24 17 6l12 8Q21 32 4 28Z"/><path stroke="#fff5c4" stroke-width="2.7" d="M6 25Q17 24 19 12M15 5L30 15M4 23L3 29"/><path stroke="#ffdf13" d="M22 3l2-2m2 5 4-4m0 8 4-2"/></svg>';
const openLock='<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 10V7a5 5 0 0 1 10 0"/><path fill="currentColor" d="M4 11h15v10H4z"/><path stroke="#20122c" d="M11.5 14.5v3"/></svg>';
function fieldVisible(){return active&&!field.disabled&&!field.folded}
function alarmButton(){
 return b('alarm',0,horn+'<span>Alert</span>','testAlarm','Preview an allied call','aria-keyshortcuts="A" '+(prepare||!field.alerts||!fieldVisible()?'disabled':''))
}
function startField(){
 field.count=0;field.manual=true;
 field.folded=false;active=true;
 closeAlarm()
}
function heat(){
 return field.count>=10?'flaming':field.count>=5?'golden':'cool'
}
function heatMark(){
 return '<div class="heatMark '+heat()+'" data-tip="Personal K.O.s in this simulated match" role="img" aria-label="'+field.count+' personal K.O.s">'+
 '<i class="flare" aria-hidden="true"></i><span>×</span><strong'+(field.count>=100?' data-triple':'')+'>'+field.count+'</strong><em>K.O.</em></div>'
}
function fieldHit(){
 field.count=Math.min(999,field.count+1);
 const mark=$('.heatMark');if(!mark)return;
 mark.outerHTML=heatMark();
 accent($('.heatMark'),'heatUp')
}
const fieldSpeaking=()=>!!$('#callSpeech');
function playerHUD(){
 refreshSupport();
 const list=available();
 const label=m===0?names[m]:m===2&&selected===4?'Midfield':brief(selected);
 const channel=m===1?(field.manual?'Selected':'Local'):m===0?(direction?'Heading':'Position'):m===2&&selected===4?'Flag':'Selected';
 const quick=m===1?b('localSite',0,svg('target')+'Local','scopeLocal'+(!field.manual?' localOn':''),'Return to local objective · '+targets[1][field.local]):
  m===0?b('open','flags',svg('flag')+flagSummary(),'scopeLocal','Carrier status'):
  b('open','score',svg('time')+(m===3?'Sieges':'Forecast'),'scopeLocal');
 const title=m===0?flagSummary():m===3?'Objective '+(1+selected):m===2&&selected===4?'Central flag':stateNames[controls[m][selected]];
 const marker=m===0?teams[side]+' · Capture the flag':names[m]+' · '+title;
 const mapTitle=b('open',m?'sites':'flags','<small>'+marker+'</small><strong style="--title:'+Math.min(8.7,73/label.length)+'cqw">'+label+'</strong>','titlepin',m?'Choose an objective':'Carrier settings');
 const route=m===1?b('toggleSite',0,'<strong>'+label+'</strong> <i>·</i> '+channel,'scopeTarget',field.manual?'Follow local base · '+targets[1][field.local]:'Pin '+label):m===0?b('flipReport',0,svg('swap')+' Report · '+channel,'scopeTarget swapMode','Change reporting mode to '+(direction?'Position':'Heading')):b('open','sites','<strong>'+label+'</strong> <i>·</i> '+channel,'scopeTarget','Actions below target '+label);
 return '<section class="combo" aria-label="Battleground actions"><div class="case">'+
  '<div class="bolt"></div><div class="burst"></div><div class="sash"></div>'+
  '<div class="heroStrip'+(mode?' miniTop':'')+(field.locked?'':' adjustLayout')+'">'+
  '<div class="visual"><i></i>'+face(m)+'</div>'+portraitCalls()+
  '<div class="headword">'+mapTitle+'</div>'+heatMark()+nearbyBar()+'</div>'+
  '<div class="scoreLine">'+dial()+'</div>'+
  '<div class="scopeLine">'+route+quick+'</div>'+
  '<div class="punches" data-n="'+list.length+'">'+list.map((k,i)=>actionTile(k,i,list.length)).join('')+'</div>'+
  '</div>'+
  (field.locked?'':b('lockHud',0,openLock,'lockHud','Lock the HUD in place'))+
  '<div class="fieldReader"><span id="text" role="status"></span><span id="stocks">'+alive()+'</span></div></section>'
}
// Match the actual edge of travel. The folded tab has one axis, regardless of HUD lock.
function edgeControl(){
 if(field.disabled||!active||prepare||!field.locked&&!field.folded)return '';
 const text=field.folded?'Restore map · drag up or down':'Fold map';
 return b('fieldFold',0,'<svg viewBox="0 0 24 28" aria-hidden="true"><path d="M3 5l8 9-8 9m10-18 8 9-8 9"/></svg>','edgeGrip',text,
  'aria-expanded="'+!field.folded+'" aria-controls="rig"'+(field.folded?' aria-keyshortcuts="ArrowUp ArrowDown"':''))
}
function alignEdge(){
 const grip=$('.edgeGrip'),hero=$('.heroStrip');
 if(!grip||!hero)return;
 const box=root.getBoundingClientRect(),r=hero.getBoundingClientRect();
 if(!field.folded)field.right=Math.abs((r.left+r.right)-(box.left+box.right))<1?offX>=.5:(r.left+r.right)*.5>=box.left+box.width*.5;
 const flip=field.folded?!field.right:field.right;
 grip.classList.toggle('west',!flip);
 grip.classList.toggle('pinned',field.folded);
 const room=Math.max(0,box.height-grip.offsetHeight);
 const rail=mode?$('#rig').getBoundingClientRect():r;
 const x=field.folded?(field.right?box.width-grip.offsetWidth:0):
  field.right?r.left-box.left-grip.offsetWidth+2:r.right-box.left-2;
 grip.style.left=limit(x,0,box.width-grip.offsetWidth)+'px';
 grip.style.top=limit(field.folded?field.edge*room:rail.top-box.top+rail.height*.5-grip.offsetHeight*.5,0,room)+'px'
}
let tabDrag=null,skipGrip=false;
root.addEventListener('pointerdown',e=>{
 if(!e.target.closest('.edgeGrip')||!e.isPrimary||e.button!==0)return;
 skipGrip=false;
 if(!field.folded)return;
 const el=e.target.closest('.edgeGrip');
 tabDrag={id:e.pointerId,y:e.clientY,x:e.clientX,start:field.edge};
 el.setPointerCapture(e.pointerId)
});
root.addEventListener('pointermove',e=>{
 if(!tabDrag||tabDrag.id!==e.pointerId)return;
 const dy=e.clientY-tabDrag.y;
 if(!skipGrip&&Math.hypot(dy,e.clientX-tabDrag.x)<4)return;
 skipGrip=true;
 field.edge=limit(tabDrag.start+dy/Math.max(1,root.clientHeight-$('.edgeGrip').offsetHeight),0,1);alignEdge()
});
function endGrip(){
 if(tabDrag&&skipGrip)saveField();
 tabDrag=null
}
for(const ev of ['pointerup','pointercancel','lostpointercapture'])root.addEventListener(ev,endGrip);
window.addEventListener('blur',endGrip);
root.addEventListener('keydown',e=>{
 if(field.folded&&e.target.closest('.edgeGrip')&&['ArrowUp','ArrowDown'].includes(e.key)){
  e.preventDefault();field.edge=limit(field.edge+(e.key==='ArrowUp'?-.05:.05),0,1);alignEdge();saveField()
 }
});
root.addEventListener('contextmenu',e=>{
 if(!e.target.closest('.launcher'))return;
 e.preventDefault();cancel();openSheet('config')
});
root.addEventListener('wheel',e=>{
 if(!mode||field.locked||!e.target.closest('.heroStrip')||sheet.open||fan)return;
 e.preventDefault();scale=limit(scale-Math.sign(e.deltaY)*12,304,480);save();scene()
},{passive:false});
function foldField(){
 endKo(true);cancel();closeAlarm();field.folded=!field.folded;scene();
 $('.edgeGrip')?.focus({preventScroll:true})
}

// Outgoing calls and allied alerts are independent views. A preview never
// spends chat charges, changes the objective, or loops a received alert.
let alarmTimer,callTimer;
function clearLocalSpeech(){
 clearTimeout(callTimer);$('#callSpeech')?.remove()
}
function closeAlarm(){
 clearTimeout(alarmTimer);$('#allyAlert')?.remove()
}
function fieldCue(action){
 const cue=['inc','help','defend','hold','fc','protect','alarm'].includes(action)?'Shield':
  ['attack','efc','offense','mid','cap'].includes(action)?'Charge':
  action==='heal'?'Mend':action==='dispel'?'Cleanse':'Call';
 play(cue)
}
function fieldSpeak(msg,a){
 if(!fieldVisible())return;
 clearLocalSpeech();endKo();
 accent($('.visual .face'),'heroHit');
 if(!bubbles||prepare)return;
 const card=document.createElement('aside');
 card.id='callSpeech';card.setAttribute('aria-hidden','true');
 card.innerHTML='<small>'+esc(route)+'</small><strong>'+esc(msg)+'</strong>';
 root.append(card);
 const faceRect=$('.visual .face').getBoundingClientRect(),r=root.getBoundingClientRect();
 const w=card.offsetWidth,h=card.offsetHeight;
 const sideRoom=mode&&faceRect.left>w+28;
 const top=faceRect.top-r.top;
 const x=sideRoom?faceRect.left-r.left-w-16:faceRect.left-r.left+faceRect.width*.4-50;
 const y=sideRoom?top+2:top-h-5;
 card.classList.toggle('sideTail',sideRoom);
 card.classList.toggle('freeTail',y<5);
 card.style.left=limit(x,9,r.width-w-9)+'px';card.style.top=limit(y,4,r.height-h-8)+'px';
 callTimer=setTimeout(clearLocalSpeech,msg.length>60?4800:2800)
}
function showAlarm(){
 if(!fieldVisible()||!field.alerts||prepare||sheet.open||qBoard.open||fan)return;
 closeAlarm();fieldCue('alarm');
 const card=document.createElement('aside');
 card.id='allyAlert';card.setAttribute('role','status');
 card.innerHTML=horn+'<div><small>Ally call · Simulation</small><strong>'+
   ['EFC in their tunnel!','Attack Mine!','Take mid! Secure the next flag!','Defend Stonehearth Graveyard!'][m]+'</strong></div><i></i>';
 root.append(card);
 const area=root.getBoundingClientRect(),box=$('#rig').getBoundingClientRect();
 const ref=$(mode?'.plate':'.combo').getBoundingClientRect();
 const y=(mode?box.bottom:ref.bottom)-area.top+12;
 card.style.top=limit(y,6,area.height-card.offsetHeight-7)+'px';
 card.style.left=limit(ref.left-area.left+(ref.width-card.offsetWidth)/2,8,area.width-card.offsetWidth-8)+'px';
 alarmTimer=setTimeout(closeAlarm,3400);
}
document.addEventListener('keydown',e=>{
 if(e.key.toLowerCase()==='a'&&!e.repeat&&!e.ctrlKey&&!e.altKey&&!e.metaKey&&!e.target.closest('input,select,textarea,[contenteditable]'))showAlarm()
});
window.addEventListener('resize',()=>{clearLocalSpeech();closeAlarm()});
document.addEventListener('visibilitychange',()=>{if(document.hidden){clearLocalSpeech();closeAlarm()}});

const lineGroups=[
 ['Objectives',{inc:['Incoming','{site} - {count} incoming!'],reinforce:['Incoming + help','{site} - {count} incoming, send {support}!'],
 help:['Help','HELP {site}! Reinforce now!'],clear:['Clear','{site} clear.'],attack:['Attack','Attack {site}!'],defend:['Defend','Defend {site}!']}],
 ['Warsong Gulch',{efc:['Enemy carrier','EFC {position}!'],ffc:['Our carrier','Support our FC {position}!'],protect:['Protect carrier','Protect our flag carrier!'],
 push:['Take flag','Go offense! Take their flag!'],intercept:['Intercept carrier','Go offense! Intercept the EFC!'],offense:['Go offense','Go offense together!']}],
 ['Darkspear Islands',{hold:['Hold','HOLD! Do not cap yet!'],mid:['Take mid','Take mid! Secure the next flag!'],cap:['Capture now','CAP NOW! Take the next flag!']}],
 ['Support',{heal:['Heal',requestText.heal],dispel:['Dispel',requestText.dispel]}],
 ['Openings',Object.fromEntries(ids.flatMap((id,k)=>teams.map((team,i)=>[k+'-'+i,[id+' · '+team,startLines[k][i]||startLines[k][0]]])))]
];
const allLines=Object.assign({},...lineGroups.map(([,values])=>values));
const isOpening=id=>/^[0-3]-[01]$/.test(id);
let editingLine='inc',draft;
function lineError(id,text){
 if(typeof text!=='string'||!text.trim()||text.trimStart().startsWith('/')||text.includes(String.fromCodePoint(0x2014))||/[|\u0000-\u001f\u007f-\u009f\u00ad\u061c\u200b-\u200f\u2028-\u202e\u2060-\u206f\ufeff]/u.test(text))
  return 'Use plain text only. No commands or control characters.';
 const slots=allLines[id][1].match(/\{\w+\}/g)||[];
 let expanded=text;
 for(const token of slots){
  if(!expanded.includes(token))return 'Keep each highlighted field exactly once.';
  expanded=expanded.replace(token,({'{site}':'Dun Baldar South Bunker','{count}':'5–10','{support}':'1–2','{position}':'heading to their Berserker Hut'})[token])
 }
 if(/[{}]/.test(expanded))return 'Check for an extra or unknown field.';
 if(new TextEncoder().encode(expanded).length>255)return 'Keep the full call within 255 bytes with all names filled in.';
 return ''
}
function lineTemplate(id){
 const saved=notes.phrases[id];
 return !lineError(id,saved)?saved:allLines[id][1]
}
function interpolate(text,vars){
 return text.replace(/\{(\w+)\}/g,(_,k)=>vars[k]??'')
}
function fieldText(id,vars={}){
 return interpolate(lineTemplate(id),vars)
}
function messageView(){
 const id=editingLine;
 draft=lineTemplate(id);
 const select='<label for="fieldChoice">Call</label><select id="fieldChoice">'+
  lineGroups.map(([group,items])=>'<optgroup label="'+group+'">'+Object.entries(items).map(([key,[title]])=>
   '<option value="'+key+'" '+(key===id?'selected':'')+'>'+title+'</option>').join('')+'</optgroup>').join('')+'</select>';
 return line(b('open','config','Settings')+b('close',0,'Back to map'))+
 h('Customize messages',select+help('English · Stored in this browser. Changing a call keeps its original channel and sound.'))+
 h(allLines[id][0],line((allLines[id][1].match(/\{\w+\}/g)||[]).map(t=>'<code>'+t+'</code>').join(''))+
 '<textarea id="fieldDraft" aria-label="Message template" maxlength="'+(isOpening(id)?200:255)+'" rows="3">'+esc(draft)+'</textarea>'+
 '<output id="fieldSample" aria-live="polite"></output>'+
 line(b('saveMessage',0,'Save','go')+b('resetMessage',0,'Restore default')))
}
function previewDraft(){
 const err=lineError(editingLine,draft);
 const sample=$('#fieldSample');
 sample.textContent=err||interpolate(draft,{site:'Farm',position:'in their tunnel',count:12,support:2});
 sample.classList.toggle('invalidLine',!!err);$('[data-do=saveMessage]').disabled=!!err
}
function refreshSupport(){
 for(const action of ['heal','dispel'])requestText[action]=fieldText(action)
}
refreshSupport();
texts.fieldMessages='Messages';
writers.fieldMessages=messageView;
sheet.addEventListener('input',e=>{
 if(e.target.id==='fieldDraft'){draft=e.target.value;previewDraft()}
});
sheet.addEventListener('change',e=>{
 if(e.target.id==='fieldChoice'){
  editingLine=e.target.value;openSheet('fieldMessages');previewDraft();$('#fieldChoice').focus()
 }
});
function replayConfig(){
 return h('Map panel',line(b('fieldLock',0,field.locked?'Unlock layout':'Lock layout','go')+
 b('fieldFold',0,field.folded?'Restore':'Fold')+b('fieldShow',0,active?'Hide':'Show')+
 b('fieldPower',0,field.disabled?'Enable HUD':'Disable HUD'))+
 help('Unlock to move the portrait in Game size. The folded tab slides vertically even while locked. Right-click the minimap launcher for settings.'))+
 h('Ally alerts',line(bit('alerts',0,field.alerts?'Enabled':'Disabled',field.alerts)+b('alarm',0,horn+' Preview ally call','','Test a received alert',!field.alerts||!fieldVisible()?'disabled':''))+
 help('Press A on the map to simulate a teammate’s call. No message is sent.'))+
 h('Messages',line(b('fieldEditor',0,'Customize 25 calls','go')))
}
const baseConfig=writers.config;
writers.config=()=>replayConfig()+baseConfig();
writers.options=()=>baseConfig()+line(b('open','config','Open Pingfist settings','go'));
const baseSetup=writers.setup;
writers.setup=()=>baseSetup()+(m===1?h('Local objective',buttons('setLocal',targets[m],field.local)+
 help('Simulate your location. The action row follows a local objective until you select a different base. Use Local to return.')):'');
function fieldAction(a,v,el,e){
 switch(a){
 case 'flipReport':direction=direction?0:1;scene();$('.swapMode')?.focus({preventScroll:true});return true;
 case 'alarm':if(sheet.open)sheet.close();showAlarm();return true;
 case 'fieldFold':
  if(el.classList.contains('edgeGrip')&&e.detail&&skipGrip){skipGrip=false;return true}
  if(sheet.open)sheet.close();
  if(field.disabled||!active){field.disabled=false;adjust(true)}else foldField();
  return true;
 case 'lockHud':field.locked=true;saveField();scene();return true;
 case 'fieldLock':
  field.locked=!field.locked;field.disabled=false;saveField();sheet.close();
  if(!field.locked)mode=true;adjust(true);return true;
 case 'fieldPower':field.disabled=!field.disabled;closeAlarm();adjust(!field.disabled);openSheet('config',true);return true;
 case 'fieldShow':field.disabled=false;closeAlarm();sheet.close();adjust(!active);return true;
 case 'alerts':field.alerts=!field.alerts;closeAlarm();saveField();openSheet('config',true);return true;
 case 'fieldEditor':openSheet('fieldMessages');previewDraft();return true;
 case 'resetMessage':draft=$('#fieldDraft').value=allLines[editingLine][1];previewDraft();return true;
 case 'saveMessage':
  if(lineError(editingLine,draft))return true;
  if(draft===allLines[editingLine][1])delete notes.phrases[editingLine];else notes.phrases[editingLine]=draft;
  refreshSupport();save();scene();openSheet('fieldMessages',true);previewDraft();
  $('#fieldSample').textContent='Saved · '+$('#fieldSample').textContent;return true;
 case 'setLocal':field.local=+v;field.manual=false;selected=field.local;called=warn='';scene();openSheet(tab,true);return true;
 case 'toggleSite':if(!field.manual){select(selected);return true}
 case 'localSite':field.manual=false;cancel();selected=field.local;called=warn='';scene();return true;
 case 'team':if(side!==+v)field.count=0;return false;
 case 'begin':field.count=0;reports=[null,null];endKo(true);field.disabled=false;field.folded=false;active=true;return false;
 case 'mode':case 'recover':case 'reset':case 'showPanel':case 'recoverDemo':case 'slash':case 'tryko':
  field.disabled=false;field.folded=false;active=true;closeAlarm();return false;
 }
 return false
}

// The queue report has an independent lock. On narrow screens the tabbed,
// scrolling report already fits the viewport, so keep its responsive layout.
const reportDesktop=matchMedia('(min-width: 1050px)');
const sealedLock=openLock.replace('a5 5 0 0 1 10 0','a5 5 0 0 1 10 0v4');
function reportMax(){return Math.min(1.25,innerWidth*.955/Math.min(1090,innerWidth*.955))}
function layoutReport(){
 const pin=$('#qBoard .qLock');
 if(!qBoard.open||!pin)return;
 const enabled=reportDesktop.matches,free=enabled&&!field.reportLocked;
 qBoard.classList.toggle('qFree',free);
 if(pin.dataset.state!==String(free)){
  pin.dataset.state=String(free);
  pin.innerHTML=free?openLock:sealedLock;
  pin.title=free?'Lock the report':'Unlock to move and resize';
  pin.setAttribute('aria-label',pin.title)
 }
 if(!enabled)return;
 const zoom=Math.min(reportMax(),field.reportScale);
 qBoard.style.setProperty('--qZoom',zoom);
 qBoard.style.setProperty('--qLeft',(8+field.reportX*Math.max(0,innerWidth-qBoard.offsetWidth*zoom-16))/zoom+'px');
 qBoard.style.setProperty('--qTop',(8+field.reportY*Math.max(0,innerHeight-qBoard.offsetHeight*zoom-16))/zoom+'px')
}
let reportDrag=null;
function reportScaleTo(scale){
 field.reportScale=limit(scale,.58,reportMax());
 layoutReport()
}
new MutationObserver(layoutReport).observe(qBoard,{childList:true,attributes:true,attributeFilter:['open']});
new ResizeObserver(layoutReport).observe(qBoard);
window.addEventListener('resize',layoutReport);
qBoard.addEventListener('click',e=>{
 if(!e.target.closest('.qLock'))return;
 field.reportLocked=!field.reportLocked;
 layoutReport();saveField();play('Tap')
});
qBoard.addEventListener('wheel',e=>{
 if(field.reportLocked||!reportDesktop.matches||!e.target.closest('.qId')||e.ctrlKey||!e.deltaY)return;
 e.preventDefault();
 reportScaleTo(Math.min(reportMax(),field.reportScale)-.05*Math.sign(e.deltaY));saveField()
},{passive:false});
qBoard.addEventListener('keydown',e=>{
 if(field.reportLocked||!e.target.closest('.qGrip')||!/^Arrow(Up|Down|Left|Right)$/.test(e.key))return;
 e.preventDefault();
 reportScaleTo(Math.min(reportMax(),field.reportScale)+.05*(/Up|Left/.test(e.key)?-1:1));saveField()
});
qBoard.addEventListener('pointerdown',e=>{
 const el=e.target.closest('.qId,.qGrip');
 if(!el||field.reportLocked||!reportDesktop.matches||e.target.closest('.qLock')||!e.isPrimary||e.button!==0)return;
 const box=qBoard.getBoundingClientRect();
 reportDrag={box,id:e.pointerId,x:e.clientX,y:e.clientY,scale:Math.min(reportMax(),field.reportScale),grip:el.classList.contains('qGrip')};
 el.setPointerCapture(e.pointerId)
});
qBoard.addEventListener('pointermove',e=>{
 if(!reportDrag||reportDrag.id!==e.pointerId||field.reportLocked)return;
 const {box,x,y,scale,grip}=reportDrag;
 const dx=e.clientX-x,dy=e.clientY-y;
 if(grip)reportScaleTo(scale*(1+(Math.abs(dx)>=Math.abs(dy)?dx/box.width:dy/box.height)));
 const actualZoom=Math.min(reportMax(),field.reportScale);
 field.reportX=limit((box.left-8+(grip?0:dx))/Math.max(1,innerWidth-qBoard.offsetWidth*actualZoom-16),0,1);
 field.reportY=limit((box.top-8+(grip?0:dy))/Math.max(1,innerHeight-qBoard.offsetHeight*actualZoom-16),0,1);
 layoutReport()
});
function doneReport(){
 if(reportDrag){saveField();reportDrag=null}
}
for(const ev of ['pointerup','pointercancel','lostpointercapture','close'])qBoard.addEventListener(ev,doneReport);
window.addEventListener('blur',doneReport);

// Unknown ownership needs the same gesture twice. A different action,
// location, direction or team cannot consume that confirmation.
let confirmation,confirmationTimer;
function clearConfirmation(){
 if(!confirmation)return;
 clearTimeout(confirmationTimer);confirmation=null;
 if(warn==='confirm'){warn=called='';showReceipt();$('#toast')?.classList.remove('show')}
}
function checkCarrier(action,i,who){
 const id=[action,i,who,side,direction].join('/');
 const verified=confirmation?.id===id&&Date.now()<confirmation.until;
 clearConfirmation();
 if(flags[who]!==3||verified||!alive()||role===3)return true;
 confirmation={id,until:Date.now()+3000};
 warn='confirm';called='Unknown state · '+carrierNames[who]+' seen? Repeat within 3 seconds.';
 showReceipt();toast(called);
 confirmationTimer=setTimeout(clearConfirmation,3000);
 return false
}
function drawSightings(){
 for(const el of all('.spot')){
  const index=+el.dataset.val;
  el.classList.toggle('lit',index===selected);
  const text=reports.map((r,i)=>r&&r.i===index?carrierNames[i]:'').filter(Boolean).join(' + ');
  if(text&&text!==el.dataset.sighting)el.dataset.sighting=text;
  if(!text&&el.dataset.sighting)delete el.dataset.sighting
 }
}
function expireSightings(){
 if(m)return;
 let changed=false;
 for(const [who,r] of reports.entries())if(r&&Date.now()-r.at>=30000){reports[who]=null;changed=true}
 if(changed)selected=latestReport()?.i??-1;
 if(changed||reports.some(Boolean))drawSightings()
}
