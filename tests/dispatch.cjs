'use strict';
// Browser fixtures for Apps and out-of-field calls. Do not contact a player or service.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const portablePhone=require('./story-fixture.cjs');
const dist=resolve(process.env.IPEEL_DISPATCH_DIST||resolve(__dirname,'../storyboard/dist'));

async function check(browser,build){
 const compact=build==='offline',proof=process.env.IPEEL_DISPATCH_PROOF;
 const page=await browser.newPage({hasTouch:true,reducedMotion:'reduce',
  viewport:compact?{width:320,height:680}:{width:1440,height:960}});
 const faults=[];
 page.setDefaultTimeout(8000);
 page.setDefaultNavigationTimeout(45000);
 page.on('pageerror',e=>faults.push(e.message));
 page.on('requestfailed',r=>faults.push(r.resourceType()));
 page.on('request',r=>{if(/^https?:/.test(r.url()))faults.push('Unexpected network request')});
 const find=selector=>page.locator(selector);
 const tap=selector=>find(selector).tap();
 const select=id=>tap('[data-dx="'+id+'"]');
 const back=()=>page.keyboard.press('Escape');
 const checkFocus=async selector=>assert(await find(selector).evaluate(el=>document.activeElement===el),selector);
 const apps='#apps [data-app=media]',taxi='.wtFolder [data-app=taxi]';
 const origin=compact?'Orgrimmar':'Ironforge',destination=compact?'Undercity':'Stormwind City';
 const inspect=async name=>{
  await find('#stage').scrollIntoViewIfNeeded();
  assert.doesNotMatch(await find('#page').innerText(),/wuber|soulber/i,'Keep transport names private');
  const issues=await find('#page').evaluate(async p=>{
   const issues=[],rect=p.getBoundingClientRect();
   if(p.scrollHeight>p.clientHeight+1||p.scrollWidth>p.clientWidth+1||document.body.scrollWidth>innerWidth)issues.push('Overflow');
   for(const img of p.querySelectorAll('img'))await img.decode();
   for(const b of p.querySelectorAll('button,input')){
    const r=b.getBoundingClientRect();
    if(r.left<rect.left-1||r.right>rect.right+1||r.top<rect.top-1||r.bottom>rect.bottom+1||
       r.height<26||b.scrollWidth>b.clientWidth+1||b.scrollHeight>b.clientHeight+1||
       !b.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)))issues.push(b.textContent||b.id);
   }
   return issues;
  });
  assert.deepEqual(issues,[],build+' '+name);
  if(proof)await find('#handset').screenshot({path:resolve(proof,build+'-'+name+'.png')});
 };
 try{
  const file=resolve(dist,build,'phone/index.html');
  const url=compact?await portablePhone(page,file):pathToFileURL(file).href;
  await page.goto(url+'#home');
  if(compact)await page.selectOption('#team','H');
  await tap('#apps [data-app=settings]');
  await find('#transport').uncheck();
  await tap('#done');
  for(const theme of ['Twilight','Lagoon','Dusk']){
   await tap('#apps [data-app=settings]');
   await tap('#page [data-theme="'+theme+'"]');
   await tap('#done');
   await page.evaluate(()=>{
    window.homeWall=[el('wall').firstChild,getComputedStyle(el('wall')).filter,getComputedStyle(el('wall'),'::after').background];
   });
   await tap(apps);
   assert.equal(await find('#title').textContent(),'Apps');
   assert.deepEqual(await find('.wtFolder [data-app] span').allTextContents(),['KekTok','SpotiFight','Taxi','DoughDash','BonkBay','ClamCents','Daily Crit']);
   assert(await page.evaluate(()=>homeWall[0]===el('wall').firstChild&&getComputedStyle(el('wall')).filter===homeWall[1]&&
    getComputedStyle(el('wall'),'::after').background===homeWall[2]&&getComputedStyle(el('opened')).backgroundColor==='rgba(0, 0, 0, 0)'));
   await inspect('apps-'+theme);
   if(theme!=='Dusk')await back();
  }
  await tap('.wtFolder [data-app=doughdash]');
  assert.match(await find('.dxReceipt').innerText(),/Conjured water.*35s/s);
  await inspect('doughdash');
  // Font metrics vary by host. Exercise the extra line even on narrow system fonts.
  const wrap=await page.addStyleTag({content:'.dispatch .dxSample{max-width:28ch;align-self:center;text-align:center}'});
  try{await inspect('doughdash-wrapped')}finally{await wrap.evaluate(el=>el.remove())}
  await back();await checkFocus('.wtFolder [data-app=doughdash]');
  await tap(taxi);await inspect('roles');
  assert.deepEqual(await find('.dxRole strong').allTextContents(),['Need a ride?','Offer a ride']);
  await checkFocus('[data-dx=rides]');
  await page.keyboard.press('Enter');
  assert.equal(await find('.dxRow').count(),3);
  assert.match(await find('[data-dx=stop0]').innerText(),/2 drivers.*From 2g/s);
  await inspect('destinations');
  await select('stop2');await inspect('mountain');await back();await checkFocus('[data-dx=stop2]');
  await select('stop0');
  assert.equal(await find('.dispatch h2').innerText(),destination);
  assert.deepEqual(await find('.dxRow strong').allTextContents(),['Theron','Nessa']);
  assert.deepEqual(await find('.dxRow b').allTextContents(),['2g','2g 50s']);
  await inspect('offers');
  await select('offer1');await inspect('quote');
  assert.equal(await find('.dxTicket b').innerText(),'2g 50s');
  await select('cancel');await checkFocus('[data-dx=offer1]');
  await select('offer0');await select('book');
  assert.equal(await find('.dxTicket b').innerText(),'2g');
  assert.equal(await find('.dispatch [role=status]').innerText(),'Mock ride booked');
  await inspect('booked');await select('info');await inspect('trip');
  assert.match(await find('.dxTicket').innerText(),/Theron/);
  await select('rides');await back();await select('rides');await select('endRide');
  // A direct and a relayed listing can refer to the same character. The
  // replacement is still a fresh quote, never a silent price substitution.
  await select('rides');await select('stop0');await select('offer0');
  const obsolete=await find('[data-dx=book]').elementHandle();
  await select('withdraw');
  await obsolete.evaluate(b=>b.click());
  assert.equal(await find('[data-dx=book]').count(),0);
  assert.equal(await find('.dxTicket b').innerText(),'2g');
  assert.match(await find('[data-dx=review]').innerText(),/1g 80s/);
  await inspect('updated');
  await select('review');await select('cancel');
  assert.deepEqual(await find('.dxRow strong').allTextContents(),['Theron','Nessa']);
  assert.deepEqual(await find('.dxRow b').allTextContents(),['1g 80s','2g 50s']);
  await select('offer1');await select('change');
  assert.equal(await find('[data-dx=book]').count(),0);
  await select('review');
  assert.equal(await find('.dxTicket b').innerText(),'3g');
  await select('book');await select('decline');await inspect('declined');
  assert.equal(await find('.dispatch [role=status]').innerText(),'Ride declined');
  await select('endRide');
  await select('rides');await select('stop0');await select('offer1');await select('book');
  await select('accept');await inspect('accepted');
  assert.match(await find('.dxTicket').innerText(),/Nessa.*3g/s);
  await select('info');await select('rides');await select('arrive');await inspect('arrived');
  assert.equal(await find('.dispatch [role=status]').innerText(),'Arrived');
  await select('endRide');
  await select('rides');await select('stop1');await select('offer0');await select('withdraw');
  await inspect('withdrawn');
  assert.equal(await find('[data-dx=review],[data-dx=book]').count(),0);
  await select('cancel');
  assert.equal(await find('[data-dx=stop1]').count(),0);
  await back();
  await back();await checkFocus(taxi);
  await tap('#done');await tap('#dock [data-app=call]');
  assert.equal(await find('.dcTaxi').count(),0);
  await find('#noSignal').check();await inspect('call');
  assert.equal(await find('.dcTaxi').innerText(),'Call a taxi');
  await tap('.dcTaxi');await select('drive');
  assert.equal(await find('.dispatch header h2').textContent(),origin);
  const fare=find('#dxFare');
  await inspect('driver');
  await select('more');assert.equal(await fare.inputValue(),'2g 50s');
  await select('less');assert.equal(await fare.inputValue(),'2g');
  for(const bad of ['0','49s','1g 2g','10000','3.12345','12x']){
   await fare.fill(bad);await select('publish');
   assert.equal(await fare.getAttribute('aria-invalid'),'true',bad);
   assert.equal(await find('[data-dx=confirm]').count(),0);
  }
  await inspect('invalid');
  await back();assert.equal(await fare.inputValue(),'2g');
  await fare.fill('7g 50s');await fare.press('Enter');
  await fare.fill('3,5');await select('publish');await inspect('confirm');
  assert.match(await find('.dispatch header').innerText(),/3g 50s/);
  await find('[data-dx=confirm]').evaluate(b=>{window.oldQuote=b});
  await select('cancel');assert.equal(await fare.inputValue(),'7g 50s');
  await page.evaluate(()=>oldQuote.click());
  await fare.fill('3.5');await select('publish');await select('confirm');
  assert.match(await find('.dispatch').innerText(),/Live in demo.*3g 50s.*No listing was sent/s);
  await inspect('live');
  await select('pause');assert.match(await find('.dispatch').innerText(),/Paused/);
  await select('pause');await select('info');await inspect('info');
  assert.match(await find('.dispatch').innerText(),/Live in demo.*3g 50s/s);
  await select('drive');await select('endShift');
  assert.equal(await fare.inputValue(),'3g 50s');
  await back();await back();await checkFocus('.dcTaxi');
  await tap('.dcHang');await tap('#dock [data-app=map]');await tap('[data-spot="2"]');
  await tap('.dcTaxi');await back();await tap('.dcHang');
  assert(await find('.atlas').isVisible());
  await find('#noSignal').uncheck();
  assert(await find('.dcOperator').isVisible());
  assert.deepEqual(await page.evaluate(()=>chat.filter(m=>m.from==='You')),[]);
  for(const [hash,selector] of [['taxi','.dxRole'],['doughdash','.dxReceipt'],['media','.wtFolder'],['apps','.wtFolder'],['equestfax','.eqScore']]){
   await page.goto(url+'#'+hash);await find(selector).first().waitFor();await tap('#done');
  }
  assert.deepEqual(faults,[]);
  console.log('PASS '+build+' · Apps wallpaper, DoughDash menu, Taxi roles, fares, mock ride, shift, signal and Map return');
 }finally{await page.close()}
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['web','offline'])await check(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
