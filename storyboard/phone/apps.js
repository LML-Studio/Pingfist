let hideNotice;
function toast(text){
 const b=el('banner');
 clearTimeout(hideNotice);
 b.tabIndex=-1;b.setAttribute('role','status');b.classList.remove('undo');b.onclick=null;b.textContent=text;b.hidden=false;
 hideNotice=setTimeout(()=>b.hidden=true,2150);
}
function paintThread(preserve=false,entries=chat){
 const feed=el('feed');
 if(!feed){if(el('inbox'))thread();return}
 if(feed.hasAttribute('data-archive'))return;
 const pos=feed.scrollTop, reading=preserve&&feed.scrollHeight-pos-feed.clientHeight>24;
 feed.innerHTML=entries.map(m=>'<div class="'+(m.from==='You'?'out':'in')+'"><small>'+m.from+' · '+clock(m.time)+'</small><span>'+esc(m.text)+'</span></div>').join('');
 feed.scrollTop=reading?pos:feed.scrollHeight;
}
function syncTeam(){
 if(el('inbox'))thread();
 const reply=el('reply');
 if(!reply)return;
 reply.firstChild.readOnly=ended;
 reply.firstChild.placeholder=ended?'Match over':'Message your team';
 reply.lastChild.disabled=ended;
 el('teamLabel').textContent=maps[map]+(ended?' · Final':' · Team');
 romance.badge();
}
function thread(){
 const page=el('page'),last=chat.at(-1),cheer=kudos.latest(),partner=romance.summary();
 const stamp=ms=>new Date(ms).toLocaleDateString('en-US',{month:'short',day:'numeric'});
 const row=(id,avatar,name,when,body,kind)=>'<button id="'+id+'" class="letter '+kind+'">'+avatar+
  '<span><b>'+esc(name)+'</b><time>'+esc(when)+'</time><small>'+esc(body)+'</small></span>'+symbol('next',16)+'</button>';
 const crest=i=>'<i class="field'+i+'">'+symbol('flag',27)+'</i>';
 const preview=m=>m.from+' · '+m.text;
 const old=el('inbox')?page.scrollTop:0,focus=page.contains(document.activeElement)?document.activeElement.id:'';
 const direct=socialView.recent(region,realm).slice(0,17);
 const past=matchThreads.slice(0,17-direct.length);
 page.innerHTML='<section id="inbox"><header><h2>Conversations</h2><button data-app="contacts" aria-label="Open Contacts">'+symbol('contacts',23)+'</button></header><div>'+
  row('openTeam',crest(map),maps[map],ended?'Final':'Live',preview(last),'current')+
  row('openCheers','<i>'+symbol('bolt',26)+'</i>','Announcer',cheer?clock(cheer.time):'',cheer?cheer.line:'Your private K.O. cheers','announcer')+
  row('openPartner',partner.image,partner.name+' ♥',partner.time?stamp(partner.time):'',partner.text||'A photo after your next match','romantic')+'</div>'+
  (direct.length?'<h3>Contacts</h3><div>'+direct.map(p=>row('contact-'+p.id,'<i>'+esc(p.name.charAt(0))+'</i>',p.name,p.source,p.line,'direct')).join('')+'</div>':'')+
  (past.length?'<h3>Past battlegrounds</h3><div>'+past.map((m,i)=>row('past'+i,crest(m.map),maps[m.map],stamp(m.time)+' · '+clock(m.time),preview(m.messages.at(-1)),'past')).join('')+'</div>':'')+
  '<p>Team history lasts for this visit. Private texts are simulated.</p></section>';
 el('openCheers').onclick=kudos.open;
 el('openPartner').onclick=romance.open;
 el('openTeam').onclick=()=>openTeam();
 direct.forEach(p=>el('contact-'+p.id).onclick=()=>openApp('contacts',p.id));
 past.forEach((m,i)=>el('past'+i).onclick=()=>openTeam(m,i));
 romance.badge();
 page.scrollTop=old;
 if(focus&&el(focus))el(focus).focus({preventScroll:true});
}
function openTeam(record,index){
 const page=el('page');
 page.innerHTML='<div class="thread"><div class="threadName teamName"><button id="returnTeam">'+symbol('back',16)+' Messages</button><span id="teamLabel"></span></div><div id="feed" role="log" tabindex="0"></div>'+
  (record?'<p class="archived">Final · Read only</p>':'<form id="reply"><input aria-label="Team message" autocomplete="off" maxlength="120"><button aria-label="Send reply">↑</button></form>')+'</div>';
 el('returnTeam').onclick=()=>{thread();el(record?'past'+index:'openTeam')?.focus()};
 page.scrollTop=0;
 if(record){
  el('teamLabel').textContent=maps[record.map];
  const feed=el('feed');
  paintThread(false,record.messages);
  feed.setAttribute('data-archive','');
  feed.focus({preventScroll:true});
  return;
 }
 const draft=el('reply').firstChild;
 draft.value=teamDraft;
 draft.oninput=()=>{teamDraft=draft.value};
 syncTeam();
 paintThread();
 el('reply').onsubmit=e=>{
  e.preventDefault();if(ended)return;
  const input=e.target.firstChild;
  const text=clean(input.value);
  if(!/[\p{L}\p{N}\p{S}]/u.test(text))return;
  receive('You',text);input.value=teamDraft='';paintThread();updateHome();
 };
}
function settings(){
 const page=el('page');
 page.innerHTML='<div class="pane options"><h3>Wallpaper & appearance</h3><div class="optionsRow">'+themes.map(t=>'<button data-theme="'+t+'" aria-pressed="'+(theme===t)+'"><i></i>'+t+'</button>').join('')+'</div>'+
 '<div id="soundPanel"></div><h3>Call wording</h3><form id="editor"><select aria-label="Choose call">'+Object.keys(wording).map(k=>'<option value="'+k+'">'+({efc:'Enemy flag carrier',protect:'Protect',heal:'Heal',dispel:'Dispel'}[k]||k)+'</option>').join('')+'</select><textarea maxlength="120" rows="2" aria-label="Custom text"></textarea><small></small><div><button type="button" id="restore">Original</button><button class="solid">Save text</button></div></form>'+
 '<label class="transport">Wuber on page two (demo)<input id="transport" type="checkbox" '+(transport?'checked':'')+'></label><p>Themes and wording stay in this browser. Side keys request healing and dispels. Hold power for three seconds to close.</p></div>';
 page.querySelectorAll('[data-theme]').forEach(b=>b.onclick=()=>{theme=b.dataset.theme;applyTheme();save();page.querySelectorAll('[data-theme]').forEach(choice=>choice.setAttribute('aria-pressed',String(choice===b)))});
 el('soundPanel').append(phoneSounds.settings());
 el('soundPanel').after(romance.settings());
 el('transport').onchange=e=>{transport=e.target.checked;refreshPages()};
 decorateSettings(page);
 const form=el('editor'),select=form.querySelector('select'),input=form.querySelector('textarea');
 function edit(){
  input.value=wording[select.value];
  const tags=phDefaults[select.value].match(/\{\w+\}/g)||[];
  form.querySelector('small').textContent=tags.length?'Keep '+tags.join(' and ')+' in your message.':'Use plain text, up to 120 characters.';
 }
 select.onchange=edit;edit();
 el('restore').onclick=()=>{input.value=phDefaults[select.value];input.focus()};
 form.onsubmit=e=>{
  e.preventDefault();const value=clean(input.value);
  if(!valid(select.value,value)){toast('Use visible text and the required placeholders.');input.focus();return}
  wording[select.value]=value;input.value=value;save();toast('Call saved');
 };
}
function report(){
 if(app==='stats')return insights();
 const rep=app==='reputation';
 const [n,w]=scores.reduce(([n,w],[a,b])=>[n+a,w+b],[0,0]);
 const gains=[8150,5320,1400,10440];
 el('page').innerHTML='<section class="pane report"><small>Sample data · '+(team==='A'?'Alliance':'Horde')+'</small>'+
 (rep?'<h2>Road to Exalted</h2><p>Honored · Progress toward Revered</p>':'<h2>'+Math.round(w/n*100)+'% win rate</h2><p>'+n+' played · '+w+' victories · '+(n-w)+' losses</p>')+
 maps.map((name,i)=>{
  const [played,wins]=scores[i];
  return '<div class="statline"><b>'+(rep?phFactions[team==='H'?1:0][i]:name)+'</b><div class="track"><i style="width:'+(rep?gains[i]/120:wins/played*100)+'%"></i></div><small>'+(rep?gains[i].toLocaleString('en-US')+' / 12,000 · '+name:wins+' won · '+(played-wins)+' lost · '+Math.round(wins/played*100)+'%')+'</small></div>';
 }).join('')+'<p>'+(rep?'Reputation is independent of PvP rank.':'Draws count as losses. The current match is separate.')+'</p></section>';
}
function lensView(){
 el('page').innerHTML='<div class="lens"><div id="scene">'+(scenery?'':'<div id="subject"></div>')+'</div><div><button id="change">'+(scenery?'Selfie':'Scenery')+'</button><button id="shoot" aria-label="Take photo"></button><button data-app="photos">Photos</button></div><small>Practice art only · No camera or screen access</small></div>';
 el('change').onclick=()=>{scenery=!scenery;lensView()};
 el('shoot').onclick=capture;
}
async function capture(){
 const dialog=el('capture'),cv=dialog.firstChild,cap=dialog.lastChild,g=cv.getContext('2d');
 if(dialog.open)return;
 const bg=async node=>{
  const im=new Image();
  im.src=getComputedStyle(node).backgroundImage.slice(5,-2);
  await im.decode();return im;
 };
 const delay=ms=>new Promise(done=>setTimeout(done,ms));
 const run=Symbol();
 dialog.run=run;dialog.onclick=()=>dialog.close();
 const active=()=>dialog.run===run&&dialog.open&&!document.hidden;
 g.clearRect(0,0,960,1200);cap.textContent='';dialog.showModal();
 try{
  const [world,person]=await Promise.all([bg(el('scene')),scenery?null:bg(el('subject'))]);
  if(!active())return;
  const w=world.height*.8;
  g.drawImage(world,(world.width-w)/2,0,w,world.height,0,0,960,1200);
  if(person)g.drawImage(person,0,0,person.width/2,person.height/2,0,240,960,960);
  for(let n=3;n>=0;n--){
   if(!active())return;
   cap.textContent=n;await delay(n?1000:220);
  }
  if(!active())return;
  cap.textContent='';await delay(150);
  if(!active())return;
  shots.unshift(cv.toDataURL('image/png'));shots=shots.slice(0,6);
  await delay(1000);
  if(!active())return;
  dialog.close();openApp('photos');
 }catch{if(active())toast('Open the hosted or offline build for photos.')}
 finally{if(dialog.run===run)dialog.close()}
}
document.addEventListener('visibilitychange',()=>{if(document.hidden)el('capture').close()});
function photos(i=0){
 const page=el('page');
 if(!shots.length){page.innerHTML='<div class="pane empty">'+symbol('photos',86)+'<h2>No photos yet</h2><button class="solid" data-app="camera">Open Camera</button></div>';return}
 page.innerHTML='<div class="roll"><button id="enlargeShot" aria-expanded="false" aria-label="Enlarge photo"><img alt="Practice photo" src="'+shots[i]+'"></button><div>'+shots.map((src,j)=>'<button data-shot="'+j+'" aria-label="Show photo '+(j+1)+'"><img alt="" src="'+src+'"></button>').join('')+'</div><a download="Practice-photo.png" href="'+shots[i]+'">Save PNG</a> · Six latest shots, cleared on reload</div>';
 const zoom=el('enlargeShot');
 zoom.onclick=()=>{
  const active=zoom.classList.toggle('expanded');
  zoom.setAttribute('aria-expanded',String(active));
  zoom.setAttribute('aria-label',active?'Close photo':'Enlarge photo');
  zoom.nextElementSibling.inert=zoom.nextElementSibling.nextElementSibling.inert=active;
 };
 page.querySelectorAll('[data-shot]').forEach(b=>b.onclick=()=>photos(+b.dataset.shot));
}
function openApp(key,spot=null,moveFocus=true){
 endDemo();
 if(mode!=='open')return;
 if(key==='music'){toast('Music is a placeholder.');return}
 const page=el('page');
 kudos.hide();
 romance.hide();
 app=key;objective=spot;
 el('glass').dataset.current=key;
 if(isLibrary())showDesktop(false);
 el('desktops').hidden=!!key;el('opened').hidden=!key;
 el('banner').hidden=true;
 el('title').textContent=appLabels[key]||'';
 page.replaceChildren();page.scrollTop=0;
 updateHome();
 if(key==='match'||key==='contacts')page.append(socialView({app,region,realm,group,capacity:5,conversationId:spot}));
 if(key==='call'){
  const menu=dialView({...field(),spot,send:(...args)=>{if(menu.isConnected)send(...args)},close:home=>openApp(home||spot===null?'':'map')});
  el('title').textContent=menu.field;
  page.append(menu);
 }
 if(key==='map'){
  const atlas=atlasView({...field(),pick:i=>{
   if(!atlas.isConnected)return;
   if(map===0)send('efc',i);else openApp('call',i);
  }});
  page.append(atlas);
 }
 if(key==='messages')thread();
 if(key==='settings')settings();
 if(key==='stats'||key==='reputation')report();
 if(key==='camera')lensView();
 if(key==='photos')photos();
 if(key==='clock')page.append(timepieceView());
 if(moveFocus&&key)(page.querySelector('[data-action],.atlasViewport,.social [data-social=enable],#openTeam,#reply input')||el('done')).focus({preventScroll:true});
 if(!key&&moveFocus)el('gesture').focus({preventScroll:true});
}
function back(){
 if(partnerAlbum.close())return;
 if(el('enlargeShot')?.classList.contains('expanded')){el('enlargeShot').click();return}
 const dial=el('page').querySelector('.dialApp');
 if(dial)return dial.goBack();
 const step=el('page').querySelector('#returnTeam,.atlasWalk:not([hidden]) .atlasLeave,.atlasList:not([hidden]) ~ .atlasTools .atlasToggle,.social [data-social="back"]');
 if(step)step.click();else openApp('');
}
