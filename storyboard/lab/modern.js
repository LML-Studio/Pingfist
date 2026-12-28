// Volume IV. The phone keeps the same simulator state as the other launchers.
const mobilePaths={
 chat:'<path d="M12 34C12 21 22 13 36 13s24 8 24 21-10 21-24 21a31 31 0 0 1-9-1l-13 6 4-12c-4-4-6-8-6-14Z"/>',
 stats:'<rect x="15" y="35" width="11" height="20" rx="4" opacity=".75"/><rect x="31" y="25" width="11" height="30" rx="4" opacity=".88"/><rect x="47" y="13" width="11" height="42" rx="4"/>',
 rep:'<path d="M36 9c6 5 13 8 22 9v16c0 13-7 21-22 29-15-8-22-16-22-29V18c9-1 16-4 22-9Zm0 11-4 10-11 1 8 7-2 11 9-6 9 6-2-11 8-7-11-1Z" fill-rule="evenodd"/>',
 settings:'<g transform="translate(36 36)">'+Array.from({length:12},(_,i)=>'<rect transform="rotate('+30*i+')" x="-3.3" y="-26" width="6.6" height="11" rx="2"/>').join('')+'<circle r="17" fill="none" stroke="currentColor" stroke-width="8"/><circle r="7.3" fill="none" stroke="currentColor" stroke-width="3.6"/></g>'
};
function mobileIcon(key,size=58,shape='squircle'){
 return '<span aria-hidden="true" style="--appSize:'+size+'px" class="osIcon os-'+shape+' os-'+key+'"><svg viewBox="0 0 72 72" width="'+size+'" height="'+size+'" fill="currentColor">'+mobilePaths[key]+'</svg></span>';
}
function realPhone(n,p,theme,mode,screen,_,paint,chips,colors,now){
 const {btn,ico}=p,docked=mode==='dock';
 p.appIcon=mobileIcon;
 p.clock=phTime(now.getTime()).at;
 p.day=now.toLocaleDateString('en-US',{weekday:'short',month:'short',day:'numeric'});
 const time='<time>'+p.clock+'</time>';
 const signal='<svg width="20" height="14" viewBox="0 0 20 14" fill="currentColor" aria-hidden="true">'+[5,8,11,14].map((h,i)=>'<rect x="'+(i*5)+'" y="'+(14-h)+'" width="3.5" height="'+h+'" rx="1"/>').join('')+'</svg>';
 const wifi='<svg width="18" height="16" viewBox="0 0 18 16" fill="currentColor" aria-hidden="true"><path d="M0 5Q9-3 18 5L16 7Q9 1 2 7ZM3.3 8.5Q9 3.5 14.7 8.5L12.8 10.7Q9 7.5 5.2 10.7ZM6.4 12Q9 9.6 11.6 12L9 15Z"/></svg>';
 const battery='<svg width="27" height="14" viewBox="0 0 27 14" fill="currentColor" aria-hidden="true"><rect x=".75" y=".75" width="23" height="12.5" fill="none" stroke="currentColor" stroke-width="1.5" opacity=".66" rx="4"/><rect x="2.6" y="2.5" width="16.5" height="9" rx="2"/><path d="M25 4.5q3 2.5 0 5Z"/></svg>';
 const top='<div class="osStatus">'+time+'<i></i><span>'+signal+wifi+battery+'</span></div>';
 const controls='<div class="phHardware">'+
   btn('heal','<i><b>+</b></i>','Send Heal call','osKey osHeal')+
   btn('dispel','<i>'+ico('star',16)+'</i>','Send Dispel call','osKey osDispel')+
   btn('power','<i>'+ico('power',14)+'<span></span></i>','Power · Tap to '+(docked?'open':'dock')+' or hold for 3 seconds to close','osKey phPower')+'</div>';
 let body;
 if(n>120)body=quietPhone(n,p,mode,screen,paint);
 else if(docked){
  const messages=p.history.slice(-2).reverse().map(m=>'<span class="osAlert">'+mobileIcon('chat',33)+'<span><b>'+m.who+'</b><small>'+m.at+'</small><span>'+m.text+'</span></span></span>').join('');
  body=btn('open','<span class="osNow">'+p.face(42)+'<span>'+p.allies+' Allies · '+p.foes+' Foes'+p.meter(155,7)+'</span><b>'+p.ko+' K.O.</b></span>'+messages+'<strong>Tap to open</strong>','Open phone','phWake');
 }else{
  const content=screen==='home'?'<div class="phHome">'+paint(p)+'</div>':phPage(btn,screen);
  const action=(key,symbol,title,label)=>btn(key,ico(symbol,23)+'<span>'+title+'</span>',label,'osCall');
  const tray=map===0? action('protect','shield','Protect','Support our flag carrier')+action('efc','flag','Enemy FC','Report enemy flag carrier position'):
     action('sites','route',p.target,'Choose objective · '+full[map][selected])+action('calls','bolt','Call','Calls for '+full[map][selected]);
  body=content+'<div class="phQuick">'+tray+btn('lock',ico('lock',21),'Dock phone','osDock')+'</div>'+
       '<div class="phNav">'+btn('home','<span></span>','Home','osHomeKey')+'</div>';
 }
 return '<div class="phDevice osPhone p'+n+' ph-'+mode+' cut-'+theme.cut+(n>120?' qPhone':'')+(theme.light?' osLight':'')+(screen!=='home'?' osApp':'')+'" style="'+colors+'">'+controls+'<div class="phShell"><div class="phScreen">'+top+body+'<div class="phToast" hidden role="status"></div></div></div><div class="phClocks">'+chips+'</div></div>';
}

function wireStack(){
 const stack=hud.querySelector('.ocStack');
 if(!stack)return;
 let start;
 stack.onpointerdown=e=>{
  if(e.button||!e.isPrimary)return;
  start=[e.clientX,e.clientY];stack.setPointerCapture(e.pointerId);
 };
 stack.onlostpointercapture=stack.onpointercancel=()=>{start=null};
 stack.onpointerup=e=>{
  if(!start)return;
  const x=e.clientX-start[0],y=e.clientY-start[1];start=null;
  const delta=Math.abs(x)>Math.abs(y)?x:y;
  if(Math.abs(delta)<26*scale)return;
  ph.mem.page=step(ph.mem.page||0,delta<0?1:-1,3);refresh();
 };
}

// Update clocks in place so an incoming minute never interrupts a held key,
// a scroll, a message draft or a gesture on the home screen.
function updateHandsetClock(){
 const time=document.querySelector('#hud .osStatus time');
 if(!time||document.hidden)return;
 const now=new Date(),clock=phTime(now.getTime()).at;
 if(time.textContent===clock)return;
 time.textContent=clock;
 const home=document.querySelector('#hud .osPhone .phHome');
 if(!home)return;
 if(id>=120){
  for(const el of home.querySelectorAll('.qTime,.rgClock,.ibClockTime'))el.textContent=clock;
  for(const el of home.querySelectorAll('.qDay,.rgDay,.ibClockDay'))el.textContent=now.toLocaleDateString('en-US',{weekday:'short',month:'short',day:'numeric'});
  return;
 }
 const preview=document.createElement('template');
 preview.innerHTML=phoneCompose(id+1,'',false);
 for(const selector of ['.ocTime','.ocToday small','.ocJournal>span','.hsGlance>div','.hsTime','.hsTop>span','.hsDial','.cmClock','.cmPlace>span','.edDusk']){
  const src=preview.content.querySelector(selector),dest=home.querySelector(selector);
  if(src&&dest&&!dest.querySelector('button'))dest.innerHTML=src.innerHTML;
 }
 const matrix=home.querySelector('.edMatrix');
 if(matrix&&!ph.mem.diff)matrix.replaceWith(preview.content.querySelector('.edMatrix'));
}
setInterval(updateHandsetClock,10000);
