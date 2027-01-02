# Narração offline: Kokoro (Apache 2.0) + tempo real de cada palavra -> voice/*.wav + lines.js
import json,re,sys,numpy as np,onnx,onnxruntime as ort,soundfile as sf,librosa,os
from piper_tts.phonemize_espeak import EspeakPhonemizer
K=sys.argv[1]; here=os.path.dirname(os.path.abspath(__file__))
m=onnx.load(K+'/model.onnx')
m.graph.output.append(onnx.helper.make_tensor_value_info('/Round_output_0',onnx.TensorProto.FLOAT,None))
S=ort.InferenceSession(m.SerializeToString())
tok={}
for l in open(K+'/tokens.txt',encoding='utf8'):
    a=l.rstrip('\n').rsplit(' ',1); tok[a[0]]=int(a[1])
V=np.fromfile(K+'/voices.bin',dtype=np.float32).reshape(-1,510,256)
P=EspeakPhonemizer()
# sid, pitch, speed
WHO={'nina':(42,1.16,1.0),'sindica':(42,0.97,1.0),'zelador':(43,0.95,1.0),'dupla':(42,1.27,0.85),'voz':(43,0.72,0.85)}
t0=0.2; out=[]; os.makedirs(here+'/kokoro',exist_ok=True)
for id,who,text,gap in json.load(open(here+'/lines.json')):
    sid,pit,spd=WHO[who]
    toks=re.findall(r'\{[^}]*\}\S*|\S+',text); disp=[];spoken=[]
    for w in toks:
        q=re.match(r'\{(.*)\|(.*)\}(\S*)',w)
        d,s=(q[1]+q[3],q[2]+q[3]) if q else (w,w)
        disp.append(d);spoken.append(s)
    # fonemas por palavra (com o contexto da frase quando a contagem bate)
    ph=' '.join(''.join(x) for x in P.phonemize('pt-br',' '.join(spoken)))
    ph=ph.replace('dʒ','ʤ').replace('tʃ','ʧ'); ph=' '.join(ph.split()); groups=ph.split(' ')
    n=[len(s.split()) for s in spoken]
    if len(groups)!=sum(n):
        ph=' '.join(''.join(''.join(x) for x in P.phonemize('pt-br',s)) for s in spoken).replace('dʒ','ʤ').replace('tʃ','ʧ'); groups=ph.split(' ')
        print('  fallback',id,len(groups),sum(n))
        n=[len(''.join(''.join(x) for x in P.phonemize('pt-br',s)).split(' ')) for s in spoken]
    chars=[c for c in ph if c in tok]; ids=[0]+[tok[c] for c in chars]+[0]
    a,_,d=S.run(None,{'tokens':np.array([ids],np.int64),'style':V[sid][len(chars)][None],'speed':np.array([spd/pit*0.95],np.float32)})
    a=a.reshape(-1); d=d.reshape(-1); assert len(d)==len(ids),(d.shape,len(ids))
    c=np.concatenate([[0],np.cumsum(d)])*(len(a)/d.sum())/24000
    spans=[];st=None
    for i,ch in enumerate(chars):
        if ch==' ':
            if st is not None: spans.append((c[st+1],c[i+1])); st=None
        elif st is None: st=i
    spans.append((c[st+1],c[len(chars)+1]))
    words=[];k=0
    for dd,q in zip(disp,n): words.append([dd,spans[k][0],spans[k+q-1][1]]);k+=q
    assert k==len(spans),(id,k,len(spans))
    # corta silencio das pontas
    e=np.abs(a)>0.012; i0=max(0,int(np.argmax(e))-480); i1=min(len(a),len(a)-int(np.argmax(e[::-1]))+1200)
    a=a[i0:i1]; off=i0/24000
    a=librosa.resample(a,orig_sr=int(24000*pit),target_sr=48000)   # sobe/desce o tom sem mudar a duracao planejada
    a*=0.8/np.abs(a).max(); fade=np.linspace(0,1,480);a[:480]*=fade;a[-480:]*=fade[::-1]
    dur=len(a)/48000; sf.write(f'{here}/kokoro/{id}.wav',a,48000,subtype='FLOAT')
    W=[[w,round(t0+max(0,(x-off)/pit),3),round(t0+min(dur,(y-off)/pit),3)] for w,x,y in words]
    # envelope para a boca (30 fps)
    env=[round(float(np.sqrt(np.mean(a[int(i*1600):int((i+1)*1600)]**2))),3) for i in range(int(np.ceil(len(a)/1600)))]
    out.append(dict(id=id,who=who,t0=round(t0,3),t1=round(t0+dur,3),words=W,env=env))
    print(id,f'{t0:.2f}-{t0+dur:.2f}',ph,[(w[0],w[1]) for w in W]); t0+=dur+gap
js='(function(){const L='+json.dumps(out,ensure_ascii=False)+f';const X={{lines:L,end:{t0:.3f}}};if(typeof module!=="undefined"&&module.exports)module.exports=X;else globalThis.VOZ=X;}})();'
open(here+'/lines-kokoro.js','w').write(js); print('END',t0)
