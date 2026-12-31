'use strict';
// Render the current phone sources in isolation. No client, webcam or screen capture.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const {createServer}=require('node:http');
const {tmpdir}=require('node:os');
const {join,resolve,dirname,basename,extname}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const handset=require('../storyboard/handset.cjs');

async function exercise(browser,url,build){
 const web=build==='web',viewport=web?{width:390,height:844}:{width:1600,height:1000};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:web?'reduce':'no-preference'});
 page.setDefaultTimeout(7000);
 const issues=[];
 page.on('pageerror',e=>issues.push(e.message));
 page.on('requestfailed',r=>issues.push(r.resourceType()+' '+r.failure().errorText));
 await page.route(/^https?:/,route=>{
  if(web&&new URL(route.request().url()).origin===new URL(url).origin)return route.continue();
  issues.push('Unexpected network request');
  return route.abort();
 });
 // feedback.js produces a distinct 129 ms shutter. Observe playback, leaving all cues enabled.
 await page.addInitScript(()=>{
  window.shutterCount=0;
  const start=AudioBufferSourceNode.prototype.start;
  AudioBufferSourceNode.prototype.start=function(...args){
   if(Math.round(this.buffer?.duration*1000)===129)window.shutterCount++;
   return start.apply(this,args);
  };
 });
 const find=s=>page.locator(s),app=name=>find('.application[data-app="'+name+'"]');
 const mode=name=>find('[data-lens="'+name+'"]');
 const shot=find('#shoot'),dialog=find('#capture'),photos=find('.lens [data-app=photos]');
 const expectMode=async name=>{
  assert.equal(await mode(name).getAttribute('aria-pressed'),'true',name);
  assert.equal(await find('[data-lens][aria-pressed=true]').count(),1);
 };
 const evidence=async name=>{
  if(!process.env.CAMERA_EVIDENCE)return;
  const dir=resolve(process.env.CAMERA_EVIDENCE);
  fs.mkdirSync(dir,{recursive:true});
  await find(name==='countdown'?'#capture':'#fit').screenshot({path:join(dir,build+'-'+name+'.png')});
 };
 const layout=async()=>{
  await find('#stage').scrollIntoViewIfNeeded();
  const hidden=await find('#page').evaluate(page=>{
   const errors=[];
   if(page.scrollWidth>page.clientWidth||page.scrollHeight>page.clientHeight)errors.push('page overflow');
   for(const b of page.querySelectorAll('button,a')){
    const r=b.getBoundingClientRect();
    if(r.width<24||r.height<24||r.top<0||r.bottom>innerHeight+1||
       !b.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)))errors.push(b.id||b.textContent);
   }
   return errors;
  });
  assert.deepEqual(hidden,[],'Keep all actions visible at '+viewport.width+' px');
 };
 try{
  await page.goto(url);
  await app('camera').tap();
  await expectMode('scenery');
  assert.match(await shot.getAttribute('aria-label'),/^Take photo/i);
  await layout();
  await evidence('scenery');
  await mode('scenery').press('ArrowRight');
  await expectMode('selfie');
  await evidence('selfie');
  await mode('selfie').press('ArrowLeft');
  await expectMode('scenery');
  const b=await find('#scene').boundingBox(),y=b.y+b.height/2;
  await page.mouse.move(b.x+b.width*.75,y);
  await page.mouse.down();
  await page.mouse.move(b.x+b.width*.25,y,{steps:6});
  await page.mouse.up();
  await expectMode('selfie');
  await find('#change').tap();
  await expectMode('scenery');

  // Cancel by two different routes and rearm before the old waits have expired.
  await shot.press('Enter');
  await dialog.waitFor();
  await page.keyboard.press('Escape');
  await dialog.waitFor({state:'hidden'});
  await shot.tap();
  await find('#cancelShot').tap();
  await dialog.waitFor({state:'hidden'});
  await photos.tap();
  assert.equal(await find('[data-shot]').count(),0);
  await find('#done').click();
  await app('camera').click();
  await mode('selfie').click();
  await shot.hover();
  await page.mouse.down();
  await evidence('press');
  await page.mouse.up();
  await find('#capture [role=status],#capture [aria-live]').first().waitFor();
  assert.equal(await page.evaluate(()=>window.shutterCount),0,'No shutter during cancel or countdown');
  await evidence('countdown');
  await find('.roll').waitFor({timeout:10000});
  await page.waitForFunction(()=>window.shutterCount>0);
  assert.equal(await page.evaluate(()=>window.shutterCount),1);
  await layout();
  await evidence('roll');
  const png=await find('.roll a[download]').getAttribute('href');
  assert.match(png,/^data:image\/png;base64,/);
  assert.equal(await find('[data-shot]').count(),1);
  assert.ok(await find('#enlargeShot img').evaluate(async img=>{
   await img.decode();
   return img.naturalWidth>0&&img.naturalHeight>0;
  }));
  await find('#enlargeShot').press('Enter');
  assert.equal(await find('#enlargeShot').getAttribute('aria-expanded'),'true');
  await page.keyboard.press('Escape');
  assert.equal(await find('#enlargeShot').getAttribute('aria-expanded'),'false');
  await find('#done').click();
  await app('camera').click();
  assert.ok(await photos.locator('img').getAttribute('src')===png,'Show the latest practice shot');
  await evidence('thumbnail');
  await photos.click();
  assert.ok(await find('#enlargeShot img').getAttribute('src')===png);
  await page.reload();
  await app('photos').tap();
  assert.equal(await find('[data-shot],#enlargeShot').count(),0,'Practice shots must clear on reload');
  assert.deepEqual(issues,[]);
  console.log('PASS camera '+build+' · modes, cancel, shutter sound, local PNG, roll, zoom and reload');
 }finally{await page.close()}
}
async function main(){
 const dir=fs.mkdtempSync(join(tmpdir(),'ipeel-camera-')),web=join(dir,'web');
 const types={'.html':'text/html;charset=utf-8','.svg':'image/svg+xml','.png':'image/png','.webp':'image/webp'};
 const server=createServer((req,res)=>{
  if(!/^\/(?:phone\/index\.html|art\/(?:partners\/|match\/)?[\w-]+\.(?:png|svg|webp))$/.test(req.url)||
      !fs.existsSync(join(web,req.url)))return res.writeHead(404).end();
  res.setHeader('Content-Type',types[extname(req.url)]);
  res.end(fs.readFileSync(join(web,req.url)));
 });
 let browser;
 try{
  handset(join(dir,'offline'),false);
  handset(web,true,file=>{
   assert.match(file,/^art\/[\w-]+\.(png|svg)$/);
   fs.copyFileSync(join(__dirname,'../storyboard',file),join(web,file));
   return file;
  });
  await new Promise((done,fail)=>server.once('error',fail).listen(0,'127.0.0.1',done));
  const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
  browser=await chromium.launch({channel,headless:true});
  await exercise(browser,pathToFileURL(join(dir,'offline/phone/index.html')).href,'offline');
  await exercise(browser,'http://127.0.0.1:'+server.address().port+'/phone/index.html','web');
 }finally{
  server.close();
  await browser?.close();
  if(dirname(resolve(dir))===resolve(tmpdir())&&/^ipeel-camera-[a-z0-9]{6}$/i.test(basename(dir))){
   fs.rmSync(dir,{recursive:true,force:true});
  }
 }
}
main().catch(e=>{console.error(e);process.exitCode=1});
