'use strict';
// Check the current naming round without changing an existing browser profile.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

const range=(start,count)=>Array.from({length:count},(_,i)=>start+i);
const world=range(78,50);
const descriptor='In-Game Smartphone';

async function run(browser,build){
 const mobile=build==='web';
 const viewport=mobile?{width:320,height:640}:{width:1920,height:1080};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:mobile?'reduce':'no-preference'});
 const errors=[];
 page.setDefaultTimeout(5000);
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()+' '+r.failure().errorText));
 const find=s=>page.locator(s);
 const click=s=>find(s).click();
 const ids=()=>find('#guide [data-name]').evaluateAll(rows=>rows.map(row=>Number(row.dataset.name)));
 const family=value=>find('#nameFamily').selectOption(String(value));
 const device=find('#glass #devicePreview');
 const selection=async(group,index,name)=>{
  await find('#guide [data-group="'+group+'"][aria-pressed=true]').waitFor();
  // A new hash may select a different candidate in the already active group.
  await find('#guide [data-name="'+index+'"][aria-pressed=true]').waitFor();
  const current=find('#guide [data-name][aria-pressed=true]');
  assert.equal(await current.getAttribute('data-name'),String(index));
  assert.ok((await current.textContent()).includes(name));
  assert.equal(await find('#phoneName').textContent(),name);
  const listing=await find('#lab .listing').textContent();
  assert.ok(listing.includes(name));
  if(group===4)assert.ok(listing.includes(descriptor));
 };
 const checkDevice=async view=>{
  await device.waitFor();
  assert.equal(await device.getAttribute('data-view'),view);
  const fits=await device.evaluate(node=>{
   const glass=document.getElementById('glass').getBoundingClientRect(),box=node.getBoundingClientRect();
   return box.width>0&&box.height>0&&box.left>=glass.left-1&&box.right<=glass.right+1&&
    box.top>=glass.top-1&&box.bottom<=glass.bottom+1&&node.scrollWidth<=node.clientWidth+1;
  });
  assert.ok(fits,view+' must fit the phone at '+viewport.width+'px');
 };
 const closed=()=>device.waitFor({state:'detached'});
 const openPeel=async()=>{
  await click('#peelDemo');
  await checkDevice('peel');
  await device.scrollIntoViewIfNeeded();
  const finish=device.locator('button.finishDemo');
  assert.equal(await finish.evaluate(button=>document.activeElement===button),true,'Focus the unlock control');
 };
 const swipeUp=async fraction=>{
  const {x,y,width,height}=await device.boundingBox();
  const start=y+height*.87;
  await page.mouse.move(x+width*.5,start);
  await page.mouse.down();
  await page.mouse.move(x+width*.5,start-height*fraction,{steps:8});
  await page.mouse.up();
  await page.clock.runFor(1000);
 };
 const front=async()=>{
  await closed();
  assert.equal(await find('#home').isVisible(),true);
  assert.equal(await find('#opened').isVisible(),false,'Unlocking must not launch an app');
  assert.equal(await find('#apps').evaluate(node=>node.closest('[inert]')===null),true);
  await selection(4,98,'iPeel');
 };
 const compare=async expected=>{
  await click('#compareNames');
  const cards=find('#compareSheet [data-choose]');
  const saved=await cards.evaluateAll(rows=>rows.map(row=>Number(row.dataset.choose)));
  assert.deepEqual(saved.sort((a,b)=>a-b),expected);
 };
 try{
  const root=resolve(__dirname,'../storyboard/dist',build),origin='https://phone.test/';
  const url=mobile?origin+'phone/index.html':pathToFileURL(resolve(root,'phone/index.html')).href;
  await page.route(/^https?:/,route=>{
   const request=route.request(),file=request.url().slice(origin.length);
   if(build==='web'&&request.method()==='GET'&&request.url().startsWith(origin)&&
     /^(?:phone\/index\.html|art\/[\w-]+\.(?:png|svg))$/.test(file)){
    return route.fulfill({path:resolve(root,file)});
   }
   errors.push('Unexpected '+request.method()+' request');
   return route.abort();
  });
  await page.clock.install({time:new Date('2026-12-28T12:00:00Z')});
  await page.clock.pauseAt(new Date('2026-12-28T12:01:00Z'));
  await page.goto(url+'#names');
  await selection(4,78,'Dialaran');
  assert.deepEqual(await ids(),world);
  assert.equal(await page.inputValue('#nameFamily'),'-1');
  await click('#starName');
  await click('#bootDemo');
  await checkDevice('boot');
  await device.getByRole('progressbar').waitFor();
  await page.clock.fastForward(mobile?450:1200);
  assert.equal(await device.isVisible(),true,'Keep the boot preview visible long enough to read');
  await page.clock.fastForward(1800);
  await closed();
  await find('#caseDemo').tap();
  await checkDevice('back');
  await page.keyboard.press('Escape');
  await closed();
  await click('#caseDemo');
  await checkDevice('back');
  await device.tap();
  await closed();
  await selection(4,78,'Dialaran');
  await click('#caseDemo');
  await click('#nameNext');
  await checkDevice('back');
  assert.equal(await device.locator('strong').textContent(),'FelPhone');
  await page.keyboard.press('Escape');
  await click('#namePrev');
  // Wake from the dock instantly, but show the mark on a full restart.
  await click('#power');
  await find('#heat').tap();
  await closed();
  await find('#power').focus();
  await page.keyboard.down('Enter');
  await page.clock.fastForward(3100);
  await page.keyboard.up('Enter');
  await click('#launcher');
  await checkDevice('boot');
  await device.click();
  await closed();
  await selection(4,78,'Dialaran');

  await click('#namePrev');
  const last=await find('#phoneName').textContent();
  await selection(4,127,last);
  await click('#starName');
  await click('#nameNext');
  await selection(4,78,'Dialaran');
  const seen=new Set();
  for(let f=0;f<5;f++){
   await family(f);
   assert.deepEqual(await ids(),range(78+f*10,10));
   // Exercise the delegated click handler for every button without 50 scroll animations.
   const states=await find('#guide [data-name]').evaluateAll(rows=>rows.map(row=>{
    row.click();
    return {
     chosen:row.getAttribute('aria-pressed'),label:row.textContent,
     name:document.getElementById('phoneName').textContent,
     listing:document.querySelector('#lab .listing').textContent,
     query:new URL(document.querySelector('#lab a[href*="curseforge"]').href).searchParams.get('search'),
     pager:document.querySelector('.namePager span').textContent,
     overflow:document.body.scrollWidth-innerWidth
    };
   }));
   for(const [i,item] of states.entries()){
    assert.equal(item.chosen,'true');
    assert.ok(item.name.trim()&&item.label.includes(item.name));
    assert.equal(item.query,item.name);
    assert.ok(item.listing.includes(item.name)&&item.listing.includes(descriptor),item.name);
    assert.equal(item.pager,(i+1)+' / 10');
    assert.ok(item.overflow<=1,item.name+' overflows the viewport');
    seen.add(item.name.toLowerCase());
   }
  }
  assert.equal(seen.size,50);
  await family(-2);
  assert.deepEqual(await ids(),[78,79,80,81,82,98]);
  await click('[data-name="98"]');
  await selection(4,98,'iPeel');
  assert.equal(await find('.namePager span').innerText(),'6 / 6');
  await click('#nameNext');
  await selection(4,78,'Dialaran');
  await family(-1);
  assert.deepEqual(await ids(),world);

  // Direct links always open the requested round, even from a saved name in another group.
  await page.goto(url+'#names-pvp');
  await selection(0,28,'iPhonor');
  assert.deepEqual(await ids(),range(28,50));
  await click('#starName');
  for(const [group,start,count] of [[1,6,20],[2,26,2],[3,0,6]]){
   await click('[data-group="'+group+'"]');
   assert.deepEqual(await ids(),range(start,count));
  }
  await page.goto(url+'#names-ipeel');
  await selection(4,98,'iPeel');
  // Startup and the back cover remain independently usable on iPeel.
  await click('#bootDemo');
  await checkDevice('boot');
  await device.getByRole('progressbar').waitFor();
  assert.ok((await device.textContent()).includes('iPeel'));
  await page.clock.fastForward(3000);
  await front();
  await click('#caseDemo');
  await checkDevice('back');
  assert.ok((await device.textContent()).includes('iPeel'));
  await device.tap();
  await front();

  await openPeel();
  await swipeUp(.10);
  await checkDevice('peel');
  await page.keyboard.press('Escape');
  await front();
  await openPeel();
  await swipeUp(.30);
  await front();
  // A real touchscreen swipe can finish without a synthetic click.
  await openPeel();
  const area=await device.boundingBox();
  const cdp=await page.context().newCDPSession(page);
  const touch=(type,f)=>cdp.send('Input.dispatchTouchEvent',{type,touchPoints:f?[{
   x:area.x+area.width*.5,y:area.y+area.height*f
  }]:[]});
  await touch('touchStart',.74);
  await touch('touchMove',.58);
  await touch('touchMove',.34);
  await touch('touchEnd');
  await page.clock.runFor(1000);
  await front();
  await openPeel();
  // Touch directly above Settings to catch a click passing through the disappearing cover.
  const tile=await find('#apps [data-app=settings]').boundingBox();
  await page.touchscreen.tap(tile.x+tile.width/2,tile.y+tile.height/2);
  await page.clock.runFor(1000);
  await front();
  await openPeel();
  await page.keyboard.press('Enter');
  await page.clock.runFor(1000);
  await front();

  await cdp.detach();
  await page.goto(url+'#names-world');
  await selection(4,78,'Dialaran');
  assert.deepEqual(await ids(),world);
  assert.equal(await find('#starName').getAttribute('aria-pressed'),'true');
  await compare([28,78,127]);
  await click('[data-choose="28"]');
  await selection(0,28,'iPhonor');
  await page.reload();
  await selection(0,28,'iPhonor');
  await compare([28,78,127]);
  await click('[data-choose="127"]');
  await selection(4,127,last);
  await click('#starName');
  await page.reload();
  await selection(4,127,last);
  assert.equal(await find('#starName').getAttribute('aria-pressed'),'false');
  await compare([28,78]);
  await page.keyboard.press('Escape');
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · 50 smartphone names, six finalists, deep links, boot, case, iPeel gestures and saved favorites at '+viewport.width+'px');
 }finally{await page.close()}
}

(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
