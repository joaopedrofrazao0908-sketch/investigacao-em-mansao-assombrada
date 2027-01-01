{
const $=i=>document.getElementById(i), app=$('app'), calmo=matchMedia('(prefers-reduced-motion:reduce)').matches;
const CHAVE='ovo-de-anime-1', PORID=Object.fromEntries(PERSONAGENS.map(p=>[p.id,p]));

/* ================= regras ================= */
const novo=()=>({v:1,grana:0,forca:0,sorte:0,ki:0,vagas:4,base:[],vistos:{},recorde:0,vida:0,desp:0,jogadas:0,mudo:false,hora:Date.now()});
let S=novo();
const BASE_RENDA=n=>Math.pow(9,n);
const MELHORIAS={
  forca:{nome:'Força',max:200,preco:n=>8*Math.pow(1.62,n),desc:()=>'Joga 30% mais alto'},
  sorte:{nome:'Sorte',max:20,preco:n=>60*Math.pow(3.4,n),desc:()=>'Mais raros e brilhantes'},
  ki:{nome:'Ki',max:15,preco:n=>40*Math.pow(3.6,n),desc:()=>'Impulso maior no voo'},
  vagas:{nome:'Vaga',max:10,preco:n=>250*Math.pow(14,n-4),desc:()=>'Mais um na base'}
};
const preco=k=>Math.ceil(MELHORIAS[k].preco(S[k]));
const poder=()=>40*Math.pow(1.3,S.forca)*Math.pow(2,S.desp);
const kiMax=()=>.4+.12*S.ki;
const camadaDe=m=>{let i=0;while(i<8&&m>=CAMADAS[i+1].min)i++;return i};
const renda=b=>{const p=PORID[b.id];return BASE_RENDA(p.c)*p.rende*(b.s?4:1)*(1+S.desp)};
const rendaTotal=()=>S.base.reduce((a,b)=>a+renda(b),0);
const venda=b=>Math.ceil(renda(b)*20);
const forcaDoToque=h=>h>=.87?1.5:.3+.8*h;          /* h: 0 embaixo, 1 no topo */
function sortear(c,r=Math.random){const w=[70,24+3*S.sorte,6+1.6*S.sorte];let x=r()*(w[0]+w[1]+w[2]),i=0;while(x>w[i])x-=w[i++];
  return{id:PERSONAGENS[c*3+i].id,s:r()<.04+.012*S.sorte}}
const metaDespertar=()=>Math.min(8,3+S.desp);
const un=[[1e33,'dec'],[1e30,'non'],[1e27,'oct'],[1e24,'sep'],[1e21,'sex'],[1e18,'qui'],[1e15,'qua'],[1e12,'tri'],[1e9,'bi'],[1e6,'mi'],[1e3,'mil']];
const num=v=>{for(const[q,s]of un)if(v>=q){const x=v/q;return(x>=100?Math.floor(x):Math.floor(x*10)/10).toLocaleString('pt-BR')+' '+s}return Math.floor(v).toLocaleString('pt-BR')};
const yen=v=>'¥ '+num(v);
const dist=m=>m<1000?Math.round(m)+' m':m<1e5?(Math.floor(m/100)/10).toLocaleString('pt-BR')+' km':m<1e9?Math.round(m/1000).toLocaleString('pt-BR')+' km':num(m/1000)+' km';

/* ================= salvar ================= */
const limpar=d=>{const n=Object.assign(novo(),d);n.base=(n.base||[]).filter(b=>PORID[b.id]);return n};
function salvar(){S.hora=Date.now();try{localStorage.setItem(CHAVE,JSON.stringify(S))}catch(e){}}
function carregar(){try{const d=JSON.parse(localStorage.getItem(CHAVE));if(d&&d.v===1){S=limpar(d);return true}}catch(e){}return false}

/* ================= cena ================= */
const W=criarMundo($('c')),{cam,s:cena}=W, ovo=criarOvo();cena.add(ovo);
const COR_HEROI=['#2b2338','#1fc7a0','#9a5bff','#ff6fa8','#3b62e8','#ff8a4c','#e9f0ff'];
let heroi;
function fazerHeroi(){if(heroi){cena.remove(heroi);heroi.descartar()}heroi=criarPersonagem({cab:COR_HEROI[S.desp%COR_HEROI.length],olho:'#2b7bd6',roupa:'#2f6fe0',baixo:'#26304f',hair:'espetado',extras:['cachecol','botoes'],ac:'#ef4130',boca:'aberta'},{bracos:true});cena.add(heroi)}
const sprite=(op=1)=>{const m=new THREE.Sprite(new THREE.SpriteMaterial({map:W.brilhoTex,transparent:true,opacity:op,depthWrite:false,blending:THREE.AdditiveBlending,fog:false}));cena.add(m);return m};
const aura=sprite(0),aura2=sprite(0);aura2.material.color.set('#fff');
const aneis=[0,1,2].map(()=>{const m=new THREE.Mesh(new THREE.TorusGeometry(1,.06,6,40),new THREE.MeshBasicMaterial({transparent:true,fog:false}));m.visible=false;m.t=9;cena.add(m);return m});let ani=0;
function anel(cor,y,z,deitado){const a=aneis[ani++%3];a.material.color.set(cor);a.position.set(0,y,z);a.rotation.x=deitado?PI/2:PI/2-.5;a.t=0;a.visible=true}

/* personagens da base */
/* celular em pé: fila que entra pelo portal; tela larga: leque aberto */
let emPe=false;
const lugar=i=>{const q=i%2?1:-1,f=i>>1;return emPe?new V3(q*(1.95+f*.24),0,-1.3-f*1.75):new V3(q*(2.8+f*1.62),0,-.2-f*1.15)};
const vagas=[...Array(10)].map((_,i)=>{const M=new Molde(.03);M.tubo(.82,.92,.28,'#efe8dc',0,.14,0,{l:16}).tubo(.66,.66,.06,'#ff9fc2',0,.3,0,{l:16,t:false});const g=M.malha();g.scale.setScalar(.95);cena.add(g);return{g,chave:'',m:null,l:null}});
function etiqueta(t,cor){const x=W.tela(256,72,g=>{g.font='800 38px Texto,sans-serif';const w=Math.min(250,g.measureText(t).width+34);g.fillStyle='#1b1420';g.beginPath();g.rect((256-w)/2,6,w,60);g.fill();g.fillStyle=cor;g.fillRect((256-w)/2+5,11,w-10,50);g.fillStyle='#1b1420';g.textAlign='center';g.textBaseline='middle';g.fillText(t,128,38,w-20)});const m=new THREE.Sprite(new THREE.SpriteMaterial({map:x,transparent:true,fog:false}));m.scale.set(1.75,.49,1);return m}
function arrumarBase(){vagas.forEach((v,i)=>{v.g.visible=i<S.vagas;v.g.position.copy(lugar(i));const b=S.base[i],k=b?b.id+b.s+S.desp+emPe:'';if(k===v.chave)return;v.chave=k;
  if(v.m){cena.remove(v.m,v.l);v.m.descartar();v.l.material.map.dispose();v.l.material.dispose();v.m=v.l=null}
  if(b){const p=PORID[b.id];v.m=criarPersonagem(p,{brilho:b.s});v.m.scale.setScalar(.72);v.m.position.copy(lugar(i)).y=.3;v.m.rotation.y=-Math.sign(v.m.position.x)*(emPe?.2:.38);v.l=etiqueta(yen(renda(b))+'/s',b.s?'#ffe27a':'#fffdf7');v.l.position.copy(lugar(i)).y=2.95;cena.add(v.m,v.l)}})}

/* ================= tela ================= */
const fx=$('linhas'),fg=fx.getContext('2d');let LW=0,LH=0;
function medir(){const w=app.clientWidth||1,h=app.clientHeight||1;if(w===LW&&h===LH)return;LW=w;LH=h;W.r.setPixelRatio(Math.min(devicePixelRatio||1,2));W.r.setSize(w,h,false);cam.aspect=w/h;cam.updateProjectionMatrix();fx.width=w;fx.height=h;if(emPe!==w<h){emPe=w<h;if(heroi)arrumarBase()}}
new ResizeObserver(medir).observe(app);

const bBarra={};
for(const k in MELHORIAS){const b=document.createElement('button');b.id='m-'+k;b.innerHTML='<span class="n"></span><span class="d"></span><span class="l"></span><span class="p"></span>';b.onclick=()=>comprar(k);$('barra').append(b);bBarra[k]=b}
const poeT=(e,t)=>{if(e.textContent!==t)e.textContent=t};
function pintarBarra(){for(const k in MELHORIAS){const m=MELHORIAS[k],b=bBarra[k],c=b.children,cheio=S[k]>=m.max;poeT(c[0],m.nome);poeT(c[1],m.desc());poeT(c[2],k==='vagas'?S[k]+' de 10':'Nível '+(S[k]+1));poeT(c[3],cheio?'Máximo':yen(preco(k)));b.classList.toggle('pode',!cheio&&S.grana>=preco(k))}}
function pintarTopo(){poeT($('grana'),yen(S.grana));const r=rendaTotal();poeT($('renda'),r?'+'+yen(r)+'/s':'');poeT($('nCol'),Object.keys(S.vistos).length+'/27')}
function comprar(k){Som.ligar();const p=preco(k);if(S[k]>=MELHORIAS[k].max)return;if(S.grana<p){Som.nao();avisar('Faltam '+yen(Math.ceil(p-S.grana))+' para melhorar '+MELHORIAS[k].nome.toLowerCase());return}
  S.grana-=p;S[k]++;Som.comprar();if(k==='vagas')arrumarBase();W.explodir(0,1.5,.6,10,['#ffc531','#fff'],3);pintarBarra();pintarTopo();salvar()}
let tAviso;function avisar(t,ms=2400){$('aviso').firstElementChild.textContent=t;$('aviso').classList.add('on');clearTimeout(tAviso);tAviso=setTimeout(()=>$('aviso').classList.remove('on'),ms)}
function gritar(t,cor='#fff'){const g=$('grito');g.textContent=t;g.style.color=cor;g.classList.remove('on');void g.offsetWidth;g.classList.add('on')}
let clarao=0,tremor=0;
const trilha=$('trilha'),pos=L=>prende(L/10,0,1)*100+'%';trilha.innerHTML=CAMADAS.map((c,i)=>`<i style="bottom:${pos(LIM[i])};background:${c.cor}"></i>`).join('')+'<b id="tOvo"></b>';

/* ================= partida ================= */
let fase='pronto',ft=0,voo=null,nasceu=null,modelo=null,medT=0,medH=0,visL=0;
const mudar=f=>{fase=f;ft=0;app.dataset.fase=f};
const dicas=()=>S.jogadas===0?'Toque na tela quando a barrinha chegar no arco-íris!':S.forca===0&&S.grana>=preco('forca')?'Você já pode comprar Força aqui embaixo!':S.jogadas<4?'Quanto mais alto o ovo vai, mais raro é o personagem.':S.vida>=CAMADAS[metaDespertar()].min?'Você já pode Despertar e ganhar mais poder!':'';
function prontoJogar(){mudar('pronto');medT=0;ovo.visible=true;ovo.pintar(0);ovo.rotation.set(0,0,0);ovo.scale.setScalar(1);const d=dicas();$('dica').hidden=!d;$('dicaT').textContent=d;pintarBarra();pintarTopo()}
function lancar(h){const f=forcaDoToque(h),perf=h>=.87;S.jogadas++;voo={m:poder()*f*rnd(.94,1.06),perf,ki:0,cam:0,L:0,alt:0};voo.dur=2+nivelDe(voo.m)*.5;
  mudar('preparo');if(perf){gritar('PERFEITO!','#ffe04a');clarao=.9}else gritar(h>.6?'Boa!':h>.3?'Foi!':'Fraquinho...');Som.lancar(perf)}
function toque(){
  Som.ligar();
  if(fase==='pronto')lancar(medH);
  else if(fase==='voo'&&ft<voo.dur*.8){voo.ki=Math.min(1,voo.ki+.085);Som.ki(voo.ki)}
  else if(fase==='chocar'&&ft>.35)rachar();
}
function rachar(){voo.r=(voo.r||0)+1;voo.auto=0;Som.trinca();tremor=.25;W.explodir(0,1.2,POUSO.z+.5,14,CAMADAS[voo.cam].ovo,4);if(voo.r>=3)nascer()}
function pousar(){mudar('chocar');$('kiT').textContent='Toque para quebrar!';ovo.position.set(0,.95,POUSO.z);ovo.rotation.set(0,0,0);Som.bater();tremor=.7;clarao=.35;anel('#ffffff',.15,POUSO.z,true);W.explodir(0,.2,POUSO.z,34,['#4cc92e','#fff','#8a5a44'],6);gritar('CRACK!');voo.auto=0}
function nascer(){
  const c=voo.cam;nasceu=sortear(c);const p=PORID[nasceu.id],v=S.vistos[p.id]||(S.vistos[p.id]={n:0,s:0}),inedito=!v.n||(nasceu.s&&!v.s);v.n++;if(nasceu.s)v.s++;
  const premio=Math.ceil(BASE_RENDA(c)*(voo.perf?8:5)*(1+S.desp));S.grana+=premio;
  ovo.visible=false;modelo=criarPersonagem(p,{brilho:nasceu.s});modelo.position.copy(POUSO);modelo.scale.setScalar(.01);cena.add(modelo);
  W.fundo.material.uniforms.c.value.set(nasceu.s?'#ffb400':CAMADAS[c].cor);W.fundo.material.uniforms.k.value=0;W.fundo.visible=true;
  W.explodir(0,1.3,POUSO.z,70,[...CAMADAS[c].ovo,CAMADAS[c].cor,'#ffc531'],8);clarao=1;tremor=.4;Som.revelar(c);mudar('nascer');
  $('rar').textContent=CAMADAS[c].raridade+(nasceu.s?' brilhante':'');$('rar').style.background=nasceu.s?'#ffc531':CAMADAS[c].cor;$('novo').hidden=!inedito;
  $('nome').textContent=p.nome;$('tit').textContent=p.titulo;$('frase').textContent=p.frase;$('rend').textContent='Rende '+yen(renda(nasceu))+' por segundo';
  const cheia=S.base.length>=S.vagas,pior=piorDaBase();$('bLevar').textContent=cheia?'Trocar por '+PORID[S.base[pior].id].nome:'Levar pra base';
  $('bVender').textContent='Vender: '+yen(venda(nasceu));const fraco=cheia&&renda(S.base[pior])>=renda(nasceu);$('bLevar').classList.toggle('ok',!fraco);$('bVender').classList.toggle('ok',fraco);
  salvar();avisar('Prêmio do voo: '+yen(premio));
}
const piorDaBase=()=>S.base.reduce((m,b,i)=>renda(b)<renda(S.base[m])?i:m,0);
function decidir(levar){if(fase!=='carta')return;
  if(!levar)S.grana+=venda(nasceu);
  else if(S.base.length<S.vagas)S.base.push(nasceu);
  else{const i=piorDaBase();S.grana+=venda(S.base[i]);S.base[i]=nasceu}
  Som.moeda();cena.remove(modelo);modelo.descartar();modelo=null;nasceu=null;W.fundo.visible=false;arrumarBase();prontoJogar();salvar()}
$('bLevar').onclick=()=>decidir(true);$('bVender').onclick=()=>decidir(false);

/* ================= janelas ================= */
const fotos={};let estudio;
function foto(p,cb){if(fotos[p.id])return cb(fotos[p.id]);
  if(!estudio){const r=new THREE.WebGLRenderer({antialias:true,alpha:true,preserveDrawingBuffer:true});r.setSize(200,200,false);const s=new THREE.Scene();s.add(new THREE.HemisphereLight(0xffffff,0xffd9e6,.45));const l=new THREE.DirectionalLight(0xffffff,.72);l.position.set(3,6,7);s.add(l);const c=new THREE.PerspectiveCamera(30,1,.1,50);c.position.set(0,2,7.2);c.lookAt(0,1.68,0);estudio={r,s,c}}
  const m=criarPersonagem(p);m.rotation.y=-.25;estudio.s.add(m);estudio.r.render(estudio.s,estudio.c);fotos[p.id]=estudio.r.domElement.toDataURL();estudio.s.remove(m);m.descartar();cb(fotos[p.id])}
function fotografar(){const l=[...$('corpo').querySelectorAll('img[data-id]')];(function um(){const i=l.shift();if(!i||$('modal').hidden){if(estudio&&Object.keys(fotos).length>26){estudio.r.dispose();estudio.r.forceContextLoss();estudio=null}return}foto(PORID[i.dataset.id],u=>i.src=u);setTimeout(um,fotos.length?0:8)})()}
const vazio='data:image/gif;base64,R0lGODlhAQABAAAAACH5BAEKAAEALAAAAAABAAEAAAICTAEAOw==';
let volta;
function abrir(t,html){if(fase!=='pronto')return;Som.ligar();volta=document.activeElement;$('mT').textContent=t;$('corpo').innerHTML=html;$('modal').hidden=false;$('corpo').scrollTop=0;$('fechar').focus();fotografar()}
function fechar(){$('modal').hidden=true;volta&&volta.focus&&volta.focus();pintarBarra();pintarTopo()}
$('fechar').onclick=fechar;$('modal').onclick=e=>{if(e.target===$('modal'))fechar()};
$('bCol').onclick=()=>abrir('Coleção '+Object.keys(S.vistos).length+'/27',CAMADAS.map((c,i)=>`<h3>${c.nome} <span class="sel" style="background:${c.cor};font:800 14px Texto,sans-serif">${c.raridade}</span></h3><div class="g" style="--c:${c.cor}">`+PERSONAGENS.slice(i*3,i*3+3).map(p=>{const v=S.vistos[p.id];return`<figure class="${v?'':'oculto'}"><div class="foto"><img class="foto" data-id="${p.id}" src="${vazio}" alt="${v?p.nome:'Ainda não descoberto'}"></div><figcaption>${v?p.nome:'???'}<small>${v?p.titulo:'A partir de '+dist(c.min)}</small></figcaption>${v&&v.s?'<span class="br">Brilhante</span>':''}</figure>`}).join('')+'</div>').join(''));
function abrirBase(){abrir('Sua base '+S.base.length+'/'+S.vagas,S.base.length?S.base.map((b,i)=>({b,i})).sort((a,b)=>renda(b.b)-renda(a.b)).map(({b,i})=>{const p=PORID[b.id];return`<div class="li" style="--c:${CAMADAS[p.c].cor}"><img data-id="${p.id}" src="${vazio}" alt=""><div>${p.nome}${b.s?' <span class="sel" style="background:#ffc531;padding:0 6px">Brilhante</span>':''}<small>${yen(renda(b))} por segundo</small></div><button data-v="${i}">Vender<br>${yen(venda(b))}</button></div>`}).join(''):'<p class="desp">Sua base está vazia. Jogue um ovo e leve quem nascer para começar a ganhar dinheiro.</p>')}
$('bBase').onclick=abrirBase;
$('corpo').onclick=e=>{const b=e.target.closest('button');if(!b)return;if(b.dataset.v){const[x]=S.base.splice(+b.dataset.v,1);S.grana+=venda(x);Som.moeda();arrumarBase();salvar();abrirBase()}else if(b.id==='despertar')despertar()};
$('bDesp').onclick=()=>{const c=CAMADAS[metaDespertar()],pode=S.vida>=c.min;abrir('Despertar',`<div class="desp"><p>Como todo herói de anime, você pode despertar um poder novo.</p><div class="t">Renda ${S.desp+2}x e o dobro de força</div><p>Seu dinheiro, Força, Sorte e Ki voltam para o começo. Você fica com a base, as vagas e a coleção, e seu cabelo muda de cor.</p><p>${pode?'Você já pode despertar!':`Para despertar, jogue um ovo até <b>${c.nome}</b> (${dist(c.min)}). Seu melhor voo desde o último despertar: ${dist(S.vida)}.`}</p>${pode?'<button id="despertar" class="ok">Despertar agora</button>':''}</div>`)};
function despertar(){if(S.vida<CAMADAS[metaDespertar()].min)return;S.desp++;Object.assign(S,{grana:0,forca:0,sorte:0,ki:0,vida:0});fechar();fazerHeroi();arrumarBase();clarao=1;tremor=.8;anel('#ffc531',.2,0,true);anel(COR_HEROI[S.desp%7],1.4,0,true);W.explodir(0,1.5,0,90,['#ffc531','#fff',COR_HEROI[S.desp%7]],9);gritar('DESPERTOU!','#ffe04a');Som.revelar(8);prontoJogar();salvar()}
const pintarSom=()=>{$('som').setAttribute('aria-pressed',S.mudo);$('som').setAttribute('aria-label',S.mudo?'Ligar som':'Desligar som');Som.mudar(S.mudo)};
$('som').onclick=()=>{S.mudo=!S.mudo;Som.ligar();pintarSom();salvar()};

$('c').addEventListener('pointerdown',e=>{e.preventDefault();toque()});
addEventListener('keydown',e=>{if(!$('modal').hidden){if(e.key==='Escape')fechar();return}if((e.key===' '||e.key==='Enter')&&!e.repeat&&!(e.target.closest&&e.target.closest('button'))){e.preventDefault();toque()}});

/* ================= animação ================= */
const cp=new V3(0,3,14),ca=new V3(0,2,0),alvoP=new V3(),alvoA=new V3();let ox=0,oy=0;
function linhas(f,cor='255,255,255'){fg.clearRect(0,0,LW,LH);if(f<=.02||calmo)return;const cx=LW/2,cy=LH*.48,R=Math.hypot(LW,LH)*.6,n=34;fg.fillStyle=`rgba(${cor},${Math.min(.8,f)})`;for(let i=0;i<n;i++){const a=Math.random()*PI*2,l=R*rnd(.5,.85),e=rnd(.006,.022);fg.beginPath();fg.moveTo(cx+Math.cos(a)*l,cy+Math.sin(a)*l);fg.lineTo(cx+Math.cos(a-e)*R*1.1,cy+Math.sin(a-e)*R*1.1);fg.lineTo(cx+Math.cos(a+e)*R*1.1,cy+Math.sin(a+e)*R*1.1);fg.fill()}}
function bracos(v){heroi.bracoE.rotation.x=heroi.bracoD.rotation.x=v}
function passo(dt,t){
  ft+=dt;let vel=0,segue=7,vx=0,vy=0,L=0;const larg=LW/LH,pe=larg<1;
  S.grana+=rendaTotal()*dt;
  heroi.position.y=Math.abs(Math.sin(t*2.6))*.05;
  /* câmera padrão: herói de frente com o ovo */
  const D=pe?prende(9.6/larg*.62,11.5,15):9.8;alvoP.set(0,pe?4.1:3.2,D);alvoA.set(0,pe?2.35:2.15,0);vy=pe?.03:.09;
  if(fase==='pronto'){
    medT+=dt;const p=1.7,x=(medT%p)/p;medH=x<.5?x*2:2-x*2;$('marca').style.top=(1-medH)*96+2+'%';
    bracos(-1.15);heroi.bracoE.rotation.z=-.28;heroi.bracoD.rotation.z=.28;ovo.position.set(0,.86+heroi.position.y,.95);ovo.scale.setScalar(.66);ovo.rotation.z=Math.sin(t*2)*.05;
  }else if(fase==='preparo'){
    const k=Math.min(1,ft/.42);bracos(-1.25+(k<.5?k*1.2:.6-(k-.5)*4.9));heroi.scale.y=k<.5?1-k*.24:.88+(k-.5)*.3;ovo.position.y=k<.5?.86-k*.4:.66+(k-.5)*4.6;ovo.position.z=.95-(k>.5?(k-.5)*1.2:0);
    if(k>=1){heroi.scale.y=1;mudar('voo');$('kiT').textContent='Toque rápido: KI!';voo.y0=ovo.position.y;$('ki').style.width=0;poeT($('cam'),CAMADAS[0].nome);if(!voo.perf)tremor=.2;anel('#ffffff',3,0,true)}
  }else if(fase==='voo'||fase==='topo'){
    bracos(-3.0);const m=voo.m*(1+kiMax()*voo.ki);voo.alvo=(voo.alvo||nivelDe(voo.m))+(nivelDe(m)-(voo.alvo||nivelDe(voo.m)))*Math.min(1,dt*5);
    const p=fase==='topo'?1:Math.min(1,ft/voo.dur);L=voo.alvo*(1-Math.pow(1-p,2.1));if(fase==='topo')L=nivelDe(voo.fim);vel=(1-p);voo.L=L;
    voo.alt=fase==='topo'?voo.fim:Math.pow(10,L)-1;ovo.position.set(Math.sin(t*2.3)*.5*Math.min(1,ft),voo.y0*(1-Math.min(1,L))+yDe(L)+1,.4);ovo.scale.setScalar(1);ovo.rotation.set(Math.sin(t*5)*.12,Math.sin(t*1.7)*.35,Math.sin(t*6)*.16*(.3+vel));
    const c=camadaDe(voo.alt);if(c>voo.cam){voo.cam=c;ovo.pintar(c);clarao=.45;anel(CAMADAS[c].cor,ovo.position.y,.4);W.explodir(0,ovo.position.y,.4,26,CAMADAS[c].ovo,7);Som.camada(c);poeT($('cam'),CAMADAS[c].nome)}
    poeT($('alt'),dist(voo.alt));$('ki').style.width=voo.ki*100+'%';$('tOvo').style.bottom=pos(L);
    alvoP.set(0,ovo.position.y-1.1,pe?13.5:11);alvoA.set(0,ovo.position.y+(pe?.35:.95),0);segue=fase==='topo'?7:16;
    if(fase==='voo'&&p>=1){voo.fim=m;const rec=m>S.recorde;S.recorde=Math.max(S.recorde,m);S.vida=Math.max(S.vida,m);mudar('topo');
      const cf=camadaDe(m);if(cf>voo.cam){voo.cam=cf;ovo.pintar(cf);Som.camada(cf)}poeT($('cam'),CAMADAS[voo.cam].nome);gritar(rec&&S.jogadas>1?'RECORDE!':'Chegou!',rec?'#ffe04a':'#fff');placa()}
    if(fase==='topo'&&ft>1.25){mudar('queda');Som.cair();voo.yT=ovo.position.y;voo.Lt=L}
  }else if(fase==='queda'){
    const p=Math.min(1,ft/1.15),k=p*p;L=voo.Lt*(1-k);vel=.4+k;const y=voo.yT+(.95-voo.yT)*k;ovo.position.set(0,y,POUSO.z*Math.min(1,p*1.5));ovo.rotation.set(t*7,0,t*3);
    alvoP.set(0,Math.max(2.1,y-.4),POUSO.z+(pe?11.5:8.5));alvoA.set(0,Math.max(1.4,y),POUSO.z);segue=40;bracos(-.2);if(p>=1)pousar();
  }else if(fase==='chocar'){
    const q=Math.max(0,1-ft*2.2);ovo.scale.set(1+q*.28*Math.cos(ft*18),1-q*.32*Math.cos(ft*18),1+q*.28*Math.cos(ft*18));ovo.rotation.z=Math.sin(t*(16+(voo.r||0)*9))*(.04+(voo.r||0)*.05);voo.auto+=dt;if(voo.auto>1.35)rachar();
    alvoP.set(0,2.2,POUSO.z+(pe?9:6.6));alvoA.set(0,1.15,POUSO.z);segue=9;
  }
  if(fase==='nascer'||fase==='carta'){
    const k=Math.min(1,ft/.55),e=fase==='carta'?1:1-Math.pow(1-k,3)*Math.cos(k*9);modelo.scale.setScalar(Math.max(.01,e));modelo.rotation.y=fase==='nascer'?(1-Math.min(1,ft/.8))*7:Math.sin(t*1.3)*.28;modelo.position.y=Math.abs(Math.sin(t*3.2))*.1;
    const u=W.fundo.material.uniforms;u.k.value=Math.min(1,u.k.value+dt*2.4);alvoP.set(0,2.1,POUSO.z+(pe?9.2:7.6));alvoA.set(0,1.6,POUSO.z);segue=8;if(pe)vy=.17;else vx=.17;
    if(fase==='nascer'&&ft>.95)mudar('carta');
  }
  const k=1-Math.exp(-segue*dt);cp.lerp(alvoP,k);ca.lerp(alvoA,k);
  /* no voo a câmera fica presa ao ovo (só um pouquinho atrasada), senão ele sai da tela */
  if(fase==='voo'||fase==='topo'||fase==='queda'){const e=fase==='voo'?prende(ft/.5,0,1):1,a=fase==='voo'?-vel*1.1:fase==='queda'?vel*.7:0;cp.y+=(alvoP.y+a-cp.y)*e;ca.y+=(alvoA.y+a-ca.y)*e}
tremor=Math.max(0,tremor-dt*1.5);const tr=calmo?0:tremor*tremor*.9+(fase==='voo'?vel*.05:0);
  cam.position.set(cp.x+rnd(-tr,tr),Math.max(.6,cp.y+rnd(-tr,tr)),cp.z);cam.lookAt(ca);const v=1-Math.exp(-6*dt);ox+=(vx-ox)*v;oy+=(vy-oy)*v;cam.setViewOffset(LW,LH,ox*LW,oy*LH,LW,LH);
  /* efeitos */
  const ki=fase==='voo'?voo.ki:fase==='topo'?voo.ki*.6:0;aura.position.copy(ovo.position);aura.position.z-=.3;aura2.position.copy(aura.position);aura.material.opacity=ki*.9+(fase==='voo'&&voo.perf?.35:0);aura.material.color.set(CAMADAS[voo?voo.cam:0].cor);aura.scale.set(5.5+ki*2+Math.sin(t*30)*.3,7+ki*3+Math.sin(t*37)*.5,1);aura2.material.opacity=ki*.7;aura2.scale.setScalar(4+Math.sin(t*41)*.3);
  for(const a of aneis)if(a.visible){a.t+=dt*1.8;a.scale.setScalar(1+a.t*6);a.material.opacity=1-a.t;if(a.t>=1)a.visible=false}
  vagas.forEach((v,i)=>{if(v.m){const h=Math.sin(t*3+i*1.7);v.m.position.y=.3+Math.max(0,h)*.13;v.m.rotation.z=Math.sin(t*1.5+i)*.03}const ve=cp.y<60;if(v.l)v.l.visible=ve});
  clarao=Math.max(0,clarao-dt*3);$('clarao').style.opacity=calmo?clarao*.25:clarao;
  linhas(fase==='voo'?vel*.55+ki*.2:fase==='queda'?vel*.5:0,voo&&voo.cam===8?'255,90,160':'255,255,255');
  visL=fase==='voo'||fase==='topo'||fase==='queda'?L:0;W.animar(dt,t,visL);
}
function placa(){W.escreverPlaca('Ovo de Anime',S.recorde?'Recorde: '+dist(S.recorde):'Jogue até o espaço!')}
let ant=0,relogio=0,tPinta=0;
function quadro(n){const dt=Math.min(.05,(n-ant)/1000||0);ant=n;relogio+=dt;medir();passo(dt,relogio);W.r.render(cena,cam);if((tPinta+=dt)>.15){tPinta=0;pintarTopo();if(fase==='pronto')pintarBarra()}requestAnimationFrame(quadro)}
function iniciar(){fazerHeroi();arrumarBase();placa();pintarSom();prontoJogar()}
function ausente(antes){const s=Math.min(7200,(Date.now()-antes)/1000),g=rendaTotal()*s*.5;if(s>60&&g>=1){S.grana+=g;avisar('Enquanto você estava fora, a base rendeu '+yen(g)+'!',5000)}}
setInterval(salvar,5000);
document.addEventListener('visibilitychange',()=>{if(document.hidden)salvar();else if(S.hora){ausente(S.hora);S.hora=Date.now()}});
const tinha=carregar();medir();iniciar();if(tinha)ausente(S.hora);requestAnimationFrame(quadro);
if(document.fonts)Promise.all([document.fonts.load('20px Titulo'),document.fonts.load('800 20px Texto')]).then(()=>{placa();vagas.forEach(v=>v.chave+='*');arrumarBase()}).catch(()=>{});
/* quando a página publicada recebe uma versão nova, o progresso continua */
const hot=window.claude&&window.claude.hot;if(hot&&hot.snapshot)hot.snapshot(()=>({S}));
if(!tinha&&hot&&hot.ready)hot.ready(d=>{if(d&&d.S&&fase==='pronto'&&!S.jogadas){S=limpar(d.S);iniciar()}});
window.jogo={get S(){return S},set S(v){S=limpar(v);iniciar()},get fase(){return fase},get voo(){return voo},lancar,toque,decidir,nascer,sortear,preco,poder,kiMax,renda,rendaTotal,venda,camadaDe,BASE_RENDA,MELHORIAS,nivelDe,passo,W,cena,cam,estado(){return{fase,ft}}};
}
