'use strict';
// Deterministic transport checks. Browser tests exercise the actual Ogg files.
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {resolve}=require('node:path');
const {runInNewContext}=require('node:vm');
const script=readFileSync(resolve(__dirname,'../storyboard/phone/music-player.js'),'utf8');

function setup(available=true){
 const events={},players=[];
 class Audio{
  constructor(){
   this.currentTime=0;this.duration=NaN;this.paused=true;
   players.push(this);
  }
  play(){
   this.paused=false;
   this.pending=Promise.withResolvers();
   return this.pending.promise;
  }
  pause(){this.paused=true;this.onpause()}
  removeAttribute(attr){delete this[attr]}
  load(){this.unloaded=true}
  end(){this.ended=true;this.pause();this.onended()}
 }
 const musicAssets=['Chill','Battle','Fanfare'].map(kind=>({kind,duration:10,src:available?kind+'.ogg':null}));
 const window={addEventListener:(name,fn)=>events[name]=fn};
 const player=runInNewContext(script+'\nmusicPlayer',{window,Audio,musicAssets});
 const latest=()=>players.at(-1);
 async function expectPlaying(kind){
  const audio=latest();
  assert.equal(audio.src,kind+'.ogg');
  assert.equal(player.state().loading,true);
  assert.equal(player.state().playing,false);
  audio.pending.resolve();
  await audio.pending.promise;
  assert.equal(player.state().playing,true);
  assert.equal(player.state().loading,false);
  assert.equal(players.filter(p=>!p.paused).length,1);
  return audio;
 }
 return {player,players,latest,expectPlaying,events};
}

async function transport(){
 const {player:p,players,latest,expectPlaying,events}=setup();
 let count=0;
 const unsubscribe=p.subscribe(()=>count++);
 assert.equal(count,1);
 assert.equal(p.state().auto,false);
 p.setVolume(30);
 p.setCombat(true);
 p.setCombat(false);
 p.enqueue(2);p.enqueue(1);
 p.toggle();p.play(2);p.playQueued(0);p.next();p.previous();
 assert.equal(players.length,0,'An off player never fetches or plays a track');
 p.setMix('OpenWorld',false);
 p.setAuto(true);
 assert.ok(p.state().waiting);
 p.playQueued(0);
 const first=await expectPlaying('Fanfare');
 assert(p.state().manual&&p.state().auto);
 assert.equal(first.volume,.3);
 p.setVolume(120);
 assert.equal(first.volume,1);
 p.setVolume(0);
 assert.equal(first.volume,0);
 first.duration=4.8;
 first.ondurationchange();
 p.seek(12);
 assert.equal(p.state().elapsed,4.8);
 // An external device pause can resume in place. The visible toggle always stops.
 p.seek(2);first.pause();
 assert.equal(p.state().paused,true);
 assert.equal(first.paused,true);
 p.toggle();
 assert.equal(await expectPlaying('Fanfare'),first);
 assert.equal(p.state().elapsed,2);
 first.end();
 assert(first.unloaded&&!first.src);
 const second=await expectPlaying('Battle');
 second.end();
 assert(!p.state().playing&&!p.state().loading&&p.state().waiting);
 p.play(1);await expectPlaying('Battle');
 p.previous();await expectPlaying('Chill');
 assert(second.unloaded);
 p.previous();await expectPlaying('Fanfare');
 p.next();await expectPlaying('Chill');
 assert(!p.enqueue(4));
 for(let i=0;i<100;i++)assert(p.enqueue(i%3));
 assert(!p.enqueue(1));
 p.remove(-1);
 assert.equal(p.state().queue.length,100);
 p.remove(1);
 p.playQueued(1);
 await expectPlaying('Fanfare');
 assert.equal(p.state().queue.length,98);
 p.next();await expectPlaying('Chill');
 p.clearQueue();
 assert.equal(p.state().queue.length,0);
 unsubscribe();
 const before=count;
 latest().ontimeupdate();
 assert.equal(count,before);
 events.pagehide();
 assert(latest().paused&&latest().unloaded&&p.state().suspended);
}

async function automatic(){
 const {player:p,players,latest,expectPlaying}=setup();
 p.setAuto(true);
 const first=await expectPlaying('Chill');
 p.setCombat(true);
 await expectPlaying('Battle');
 p.setCombat(true);
 assert.equal(players.length,2,'Duplicate combat signals must not restart a mix');
 p.setCombat(false);
 const victory=await expectPlaying('Fanfare');
 p.enqueue(1);
 victory.end();
 await expectPlaying('Chill');
 assert.equal(p.state().queue.length,1,'Automatic Fanfare always returns to Chill first');
 p.clearQueue();
 victory.end();first.onerror();
 assert.equal(players.length,4,'Expired callbacks cannot skip or stop a newer track');
 assert(p.state().playing);
 p.setMix('Fanfare',false);
 p.setCombat(true);await expectPlaying('Battle');
 p.setCombat(false);await expectPlaying('Chill');
 p.play(2);await expectPlaying('Fanfare');
 assert(p.state().manual);
 p.enqueue(1);
 latest().end();await expectPlaying('Battle');
 latest().end();await expectPlaying('Chill');
 assert(!p.state().manual);
 p.stop();
 assert(p.state().auto&&p.state().suspended);
 const count=players.length;
 p.setCombat(true);p.setCombat(false);
 p.previous();p.next();
 p.setMix('Fanfare',true);
 assert.equal(players.length,count,'Stop suspends future automatic transitions');
 p.toggle();await expectPlaying('Chill');
 p.setMix('Chill',false);
 assert(!p.state().playing);
 p.setCombat(true);await expectPlaying('Battle');
 p.setCombat(false);await expectPlaying('Fanfare');
 latest().end();
 assert(!p.state().playing&&!p.state().loading);
 assert(p.state().waiting);
 p.toggle();
 assert(p.state().suspended&&p.state().auto);
 p.setAuto(false);
 assert(!p.state().auto);
 p.setMix('Boss',false);
 p.setAuto(true);
 assert.equal(p.state().mixes.OpenWorld,false,'Power preserves individual choices');
 p.setCombat(true);
 assert(!p.state().loading);
 p.setCombat(false);await expectPlaying('Fanfare');
 p.setAuto(false);
 assert(!p.state().playing&&!p.state().auto);
}

async function resumeWithQueue(){
 const {player:p,expectPlaying}=setup();
 p.setAuto(true);await expectPlaying('Chill');
 p.enqueue(1);
 p.toggle();
 assert(p.state().suspended&&p.state().auto);
 p.toggle();
 const resumed=await expectPlaying('Chill');
 assert(!p.state().manual);
 assert.deepEqual([...p.state().queue],[1],'Play resumes the current mix without consuming the queue');
 resumed.end();
 await expectPlaying('Battle');
 assert(p.state().manual);
 assert.deepEqual([...p.state().queue],[],'The queued song starts when the mix finishes');
}

async function power(){
 const {player:p,players,expectPlaying}=setup();
 p.setAuto(true);
 const automatic=await expectPlaying('Chill');
 p.play(1);
 const manual=await expectPlaying('Battle');
 assert(automatic.unloaded&&p.state().manual&&p.state().auto);
 p.seek(6);
 p.toggle();
 assert(manual.unloaded&&p.state().suspended&&p.state().auto);
 assert.equal(p.state().elapsed,0,'Stop releases media and resets the position');
 p.setCombat(true);
 p.setDungeon(true);
 p.setMix('Dungeon',false);
 p.setAuto(true);
 assert.equal(players.length,2,'A stopped player waits for an explicit Play');
 p.toggle();
 const battle=await expectPlaying('Battle');
 p.setAuto(false);
 assert(battle.unloaded&&!p.state().auto);
 p.enqueue(1);
 p.setCombat(false);
 p.play(0);p.playQueued(0);p.toggle();
 assert.equal(players.length,3,'Off blocks manual, queued and automatic playback');
 assert.deepEqual([...p.state().queue],[1]);
 p.setAuto(true);
 assert(p.state().waiting&&!p.state().mixes.Dungeon);
 for(const key of Object.keys(p.state().mixes))p.setMix(key,false);
 assert(p.state().auto&&!p.state().waiting,'Mix preferences do not control power');
 p.toggle();
 assert(!p.state().loading&&!p.state().playing);
 assert.deepEqual([...p.state().queue],[1],'Play cannot bypass disabled mixes via the queue');
 p.next();await expectPlaying('Battle');
 assert(p.state().auto&&p.state().manual);
}

async function interruptions(){
 const {player:p,latest,expectPlaying}=setup();
 p.setAuto(true);
 const pending=latest().pending;
 p.toggle();
 assert(p.state().suspended&&p.state().auto&&!p.state().loading);
 p.setCombat(true);
 assert(p.state().suspended);
 p.toggle();
 pending.reject(new Error('Stale request'));
 await expectPlaying('Battle');
 assert.equal(p.state().error,'');
 p.next();
 const stale=latest();
 p.stop();
 stale.pending.resolve();
 await stale.pending.promise;
 assert(!p.state().playing);
 p.enqueue(0);p.enqueue(1);p.enqueue(0);
 p.playQueued(2);
 latest().pending.reject({name:'NotAllowedError'});
 await Promise.resolve();
 assert.match(p.state().error,/blocked/i);
 assert(p.state().suspended&&latest().unloaded);
 assert.deepEqual([...p.state().queue],[0,1,0]);
 p.playQueued(2);
 p.remove(0);
 await expectPlaying('Chill');
 assert.deepEqual([...p.state().queue],[1],'Only consume the confirmed queue item');
 assert.equal(p.state().error,'');
 latest().onerror();
 assert.match(p.state().error,/unavailable/i);
 assert(p.state().suspended&&latest().unloaded);
 const missing=setup(false);
 missing.player.setAuto(true);
 assert.match(missing.player.state().error,/unavailable/i);
 assert.equal(missing.players.length,0);
}

async function simulatedLogin(){
 const {player:p,players,latest,expectPlaying}=setup();
 p.login();
 assert.equal(players.length,0,'Opening a session must respect opt-in');
 p.setDungeon(true);
 p.setAuto(true);
 p.enqueue(2);
 p.playQueued(0);
 const pending=latest();
 p.login();
 assert(pending.unloaded&&pending.paused);
 pending.pending.resolve();
 await expectPlaying('Chill');
 assert.equal(p.state().kind,'Dungeon');
 assert.deepEqual([...p.state().queue],[2],'A superseded request cannot consume a queued track');
 p.stop();
 p.setCombat(true);
 p.login();
 await expectPlaying('Battle');
 assert(!p.state().manual);
 p.login();
 const stale=latest();
 p.setAuto(false);
 stale.pending.reject({name:'NotAllowedError'});
 await Promise.resolve();
 assert(!p.state().playing&&!p.state().loading&&!p.state().error);
 assert(players.every(a=>a.paused&&a.unloaded));
}

transport().then(automatic).then(resumeWithQueue).then(power).then(interruptions).then(simulatedLogin).then(()=>{
 console.log('PASS · SpotiFight transport, queue, automatic mixes, simulated login, stale events, teardown and failures');
}).catch(error=>{console.error(error);process.exitCode=1});
