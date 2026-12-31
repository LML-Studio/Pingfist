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
 assert.equal(players.length,0,'No preloading or playback before Play');
 p.toggle();
 const first=await expectPlaying('Fanfare');
 assert.equal(first.volume,.3);
 p.setVolume(120);
 assert.equal(first.volume,1);
 p.setVolume(0);
 assert.equal(first.volume,0);
 first.duration=4.8;
 first.ondurationchange();
 p.seek(12);
 assert.equal(p.state().elapsed,4.8);
 p.seek(2);p.toggle();
 assert.equal(p.state().paused,true);
 assert.equal(first.paused,true);
 p.toggle();
 assert.equal(await expectPlaying('Fanfare'),first);
 assert.equal(p.state().elapsed,2);
 first.end();
 assert(first.unloaded&&!first.src);
 const second=await expectPlaying('Battle');
 second.end();
 assert(!p.state().playing&&!p.state().loading);
 p.previous();await expectPlaying('Chill');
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
 const count=players.length;
 p.setCombat(true);p.setCombat(false);
 p.setMix('Fanfare',true);
 assert.equal(players.length,count,'Stop suspends future automatic transitions');
 p.toggle();await expectPlaying('Chill');
 p.setMix('Chill',false);
 assert(!p.state().playing);
 p.setCombat(true);await expectPlaying('Battle');
 p.setCombat(false);await expectPlaying('Fanfare');
 latest().end();
 assert(!p.state().playing&&!p.state().loading);
 p.setAuto(false);
 p.setMix('Fanfare',true);
 p.setCombat(true);
 assert(!p.state().loading);
 p.setCombat(false);await expectPlaying('Fanfare');
 p.setAuto(false);
 assert(!p.state().playing&&!p.state().auto);
}

async function interruptions(){
 const {player:p,latest,expectPlaying}=setup();
 p.setAuto(true);
 const pending=latest().pending;
 p.toggle();
 assert(p.state().paused);
 p.setCombat(true);
 assert(p.state().paused);
 p.toggle();
 pending.reject(new Error('Stale request'));
 await expectPlaying('Chill');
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
 missing.player.play(0);
 assert.match(missing.player.state().error,/unavailable/i);
 assert.equal(missing.players.length,0);
}

transport().then(automatic).then(interruptions).then(()=>{
 console.log('PASS · SpotiFight transport, queue, automatic mixes, stale events, teardown and failures');
}).catch(error=>{console.error(error);process.exitCode=1});
