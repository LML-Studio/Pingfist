// Volume IV. Exercise the visible metal switches as well as their larger hit areas.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
async function check(browser,build){
 const p=await browser.newPage({viewport:{width:1440,height:900},hasTouch:true,reducedMotion:'reduce'});
 const errors=[];
 p.setDefaultTimeout(5500);
 p.on('pageerror',e=>errors.push(e.message));
 p.on('requestfailed',r=>errors.push(r.resourceType()));
 await p.goto(pathToFileURL(resolve('storyboard/dist/'+build+'/playbook/index.html')).href+'#101');
 await p.evaluate(()=>document.fonts.ready);
 const button=op=>p.locator('#hud [data-do="phone|'+op+'"]').first();
 const play=op=>button(op).click();
 const go=n=>p.evaluate(n=>{map=0;reset();advancePage(n-1,false)},n);
 await p.click('#list');await p.click('[data-set="four"]');
 assert.equal(await p.locator('#tiles .tile').count(),20);
 await p.click('.tile[data-n="100"]');
 const stack=p.locator('#hud .ocStack');
 const {x,y}=await stack.boundingBox();
 await p.mouse.move(x+124,y+25);await p.mouse.down();await p.mouse.move(x+38,y+25,{steps:6});await p.mouse.up();
 assert.equal(await p.evaluate(()=>ph.mem.page),1);
 await stack.click();assert.equal(await p.evaluate(()=>ph.mem.page),2);
 await play('settings');
 for(const key of ['heal','dispel']){
  await p.selectOption('.phSettings select',key);
  await p.fill('.phSettings textarea','Test <'+key+'> & help');
  await play('save');
 }
 await p.evaluate(()=>{phVol=73;phSave()});
 await p.reload();
 const results=await p.evaluate(()=>{
  const out=[];
  const hit=selector=>hud.querySelector(selector).click();
  const check=(ok,name)=>{if(!ok)out.push([id+1,map,name])};
  for(let i=100;i<120;i++)for(map=0;map<4;map++){
   reset();advancePage(i,false);
   const home=()=>hud.querySelector('.phHome').innerHTML;
   const before=home();
   hit('.v4Demo');
   check(before!==home()&&ph.thread.length===3,'launcher interaction');
   reset();advancePage(i,false);
   for(const mode of ['open','dock']){
    if(mode==='dock')hit('.osDock');
    const side=hud.querySelector('.phHardware');
    check(side.children.length===3&&!side.querySelector('.phLouder,.phQuieter'),'hardware');
    check(!hud.querySelector('.phQuick [data-do="phone|heal"],.phQuick [data-do="phone|dispel"]'),'duplicate');
    const edge=hud.querySelector('.phShell').getBoundingClientRect();
    const power=side.querySelector('.phPower i').getBoundingClientRect();
    check(power.left>edge.right-4&&power.right>edge.right,'power on right');
    let previous=edge.top;
    for(const key of ['heal','dispel']){
     const b=hud.querySelector('[data-do="phone|'+key+'"]');
     const r=b.querySelector('i').getBoundingClientRect();
     const target=document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)?.closest('button');
     check(r.top>previous&&r.left<edge.left&&Math.abs(r.right-edge.left)<4&&target===b,key+' edge');
     check(b.title.toLowerCase()==='send '+key+' call',key+' accessible action');
     previous=r.bottom;
     const length=ph.thread.length;
     b.click();
     check(ph.mode===mode&&phVol===73&&ph.thread.length===length+1&&ph.thread.at(-1).text==='Test <'+key+'> & help',key+' once');
    }
   }
  }
  return out.slice(0,10);
 });
 assert.deepEqual(results,[]);
 await go(102);
 await p.click('#hud .ocFocus');await p.click('#incoming');
 assert.deepEqual(await p.evaluate(()=>[ph.unread,hud.querySelector('.phToast').hidden]),[2,true]);
 await go(103);await p.locator('.ocGoal').first().click();await p.click('[data-lab="ko"]');
 assert.match(await p.locator('.ocReadout').textContent(),/Goal reached/);
 await go(105);await p.click('.ocSound');
 await p.reload();await go(105);await p.click('.ocSound');
 assert.equal(await p.evaluate(()=>phVol),73);
 await p.click('.ocAuto');
 assert(await p.evaluate(()=>ph.mem.autoTone));
 await go(113);await play('lock');
 assert.equal(await p.evaluate(()=>{for(let i=0;i<30;i++)phAction('heal');return ph.unread}),0);
 await go(101);
 await button('heal').focus();await p.keyboard.press('Enter');
 assert.equal(await p.locator('#hud .phMsg.mine p').last().textContent(),'Test <heal> & help');
 await play('lock');await button('dispel').focus();await p.keyboard.press('Space');
 assert.equal(await p.evaluate(()=>ph.thread.at(-1).text),'Test <dispel> & help');
 await play('open');await play('efc');await play('heal');
 assert.equal(await p.locator('#hud .phPin').count(),0);
 assert.equal(await p.evaluate(()=>ph.thread.length),6);
 await p.setViewportSize({width:390,height:844});
 for(const n of [101,106,111,116,120]){
  await go(n);
  await button('heal').tap();await button('lock').tap();
  await button('dispel').tap();
  assert.deepEqual(await p.evaluate(()=>[ph.mode,ph.thread.length,phVol]),['dock',5,73]);
  const gap=await p.evaluate(()=>document.querySelector('#labbar').getBoundingClientRect().top-hud.getBoundingClientRect().bottom);
  assert(Math.abs(gap)<=1.1,'dock gap '+gap);
  await button('open').tap();
 }
 await p.setViewportSize({width:812,height:375});
 await go(101);await play('lock');
 for(const key of ['heal','dispel','power']){
  const rect=await button(key).boundingBox();
  assert(rect.width>=30&&rect.height>=24,key+' landscape target');
 }
 await p.setViewportSize({width:1366,height:768});
 await go(101);
 await button('power').focus();await p.keyboard.down('Space');
 await p.waitForSelector('#hud .phOff');await p.keyboard.up('Space');
 assert.equal(await p.locator('#hud .osKey').count(),0);
 await p.locator('#hud .phMini').click();
 assert.equal(await p.locator('#hud .osKey').count(),3);
 assert.deepEqual(errors,[]);
 await p.close();
 console.log('PASS '+build+' · 20 launchers on four maps, 320 custom side calls, swipe, mute memory, touch, keyboard, dock and recovery');
}
(async()=>{
 const browser=await chromium.launch({headless:true,channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome')});
 try{for(const build of ['offline','web'])await check(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
