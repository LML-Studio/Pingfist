'use strict';

// Only the packaged phone, fictional samples and bundled audio in a fresh profile.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const portablePhone=require('./story-fixture.cjs');

const folder=['wartalk','music','taxi','doughdash','craft','bank','news'];
const shop=id=>'.cityShop [data-shop-do="'+id+'"]';
const widget=id=>'#musicWidget [data-mw="'+id+'"]';
const launch=id=>'.wtFolder [data-app="'+id+'"]';

// Measure the rendered surface after the handset transform. In particular a label
// can wrap on Linux while the icon and the surrounding button still fit.
async function checkTargets(page,selector){
 await page.locator('#glass').scrollIntoViewIfNeeded();
 const faults=await page.locator(selector).evaluateAll(nodes=>{
  const glass=document.getElementById('glass').getBoundingClientRect();
  const bad=[];
  if(document.documentElement.scrollWidth>innerWidth)bad.push('Horizontal scroll');
  if(!nodes.length)bad.push('No targets');
  for(const b of nodes){
   const name=b.getAttribute('aria-label')||b.textContent.trim();
   const r=b.getBoundingClientRect();
   if(!name||b.tabIndex<0)bad.push('Keyboard access '+name);
   if(!r.width||r.left<glass.left-1||r.right>glass.right+1||r.top<glass.top-1||r.bottom>glass.bottom+1)bad.push('Bounds '+name);
   if(!b.disabled&&!b.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)))bad.push('Covered '+name);
   const label=b.querySelector(':scope.application > span');
   if(label&&(label.scrollWidth>label.clientWidth+1||label.scrollHeight>label.clientHeight+1||
    label.getBoundingClientRect().bottom>r.bottom+1||label.offsetHeight>parseFloat(getComputedStyle(label).lineHeight)+1))bad.push('Label '+name);
  }
  return bad;
 });
 assert.deepEqual(faults,[],selector+' '+faults.join(', '));
}

async function artwork(page,selector,key){
 const result=await page.locator(selector+' img').evaluate(async(img,key)=>{
  await img.decode();
  return [img.src===new URL(cityArt(key),document.baseURI).href,img.naturalWidth,img.naturalHeight,img.offsetWidth>0];
 },key);
 assert.deepEqual(result,[true,128,128,true],key);
}

async function home(page){
 const at=s=>page.locator(s);
 await page.clock.runFor(1000);
 await at('#readTip').waitFor();
 await checkTargets(page,'#apps .application,#dock .application,#musicWidget button,#picks [data-pickup]');
 await artwork(page,'#apps .icon-stats','Phone/stats');
 await at('#apps [data-app=stats]').press('Enter');
 assert.equal(await at('#title').textContent(),'PvP Stats');
 await page.keyboard.press('Escape');
 await at('#bars .cellBars').waitFor();
 await at('#readTip').tap();
 await at('#choosePortrait').tap();
 await at('#choosePartner').press('Enter');
 await at('#done').tap();
 for(let i=0;i<8;i++)await at('#ally').press('Enter');
 assert.equal(await at('#alerts .alert.unread').count(),2);
 const preview=at('#alerts [data-message]');
 const visible=at('#alerts [data-message]:visible');
 const swipe=async direction=>{
  await visible.scrollIntoViewIfNeeded();
  const {x,y,width,height}=await visible.boundingBox();
  await page.mouse.move(x+width/2,y+height/2);
  await page.mouse.down();
  await page.mouse.move(x+width*(.5+.38*direction),y+height/2,{steps:5});
  await page.mouse.up();
 };
 assert.equal(await visible.count(),1);
 assert.equal(await at('#alerts .dismiss:visible').count(),1);
 const first=await preview.first().getAttribute('data-message');
 await swipe(1);
 assert.notEqual(await visible.getAttribute('data-message'),first);
 assert.equal(await at('#messageBadge').textContent(),'10');
 await swipe(1);
 assert.equal(await visible.getAttribute('data-message'),first);
 await preview.first().press('ArrowRight');
 assert.equal(await preview.last().getAttribute('data-message'),first);
 assert.equal(await preview.first().evaluate(b=>b===document.activeElement),true);
 await preview.first().press('ArrowLeft');
 assert.equal(await preview.first().getAttribute('data-message'),first);
 assert.equal(await at('#messageBadge').textContent(),'10');
 await at('#messageBadge').scrollIntoViewIfNeeded();
 const badge=await at('#messageBadge').evaluate(b=>{
  const css=getComputedStyle(b),r=b.getBoundingClientRect();
  const color=(css.backgroundImage==='none'?css.backgroundColor:css.backgroundImage).match(/rgb\((\d+), (\d+), (\d+)/);
  // Include the badge itself in the hit test even if taps pass through to Messages.
  const before=b.style.pointerEvents;
  b.style.pointerEvents='auto';
  const top=document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)===b;
  b.style.pointerEvents=before;
  return {red:!!color&&+color[1]>+color[2]*2&&+color[1]>+color[3]*2,top,fits:b.scrollWidth<=b.clientWidth};
 });
 assert.deepEqual(badge,{red:true,top:true,fits:true});
 await swipe(-1);
 assert.equal(await at('#messageBadge').textContent(),'9');
 assert.notEqual(await visible.getAttribute('data-message'),first);
 await at('#alerts .dismiss:visible').tap();
 assert.equal(await at('#messageBadge').textContent(),'8');
 await at('#banner.undo').tap();
 assert.equal(await at('#messageBadge').textContent(),'9');
 await at('#alerts .alert [data-message]').first().press('Enter');
 await at('#reply input').waitFor();
 await at('#done').tap();
 assert.equal(await at('#alerts .alert.read').count(),2);
 assert.ok(await at('#messageBadge').isHidden());
}

async function pickups(page,go){
 const at=s=>page.locator(s);
 const scenario=()=>go('pickups','#picks [data-pickup=regen]:has-text("0:13")');
 await scenario();
 for(const [key,label,time] of [['regen',/restoration|regen/i,'0:13'],['berserk',/berserk/i,'0:18']]){
  const cell=at('#picks [data-pickup='+key+']');
  assert.ok((await cell.textContent()).includes(time));
  assert.equal(await cell.locator('svg,img').count(),1);
  if(key==='regen')await cell.hover();else await cell.focus();
  await at('#pickupTip[role=tooltip]').waitFor();
  assert.equal(await cell.getAttribute('aria-describedby'),'pickupTip');
  assert.match(await at('#pickupTip').textContent(),label);
 }
 await at('#gesture').focus();
 await page.mouse.move(1,1);
 const unread=async()=>Number(await at('#messageBadge').textContent());
 const buzz=async()=>Number(await at('#picks').getAttribute('data-buzz'));
 const before=await unread(),start=await buzz();
 // Observe Web Audio starts only. There is no recording or replacement audio.
 const sounds=await page.evaluateHandle(()=>{
  const proto=AudioBufferSourceNode.prototype,original=proto.start;
  const log={starts:0,pulses:0,restore(){proto.start=original}};
  proto.start=function(...args){
   log.starts++;
   if(args[2]>0&&args[2]<=.25)log.pulses++;
   return original.apply(this,args);
  };
  return log;
 });
 const voices=()=>sounds.evaluate(log=>log.starts);
 // At 3s and 8s the estimates reach ten. At each deadline the new text
 // replaces the warning card. The card then expires independently of the thread.
 for(const [elapsed,cards,pulses] of [[2000,0,0],[1000,1,0],[5000,2,0],[5000,2,1],[5000,2,2]]){
  await page.clock.runFor(elapsed);
  assert.equal(await unread(),before+cards);
  assert.equal(await buzz(),start+pulses);
 }
 assert.ok(await at('#partnerAlert').isVisible());
 await page.clock.runFor(5100);
 assert.equal(await unread(),before+1);
 await page.clock.runFor(5000);
 assert.equal(await unread(),before);
 assert.equal(await sounds.evaluate(log=>log.pulses),2,'One short Web Audio cue at each separate deadline');
 await at('#dock [data-app=messages]').tap();
 await at('#openPartner').tap();
 const reminders=await at('#partnerThread [data-pickup]').evaluateAll(rows=>rows.map(n=>[n.dataset.pickup,n.dataset.remaining]));
 assert.deepEqual(reminders,[['regen','10'],['berserk','10'],['regen','0'],['berserk','0']]);
 await at('#done').tap();
 for(const [field,values] of [['0',['~0:30','~2:00']],['1',['~1:30','~1:30']]]){
  await at('#field').selectOption(field);
  await at('#regen').tap();await at('#berserk').tap();
  assert.deepEqual(await at('#picks button b').allTextContents(),values);
 }
 // Simultaneous Arathi deadlines share one pulse. The original Warsong
 // deadlines have already been invalidated by changing battlegrounds.
 await page.clock.fastForward(80000);
 assert.match(await at('#partnerAlert').innerText(),/random/i);
 await page.clock.fastForward(10000);
 assert.equal(await buzz(),start+3);
 await at('#field').selectOption('3');
 assert.ok(await at('#regen').isDisabled()&&await at('#berserk').isDisabled());
 // Neither leaving a supported field nor crossing an old deadline should
 // resurrect any of the preceding reminders or create a team message.
 await page.clock.fastForward(31000);
 assert.equal(await buzz(),start+3);
 await at('#dock [data-app=messages]').tap();
 await at('#openPartner').tap();
 assert.equal(await at('#partnerThread [data-pickup]').count(),0);
 await at('#done').tap();
 const settings=async(sound,partner)=>{
  await at('#apps [data-app=settings]').tap();
  await at('#soundEnabled').setChecked(sound);
  await at('#partnerEnabled').setChecked(partner);
  await at('#done').tap();
 };
 await settings(false,true);
 await scenario();
 const quiet=await voices();
 await page.clock.runFor(19000);
 assert.equal(await voices(),quiet,'Mute must suppress both buzzes');
 assert.ok(await at('#partnerAlert').isVisible(),'Muted reminders stay readable');
 await settings(true,false);
 await scenario();
 const disabled=await buzz();
 await page.clock.runFor(19000);
 assert.equal(await buzz(),disabled);
 assert.ok(await at('#partnerAlert').isHidden());
 await settings(true,true);
 await sounds.evaluate(log=>log.restore());
 await scenario();
 await at('#reset').tap();
 await at('[href="#pickups"]').tap();
 assert.deepEqual(await at('#picks button b').allTextContents(),['~0:13','~0:18']);
 await at('#noSignal').check();
 assert.ok(await at('#regen').isDisabled()&&await at('#berserk').isDisabled());
 await at('#noSignal').uncheck();
 assert.ok(await at('#regen').isEnabled()&&await at('#berserk').isEnabled());
 await at('.dcHang').tap();
 assert.equal(await page.evaluate(()=>chat.filter(m=>m.from==='You').length),0);
}

async function music(page){
 const at=s=>page.locator(s);
 const press=id=>at(widget(id)).press('Enter');
 const sf=id=>at('[data-sf='+id+']');
 const state=async name=>at('#musicWidget[data-state='+name+']').waitFor({state:'attached'});
 const playing=async title=>{
  await state('playing');
  assert.ok((await at('#musicWidget').textContent()).includes(title),title);
  assert.equal(await page.evaluate(()=>musicPlayer.state().playing),true);
 };
 assert.deepEqual(await at('#musicWidget [data-mw]').evaluateAll(nodes=>nodes.map(n=>n.dataset.mw)),['open','previous','play','pause','next']);
 await state('off');
 await press('play');
 await sf('settings').tap();
 await sf('login').tap();
 assert.match(await at('#banner').textContent(),/silent/);
 assert.equal(await page.evaluate(()=>musicPlayer.state().auto),false);
 await page.clock.runFor(2200);
 await sf('auto').press('Space');
 await sf('back').tap();
 await at('[data-sf-track="0"]').tap();
 await at('#done').tap();
 await playing('Rested XP');
 await press('next');await playing('Pull First');
 await press('previous');await playing('Rested XP');
 await press('pause');await state('stopped');
 await press('play');await playing('Rested XP');
 await press('pause');
 await press('open');
 await sf('settings').tap();
 await sf('login').tap();
 await at('#done').tap();
 await playing('Rested XP');
 assert.equal(await page.evaluate(()=>musicPlayer.state().manual),false);
 await press('open');
 await sf('power').tap();
 await at('#done').tap();
 await state('off');
}

async function shops(page,go){
 const at=s=>page.locator(s),tap=id=>at(shop(id)).tap();
 const back=()=>page.keyboard.press('Escape');
 await at('#apps [data-app=media]').press('Enter');
 await at('.wtFolder').waitFor();
 assert.equal(await at('#desktops').evaluate(n=>n.inert&&!n.hidden),true);
 assert.deepEqual(await at('.wtFolder [data-app]').evaluateAll(nodes=>nodes.map(n=>n.dataset.app)),folder);
 await checkTargets(page,'.wtFolder [data-app]');
 for(const [key,asset] of [['craft','Craft/BonkBay'],['bank','Bank/Icon'],['news','News/Icon']]){
  await artwork(page,launch(key),asset);
  await at(launch(key)).press('Enter');
  await at('.cityShop[data-shop='+key+']').waitFor();
  await back();
  assert.ok(await at(launch(key)).evaluate(b=>b===document.activeElement));
 }
 await back();
 assert.ok(await at('#desktops').evaluate(n=>!n.inert&&!n.hidden));
 await go('craft','.cityShop[data-shop=craft]');
 await tap('market');
 assert.match(await at('.cityShop').innerText(),/iPeelBonkBay/);
 await tap('cancel');
 await tap('market');
 await at('#bonkLimited').check();
 await tap('join');
 await page.clock.runFor(8100);
 assert.match(await at('.cityShop').innerText(),/Market unavailable/);
 await tap('cancel');
 await tap('market');await tap('join');await page.clock.runFor(1100);
 assert.equal(await at('.cityShop').getAttribute('data-scope'),'market');
 await tap('find');
 assert.match(await at(shop('ask')).innerText(),/Ask market/);
 await tap('ask');await at('[data-shop-do^="offer-"]').first().tap();await tap('request');
 await back();await back();await tap('leave');
 assert.equal(await at('.cityShop').getAttribute('data-scope'),'group');
 await tap('requests');assert.equal(await at('.bonkOrder').count(),0);await back();
 await page.clock.fastForward(15000);
 await tap('find');
 const offers=at('[data-shop-do^="offer-"]');
 assert.equal(await offers.count(),0);
 await tap('ask');
 assert.ok(await at(shop('ask')).isDisabled());
 await at('#bonkSearch').fill('not a recipe');
 assert.equal(await offers.count(),0);
 await at('#bonkSearch').fill('Mithril');
 assert.match(await offers.first().innerText(),/Mithril/i);
 await offers.first().press('Enter');
 assert.match(await at(shop('request')).innerText(),/12s/);
 await tap('supplied');
 assert.match(await at(shop('request')).innerText(),/4g 50s/);
 await tap('request');
 assert.match(await at('.bonkOrder').innerText(),/Pending[\s\S]*4g 50s/);
 await back();await back();
 for(const action of ['stall','scan','recipe-0','enable'])await tap(action);
 await at('#bonk-own').fill('-5');
 await tap('save');
 assert.equal(await at('#bonk-own').getAttribute('aria-invalid'),'true');
 await at('#bonk-own').fill('305');
 await tap('save');await tap('open');
 assert.match(await at('.bonkReceipt').innerText(),/3s 5c/);
 await tap('confirm');await tap('requests');await tap('accept');
 assert.match(await at('.bonkOrder').first().innerText(),/Accepted[\s\S]*3s 5c/);
 await back();await tap('close');
 assert.equal(await at(shop('close')).count(),0);
 await at('#done').tap();
 await go('bank','.cityShop[data-shop=bank]');
 // Current balance includes the opening snapshot. Session totals exclude it.
 assert.equal(await at('.clamReef strong').innerText(),'106g 61s 22c');
 assert.equal(await at(shop('in')+' b').innerText(),'+18g 92s 3c');
 assert.equal(await at(shop('out')+' b').innerText(),'-58s 40c');
 await tap('activity');
 assert.equal(await at('.clamList .clamItem').count(),5);
 await tap('sources');
 await at('.clamList button').first().tap();
 assert.match(await at('.clamList').innerText(),/Auction mail[\s\S]*18g 30s 10c/);
 await tap('wallet');await tap('week');await tap('trends');
 assert.match(await at('.clamList').innerText(),/No reading/);
 await tap('characters');
 assert.equal(await at('.clamReef strong').innerText(),'169g 24s 67c');
 await tap('person-1');
 assert.match(await at('.clamReef').innerText(),/Last seen/);
 assert.equal(await at(shop('session')).count(),0);
 await at('#done').tap();
 await go('news','.cityShop[data-shop=news]');
 for(const desk of ['news','satire']){
  await tap(desk);
  assert.equal(await at('.critStory').count(),3);
  const title=await at('.critStory strong').first().innerText();
  await at('.critStory').first().press('Enter');
  assert.equal(await at('.cityShop article h2').innerText(),title);
  assert.match(await at('.cityShop article time').innerText(),/^\d{4}-\d\d-\d\d$/);
  assert.equal((await at('.cityShop article small').innerText()).includes('Fiction'),desk==='satire');
  assert.equal(await at('.cityShop a').count(),0);
  await tap('print');
  assert.ok(await at('.critLarge').isVisible());
  await tap('print');
  await tap('another');
  assert.notEqual(await at('.cityShop article h2').innerText(),title);
  await back();
  assert.equal(await at(shop(desk)).getAttribute('aria-pressed'),'true');
 }
 await back();
 await at(launch('news')).waitFor();
 await back();
}

async function maps(page,go){
 const at=s=>page.locator(s);
 const signal=async()=>assert.ok(await at('#bars .cellBars').isVisible(),'Full signal');
 const scan=async expected=>assert.equal(await at('.streets').getAttribute('data-scan'),expected);
 await go('world','.streets');
 await signal();
 await scan('active');
 const sheet=at('.streetSheet');
 const atlas=await sheet.evaluate(async img=>{
  await img.decode();
  const key='WorldMap/'+(document.getElementById('glass').dataset.theme==='Dusk'?'Night':'Day');
  return img.naturalWidth===2048&&img.naturalHeight===2048&&img.src===new URL(cityArt(key),document.baseURI).href;
 });
 assert.ok(atlas,'Expected the packaged day or night atlas');
 assert.equal(await at('.streets [data-stop]:visible').count(),1);
 await page.clock.runFor(3000);
 assert.equal(await at('.streets [data-stop]:visible').count(),3);
 await checkTargets(page,'.streets button');
 const focus=async(key,scale)=>{
  await at('[data-street='+key+']').press('Enter');
  assert.equal(await at('[data-street=fit]').innerText(),scale+'%');
  return sheet.evaluate(img=>img.style.transform);
 };
 assert.notEqual(await focus('west',190),await focus('east',190));
 await focus('locate',400);
 await focus('world',100);
 await at('[data-street=plus]').tap();
 assert.notEqual(await at('[data-street=fit]').textContent(),'100%');
 const start=await sheet.evaluate(img=>img.style.transform);
 await at('.streetViewport').press('ArrowRight');
 assert.notEqual(await sheet.evaluate(img=>img.style.transform),start);
 await at('[data-street=fit]').tap();
 await page.clock.runFor(12000);
 await scan('done');
 await page.clock.fastForward(30000);
 await scan('done');
 for(const [action,view] of [['offers','rides'],['taxi','roles']]){
  await at('[data-street='+action+']').tap();
  await at('.dispatch[data-view='+view+']').waitFor();
  await page.keyboard.press('Escape');
  await scan('done');
 }
 await at('[data-street=search]').press('Enter');
 await scan('active');
 const previous=await at('.streets').elementHandle();
 await at('[data-stop="0"]').focus();
 await at('.streetTip:not([hidden])').waitFor();
 await at('[data-stop="0"]').press('Enter');
 await at('.dispatch[data-view=offers]').waitFor();
 assert.equal(await previous.getAttribute('data-scan'),'stopped');
 await page.keyboard.press('Escape');
 await scan('stopped');
 assert.ok(await at('[data-street=search]').isDisabled());
 await page.clock.fastForward(16000);
 await scan('stopped');
 assert.ok(await at('[data-street=search]').isEnabled());
 await at('[data-stop="0"]').tap();
 await at('[data-dx=offer0]').tap();
 assert.match(await at('.dispatch').innerText(),/Demo only/);
 await at('[data-dx=book]').tap();
 await at('.dispatch[data-view=ride]').waitFor();
 await at('#done').tap();
 await at('#dock [data-app=map]').tap();
 await at('.streets').waitFor();
 await page.keyboard.press('Escape');
 await at('#dock [data-app=messages]').tap();
 assert.match(await at('#openTeam').innerText(),/Last team/);
 await at('#openTeam').tap();
 assert.equal(await at('#reply input').isEditable(),false);
 assert.ok(await at('#reply button').isDisabled());
 await at('#done').tap();
 await page.clock.fastForward(16000);
 await at('#emptyTaxi').tap();
 await at('#dock [data-app=map]').tap();
 await scan('active');
 await page.clock.fastForward(16000);
 await scan('done');
 assert.match(await at('.streetInfo').innerText(),/No drivers/);
 assert.equal(await at('.streets [data-stop]').count(),0);
 await at('[data-street=offers]').tap();
 assert.match(await at('.dispatch').innerText(),/No drivers/);
 await at('#done').tap();
 const calls=[
  [1,'','EFC at North tunnel!'],
  [4,'INC','INC Farm ×2-3!'],
  [4,'Take Mid','Take mid! Secure the next flag!'],
  [5,'Defend','Hold Icewing Bunker!']
 ];
 for(const [field,[spot,action,receipt]] of calls.entries()){
  await at('#field').selectOption(String(field));
  if(field===0)await go('map','.atlasViewport');else await at('#dock [data-app=map]').tap();
  assert.equal(await at('.streets').count(),0);
  await at('[data-spot="'+spot+'"]').tap();
  if(action)await at('[data-action="'+action+'"]').tap();
  if(action==='INC')await at('[data-count="2-3"]').tap();
  assert.equal(await at('#banner').textContent(),receipt);
  assert.deepEqual(await page.evaluate(()=>chat.filter(m=>m.from==='You').map(m=>m.text)),[receipt]);
 }
 await at('#endMatch').tap();
 await signal();
}

// Sample the canvas on every changed frame across a six-second loop. Check the
// controls separately since an opaque painting can still cover the input rail.
async function kektok(page,go,reduced){
 await go('kektok','.wtStage');
 const stage=page.locator('.wtStage');
 if(reduced)await stage.press('Space');
 const stats=await page.locator('.wtFeed>canvas').evaluateHandle(canvas=>{
  const thumb=document.createElement('canvas');
  thumb.width=10;thumb.height=16;
  const g=thumb.getContext('2d',{willReadFrequently:true});
  const progress=canvas.parentNode.querySelector('progress');
  const stats={frames:0,blank:0,wraps:0};
  let last=-1;
  function sample(){
   if(!canvas.isConnected)return;
   if(progress.value!==last){
    if(progress.value<last)stats.wraps++;
    last=progress.value;
    stats.frames++;
    g.drawImage(canvas,0,0,10,16);
    const pixels=new Uint32Array(g.getImageData(0,0,10,16).data.buffer);
    if(new Set(pixels).size<5||pixels.some(p=>(p>>>24)<250))stats.blank++;
   }
   requestAnimationFrame(sample);
  }
  sample();
  return stats;
 });
 await page.clock.runFor(6300);
 const {frames,wraps,blank}=await stats.jsonValue();
 assert.ok(frames>=70&&wraps>=1,'KekTok loop did not advance');
 assert.equal(blank,0);
 for(const [key,clip] of [['ArrowUp',20],['ArrowDown',1],['ArrowDown',2]]){
  await stage.press(key);
  assert.equal(await page.locator('.wtFeed').getAttribute('data-short'),String(clip));
  const fills=await page.locator('.wtFeed>canvas').evaluate(c=>{
   const r=c.getBoundingClientRect(),feed=c.parentNode.getBoundingClientRect();
   return getComputedStyle(c).opacity==='1'&&r.top<=feed.top&&r.bottom>=feed.bottom;
  });
  assert.ok(fills,'The entire scene must stay painted during a swipe');
  await checkTargets(page,'.wtRail button');
 }
 await page.locator('[data-wt=reply]').tap();
 await page.keyboard.press('Escape');
 await page.keyboard.press('Escape');
 await page.locator('.wtFolder').waitFor();
}

async function run(browser,build){
 const reduced=build==='offline',viewport=reduced?{width:360,height:740}:{width:1440,height:960};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:reduced?'reduce':'no-preference'});
 page.setDefaultTimeout(15000);
 page.setDefaultNavigationTimeout(60000);
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 await page.route(/^https?:/,route=>{errors.push('Unexpected network request');return route.abort()});
 page.on('requestfailed',r=>{
  if(r.resourceType()!=='media'||r.failure()?.errorText!=='net::ERR_ABORTED')errors.push(r.resourceType()+' '+r.failure()?.errorText);
 });
 try{
  const file=resolve(__dirname,'../storyboard/dist',build,'phone/index.html');
  const url=reduced?await portablePhone(page,file):pathToFileURL(file).href;
  const now=new Date('2027-01-15T13:05:00');
  await page.clock.install({time:now});
  await page.clock.pauseAt(new Date(+now+60000));
  const go=async(hash,selector)=>{
   await page.goto(url+'#'+hash);
   await page.locator(selector).waitFor();
  };
  await go('home','#apps');
  await page.addStyleTag({content:'#home .application span,.wtFolder .application span,.cityShop button,.streets button{font-family:Verdana,"DejaVu Sans",sans-serif !important}'});
  if(reduced){
   await page.locator('#apps [data-app=settings]').tap();
   await page.locator('button[data-theme=Dusk]').tap();
   await page.locator('#done').tap();
  }
  await home(page);
  await pickups(page,go);
  await music(page);
  await shops(page,go);
  await maps(page,go);
  await kektok(page,go,reduced);
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · Home, Apps, SpotiFight login and controls, reminders, BonkBay, ClamCents, Daily Crit, town, Taxi, four battlefields and KekTok');
 }catch(error){
  console.error(build+' '+new URL(page.url()).hash,errors);
  throw error;
 }finally{await page.close()}
}

(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
