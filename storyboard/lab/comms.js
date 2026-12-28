// Five ways to keep a team conversation on Home. Only Chat changes read state.
(()=>{
 const apps={chat:'Chat',stats:'PvP stats',rep:'Reputation',settings:'Settings'};
 function launcher(p,size,shape='squircle',label=true){
  return '<div class="cmApps">'+Object.entries(apps).map(([key,name])=>{
   const count=key==='chat'?p.unread:0;
   const icon='<span class="cmIcon">'+p.appIcon(key,size,shape)+(count?'<b>'+count+'</b>':'')+'</span>';
   return p.btn(key,icon+(label?name:''),'Open '+name+(count?', '+count+' unread':''),'cmApp');
  }).join('')+'</div>';
 }
 const avatar=(p,who,size=44)=>'<span class="cmAvatar cm'+who+'" style="--diam:'+size+'px">'+
  (who===p.me?p.face(size):who==='Team'?p.ico('ally',size*.48):who[0])+'</span>';
 const balance=p=>'<div class="cmBalance"><span><b>'+p.allies+'</b> Allies</span><span><b>'+p.foes+'</b> Foes</span>'+
  '<div style="--share:'+100*p.allies/(p.allies+p.foes||1)+'%"></div></div>';
 const profile=p=>'<div class="cmProfile">'+avatar(p,p.me,56)+balance(p)+'<span class="cmKo"><b>'+p.ko+'</b> K.O.</span></div>';
 const jump=(p,m,html,cls)=>p.btn('recall|'+(p.history.length-1-p.history.indexOf(m)),html,'Open '+m.who+' at '+m.at+' in team chat',cls);
 const preview=m=>'<span class="cmPreview"><span><b>'+m.who+'</b><time>'+m.at+'</time></span><span class="cmText">'+m.text+'</span></span>';
 const chevron=(p,dir)=>'<span class="cmArrow cm'+dir+'">'+p.ico('back',18)+'</span>';
 const mark=m=>m.sequence??m.ms;

 phoneStudy(111,['Call Shade','Notifications',
  'One stack holds recent ally calls below the clock. Unfold it to compare the last three, keeping your nearby counts in sight.',
  'Tap the stack, then try Ally call twice. Tap a notification to find that exact message in Chat.',
  'Can you check a burst of calls and still see which side has more people nearby?'],
  {shell:'#716886',accent:'#efceff',radius:56,cut:'island',light:false,
   wall:'radial-gradient(ellipse 115% 64% at 11% 97%,#171a40 47%,#3a4187 67%,#7876d7 75%,#f6c9ff 76%,transparent 76.5%),radial-gradient(ellipse 132% 58% at 124% 69%,#36265f 12%,#724684 49%,#eb989e 72%,#fdd8bc 78%,transparent 78.6%),linear-gradient(153deg,#161530,#625097 35%,#dc8bad 59%,#251731)'},p=>{
   const open=p.mem.unfold;
   const calls=p.history.filter(m=>m.who!==p.me).slice(-3).reverse();
   const title='Team calls';
   const row=m=>avatar(p,m.who)+preview(m);
   const content=open?title+' ('+calls.length+')':calls.length?row(calls[0]):title;
   const action=open?'Collapse':'Expand';
   const count=calls.length===1?'1 call':calls.length+' calls';
   return '<div class="cmHome cmShade'+(open?' cmOpen':'')+'"><div class="cmClock">'+p.day+'<b>'+p.clock+'</b></div>'+
    profile(p)+'<div class="cmStack">'+
    p.btn(()=>{p.mem.unfold=!open},content+'<span class="cmCount">'+(open?'Less':count)+chevron(p,open?'Up':'Down')+'</span>',action+' recent ally notifications','v4Demo cmGroup')+
    (open?calls.map(m=>jump(p,m,row(m),'cmNotice')).join('')||'<div class="cmEmpty">No recent ally calls</div>':'')+
    '</div>'+launcher(p,60,'squircle',false)+'</div>';
  });

 phoneStudy(112,['Inner Circle','Contacts',
  'Choose one teammate to follow. Their newest call stays on Home while the Chat badge counts messages from everyone.',
  'Tap Sable, then try Ally call twice. Compare the result with Lyra. Choose Team to see the newest message from anyone.',
  'Does following one teammate help you keep track of a request when others start calling?'],
  {shell:'#d7a992',accent:'#722655',radius:48,cut:'dot',light:true,
   wall:'radial-gradient(ellipse 88% 53% at 90% 72%,#e883a0,#f7b5be 62%,#ffd8cb 81%,transparent 81.5%),radial-gradient(ellipse 91% 61% at 9% 75%,#ba75bb 12%,#f594a8 67%,#ffb49e 87%,transparent 87.5%),linear-gradient(147deg,#ffeadd,#ffbb8d 46%,#d275ad)'},p=>{
   const senders=[...new Set(p.history.map(m=>m.who).filter(who=>who!==p.me))].sort().reverse();
   if(!senders.length)senders.push(p.me);
   const who=senders.includes(p.mem.follow)?p.mem.follow:'Team';
   const message=p.history.findLast(m=>who==='Team'||m.who===who);
   const heading=who==='Team'?message.who+' in team chat':who===p.me?'Your messages':'Following '+who;
   const contacts=['Team',...senders].map((name,i)=>{
    const selected=who===name;
    const select=()=>{p.mem.follow=selected?'Team':name};
    return p.btn(select,avatar(p,name,72)+name,selected&&i?'Stop following '+name:i?'Follow '+name:'Show team messages',
     'cmContact'+(i===1?' v4Demo':'')+(selected?' cmChosen':''));
   }).join('');
   return '<div class="cmHome cmCircle"><div class="cmPlace">'+p.day+'<b>'+p.bg+'</b></div>'+
    '<div class="cmPeople"><div class="cmContacts">'+contacts+'</div>'+
    jump(p,message,'<span>'+heading+'<time>'+message.at+'</time></span><span class="cmText">'+message.text+'</span>','cmQuote')+
    '</div>'+profile(p)+launcher(p,56,'round')+'</div>';
  });

 phoneStudy(113,['Team Inbox','Unread filter',
  'A compact inbox pairs each message with its sender and time. A filter keeps just unread calls in view.',
  'Tap Unread and add an Ally call. Open Chat, then return Home to check the empty inbox. Tap All to restore the list.',
  'Can you tell a quiet inbox from a quiet battleground?'],
  {shell:'#86a4c0',accent:'#03a0ff',radius:42,cut:'corner',light:true,
   wall:'linear-gradient(128deg,transparent 27%,#e8fdff80 27.2%,transparent 52%),linear-gradient(132deg,transparent 46%,#efedffb5 46.2%,transparent 62%,#cbddff91 62.2%,transparent 89%),linear-gradient(158deg,#e7f9fe,#86c5f2 48%,#8e96eb 98%)'},p=>{
   const unread=p.mem.unreadOnly;
   const messages=p.history.slice().reverse();
   const fresh=messages.filter(m=>m.who!==p.me).slice(0,p.unread);
   const list=(unread?fresh:messages).slice(0,3);
   const row=m=>jump(p,m,(fresh.includes(m)?'<span class="cmDot" aria-label="Unread"></span>':'')+avatar(p,m.who,40)+preview(m)+chevron(p,'Right'),'cmMail');
   return '<div class="cmHome cmInbox">'+launcher(p,56,'round')+
    '<div class="cmList"><div class="cmTitle">Team inbox'+
    p.btn(()=>{p.mem.unreadOnly=!unread},p.ico('chat',18)+(unread?'All':'Unread'),unread?'Show all recent messages':'Show unread messages only','cmFilter v4Demo')+'</div>'+
    (unread?'<div class="cmSummary">'+fresh.length+' unread</div>':'')+
    (list.map(row).join('')||'<div class="cmEmpty">'+p.ico('chat',36)+'All caught up</div>')+
    '</div>'+profile(p)+'</div>';
  });

 phoneStudy(114,['Saved Call','Chat bubbles',
  'Save one message above the conversation so you can find it again while the next calls come in.',
  'Tap the bookmark beside a bubble, then add an Ally call. Tap the saved message to open it in Chat or the bookmark to release it.',
  'Does a separate saved message make an old instruction easy to distinguish from a fresh one?'],
  {shell:'#485674',accent:'#5dd1ff',radius:57,cut:'island',light:false,
   wall:'radial-gradient(ellipse 125% 48% at 14% 81%,#111329,#183466 42%,#3467c3 64%,transparent 65%),radial-gradient(ellipse 85% 62% at 83% 44%,#563aaf 0%,#211e52 77%,transparent 78%),linear-gradient(173deg,#0e162e,#2564b8,#c482d4)'},p=>{
   const saved=p.history.find(m=>mark(m)===p.mem.bookmark);
   const recent=p.history.filter(m=>m!==saved).slice(saved?-2:-3);
   function bubble(m,keep){
    const glyph='<svg aria-hidden="true" viewBox="0 0 24 24" width="23" height="23" stroke="currentColor" fill="'+(keep?'currentColor':'none')+'" stroke-width="1.8" stroke-linejoin="round"><path d="M6 3h12a1 1 0 0 1 1 1v17l-7-5-7 5V4a1 1 0 0 1 1-1z"/></svg>';
    const main=keep||(!saved&&m===recent.at(-1));
    const title=keep?'Release saved message':'Save '+m.who+' at '+m.at+' on Home';
    const controls=p.btn(()=>{p.mem.bookmark=keep?null:mark(m)},glyph,title,'cmBookmark'+(main?' v4Demo':''));
    return '<div class="cmTalk'+(keep?' cmKept':m.who===p.me?' cmMine':'')+'">'+
     jump(p,m,'<span>'+(keep?'Saved &middot; ':'')+m.who+' &nbsp; '+m.at+'</span><span class="cmText">'+m.text+'</span>','cmBubble')+controls+'</div>';
   }
   // Register buttons in thread order to keep keyboard focus on the same bookmark.
   const bubbles=new Map();
   for(const m of p.history)if(m===saved||recent.includes(m))bubbles.set(m,bubble(m,m===saved));
   return '<div class="cmHome cmSaved">'+profile(p)+'<div class="cmThread"><div class="cmHeading">'+p.ico('chat',22)+' Team chat</div>'+
    (bubbles.get(saved)||'')+recent.map(m=>bubbles.get(m)).join('')+'</div>'+launcher(p,56,'squircle',false)+'</div>';
  });

 phoneStudy(115,['Catch Up','Message history',
  'Step back through messages at your own pace. The reader holds your place and counts the newer messages that follow.',
  'Tap Earlier twice, then add an Ally call. Read forward one message at a time or tap Latest to catch up.',
  'Can you follow a conversation in order without a new call interrupting the message you are reading?'],
  {shell:'#aaa1cd',accent:'#b59dff',radius:52,cut:'dot',light:false,
   wall:'radial-gradient(ellipse 110% 48% at 75% 92%,#6642cf 10%,#43439d 55%,transparent 80%),radial-gradient(ellipse 80% 58% at -5% 12%,#bd4972,#883b95 58%,transparent 81%),linear-gradient(146deg,#513989 28%,#6359c0 28.2%,#232356 62%,#1a1536)'},p=>{
   const h=p.history;
   const index=h.findIndex(m=>mark(m)===p.mem.cursor);
   const pos=index<0?h.length-1:index;
   const next=h.length-pos-1;
   const m=h[pos];
   const step=j=>()=>{p.mem.cursor=j===h.length-1?null:mark(h[j])};
   const back=pos?p.btn(step(pos-1),chevron(p,'Left')+' Earlier','Read the previous message','cmOlder v4Demo'):'';
   const live=next?p.btn(step(h.length-1),'Latest','Return to the latest message','cmLive'+(pos?'':' v4Demo')):'';
   const newer=next?p.btn(step(pos+1),'Newer '+chevron(p,'Right'),'Read the next message','cmNewer'):'<span class="cmPosition">'+(pos+1)+' of '+h.length+'</span>';
   return '<div class="cmHome cmCatch"><div class="cmReader">'+
    '<div class="cmHead">'+avatar(p,m.who,52)+'<span><b>'+m.who+'</b>'+m.at+'</span><span>'+(next?next+' newer':'Latest')+'</span></div>'+
    jump(p,m,'<span class="cmText">'+m.text+'</span>','cmReading')+
    '<div class="cmProgress" aria-hidden="true"><div style="width:'+100*(pos+1)/h.length+'%"></div></div>'+
    '<div class="cmSteps">'+back+live+newer+'</div></div>'+
    '<div class="cmPersonal">'+avatar(p,p.me,72)+'<div><b>'+p.bg+'</b>'+balance(p)+'</div><span class="cmKo"><b>'+p.ko+'</b> K.O.</span></div>'+
    launcher(p,60)+'</div>';
  });
})();
