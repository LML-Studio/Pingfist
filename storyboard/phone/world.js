// The iPeel mark comes from the shared SVG. Other identities are preview studies.
const worldFamilies=['Phone puns','Handset models','Apps and systems','Places that ring','Fictional carriers'];
const deviceMarks={
 moon:["#dbbcff","#6039ad","M86 68A39 39 0 1 1 69 15Q46 12 35 31C13 69 58 96 86 68ZM16 49a4.6 4.6 0 1 0 9.2 0 4.6 4.6 0 1 0-9.2 0M20 35a3.7 3.7 0 1 0 7.4 0 3.7 3.7 0 1 0-7.4 0M20 63a3.7 3.7 0 1 0 7.4 0 3.7 3.7 0 1 0-7.4 0 M61 18 63 26 70 28 63 30 61 38 59 30 52 28 59 26Z M48 72 51 60 54 60 54 50 52 48 57 48 61 36 65 48 70 48 68 50 68 60 71 60 74 72 65 75 65 66Q61 60 57 66V75Z M59 60H63V53Q61 49 59 53Z"],
 fire:["#c4fa63","#227341","M15 28Q22 23 26 31L35 45Q37 49 32 53L29 56Q38 71 54 77L58 71Q60 67 66 70L82 77Q88 80 83 87L79 91Q67 98 45 86Q18 71 10 47Q6 34 15 28Z M64 7Q84 20 73 39Q83 39 85 28Q96 54 67 66C77 47 41 41 63 25Q70 18 64 7ZM49 23Q43 38 52 45Q61 56 47 65C54 52 26 46 49 23Z"],
 hat:["#ffd08b","#a64412","M11 64Q12 54 25 46L17 47Q29 9 54 9Q69 9 81 32Q59 15 64 35L74 47L65 45Q84 50 87 65Q53 40 11 64Z M7 71H14A18 18 0 0 1 48 71H52A18 18 0 0 1 86 71H93V79H86A18 18 0 0 1 52 79H48A18 18 0 0 1 14 79H7ZM20 75a11 11 0 1 0 22 0 11 11 0 1 0-22 0M58 75a11 11 0 1 0 22 0 11 11 0 1 0-22 0"],
 world:["#6fe9ff","#126f92","M48 9Q20 8 10 38Q1 80 43 91Q69 96 85 75L73 67Q63 81 46 77Q26 75 23 53Q20 28 48 22Z M46 32Q66 29 69 53L60 54Q60 43 46 41Z M49 16Q82 14 85 51L77 52Q74 24 49 25Z M47 50Q57 50 57 58Q56 67 47 67Q39 66 39 58Q39 50 47 50Z"],
 spark:["#9cfafa","#11617a","M31 35 38 58 61 65 38 72 31 95 24 72 1 65 24 58ZM53 77 60 74V46L53 45ZM67 77H75V29H67ZM82 77H91V10H82ZM44 4 47 17 60 20 47 23 44 36 41 23 28 20 41 17Z"],
 horn:["#d6a1fb","#652895","M6 14Q5 51 42 51L30 73Q0 60 6 14ZM94 14Q95 51 58 51L70 73Q100 60 94 14ZM50 16 61 38 50 60 39 38ZM50 69 59 82 50 95 41 82Z"],
 fish:["#77ecdc","#146474","M10 58Q8 41 23 31L14 15 40 26 52 6 61 27 86 14 78 34Q95 45 90 64Q82 88 50 89Q18 88 10 58ZM17 50A12 12 0 1 0 41 50A12 12 0 1 0 17 50M59 50A12 12 0 1 0 83 50A12 12 0 1 0 59 50M30 69Q50 74 70 69Q50 91 30 69"],
 ice:["#c7eaff","#2054ab","M50 4 63 24 54 72 70 55 88 51 74 69 59 80 50 96 41 80 26 69 12 51 30 55 46 72 37 24ZM18 7 21 21 35 24 21 27 18 41 15 27 1 24 15 21ZM81 8 84 22 98 25 84 28 81 42 78 28 64 25 78 22Z"],
 wave:["#96d4ff","#234697","M7 45Q50 0 93 45L86 52Q50 16 14 52ZM19 60Q50 27 81 60L74 67Q50 44 26 67ZM33 75Q50 57 67 75L60 82Q50 72 40 82ZM41 89A9 9 0 1 1 59 89Z"],
 crown:["#ffe183","#8f4d05","M7 26 32 46 50 12 68 46 93 26 81 70H19ZM50 40 43 52 50 64 57 52ZM20 77H80V87H20Z"],
 cog:["#ffcc79","#9d390d","M41 6H59L61 18 73 24 84 20 93 35 83 44 83 56 93 65 84 80 73 76 61 82 59 94H41L39 82 27 76 16 80 7 65 17 56 17 44 7 35 16 20 27 24 39 18ZM28 50A22 22 0 1 0 72 50A22 22 0 1 0 28 50M52 31 38 54 48 54 48 69 62 46 52 46Z"],
 peel:["#ffdf58","#865000",peelPaths],
 fruit:["#ffe484","#995511","M5 68Q67 76 76 17L71 7 84 4 85 17Q99 83 32 88Q12 87 5 68ZM14 57Q25 57 32 39Q28 64 14 57ZM9 47Q13 44 17 38Q16 49 9 47Z"],
 paw:["#ffb9b4","#aa2c47","M14 78Q14 64 31 52Q50 29 69 52Q86 64 86 78Q84 93 65 88Q50 83 35 88Q16 93 14 78ZM5 32a9 14-22 1 0 12-6A8 12 0 0 0 5 32M25 22a10 15 0 1 0 20 0 10 15 0 1 0-20 0M55 22a10 15 0 1 0 20 0 10 15 0 1 0-20 0M77 38a9 13 22 1 0 17 6A9 13 22 1 0 77 38Z"],
 leaf:["#c6fb9c","#1f6e43","M12 70Q0 18 87 10Q93 90 28 82L71 29 16 86 8 90 7 80 57 33Z"]
};
const worldNames=[
 ["Dialaran","moon","Dial + Dalaran","Every tower in the city has a dial tone.","Will a friend type Dalaran without the extra i?"],
 ["FelPhone","fire","Fel + cell phone","A little forbidden magic powers the entire phone.","Say it out loud. Do people hear fel, fell or cell?"],
 ["5Gnomes","hat","5G + gnomes","Five engineers inside. One for each bar.","Will someone type the digit or spell out five?"],
 ["Callimdor","world","Call + Kalimdor","Full bars all the way to the Barrens.","The initial C and double L matter in search."],
 ["Spellular","spark","Spell + cellular","Five bars. Zero mana.","Easy to say in English. Try it aloud in French."],
 ["Cellidan","horn","Cell + Illidan","Two horns. Two SIM slots. Always prepared.","The character reference can overshadow the phone."],
 ["Gnome Screen","hat","Gnome + home screen","Every road leads back to the little grid of apps.","Does it sound like a wallpaper pack?"],
 ["MurloCall","fish","Murloc + call","A tiny amphibian answers the phone. Good luck understanding it.","Murloc Mobile is a menu in another add-on."],
 ["The Frozen Phone","ice","The Frozen Throne + phone","Icecrown finally gets wireless service.","Search results may be full of troubleshooting guides."],
 ["Loch Modem","wave","Loch Modan + modem","Reception on both sides of the dam.","The modem joke suggests home internet."],
 ["Gnomerola","hat","Gnomeregan + Motorola","Engineering small enough to fit behind your goggles.","A recognizable manufacturer echo needs a brand review."],
 ["Murlokia","fish","Murloc + Nokia","Built to survive a raid wipe and a dip in the marsh.","The real handset brand is easy to hear."],
 ["Andruin","crown","Android + Anduin","An operating system fit for a young king.","It sounds close to the earlier Andruid. Which do you hear?"],
 ["Hexperia","spark","Hex + Xperia","A premium handset with an inconvenient curse.","The model reference is close to a real phone line."],
 ["Mulgorola","horn","Mulgore + Motorola","Long-distance calls from a very tall bluff.","Better with players who know the Tauren starting zone."],
 ["LichBerry","ice","Lich + BlackBerry","The physical keyboard refuses to stay dead.","A retro reference for a modern touchscreen."],
 ["GobliPhone","cog","Goblin + phone","A little green handset with a very long warranty disclaimer.","The missing n may get added back when searching."],
 ["Kodo Flip","horn","Kodo + flip phone","A heavy-duty phone that folds into your bag.","A flip model may set the wrong expectation for the screen."],
 ["PhoneMourne","ice","Phone + Frostmourne","The runeblade got a touchscreen. It still takes souls.","People may spell the last syllable morn."],
 ["Elune One","moon","Elune + flagship model","A moonlit screen that travels with you through the night.","Sounds like a model number. Try it with the subtitle."],
 ["iPeel","peel","i prefix + Tel'Abim banana","Peel to unlock. A single curved cut traces the peel.","Can you hear the Tel'Abim reference without seeing the fruit?"],
 ["iGnoll","paw","i prefix + gnoll","A gnoll in your pocket who screens calls from adventurers.","The silent G makes it harder to spell from voice."],
 ["iConjure","spark","i prefix + conjuration","Tap once to conjure your apps out of thin air.","Mage players may expect a food or portal shortcut."],
 ["iZug","cog","i prefix + Zug zug","A two-syllable orc answer to a luxury phone.","The joke leans Horde."],
 ["SIMstone","ice","SIM + summoning stone","Slot in a stone to summon your contacts.","Do people see a SIM card or think of a simulator?"],
 ["Thrall ID","horn","Thrall + caller ID","Even a former warchief has to screen his calls.","Prone to sounding like a single caller ID feature."],
 ["MurlOS","fish","Murloc + OS","One operating system fluent in a thousand gurgles.","Does it sound like a full operating system replacement?"],
 ["Felfie","fire","Fel + selfie","A demonic little phone with a surprisingly good camera.","An existing nickname for farm selfies could distract."],
 ["HearthOS","fire","Hearth + operating system","Every app behind a familiar warm glow.","Can sound like a home automation hub."],
 ["RuneDroid","spark","Runes + Android","An enchanted handset with runes in place of circuits.","Is the technology reference stronger than the fantasy?"],
 ["TeldraCell","leaf","Teldrassil + cell","The world tree doubles as a signal tower.","Can someone spell the first half without a tooltip?"],
 ["Orgrimmobile","cog","Orgrimmar + mobile","The goblins have finally wired the capital.","Long name with a strong faction association."],
 ["DuroTel","cog","Durotar + telecom","A desert carrier that never asks where you got the gold.","Could sound like a real carrier outside the game."],
 ["ZanDialar","world","Zandalar + dial","Your call takes the scenic route through the golden city.","Will the extra i make it into a search?"],
 ["Outlandline","world","Outland + landline","A long-distance call through the Dark Portal.","The joke is about a landline. Does it still read as mobile?"],
 ["Ringcrown","crown","Ring + Icecrown","The whole citadel hears your ringtone.","Could imply an equipment manager."],
 ["WrynnTone","crown","Wrynn + ringtone","Royal caller ID for every peasant with a phone.","The surname is hard to spell and suggests an audio pack."],
 ["Ahn'Qiring","ice","Ahn'Qiraj + ring","One call loud enough to open the gates.","Apostrophes and unusual spelling hurt recall."],
 ["Booty Bay Wireless","wave","Booty Bay + wireless","A pirate port where everyone roams for free.","Long for a launcher and easy to read as a place guide."],
 ["Moonwell Mobile","leaf","Moonwell + mobile","Recharge at the nearest pool of moonlight.","Strong atmosphere, though it may sound like a carrier."],
 ["Goblin Telecom Authority","cog","GTA initials + goblin bureaucracy","A fictional regulator that also happens to sell your phone plan.","A great carrier gag. Long for a project title."],
 ["Gadgetzan Wireless","cog","Gadgetzan + wireless","Coverage everywhere. Terms negotiable.","Could be a fictional network inside another brand."],
 ["ZugZug Mobile","horn","Orc greeting + mobile","The service contract is just two words.","One faction will recognize this fastest."],
 ["Tel'Abim Mobile","peel","Tel'Abim + mobile","The island that grows the fruit also makes the phone.","The place name alone could sound like a carrier."],
 ["WyrmWire","horn","Wyrm + wire","Long-distance service delivered by dragonflight.","Voice chat may turn wyrm into worm."],
 ["Darkmoon Telecom","world","Darkmoon Faire + telecom","An entire fairground behind a glass screen.","The full name sounds like an event utility."],
 ["KajaCall","cog","Kaja'Cola + call","A fizz-powered handset with surprisingly good ideas.","Does Kaja mean anything to players outside goblin lore?"],
 ["KajaBerry","fruit","Kaja + BlackBerry","The goblin answer to a premium office phone.","A familiar phone family may drown out the goblin joke."],
 ["WispCall","spark","Wisp + call","A wisp carries each message through the forest.","Could sound like a whisper filter."],
 ["Gnomad Mobile","hat","Gnome + nomad + mobile","A wandering engineer with a roaming plan.","The silent G can disappear when a friend searches."]
].map(([name,key,wordplay,pitch,risk])=>[name,'',pitch,risk,...deviceMarks[key],wordplay,key]);

const deviceTitle=i=>i>=78?'In-Game Smartphone':'PvP Battlegrounds';
function emblem(path){
 const paths=Array.isArray(path)?path:[path];
 return '<svg viewBox="0 0 100 100" aria-hidden="true" fill="currentColor" fill-rule="evenodd">'+paths.map(d=>'<path d="'+d+'"/>').join('')+'</svg>';
}
let activeDemo;
function endDemo(focus=false){
 if(!activeDemo)return;
 const {device,source,blocked,timer,buzzTimer}=activeDemo;
 const restoreFocus=device.contains(document.activeElement);
 activeDemo=null;
 clearTimeout(timer);
 clearTimeout(buzzTimer);
 if(device.dataset.view==='boot')phoneSounds.stopBuzz();
 device.remove();blocked.forEach(n=>n.inert=false);
 if(focus&&restoreFocus&&source?.isConnected)source.focus({preventScroll:true});
}
function powerOn(){
 change('open');
 if(nameIndex===peelIndex){
  if(showStartup&&!reducedMotion())previewDevice('boot',el('gesture'),true,peelLock);
 }else if(nameIndex>=78)previewDevice('boot',el('gesture'));
}
const reducedMotion=()=>matchMedia('(prefers-reduced-motion:reduce)').matches;
function startup(source){
 previewDevice('boot',source,true,true);
}
function previewDevice(view,source,focus=true,unlock=false){
 endDemo();
 if(mode!=='open'||app||isLibrary())change('open');
 const [title,,,,accent,shade,path]=brands[nameIndex];
 const boot=view==='boot',device=document.createElement('section');
 device.id='devicePreview';device.dataset.view=view;
 device.setAttribute("aria-label",title+(boot?" startup":" back cover"));
 device.style.setProperty('--glow',accent);
 device.style.setProperty('--case',shade);
 device.innerHTML=(boot?'':'<span class="cameraRail"><i></i><i></i></span><i class="flashLED"></i>')+
  '<span class="stamp">'+emblem(path)+'</span><strong>'+title+'</strong>'+
  (boot?'<span role="progressbar" aria-label="Starting phone"><i></i></span>':'<small>DESIGNED IN AZEROTH</small>')+
  '<button class="finishDemo" aria-label="'+(boot?'Skip startup':'Return to the front')+'"></button>';
 if(title==='iPeel'){
  device.dataset.skin='gold';
  if(boot){
   device.insertAdjacentHTML('afterbegin',"<span class=\"maker\">TEL'ABIM MOBILE</span>");
   if(unlock)device.querySelector('button').setAttribute('aria-label','Skip to lock screen');
  }
  if(view==='back')device.querySelector('small').textContent="TEL'ABIM MOBILE";
  if(view==='peel'){
   device.setAttribute('aria-label','iPeel lock screen');
   device.innerHTML=`<div class="peelSheet"><span class="maker">TEL'ABIM MOBILE</span>
    <span class="stamp">${emblem(path)}</span><strong>iPeel</strong>
    <div class="peelHint"><b>Peel to unlock.</b>Swipe up or tap</div></div>
    <button class="finishDemo" aria-label="Unlock iPeel"></button>`;
  }
 }
 const blocked=[...glass.children,el('volumeUp'),el('volumeDown'),el('alerts'),el('picks')].filter(n=>!n.inert);
 blocked.forEach(n=>n.inert=true);
 const demo=activeDemo={device,blocked,source};
 glass.append(device);
 if(boot&&title==='iPeel'&&!document.hidden){
  if(!reducedMotion()){
   device.dataset.buzz='';
   demo.buzzTimer=setTimeout(()=>delete device.dataset.buzz,500);
  }
  phoneSounds.buzz(device);
 }
 const done=()=>{
  if(activeDemo!==demo)return;
  if(unlock)previewDevice('peel',source);
  else endDemo(true);
 };
 if(view==='peel')bindPeel(device);
 else device.onclick=done;
 if(focus)device.lastElementChild.focus({preventScroll:true});
 if(focus&&matchMedia('(max-width:700px)').matches)el('stage').scrollIntoView({block:'center',behavior:'instant'});
 if(boot)demo.timer=setTimeout(done,reducedMotion()?1100:2450);
}
// Rapid touches and swipes may not synthesize a click. Finish those on release.
function bindPeel(device){
 const button=device.querySelector('button'),sheet=device.querySelector('.peelSheet');
 let drag,accept=false;
 function lift(){
  if(!device.isConnected||device.dataset.lifting)return;
  // Hold the hit target through the synthetic click, even when motion is off.
  device.dataset.lifting='true';
  sheet.style.removeProperty('--lift');
  activeDemo.timer=setTimeout(()=>{if(activeDemo?.device===device)endDemo(true)},reducedMotion()?80:325);
 }
 function reset(){
  drag=null;
  sheet.classList.remove('dragging');
  sheet.style.removeProperty('--lift');
 }
 // Do not let a delayed touch click hit an app beneath the removed lock screen.
 button.addEventListener('touchend',e=>e.preventDefault(),{passive:false});
 button.onpointerdown=e=>{
  if(!e.isPrimary||e.button||device.dataset.lifting)return;
  sheet.classList.add('dragging');
  accept=false;
  drag={id:e.pointerId,x:e.clientX,y:e.clientY,height:device.getBoundingClientRect().height};
  button.setPointerCapture(e.pointerId);
 };
 button.onpointermove=e=>{
  if(e.pointerId!==drag?.id)return;
  const lift=Math.min(.86,Math.max(0,(drag.y-e.clientY)/drag.height));
  sheet.style.setProperty('--lift',(-lift*100)+'%');
 };
 button.onpointerup=e=>{
  if(e.pointerId!==drag?.id)return;
  const dy=drag.y-e.clientY,dx=Math.abs(e.clientX-drag.x);
  const swipe=dy>drag.height*.2&&dy>dx;
  accept=Math.hypot(dy,dx)<8;
  reset();
  if(swipe||(accept&&e.pointerType==='touch'))lift();
 };
 button.onpointercancel=button.onlostpointercapture=e=>{
  if(drag?.id===e.pointerId)reset();
 };
 button.onclick=e=>{
  e.stopPropagation();
  if(accept||e.detail===0)lift();
  accept=false;
 };
}
document.addEventListener('keydown',e=>{
 if(activeDemo&&e.key==='Escape'){
  e.preventDefault();e.stopPropagation();endDemo(true);
 }
},true);
