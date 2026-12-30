'use strict';
// Settings exposes the original albums. Check bonus assets separately without granting rewards.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {readFileSync,readdirSync}=require('node:fs');
const portablePhone=require('./story-fixture.cjs');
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
const dates=resolve(__dirname,'../storyboard/art/dates');
const bonus=Object.values(people).flat().flatMap(name=>
 Array.from({length:10},(_,i)=>name.toLowerCase()+'-'+(12+i)+'.webp'));
assert.deepEqual(readdirSync(dates).sort(),bonus.sort());
const originals=bonus.map(file=>readFileSync(resolve(dates,file)).toString('base64'));
assert.equal(new Set(originals).size,160,'Each bonus scene has its own art');

async function checkBonus(page,root,build){
 const web=build==='web';
 // Verify bundle keys and exact source bytes before decoding. Never fetch a URL from saved data.
 const scenes=await page.evaluate(files=>files.map(file=>partnerAssets[file.slice(0,-5)]),bonus);
 for(const [i,file] of bonus.entries()){
  const expected=web?'../art/dates/'+file:'data:image/webp;base64,'+originals[i];
  assert.ok(scenes[i]===expected,'Bonus asset mapping for '+file);
  if(web)assert.ok(readFileSync(resolve(root,'art/dates',file)).toString('base64')===originals[i],file);
 }
 const decoded=await page.evaluate(async()=>{
  const ids=[];
  for(const person of romance.profiles){
   for(let photo=12;photo<=21;photo++){
    const button=document.createElement('button');
    partnerAlbum.attach(button,{...person,photo},romance.portrait);
    const image=button.querySelector('img');
    image.loading='eager';
    await image.decode();
    if(image.naturalWidth!==image.naturalHeight||!image.naturalWidth||
     !button.classList.contains('squarePhoto')||!image.alt.startsWith(person.name+' ')||
     image.alt.includes('undefined'))throw Error('Invalid square scene for '+person.name+' '+photo);
    ids.push(image.dataset.shot+'.webp');
   }
  }
  return ids;
 });
 assert.deepEqual(decoded.sort(),bonus);
}
async function check(browser,build){
 const root=resolve(__dirname,'../storyboard/dist',build);
 const origin='https://phone.test/';
 const page=await browser.newPage({viewport:build==='web'?{width:375,height:760}:{width:1920,height:1080},hasTouch:true,serviceWorkers:'block'});
 const failures=[],fetched=new Set();
 page.setDefaultTimeout(6000);
 const at=s=>page.locator(s);
 const tap=s=>at(s).tap();
 page.on('pageerror',e=>failures.push(e.message));
 await page.route(/^https?:/,route=>{
  const url=route.request().url(),file=url.slice(origin.length);
  if(build==='web'&&route.request().method()==='GET'&&url.startsWith(origin)&&
   /^(?:phone\/index\.html|art\/(?:[\w-]+\/)?[\w-]+\.(?:png|svg|webp))$/.test(file)){
   if(/^art\/(?:partners|dates)\//.test(file))fetched.add(file);
   return route.fulfill({path:resolve(root,file)});
  }
  failures.push('Unexpected network access');
  return route.abort();
 });
 try{
  const url=build==='web'?origin+'phone/index.html':await portablePhone(page,resolve(root,'phone/index.html'));
  await page.goto(url+'#home');
  assert.deepEqual(failures,[],'Phone initialization');
  await at('#studio[data-tab="home"] #apps [data-app=settings]').waitFor({state:'visible'});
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
    await page.keyboard.press('ArrowRight');
    assert.equal(await picture.getAttribute('data-shot'),name.toLowerCase()+'-11','Preview ends before rewards');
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
  assert.ok([...fetched].every(file=>file.startsWith('art/partners/')),'No bonus requests during preview');
  await checkBonus(page,root,build);
  assert.equal(fetched.size,build==='web'?352:0);
  assert.equal(await page.evaluate(()=>localStorage.getItem('pingfist.phone.partner.history.v1')),null);
  await tap('#partnerAlbumPreview');
  await tap('#power');
  assert.equal(await viewer.count(),0);
  await tap('#power');
  await tap('#dock [data-app=messages]');
  await tap('#openPartner');
  assert.equal(await at('#partnerThread [data-ko]').count(),0,'A greeting is not a match result');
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
  console.log('PASS '+build+' · 16 albums, 192 full-frame previews, 160 separate square bonus scenes, keyboard and touch, wake, no preview history');
 }finally{await page.close()}
}
(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await check(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
