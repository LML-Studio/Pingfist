'use strict';
// Measure actual synthesized samples before playback. No system audio capture.
const {chromium}=require('playwright-core');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');

async function run(browser,build){
 const viewport=build==='offline'?{width:1366,height:900}:{width:390,height:844};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:'reduce'});
 page.setDefaultTimeout(4500);
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('unexpected network request')});
 const app=name=>'.application[data-app="'+name+'"]';
 const audio=()=>page.evaluate(()=>window.measure);
 const tap=async selector=>page.locator(selector).first().tap();
 const count=async()=>(await audio()).events.length;
 const url=pathToFileURL(resolve('storyboard/dist',build,'phone/index.html')).href;
 await page.addInitScript(()=>{
  if(location.hash==='#silent'){window.AudioContext=undefined;window.webkitAudioContext=undefined;return}
  const measure=window.measure={contexts:0,events:[],stops:0};
  const Original=window.AudioContext;
  window.AudioContext=class extends Original{
   constructor(options){super(options);measure.contexts++}
   createGain(){const gain=super.createGain();window.testGain=gain;return gain}
   createBufferSource(){
    const voice=super.createBufferSource(),start=voice.start.bind(voice),stop=voice.stop.bind(voice);
    voice.start=(...args)=>{
     const samples=voice.buffer.getChannelData(0);
     let peak=0,squares=0;
     for(const x of samples){peak=Math.max(peak,Math.abs(x));squares+=x*x}
     measure.events.push({ms:Math.round(voice.buffer.duration*1000),peak,rms:Math.sqrt(squares/samples.length),gain:window.testGain.gain.value});
     return start(...args);
    };
    voice.stop=(...args)=>{measure.stops++;return stop(...args)};
    return voice;
   }
  };
 });
 const once=async(label,action)=>{
  const before=await count();await action();
  await page.waitForFunction(n=>window.measure.events.length>n,before).catch(()=>assert.fail('No sound for '+label));
  await page.waitForTimeout(50);
  const result=await audio();
  assert.equal(result.events.length,before+1,label+' should have one sound');
  return result.events.at(-1).ms;
 };
 const expectTap=selector=>once(selector,()=>tap(selector));
 try{
  await page.goto(url);
  await page.locator('#clock').waitFor();
  // Observe first-run delivery before measuring a single tap. Its independent
  // 1 s tick could otherwise be counted against the side key on slower CI.
  await page.locator('#readTip').waitFor();
  assert.equal(await count(),0,'An untouched first launch stays silent');
  await page.evaluate(()=>{phoneSounds.init();phoneSounds.ring()});
  assert.equal((await audio()).contexts,0,'Audio is lazy');
  const opening=await expectTap(app('messages'));
  await expectTap('#openTeam');
  const key=await once('Team input',()=>page.locator('#reply input').press('a'));
  assert.notEqual(key,opening);
  await once('Send with Enter',()=>page.locator('#reply input').press('Enter'));
  await expectTap('#done');
  const notification=await once('Incoming message',()=>page.evaluate(()=>phoneSounds.notify()));
  assert.notEqual(notification,opening);
  const silent=await count();
  await tap('#volumeUp');await tap('#volumeDown');
  await page.waitForTimeout(120);
  assert.equal(await count(),silent,'Side volume keys never play a sound');
  const swipe=await expectTap('#pageTwo');
  const launch='[data-launcher="atlasloot"]';
  await expectTap(launch);
  await expectTap('[data-lx=close]');
  await once('Launcher alternate action',()=>page.locator(launch).click({button:'right'}));
  await expectTap('[data-lx=close]');
  const across=async selector=>{
   const node=page.locator(selector).first();
   await node.scrollIntoViewIfNeeded();const b=await node.boundingBox();
   const x=b.x+b.width*.5,y=b.y+b.height*.35;
   await page.mouse.move(x,y);await page.mouse.down();
   await page.mouse.move(x+(selector===launch?100:-100),y,{steps:6});await page.mouse.up();
  };
  assert.equal(await once('Swipe home',()=>across(launch)),swipe);
  await once('Dismiss alert',()=>across('#alerts [data-message]'));
  await expectTap(app('clock'));
  await expectTap('[data-tp-tab=stopwatch]');
  await expectTap('[data-tp=start]');
  await expectTap('[data-tp=lap]');
  await expectTap('[data-tp=pause]');
  await expectTap('[data-tp-tab=timer]');
  await expectTap('[data-tp=edit]');
  await once('Timer minutes',()=>page.fill('#tpMinutes','00'));
  await once('Timer seconds',()=>page.fill('#tpSeconds','01'));
  await expectTap('[data-tp=start]');
  const beforeRing=await count();
  await page.locator('#timepieceAlert[open]').waitFor();
  assert.equal(await count(),beforeRing+1,'The timer starts ringing');
  await expectTap('[data-tp=stop]');
  assert.equal(await page.locator('#timepieceAlert').isVisible(),false);
  assert((await audio()).events.every(({peak,rms})=>peak>.01&&peak<.5&&rms>.001),'Check initial samples');
  await expectTap('#done');
  await expectTap(app('settings'));
  assert.equal(await page.locator('#soundPanel').evaluate(el=>el.scrollWidth<=el.clientWidth+1),true);
  const test=await expectTap('#soundTest');
  assert.notEqual(test,key);
  await once('Volume keyboard step',()=>page.locator('#soundVolume').press('ArrowRight'));
  const volume=await page.locator('#soundVolume').inputValue();
  await expectTap('#soundTest');
  assert(Math.abs((await audio()).events.at(-1).gain-Number(volume)/100)<.001);
  await once('Wording selector',()=>page.selectOption('#editor select','efc'));
  await tap('#soundEnabled');
  assert.equal(await page.locator('#soundTest').isDisabled(),true);
  const muted=await count();
  await tap('#done');await tap(app('settings'));await page.evaluate(()=>{phoneSounds.ring();phoneSounds.notify()});
  await page.waitForTimeout(120);
  assert.equal(await count(),muted);
  assert.equal((await audio()).contexts,1,'Reuse the audio context');
  await page.reload();
  await tap(app('settings'));
  assert.equal(await page.locator('#soundEnabled').isChecked(),false);
  assert.equal(await page.locator('#soundVolume').inputValue(),volume);
  assert.equal((await audio()).contexts,0,'Muted reload stays silent');
  await expectTap('#soundEnabled');
  const alarm=await once('Idempotent alarm',()=>page.evaluate(()=>{phoneSounds.ring();phoneSounds.ring()}));
  assert(alarm>test);
  await page.evaluate(()=>phoneSounds.stopRing());
  const stopped=await count();
  assert((await audio()).stops>=1);
  await page.waitForTimeout(1050);
  assert.equal(await count(),stopped);
  await page.evaluate(()=>phoneSounds.ring());
  await page.waitForTimeout(6000);
  const events=(await audio()).events;
  assert.equal(events.length-stopped,6,'The alarm must stop by itself');
  assert(events.every(({peak,rms})=>peak>.01&&peak<.5&&rms>.001),'No silent or overloaded buffers');
  await page.goto(url+'?fallback#silent');
  await tap(app('settings'));
  assert.equal(await page.locator('#soundTest').isDisabled(),true);
  assert.match(await page.locator('.soundStatus').textContent(),/unavailable/i);
  await tap('#done');await tap('#volumeUp');
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · Phone feedback, typing, launchers, mute, volume, alarm limits and fallback');
 }finally{await page.close()}
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
