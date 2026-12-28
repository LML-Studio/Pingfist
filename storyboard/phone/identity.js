// The first six stored labels remain valid. Twenty fresh ideas and two starting points follow.
const newNames=[
 ["Paladial","","A paladin with a speed dial.","Sounds like a class tool until the PvP subtitle kicks in.","#ff8e7a","#aa275f","M12 2 3 5v6q0 7 9 11 9-4 9-11V5Z M8 8q-2 6 7 8l1-2-2-1-1 1-3-3 1-1-1-2Z"],
 ["iPwn","","A pocket-sized victory boast.","Old-school PvP slang may be lost on new players.","#f89232","#ce2345","M5 14 3 7l5 3 4-6 4 6 5-3-2 7M6 18h12m-8 3h4"],
 ["Hexel","","A hex slips into a pixel phone.","Short and magical, but easy to spell as Hexle.","#b18afe","#6633c4","M12 2 3 7v10l9 5 9-5V7Z M8 9h2v2H8zM14 9h2v2h-2zM9 15h6"],
 ["Roamstone","","A hearthstone for players on the move.","Sounds a little like a teleport shortcut.","#4dbbff","#314cbb","M20 9Q16 0 7 4 0 8 5 17q7 9 14 0 4-6-3-10-7-3-8 4 0 6 6 4 3-1 0-4"],
 ["Lok’Talk","","A battle cry with a talk button.","The Horde accent might limit cross-faction appeal.","#ff795d","#ac122b","M3 5h18v13h-7l-5 4v-4H3Z M7 9l2 5 3-4 3 4 2-5"],
 ["iQueue","","A smart phone for the wait between games.","Sounds like IQ when spoken. That can hide the queue pun.","#55e7c8","#096fa6","M19 13a8 8 0 1 1-6-9M12 8v5l3 2m0 1 6 5M17 4h4v4"],
 ["MageSafe","","Magnetic phone accessories meet a mage shield.","May suggest account protection or a mage-only tool.","#74d2ff","#5631b9","M20 12a8 8 0 0 1-16 0M12 2l2 5 4 2-4 2-2 5-2-5-4-2 4-2Z"],
 ["BuffBerry","","A keyboard phone loaded with power-ups.","The joke lands best with players who remember physical keys.","#fb79b1","#7533be","M8 6q4-5 9-3-2 4-9 3ZM8 10h1m5 0h1M5 15h1m5 0h1m5 0h1M8 20h1m5 0h1"],
 ["WoWFi","","Your party has full bars.","Easy to say. The game reference needs a brand check.","#28d6e4","#0862b8","M2 7q10-8 20 0M5 11q7-6 14 0M8 15q4-4 8 0m-5 3 1 2 1-2"],
 ["DingTone","","A level-up chime becomes a ringtone.","Could be mistaken for a sound pack.","#fdd361","#ef5315","M5 15h14l-2-3V9a5 5 0 1 0-10 0v3ZM10 19q2 3 4 0M2 9l1-4m19 4-1-4"],
 ["Totemobile","","A signal tower you can drop at your feet.","The shaman reference is strong. The name is longer.","#1ee0a6","#177656","M8 4h8v16H8Z M3 7l5 3m13-3-5 3M8 13l4 3 4-3M12 3v4"],
 ["GnomeRoam","","Tiny engineer, excellent coverage.","Gnomes give it personality and an Alliance lean.","#ffb633","#893c9d","M4 11 12 3l8 8M2 13h20M3 14a4 4 0 1 0 8 0m2 0a4 4 0 1 0 8 0"],
 ["Fel Signal","","Five bars of forbidden magic.","Dark fantasy first, team utility second.","#a5e546","#0d703d","M5 18Q1 12 9 4q-1 6 3 6l4-8q8 10 3 16-7 6-14 0Zm5 1 3-5 1 5"],
 ["MobiLock","","A warlock with a mobile plan.","Could sound like a screen lock utility.","#aa7dff","#4524a1","M5 10h14v11H5Z M8 10V7a4 4 0 0 1 8 0v3m-4 3v4M3 3l2 2m16-2-2 2"],
 ["Rogue Mode","","Stealth takes the place of airplane mode.","Suggests hiding more than calling for help.","#8397b7","#17233c","M3 13 8 4l4-2 4 2 5 9-9 9ZM6 12l4 2m8-2-4 2"],
 ["iPUG","","Pick up a group from your pocket.","Memorable for Match, less clear for map calls.","#3edcb9","#2454ba","M4 20q0-6 6-6t6 6M6 8a4 4 0 1 0 8 0 4 4 0 1 0-8 0M19 7v6m-3-3h6"],
 ["Caller IDK","","Caller ID meets a death knight.","Three letters, two jokes. It may take a second to click.","#76d4f4","#263a80","M5 17v-4Q0 3 12 3t7 10v4l-4 2v2H9v-2ZM8 10l2 1m6-1-2 1m-2 4v1"],
 ["HearthCell","","A pocket hearth and a cell signal.","Warm and flexible, though the PvP angle needs the subtitle.","#ff926b","#ab3341","M3 10 12 3l9 7v10H3ZM8 15v2m4-5v5m4-8v8"],
 ["LootTooth","","Pair a teammate like a wireless device.","Loot in the name can imply dungeon rewards.","#49bfff","#183eb5","M6 7l12 10-6 5V2l6 5L6 17M4 12h1"],
 ["SIMmon","","A summoning stone in a SIM card.","The spelling explains the joke better than the sound.","#ec80e2","#7032b5","M5 3h10l4 4v14H5ZM9 10h6v7H9ZM12 10v7"],
 ["iDruid","","A familiar phone prefix with a shape-shifting twist.","May suggest a druid-specific toolkit.","#61ce71","#1a755c","M4 16Q3 5 20 3q1 19-14 15M3 21 16 8m-6 6v-4m2 2h4"],
 ["Andruid","","A druid shifts into a mobile operating system.","A strong pun. The Android association deserves a brand check.","#97da45","#177b66","M5 5l3 3m11-3-3 3M3 15a9 9 0 0 1 18 0ZM8 11v.4m8-.4v.4M7 19h10"]
];
function brandTile(row,i){
 const [,glyph,,,a,b,path]=row;
 if(i>=78)return '<i class="brand" style="background:linear-gradient(145deg,'+b+',#0e0d19);color:'+a+'">'+emblem(path).replace('<svg ','<svg class="deviceGlyph" ')+'</i>';
 const style=a?' style="background:linear-gradient(148deg,'+a+','+b+')"':'';
 return '<i class="brand c'+i+'"'+style+'>'+(path?'<svg width="27" height="27" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="'+path+'"/></svg>':symbol(glyph,27))+'</i>';
}

const candidateGroups=[
 ['PvP 50',phoneNames.map((_,i)=>i+28)],
 ['Past 20',Array.from({length:20},(_,i)=>6+i)],
 ['Seeds 2',[26,27]],
 ['First 6',[0,1,2,3,4,5]],
 ['Azeroth 50',worldNames.map((_,i)=>i+78)]
];
const peelIndex=78+worldNames.findIndex(([name])=>name==='iPeel');
const shortlistKey='pingfist.phone.shortlist.v1';
let groupFilter=0,shortlist=[],family=-1;
function visibleNames(){
 const rows=candidateGroups[groupFilter][1];
 if(groupFilter===4&&family===-2)return [...rows.slice(0,5),peelIndex];
 return (groupFilter===0||groupFilter===4)&&family>=0?rows.slice(family*10,family*10+10):rows;
}
function shiftName(step){
 const shown=visibleNames(), index=shown.indexOf(nameIndex);
 const next=shown[(index+step+shown.length)%shown.length];
 previewName(next);
 const item=el('guide').querySelector('[data-name="'+next+'"]'),box=item.parentElement;
 box.scrollTop+=item.getBoundingClientRect().top-box.getBoundingClientRect().top-box.clientHeight*.4;
 el(step<0?'namePrev':'nameNext').focus({preventScroll:true});
}
function readShortlist(){
 try{
  const local=JSON.parse(localStorage.getItem(shortlistKey));
  if(Array.isArray(local))shortlist=[...new Set(local.map(label=>brands.findIndex(b=>b[0]===label)).filter(i=>i>=0))];
 }catch{/* The comparison also works in private browsing. */}
}
function previewName(i){
 if(!brands[i])return;
 const turn=activeDemo?.device.dataset.view==='back'&&i>=78;
 endDemo();
 nameIndex=i;nameReviewed=true;
 save();
 if(app||mode!=='open'||isLibrary())change('open');
 el('phoneName').textContent=brands[i][0];
 el('launcher').innerHTML=nameCard(i);
 paintStudioMark();
 paintNamePreview();
 if(turn)previewDevice('back',el('caseDemo'),false);
}
function paintNamePreview(){
 const lab=el('lab'),[n,,pitch,risk,,,,wordplay]=brands[nameIndex];
 const list=visibleNames(),index=list.indexOf(nameIndex);
 const query='https://www.curseforge.com/wow/search?class=addons&page=1&pageSize=20&sortBy=relevancy&search='+encodeURIComponent(n);
 const pager='<div class="namePager"><button id="namePrev" aria-label="Previous name">'+symbol('back',19)+'</button><span aria-live="polite">'+(index+1)+' / '+list.length+'</span><button id="nameNext" aria-label="Next name">'+symbol('next',19)+'</button></div>';
 lab.innerHTML=heading('01','In the add-on list')+
  '<div class="listing">'+nameCard(nameIndex)+'<b>'+n+'<small>'+deviceTitle(nameIndex)+'</small></b></div>'+pager+
  (nameIndex>=78?'<div class="hardwareControls"><button id="bootDemo">Start phone</button><button id="caseDemo">View back</button>'+(nameIndex===peelIndex?'<button id="peelDemo">Peel to unlock</button>':'')+'</div>':'')+'<p>'+(wordplay?'<strong class="recipe">'+wordplay+'</strong>':'')+pitch+'</p>'+
  '<div class="reviewActions"><button id="starName" aria-pressed="'+shortlist.includes(nameIndex)+'">'+
   (shortlist.includes(nameIndex)?'★ Shortlisted':'☆ Shortlist')+'</button><button id="compareNames">Compare ('+shortlist.length+')</button></div>'+
  heading('02','Sound check')+'<p>'+risk+'</p>'+
  '<a class="jump" href="#preview-name">Try this identity '+symbol('next',17)+'</a>'+
  '<a class="jump" target="_blank" rel="noopener noreferrer" href="'+query+'">Search CurseForge '+symbol('next',17)+'</a>'+
  '<p class="scope">'+(nameIndex>=78?'No exact WoW add-on title surfaced in our sample. ':wordplay?'No matching WoW listing found in the public sample on Dec 28, 2026. ':'Earlier candidate. ')+'Availability is unconfirmed. The Forever beta uses iPeel. Name changes here affect only this preview.</p>';
 if(el('bootDemo')){
  if(el('peelDemo'))el('peelDemo').onclick=e=>previewDevice('peel',e.currentTarget);
  el('bootDemo').onclick=e=>previewDevice('boot',e.currentTarget);
  el('caseDemo').onclick=e=>previewDevice('back',e.currentTarget);
 }
 el('namePrev').onclick=()=>shiftName(-1);
 el('nameNext').onclick=()=>shiftName(1);
 el('starName').onclick=()=>{
  if(shortlist.includes(nameIndex))shortlist=shortlist.filter(n=>n!==nameIndex);
  else shortlist.push(nameIndex);
  try{localStorage.setItem(shortlistKey,JSON.stringify(shortlist.map(i=>brands[i][0])))}catch{toast('Shortlist kept for this visit only.')}
  paintNamePreview();el('starName').focus({preventScroll:true});
 };
 el('compareNames').onclick=compareNames;
 for(const b of document.querySelectorAll('#guide [data-name]')){
  const idx=+b.dataset.name;
  b.setAttribute('aria-pressed',String(idx===nameIndex));
  b.querySelector('.pick').textContent=shortlist.includes(idx)?'★':idx===nameIndex?'✓':'';
 }
}
function compareNames(){
 const sheet=document.createElement('dialog');
 sheet.id='compareSheet';sheet.setAttribute('aria-labelledby','compareTitle');
 sheet.innerHTML='<div class="compareTitle"><h2 id="compareTitle">Your shortlist</h2><button aria-label="Close comparison">'+symbol('cross')+'</button></div>'+
  (shortlist.length?'<p>Choose a name to put it on the phone. Your shortlist stays in this browser.</p><div class="compareGrid">'+shortlist.map(i=>{
    const [name,,pitch,risk]=brands[i];
    return '<button data-choose="'+i+'">'+nameCard(i)+'<b>'+name+'</b><small>'+deviceTitle(i)+'</small><span>'+pitch+'</span><em>'+risk+'</em></button>';
  }).join('')+'</div>':'<p>Use ☆ Shortlist on a name to save it here. Compare the icons, the wordplay and how each name reads in a listing.</p>');
 document.body.append(sheet);sheet.showModal();
 sheet.onclose=()=>sheet.remove();
 sheet.querySelector('.compareTitle button').onclick=()=>sheet.close();
 sheet.querySelectorAll('[data-choose]').forEach(b=>b.onclick=()=>{
  const i=+b.dataset.choose;
  sheet.close();
  groupFilter=candidateGroups.findIndex(([,members])=>members.includes(i));family=-1;
  previewName(i);nameList(el('guide'),true);
 });
}
function nameList(guide,reveal){
 const families=groupFilter===4?worldFamilies:nameFamilies;
 const top=groupFilter===4?'<option value="-2"'+(family===-2?' selected':'')+'>Six finalists</option>':'';
 const order=[4,0,1,2,3];
 guide.innerHTML='<nav class="nameFilter" aria-label="Name groups">'+order.map(i=>
  '<button data-group="'+i+'" aria-pressed="'+(groupFilter===i)+'">'+candidateGroups[i][0]+'</button>').join('')+'</nav>'+
  (groupFilter===0||groupFilter===4?'<select id="nameFamily" aria-label="Explore name families"><option value="-1">All 50 names</option>'+top+families.map((name,i)=>'<option value="'+i+'"'+(family===i?' selected':'')+'>'+name+' · 10</option>').join('')+'</select>':'')+
  '<div class="choices">'+visibleNames().map(i=>'<button data-name="'+i+'" aria-pressed="'+(i===nameIndex)+'">'+nameCard(i)+brands[i][0]+'<span aria-hidden="true" class="pick"></span></button>').join('')+'</div>';
 for(const b of guide.querySelectorAll('[data-group]'))b.onclick=()=>{
  endDemo();groupFilter=+b.dataset.group;family=-1;
  if(!visibleNames().includes(nameIndex))previewName(visibleNames()[0]);
  nameList(guide,false);
  guide.querySelector('[data-group="'+groupFilter+'"]').focus({preventScroll:true});
 };
 if(el('nameFamily'))el('nameFamily').onchange=e=>{
  endDemo();family=Number(e.target.value);
  if(!visibleNames().includes(nameIndex))previewName(visibleNames()[0]);
  nameList(guide,true);el('nameFamily').focus({preventScroll:true});
 };
 paintNamePreview();
 const target=guide.querySelector('[data-name="'+nameIndex+'"]');
 if(reveal&&target){
  const box=target.parentElement;
  box.scrollTop=target.getBoundingClientRect().top-box.getBoundingClientRect().top-box.clientHeight*.4;
  target.focus({preventScroll:true});
 }
}
function identityReview(context,guide){
 readShortlist();
 context.innerHTML='<div class="eyebrow">Naming studio</div><h1>Name studies</h1><p>We chose <a href="#names-ipeel">iPeel</a> by Tel&#39;Abim Mobile. Revisit the 50 proposals and their case designs.</p>';
 const fresh=['#names-pvp','#names-world','#names-ipeel'].includes(location.hash);
 if(fresh||!nameReviewed)nameIndex=location.hash==='#names-ipeel'?peelIndex:location.hash==='#names-pvp'?28:78;
 groupFilter=candidateGroups.findIndex(([,members])=>members.includes(nameIndex));
 if(fresh||!visibleNames().includes(nameIndex))family=-1;
 if(fresh)history.replaceState(null,'','#names');
 el('phoneName').textContent=brands[nameIndex][0];
 el('launcher').innerHTML=nameCard(nameIndex);
 paintStudioMark();
 nameList(guide,false);
 const chosen=guide.querySelector('[data-name="'+nameIndex+'"]');
 if(chosen)chosen.parentElement.scrollTop=Math.max(0,chosen.getBoundingClientRect().top-chosen.parentElement.getBoundingClientRect().top-48);
}
