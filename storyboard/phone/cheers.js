// Supporters are local characters with their own portraits, never a team or contact roster.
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
 const fans=['Pip Finch','Nell Vale','Tarn Brass','Winnie Flint','Fenn Oak','Lua Bloom','Bolt Mox','Penny Zip',
  'Rok Iron','Rika Ash','Mort Gray','Vee Cinder','Horn Reed','Mika Dawn','Zim Echo','Nala Moon'];
 const chats=new Map();
 let deck,excluded,previous,lastLine,timer,pending=[],latest;
 let names=[],lines=[];
 const rewards=[];
 function draw(bag,source,last){
  if(!bag.length){
   bag.push(...source);
   for(let i=bag.length-1;i>0;i--){
    const j=Math.floor(Math.random()*(i+1));
    [bag[i],bag[j]]=[bag[j],bag[i]];
   }
   if(bag.length>1&&bag.at(-1)===last)[bag[0],bag[bag.length-1]]=[bag.at(-1),bag[0]];
  }
  return bag.pop();
 }
 function hide(){
  clearTimeout(timer);timer=null;pending=[];
  if(el('koText'))el('koText').hidden=true;
 }
 function start(){
  hide();
  names=[];lines=[];previous=lastLine=null;
 }
 function clear(){
  start();
  chats.clear();latest=lastReward=null;rewards.length=0;
  notices=notices.filter(n=>n.kind!=='cheer');
  romance.clearMilestones();
 }
 function display(){
  const card=el('koText');
  if(!pending.length||!card||mode==='off'){hide();return}
  const m=pending.shift();
  card.hidden=false;
  card.innerHTML=romance.portrait(m)+'<span><strong>'+esc(m.from)+'<small>K.O. '+m.ko+'</small></strong><span>'+esc(m.line)+'</span></span>';
  card.onclick=()=>{if(mode==='open')open(m)};
  card.classList.toggle('isOverlay',!!app||isLibrary());
  if(!reducedMotion())card.animate([{opacity:0,transform:'translateY(-9px)'},{opacity:1,transform:'none'}],{duration:170});
  phoneSounds.notify();
  timer=setTimeout(display,pending.length?1250:3200);
 }
 function gain(ko,quiet=false){
  if(!romance.prefs.cheers||!Number.isSafeInteger(ko)||ko<1||ko>9999)return;
  // A chosen portrait owns the entire milestone, including the conversation.
  // Keep the fan deck untouched for other K.O.s and automatic profiles.
  if(ko%5===0&&romance.milestone(ko,quiet))return;
  const partner=romance.sender().cell;
  if(excluded!==partner){names=[];excluded=partner}
  const cell=draw(names,romance.profiles.map(p=>p.cell).filter(id=>id!==partner),previous);
  previous=cell;
  const choice=pocket.cheers(phrases);
  if(deck!==choice){lines=[];deck=choice}
  lastLine=draw(lines,deck,lastLine);
  const m={...romance.profiles[cell],from:fans[cell],line:lastLine,time:Date.now(),ko};
  if(ko%5===0){
   m.photo=draw(rewards,[12,13,14,15,16],lastReward);
   lastReward=m.photo;
   m.line=ko+' K.O.s! '+romance.reward(m.photo);
  }
  const rows=chats.get(cell)||[];
  chats.delete(cell);
  chats.set(cell,rows);
  rows.push(m);
  latest=m;
  if(rows.length>20){
   const expired=rows.shift();
   notices=notices.filter(n=>n.entry!==expired);
  }
  const here=storyChat.viewing('cheer',cell);
  addNotice('cheer',m,here&&storyChat.atBottom(el('koThread')));
  if(here)storyChat.paint('cheer',rows);
  if(el('inbox'))thread();
  if(mode==='off'||quiet)return;
  if((!app&&!isLibrary())||here){phoneSounds.notify();return}
  romance.hidePeek();
  pending.push(m);
  if(!timer)display();
  else if(pending.length===1){clearTimeout(timer);timer=setTimeout(display,680)}
 }
 let lastReward;
 function open(entry,cell=entry?.cell??latest?.cell){
  const rows=chats.get(cell);
  if(!rows||mode!=='open')return;
  storyChat.open('cheer',rows.at(-1),rows,entry);
 }
 function init(){
  const card=document.createElement('button');
  card.id='koText';card.hidden=true;card.setAttribute('aria-live','polite');
  el('glass').append(card);
 }
 return {init,start,clear,gain,hide,open,latest:()=>latest,recent:()=>[...chats.values()].reverse().map(rows=>rows.at(-1))};
})();
