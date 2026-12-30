'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const root=path.resolve(__dirname,'..');
const clips=vm.runInNewContext(fs.readFileSync(path.join(root,'storyboard/phone/wartalk-art.js'),'utf8')+'\nwarArt.clips');
const native=fs.readFileSync(path.join(root,'iPeel/WarTalk.lua'),'utf8');
assert.equal(clips.length,20);
assert.equal(new Set(clips.map(item=>item.seconds)).size,20);
for(const item of clips){
 for(const key of ['name','line','reply','place','poster','seconds'])assert(native.includes(key+'='+JSON.stringify(item[key])));
 for(const [id,...keys] of item.tracks){
  assert(id>=0&&id<64&&Number.isInteger(id));
  let prev=-Infinity;
  for(const [at,x,y,size,alpha=1] of keys){
   assert(at>prev&&Number.isFinite(x+y)&&size>0&&alpha>=0&&alpha<=1,item.name);
   prev=at;
  }
 }
}
async function test(browser,build){
 const reduced=build==='web';
 const page=await browser.newPage({viewport:reduced?{width:360,height:740}:{width:1440,height:960},reducedMotion:reduced?'reduce':'no-preference'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.setDefaultTimeout(6500);
 const find=s=>page.locator(s);
 const click=s=>find(s).click();
 const tap=k=>click('[data-wt="'+k+'"]');
 const locate=async i=>assert.equal(await find('.wtFeed').getAttribute('data-short'),String(i));
 const snap=async name=>{
  if(process.env.WARTALK_PROOF)await find('#handset').screenshot({path:path.resolve(process.env.WARTALK_PROOF,'war-'+build+'-'+name+'.png')});
 };
 try{
  const url=pathToFileURL(path.join(root,'storyboard/dist',build,'phone/index.html')).href;
  await page.goto(url+'#home');
  await click('#apps [data-app=media]');
  assert.equal(await find('.wtFolder [data-app]').count(),2);
  await snap('folder');
  await click('.wtFolder [data-app=music]');
  assert.match(await find('.wtFolder').innerText(),/tuning the lute/);
  await click('#back');
  await click('.wtFolder [data-app=wartalk]');
  await locate(1);
  await snap('feed');
  await tap('saved');
  assert.equal(await find('[data-wt=all]').getAttribute('aria-pressed'),'true');
  await tap('like');await tap('save');
  assert.equal(await find('[data-wt=like]').getAttribute('aria-pressed'),'true');
  await tap('reply');
  assert.match(await find('.wtInfo').innerText(),/Five stars/);
  await tap('reply');
  const t=()=>find('.wtFeed progress').evaluate(e=>e.value);
  const start=await t();
  await page.waitForTimeout(215);
  assert.equal(start===await t(),reduced);
  const stage=find('.wtStage');
  await tap('stage');
  const paused=await t();
  await page.waitForTimeout(110);
  assert.equal(await t(),paused);
  await tap('stage');
  const box=await stage.boundingBox();
  const x=box.x+box.width/2,y=box.y+box.height/2;
  await page.mouse.move(x,y);
  await page.mouse.down();
  await page.mouse.move(x+3,y-76,{steps:4});
  await page.mouse.up();
  await locate(2);
  if(!reduced)assert.equal(await stage.getAttribute('aria-label'),'Pause short');
  await tap('save');await tap('saved');await tap('next');
  await locate(1);await tap('save');await locate(2);await tap('save');
  assert.equal(await find('[data-wt=all]').getAttribute('aria-pressed'),'true');
  await stage.press('ArrowUp');
  await locate(1);
  await stage.hover();
  await page.mouse.wheel(0,110);
  await page.waitForSelector('.wtFeed[data-short="2"]');
  await tap('prev');
  const scenes=new Set();
  for(let i=0;i<clips.length;i++){
   await locate(i+1);
   if([4,7,10,17,19].includes(i))await snap('clip'+(i+1));
   assert.match(await find('.wtInfo').innerText(),new RegExp(clips[i].name));
   const res=await find('.wtFeed').evaluate(root=>{
    const area=root.getBoundingClientRect(),buttons=[...root.querySelectorAll('button')];
    return buttons.filter(button=>{
     const r=button.getBoundingClientRect();
     return r.left<area.left-1||r.right>area.right+1||r.top<area.top-1||r.bottom>area.bottom+1||
      !button.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2));
    }).map(b=>b.dataset.wt);
   });
   assert.deepEqual(res,[],clips[i].name);
   scenes.add(await find('.wtFeed>canvas').evaluate(c=>c.toDataURL().slice(0,3500)));
   await tap('next');
  }
  assert.equal(scenes.size,20);
  await locate(1);
  await click('#back');
  assert(await find('.wtFolder').isVisible());
  await click('#done');
  assert.equal(await find('.wtFeed').count(),0);
  assert.deepEqual(errors,[]);
  console.log('War Talk '+build+' passed. Twenty clips, likes, saved shelf, wheel, swipe, keyboard and motion.');
 }finally{await page.close()}
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['web','offline'])await test(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
