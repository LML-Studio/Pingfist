// Four app routes remain available while the home widgets change state.
(() => {
 const titles={chat:'Team chat',stats:'PvP stats',rep:'Reputation',settings:'Settings'};
 const icon=(p,key,size,shape='round')=>
   `<span class="hsIcon">${p.appIcon(key,size,shape)}${key==='chat'&&p.unread?`<span class="hsBadge">${p.unread}</span>`:''}</span>`;
 const launch=(p,key,size=60,shape)=>p.btn(key,`${icon(p,key,size,shape)}<span>${titles[key]}</span>`,titles[key],'hsLaunch');
 const row=(p,size,shape)=>`<div class="hsApps">${Object.keys(titles).map(key=>launch(p,key,size,shape)).join('')}</div>`;
 const gauge=(p,width='100%',height=10)=>`<span class="hsGauge"><span><span>${p.allies} Allies</span><span>${p.foes} Foes</span></span>${p.meter(width,height)}</span>`;
 const chevron=(degrees=180)=>`<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2.25"><path transform="rotate(${degrees} 12 12)" d="M15 6l-6 6 6 6"/></svg>`;
 const symbol=(d,size=24)=>`<svg aria-hidden="true" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.8"><path d="${d}"/></svg>`;
 const preview=p=>`<span class="hsPreview"><span>${p.lastFrom}<time>${p.history.at(-1).at}</time></span><span>${p.latest}</span></span>`;

 // Twelve scallops form both the shape of the clock and its hour markers.
 const point=(deg,r)=>[Math.sin(Math.PI*deg/180)*r,-Math.cos(Math.PI*deg/180)*r].map(value=>value.toFixed(2)).join(' ');
 const scallops=Array.from({length:12},(_,i)=>{
   const d=i*30;
   return `C${point(d-10,103)} ${point(d+10,103)} ${point(d+13,95)} Q${point(d+15,93)} ${point(d+17,95)}`;
 }).join('');
 function dial(clock){
   const [hour,minute]=clock.split(':').map(Number);
   const indices=Array.from({length:12},(_,i)=>`<circle transform="rotate(${i*30})" cy="-82" r="${i%3?1.7:3}"/>`).join('');
   return `<svg viewBox="-100 -100 200 200" aria-hidden="true" class="hsDial">
    <path fill="var(--hsCream)" d="M${point(-13,95)} ${scallops}Z"/>
    <g fill="currentColor">${indices}</g>
    <g stroke-linecap="round" fill="none">
     <path d="M0 0V-44" transform="rotate(${hour*30+minute/2})" stroke="currentColor" stroke-width="16"/>
     <path d="M0 0V-70" transform="rotate(${minute*6})" stroke="#986004" stroke-width="7"/>
    </g><circle r="3.5" fill="var(--hsCream)"/>
   </svg>`;
 }
 phoneStudy(106,['Dayflower','Call clock',
  'Turn the flower clock over to read the last ally call and its time. Your own replies leave that call in place.',
  'Tap Last ally call, send Heal and return Home. Check the sender, then try Ally call and tap Clock to return to the dial.',
  'Is the last call from a teammate more useful here than the last message you sent?'],
 {shell:'#af9ebd',accent:'#ffe395',radius:53,cut:'dot',light:true,
  wall:'radial-gradient(ellipse at 98% 33%,#b09ae6 5%,transparent 59%),linear-gradient(130deg,#e8e0ff 8%,#cebaf7 53%,#f7eafa 90%)'},p=>{
   const open=p.mem.calls,ally=p.lastAlly;
   const iris=Array.from({length:18},(_,i)=>`<i style="--hsAngle:${i*20}deg;--hsPetal:${(i%3)*.08+.84}"></i>`).join('');
   const call=ally?`<span class="hsCaller">${p.ico('ally',23)}${ally.who}<time>${ally.at}</time></span><span class="hsWords">${ally.text}</span>`:'No recent ally calls';
   return `<div class="hsHome hsDay">
    <div class="hsIris" aria-hidden="true">${iris}</div>
    <div class="hsGlance"><div>${p.day}<span>${p.bg}</span></div><span class="hsDayMe">${p.face(64)}<span>K.O. <b>${p.ko}</b></span></span></div>
    ${p.btn(()=>{p.mem.calls=!open},`${open?`<span class="hsCallFace">${call}</span>`:dial(p.clock)}<span class="hsTurn">${open?'Clock':'Last ally call'}${chevron(open?0:180)}</span>`,
      open?'Show clock':`Clock at ${p.clock}. Show last ally call`,`hsFlower v4Demo${open?' hsTurned':''}`)}
    <div class="hsNear">${p.ico('ally',24)}<span>Nearby</span>${gauge(p)}</div>
    ${row(p,60,'mono')}
   </div>`;
 });

 phoneStudy(107,['Afterglow','One hand',
  'Move the live chat, your pressure gauge and three apps into the lower right corner with one tap.',
  'Tap One hand. Open Team chat, return Home and tap Full width. Compare the distance to the farthest app.',
  'Can you reach the launcher with your right thumb while the quick calls stay in place?'],
 {shell:'#6d7693',accent:'#95daff',radius:35,cut:'dot',light:false,
  wall:'radial-gradient(ellipse at 95% 35%,#6348a3 0%,transparent 51%),linear-gradient(155deg,#141733 8%,#242e60 48%,#0b0e21 78%)'},p=>{
   const right=p.mem.right;
   const hand=symbol(right?'M4 10V4h6M4 4l7 7m9 3v6h-6m6 0-7-7':'M10 4v6H4m6 0L3 3m17 11h-6v6m0-6 7 7',28);
   return `<div class="hsHome hsNight${right?' hsRight':''}">
    <div class="hsHalo" aria-hidden="true"><i></i><i></i><i></i></div>
    <div class="hsTime"><time>${p.clock}</time><span>${p.day}</span></div>
    <div class="hsPanel">
     <div class="hsLive">${p.face(right?60:76)}<div><div><span>${p.bg}</span><span>K.O. <b>${p.ko}</b></span></div>${gauge(p)}</div></div>
     ${p.btn('chat',icon(p,'chat',48)+preview(p),'Team chat','hsChat')}
     <div class="hsApps">${['stats','rep','settings'].map(key=>launch(p,key,right?52:60)).join('')}
      ${p.btn(()=>{p.mem.right=!right},`<span class="hsReach">${hand}</span><span>${right?'Full width':'One hand'}</span>`,right?'Restore full width':'One hand for the right thumb','hsLaunch v4Demo')}
     </div>
    </div>
   </div>`;
 });

 function marks(total){
  return Array.from({length:total},()=>'<i></i>').join('');
 }
 phoneStudy(108,['Sorbet','Head count',
  'A nearby widget can show proportions or individual players. Count round marks for allies and diamonds for foes.',
  'Tap Count players and change Pressure. Check both groups of marks against their totals, then tap Show balance.',
  'When numbers are uneven, which view tells you how many more players are on one side?'],
 {shell:'#d8b7be',accent:'#ffc3d8',radius:52,cut:'corner',light:true,
  wall:'radial-gradient(ellipse at 0% 32%,#ffd2bb,transparent 51%),radial-gradient(ellipse at 100% 63%,#ffbdcc,transparent 63%),linear-gradient(150deg,#ffead9,#ffe6ed 48%,#ead6fc 92%)'},p=>{
   const count=!!p.mem.count;
   const label=count?'Show balance':'Count players';
   const numbers=`<span class="hsSides"><span><b>${p.allies}</b> Allies</span><span><b>${p.foes}</b> Foes</span></span>`;
   const view=count?`<span class="hsMarks" aria-hidden="true"><span>${marks(p.allies)}</span><span>${marks(p.foes)}</span></span>`:p.meter('100%',19);
   const tile=(key,title,value,cls)=>p.btn(key,`<span>${icon(p,key,46)}${title}</span><b>${value}</b>`,titles[key],'hsTile '+cls);
   return `<div class="hsHome hsSorbet">
    <div class="hsRibbon" aria-hidden="true"></div>
    <div class="hsTop"><span>${p.day}<b>${p.bg}</b></span>${p.btn('settings',icon(p,'settings',52),'Settings','hsGear')}</div>
    <div class="hsCards">
     <div class="hsSelf">${p.face(100)}<span>K.O. <b>${p.ko}</b></span></div>
     ${tile('stats','PvP stats',p.stat('win')+' won','hsWin')}
     ${p.btn(()=>{p.mem.count=!count},`<span class="hsTitle">Nearby<span>${label}${chevron()}</span></span>${numbers}${view}`,
      `Nearby, ${p.allies} allies and ${p.foes} foes. ${label}`,'hsBalance v4Demo')}
     ${tile('rep','Reputation',p.stat('standing'),'hsStanding')}
     ${p.btn('chat',`<span>${icon(p,'chat',44)}Team chat</span><span class="hsSnippet">${p.latest}</span>`,'Team chat','hsTile hsLatest')}
    </div>
   </div>`;
 });

 // The sky runs behind the status bar. The ridge line and its shadows stay
 // anchored to the same horizon when the player opens the volume controls.
 function landscape(){
  const trees=Array.from({length:48},(_,i)=>{
   const x=i*9-8,h=6+(i*37)%31;
   const y=188+Math.min(x*.39,(400-x)*.53);
   return `<path transform="translate(${x},${y}) scale(${h/30})" d="M0 -30l-5 15h2l-5 11h3l-6 12h22l-6-12h3l-5-11h2Z"/>`;
  }).join('');
  return `<svg class="hsDawn" viewBox="0 0 400 300" fill="none" aria-hidden="true">
   <circle cx="298" cy="105" r="58" fill="#fff6ea" opacity=".17"/>
   <circle cx="298" cy="105" r="41" fill="#fff8d9"/>
   <path fill="#daa4b2" d="M0 154 48 130 104 136 163 102 188 111 206 99 248 122 271 120 315 141 400 83V260H0Z"/>
   <path fill="#a886af" d="M0 142 30 133 64 138 106 116 120 118 161 91 173 97 183 98 242 153 268 132 311 146 367 110 400 138V265H0Z"/>
   <path fill="#ffe0d3" d="m64 138 42-22 14 2 41-27-12 16-19 12 5 2-32 14 9-10-6-2Zm97-47 12 6 10 1 24 22-27-16-4 7Zm150 55 56-36-9 14-11 4-8 10-10-2Z"/>
   <path fill="#766c9f" d="M0 83 35 111 63 115 99 141 126 151 179 125 224 155 248 166 294 146 314 150 369 124 400 98V261H0Z"/>
   <path fill="#e7bbc8" d="M0 83 35 111 63 115 99 141 63 123 57 127 25 113 15 115ZM126 151 179 125 169 139 176 138 152 153 152 146Z"/>
   <path fill="#4f557f" d="M0 132 70 164 112 174 159 160 188 175 242 193 291 163 332 167 400 120V267H0Z"/>
   <path fill="#353e67" d="M0 158Q121 183 195 225Q300 182 400 153V279H0Z"/>
   <g fill="#1b2749">${trees}<path d="M0 180 230 270 400 180V300H0Z"/></g>
   <path d="M69 67q6-1 10 4 2-6 10-7M101 53q4-2 7 2 2-4 6-5M118 69q4-1 6 2 1-3 5-4" stroke="#56496f" stroke-width="1.5" stroke-linecap="round"/>
  </svg>`;
 }
 // Keep the live slider mounted throughout a drag. Commit and sample only when
 // the browser reports a completed change, just like the Settings slider.
 const silent=symbol('M3 9h4l6-5v16l-6-5H3Zm14 0 5 6m0-6-5 6');
 const levelLabel=(volume,open)=>`Call sound at ${volume}%. ${open?'Hide':'Show'} volume controls`;
 const surface=document.getElementById('hud');
 surface.addEventListener('input',event=>{
   const range=event.target;
   if(!range.matches('.hsIce input.hsLevel'))return;
   phVol=range.valueAsNumber;
   range.style.setProperty('--hsVolume',phVol+'%');
   range.setAttribute('aria-valuetext',phVol+'%');
   const toggle=range.closest('.hsAudio').querySelector('.hsToggle');
   toggle.querySelector('b').textContent=phVol+'%';
   toggle.querySelector('svg').outerHTML=phVol?phIcon('speaker',24):silent;
   toggle.title=levelLabel(phVol,true);
   toggle.setAttribute('aria-label',toggle.title);
 });
 surface.addEventListener('change',event=>{
   if(!event.target.matches('.hsIce input.hsLevel'))return;
   phSave();
   phBeep();
 });
 phoneStudy(109,['Icefall','Alert volume',
  'Set the notification volume directly on Home. The slider and Settings share the same level.',
  'Open Call sound. Drag the slider, then use the arrow keys for 1% steps. Check the same level in Settings.',
  'Can you hear the call clearly at the lowest comfortable setting?'],
 {shell:'#96afca',accent:'#aedaff',radius:38,cut:'dot',light:false,
  wall:'radial-gradient(ellipse 58% 14% at 80% 21%,#ffeda693,transparent 90%),linear-gradient(#253c73,#745c80 13%,#f1a4b7 19%,#ffcb8f 23%,#e8b1bd 28%,#1b2749 38% 51%,#0b142e 90%)'},p=>{
   const sound=!!p.mem.sound;
   const key=more=>p.btn(more?'louder':'quieter',symbol(more?'M5 12h14M12 5v14':'M5 12h14'),(more?'Raise':'Lower')+' volume by 10 percentage points','hsStep');
   const level=`<input type="range" class="hsLevel" min="0" max="100" step="1" value="${p.volume}" style="--hsVolume:${p.volume}%" aria-label="Notification volume" aria-valuetext="${p.volume}%">`;
   return `<div class="hsHome hsIce">
    ${landscape()}
    <div class="hsSummit"><b>${p.bg}</b><span>${p.day}</span></div>
    <div class="hsLake">
     <div class="hsAtLake">${p.face(76)}<span>Nearby${gauge(p)}</span><span>K.O.<b>${p.ko}</b></span></div>
     <div class="hsAudio">
      ${p.btn(()=>{p.mem.sound=!sound},`${p.volume?p.ico('speaker',24):silent}<span>Call sound</span><b>${p.volume}%</b>${chevron(sound?90:-90)}`,
       levelLabel(p.volume,sound),'hsToggle v4Demo')}
      ${sound?`<div class="hsMixer">${key(false)}${level}${key(true)}</div>`:''}
     </div>
     ${row(p,56)}
    </div>
   </div>`;
 });

 const palettes=[
  ['Orchid','#de9dff','#af4bdd','#6530ad','#2f1553'],
  ['Frost','#82e7ff','#3b87e9','#464acb','#131e50'],
  ['Peach','#ffd2b7','#ff8767','#db456e','#47152e']
 ];
 function tint(index){
   const [,shine,mid,shade,base]=palettes[index];
   return `--hsShine:${shine};--hsMid:${mid};--hsShade:${shade};--hsBase:${base}`;
 }
 // Only incoming messages can be highlighted. A personal reply should never
 // trigger a warning or hide the most recent teammate's report.
 function alertCard(p,priority){
   const msg=p.lastAlly;
   if(!msg)return '<div class="hsAlert">No recent ally calls</div>';
   const help=/\b(?:help|support|heal|dispel)\b/i.test(msg.text);
   const enemy=/\b(?:enemy|efc|incoming)\b/i.test(msg.text);
   const [style,icon,title]=help?['hsHelp','heart','Help request']:enemy?['hsEnemy','target','Enemy report']:['','chat','Team update'];
   return `<div class="hsAlert ${priority?style:''}">
    ${priority?`<div>${p.ico(icon,21)}${title}</div>`:''}
    <span>${msg.who}<time>${msg.at}</time></span><b>${msg.text}</b>
   </div>`;
 }
 phoneStudy(110,['Velvet','Priority alerts',
  'Give help requests and enemy reports a bold label and higher contrast on Home. Change the wallpaper independently.',
  'Turn on Priority alerts and tap Ally call twice. Try a different wallpaper and compare the two kinds of calls.',
  'Can you distinguish a request for help from an enemy sighting before reading the full message?'],
 {shell:'#706579',accent:'#edbcff',radius:44,cut:'dot',light:false,
  wall:'linear-gradient(#100b23,#351549 57%,#100b23 92%)'},p=>{
   const priority=!!p.mem.priority,choice=p.mem.color||0;
   const folds=Array.from({length:28},(_,i)=>`<i style="--hsTilt:${i*4.3}deg;--hsLength:${280+Math.sin(i*.28)*(i<10?96:150)}px"></i>`).join('');
   const check=symbol('M5 12l5 5 9-10',22);
   const palette=palettes.map(([name],i)=>p.btn(()=>{p.mem.color=i},
    `<span>${i===choice?check:''}</span>${name}`,
    name+' wallpaper'+(i===choice?', selected':''),'hsSwatch',tint(i))).join('');
   return `<div class="hsHome hsVelvet" style="${tint(choice)}">
    <div class="hsFolds" aria-hidden="true">${folds}</div>
    <div class="hsPortrait">
     <div>${p.face(92)}<span>K.O.<b>${p.ko}</b></span></div>
     <span>${p.bg}</span>${gauge(p)}
    </div>
    ${row(p,56,'mono')}
    <div class="hsEdit${priority?' hsPriority':''}">
     ${alertCard(p,priority)}
     ${p.btn(()=>{p.mem.priority=!priority},`${p.ico('bell',22)}Priority alerts<span>${priority?'On':'Off'}</span>`,
      priority?'Turn off priority alerts':'Turn on priority alerts','hsPriorityKey v4Demo')}
     <div class="hsChoices" role="group" aria-label="Wallpaper">${palette}</div>
    </div>
   </div>`;
 });
})();
