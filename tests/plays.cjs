// Exercises the published deck and the self-contained HTML, with synthetic data only.
const { chromium }=require('playwright-core');
const { pathToFileURL }=require('node:url');
const { resolve }=require('node:path');
const assert=require('node:assert/strict');

async function run(browser,flavor) {
  const p=await browser.newPage({viewport:{width:1440,height:900},reducedMotion:'reduce'});
  const errors=[];
  p.on('pageerror',err=>errors.push(err.message));
  p.on('requestfailed',req=>errors.push(req.resourceType()));
  p.on('console',c=>{if(c.type()==='error')errors.push(c.text().slice(0,100))});
  await p.goto(pathToFileURL(resolve('storyboard/dist/'+flavor+'/playbook/index.html')).href);
  await p.evaluate(()=>document.fonts.ready);
  assert.equal(await p.evaluate(()=>document.fonts.check('18px Bar')),true);
  const live=(id)=>p.evaluate(id=>{map=2;team='A';reset();advancePage(id-1)},id);
  const act=cmd=>p.locator('#hud [data-do="'+cmd+'"]');
  const state=()=>p.evaluate(()=>[selected,last]);
  const center=async node=>{const r=await node.boundingBox();return [r.x+r.width*.5,r.y+r.height*.5]};
  const drag=async(node,target)=>{
    const start=await center(node);await p.mouse.move(...start);
    await p.mouse.down();
    await p.mouse.move(...await center(target),{steps:5});await p.mouse.up()
  };
  await p.click('#list');assert.equal(await p.locator('.tile').count(),30);
  await p.locator('.tile').nth(4).click();await p.click('#keep');
  await p.keyboard.press('ArrowRight');await p.click('#keep');await p.click('#compare');
  assert.equal(await p.locator('.tile').count(),2);
  await p.keyboard.press('Escape');
  await live(4);await p.keyboard.press('a');await p.keyboard.press('h');
  assert.match((await state())[1],/Attack Shipwreck Cove/);
  await live(6);await act('pick|1').click();assert.equal(await p.locator('#hud [data-do^="act|"]').count(),0);
  await live(8);await act('pick|2').click();await act('queen|2').click();
  await act('plus|2').click();await act('count|12').click();
  assert.equal((await state())[1],'INC Camp ×12! Send 2!');
  await live(12);await drag(p.locator('#hud .handle[data-do="rail|1"]'),act('rail|4'));assert.equal((await state())[0],4);
  await live(13);await act('mix|1').click();await act('act|1|Help').click();assert.match((await state())[1],/Help at/);
  await live(14);await p.keyboard.press('q');await p.keyboard.press('3');
  assert.equal(await p.locator('#chooser').count(),1);await p.keyboard.press('Escape');
  await live(15);await act('reserve|4').click();await act('duel|4').click();
  assert.equal((await state())[0],4);assert.equal(await act('duel|1').count(),1);
  await live(19);await p.click('[data-map="3"]');await act('result|1').click();
  await p.fill('#hud input','xyz');assert.equal(await p.locator('#hud [data-do^="act|"]').count(),0);
  await p.fill('#hud input','frostwolf');await p.keyboard.press('Enter');assert.equal((await state())[0],13);
  await live(23);await act('pin|1').click();assert.deepEqual(await p.evaluate(()=>pinned),[0,1]);
  await live(25);await drag(act('wire|1'),act('act|1|Help'));assert.match((await state())[1],/Help at/);
  await live(28);await act('arm|1').click();assert.equal(await p.locator('#hud [data-do^="act|"]').count(),0);
  await live(29);await drag(act('pad'),act('pick|0'));assert.equal((await state())[0],0);
  await live(30);await act('draft|1').click();await act('assist').click();await act('count|4').click();
  assert.equal((await state())[1],'INC Abandoned Tower ×4! Send 1!');
  await p.click('#flag');await act('verb|1').click();await act('act|4|Cap Now').click();
  assert.equal((await state())[1],'Cap the flag now!');
  await p.click('#flag');assert.equal(await act('act|4|Cap Now').count(),0);
  await p.click('[data-lab="pickup"]');await p.click('[data-lab="pickup"]');
  assert.equal(await p.locator('#hud .timer').count(),2);
  await act('heal').click();assert.match((await state())[1],/heal/);
  await act('dispel').click();assert.match((await state())[1],/dispel/);
  for(let i=0;i<6;i++)await p.click('[data-lab="ko"]');
  assert.equal((await p.locator('#hud .hot strong').textContent()),'×10');
  if(flavor==='web'){
    const sweep=await p.evaluate(()=>{
      const issues=new Set();
      let cases=0;
      for(map=0;map<4;map++){
        reset();
        for(let n=0;n<30;n++){
          advancePage(n,false);
          for(const j of all()){
            pick(j);cases++;
            for(const b of hud.querySelectorAll('button')){
              const r=b.getBoundingClientRect();
              const top=document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)?.closest('button');
              if(top!==b||b.scrollWidth>b.clientWidth+6)issues.add([maps[map],n+1,b.dataset.do,top?.dataset.do,b.scrollWidth-b.clientWidth].join('/'));
            }
          }
        }
      }
      map=2;reset();advancePage(0);
      return {cases,issues:[...issues].slice(0,30)};
    });
    assert.equal(sweep.cases,1440);assert.deepEqual(sweep.issues,[]);
    console.log('PASS all 48 objectives across 30 studies, visible button centers and overflow');
  }
  await p.setViewportSize({width:390,height:844});
  await live(3);await p.click('#size');
  assert(await p.evaluate(()=>document.body.scrollWidth<=390&&$('#labbar').getBoundingClientRect().bottom<=$('footer').getBoundingClientRect().top+1));
  await p.close();assert.deepEqual(errors,[]);
  console.log('PASS playbook · '+flavor+' · controls, pickups, K.O., flag, touch target layout, shortlist and compare');
}
(async()=>{
  const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
  const browser=await chromium.launch({channel,headless:true});
  try{await run(browser,'offline');await run(browser,'web')}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
