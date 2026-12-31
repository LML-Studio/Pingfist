const maps=['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'];
const sites=[
 ['N Roof','N Tunnel','N Ramp','N GY','N Hut','Midfield','S Hut','S GY','S Ramp','S Tunnel','S Roof','N Flag','N Floor 2','N ToT','S Flag','S Floor 2','S ToT'],
 ['Stables','Mill','Smith','Mine','Farm'],['Cove','Tower','Camp','Ruins','Midfield'],
 ['Aid','N Bunker','S Bunker','Irondeep','SP GY','Icewing','SH GY','SH Keep','Snowfall','Iceblood','IB GY','Point','Coldtooth','FW GY','E Tower','W Tower','Hut','Balinda','Galv','Vanndar','Drek']
];
const full=[sites[0],['Stables','Lumber Mill','Blacksmith','Mine','Farm'],['Shipwreck Cove','Abandoned Tower','Camp','Ruins','Midfield'],['Stormpike Aid Station','Dun Baldar North Bunker','Dun Baldar South Bunker','Irondeep Mine','Stormpike Graveyard','Icewing Bunker','Stonehearth Graveyard','Stonehearth Bunker','Snowfall Graveyard','Iceblood Tower','Iceblood Graveyard','Tower Point','Coldtooth Mine','Frostwolf Graveyard','East Frostwolf Tower','West Frostwolf Tower','Frostwolf Relief Hut','Balinda','Galvangar','Vanndar',"Drek'Thar"]];
const phFactions=[['Silverwing Sentinels','The League of Arathor','Theramore Expeditionary Force','Stormpike Guard'],['Warsong Outriders','The Defilers','Darkspear Raiders','Frostwolf Clan']];
const phBases=[
 'North roof','North tunnel','North ramp','North graveyard','North Berserker Hut','Midfield','South Berserker Hut','South graveyard','South ramp','South tunnel','South roof','North flag room','North second floor','North top of tunnel','South flag room','South second floor','South top of tunnel'
];
const phDefaults={
 protect:'Support our flag carrier!',efc:'EFC at {place}!',heal:'Heal me, please!',dispel:'Dispel, please!',
 INC:'INC {place} ×{count}!','Help':'Help at {place}!','Clear':'{place} clear!',Attack:'Attack {place}!',Defend:'Hold {place}!',
 'Take Mid':'Take mid! Secure the next flag!',Hold:'Hold the flag!','Cap Now':'Cap the flag now!'
};
full[0]=phBases;

const brands=[
 ['RallyDial','dial','The phone you reach for to rally the team.','The call gesture is clear. Match needs a mention in the listing.'],
 ['Flagline','flag','A direct line between flag carriers and their team.','Memorable in Warsong. Less specific to point control.'],
 ['HonorCall','regalia','A call to play for honor across every battleground.','Recognizable PvP language. Could suggest an honor calculator.'],
 ['FrontSignal','signal','A live update from the front line.','Works for both maps and chat. Less obviously a phone.'],
 ['Battletone','tone','A small sound that calls the group together.','Distinct rhythm. Might be mistaken for a sound pack.'],
 ['HonorWire','wire','The shared channel for messages, friends and groups.','Fits Contacts and Match. Needs a clear PvP subtitle.'],
 ...newNames,
 ...phoneNames,
 ...worldNames
];
const el=id=>document.getElementById(id);
const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');
const clean=s=>s.replaceAll(String.fromCharCode(8212),' ').replace(/[\p{Cf}\p{Cc}]/gu,'').trim().slice(0,120);
const localKey='pingfist.phone.preview.v1';
let saved={};
try {saved=JSON.parse(localStorage.getItem(localKey))||{}}catch{}
const themes=['Twilight','Lagoon','Dusk'];
let nameIndex=brands.findIndex(([n])=>n===saved.name);
let nameReviewed=saved.nameReviewed===true||nameIndex>0;
if(nameIndex<0||!nameReviewed)nameIndex=peelIndex;
let theme=themes.includes(saved.theme)?saved.theme:themes[0];
let showStartup=saved.showStartup!==false,peelLock=saved.peelLock===true;
const wording={...phDefaults};
function valid(key,value){
 return typeof value==='string'&&value===clean(value)&&/[\p{L}\p{N}\p{S}]/u.test(value)&&
  ['{place}','{count}'].every(tag=>value.split(tag).length===phDefaults[key].split(tag).length)&&
  !/[{}]/.test(value.replaceAll('{place}','').replaceAll('{count}',''));
}
for(const k in wording)if(valid(k,saved.wording?.[k]))wording[k]=saved.wording[k];
function save(){
 try{localStorage.setItem(localKey,JSON.stringify({name:brands[nameIndex][0],nameReviewed,theme,wording,showStartup,peelLock}))}catch{toast('Settings last for this visit only.')}
}
let map=1,team='A',hasFlag=false,region='NA',realm='PvP',group=1,transport=true;
let chatMap=map;
const matchThreads=[];
let teamDraft='',app='',mode='open',chat=[],nextId=0,shots=[],scenery=true,objective=null;
let total=9,streak=5,deaths,deadlines={},ended=false;
// Phone studio only. The field selector and the map stay available for browsing.
let noSignal=false,town=false,emptyTaxi=false;
const hasSignal=()=>!noSignal&&!ended&&!town;
const scores=[[86,48],[55,33],[36,22],[48,25]];
const tier=()=>[10,5,3,0].find(v=>streak>=v);
const phase=()=>town?'Off duty':ended?'Final':({0:streak?'Spark':'Ready',3:'Heating up',5:'On fire',10:'Unstoppable'})[tier()];
function field(){
 const owners=['HHHHHNAAAAAHHHAAA','ACAHA','HAACH','AAANAACCNHHHNAHHHAHAH'][map].split('');
 if(map===2)owners[4]=hasFlag?team:'N';
 return {map,team,hasFlag,owners,names:full[map],short:sites[map]};
}
// One session feed orders all three conversations. Dismissal never deletes history.
let notices=[];
function addNotice(kind,entry,read=false,restored=false){
 const note={id:++nextId,kind,entry,read,fresh:!read&&!restored};
 notices.push(note);
 if(notices.length>30){
  const expired=notices.shift();
  if(expired.entry.kind)pocket.saveGuide(expired,true);
 }
}
function readNotices(kind,entry){
 let changed=false;
 for(const n of notices)if(n.kind===kind&&(!entry||n.entry===entry)&&!n.read&&!n.dismissed){
  n.read=true;
  changed=true;
  if(n.entry.kind)pocket.saveGuide(n);
 }
 if(changed)notifications();
}
function receive(from,text,sampleAge=0){
 const entry={from,text,time:Date.now()-sampleAge};
 chat.push(entry);
 if(chat.length>20){
  const expired=chat.shift();
  notices=notices.filter(n=>n.entry!==expired);
 }
 const feed=el('feed');
 if(from!=='You')addNotice('team',entry,!sampleAge&&!!el('reply')&&feed.scrollHeight-feed.scrollTop-feed.clientHeight<=24);
}
const reports=[
 ['EFC at north tunnel!','Heading to midfield.'],
 ['Need help at Blacksmith!','I can cover Stables.'],
 ['They’re pushing the tower!','Meet me at midfield.'],
 ['Incoming at Icewing Bunker!','On my way to Stonehearth.']
];
function reset(fresh=true){
 if(chat.length){
  matchThreads.unshift({map:chatMap,time:Date.now(),messages:chat});
  matchThreads.splice(19);
 }
 chatMap=map;
 ended=false;noSignal=false;romance.start();
 kudos.start(map);teamDraft='';
 chat=[];
 notices=notices.filter(n=>n.kind==='partner');
 receive('Kael',reports[map][1],94000);
 receive('Vesper',reports[map][0],17000);
 total=fresh?0:9;streak=fresh?0:5;hasFlag=false;
 // The opening example starts mid-match. Its earlier deaths are unknown.
 deaths=fresh?0:undefined;
 // The opening sample is already in progress. It never replays notifications.
 deadlines=fresh?{}:{regen:Date.now()+30000,berserk:Date.now()+80000};
}
function clock(t=Date.now()){
 return new Date(t).toLocaleTimeString('en-GB',{hour:'2-digit',minute:'2-digit'});
}
function send(key,place,count){
 if(ended){toast('Match over · Start a new game to call.');return}
 if(!hasSignal()){toast('No signal · Join a battleground to call.');return}
 const t=wording[key].replaceAll('{place}',full[map][place]||'').replaceAll('{count}',String(count));
 receive('You',t);
 if(app==='call'||app==='map')openApp('');
 else {updateHome();if(app==='messages')paintThread()}
 if(mode!=='off')toast(t);
}
reset(false);
