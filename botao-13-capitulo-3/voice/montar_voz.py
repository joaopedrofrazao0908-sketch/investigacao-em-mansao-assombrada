# Monta voice/final/*.wav + lines.js. Usa a ElevenLabs (voice/eleven/<quem>.mp3 + .json com os tempos
# de cada palavra) quando existe; senao cai na voz provisoria (voice/kokoro).
import json,re,os,numpy as np,soundfile as sf,librosa
H=os.path.dirname(os.path.abspath(__file__)); os.makedirs(H+'/final',exist_ok=True)
K={l['id']:l for l in json.loads(re.search(r'const L=(\[.*?\]);const X',open(H+'/lines-kokoro.js').read(),re.S)[1])}
EL={}
for who in('nina','zelador','dupla'):
    f=f'{H}/eleven/{who}'
    if os.path.exists(f+'.mp3') and os.path.exists(f+'.json'):
        EL[who]=dict(a=librosa.load(f+'.mp3',sr=48000)[0],w=[w for w in json.load(open(f+'.json')) if not re.search(r'[\[\]]',w[0])],k=0)
        # marcas de direcao ("[whispers]") ja foram tiradas do json
def vale(a,t0,t1): # ponto mais silencioso entre duas falas
    t0=max(0,t0); q=range(int(t0*100),max(int(t0*100)+1,int(t1*100))); return min(q,key=lambda i:float(np.mean(a[i*480:i*480+960]**2)) if i*480<len(a) else 0)/100
PIT={'dupla':1.12}; t=.2; out=[]; norm=lambda s:re.sub(r'[^\wà-ú]','',s.lower())
for id,who,text,gap in json.load(open(H+'/lines.json')):
    toks=re.findall(r'\{[^}]*\}\S*|\S+',text)
    disp=[];n=[];sp=[]
    for q in toks:
        m=re.match(r'\{(.*)\|(.*)\}(\S*)',q); disp.append(m[1]+m[3] if m else q); s=(m[2] if m else q).split(); n.append(len(s)); sp+=s
    if who in EL:
        e=EL[who]; ws=e['w'][e['k']:e['k']+len(sp)]; prev=e['w'][e['k']-1][2] if e['k'] else 0; e['k']+=len(sp); nxt=e['w'][e['k']][1] if e['k']<len(e['w']) else len(e['a'])/48000
        bad=[(a[0],b) for a,b in zip(ws,sp) if norm(a[0])!=norm(b)]
        if bad: print('  confira',id,bad)
        s0=vale(e['a'],(ws[0][1]+prev)/2-.15 if e['k']>len(sp) else 0,ws[0][1]+.02) if e['k']>len(sp) else 0; s1=vale(e['a'],ws[-1][2]-.12,nxt+.02); x=e['a'][int(s0*48000):int(s1*48000)].copy(); p=PIT.get(who,1)
        W=[];k=0
        for d,c in zip(disp,n): W.append([d,ws[k][1],ws[k+c-1][2]]); k+=c
    else:
        x=sf.read(f'{H}/kokoro/{id}.wav')[0]; p=1; s0=K[id]['t0']; W=K[id]['words']
    lo=np.abs(x)>.006; i0=max(0,int(np.argmax(lo))-960); i1=min(len(x),len(x)-int(np.argmax(lo[::-1]))+2400); x=x[i0:i1]; s0+=i0/48000
    if p!=1: x=librosa.resample(x,orig_sr=int(48000*p),target_sr=48000)
    f=np.linspace(0,1,480); x[:480]*=f; x[-480:]*=f[::-1]
    x*=.17/np.sqrt(np.mean(x[np.abs(x)>.02]**2)); pk=np.abs(x).max(); x=x if pk<.95 else np.tanh(x/.95)*.95
    d=len(x)/48000; sf.write(f'{H}/final/{id}.wav',x,48000,subtype='FLOAT')
    ws=[[w,round(t+min(d,max(0,(a-s0)/p)),3),round(t+min(d,(b-s0)/p),3)] for w,a,b in W]
    env=[round(float(np.sqrt(np.mean(x[k*1600:(k+1)*1600]**2))),3) for k in range(int(np.ceil(len(x)/1600)))]
    out.append(dict(id=id,who=who,t0=round(t,3),t1=round(t+d,3),words=ws,env=env)); print(id,'eleven' if who in EL else 'provisoria',f'{t:.2f}-{t+d:.2f}'); t+=d+gap
open(H+'/lines.js','w').write('(function(){const L='+json.dumps(out,ensure_ascii=False)+f';const X={{lines:L,end:{t:.3f}}};if(typeof module!=="undefined"&&module.exports)module.exports=X;else globalThis.VOZ=X;}})();'); print('END',round(t,2))
