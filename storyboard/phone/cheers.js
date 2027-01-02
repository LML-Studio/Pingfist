// Sample player and opponents belong only to this preview. Keep the last 32
// dispatches in the tab, independent of Messages and the partner album.
const kudos=(()=>{
 const cases=[],limit=32;
 const fieldLines=[
  'Warsong patrol, book the suspect for grand theft life. The flag gets its own lawyer.',
  'Basin patrol, another unlawful eviction. A graveyard does not count as new housing.',
  'Island patrol, charge the suspect with piracy. No, a parrot is not required.',
  'Valley patrol, file this one as a cold case. Bring a shovel and two coats.'
 ];
 const lines=[
  'All units, one count of grand theft life. Send the spirit healer a coffee.',
  'Book the suspect for a hit and run. If they walk back, make it a hit and stroll.',
  'Dispatch to all guards, one unlawful soul removal. Check the lost and found.',
  'One more express trip to the graveyard. Check the suspect for a taxi permit.',
  'All units, a health bar has gone missing. Last seen getting shorter.',
  'Put out a warrant for disturbing the peace. Yes, even in a battleground.',
  'One count of reckless adventuring. Fine payable in gold, silver or apologies.',
  'Patrol, take a statement from the ghost. Bring someone who speaks Spirit.',
  'Send backup. One more customer for the spirit healer and no tip in sight.',
  'Watch for the suspect. We need a sketch before the next gear upgrade.',
  'One count of illegal fast travel. The passenger did not request a graveyard.',
  'Guards, open a case for aggravated PvP. Please stop rolling on the evidence.'
 ];
 const opponents=['Level 60 Rogue','Level 59 Hunter','Level 60 Warrior',null,
  'Level 58 Mage','Level 60 Druid','Warlock',null];
 const bars=[6,10,18,8,5,14,28,42,20,9,6,10,14,8,16,30,48,36,16,9,5,9,17,30,22,9,12,20,8,6,16,38,46,24,14,20,8,14,6,10,5];
 let serial=0,floor=0,selected=null;
 function start(baseline){
  // Entering an ongoing match must never fabricate the earlier cases.
  floor=baseline;
 }
 function gain(ko,batch=false){
  if(town||ended||!Number.isSafeInteger(ko)||ko<=floor||ko>9999)return;
  floor=ko;
  const id=++serial,victim=opponents[(id-1)%opponents.length];
  const source=victim?'Direct':id%8?'Scoreboard':'Statistics';
  const line=id%4===1?fieldLines[map]:lines[(id-1+Math.floor(id/4))%lines.length];
  cases.unshift({id,ko,map,source,victim,line,time:Date.now()});
  if(cases.length>limit)cases.pop();
  if(ko%5===0&&romance.prefs.cheers)romance.milestone(ko);
  if(!batch&&el('guardRadio'))paint(true);
 }
 let dialTimer;
 function hide(){
  clearInterval(dialTimer);
  phoneSounds.stopScan();
  el('guardRadio')?.classList.remove('receiving');
 }
 function scene(i){
  return '<img alt="" src="'+cityArt('Atlas/'+['WSG6','AB3','DS1','AV10'][i])+'">';
 }
 function paint(incoming=false){
  const root=el('guardRadio'),count=cases.length;
  const active=document.activeElement?.dataset.radio;
  if(!cases.includes(selected))selected=null;
  const row=selected||cases[0],i=cases.indexOf(row);
  const wave=bars.map((h,j)=>'<i style="height:'+(row?h:9+h)+'px;animation-delay:-'+(j*137)+'ms;--period:'+(520+j*47%470)+'ms"></i>').join('');
  root.classList.toggle('tuning',!row);
  root.classList.toggle('receiving',incoming&&!selected&&!reducedMotion());
  root.querySelector('.grDial').innerHTML='<b>'+(row?(selected?'PLAYBACK':'LAST DISPATCH'):'STANDBY')+
   '</b><span>'+(row?'#'+row.id+' &nbsp; '+clock(row.time):'AZEROTH')+'</span><div aria-hidden="true">'+wave+'</div>'+
   (row?'':'<section class="grBands"><div>'+maps.map((_,j)=>'<small>CH 0'+(j+1)+'</small>').join('')+
    '</div><strong>'+esc(maps[0])+'</strong></section>');
  root.querySelector('.grCase').innerHTML=row?
   '<div class="grScene">'+scene(row.map)+'<b>Crime scene</b><h3>'+maps[row.map]+'</h3>'+
    '<span>Killing blow '+row.ko+' / '+row.source+'</span></div>'+
   '<dl><div><dt>Wanted</dt><dd>You, Level 60 Priest</dd></div><div><dt>Victim</dt><dd>'+(row.victim||'Unidentified')+'</dd></div></dl>'+
   '<div class="grCall"><b>Guard dispatch</b><p>'+row.line+'</p></div>':
   '<div class="grIdle"><h3>All quiet on the air</h3><p>Your next personal killing blow opens a case.<br>Try K.O. +1 in a sample battleground.</p>'+
    '<small>Only you can see these reports.</small></div>';
  const nav=root.querySelector('nav');
  nav.hidden=!row;
  root.querySelector('[data-radio=older]').disabled=i+1>=count;
  root.querySelector('[data-radio=latest]').disabled=root.querySelector('[data-radio=newer]').disabled=i<1;
  nav.querySelector('small').textContent=row?(i+1)+' of '+count+' / This session':'';
  if(active){
   const button=nav.querySelector('[data-radio="'+active+'"]');
   (button.disabled?nav.querySelector('button:enabled'):button)?.focus({preventScroll:true});
  }
 }
 function mount(page){
  selected=null;
  page.innerHTML='<section id="guardRadio" aria-label="Guard Radio" tabindex="-1">'+
   '<header><i class="icon icon-radio">'+symbol('radio',48)+'</i><div><h2>Police Scanner</h2>'+
   '<span>Tel\'Abim Mobile</span></div></header>'+
   '<div class="grDial"></div><div class="grCase" role="status" aria-atomic="true"></div>'+
   '<nav aria-label="Browse dispatches"><button data-radio="older">Older</button>'+
   '<button data-radio="latest">Latest</button><button data-radio="newer">Newer</button><small></small></nav></section>';
  el('guardRadio').querySelector('nav').onclick=e=>{
   const key=e.target.dataset.radio;
   if(!key||e.target.disabled)return;
   const i=selected?cases.indexOf(selected):0;
   const next=key==='older'?i+1:key==='newer'?i-1:0;
   selected=next>0?cases[next]:null;
   paint();
  };
  paint();
  const root=el('guardRadio');
  let station=0;
  function tune(){
   if(!root.isConnected||root!==el('guardRadio'))return hide();
   if(document.hidden||!root.getClientRects().length){phoneSounds.stopScan();return}
   const bands=root.querySelector('.grBands');
   if(bands){
    const i=reducedMotion()?0:station%maps.length;
    bands.style.setProperty('--position',(12.5+i*25)+'%');
    bands.querySelector('strong').textContent=maps[i];
    bands.querySelectorAll('small').forEach((s,n)=>s.classList.toggle('tuned',i===n));
   }
   phoneSounds.scan(root);station++;
  }
  tune();
  dialTimer=setInterval(tune,2750);
 }
 return {start,gain,hide,mount};
})();
