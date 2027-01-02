'use strict';

// Injected by the local phone browser check. Start on an awake Home page.
// Only packaged art and the five example games in the browser are inspected.
async function runUpdatesChecks(){
 const ok=(value,detail)=>{if(!value)throw Error(detail)};
 const get=s=>{
  const node=document.querySelector(s);
  ok(node,'Missing '+s);
  return node;
 };
 const click=s=>get(s).click();
 const decoded=async parent=>{
  const images=[...parent.querySelectorAll('img')];
  ok(images.length,'Missing artwork');
  await Promise.all(images.map(img=>img.decode()));
  ok(images.every(img=>img.naturalWidth&&img.naturalHeight),'Empty artwork');
 };
 const fits=node=>ok(node.scrollWidth<=node.clientWidth+1,'Horizontal overflow at '+(node.dataset.update||node.dataset.spread||node.className||node.tagName)+' '+node.scrollWidth+' > '+node.clientWidth);
 const action=name=>click('[data-update="'+name+'"]');
 click('#showUpdates');
 const tablet=get('#peelUpdates[open]'),screen=tablet.querySelector('.ptScreen');
 const names=['Taxi','DoughDash','Daily Crit','Call'];
 const copy=['yellow cab','mages reply','Crime News','support keys'];
 for(const [i,name] of names.entries()){
  click('[data-spread="'+i+'"]');
  const hero=get('.updateHero');
  ok(hero.dataset.feature===name&&hero.innerText.includes(copy[i]),'Wrong spread for '+name);
  ok(get('#peelUpdates nav [aria-pressed=true]').dataset.spread===String(i),'Selected spread '+name);
  await decoded(tablet);
  fits(screen);fits(hero);
  if(innerWidth>=1256&&innerHeight>=928)ok(screen.scrollHeight<=screen.clientHeight+1,'Tall desktop spread '+name);
  for(const b of tablet.querySelectorAll('button')){
   if(b.offsetWidth)fits(b);
  }
 }
 get('[data-spread="3"]').dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowRight',bubbles:true,cancelable:true}));
 ok(get('.updateHero').dataset.feature==='Taxi','Spread keyboard wrap');
 action('lock');action('smaller');
 ok(Number(tablet.style.scale)<1,'Smaller tablet');
 action('larger');action('lock');
 ok(get('[data-update=smaller]').hidden,'Lock tablet');
 click('[data-spread="1"]');
 action('minimize');
 ok(!tablet.open,'Minimize tablet');
 click('#updatesMini');
 ok(tablet.open&&get('.updateHero').dataset.feature==='DoughDash','Restore current spread');
 action('done');
 ok(!tablet.isConnected&&document.activeElement===get('#showUpdates'),'Close and restore focus');
 click('#showUpdates');action('home');
 ok(!document.querySelector('#peelUpdates'),'Fingerprint exit');
 click('#apps [data-app=media]');click('.wtFolder [data-app=news]');
 const paper=get('.cityShop[data-shop=news]'),page=get('#page');
 const tap=id=>click('[data-shop-do="'+id+'"]');
 const stories=()=>[...paper.querySelectorAll('.critStory')];
 const all={pvp:5,news:10,satire:6};
 ok(paper.dataset.desk==='pvp','Expected match history first');
 const images=new Set();
 for(const [desk,count] of Object.entries(all)){
  tap(desk);
  ok(stories().length===count,'Expected '+count+' items on '+desk);
  ok(!paper.querySelector('a'),'Unexpected external link');
  await decoded(paper);fits(page);
  const titles=stories().map(b=>b.querySelector('strong').textContent);
  ok(new Set(titles).size===count,'Unique headlines on '+desk);
  ok(page.scrollHeight>page.clientHeight,'Expected a vertical list on '+desk);
  for(let i=0;i<count;i++){
   const item=stories()[i];
   item.scrollIntoView({block:'nearest',behavior:'instant'});
   item.click();
   const article=get('.cityShop article');
   ok(article.querySelector('h2').textContent===titles[i],'Headline mismatch '+desk+' '+i);
   ok(page.scrollTop===0,'Expected top of article');
   ok(!/\d+\s*\/\s*\d+/.test(get('#title').textContent),'Unexpected page count');
   await decoded(article);fits(page);
   if(desk==='pvp'){
    const image=article.querySelector('.critPhoto');
    ok(image.naturalWidth===512&&image.naturalHeight===256,'Report artwork');
    images.add(image.currentSrc);
    const figures=[...article.querySelectorAll('dd')].map(n=>n.textContent);
    ok(figures.length===6,'Report figures');
    if(!i)ok(figures.join(',')==='9,0,28,220,160,180','Most recent game including zero deaths');
    tap('down');ok(page.scrollTop>0,'Read scorecard');
    tap('up');ok(!page.scrollTop,'Return to lead');
   }
   if(!i){
    tap('print');
    ok(!get('.cityShop article.critLarge').querySelector('img'),'Large print');
    tap('print');
    ok(get('.cityShop article .critPhoto'),'Restore illustration');
   }
   tap('return');
   ok(document.activeElement===stories()[i],'Focus after article '+i);
   ok(stories()[i].querySelector('.critStatus').textContent==='Read','Read status');
  }
  stories().at(-1).click();tap('another');
  ok(get('.cityShop article h2').textContent===titles[0],'Next wraps on '+desk);
  tap('return');
 }
 ok(images.size===5,'Five distinct police illustrations');
 tap('news');page.scrollTop=page.scrollHeight;
 const position=page.scrollTop;
 tap('satire');tap('news');
 ok(position>0&&page.scrollTop===position,'Restore the news desk scroll position');
 click('#back');
 ok(get('.wtFolder [data-app=news]'),'Back to Apps');
 click('#done');
 return {spreads:names.length,stories:all,matchArt:images.size};
}

module.exports=runUpdatesChecks;
if(require.main===module)require('./phone-parity.cjs');
