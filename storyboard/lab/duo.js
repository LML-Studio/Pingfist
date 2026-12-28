'use strict';
// Browser-only PvP partner finder. Every player, reply and invite is synthetic.
// This app has no game API, real roster, platform friends or network transport.
const [duoApp,duoMounted]=(()=>{
 const key='pingfist.duo.v1';
 const players=[
  ['Vesper','Shadow Priest','I run tunnel escorts. Need someone to peel at midfield.','Warsong Gulch',true],
  ['Glint','Frost Mage','I can slow the push while you take their flag.','Warsong Gulch',false],
  ['Iris','Discipline Priest','I keep the carrier up. You handle the interrupts.','Warsong Gulch',true],
  ['Rune','Arms Warrior','Looking for a healer for a few games after reset.','Arathi Basin',false],
  ['Clove','Holy Priest','Learning the best routes from Farm to Mill.','Arathi Basin',true],
  ['Tide','Restoration Shaman','Let’s guard the tower together.','Darkspear Islands',true],
  ['Shade','Shadow Priest','I call incoming early. Looking for a base defender.','Arathi Basin',false],
  ['Lumen','Holy Priest','Happy to heal a bunker push.','Alterac Valley',true],
  ['Bloom','Restoration Druid','I like running flags. I can also switch to heals.','Warsong Gulch',false],
  ['Halo','Discipline Priest','I watch the road. Please call your target.','Darkspear Islands',true],
  ['North','Subtlety Rogue','I scout the next flag. Can you cover the bridge?','Darkspear Islands',true],
  ['Nyx','Shadow Priest','Testing a new build. Looking for relaxed queues.','Alterac Valley',false],
  ['Storm','Marksmanship Hunter','I defend Mine. Call early if you need me at Smith.','Arathi Basin',false],
  ['Sage','Holy Priest','I queue with new players and explain objectives.','Warsong Gulch',true],
  ['Vale','Discipline Priest','I have time for two matches. Playing for objectives.','Arathi Basin',false],
  ['Moth','Shadow Priest','Need a partner for a stealth patrol at the tower.','Alterac Valley',true],
  ['Lyra','Holy Paladin','Want to team up for a flag run?','Warsong Gulch',true],
  ['Sable','Feral Druid','I’ll be back later for one more game.','Arathi Basin',true]
 ].map(([name,spec,bio,zone,mutual],i)=>({name,spec,bio,zone,mutual,i,level:60,online:name!=='Sable'}));
 const sampleMatches=[16,17];
 // Shuffle a complete portrait set once, with a distinct slot for each priest.
 const freshFaces=()=>{
  const order=Array.from({length:10},(_,i)=>i);
  for(let j=order.length-1;j>0;j--){
   const k=Math.floor(Math.random()*(j+1));
   [order[j],order[k]]=[order[k],order[j]];
  }
  if(order[0]>=8)order.push(order.shift());
  if(order[0]>=8)order.push(order.shift());
  return order;
 };
 const plain=(s,n)=>typeof s==='string'?Array.from(s.replaceAll(String.fromCodePoint(0x2014),' ').replace(/[\u0000-\u001f\u007f\u202a-\u202e\u2066-\u2069]/g,' ').trim()).slice(0,n).join(''):'';
 const usable=s=>/[\p{L}\p{N}\p{S}]/u.test(s);
 const ids=(a,allow)=>Array.isArray(a)?[...new Set(a.filter(i=>Number.isInteger(i)&&players[i]&&allow(i)))]:[];
 function load(){
  let data={};
  try{data=JSON.parse(localStorage.getItem(key))||{}}catch{}
  const faces=ids(data.faces,i=>i<10);
  const matches=ids(data.matches,i=>players[i].mutual);
  for(const i of sampleMatches)if(!matches.includes(i))matches.push(i);
  const friends=ids(data.friends,i=>matches.includes(i));
  const liked=ids(data.liked,i=>!players[i].mutual);
  const passed=ids(data.passed,i=>!matches.includes(i)&&!liked.includes(i));
  const chat={},invites={};
  for(const i of matches){
   const lines=data.chat?.[i];
   chat[i]=Array.isArray(lines)?lines.slice(-24).map(s=>plain(s,96)).filter(usable):[];
   const when=data.invites?.[i];
   if(Number.isSafeInteger(when)&&when<=Date.now()&&when>Date.now()-60000)invites[i]=when;
  }
  return {enabled:data.enabled===true,bio:plain(data.bio,80),faces:faces.length===10?faces:freshFaces(),matches,friends,liked,passed,chat,invites};
 }
 const state=load();
 let volatile=false;
 function save(){
  try{localStorage.setItem(key,JSON.stringify(state));volatile=false}catch{volatile=true}
 }
 const alternates={1:5,3:6,5:9,8:0,10:1,12:2,16:3,17:4};
 const faces=players.map((a,i)=>{
  const rank=players.slice(0,i).filter(b=>b.spec.endsWith('Priest')).length;
  return state.faces[a.spec.endsWith('Priest')?rank:alternates[i]];
 });
 // Two original spirit masks complement the eight Pingfist portraits.
 const owl='<path fill="#debaff" d="M9 11Q33 19 50 30Q68 19 91 11L85 47L89 68L72 83L50 97L27 83L11 68L15 47Z"/><path fill="#2d174a" d="M7 16L50 43L93 16L79 36L82 65L65 75L50 67L35 75L18 65L21 36Z"/><path fill="#8759e4" d="M26 23Q50 8 74 23L50 42Z"/><path fill="#ffeaa1" d="M50 11L59 24L50 36L41 24ZM13 27L44 45L44 51L26 44ZM87 27L56 45L56 51L74 44ZM50 57L58 64L50 82L42 64Z"/><circle cx="33" cy="55" r="11" fill="#ffd857"/><circle cx="67" cy="55" r="11" fill="#ffd857"/><circle cx="33" cy="55" r="6"/><circle cx="67" cy="55" r="6"/><circle cx="35" cy="53" r="2.5" fill="white"/><circle cx="69" cy="53" r="2.5" fill="white"/>';
 const fox='<path fill="#ffd499" d="M9 7L40 26L60 26L91 7L85 41L96 62L72 72L50 94L28 72L4 62L15 41Z"/><path fill="#651c45" d="M18 20L36 32L19 40ZM82 20L64 32L81 40Z"/><path fill="#ed5a49" d="M4 49L32 30L50 23L68 30L96 49L72 56L50 88L28 56Z"/><path fill="#fff8d0" d="M7 59L36 64L50 84L64 64L93 59L72 75L50 94L28 75ZM50 32L56 44L50 60L44 44Z"/><path fill="#45133d" d="M15 46L42 55L35 59L25 55ZM85 46L58 55L65 59L75 55ZM40 78L50 75L60 78L50 87Z"/>';
 const tint=['#4866f4','#fd734c','#00b5aa','#a769f8','#ca4ba0','#228ee3','#ef5361','#3e9c84','#885bc3','#d46a3c'];
 function portrait(i){
  const j=faces[i];
  const art=j<8?'<span class="phPortrait '+(j<4?'roster':'fighters')+'" style="background-position:'+(j%2*100)+'% '+(j%4>=2?100:0)+'%"></span>':
   '<svg viewBox="0 0 100 100">'+(j===8?owl:fox)+'</svg>';
  return '<span aria-hidden="true" class="duFace" data-art="'+j+'" style="--duTint:'+tint[j]+'">'+art+'</span>';
 }
 const waiting=i=>state.invites[i]<=Date.now()&&state.invites[i]>Date.now()-60000;
 function invite(i){
  if(!state.matches.includes(i)||!players[i].online||waiting(i))return;
  state.invites[i]=Date.now();
  save();
 }
 const icon=(d,size=22)=>'<svg width="'+size+'" height="'+size+'" viewBox="0 0 24 24" stroke="currentColor" fill="none" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="'+d+'"/></svg>';
 const love=icon('M12 21L3 12C-2 6 6-1 12 6C18-1 26 6 21 12Z');
 const plus=icon('M12 5v14m-7-7h14',16);
 const logo='<svg aria-hidden="true" viewBox="0 0 36 36" width="34" height="34"><rect width="36" height="36" rx="11" fill="#fa547c"/><path fill="#fff" d="M12 26c-3-4-7-6-7-11 0-6 7-7 10-3l3 4 3-4c3-4 10-3 10 3 0 5-4 7-7 11l-6-6Z"/><path d="M12 18l6 6 6-6" fill="none" stroke="#ffafc4" stroke-linejoin="round" stroke-width="3"/></svg>';
 function app(p){
  const s=p.mem.duo??={tab:'discover',draft:state.bio,writes:{}};
  // A pending invite removes a button and shifts the next handler index.
  // Keep keyboard focus on the same person or tab after the phone redraw.
  function btn(callback,body,label,cls){
   return p.btn(event=>{
    callback();
    if(event?.detail===0)queueMicrotask(()=>{
     if(ph.mem.duo!==s||ph.screen!=='duo'||gallery.open)return;
     const root=hud.querySelector('.duApp');
     if(!root)return;
     const exact=[...root.querySelectorAll('button')].find(el=>el.title===label);
     const next={discover:'.duPass,.duReview,.duEnable,.duAll',profile:'.duBio',mutual:'.duConnect',matches:'.duHistory',chat:'.duLine'};
     const repeat=cls.includes('duPass')?'.duPass':cls.includes('duLike')?'.duLike':'';
     const target=exact||(repeat&&root.querySelector(repeat))||root.querySelector(next[s.tab]);
     if(target){target.focus({preventScroll:true});if(target.closest('.duRoster'))target.scrollIntoView({block:'nearest'})}
    });
   },body,label,cls);
  }
  const tab=s.tab;
  const go=t=>{s.tab=t;s.error='';s.note=''};
  const user=players[s.person];
  const my=(w=66)=>'<span class="duYou">'+p.face(w)+'</span>';
  const action=(fn,text,cls,label=text)=>btn(fn,text,label,'duAction '+cls);
  const primary=(fn,text,cls,label)=>action(fn,text,'duPrimary '+cls,label);
  const showChat=i=>{s.person=i;go('chat')};
  const field=(label,value,max,cls)=>'<input type="text" maxlength="'+max+'" autocomplete="off" aria-label="'+label+'" placeholder="'+label+'" value="'+phEscape(value)+'" class="'+cls+'">';
  const note='<span class="duHint" role="status">'+phEscape(s.error||s.note||'')+'</span>';
  const disable=()=>{state.enabled=false;state.liked=[];save();go('discover')};
  const status=a=>'<span class="duStatus'+(a.online?'':' duAway')+'">'+(a.online?'Online':'Offline')+'</span>';
  function profiles(){
   const start=()=>{state.enabled=true;save();go('discover')};
   return '<div class="duPitch"><div class="duSplash">'+[3,0,2].map(portrait).join('')+'</div><h3>Find your PvP partner</h3>'+
    '<p>Swipe right to team up. When you both say yes, Duo sends one practice invite. You still choose whether to join.</p>'+
    '<div class="duIdentity">'+my(54)+'<span><b>Your profile is hidden</b><small>Level 60 · Holy Priest</small></span></div>'+
    primary(start,'Turn on Duo','duEnable')+action(()=>go('profile'),'Edit my profile','duEdit')+'</div>';
  }
  function profile(){
   const update=()=>{
    const clean=plain(s.draft,80);
    if(clean&&!usable(clean)){s.error='Enter a readable message.';return}
    state.bio=s.draft=clean;s.error='';save();s.note=volatile?'Saved for this session.':'Profile saved on this device.';
   };
   return '<div class="duSettings">'+my(88)+'<h3>My profile</h3><span>Level 60 · Holy Priest</span>'+
    '<label>What do you like to play?'+field('Short PvP message',s.draft,80,'duBio')+'</label>'+note+
    primary(update,'Save profile','duSave')+
    action(state.enabled?disable:()=>{update();if(!s.error){state.enabled=true;save();go('discover')}},
     state.enabled?'Hide profile':'Save and turn on Duo','duVisibility')+
    '<small>Only visible in this local demo. Hiding your profile clears unanswered likes and keeps your matches.</small></div>';
  }
  function deck(){
   if(!state.enabled)return profiles();
   const available=players.filter(a=>!state.matches.includes(a.i)&&!state.liked.includes(a.i)&&!state.passed.includes(a.i)&&(!s.priests||a.spec.endsWith('Priest')));
   const candidate=available[0];
   const choices='<div class="duFilters">'+[false,true].map((only,j)=>action(()=>{s.priests=only;s.note=''},j?'Priests':'All classes',(!s.priests===!only?'duActive ':'')+(j?'duPriests':'duAll'))).join('')+
    '<span>'+available.length+' available</span></div>';
   if(!candidate)return choices+'<div class="duDone">'+love+'<h3>You’re caught up</h3><p>Matches and unanswered likes stay separate. Only new mutual likes send invites.</p>'+
    (state.passed.length?primary(()=>{state.passed=[];s.priests=false;save()},'Review skipped players','duReview'):'')+
    action(()=>go('matches'),'View matches','duHistory')+'</div>';
   const {name,zone,bio,spec,level,i,mutual}=candidate;
   const decide=like=>{
    if(!state.enabled||state.matches.includes(i)||state.passed.includes(i)||state.liked.includes(i))return;
    if(!like){state.passed.push(i);s.note='Passed on '+name}
    else if(!mutual){state.liked.push(i);s.note='Liked '+name+' · Waiting for a match'}
    else{
     state.matches.unshift(i);state.chat[i]=[];invite(i);s.person=i;go('mutual');
    }
    save();
   };
   return choices+'<div class="duCard" style="--duTint:'+tint[faces[i]]+'"><div class="duArt">'+portrait(i)+'</div>'+
    '<div class="duDetails"><div><b>'+name+'</b>'+status(candidate)+'</div><strong>Level '+level+' · '+spec+'</strong><p>'+bio+'</p><small>'+p.ico('flag',15)+zone+'</small></div>'+
    '<span class="duStamp" aria-hidden="true"></span></div>'+
    '<div class="duActions">'+action(()=>decide(false),icon('M6 6l12 12M6 18L18 6')+' Pass','duPass','Pass on '+name)+
    primary(()=>decide(true),love+' Team up','duLike','Like '+name)+'</div>'+
    (s.note?note:'<small class="duHint">Swipe left to pass or right to team up.</small>');
  }
  function mutual(){
   return '<div class="duMutual"><div class="duPair">'+my(124)+portrait(user.i)+love+'</div><h3>You matched!</h3>'+
    '<p>You and '+user.name+' both want to play.</p><div class="duTicket">'+p.ico('ally',25)+'<span><b>'+(waiting(user.i)?'Practice invite pending':'Practice invite expired')+'</b><small>No one joins automatically.</small></span></div>'+
    primary(()=>showChat(user.i),'Message '+user.name,'duConnect')+action(()=>go('discover'),'Keep looking','duContinue')+'</div>';
  }
  function inviteControl(i){
   if(!players[i].online)return '<span class="duUnavailable">Offline</span>';
   if(waiting(i))return '<span class="duUnavailable duPending" data-expire="'+(state.invites[i]+60000)+'">Invited</span>';
   return action(()=>invite(i),'Invite','duInvite','Invite '+players[i].name);
  }
  function matches(){
   const list=state.matches.filter(i=>!s.favorites||state.friends.includes(i));
   const switches=action(()=>s.favorites=false,'Matches','duHistory'+(!s.favorites?' duActive':''))+
    action(()=>s.favorites=true,'Friends','duFriends'+(s.favorites?' duActive':''));
   const rows=list.map(i=>{
    const a=players[i];
    return '<div class="duContact">'+btn(()=>showChat(i),portrait(i)+'<span><b>'+a.name+(state.friends.includes(i)?' ★':'')+'</b><small>'+a.spec+'</small>'+
     (a.online?status(a):'<small>Away</small>')+'</span>','Message '+a.name,'duPerson')+inviteControl(i)+'</div>';
   }).join('');
   return '<div class="duFilters">'+switches+'<span>'+list.length+' saved</span></div>'+
    '<div class="duRoster">'+(rows||'<p>Open a match and choose Add friend to save a partner here.</p>')+'</div>'+
    '<small class="duHint">Sample players · Invites expire in one minute</small>';
  }
  function conversation(){
   const {i,name,spec}=user;
   const friend=state.friends.includes(i);
   const send=()=>{
    const line=plain(s.writes[i],96);
    if(!usable(line)){s.error='Type a message first.';return}
    state.chat[i]=state.chat[i].slice(-23).concat(line);
    s.writes[i]='';s.error='';save();
   };
   const toggle=()=>{if(friend)state.friends=state.friends.filter(j=>j!==i);else state.friends.push(i);save()};
   return '<div class="duChat"><div class="duChatTitle">'+btn(()=>go('matches'),p.ico('back',20),'Back to matches','duBack')+portrait(i)+
    '<div><b>'+name+'</b><small>'+spec+'</small></div>'+status(user)+'</div>'+
    '<div class="duContactButtons">'+action(toggle,friend?'✓ Friends':plus+' Add friend','duFriend'+(friend?' duActive':''),friend?'Remove friend':'Add friend')+inviteControl(i)+'</div>'+
    '<div class="duMessages" tabindex="0" aria-label="Practice conversation"><p>'+user.bio+'</p>'+state.chat[i].map(t=>'<p class="duReply">'+phEscape(t)+'</p>').join('')+'</div>'+
    '<div class="duCompose">'+field('Message '+name,s.writes[i]||'',96,'duLine')+primary(send,'Send','duSend')+'</div>'+
    (s.error?note:'<small class="duHint">Practice only · No message leaves this device</small>')+'</div>';
  }
  const title='<div class="duTitle">'+logo+'<b>Duo</b><small>'+(volatile?'Session only':'Local demo')+'</small>'+
   btn(()=>go('profile'),state.enabled?'Visible':'Hidden','Profile visibility','duVisible'+(state.enabled?' duLive':''))+'</div>';
  const nav='<div class="duNav">'+['Discover','Matches','Profile'].map((t,j)=>{
   const choices=['discover','matches','profile'],active=(['chat','mutual'].includes(tab)?'matches':tab)===choices[j];
   return action(()=>{if(j===1)s.favorites=false;go(choices[j])},t,'du'+t+(active?' duActive':''));
  }).join('')+'</div>';
  return '<div class="duApp">'+title+nav+'<div class="duBody">'+({discover:deck,matches,chat:conversation,mutual,profile}[tab])()+'</div></div>';
 }

 let expiry;
 function mounted(){
  clearTimeout(expiry);
  const root=hud.querySelector('.duApp');
  if(!root)return;
  const s=ph.mem.duo;
  const bio=root.querySelector('.duBio'),line=root.querySelector('.duLine');
  if(bio)bio.oninput=()=>s.draft=bio.value;
  if(line){
   line.oninput=()=>s.writes[s.person]=line.value;
   line.onkeydown=e=>{
    if(e.key==='Enter'&&!e.repeat&&!e.isComposing){
     e.preventDefault();e.stopPropagation();
     root.querySelector('.duSend').click();
     queueMicrotask(()=>hud.querySelector('.duLine')?.focus({preventScroll:true}));
    }
   };
   const log=root.querySelector('.duMessages');
   log.scrollTop=log.scrollHeight;
  }
  const expires=[...root.querySelectorAll('[data-expire]')].map(el=>Number(el.dataset.expire));
  if(s.tab==='mutual'&&waiting(s.person))expires.push(state.invites[s.person]+60000);
  function updateInvites(){
   if(!root.isConnected||ph.screen!=='duo')return;
   if(gallery.open){gallery.addEventListener('close',updateInvites,{once:true});return}
   const focus=root.contains(document.activeElement)?document.activeElement:null;
   const scroll=root.querySelector('.duRoster')?.scrollTop;
   const pos=focus===line&&line?[line.selectionStart,line.selectionEnd]:null;
   refresh();
   if(pos){
    const field=hud.querySelector('.duLine');field.focus({preventScroll:true});field.setSelectionRange(...pos);
   }else if(focus?.title)[...hud.querySelectorAll('.duApp button')].find(btn=>btn.title===focus.title)?.focus({preventScroll:true});
   if(scroll)hud.querySelector('.duRoster').scrollTop=scroll;
  }
  if(expires.length)expiry=setTimeout(updateInvites,Math.max(10,Math.min(...expires)-Date.now()+5));
  const card=root.querySelector('.duCard');
  if(!card)return;
  const stamp=card.querySelector('.duStamp');
  const travel=e=>[(e.clientX-origin.x)/scale,(e.clientY-origin.y)/scale];
  const horizontal=(x,y)=>Math.abs(x)>Math.max(57,Math.abs(y)*1.4);
  let origin;
  function clear(){
   card.style.transform='';stamp.hidden=true;card.classList.remove('duDrag');origin=null;
  }
  card.onpointerdown=e=>{
   if(e.button!==0||!e.isPrimary||origin)return;
   origin={id:e.pointerId,x:e.clientX,y:e.clientY};
   card.setPointerCapture(e.pointerId);
   card.classList.add('duDrag');
  };
  card.onpointercancel=card.onlostpointercapture=clear;
  card.onpointermove=e=>{
   if(origin?.id!==e.pointerId)return;
   const [x,y]=travel(e),dx=Math.max(-95,Math.min(95,x));
   card.style.transform='translateX('+dx+'px) rotate('+dx/14+'deg)';
   stamp.hidden=!horizontal(x,y);
   stamp.textContent=x>0?'Team up':'Pass';
   stamp.style.color=x>0?'#8affde':'#ff9caf';
  };
  card.onpointerup=e=>{
   if(origin?.id!==e.pointerId)return;
   const [x,y]=travel(e);clear();
   if(horizontal(x,y)&&root.isConnected)root.querySelector(x>0?'.duLike':'.duPass').click();
  };
 }
 // A narrow read-only view for the Meet Again launcher. Opening a thread never invites anyone.
 app.contacts=favorites=>state.matches.filter(i=>!favorites||state.friends.includes(i)).map(i=>({i,name:players[i].name,online:players[i].online,icon:portrait(i)}));
 app.open=(p,i)=>{
  if(!state.matches.includes(i))return;
  const s=p.mem.duo??={draft:state.bio,writes:{}};
  s.tab='chat';s.person=i;s.note='';s.error='';phNavigate('duo');
 };
 return [app,mounted];
})();
