// Only local examples in the generated browser study. No live add-on inventory.
const {chromium}=require('playwright-core');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');

async function run(browser,build){
 const viewport=build==='offline'?{width:1366,height:900}:{width:430,height:940};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:'reduce'});
 page.setDefaultTimeout(4500);
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('unexpected network request')});
 await page.goto(pathToFileURL(resolve('storyboard/dist',build,'phone/index.html')).href);
 const library=page.locator('#library .launcherPage');
 const tile=id=>library.locator('[data-launcher="'+id+'"]');
 const action=key=>library.locator('[data-lx="'+key+'"]');
 const sheet=library.locator('.lxSheet');
 const close=()=>action('close').tap();
 const mode=async name=>{
  assert.equal(await sheet.isVisible(),true);
  assert.equal(await sheet.getAttribute('data-mode'),name);
  assert.equal(await sheet.evaluate(n=>n.scrollHeight<=n.clientHeight+1),true,'Preview should fit the phone');
 };
 const settings=page.locator('.application[data-app="settings"]');
 const transport=page.locator('#transport');
 assert.equal(await page.locator('#home [data-app="wuber"]').count(),0);
 assert.equal(await page.locator('#home [data-app="clock"]').count(),1);
 await page.locator('#pageTwo').tap();
 assert.equal(await tile('wuber').count(),1,'The sample is installed by default');
 await page.locator('#pageOne').tap();
 await settings.click();
 await transport.uncheck();
 await page.locator('#done').click();
 await page.locator('#pageTwo').tap();
 assert.equal(await tile('wuber').count(),0,'Absent Wuber stays out of the minimap collection');
 assert.equal(await library.locator('input[type=search]').count(),0);
 assert.equal(await library.locator('[data-launcher]').count(),11);
 await tile('dbm').tap();
 await mode('Settings');
 const first=action('switch0'),was=await first.getAttribute('aria-checked');
 await first.tap();
 assert.notEqual(await first.getAttribute('aria-checked'),was);
 await action('test').tap();
 assert.match(await sheet.innerText(),/Boss warnings off/);
 await sheet.locator('.lxRehearsal strong').filter({hasText:/^0[1-7]$/}).waitFor();
 await action('switch1').tap();
 assert.equal(await sheet.locator('.lxTrack').count(),0);
 await action('test').tap();
 assert.match(await action('test').innerText(),/Test alerts/);
 await page.keyboard.press('Escape');
 assert.equal(await sheet.isVisible(),false);
 assert.equal(await tile('dbm').evaluate(el=>document.activeElement===el),true);
 await tile('atlasloot').tap();
 await mode('Browse');
 await action('item1').click();
 await close();
 await tile('atlasloot').click({button:'right'});
 await mode('Favorites');
 assert.equal(await action('item1').count(),1);
 await close();
 await tile('atlasloot').click({modifiers:['Shift']});
 await mode('Options');
 await action('switch0').tap();
 await action('switch1').tap();
 await action('switch2').tap();
 await action('mode0').tap();
 assert.equal(await action('item0').locator('small').innerText(),'Neck');
 assert.equal(await sheet.locator('.lxCompact').count(),1);
 await action('lootset').tap();
 await action('item5').tap();
 await action('mode1').tap();
 assert.equal(await action('item5').count(),1);
 await action('item5').tap();
 await action('mode0').tap();
 await action('lootset').tap();
 await close();
 await tile('atlasloot').press('Shift+F10');
 await mode('Favorites');
 await close();
 const box=await tile('atlasloot').boundingBox();
 const x=box.x+box.width/2, y=box.y+box.height/2;
 await page.mouse.move(x,y);
 await page.mouse.down();
 await sheet.waitFor({state:'visible'});
 // Once the hold opens Favorites, moving the same pointer must not flip pages.
 await page.mouse.move(x+119,y,{steps:10});
 await page.mouse.up();
 await mode('Favorites');
 await close();
 // Real touch dispatch exercises pan cancellation and synthesized post-hold taps.
 const cd=await page.context().newCDPSession(page);
 const touch=(type,dx=0)=>cd.send('Input.dispatchTouchEvent',{type,touchPoints:type==='touchEnd'?[]:[{x:x+dx,y,id:1}]});
 await touch('touchStart');
 for(let i=1;i<=8;i++)await touch('touchMove',i*13);
 await touch('touchEnd');
 await page.locator('#home').waitFor({state:'visible'});
 await page.locator('#pageTwo').press('Enter');
 await tile('atlasloot').waitFor({state:'visible'});
 await touch('touchStart');
 await sheet.waitFor({state:'visible'});
 await touch('touchEnd');
 await mode('Favorites');
 assert.equal(await action('item0').count(),1,'Release must not remove the favorite beneath a finger');
 assert.equal(await action('item1').count(),1);
 await action('item0').tap();
 assert.equal(await action('item0').count(),0,'Next deliberate tap removes favorite');
 await close();
 await cd.detach();
 assert.equal(await tile('leatrix').locator('[data-art=fallback]').count(),1);
 await tile('leatrix').tap();
 await mode('No action');
 assert.match(await sheet.innerText(),/Shortcut unavailable/);
 await close();
 await tile('details').tap();
 await action('actor1').tap();
 assert.match(await sheet.innerText(),/Lyra · 35% of damage/);
 await action('meter').tap();
 assert.match(await sheet.innerText(),/Lyra · 49% of healing/);
 await action('encounter').tap();
 assert.match(await sheet.innerText(),/Lyra · 47% of healing/);
 await mode('Meter');
 await close();
 await tile('tomtom').tap();
 await action('item2').tap();
 assert.match(await sheet.innerText(),/214 yd/);
 await action('clearPin').tap();
 assert.equal(await sheet.locator('.lxCompass').count(),0);
 await close();
 await tile('bagnon').tap();
 await action('item1').tap();
 assert.match(await sheet.innerText(),/10 total/);
 await close();
 await tile('auctionator').tap();
 await action('item2').tap();
 assert.equal(await action('less').isDisabled(),true);
 await action('more').tap();
 await action('more').tap();
 assert.equal(await sheet.locator('.lxQuantity strong').innerText(),'1g 44s');
 await close();
 await page.locator('#pageOne').tap();
 await page.locator('#pageTwo').tap();
 assert.equal(await sheet.isVisible(),false);
 await tile('dbm').tap();
 assert.notEqual(await first.getAttribute('aria-checked'),was);
 await close();
 await tile('atlasloot').click({button:'right'});
 assert.equal(await action('item1').count(),1);
 await close();
 await tile('auctionator').tap();
 assert.equal(await action('item2').evaluate(el=>el.classList.contains('picked')),true);
 await close();
 await page.locator('#pageOne').tap();
 await page.setViewportSize({width:1366,height:900});
 await settings.click();
 await transport.check();
 await page.locator('#done').click();
 await page.locator('#pageTwo').click();
 await tile('wuber').tap();
 await mode('Ride');
 await action('trip').tap();
 assert.equal(await sheet.getAttribute('data-surface'),'handoff');
 assert.match(await sheet.innerText(),/Rider preview/);
 await action('trip').tap();
 assert.equal(await sheet.getAttribute('data-surface'),'phone');
 await close();
 await tile('wuber').click({button:'right'});
 await mode('Drive');
 await action('trip').tap();
 assert.match(await sheet.innerText(),/Driver preview/);
 await action('mode0').tap();
 assert.equal(await sheet.getAttribute('data-surface'),'phone');
 assert.equal(await sheet.locator('.lxExternal').count(),0);
 await close();
 // One page per dozen launchers. Test even, uneven and shrinking collections.
 await page.selectOption('#sampleApps','27');
 assert.equal(await page.locator('#pager button').count(),4);
 for(const [dot,count] of [['#pageTwo',12],['#page3',12],['#page4',3]]){
  await page.locator(dot).click();
  assert.equal(await library.locator('[data-launcher]').count(),count);
  assert.equal(await page.locator('#dock').isVisible(),true);
 }
 await page.locator('#page4').press('ArrowLeft');
 assert.equal(await page.locator('#page3').getAttribute('aria-pressed'),'true');
 await page.selectOption('#sampleApps','24');
 assert.equal(await page.locator('#pager button').count(),3);
 await page.selectOption('#sampleApps','12');
 assert.equal(await page.locator('#pageTwo').getAttribute('aria-pressed'),'true');
 // Check the whole grid at rendered scale, including optional launchers.
 const failures=await library.evaluate(root=>{
  const bad=[];
  for(const button of root.querySelectorAll('[data-launcher]')){
   const r=button.getBoundingClientRect(),text=button.querySelector('.lxName');
   const id=button.dataset.launcher;
   if(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)?.closest('button')!==button)bad.push([id,'hit']);
   if(text.scrollWidth>text.clientWidth+1||text.scrollHeight>text.clientHeight+1)bad.push([id,'label']);
   button.click();
   const preview=root.querySelector('.lxSheet');
   if(preview.hidden||preview.scrollHeight>preview.clientHeight+1)bad.push([id,'panel']);
   if(['plater','prat','questie','gathermate'].includes(id)){
    const before=preview.querySelector('.lxExample').innerHTML;
    preview.querySelector('[data-lx=switch0]').click();
    if(preview.querySelector('.lxExample').innerHTML===before)bad.push([id,'preview did not change']);
   }
   preview.querySelector('[data-lx=close]').click();
  }
  return bad;
 });
 assert.deepEqual(failures,[]);
 // Simulate a wider system font. The label can break at the word boundary.
 const wrapped=await tile('gathermate').locator('.lxName').evaluate(label=>{
  label.style.fontFamily='Verdana, sans-serif';
  label.style.letterSpacing='1.4px';
  return [label.textContent,label.scrollWidth<=label.clientWidth+1,label.scrollHeight<=label.clientHeight+1];
 });
 assert.deepEqual(wrapped,['GatherMate2',true,true]);
 const sample=await page.evaluate(()=>{
  const page=launcherView({entries:[
   {id:'unknown',title:'|cffff0055Moon Drop|r',icon:'not-a-registered-icon'},
   {id:'unknown',name:'Duplicate sample'},
   {id:'demo',name:'Plain <b>name</b>',icon:'tomtom'}
  ]});
  return [...page.querySelectorAll('[data-launcher]')].map(b=>[b.querySelector('.lxName').textContent,b.querySelector('.lxIcon').dataset.art,b.querySelectorAll('img,b').length]);
 });
 assert.deepEqual(sample,[['Moon Drop','fallback',0],['Plain <b>name</b>','original',0]]);
 await page.reload();
 await page.locator('#pageTwo').tap();
 await tile('dbm').tap();
 assert.equal(await first.getAttribute('aria-checked'),was);
 await close();
 await tile('atlasloot').click({button:'right'});
 assert.equal(await action('item1').count(),0);
 await close();
 await tile('auctionator').tap();
 assert.equal(await action('item2').evaluate(el=>el.classList.contains('picked')),false);
 await page.close();
 assert.deepEqual(errors,[]);
 console.log('PASS '+build+' · Minimap launchers, pagination, touch holds, page turns, session choices, settings, timers, meters, loot, inventory, prices, waypoints, Wuber handoff and fallbacks');
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
