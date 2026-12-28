'use strict';

// Use the same phone, sound hooks and local time as a real visit. Advancing
// browser time exercises suspension and reloads without waiting for a minute.
const {chromium}=require('playwright-core');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');

async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1366,height:900},hasTouch:true,timezoneId:'America/Toronto',reducedMotion:'reduce'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.setDefaultTimeout(3500);
 const launcher='#apps [data-app=clock]';
 const click=async selector=>page.locator(selector).click();
 const tab=key=>click('[data-tp-tab='+key+']');
 const action=key=>click('[data-tp='+key+']');
 const text=selector=>page.locator(selector).textContent();
 const shown=()=>text('.timepiece .tpDisplay');
 const alert='#timepieceAlert';
 const open=()=>page.locator(alert).isVisible();
 const add=async t=>{await page.fill('#tpTime',t);await action('add')};
 const skip=ms=>page.clock.fastForward(ms);
 const resume=()=>page.evaluate(()=>document.dispatchEvent(new Event('visibilitychange')));
 const at=iso=>page.clock.setSystemTime(new Date(iso)).then(resume);
 const custom=async sec=>{
  await action('edit');
  await page.fill('#tpMinutes','0');await page.fill('#tpSeconds',String(sec));await action('start');
 };
 try{
  await page.clock.install({time:new Date('2026-01-10T16:59:00Z')});
  await page.clock.pauseAt(new Date('2026-01-10T17:00:00Z'));
  const url=pathToFileURL(resolve(__dirname,'../storyboard/dist',build,'phone/index.html'));
  await page.goto(url.href);
  await page.tap(launcher);
  assert.equal(await open(),false);
  for(const m of [5,10,15,20]){
   await click('[data-tp-preset="'+m+'"]');
   assert.equal(await shown(),String(m).padStart(2,'0')+':00');
  }
  await action('start');await skip(7000);
  assert.equal(await shown(),'19:53');
  await action('pause');await skip(120000);assert.equal(await shown(),'19:53');
  await action('resume');await skip(53000);assert.equal(await shown(),'19:00');
  await action('cancel');await skip(1200000);assert.equal(await open(),false);
  await custom(60);
  assert.match(await text('#tpHelp'),/59/);
  await page.fill('#tpSeconds','00');await action('start');
  assert.match(await text('#tpHelp'),/least/);
  await page.fill('#tpSeconds','08');await action('start');
  await click('#done');await click('#apps [data-app=stats]');await skip(3500);
  await click('#done');await click(launcher);assert.equal(await shown(),'00:05');
  await click('#power');await skip(5000);
  assert.equal(await open(),true);assert.match(await text(alert),/00:08 timer/);
  await action('stop');assert.equal(await open(),false);
  assert.equal(await page.getAttribute('#stage','data-mode'),'dock');
  await click('#sleep');await click(launcher);
  await tab('stopwatch');await action('start');
  await skip(1430);await action('lap');await skip(2570);await action('lap');
  assert.match(await text('.tpWatch li:first-child'),/Lap 0200:02.5700:04.00/);
  await action('pause');await skip(10000);assert.equal(await shown(),'00:04.00');
  await action('resume');await click('#done');await skip(6000);await click(launcher);
  await action('pause');assert.equal(await shown(),'00:10.00');
  await action('reset');assert.equal(await shown(),'00:00.00');
  assert.equal(await page.locator('.tpWatch li').count(),0);

  await at('2026-01-10T18:59:50Z');
  await tab('alarms');assert.equal(await shown(),'13:59:50');
  await add('14:00');await add('14:00');await add('14:01');
  assert.equal(await page.locator('[data-tp-toggle]').count(),2);
  await click('[data-tp-toggle="14:01"]');
  await tab('timer');await custom(10);
  await page.focus('#power');await page.keyboard.down('Space');
  await skip(3500);await page.keyboard.up('Space');
  assert.equal(await page.getAttribute('#stage','data-mode'),'off');
  await skip(7000);
  assert.equal(await open(),true);
  assert.match(await text(alert),/00:10 timer/);
  assert.match(await text(alert),/14:00 alarm/);
  await page.keyboard.press('Escape');assert.equal(await open(),false);
  assert.equal(await page.getAttribute('#stage','data-mode'),'off');
  await skip(65000);assert.equal(await open(),false);
  await click('#launcher');await click(launcher);
  await custom(30);await skip(3000);await page.reload();await click(launcher);
  assert.equal(await shown(),'00:27');
  await action('pause');await skip(5000);await page.reload();await click(launcher);
  assert.equal(await shown(),'00:27');await action('resume');
  await skip(29000);assert.equal(await open(),true);
  await action('stop');
  await tab('alarms');
  assert.equal(await page.getAttribute('[data-tp-toggle="14:01"]','aria-checked'),'false');
  await click('[data-tp-toggle="14:01"]');
  await click('[data-tp-delete="14:00"]');
  await page.reload();await click(launcher);await tab('alarms');
  assert.equal(await page.locator('[data-tp-toggle]').count(),1);
  assert.equal(await page.getAttribute('[data-tp-toggle="14:01"]','aria-checked'),'true');
  await at('2026-01-11T19:00:59Z');assert.equal(await open(),false);
  await at('2026-01-11T19:05:00Z');
  assert.equal(await open(),true);assert.match(await text(alert),/14:01 alarm/);
  await page.keyboard.press('Escape');assert.equal(await open(),false);
  assert.equal(await page.locator('.tpAlarms').isVisible(),true);
  await at('2026-01-11T19:00:59Z');await skip(2000);
  assert.equal(await open(),false);
  await at('2026-01-12T19:01:00Z');assert.equal(await open(),true);
  await action('stop');await click('[data-tp-delete="14:01"]');
  assert.equal(await page.locator('[data-tp-toggle]').count(),0);
  await tab('timer');await custom(15);await skip(2000);
  await at('2026-01-12T18:01:02Z');await skip(2000);
  assert.equal(await shown(),'00:11','a clock correction must not stall a running timer');
  await action('cancel');
  await at('2026-01-13T04:59:58Z');await tab('alarms');await add('00:00');
  assert.match(await text('.tpNext'),/tomorrow at 00:00/);
  await skip(4000);assert.match(await text(alert),/00:00 alarm/);
  await action('stop');await click('[data-tp-delete="00:00"]');
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · timer, stopwatch splits, daily alarms, reload, app switch, dock, power off, time jumps and dismissal');
 }finally{await page.close()}
}
async function main(){
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({headless:true,channel});
 try{
  for(const build of ['offline','web'])await run(browser,build);
 }finally{await browser.close()}
}
if(require.main===module)main().catch(error=>{console.error(error);process.exitCode=1});
