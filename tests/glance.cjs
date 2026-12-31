'use strict';
// Exercise the generated Home, including its real keyboard and touch targets.
// Both modes use synthetic events in an isolated Edge or Chrome context.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const portablePhone=require('./story-fixture.cjs');
const {chromium}=require('playwright-core');

async function run(browser,build){
 const mobile=build==='offline',viewport=mobile?{width:320,height:680}:{width:1440,height:960};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:mobile?'reduce':'no-preference'});
 const failures=[];
 page.on('pageerror',e=>failures.push(e.message));
 page.on('requestfailed',r=>failures.push(r.failure().errorText));
 page.on('request',r=>{if(/^https?:/.test(r.url()))failures.push('Unexpected network request')});
 page.setDefaultTimeout(7000);
 const find=s=>page.locator(s),tap=s=>find(s).tap(),text=s=>find(s).textContent();
 const count=async(n,dock=false,scenario='message count')=>{
  const badge=find(dock?'#dockUnread':'#messageBadge');
  assert.equal(await badge.isVisible(),n>0,build+' '+scenario+' · '+await badge.count()+' badge elements · '+failures.join(', '));
  assert.equal(await badge.textContent(),n?String(n):'',build+' '+scenario);
 };
 const proof=async name=>{
  if(!process.env.IPEEL_GLANCE_PROOF)return;
  await find('#fit').scrollIntoViewIfNeeded();
  const {x,y,width,height}=await find('#fit').boundingBox();
  await page.screenshot({path:resolve(process.env.IPEEL_GLANCE_PROOF,build+'-'+name+'.png'),
   clip:{x:x-10,y,width:width+20,height}});
 };
 const bounds=async()=>{
  const result=await page.evaluate(()=>{
   const fit=el('fit').getBoundingClientRect(),clock=el('clock').getBoundingClientRect();
   const cards=[...el('alerts').children].filter(node=>!node.hidden).map(node=>node.getBoundingClientRect());
   const heat=el('heat').getBoundingClientRect();
   const targets=[...el('head').children,...el('alerts').querySelectorAll('button'),el('heat')];
   const inside=targets.every(node=>{
    const r=node.getBoundingClientRect();
    return !r.width||r.left>=fit.left&&r.right<=fit.right&&r.top>=fit.top&&r.bottom<=fit.bottom;
   });
   return {inside,scroll:document.body.scrollWidth>innerWidth,ordered:clock.bottom<=cards[0].top&&cards.at(-1).bottom<heat.top};
  });
  assert.deepEqual(result,{inside:true,scroll:false,ordered:true});
 };
 try{
  await page.clock.install({time:new Date('2027-01-15T13:05:10')});
  const file=resolve('storyboard/dist',build,'phone/index.html');
  await page.goto((build==='offline'?await portablePhone(page,file):pathToFileURL(file).href)+'#home');
  await find('#readTip').waitFor();
  assert.equal(await text('#head #clock'),'13:05');
  assert.equal(await find('#home :is(.time,#phoneName,#date,#clock)').count(),0);
  assert.equal(await find('#alerts .alert').count(),2);
  assert.equal(await find('#alerts .alert:visible').count(),1);
  assert.equal(await find('#alerts .dismiss:visible').count(),1);
  assert.equal(await find('#alerts .alert.unread.welcome:first-child .partnerPortrait').count(),1);
  assert.equal(await find('#alerts .alert').first().evaluate(n=>getComputedStyle(n).animationName),mobile?'none':'cardArrive');
  await count(3);
  await bounds();
  await proof('awake');
  await page.clock.fastForward(61000);
  assert.equal(await text('#head #clock'),'13:06');
  await tap('#power');
  await count(3,true);
  await bounds();
  await proof('dock');
  await tap('#readTip');
  assert.equal(await find('#choosePortrait').isVisible(),true);
  await tap('#done');
  await count(2);
  assert.equal(await find('#tipNote.read').count(),1);
  await proof('read');
  await page.reload();
  assert.equal(await find('#tipNote.read').count(),1);
  assert.equal(await find('#tipNote.arrival').count(),0);
  await tap('#pageTwo');
  await count(2);
  await tap('#pageOne');
  await tap('#dock [data-app=messages]');
  assert.equal(await find('#openTeam').getAttribute('data-unread'),'2');
  await tap('#done');
  await count(2);
  await find('#readTip').press('ArrowRight');
  await count(2);
  await tap('#alerts [data-kind=team] [data-message]');
  await find('#reply input').fill('Private test');
  await find('#reply input').press('Enter');
  await tap('#done');
  await count(0);
  assert.equal(await find('#alerts .alert.read').count(),2);
  assert.doesNotMatch(await text('#alerts'),/Private test/);
  await find('#alerts [data-message]:visible').press('ArrowRight');
  await tap('#hideTip');
  await tap('#banner.undo');
  assert.equal(await find('#tipNote.read').count(),1);
  await tap('#hideTip');
  await find('.dismiss').first().press('Enter');
  assert.equal(await find('#alerts .alert').count(),1);
  assert.equal(await find('.alert:only-child .readAction').isVisible(),true);
  await tap('.dismiss');
  assert.equal(await find('#alerts>button#empty:only-child').count(),1);
  await page.clock.fastForward(2300);
  await proof('quiet');
  await tap('#ally');
  await count(1);
  await proof('single');
  await tap('#power');
  await tap('#ally');
  await count(2,true);
  await tap('#alerts .alert:first-child [data-message]');
  assert.equal(await find('#reply input').isVisible(),true);
  await tap('#done');
  await count(0);
  await tap('#reset');
  assert.equal(await text('.ko strong'),'0');
  assert.equal(await find('.flames').count(),0);
  for(const n of [3,5,10]){
   await tap('#boost');
   assert.equal(await text('.ko strong'),String(n));
   assert.equal(await text('.ko small'),n+' this life');
   assert.equal(await find('.flames').count(),Number(n>=5));
   assert.equal(await find('.meter i').count()>0,n>=5);
   await count(n+2);
  }
  const animated=await find('#heat').evaluate(n=>n.getAnimations({subtree:true}).length);
  assert.equal(animated>0,!mobile);
  await bounds();
  await proof('streak');
  await tap('#death');
  assert.equal(await text('.ko strong'),'10');
  assert.equal(await text('.ko small'),'0 this life');
  assert.equal(await find('.flames,.meter i').count(),0);
  // Ten different supporters. Reading one photo leaves the other nine unread.
  await find('#alerts [data-kind=cheer] [data-message]').first().press('Enter');
  assert.equal(await find('#koThread article').count(),1);
  assert.equal(await find('#koThread article[data-ko="10"] .partnerSelfie').count(),1);
  await tap('#returnTeam');
  assert.equal(await find('#inbox .fan').count(),10);
  assert.equal(await find('#inbox .fan.unread').count(),9);
  assert.equal(await find('#openCheers').getAttribute('data-unread'),'0');
  await tap('#done');
  await count(11);
  await tap('#endMatch');
  assert.match(await text('#heat'),/Final/);
  await count(12);
  await tap('#partnerAlert');
  assert.equal(await find('#partnerThread article[data-ko="10"]').count(),1);
  await tap('#done');
  await count(11);
  await page.reload();
  assert.equal(await find('#readTip').count(),0,'Dismissed invitation must stay dismissed');
  // Beta 3 stored the unanswered portrait invitation without a read flag.
  // This preview must survive a reload silently, exactly once, until read.
  const legacy=async(kinds,partner={},dismissed=false)=>{
   await page.evaluate(({kinds,partner,dismissed})=>{
    localStorage.removeItem('pingfist.phone.partner.history.v1');
    localStorage.setItem('pingfist.phone.partner.v1',JSON.stringify(partner));
    const rows=kinds.map((kind,i)=>({kind,voice:'Masculine',cell:6,time:Date.now()-100+i,i:0,...(dismissed?{dismissed:true}:{})}));
    localStorage.setItem('ipeel.phone.letters.v1',JSON.stringify({known:true,rows}));
   },{kinds,partner,dismissed});
   await page.reload();
  };
  await legacy(['queue','hello','invalid']);
  assert.equal(await find('#tipNote.unread.welcome:not(.arrival)').count(),1);
  const letters=()=>page.evaluate(()=>JSON.parse(localStorage.getItem('ipeel.phone.letters.v1')).rows);
  assert.equal((await letters()).at(-1).unread,true);
  await count(3);
  await page.reload();
  await count(3);
  assert.equal((await letters()).length,2);
  await tap('#readTip');
  await page.reload();
  await count(2);
  assert.equal(await find('#tipNote.read:not(.arrival)').count(),1);
  for(const kind of ['match','queue'])await tap('#tipDemos [data-tip="'+kind+'"]');
  await count(4);
  await tap('#readTip');
  await tap('#done');
  await count(3);
  assert.equal(await find('#alerts .unread[data-kind=partner]').count(),1);
  await find('#alerts [data-message]:visible').press('ArrowRight');
  await tap('#alerts .unread [data-message]');
  await tap('#done');
  await count(2);
  for(const args of [[['hello','queue']],[['match']],[['hello'],{},true],[['hello'],{enabled:false}],
    [['hello'],{partnerRace:'Troll'}],[['welcome','hello']]]){
   await legacy(...args);
   await count(2,false,'Legacy replay '+JSON.stringify(args));
   assert.equal(await find('#tipNote').count(),0);
  }
  assert.deepEqual(failures,[]);
  console.log('PASS '+build+' · time, Home, dock, read, undo, quiet state, welcome, heat, motion and badges');
 }finally{await page.close()}
}
(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
