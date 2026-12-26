// Original transparent cel art for Pingfist. The eight portraits stay untouched.
// Run with Node, playwright-core and Edge. Render into BGRA, bottom row first.
const { chromium } = require('playwright-core');
const fs = require('node:fs');
const path = require('node:path');

async function build() {
  const browser = await chromium.launch({channel: 'msedge', headless: true});
  try {
    const page = await browser.newPage();
    const atlases = await page.evaluate(() => {
      const sheet = (w,h) => Object.assign(document.createElement('canvas'),{width:w,height:h});
      const faces=sheet(512,1024), heat=sheet(512,512);
      let g;
      const ink='#180c25', white='#fff5cf', amber='#ffcb26', rose='#ff2863';
      function draw(fill, d, stroke, width=1) {
        const p=new Path2D(d);
        g.fillStyle=fill;
        g.fill(p);
        if(stroke) {g.strokeStyle=stroke; g.lineWidth=width; g.stroke(p);}
      }
      // Upper lip, slope of the jaw, cheek shadow, light, brow and tusks.
      const actors=[
        [94,72,11,17,-5,'#f59c62','#b35635','#ffd698',85,54,0],
        [97,71,12,18,-5,'#baba3a','#7f7d17','#ebdf70',85,53,1],
        [90,66,15,20,-3,'#cb7f51','#6d3726','#fdc991',87,46,0],
        [95,68,17,21,-5,'#aa6643','#713c30','#ecb585',88,46,0],
        [96,66,12,20,-4,'#d59ce6','#854e95','#f2cafa',81,47,0],
        [94,72,11,17,-4,'#50bfbd','#2c7e87','#9fe5d2',81,52,0],
        [90,63,15,18,-2,'#ed986b','#a34f39','#ffd9ae',80,42,0],
        [98,69,12,17,-4,'#889e34','#59631b','#c8d85b',88,51,2]
      ];
      for(const [row,[x,y,w,h,skew,skin,shadow,light,ex,ey,tusks]] of actors.entries()){
        for(const [col,open] of [.18,.46,.77,1].entries()){
          g=faces.getContext('2d'); g.save();g.translate(col*128,row*128);
          if(col===3){
            // Creased brow, catchlight and two short comic emphasis cuts.
            draw(ink,`M${ex-4} ${ey-4} q9 -2 21 8 l-5 -1 -9 -4z`);
            draw('#fff6a0',`M${ex+3} ${ey} l7 1 -3 2z`);
            draw(amber,'M108 29l9 -15 4 4z M114 32l12 -7 -1 5z',ink,1.2);
          }
          g.transform(w/14,0,skew/20,h/20,x,y);
          draw(skin,'M-2 6Q-1 -2 6 -1L13 0Q17 1 15 8L14 19Q9 23 -1 20Q-3 16 -2 6');
          draw(shadow,'M-1 17Q3 20 13 19L10 21 4 21 0 20Z');
          if(row===2||row===3||row===6){
            draw(shadow,'M-2 4L1 6 0 14 5 20 -2 18Z M14 4L16 19 11 19Z');
          }
          draw(light,'M1 17L11 18 5 19Z');
          g.save();g.translate(0,(1-open)*4);g.scale(1,open);
          const shape='M-1 8Q1 -2 9 0Q16 1 14 6L13 18Q10 21 0 18Q-2 16 -1 8Z';
          draw('#2d0a1b',shape,ink,1.65);
          g.clip(new Path2D(shape));
          draw('#a52043','M-3 13Q5 6 12 16L13 23H-3Z');
          draw('#fc6970','M-3 15Q6 10 12 18L13 23H-3Z');
          draw(white,'M-1 -3L16 -2 15 7 12 5 11 7 10 5Q4 3 0 6Z');
          draw('#fffdf6','M-2 13Q0 16 6 16L7 17 8 16 15 18 16 22H-2Z');
          if(col<2) draw(white,'M-1 8Q4 3 15 6L15 12 7 9 6 12 5 9 -2 14Z');
          g.restore();
          const bottom=20*open+(1-open)*4;
          draw(shadow,`M-2 ${bottom} q5 1 15 0 q-10 4 -15 0`);
          draw(ink,'M-4 7Q-3 2 1 1L-2 5Z');
          if(tusks){
            g.save();g.translate(0,(open-1)*14);
            draw('#ffedc7','M-4 18L-2 9Q-1 16 1 18L-1 20Z',ink,.9);
            draw('#ffebbb','M11 19Q14 17 16 13L15 20 13 21Z',ink,.9);
            g.restore();
          }
          g.restore();
        }
      }
      // A raised enamel counter. High heat uses eight distinct flame cels.
      for(let i=0;i<16;i++){
        g=heat.getContext('2d');g.save();g.translate(i%4*128,Math.floor(i/4)*128);
        if(i===4){
          draw('#ffbc0d','M11 23L116 17 104 86 60 86 28 111 34 88 10 87Z',ink,6);
          draw(ink,'M25 50H41V66H25Z M54 50H70V66H54Z M83 50H99V66H83Z');
        }else if(i===5){
          draw('#6cebff','M14 55L47 81 110 18 123 38 49 110 4 74Z',ink,6);
        }else if(i===6){
          draw(rose,'M61 10L119 109 6 109Z',ink,6);
          draw(white,'M54 39H70L67 75H57Z M55 83H69V97H55Z');
        }else if(i===7||i===3){
          // Two banks of fire, behind the badge and clear of its number.
          if(i===7){g.translate(128,0);g.scale(-1,1);}
          draw('#e32963','M8 117Q-1 97 8 69L18 79Q27 58 7 24Q31 31 43 57Q46 16 80 4Q63 38 76 64L84 45 95 61Q111 41 103 25Q130 60 117 87L124 82 117 118Z',ink,5);
          draw('#ff6c12','M14 110Q11 91 29 80L22 53Q41 66 45 80L67 25Q60 65 79 82L85 66 96 77 112 54Q119 75 104 103Z');
          draw('#fff45c','M20 107Q37 70 51 89L58 51Q65 74 75 90L91 80 93 91 107 76 103 114Z');
          draw(amber,'M36 15L43 6 45 22Z M88 28L94 18 96 35Z M118 25L125 20 126 31Z',ink,2);
        }else{
          const f=i>=8, color=f?amber:['#b8a0df','#5bf6ff','#ffcf25','#ff7f33'][i];
          if(f){
            const t=i*Math.PI/4;
            for(let k=0;k<5;k++){
              const a=t+k*2.9;
              g.save();g.translate(20+22*k,68);
              g.scale(1,.69+Math.sin(a)*.14+(k===2?.21:0));
              const tip=Math.round(Math.sin(a+1)*12);
              draw('#ff3058',`M-14 34 Q-23 10 -12 -14 L-12 -32 -5 -24 Q2 -39 ${tip} -62 Q19 -40 12 -18 L19 -23 Q11 2 17 32Z`,ink,4);
              draw('#ff8b0d',`M-12 29 Q-17 7 -7 -16 L-4 -9 Q5 -20 ${tip/2} -42 Q15 -20 8 28Z`);
              draw('#ffeb48','M-7 20 L0 -20 Q3 -7 12 0L12 20Z');
              g.restore();
            }
          }
          draw(ink,'M10 37L118 30 112 103 85 120 21 114 6 93Z',ink,6);
          draw(color,'M11 36L117 31 110 101 86 117 22 112 8 92Z');
          draw(f?'#911237':i===2?'#701b51':'#34144f','M18 43L110 37 102 98 84 109 28 105 15 89Z');
          draw(ink,'M18 61L105 47 101 81 59 95 21 85Z');
          draw(white,'M12 35L61 33 37 39 18 42 11 60Z');
          draw(rose,'M20 91L106 86 99 103 84 114 28 109Z');
          if(i===2||f){
            draw(amber,'M3 92L14 78 11 64 29 85 14 82 22 94Z M101 97L111 74 124 65 119 82Z',ink,2);
          }
        }
        g.restore();
      }
      const raw={};
      for(const [name,c] of Object.entries({Speech:faces,Heat:heat})){
        const rgba=c.getContext('2d').getImageData(0,0,c.width,c.height).data;
        let binary='';
        for(let i=0;i<rgba.length;i+=16384) binary+=String.fromCharCode(...rgba.subarray(i,i+16384));
        raw[name]={width:c.width,height:c.height,data:btoa(binary)};
      }
      return raw;
    });
    for(const [name,{width,height,data}] of Object.entries(atlases)){
      const pixels=Buffer.from(data,'base64'), bytes=Buffer.alloc(18+pixels.length);
      bytes[2]=2;bytes[16]=32;bytes[17]=8;
      bytes.writeUInt16LE(width,12);bytes.writeUInt16LE(height,14);
      for(let i=0;i<width*height;i++){
        const a=i*4,b=18+4*((height-1-Math.floor(i/width))*width+i%width);
        bytes[b]=pixels[a+2]; bytes[b+1]=pixels[a+1]; bytes[b+2]=pixels[a]; bytes[b+3]=pixels[a+3];
      }
      fs.writeFileSync(path.resolve(__dirname,'../Pingfist/Media',name+'.tga'),bytes);
    }
  }finally{await browser.close();}
}
build().catch(err=>{console.error(err);process.exitCode=1;});
