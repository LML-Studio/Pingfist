'use strict';

// Only the packaged phone, fictional samples and bundled audio in a fresh profile.
const assert=require('node:assert/strict');
const {readFileSync,statSync}=require('node:fs');
const {resolve,sep}=require('node:path');
const {chromium}=require('playwright-core');
const portablePhone=require('./story-fixture.cjs');

const folder=['wartalk','music','taxi','doughdash','craft','bank','news','radio'];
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
 await checkTargets(page,'#apps .application,#dock .application,#musicWidget button');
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
 assert.equal(await at('#alerts .alert').count(),0);
 assert.ok(await at('#alerts').isHidden());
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
 for(const [field,values] of [['0',['~2:00','~0:30']],['1',['~1:30','~1:30']]]){
  await at('#field').selectOption(field);
  await at('#regen').tap();await at('#berserk').tap();
  assert.deepEqual(await at('#picks [data-pickup] b').allTextContents(),values);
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
 assert.deepEqual(await at('#picks [data-pickup] b').allTextContents(),['~0:18','~0:13']);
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
 assert.match(await at('.clamReef').innerText(),/Partial total · 4\/5/);
 assert.deepEqual(await at('.clamPerson b').allTextContents(),['106g 61s 22c','31g 21s 16c','0c','No data']);
 await checkTargets(page,'.cityShop button');
 await tap('person-1');
 assert.match(await at('.clamReef').innerText(),/Last seen/);
 assert.equal(await at(shop('session')).count(),0);
 await back();
 for(const [id,value,caption,detail] of [
  ['person-2','0c',/Last seen/,/Seen on 12-29 · 0c/],
  ['person-3','No data',/Log in to confirm/,/No reading/]
 ]){
  await tap(id);
  assert.equal(await at('.clamReef strong').innerText(),value);
  assert.match(await at('.clamReef').innerText(),caption);
  assert.match(await at(shop('trends')).innerText(),detail);
  for(const side of ['in','out'])assert.equal(await at(shop(side)+' b').innerText(),value);
  await checkTargets(page,'.cityShop button');
  await tap('trends');
  assert.equal(await at('.clamList strong').nth(1).innerText(),value==='0c'?'0c':'No reading');
  await back();await tap('activity');
  assert.equal(await at('.clamItem').count(),0);
  await back();await back();
  assert.equal(await at('.clamReef strong').innerText(),'169g 24s 67c');
 }
 await tap('crewOlder');
 assert.equal(await at('.clamPerson b').innerText(),'31g 42s 29c');
 await tap('person-4');
 assert.match(await at('.clamReef').innerText(),/Hazel/);
 await back();
 assert.ok(await at(shop('person-4')).evaluate(b=>b===document.activeElement));
 await tap('crewNewer');await tap('person-0');
 assert.equal(await at('.clamReef strong').innerText(),'106g 61s 22c');
 assert.equal(await at(shop('out')+' b').innerText(),'-58s 40c');
 await at('#done').tap();
 await at('#apps [data-app=media]').tap();
 await at(launch('bank')).tap();await tap('characters');
 assert.equal(await at(shop('person-1')+' b').innerText(),'31g 21s 16c');
 await at('#done').tap();
 await go('news','.cityShop[data-shop=news]');
 await dailyCrit(page);
 await back();
 await at(launch('news')).waitFor();
 await back();
}

async function dailyCrit(page){
 const at=s=>page.locator(s),tap=id=>at(shop(id)).tap();
 const paper=name=>readFileSync(resolve(__dirname,'../tools/news',name),'utf8').replace(/^\uFEFF/,'').trim();
 const desks={news:'WoW Forever',satire:'Tavern Talk'};
 const art=new Set();
 const picture=async(locator,item)=>{
  const result=await locator.locator('img.critPhoto').evaluate(async(img,id)=>{
   await img.decode();
   return [img.src===new URL(cityArt('News/'+id),document.baseURI).href,img.naturalWidth,img.naturalHeight];
  },item.art);
  assert.deepEqual(result,[true,512,256],item.title);
 };
 const stamp=paper('updated.txt');
 assert.deepEqual(await at('.cityShop nav button').allTextContents(),[...Object.values(desks),'Crime News']);
 assert.equal(await at(shop('pvp')).getAttribute('aria-pressed'),'true');
 assert.doesNotMatch(await page.evaluate(()=>JSON.stringify(cityNews)),/https?:|www\.|"source"/i);
 const body=at('#page'),offset=()=>body.evaluate(n=>n.scrollTop);
 const article=at('.cityShop article');
 const reports=await at('.critStory strong').allTextContents();
 assert.equal(reports.length,5);
 assert.equal(new Set(reports).size,5);
 assert.ok(await body.evaluate(n=>n.scrollHeight>n.clientHeight));
 assert.doesNotMatch(await at('.cityShop').innerText(),/Wowhead|Blizzard|https?:|www\./i);
 const samples=await page.evaluate(()=>pvpSample().rows(1).slice(-5).reverse());
 assert.equal(samples.length,5);
 const cuts=['Wanted','Alarm','Witness','Hound','Clue'];
 const lead=at('.critPhoto').first();
 await lead.hover();
 await page.mouse.wheel(0,140);
 await page.waitForFunction(()=>document.getElementById('page').scrollTop>0,null,{polling:50});
 await body.evaluate(n=>n.scrollTop=0);
 const {x,y,width,height}=await lead.boundingBox();
 await page.mouse.move(x+width/2,y+height*.8);
 await page.mouse.down();
 await page.mouse.move(x+width/2,y+height*.2,{steps:5});
 assert.ok(await offset()>0);
 await page.mouse.move(x+width/2,y+height*.8,{steps:4});
 await page.mouse.up();
 assert.equal(await article.count(),0);
 for(let i=0;i<reports.length;i++){
  const story=at('.critStory').nth(i),sample=samples[i];
  await story.scrollIntoViewIfNeeded();
  await story.press('Enter');
  assert.equal(await article.locator('h2').textContent(),reports[i]);
  assert.equal(await offset(),0);
  assert.equal(await article.locator('small').innerText(),await page.evaluate(row=>
   (row.win?'Victory':'Defeat')+' · '+maps[row.map]+' · '+row.date,sample));
  assert.ok(await article.locator('.critPhoto').evaluate(async(img,key)=>{
   await img.decode();
   return img.naturalWidth===512&&img.src===new URL(cityArt('DailyCrit/'+key),document.baseURI).href;
  },cuts[i]));
  assert.deepEqual(await article.locator('dd').allTextContents(),
   ['k','d','hk','honor','rep','rp'].map(k=>String(sample[k])));
  if(!i){
   await checkTargets(page,'.cityShop footer button');
   await tap('down');
   assert.ok(await offset()>0);
   await tap('up');
   assert.equal(await offset(),0);
   await tap('print');
   assert.equal(await article.locator('img').count(),0);
   await tap('print');
  }
  await page.keyboard.press('Escape');
  assert.ok(await story.evaluate(n=>n===document.activeElement));
  assert.equal(await story.locator('.critStatus').innerText(),'Read');
 }
 assert.ok(await offset()>0);
 await at('.critStory').last().tap();
 await tap('another');
 assert.equal(await article.locator('h2').textContent(),reports[0]);
 await tap('return');
 for(const [desk,name] of Object.entries(desks)){
  const items=JSON.parse(paper('edition/'+desk+'.json')).sort((a,b)=>
   (b.date+(b.published||'')).localeCompare(a.date+(a.published||''))||a.id.localeCompare(b.id));
  const news=desk==='news';
  assert.ok(news?items.length>=10:items.length===6);
  await tap(desk);
  assert.equal(await at('#title time').innerText(),stamp);
  assert.equal(await at('.critStory').count(),items.length);
  assert.equal(await at(shop('next')).count(),0);
  assert.doesNotMatch(await at('.cityShop').innerText(),/satire|fiction|https?:|www\./i);
  assert.equal(await at('.cityShop a').count(),0);
  await checkTargets(page,'.cityShop nav button');
  for(let i=0;i<items.length;i++){
   const item=items[i],card=at('.critStory').nth(i);
   const credit=news?(item.source.startsWith('https://www.wowhead.com/forever/news/')?'Wowhead':'Blizzard')+' · ':'';
   assert.ok(!art.has(item.art),item.art);
   art.add(item.art);
   assert.equal(await card.locator('strong').innerText(),item.title);
   assert.equal(await card.locator('span small').innerText(),credit+item.date);
   assert.equal(await card.locator('.critStatus').innerText(),'Unread');
   await picture(card,item);
   await card.scrollIntoViewIfNeeded();
   await card.press('Enter');
   assert.equal(await article.locator('h2').innerText(),item.title);
   assert.equal(await article.locator('small').innerText(),name+' · '+credit+item.date);
   assert.deepEqual(await article.locator('p').allTextContents(),item.body);
   assert.equal(await article.locator('a').count(),0);
   assert.doesNotMatch(await article.innerText(),/satire|fiction|https?:|www\./i);
   await picture(article,item);
   if(!i){
    await tap('print');
    assert.ok(await at('.critLarge').isVisible());
    assert.equal(await article.locator('img').count(),0);
    assert.deepEqual(await article.locator('p').allTextContents(),item.body);
    await tap('print');
   }
   await page.keyboard.press('Escape');
   assert.ok(await card.evaluate(b=>b===document.activeElement));
   assert.equal(await card.locator('.critStatus').innerText(),'Read');
  }
  await at('.critStory').last().tap();
  await tap('another');
  assert.equal(await article.locator('h2').innerText(),items[0].title);
  await tap('return');
  assert.equal(await at(shop(desk)).getAttribute('aria-pressed'),'true');
 }
 await tap('news');
 await at('.critStory').last().scrollIntoViewIfNeeded();
 const before=await offset();
 assert.ok(before>0);
 await tap('satire');await tap('news');
 assert.equal(await offset(),before);
 await page.keyboard.press('Escape');
 await at(launch('news')).press('Enter');
 assert.deepEqual(await at('.critStatus').allTextContents(),reports.map(()=>'Read'));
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
 await checkTargets(page,'.streets button:visible');
 const snap=async name=>{
  if(process.env.IPEEL_STREET_PROOF)await at('#handset').screenshot({path:resolve(process.env.IPEEL_STREET_PROOF,(await at('#glass').getAttribute('data-theme'))+'-'+name+'.png')});
 };
 await snap('world');
 const focus=async(key,scale)=>{
  await at('[data-street='+key+']').press('Enter');
  assert.equal(await at('[data-street=fit]').innerText(),scale+'%');
  return sheet.evaluate(img=>img.style.transform);
 };
 const west=await focus('west',190);
 assert.ok(await at('.streetLabels').getByText('Teldrassil').isVisible());
 await snap('west');
 assert.notEqual(west,await focus('east',190));
 await snap('east');
 await focus('locate',400);
 await snap('local');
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
 assert.match(await at('.streetInfo').innerText(),/5 offers/);
 await at('[data-stop="1"]').click({button:'right'});
 await at('.dispatch[data-view=routes]').waitFor();
 await at('[data-dx=trace]').tap();
 assert.ok(await at('.streetLine line').isVisible());
 await snap('line');await checkTargets(page,'.streets button:visible');
 await at('[data-street=clear]').tap();
 assert.ok(await at('.streetLine line').isHidden());
 await at('[data-stop="1"]').tap();
 await at('.dispatch[data-view=quote]').waitFor();
 assert.match(await at('.dxTicket').innerText(),/Fenn.*1g 50s/s);
 await snap('quote');await checkTargets(page,'.dispatch button');
 await at('[data-dx=book]').tap();
 const stale=await at('[data-dx=confirmRide]').elementHandle();
 await at('[data-dx=withdraw]').tap();
 await stale.evaluate(b=>b.click());
 assert.equal(await at('[data-dx=confirmRide]').count(),0);
 await at('[data-dx=cancel]').tap();
 assert.ok(await at('[data-stop="1"]').isHidden());
 assert.match(await at('.streetInfo').innerText(),/4 offers/);
 await at('[data-stop="0"]').tap();
 await at('[data-dx=offer0]').tap();await at('[data-dx=change]').tap();
 await at('[data-dx=cancel]').tap();
 await page.keyboard.press('Escape');
 const label=await at('[data-stop="0"]').getAttribute('aria-label');
 assert.equal(label.match(/Theron/g)?.length,1);
 assert.match(label,/Theron · 2g 50s/);
 await at('[data-stop="0"]').tap();
 await at('[data-dx=offer0]').tap();
 assert.match(await at('.dispatch').innerText(),/Demo only/);
 await at('[data-dx=book]').tap();
 await at('[data-dx=confirmRide]').tap();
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
 for(const [key,clip] of [['ArrowUp',23],['ArrowDown',1],['ArrowDown',2]]){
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
 // Reproduce the shared origin of the site and its film sheets so the canvas
 // stays readable. Serve only built local files and reject all other requests.
 const base=resolve(__dirname,'../storyboard/dist',build);
 await page.route(/^https?:/,route=>{
  const url=new URL(route.request().url()),file=resolve(base,'.'+url.pathname);
  if(!reduced&&url.origin==='https://ipeel.test'&&file.startsWith(base+sep)&&statSync(file,{throwIfNoEntry:false})?.isFile())
   return route.fulfill({path:file});
  errors.push('Unexpected network request');return route.abort();
 });
 page.on('requestfailed',r=>{
  if(r.resourceType()!=='media'||r.failure()?.errorText!=='net::ERR_ABORTED')errors.push(r.resourceType()+' '+r.failure()?.errorText);
 });
 try{
  const file=resolve(base,'phone/index.html');
  const url=reduced?await portablePhone(page,file):'https://ipeel.test/phone/index.html';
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
