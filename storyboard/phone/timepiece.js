// One clock per preview page. The phone replaces #page on every app switch.
// Timers use elapsed time, daily alarms use the local calendar (including DST).
const {initTimepiece,timepieceView}=(()=>{
 const key='pingfist.phone.alarms.1', timerKey='pingfist.phone.timer.1';
 const pad=n=>String(n).padStart(2,'0');
 const duration=ms=>{
  const sec=Math.max(0,Math.ceil(ms/1000));
  return pad(Math.floor(sec/60))+':'+pad(sec%60);
 };
 const elapsed=ms=>{
  const sec=Math.floor(ms/1000), hours=Math.floor(sec/3600);
  return (hours?hours+':':'')+pad(Math.floor(sec/60)%60)+':'+pad(sec%60)+'.'+pad(Math.floor(ms/10)%100);
 };
 const local=t=>pad(t.getHours())+':'+pad(t.getMinutes());
 const day=t=>t.getFullYear()+'-'+pad(t.getMonth()+1)+'-'+pad(t.getDate());
 const valid=time=>typeof time==='string'&&/^([01]\d|2[0-3]):[0-5]\d$/.test(time);
 function dateAt(time,now,extra=0){
  const [h,m]=time.split(':').map(Number);
  return new Date(now.getFullYear(),now.getMonth(),now.getDate()+extra,h,m);
 }
 function nextAt(alarm,now){
  const today=dateAt(alarm.time,now);
  return today>now&&alarm.last!==day(now)?today:dateAt(alarm.time,now,1);
 }
 // The wall clock can move backwards. Elapsed clocks must still move forwards.
 let lastWall=Date.now(), lastTick=performance.now(), offset=0;
 function instant(){
  const wall=Date.now(), tick=performance.now();
  const wallStep=wall-lastWall, steadyStep=tick-lastTick;
  // Some browsers pause the monotonic clock while asleep. Rebase after a
  // jump so correcting the wall clock later can never freeze the stopwatch.
  if(Math.abs(wallStep-steadyStep)>100){
   offset+=Math.max(wallStep,steadyStep);
   lastTick=tick;lastWall=wall;
   return offset;
  }
  return offset+steadyStep;
 }
 let root,notice,noticeLines=[],tab='timer',noticeTimer;
 let alarms=[],localSaved=true,alarmDraft='',reason='',edit=false;
 let period=300000,left=period,deadline=null,paused=false;
 let watch=0,running=null,laps=[],clockInterval;
 const remaining=()=>deadline===null?left:Math.max(0,deadline-instant());
 const reading=()=>watch+(running===null?0:instant()-running);
 const $=s=>root.querySelector(s);
 function syncSession(){
  try{
   if(deadline===null&&!paused)sessionStorage.removeItem(timerKey);
   else{
    const ms=remaining();
    sessionStorage.setItem(timerKey,JSON.stringify({period,left:ms,until:paused?null:Date.now()+ms}));
   }
  }catch{/* The timer still runs for this visit. */}
 }
 function save(){
  try{localStorage.setItem(key,JSON.stringify(alarms));localSaved=true}catch{localSaved=false}
 }
 function loadAlarms(){
  try{
   const list=JSON.parse(localStorage.getItem(key)||'[]');
   if(!Array.isArray(list))return;
   const seen=new Set();
   alarms=list.filter(a=>a&&valid(a.time)&&!seen.has(a.time)&&seen.add(a.time)).map(a=>({
    time:a.time,enabled:a.enabled===true,last:typeof a.last==='string'?a.last:''
   }));
  }catch{localSaved=false}
 }
 function recover(){
  loadAlarms();
  try{
   const item=JSON.parse(sessionStorage.getItem(timerKey));
   if(item&&Number.isInteger(item.period)&&item.period>=1000&&item.period<=5999000&&
     Number.isFinite(item.left)&&item.left>=0&&item.left<=item.period&&(item.until===null||Number.isFinite(item.until))){
    period=item.period;paused=item.until===null;left=item.left;
    if(!paused)deadline=instant()+Math.max(0,Math.min(left,item.until-Date.now()));
   }
  }catch{/* Storage can be unavailable on local files. */}
 }
 const paths={
  timer:'M9 2h6m-3 0v3m7 2 2-2 M12 9v5l3 1 M21 14a9 9 0 1 1-18 0 9 9 0 1 1 18 0Z',
  stopwatch:'M3 10A9 9 0 1 1 6 19 M12 3V1m0 12 4-5 M1 13h6m-5 3h4',
  alarms:'M4 14a8 8 0 1 1 16 0 8 8 0 1 1-16 0Z M12 10v4l3 2 M7 2 2 6m15-4 5 4M6 20l-2 2m14-2 2 2',
  remove:'M3 6h18m-12 0V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7',
  chime:'M12 3a6 6 0 0 0-6 6c0 6-3 6-3 8h18c0-2-3-2-3-8a6 6 0 0 0-6-6Z M10 21q2 2 4 0'
 };
 const glyph=k=>'<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="'+paths[k]+'"/></svg>';
 function stop(){
  clearTimeout(noticeTimer);
  noticeLines=[];
  if(typeof phoneSounds!=='undefined')phoneSounds.stopRing();
  notice.close();
 }
 function ring(lines){
  noticeLines=[...new Set(noticeLines.concat(lines))];
  notice.querySelector('strong').textContent=noticeLines.join(' · ');
  if(!notice.open)notice.showModal();
  if(typeof phoneSounds!=='undefined')phoneSounds.ring();
  clearTimeout(noticeTimer);
  noticeTimer=setTimeout(()=>{if(typeof phoneSounds!=='undefined')phoneSounds.stopRing()},60000);
 }
 // Catch a sleeping tab on its next tick. Never replay yesterday's missed
 // alarms on page load, or fire a second time for a repeated hour.
 let previous=Date.now();
 function check(){
  const now=new Date(), lines=[];
  if(deadline!==null&&remaining()<=0){
   deadline=null;left=period;syncSession();
   lines.push(duration(period)+' timer finished');
   if(root?.isConnected&&tab==='timer')paint();
  }
  let changed=false;
  for(const a of alarms){
   if(!a.enabled)continue;
   let when=dateAt(a.time,now);
   if(when>now)when=dateAt(a.time,now,-1);
   if(+when>previous&&a.last!==day(when)){
    a.last=day(when);changed=true;
    lines.push(a.time+' alarm');
   }
  }
  previous=+now;
  if(changed)save();
  if(lines.length)ring(lines);
  if(root?.isConnected)refresh();
 }
 function initTimepiece(){
  if(notice)return;
  previous=Date.now();recover();
  notice=document.createElement('dialog');
  notice.id='timepieceAlert';
  notice.setAttribute('aria-labelledby','tpAlertLine');
  notice.innerHTML=glyph('chime')+'<span>Clock</span><strong id="tpAlertLine" aria-live="assertive"></strong><button data-tp="stop" autofocus>Stop</button>';
  notice.querySelector('button').onclick=stop;
  notice.oncancel=e=>{e.preventDefault();stop()};
  notice.onkeydown=e=>{if(e.key==='Escape'){e.preventDefault();e.stopPropagation();stop()}};
  document.body.append(notice);
  window.addEventListener('storage',e=>{
   if(e.key===key||e.key===null){
    loadAlarms();if(root?.isConnected&&tab==='alarms')paint();
   }
  });
  document.addEventListener('visibilitychange',check);
  window.addEventListener('pageshow',check);
  window.addEventListener('pagehide',syncSession);
  setInterval(check,250);
  check();
 }
 const action=(k,text,strong=false)=>'<button data-tp="'+k+'"'+(strong?' class="tpPrimary"':'')+'>'+text+'</button>';
 const ticks=Array.from({length:60},(_,i)=>'<path transform="rotate('+(i*6)+' 135 135)" d="M135 19v'+(i%5?4:9)+'" stroke-width="'+(i%5?1.4:2.5)+'"/>').join('');
 function timerView(){
  const active=deadline!==null||paused;
  const preset=[5,10,15,20].map(m=>'<button data-tp-preset="'+m+'" aria-pressed="'+(period===m*60000)+'">'+m+' min</button>').join('');
  const fields=duration(period).split(':').map((n,i)=>'<label><input id="'+(i?'tpSeconds':'tpMinutes')+'" inputmode="numeric" autocomplete="off" type="text" maxlength="2" value="'+n+'">'+(i?'sec':'min')+'</label>');
  return '<div class="tpTimer"><div class="tpFace"><svg viewBox="0 0 270 270" aria-hidden="true"><circle cx="135" cy="135" r="128" class="tpTrack"/><circle cx="135" cy="135" r="128" class="tpArc" pathLength="1" stroke-dasharray="1" transform="rotate(-90 135 135)"/><g>'+ticks+'</g></svg>'+
   (edit?'<div class="tpEyebrow">Custom timer</div><div class="tpFields">'+fields.join('<span>:</span>')+'</div><small id="tpHelp" role="status">Up to 99 min 59 sec</small>':
    '<div class="tpEyebrow">'+(paused?'Paused':active?'Remaining':'Duration')+'</div><div class="tpDisplay" role="timer"></div>'+
    (active?'<small class="tpFinish"></small>':'<button data-tp="edit">Custom time</button>'))+
   '</div>'+(active?'<div class="tpDetails">'+glyph('chime')+' '+duration(period)+' timer</div>':'<div class="tpPresets">'+preset+'</div>')+
   '<div class="tpActions">'+(active?action('cancel','Cancel')+(paused?action('resume','Resume',true):action('pause','Pause',true)):(edit?action('cancel','Cancel'):'')+action('start','Start',true))+'</div></div>';
 }
 function watchView(){
  const entries=laps.map((value,i)=>'<li><b>Lap '+pad(i+1)+'</b><span>'+elapsed(value-(laps[i-1]||0))+'</span><span>'+elapsed(value)+'</span></li>').reverse();
  return '<div class="tpWatch"><div class="tpEyebrow">'+(running===null?(watch?'Paused':'Stopwatch'):'Running')+'</div><div class="tpDisplay" role="timer"></div><div class="tpActions">'+
   (running===null?(watch||laps.length?action('reset','Reset'):'')+action(watch||laps.length?'resume':'start',watch||laps.length?'Resume':'Start',true):action('lap','Lap')+action('pause','Pause',true))+'</div>'+
   '<div class="tpHead"><span>Laps</span><span>Split</span><span>Total</span></div>'+
   (entries.length?'<ol aria-label="Recorded laps">'+entries.join('')+'</ol>':'<div class="tpQuiet">'+glyph('stopwatch')+'Tap Lap while running to record a split.</div>')+'</div>';
 }
 function alarmView(){
  const items=alarms.map(a=>'<li><span>'+a.time+'</span><button role="switch" data-tp-toggle="'+a.time+'" aria-label="Daily alarm at '+a.time+'" aria-checked="'+a.enabled+'"></button><button data-tp-delete="'+a.time+'" aria-label="Delete '+a.time+'">'+glyph('remove')+'</button></li>');
  return '<div class="tpAlarms"><div class="tpEyebrow">Local time</div><div class="tpDisplay"></div><div class="tpNext"></div>'+
   '<form><input id="tpTime" type="time" aria-label="Alarm time" value="'+alarmDraft+'" required><button class="tpPrimary" data-tp="add">Add alarm</button></form>'+
   '<div class="tpHeading">Daily alarms <span role="status">'+reason+'</span></div>'+
   (items.length?'<ul>'+items.join('')+'</ul>':'<div class="tpQuiet">'+glyph('alarms')+'No alarms set</div>')+
   '<p>'+(localSaved?'Saved in this browser.':'Storage unavailable. Alarms last this visit.')+' Keep this page open. Alerts may be delayed in the background.</p></div>';
 }
 function paint(){
  clearInterval(clockInterval);
  root.innerHTML=(tab==='timer'?timerView():tab==='alarms'?alarmView():watchView())+
   '<nav aria-label="Clock screens">'+['timer','stopwatch','alarms'].map(k=>'<button data-tp-tab="'+k+'" aria-pressed="'+(tab===k)+'">'+glyph(k)+k+'</button>').join('')+'</nav>';
  refresh();
  if(tab==='stopwatch'&&running!==null){
   clockInterval=setInterval(()=>{if(root.isConnected)refresh();else clearInterval(clockInterval)},33);
  }
  if(tab==='alarms'){
   $('form').onsubmit=e=>{
    e.preventDefault();check();
    const time=$('#tpTime').value;
    if(!valid(time))return;
    const item=alarms.find(a=>a.time===time);
    if(item)item.enabled=true;else alarms.push({time,enabled:true,last:''});
    alarms.sort((a,b)=>a.time.localeCompare(b.time));
    reason=item?'Already set for '+time:'Added '+time;
    alarmDraft='';save();paint();
    $('[data-tp-toggle="'+time+'"]').focus({preventScroll:false});
   };
   $('#tpTime').oninput=e=>{if(valid(e.target.value))alarmDraft=e.target.value};
  }
  if(edit&&tab==='timer'){
   for(const n of root.querySelectorAll('input')){
    n.onfocus=()=>n.select();
    n.oninput=()=>{n.value=n.value.replace(/\D/g,'')};
    n.onkeydown=e=>{if(e.key==='Enter'){e.preventDefault();$('[data-tp=start]').click()}};
   }
  }
 }
 function refresh(){
  const out=$('.tpDisplay');
  if(!out)return;
  const now=new Date();
  if(tab==='timer'){
   const ms=remaining();
   out.textContent=duration(ms);
   $('.tpArc').style.strokeDashoffset=String(1-ms/period);
   const finish=$('.tpFinish');
   if(finish)finish.textContent=paused?'Ready to resume':'Ends at '+local(new Date(+now+ms));
  }else if(tab==='stopwatch'){
   out.textContent=elapsed(reading());
   out.classList.toggle('tpLong',out.textContent.length>8);
  }else{
   out.textContent=local(now)+':'+pad(now.getSeconds());
   const next=alarms.filter(a=>a.enabled).map(a=>nextAt(a,now)).sort((a,b)=>a-b)[0];
   $('.tpNext').textContent=next?'Next alarm '+(day(now)===day(next)?'today':'tomorrow')+' at '+local(next):'No upcoming alarms';
  }
 }
 function interact(e){
  const b=e.target.closest('button');
  if(!b||b.dataset.tp==='add')return;
  check();
  if(!root.contains(b)||notice.open)return;
  let focus;
  const {tpTab,tpToggle,tpDelete,tpPreset,tp}=b.dataset;
  if(tpTab){
   if(tpTab===tab)return;
   tab=tpTab;reason='';edit=false;focus='[data-tp-tab="'+tab+'"]';
  }else if(tab==='timer'){
   if(tpPreset){period=left=+tpPreset*60000;edit=false;focus='[data-tp-preset="'+tpPreset+'"]'}
   if(tp==='edit'){edit=true;focus='#tpMinutes'}
   if(tp==='start'||tp==='resume'){
    if(edit){
     const m=+$('#tpMinutes').value,s=+$('#tpSeconds').value;
     if(s>59||m*60+s<1){
      $('#tpHelp').textContent=s>59?'Enter 00 to 59 sec':'Enter at least 1 sec';
      $('#tpSeconds').focus();return;
     }
     period=left=(m*60+s)*1000;edit=false;
    }
    deadline=instant()+left;paused=false;focus='[data-tp=pause]';
   }
   if(tp==='pause'){left=remaining();if(!left){check();return}deadline=null;paused=true;focus='[data-tp=resume]'}
   if(tp==='cancel'){deadline=null;left=period;paused=edit=false;focus='[data-tp=start]'}
   syncSession();
  }else if(tab==='stopwatch'){
   if(tp==='start'||tp==='resume'){running=instant();focus='[data-tp=pause]'}
   if(tp==='pause'){watch=reading();running=null;focus='[data-tp=resume]'}
   if(tp==='lap'){laps.push(reading());focus='[data-tp=lap]'}
   if(tp==='reset'){watch=0;laps=[];focus='[data-tp=start]'}
  }else{
   if(tpToggle){
    const a=alarms.find(item=>item.time===tpToggle);
    a.enabled=!a.enabled;focus='[data-tp-toggle="'+a.time+'"]';
    reason=a.time+(a.enabled?' enabled':' disabled');
   }else if(tpDelete){
    alarms=alarms.filter(a=>a.time!==tpDelete);reason='Deleted '+tpDelete;focus='#tpTime';
   }
   save();
  }
  paint();if(focus)$(focus)?.focus();
 }
 function timepieceView(){
  initTimepiece();check();
  root=document.createElement('section');
  root.className='timepiece';root.onclick=interact;
  edit=false;reason='';paint();
  return root;
 }
 return {initTimepiece,timepieceView};
})();
