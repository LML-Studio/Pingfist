// Local browser studies. The sample group and wallet live only in this view.
// Only the packaged edition supplies news. Never inspect player files or open a network.
function shopsView(key){
 const root=document.createElement('section');
 root.className='cityShop';
 root.dataset.shop=key;
 root.setAttribute('aria-label',appLabels[key]+' demo');
 const find=name=>root.querySelector('[data-shop-do="'+name+'"]');
 const art=(name,css='')=>'<img alt="" class="'+css+'" src="'+esc(cityArt(name))+'">';
 const control=(id,label,css='',attrs='')=>'<button type="button" data-shop-do="'+id+'" class="'+css+'" '+attrs+'>'+label+'</button>';
 const tab=(id,label,active)=>control(id,label,'','aria-pressed="'+(active===id)+'"');
 function draw(view,body,back,focus){
  root.dataset.view=view;
  root.innerHTML=body;
  appBack(back);
  if(!root.isConnected)return;
  el('page').scrollTop=0;
  const target=focus&&find(focus);
  (target||root.querySelector('button:enabled,[tabindex]'))?.focus({preventScroll:true});
  if(target&&el('page').scrollHeight>el('page').clientHeight)target.scrollIntoView({block:'nearest'});
 }
 function coins(n){
  const x=Math.abs(n);
  return [Math.floor(x/10000),Math.floor(x/100)%100,x%100].map((amount,i)=>
    amount?amount+'gsc'[i]:'').filter(Boolean).join(' ')||'0c';
 }
 root.dispose=()=>{};
 const setup={news:critEdition,bank:clamLedger,craft:bonkMarket}[key];
 const handle=setup({root,art,control,find,tab,draw,coins});
 root.onclick=e=>{
  const b=e.target.closest('[data-shop-do]');
  if(root.isConnected&&b&&root.contains(b)&&!b.disabled)handle(b.dataset.shopDo);
 };
 return root;
}

function critEdition({root,art,control,tab,draw}){
 const desks={news:'WoW Forever',satire:'Satire'};
 const edition=cityNews.filter(item=>Object.hasOwn(desks,item.kind)).sort((a,b)=>
  b.date.localeCompare(a.date)||a.id.localeCompare(b.id));
 let desk='news',page=0,current=null,large=false;
 const stories=()=>edition.filter(item=>item.kind===desk);
 const rows=()=>stories().slice(page*3,page*3+3);
 const press=item=>'<small><time datetime="'+esc(item.date)+'">'+esc(item.date)+'</time> · '+
  (item.kind==='satire'?'Fiction':esc(item.credit||'Forever'))+'</small>';
 const picture=item=>art('News/'+item.art,'critPhoto');
 function front(focus){
  current=null;
  const pages=Math.ceil(stories().length/3);
  const cards=rows().map((item,i)=>control('article-'+i,
   picture(item)+'<span>'+press(item)+'<strong>'+esc(item.title)+'</strong></span>'+symbol('next',20),
   'critStory')).join('');
  const turns=pages>1?'<footer>'+control('previous','Previous','',page?'':'disabled')+
   (page+1)+' / '+pages+control('next','Next','',page+1<pages?'':'disabled')+'</footer>':'';
  draw('front','<header>'+art('News/Icon')+'<h2><img alt="The Daily Crit" src="'+esc(cityArt('News/Mast'))+'"></h2></header>'+
   '<nav aria-label="News desk">'+Object.keys(desks).map(id=>tab(id,desks[id],desk)).join('')+'</nav>'+
   (cards||'<p>No stories in this edition.</p>')+
   (turns||'<p class="critNote">'+(desk==='news'?'Offline edition · Updated with the add-on.':'Fiction · Printed under Polymorph.')+'</p>'),'Apps',focus);
 }
 function read(index,focus){
  current=index;
  const item=rows()[index];
  const position=page*3+index+1;
  const next=stories().length>1?control('another','Next '+position+'/'+stories().length):'';
  draw('article','<article tabindex="-1" class="'+(large?'critLarge':'')+'">'+press(item)+
   (large?'':picture(item))+'<h2>'+esc(item.title)+'</h2>'+
   item.body.map(text=>'<p>'+esc(text)+'</p>').join('')+
   '<footer>'+control('return','Headlines')+control('print',large?'Illustrated':'Large print')+next+
   '</footer></article>','',focus);
 }
 root.goBack=()=>{
  if(current===null)return false;
  front('article-'+current);
  return true;
 };
 front();
 return action=>{
  if(Object.hasOwn(desks,action)){desk=action;page=0;front(desk)}
  else if(action.startsWith('article-'))read(Number(action.slice(8)));
  else if(action==='return')root.goBack();
  else if(action==='print'){large=!large;read(current,'print')}
  else if(action==='another'){
   const n=(page*3+current+1)%stories().length;
   page=Math.floor(n/3);read(n%3);
  }
  else if(action==='previous'||action==='next'){page+=action==='previous'?-1:1;front('article-0')}
 };
}

function bonkMarket({root,art,control,find,tab,draw,coins}){
 // The fictional party is independent of the Match participant selector. No real queries.
 const book=[
  {name:'Mithril Spurs',skill:'Smith',stock:2},
  {name:'Iron Shield Spike',skill:'Smith',stock:0},
  {name:'Enchant Bracer - Minor Health',skill:'Enchant',stock:null}
 ].map(row=>({...row,own:0,supplied:0,enabled:false}));
 const groupOffers=[
  {...book[2],peer:'Nessa',supplied:2500},
  {...book[2],peer:'Lyra',own:500,supplied:1800},
  {...book[0],peer:'Fenn',own:1200,supplied:45000},
  {...book[1],peer:'Fenn',own:600,supplied:null}
 ];
 const marketOffers=[
  {...book[0],peer:'Thistle',own:900,supplied:32000},
  {...book[1],peer:'Cinder',own:550,supplied:12500},
  {...book[2],peer:'Sable',own:0,supplied:null}
 ];
 const orders=[];
 let view='home',origin='home',filter='all',query='',selected,draft,scanned=false;
 let stallEnd=0,offerEnd=0,nextAsk=0,supply=false,provided=false,timer;
 let marketEnd=0,joinLimit=0,unavailable=false,marketFrom='home';
 const active=()=>!!(stallEnd||offerEnd||orders.length);
 const offers=()=>marketEnd?marketOffers:groupOffers;
 const askLabel=()=>marketEnd?'Ask market':'Ask group';
 const fee=n=>n?coins(n):'Tip';
 const stock=row=>row.stock===null?'Stock unknown':row.stock?'In stock':'Short';
 const pic=name=>art('Craft/'+name);
 const get=id=>root.querySelector('#'+id);
 const listings=()=>book.filter(row=>row.enabled);
 const button=(id,body,disabled=false)=>control(id,body,'bonkGold',disabled?'disabled':'');
 const quiet=()=>control('cancel','Cancel');
 const close=()=>control('close','Close stall <time></time>','bonkDanger');
 const requests=()=>control('requests','Requests · '+orders.length,'bonkViolet');
 const hint=text=>'<p class="bonkHint">'+text+'</p>';
 const hero=(row,info)=>'<header>'+pic(row.skill)+'<div><small>'+info+'</small><h2>'+row.name+'</h2></div></header>';
 const empty=text=>'<div class="bonkEmpty">'+pic('Nap')+'<b>Clink is napping.</b>'+hint(text)+'</div>';
 function home(){
  const door=(id,img,title,detail)=>control(id,pic(img)+'<span><strong>'+title+'</strong>'+detail+'</span>'+symbol('next',20),'bonkDoor');
  const stop=marketEnd?(stallEnd?close():''):active()?control('stop','Stop group','bonkDanger'):'';
  const scope=marketEnd?'<span><b>Sample market</b><time id="bonkLease"></time></span>'+control('leave','Leave market','bonkDanger'):
   '<span><b>Sample group</b>'+(active()?'Stop group first':'Party or raid')+'</span>'+button('market','Join market',active());
  return '<div class="bonkForge">'+pic('Backdrop')+pic('Clink')+'<div><small>Clink says</small><h2>I hit things. They get better.</h2></div></div>'+
   door('find','Find','Find a crafter','Compare enchants and fittings')+
   door('stall','Stall','My stall','Price and offer your services')+
   '<div class="bonkScope">'+scope+'</div>'+
   '<footer>'+requests()+stop+'</footer>';
 }
 function market(){
  return '<div class="bonkConsent">'+pic('Stall')+'<h2>Join the realm market?</h2>'+
   '<p>In Forever, members of the temporary <b>iPeelBonkBay</b> channel can see your character name and searches. No group required. Sellers may be far away.</p>'+
   '<p>Quotes, requests and decisions use add-on whispers. No Trade chat. Arrange any trade in person.</p>'+
   '<p>Joining lasts 10 minutes. Asking the market or opening a stall restarts the clock. Leave to clear requests and close your stall.</p></div>'+
   hint('Demo only. No channel is joined.')+
   (marketEnd?control('leave','Leave market','bonkDanger')+control('cancel','Back'):
    '<label class="bonkLimit"><input type="checkbox" id="bonkLimited"'+(unavailable?' checked':'')+'>Simulate an unavailable channel</label>'+
    button('join','Join market')+quiet());
 }
 function joining(){
  return '<div class="bonkEmpty" role="status">'+pic('Find')+'<h2>Looking for the market…</h2>'+
   hint('Simulated connection · Up to 8 seconds')+'</div>'+quiet();
 }
 function failed(){
  return '<div class="bonkEmpty" role="status">'+pic('Nap')+'<h2>Market unavailable</h2>'+
   hint('No channel joined. No group search sent. Return to the sample group or try again.')+'</div>'+
   button('market','Try again')+control('cancel','Return to group');
 }
 function catalog(shop){
  const filters=[['all','All'],['Enchant','Enchanting'],['Smith','Blacksmithing']];
  const supplyText=supply?'I can supply':'Client supplies';
  const title=shop?control('supply',supplyText,'','aria-label="Offer materials" aria-pressed="'+supply+'"'+(stallEnd?' disabled':''))+
   control('scan','Scan book','',stallEnd?'disabled':''):
   control('market',(marketEnd?'Market':'Join market')+symbol('next',16),marketEnd?'bonkViolet':'',
    !marketEnd&&active()?'disabled title="Stop group activity on BonkBay home first"':'')+button('ask',askLabel());
  const note=shop?(marketEnd?'Market · ':'')+(scanned?'Sample profession book · '+book.length+' services':'Scan a sample profession book.'):
   offerEnd?'Offers last 90s. + means supplies available.':'Ask once to see sample offers.';
  const primary=stallEnd?close():button('open','Review stall · '+listings().length,!listings().length);
  const placeholder=shop?'Search recipes':'Search services or players';
  return '<header class="bonkTop">'+title+'</header>'+hint(note)+
   '<input id="bonkSearch" type="search" maxlength="48" autocomplete="off" aria-label="'+placeholder+'" placeholder="'+placeholder+'" value="'+esc(query)+'">'+
   '<nav aria-label="Profession">'+filters.map(([id,label])=>tab(id,label,filter)).join('')+'</nav>'+
   '<div id="bonkResults" aria-live="polite"></div><footer>'+(shop?primary:control('stall','My stall'))+requests()+'</footer>';
 }
 function results(){
  const shop=view==='stall';
  const list=shop?(scanned?book:[]):(offerEnd?offers():[]);
  const needle=query.trim().toLowerCase();
  const body=list.map((row,i)=>{
   if(filter!=='all'&&row.skill!==filter)return '';
   if(![row.name,row.peer||''].some(text=>text.toLowerCase().includes(needle)))return '';
   const desc=shop?(row.enabled?'On':'Off')+' · '+stock(row):row.peer;
   const rate=fee(row.own)+(!shop&&row.supplied!==null?' +':'');
   return control((shop?'recipe-':'offer-')+i,pic(row.skill)+'<span><b>'+row.name+'</b><small>'+desc+
    '<strong>'+rate+'</strong></small></span>','bonkRow');
  }).join('');
  get('bonkResults').innerHTML=body||empty(list.length?'Try a different search or profession.':
   shop?'Scan to start your sample list.':'Choose '+askLabel()+' for sample quotes.');
 }
 function quote(){
  const option=(id,label,price)=>tab(id,label+' · '+fee(price),provided?'supplied':'own');
  const waiting=orders.some(r=>!r.incoming&&r.peer===selected.peer&&r.state==='Pending');
  return hero(selected,'From '+selected.peer)+'<h3>Who brings materials?</h3>'+
   option('own','I bring them',selected.own)+
   (selected.supplied===null?hint('Crafter is out of stock.'):option('supplied','Crafter supplies',selected.supplied))+
   hint('This is a private sample request. In Forever you arrange the trade and payment yourself.')+
   (waiting?requests():button('request','Request · '+fee(provided?selected.supplied:selected.own)))+quiet();
 }
 function edit(){
  const locked=!!stallEnd;
  const field=(key,label)=>'<label>'+label+'<input id="bonk-'+key+'" inputmode="numeric" autocomplete="off" maxlength="10" '+
   'aria-describedby="bonkNote" value="'+esc(draft[key])+'"'+(locked?' readonly':'')+'></label>';
  const supplies=supply&&selected.stock>0;
  return hero(selected,selected.skill==='Smith'?'Smithing':'Enchanting')+
   control('enable',draft.enabled?'Listed':'Not listed','','aria-pressed="'+draft.enabled+'"'+(locked?' disabled':''))+
   hint(stock(selected)+(selected.stock===null?'':' · '+selected.stock+' / 1 '+selected.name))+
   '<h3>Fees in copper · 0 means tip</h3>'+field('own','Client materials')+
   (supplies?field('supplied','I supply them'):'')+
   '<p id="bonkNote" role="status">'+(locked?'Close your stall to edit prices.':
    !supply?'Turn on materials in My stall to offer a second price.':!supplies?'Only in-stock materials can be offered.':'Prices stay in this demo.')+'</p>'+
   (locked?close():button('save','Save recipe'))+quiet();
 }
 function review(){
  return '<div class="bonkEmpty">'+pic('Stall')+'<h2>Open for 10 minutes?</h2>'+
   hint('In Forever, '+(marketEnd?'market':'group')+' members can ask for your name, services and rates. This demo stays local.')+'</div>'+
   listings().map(r=>'<p class="bonkReceipt">'+r.name+'<b>'+fee(r.own)+(supply&&r.stock?' / '+fee(r.supplied):'')+'</b></p>').join('')+
   hint(supply?'Second price includes in-stock materials.':'Customers provide materials.')+
   button('confirm','Open sample stall')+quiet();
 }
 function inbox(){
  const body=orders.map(r=>{
   const incoming=r.incoming&&r.state==='Pending';
   return '<div class="bonkOrder">'+hero(r,(r.incoming?'From ':'To ')+r.peer+' · '+r.state)+
    '<p>'+(r.provided?'Crafter supplies':'Client materials')+' · '+fee(r.price)+'</p>'+
    (incoming?'<footer>'+control('decline','Decline','bonkDanger')+button('accept','Accept')+'</footer>':
      r.state==='Accepted'?'<div class="bonkDeal">'+pic('Deal')+'Trade by hand in Forever.</div>':'')+'</div>';
  }).join('');
  return '<h2>Requests</h2>'+(body||empty('No requests yet.'))+hint('Simulation only. No trade or payment.')+control('cancel','Back');
 }
 const pages={home,market,joining,failed,find:()=>catalog(false),stall:()=>catalog(true),quote,edit,review,requests:inbox};
 function paint(next,focus){
  view=next;
  root.dataset.scope=joinLimit?'joining':marketEnd?'market':'group';
  draw(view,pages[view](),view==='home'?'Apps':'',focus);
  if(get('bonkResults')){
   results();
   if(focus)find(focus)?.focus({preventScroll:true});
  }
  if(!focus&&view==='requests'&&root.isConnected)find('decline')?.focus({preventScroll:true});
  clocks();
 }
 function browse(next){
  query='';filter='all';
  paint(next);
 }
 function save(){
  for(const field of ['own','supplied']){
   if(!/^\d{1,9}$/.test(draft[field])){
    const input=get('bonk-'+field);
    input.setAttribute('aria-invalid','true');
    get('bonkNote').textContent='Enter 1 to 9 digits. Use 0 for tips.';
    input.focus();
    return;
   }
  }
  Object.assign(selected,{enabled:draft.enabled,own:Number(draft.own),supplied:Number(draft.supplied)});
  paint('stall','recipe-'+book.indexOf(selected));
 }
 function order(row,incoming){
  const now=Date.now();
  // A single synthetic customer asks for a client-material quote when the stall opens.
  const supplied=!incoming&&provided;
  orders.unshift({...row,peer:incoming?(marketEnd?'Bramble':'Vesper'):row.peer,price:supplied?row.supplied:row.own,
   provided:supplied,incoming,state:'Pending',deadline:now+90000,remove:now+270000});
  orders.splice(16);
 }
 function clocks(){
  const remaining=end=>Math.max(0,Math.ceil((end-Date.now())/1000));
  const stamp=t=>Math.floor(t/60)+':'+String(t%60).padStart(2,'0');
  if(find('ask')){
   const wait=remaining(nextAsk);
   find('ask').disabled=wait>0;
   find('ask').textContent=askLabel()+(wait?' '+wait+'s':'');
  }
  if(find('close'))find('close').querySelector('time').textContent=stamp(remaining(stallEnd));
  if(get('bonkLease'))get('bonkLease').textContent=stamp(remaining(marketEnd))+' left';
  clearTimeout(timer);
  if(joinLimit||marketEnd||active()||remaining(nextAsk))timer=setTimeout(()=>{
   if(root.isConnected&&!expire())clocks();
  },1000);
 }
 function stop(){
  // Drop all pending activity before switching scope. Keep the query cooldown.
  stallEnd=offerEnd=marketEnd=joinLimit=orders.length=0;
  query='';filter='all';selected=draft=null;unavailable=provided=false;
  paint('home','find');
 }
 function expire(){
  const now=Date.now();
  if(joinLimit&&(now>=joinLimit||(!unavailable&&now>=joinLimit-7000))){
   const timeout=now>=joinLimit;
   joinLimit=0;
   if(timeout)paint('failed','cancel');
   else{marketEnd=now+600000;paint(marketFrom,marketFrom==='find'?'ask':'find')}
   return true;
  }
  if(marketEnd&&now>=marketEnd){
   stop();
   toast('Market session ended. Requests cleared.');
   return true;
  }
  const expired=offerEnd&&now>=offerEnd,closed=stallEnd&&now>=stallEnd;
  if(expired)offerEnd=0;
  if(closed)stallEnd=0;
  let changed=false;
  for(const r of orders){
   if(r.state==='Pending'&&(r.deadline<=now||(r.incoming&&!stallEnd))){
    r.state='Expired';changed=true;
   }
  }
  while(orders.at(-1)?.remove<=now){orders.pop();changed=true}
  if(!expired&&!closed&&!changed)return false;
  // Never repaint over an active price draft.
  if(view==='edit'&&!closed)return false;
  const searching=document.activeElement===get('bonkSearch');
  const old=root.contains(document.activeElement)?document.activeElement.dataset.shopDo:'';
  paint(expired&&view==='quote'?'find':view,old);
  if(searching)get('bonkSearch').focus({preventScroll:true});
  if(expired||closed)toast(closed?'Sample stall closed.':'Sample offers expired.');
  return true;
 }
 root.dispose=()=>clearTimeout(timer);
 root.oninput=e=>{
  const input=e.target;
  if(input.id==='bonkLimited')unavailable=input.checked;
  else if(input.id==='bonkSearch'){query=input.value;results()}
  else if(input.id.startsWith('bonk-')){
   draft[input.id.slice(5)]=input.value;
   input.removeAttribute('aria-invalid');
   get('bonkNote').textContent=/^\d{1,9}$/.test(input.value)?'Fee · '+fee(Number(input.value)):'Enter 1 to 9 digits. Use 0 for tips.';
  }
 };
 root.goBack=()=>{
  if(view==='home')return false;
  if(view==='joining'||view==='market'||view==='failed'){
   joinLimit=0;unavailable=false;paint(marketFrom,'market');
  }
  else if(view==='quote')paint('find','offer-'+offers().indexOf(selected));
  else if(view==='edit')paint('stall','recipe-'+book.indexOf(selected));
  else if(view==='review')paint('stall','open');
  else if(view==='requests')paint(origin,'requests');
  else paint('home',view);
  return true;
 };
 paint('home');
 return action=>{
  if(action==='cancel'&&view==='joining')return root.goBack();
  if(expire())return;
  if(action==='find'||action==='stall')browse(action);
  else if(action==='cancel')root.goBack();
  else if(action==='market'&&(marketEnd||!active())){
   if(view!=='failed')marketFrom=view;
   paint('market','cancel');
  }
  else if(action==='join'&&!marketEnd&&!active()){
   joinLimit=Date.now()+8000;paint('joining','cancel');
  }
  else if(action==='ask'&&Date.now()>=nextAsk){
   if(marketEnd)marketEnd=Date.now()+600000;
   nextAsk=Date.now()+15000;offerEnd=Date.now()+90000;paint('find');
   get('bonkSearch').focus({preventScroll:true});
  }else if(action==='scan'){scanned=true;paint('stall','scan')}
  else if(['all','Enchant','Smith'].includes(action)){filter=action;paint(view,filter)}
  else if(action.startsWith('offer-')){
   selected=offers()[Number(action.slice(6))];provided=false;paint('quote');
  }else if(action==='own'||action==='supplied'){provided=action==='supplied';paint(view,action)}
  else if(action==='request'){order(selected,false);origin='find';paint('requests')}
  else if(action==='supply'){supply=!supply;paint(view,action)}
  else if(action.startsWith('recipe-')){
   selected=book[Number(action.slice(7))];
   draft={...selected};paint('edit');
  }else if(action==='enable'){draft.enabled=!draft.enabled;paint(view,action)}
  else if(action==='save')save();
  else if(action==='open')paint('review','cancel');
  else if(action==='confirm'){
   stallEnd=Date.now()+600000;
   if(marketEnd)marketEnd=stallEnd;
   order(listings()[0],true);paint('stall','requests');
  }else if(action==='requests'){origin=view==='quote'?'find':view;paint('requests')}
  else if(action==='accept'||action==='decline'){
   const row=orders.find(r=>r.incoming&&r.state==='Pending');
   if(row)row.state=action==='accept'?'Accepted':'Declined';
   paint('requests','cancel');
  }else if(action==='close'){
   stallEnd=0;
   for(const r of orders)if(r.incoming&&r.state==='Pending')r.state='Expired';
   paint(view==='edit'?'stall':view,'requests');
  }else if(action==='stop'||action==='leave')stop();
 };
}

function clamLedger({root,art,control,tab,draw,coins}){
 // Copper only. Opening amounts are balances, never income. The demo day is fixed.
 const icons={'Auction mail':'Sale','At vendor':'Vendor',Quest:'Quest','Mob loot':'Mob',Trade:'Trade',Other:'Coin'};
 const badges={wallet:'Wallet',activity:'Activity',characters:'Crew'};
 const ranges={session:'Session',week:'7 days',month:'30 days'};
 const periods={session:1,week:7,month:30};
 const wallets=[
  {name:'Vesper',opening:935173,events:[
   [3,'16:41','Quest',13350],[5,'16:23','Trade',75000],[9,'13:15','At vendor',-22000],
   [13,'15:55','Mob loot',231],[15,'18:20','Other',12500],[17,'17:05','Trade',-150000],
   [19,'12:05','Quest',10300],[23,'13:00','At vendor',-8400],[25,'20:18','Mob loot',85],
   [26,'14:26','Trade',18000],[27,'12:17','Quest',8120],[28,'16:20','At vendor',-9600],
   [30,'20:18','Mob loot',72],[30,'20:29','Quest',6121],[30,'20:42','At vendor',-5020],
   [30,'20:47','Other',-820],[30,'21:05','Auction mail',183010]
  ]},
  {name:'Pip',opening:291006,events:[[7,'16:00','Trade',12500],[26,'16:22','Mob loot',107],[29,'15:01','Quest',8503]]},
  {name:'Hazel',opening:176520,events:[[21,'11:52','Trade',150000],[24,'17:09','At vendor',-12300],[25,'20:03','Mob loot',9]]}
 ].map(w=>{
  let balance=w.opening;
  const changes=w.events.map(([day,time,kind,delta])=>({day,time,kind,delta,balance:balance+=delta}));
  return {name:w.name,changes,balance};
 });
 let owner=0,span='session',view='wallet',filter='',source='',page=0,help=false;
 const wallet=()=>wallets[owner];
 const changes=()=>wallet().changes.filter(r=>r.day>30-periods[span]);
 const total=rows=>rows.reduce((sum,r)=>sum+r.delta,0);
 const positive=r=>r.delta>0;
 const negative=r=>r.delta<0;
 const signed=value=>'<b class="'+(value<0?'clamOut':'clamIn')+'">'+(value<0?'-':value>0?'+':'')+coins(value)+'</b>';
 const date=day=>'12-'+String(day).padStart(2,'0');
 const stamp=r=>date(r.day)+' '+r.time;
 const icon=name=>art('Bank/'+name,'clamIcon');
 const helpButton=()=>control('help','?','clamHelp','aria-label="How ClamCents works"');
 const rangesBar=()=>'<nav aria-label="Period">'+Object.keys(ranges).filter(id=>!owner||id!=='session')
  .map(id=>tab(id,ranges[id],span)).join('')+'</nav>';
 const tabs=()=>'<nav aria-label="ClamCents" class="clamTabs">'+Object.keys(badges)
  .map(id=>tab(id,icon(badges[id])+badges[id],view==='balances'?'wallet':view)).join('')+'</nav>';
 const banner=(caption,amount,line)=>'<header class="clamReef">'+art('Bank/Reef')+'<span>'+caption+
  '<strong>'+coins(amount)+'</strong>'+line+'</span>'+helpButton()+'</header>';
 const top=title=>'<header>'+art('Bank/Icon')+'<div><h2>'+title+'</h2><small>'+wallet().name+
  ' · Sample wallet · UTC</small></div>'+helpButton()+'</header>'+rangesBar();
 function points(){
  const rows=changes();
  if(span==='session')return rows.map(r=>({label:r.time,balance:r.balance}));
  return Array.from({length:periods[span]},(_,i)=>{
   const day=31-periods[span]+i;
   return {label:date(day),balance:rows.findLast(r=>r.day===day)?.balance};
  });
 }
 function chart(){
  const readings=points(),amounts=readings.map(p=>p.balance).filter(Number.isFinite);
  const min=Math.min(...amounts),max=Math.max(...amounts);
  const bars=readings.map(({balance})=>balance===undefined?'<i class="clamGap"></i>':
    '<i style="height:'+Math.round(10+90*(balance-min)/(max-min||1))+'%"></i>').join('');
  return control('trends','<span>'+(span==='session'?'Balance':'Daily balance')+
   '<span>Net '+signed(total(changes()))+'</span>'+symbol('next',17)+'</span>'+
   '<span class="clamGraph" aria-hidden="true"><small>'+coins(max)+'<br>'+coins(min)+'</small><span>'+bars+'</span></span>'+
   '<small>UTC<span>'+readings[0].label+'</span>'+readings.at(-1).label+'</small>','clamChart');
 }
 function item(r){
  return '<div class="clamItem">'+icon(icons[r.kind])+'<span>'+r.kind+'<small>'+stamp(r)+' UTC</small></span>'+signed(r.delta)+'</div>';
 }
 function overview(){
  const w=wallet(),rows=changes();
  const flow=(id,label,take)=>control(id,'<small>'+label+symbol('next',17)+'</small>'+signed(total(rows.filter(take))));
  return banner(w.name+' · Sample wallet',w.balance,owner?'Last seen '+stamp(w.changes.at(-1))+' UTC':'Shell yeah. Auction cleared.')+
   rangesBar()+chart()+'<div class="clamFlow">'+flow('in','Money in',positive)+flow('out','Money out',negative)+'</div>'+
   control('recent','Recent'+symbol('next',18),'clamRecent')+rows.slice(-2).reverse().map(item).join('');
 }
 function paginate(rows,render){
  if(!rows.length)return '<p>No changes here.</p>';
  const pages=Math.ceil(rows.length/5);
  page=Math.min(page,pages-1);
  const turns=pages>1?'<footer>'+control('newer','Previous','',page?'':'disabled')+
   (page+1)+' / '+pages+control('older','Next','',page+1<pages?'':'disabled')+'</footer>':'';
  return '<div class="clamList">'+rows.slice(page*5,page*5+5).map(render).join('')+'</div>'+turns;
 }
 function balances(){
  return top('Balances')+paginate(points().reverse(),point=>
   '<p>'+point.label+'<strong>'+(point.balance!==undefined?coins(point.balance):'No reading')+'</strong></p>');
 }
 function activity(){
  const all=changes().reverse();
  let body;
  if(filter==='sources'){
   // Keep opposite directions separate, even when both changes came from trade.
   const groups=new Map();
   for(const r of all){
    const id=(positive(r)?'+':'-')+r.kind;
    groups.set(id,(groups.get(id)||0)+r.delta);
   }
   const data=[...groups].sort((a,b)=>Math.abs(b[1])-Math.abs(a[1]));
   body=paginate(data,([key,delta])=>{
    const kind=key.slice(1),index=Object.keys(icons).indexOf(kind);
    return control('source-'+index+key[0],icon(icons[kind])+kind+signed(delta)+symbol('next',16),'clamItem');
   });
  }else{
   const entries=all.filter(r=>(!source||source===r.kind)&&
    (filter==='in'?positive(r):filter==='out'?negative(r):true));
   body=paginate(entries,item);
  }
  const side=filter==='in'?'Money in':'Money out';
  const tabs='<nav aria-label="Activity filters">'+tab('all','All',filter||'all')+tab('sources','Sources',filter)+'</nav>';
  return top('Activity')+(filter==='in'||filter==='out'?
   '<header><b>'+(source?source+' · ':'')+side+'</b>'+control('all','All')+'</header>':tabs)+body;
 }
 function crew(){
  const sum=wallets.reduce((n,w)=>n+w.balance,0);
  return banner('Sample crew · '+wallets.length,sum,'The clam is sworn to secrecy.')+
   '<h3>Last seen · UTC</h3>'+wallets.map((w,i)=>control('person-'+i,
    '<span>'+w.name+'<small>'+(i?stamp(w.changes.at(-1)):'This character')+'</small></span><b>'+coins(w.balance)+'</b>'+
    symbol('next',18),'clamPerson')).join('')+
   '<small>Last observed wallets only. Excludes mail, bank storage and unseen characters.</small>';
 }
 function explain(){
  return '<h2>How it works</h2>'+[
   ['Coin','These sample balances are read-only. Opening gold does not count as income.'],
   ['Activity','In Forever, login or reload starts a new session. Gaps mean no reading. Dates use UTC.'],
   ['Trade','Flows include transfers. Auction mail counts after collection. Unclear changes stay under Other.'],
   ['Crew','Crew adds last-seen wallets. No mail, bank storage or unseen characters. Nothing is shared.']
  ].map(([name,line])=>'<p>'+icon(name)+line+'</p>').join('')+control('return','Back');
 }
 const pages={wallet:overview,balances,characters:crew,activity};
 function paint(focus){
  const body=help?explain():pages[view]()+tabs();
  draw(help?'help':view,body,help||filter||view!=='wallet'?'':owner?'Crew':'Apps',focus);
 }
 function show(next,focus){
  filter=source='';page=0;view=next;
  paint(focus);
 }
 root.goBack=()=>{
  if(help){help=false;paint('help')}
  else if(source){source='';filter='sources';page=0;paint('sources')}
  else if(filter)show('activity','all');
  else if(view!=='wallet')show('wallet',view==='balances'?'trends':view);
  else if(owner){const previous=owner;owner=0;span='session';show('characters','person-'+previous)}
  else return false;
  return true;
 };
 paint();
 return action=>{
  if(action==='help'){help=true;paint()}
  else if(action==='return')root.goBack();
  else if(Object.hasOwn(badges,action))show(action,action);
  else if(action==='recent')show('activity');
  else if(action==='trends')show('balances');
  else if(Object.hasOwn(ranges,action)){span=action;show(view,action)}
  else if(action.startsWith('person-')){
   owner=Number(action.slice(7));span=owner?'week':'session';show('wallet');
  }else if(action.startsWith('source-')){
   source=Object.keys(icons)[Number(action.slice(7,-1))];filter=action.endsWith('+')?'in':'out';page=0;paint('all');
  }else if(['in','out','all','sources'].includes(action)){
   filter=action==='all'?'':action;source='';view='activity';page=0;paint(action);
  }else if(action==='older'||action==='newer'){page+=action==='older'?1:-1;paint()}
 };
}
