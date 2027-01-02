'use strict';
// Local browser check with Node 22 built-ins and a disposable Edge profile.
// Run after building both targets. Optional screenshots go to IPEEL_STORY_PROOF.
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),os=require('node:os');
const {spawn}=require('node:child_process');
const {pathToFileURL}=require('node:url');
const {createServer}=require('node:http');
const {once}=require('node:events');
const {setTimeout:delay}=require('node:timers/promises');
const root=path.resolve(__dirname,'../storyboard/dist'),web=path.join(root,'web');
const browser=process.env.IPEEL_EDGE||'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const proof=process.env.IPEEL_STORY_PROOF||process.argv.find(arg=>arg.startsWith('--proof-dir='))?.slice(12);
const report={checks:[],screens:[],errors:[]};
const server=createServer((req,res)=>{
 if(req.url==='/favicon.ico'){res.writeHead(204).end();return}
 const url=new URL(req.url,'http://127.0.0.1');
 const file=path.resolve(web,'.'+url.pathname.slice('/iPeel'.length));
 const type={'.html':'text/html; charset=utf-8','.png':'image/png','.webp':'image/webp','.svg':'image/svg+xml','.ogg':'audio/ogg'}[path.extname(file)];
 if(!url.pathname.startsWith('/iPeel/')||!file.startsWith(web+path.sep)||!type||!fs.existsSync(file)){
  res.writeHead(404).end();return;
 }
 res.writeHead(200,{'Content-Type':type,'Cache-Control':'no-store'});
 fs.createReadStream(file).pipe(res);
});
async function run(){
 const temp=fs.mkdtempSync(path.join(os.tmpdir(),'ipeel-demo-'));
 const offline=path.join(temp,'single.html');
 fs.copyFileSync(path.join(root,'offline/phone/index.html'),offline);
 const profile=path.join(temp,'profile');
 const edge=spawn(browser,['--headless=new','--no-first-run','--no-default-browser-check','--mute-audio',
  '--disable-background-networking','--disable-component-update','--disable-sync','--disable-extensions',
  '--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1','--proxy-server=127.0.0.1:1','--proxy-bypass-list=127.0.0.1',
  '--remote-debugging-port=0','--remote-debugging-address=127.0.0.1','--user-data-dir='+profile,'about:blank'],
  {windowsHide:true,stdio:'ignore'});
 const exited=once(edge,'exit');
 let socket;
 try{
  const portFile=path.join(profile,'DevToolsActivePort');
  for(let i=0;i<150&&!fs.existsSync(portFile);i++)await delay(100);
  const port=Number(fs.readFileSync(portFile,'utf8').split('\n')[0]);
  const targets=await (await fetch('http://127.0.0.1:'+port+'/json/list')).json();
  const target=targets.find(t=>t.type==='page'&&t.url==='about:blank');
  assert(target);
  socket=new WebSocket(target.webSocketDebuggerUrl);
  await once(socket,'open');
  const pending=new Map();
  let number=0;
  const send=(method,params={})=>new Promise((resolve,reject)=>{
   const id=++number;
   pending.set(id,{resolve,reject});
   socket.send(JSON.stringify({id,method,params}));
  });
  const base='http://127.0.0.1:'+server.address().port+'/iPeel/';
  socket.onmessage=event=>{
   const {id,result,error,method,params}=JSON.parse(event.data);
   if(id){
    const callback=pending.get(id);
    if(callback)error?callback.reject(Error(error.message)):callback.resolve(result);
    pending.delete(id);
   }else if(method==='Runtime.exceptionThrown'){
    const {exception,text}=params.exceptionDetails;
    report.errors.push((exception?.description||text).slice(0,350));
   }else if(method==='Fetch.requestPaused'){
    const {requestId,request}=params;
    if(request.url.startsWith(base)||request.url===new URL('/favicon.ico',base).href)send('Fetch.continueRequest',{requestId});
    else{report.errors.push('Unexpected network request');send('Fetch.failRequest',{requestId,errorReason:'BlockedByClient'})}
   }else if(method==='Network.loadingFailed'&&!params.canceled)report.errors.push(params.errorText);
  };
  for(const method of ['Page.enable','Runtime.enable','Network.enable'])await send(method);
  await send('Fetch.enable',{patterns:['http://*','https://*'].map(urlPattern=>({urlPattern}))});
  report.browser=(await send('Browser.getVersion')).product;
  const js=async expression=>{
   const got=await send('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
   if(got.exceptionDetails)throw Error(got.exceptionDetails.exception?.description||got.exceptionDetails.text);
   return got.result.value;
  };
  const wait=async (expression,attempts=120)=>{
   for(let i=0;i<attempts;i++){
    if(report.errors.length)throw Error(report.errors.join('\n'));
    if(await js('Boolean('+expression+')'))return;
    await delay(80);
   }
   throw Error('Timeout '+expression+' '+await js('document.title+" "+document.querySelector("#title")?.textContent'));
  };
  const query=s=>'document.querySelector('+JSON.stringify(s)+')';
  const text=s=>js(query(s)+'.innerText');
  const visible=s=>wait(query(s)+'?.getBoundingClientRect().width');
  const point=async s=>{
   await visible(s);
   await js(query(s)+'.scrollIntoView({block:"center",behavior:"instant"})');
   await delay(65);
   const p=await js('(()=>{const b='+query(s)+',r=b.getBoundingClientRect(),x=r.left+r.width/2,y=r.top+r.height/2,t=document.elementFromPoint(x,y);return {x,y,hit:b.contains(t),cover:t?.id||t?.className?.baseVal||t?.localName}})()');
   assert(p.hit,'Covered '+s+' by '+p.cover);
   return {x:p.x,y:p.y};
  };
  const mouse=(type,p)=>send('Input.dispatchMouseEvent',{type,...p,button:'left',clickCount:1,buttons:type==='mouseReleased'?0:1});
  const click=async s=>{
   const p=await point(s);
   await send('Input.dispatchMouseEvent',{type:'mouseMoved',...p});
   await mouse('mousePressed',p);await mouse('mouseReleased',p);await delay(50);
  };
  const key=async key=>{
   for(const type of ['keyDown','keyUp'])await send('Input.dispatchKeyEvent',{type,key,code:key,windowsVirtualKeyCode:key==='Enter'?13:27,
    text:type==='keyDown'&&key==='Enter'?'\r':''});
   await delay(50);
  };
  const size=async (width,height)=>{
   await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
   await delay(100);
  };
  for(const mode of ['offline','web']){
   const portable=mode==='offline';
   const pass=label=>{report.checks.push(mode+' '+label);console.log('PASS',mode,label)};
   const snap=async (label,target='#fit')=>{
    if(!proof)return;
    const node=query(target);
    await js(node+'.scrollIntoView({block:"center",behavior:"instant"})');
    await delay(280);
    const clip=await js('(()=>{const r='+node+'.getBoundingClientRect();return {x:Math.max(0,r.left+scrollX-10),y:Math.max(0,r.top+scrollY-3),width:r.width+20,height:r.height+6,scale:1}})()');
    const {data}=await send('Page.captureScreenshot',{format:'png',clip,captureBeyondViewport:true});
    const filename=mode+'-'+label+'.png';
    fs.writeFileSync(path.join(proof,filename),Buffer.from(data,'base64'));
    report.screens.push(filename);
   };
   const normal=()=>size(...(portable?[360,740]:[1440,960]));
   await normal();
   await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:portable?'reduce':'no-preference'}]});
   const url=portable?pathToFileURL(offline).href:base+'index.html';
   await send('Page.navigate',{url:url+'#home'});
   await wait('document.readyState==="complete"&&document.querySelector("#readTip")');
   const route=async hash=>{await js('location.hash='+JSON.stringify('#'+hash));await delay(210)};
   const score=()=>js('Number(el("messageBadge").textContent)');
   const volume=()=>js('musicPlayer.state().volume');
   const checkBounds=async()=>{
    const bad=await js('(()=>{const stage=el("stage").getBoundingClientRect(),list=[];for(const b of document.querySelectorAll("#handset button:not([hidden]),#picks [data-pickup],#clock")){const r=b.getBoundingClientRect();if(!r.width)continue;if(r.left<stage.left-1||r.right>stage.right+1||r.top<stage.top-1||r.bottom>stage.bottom+1)list.push(b.id||b.dataset.app||b.dataset.pickup||b.dataset.mw)}if(document.body.scrollWidth>innerWidth)list.push("overflow");return list})()');
    assert.deepEqual(bad,[]);
   };
   assert.equal(await score(),3);
   assert(await js('el("clock").getBoundingClientRect().right<el("lens").getBoundingClientRect().left&&el("alerts").getBoundingClientRect().bottom<el("handset").getBoundingClientRect().top&&el("picks").hidden'));
   assert.equal(await text('#alerts .messageCount'),'3');
   await checkBounds();await snap('home');
   pass('Home, left clock, exterior card and badge');
   await send('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:2});
   const touch=async selector=>{
    const p=await point(selector);
    await send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[p]});
    await send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
    await delay(150);
   };
   const first=await js('el("alerts").firstChild.firstChild.dataset.message');
   const card=await point('#alerts [data-message]');
   await mouse('mousePressed',card);
   await mouse('mouseMoved',{x:card.x+94,y:card.y});
   await mouse('mouseReleased',{x:card.x+94,y:card.y});
   assert.notEqual(await js('el("alerts").firstChild.firstChild.dataset.message'),first);
   assert.equal(await score(),3);
   await js('el("alerts").firstChild.firstChild.dispatchEvent(new KeyboardEvent("keydown",{key:"ArrowLeft"}))');
   assert.equal(await js('el("alerts").firstChild.firstChild.dataset.message'),first);
   const up=await point('#volumeUp');
   await mouse('mousePressed',up);
   await mouse('mouseMoved',{x:up.x+44,y:up.y});await mouse('mouseReleased',up);
   assert.equal(await volume(),35);
   await touch('#volumeUp');assert.equal(await volume(),40);
   await click('#power');await touch('#volumeDown');assert.equal(await volume(),35);
   assert(await js('mode==="dock"&&chat.length===2&&!musicPlayer.state().playing'));
   await touch('#readTip');await visible('#choosePortrait');
   await click('#choosePortrait');await click('#portraitPicker [data-cell="1"]');await click('#choosePartner');await click('#done');
   assert.equal(await score(),2);
   await click('#alerts .dismiss');assert.equal(await score(),1);
   await click('#banner.undo');assert.equal(await score(),2);
   await click('#alerts [data-message]');await visible('#reply input');
   await click('#done');assert.equal(await score(),0);assert(await js('el("alerts").hidden'));
   pass('Volume, dock, partner, dismiss, undo and team thread');
   await route('pickups');await visible('#picks [data-pickup=regen]');
   assert(await js('map===0&&el("picks").getBoundingClientRect().left>el("handset").getBoundingClientRect().right'));
   await snap('warsong');await click('#power');await snap('dock');
   for(const [w,h] of [[320,640],[390,844],[740,850],[970,700],[1366,768],[1920,1080]]){
    await size(w,h);await checkBounds();
   }
   await normal();await click('#power');
   for(const [w,h] of [[320,640],[390,844],[740,850],[970,700],[1366,768],[1920,1080]]){
    await size(w,h);await checkBounds();
   }
   await normal();await click('#power');
   await wait('el("picks").querySelector("[data-pickup=regen]").hidden',210);
   assert(await js('mode==="dock"&&!el("picks").hidden&&el("picks").dataset.buzz==="1"'));
   await snap('one-timer');
   await wait('el("picks").hidden');
   assert.equal(await js('el("picks").dataset.buzz'),'2');
   await click('#power');await click('#regen');await click('#berserk');
   assert(await js('Number(deadlines.regen-Date.now())>27000&&Number(deadlines.berserk-Date.now())>117000'));
   await click('#endMatch');assert(await js('el("picks").hidden'));
   pass('Warsong timers in both sizes, 12 layouts, match cleanup');
   await click('#reset');await route('radio');await visible('#guardRadio');
   const before=await score();
   await click('#kill');await click('#kill');
   assert.equal(await score(),before);assert.match(await text('.grDial span'),/^#2/);
   await click('[data-radio=older]');await click('#kill');
   assert.match(await text('.grDial span'),/^#1/);
   await click('[data-radio=latest]');await snap('radio');
   assert.match(await text('.grDial span'),/^#3/);
   await click('#boost');await click('#boost');
   assert.equal(await score(),before);
   assert.deepEqual(await js('JSON.parse(localStorage.getItem("ipeel.phone.milestones.v1")).map(m=>m.ko)'),[5,10]);
   await js('for(let j=0;j<26;j++)el("kill").click()');
   assert.equal(await score(),before);
   assert.match(await text('.grDial span'),/^#36/);
   assert.match(await text('#guardRadio nav small'),/^1 of 32 /);
   await key('Escape');await visible('.wtFolder');
   assert.equal(await js('document.querySelectorAll(".wtFolder [data-app]").length'),8);
   pass('Guard Radio, pinned playback, 32-case limit, silent photos at 5 and 10, unchanged badge and Apps');
   await click('#done');
   const checkUpdates=require('./updates.cjs');
   for(const [w,h] of [[320,640],[390,844],[740,850],[970,700],[1366,768],[1920,1080]]){
    await size(w,h);await click('#showUpdates');
    const bad=await js('Array.from(document.querySelectorAll("#peelUpdates .ptScreen,#peelUpdates button")).filter(b=>b.scrollWidth>b.clientWidth+1).map(b=>[b.dataset.update||b.dataset.spread||b.className,b.scrollWidth,b.clientWidth])');
    assert.deepEqual(bad,[],w+' px updates '+JSON.stringify(bad));
    await key('Escape');
   }
   pass('Tablet at six viewport sizes');
   await normal();
   await click('#showUpdates');await snap('updates','#peelUpdates');await key('Escape');
   const tested=await js('('+checkUpdates.toString()+')()');
   assert.equal(tested.spreads,4);assert.equal(tested.matchArt,5);
   pass('Four updates, five sample reports, 16 archived articles');
   await route('updates');await visible('#peelUpdates[open]');
   await click('[data-update=done]');await route('news');
   await visible('.critStory');await snap('pvp');
   const p=await point('[data-shop-do=article-1]');
   await send('Input.dispatchMouseEvent',{type:'mouseWheel',...p,deltaX:0,deltaY:390});
   await wait('el("page").scrollTop>0');
   await click('[data-shop-do=article-4]');await visible('.critScore');
   await snap('article');await click('#back');await visible('.critRead');
   pass('News wheel, article 5 and read status');
   await route('doughdash');
   const dx=id=>click('[data-dx='+id+']');
   await visible('.dxMage');
   assert.deepEqual(await js('Array.from(document.querySelectorAll(".dxMage strong"),b=>b.innerText)'),['Elowen','Pip','Mallow']);
   await snap('mages');await dx('mage0');await dx('add0');await dx('add1');
   await dx('rank0');await dx('pick1');await snap('menu');await dx('cart');await snap('cart');await dx('review');
   assert.match(await text('.dxReceipt'),/Water R6/);
   await dx('raise');assert.match(await text('.dispatch'),/Service fee changed/);
   await dx('cart');await dx('review');
   assert.match(await text('.dxReceipt'),/Elowen/);
   await dx('confirm');
   for(let i=0;i<4;i++)await dx('next');
   await dx('finish');assert.match(await text('.dispatch'),/Mock delivery complete/);
   pass('Mage list, menu, cart, mock delivery');
   await route('taxi');await dx('rides');await dx('stop0');
   assert.deepEqual(await js('Array.from(document.querySelectorAll(".dxRow strong"),b=>b.innerText)'),['Theron','Nessa']);
   await snap('offers');await dx('offer0');await dx('withdraw');await dx('review');
   assert.match(await text('.dxTicket b'),/1g 80s/);
   await dx('cancel');await dx('info');await dx('shared');
   await route('doughdash');assert.equal(await js('document.querySelectorAll(".dxMage").length'),2);
   await dx('options');await dx('shared');await dx('menus');
   assert.equal(await js('document.querySelectorAll(".dxMage").length'),3);
   pass('Unified Taxi offers, quote change and shared switch');
   await route('home');await visible('#heat');await click('#power');await click('[data-mw=play]');
   await visible('.sfMusic');
   await js('el("volumeDown").focus()');
   assert.equal(await js('document.activeElement.id'),'volumeDown');
   assert.equal(await volume(),35);await key('Enter');assert.equal(await volume(),30);
   await click('[data-sf=settings]');
   assert.equal(await js('document.querySelector("[data-sf=volume]").valueAsNumber'),30);
   await click('[data-sf=auto]');
   await wait('musicPlayer.state().playing');await click('[data-sf=back]');
   await click('[data-sf-track="0"]');await wait('musicPlayer.state().playing&&musicPlayer.state().manual');await click('#done');
   await click('#power');await click('[data-mw=next]');
   await wait('musicPlayer.state().playing&&musicPlayer.state().index===1');
   assert(await js('mode==="dock"'));
   await snap('player');await click('[data-mw=pause]');
   assert(await js('!musicPlayer.state().playing'));
   pass('Explicit playback, docked skip and stop with muted browser');
   for(const [hash,selector] of [['kektok','.wtFeed'],['world','.streetViewport'],['map','.atlasViewport'],['craft','.cityShop'],['bank','.cityShop'],['stats','.insights'],['tablet','#peelTablet']]){
    await route(hash);await visible(selector);
   }
   pass('KekTok, town, PvP map, BonkBay, ClamCents, stats and tablet');
   await wait('Array.from(document.images).every(i=>i.complete)');
   assert(await js('Array.from(document.images).every(i=>i.naturalWidth>0)'));
   assert.deepEqual(report.errors,[]);
  }
 }finally{
  if(socket?.readyState===1){
   socket.send(JSON.stringify({id:100000,method:'Browser.close'}));
   await Promise.race([once(socket,'close'),delay(3000)]);
  }
  await Promise.race([exited,delay(3000)]);
  await delay(1400);
  if(edge.exitCode===null)edge.kill();
  if(path.dirname(temp)===path.resolve(os.tmpdir())&&path.basename(temp).startsWith('ipeel-demo-'))
   try{fs.rmSync(temp,{recursive:true,force:true,maxRetries:5,retryDelay:200})}catch(e){console.warn('Profile cleanup',e.code)}
 }
}
(async()=>{
 server.listen(0,'127.0.0.1');await once(server,'listening');
 try{await run();report.passed=true}
 catch(error){report.passed=false;report.errors.push(error.name);throw error}
 finally{
  server.close();
  if(proof)fs.writeFileSync(path.join(proof,'browser.json'),JSON.stringify(report,null,2)+'\n');
 }
})().catch(e=>{console.error(e);process.exitCode=1});
