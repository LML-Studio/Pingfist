'use strict';
// Self-contained storyboard samples. No real contacts, online presence or invitations.
const socialView = (() => {
 const saveKey='pingfist.phone.social.v1';
 const realms=['PvE','PvP','RP-PvP'];
 const goals=['Any battleground','Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'];
 const sharing='In game, your guild and group get your name, class, level, race, appearance, goal, group status and bio in logged messages every 40s. Art stays local.';
 const holdMs=35000;
 const safe=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 const clean=(s,n=84)=>typeof s==='string'?Array.from(s.replaceAll(String.fromCodePoint(0x2014),' ').replace(/[\u0000-\u001f\u007f\u202a-\u202e\u2066-\u2069]/g,' ').trim()).slice(0,n).join(''):'';
 const readable=s=>/[\p{L}\p{N}\p{S}]/u.test(s);
 const icon=(d,w=21)=>'<svg aria-hidden="true" width="'+w+'" height="'+w+'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.25" stroke-linecap="round" stroke-linejoin="round"><path d="'+d+'"/></svg>';
 const heart=icon('M12 21L3 12C-2 6 6-1 12 6C18-1 26 6 21 12Z',24);
 const cross=icon('M5 5l14 14M5 19L19 5');
 const back=icon('M15 5l-7 7 7 7');
 const people=icon('M16 20v-2C16 13 2 13 2 18v2M9 4a4 4 0 1 0 0 8a4 4 0 0 0 0-8M16 5q6 3 0 6m2 4q4 0 4 5',19);
 const flag=icon('M5 21V3m0 1q3-3 7 0t7 0v9q-3 3-7 0t-7 0',16);
 const arrow=icon('M12 20V4m-7 7 7-7 7 7');
 const star=icon('m12 3 2.8 5.8 6.3 1-4.5 4.4 1.1 6.3-5.7-3-5.7 3 1.1-6.3-4.5-4.4 6.3-1Z',17);
 const search=icon('M17 17l4 4M3 11a8 8 0 1 0 16 0a8 8 0 0 0-16 0',19);

 // Choose once for the page visit. Sprite coordinates never contain personal data.
 const samples=new Map();
 function reel(p){
  if(!samples.has(p.id)){
   const sheet=[5,3,1,14,6,13,10,2,4,7,0,11,15,9,8,12,3,5][Number(p.id.slice(1))]??0;
   const role=['Druid','Hunter','Mage','Paladin','Priest','Rogue','Shaman','Warlock','Warrior'].findIndex(k=>p.spec.endsWith(k));
   const pick=max=>Math.floor(Math.random()*max),a=pick(20),b=pick(19);
   samples.set(p.id,{items:[[sheet,a],[sheet,b>=a?b+1:b],[16+Math.max(0,role),pick(20)]],index:0});
  }
  return samples.get(p.id);
 }
 function tile([sheet,k]){
  return '<img alt="" draggable="false" style="transform:translate(-'+(k%4*25+12.5)+'%,-'+(Math.floor(k/4)*20+10)+'%)" src="'+matchArt[sheet]+'">';
 }
 function photos(p){
  const stream=reel(p),label='Photo · '+(stream.index+1)+' of 3';
  return '<div class="soPlate" data-art="'+stream.items[stream.index].join('-')+'" data-n="'+stream.index+'">'+tile(stream.items[stream.index])+
   '<div class="soDashes" aria-hidden="true">'+[0,1,2].map(i=>'<i class="'+(i===stream.index?'lit':'')+'"></i>').join('')+'</div>'+
   '<span aria-live="polite">'+label+'</span><button type="button" data-snap="-1" aria-label="Previous illustration"></button><button type="button" data-snap="1" aria-label="Next illustration"></button></div>';
 }
 // Static in-world ads. No third-party scripts, tracking, prompts or links.
 const sponsorIcons=[
  'M9 4h6M10 4v6l-6 9q-1 2 3 2h10q4 0 3-2l-6-9V4M8 15q2-2 4 0t4 0',
  'M20 12a8 9 0 1 1-16 0a8 9 0 1 1 16 0M16 11c-1-5-9-3-7 3q2 4 5 0',
  'M3 6l9-3 9 3q1 11-9 15Q2 17 3 6ZM8 12l3 3 5-6',
  'M5 8v12h11V8M16 10q9-1 4 6l-4 1M5 8c-3 0-3-6 2-4 1-3 6-3 7 0 5-2 5 4 2 4H5M10 11v6'
 ];
 const sponsors=[
  [0,'Potion of Commitment','Lasts until the first wipe.'],
  [1,'Blink & Sons Moving Co.','We lose sight of your boxes.'],
  [2,'Portal Insurance',"Wrong city? That's on us."],
  [3,'The Tipsy Healer','Two drinks. One tank. No threat.'],
  [0,'Minor Healing Potion','For major red flags.'],
  [1,'Hearth & Home','Skip the graveyard commute.'],
  [2,'Spirit Healer Express','Come as you were.'],
  [3,'Intellect on Tap','Great ideas sold separately.']
 ];
 function voucher(index=0){
  const [id,title,line]=sponsors[index%sponsors.length];
  return '<aside class="soVoucher" aria-label="Tel’Abim classifieds">'+icon(sponsorIcons[id],25)+
   '<div><strong>'+safe(title)+'</strong><span>'+safe(line)+'</span></div><b>AD</b></aside>';
 }
 const crest='<div class="soCrest" aria-hidden="true">'+heart+icon('M4 20L20 4M15 4H20V9M4 15V20H9',25)+'</div>';
 const tabIcon={
  discover:icon('M21 12a9 9 0 1 1-18 0a9 9 0 1 1 18 0M8 16l2-6 6-2-2 6Z',17),
  matches:icon('M7 18C-1 13 4 3 12 3C24 3 24 19 12 19L5 22ZM9 11L12 14L15 11',17),
  profile:icon('M4 21q1-8 8-8t8 8M8 7a4 4 0 1 1 8 0 4 4 0 1 1-8 0',17)
 };
 const profileData=[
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

 ];
 // Fictional rosters each include offline and incompatible players.
 const lists={
  bnet:[['Kite','Frost Mage'],['Ash','Fire Mage','region'],['Nori','Holy Priest','realm'],['Haze','Fury Warrior','away']],
  wow:[['Echo','Subtlety Rogue'],['Floe','Frost Mage','away'],['Luna','Holy Paladin','realm'],['Reef','Balance Druid']],
  guild:[['Atlas','Arms Warrior'],['Swift','Feral Druid','grouped'],['Haru','Discipline Priest'],['Fern','Shadow Priest','away']]
 };
 const labels={bnet:'Battle.net',wow:'WoW',guild:'Guild',match:'Match'};
 const roster=profileData.map(([name,spec,bio,zone,reciprocal],i)=>({
  id:'p'+i,name,spec,zone,bio,reciprocal,level:60,online:i!==17,source:'match'
 }));
 // Negative fixtures exercise discovery filtering even in an otherwise local deck.
 const excluded=[
  {...roster[0],name:'Ember',id:'x1',reason:'region'},
  {...roster[1],name:'Tern',id:'x2',reason:'realm'},
  {...roster[2],name:'Brook',id:'x3',online:false}
 ];
 for(const [source,members] of Object.entries(lists)){
  members.forEach(([name,spec,reason],i)=>roster.push({
   id:source+i,source,name,spec,reason,online:reason!=='away',level:60,bio:['Ready to queue for PvP?','Catch you on the next run.','How about a round of Warsong?','I can switch roles.'][i]
  }));
 }
 const byId=new Map(roster.map(a=>[a.id,a]));
 const freshOrder=()=>{
  const order=Array.from({length:10},(_,i)=>i);
  for(let i=9;i>0;i--){
   const j=Math.floor(Math.random()*(i+1));[order[i],order[j]]=[order[j],order[i]];
  }
  while(order[0]>7)order.push(order.shift());
  return order;
 };
 const read=()=>{
  try {return JSON.parse(localStorage.getItem(saveKey))||{}} catch {return {}}
 };
 const stored=read();
 const savedFaces=stored.faces;
 const faces=Array.isArray(savedFaces)&&savedFaces.length===10&&new Set(savedFaces).size===10&&savedFaces.every(i=>Number.isInteger(i)&&i>=0&&i<10)?savedFaces:freshOrder();
 // A run of ten Priests uses every portrait once, including the two animal masks.
 const otherSlots=[5,6,9,0,1,2,3,4,8,9,7,6,0,4,1,5,7,3,2,8];
 let priests=0,others=0;
 for(const a of roster)a.art=faces[a.source==='match'&&a.spec.endsWith('Priest')?priests++:otherSlots[others++]];
 // Two original spirit masks complement the eight portraits from the archived panel.
 const owl='<path fill="#debaff" d="M9 11Q33 19 50 30Q68 19 91 11L85 47L89 68L72 83L50 97L27 83L11 68L15 47Z"/><path fill="#2d174a" d="M7 16L50 43L93 16L79 36L82 65L65 75L50 67L35 75L18 65L21 36Z"/><path fill="#8759e4" d="M26 23Q50 8 74 23L50 42Z"/><path fill="#ffeaa1" d="M50 11L59 24L50 36L41 24ZM13 27L44 45L44 51L26 44ZM87 27L56 45L56 51L74 44ZM50 57L58 64L50 82L42 64Z"/><circle cx="33" cy="55" r="11" fill="#ffd857"/><circle cx="67" cy="55" r="11" fill="#ffd857"/><circle cx="33" cy="55" r="6"/><circle cx="67" cy="55" r="6"/><circle cx="35" cy="53" r="2.5" fill="white"/><circle cx="69" cy="53" r="2.5" fill="white"/>';
 const fox='<path fill="#ffd499" d="M9 7L40 26L60 26L91 7L85 41L96 62L72 72L50 94L28 72L4 62L15 41Z"/><path fill="#651c45" d="M18 20L36 32L19 40ZM82 20L64 32L81 40Z"/><path fill="#ed5a49" d="M4 49L32 30L50 23L68 30L96 49L72 56L50 88L28 56Z"/><path fill="#fff8d0" d="M7 59L36 64L50 84L64 64L93 59L72 75L50 94L28 75ZM50 32L56 44L50 60L44 44Z"/><path fill="#45133d" d="M15 46L42 55L35 59L25 55ZM85 46L58 55L65 59L75 55ZM40 78L50 75L60 78L50 87Z"/>';
 const tint=['#4866f4','#fd734c','#00b5aa','#a769f8','#ca4ba0','#228ee3','#ef5361','#3e9c84','#885bc3','#d46a3c'];

 function face(j,cls=''){
  const art=j<8?'<span class="soPortrait" style="background-position:'+(j%2*100)+'% '+(j%4>=2?100:0)+'%"></span>':'<svg viewBox="0 0 100 100">'+(j===8?owl:fox)+'</svg>';
  return '<span aria-hidden="true" class="soFace '+cls+'" data-art="'+j+'" style="--tint:'+tint[j]+'">'+art+'</span>';
 }
 const owner={id:'p18',spec:'Holy Priest',source:'match'};
 const portrait=p=>p.source==='match'?'<span class="soFace soLocal" aria-hidden="true">'+tile(reel(p).items[0])+'</span>':face(p.art);
 const own=()=>portrait(owner);
 const seen=(values,allow)=>Array.isArray(values)?[...new Set(values.filter(id=>byId.has(id)&&allow(byId.get(id))))]:[];
 const direct=id=>byId.get(id)?.source!=='match';
 function restore(o={},session){
  o=o||{};
  // Mutual cards and Match chats live only in this visit. Older demos
  // persisted every match. Import only names the player explicitly friended.
  const matches=o.visible===true?(session?.matches||['p16','p17']):[];
  const saved=seen(o.saved??o.friends,p=>p.reciprocal);
  const eligible=p=>p.source!=='match'||matches.includes(p.id);
  const friends=seen(o.friends,p=>direct(p.id));
  for(const id of matches)if(session?.friends.includes(id))friends.push(id);
  const likes=o.visible===true?seen(o.likes,p=>p.source==='match'&&!p.reciprocal):[];
  const passes=seen(o.passes,p=>p.source==='match'&&!matches.includes(p.id)&&!likes.includes(p.id));
  const letters={},pending={};
  for(const player of roster.filter(eligible)){
   const list=(direct(player.id)?o:session)?.letters?.[player.id],until=o.pending?.[player.id];
   if(Array.isArray(list))letters[player.id]=list.slice(-20).map(t=>clean(t,128)).filter(readable);
   if(!player.reason&&player.online&&Number.isSafeInteger(until)&&until>Date.now()&&until<=Date.now()+holdMs)pending[player.id]=until;
  }
  return {visible:o.visible===true,bio:clean(o.bio),goal:goals.includes(o.goal)?o.goal:goals[0],likes,passes,matches,saved,friends,pending,letters};
 }
 // Each region and realm type has an independent sample roster and match history.
 const db={faces,realms:{}};
 for(const area of ['NA','EU'])for(const r of realms){
  const id=area+'.'+r;
  db.realms[id]=restore(stored.realms?.[id]);
 }
 let localOnly=false,lastView,expiry,snapshot=JSON.stringify(stored);
 function reconcile(){
  const current=read();
  const next=JSON.stringify(current);
  if(next===snapshot)return false;
  // Another window can withdraw consent. Never overwrite that with an old tab's roster.
  snapshot=next;lastView=null;clearTimeout(expiry);
  for(const id of Object.keys(db.realms))db.realms[id]=restore(current.realms?.[id],db.realms[id]);
  window.dispatchEvent(new Event('rosterchange'));
  return true;
 }
 window.addEventListener('storage',e=>{if(e.key===saveKey||e.key===null)reconcile()});
 function save(){
  if(reconcile())return;
  try{
   const next=JSON.stringify(db,(key,value)=>{
    if(key==='matches')return undefined;
    if(key==='friends')return value.filter(direct);
    if(key==='letters')return Object.fromEntries(Object.entries(value).filter(([id])=>direct(id)));
    return value;
   });
   localStorage.setItem(saveKey,next);
   snapshot=next;localOnly=false;
  }catch{localOnly=true}
 }
 function socialView({app,region='NA',realm='PvP',group=1,capacity=5,conversationId}={}){
  const contacts=app==='contacts',district=region+'.'+realm;
  const data=db.realms[district],root=document.createElement('section');
  if(!data){root.textContent='Choose a region and realm type.';return root}
  root.className='social '+(contacts?'soContacts':'soMatch');
  root.setAttribute('aria-label',contacts?'Contacts':'Match');
  const key=district+'.'+app;
  const ui=lastView?.key===key?lastView:{key,tab:contacts?'bnet':'discover',memo:data.bio,goal:data.goal,drafts:{},query:'',info:''};
  lastView=ui;
  const controls=new Map();
  const home=()=>contacts?'bnet':'discover';
  const clearExpired=()=>{
   for(const [id,time] of Object.entries(data.pending))if(time<=Date.now())delete data.pending[id];
  };
  const count=()=>Object.keys(data.pending).length;
  const free=()=>Math.max(0,capacity-group-count());
  const regionOf=p=>p.reason==='region'?(region==='NA'?'EU':'NA'):region;
  const realmOf=p=>p.reason==='realm'?realms[(realms.indexOf(realm)+1)%realms.length]:realm;
  const compatible=p=>regionOf(p)===region&&realmOf(p)===realm;
  const badge=p=>regionOf(p)+' · '+realmOf(p);
  const recent=p=>p.source!=='match'||data.matches.includes(p.id);
  function reason(p){
   if(!recent(p))return 'Re-match';
   if(!p.online)return 'Offline';
   if(regionOf(p)!==region)return 'Other region';
   if(realmOf(p)!==realm)return 'Other realm type';
   if(p.reason==='grouped')return 'In a group';
   if(group>=capacity)return 'Group full';
   if(data.pending[p.id])return 'Held';
   if(!free())return 'Seats held';
   return '';
  }
  function invite(p){
   clearExpired();
   if(reason(p))return false;
   data.pending[p.id]=Date.now()+holdMs;
   return true;
  }
  const available=p=>compatible(p)&&p.online&&p.source==='match'&&!recent(p)&&!data.likes.includes(p.id)&&!data.passes.includes(p.id);
  const visible=p=>available(p)&&(!ui.priest||p.spec.endsWith('Priest'));
  const status=p=>'<span class="soOnline'+(p.online?'':' soAway')+'">'+(p.online?'Online':'Offline')+'</span>';
  const btn=(k,html,cb,cls='',title='',id='')=>{
   const uid=k+'-'+id;
   controls.set(uid,cb);
   return '<button type="button" class="'+cls+'" data-social="'+k+'"'+(id?' data-player="'+id+'"':'')+(title?' aria-label="'+safe(title)+'" title="'+safe(title)+'"':'')+'>'+html+'</button>';
  };
  const go=tab=>{ui.album=null;ui.tab=tab;ui.info='';ui.query='';ui.friends=false};
  const viewPlayer=p=>{ui.person=p.id;ui.returnTo=ui.tab==='mutual'?'matches':ui.tab;ui.tab='chat';ui.info=''};
  const requested=byId.get(conversationId);
  if(contacts&&requested&&recent(requested)&&data.letters[requested.id]?.length){
   ui.tab=requested.source;
   viewPlayer(requested);
  }
  const press=(txt,active)=>'<span class="soSeg'+(active?' selected':'')+'">'+txt+'</span>';
  const tabName={discover:'Discover',matches:'Matches',profile:'My profile'};
  function tabs(){
   const current=['chat','mutual'].includes(ui.tab)?(contacts?ui.returnTo:'matches'):ui.tab;
   return '<div class="soTabs">'+Object.entries(contacts?labels:tabName).map(([k,t])=>btn(k,press((contacts?'':tabIcon[k])+t,current===k),()=>go(k),'',t)).join('')+'</div>';
  }
  const info=text=>'<p role="status" class="soInfo">'+safe(text)+'</p>';
  const head=()=>'<div class="soSub"><strong>'+region+' · '+realm+'</strong>'+
   (!contacts&&data.visible?btn('manage','Sharing · Manage',()=>go('profile'),'soManage'):'')+
   '<span>'+people+' Group '+group+'/'+capacity+(group>=capacity?' · Full':count()?' · '+count()+' held':'')+'</span></div>';
  const editField=(name,label,value,n)=>'<input type="text" name="'+name+'" aria-label="'+label+'" placeholder="'+label+'" maxlength="'+n+'" value="'+safe(value)+'" autocomplete="off">';
  function album(p,interactive){
   const album=reel(p);
   return '<div class="soTriplet">'+album.items.map((item,i)=>interactive?
    btn('photo'+i,tile(item),()=>{album.index=i;ui.album=null},'soFace'+(album.index===i?' active':''),'Open photo '+(i+1)):
    '<div class="soFace">'+tile(item)+'</div>').join('')+'</div>';
  }
  function enable(){
   samples.delete(owner.id);
   data.visible=true;
   data.matches=['p16','p17'];
  }
  function intro(){
   return '<div class="soWelcome">'+album(owner,false)+
    crest+'<h2>Find your PvP match</h2><p>Like each other to chat. You choose who to invite.</p>'+
    '<div class="soIdentity">'+own()+'<div><strong>Hidden until you turn on Match</strong><small>'+sharing+'</small></div></div>'+
    btn('enable',heart+'Turn on Match',()=>{enable();save()},'soMain')+
    btn('edit',tabIcon.profile+'Edit my profile',()=>go('profile'),'soLink')+'</div>'+voucher();
  }
  function profile(){
   function update(toggle){
    // Hiding must work even when an unfinished profile fails validation.
    if(toggle&&data.visible){
     for(const id of data.matches){delete data.letters[id];delete data.pending[id]}
     data.visible=false;data.likes=[];data.passes=[];data.matches=[];data.friends=data.friends.filter(direct);
     ui.memo=data.bio;ui.goal=data.goal;ui.drafts={};ui.card=ui.person=null;
     save();go(home());return;
    }
    const bio=clean(ui.memo);
    if(new TextEncoder().encode(bio).length>137){ui.info='Use plain text up to 137 bytes.';return}
    if(bio&&!readable(bio)){ui.info='Enter a readable message.';return}
    if(toggle)enable();
    data.bio=ui.memo=bio;data.goal=ui.goal;save();
    if(toggle)go(home());else ui.info=localOnly?'Saved for this session.':'Profile saved on this device.';
   }
   return '<div class="soProfile">'+album(owner,false)+'<h2>Holy Priest</h2><p>Level 60 · '+region+' · '+realm+'</p>'+
    '<label>What would you like to play?'+editField('bio','Short PvP message',ui.memo,84)+'</label>'+info(ui.info||(data.visible?'Bonus points for snacks.':'Sample art. A new set appears at opt-in.'))+
    btn('goal',flag+ui.goal,()=>{ui.goal=goals[(goals.indexOf(ui.goal)+1)%goals.length];ui.info=''},'soGoal','Change goal · '+ui.goal)+
    '<small class="soSharing">'+sharing+'</small>'+
    btn('save','Save profile',()=>update(false),'soMain')+
    btn('visibility',data.visible?'Hide my profile':'Save and turn on Match',()=>update(true),'soSoft')+
    '<small>Hiding clears matches, chats, drafts and likes. Saved names stay in Contacts.</small></div>';
  }

  function discover(){
   if(!data.visible)return intro();
   const deck=[...excluded,...roster].filter(visible),p=deck.find(entry=>entry.id===ui.card)||deck[0];
   ui.card=p?.id;
   const filtered=ui.priest&&!p&&roster.some(available);
   const filter='<div class="soFilters">'+[false,true].map(f=>btn(f?'priests':'all',f?'Priests':'All classes',()=>{ui.priest=f;ui.info=''},!!ui.priest===f?'chosen':'')).join('')+
    '<small>'+deck.length+' available</small></div>';
   if(!p)return filter+'<div class="soEnd">'+crest+(filtered?
    '<h2>No priests here</h2><p>The Light is out to lunch. Tap All classes to meet the other players who are ready to queue.</p>':
    '<h2>All caught up</h2><p>Even the queue is in a queue. In game, their add-on receives your Like. Mutual interest opens chat.</p>')+
    (data.passes.length?btn('review','Review skipped players',()=>{data.passes=[];ui.priest=false;ui.info='';save()},'soMain'):'')+
    btn('history','View matches',()=>go('matches'),'soLink')+'</div>'+voucher(ui.sponsor||1);
   if(ui.album===p.id)return filter+'<div class="soWelcome soAlbum">'+album(p,true)+
    '<h2>'+safe(p.name)+'</h2><p>Level '+p.level+' · '+safe(p.spec)+'</p><p>'+safe(p.bio||'No bio yet.')+'</p><small>'+safe(p.zone)+' · '+(group>=capacity?'Group full':!free()?'Seats held':'Room to invite')+'</small>'+
    btn('back',back+'Back to profile',()=>{ui.album=null},'soSoft')+'</div>'+voucher(ui.sponsor||1);
   ui.album=null;
   const decide=like=>{
    if(!data.visible||!visible(p))return;
    ui.sponsor=(ui.sponsor||1)+1;
    if(!like){data.passes.push(p.id);ui.info='Passed on '+p.name}
    else if(!p.reciprocal){data.likes.push(p.id);ui.info='Liked '+p.name+' · Waiting for a match'}
    else{
     data.matches.unshift(p.id);ui.person=p.id;ui.returnTo='matches';go('mutual');
    }
    save();
   };
   return filter+'<div class="swipeCard" data-player="'+p.id+'" style="--tint:'+tint[p.art]+'">'+photos(p)+
    '<div class="soDetails" role="button" tabindex="0" aria-label="Open profile album"><div><strong>'+p.name+'</strong>'+status(p)+'</div>'+
    '<b>Level '+p.level+' · '+p.spec+'</b><small>'+flag+p.zone+icon('M4 12h16M14 6l6 6-6 6',16)+'</small><p>'+safe(p.bio||'No bio yet.')+'</p></div><span class="soStamp" hidden></span></div>'+
    '<div class="soSwipe">'+btn('pass',cross+'Pass',()=>decide(false),'soSoft','Pass on '+p.name)+
    btn('like',heart+'Like',()=>decide(true),'soMain','Like '+p.name)+'</div>'+
    info(ui.info||'Swipe art for photos. Bio left to pass, right to like.')+voucher(ui.sponsor||1);
  }

  function inviteButton(p){
   const held=data.pending[p.id];
   if(held)return btn('release','Release hold',()=>{
    if(data.pending[p.id]!==held)return;
    delete data.pending[p.id];ui.info='Seat released locally. The invite is unchanged.';save();
   },'soRelease','Release hold for '+p.name,p.id);
   const why=reason(p);
   if(why)return '<span class="soReason" data-reason="'+why+'" data-player="'+p.id+'">'+why+'</span>';
   return btn('invite','Invite',()=>{
    if(invite(p)){ui.info='Seat held locally for '+p.name+' · 35s. Demo only.';save()}
   },'soInvite','Invite '+p.name,p.id);
  }
  function list(){
   const mixed=!contacts||ui.tab==='match';
   const all=mixed?[...new Set([...data.matches,...data.saved])].map(id=>byId.get(id)):roster.filter(p=>p.source===ui.tab);
   const query=ui.query.trim().toLowerCase();
   const chosen=all.filter(p=>(!ui.friends||data.friends.includes(p.id))&&[p.name,p.spec,badge(p)].join(' ').toLowerCase().includes(query));
   const rows=chosen.map(p=>{
    const friend=data.friends.includes(p.id);
    const known=data.saved.includes(p.id);
    const summary='<span class="soPerson">'+portrait(p)+'<span class="soNames"><strong>'+p.name+(friend?' '+star:'')+'</strong><small>'+p.spec+'</small>'+
     '<small>'+badge(p)+' · '+(!recent(p)?'Saved name':(p.online?'Online':'Offline')+(known?' · Saved':''))+'</small></span></span>';
    if(!recent(p))return '<div class="soRow">'+summary+inviteButton(p)+'</div>';
    return '<div class="soRow">'+btn('message',summary,()=>viewPlayer(p),'soOpen','Message '+p.name,p.id)+inviteButton(p)+'</div>';
   }).join('');
   const filter=mixed?'Starred':'Friends';
   const empty=query?'No players found.':ui.friends?(mixed?'Open a match and tap Star.':'Open a player and tap Add friend.'):'Mutual matches and saved names appear here.';
   return '<div class="soList"><div class="soTools"><label>'+search+editField('query','Find a player',ui.query,40)+'</label>'+
    btn('friends',star+(ui.friends?'All':filter),()=>{ui.friends=!ui.friends;ui.info=''},'soFilter'+(ui.friends?' chosen':''),ui.friends?'Show everyone':'Show '+filter)+'</div>'+
    '<div class="soRows">'+(rows||'<p class="soEmpty">'+empty+'</p>')+'</div>'+
    info(ui.info||(count()?'35s demo holds. Release only frees the local seat.':mixed?'Saved names need a new match to chat.':'Invitations stay on this device.'))+'</div>';
  }

  const presets=['Hey, up for a group?','Want to duo?','Join our five-player group?','One more game?'];
  function conversation(){
   const p=byId.get(ui.person),mutual=ui.tab==='mutual',match=p.source==='match';
   const friend=data.friends.includes(p.id);
   const saved=data.saved.includes(p.id);
   const remember=()=>{
    if(!match||!recent(p)||!p.online||data.saved.includes(p.id))return;
    data.saved.unshift(p.id);save();
    ui.info=localOnly?'Name kept for this visit.':'Name saved in this browser. Re-match to chat next visit.';
   };
   const toggle=()=>{
    if(friend)data.friends=data.friends.filter(id=>id!==p.id);
    else data.friends.unshift(p.id);
    ui.info=match?(friend?'Star removed.':'Starred for this visit.'):(friend?'Removed from friends.':'Saved to friends.');save();
   };
   function send(text){
    if(match&&(!recent(p)||!p.online)){ui.info='This match is offline. Try again later.';return}
    const line=clean(text,128);
    if(!readable(line)){ui.info='Type a message first.';return}
    const messages=(data.letters[p.id]||[]).slice(-19).concat(line);
    delete data.letters[p.id];
    data.letters[p.id]=messages;
    if(text===ui.drafts[p.id])ui.drafts[p.id]='';
    ui.tab='chat';ui.info=match?'Demo chat lasts for this visit.':'Message saved on this device.';save();
   }
   const messages=data.letters[p.id]||[];
   const availability=data.pending[p.id]?'35s demo hold. Release only frees the local seat.':'';
   const starAction=match?(friend?'Unstar':'Star'):(friend?'Friends':'Add friend');
   const memory=!match?'':saved?'<small>Name saved</small>':p.online?btn('remember','Save name',remember,'soSave'):'';
   const bar='<div class="soPartner">'+(mutual?'':btn('back',back,()=>{ui.tab=ui.returnTo;ui.info=''},'soBack','Back to contacts'))+
    portrait(p)+'<div><strong>'+p.name+'</strong><small>'+p.spec+' · '+p.level+'</small></div>'+status(p)+'</div>'+
    '<div class="soMini">'+btn('friend',star+starAction,toggle,'soSave'+(friend?' chosen':''),!match&&friend?'Remove friend':starAction)+
    inviteButton(p)+memory+'</div>';
   const bio='<p class="soBio"><strong>Bio · </strong>'+safe(p.bio)+'</p>';
   const messageHistory='<div class="soHistory" role="log">'+messages.map(m=>'<p class="soSent">'+safe(m)+'</p>').join('')+'</div>';
   const reply=match?'<div class="soPresets">'+presets.map((line,i)=>btn('preset'+(i+1),line,()=>send(line),'soPhrase')).join('')+'</div>':'';
   return '<div class="soTalk">'+(mutual?'<div class="soSuccess">'+heart+'<h2>You matched!</h2></div>':'')+
    bar+bio+(mutual?'':messageHistory)+
    reply+'<div class="soCompose">'+editField('message','Message '+p.name,'',128)+btn('send',arrow,()=>send(ui.drafts[p.id]),'soSend','Send message')+'</div>'+
    info(ui.info||availability||(match&&!saved?'Save name keeps the name, region and realm only.':'This chat stays on your device.'))+
    (mutual?btn('next','Keep matching',()=>go('discover'),'soLink'):'')+'</div>'+(mutual?voucher(ui.sponsor||1):'');
  }

  function render(){
   clearTimeout(expiry);
   clearExpired();
   const prior=root.querySelector('.soRows');
   const y=prior?.scrollTop;
   controls.clear();
   const body=ui.tab==='discover'?discover():ui.tab==='profile'?profile():['chat','mutual'].includes(ui.tab)?conversation():list();
   root.innerHTML=tabs()+head()+'<div class="soBody">'+body+'</div>';
   const message=root.querySelector('[name="message"]');
   if(message)message.value=ui.drafts[ui.person]||'';
   const history=root.querySelector('.soHistory');
   if(history)history.scrollTop=history.scrollHeight;
   if(prior&&y&&root.querySelector('.soRows'))root.querySelector('.soRows').scrollTop=y;
   for(const b of root.querySelectorAll('button[data-social]')){
    const {social,player}=b.dataset;
    const action=controls.get(social+'-'+(player||''));
    if(b.closest('.soTabs,.soFilters')||social==='friends'||social==='friend'){
     b.setAttribute('aria-pressed',String(b.classList.contains('chosen')||!!b.querySelector('.selected')));
    }
    b.onclick=ev=>{
     if(!root.contains(b)||lastView!==ui)return;
     action();render();
     if(ev.detail===0){
      let next=root.querySelector('[data-social="'+social+'"]'+(player?'[data-player="'+player+'"]':''));
      if(social==='send')next=root.querySelector('[name="message"]');
      if(!next&&player)next=root.querySelector('[data-social="'+(social==='invite'?'release':'invite')+'"][data-player="'+player+'"]')||root.querySelector('[data-social="message"][data-player="'+player+'"]');
      if(!next&&['chat','mutual'].includes(ui.tab))next=root.querySelector('[name="message"]');
      if(!next&&ui.tab==='discover')next=root.querySelector('[data-social="pass"],[data-social="enable"]');
      if(!next)next=root.querySelector('button');
      next?.focus({preventScroll:true});
     }
    };
   }
   const card=root.querySelector('.swipeCard');
   if(card)wireCard(card);
   if(count()){
    expiry=setTimeout(()=>{
     if(!root.isConnected||lastView!==ui)return;
     const was=document.activeElement;
     const field=root.contains(was)&&was.name?was:null;
     if(ui.info.startsWith('Seat held'))ui.info='';
     render();
     if(field){
      const newField=root.querySelector('[name="'+field.name+'"]');
      newField?.focus({preventScroll:true});
      newField?.setSelectionRange(field.selectionStart,field.selectionEnd);
     }
    },Math.max(15,Math.min(...Object.values(data.pending))-Date.now()+5));
   }
  }
  function wireCard(card){
   const stamp=card.querySelector('.soStamp');
   const photo=card.querySelector('.soPlate');
   const move=dir=>{
    const stream=reel(byId.get(card.dataset.player));
    stream.index=(stream.index+dir+3)%3;
    const tmp=document.createElement('div');
    tmp.innerHTML=photos(byId.get(card.dataset.player));
    const contents=tmp.firstChild;
    photo.querySelector('img').replaceWith(contents.firstChild);
    photo.dataset.n=contents.dataset.n;
    photo.dataset.art=contents.dataset.art;
    photo.querySelector('.soDashes').replaceWith(contents.querySelector('.soDashes'));
    photo.querySelector('span').textContent=contents.querySelector('span').textContent;
   };
   let pointer;
   photo.onpointerdown=e=>{
    if(!e.isPrimary||e.button!==0)return;
    e.stopPropagation();
    pointer=[e.pointerId,e.clientX,e.clientY,e.target.closest('button')];
    photo.setPointerCapture(e.pointerId);
   };
   photo.onpointercancel=photo.onlostpointercapture=()=>pointer=null;
   photo.onpointerup=e=>{
    if(!pointer||pointer[0]!==e.pointerId)return;
    const [,x,y,b]=pointer;pointer=null;
    const dx=e.clientX-x,dy=e.clientY-y;
    if(Math.abs(dx)>Math.max(36*photo.getBoundingClientRect().width/photo.offsetWidth,Math.abs(dy)*1.25))move(dx<0?1:-1);
    else if(b&&Math.hypot(dx,dy)<9)move(Number(b.dataset.snap));
   };
   photo.onclick=e=>{if(!e.detail&&e.target.dataset.snap)move(Number(e.target.dataset.snap))};
   photo.onkeydown=e=>{
    if(['ArrowRight','ArrowLeft'].includes(e.key)){
     e.preventDefault(); e.stopPropagation(); move(e.key==='ArrowRight'?1:-1);
    }
   };
   function album(){
    if(lastView!==ui||!root.contains(card))return;
    ui.album=card.dataset.player;render();
    root.querySelector('[data-social="back"]')?.focus({preventScroll:true});
   }
   card.querySelector('.soDetails').onkeydown=e=>{
    if(['Enter',' '].includes(e.key)){e.preventDefault();if(!e.repeat)album()}
   };
   let drag;
   function reset(){
    drag=null;card.classList.remove('dragging');card.style.transform='';stamp.hidden=true;
   }
   const delta=e=>(e.clientX-drag.x)/drag.scale;
   const horizontal=e=>Math.abs(delta(e))>Math.max(60,Math.abs(e.clientY-drag.y)*1.35/drag.scale);
   card.onpointerdown=e=>{
    if(drag||!e.isPrimary||e.button!==0)return;
    drag={id:e.pointerId,x:e.clientX,y:e.clientY,scale:card.getBoundingClientRect().width/card.offsetWidth};
    card.setPointerCapture(e.pointerId);card.classList.add('dragging');
   };
   card.onpointermove=e=>{
    if(drag?.id!==e.pointerId)return;
    const dx=Math.max(-110,Math.min(110,delta(e)));
    card.style.transform='translateX('+dx+'px) rotate('+dx/17+'deg)';
    stamp.hidden=!horizontal(e);stamp.textContent=dx>0?'Like':'Pass';
    stamp.style.color=dx>0?'#96ffce':'#ffbed8';
   };
   card.onpointerup=e=>{
    if(drag?.id!==e.pointerId)return;
    const valid=horizontal(e),op=delta(e)>0?'like':'pass';
    const tap=Math.hypot(e.clientX-drag.x,e.clientY-drag.y)<7;
    reset();
    if(tap)return album();
    if(valid&&root.contains(card))root.querySelector('[data-social="'+op+'"]').click();
   };
   card.onpointercancel=card.onlostpointercapture=reset;
  }
  root.oninput=e=>{
   const el=e.target;
   if(el.name==='bio'){ui.memo=el.value;return}
   if(el.name==='message'){ui.drafts[ui.person]=el.value;return}
   if(el.name==='query'){
    ui.query=el.value;
    const at=el.selectionStart;
    render();
    const field=root.querySelector('[name="query"]');
    field.focus({preventScroll:true});field.setSelectionRange(at,at);
   }
  };
  root.onkeydown=e=>{
   if(e.key==='Enter'&&!e.isComposing&&e.target instanceof HTMLInputElement){
    e.preventDefault();e.stopPropagation();
    if(!e.repeat&&e.target.name==='message')root.querySelector('[data-social="send"]').click();
    if(!e.repeat&&e.target.name==='bio')root.querySelector('[data-social="save"]').click();
   }
   if(e.repeat&&e.target.closest('button')&&['Enter',' '].includes(e.key)){e.preventDefault();e.stopPropagation()}
  };
  render();
  return root;
 }
 socialView.recent=(region,realm)=>{
  const data=db.realms[region+'.'+realm];
  if(!data)return [];
  return Object.entries(data.letters).reverse().filter(([id,lines])=>byId.has(id)&&lines.length).map(([id,lines])=>{
   const p=byId.get(id);
   return {id,name:p.name,source:labels[p.source],line:lines.at(-1)};
  });
 };
 return socialView;
})();
