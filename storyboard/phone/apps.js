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
 feed.innerHTML=entries.map(m=>'<div class="'+(m.from==='You'?'out':'in')+'">'+(m.from==='You'?'':'<i class="teamAvatar" aria-hidden="true">'+esc(m.from[0])+'</i>')+'<small>'+esc(m.from)+' · '+clock(m.time)+'</small><span>'+esc(m.text)+'</span></div>').join('');
 feed.scrollTop=reading?pos:feed.scrollHeight;
}
function syncTeam(){
 if(el('inbox'))thread();
 const reply=el('reply');
 if(!reply)return;
 reply.firstChild.readOnly=ended||town;
 reply.firstChild.placeholder=town?'Join a battleground':ended?'Match over':'Message your team';
 reply.lastChild.disabled=ended||town;
 el('teamLabel').textContent=maps[map]+(town?' · Last team':ended?' · Final':' · Team');
 messageBadges();
}
function thread(){
 const page=el('page'),last=chat.at(-1);
 const when=ms=>new Date(ms).toDateString()===new Date().toDateString()?clock(ms):
  new Date(ms).toLocaleDateString('en-US',{month:'short',day:'numeric'});
 const crest=i=>'<i class="field'+i+'">'+symbol('flag',27)+'</i>';
 const preview=m=>m.from+' · '+m.text;
 const old=el('inbox')?page.scrollTop:0,focus=page.contains(document.activeElement)?document.activeElement.id:'';
 const rows=[{id:'openTeam',avatar:crest(map),name:maps[map],stamp:town?'Last team':ended?'Final':'Live',body:preview(last),
  style:'current',kind:'team',open:()=>openTeam()}];
 const stories=romance.recent().map(m=>{
  const active=m.cell===romance.sender().cell;
  return {id:active?'openPartner':'partner-'+m.cell,cell:m.cell,avatar:romance.portrait(m),name:m.name+' ♥',
   time:m.time||0,body:m.text?(m.mine?'You · ':'')+m.text:'Say hello or choose a portrait',
   style:'romantic',kind:'partner',active,open:()=>romance.open(null,m.cell)};
 });
 for(const [i,m] of kudos.recent().entries()){
  stories.push({id:i?'fan-'+m.cell:'openCheers',cell:m.cell,avatar:romance.portrait(m),name:m.from,
   time:m.time,body:m.line,style:'fan',kind:'cheer',open:()=>kudos.open(null,m.cell)});
 }
 for(const row of stories)row.unread=notices.some(n=>n.kind===row.kind&&n.entry.cell===row.cell&&!n.read&&!n.dismissed);
 stories.sort((a,b)=>Number(!!b.active)-Number(!!a.active)||Number(b.unread)-Number(a.unread)||b.time-a.time);
 // Player contacts have their own route. Only the local characters use the story composer.
 const direct=socialView.recent(region,realm).map(p=>({id:'contact-'+p.id,
  avatar:'<i>'+esc(p.name.charAt(0))+'</i>',name:p.name,stamp:p.source,body:p.line,style:'direct',open:()=>openApp('contacts',p.id)}));
 const past=matchThreads.map((m,i)=>({id:'past'+i,avatar:crest(m.map),name:maps[m.map],
  stamp:when(m.time),body:preview(m.messages.at(-1)),style:'past',open:()=>openTeam(m,i)}));
 const count=Math.min(19,stories.filter(r=>r.active||r.unread).length);
 rows.push(...stories.slice(0,count),...direct,...stories.slice(count),...past);
 rows.splice(20);
 page.innerHTML='<section id="inbox"><header><h2>Conversations</h2><button data-app="contacts" aria-label="Open Contacts">'+symbol('contacts',23)+'</button></header><div>'+
  rows.map(r=>'<button id="'+esc(r.id)+'" class="letter '+r.style+'"'+
   (r.kind?' data-kind="'+r.kind+'"':'')+(r.cell!==undefined?' data-cell="'+r.cell+'"':'')+'>'+r.avatar+
   '<span><b>'+esc(r.name)+'</b><time>'+esc(r.stamp||(r.time?when(r.time):''))+'</time>'+
   '<small>'+(r.style==='fan'?'<em>Fan club</em> ':'')+esc(r.body)+'</small></span>'+symbol('next',16)+'</button>').join('')+
  '</div></section>';
 rows.forEach(r=>el(r.id).onclick=r.open);
 messageBadges();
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
 readNotices('team');
 const feed=el('feed');
 feed.onscroll=()=>{
  if(feed.isConnected&&feed.scrollHeight-feed.scrollTop-feed.clientHeight<=24)readNotices('team');
 };
 const draft=el('reply').firstChild;
 draft.value=teamDraft;
 draft.oninput=()=>{teamDraft=draft.value};
 syncTeam();
 paintThread();
 el('reply').onsubmit=e=>{
  e.preventDefault();if(town||ended||!e.target.isConnected||e.target!==el('reply'))return;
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
 if(app==='reputation')return standingView();
}
function lensView(){
 const page=el('page');
 const timer='<svg width="19" height="19" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="14" r="8"/><path d="M10 2h4m-2 0v4m6 2 2-2m-8 3v5l4 2"/></svg>';
 const flip='<svg width="31" height="31" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 11A9 9 0 0 1 19 6V2m0 4h-5m7 7A9 9 0 0 1 5 18v4m0-4h5"/></svg>';
 const thumb=shots.length?'<img alt="" src="'+shots[0]+'">':symbol('photos',36);
 page.innerHTML='<section class="lens" aria-label="Practice camera">'+
  '<div id="scene"><div id="subject"></div><i aria-hidden="true"></i><strong>Practice art</strong><span>'+timer+' 3 s</span></div>'+
  '<div class="lensModes" role="group" aria-label="Camera mode">'+
  '<button data-lens="scenery">Scenery</button><button data-lens="selfie">Selfie</button></div>'+
  '<div class="lensKeys"><button data-app="photos"><span>'+thumb+'</span>Photos</button>'+
  '<button id="shoot" aria-label="Take photo after 3 seconds" aria-describedby="lensPrivacy"><span></span>Take photo</button>'+
  '<button id="change"><span>'+flip+'</span>Flip</button></div>'+
  '<small id="lensPrivacy">Illustrations only · No camera or screen access</small></section>';
 const scene=el('scene'),modes=page.querySelector('.lensModes');
 function choose(isScenery){
  scenery=isScenery;
  scene.dataset.mode=scenery?'scenery':'selfie';
  el('subject').hidden=scenery;
  el('change').setAttribute('aria-label',scenery?'Flip to Selfie':'Flip to Scenery');
  for(const b of modes.children)b.setAttribute('aria-pressed',String(b.dataset.lens===scene.dataset.mode));
 }
 choose(scenery);
 for(const b of modes.children){
  b.onclick=()=>choose(b.dataset.lens==='scenery');
  b.onkeydown=e=>{
   if(e.key!=='ArrowLeft'&&e.key!=='ArrowRight')return;
   e.preventDefault();
   choose(e.key==='ArrowLeft');
   modes.querySelector('[aria-pressed=true]').focus({preventScroll:true});
  };
 }
 let start;
 scene.onpointerdown=e=>{
  if(!e.isPrimary||e.button)return;
  scene.setPointerCapture(e.pointerId);
  start=e;
 };
 scene.onpointerup=e=>{
  if(start?.pointerId!==e.pointerId)return;
  const x=e.clientX-start.clientX,y=e.clientY-start.clientY;
  start=null;
  if(Math.abs(x)>Math.max(32,Math.abs(y)))choose(x>0);
 };
 scene.onlostpointercapture=scene.onpointercancel=()=>{start=null};
 el('change').onclick=()=>choose(!scenery);
 el('shoot').onclick=capture;
}
async function capture(){
 const dialog=el('capture'),cv=dialog.querySelector('canvas'),cap=dialog.querySelector('strong');
 const scene=el('scene');
 if(dialog.open||!scene||document.hidden)return;
 const bg=async node=>{
  const im=new Image();
  im.src=getComputedStyle(node).backgroundImage.slice(5,-2);
  await im.decode();return im;
 };
 const delay=ms=>new Promise(done=>setTimeout(done,ms));
 const run=Symbol();
 dialog.run=run;dialog.onclick=()=>dialog.close();
 const active=()=>dialog.run===run&&dialog.open&&!document.hidden&&scene.isConnected;
 const g=cv.getContext('2d');
 g.clearRect(0,0,cv.width,cv.height);
 cap.textContent='';dialog.showModal();
 try{
  const [world,person]=await Promise.all([bg(scene),scenery?null:bg(el('subject'))]);
  if(!active())return;
  // Match the center/cover background and the lower square sprite in #scene.
  const scale=Math.max(cv.width/world.width,cv.height/world.height);
  const w=world.width*scale,h=world.height*scale;
  g.drawImage(world,(cv.width-w)/2,(cv.height-h)/2,w,h);
  if(person)g.drawImage(person,0,0,person.width/2,person.height/2,0,cv.height-cv.width,cv.width,cv.width);
  for(let n=3;n>=0;n--){
   if(!active())return;
   cap.textContent=n;await delay(n?1000:220);
  }
  if(!active())return;
  cap.textContent='';await delay(150);
  if(!active())return;
  const png=cv.toDataURL('image/png');
  if(!png.startsWith('data:image/png;'))throw Error('Practice image unavailable');
  cap.textContent='Saving';
  await delay(1000);
  if(!active())return;
  shots.unshift(png);shots.length=Math.min(6,shots.length);
  phoneSounds.shutter();
  dialog.close();openApp('photos');
  el('enlargeShot').focus({preventScroll:true});
 }catch{if(active())toast('Could not save this illustration. Try again.')}
 finally{if(dialog.run===run)dialog.close()}
}
document.addEventListener('visibilitychange',()=>{if(document.hidden)el('capture').close()});
function photos(i=0){
 const page=el('page');
 if(!shots.length){
  page.innerHTML='<div class="pane empty">'+symbol('photos',86)+'<h2>No practice photos</h2>'+
   '<p>Keep six illustrations until you reload.<br>Even the paparazzi are in queue.</p>'+
   '<button class="solid" data-app="camera">Open Camera</button></div>';
  partnerAlbum.install(page);
  return;
 }
 page.innerHTML='<section class="roll" aria-label="Practice photos">'+
  '<header><b>Practice roll</b><span>'+(i+1)+' of '+shots.length+'</span></header>'+
  '<button id="enlargeShot" aria-expanded="false" aria-label="Enlarge photo"><img alt="Practice photo" src="'+shots[i]+'"></button>'+
  '<div class="photoStrip">'+shots.map((src,j)=>'<button data-shot="'+j+'" aria-pressed="'+(j===i)+'" aria-label="Show photo '+(j+1)+'"><img alt="" src="'+src+'"></button>').join('')+'</div>'+
  '<div class="rollActions"><button data-app="camera">Open Camera</button><a download="Practice-photo.png" href="'+shots[i]+'">Save PNG</a></div>'+
  '<small role="status">Latest six only · Clears on reload</small></section>';
 const zoom=el('enlargeShot');
 zoom.onclick=()=>{
  const active=zoom.classList.toggle('expanded');
  zoom.setAttribute('aria-expanded',String(active));
  zoom.setAttribute('aria-label',active?'Close photo':'Enlarge photo');
  zoom.nextElementSibling.inert=zoom.nextElementSibling.nextElementSibling.inert=active;
 };
 page.querySelectorAll('[data-shot]').forEach(b=>b.onclick=()=>{
  photos(+b.dataset.shot);
  page.querySelector('[data-shot][aria-pressed=true]').focus({preventScroll:true});
 });
 partnerAlbum.install(page);
}
const folderApps=['wartalk','music','taxi','doughdash','craft','bank','news'];
function appBack(label){
 el('back').innerHTML=symbol('back')+(label||'');
 el('back').setAttribute('aria-label',label?'Back to '+label:'Back');
}
function openApp(key,spot=null,moveFocus=true){
 endDemo();
 if(mode!=='open')return;
 const page=el('page');
 kudos.hide();
 romance.hide();
 const previous=app,callSpot=objective;
 app=key;objective=spot;
 // A bookmarked demo follows its app back to Apps or Home. Keep other studio tabs intact.
 if((linkedApp(location.hash)===previous||location.hash==='#pickups')&&key!==previous){
  history.replaceState(null,'',key==='map'&&town?'#world':appRoutes[key]||'#home');
 }
 el('glass').dataset.current=key;
 if(isLibrary())showDesktop(false);
 // Keep the actual wallpaper and widgets underneath the frosted Apps folder.
 // The covered Home keys are inert for pointer, touch and keyboard alike.
 el('desktops').hidden=!!key&&key!=='media';
 el('desktops').inert=el('dock').inert=key==='media';
 el('opened').hidden=!key;
 el('pickupTip').hidden=true;
 el('banner').hidden=true;
 el('title').textContent=appLabels[key]||'';
 appBack(folderApps.includes(key)?'Apps':'');
 page.querySelector('.wtFeed,.sfMusic,.cityShop,.streets,.dispatch')?.dispose?.();
 page.replaceChildren();page.scrollTop=0;
 updateHome();
 if(key==='media'){
  page.innerHTML='<nav class="wtFolder" aria-label="Apps">'+folderApps.map(tile).join('')+'</nav>';
 }
 if(key==='wartalk')page.append(warTalkView());
 if(['craft','bank','news'].includes(key))page.append(shopsView(key));
 if(key==='taxi'||key==='doughdash'){
  const returnToCall=previous==='call'?()=>openApp('call',hasSignal()?null:callSpot):null;
  page.append(dispatchView(key,team,returnToCall,previous==='map'?spot:null));
 }
 if(key==='music')page.append(musicView());
 if(key==='match'||key==='contacts')page.append(socialView({app,region,realm,group,capacity:5,conversationId:spot}));
 if(key==='call'){
  const menu=dialView({...field(),spot,signal:hasSignal(),over:ended,town,
   send:(...args)=>{if(menu.isConnected)send(...args)},
   close:home=>{if(menu.isConnected)openApp(home||spot===null?'':'map')}});
  el('title').textContent=menu.field;
  page.append(menu);
 }
 if(key==='map'&&town)page.append(streetView(team,spot));
 else if(key==='map'){
  const atlas=atlasView({...field(),pick:i=>{
   if(!atlas.isConnected)return;
   if(map===0&&hasSignal())send('efc',i);else openApp('call',i);
  }});
  page.append(atlas);
 }
 if(key==='messages')thread();
 if(key==='settings')settings();
 if(key==='stats'||key==='reputation')report();
 if(key==='camera')lensView();
 if(key==='photos')photos();
 if(key==='clock')page.append(timepieceView());
 if(moveFocus&&key){
  const tile=key==='media'&&page.querySelector('[data-app="'+(folderApps.includes(previous)?previous:'wartalk')+'"]');
  const first=page.querySelector('[data-action],.dcOffline .dcTaxi,.atlasViewport,.streetViewport,.cityShop button,.social [data-social=enable],.wtStage,[data-sf=home],.dispatch button,.standing button,.insights button,#openTeam,#reply input');
  (tile||first||el('done')).focus({preventScroll:true});
 }
 if(!key&&moveFocus)(previous==='media'?el('apps').querySelector('[data-app=media]'):el('gesture')).focus({preventScroll:true});
}
function back(event){
 if(app==='music'&&event?.key==='Escape'&&el('page').querySelector('.sfMusic')?.back())return;
 if(app==='wartalk'&&el('page').querySelector('.wtComments:not([hidden])')){el('page').querySelector('[data-wt=close]').click();return}
 if(el('page').querySelector('.dispatch,.cityShop,.streets,.insights')?.goBack?.())return;
 if(folderApps.includes(app)){openApp('media');return}
 if(partnerAlbum.close())return;
 if(app==='photos'&&el('partnerRoll'))return el('partnerRoll').back();
 if(el('cancelPartner')){el('cancelPartner').click();return}
 if(el('enlargeShot')?.classList.contains('expanded')){el('enlargeShot').click();return}
 const dial=el('page').querySelector('.dialApp');
 if(dial)return dial.goBack();
 if(el('page').querySelector('.standing')?.goBack?.())return;
 const step=el('page').querySelector('#returnTeam,.atlasWalk:not([hidden]) .atlasLeave,.atlasList:not([hidden]) ~ .atlasTools .atlasToggle,.social [data-social="back"]');
 if(step)step.click();else openApp('');
}
