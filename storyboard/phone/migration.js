// The walkthrough uses local samples. A browser action cannot pass a Forever check.
function buildReview(context,guide,lab){
 const packets=[
  {
   id:'startup',title:'Startup & docking',icon:'power',
   tryIt:'Unlock the layout with the padlock. Drag the status bar and scroll over it to resize. Tap power to dock, set a different size and wake the phone. In Settings, try Show startup and Peel lock.',
   actions:[['boot','Start phone'],['home','Home']],
   gap:'The new default is 15% smaller in both sizes. Check the brief login buzz, mute and reduced motion. Use /ipeel compact for the older panel and /ipeel phone to return.',
   checks:['Sign in during a queue. Combat and invitations must take priority over startup.',
    'Dock, wake and close at two independent scales. Check keyboard access, reduced motion and a cancelled hold.',
    'Recover via the command and bindings. Keep the saved anchor when another UI manages the minimap.']
  },{
   id:'calls',title:'Calls & maps',icon:'call',
   tryIt:'On Arathi Basin, try INC → Blacksmith → 2-3. Now use Map → Blacksmith → INC → 2-3. Compare both lines in Messages. Switch fields on the Phone tab.',
   actions:[['call','Call'],['map','Map']],
   gap:'In Forever, Call opens on live locations. Left-click a site for battleground chat or right-click for a raid warning. Tap # beside a site if you want to include a count.',
   checks:['Open Call from the phone in combat. Confirm one useful warning with a teammate. Check the layout locked and unlocked.',
    'In Warsong, compare the carrier list with the Map tab. Back, Home and docking must never send.',
    'In Darkspear, find all five locations even if control is unknown. Leave the match and check that the keys disappear.']
  },{
   id:'messages',title:'Team messages',icon:'messages',
   tryIt:'Return Home and try Ally call. Swipe right or use the arrow keys to bring the other preview forward. Open a card and check its read state on Home. Swipe left to dismiss. The call stays in Messages.',
   actions:[['home','Home'],['messages','Messages']],
   gap:'In Forever, Heal and Dispel use SAY. Team messages use instance chat. A local receipt records the attempt. Check delivery on another client.',
   checks:['With a willing teammate, compare one outbound call with one received alert. Reject echoes and unrelated senders.',
    'Check that a new alert preserves a draft and the scroll position. Dismissing it must keep the line.',
    'Verify that silent mode and blocked calls produce no extra sends. Keep private reactions out of team chat.']
  },{
   id:'heat',title:'K.O.s & pickups',icon:'bolt',
   tryIt:'On the Phone tab, start a new game. Use Next tier to reach five and ten. Try Death, then Regen and Berserking. Buff alerts runs a short example with reminders at ten seconds and zero.',
   actions:[['home','Home'],['messages','Messages']],
   gap:'Heat resets on death. With partner texts and K.O. cheers on, every five personal K.O.s in one match earn a photo from your chosen partner, even across deaths. Pickup clocks estimate respawns from your own pickups.',
   checks:['Join late and compare delayed combat events with the scoreboard. Do not replay earlier kills or double-count one credit.',
    'Fill heat at five and peak at ten. Death clears the streak only. Start a second match at zero.',
    'Time personal pickups against actual respawns. For every new K.O., show one private simulation and exclude self and opponents.']
  },{
   id:'partner',title:'Partner texts',icon:'match',
   tryIt:'Open Partner texts in Settings. Replay Hello and pick a portrait. Send a suggestion, type a reply and tap a picture. Compare the two voices, then try Match and Queue tips.',
   actions:[['settings','Settings'],['messages','Messages']],
   gap:'Try 72 starters with two voices. The 16 albums have 352 pictures in all. A private bonus requires more than ten K.O.s and a confirmed zero deaths.',
   checks:['Test 0, 1, 4, 5, 9, 10 and 11 after a death. Photos change at ten and the text intensifies at eleven. Never read a missing score as zero.',
    'Verify one result per completed match, three photos per range without immediate repeats, and the same sender after reload.',
    'After 21 results keep the last 20 per character. Test mute and confirmed clearing. Never whisper or invite.']
  },{
   id:'stats',title:'Stats & EQuestFax',icon:'stats',
   tryIt:'In PvP Stats, tap the ring to see losses. In Trends, compare a zero with a missing K.O. count. Open the full report from Results. Try EQuestFax for reputation charts and forecasts.',
   actions:[['stats','PvP Stats'],['reputation','EQuestFax']],
   gap:'Open the tablet explicitly. Queuing can bring a private tip. Compare the phone with the report and the game, separating character totals, local games, session results and reputation.',
   checks:['Compare all four native counts before and after a game. Losses equal played minus wins, including draws.',
    'Reload after a match. Keep one local result and report unreadable values as unavailable.',
    'Separate honor, PvP rank and faction gains. Check estimates against observed gains and show when provisional.']
  },{
   id:'clock',title:'Clock & sounds',icon:'tone',
   tryIt:'Start a custom timer, record a lap and set a daily alarm. Try muting phone sounds in Settings. Dock the phone and leave the page open for the alert.',
   actions:[['clock','Clock'],['settings','Settings']],
   gap:'iPeel uses the client clock and phone sound settings. Alarms require an open game. Check timing and audio again after a reload.',
   checks:['Verify the four presets and a custom timer across reload. Check pause, resume, lap and reset.',
    'Try a date change, a missed alarm and a repeat. Check that returning to the game does not replay old alerts.',
    'Stop a ringing alarm while docked. Check one sound per gesture, visual alerts while muted and no changes to global volume.']
  },{
   id:'media',title:'KekTok & SpotiFight',icon:'music',
   tryIt:'Swipe through 20 shorts in KekTok and watch one loop. In SpotiFight, turn on Automatic music, try Simulate login and Simulate combat in Settings, then control the mix from Home. Turn off Automatic music when done.',
   actions:[['wartalk','KekTok'],['music','SpotiFight']],
   gap:'The demo plays three bundled tracks. Dungeon shares the Open World track until you import your own in Forever. SpotiFight replaces the game score by default. Its volume control shares the Music channel with WoW and other add-ons.',
   checks:['Open KekTok, check the side controls before touching them and watch the cat move between portals in clip 8.',
    'Enable all four mixes. Check that Boss interrupts Open World or Dungeon, then one Fanfare plays before the zone mix returns. Try a new fight during Fanfare with the phone docked.',
    'Cancel a shared volume change and verify the original setting. Stop SpotiFight and check that other audio keeps playing.']
  },{
   id:'dispatch',title:'Taxi & DoughDash',icon:'taxi',
   tryIt:'On the Phone tab, choose Town map and tap a pin to compare fares. In Taxi, choose Need a ride? to book a mock ride. Cancel it and try Offer a ride.',
   actions:[['taxi','Taxi'],['doughdash','DoughDash']],
   gap:'All locations, fares and menus here are examples. Nothing leaves this page. In Forever, use consenting players for requests and offers.',
   checks:['Compare destinations and fares. Recheck a changed quote before booking.',
    'Verify your location and price before confirming Go live. Check visibility with another player and end the shift.',
    'Compare a DoughDash menu with the mage’s available stock and fee.']
  },{
   id:'match',title:'Match & contacts',icon:'contacts',
   tryIt:'Opt into Match. Browse three pictures, then like a sample profile, send a quick opener and check Contacts. Invite separately. Try a full party or another realm on the Phone tab.',
   actions:[['match','Match'],['contacts','Contacts']],
   gap:'The browser uses sample people. iPeel can share a profile with other iPeel users in eligible groups and guilds. Test only with willing players.',
   checks:['Opt in for one login. Check that saving a mutual contact takes a separate action. None of the four openers may reserve a slot.',
    'Before Invite, recheck eligibility, presence, region, realm, capacity and pending invites. Keep browsing available in a full group.',
    'Test withdrawal and reconnect. Keep guild, WoW, Battle.net and Match sources distinct.']
  },{
   id:'addons',title:'Add-on shortcuts',icon:'dial',
   tryIt:'Compare click, right-click and Shift-click on AtlasLoot. Select 27 sample add-ons on the Phone tab, then swipe through pages of 12.',
   actions:[['library','Page two'],['settings','Settings']],
   gap:'The browser uses sample panels. In Forever, available shortcuts depend on loaded add-ons and the actions they expose.',
   checks:['Test installed, hidden, missing and disabled add-ons. Keep original buttons in place and use a fallback for missing art.',
    'Verify each supported gesture with its owner. Open the external panel when needed. Skip unsupported actions.',
    'Try combat and a failed handoff. Preserve focus and leave other settings unchanged.']
  },{
   id:'camera',title:'Camera & photos',icon:'camera',
   tryIt:'Switch between Selfie and Scenery. Cancel one countdown and finish another. Tap a photo to enlarge it. Reloading clears the practice roll.',
   actions:[['camera','Camera'],['photos','Photos']],
   gap:'WoW saves the full screen to Screenshots. With the game closed, use Camera Roll to import your own shots. A reload alone cannot import a file.',
   checks:['Cancel during countdown and enter combat. Restore the original view and UI every time.',
    'On a deliberate capture, wait for the countdown to disappear. Verify exactly one file in Screenshots.',
    'Compare the time with the saved file. Reload keeps files external. Use Import help and the closed-game desktop picker.']
  },{
   id:'settings',title:'Settings & upgrades',icon:'settings',
   tryIt:'Change the wallpaper. Edit INC, keep both placeholders and save. Reopen Settings after a reload. Compare the saved wording in Call and Map. Scroll down for startup and case previews.',
   actions:[['settings','Settings'],['call','Call']],
   gap:'Browser preferences stay here. iPeel keeps the older saved-variable names for compatibility. Verify an upgrade and a return to the compact view.',
   checks:['Back up a sample profile. Test a clean install, upgrade and rollback. Preserve history, custom words, private audio and key bindings.',
    'Reject blank text and invalid placeholders. Verify all supported languages at compact and large scales.',
    'Check recovery from old commands, client settings and the launcher. Confirm retired controls and telemetry stay inactive in the new design.']
  }
 ];
 context.innerHTML='<div class="eyebrow">iPeel · Tel&#39;Abim Mobile</div><h1>Build plan</h1>'+
  '<p>iPeel '+esc(nativeVersion)+' opens the phone by default in Forever. This demo uses sample data and the earlier battleground dial. Open Apps for BonkBay, ClamCents and The Daily Crit.</p>';
 guide.innerHTML='<label class="buildPicker">Choose a feature<select id="buildSelect"></select></label>'+
  '<div class="buildList" role="group" aria-label="Choose a feature"></div>';
 const list=guide.querySelector('.buildList'),select=guide.querySelector('#buildSelect');
 const compact=matchMedia('(max-width:700px)');
 const items=packets.map((packet,i)=>{
  select.add(new Option(packet.title,packet.id));
  const b=document.createElement('button');
  b.type='button';
  b.dataset.build=packet.id;
  b.setAttribute('aria-controls','buildDetail');
  b.innerHTML=symbol(packet.icon,18)+esc(packet.title)+symbol('next',15);
  b.onclick=()=>choose(i);
  list.append(b);
  return b;
 });
 function preview(key,source){
  if(key==='boot'&&brands[nameIndex][6]){
   startup(source);
   return;
  }
  if(mode!=='open')change('open');
  if(key==='library'){
   openApp('',null,false);
   showDesktop(true);
   el('pageTwo').focus({preventScroll:true});
  }else openApp(key==='home'||key==='boot'?'':key);
  if(compact.matches)el('stage').scrollIntoView({block:'center'});
 }
 function choose(i){
  const packet=packets[i];
  if(!packet)return;
  select.selectedIndex=i;
  items.forEach((item,j)=>item.setAttribute('aria-pressed',String(i===j)));
  const needsGame=ended&&['calls','messages','heat','partner'].includes(packet.id);
  const issues=packet.id==='media'?[[89,'SpotiFight on login'],[90,'KekTok playback']]:
   packet.id==='messages'?[[91,'Unread badge']]:[[53,'View the Forever checklist']];
  const hint=needsGame?'Start a new game':town&&['calls','messages','heat','partner'].includes(packet.id)?'Choose Arathi Basin under Location':packet.id==='calls'&&!hasSignal()?'Turn off Preview no signal':
   packet.id==='calls'&&map!==1?'Switch to Arathi Basin':'';
  lab.innerHTML='<section id="buildDetail" aria-labelledby="buildTitle">'+
   '<div class="eyebrow">Browser walkthrough</div><h2 id="buildTitle" aria-live="polite">'+esc(packet.title)+'</h2>'+
   (hint?'<a href="#home">'+esc(hint)+' on the Phone tab '+symbol('next',16)+'</a>':'')+
   '<p>'+esc(packet.tryIt)+'</p><div class="buildActions"></div>'+
   '<details'+(compact.matches?'':' open')+'><summary>Forever checks</summary>'+
   '<p>'+esc(packet.gap)+'</p><ol>'+packet.checks.map(line=>'<li>'+esc(line)+'</li>').join('')+'</ol>'+
   issues.map(([id,label])=>'<a href="https://github.com/LML-Studio/iPeel/issues/'+id+'">'+label+' #'+id+symbol('next',16)+'</a>').join(' ')+
   '</details></section>';
  const row=lab.querySelector('.buildActions');
  for(const [key,label] of packet.actions){
   const action=document.createElement('button');
   action.type='button';
   action.dataset.try=key;
   action.textContent=label;
   action.onclick=()=>preview(key,action);
   row.append(action);
  }
 }
 select.onchange=()=>choose(select.selectedIndex);
 choose(0);
}
