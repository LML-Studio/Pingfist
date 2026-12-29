// Private, fictional K.O. messages. No roster, whispers, Match storage or chat transport.
const kudos=(()=>{
 const phrases=[
  "That finish was clean!",
  "Big play. Keep it up!",
  "Hey, nice one!",
  "Okay, I saw that!",
  "Now that’s a highlight.",
  "Save that one for the recap!",
  "You made that look easy.",
  "That timing was unreal.",
  "We needed that. Nice work!",
  "One for the highlight reel.",
  "Good stuff! I’m with you.",
  "My chat just lit up!",
  "You’re on fire, man!",
  "What a play!",
  "That’s the way to do it.",
  "I blinked and you got it!",
  "You absolutely nailed that.",
  "Remind me to queue with you.",
  "Front row seat to a great play.",
  "Talk about perfect timing!",
  "That’s how we turn it around.",
  "My party needs you next game.",
  "Who needs a buff with form like that?",
  "There it is. Keep rolling!",
  "You’re making our team look good.",
  "I’m stealing that move.",
  "Can I get a replay?",
  "Look at you go!",
  "Somebody save that clip.",
  "Go on then, show us how it’s done!",
  "Was that a crit or a meteor?",
  "Even the scoreboard felt that.",
  "GG on that one!",
  "That finish deserves a /cheer.",
  "You’re the reason I love PvP.",
  "Hold on, I need to screenshot this.",
  "That one put a grin on my face.",
  "I’d give that ten out of ten.",
  "You had that one all the way.",
  "That’s a proper battleground play.",
  "Keep it up. We’ve got your back.",
  "Your timing is ridiculous!",
  "That’s what I call a power move.",
  "You brought the heat!",
  "Somebody’s had their morning buff.",
  "That deserves a victory lap.",
  "Did you plan that? Brilliant!",
  "The squad is loving this.",
  "Okay, that was slick.",
  "I like your style!",
  "That play belongs in guild chat.",
  "You’re in the zone!",
  "What a way to make it count.",
  "That’s my teammate right there!",
  "Keep that momentum going!",
  "Give that player a mount!",
  "Can we put you on speed dial?",
  "Save me a spot next queue.",
  "Textbook finish. Seriously.",
  "I nearly dropped my keyboard!"
 ];
 const samples=["Kael","Vesper","Moss","Briar","Eira","Flint","Sable","Tavi","Kestrel","Pip","Nori","Nim","Copper","Rhys","Venn","Alda","Wisp","Ori","Echo","Astrid","Axel","Rue","Cinder","Lumen","Juno","Lyra","Mako","Rook","Quill","Kira","Oak","Rin","Elio","Skye","Tess","Talon","Nyx","Eden","Mica"];
 let deck;
 let pool=[],history=[],names=[],lines=[],pending=[],timer,lastFrom,lastLine;
 function draw(bag,source,previous){
  if(!bag.length){
   bag.push(...source);
   for(let i=bag.length-1;i>0;i--){
    const j=Math.floor(Math.random()*(i+1));
    [bag[i],bag[j]]=[bag[j],bag[i]];
   }
   if(bag.length>1&&bag.at(-1)===previous)[bag[0],bag[bag.length-1]]=[bag.at(-1),bag[0]];
  }
  return bag.pop();
 }
 function hide(){
  clearTimeout(timer);timer=null;pending=[];
  if(el('koText'))el('koText').hidden=true;
 }
 function start(field){
  hide();
  // Team size includes the player. The roster can contain duplicate entries.
  const size=[10,15,15,40][field];
  const roster=['You',...samples.slice(0,size-1)];
  pool=[...new Set(roster.filter(x=>x!=='You'))];
  names=[];lines=[];history=[];lastFrom=lastLine=null;
 }
 function display(){
  const card=el('koText');
  if(!pending.length||!card||mode==='off'){hide();return}
  const m=pending.shift();
  card.hidden=false;
  card.innerHTML='<i>'+symbol('messages',24)+'</i><span><strong>'+esc(m.from)+'<small>Simulated · K.O. '+m.ko+'</small></strong><span>'+esc(m.line)+'</span></span>';
  card.classList.toggle('isOverlay',!!app||isLibrary());
  if(!matchMedia('(prefers-reduced-motion: reduce)').matches)card.animate([{opacity:0,transform:'translateY(-9px)'},{opacity:1,transform:'none'}],{duration:170});
  phoneSounds.notify();
  timer=setTimeout(display,pending.length?1250:3200);
 }
 function gain(ko,quiet=false){
  lastFrom=draw(names,pool,lastFrom)||'Team';
  const choice=pocket.cheers(phrases);
  if(deck!==choice){lines=[];deck=choice}
  lastLine=draw(lines,deck,lastLine);
  const m={from:lastFrom,line:lastLine,time:Date.now(),ko};
  history.push(m);
  if(history.length>20){
   const expired=history.shift();
   notices=notices.filter(n=>n.entry!==expired);
  }
  addNotice('cheer',m,!!el('koThread'));
  if(el('koThread'))paint();
  if(el('openCheers'))thread();
  if(mode==='off'||quiet)return;
  // On Home the card itself is the delivery. Never cover it with a second banner.
  if((!app&&!isLibrary())||el('koThread')){phoneSounds.notify();return}
  pending.push(m);
  if(!timer)display();
  else if(pending.length===1){clearTimeout(timer);timer=setTimeout(display,680)}
 }
 function paint(){
  const feed=el('koThread');
  const keep=feed.scrollTop>10,top=feed.scrollTop,height=feed.scrollHeight;
  feed.innerHTML=history.length?history.slice().reverse().map(m=>'<article><strong>'+esc(m.from)+'</strong><time>K.O. '+m.ko+' · '+clock(m.time)+'</time><p>'+esc(m.line)+'</p></article>').join(''):'<p>Try K.O. +1 to get a private cheer.</p>';
  if(keep)feed.scrollTop=top+feed.scrollHeight-height;
 }
 function open(){
  hide();
  readNotices('cheer');
  el('page').innerHTML='<div class="thread"><div class="threadName"><button id="returnTeam">'+symbol('back',16)+' Messages</button> Announcer</div><div class="simHint">Simulated teammates · Only you see these</div><div id="koThread" role="log" tabindex="0"></div></div>';
  el('returnTeam').onclick=()=>{thread();el('openCheers').focus({preventScroll:true})};
  paint();el('returnTeam').focus({preventScroll:true});
 }
 function init(){
  const card=document.createElement('button');
  card.id='koText';card.hidden=true;card.setAttribute('aria-live','polite');
  card.onclick=()=>{if(mode==='open'){if(app!=='messages')openApp('messages');open()}};
  el('glass').append(card);
 }
 return {init,start,gain,hide,open,latest:()=>history.at(-1),count:()=>history.length};
})();
