'use strict';
// Inspect every available photo through the Settings preview, without adding match results.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {readFileSync,readdirSync}=require('node:fs');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

const people={
 Human:['Alden','Mira'],Dwarf:['Bram','Hildi'],'Night Elf':['Thalen','Selene'],Gnome:['Dex','Tilly'],
 Orc:['Drog','Kora'],Undead:['Silas','Vera'],Tauren:['Hanu','Muna'],Troll:['Zalo','Zina']
};
const art=resolve(__dirname,'../storyboard/art/partners');
const files=readdirSync(art);
assert.equal(files.length,192);
const bytes=files.map(file=>readFileSync(resolve(art,file)));
assert.equal(new Set(bytes.map(b=>b.toString('base64'))).size,192);
const total=bytes.reduce((sum,b)=>sum+b.length,0);
assert.ok(total<16*1024*1024,'Check photo compression before expanding the portable build');
async function check(browser,build){
 const root=resolve(__dirname,'../storyboard/dist',build);
 const origin='https://phone.test/';
 const page=await browser.newPage({viewport:build==='web'?{width:375,height:760}:{width:1920,height:1080},hasTouch:true});
 const failures=[],fetched=new Set();
 page.setDefaultTimeout(6000);
 const at=s=>page.locator(s);
 const tap=s=>at(s).tap();
 page.on('pageerror',e=>failures.push(e.message));
 await page.route(/^https?:/,route=>{
  const url=route.request().url(),file=url.slice(origin.length);
  if(build==='web'&&url.startsWith(origin)&&/^(phone\/index\.html|art\/[\w-]+\.(png|svg)|art\/partners\/[a-z]+-\d\d\.webp)$/.test(file)){
   if(file.endsWith('.webp'))fetched.add(file);
   return route.fulfill({path:resolve(root,file)});
  }
  failures.push('Unexpected network access');
  return route.abort();
 });
 try{
  await page.goto(build==='web'?origin+'phone/index.html':pathToFileURL(resolve(root,'phone/index.html')).href);
  await tap('#apps [data-app=settings]');
  assert.equal(fetched.size,0,'Do not fetch any album on startup');
  const viewer=at('#partnerViewer');
  const picture=at('.albumFrame img');
  const visited=new Set();
  for(const [race,names] of Object.entries(people)){
   for(const [sex,name] of names.entries()){
    await at('#partnerRace').selectOption(race);
    await at('#partnerGender').selectOption(sex?'Female':'Male');
    await tap('#partnerAlbumPreview');
    assert.equal(await at('#albumPrev').isDisabled(),true);
    assert.equal(await at('#dock').evaluate(n=>n.inert),true);
    assert.ok((await viewer.innerText()).includes(name));
    for(let i=0;i<12;i++){
     const id=name.toLowerCase()+'-'+String(i).padStart(2,'0');
     if(i)await page.keyboard.press('ArrowRight');
     const result=await picture.evaluate(async img=>{
      await img.decode();
      const frame=img.closest('#glass').getBoundingClientRect(),r=img.getBoundingClientRect();
      return {shot:img.dataset.shot,alt:img.alt,fit:getComputedStyle(img).objectFit,
       width:img.naturalWidth,height:img.naturalHeight,fill:r.width/frame.width,
       inside:r.y>=frame.y&&r.bottom<=frame.bottom&&r.left>=frame.left-1&&r.right<=frame.right+1};
     });
     assert.equal(result.shot,id);
     assert.ok(result.alt.startsWith(name+' '));
     assert.ok(result.width>=400&&result.height*2===result.width*3,id+' resolution');
     assert.ok(result.inside&&result.fill>.99&&result.fit==='contain',id+' framing');
     assert.ok((await viewer.innerText()).includes(['0 K.O.s','1 to 4 K.O.s','5 to 9 K.O.s','10+ K.O.s'][Math.floor(i/3)]));
     visited.add(result.shot);
    }
    assert.equal(await at('#albumNext').isDisabled(),true);
    await tap('#albumPrev');
    assert.equal(await picture.getAttribute('data-shot'),name.toLowerCase()+'-10');
    await at('#albumNext').focus();
    await page.keyboard.press('Enter');
    assert.equal(await page.evaluate(()=>document.activeElement.id),'albumClose');
    await page.keyboard.press('ArrowLeft');
    assert.equal(await picture.getAttribute('data-shot'),name.toLowerCase()+'-10');
    await tap('#albumClose');
    assert.equal(await viewer.count(),0);
    assert.equal(await at('#dock').evaluate(n=>n.inert),false);
    assert.equal(await page.evaluate(()=>document.activeElement.id),'partnerAlbumPreview');
   }
  }
  assert.equal(visited.size,192);
  assert.equal(fetched.size,build==='web'?192:0);
  assert.equal(await page.evaluate(()=>localStorage.getItem('pingfist.phone.partner.history.v1')),null);
  await tap('#partnerAlbumPreview');
  await tap('#power');
  assert.equal(await viewer.count(),0);
  await tap('#power');
  await tap('#dock [data-app=messages]');
  await tap('#openPartner');
  assert.equal(await at('#partnerThread article').count(),0);
  // A six-second notification may expire while the album remains open.
  await tap('#partnerSettings');
  await tap('#endMatch');
  assert.equal(await at('#partnerPeek').count(),1);
  await tap('#partnerAlbumPreview');
  await at('#partnerPeek').waitFor({state:'detached',timeout:9000});
  assert.equal(await viewer.count(),1);
  await page.keyboard.press('ArrowRight');
  assert.ok((await at('#partnerViewer footer [role=status]').getAttribute('aria-label')).includes('photo 2 of 12'));
  await page.keyboard.press('Escape');
  assert.equal(await page.evaluate(()=>document.activeElement.id),'partnerAlbumPreview');
  assert.deepEqual(failures,[]);
  console.log('PASS '+build+' · 16 albums, 192 distinct full-frame photos, keyboard and touch, wake, no preview history');
 }finally{await page.close()}
}
(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await check(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
