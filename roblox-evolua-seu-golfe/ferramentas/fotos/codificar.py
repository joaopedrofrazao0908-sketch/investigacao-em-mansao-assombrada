# foto -> faixas de degradê (UIGradient): cada linha tem SEG pedaços com até 20 cores
import sys,numpy as np
from PIL import Image,ImageEnhance as I,ImageFilter
from concurrent.futures import ProcessPoolExecutor
L,SEG,W,K=96,4,64,20 # linhas, pedaços, amostras por pedaço, cores por pedaço
AL=''.join(chr(c) for c in list(range(35,92))+list(range(93,127))) # 91 letras
def ajusta(y):
    k=[0,W-1]; x=np.arange(W)
    while True:
        k.sort(); ks=np.array(k); B=np.zeros((W,len(k)))
        for j in range(len(k)): e=np.zeros(len(k)); e[j]=1; B[:,j]=np.interp(x,ks,e)
        c=np.linalg.lstsq(B,y,rcond=None)[0].clip(0,255); err=(np.abs(B@c-y)).max(1); 
        if len(k)==K or err.max()<4: return ks,np.rint(c).astype(int),(B@c)
        err[ks]=0; k.append(int(err.argmax()))
def um(i):
    im=Image.open(f'{sys.argv[1]}/b{i}.png').convert('RGB'); im=I.Contrast(I.Color(im).enhance(1.35)).enhance(1.1).resize((W*SEG,L),Image.LANCZOS).filter(ImageFilter.UnsharpMask(.8,45,0))
    a=np.asarray(im,float); s=[];o=np.zeros_like(a)
    for y in range(L):
        for g in range(SEG):
            k,c,r=ajusta(a[y,g*W:g*W+W]); o[y,g*W:g*W+W]=r; s.append(AL[len(k)])
            for p,(R,G,B) in zip(k,c): n=int(R)*65536+int(G)*256+int(B); s.append(AL[p]+AL[n//753571]+AL[n//8281%91]+AL[n//91%91]+AL[n%91])
    s=''.join(s); open(f'{sys.argv[2]}/Foto{i}.luau','w').write('--!nocheck\n-- Foto do bioma %d (feita pelo computador; quem desenha é o Fotos.luau)\nreturn "%s"\n'%(i,s))
    Image.fromarray(o.clip(0,255).astype(np.uint8)).save(f'cod{i}.png'); return i,len(s),round(10*np.log10(65025/((o-a)**2).mean()),1)
if __name__=='__main__':
    with ProcessPoolExecutor(2) as e: print(list(e.map(um,map(int,sys.argv[3].split(',')))))
