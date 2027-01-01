/* Peças 3D: junta muitas formas simples numa malha só (leve no celular) e cria o contorno preto de anime. */
const PI=Math.PI;
const tons=new THREE.DataTexture(new Uint8Array([150,150,150,255, 215,215,215,255, 255,255,255,255]),3,1,THREE.RGBAFormat);
tons.minFilter=tons.magFilter=THREE.NearestFilter; tons.needsUpdate=true;
const matToon=new THREE.MeshToonMaterial({vertexColors:true,gradientMap:tons});
const matLinha=new THREE.MeshBasicMaterial({color:0x1b1420,side:THREE.BackSide});
const matOuro=new THREE.MeshBasicMaterial({color:0xffb400,side:THREE.BackSide});

function geoCaixa(w,h,d,r){
  if(!r)return new THREE.BoxGeometry(w,h,d);
  const g=new THREE.BoxGeometry(w,h,d,4,4,4),p=g.attributes.position,n=g.attributes.normal,a=new THREE.Vector3(),b=new THREE.Vector3();
  const X=w/2-r,Y=h/2-r,Z=d/2-r,c=(v,m)=>Math.max(-m,Math.min(m,v));
  for(let i=0;i<p.count;i++){a.fromBufferAttribute(p,i);b.set(c(a.x,X),c(a.y,Y),c(a.z,Z));a.sub(b);if(a.lengthSq()<1e-9)continue;a.normalize();n.setXYZ(i,a.x,a.y,a.z);b.addScaledVector(a,r);p.setXYZ(i,b.x,b.y,b.z)}
  return g;
}
class Molde{
  constructor(traco=.035){this.t=traco;this.p=[];this.n=[];this.c=[];this.u=[];this.op=[]}
  add(g,cor,x=0,y=0,z=0,rx=0,ry=0,rz=0,traco=true){
    g=g.index?g.toNonIndexed():g;g.computeBoundingBox();
    const m=new THREE.Matrix4().compose(new THREE.Vector3(x,y,z),new THREE.Quaternion().setFromEuler(new THREE.Euler(rx,ry,rz)),new THREE.Vector3(1,1,1));
    if(traco&&this.t){
      const s=g.boundingBox.getSize(new THREE.Vector3()),c=g.boundingBox.getCenter(new THREE.Vector3()),o=g.clone(),f=v=>1+2*this.t/Math.max(v,.05);
      o.translate(-c.x,-c.y,-c.z).scale(f(s.x),f(s.y),f(s.z)).translate(c.x,c.y,c.z).applyMatrix4(m);
      const a=o.attributes.position.array;for(let i=0;i<a.length;i++)this.op.push(a[i]);
    }
    g=g.clone().applyMatrix4(m);const a=g.attributes,k=new THREE.Color(cor);
    for(let i=0;i<a.position.count;i++){this.p.push(a.position.getX(i),a.position.getY(i),a.position.getZ(i));this.n.push(a.normal.getX(i),a.normal.getY(i),a.normal.getZ(i));this.c.push(k.r,k.g,k.b);this.u.push(a.uv.getX(i),a.uv.getY(i))}
    return this;
  }
  caixa(w,h,d,cor,x,y,z,o={}){return this.add(geoCaixa(w,h,d,o.r||0),cor,x,y,z,o.rx,o.ry,o.rz,o.t)}
  cone(r,h,cor,x,y,z,o={}){return this.add(new THREE.ConeGeometry(r,h,o.l||6),cor,x,y,z,o.rx,o.ry,o.rz,o.t)}
  tubo(a,b,h,cor,x,y,z,o={}){return this.add(new THREE.CylinderGeometry(a,b,h,o.l||10),cor,x,y,z,o.rx,o.ry,o.rz,o.t)}
  bola(r,cor,x,y,z,o={}){const g=new THREE.SphereGeometry(r,o.l||10,o.l||8);if(o.s)g.scale(...o.s);return this.add(g,cor,x,y,z,o.rx,o.ry,o.rz,o.t)}
  aro(r,e,cor,x,y,z,o={}){return this.add(new THREE.TorusGeometry(r,e,6,o.l||24,o.arco||PI*2),cor,x,y,z,o.rx,o.ry,o.rz,o.t)}
  /* chapa recortada: pontos [x,y] em volta */
  chapa(pts,e,cor,x,y,z,o={}){const s=new THREE.Shape(pts.map(p=>new THREE.Vector2(...p)));return this.add(new THREE.ExtrudeGeometry(s,{depth:e,bevelEnabled:false}),cor,x,y,z,o.rx,o.ry,o.rz,o.t)}
  /* mecha de cabelo: cone que aponta na direção dada */
  mecha(r,h,cor,x,y,z,dx,dy,dz,o={}){
    const g=new THREE.ConeGeometry(r,h,o.l||5);g.translate(0,h/2,0);
    g.applyQuaternion(new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),new THREE.Vector3(dx,dy,dz).normalize()));
    return this.add(g,cor,x,y,z,0,0,0,o.t)}
  malha(ouro,mat=matToon){
    const at=(a,n)=>new THREE.Float32BufferAttribute(a,n),g=new THREE.BufferGeometry();
    g.setAttribute('position',at(this.p,3));g.setAttribute('normal',at(this.n,3));g.setAttribute('color',at(this.c,3));g.setAttribute('uv',at(this.u,2));
    const G=new THREE.Group(),m=new THREE.Mesh(g,mat);m.castShadow=true;G.add(m);
    if(this.op.length){const o=new THREE.BufferGeometry();o.setAttribute('position',at(this.op,3));G.add(new THREE.Mesh(o,ouro?matOuro:matLinha))}
    return G;
  }
}
const mistura=(a,b,t)=>'#'+new THREE.Color(a).lerp(new THREE.Color(b),t).getHexString();

/* ---------- rosto ---------- */
function texRosto(p,px=256){
  const c=document.createElement('canvas');c.width=c.height=px;const g=c.getContext('2d');g.scale(px/256,px/256);
  const pele=p.pele||'#ffe0c8',robo=p.boca==='robo';g.lineCap='round';g.lineJoin='round';
  for(const s of[-1,1]){
    g.save();g.translate(128+s*62,120);
    if(robo){g.fillStyle='#142033';g.beginPath();g.ellipse(0,0,46,26,0,0,7);g.fill();g.fillStyle=p.olho;g.beginPath();g.ellipse(0,0,30,13,0,0,7);g.fill();g.fillStyle='#fff';g.fillRect(-16,-7,14,6);g.restore();continue}
    const serio=p.boca==='serio',H=serio?36:45;
    g.beginPath();g.ellipse(0,0,31,H,0,0,7);g.fillStyle='#fff';g.fill();
    g.save();g.clip();
    const r=g.createLinearGradient(0,-H,0,H);r.addColorStop(0,mistura(p.olho,'#150a20',.65));r.addColorStop(.5,p.olho);r.addColorStop(1,mistura(p.olho,'#ffffff',.6));
    g.fillStyle=r;g.beginPath();g.ellipse(-s*3,4,25,H-4,0,0,7);g.fill();
    g.fillStyle='#1a1020';g.beginPath();g.ellipse(-s*3,4,10,17,0,0,7);g.fill();
    g.fillStyle='#ffffff55';g.beginPath();g.ellipse(-s*3,H-12,15,8,0,0,7);g.fill();g.restore();
    g.fillStyle='#fff';g.beginPath();g.ellipse(-11,-15,9,12,0,0,7);g.fill();g.beginPath();g.arc(10,14,5,0,7);g.fill();
    g.strokeStyle='#1b1420';g.lineWidth=10;g.beginPath();
    if(serio){g.moveTo(-s*30,-20);g.lineTo(s*36,-32)}else{g.ellipse(0,2,33,H+1,0,PI*1.1,PI*1.9);if(s>0){g.lineTo(42,-30)}else{g.moveTo(-31,-14);g.lineTo(-42,-30)}}g.stroke();
    g.strokeStyle=p.cab==='#ffffff'||p.cab==='#fff1f7'?'#a9a3b8':mistura(p.cab,'#1b1420',.45);g.lineWidth=7;g.beginPath();
    if(serio){g.moveTo(-s*26,-44);g.lineTo(s*28,-60)}else{g.moveTo(-22,-61+(s>0?0:4));g.quadraticCurveTo(0,-72,22,-61+(s>0?4:0))}g.stroke();
    g.restore();
    g.fillStyle=p.pele&&p.pele!=='#cdb9ef'?'#00000022':'#ff7f8f77';g.beginPath();g.ellipse(128+s*92,178,20,11,0,0,7);g.fill();
  }
  g.strokeStyle='#3a1620';g.lineWidth=6;g.fillStyle='#b8303f';g.beginPath();const y=196;
  switch(p.boca){
    case'gato':g.moveTo(106,y-4);g.quadraticCurveTo(117,y+14,128,y-2);g.quadraticCurveTo(139,y+14,150,y-4);g.stroke();break;
    case'serio':g.moveTo(114,y+2);g.lineTo(144,y);g.stroke();break;
    case'aberta':g.moveTo(106,y-8);g.quadraticCurveTo(128,y-2,150,y-8);g.quadraticCurveTo(146,y+26,128,y+26);g.quadraticCurveTo(110,y+26,106,y-8);g.closePath();g.fill();g.stroke();g.fillStyle='#ff8f9c';g.beginPath();g.ellipse(128,y+17,11,6,0,0,7);g.fill();break;
    case'presa':g.moveTo(104,y-5);g.quadraticCurveTo(128,y+18,152,y-5);g.stroke();g.fillStyle='#fff';g.beginPath();g.moveTo(138,y+3);g.lineTo(148,y);g.lineTo(145,y+15);g.closePath();g.fill();g.lineWidth=3;g.stroke();break;
    case'robo':for(let i=0;i<5;i++){g.moveTo(104+i*12,y-6);g.lineTo(104+i*12,y+10)}g.stroke();break;
    default:g.moveTo(112,y-3);g.quadraticCurveTo(128,y+13,144,y-3);g.stroke();
  }
  const t=new THREE.CanvasTexture(c);t.anisotropy=4;return t;
}
function chapaRosto(p,w,h){const m=new THREE.Mesh(new THREE.PlaneGeometry(w,h),new THREE.MeshBasicMaterial({map:texRosto(p),transparent:true,depthWrite:false}));m.renderOrder=2;return m}

/* ---------- cabelos ---------- */
const CABELO={
  base(B,c){B.caixa(1.38,.46,1.26,c,0,2.34,-.03,{r:.2}).caixa(1.38,1,.44,c,0,1.98,-.44,{r:.16});for(const s of[-1,1])B.caixa(.2,.72,.62,c,s*.63,2.06,-.14,{r:.08})},
  franja(B,c,n=5,h=.46){for(let i=0;i<n;i++){const x=(i/(n-1)-.5)*1.08;B.mecha(.2,h*(1-.35*Math.abs(Math.sin(i*2.1))),c,x,2.33,.52,x*.25,-1,.12,{t:true})}},
  curto(B,c){this.base(B,c);this.franja(B,c);B.mecha(.16,.35,c,.1,2.5,-.1,.4,1,-.3)},
  bob(B,c){this.base(B,c);this.franja(B,c,6,.4);for(const s of[-1,1])B.caixa(.24,1.0,.5,c,s*.66,1.72,.08,{r:.1});B.caixa(1.4,.9,.3,c,0,1.6,-.5,{r:.14})},
  longo(B,c){this.base(B,c);this.franja(B,c,6,.42);B.caixa(1.34,1.9,.34,c,0,1.3,-.56,{r:.15});for(const s of[-1,1])B.caixa(.2,1.25,.26,c,s*.67,1.6,.28,{r:.09})},
  chiquinhas(B,c){this.base(B,c);this.franja(B,c);for(const s of[-1,1]){B.bola(.25,c,s*.82,2.4,-.15);B.mecha(.3,1.75,c,s*.9,2.42,-.15,s*.42,-1,-.1,{l:7});B.aro(.17,.06,'#ffffff',s*.76,2.4,-.15,{ry:PI/2,l:10})}},
  rabo(B,c){this.base(B,c);this.franja(B,c);B.bola(.2,c,0,2.68,-.4).mecha(.3,1.9,c,0,2.66,-.5,0,-.75,-.75,{l:7})},
  espetado(B,c){this.base(B,c);this.franja(B,c,5,.55);const q=[[-.45,2.45,.1,-.8,1,.2],[0,2.5,.15,.1,1,.35],[.45,2.45,.1,.8,1,.15],[-.55,2.3,-.3,-1,.5,-.3],[.55,2.3,-.3,1,.5,-.3],[0,2.45,-.4,-.15,.9,-.8],[-.4,2,-.55,-.6,.1,-1],[.4,2,-.55,.6,.1,-1],[0,1.75,-.55,0,-.4,-1]];for(const v of q)B.mecha(.3,.78,c,...v)},
  fofo(B,c){this.base(B,c);for(let i=0;i<7;i++){const a=i/6*PI;B.bola(.3,c,Math.cos(a)*.62,2.28+Math.sin(a)*.3,.2)}for(let i=0;i<5;i++)B.bola(.33,c,(i/4-.5)*1.2,2.1+(i%2)*.25,-.55);B.bola(.34,c,0,2.66,-.15)},
  nenhum(){}
};
/* ---------- acessórios ---------- */
const E=[-1,1], asa=(B,c,c2,pts,y=1.15)=>{for(const s of E)B.chapa(pts.map(([x,v])=>[x*s,v]),.07,c,s*.18,y,-.55,{ry:s*.35})};
const EXTRA={
  gola(B){B.caixa(.86,.16,.52,'#2f4fa8',0,1.25,0,{r:.06}).caixa(.5,.34,.08,'#2f4fa8',0,1.1,-.27)},
  laco(B,p){for(const s of E)B.cone(.17,.28,p.ac,s*.17,1.12,.3,{rz:s*PI/2,l:4});B.bola(.08,p.ac,0,1.12,.33)},
  botoes(B,p){for(let i=0;i<3;i++)B.bola(.05,p.ac,0,1.15-i*.18,.25,{t:false});B.caixa(.5,.12,.48,'#26304f',0,1.3,0)},
  torrada(B){B.caixa(.34,.3,.07,'#f6d79a',.12,1.52,.68,{r:.03,rz:.25}).caixa(.36,.08,.09,'#b9743a',.16,1.66,.68,{r:.03,rz:.25})},
  orelhaGato(B,p){for(const s of E)B.cone(.25,.44,p.cab,s*.44,2.72,0,{l:4,rz:-s*.2}).cone(.13,.26,'#ffb7c8',s*.44,2.69,.13,{l:4,rz:-s*.2,t:false})},
  orelhaRaposa(B,p){for(const s of E)B.cone(.27,.66,p.cab,s*.44,2.82,0,{l:4,rz:-s*.22}).cone(.14,.4,'#fff4e3',s*.44,2.78,.14,{l:4,rz:-s*.22,t:false})},
  orelhaCoelho(B,p){B.caixa(.27,.95,.18,p.cab,-.32,3.0,0,{r:.09,rz:.12}).caixa(.13,.7,.1,'#ff9fbd',-.32,3.0,.07,{r:.04,rz:.12,t:false}).caixa(.27,.6,.18,p.cab,.34,2.82,0,{r:.09,rz:-.15}).caixa(.27,.5,.18,p.cab,.55,2.95,.08,{r:.09,rz:-1.9})},
  rabo(B,p){B.mecha(.16,1.1,p.ac,0,.75,-.25,.7,.5,-.7,{l:7})},
  caudas(B,p){for(let i=0;i<9;i++){const a=(i/8-.5)*2.5;B.mecha(.19,1.5,p.cab,0,.75,-.35,Math.sin(a),Math.cos(a)*.95+.1,-.5,{l:6});B.bola(.13,'#fff4e3',Math.sin(a)*1.2,.75+(Math.cos(a)*.95+.1)*1.1,-.9)}},
  sino(B){B.bola(.11,'#ffd34d',0,1.24,.3)},
  oculos(B){for(const s of E)B.tubo(.22,.22,.12,'#ffd34d',s*.27,2.42,.66,{rx:PI/2-.25}).tubo(.15,.15,.14,'#9be8ff',s*.27,2.42,.68,{rx:PI/2-.25,t:false});B.caixa(1.44,.13,1.3,'#7a4a2a',0,2.34,0,{r:.05})},
  cachecol(B,p){B.tubo(.42,.46,.24,p.ac,0,1.3,0).caixa(.24,.95,.1,p.ac,.5,1.15,-.5,{rz:.7,rx:.3})},
  mangas(B,p){for(const s of E)B.caixa(.34,.62,.5,p.roupa,s*.64,.86,.02,{r:.06,rz:s*.28})},
  papel(B){B.tubo(.03,.03,.9,'#9a6a3a',.78,.95,.25);for(let i=0;i<3;i++)B.caixa(.2,.16,.03,'#ffffff',.86+i*.06,1.35-i*.15,.25,{rz:.5})},
  nuvem(B){for(const[x,y,z,r]of[[-.5,.12,.1,.34],[0,.08,.25,.38],[.5,.12,.1,.34],[-.2,.12,-.3,.36],[.28,.1,-.28,.34]])B.bola(r,'#ffffff',x,y,z)},
  mascara(B,p){B.caixa(1.28,.44,1.16,p.roupa,0,1.5,0,{r:.18})},
  bandana(B,p){B.caixa(1.42,.17,1.3,p.ac,0,2.2,0,{r:.06}).caixa(.16,.8,.06,p.ac,.3,1.95,-.85,{rx:.5,rz:.3}).caixa(.16,.7,.06,p.ac,.05,1.95,-.85,{rx:.6})},
  kunai(B){B.cone(.1,.42,'#cfd6e4',.72,.42,.25,{l:4,rx:PI/2+.3}).tubo(.035,.035,.25,'#2c2b4f',.72,.52,-.02,{rx:PI/2+.3})},
  katana(B){B.tubo(.05,.05,.42,'#2b2338',.62,1.32,-.42,{rz:-.75}).tubo(.13,.13,.05,'#ffcf4d',.46,1.16,-.42,{rz:-.75}).caixa(.09,1.5,.06,'#1f2c55',-.1,.6,-.42,{rz:-.75})},
  faixa(B,p){B.caixa(.88,.16,.54,p.ac,0,.66,0,{r:.04})},
  chifres(B,p){for(const s of E)B.mecha(.14,.52,'#fff1c9',s*.36,2.48,.25,s*.45,1,.15,{l:7})},
  clava(B){B.tubo(.22,.1,1.15,'#4a3a46',.84,1.0,.3,{rz:-.35,l:8});for(let i=0;i<5;i++)B.cone(.06,.14,'#ffd34d',1.0+Math.cos(i*1.3)*.2,1.15+i*.08,.3+Math.sin(i*1.3)*.2,{t:false})},
  chapeu(B,p){B.tubo(1.05,1.05,.1,p.roupa,0,2.5,0,{l:18}).tubo(.64,.68,.16,p.ac,0,2.62,0,{l:14}).cone(.62,1.05,p.roupa,.05,3.15,-.05,{l:12,rz:-.14}).bola(.12,p.ac,.14,3.68,-.05)},
  cajado(B,p){B.tubo(.05,.05,2,'#8a5a34',.82,1.0,.25).bola(.2,p.ac,.82,2.1,.25);for(const s of E)B.mecha(.07,.4,'#8a5a34',.82,1.95,.25,s*.8,.9,0)},
  capa(B,p){B.chapa([[-.45,0],[.45,0],[.78,-1.15],[.4,-1.02],[0,-1.2],[-.4,-1.02],[-.78,-1.15]],.06,p.ac,0,1.32,-.42,{rx:.16}).caixa(.9,.2,.56,p.ac,0,1.28,0,{r:.07})},
  espadas(B,p){for(const s of E)B.caixa(.1,1.4,.05,s>0?'#5dffc0':'#b58cff',s*.86,1.05,.35,{rz:-s*.35}).caixa(.34,.08,.1,'#ffffff',s*.62,.48,.35,{rz:-s*.35})},
  varinha(B,p){B.tubo(.045,.045,.9,'#ffffff',.76,.95,.3,{rz:-.25});const e=[];for(let i=0;i<10;i++){const a=i*PI/5+PI/2,r=i%2?.13:.3;e.push([Math.cos(a)*r,Math.sin(a)*r])}B.chapa(e,.1,p.ac,.9,1.52,.25)},
  tiara(B,p){B.caixa(1.1,.07,.06,p.ac,0,2.3,.68).cone(.1,.22,p.ac,0,2.42,.68,{l:4}).bola(.07,'#ff4fa0',0,2.3,.73,{t:false})},
  antenas(B,p){for(const s of E)B.tubo(.2,.2,.16,'#39445c',s*.76,2.0,0,{rz:PI/2}).tubo(.12,.12,.2,p.ac,s*.78,2.0,0,{rz:PI/2,t:false}).cone(.07,.6,'#f4f7fb',s*.8,2.4,-.05,{rz:-s*.2})},
  nucleo(B,p){B.tubo(.17,.17,.1,'#39445c',0,1.02,.25,{rx:PI/2}).bola(.11,p.ac,0,1.02,.3,{t:false})},
  ombreiras(B,p){for(const s of E)B.caixa(.42,.3,.52,p.ac,s*.62,1.25,0,{r:.1,rz:-s*.15})},
  martelo(B){B.tubo(.05,.05,1.3,'#9a6a3a',.82,.95,.3,{rz:-.2}).tubo(.24,.24,.62,'#e0b070',.95,1.6,.3,{rx:PI/2,l:12})},
  luaCostas(B,p){B.aro(1.15,.1,p.ac,0,1.95,-.85,{arco:PI*1.35,rz:-PI*.92,l:28})},
  asaMorcego(B,p){asa(B,'#3a1d45',0,[[0,0],[.5,.75],[1.25,.85],[1.1,.35],[.85,.3],[.75,-.05],[.5,.05],[.35,-.3]])},
  asaDragao(B,p){asa(B,p.ac,0,[[0,0],[.45,1],[1.5,1.15],[1.2,.55],[.95,.5],[.85,.05],[.55,.15],[.35,-.3]])},
  asaMeca(B){asa(B,'#d93838',0,[[0,.1],[1.1,1.1],[1.35,1.0],[.6,.1]]);asa(B,'#ffd23d',0,[[0,-.1],[1.2,.45],[1.35,.25],[.5,-.3]])},
  asaAnjo(B){asa(B,'#ffffff',0,[[0,0],[.35,.8],[1.0,1.25],[1.4,1.2],[1.3,.85],[1.2,.55],[1.0,.25],[.75,0],[.45,-.25]])},
  coroa(B,p){B.tubo(.48,.42,.2,p.ac,0,2.64,0,{l:12});for(let i=0;i<6;i++){const a=i*PI/3+PI/6;B.cone(.11,.3,p.ac,Math.cos(a)*.42,2.86,Math.sin(a)*.42,{l:4})}B.bola(.09,'#ff4f7f',0,2.66,.46)},
  anel(B,p){B.aro(1.2,.07,p.ac,0,1.95,0,{rx:PI/2+.28,ry:.15,l:36}).aro(1.38,.045,'#fff3cf',0,1.95,0,{rx:PI/2+.28,ry:.15,l:36})},
  elmo(B,p){B.caixa(1.4,.5,1.28,p.roupa,0,2.36,0,{r:.14}).cone(.1,.55,p.baixo,0,2.75,.45,{l:4});for(const s of E)B.caixa(.1,.75,.06,p.ac,s*.28,2.78,.62,{rz:-s*.65}).caixa(.2,.7,.5,p.roupa,s*.7,1.95,0,{r:.06})},
  microfone(B,p){B.tubo(.05,.04,.34,'#2b2338',.34,1.32,.62,{rx:.7}).bola(.11,'#e5e9f2',.34,1.47,.72)},
  estrelas(B,p){for(const[x,y,z]of[[-.95,2.75,-.1],[1.0,1.45,.1],[-.98,1.0,.15]]){const e=[];for(let i=0;i<10;i++){const a=i*PI/5+PI/2,r=i%2?.08:.19;e.push([Math.cos(a)*r,Math.sin(a)*r])}B.chapa(e,.06,p.ac,x,y,z)}},
  barba(B,p){B.mecha(.26,.75,p.cab,0,1.45,.56,0,-1,.15,{l:6})},
  orbes(B,p){for(let i=0;i<6;i++){const a=i*PI/3;B.bola(.15,i%2?p.ac:'#c46bff',Math.cos(a)*1.25,1.2+Math.sin(a*2)*.25,Math.sin(a)*.95)}},
  foice(B,p){B.tubo(.05,.05,2.4,'#4b2a6e',.9,1.25,.1).chapa([[0,0],[-.5,.28],[-1.25,.1],[-1.5,-.35],[-1.0,-.12],[-.4,-.05],[0,-.22]],.07,p.ac,.95,2.4,.07)},
  halo(B,p){B.aro(.5,.07,p.ac,0,3.0,-.05,{rx:PI/2-.2,l:24})}
};

function corpo(B,p){
  const pele=p.pele||'#ffe0c8';
  for(const s of E){B.caixa(.3,.56,.34,p.saia?pele:p.baixo,s*.2,.3,0,{r:.07});B.caixa(.34,.17,.46,mistura(p.baixo,'#1b1420',.5),s*.2,.09,.05,{r:.06})}
  B.caixa(.8,.8,.48,p.roupa,0,.93,0,{r:.12});
  if(p.saia===1)B.tubo(.42,.66,.34,p.baixo,0,.6,0,{l:12});
  if(p.saia===2)B.tubo(.42,.68,.62,p.baixo,0,.42,0,{l:12});
}
function braco(B,p,s){B.caixa(.25,.66,.28,p.roupa,0,-.24,0,{r:.08}).bola(.14,p.pele||'#ffe0c8',0,-.6,0)}
function cabeca(B,p){B.caixa(1.26,1.12,1.12,p.pele||'#ffe0c8',0,1.88,0,{r:.24});if(p.boca!=='robo')for(const s of E)B.bola(.12,p.pele||'#ffe0c8',s*.64,1.8,.02);CABELO[p.hair](B,p.cab)}

function caminhao(B){
  B.caixa(1.5,1.5,1.0,'#ffffff',0,1.35,.25,{r:.12}).caixa(1.62,1.9,1.7,'#dfe9fb',0,1.55,-1.15,{r:.06});
  B.caixa(1.64,.24,1.72,'#2b6fff',0,1.3,-1.15).caixa(1.54,.22,1.06,'#2b6fff',0,.72,.25).caixa(1.6,.2,.25,'#c3cad8',0,.5,.75,{r:.05});
  for(const s of E){B.bola(.16,'#fff06b',s*.55,.78,.78);for(const z of[.25,-.8,-1.55])B.tubo(.32,.32,.24,'#23202e',s*.72,.32,z,{rz:PI/2,l:14}).tubo(.15,.15,.26,'#cfd6e4',s*.72,.32,z,{rz:PI/2,t:false});B.caixa(.1,.3,.16,'#2b6fff',s*.86,1.6,.55)}
}
/* Monta um personagem. bracos:true devolve braços soltos para animar (usado no herói). */
function criarPersonagem(p,{brilho=false,bracos=false}={}){
  const G=new THREE.Group(),B=new Molde();let w=1.16,y=1.86,z=.575;
  if(p.especial==='caminhao'){caminhao(B);w=1.35;y=1.55;z=.765}
  else if(p.especial==='ovo'){
    B.bola(1,'#fffbe0',0,1.25,0,{l:20,s:[.95,1.22,.95]});EXTRA.coroa(B,{ac:'#ffcf33'});EXTRA.asaAnjo(B);
    for(const s of E)B.caixa(.34,.2,.5,'#ff7fb6',s*.35,.1,.15,{r:.08});w=1.25;y=1.35;z=.965;
  }else{
    corpo(B,p);cabeca(B,p);for(const x of p.extras)EXTRA[x](B,p);
    for(const s of E){const A=new Molde();braco(A,p,s);if(bracos){const a=A.malha(brilho);a.position.set(s*.52,1.2,0);a.rotation.z=s*.15;G.add(a);G[s<0?'bracoE':'bracoD']=a}else{const g=new THREE.Object3D();g.position.set(s*.53,1.2,0);g.rotation.z=s*.22;g.updateMatrix();
      const c=geoCaixa(.25,.66,.28,.08).translate(0,-.24,0).applyMatrix4(g.matrix);B.add(c,p.roupa);B.add(new THREE.SphereGeometry(.14,8,6).translate(0,-.6,0).applyMatrix4(g.matrix),p.pele||'#ffe0c8')}}
  }
  G.add(B.malha(brilho));const r=chapaRosto(p,w,w);r.position.set(0,y,z);G.add(r);
  G.descartar=()=>G.traverse(o=>{if(o.isMesh){o.geometry.dispose();if(o.material.map){o.material.map.dispose();o.material.dispose()}}});
  return G;
}

/* ---------- ovo de blocos com carinha ---------- */
function criarOvo(){
  const N=6,M=8,e=.108,cel=[];
  const dentro=(x,y,z)=>{const t=y/M,r=N*(t>0?1-.3*t*t*1.1:1);return (x*x+z*z)/(r*r)+t*t<=1};
  for(let x=-N;x<=N;x++)for(let y=-M;y<=M;y++)for(let z=-N;z<=N;z++)if(dentro(x,y,z)&&!(dentro(x+1,y,z)&&dentro(x-1,y,z)&&dentro(x,y+1,z)&&dentro(x,y-1,z)&&dentro(x,y,z+1)&&dentro(x,y,z-1)))cel.push([x,y,z]);
  const m=new THREE.InstancedMesh(new THREE.BoxGeometry(e*.97,e*.97,e*.97),new THREE.MeshToonMaterial({gradientMap:tons}),cel.length),o=new THREE.Object3D();
  m.castShadow=true;m.frustumCulled=false;cel.forEach(([x,y,z],i)=>{o.position.set(x*e,y*e,z*e);o.updateMatrix();m.setMatrixAt(i,o.matrix)});
  const G=new THREE.Group(),casca=new THREE.Mesh(new THREE.SphereGeometry(1,20,16).scale(N*e+.13,M*e+.13,N*e+.13),matLinha);G.add(m,casca);
  const f=chapaRosto({olho:'#5b3fd6',cab:'#5b3fd6',boca:'aberta'},1.05,1.05);f.position.set(0,0,(N+.9)*e);G.add(f);
  const k=new THREE.Color(),ca=new THREE.Color();
  G.pintar=n=>{const[a,b,c]=CAMADAS[n].ovo;cel.forEach(([x,y,z],i)=>{
    const h=Math.sin(x*12.9+y*78.2+z*37.7)*43758.5,r=h-Math.floor(h);let q=a;
    if(n===0)q=(Math.sin(x*1.3+z)*Math.cos(y*1.1+z*.7)>.55)?b:r>.88?c:a;
    else if(n===1)q=Math.sin(y*.9+Math.sin(x*.7+z*.6)*1.5)>.35?b:a;
    else if(n===2)q=Math.abs(((y+40+(Math.abs(x+z)%4))%7)-3)<1?b:r>.7?c:a;
    else if(n===3)q=Math.sin(x*.6+z*.5+y*.35)>.4?b:Math.sin(x*.6+z*.5+y*.35)<-.6?c:a;
    else if(n===4)q=Math.abs(y+3)<1.1?b:y>4?c:r>.93?c:a;
    else if(n===5)q=Math.sin(x*1.1)*Math.sin(y*.95)*Math.cos(z*1.1)>.3?b:r>.95?c:a;
    else if(n===6)q=(y+20)%4===0?c:(y+21)%4===0?b:a;
    else if(n===7)q=r>.86?b:r>.74?c:a;
    else q=(y+x+40)%5===0?b:r>.9?c:a;
    k.set(q).lerp(ca.set('#ffffff'),r*.06);m.setColorAt(i,k)});m.instanceColor.needsUpdate=true};
  G.pintar(0);return G;
}
