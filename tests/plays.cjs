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
  assert.equal(await p.locator('#num').textContent(),'121');
  await p.click('#list');assert.equal(await p.locator('.tile').count(),140);
  await p.click('[data-set="five"]');assert.equal(await p.locator('.tile').count(),20);
  await p.click('[data-set="four"]');assert.equal(await p.locator('.tile').count(),20);
  await p.click('[data-set="three"]');assert.equal(await p.locator('.tile').count(),20);
  await p.click('[data-set="two"]');assert.equal(await p.locator('.tile').count(),50);
  await p.click('[data-set="one"]');assert.equal(await p.locator('.tile').count(),30);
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
  // Mix a favorite from each volume. Gallery rendering cannot replace live handlers.
  await live(31);await p.click('#keep');await p.click('#compare');
  assert.equal(await p.locator('.tile').count(),3);
  await p.keyboard.press('Escape');await p.click('#nextpick');
  assert.equal(await p.locator('#num').textContent(),'05');
  await live(31);await p.click('#hud .sealpress');assert.equal((await state())[0],2);
  await p.click('#pressure');assert.match(await p.locator('#hud').textContent(),/11 ALLIES/);
  await p.click('#lighting');assert.equal(await p.locator('body').getAttribute('data-light'),'1');
  await live(39);
  assert.equal(await p.locator('#hud .watch').textContent(),'Help');
  await p.click('#pressure');assert.equal(await p.locator('#hud .watch').textContent(),'Clear');
  await p.click('#pressure');await p.click('#hud .watch');
  assert.equal(await p.locator('#chooser').count(),1);await p.keyboard.press('Escape');
  await live(46);await p.click('#hud .oband');await p.click('#hud .oscan');
  assert.equal((await state())[0],3);
  await live(51);await p.locator('#hud .oprior').first().click();
  assert.equal(await p.locator('#hud .heal.ourgent').count(),1);
  await live(50);await p.click('#list');await p.keyboard.press('Escape');
  await p.click('#hud .ofold');assert.equal(await p.evaluate(()=>studyState.fold),true);
  await live(57);await p.click('#hud .steer');assert.equal((await state())[0],2);
  await live(59);await p.evaluate(()=>{owner.fill(team);refresh()});
  assert.equal(await p.locator('#hud button.surf').count(),0);
  await live(63);assert.equal(await p.locator('#hud button.pass').count(),0);
  await p.locator('#hud .jersey').nth(2).click();await p.click('#hud button.pass');
  assert.equal((await state())[0],1);
  await live(70);await p.click('#hud .proof');await p.click('#hud .headline');
  assert.equal((await state())[1],'Help at Abandoned Tower!');
  await live(71);await p.click('#hud .loupe');assert.equal(await p.evaluate(()=>studyState.tight),true);
  await live(72);
  const tear=async distance=>{
    const [x,y]=await center(act('act|1|Help'));
    await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(x+distance,y,{steps:6});await p.mouse.up();
  };
  await tear(10);assert.equal((await state())[1],'');
  await tear(70);assert.equal((await state())[1],'Help at Abandoned Tower!');
  await live(73);await p.keyboard.press('a');assert.equal((await state())[0],2);
  await p.keyboard.press('2');assert.equal((await state())[1],'Help at Camp!');
  await live(74);await p.locator('#hud .cut').nth(1).click();
  await p.locator('#hud .clipping').nth(2).click();
  assert.equal((await state())[1],'');
  await p.locator('#hud .clipping').nth(1).click();await p.click('#hud .copy');
  assert.equal((await state())[1],'Help at Camp!');
  await p.locator('#hud .cut').nth(1).click();await p.locator('#hud .clipping').nth(2).click();
  await p.click('[data-lab="flip"]');assert.equal(await p.locator('#hud button.copy').count(),0);
  await live(75);await p.click('#hud .mirror');assert.equal(await p.evaluate(()=>studyState.mirror),true);
  await live(76);await act('act|1|INC').click();await act('cancel').click();
  assert.equal(await p.locator('#hud .tally').count(),0);
  await act('act|1|INC').click();await act('plus|2').click();await act('count|12').click();
  assert.equal((await state())[1],'INC Abandoned Tower ×12! Send 2!');
  assert.equal(await p.locator('#hud .tally').textContent(),'1');
  await p.click('#hud .tally');assert.equal(await p.locator('#hud .tally').count(),0);
  await live(77);await p.click('#hud .redPlate');assert.equal((await state())[0],0);
  await p.locator('#hud .faint').first().click();assert.equal(await p.locator('#hud .faint').count(),0);
  await live(78);await p.keyboard.press('3');await p.click('#hud .loud');
  assert.equal((await state())[1],'INC Camp ×8!');
  await live(79);await drag(p.locator('#hud .zip'),p.locator('#hud .tab').last());
  assert.equal(await p.evaluate(()=>studyState.file[4]),1);
  await live(80);await p.click('#hud .voice');assert.match(await act('act|1|Help').textContent(),/Help at Abandoned Tower/);
  await p.click('#flag');await act('act|4|Hold').click();assert.equal((await state())[1],'Hold the flag!');
  await p.click('#flag');assert.equal(await act('act|4|Hold').count(),0);
  await act('act|4|Take Mid').click();assert.match((await state())[1],/Take mid/);
  const kit=await p.evaluate(()=>{
    const failures=[];
    for(let i=30;i<80;i++){
      reset();advancePage(i,false);
      for(const aid of ['heal','dispel']){
        hud.querySelector('[data-do="'+aid+'"]')?.click();
        if(!last.toLowerCase().includes(aid)||!hud.querySelector('.float'))failures.push([i+1,aid]);
      }
      ko=9;document.querySelector('[data-lab="ko"]').click();
      if(!hud.querySelector('.hot strong')?.textContent.includes('10'))failures.push([i+1,'KO']);
      pickup();pickup();
      if(hud.querySelectorAll('.timer').length!==2)failures.push([i+1,'clocks']);
      if(!hud.querySelector('.hero')||!hud.querySelector('.gauge'))failures.push([i+1,'portrait']);
    }
    return failures;
  });
  assert.deepEqual(kit,[]);
  if(flavor==='web'){
    const sweep=await p.evaluate(()=>{
      const issues=new Set();
      let cases=0;
      for(map=0;map<4;map++){
        reset();
        for(let n=0;n<80;n++){
          advancePage(n,false);
          for(const j of all()){
            pick(j);cases++;
            for(const b of hud.querySelectorAll('button')){
              const r=b.getBoundingClientRect();
              const top=document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)?.closest('button');
              if(top!==b||b.scrollWidth>b.clientWidth+6||(n>=30&&b.scrollHeight>b.clientHeight+6))issues.add([maps[map],n+1,b.dataset.do,top?.dataset.do,b.scrollWidth-b.clientWidth].join('/'));
            }
          }
        }
      }
      map=2;reset();advancePage(0);
      return {cases,issues:[...issues].slice(0,30)};
    });
    assert.equal(sweep.cases,3840);assert.deepEqual(sweep.issues,[]);
    console.log('PASS all 48 objectives across 80 studies, visible button centers and overflow');
  }
  await p.setViewportSize({width:390,height:844});
  await live(3);await p.click('#size');
  assert(await p.evaluate(()=>document.body.scrollWidth<=390&&$('#labbar').getBoundingClientRect().bottom<=$('footer').getBoundingClientRect().top+1));
  const overflow=await p.evaluate(()=>{
    const bad=[];
    for(let n=30;n<80;n++){
      advancePage(n,false);
      const r=hud.getBoundingClientRect();
      if(document.body.scrollWidth>innerWidth||r.right>innerWidth+1||r.left<0||r.bottom>$('#labbar').getBoundingClientRect().top+1)bad.push(n+1);
    }
    return bad;
  });
  assert.deepEqual(overflow,[]);
  await p.close();assert.deepEqual(errors,[]);
  console.log('PASS playbook · '+flavor+' · controls, pickups, K.O., flag, touch target layout, shortlist and compare');
}
(async()=>{
  const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
  const browser=await chromium.launch({channel,headless:true});
  try{await run(browser,'offline');await run(browser,'web')}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
