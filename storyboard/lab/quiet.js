'use strict';
// Playbook V. All calls, matches, launches and photos are browser exercises.
Object.assign(mobilePaths,{
 duo:'<path d="M36 58 14 36C-1 16 20 2 36 20 52 2 73 16 58 36Z"/><path d="M21 32h10l4-7 5 15 4-8h7" fill="none" stroke="#ef4474" stroke-width="4" stroke-linejoin="round"/>',
 wuber:'<path d="M11 21h9l6 24 6-20h8l6 20 6-24h9L51 53H41l-5-16-5 16H21Z"/>',
 protect:'<path d="M36 8c7 5 16 8 23 9v15c0 14-9 25-23 32C22 57 13 46 13 32V17c7-1 16-4 23-9ZM22 33l11 12 18-20-5-4-13 14-6-7Z" fill-rule="evenodd"/>',
 efc:'<path fill="#7cd592" d="M0 0h72v72H0Z"/><path fill="#9cddff" d="M0 23 72 64V72H0Z"/><path stroke="#fff" stroke-width="10" d="M-4 17 77 62M3 63 68 8"/><path stroke="#ffcf58" stroke-width="6" d="M19-4 47 74"/><path fill="#ec425c" stroke="#fff" stroke-width="2" d="M43 48 30 30a16 16 0 1 1 26 0Z"/><circle cx="43" cy="21" r="6" fill="#fff"/>',
 camera:'<path d="M15 21H23L28 14H44L49 21H57Q62 21 62 26V49Q62 55 56 55H16Q10 55 10 49V26Q10 21 15 21ZM36 24A14 14 0 1 0 36 52A14 14 0 1 0 36 24Z" fill-rule="evenodd"/><circle cx="36" cy="38" r="9"/><circle cx="54" cy="28" r="2.8" fill="#ffcf34"/>',
 calls:'<path d="m40 6-26 34h20l-4 26 28-36H38z"/>'
});
const qSteps=[0,3,5,10,20],qLabels=['Cool','Warming up','On fire','Overdrive','Godlike'];
function qProgress(op){
 const streak=ko-ph.lastDeath;
 if(op==='death'){
  ph.lives=[...(ph.lives||[]),streak].slice(-5);
  ph.lastDeath=ko;
 }
 else ko=Math.min(999,ko+(op==='ramp'?(qSteps.find(x=>x>streak)??(streak+1))-streak:1));
 refresh();
 if(ph.mode==='open')phNotice(op==='death'?'New life · Match total kept':qLabels[qTier(ko-ph.lastDeath)]+' · '+(ko-ph.lastDeath)+' this life');
}
function qStudy(n,meta,theme,paint){
 phoneStudy(n,meta,{cut:'island',radius:56,...theme},p=>'<div class="qHome">'+paint(p)+'</div>');
}
function qTier(streak){return qSteps.filter(x=>streak>=x).length-1}
function qBar(streak){
 const tier=qTier(streak),w=Math.min(streak*5,100);
 const flames=tier<2?'':Array.from({length:Math.min(streak,20)},(_,i)=>'<i style="left:'+((i+.5)*100/Math.min(streak,20))+'%;--flame:'+(8+(i*97)%14+tier*2)+'px;animation-delay:-'+(i*67)+'ms"></i>').join('');
 return '<span class="qTrack heat'+tier+'" role="meter" aria-label="K.O.s this life" aria-valuemin="0" aria-valuemax="20" aria-valuenow="'+Math.min(streak,20)+'" aria-valuetext="'+streak+' this life · '+qLabels[tier]+'"><span style="width:'+w+'%">'+flames+'</span></span>';
}
function qScore(){
 return '<div class="phVitals qScore">'+phPortrait(50)+'<span>'+qLabels[qTier(ko-ph.lastDeath)]+' · '+(ko-ph.lastDeath)+' this life'+qBar(ko-ph.lastDeath)+'</span><strong>'+ko+' K.O.</strong></div>';
}
function qRow(p,keys,icon=54,shape='squircle'){
 const labels={stats:'PvP stats',rep:'Reputation',duo:'Duo',wuber:'Wuber',protect:'Protect',efc:'Map',calls:'Call',camera:'Camera',chat:'Messages',sites:p.target};
 return keys.map(k=>p.btn(k,p.appIcon(k==='sites'?'efc':k,icon,shape)+'<span>'+labels[k]+'</span>'+(k==='chat'&&p.unread?'<sup>'+p.unread+'</sup>':''),k==='sites'?'Choose objective · '+full[map][selected]:k==='efc'?'Map · Report enemy flag carrier':k==='protect'?'Protect our flag carrier':labels[k],'qIcon q-'+k)).join('');
}
function qList(p,count){
 return '<div class="qFeed">'+p.history.slice(-count).reverse().map((m,i)=>p.btn('recall|'+i,'<i>'+m.who[0]+'</i><span><b>'+m.who+'</b><small>'+m.at+'</small><span>'+m.text+'</span></span>','Read '+m.who+' at '+m.at,'qMessage'+(m.who==='You'?' mine':''))).join('')+'</div>';
}
function quietPhone(n,p,mode,screen,paint){
 const {btn,ico}=p;
 p.streak=ko-ph.lastDeath;p.tier=qTier(p.streak);p.heat=()=>qBar(p.streak);
 p.reply=text=>phRecord(false,null,text);
 p.apps=(size=52,shape='squircle')=>'<div class="qApps">'+qRow(p,['stats','rep','duo','wuber'],size,shape)+'</div>';
 p.feed=(count=2)=>qList(p,count);
 if(mode==='dock'){
  return btn('open','<span class="qPeek">'+p.face(43)+'<span>'+p.streak+' this life'+p.heat()+'</span><b>'+ko+' K.O.</b></span>'+
   p.history.slice(-2).reverse().map(m=>'<span class="osAlert">'+mobileIcon('chat',34)+'<span><b>'+m.who+'</b><small>'+m.at+'</small><span>'+m.text+'</span></span></span>').join('')+'<strong>Tap to open</strong>','Open phone','phWake');
 }
 const content=screen==='home'?'<div class="phHome">'+paint(p)+'</div>':
 ['duo','camera','wuber'].includes(screen)?'<div class="qdPage">'+(screen==='duo'?duoApp(p):screen==='camera'?qCamera(p):qRide(p))+'</div>':phPage(btn,screen);
 const tray=map===0?['chat','protect','efc','camera']:['chat','sites','calls','camera'];
 if(n===136&&p.mem.southpaw)tray.reverse();
 return content+'<div class="qDock">'+qRow(p,tray,48)+'</div><div class="phNav qNav">'+
 btn('lock',ico('lock',15),'Dock phone','qLock')+btn('home','<span></span>','Home','osHomeKey')+btn('settings',ico('settings',16),'Settings','qGear')+'</div>';
}
let rideState=0;
function qRide(p){
 const [title,tip]=[['Wuber panel','Preview the handoff to the separate add-on.'],['Wuber not found','Please install Wuber to request a ride.'],['Wuber is disabled','Enable Wuber in the AddOns menu and reload the game.']][rideState];
 return '<div class="qRide">'+p.btn('home',p.ico('back',19)+' Home','Home','qExit')+
 '<strong>Wuber</strong><span>Integration preview</span><div class="qRoads"><i></i>'+(rideState?p.appIcon('wuber',80):'<div class="qHandoff">'+p.appIcon('wuber',45)+'<div><b>Wuber</b><small>Rider · Practice view</small></div>'+p.btn('home','Return','Return to Pingfist','qReturn')+'</div>')+'</div><b>'+title+'</b><p>'+tip+'</p><small>Simulate installation status</small><div class="qSegments">'+['Installed','Missing','Disabled'].map((t,i)=>p.btn(()=>{rideState=i},t,t,'qSegment'+(rideState===i?' on':''))).join('')+'</div><small>Demo only · No ride requested</small></div>';
}
