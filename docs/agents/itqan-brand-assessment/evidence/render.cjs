const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const {Resvg} = require('/private/tmp/itqan-audit-tools/node_modules/@resvg/resvg-js');
const {PNG} = require('/private/tmp/itqan-audit-tools/node_modules/pngjs');
const base='/Users/jabransiddiqui/Offices/Neovatus/NeoERP/NeoERP-App/docs/design/design-system/brand';
const out=__dirname;
const read=f=>fs.readFileSync(path.join(base,f),'utf8');
const svg=read('itqan-logo.svg'), inv=read('itqan-logo-white.svg');
const body=s=>s.slice(s.indexOf('>')+1,s.lastIndexOf('</svg>'));
const esc=s=>s.replaceAll('&','&amp;').replaceAll('<','&lt;');
const label=(x,y,t,color='#404040',size=13)=>`<text x="${x}" y="${y}" fill="${color}" font-family="Arial" font-size="${size}">${esc(t)}</text>`;
function render(s,f,w){const r=new Resvg(s,{fitTo:{mode:'width',value:w},font:{loadSystemFonts:true}});fs.writeFileSync(path.join(out,f),r.render().asPng());}
function wrap(b,w,h,bg='#FFFFFF'){return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><rect width="${w}" height="${h}" fill="${bg}"/>${b}</svg>`;}
function nested(s,x,y,w){return `<svg x="${x}" y="${y}" width="${w}" height="${w*109.956/144.047}" viewBox="40 37.522 144.047 109.956">${body(s)}</svg>`;}
let board='';
for(const [i,s] of [svg,inv].entries()){
 const x=i*520,bg=i?'#0A0A0A':'#FFFFFF',fg=i?'#FAFAFA':'#0A0A0A';
 board+=`<rect x="${x}" width="520" height="1200" fill="${bg}"/>`+label(x+24,30,i?'DARK — original white SVG':'LIGHT — original black SVG',fg,16);
 let y=62;
 for(const w of [96,128,192,256,384]){board+=label(x+24,y,`${w}px wide · letters ${(w*20/144.047).toFixed(1)}px x-height`,fg)+nested(s,x+24,y+14,w);y+=w*109.956/144.047+57;}
}
render(wrap(board,1040,1200),'logo-size-sheet.png',1040);
for(const w of [96,128,192,256,384]) for(const [name,s,bg] of [['light',svg,'#FFFFFF'],['dark',inv,'#0A0A0A']]){
 const h=Math.ceil(w*109.956/144.047);render(wrap(nested(s,0,0,w),w,h,bg),`logo-${name}-${w}.png`,w);
}
// Existing shipped PNGs: do not regenerate or resize the native-size row.
let iconBoard=label(24,30,'SHIPPED ICONS — native pixels (top), nearest-pixel enlargement (bottom)','#0A0A0A',16);
for(const [i,w] of [16,32,48,64,128].entries()){
 const x=24+i*190,buf=fs.readFileSync(path.join(base,`icons/desktop/itqan-${w}.png`));
 iconBoard+=label(x,65,`${w} × ${w}`)+`<image x="${x}" y="85" width="${w}" height="${w}" href="data:image/png;base64,${buf.toString('base64')}"/>`;
 const p=PNG.sync.read(buf),factor=Math.max(1,Math.floor(144/w)),q=new PNG({width:w*factor,height:w*factor});
 for(let y=0;y<q.height;y++)for(let xx=0;xx<q.width;xx++){let a=(Math.floor(y/factor)*w+Math.floor(xx/factor))*4,b=(y*q.width+xx)*4;p.data.copy(q.data,b,a,a+4);}
 const data=PNG.sync.write(q);iconBoard+=`<image x="${x}" y="260" width="${q.width}" height="${q.height}" href="data:image/png;base64,${data.toString('base64')}"/>`+label(x,430,`${factor}× pixel enlargement`);
}
render(wrap(iconBoard,1000,470,'#F5F5F4'),'shipped-icon-sheet.png',1000);
function val(p,t){if(!p.a)return p.k;const k=p.k.filter(k=>k.t<=t).at(-1).s;return k.length===1?k[0]:k;}
function shapePath(v){if(!v.v.length)return '';let d=`M${v.v[0].join(' ')}`;for(let j=1;j<v.v.length+(v.c?1:0);j++){const a=v.v[j-1],b=v.v[j%v.v.length],o=v.o[j-1],ii=v.i[j%v.v.length];d+=`C${a[0]+o[0]} ${a[1]+o[1]} ${b[0]+ii[0]} ${b[1]+ii[1]} ${b.join(' ')}`;}return d+(v.c?'Z':'');}
function frame(doc,t){
 let b='';
 for(const g of [...doc.layers[0].shapes].reverse()){
  const tr=g.it.find(s=>s.ty==='tr');if(JSON.stringify(val(tr.p,t))!=='[0,0]'||val(tr.r,t)!==0||JSON.stringify(val(tr.s,t))!=='[100,100]')throw Error('Unsupported transform');
  const st=g.it.find(s=>['st','fl'].includes(s.ty)),opacity=val(st.o,t)/100;if(opacity<=0)continue;
  const color=val(st.c,t).slice(0,3).map(x=>Math.round(x*255));
  let attr=st.ty==='fl'?`fill="rgb(${color})"`:`fill="none" stroke="rgb(${color})" stroke-width="${val(st.w,t)}" stroke-linecap="${st.lc===2?'round':'butt'}"`;
  if(st.d)attr+=` stroke-dasharray="${st.d.filter(x=>x.n!=='o').map(x=>val(x.v,t)).join(' ')}"`;
  let geometry='',paths='';
  for(const s of g.it){
   if(s.ty==='sh')paths+=shapePath(val(s.ks,t));
   else if(s.ty==='el'){const p=val(s.p,t),z=val(s.s,t);if(z[0]>0&&z[1]>0)geometry+=`<ellipse cx="${p[0]}" cy="${p[1]}" rx="${z[0]/2}" ry="${z[1]/2}"/>`;}
   else if(s.ty==='rc'){const p=val(s.p,t),z=val(s.s,t);geometry+=`<rect x="${p[0]-z[0]/2}" y="${p[1]-z[1]/2}" width="${z[0]}" height="${z[1]}" rx="${val(s.r,t)}"/>`;}
  }
  if(paths)geometry+=`<path d="${paths}"/>`;
  b+=`<g ${attr} opacity="${opacity}">${geometry}</g>`;
 }
 return b;
}
const loop=JSON.parse(read('loader/itqan-loader-loop.json')),fin=JSON.parse(read('loader/itqan-loader-finish.json'));
const finalBody=frame(fin,36),staticBody=`<g transform="translate(-20 -15)">${body(svg)}</g>`;
render(wrap(finalBody,176,160),'loader-final.png',704);
render(wrap(staticBody,176,160),'logo-normalized.png',704);
const compare=label(24,30,'Original logo, translated onto loader canvas')+`<svg x="24" y="50" width="352" height="320" viewBox="0 0 176 160">${staticBody}</svg>`+label(420,30,'Lottie final frame 36 — source-derived render')+`<svg x="420" y="50" width="352" height="320" viewBox="0 0 176 160">${finalBody}</svg>`;
render(wrap(compare,820,395),'loader-comparison.png',820);
let frames=label(20,28,'Lottie source keyframes — geometry inspection, not official-player validation');
for(const [i,t] of [0,15,30,45,60,75,90,100,110].entries()){const x=20+i%3*260,y=60+Math.floor(i/3)*240;frames+=label(x,y,`Frame ${t} · ${(t/30).toFixed(2)} s`)+`<svg x="${x}" y="${y+12}" width="220" height="200" viewBox="0 0 176 160">${frame(loop,t)}</svg>`;}
render(wrap(frames,800,800),'loader-frames.png',800);
const measurements={sizes:[96,128,192,256,384].map(width=>({width,xHeight:width*20/144.047,guideStroke:width*.6/144.047,iStemHeight:width*60/144.047,gapIToT:width*10.55/144.047})),loopSeconds:loop.op/loop.fr,finishSeconds:fin.op/fin.fr,sourceHashes:{}};
for(const f of ['itqan-logo.svg','itqan-logo-white.svg','itqan-icon-light.svg','loader/itqan-loader-loop.json','loader/itqan-loader-finish.json'])measurements.sourceHashes[f]=crypto.createHash('sha256').update(read(f)).digest('hex');
const a=PNG.sync.read(fs.readFileSync(path.join(out,'loader-final.png'))),b=PNG.sync.read(fs.readFileSync(path.join(out,'logo-normalized.png')));
let total=0,changed=0,heavy=0;for(let i=0;i<a.data.length;i+=4){const d=Math.abs(a.data[i]-b.data[i]);total+=d;if(d)changed++;if(d>32)heavy++;}
measurements.finalFrameDifference={meanAbsoluteChannelError:total/(a.width*a.height),pixelsDifferent:changed,pixelsDifferenceAbove32:heavy,totalPixels:a.width*a.height};
fs.writeFileSync(path.join(out,'measurements.json'),JSON.stringify(measurements,null,2));console.log(JSON.stringify(measurements,null,2));
