'use strict';
(()=>{
 const sky=(n,copy,theme,f)=>qStudy(n,copy,{cut:'dot',shell:'#8688ba',accent:'#a8baff',radius:50,...theme},p=>'<div class="vsUnit">'+f(p)+'</div>');
 const now=p=>'<span class="vsTime"><span class="qDay">'+p.day+'</span><time class="qTime">'+p.clock+'</time></span>';
 const stat=p=>'<span class="vsStreak"><b>'+p.ko+' K.O.</b><span>'+p.streak+' this life</span>'+p.heat()+'</span>';
 const btn=(p,f,content,label,cls)=>p.btn(f,content,label,'v5Demo '+cls);
 sky(136,['Southpaw','Thumb position','Move the map under your preferred thumb. The four dock icons reverse as a group. Heal and Dispel keep their physical positions.',
 'Tap Mirror dock. Open Map with your left thumb, cancel, then compare with the standard order.',
 'Which hand can reach Protect without brushing Messages?'],
 {wall:'radial-gradient(ellipse at 96% 8%,#ff976b,transparent 47%),linear-gradient(156deg,#933d64,#883c67 38%,#341d5a 38.1%,#5b4797 65%,#261952 65.1%,#16173e)',cut:'island'},p=>
  '<div class="vsSide">'+now(p)+p.face(106)+'</div><div class="vsReach">'+stat(p)+btn(p,()=>{p.mem.southpaw=!p.mem.southpaw},'<svg viewBox="0 0 44 21" width="38" height="23" stroke="currentColor" stroke-width="3.1" fill="none"><path d="M3 11h37M10 3l-8 8 8 8M34 3l8 8-8 8"/></svg><span>'+(p.mem.southpaw?'Standard dock':'Mirror dock')+'</span>','Reverse dock order','vsMirror')+'</div>'+p.apps(50,'round')+p.feed(3));
 sky(137,['Keepsake','Photo wallpaper','A photo from the practice roll can fill your Home screen. Choose a picture behind the clock without leaving Home.',
 'Tap Wallpaper to switch between scenery and the latest practice photo. Take a new selfie, come Home and choose it.',
 'Does the time stay readable over your photos?'],
 {wall:'linear-gradient(#46335d,#db9976 30%,#2e2444 54%)',radius:59,cut:'notch'},p=>{
  const shot=typeof qShots!=='undefined'&&qShots[0];
  const picture=shot&&p.mem.personal?'<img class="vsBackdrop" alt="" src="'+shot.data+'">':'<div class="vsBackdrop'+(p.mem.personal?' vsClose':'')+'"></div>';
  return picture+'<div class="vsShade"></div>'+now(p)+btn(p,()=>{p.mem.personal=!p.mem.personal},p.ico('star',15)+(p.mem.personal?'Use scenery':shot?'Use latest photo':'Wallpaper'),'Switch wallpaper','vsPhoto')+
   '<div class="vsBar">'+p.face(57)+stat(p)+'</div>'+p.apps()+p.feed(2);
 });
 sky(138,['Side Notes','Key labels','See the exact text behind both side keys before you use them. Each preview opens its own editable template.',
 'Choose Preview keys. Edit the Heal template, save, then come Home and compare its preview to the next Heal call.',
 'Are the two physical buttons easier to remember with labels beside them?'],
 {wall:'radial-gradient(ellipse at 120% 34%,#3b637c 0 31%,#5faea9 32% 41%,#c9ecd5 42% 52%,transparent 53%),linear-gradient(163deg,#bde4dc,#e4edcd 41%,#afc5db 42%,#8998c4)',light:true,shell:'#b1d2cd'},p=>{
  const edit=p.mem.keyLabels;
  const keys=['heal','dispel'].map(k=>p.btn(()=>{ph.edit=k;ph.draft=null;phNavigate('settings')},'<b>'+p.ico(k==='heal'?'heart':'star',18)+(k==='heal'?'Heal':'Dispel')+'</b><span>'+phEscape(phCopy(k))+'</span>','Edit '+k+' message','vsKeyLabel')).join('');
  return '<div class="vsLabels">'+now(p)+btn(p,()=>{p.mem.keyLabels=!edit},edit?'Hide previews':'Preview keys','Toggle key previews','vsRead')+'</div>'+
   '<div class="vsBar">'+p.face(72)+stat(p)+'</div>'+(edit?'<div class="vsKeys">'+keys+'</div>'+p.apps(41):p.apps()+p.feed(3))+(edit?p.feed(2):'');
 });
 sky(139,['After Action','Life history','Each death banks one column in your match history. The current life stays gold while the previous five appear in blue.',
 'Open the chart. Try Next tier and Death a few times, then add a new K.O. Notice the gold column start over.',
 'Can you compare the current life with your longest recent streak at a glance?'],
 {wall:'radial-gradient(ellipse at 70% 20%,#2445a0,#0d1a4a 37%,#090c1a 73%)',shell:'#6973a2'},p=>{
  const list=[...(ph.lives||[]),p.streak],max=Math.max(1,...list);
  const bars=list.map((k,j)=>'<span class="'+(j===list.length-1?'current':'')+'"><b>'+k+'</b><i style="height:'+Math.round(k/max*59+2)+'px"></i><small>'+(j===list.length-1?'Now':'-'+(list.length-1-j))+'</small></span>').join('');
  return '<div class="vsSide">'+now(p)+'<div class="vsPortrait">'+p.face(84)+'</div></div>'+
   '<div class="vsRecord">'+stat(p)+btn(p,()=>{p.mem.chart=!p.mem.chart},p.ico('stats',19)+(p.mem.chart?'Hide':'Lives'),'Toggle life history','vsLives')+
   (p.mem.chart?'<div class="vsChart">'+bars+'</div>':'')+'</div>'+p.apps(46,'mono')+p.feed(p.mem.chart?2:3);
 });
 sky(140,['Meet Again','Partner widget','Choose between a compact friend list and recent Duo matches without leaving your home screen. Touch a name to open the conversation.',
 'Tap Friends. Add someone to Friends in Duo and return. Check who is online, then open the conversation to invite them.',
 'Would you use a saved teammate shortcut more than a large notification stack?'],
 {wall:'radial-gradient(ellipse at 13% 9%,#8d617b,transparent 40%),radial-gradient(ellipse at 100% 63%,#7d3b96,transparent 55%),linear-gradient(145deg,#351940,#24163b 50%,#120c22)',cut:'island'},p=>{
  const group=p.mem.friends;
  const people=duoApp.contacts(group).slice(0,4);
  const contacts=people.map(m=>p.btn(()=>{duoApp.open(p,m.i)},m.icon+'<small>'+m.name+'</small><i class="'+(m.online?'online':'')+'"></i>',m.name+' · '+(m.online?'Online':'Offline'),'vsContact')).join('');
  return '<div class="vsSide">'+now(p)+p.face(81)+'</div><div class="vsBar">'+stat(p)+'</div><div class="vsFriends"><div><b>'+ (group?'Friends':'Recent matches')+'</b>'+
    btn(p,()=>{p.mem.friends=!group},group?'Matches':'Friends','Switch between friends and matches','vsChange')+'</div><div class="vsFaces">'+(contacts||p.btn('duo','Open Duo to add a friend','Open Duo','vsAbsent'))+'</div></div>'+p.apps(46)+p.feed(2);
 });
})();
