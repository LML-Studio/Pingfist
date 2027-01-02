'use strict';
// Synthetic studio fixtures only. Never open a player profile or request device vibration.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const large={width:1920,height:1080},small={width:320,height:680};
const url=build=>pathToFileURL(resolve(__dirname,'../storyboard/dist',build,'phone/index.html')).href;
const proof=process.env.IPEEL_DIAL_PROOF;
async function capture(page,name){
 if(!proof)return;
 const frame=page.locator('#fit');
 await frame.scrollIntoViewIfNeeded();
 const {x,y,width,height}=await frame.boundingBox();
 const margin=Math.min(21,x);
 await page.screenshot({path:resolve(proof,name+'-'+page.viewportSize().width+'.png'),
  clip:{x:x-margin,y,width:width+2*margin,height}});
}

async function calls(page,build){
 const mobile=build==='offline',find=s=>page.locator(s),tap=s=>find(s).tap();
 const sent=()=>page.evaluate(()=>chat.filter(m=>m.from==='You').map(m=>m.text));
 const size=async expected=>{
  await page.waitForFunction(scale=>{
   const s=el('stage'),width=el('picks').hidden?430:508,height=(mode==='dock'?410:820)+84;
   const ratio=Math.min(1.14,(s.clientWidth-40)/width,(s.clientHeight-8)/height);
   const frame=el('fit').getBoundingClientRect();
   return Math.abs(frame.width-width*ratio*scale)<.1&&Math.abs(frame.height-height*ratio*scale)<.1;
  },expected);
 };
 await page.goto(url(build)+'#home');
 await size(mobile?1:.85);
 await page.setViewportSize(mobile?large:small);
 await size(mobile?0.85:1);
 await page.setViewportSize(mobile?small:large);
 await size(mobile?1:.85);
 await find('#readTip').waitFor();
 const keys=find('.dcGrid [data-quick]');
 const preview=find('#callPreview');
 const inspect=async count=>{
  assert.equal(await keys.count(),count);
  await find('#fit').scrollIntoViewIfNeeded();
  const checked=await keys.evaluateAll(buttons=>{
   const page=document.getElementById('page'),bounds=page.getBoundingClientRect();
   const unique=new Set(),problems=[];
   for(const button of buttons){
    const r=button.getBoundingClientRect(),label=button.querySelector('b'),art=button.querySelector('svg');
    if(!art||!label||!button.title.includes('\n')||label.getBoundingClientRect().top<art.getBoundingClientRect().bottom-1||
       button.scrollHeight>button.clientHeight+1||button.scrollWidth>button.clientWidth+1||
       r.left<bounds.left-1||r.right>bounds.right+1||r.bottom>bounds.bottom+1||
       !button.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)))problems.push(button.dataset.quick);
    unique.add(art.innerHTML);
   }
   if(page.scrollHeight>page.clientHeight+1||page.scrollWidth>page.clientWidth+1)problems.push('overflow');
   return [unique.size,problems];
  });
  assert.deepEqual(checked,[count,[]]);
 };
 await page.selectOption('#field','town');
 await tap('#dock [data-app=call]');
 await inspect(24);
 assert.equal(await find('.dcGrid [aria-disabled=true]').count(),24);
 await find('[data-quick=heal]').hover();
 assert.match(await preview.textContent(),/Solo .*No group.*Could I get a heal/);
 await capture(page,'solo');
 const old=await find('[data-quick=mana]').elementHandle();
 await page.mouse.move(1,1);
 await page.selectOption('#group','3');
 await tap('#dock [data-app=call]');
 await inspect(24);
 const beforeStale=await preview.innerText();
 await old.evaluate(n=>n.click());
 assert.equal(await preview.innerText(),beforeStale);
 assert.doesNotMatch(beforeStale,/Simulated/);
 assert.deepEqual(await keys.locator('b').allTextContents(),[
  'Heal','Mana','Dispel','Backup','Magic','Curse','Poison','Disease','Bleed','Purge','Enrage','Retreat',
  'INC','Clear','Attack','Defend','Hold flag','Cap now','Take mid','Regroup','Protect','Get flag','Intercept','Charge'
 ]);
 await find('[data-quick=heal]').focus();
 await page.keyboard.press('ArrowRight');
 assert.match(await preview.textContent(),/^PartyI am low on mana\.$/);
 await page.keyboard.press('ArrowDown');
 assert.match(await preview.textContent(),/Remove my curse/);
 await page.keyboard.press('Enter');
 assert.match(await preview.textContent(),/^Simulated .*Party/);
 await find('[data-quick=guard]').hover();
 assert.match(await preview.textContent(),/Protect our flag carrier!/);
 assert.equal(await find('[data-quick=guard]').getAttribute('title'),'Protect our flag carrier!\nParty');
 await capture(page,'party');
 await tap('[data-quick=offense]');
 assert.match(await preview.textContent(),/^Simulated .*PartyGo offense together!/);
 await page.keyboard.press('Escape');
 assert(await find('#home').isVisible());
 assert.deepEqual(await sent(),[]);
 for(const [field,name,cell,now] of [[0,'Thalen',4,['protect']],[1,'Tilly',7,[]],[2,'Kora',9,['Hold','Cap Now']],[3,'Bram',2,[]]]){
  await page.selectOption('#field',String(field));
  if(field===2){
   await tap('#dock [data-app=call]');
   assert.equal(await find('.dcLine [data-direct]').getAttribute('data-action'),'Take Mid');
   await capture(page,'take-mid');
   await tap('.dcHang');
   await find('#flag').check();
  }
  await tap('#dock [data-app=call]');
  await find('#fit').scrollIntoViewIfNeeded();
  const face=find('.dcOperator .partnerPortrait');
  assert.equal(await find('.dcOperator').getAttribute('aria-label'),"Tel'Abim operator "+name);
  assert.equal(await face.evaluate(n=>n.style.getPropertyValue('--cell')),cell%4*100/3+'% '+Math.floor(cell/4)*100/3+'%');
  if(field===0)assert(await face.evaluate(async n=>{
   const picture=new Image();
   picture.src=getComputedStyle(n,'::after').backgroundImage.slice(5,-2);
   await picture.decode();
   return picture.naturalWidth===picture.naturalHeight&&picture.naturalWidth>=1024;
  }));
  assert.deepEqual(await find('.dcLine [data-direct]').evaluateAll(a=>a.map(b=>b.dataset.action)),now);
  assert(await find('#page').evaluate(p=>{
   const bounds=p.getBoundingClientRect(),face=p.querySelector('.dcOperator').getBoundingClientRect();
   const fits=b=>{
    const r=b.getBoundingClientRect();
    return b.scrollWidth<=b.clientWidth+1&&r.top>=bounds.top&&r.bottom<=bounds.bottom+1&&
     b.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2));
   };
   return Math.abs(face.left+face.width/2-bounds.left-bounds.width/2)<1&&face.width>bounds.width*.4&&
    p.scrollHeight===p.clientHeight&&[...p.querySelectorAll('button')].every(fits);
  }),name+' portrait and hit areas');
  await capture(page,field===1?'after':name);
  await tap('[data-aid]');
  await inspect(12);
  assert.match(await find('[data-quick=mana]').getAttribute('title'),/^I am low on mana\.\nLeft click +\/bg .*Right click +\/rw/);
  await tap('[data-quick=magic]');
  assert.match(await preview.textContent(),/^Simulated .*\/bgDispel magic on me, please!/);
  await find('[data-quick=poison]').click({button:'right'});
  assert.match(await preview.textContent(),/^Simulated .*\/rwCure poison on me, please!/);
  if(field===1)await capture(page,'support');
  if(field%2)await tap('[data-leave]');else await page.keyboard.press('Escape');
  assert(await find('.dcOperator').isVisible());
  assert.deepEqual(await sent(),[]);
  await tap('.dcHang');
 }
 await page.selectOption('#field','1');
 await find('[data-demo=call]').press('Enter');
 assert(await find('[data-action=INC]').evaluate(n=>n===document.activeElement));
 await page.keyboard.press('Enter');
 await find('[data-location="2"]').press('Enter');
 await find('[data-count="2-3"]').evaluate(n=>{window.oldCount=n});
 await find('#noSignal').check();
 assert.equal(await find('.dcOffline h2').innerText(),'No signal');
 assert.match(await find('#signalHint').innerText(),/Turn off/);
 assert.equal(await find('.dcRadio rect').count(),4);
 assert.equal(await find('#bars .cellBars').isVisible(),false);
 assert.equal(await find('#bars .cellLost').isVisible(),true);
 assert.equal(await find('#bars rect:visible').count(),2);
 assert.equal(await find('#volumeUp:enabled,#volumeDown:enabled').count(),2);
 assert.equal(await find('[data-action],[data-count],[data-location]').count(),0);
 await capture(page,'offline');
 await page.keyboard.press('Escape');
 assert(await find('#home').isVisible());
 await tap('#power');
 assert.equal(await find('#bars .cellBars').isVisible(),false);
 assert.equal(await find('#bars .cellLost').isVisible(),true);
 await tap('#power');
 await tap('#mast [href="#build"]');
 if(mobile)await page.selectOption('#buildSelect','calls');
 else await tap('[data-build=calls]');
 assert.match(await find('#buildDetail > a').innerText(),/Turn off Preview no signal/);
 await tap('#buildDetail > a');
 await find('#noSignal').uncheck();
 assert(await find('#bars .cellBars').isVisible());
 assert.equal(await find('#bars .cellLost').isVisible(),false);
 assert(await find('#volumeUp').isEnabled());
 await page.evaluate(()=>window.oldCount.click());
 assert.deepEqual(await sent(),[]);
 assert(await find('.dcOperator').isVisible());
 await tap('[data-action=INC]');await tap('[data-location="2"]');await tap('[data-count="2-3"]');
 assert.deepEqual(await sent(),['INC Blacksmith ×2-3!']);

 await page.selectOption('#field','0');
 await find('#noSignal').check();
 await tap('.dcHang');await tap('#dock [data-app=map]');await tap('[data-spot="1"]');
 assert(await find('.dcOffline').isVisible());
 await tap('.dcHang');
 assert(await find('.atlas').isVisible());
 assert.deepEqual(await sent(),[]);
 await find('#noSignal').uncheck();
 await tap('#endMatch');
 assert.match(await find('#signalHint').innerText(),/New game/);
 assert(await find('#noSignal').isDisabled());
 assert(await find('.dcOffline').isVisible());
 await tap('#reset');
 assert(await find('#bars .cellBars').isVisible());
 assert.equal(await find('#bars .cellLost').isVisible(),false);
 await tap('#dock [data-app=map]');await tap('[data-spot="1"]');
 assert.deepEqual(await sent(),['EFC at North tunnel!']);

 // Old untouched layouts stored a literal 1. New full-size choices survive a reload.
 const layout=async value=>{
  await page.evaluate(v=>localStorage.setItem('ipeel.layout.v1',JSON.stringify(v)),value);
  await page.reload();
 };
 await layout({open:{scale:1},dock:{scale:.7}});
 await size(mobile?1:.85);await tap('#power');await size(.7);
 await layout({open:{scale:.75},dock:{scale:1},pocketSize:1});
 await size(.75);await tap('#power');await size(1);
}

async function startup(page,build){
 // Measure Web Audio before playback and use the real CSS keyframes for both beats.
 await page.addInitScript(()=>{
  window.motor={contexts:0,levels:[],stops:0};
  window.AudioContext=class extends window.AudioContext{
   constructor(opts){super(opts);window.motor.contexts++}
   createBufferSource(){
    const src=super.createBufferSource(),start=src.start.bind(src),stop=src.stop.bind(src);
    src.start=(...args)=>{
     if(Math.round(src.buffer.duration*1000)===435){
      const data=src.buffer.getChannelData(0),rate=src.buffer.sampleRate;
      const peak=(a,b)=>data.subarray(a*rate,b*rate).reduce((v,x)=>Math.max(v,Math.abs(x)),0);
      window.motor.levels.push([peak(0,.19),peak(.20,.235),peak(.24,.435)]);
      src.stop=(...a)=>{window.motor.stops++;return stop(...a)};
     }
     return start(...args);
    };
    return src;
   }
  };
 });
 await page.clock.install({time:new Date('2026-12-01T12:00:00Z')});
 await page.clock.pauseAt(new Date('2026-12-01T12:01:00Z'));
 await page.emulateMedia({reducedMotion:'no-preference'});
 await page.goto(url(build));
 const motor=()=>page.evaluate(()=>window.motor);
 const motion=()=>page.evaluate(()=>['handset','::before','::after'].map(s=>{
  const css=s==='handset'?getComputedStyle(el(s)):getComputedStyle(el('fit'),s);
  return [css.animationName,css.animationDuration,css.animationIterationCount];
 }));
 assert.deepEqual(await motion(),['wakeBuzz','wakeRipple','wakeRipple'].map(name=>[name,'0.24s','2']));
 assert.equal((await motor()).contexts,0,'Autoplay must stay silent');
 await page.clock.fastForward(2500);
 assert.equal(await page.locator('#devicePreview').count(),0);
 // Seek the rendered keyframes with the clock paused, without a trusted gesture.
 const names=await page.evaluate(()=>{
  el('runIntro').click();
  window.pulses=el('fit').getAnimations({subtree:true}).filter(a=>a.animationName?.startsWith('wake'));
  for(const a of window.pulses)a.pause();
  return window.pulses.map(a=>a.animationName).sort();
 });
 assert.deepEqual(names,['wakeBuzz','wakeRipple','wakeRipple']);
 for(const t of [86,220,326]){
  const [offset,alpha]=await page.evaluate(ms=>{
   for(const a of window.pulses)a.currentTime=ms;
   return [parseFloat(getComputedStyle(el('handset')).translate),Number(getComputedStyle(el('fit'),'::before').opacity)];
  },t);
  assert(t===220?offset===0&&alpha<.1:offset>2&&alpha>.4&&alpha<.8,'Double pulse at '+t+' ms');
  await capture(page,'buzz-'+t);
 }
 await page.clock.runFor(550);
 assert.equal((await motor()).contexts,0);
 await page.keyboard.press('Escape');
 await page.locator('#runIntro').click();
 await page.clock.runFor(30);
 const {levels}=await motor();
 assert.equal(levels.length,1);
 const [first,gap,second]=levels[0];
 assert(first>.1&&first<.5&&gap===0&&second>.1&&second<.5);
 await page.keyboard.press('Escape');
 assert.equal((await motor()).stops,1);
 assert.equal((await motion())[0][0],'none');
 await page.emulateMedia({reducedMotion:'reduce'});
 await page.locator('#runIntro').click();
 await page.clock.runFor(30);
 assert((await motion()).every(([name])=>name==='none'));
 await capture(page,'reduced');
 assert.equal((await motor()).levels.length,2,'Reduced motion preserves enabled sound');
 await page.keyboard.press('Escape');
 await page.evaluate(()=>localStorage.setItem('pingfist.phone.feedback.v1',JSON.stringify({enabled:false,volume:38})));
 await page.reload();
 await page.locator('#runIntro').click();
 await page.clock.runFor(550);
 assert.equal((await motor()).contexts,0,'Muted boot cannot create an audio context');
}

(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{
  for(const build of ['offline','web']){
   const page=await browser.newPage({viewport:build==='offline'?small:large,reducedMotion:'reduce',hasTouch:true});
   page.setDefaultTimeout(12000);
   page.setDefaultNavigationTimeout(45000);
   const errors=[];
   page.on('pageerror',e=>errors.push(e.message));
   page.on('requestfailed',r=>errors.push(r.resourceType()));
   page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('External request')});
   await calls(page,build);
   await startup(page,build);
   assert.deepEqual(errors,[]);
   await page.close();
   console.log('PASS '+build+' · 24 party keys, 12 support keys, 4 operators, signal loss and recovery, stale counts, sizing, double buzz, mute and reduced motion');
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
