'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const root=path.resolve(__dirname,'..');
const clips=vm.runInNewContext(['films','wartalk-art'].map(n=>fs.readFileSync(path.join(root,'storyboard/phone/'+n+'.js'),'utf8')).join('\n')+'\n[...featuredFilms,...warArt.clips]');
const native=fs.readFileSync(path.join(root,'iPeel/WarTalk.lua'),'utf8');
assert.equal(clips.length,23);
assert.deepEqual(Array.from(clips.slice(0,3),c=>c.name),['CaptainVolley','GearFever','NightGrind']);
assert.deepEqual(Array.from(clips.slice(0,7),c=>c.seconds),[6,6,6,6,6,6,6]);
assert.equal(new Set(clips.slice(7).map(item=>item.seconds)).size,16);
for(const item of clips){
 for(const key of ['name','line','reply','place','poster','seconds'])assert(native.includes(key+'='+JSON.stringify(item[key])));
 for(const [id,...keys] of item.tracks||[]){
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
 const page=await browser.newPage({viewport:reduced?{width:360,height:740}:{width:1440,height:960},hasTouch:reduced,reducedMotion:reduced?'reduce':'no-preference'});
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
  const base=path.join(root,'storyboard/dist',build);
  // A Pages canvas and its sprite sheets share one origin. file:// assets
  // are opaque origins and prevent comparison of the actual frame pixels.
  if(build==='web')await page.route('**/*',route=>{
   const u=new URL(route.request().url()),file=path.resolve(base,'.'+u.pathname);
   if(u.origin!=='https://ipeel.test'||!file.startsWith(base+path.sep)||!fs.existsSync(file))return route.abort();
   return route.fulfill({path:file});
  });
  const url=build==='web'?'https://ipeel.test/phone/index.html':pathToFileURL(path.join(base,'phone/index.html')).href;
  await page.goto(url+'#home');
  await click('#apps [data-app=media]');
  assert.deepEqual(await find('.wtFolder [data-app] span').allTextContents(),['KekTok','SpotiFight','Taxi','DoughDash','BonkBay','ClamCents','Daily Crit','Guard Radio']);
  await snap('folder');
  await click('.wtFolder [data-app=music]');
  assert.equal(await find('#title').textContent(),'SpotiFight');
  assert.ok(await find('.sfMusic').isVisible());
  await click('#back');
  await click('.wtFolder [data-app=wartalk]');
  await locate(1);
  await snap('feed');
  assert.equal(await find('#title').textContent(),'KekTok');
  const stage=find('.wtStage');
  const t=()=>find('.wtFeed progress').evaluate(e=>e.value);
  const pressed=key=>find('[data-wt="'+key+'"]').getAttribute('aria-pressed');
  async function checkMotion(playing){
   const start=await t();
   if(playing)await page.waitForFunction(value=>document.querySelector('.wtFeed progress').value!==value,start);
   else{await page.waitForTimeout(145);assert.equal(await t(),start)}
   assert.equal(await stage.getAttribute('aria-label'),playing?'Pause short':'Play short');
  }
  async function toggle(){
   const label=await stage.getAttribute('aria-label');
   await tap('stage');
   await page.waitForFunction(label=>document.querySelector('.wtStage').getAttribute('aria-label')!==label,label);
  }
  await checkMotion(!reduced);
  await tap('saved');await tap('following');
  assert.equal(await pressed('all'),'true');
  if(reduced){await stage.tap();await stage.tap()}else await stage.dblclick();
  assert.equal(await pressed('like'),'true');
  await page.waitForTimeout(300);await checkMotion(!reduced);
  await tap('like');assert.equal(await pressed('like'),'false');
  await tap('follow');await tap('save');
  if(reduced)await toggle();
  await checkMotion(true);
  await find('#banner').waitFor({state:'hidden'});
  await snap('playing');
  await tap('reply');
  const comments=find('.wtComments li');
  assert.equal(await comments.count(),3);
  assert((await comments.first().innerText()).includes(clips[0].reply));
  const atSheet=await t();
  await snap('comments');
  await page.waitForTimeout(140);assert.equal(await t(),atSheet);
  await tap('close');await checkMotion(true);
  await tap('caption');await click('#back');
  assert(await find('.wtComments').isHidden());
  await toggle();await checkMotion(false);
  await stage.dblclick();await checkMotion(false);
  await click('#back');await click('.wtFolder [data-app=wartalk]');
  await checkMotion(!reduced);
  if(reduced)await toggle();
  await checkMotion(true);
  const box=await stage.boundingBox();
  const x=box.x+box.width/2,y=box.y+box.height/2;
  await page.mouse.move(x,y);
  await page.mouse.down();
  await page.mouse.move(x+3,y-76,{steps:4});
  await page.mouse.up();
  await locate(2);
  await checkMotion(!reduced);
  await tap('following');await locate(1);
  assert.equal(await pressed('follow'),'true');
  await tap('follow');assert.equal(await pressed('all'),'true');
  await tap('next');await locate(2);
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
   if([1,2,3,4,7,10,17,19].includes(i))await snap('clip'+(i+1));
   const info=await find('.wtInfo').innerText();
   for(const detail of [clips[i].name,clips[i].line,clips[i].place])assert(info.includes(detail),detail);
   const res=await find('.wtFeed').evaluate(root=>{
    const area=root.getBoundingClientRect(),buttons=[...root.querySelectorAll('button')];
    return buttons.filter(button=>{
     const r=button.getBoundingClientRect();
     if(!r.width&&!r.height)return false;
     return r.left<area.left-1||r.right>area.right+1||r.top<area.top-1||r.bottom>area.bottom+1||
      !button.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2));
    }).map(b=>b.dataset.wt);
   });
   assert.deepEqual(res,[],clips[i].name);
   const pixels=()=>find('.wtFeed>canvas').evaluate(c=>{
    const thumb=document.createElement('canvas');
    thumb.width=32;thumb.height=54;
    thumb.getContext('2d').drawImage(c,0,0,32,54);
    return thumb.toDataURL();
   });
   const before=await pixels();
   scenes.add(before);
   if(i<7){
    if(reduced)await stage.press('Space');
    await page.waitForTimeout(350);
    assert(before!==await pixels(),clips[i].name+' did not animate');
   }
   await tap('reply');
   assert((await comments.first().innerText()).includes(clips[i].reply));
   const words=await find('.wtComments li span').allTextContents();
   assert.equal(new Set(words).size,3);
   for(const line of words)assert(native.includes(JSON.stringify(line)),line);
   await page.keyboard.press('Escape');
   assert(await find('.wtComments').isHidden());
   await tap('next');
  }
  assert.equal(scenes.size,23);
  await locate(1);
  assert.equal(await page.evaluate(()=>matchMedia('(prefers-reduced-motion: reduce)').matches),reduced);
  await page.emulateMedia({reducedMotion:reduced?'no-preference':'reduce'});
  await page.waitForSelector('.wtStage[aria-label="'+(reduced?'Pause':'Play')+' short"]');
  await checkMotion(reduced);
  await click('#back');
  assert(await find('.wtFolder').isVisible());
  await click('#done');
  assert.equal(await find('.wtFeed').count(),0);
  assert.deepEqual(errors,[]);
  console.log('KekTok '+build+' passed. 23 clips, playback, likes, follows, saved shelf, comments, wheel, swipe and keyboard.');
 }finally{await page.close()}
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['web','offline'])await test(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
