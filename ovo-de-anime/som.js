/* Sons e musiquinha feitos na hora, sem arquivos de áudio. */
const Som={ctx:null,mudo:false,
  ligar(){if(this.ctx){if(this.ctx.state==='suspended')this.ctx.resume();return}try{const A=window.AudioContext||window.webkitAudioContext;this.ctx=new A();this.g=this.ctx.createGain();this.g.gain.value=this.mudo?0:.5;this.g.connect(this.ctx.destination);this.prox=this.ctx.currentTime+.2;this.n=0;this.relogio=setInterval(()=>this.musica(),120)}catch(e){this.ctx=null}},
  mudar(m){this.mudo=m;if(this.ctx)this.g.gain.value=m?0:.5},
  nota(f,d=.15,o={}){if(!this.ctx)return;const c=this.ctx,t=o.t||c.currentTime,a=c.createOscillator(),g=c.createGain();a.type=o.tipo||'square';a.frequency.setValueAtTime(f,t);if(o.ate)a.frequency.exponentialRampToValueAtTime(o.ate,t+d);g.gain.setValueAtTime(o.v||.12,t);g.gain.exponentialRampToValueAtTime(.0008,t+d);a.connect(g).connect(this.g);a.start(t);a.stop(t+d+.02)},
  ruido(d=.3,f=1200,v=.3,ate){if(!this.ctx)return;const c=this.ctx,t=c.currentTime,b=c.createBuffer(1,c.sampleRate*d,c.sampleRate),x=b.getChannelData(0);for(let i=0;i<x.length;i++)x[i]=Math.random()*2-1;const s=c.createBufferSource(),q=c.createBiquadFilter(),g=c.createGain();s.buffer=b;q.type='bandpass';q.frequency.setValueAtTime(f,t);if(ate)q.frequency.exponentialRampToValueAtTime(ate,t+d);g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.001,t+d);s.connect(q).connect(g).connect(this.g);s.start()},
  lancar(p){this.ruido(.9,400,.5,3500);this.nota(180,.7,{ate:p?1400:800,tipo:'sawtooth',v:.08})},
  camada(n){const b=440*Math.pow(1.122,n);[0,4,7].forEach((k,i)=>this.nota(b*Math.pow(2,k/12),.25,{t:this.ctx&&this.ctx.currentTime+i*.06,tipo:'triangle',v:.2}))},
  ki(k){this.nota(300+k*600,.07,{tipo:'triangle',v:.16})},
  cair(){this.nota(1500,1.0,{ate:160,tipo:'triangle',v:.14})},
  bater(){this.ruido(.45,160,1.1);this.nota(110,.35,{ate:38,tipo:'sine',v:.6})},
  trinca(){this.ruido(.1,2600,.7);this.nota(900,.06,{v:.08})},
  revelar(n){const e=[0,4,7,12,16,19,24];for(let i=0;i<3+Math.ceil(n/2);i++)this.nota(392*Math.pow(2,e[Math.min(i,6)]/12),.5,{t:this.ctx&&this.ctx.currentTime+i*.09,tipo:'triangle',v:.24})},
  moeda(){this.nota(988,.08,{v:.07});this.nota(1319,.25,{t:this.ctx&&this.ctx.currentTime+.07,v:.07})},
  comprar(){this.nota(523,.09,{ate:1046,tipo:'triangle',v:.22})},
  nao(){this.nota(190,.14,{ate:130,v:.07})},
  musica(){if(!this.ctx||this.ctx.state!=='running'||this.mudo||document.hidden){if(this.ctx)this.prox=this.ctx.currentTime+.1;return}
    const M=[0,-1,7,-1,9,7,4,-1,2,-1,4,7,4,2,0,-1, 9,-1,12,-1,14,12,9,7,4,-1,7,9,7,-1,-1,-1, 0,-1,7,-1,9,7,4,-1,2,-1,4,7,4,2,0,-1, 14,12,9,-1,12,9,7,-1,4,7,2,4,0,-1,-1,-1],X=[0,0,-3,-3,5,5,7,7];
    while(this.prox<this.ctx.currentTime+.3){const i=this.n%64,m=M[i];if(m>=0)this.nota(392*Math.pow(2,m/12),.28,{t:this.prox,tipo:'triangle',v:.075});if(i%4===0)this.nota(98*Math.pow(2,X[i>>3]/12),.24,{t:this.prox,tipo:'triangle',v:.12});if(i%4===2)this.nota(196*Math.pow(2,X[i>>3]/12),.1,{t:this.prox,tipo:'square',v:.018});this.n++;this.prox+=.155}}
};
