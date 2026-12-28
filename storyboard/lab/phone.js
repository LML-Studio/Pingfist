'use strict';
// Playbook III through V share a private simulator. No chat, player data, game or network bindings.
const phones=new Map();
function phoneStudy(n,copy,theme,paint){
 if(n<81||n>140||phones.has(n)||copy.length!==5)throw Error('Invalid phone '+n);
 ideas[n-1]=copy;
 phones.set(n,{theme,paint});
}
const phArt={
 stats:'M3 20h18M5 16v-4h2v4zm6 0V8h2v8zm6 0V4h2v12z',
 rep:'M6 20V3m0 1h14l-3 5 3 5H6',
 chat:'M7 18H5a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3h14a3 3 0 0 1 3 3v8a3 3 0 0 1-3 3h-7l-5 4zM7 9h10M7 13h6',
 settings:'M3 6h3m4 0h11M3 12h11m4 0h3M3 18h5m4 0h9M6 4h4v4H6zM14 10h4v4h-4zM8 16h4v4H8z',
 ally:'M9 4a4 4 0 1 0 .001 0M2 20v-1a7 5 0 0 1 14 0v1M16 4a4 4 0 0 1 0 8m2 2q4 1 4 6',
 heart:'M12 21 3 12C-2 5 7 1 12 7c5-6 14-2 9 5zM12 10v6m-3-3h6',
 flag:'M5 21V3l5 1 4-1 6 1v11l-6-1-4 1-5-1',
 bolt:'M15 2 4 14h7l-2 8 11-13h-7z',
 star:'M12 2l3 7 7 3-7 3-3 7-3-7-7-3 7-3zM20 2v4m-2-2h4',
 lock:'M5 10h14v11H5zM8 10V7a4 4 0 1 1 8 0v3m-4 4v3',
 bell:'M3 18h18l-2-4V9A7 7 0 0 0 5 9v5zM10 21h4',
 shield:'M12 2l9 4c0 8-3 12-9 16C6 18 3 14 3 6zM8 11l3 3 5-5',
 ko:'M2 4v16M10 4l-7 8 7 8m7-16c-6 0-6 16 0 16s6-16 0-16z',
 target:'M12 1v6m0 10v6M1 12h6m10 0h6M12 4a8 8 0 1 1-.01 0M12 11v2',
 home:'M3 11l9-8 9 8v10h-7v-7h-4v7H3z',
 wifi:'M2 8q10-9 20 0M5 12q7-6 14 0m-11 4q4-4 8 0m-4 3v1',
 battery:'M2 6h18v12H2zM23 10v4M5 9v6m3-6v6m3-6v6m3-6v6',
 bars:'M4 19v-2m5 2v-6m5 6V9m5 10V5',
 speaker:'M3 9h4l6-5v16l-6-5H3zm14 0q3 3 0 6m3-9q5 6 0 12',
 power:'M12 1v10M6 5a9 9 0 1 0 12 0',
 back:'M15 5l-7 7 7 7',
 route:'M6 3 1 6v15l6-3 10 3 6-3V3l-6 3zM7 4v14m10-12v14',
};
const phEscape=v=>String(v).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;').replaceAll("'","&#39;");
const phIcon=(key,size=26)=>'<svg aria-hidden="true" width="'+size+'" height="'+size+'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="'+(phArt[key]||phArt.star)+'"/></svg>';
const phPressures=()=>id===90?pressureSamples.concat([[4,8]]):pressureSamples;
const phTime=(ms)=>{const d=new Date(ms);return {ms,at:pad(d.getHours())+':'+pad(d.getMinutes())}};
const phCode=()=>['WSG','AB','DS','AV'][map];
const phFactions=[['Silverwing Sentinels','The League of Arathor','Theramore Expeditionary Force','Stormpike Guard'],['Warsong Outriders','The Defilers','Darkspear Raiders','Frostwolf Clan']];
const phApps={chat:'Team chat',stats:'PvP stats',rep:'Reputation',settings:'Settings',efc:'Enemy flag carrier',sites:'Choose objective',calls:'Quick calls',count:'Incoming'};
const phBases=[
 'North roof','North tunnel','North ramp','North graveyard','North Berserker Hut','Midfield','South Berserker Hut','South graveyard','South ramp','South tunnel','South roof','North flag room','North second floor','North top of tunnel','South flag room','South second floor','South top of tunnel'
];
const phDefaults={
 protect:'Support our flag carrier!',efc:'EFC at {place}!',heal:'Heal me, please!',dispel:'Dispel, please!',
 INC:'INC {place} ×{count}!','Help':'Help at {place}!','Clear':'{place} clear!',Attack:'Attack {place}!',Defend:'Hold {place}!',
 'Take Mid':'Take mid! Secure the next flag!',Hold:'Hold the flag!','Cap Now':'Cap the flag now!'
};
const phFriendly={protect:'Support our flag carrier',efc:'Enemy flag carrier',heal:'Heal',dispel:'Dispel',INC:'Incoming'};
let ph,phVol=50,phLastLevel=50,phAudio,phHandlers=[],phHold,phToast,phTemplates={};
try{
 const values=JSON.parse(localStorage.getItem('pingfist.phones')||'{}');
 if(Number.isInteger(values.level)&&values.level>=0&&values.level<=100)phVol=values.level;
 if(Number.isInteger(values.soundOn)&&values.soundOn>0&&values.soundOn<=100)phLastLevel=values.soundOn;
 for(const op of Object.keys(phDefaults))if(!phInvalid(op,values.copy?.[op]))phTemplates[op]=values.copy[op];
}catch{}
function phSave(){if(phVol)phLastLevel=phVol;try{localStorage.setItem('pingfist.phones',JSON.stringify({level:phVol,soundOn:phLastLevel,copy:phTemplates}));return true}catch{return false}}
function phInvalid(op,t){
 if(typeof t!=='string'||!t.trim()||t.length>90||/[|\u0000-\u001f]/u.test(t)||t.includes(String.fromCodePoint(0x2014))||!/[\p{L}\p{N}]/u.test(t))return 'Enter a short plain message.';
 let s=t;
 for(const key of ['{place}','{count}'])if(phDefaults[op].includes(key)){
   if(!s.includes(key))return 'Keep '+key+' in this message.';
   s=s.replace(key,'');
 }
 return /[{}]/.test(s)?'Check your placeholders.':'';
}
function phBeep(){
 if(!phVol||!window.AudioContext)return;
 try{
  phAudio??=new AudioContext();
  if(phAudio.state==='suspended')phAudio.resume().catch(()=>{});
  const t=phAudio.currentTime;
  for(const [at,hz] of [[0,672],[.055,995]]){
   const o=phAudio.createOscillator(),v=phAudio.createGain();o.frequency.value=hz;
   v.gain.setValueAtTime(0,t+at);v.gain.linearRampToValueAtTime(phVol*.00068,t+at+.009);
   v.gain.exponentialRampToValueAtTime(.00001,t+at+.17);o.connect(v).connect(phAudio.destination);o.start(t+at);o.stop(t+at+.18);
  }
 }catch{}
}
function phAlly(i){
 return [
 ['Enemy carrier at the north tunnel!','Our carrier needs support!','EFC crossing midfield!'],
 ['Help at Blacksmith!','Incoming at Stables!','Farm is clear.'],
 ['Help at Abandoned Tower!','Incoming at Camp!','Meet at midfield.'],
 ['Hold Stonehearth Bunker!','Help at Iceblood Tower!','Group at Snowfall Graveyard.']
 ][map][i%3];
}
function resetPhone(){
 phCancel();clearTimeout(phToast);
 const start=Date.now();
 ph={started:start,lastDeath:0,mode:'open',screen:'home',turn:0,unread:1,edit:map===0?'protect':'Help',foes:3,assist:0,mem:{},thread:[
  {who:'Sable',text:phAlly(1),...phTime(start-3*60000)},{who:'You',text:'On my way!',...phTime(start-2*60000)},{who:'Lyra',text:phAlly(0),...phTime(start-1*60000)}]};
}
function phoneSwitch(){
 phCancel();clearTimeout(phToast);
 if(pressure>=phPressures().length)pressure=0;
 ph.mem={};ph.mode='open';ph.screen='home';ph.draft=null;
}
function phPortrait(size,other=false,sable=false){
 const atlas=((map<2)===(team==='H'))!==other?'roster':'fighters';
 return '<span class="phPortrait '+atlas+'" style="width:'+size+'px;height:'+size+'px;background-position:'+(sable?100-map%2*100:map%2*100)+'% '+(map>1?100:0)+'%"></span>';
}
function phMeter(w,h){
 const [a,b]=phPressures()[pressure]||pressureSamples[0];
 return '<span class="phMeter" style="width:'+(typeof w==='number'?w+'px':w)+';height:'+h+'px">'+Array.from({length:10},(_,i)=>'<i style="background:'+(i<Math.round(a/(a+b)*10)?'#51dfff':'#ff437c')+'"></i>').join('')+'</span>';
}
function phCopy(key){
 const place=map===0?phBases[selected]:full[map][selected];
 return (phTemplates[key]||phDefaults[key]).replace('{place}',place).replace('{count}',ph.foes)+(key==='INC'&&ph.assist?' Send '+ph.assist+'!':'');
}
function phRecord(incoming,key,reply){
 const who=incoming?(++ph.turn%2?'Sable':'Lyra'):'You';
 const text=incoming?phAlly(ph.turn):(reply??phCopy(key));
 const now=Date.now();
 ph.thread.push({who,text,sequence:(ph.thread.at(-1)?.sequence||0)+1,...phTime(now)});
 if(ph.thread.length>30)ph.thread.shift();
 if(!incoming&&ph.mode==='open')ph.screen='chat';
 if(ph.screen==='chat')ph.unread=0;else ph.unread=Math.min(ph.unread+Number(incoming),ph.thread.filter(m=>m.who!=='You').length);
 if(ph.mode==='off')return;
 const quiet=incoming&&id===101&&ph.mem.quiet;
 const [allies,foes]=phPressures()[pressure]||pressureSamples[0];
 const automatic=incoming&&id===104&&ph.mem.autoTone&&foes<=allies;
 if(!quiet&&!automatic)phBeep();
 refresh();
 if(quiet)return;
 if(ph.mode==='open'&&ph.screen==='chat')message(text);
 else if(ph.mode==='open')phNotice(who+' · '+(id===83&&ph.mem.veil?'Message hidden':text));
}
function phNotice(text){
 clearTimeout(phToast);const bar=hud.querySelector('.phToast');if(!bar)return;
 bar.textContent=text;bar.hidden=false;phToast=setTimeout(()=>bar.hidden=true,1750)
}
function phAction(key){
 if(!Object.hasOwn(phDefaults,key))return;
 if(map===0?!['heal','dispel','protect','efc'].includes(key):!['heal','dispel',...choices(selected)].includes(key))return;
 phRecord(false,key);
}
function phPage(btn,page){
 const head='<div class="phHeading">'+btn('back',phIcon('back'),'Back')+'<b>'+phApps[page]+'</b><small>'+phCode()+'</small></div>';
 const press=phPressures()[pressure]||pressureSamples[0];
 const score=id>=120?qScore():'<div class="phVitals">'+phPortrait(54)+'<span>'+press[0]+' Allies &nbsp; / &nbsp; '+press[1]+' Foes'+phMeter(164,10)+'</span><strong>K.O. ×'+ko+'</strong></div>';
 let pageHTML='';
 if(page==='chat'){
  pageHTML='<div class="phMessages" tabindex="0" aria-label="Team messages">'+ph.thread.map(m=>{
   const mine=m.who==='You';
   return '<div class="phMsg '+(mine?'mine':'')+'">'+(mine?'':phPortrait(43,true,m.who==='Sable'))+'<div><span>'+m.who+' &nbsp; '+m.at+'</span><p>'+phEscape(m.text)+'</p></div></div>';
  }).join('')+'</div>'+btn('ally',phIcon('ally',22)+' Simulate ally call','Simulate an ally call','phInline');
 }else if(page==='stats'||page==='rep'){
  const rep=page==='rep',ranks=[8200,9700,5550,10700];
  pageHTML='<div class="phData"><small>CHARACTER SAMPLE &nbsp; / &nbsp; '+(rep?stateText[team].toUpperCase():'50 MATCHES')+'</small><strong>'+(rep?'Honored':'72% won')+'</strong><p>'+(rep?'Progress toward Revered':'36 wins &nbsp; · &nbsp; 14 losses')+'</p>'+
  maps.map((name,i)=>{
   const [w,n]=[[12,16],[9,14],[8,10],[7,10]][i];
   return '<div class="phRow '+(i===map?'active':'')+'"><b>'+(rep?phFactions[+(team==='H')][i]:name)+'</b><span>'+(rep?ranks[i]+' / 12000':w+'W &nbsp; '+(n-w)+'L &nbsp; '+Math.round(w/n*100)+'%')+'</span><div><i style="width:'+(rep?ranks[i]/120:w/n*100)+'%"></i></div></div>';
  }).join('')+'<small>'+(rep?'Sample gains only. No match forecast.':'K.O. counter uses this simulation only.')+'</small></div>';
 }else if(page==='settings'){
  const options=map===0?['protect','efc','heal','dispel']:['heal','dispel','INC','Help','Clear','Attack',...(map===2?['Take Mid','Hold','Cap Now']:map===3?['Defend']:[])];
  if(!options.includes(ph.edit))ph.edit=options[0];
  const init=phDefaults[ph.edit];
  pageHTML='<div class="phSettings"><label>Pingfist notifications &nbsp; '+phVol+'%<input type="range" min="0" max="100" step="1" value="'+phVol+'"></label><label>Quick message<select>'+options.map(op=>'<option '+(ph.edit===op?'selected':'')+' value="'+op+'">'+(phFriendly[op]||op)+'</option>').join('')+'</select></label><textarea maxlength="90" aria-label="Custom message" spellcheck="false">'+phEscape(ph.draft??phTemplates[ph.edit]??init)+'</textarea><div class="phNote">'+(init.includes('{place}')?'Keep {place}'+(init.includes('{count}')?' and {count}':'')+' for the selected target.':'This call needs no location.')+'</div><div>'+btn('defaults','Reset','Reset this message')+btn('save','Save','Save this message')+'</div><small>Preview only. Stored in this browser.</small></div>';
 }else if(page==='efc'){
  // Forty-pixel lanes make the upper tunnel lip and the tunnel separate targets.
  const pins=[[259,59],[133,122],[318,127],[5,57],[280,190],[155,211],[35,227],[316,346],[5,284],[133,282],[259,346],[92,59],[176,59],[219,122],[92,346],[176,346],[219,282]];
  pageHTML='<div class="phMap"><strong>Pick a spot to report</strong>'+pins.map(([x,y],i)=>btn('spot|'+i,sites[0][i],phBases[i],'phPin','left:'+x+'px;top:'+y+'px;width:'+(i===5?90:i===0||i===10?55:79)+'px;--ring:'+(i===5?'#ffdf34':i<6||i>=11&&i<=13?'#ff607e':'#55d9ff')+';')).join('')+'<small>ToT = top of tunnel &nbsp; · &nbsp; GY = graveyard</small></div>';
 }else if(page==='sites'){
  pageHTML='<div class="phPlaces '+(map===3?'phValley':'')+'">'+all().map(i=>btn('target|'+i,sprite(i,map===3?23:44)+'<span>'+full[map][i]+'</span><b>'+({C:'!',N:'N',H:'H',A:'A'})[owner[i]]+'</b>',full[map][i]+' · '+stateText[owner[i]],'phPlace '+(i===selected?'phActive':''),'--rim:'+color[owner[i]])).join('')+'</div>';
 }else if(page==='calls'){
  pageHTML='<div class="phCalls"><span style="color:'+color[owner[selected]]+'">'+stateText[owner[selected]]+'</span><b>'+full[map][selected]+'</b>'+choices(selected).map(a=>btn('send|'+a,sprite(verbs[a][0],36,true)+a+(a==='INC'?' ›':''),a,'phOrder','--tone:'+({Y:'#ffdd40',P:'#ff589d',G:'#70ffd0',B:'#68e9ff'})[verbs[a][1]])).join('')+'</div>';
 }else if(page==='count'){
  pageHTML='<div class="phCount"><b>'+full[map][selected]+'</b><small>Reinforcements</small><div>'+[0,1,2,3,4].map(i=>btn('help|'+i,i?'+'+i:'None','Send '+i,ph.assist===i?'phActive':'')).join('')+'</div><small>Enemies</small><div class="phNumbers">'+Array.from({length:map===3?40:15},(_,j)=>btn('foes|'+(j+1),String(j+1),'Select '+(j+1)+' enemies',ph.foes===j+1?'phActive':'')).join('')+'</div>'+btn('confirm',phEscape(phCopy('INC')),'Send incoming call','phConfirm')+'</div>';
 }
 return '<div class="phPage">'+head+(page==='efc'?'':score)+pageHTML+'</div>';
}
function phoneCompose(n,chips,live){
 const {paint,theme}=phones.get(n),{shell,accent,wall,radius}=theme;
 const mode=live?ph.mode:'open',screen=live?ph.screen:'home';
 const handlers=[];
 function btn(op,html,label,cls='',style=''){
  const code=typeof op==='function'?'fn|'+(handlers.push(op)-1):op;
  return '<button data-do="phone|'+phEscape(code)+'" class="phBtn '+cls+'" aria-label="'+phEscape(label)+'" title="'+phEscape(label)+'" style="'+style+'">'+html+'</button>';
 }
 const history=ph.thread.map(m=>({...m,text:phEscape(m.text)})),lastAlly=history.findLast(m=>m.who!=='You')||null;
 const entry=ph.thread.at(-1),latest=phEscape(entry.text),lastFrom=entry.who;
 const [allies,foes]=phPressures()[pressure]||pressureSamples[0];
 const api={history,lastAlly,volume:phVol,btn,face:size=>phPortrait(size),ico:phIcon,repPoints:[8200,9700,5550,10700][map],stat:key=>({win:'72%',wins:'36',played:'50',standing:'Honored'})[key],
  latest,mem:live?ph.mem:{},ko,allies,foes,bg:maps[map],short:phCode(),target:phEscape(sites[map][selected]),
  meter:phMeter,me:'You',lastFrom,unread:ph.unread};
 const side='<div class="phHardware">'+btn('power',phIcon('power',19)+'<span></span>','Power · Tap to '+(mode==='dock'?'open':'dock')+' or hold for 3 seconds to close','phPower')+
 btn('louder','+','Notification volume up','phLouder')+btn('quieter','−','Notification volume down','phQuieter')+'</div>';
 const now=new Date();
 const bar='<div class="phStatus"><span>'+pad(now.getHours())+':'+pad(now.getMinutes())+'&nbsp; '+phCode()+'</span><i></i><span>'+phIcon('bars',18)+phIcon('wifi',19)+phIcon('battery',24)+'</span></div>';
 const quick=(k,ico,name,tip)=>btn(k,phIcon(ico,30)+'<span>'+name+'</span>',tip,'phSlot');
 let content='';
 const colors='--pshell:'+shell+';--pwall:'+wall+';--paccent:'+accent+';--pr:'+radius+'px;';
 if(mode==='off'){
  return '<div class="phOff" style="width:310px;height:160px">'+btn('open',phIcon('bolt',47),'Reopen Pingfist from the minimap','phMini')+'<span>Minimap &nbsp; / &nbsp; Tap to open</span><input autocomplete="off" placeholder="/pingfist" aria-label="Slash command"></div>';
 }
 if(n>100){
  const phone=realPhone(n,api,theme,mode,screen,bar,paint,chips,colors,now);
  if(live)phHandlers=handlers;
  return phone;
 }
 if(mode==='dock'){
  content=btn('open','<span class="phBrief">'+phPortrait(53)+'<span>'+allies+' Allies / '+foes+' Foes'+phMeter(166,10)+'</span><b>K.O. ×'+ko+'</b></span>'+
   '<span class="phNotice">'+phIcon('chat',28)+'<span><b>'+lastFrom+' &nbsp; · &nbsp; '+entry.at+'</b><span>'+latest+'</span></span></span><span class="phEarlier">'+history.at(-2).who+' &nbsp; • &nbsp; '+history.at(-2).text+'</span><strong>Tap to open &nbsp; ↑</strong>','Open phone','phWake');
 }else{
  const apps=screen==='home'?'<div class="phHome">'+paint(api)+'</div>':phPage(btn,screen);
  const common=map===0?quick('protect','shield','Protect','Support our flag carrier')+quick('efc','flag','Enemy FC','Report enemy flag carrier position'):
   quick('sites','route',sites[map][selected],'Choose objective · '+full[map][selected])+quick('calls','bolt','Call','Calls for '+full[map][selected]);
  content=apps+'<div class="phQuick">'+common+quick('heal','heart','Heal','Heal me, please!')+quick('dispel','star','Dispel','Dispel, please!')+'</div>'+
    '<div class="phNav">'+(n===85&&ph.mem.aboard&&['chat','stats','rep','settings'].includes(screen)?
      btn('transfer','› '+['Chat','Stats','Rep','Settings'][step(ph.mem.station||0,1,4)],'Next app on the line','phTransfer'):
      btn('chat',phIcon('chat',21)+(ph.unread?' '+Math.min(99,ph.unread):''),'Team chat','phToChat'))+
    btn('home',phIcon('home',20)+' Home','Home')+btn('lock',phIcon('lock',18)+' Dock','Dock phone')+'</div>';
 }
 if(live)phHandlers=handlers;
 return '<div class="phDevice p'+n+' ph-'+mode+'" style="'+colors+'">'+side+'<div class="phShell"><div class="phScreen">'+bar+content+
  '<div class="phToast" hidden role="status"></div></div></div><div class="phClocks">'+chips+'</div></div>';
}
function phCancel(){
 if(phHold){clearTimeout(phHold.time);phHold.node.classList.remove('holding');phHold=null}
}
function phStart(node,pointer){
 if(phHold||!node.isConnected)return;
 const h=phHold={node,pointer};
 node.classList.add('holding');
 h.time=setTimeout(()=>{
  if(h!==phHold||!node.isConnected||document.hidden||gallery.open)return phCancel();
  phCancel();ph.mode='off';ph.screen='home';refresh();hud.querySelector('.phMini')?.focus({preventScroll:true});
 },3000);
}
function phNavigate(screen){
 ph.screen=screen;if(screen==='home')ph.mem.aboard=false;if(screen==='chat')ph.unread=0;
 if(screen==='count'){ph.foes=3;ph.assist=0}
}
function phoneMounted(){
 phCancel();
 if(id===100)wireStack();
 if(id>=120&&ph.screen==="duo"&&ph.mode==="open")duoMounted();
 const thread=hud.querySelector('.phMessages');
 if(thread){
  const focus=ph.jump&&[...thread.children].find((node,i)=>ph.thread[i]===ph.jump);
  if(focus){focus.classList.add('phRecalled');thread.scrollTop=focus.offsetTop-thread.offsetTop-8}
  else thread.scrollTop=thread.scrollHeight;
  ph.jump=null;
 }
 const area=hud.querySelector('.phSettings textarea');
 if(area){
  area.oninput=()=>{ph.draft=area.value};
  const select=hud.querySelector('.phSettings select');
  select.onchange=()=>{ph.edit=select.value;ph.draft=null;refresh();hud.querySelector('.phSettings select').focus({preventScroll:true})};
  const range=hud.querySelector('.phSettings input');
  range.oninput=()=>{phVol=Number(range.value);range.parentNode.firstChild.nodeValue='Pingfist notifications '+phVol+'%'};
  range.onchange=()=>{phSave();phBeep()};
 }
 const pull=hud.querySelector('.pfPull');
 if(pull){
  let start;
  const direction=ph.mem.torn?1:-1;
  pull.onpointerdown=e=>{
   if(e.button!==0)return;
   start=e.clientY;
   pull.setPointerCapture(e.pointerId);
  };
  pull.onpointermove=e=>{
   if(start==null)return;
   const dist=Math.min(50,Math.max(0,direction*(e.clientY-start)/scale));
   pull.style.translate='0 '+Math.sign(e.clientY-start)*dist+'px';
   pull.style.filter=dist>=30?'brightness(1.25)':'';
  };
  pull.onpointercancel=pull.onlostpointercapture=()=>{start=null;pull.style.translate=pull.style.filter=''};
  pull.onpointerup=e=>{
   if(start==null)return;
   const dist=direction*(e.clientY-start)/scale;
   start=null;pull.style.translate=pull.style.filter='';
   if(dist>=30){pull.click()}
   else if(Math.abs(dist)>6){
    const skip=ev=>{if(ev.detail)ev.stopPropagation()};
    pull.addEventListener('click',skip,{once:true});
    setTimeout(()=>pull.removeEventListener('click',skip),0);
   }
  };
 }
 const power=hud.querySelector('.phPower');
 if(power){
  power.onpointerdown=e=>{if(e.button===0){power.dataset.cancelled='';power.setPointerCapture(e.pointerId);phStart(power,e.pointerId)}};
  power.onpointermove=e=>{
    if(phHold?.pointer!==e.pointerId)return;
    const r=power.getBoundingClientRect();
    if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom){power.dataset.cancelled='1';phCancel();power.releasePointerCapture(e.pointerId)}
  };
  power.onpointerup=power.onpointercancel=power.onlostpointercapture=phCancel;
  power.oncontextmenu=e=>e.preventDefault();
  power.onkeydown=e=>{if(e.key===' '||e.key==='Enter'){e.preventDefault();if(!e.repeat)phStart(power,'keyboard')}};
  power.onkeyup=e=>{if((e.key===' '||e.key==='Enter')&&phHold?.pointer==='keyboard'){phCancel();power.click()}};
  power.onblur=phCancel;
 }
}
window.addEventListener('blur',phCancel);
document.addEventListener('visibilitychange',phCancel);
function phToggle(){
 const node=hud.querySelector('.phDevice'),from=node?.getBoundingClientRect();
 ph.mode=ph.mode==='open'?'dock':'open';phNavigate('home');refresh();
 const now=hud.querySelector('.phDevice'),to=now.getBoundingClientRect();
 if(from&&!matchMedia('(prefers-reduced-motion: reduce)').matches){
  const ratio=from.width/to.width;
  const dy=(from.top-to.top)/scale,dx=(from.left-to.left)/scale;
  now.style.transformOrigin='top left';
  now.animate([{transform:'translate('+dx+'px,'+dy+'px) scale('+ratio+')',clipPath:'inset(0 0 '+(ph.mode==='open'?61:0)+'% 0)'},{transform:'none',clipPath:'inset(0)'}],{duration:260,easing:'cubic-bezier(.25,.8,.3,1)'});
 }
}
// Resolve keyboard focus against the new screen after the synchronous render.
function phFocusNext(op,button){
 const before=ph.screen,current=ph,cmd=button?.dataset.do;
 queueMicrotask(()=>{
  if(current!==ph||id<80||gallery.open)return;
  const same=before===ph.screen&&op!=='open'&&op!=='power'&&op!=='lock';
  const candidates=same?[...hud.querySelectorAll('[data-do]')].filter(b=>b.dataset.do===cmd):[];
  const match=candidates.find(b=>b.title===button?.title)||candidates[0];
  const target=match||hud.querySelector('.phWake,.phMini,.phPin,.phPlace,.phOrder,.phCount button,.phHome button,.qdPage button,.phMessages,.phSettings input')||hud.querySelector('.phHeading button');
  if(target){target.focus({preventScroll:true});if(target.closest('.phValley'))target.scrollIntoView({block:'nearest'})}
 });
}
function phoneDispatch(button,event){
 const lab=button.dataset.lab;
 if(ph.mode==='off'&&lab&&lab!=='ally')return true;
 if(id>=120&&['ko','ramp','death'].includes(lab)){qProgress(lab);return true}
 if(lab==='pressure'){pressure=step(pressure,1,phPressures().length);refresh();return true}
 if(lab==='ally'||lab==='ko'||lab==='team'||lab==='flip'||lab==='flag'){
  if(lab==='ally'){phRecord(true);return true}
  if(lab==='ko'){ko=Math.min(999,ko+1);refresh();if(ph.mode==='open')phNotice('K.O. ×'+ko+'   /   Fast travel, on the house!');return true}
  if(['calls','count'].includes(ph.screen))phNavigate('home');
  return false;
 }
 if(!button.dataset.do?.startsWith('phone|'))return false;
 const [,op,arg]=button.dataset.do.split('|');
 const j=Number(arg);
 if(op==='power'&&button.dataset.cancelled&&event.detail)return true;
 if(event.detail===0)phFocusNext(op,button);
 let note='';
 if(id>=120&&['duo','wuber','camera'].includes(op))phNavigate(op);
 else if(op==='fn')phHandlers[j]?.(event);
 else if(op==='mute'&&id===104){
  if(phVol){phLastLevel=phVol;phVol=0}
  else phVol=phLastLevel;
  phSave();phBeep();
 }
 else if(op==='sonar'){ph.mem.echo=phPressures()[pressure][0]-phPressures()[pressure][1];pressure=step(pressure,1,phPressures().length)}
 else if(op==='recall'){ph.jump=ph.thread.at(-1-j);phNavigate('chat')}
 else if(op==='express'){ph.mem.aboard=true;phNavigate(['chat','stats','rep','settings'][ph.mem.station||0])}
 else if(op==='transfer'){ph.mem.station=step(ph.mem.station||0,1,4);phNavigate(['chat','stats','rep','settings'][ph.mem.station])}
 else if(op==='open'||op==='power'||op==='lock'){phToggle();return true}
 else if(op==='louder'||op==='quieter'){phVol=Math.max(0,Math.min(100,phVol+(op==='louder'?10:-10)));phSave();phBeep();note=phVol?'Notification volume '+phVol+'%':'Notifications muted'}
 else if(op==='ally'){phRecord(true);return true}
 else if(op==='pressure')pressure=step(pressure,1,phPressures().length);
 else if(op==='ko'){ph.mem.flipAt=performance.now();ph.mem.flipper=button.dataset.flipper||(button.classList.contains('flipLeft')?'left':'right');if(button.classList.contains('hw-flip')&&ko<999){
   const lane=ph.mem.flipper==='left'?'attack':'defense';
   ph.mem[lane]=(ph.mem[lane]||0)+1;
  }
  ko=Math.min(999,ko+1);if(!button.classList.contains('hw-flip'))note='K.O. ×'+ko}
 else if(op==='back')phNavigate(({count:'calls',calls:'sites'})[ph.screen]||'home');
 else if(op==='efc'&&ph.screen==='efc')phNavigate('home');
 else if(Object.hasOwn(phApps,op)||op==='home')phNavigate(op);
 else if(op==='spot'&&ph.screen==='efc'&&map===0&&phBases[j]){change(j);phAction('efc');return true}
 else if(op==='target'&&ph.screen==='sites'&&map!==0&&sites[map][j]){change(j);phNavigate('calls')}
 else if(op==='send'&&ph.screen==='calls'&&choices(selected).includes(arg)){
  if(arg==='INC')phNavigate('count');
  else {phAction(arg);return true}
 }else if(op==='foes')ph.foes=j;
 else if(op==='help')ph.assist=j;
 else if(op==='confirm'&&ph.screen==='count'){phAction('INC');return true}
 else if(['protect','heal','dispel'].includes(op)){phAction(op);return true}
 else if(op==='defaults'){delete phTemplates[ph.edit];ph.draft=null;phSave();note='Original message restored'}
 else if(op==='save'){
  const t=hud.querySelector('.phSettings textarea').value.trim(),error=phInvalid(ph.edit,t);
  if(error){phNotice(error);return true}
  phTemplates[ph.edit]=t;ph.draft=null;note=phSave()?'Message saved in this browser':'Saved for this session';
 }
 refresh();if(note)phNotice(note);
 return true;
}
function phoneKey(e){
 if(e.repeat&&(e.key==='Enter'||e.key===' ')&&e.target.closest('#hud button')){e.preventDefault();return true}
 if(e.key==='Escape'&&phHold){e.preventDefault();phHold.node.dataset.cancelled='1';phCancel();return true}
 if(e.target.matches('textarea,select,input')){
  if(e.key==='Enter'&&e.target.closest('.phOff')){
   if(e.target.value.trim().toLowerCase()==='/pingfist'){phFocusNext('open');phToggle()}else message('Type /pingfist to reopen.');
  }else if(e.key==='Escape')e.target.blur();
  return true;
 }
 if(e.key==='Escape'&&ph.mode==='open'){
  phCancel();
  phFocusNext('back');if(ph.screen==='home')phToggle();else{phNavigate('home');refresh()}
  return true;
 }
 return false;
}
