/* Cenário 3D. A altura é logarítmica: cada vez que a altitude multiplica por 10, o ovo sobe PASSO unidades. */
const PASSO=60, V3=THREE.Vector3, rnd=(a,b)=>a+Math.random()*(b-a), prende=(v,a,b)=>Math.max(a,Math.min(b,v));
const nivelDe=m=>Math.log10(1+m), LIM=CAMADAS.map(c=>nivelDe(c.min)), yDe=L=>L*PASSO;
const POUSO=new V3(0,0,3.4);

function criarMundo(canvas){
  const r=new THREE.WebGLRenderer({canvas,antialias:true,powerPreference:'high-performance'});
  r.shadowMap.enabled=true;r.shadowMap.type=THREE.PCFShadowMap;r.autoClear=true;
  const s=new THREE.Scene(),cam=new THREE.PerspectiveCamera(45,1,.3,420);s.fog=new THREE.Fog(0xc4efff,45,190);
  const semi=new THREE.HemisphereLight(0xffffff,0xffd9e6,.45),sol=new THREE.DirectionalLight(0xffffff,.72);
  sol.position.set(7,14,11);sol.castShadow=true;sol.shadow.mapSize.set(1024,1024);Object.assign(sol.shadow.camera,{left:-14,right:14,top:14,bottom:-12,near:1,far:46});sol.shadow.bias=-.002;s.add(semi,sol,sol.target);

  /* céu em degradê */
  const ceu=new THREE.Mesh(new THREE.PlaneGeometry(2,2),new THREE.ShaderMaterial({depthTest:false,depthWrite:false,fog:false,uniforms:{a:{value:new THREE.Color()},b:{value:new THREE.Color()}},
    vertexShader:'varying vec2 v;void main(){v=uv;gl_Position=vec4(position.xy,1.,1.);}',fragmentShader:'uniform vec3 a,b;varying vec2 v;void main(){gl_FragColor=vec4(mix(b,a,smoothstep(.12,.95,v.y)),1.);}'}));
  ceu.frustumCulled=false;ceu.renderOrder=-10;s.add(ceu);

  const tela=(w,h,f)=>{const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'));const t=new THREE.CanvasTexture(c);t.anisotropy=8;return t};
  const chao=new THREE.Group();s.add(chao);
  /* grama xadrez */
  const tg=tela(128,128,g=>{g.fillStyle='#5fd93a';g.fillRect(0,0,128,128);g.fillStyle='#4cc92e';g.fillRect(0,0,64,64);g.fillRect(64,64,64,64);g.fillStyle='#ffffff18';for(let x=8;x<128;x+=16)for(let y=8;y<128;y+=16){g.beginPath();g.arc(x,y,3.6,0,7);g.fill()}});
  tg.wrapS=tg.wrapT=THREE.RepeatWrapping;tg.repeat.set(70,70);
  const grama=new THREE.Mesh(new THREE.PlaneGeometry(280,280),new THREE.MeshLambertMaterial({map:tg}));grama.rotation.x=-PI/2;grama.receiveShadow=true;chao.add(grama);

  /* cerca, portal torii, lanternas e cerejeiras */
  const B=new Molde(.03),verm='#ef4130',am='#ffc531',am2='#f0a81c';
  for(let i=0;i<9;i++)for(const q of[-1,1])B.caixa(1.5,.12,1.05,i%2?'#e9e3da':'#dcd5ca',q*.78+(i%2?.12:-.12),.03,1.2-i*1.15,{r:.05,t:false});
  for(const q of E){
    for(let i=0;i<9;i++){const x=q*(4.6+i*2.3);B.caixa(.42,1.5,.42,am2,x,.75,-9).caixa(.56,.16,.56,am,x,1.56,-9);if(i<8){for(const y of[.5,1.1])B.caixa(2.0,.24,.2,am,x+q*1.15,y,-9);for(let k=0;k<4;k++)B.tubo(.07,.07,.1,am,x+q*(.55+k*.4),1.26,-9,{l:8,t:false})}}
    B.tubo(.36,.44,6.4,verm,q*3.3,3.2,-9,{l:12,rz:q*.035}).tubo(.52,.56,.6,'#2b2338',q*3.35,.3,-9,{l:12});
    B.caixa(.14,1.5,.14,'#4a3040',q*7.4,.75,-6.6).caixa(.62,.8,.62,'#fff0c4',q*7.4,1.85,-6.6,{r:.08}).caixa(.9,.16,.9,verm,q*7.4,2.33,-6.6).cone(.5,.3,verm,q*7.4,2.55,-6.6,{l:4,ry:PI/4});
  }
  B.caixa(7.9,.42,.5,verm,0,5.05,-9).caixa(9.4,.5,.7,verm,0,6.35,-9).caixa(9.9,.24,.9,'#2b2338',0,6.7,-9);
  for(const q of E)B.caixa(1.5,.5,.7,verm,q*5.1,6.47,-9,{rz:q*.16}).caixa(1.6,.24,.9,'#2b2338',q*5.15,6.82,-9,{rz:q*.16});
  B.caixa(4.2,1.5,.3,'#2b2338',0,5.62,-8.72,{r:.06});
  const arvore=(x,z,e)=>{B.tubo(.22*e,.38*e,2.8*e,'#7a4636',x,1.4*e,z,{l:7}).mecha(.16*e,1.6*e,'#7a4636',x,1.9*e,z,.8,1,0).mecha(.16*e,1.5*e,'#7a4636',x,1.8*e,z,-.8,1,.2);
    for(const[a,b,c,d,k]of[[0,3.7,0,1.35,0],[1.25,3.1,.2,1.05,1],[-1.25,3.2,.1,1.1,0],[.5,3.0,.95,.9,1],[-.5,4.4,-.3,1.0,2],[.7,4.3,-.2,.95,0]])B.bola(d*e,['#ffa6c9','#ff8dba','#ffc4dc'][k],x+a*e,b*e,z+c*e,{l:9})};
  arvore(-9.6,-7.3,1.15);arvore(10,-7.6,1.25);arvore(-15,-13,1.5);arvore(16,-14,1.6);arvore(-5.9,-14,1);arvore(6.6,-15,1.1);
  const jardim=B.malha();chao.add(jardim);
  const tp=tela(512,180,()=>{}),placa=new THREE.Mesh(new THREE.PlaneGeometry(4,1.36),new THREE.MeshBasicMaterial({map:tp}));placa.position.set(0,5.62,-8.55);chao.add(placa);
  const escreverPlaca=(a,b)=>{const g=tp.image.getContext('2d');g.fillStyle='#fff3cf';g.fillRect(0,0,512,180);g.textAlign='center';g.fillStyle='#c9241a';let t=62;do{g.font=`${t}px Titulo,sans-serif`}while(g.measureText(a).width>470&&t-->20);g.fillText(a,256,82);g.fillStyle='#2b2338';g.font='800 40px Texto,sans-serif';g.fillText(b,256,145);tp.needsUpdate=true};

  /* cidade de vidro */
  const tj=tela(128,128,g=>{g.fillStyle='#fff';g.fillRect(0,0,128,128);for(let y=0;y<4;y++)for(let x=0;x<4;x++){g.fillStyle=['#8fc4f4','#a9d6fb','#7db6ee','#c8e7ff'][(x*3+y*5+x*y)%4];g.fillRect(x*32+3,y*32+3,26,26);g.fillStyle='#ffffff66';g.beginPath();g.moveTo(x*32+3,y*32+20);g.lineTo(x*32+20,y*32+3);g.lineTo(x*32+27,y*32+3);g.lineTo(x*32+3,y*32+27);g.fill()}});
  tj.wrapS=tj.wrapT=THREE.RepeatWrapping;const C=new Molde(0),mj=new THREE.MeshLambertMaterial({map:tj,vertexColors:true}),L2=new Molde(.06);
  let semente=7;const az=(a,b)=>{semente=(semente*16807)%2147483647;return a+(semente/2147483647)*(b-a)};
  for(let f=0;f<3;f++)for(let i=-7;i<=7;i++){const w=az(5,7.5),h=az(5,10)+f*3.5+Math.abs(i)*1.1,x=i*8.2+az(-1,1)+(f%2)*4,z=-30-f*13+az(-2,2);if(Math.abs(x)<5&&f<2)continue;
    const g=new THREE.BoxGeometry(w,h,w),u=g.attributes.uv;for(let k=0;k<u.count;k++)u.setXY(k,u.getX(k)*Math.round(w/4),u.getY(k)*Math.round(h/4));
    C.add(g,['#5aa2f2','#7fc1ff','#4b8fe8','#9fd4ff','#ffffff','#ffc9da'][Math.floor(az(0,6))],x,h/2,z);L2.caixa(w+.3,.5,w+.3,'#eef5ff',x,h+.2,z);
    if(f===0&&i%2===0)L2.caixa(1.1,5,.5,['#ff5a7a','#ffc531','#35c98e','#7b5cff'][(i+8)/2%4],x+(x>0?-1:1)*(w/2+.1),h*.62,z+w/2+.2,{r:.1});if(f===1)L2.caixa(.16,3.5,.16,verm,x,h+2,z)}
  chao.add(C.malha(false,mj),L2.malha());
  /* torre e monte nevado */
  const T=new Molde(.08);for(const a of E)for(const b of E)T.add(new THREE.BoxGeometry(.7,17,.7),verm,a*2.6,8,-52+b*2.6,b*.27*-1,0,a*.27);
  T.caixa(7,.8,7,'#ffffff',0,7,-52).caixa(4.6,1.6,4.6,'#ffffff',0,15.6,-52).caixa(1.9,11,1.9,verm,0,21.5,-52).caixa(2.8,1,2.8,'#ffffff',0,26,-52).cone(.6,8,verm,0,31,-52,{l:6});
  chao.add(T.malha());
  const M=new Molde(0);M.add(new THREE.CylinderGeometry(7,70,50,26),'#6f9fdc',-38,24,-170).add(new THREE.CylinderGeometry(7.3,27.8,16.6,26),'#ffffff',-38,41,-170);const fuji=M.malha();fuji.children[0].material=new THREE.MeshLambertMaterial({vertexColors:true,fog:false});chao.add(fuji);

  /* ---- céu por camadas ---- */
  const semNevoa=new THREE.MeshToonMaterial({vertexColors:true,gradientMap:tons,fog:false}),grupos=[];
  const poe=(m,x,L,z,e=1)=>{m.position.set(x,yDe(L),z);m.scale.setScalar(e);m.traverse(o=>o.castShadow=false);s.add(m);grupos.push(m);return m};
  const nuvem=(c1,c2)=>{const N=new Molde(0);for(const[x,y,z,d]of[[0,0,0,3],[3,-.5,.3,2.3],[-3,-.4,.2,2.4],[1.4,1.6,-.3,2.3],[-1.5,1.3,-.2,2],[5.2,-1,0,1.5],[-5.2,-1,0,1.6]])N.bola(d,y>1?c1:c2,x,y,z,{l:10});return N.malha(false,semNevoa)};
  const mn=nuvem('#ffffff','#f3f8ff'),mr=nuvem('#fff4f8','#ffe0ec'),mt=nuvem('#7a74b8','#544f90');
  for(let i=0;i<30;i++)poe((i%3?mn:mr).clone(),(i%2?1:-1)*rnd(4,26),rnd(1.55,3.25),rnd(-34,-9),rnd(.7,1.6));
  for(let i=0;i<7;i++)poe(mn.clone(),(i-3)*17+rnd(-4,4),rnd(.42,.72),-95,rnd(1.6,2.8));
  for(let i=0;i<20;i++)poe(mt.clone(),(i%2?1:-1)*rnd(5,24),rnd(3.3,4.2),rnd(-32,-9),rnd(.8,1.7));
  const raios=[];for(let i=0;i<7;i++){const R=new Molde(.05);R.chapa([[0,0],[1,0],[.4,-2],[1.3,-2],[-.6,-6],[0,-3],[-.9,-3]],.15,'#ffe640',0,0,0);raios.push(poe(R.malha(false,semNevoa),(i%2?1:-1)*rnd(3.5,11),3.4+i*.12,rnd(-16,-7),rnd(.8,1.4)))}
  /* carpas de pano e balões perto da cidade */
  for(let i=0;i<6;i++){const K=new Molde(.05),c=['#ff5a5a','#3f8cff','#ffb52e'][i%3];K.tubo(.5,.32,3,c,0,0,0,{rz:PI/2}).tubo(.52,.52,.3,'#ffffff',-1.5,0,0,{rz:PI/2}).bola(.17,'#1b1420',-1.1,.15,.45,{t:false}).cone(.7,.9,c,1.8,0,0,{rz:PI/2,l:4});poe(K.malha(false,semNevoa),(i%2?1:-1)*rnd(3.5,9),.35+i*.2,rnd(-14,-6),1.2)}
  /* aurora */
  const mau=new THREE.ShaderMaterial({transparent:true,depthWrite:false,side:THREE.DoubleSide,blending:THREE.AdditiveBlending,uniforms:{t:{value:0}},
    vertexShader:'uniform float t;varying vec2 v;void main(){v=uv;vec3 p=position;p.z+=sin(p.x*.12+t*.6)*6.;p.y+=sin(p.x*.08+t*.4)*4.;gl_Position=projectionMatrix*modelViewMatrix*vec4(p,1.);}',
    fragmentShader:'varying vec2 v;uniform float t;void main(){float f=pow(1.-v.y,1.6)*smoothstep(0.,.08,v.y)*(.6+.4*sin(v.x*60.+t));vec3 c=mix(vec3(.2,1.,.65),vec3(.7,.35,1.),v.y);gl_FragColor=vec4(c*f,f*.9);}'});
  for(let i=0;i<5;i++){const a=poe(new THREE.Mesh(new THREE.PlaneGeometry(130,26,60,1),mau),rnd(-10,10),4.35+i*.2,-32-i*7);a.rotation.z=rnd(-.2,.2)}
  /* órbita */
  for(let i=0;i<6;i++){const S=new Molde(.05);S.caixa(1,1,1.5,'#e9edf5',0,0,0,{r:.12}).tubo(.5,.12,.5,'#ffc531',0,.8,0);for(const q of E)S.caixa(2.4,.9,.08,'#2c5fd6',q*2,0,0).caixa(.5,.1,.1,'#cfd6e4',q*.7,0,0);const a=poe(S.malha(false,semNevoa),(i%2?1:-1)*rnd(4,10),5.38+i*.14,rnd(-16,-6),rnd(.9,1.5));a.rotation.set(rnd(-.5,.5),rnd(-.6,.6),rnd(-.5,.5));a.gira=.25}
  const esf=(R,c1,c2,f,n=40)=>{const g=new THREE.SphereGeometry(R,n,n*.7|0),p=g.attributes.position,c=[],a=new THREE.Color(c1),b=new THREE.Color(c2);for(let i=0;i<p.count;i++){const k=f(p.getX(i)/R,p.getY(i)/R,p.getZ(i)/R)?b:a;c.push(k.r,k.g,k.b)}g.setAttribute('color',new THREE.Float32BufferAttribute(c,3));return new THREE.Mesh(g,semNevoa)};
  const terra=poe(esf(27,'#3f9bff','#58d06a',(x,y,z)=>Math.sin(x*5+1)*Math.cos(y*6)+Math.sin(z*7+y*3)>.55,90),-20,5.72,-80);terra.gira=.03;
  /* lua com coelho de mochi */
  const lua=new THREE.Group();lua.add(esf(15,'#f4f1e4','#d5cfd8',(x,y,z)=>Math.sin(x*7)*Math.sin(y*8+1)*Math.cos(z*6)>.38,80));
  const co=criarPersonagem(PERSONAGENS.find(p=>p.id==='mochi'));co.position.set(-4,14.1,2.5);co.scale.setScalar(2);co.rotation.z=.25;lua.add(co);poe(lua,11,6.62,-38);
  for(let i=0;i<22;i++){const r0=rnd(.4,1.5),A=new THREE.Mesh(new THREE.DodecahedronGeometry(r0),new THREE.MeshToonMaterial({color:['#8a84a8','#a59bb5','#6f6a92'][i%3],gradientMap:tons,fog:false}));poe(A,(i%2?1:-1)*rnd(3.5,18),rnd(5.9,7.3),rnd(-22,-5)).gira=rnd(-1,1)}
  /* planetas */
  const faixa=(x,y)=>Math.sin(y*15)>.25,pl=new THREE.Group();pl.add(esf(13,'#ffb469','#e8824e',faixa,70));
  const an=new THREE.Mesh(new THREE.RingGeometry(17,26,70),new THREE.MeshBasicMaterial({color:'#ffe0a8',side:THREE.DoubleSide,transparent:true,opacity:.85}));const an2=new THREE.Mesh(new THREE.RingGeometry(21,22,70),new THREE.MeshBasicMaterial({color:'#a33f4f',side:THREE.DoubleSide}));an2.position.z=.06;
  const ag=new THREE.Group();ag.add(an,an2);ag.rotation.x=-PI/2+.35;pl.add(ag);pl.rotation.z=.3;poe(pl,-11,7.72,-44);
  poe(esf(5,'#ff6f7d','#ffd0a0',(x,y,z)=>Math.sin(x*6+y*4)>.5),15,8.0,-34);poe(esf(3,'#64e0d2','#2a9db0',faixa),-9,8.2,-22);poe(esf(3.4,'#a5f','#e6b0ff',faixa),11,7.42,-20);
  /* galáxia */
  const pts=(n,f,t,op=1)=>{const p=[],c=[],k=new THREE.Color();for(let i=0;i<n;i++){const[a,cor]=f(i);p.push(...a);k.set(cor);c.push(k.r,k.g,k.b)}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(p,3));g.setAttribute('color',new THREE.Float32BufferAttribute(c,3));return new THREE.Points(g,new THREE.PointsMaterial({size:t,map:brilhoTex,vertexColors:true,transparent:true,opacity:op,depthWrite:false,blending:THREE.AdditiveBlending,fog:false}))};
  const brilhoTex=tela(64,64,g=>{const q=g.createRadialGradient(32,32,0,32,32,32);q.addColorStop(0,'#fff');q.addColorStop(.25,'#ffffffcc');q.addColorStop(1,'#ffffff00');g.fillStyle=q;g.fillRect(0,0,64,64)});
  const gal=(e)=>pts(2600,i=>{const d=Math.pow(Math.random(),.7)*26,a=d*.28+(i%3)*PI*2/3+rnd(-.35,.35);return[[Math.cos(a)*d,rnd(-1,1)*(3-d*.1),Math.sin(a)*d],d<5?'#fff2c0':['#ff7ae0','#8b6bff','#6fe8ff'][i%3]]},1.5*e);
  const g1=poe(gal(1),6,8.75,-46);g1.rotation.x=.75;g1.gira=.12;const g2=poe(gal(.8),-15,9.12,-60,.7);g2.rotation.set(1.1,0,.6);g2.gira=-.1;
  /* mundo isekai: portal e ilhas */
  const P=new Molde(.1);for(let i=0;i<16;i++){const a=i/16*PI*2;P.caixa(2.4,1.3,1.3,i%2?'#ffcf33':'#ff6fa5',Math.cos(a)*6.2,Math.sin(a)*6.2,0,{rz:a+PI/2,r:.2})}poe(P.malha(false,semNevoa),0,LIM[8]+.04,-2);
  const ilha=()=>{const I=new Molde(.07);I.cone(5,7,'#c98a63',0,-3.7,0,{rx:PI,l:8}).tubo(5.1,4.9,1,'#7be05a',0,0,0,{l:12}).caixa(3,2.6,2.6,'#fff7ea',0,1.8,-.5).caixa(1.8,2,1.6,'#fff7ea',0,4.5,-.5);
    for(const[y,w]of[[3.2,2.9],[5.6,2.1]])I.cone(w,1,'#4d5fd0',0,y+.3,-.5,{l:4,ry:PI/4});I.cone(.16,1.3,'#ffcf33',0,6.9,-.5);for(const q of E)I.bola(1,'#ff9cc6',q*3.2,2.0,.9,{l:8}).tubo(.15,.2,1.4,'#8a5a44',q*3.2,.9,.9);return I.malha(false,semNevoa)};
  for(let i=0;i<9;i++)poe(ilha(),(i%2?1:-1)*rnd(7,17),9.5+i*.17,rnd(-32,-14),rnd(.8,1.3));
  for(let i=0;i<12;i++)poe(mr.clone(),(i%2?1:-1)*rnd(6,22),9.45+i*.13,rnd(-34,-10),rnd(.7,1.4));

  /* estrelas seguem a câmera */
  const estrelas=pts(420,()=>[[rnd(-75,75),rnd(-45,45),-90],['#fff','#cfe4ff','#ffe6c8'][Math.random()*3|0]],1.7,0);s.add(estrelas);
  /* pétalas */
  const np=110,petG=new THREE.PlaneGeometry(.17,.12),pet=new THREE.InstancedMesh(petG,new THREE.MeshBasicMaterial({color:'#ffb0cf',side:THREE.DoubleSide}),np),pd=[...Array(np)].map(()=>({x:rnd(-13,13),y:rnd(0,9),z:rnd(-9,6),v:rnd(.5,1.1),a:rnd(0,6)})),o3=new THREE.Object3D();pet.frustumCulled=false;chao.add(pet);

  /* pedacinhos (casca, poeira, confete) */
  const nq=170,ped=new THREE.InstancedMesh(new THREE.BoxGeometry(.13,.13,.13),new THREE.MeshToonMaterial({gradientMap:tons,fog:false}),nq),qd=[...Array(nq)].map(()=>({v:0}));ped.frustumCulled=false;s.add(ped);let qi=0;
  const kc=new THREE.Color();for(let i=0;i<nq;i++)ped.setColorAt(i,kc.set('#fff'));
  const explodir=(x,y,z,n,cores,f=5)=>{for(let i=0;i<n;i++){const q=qd[qi],a=rnd(0,PI*2),b=rnd(-.2,1.2);Object.assign(q,{x,y,z,vx:Math.cos(a)*rnd(.3,1)*f,vz:Math.sin(a)*rnd(.3,1)*f*.8,vy:b*f,v:rnd(.7,1.4),e:rnd(.6,1.8),r:rnd(0,6)});ped.setColorAt(qi,kc.set(cores[i%cores.length]));qi=(qi+1)%nq}ped.instanceColor.needsUpdate=true};

  /* fundo de revelação com raios girando */
  const fundo=new THREE.Mesh(new THREE.PlaneGeometry(60,60),new THREE.ShaderMaterial({fog:false,uniforms:{t:{value:0},c:{value:new THREE.Color()},k:{value:0}},
    vertexShader:'varying vec2 v;void main(){v=uv-.5;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
    fragmentShader:'varying vec2 v;uniform float t,k;uniform vec3 c;void main(){float d=length(v)*60.;if(d>k*40.)discard;float r=step(0.,sin(atan(v.y,v.x)*14.+t*.5));vec3 q=mix(c,mix(c,vec3(1.),.42),r);q=mix(vec3(1.),q,smoothstep(.8,4.2,d));gl_FragColor=vec4(q,1.);}'}));
  fundo.position.set(0,2,POUSO.z-2.3);fundo.visible=false;s.add(fundo);

  const ca=new THREE.Color(),cb=new THREE.Color(),cx=new THREE.Color();
  return{r,s,cam,chao,explodir,fundo,escreverPlaca,brilhoTex,tela,sol,
    animar(dt,t,L){
      let i=0;while(i<8&&L>=LIM[i+1])i++;const prox=LIM[Math.min(8,i+1)],ant=LIM[i],c=CAMADAS[i].ceu;ca.set(c[0]);cb.set(c[1]);
      if(i<8&&L>prox-.35){const k=(L-prox+.35)/.35*.5,d=CAMADAS[i+1].ceu;ca.lerp(cx.set(d[0]),k);cb.lerp(cx.set(d[1]),k)}
      if(i>0&&L<ant+.35){const k=(1-(L-ant)/.35)*.5,d=CAMADAS[i-1].ceu;ca.lerp(cx.set(d[0]),k);cb.lerp(cx.set(d[1]),k)}
      ceu.material.uniforms.a.value.copy(ca);ceu.material.uniforms.b.value.copy(cb);s.fog.color.copy(cb);
      chao.visible=cam.position.y<150;const y=cam.position.y;
      for(const g of grupos){g.visible=Math.abs(g.position.y-y)<95;if(g.visible&&g.gira)g.rotation.y+=g.gira*dt}
      for(const q of raios)q.visible=q.visible&&Math.sin(t*9+q.position.x*7)>-.2;
      mau.uniforms.t.value=t;estrelas.position.set(cam.position.x,y,cam.position.z);estrelas.material.opacity=prende((L-3.6)/1.5,0,1)*prende((9.35-L)/.3,0,1);estrelas.visible=estrelas.material.opacity>0;
      if(chao.visible&&y<40){for(let j=0;j<np;j++){const q=pd[j];q.y-=q.v*dt;q.x+=(Math.sin(t+q.a)*.5+.35)*dt;if(q.y<0){q.y=rnd(6,9);q.x=rnd(-14,12)}o3.position.set(q.x,q.y,q.z);o3.rotation.set(t*q.v+q.a,t+q.a,q.a);o3.scale.setScalar(1);o3.updateMatrix();pet.setMatrixAt(j,o3.matrix)}pet.instanceMatrix.needsUpdate=true}
      for(let j=0;j<nq;j++){const q=qd[j];if(q.v>0){q.v-=dt;q.vy-=13*dt;q.x+=q.vx*dt;q.y+=q.vy*dt;q.z+=q.vz*dt;if(q.y<.06&&q.y>-1){q.y=.06;q.vy*=-.4;q.vx*=.8;q.vz*=.8}q.r+=dt*6;o3.position.set(q.x,q.y,q.z);o3.rotation.set(q.r,q.r*.7,0);o3.scale.setScalar(q.e*Math.min(1,q.v*3))}else o3.scale.setScalar(0);o3.updateMatrix();ped.setMatrixAt(j,o3.matrix)}ped.instanceMatrix.needsUpdate=true;
      fundo.material.uniforms.t.value=t;
    }};
}
