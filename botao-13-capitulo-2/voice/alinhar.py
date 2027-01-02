# Quando a ElevenLabs nao devolve os tempos das palavras: alinha voice/eleven/<quem>.mp3 com a voz provisoria (DTW) -> <quem>.json
import json,re,os,sys,numpy as np,librosa
H=os.path.dirname(os.path.abspath(__file__)); who=sys.argv[1]; sr=16000; hop=160
K={l['id']:l for l in json.loads(re.search(r'const L=(\[.*?\]);const X',open(H+'/lines-kokoro.js').read(),re.S)[1])}
L=[l for l in json.load(open(H+'/lines.json')) if l[1]==who]
y=librosa.load(f'{H}/eleven/{who}.mp3',sr=sr)[0]
x=[np.zeros(int(.3*sr))];p=.3;M=[]
for id,_,text,_ in L:
    a=librosa.load(f'{H}/kokoro/{id}.wav',sr=sr)[0]; l=K[id]; toks=re.findall(r'\{[^}]*\}\S*|\S+',text); ws=[]
    for q,(d,s,e) in zip(toks,l['words']):
        m=re.match(r'\{(.*)\|(.*)\}(\S*)',q); sp=((m[2]+m[3]) if m else q).split(); tot=sum(map(len,sp)); k=s
        for w in sp: z=k+(e-s)*len(w)/tot; ws.append((w,p+k-l['t0'],p+z-l['t0'])); k=z
    M.append((id,p,p+len(a)/sr,ws)); x+=[a,np.zeros(int(.3*sr))]; p+=len(a)/sr+.3
x=np.concatenate(x)
def F(a):
    m=librosa.feature.mfcc(y=a,sr=sr,n_mfcc=20,hop_length=hop,n_fft=512,n_mels=40); e=m[0]; m=m[1:]; m=(m-m.mean(1,keepdims=True))/m.std(1,keepdims=True); e=np.clip((e-np.percentile(e,5))/(np.percentile(e,95)-np.percentile(e,5)),0,1)*6; return np.vstack([m,e])
D,wp=librosa.sequence.dtw(F(x),F(y),metric='euclidean',step_sizes_sigma=np.array([[1,1],[1,2],[2,1],[0,1],[1,0]]),weights_add=np.array([0,0,0,1.5,1.5]))
wp=wp[::-1]; f=lambda t:float(np.interp(t*sr/hop,wp[:,0],wp[:,1]))*hop/sr
db=20*np.log10(librosa.feature.rms(y=y,frame_length=400,hop_length=hop)[0]+1e-6); sil=[];s=None
for i,v in enumerate(list(db<-40)+[False]):
    if v and s is None: s=i
    if not v and s is not None:
        if i-s>=8: sil.append((s*.01,i*.01))
        s=None
# fronteiras das falas encaixadas no silencio mais proximo
B=[max(.02,min(sil,key=lambda q:abs(q[1]-f(a)))[1]) if i else (sil[0][1] if sil and sil[0][0]<.05 else .05) for i,(id,a,b,w) in enumerate(M)]
B=[b if b-f(M[i][1])<.15 else f(M[i][1])-.06 for i,b in enumerate(B)]   # sussurro: o comeco fica abaixo do limiar de silencio
E=[max([q for q in sil if q[0]<B[i+1]],key=lambda q:q[0])[0] if i+1<len(B) else len(y)/sr for i in range(len(B))]
out=[]
for i,(id,a,b,ws) in enumerate(M):
    c=lambda t:round(min(E[i],max(B[i],f(t))),3); r=[[w,c(s),c(e)] for w,s,e in ws]; r[0][1]=round(B[i],3); r[-1][2]=round(E[i],3); out+=r
    print(id,f'{B[i]:.2f}-{E[i]:.2f} (dtw {f(a):.2f})',' '.join(f'{w}@{s:.2f}' for w,s,_ in r))
assert all(q[1]<=r[1] for q,r in zip(out,out[1:])),'fora de ordem'
json.dump(out,open(f'{H}/eleven/{who}.json','w'),ensure_ascii=False)
