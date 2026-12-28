// Browser sketches only. No roster, account, camera, player or real-world display access.
const {chromium}=require('playwright-core');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');
async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1366,height:900},hasTouch:true,reducedMotion:'reduce'});
 page.setDefaultTimeout(5000);
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 const url=pathToFileURL(resolve('storyboard/dist/'+build+'/playbook/index.html')).href+'#121';
 await page.goto(url);
 await page.evaluate(()=>document.fonts.ready);
 const at=s=>page.locator('#hud '+s).first();
 const tap=s=>at(s).tap();
 const op=k=>at('[data-do="phone|'+k+'"]').click();
 const state=()=>page.evaluate(()=>JSON.parse(localStorage.getItem('pingfist.duo.v1')||'{}'));
 const bad=await page.evaluate(()=>{
  const bad=[];
  function hit(sel){
   const b=hud.querySelector(sel);
   if(!b)throw Error('Missing '+sel+' on '+(id+1));
   const r=b.getBoundingClientRect();
   if(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)?.closest('button')!==b)bad.push([id+1,map,'hidden',sel]);
   b.click();
  }
  const act=k=>hit('[data-do="phone|'+k+'"]');
  const check=(ok,what)=>{if(!ok)bad.push([id+1,map,what])};
  const testHeat=k=>check(!!hud.querySelector('.qTrack.heat'+k),'tier '+k);
  for(let i=120;i<140;i++)for(map=0;map<4;map++){
   reset();advancePage(i,false);
   check(!hud.querySelector('.phMap')&&hud.querySelectorAll('.qDock button').length===4,'home');
   check($('#pressure').hidden&&!/pressure|focus on|focus off|nearby/i.test(hud.textContent),'no telemetry');
   testHeat(1);
   const before=hud.querySelector('.qHome').innerHTML;
   hit('.v5Demo');
   check(hud.querySelector('.qHome').innerHTML!==before,'signature interaction');
   for(const key of ['duo','wuber','camera']){
    act(key);check(ph.screen===key&&hud.querySelector('.qdPage'),'open '+key);act('home');
   }
   $('#death').click();testHeat(0);check(ko===4,'total survives');
   for(let k=1;k<=4;k++){
    $('#ramp').click();testHeat(k);check(ko===4+qSteps[k],'match total and streak');
   }
   if(map===0){
    act('protect');check(ph.thread.at(-1).text==='Support our flag carrier!'&&ph.thread.length===4,'friendly');
    act('home');act('efc');check(hud.querySelectorAll('.phPin').length===17,'contextual');
    act('home');check(!hud.querySelector('.phMap'),'map dismissed');
   }
   act('lock');check(hud.querySelectorAll('.osAlert').length===2,'dock');
   for(const key of ['heal','dispel']){
    act(key);check(ph.thread.at(-1).text===phCopy(key)&&ph.mode==='dock',key);
   }
  }
  map=0;reset();advancePage(120,false);
  return bad.slice(0,15);
 });
 assert.deepEqual(bad,[]);
 await tap('.q-wuber');await page.locator('.qSegment').nth(1).click();
 assert.match(await at('.qRide').textContent(),/Please install Wuber/);
 await page.locator('.qSegment').nth(2).click();assert.match(await at('.qRide').textContent(),/disabled/);
 await op('home');await tap('.q-duo');
 assert.equal(await at('.duCard').count(),0);
 await tap('.duEnable');await tap('.duLike');
 assert.deepEqual((await state()).matches,[0,16,17]);
 assert.deepEqual(Object.keys((await state()).invites),['0']);
 await tap('.duConnect');await tap('.duFriend');
 await at('.duLine').fill('<b>Queue again?</b>');await at('.duLine').press('Enter');
 assert.equal(await at('.duReply b').count(),0);
 await tap('.duDiscover');await tap('.duLike');
 assert.deepEqual((await state()).liked,[1]);
 assert.deepEqual(Object.keys((await state()).invites),['0']);
 await page.reload();await tap('.q-duo');await tap('.duMatches');await tap('.duFriends');await tap('.duPerson');
 assert.equal(await at('.duReply').textContent(),'<b>Queue again?</b>');
 await tap('.duMatches');await page.locator('#hud .duPerson').last().click();
 assert.equal(await at('.duInvite').count(),0);
 assert.match(await at('.duUnavailable').textContent(),/Offline/);
 await op('home');await page.evaluate(()=>advancePage(139,false));
 await tap('.vsChange');assert.match(await at('.vsFaces').textContent(),/Vesper/);
 await page.evaluate(()=>advancePage(137,false));await tap('.vsRead');await tap('.vsKeyLabel');
 assert.equal(await at('.phSettings select').inputValue(),'heal');
 await op('home');await tap('.q-camera');
 if(build==='offline'){
  await tap('.qsShutter');await page.waitForSelector('.qsStudio strong');await page.keyboard.press('Escape');
  await page.waitForSelector('.qsStudio',{state:'detached'});
  assert.equal(await page.evaluate(()=>qShots.length),0);
  await tap('.qsShutter');await page.waitForSelector('.qsStudio strong');
  await page.waitForSelector('.qsPrint',{timeout:9000});
  assert.deepEqual(await page.evaluate(()=>[qShots.length,qShots[0].wide,qShots[0].data.startsWith('data:image/png;base64,')]),[1,false,true]);
  await op('home');await page.evaluate(()=>advancePage(136,false));await tap('.vsPhoto');
  assert(await at('img.vsBackdrop').count());
 }
 await page.close();assert.deepEqual(errors,[]);
 console.log('PASS '+build+' · 20 Quiet Hours phones on 4 fields, 4 heat thresholds, 240 app launches, 160 support keys, Duo and Wuber');
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
