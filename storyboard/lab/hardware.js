/* Physical controls for five pocket instruments. All readings are simulated. */
(() => {
  'use strict';
  const ink = '#160d26', ice = '#68f5ff', pink = '#ff4f9f', sun = '#ffdf34';
  const apps = [['stats','PvP stats'], ['rep','Rep'], ['chat','Chat'], ['settings','Settings']];
  const draw = (n, fn) => Array.from({length:n}, (_, i) => fn(i)).join('');
  const pos = (x,y,w,h) => `left:${x}px;top:${y}px;width:${w}px;height:${h}px`;
  const panel = (cls,x,y,w,h,content='') =>
    `<div class="hw-${cls}" style="${pos(x,y,w,h)}">${content}</div>`;
  const art = (w,h,content) =>
    `<svg aria-hidden="true" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" fill="none" stroke-linejoin="round" stroke-linecap="round">${content}</svg>`;
  const path = (d,fill,stroke='none',sw=1) =>
    `<path d="${d}" fill="${fill}" stroke="${stroke}" stroke-width="${sw}"/>`;
  const line = (d,color,sw) => path(d,'none',color,sw);
  const dot = (x,y,r,c) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/>`;
  const mirror = (content,w) => content + `<g transform="translate(${w} 0) scale(-1 1)">${content}</g>`;
  const appsAt = ({btn,ico}, slots, iconSize) => apps.map(([key,name],i) =>
    btn(key,ico(key,iconSize)+`<span>${name}</span>`,'Open '+(key==='rep'?'reputation':name),
        'hw-app hw-'+key,pos(...slots[i]))).join('');
  const counts = ({allies,foes}) =>
    `<span><b>${allies}</b> ALLIES</span><span><b>${foes}</b> FOES</span>`;
  const screws = (x,y,w,h) => [[x,y],[x+w,y],[x,y+h],[x+w,y+h]]
    .map(([a,b]) => panel('screw',a,b,10,10)).join('');

  // Each trace scales to the same reference amplitude. The alarm tracks the
  // difference in player counts, independent of the shape of the waveform.
  function scope({allies,foes}) {
    const scale = 31/Math.max(6,allies,foes);
    const channel = (n,phase,color) => {
      const d = draw(173,i => {
        const t = i/6 + phase;
        const y = 39 + n*scale*(.76*Math.sin(t)+.24*Math.sin(2*t+.8));
        return (i?'L':'M')+(2*i+1)+' '+y.toFixed(1);
      });
      return line(d,color,3);
    };
    return art(346,78,
      draw(17,i => line(`M${i*20+13} 0v78`,'#214051',1))+
      draw(5,i => line(`M0 ${i*17+5}h346`,'#214051',1))+
      line('M0 39H346 M173 0V78','#40727d',1.5)+
      channel(allies,0,ice)+channel(foes,2.4,pink));
  }
  phoneStudy(91, ['Overtone','Pocket synth',
    'Two traces show the nearby groups. A rotary switch sets how far foes must pull ahead before the warning lamp lights up.',
    'Turn the silver dial to +1, +3 or +5. Tap the display to sample another fight. The four piano keys open your apps.',
    'Would a threshold help you spot a dangerous fight, or do you read the counts first?'],
    {shell:'#693687',accent:'#6fffe3',wall:'linear-gradient(#d3cebf,#fff7dc)',radius:34}, p => {
      const {btn,mem,face,ko,allies,foes,meter} = p;
      const step = mem.step || 0, limit = 1 + 2*step, warn = foes-allies>=limit;
      const rotate = () => {mem.step=(step+1)%3};
      return `<div class="hw-rig">`+
        screws(5,5,380,295)+
        btn('pressure',
          panel('counts',10,1,346,43,counts(p))+
          panel('lamp'+(warn?' hot':''),137,10,92,26,warn?'ALERT':'STABLE')+
          panel('trace',10,47,346,78,scope(p))+
          panel('meter',10,136,346,13,meter(346,13)),
          'Sample another nearby fight','hw-scope',pos(12,12,376,169))+
        panel('portrait',24,199,96,96,face(92))+
        panel('score',140,201,108,56,`<span>K.O.</span><b>${ko}</b>`)+
        panel('alarm',130,266,126,31,`ALERT AT <b>+${limit}</b>`)+
        btn(rotate,`<span class="hw-dial" style="rotate:${(step-1)*85}deg"></span>`,
          'Turn the dial. Warn at a foe lead of '+limit,'hw-rotary',pos(259,186,126,123))+
        panel('rail',0,316,400,216)+
        appsAt(p,apps.map((a,i)=>[10+96*i,330,92,185]),38)+
        draw(3,i=>panel('sharp',84+96*i,329,44,74))+
      '</div>';
    });

  // A single pivot and matching tick angles keep the needle and scale aligned.
  function dial({allies,foes}) {
    const angle = 66*(foes-allies)/Math.max(1,allies+foes);
    const spin = (deg,content) => `<g transform="rotate(${deg} 174 158)">${content}</g>`;
    const marks = draw(41,i => spin(-66+i*3.3,
      line('M174 8v'+(i%5?9:19),i===20?'#f6ffce':'#183432',i%5?2:4)));
    return art(348,172,
      line('M37 97A150 150 0 0 1 311 97','#162f2c',11)+
      line('M37 97A150 150 0 0 1 165 8',ice,6)+
      line('M183 8A150 150 0 0 1 311 97',pink,6)+
      marks+line('M64 108A121 121 0 0 1 284 108','#1f3d36',2)+
      spin(angle,path('M164 157L174 17 184 157Z','#ff5727','#291621',3))+
      spin(angle,line('M174 45V110','#ffe895',2)));
  }
  phoneStudy(92, ['Ridge Relay','Field radio',
    'The receiver remembers the last allied call, even after you reply. Recall shows the original sender and time without posting another message.',
    'Press Recall. Try an ally call, then send a Heal request and return home. Check whose message the radio still shows.',
    'Would you keep the last call on display or switch back to the full pressure dial?'],
    {shell:'#384558',accent:'#ffcf38',wall:'linear-gradient(140deg,#303d44,#141c26)',radius:19}, p => {
      const {btn,ico,face,ko,lastAlly,mem,unread,meter} = p;
      const recall = !!mem.recall;
      const message = lastAlly
        ? `<b>${lastAlly.who} · ${lastAlly.at}</b><span>${lastAlly.text}</span>`
        : '<b>STANDBY</b><span>No allied calls yet.</span>';
      const readout = recall
        ? panel('meter',8,106,332,11,meter(332,11))
        : dial(p);
      return `<div class="hw-rig">`+
        panel('speaker',18,7,228,22)+
        panel('stripes',264,7,118,22)+
        panel('case',10,37,380,192)+screws(15,42,360,172)+
        btn('pressure',readout+panel('counts',4,115,340,54,counts(p)),
          'Change nearby pressure','hw-gauge',pos(26,47,348,172))+
        (recall?panel('message',128,51,238,97,message):'')+
        panel('portrait',recall?38:158,recall?58:126,84,84,face(80))+
        panel('score',16,246,134,65,`K.O.<b>${ko}</b>`)+
        btn(()=>{mem.recall=!recall},ico(recall?'target':'speaker',42)+
          `<span>${recall?'LIVE DIAL':'RECALL'}</span><i></i>`,
          recall?'Restore the live dial':'Recall the latest allied message','hw-receive',pos(20,329,126,132))+
        panel('sender',12,476,142,44,`<b>${unread?'INBOX '+unread:'RADIO'}</b><span>${lastAlly?.who || 'Standby'}</span>`)+
        appsAt(p,apps.map((a,i)=>[166,244+i*71,217,60]),31)+
      '</div>';
    });

  // Five numbered landings in home coordinates. The path and the lamp share
  // one endpoint, including when the fifth lamp rolls over to the first.
  const stops = [[87,310],[173,211],[200,155],[227,211],[313,310]];
  function playfield(step) {
    const flare = (x,y) => path(`M${x} ${y-10}l3 7 6 3-6 3-3 7-3-7-6-3 6-3Z`,'#fff6ba');
    const side = line('M141 13H97Q14 13 14 99V257Q14 309 75 331L156 359',ink,23)+
      line('M141 13H97Q14 13 14 99V257Q14 309 75 331L156 359','#c776ff',14)+
      line('M141 11H97Q12 11 12 99V257Q12 309 73 331L154 359','#f8ebff',3)+
      path('M46 121L115 172 46 223Z',pink,ink,6)+
      path('M54 144L92 172 54 200Z',sun,ink,4)+
      path('M131 0L183 95 155 87 183 158 90 48 128 55 100 0Z','#ad3ddb')+
      draw(9,i=>dot(13,89+i*20,3.5,i%2?pink:'#fff8cf'))+
      flare(52,37)+flare(145,310)+flare(40,287);
    return art(400,380,mirror(side,400)+
      draw(4,i=>{
        const [x,y]=stops[i], [u,v]=stops[i+1];
        const d=`M${x} ${y-139} L${u} ${v-139}`;
        return line(d,ink,10)+line(d,i<step?sun:'#8c5cb8',5);
      })+
      draw(3,i=>line(`M180 ${254+i*19}l20 11 20-11`,i===0?ice:i===1?pink:sun,8)));
  }
  function flight(step,mem) {
    const [x,y]=stops[step];
    const left=mem.flipper==='left';
    const route=left ? 'M149 468 Q284 382 370 310 Q383 197 314 155' :
      'M251 468 Q116 382 30 310 Q17 197 86 155';
    const d=route+` Q200 127 ${x} ${y}`;
    const age=performance.now()-mem.flipAt;
    const flying=age>=0 && age<620;
    const style=flying ? `left:0;top:0;offset-path:path('${d}');animation-delay:-${Math.round(age)}ms`
      : pos(x-19,y-19,38,38);
    return `<div class="hw-ball${flying?' hw-flight':''}" style="${style}">${step+1}</div>`;
  }
  phoneStudy(93, ['Tilt Club','Pinball phone',
    'The ball lands on a numbered light for each K.O. Each run of five lights the entire trail. The scoreboard keeps your total.',
    'Bank an attack with blue and a defense with pink. Each flipper keeps its own tally for your shots. Both add to the K.O. trail.',
    'Is a five-light trail useful between fights, or would you rely on the total alone?'],
    {shell:'#ba1876',accent:'#ffda36',wall:'linear-gradient(135deg,#41167b,#1b103c)',radius:49}, p => {
      const {btn,ko,face,meter,mem} = p;
      const step=(ko-1)%5;
      return `<div class="hw-rig">`+
        panel('score',15,8,370,61,
          `<span>K.O.</span><b>${ko}</b><span>TRAIL &nbsp; ${step+1} / 5</span>`)+
        panel('counts',24,74,352,34,counts(p))+
        panel('meter',23,112,354,13,meter(354,13))+
        panel('table',0,139,400,380,playfield(step))+
        panel('portrait',148,259,104,104,face(96))+
        appsAt(p,[[30,155,113,113],[257,155,113,113],[30,348,113,113],[257,348,113,113]],35)+
        draw(5,i=>panel('stop'+(i<=step?' lit':''),stops[i][0]-21,stops[i][1]-21,42,42,i+1))+
        flight(step,mem)+
        btn('ko',`Attack +${mem.attack||0} ↗`,'Add one attacking knockout and bank right','hw-flip hw-left flipLeft',pos(18,466,164,47))+
        btn('ko',`↖ Defend +${mem.defense||0}`,'Add one defensive knockout and bank left','hw-flip hw-right flipRight',pos(218,466,164,47))+
      '</div>';
    });

  function ridge() {
    // A stepped sunset and a crenellated tower on an eight-pixel grid.
    return art(348,195,
      dot(183,99,79,'#ffcc68')+
      draw(7,i=>line(`M100 ${61+i*15}h166`,'#ff806b',2+i))+
      path('M0 86h33V70h26V54h16v17h19v16h20v17h22v14h14v14h24v-16h24v-11h20V85h15V71h27V56h33v30h24v13h31v96H0Z','#ac528c')+
      path('M0 94h55v10h23v18h31v12h98v-11h29v-12h36V97h55V76h21v119H0Z','#663788')+
      '<g transform="translate(-35 0)">'+
      path('M142 155v-39h15V88h-6V71h7v6h7v-6h7v6h7v-6h7v17h-6v27h13v40Z','#442860')+
      path('M167 97h5v11h-5Z','#ffe567')+
      line('M169 72V39','#442860',3)+path('M169 39h20l-8 7 8 7h-20Z',pink)+'</g>'+
      path('M0 138h125v-8h21v-8h45v8h14v8h143v57H0Z','#241743')+
      draw(9,i=>dot(8+i*41,10+i*17%52,1.8,'#fff9bf')));
  }
  phoneStudy(94, ['Twin Deck','Clamshell',
    'Compare two battlegrounds while keeping your current match in view. Each window shows the win rate and the wins behind it.',
    'A changes the pink window. B changes the violet one. Match Warsong with Arathi and compare their win rates.',
    'Do the win totals change how you read the percentages on a small sample?'],
    {shell:'#2678b5',accent:'#6cfff4',wall:'linear-gradient(115deg,#9df9ef,#39b9dd)',radius:41}, p => {
      const {btn,face,mem,ko,meter,short} = p;
      const records=[['WSG',12,16],['AB',9,14],['DS',8,10],['AV',7,10]];
      const current=records.findIndex(([code])=>code===short);
      const pair=mem.pair || [current,(current+1)%records.length];
      const change=slot=>()=>{
        const next=pair.slice();
        do {next[slot]=(next[slot]+1)%records.length} while(next[slot]===next[1-slot]);
        mem.pair=next;
      };
      const compare=draw(2,i=>{
        const [code,wins,played]=records[pair[i]];
        return panel('stat '+(i?'hw-violet':'hw-rose'),153+96*i,10,91,116,
          `<span>${i?'B':'A'} · ${code}</span><b>${Math.round(100*wins/played)}%</b><i>${wins}/${played} wins</i>`);
      });
      return `<div class="hw-rig">`+
        panel('screen',13,10,374,221,ridge()+
          panel('portrait',13,4,107,107,face(107))+
          panel('score',12,105,109,29,`${ko} K.O.`)+
          compare+
          panel('counts',9,140,330,32,counts(p))+
          panel('meter',9,175,330,12,meter(330,12)))+
        panel('hinge',0,242,400,26)+
        panel('cross',11,284,224,224)+
        panel('hub',91,364,64,64)+
        appsAt(p,[[83,285,80,72],[83,435,80,72],[12,356,71,80],[163,356,71,80]],29)+
        panel('deck',238,313,152,104)+
        btn(change(0),'A','Change battleground A','hw-key hw-a',pos(319,301,65,65))+
        btn(change(1),'B','Change battleground B','hw-key hw-b',pos(244,364,65,65))+
        panel('legend',241,438,149,38,'A / B &nbsp; COMPARE')+
        panel('grille',278,483,94,31)+
      '</div>';
    });

  function postcard(shot) {
    const sky = !shot || shot.allies>shot.foes ? '#78e6e1' :
      shot.allies===shot.foes ? '#bf9dde' : '#ff8f96';
    return art(296,104,
      path('M0 0H296V104H0Z',sky)+dot(64,42,33,'#ffe588')+
      path('M0 76L41 31 79 63 118 4 199 78 260 26 296 66V104H0Z','#af82d5')+
      path('M90 46L118 4 161 44 127 32 118 42 111 28Z M27 46L41 31 58 45 42 40Z','#fff8de')+
      path('M0 54Q36 65 62 70Q89 74 142 47L221 79 296 52V104H0Z','#4b5094')+
      path('M0 94Q41 67 100 79T188 71Q235 36 296 25V104H0Z','#243764')+
      draw(16,i=>{
        const x = i*7, y = 83-6*Math.sin(i*.3);
        return path(`M${x-7} ${y+3}l7 -${17+i*5%9} 7 ${17+i*5%9}Z`,'#243764');
      })+
      line('M45 81V20',ink,3)+path('M46 21Q57 15 72 22L72 39Q58 32 46 38Z',pink,ink,2)+
      path('M57 21L63 21 58 26 63 26 54 33 57 28 53 28Z',sun));
  }
  phoneStudy(95, ['Flashback','Instant camera',
    'The shutter saves a print of the current balance and K.O. count. A pink sky means foes had the lead, blue means allies and violet means a tie.',
    'Press the shutter, then tap the live gauge. Check the time and totals on the print. Take another shot to replace it.',
    'Would a single saved moment help you decide whether a fight needs more support?'],
    {shell:'#bb474c',accent:'#ffab67',wall:'linear-gradient(120deg,#fff6df,#e9d5b6)',radius:43}, p => {
      const {btn,mem,ico,face,ko,allies,foes,short,meter} = p;
      const shot = mem.shot;
      const snap = () => {
        const at=new Date().toTimeString().slice(0,8);
        mem.shot={ko,allies,foes,short,at,n:(shot?.n || 0)+1};
      };
      const caption = shot
        ? `<b>${shot.short} #${shot.n}</b><span>${shot.allies} ALLIES</span><span>${shot.foes} FOES</span><span>${shot.ko} K.O.</span>`
        : '<b>FIELD PRINT</b><span>Tap the red shutter</span>';
      return `<div class="hw-rig">`+
        panel('stripe',0,83,400,52)+
        panel('lens',18,8,174,174,panel('portrait',24,24,112,112,face(112)))+
        panel('finder',213,15,68,43)+panel('flash',292,15,89,43)+
        panel('score',205,77,78,89,`<b>${ko}</b>K.O.`)+
        btn(snap,ico('bolt',40),'Take a snapshot of nearby pressure and knockouts','hw-shutter',pos(298,75,80,80))+
        btn('pressure',panel('counts',13,2,344,36,counts(p))+
          panel('meter',13,42,344,11,meter(344,11))+'<b>LIVE</b>',
          'Change nearby pressure and compare it with the print','hw-live',pos(15,189,370,63))+
        panel('slot',21,262,358,13)+
        panel('print',44,268,312,129,
          postcard(shot)+(shot?panel('stamp',221,60,78,28,shot.at):'')+
          panel('caption',0,95,312,34,caption))+
        panel('film',0,410,400,122)+
        appsAt(p,apps.map((a,i)=>[7+i*97,426,94,89]),31)+
      '</div>';
    });
})();
