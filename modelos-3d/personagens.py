"""Os cinco personagens originais. Cada função monta um personagem completo na cena."""
from base import *
from mathutils import Matrix

def sen(g): return math.sin(math.radians(g))
def cos(g): return math.cos(math.radians(g))
def casaco(nome,T,m,zt=1.44,zb=.25,folga=.022,roda=.20,ab=(10,16,34),prega=(9,.022),borda=None,rb=.0045,uvr=(4,4),nu=110,nv=70,esp=.007,costas=0,seed=0,quais='uUV',cint=.95,cauda=None):
    """casaco ou manto aberto na frente. ab: abertura em graus (topo, cintura, barra); cauda(az): encurta ou alonga a barra"""
    def fn(u,v):
        k=lerp(-1,1,u); zf=zb+(cauda(k*180) if cauda else 0); z=lerp(zt,zf,v); s=max(0,(cint-z)/max(.01,cint-zb)); ab_=cat(ab,min(1,(zt-z)/(zt-zb))); op=float(ab_)
        az=k*(180-op)   # 0 = costas
        rx,ry,cy=medida(T,max(z,.95)); rx+=folga; ry+=folga; q=s**1.15*roda
        w=math.sin(math.radians(az)*prega[0]+seed)*.65+math.sin(math.radians(az)*prega[0]*1.7+1.3+seed)*.35
        e=prega[1]*w*min(1,s*1.5)+.0035*noise.noise(V((az*.05,z*9,seed)))*(1 if s<=0 else 1+s*2)
        return V(((rx+q+e)*sen(az),cy+(ry+q*.9+e+costas*s*max(0,cos(az)))*cos(az),z))
    return painel(nome,fn,m,nu,nv,esp,uvr=uvr,borda=borda,rb=rb,quais=quais)
def saia(nome,T,m,zt,zb,roda,prega,folga=.016,borda=None,uvr=(4,3),seed=0,frente=0,tras=0,barra=None,esp=.006,nu=150,nv=60,rb=.0045):
    def fn(u,v):
        az=360*u; zz=zb+(barra(az) if barra else 0); z=lerp(zt,zz,v); s=v; rx,ry,cy=medida(T,max(z,.95)); w=math.sin(math.radians(az)*prega[0]+seed+v*.6); e=prega[1]*w*s**.8+prega[1]*.4*math.sin(math.radians(az)*(prega[0]*2-3)+seed)*s
        q=roda*s**1.1; return V(((rx+folga+q+e)*sen(az),cy-(ry+folga+q*.9+e+(frente if cos(az)>0 else tras)*s*abs(cos(az))**2)*cos(az),z))
    return painel(nome,fn,m,nu,nv,esp,True,uvr,borda,rb,'V')
def gola(nome,m,z0=1.455,h=.075,r0=(.066,.066),r1=(.088,.084),ab=22,cy=.014,borda=None,bico=.02,esp=.006):
    def fn(u,v):
        az=lerp(ab,360-ab,u); k=abs(2*u-1); z=z0+v*(h+bico*k**3)-.012*cos(az)*(1-v); rx=lerp(r0[0],r1[0],v**1.3);ry=lerp(r0[1],r1[1],v**1.3); return V((rx*sen(az),cy-ry*cos(az),z))
    return painel(nome,fn,m,60,14,esp,borda=borda,rb=.0035,quais='uUV',uvr=(3,.5))
def cinto(T,z,h,m,folga=.02,fiv=None,inc=0):
    def fn(u,v):
        az=360*u; zz=z+(v-.5)*h+inc*sen(az); rx,ry,cy=medida(T,max(.92,zz)); return V(((rx+folga)*sen(az),cy-(ry+folga)*cos(az),zz))
    r=painel('Cinto',fn,m,72,4,.006,True,(6,.4))
    if fiv:
        rx,ry,cy=medida(T,z); y=cy-ry-folga-.006; a=h*.72
        ext=[(-a,-a*.8),(a,-a*.8),(a,a*.8),(-a,a*.8)]; r.append(fio('Fivela',[(x,y,z+w) for x,w in ext for _ in (0,)],.0035,fiv,8,True)); r.append(placa('Pino',[(-a*.1,-a*.15),(a*.9,-a*.15),(a*.9,a*.15),(-a*.1,a*.15)],.005,fiv,.001,Matrix.Translation((0,y-.003,z))))
    return r
def calca(m,J,T,k=1.16,f=1,seed=0,uvr=(3,6)):
    r=[tronco(T,m,.007,.90,1.10,'CalcaTopo',uvr=(4,1))]
    for s in (0,1): r.append(perna(*J[s],m,f,'Calca',k,dobras(seed+s*5,3,.075,lambda t:.35+1.1*smooth(.35,.6,t)),60,40,uvr))
    return r
def manga(o,c,p,m,f=1,k=1.24,seed=0,uvr=(2.5,5)): return braco(o,c,p,m,f,'Manga',k,dobras(seed,3.2,.085),56,36,uvr)
def manga_larga(nome,c,p,m,r=.095,borda=None,cai=.06,seed=0):
    """manga aberta do cotovelo ao pulso, caindo com o peso"""
    c,p=V(c),V(p); d=(p-c); L=d.length; d.normalize(); up=V((0,0,1)); s=d.cross(up).normalized(); n=s.cross(d).normalized()
    def fn(u,v):
        a=2*pi*u; e=lerp(.050,r,v**1.5); x,y=math.cos(a),math.sin(a); w=1+.07*v*math.sin(a*6+seed); q=c-d*.03+d*(L+.0)*v*(1.0)
        return q+s*x*e*.82*w+n*(y*e*w-(cai*v*v*(1.0 if y<0 else .18)*abs(y)))+d*(.02*v*(-y))
    return painel(nome,fn,m,72,34,.006,True,(3,2),borda,.0045,'V')
def punho(c,p,m,t0=.72,t1=.98,r=.034,borda=None):
    c,p=V(c),V(p); a,b=lerp(c,p,t0),lerp(c,p,t1); r1=[tubo('Punho',[a,lerp(a,b,.5),b],[r*1.12,r,r*1.1],m,28,8)]
    if borda:
        d=(b-a).normalized(); s=d.orthogonal().normalized(); f=d.cross(s); r1+=[fio('FrisoPunho',[q+(s*math.cos(2*pi*i/28)+f*math.sin(2*pi*i/28))*r*1.13 for i in range(28)],.0032,borda,8,True) for q in (a,b)]
    return r1
def tecido(nome,cor,cor2=None,desenho=None,rug=.72,brilho=.25,px=1024,rel=True):
    """tecido com trama em relevo; desenho(draw,px) pinta o padrão repetido"""
    im=Image.new('RGB',(px,px),cor); r=np.random.default_rng(1)
    if desenho: desenho(ImageDraw.Draw(im),px)
    a=np.asarray(im).astype(float); a*=(.95+.10*r.random((px,px,1))); im=Image.fromarray(a.clip(0,255).astype('uint8'))
    return mat(nome,cor,rug,img=im,brilho_tecido=brilho,rel=trama() if rel else None)
def base_redonda(cor,friso,r=.36):
    return [tubo('Pedestal',[(0,0,-.07),(0,0,-.062),(0,0,-.02),(0,0,-.008),(0,0,0)],[r*1.05,r*1.07,r*1.02,r*1.0,r*.985],cor,96,10,ref=V((0,-1,0))),fio('FrisoPedestal',[(r*1.055*sen(a),r*1.055*cos(a),-.045) for a in range(0,360,4)],.0055,friso,8,True)]
def corpo_cabeca(pele,iris,cab,f,**k):
    im=pintar_rosto(pele,iris,cab,**k); p1=mat('PeleRosto',pele,.43,pele=True,img=im); p2=mat('Pele',pele,.43,pele=True)
    return p2,juntar('Cabeca',cabeca(p1,f,p2)),pescoco(p2,.86 if f else 1)
def grupo(nome,L):
    F=[]
    def ab(x):
        for y in x:
            if isinstance(y,(list,tuple)): ab(y)
            elif y: F.append(y)
    ab(L); return juntar(nome,F)
PERNAS=lambda ab=.0,f=1:[((s*.082*f,0,.93),(s*(.098+ab*.5),-.018,.51),(s*(.108+ab),.006,.10)) for s in (-1,1)]

# =============== 1. ORVEN, o astrônomo (feiticeiro poderoso) ===============
def orven():
    T=TORSO_M; pele,cab,pes=corpo_cabeca('#b98160','#2fb8a6','#7a2f1a',0,olho='medio',humor='serio',pupila='anel',boca='#9c5548',blush='#c65a48')
    ouro=mat('Ouro','#d9a441',.24,1); ouro2=mat('OuroVelho','#a8742c',.36,1); marfim=tecido('Marfim','#efe6d2')
    def astros(d,p):
        R=random.Random(8)
        P=[(R.random()*p,R.random()*p) for _ in range(15)]
        for a,b in zip(P,P[1:]):
            if abs(a[0]-b[0])+abs(a[1]-b[1])<p*.55: d.line([a,b],fill='#8f7a3f',width=3)
        for x,y in P:
            q=R.choice((7,10,15)); d.polygon([(x+(q if i%2==0 else q*.33)*math.cos(i*pi/4),y+(q if i%2==0 else q*.33)*math.sin(i*pi/4)) for i in range(8)],fill='#f0cf7c')
        for _ in range(60): x,y=R.random()*p,R.random()*p; d.ellipse([x-2,y-2,x+2,y+2],fill='#9fd9cf')
    manto=tecido('MantoEstelar','#0d4347',desenho=astros,rug=.62,brilho=.35); forro=tecido('Forro','#0a2b33'); couro=mat('Couro','#3a211a',.5); sola=mat('Sola','#1b1210',.7); luz=mat('LuzEstelar','#58ffe0',.3,emis=5.5); vidro=mat('OrbeNucleo','#0c6d74',.05,verniz=1)
    J=PERNAS(); R=[]
    R+=[grupo('Tunica',[tronco(T,marfim,.010,.92,1.47,uvr=(5,5),rel=dobras(2,4,.018)),saia('Saiote',T,marfim,1.04,.10,.10,(11,.014),.012,ouro,(5,6))]),
        grupo('Botas',[bota(J[s][2],(-1,1)[s],couro,sola,.34,cano=J[s][1][:2] and (J[s][1][0]*.99,-.005)) for s in (0,1)])]
    oE,cE,pE=(.172,.004,1.395),(.262,.012,1.165),(.205,-.205,1.245)      # esquerdo: segura o orbe
    oD,cD,pD=(-.172,.004,1.395),(-.245,.030,1.135),(-.262,-.075,.905)
    R.append(grupo('Manto',[casaco('Manto',T,manto,1.445,.035,.038,.235,(20,26,40),(11,.026),ouro,.0055,(3,3.2),costas=.10,seed=1),manga(oE,cE,lerp(V(cE),V(pE),.25),manto,1.05,1.30,2,(1,1.6)),manga(oD,cD,lerp(V(cD),V(pD),.25),manto,1.05,1.30,5,(1,1.6)),
        manga_larga('MangaE',cE,V(cE)+(V(pE)-V(cE))*.90,manto,.088,ouro,.10,1),manga_larga('MangaD',cD,V(cD)+(V(pD)-V(cD))*.90,manto,.088,ouro,.05,2)]))
    R.append(grupo('MangaInterna',[braco(oE,cE,pE,marfim,.95,k=1.04),braco(oD,cD,pD,marfim,.95,k=1.04)]))
    R.append(grupo('Gola',[gola('Gola',manto,1.44,.105,(.085,.080),(.118,.105),40,.016,ouro,.035),gola('GolaTunica',marfim,1.455,.050,(.060,.060),(.056,.057),4,.014,ouro,0)]))
    # pala dourada nos ombros
    def pala(u,v):
        az=lerp(38,322,u); rx,ry,cy=medida(T,1.37); r=lerp(.088,rx+.062,v); z=1.475-.075*v**1.7-.045*v*v*abs(sen(az))**3; r2=lerp(.082,ry+.050,v); bi=.028*abs(math.sin(u*pi*4.0))*v**2; return V(((r+bi*.25)*sen(az),cy-(r2+bi*.25)*cos(az),z-bi))
    R.append(grupo('Pala',[painel('Pala',pala,forro,120,18,.008,borda=ouro,rb=.005,uvr=(5,1)),[bola('Cravo',pala(i/8,.80)+V((0,0,.006)),.0085,ouro) for i in range(1,8)]]))
    faixa=tecido('Faixa','#7d2b22'); R.append(grupo('Cinto',[cinto(T,1.055,.085,faixa,.017),cinto(T,1.055,.022,ouro,.022),
        [painel('Ponta',lambda u,v,s=s:V((s*.022+(u-.5)*(.050+.018*v)+.012*v*s,-.128-.055*v-.008*math.sin(u*5+v*3),1.04-.46*v)),faixa,14,34,.005,borda=ouro,rb=.003,quais='uUV') for s in (-1,1)],
        placa('Medalhao',[(.034*cos(a)*(1 if a%60==0 else .72),.034*sen(a)*(1 if a%60==0 else .72)) for a in range(0,360,30)],.010,ouro,.002,Matrix.Translation((0,-.140,1.055))),bola('Gema',(0,-.147,1.055),(.011,.006,.011),luz)]))
    # mãos
    R.append(grupo('Maos',[mao(1,pE,(-.22,-.92,.18),(0,-.12,1),pele,dedos=(.34,.26,.30,.40,.35),abre=.20),mao(-1,pD,(-.05,-.30,-.95),(.98,-.1,0),pele,.30)]))
    O=V(pE)+V((-.025,-.095,.145)); orb=[bola('Nucleo',O,.030,luz),bola('Casca',O,.0305,luz)]; 
    def anel(c,r,n1,n2,e,m,mk=0):
        a=V(n1).normalized(); b=V(n2); b=(b-a*b.dot(a)).normalized(); L=[fio('Anel',[c+(a*math.cos(2*pi*i/72)+b*math.sin(2*pi*i/72))*r for i in range(72)],e,m,10,True)]
        L+=[bola('Marca',c+(a*math.cos(2*pi*i/mk)+b*math.sin(2*pi*i/mk))*r,e*(3.1 if i%3==0 else 1.9),m,14,10) for i in range(mk)]; return L
    R.append(grupo('Astrolabio',[orb,anel(O,.062,(1,0,.25),(0,1,.1),.0026,ouro,6),anel(O,.080,(1,.2,-.5),(0,.35,1),.0028,ouro,0),anel(O,.098,(.8,-.5,.5),(.3,1,.2),.0030,ouro,9)]))
    C=V((0,.245,1.63)); hal=[anel(C,.335,(1,0,0),(0,.10,1),.0055,ouro,12),anel(C,.295,(1,0,0),(0,.10,1),.0026,ouro2)]
    for i in range(24):
        a=i*15; r0,r1=.299,.330 if i%2 else .318; u=V((cos(a),.10*sen(a),sen(a))); hal.append(fio('Raio',[C+u*r0,C+u*r1],.0018,ouro,6))
    for i,a in enumerate((25,70,110,155,205,335)): u=V((cos(a),.10*sen(a),sen(a))); hal.append(bola('Planeta',C+u*.335,(.019,.014,.023,.016,.018,.015)[i],(vidro,ouro2,luz,vidro,ouro2,vidro)[i],20,14))
    R.append(grupo('Halo',hal))
    # cabelo cobre: penteado para trás, trança sobre o ombro
    h=mat_cabelo('Cabelo','#5f2413','#c9683a'); L=[touca(h,lambda az:54 if abs(az)<45 else lerp(54,118,smooth(45,95,abs(az))))]; rr=random.Random(2)
    for i,az in enumerate(np.linspace(-64,64,19)):   # da testa para trás
        a=az*1.1; P=[sup(a+rr.uniform(-3,3),(57,64,60,55)[i%4]+(4 if abs(az)<8 else 0),.000),sup(a*1.05+rr.uniform(-4,4),47,.016+rr.uniform(0,.014)),sup(a*1.25,25,.022+rr.uniform(0,.012)),sup(a*1.6+ (4 if a>0 else -4),9+abs(a)*.12,.024),sup(180-(a*.5 if a>0 else a*.5),30,.020),sup(180-a*.5,62,.014)]; L.append(mecha(P,.0165+rr.uniform(0,.006),.0085,h,26,seed=i,ponta=2.6,raiz=.35))
    for s in (-1,1):
        for i,p0 in enumerate((34,46,58,70,82)): L.append(mecha([sup(s*lerp(70,80,i/4),p0+16,.002),sup(s*100,p0+14,.018),sup(s*135,p0+24,.020),sup(s*168,p0+34,.014)],.020,.009,h,20,seed=i+40,ponta=2.4))
        L.append(mecha([sup(s*52,46,.006),sup(s*62,62,.018),sup(s*68,84,.020),sup(s*66,104,.022),sup(s*60,116,.018)],.0105,.006,h,22,seed=60+s))
        L.append(mecha([sup(s*20,50,.004),sup(s*30,54,.030),sup(s*46,70,.026),sup(s*55,92,.022)],.0075,.005,h,20,seed=66+s))
    for i,az in enumerate(range(125,240,14)): L.append(mecha(pela_cabeca(180,20,az,98,.014)+[sup(az,112,.010)],.021,.009,h,18,seed=i+80,ponta=3))
    tr=[V((0,.105,1.60)),V((.055,.105,1.575)),V((.118,.045,1.560)),V((.140,-.075,1.490)),V((.122,-.165,1.375)),V((.102,-.182,1.22)),V((.092,-.176,1.06))]
    N=15
    for i in range(N):
        for s in (-1,1):
            t=i/N; c=V(cat(tr,t)); e=V(cat(tr,min(1,t+.085))); d=(e-c).normalized(); lat=d.cross(V((0,-1,.1)) if t>.45 else V((.3,-.2,1))).normalized(); q=lerp(1.15,.70,t); L.append(mecha([c+lat*s*.004,c+lat*s*.018*q+d*.012,c+lat*s*.014*q+d*.036,c-lat*s*.002*q+d*.060],.0170*q,.0135*q,h,12,10,vira=V((0,-1,.25)) if t>.4 else V((.4,.3,1)),seed=i,ponta=3,raiz=.6))
    fim=tr[-1]; L+=[mecha([fim+V((0,0,.01)),fim+V((k*.008,-.004,-.03)),fim+V((k*.006,0,-.085-.01*abs(k)))],.010,.007,h,12,vira=V((0,-1,0)),seed=k+9) for k in (-1,0,1)]
    R.append(grupo('Cabelo',L)); 
    J2=[fio('PresilhaTranca',[fim+V((.0155*sen(a),.0155*cos(a),.004)) for a in range(0,360,15)],.0045,ouro,8,True)]
    for s in (-1,1): J2+=[fio('Brinco',[CAB+V((s*.0865,.016,-.062)),CAB+V((s*.088,.014,-.090))],.0014,ouro),bola('BrincoGema',CAB+V((s*.088,.014,-.098)),(.0055,.0055,.009),luz)]
    R.append(grupo('Joias',J2))
    R+=base_redonda(mat('PedestalCor','#10282c',.28,verniz=.6),ouro); return R

def costura(pts,m,r=.0016): return fio('Costura',pts,r,m,6)
def fivela(c,a,m,rot=0,n=(0,-1,0)):
    c=V(c); u=V((cos(rot),0,sen(rot))); n=V(n).normalized(); u=(u-n*u.dot(n)).normalized(); w=n.cross(u); return [fio('Fivela',[c+u*x*a+w*z*a*.8 for x,z in ((-1,-1),(0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0))],a*.17,m,8,True),fio('Pino',[c-u*a*.2,c+u*a*1.1],a*.11,m,6)]
def tira(P,larg,esp,m,ref=V((0,-1,0)),nv=40): return tubo('Tira',P,[(larg/2,esp/2)]*len(P),m,16,nv,ref=ref,exp=5,uvr=(.3,6))
def cristal(c,d,L,r,m,giro=0,lados=6):
    c=V(c); d=V(d).normalized(); s=d.orthogonal().normalized(); f=d.cross(s); vs=[]
    for t,k in ((0,.72),(.12,.95),(.70,1.0)): vs+=[c+d*L*t+(s*math.cos(2*pi*i/lados+giro)+f*math.sin(2*pi*i/lados+giro))*r*k*(1+.14*((i*7)%3-1)) for i in range(lados)]
    vs+=[c+d*L+s*r*.18]; fs=[(j*lados+i,j*lados+(i+1)%lados,(j+1)*lados+(i+1)%lados,(j+1)*lados+i) for j in (0,1) for i in range(lados)]+[(2*lados+i,2*lados+(i+1)%lados,3*lados) for i in range(lados)]+[tuple(range(lados))[::-1]]
    return mod(normais(malha('Cristal',vs,fs,[(0,0)]*len(vs),m,False)),'BEVEL',width=r*.05,segments=1)

# =============== 2. DRAVAN, o espadachim do corvo (espadachim sombrio) ===============
def dravan():
    T=TORSO_M; pele,cab,pes=corpo_cabeca('#e2bfae','#58c98a','#43344f',0,olho='afiado',humor='serio',boca='#b0675f',angulo=.0016)
    def losango(d,p):
        for i in range(-8,17): d.line([(i*p/8,0),(i*p/8+p,p)],fill='#231b2c',width=5); d.line([(i*p/8,0),(i*p/8-p,p)],fill='#231b2c',width=5)
        for i in range(9):
            for j in range(17): d.ellipse([i*p/8+(j%2)*p/16-4,j*p/16-4,i*p/8+(j%2)*p/16+4,j*p/16+4],fill='#8f7f9c')
    gibao=tecido('Gibao','#3d3049',desenho=losango); casa=tecido('Casaco','#25202e',rug=.66,brilho=.3); forro=tecido('ForroJade','#1f5a48',rug=.5,brilho=.5); calc=tecido('Calca','#2d2a35'); couro=mat('Couro','#1d181d',.38,verniz=.3); couro2=mat('CouroClaro','#5a4338',.5); sola=mat('Sola','#0f0d10',.7)
    prata=mat('Prata','#b9c2c8',.22,1); aco=mat('Aco','#7f8b92',.20,1); jade=mat('Jade','#3dffa8',.25,emis=3.2); pena=mat('Pena','#15171d',.42,verniz=.35); pena2=mat('PenaVerde','#183f3a',.42,verniz=.35)
    J=PERNAS(.035); R=[]
    R.append(grupo('Calca',calca(calc,J,T,1.12,seed=3)))
    B=[]
    for s in (0,1):
        x,k,a=(-1,1)[s],V(J[s][1]),V(J[s][2]); B.append(bota(J[s][2],x,couro,sola,0)); C=[a+V((0,0,-.02)),a+V((0,.004,.04)),lerp(a,k,.45)+V((0,.010,0)),lerp(a,k,.82)+V((0,.006,0)),lerp(a,k,1.02)]
        B.append(tubo('Cano',C,[(.044,.048),(.043,.046),(.060,.063),(.061,.061),(.070,.068)],couro,36,40,rel=dobras(s*4+1,2.4,.045)))
        for t in (.28,.52,.76):
            c=lerp(a,k,t)+V((0,.010*math.sin(pi*t),0)); q=.0475+.019*smooth(.1,.6,t); B.append(tubo('Correia',[c+V((0,0,-.011)),c+V((0,0,.011))],[(q+.003,q+.005)]*2,couro2,36,3,exp=2)); B.append(fivela(c+V((x*.012,-q-.008,0)),.011,prata))
    R.append(grupo('Botas',B))
    R.append(grupo('Gibao',[tronco(T,gibao,.013,.93,1.465,uvr=(6,5),rel=dobras(5,4,.012)),gola('GolaG',gibao,1.455,.062,(.064,.063),(.060,.061),6,.014,prata,0),[bola('Botao',(0,medida(T,z)[2]-medida(T,z)[1]-.016,z),(.0075,.005,.0075),prata,16,10) for z in np.linspace(1.12,1.42,7)]]))
    oE,cE,pE=(.172,.004,1.395),(.285,.055,1.165),(.222,-.085,1.005); oD,cD,pD=(-.172,.004,1.395),(-.285,-.030,1.190),(-.208,-.222,1.075)
    R.append(grupo('Casaco',[casaco('Casaco',T,casa,1.44,.16,.027,.155,(30,24,46),(8,.022),prata,.0042,(4,4),costas=.13,seed=2,cauda=lambda az:.30*smooth(20,-120,az)),manga(oE,cE,pE,casa,1,1.26,3),manga(oD,cD,pD,casa,1,1.26,7)]))
    R.append(grupo('ForroCasaco',[casaco('Forro',T,forro,.93,.166,.018,.150,(26,30,47),(8,.022),None,uvr=(4,4),costas=.13,seed=2,esp=.003,cauda=lambda az:.30*smooth(20,-120,az))]))
    def lapela(s):
        def fn(u,v):
            z=1.452-.27*v; rx,ry,cy=medida(T,z); x0=lerp(.066,.084,v); x1=x0+.066*(1-v)**.75+.004; x=lerp(x0,x1,u); y=cy-(ry+.037)*math.sqrt(max(0,1-(x/(rx+.045))**2))-.005; return V((s*x,y,z+.018*u*(1-v)))
        return painel('Lapela',fn,forro,14,30,.006,borda=prata,rb=.0026,quais='uUV')
    R.append(grupo('Lapelas',[lapela(-1),lapela(1)]))
    # ombreira de penas de corvo
    rr=random.Random(5); P1=[];P2=[]
    for anel in range(8):
        for i in range(20):
            a=lerp(-165,120,(i+.5*(anel%2))/20)+rr.uniform(-5,5); q=.022+.019*anel; c=V((.145,.008,1.452)); u=V((cos(a),sen(a),0)); esc=V((1.0,1.02,0)); b=c+V((u.x*q*esc.x,u.y*q*esc.y,.034-.0026*anel**1.75)); L=.075+.009*anel
            (P1 if rr.random()<.72 else P2).append(mecha([b+V((0,0,.004)),b+u*L*.35+V((0,0,.014)),b+u*L*.72+V((0,0,-.016-.006*anel)),b+u*L*.90+V((0,0,-.050-.008*anel))],.0180,.0016,pena,14,12,vira=V((0,0,1))+u*.55,seed=i+anel*20,ponta=2.9,raiz=.55))
    for o in P2: o.data.materials[0]=pena2
    R.append(grupo('Penas',P1+P2)); R.append(grupo('Broche',[bola('BrocheGema',(.082,-.128,1.438),(.014,.008,.014),jade),fio('BrocheAro',[(.082+.019*cos(a),-.130,1.438+.019*sen(a)) for a in range(0,360,15)],.0035,prata,8,True),None]))
    R.append(grupo('Cintos',[cinto(T,1.045,.040,couro2,.032),fivela((0,-.137,1.045),.021,prata),cinto(T,1.000,.028,couro,.038,None,.030),fivela((-.055,-.143,.990),.015,prata,10),[bola('Rebite',(medida(T,1.0)[0]*sen(a)+.039*sen(a),-(medida(T,1.0)[1]+.041)*cos(a),1.0+.030*sen(a)),.0045,prata,10,8) for a in range(20,340,16)]]))
    R.append(grupo('Luvas',[punho(cE,pE,couro,.55,1.0,.036,prata),punho(cD,pD,couro,.55,1.0,.036,prata),mao(1,pE,(-.12,-.42,-.90),(-.9,.1,-.2),couro,.42,esc=1.05),mao(-1,pD,(.12,-.80,-.55),(.1,.35,-.95),couro,dedos=(.62,.66,.70,.72,.3),esc=1.05)]))
    # espada com guarda em meia-lua, cravada no pedestal
    X=V((-.186,-.300,0)); inc=Matrix.Translation(X)@Matrix.Rotation(math.radians(2),4,'Y'); z0,z1=.0,.80; S=[]
    def lam(w): return [(-w*.55,z0+.05),(0,z0-.012),(w*.55,z0+.05),(w*.80,.30),(w*.72,z1),(-w*.72,z1),(-w*.80,.30)]
    S+=[placa('Lamina',lam(.046),.009,aco,.0040,inc),placa('Fio',lam(.053),.0030,prata,.0010,inc),placa('Sulco',[(-.0045,.12),(0,.09),(.0045,.12),(.0045,.77),(-.0045,.77)],.0112,jade,.0008,inc)]
    lua=[(.150*cos(a),.845-.150*sen(a)*.62) for a in range(0,181,10)]+[(.150*cos(a)*.93,.862-.110*sen(a)*.55) for a in range(180,-1,-10)]
    S+=[placa('Guarda',[(x,2*.800-z+.020) if False else (x,z) for x,z in lua],.020,prata,.003,inc),placa('GuardaCentro',[(-.024,.770),(.024,.770),(.030,.820),(0,.850),(-.030,.820)],.030,aco,.004,inc),bola('GemaGuarda',inc@V((0,-.016,.806)),(.011,.006,.011),jade)]
    S+=[tubo('Punho',[inc@V((0,0,z)) for z in (.83,.90,.97,1.035)],[.0125,.0145,.0135,.0125],couro2,20,20),[fio('Cordao',[inc@V((.0150*math.cos(t*q+f),.0150*math.sin(t*q+f),.84+.19*t/12)) for t in np.linspace(0,12,90)],.0018,prata,6) for q,f in ((2.4,0),(-2.4,1))],bola('Pomo',inc@V((0,0,1.050)),(.022,.022,.018),prata),bola('PomoGema',inc@V((0,-.017,1.050)),(.009,.008,.009),jade)]
    R.append(grupo('Espada',S))
    # cabelo verde-cinza repartido de lado
    h=mat_cabelo('Cabelo','#43344f','#b9a0c8'); L=[touca(h,lambda az:52 if abs(az)<45 else lerp(52,116,smooth(45,100,abs(az))))]
    for i,(a0,p0,a1,p1,f) in enumerate(((-30,20,-8,66,.020),(-32,24,10,76,.024),(-34,26,-24,72,.018),(-30,16,24,72,.024),(-28,14,38,80,.024),(-25,12,52,90,.022),(-42,26,-40,80,.016),(-48,28,-54,92,.016),(-26,12,64,104,.020),(-55,30,-68,106,.016),(-33,22,0,60,.022),(-29,18,31,64,.026))): L.append(mecha(pela_cabeca(a0,p0,a1,p1,f,5,.012),.0165 if i<10 else .012,.0075,h,22,seed=i,ponta=1.7,raiz=.4))
    for i,az in enumerate(range(-178,180,17)):
        if abs(az)<58: continue
        for k,(pp,o,w) in enumerate(((lerp(98,116,smooth(70,150,abs(az))),.016,.021),(lerp(74,92,smooth(70,150,abs(az))),.026,.019))):
            q=pela_cabeca(-25 if abs(az)<120 else az,10 if k else 16,az+(8 if k else 0),pp,o,4,.012); q.append(q[-1]+direcao(az,84)*.016+V((0,0,-.014))); L.append(mecha(q,w,.0085,h,20,seed=i*3+k,ponta=1.8,raiz=.4))
    R.append(grupo('Cabelo',L))
    R+=base_redonda(mat('PedestalCor','#17151b',.28,verniz=.6),prata); return R

# =============== 3. KAENA, a caçadora do cânion (caçador) ===============
def kaena():
    T=TORSO_F
    def tinta(im,S,c,L,cola):
        l=L();d=ImageDraw.Draw(l)
        for s in (-1,1):
            d.polygon([S(s*.0205,-.0445),S(s*.060,-.0410),S(s*.060,-.0440),S(s*.0205,-.0480)],fill=c('#fff3dc',235)); d.polygon([S(s*.027,-.0510),S(s*.056,-.0478),S(s*.056,-.0500),S(s*.027,-.0532)],fill=c('#fff3dc',235))
        d.polygon([S(-.0024,.030),S(.0024,.030),S(.0015,.012),S(-.0015,.012)],fill=c('#fff3dc',235)); cola(l,1)
    pele,cab,pes=corpo_cabeca('#935a3b','#f2a52e','#8f3a20',1,olho='grande',humor='calmo',boca='#8f4038',blush='#b8482f',extra=tinta)
    def zig(d,p):
        for y0,cor in ((60,'#f4dfb8'),(150,'#2c6a6a'),(240,'#f4dfb8')):
            q=[(i*p/16,y0+(34 if i%2 else 0)) for i in range(17)]; d.line(q,fill=cor,width=16)
    terra=tecido('Jaqueta','#b5482b',rug=.7); faixaT=tecido('Bordado','#b5482b',desenho=zig); creme=tecido('Creme','#f0dfc0'); azul=tecido('CalcaAzul','#24484d'); pelo=mat('PeloGola','#f3e6cc',.85,brilho_tecido=.6); couro=mat('Couro','#6b3f26',.48,verniz=.15); couro2=mat('CouroEscuro','#3b241a',.45,verniz=.2); sola=mat('Sola','#1f1612',.7); lat=mat('Latao','#d0a04a',.28,1); osso=mat('Osso','#efe4cb',.4); corda=mat('Corda','#f7f0dd',.5); mad=mat('Madeira','#8c4a28',.35,verniz=.5); turq=mat('Turquesa','#23b5a8',.2,verniz=.8)
    J=PERNAS(.045,.92); R=[]
    R.append(grupo('Calca',calca(azul,J,T,1.02,.96,seed=4)))
    R.append(grupo('Saiote',[saia('SaioteK',T,faixaT,1.01,.70,.085,(6,.006),.020,lat,(5,1),barra=lambda a:.11*abs(sen(a))-.03*(1+cos(a))*.5)]))
    B=[]
    for s in (0,1):
        x,k,a=(-1,1)[s],V(J[s][1]),V(J[s][2]); B.append(bota(J[s][2],x,couro,sola,0,k=.90,bico=.92)); C=[a+V((0,0,-.02)),a+V((0,.004,.04)),lerp(a,k,.45)+V((0,.010,0)),lerp(a,k,.72)+V((0,.008,0))]
        B.append(tubo('Cano',C,[(.041,.044),(.040,.043),(.055,.058),(.060,.060)],couro,36,34,rel=dobras(s*4+2,2.4,.05)))
        t=lerp(a,k,.73)+V((0,.008,0)); rr=random.Random(s)
        for i in range(44): an=i*360/44*2; u=V((cos(an),sen(an),0)); zz=t+V((0,0,.010 if i%2 else -.006)); B.append(mecha([zz+u*.050,zz+u*.070+V((0,0,.008)),zz+u*.074+V((0,0,-.030-rr.random()*.010))],.0095,.005,pelo,8,8,vira=u,seed=i))
        for i in range(6): z=lerp(a,k,.14+.09*i); q=.045+.012*smooth(0,.5,.09*i); B.append(fio('Cadarco',[z+V((-.018,-q-.002,0)),z+V((0,-q-.010,.008)),z+V((.018,-q-.002,.016))],.0026,corda,6)); B.append(fio('Cadarco',[z+V((.018,-q-.002,0)),z+V((0,-q-.011,.008)),z+V((-.018,-q-.002,.016))],.0026,corda,6))
    R.append(grupo('Botas',B))
    R.append(grupo('Blusa',[tronco(T,creme,.009,1.03,1.43,uvr=(5,4),rel=dobras(3,5,.022)),[costura([(x*(1-2*t),medida(T,1.33-.02*i)[2]-medida(T,1.33-.02*i)[1]-.012,1.335-.022*i+.020*t) for t in np.linspace(0,1,8)],couro2,.0024) for i in range(4) for x in (.020,-.020)]]))
    R.append(grupo('Colo',[tronco(T,pele,.001,1.38,1.472)]))
    oE,cE,pE=(.142,.006,1.395),(.262,.020,1.185),(.318,-.165,1.215); oD,cD,pD=(-.142,.006,1.395),(-.262,.050,1.205),(-.168,-.055,1.045)
    R.append(grupo('Jaqueta',[casaco('JaquetaK',T,terra,1.435,1.135,.024,0,(38,44,58),(9,0),couro2,.0045,(5,3),seed=3,nv=36),manga(oE,lerp(V(oE),V(cE),.98),lerp(V(cE),V(pE),.35),terra,.86,1.30,3),manga(oD,lerp(V(oD),V(cD),.98),lerp(V(cD),V(pD),.35),terra,.86,1.30,6),[tubo('Barra',[lerp(V(c),V(p),.30),lerp(V(c),V(p),.40)],[(.049,.049),(.050,.050)],couro2,32,4) for c,p in ((cE,pE),(cD,pD))]]))
    R.append(grupo('Bracos',[braco(oE,cE,pE,pele,.82),braco(oD,cD,pD,pele,.82),mao(1,pE,(.10,-.86,-.02),(-.95,-.10,.1),pele,dedos=(1.18,1.22,1.24,1.24,.9),esc=.92),mao(-1,pD,(.72,-.55,-.50),(.25,.72,-.60),pele,dedos=(.55,.50,.50,.55,.2),esc=.92)]))
    L=[]
    for c,p in ((cE,pE),(cD,pD)):
        c,p=V(c),V(p); d=(p-c).normalized(); s=d.orthogonal().normalized(); f=d.cross(s)
        L.append(fio('Atadura',[lerp(c,p,lerp(.52,.97,t))+(s*math.cos(t*2*pi*9)+f*math.sin(t*2*pi*9))*lerp(.029,.0225,t) for t in np.linspace(0,1,190)],.0052,creme,8))
    R.append(grupo('Ataduras',L))
    rr=random.Random(7); G=[]
    for i in range(230):
        a=rr.uniform(30,330); k=rr.random(); q=lerp(.082,.128,k); u=V((sen(a),-cos(a),0)); b=V((u.x*q*1.10,.012+u.y*q*.92,1.478-.030*k+.020*(1-abs(k-.4)))); G.append(mecha([b,b+u*.020+V((0,0,.016-.02*k)),b+u*.036+V((rr.uniform(-.01,.01),rr.uniform(-.01,.01),-.006-.022*k))],.0125,.008,pelo,8,8,vira=V((0,0,1))+u*.6,seed=i))
    R.append(grupo('GolaDePelo',G))
    BL=[cinto(T,1.005,.046,couro2,.030),fivela((0,-.138,1.005),.022,lat)]
    for a,w in ((58,.036),(96,.030),(-62,.034),(-100,.030)):
        rx,ry,cy=medida(T,.985); u=V((sen(a),-cos(a),0)); c=V((u.x*(rx+.050),u.y*(ry+.050),.965)); mt=Matrix.Translation(c)@Matrix.Rotation(math.radians(a),4,'Z'); e=w
        BL+=[placa('Bolsa',[(-e*.9,-.040),(e*.9,-.040),(e,-.01),(e,.032),(-e,.032),(-e,-.01)],.036,couro,.007,mt),placa('Aba',[(-e*1.05,.036),(e*1.05,.036),(e*1.02,.004),(0,-.012),(-e*1.02,.004)],.042,couro2,.005,mt),bola('BotaoBolsa',mt@V((0,-.022,-.002)),.0055,lat,12,8)]
    R.append(grupo('Cinto',BL))
    fx=[V((.118,-.040,1.455)),V((.060,-.142,1.335)),V((-.035,-.150,1.175)),V((-.125,-.085,1.050)),V((-.128,.050,1.075)),V((-.030,.130,1.22)),V((.085,.112,1.385)),V((.118,-.040,1.455))]
    R.append(grupo('Bandoleira',[tubo('Alca',fx,[(.0035,.017)]*8,couro,14,90,ref=V((0,0,1)),exp=4)]))
    AJ=Matrix.Translation(V((-.030,.170,1.235)))@Matrix.Rotation(math.radians(-24),4,'Y'); Q=[tubo('Aljava',[AJ@V((0,0,z)) for z in (-.23,-.20,0,.19,.21)],[.030,.044,.050,.056,.060],couro,32,24),[fio('AroAljava',[AJ@V(((.052+.008*(z>0))*cos(a),(.052+.008*(z>0))*sen(a),z)) for a in range(0,360,12)],.005,lat,8,True) for z in (-.12,.19)]]
    for i in range(7):
        a=i*51; q=.030 if i else 0; p0=AJ@V((q*cos(a),q*sen(a),.05)); p1=AJ@V((q*1.35*cos(a),q*1.35*sen(a),.335+.018*(i%3))); Q.append(fio('Flecha',[p0,p1],.0034,mad,8)); d=(p1-p0).normalized()
        for k in range(3): w=Matrix.Rotation(2*pi*k/3,3,d)@d.orthogonal().normalized(); Q.append(malha_pena(p1,d,w,turq if i%2 else corda))
    R.append(grupo('Aljava',Q))
    # arco recurvo
    H=V(pE)+V((.018,-.078,-.002)); arc=[H+V((.0,y,z)) for z,y in ((.66,-.035),(.60,.020),(.48,.050),(.28,.010),(.10,-.020),(0,-.014),(-.10,-.020),(-.28,.010),(-.48,.050),(-.60,.020),(-.66,-.035))]
    R.append(grupo('Arco',[tubo('ArcoM',arc,[(.006,.006),(.010,.007),(.013,.008),(.015,.010),(.015,.013),(.0125,.0145),(.015,.013),(.015,.010),(.013,.008),(.010,.007),(.006,.006)],mad,18,120,exp=2.6),fio('CordaArco',[arc[1]+V((0,.006,0)),H+V((0,.030,0)),arc[-2]+V((0,.006,0))],.0016,corda,6),[fio('Enrolado',[H+V((.0145*math.cos(t),.0165*math.sin(t)-.016,zc+.004*t/2/pi)) for t in np.linspace(0,2*pi*7,110)],.0024,m,6) for zc,m in ((-.045,couro2),(.085,turq),(-.115,turq))],[bola('PontaArco',p,.0085,lat,14,10) for p in (arc[0],arc[-1])]]))
    # cabelo: rabo alto volumoso
    h=mat_cabelo('Cabelo','#a8401f','#ffb27a'); L=[touca(h,lambda az:56 if abs(az)<45 else lerp(56,112,smooth(45,95,abs(az))))]; N=sup(180,38,.018)
    for i,az in enumerate(range(-172,180,13)):
        p0=60+(i%3)*3 if abs(az)<60 else lerp(64,112,smooth(60,120,abs(az))); a2=az+(180-abs(az))*.72*(1 if az>0 else -1); L.append(mecha([sup(az,p0,.001),sup(lerp(az,a2,.25),lerp(p0,38,.3),.014),sup(lerp(az,a2,.65),lerp(p0,38,.72),.020),N],.0175,.0080,h,20,seed=i,ponta=4,raiz=.5))
    for s in (-1,1):
        for i,(a1,p1,w) in enumerate(((16,74,.012),(30,86,.013),(50,100,.0135),(60,118,.012))): L.append(mecha([sup(s*lerp(6,24,i/3),36,.002),sup(s*lerp(8,34,i/3),47,.018),sup(s*lerp(10,a1,.75),60,.026),sup(s*a1,p1-8,.022),sup(s*(a1+2),p1,.018)],w*1.15,.0065,h,24,seed=90+i+s*9,ponta=1.7,raiz=.2))
    rr=random.Random(3)
    for i in range(34):
        a=rr.uniform(0,360); q=rr.random()**.6; u=V((cos(a),sen(a)*.7,0))*q; k=rr.uniform(.72,1.05); P=[N,N+V((u.x*.030,.045,.040+u.y*.02)),N+V((u.x*.085,.120+u.y*.035,.020+u.y*.03)),N+V((u.x*.120,.165+u.y*.05,-.110*k)),N+V((u.x*.105+.02*math.sin(i),.145+u.y*.05,-.28*k)),N+V((u.x*.075+.035*math.sin(i*2),.165+u.y*.04,-.43*k))]; L.append(mecha(P,.0215,.0115,h,26,vira=V((u.x,.6,.2)),seed=i+200,ponta=2,raiz=.35))
    R.append(grupo('Cabelo',L)); d=(N-CAB).normalized(); s=d.orthogonal().normalized(); f=d.cross(s); R.append(grupo('Presilha',[fio('PresilhaK',[N+d*.012*k+(s*cos(a)+f*sen(a))*.026 for a in range(0,360,15)],.0070,(couro2,lat,couro2)[k+1],8,True) for k in (-1,0,1)]+[x for s in (-1,1) for x in (bola('BrincoK',CAB+V((s*.087,.014,-.072)),(.006,.006,.010),turq),)]))
    R.append(grupo('Colar',[fio('ColarK',[V((.058*sen(a)*1.15,.006-.064*cos(a)*1.12,1.452-.030*max(0,cos(a)))) for a in range(-100,101,10)],.0022,couro2),[placa('Dente',[(-.006,.010),(.006,.010),(0,-.018)],.006,osso,.0015,Matrix.Translation(V((.066*sen(a),.004-.076*cos(a),1.436-.030*cos(a))))) for a in (-34,-17,0,17,34)]]))
    R+=base_redonda(mat('PedestalCor','#4a2318',.35,verniz=.5),lat); return R
def malha_pena(p,d,w,m):
    return mod(malha('Empena',[p-d*.055,p-d*.045+w*.016,p-d*.004+w*.016,p+d*.002],[(0,1,2,3)],[(0,0)]*4,m,False),'SOLIDIFY',thickness=.0012)

# =============== 4. LÁZARO, o conde de açafrão (vampiro) ===============
def lazaro():
    T=TORSO_M
    def presas(im,S,c,L,cola):
        l=L();d=ImageDraw.Draw(l)
        for s in (-1,1): d.polygon([S(s*.0062,-.0728),S(s*.0094,-.0727),S(s*.0080,-.0782)],fill=c('#ffffff'))
        cola(l,1)
    pele,cab,pes=corpo_cabeca('#ead3d2','#d9356f','#a5713c',0,olho='medio',humor='suave',boca='#a8485a',pupila='fenda',extra=presas,batom=.25,angulo=.0012)
    def brocado(d,p):
        for i in range(4):
            for j in range(4):
                x,y=(i+.5*(j%2))*p/4+p/8,j*p/4+p/8
                for k in range(8): a=k*pi/4; d.ellipse([x+math.cos(a)*40-20,y+math.sin(a)*40-20,x+math.cos(a)*40+20,y+math.sin(a)*40+20],outline='#f2cf7d',width=6)
                d.ellipse([x-18,y-18,x+18,y+18],fill='#f2cf7d'); d.line([x,y+60,x,y+p/4-60],fill='#f2cf7d',width=6)
    velu=tecido('Veludo','#4b1b46',rug=.85,brilho=.35); colete=tecido('Brocado','#b06d16',desenho=brocado,rug=.45,brilho=.3); forro=tecido('ForroAcafrao','#d98a1c',rug=.42,brilho=.5); capa=tecido('Capa','#1f1230',rug=.70,brilho=.5); calc=tecido('Calca','#241a2c'); seda=mat('Seda','#f6efe9',.38,brilho_tecido=.4); couro=mat('Couro','#17101a',.25,verniz=.7); sola=mat('Sola','#0d090f',.7); ouro=mat('OuroRosa','#d99a6c',.22,1); gema=mat('Granada','#c2184f',.08,verniz=1,emis=.6); luva=mat('Luva','#efe7e4',.55)
    J=PERNAS(.015); R=[grupo('Calca',calca(calc,J,T,1.05,seed=6))]; B=[]
    for s in (0,1):
        x,k,a=(-1,1)[s],V(J[s][1]),V(J[s][2]); B.append(bota(J[s][2],x,couro,sola,0,abre=.24,salto=.028)); C=[a+V((0,0,-.01)),a+V((0,.004,.05)),lerp(a,k,.45)+V((0,.010,0)),lerp(a,k,.90)+V((0,.004,0))]; B.append(tubo('Cano',C,[(.041,.045),(.040,.043),(.057,.060),(.060,.060)],couro,36,36,rel=dobras(s*4+3,2,.03))); t=lerp(a,k,.90); B.append(fio('FrisoBota',[t+V((.062*cos(q),.004+.062*sen(q),-.010*sen(q)-.004)) for q in range(0,360,12)],.004,ouro,8,True))
    R.append(grupo('Botas',B))
    R.append(grupo('Colete',[tronco(T,colete,.013,.95,1.45,uvr=(4,4)),[bola('Botao',(s*.030,medida(T,z)[2]-medida(T,z)[1]-.014,z),(.0072,.005,.0072),ouro,16,10) for z in np.linspace(1.03,1.27,5) for s in (-1,1)]]))
    oE,cE,pE=(.172,.004,1.395),(.292,.045,1.185),(.165,-.165,1.200); oD,cD,pD=(-.172,.004,1.395),(-.290,.020,1.170),(-.268,-.190,1.010)
    R.append(grupo('Fraque',[casaco('Fraque',T,velu,1.44,.42,.026,.085,(34,40,112),(8,.012),ouro,.0042,(4,4),costas=.01,seed=4,cauda=lambda az:-.10*cos(az)),manga(oE,cE,pE,velu,1,1.22,3),manga(oD,cD,pD,velu,1,1.22,8)]))
    def lap(s):
        def fn(u,v): z=1.455-.30*v; rx,ry,cy=medida(T,z); x0=lerp(.070,.108,v); x=lerp(x0,x0+.060*(1-v)**.7+.005,u); return V((s*x,cy-(ry+.036)*math.sqrt(max(0,1-(x/(rx+.045))**2))-.005,z+.02*u*(1-v)))
        return painel('Lapela',fn,forro,14,30,.006,borda=ouro,rb=.0024,quais='uUV')
    R.append(grupo('Lapelas',[lap(-1),lap(1)]))
    def capaf(k,zb,esp):
        def fn(u,v):
            az=lerp(-118,118,u); z=lerp(1.475,zb,v); s=v; rx=lerp(.115,.252,smooth(0,.085,v))+.135*s; ry=lerp(.095,.180,smooth(0,.12,v))+.215*s; w=math.sin(u*pi*13)*.5+math.sin(u*pi*7+1)*.5; e=.024*w*s**.7-k; return V(((rx+e)*sen(az)*(1+.05*s),.020+(ry+e)*cos(az),z+.018*abs(math.sin(u*pi*6))*s))
        return fn
    R.append(grupo('Capa',[painel('CapaFora',capaf(0,.05,0),capa,150,64,.006,borda=ouro,rb=.0045,quais='uUV',uvr=(6,5))])); R.append(grupo('ForroCapa',[painel('CapaDentro',capaf(.007,.052,0),forro,150,64,.003,uvr=(6,5))]))
    def gl(off,m,b):
        def fn(u,v): az=lerp(-128,128,u); k=abs(2*u-1); h=.155*(1-.10*math.cos(u*2*pi))+.030*k**4; r=lerp(.088,.150,v**1.4)-off; return V((r*1.06*sen(az),.020+r*.95*cos(az),1.468+h*v))
        return painel('GolaCapa',fn,m,70,20,.005,borda=b,rb=.0045,quais='uUV',uvr=(3,1))
    R.append(grupo('GolaAlta',[gl(0,capa,ouro),gl(.006,forro,None)]))
    jab=[]
    for i in range(5):
        def fn(u,v,i=i): w=(.024+.007*i); x=(u-.5)*2*w*(.55+.45*v); z=1.468-.028*i-.050*v; y0=medida(T,min(1.5,z))[2]-medida(T,min(1.5,z))[1]-.022; return V((x,y0-.010*math.sin(u*pi*6+i)*v-.016*math.sin(pi*v*.8)-.003*(5-i),z))
        jab.append(painel('Jabo',fn,seda,40,12,.0028))
    R.append(grupo('Jabo',[jab,gola('Colarinho',seda,1.452,.062,(.061,.060),(.058,.059),3,.014,None,0),bola('GemaJabo',(0,-.108,1.462),(.014,.010,.017),gema),fio('AroJabo',[(.0165*cos(a),-.108,1.462+.0195*sen(a)) for a in range(0,360,12)],.0030,ouro,8,True)]))
    def babado(c,p):
        c,p=V(c),V(p); d=(p-c).normalized(); s=d.orthogonal().normalized(); f=d.cross(s); return painel('Babado',lambda u,v:p-d*.030+d*.050*v+(s*math.cos(2*pi*u)+f*math.sin(2*pi*u))*(.030+.016*v+.006*v*math.sin(u*2*pi*9)),seda,90,8,.0025,True)
    R.append(grupo('Punhos',[babado(cE,pE),babado(cD,pD),punho(cE,pE,velu,.62,.86,.037,ouro),punho(cD,pD,velu,.62,.86,.037,ouro)]))
    Y=V(pD)+V((.010,-.095,-.028))
    R.append(grupo('Luvas',[mao(1,pE,(-.86,-.36,.22),(.30,.62,.1),luva,dedos=(.35,.25,.30,.45,.3),esc=1.0),mao(-1,pD,(.06,-.88,-.28),(.1,.25,-.95),luva,dedos=(.85,.90,.92,.92,.6),esc=1.0)]))
    top=V((Y.x,Y.y,.968)); R.append(grupo('Bengala',[tubo('Haste',[(top.x-.030,top.y-.03,.004),top],[.0085,.0105],couro,20,30),tubo('Ponteira',[(top.x-.030,top.y-.03,0),(top.x-.028,top.y-.028,.055)],[.0095,.0105],ouro,20,3),[fio('AroB',[top+V((.0130*cos(a),.0130*sen(a),z)) for a in range(0,360,20)],.0042,ouro,8,True) for z in (-.055,-.004)],bola('Castao',top+V((0,0,.018)),(.024,.024,.022),gema)]))
    R.append(grupo('CorrenteRelogio',[fio('Corr',[(.045,-.135,1.10),(.075,-.140,1.062),(.108,-.118,1.085)],.0022,ouro),fio('CorrCapa',[(-.098,-.085,1.440),(-.05,-.158,1.345),(-.02,-.196,1.315),(.04,-.190,1.315),(.098,-.085,1.440)],.0032,ouro),bola('B1',(-.098,-.090,1.440),(.013,.009,.013),ouro),bola('B2',(.098,-.090,1.440),(.013,.009,.013),ouro)]))
    h=mat_cabelo('Cabelo','#8a5a2c','#f3cf8e'); L=[touca(h,lambda az:lerp(54,60,smooth(0,18,abs(az))) if abs(az)<50 else lerp(60,118,smooth(50,95,abs(az))))]; rr=random.Random(4)
    for i,az in enumerate(np.linspace(-76,76,23)):
        k=abs(az)/76; P=[sup(az,lerp(65,60,smooth(0,.3,k))+12*smooth(.6,1,k)+rr.uniform(-2,3),.000),sup(az*1.15,lerp(45,58,k),.018+rr.uniform(0,.008)),sup(az*1.45,lerp(18,54,k),.024),sup(180-(180-abs(az)*1.9)*.45 if az>0 else -(180-(180-abs(az)*1.9)*.45),lerp(34,64,k),.022),sup(math.copysign(180-abs(az)*.35,az),92,.022),sup(math.copysign(180-abs(az)*.45,az),118,.020)+V((0,.014,-.030-rr.uniform(0,.02)))]; L.append(mecha(P,.0175,.0085,h,30,seed=i,ponta=3.2,raiz=.35))
    for s in (-1,1):
        for i in range(4): L.append(mecha([sup(s*(74+i*9),62+i*3,.002),sup(s*(95+i*9),74+i*3,.020),sup(s*(125+i*8),92+i*3,.022),sup(s*(142+i*8),112,.022)+V((0,.010,-.020))],.019,.0085,h,22,seed=40+i,ponta=2.6,raiz=.4))
    for i,az in enumerate(range(118,246,12)): L.append(mecha(pela_cabeca(180,16,az,96,.014)+[sup(az,116,.016)+V((0,.022,-.034-.01*(i%2)))],.0205,.0085,h,20,seed=70+i,ponta=2.4,raiz=.4))
    L+=[mecha([sup(8,50,.002),sup(14,54,.030),sup(26,68,.026),sup(31,84,.020),sup(28,94,.018)],.0085,.005,h,24,seed=91,ponta=1.6,raiz=.25),mecha([sup(3,50,.002),sup(5,56,.024),sup(12,68,.020),sup(15,77,.016)],.006,.004,h,20,seed=92,ponta=1.6,raiz=.25)]
    R.append(grupo('Cabelo',L)); R+=base_redonda(mat('PedestalCor','#2a1230',.28,verniz=.6),ouro); return R

# =============== 5. SIVELA, a soberana da geleira (rainha do gelo) ===============
def sivela():
    T=TORSO_F
    def geada(im,S,c,L,cola):
        l=L();d=ImageDraw.Draw(l); R=random.Random(12)
        for s in (-1,1):
            for _ in range(20): x,z=s*R.uniform(.022,.060),R.uniform(-.060,-.040); q=R.uniform(.0005,.0012); a,b=S(x-q,z+q),S(x+q,z-q); d.ellipse([a[0],a[1],b[0],b[1]],fill=c('#e6fbff',230))
        for k in range(3): a=k*pi/3; d.line([S(math.sin(a)*.0075,.030+math.cos(a)*.0075),S(-math.sin(a)*.0075,.030-math.cos(a)*.0075)],fill=c('#e6fbff',240),width=12)
        cola(l,1)
    pele,cab,pes=corpo_cabeca('#7a4a35','#9fe8f5','#4f8f8c',1,olho='medio',humor='calmo',boca='#8c3f55',blush='#a3405a',maq='#9fe0ee',batom=.7,angulo=.0016,extra=geada)
    def degrade(px=1024):
        r=np.random.default_rng(5); y=np.linspace(1,0,px)[:,None,None]  # v=1 (barra) fica em cima
        a,b,c=[np.array(hexa(q)) for q in ('#152a5e','#5fa9cf','#f2fcff')]; k=y; cor=np.where(k<.55,a+(b-a)*(k/.55),b+(c-b)*((k-.55)/.45)); im=Image.fromarray((np.broadcast_to(cor,(px,px,3))*255).astype('uint8').copy()); d=ImageDraw.Draw(im); R=random.Random(3)
        for _ in range(150):
            x=R.random()*px; h=R.random()**1.6; yy=h*px*.8; q=R.uniform(6,26)*(1.2-h)
            for m in range(3): t=m*pi/3+R.random(); d.line([x-q*math.cos(t),yy-q*math.sin(t)*.35,x+q*math.cos(t),yy+q*math.sin(t)*.35],fill='#ffffff',width=3)
        return im.transpose(Image.FLIP_TOP_BOTTOM)
    vest=mat('VestidoGelo','#5fa9cf',.42,img=degrade().transpose(Image.FLIP_TOP_BOTTOM),brilho_tecido=.6,rel=trama()); azul=tecido('Corpete','#152a5e',rug=.5,brilho=.5); prata=mat('Prata','#d5e4ee',.16,1); gelo=mat('Gelo','#bfefff',.06,trans=.72,verniz=1); gelo2=mat('GeloAzul','#6fc8ee',.08,trans=.55,verniz=1); veu=mat('Manto','#dff3fb',.45,brilho_tecido=.8); luz=mat('LuzGelo','#9af2ff',.2,emis=4); luva=mat('LuvaAzul','#1a3470',.5,brilho_tecido=.5)
    R=[]
    R.append(grupo('Vestido',[saia('SaiaG',T,vest,1.075,.008,.245,(13,.017),.015,prata,(3,1),seed=1,tras=.0,nu=200,nv=70),[costura([p],prata) for p in ()]]))
    def sobre(u,v): az=lerp(36,324,u); z=lerp(1.085,.010+.02*abs(sen(az)),v); s=v; rx,ry,cy=medida(T,max(z,.95)); w=math.sin(math.radians(az)*12); q=.275*s**1.05+.016*w*s**.8; tr=.01*s**2.2*max(0,-cos(az))**2; return V(((rx+.024+q)*sen(az),cy-(ry+.024+q*.92)*cos(az)+tr,z))
    R.append(grupo('Sobressaia',[painel('SobreS',sobre,veu,170,64,.005,borda=prata,rb=.0045,quais='uUV',uvr=(5,4))]))
    R.append(grupo('Corpete',[tronco(T,azul,.008,1.02,1.345,uvr=(5,4)),[fio('Barbatana',[pele_em(T,a*(1+.35*abs(z-1.15)/.2),z,.0100) for z in np.linspace(1.09,1.335,30)],.0026,prata,8) for a in (-62,-24,24,62)]]))
    def dec(u): return pele_em(T,360*u,1.3455,.0095)
    R.append(grupo('Colo',[tronco(T,pele,.0015,1.28,1.472)])); R.append(grupo('FrisoCorpete',[fio('Decote',[dec(i/90) for i in range(90)],.0050,prata,8,True),cinto(T,1.075,.030,prata,.020),[cristal((.10*k,-.122+.045*k*k,1.082),(0.15*k,-.25,-1),.085-.03*abs(k),.0105,gelo2) for k in (-.7,-.35,0,.35,.7)],bola('GemaCinto',(0,-.118,1.080),(.014,.009,.014),luz)]))
    oE,cE,pE=(.140,.006,1.400),(.245,-.005,1.205),(.300,-.180,1.290); oD,cD,pD=(-.140,.006,1.400),(-.250,.030,1.190),(-.318,-.055,1.000)
    R.append(grupo('Bracos',[braco(oE,cE,pE,pele,.76),braco(oD,cD,pD,pele,.76)]))
    G=[]
    for o,c,p in ((oE,cE,pE),(oD,cD,pD)):
        o,c,p=V(o),V(c),V(p); G.append(tubo('LuvaT',[lerp(o,c,.58),c,lerp(c,p,.35),lerp(c,p,.75),p],[.0365,.0285,.0315,.0240,.0185],luva,28,34,rel=dobras(2,4,.03))); q=lerp(o,c,.58); d=(c-o).normalized(); s=d.orthogonal().normalized(); f=d.cross(s); G.append(fio('FrisoLuva',[q+(s*cos(a)+f*sen(a))*.0375 for a in range(0,360,12)],.0038,prata,8,True))
    G+=[mao(1,pE,(.10,-.90,.22),(-.05,-.15,1),luva,dedos=(.20,.28,.34,.26,.25),abre=.22,esc=.90),mao(-1,pD,(-.22,-.35,-.90),(.9,-.15,.1),luva,dedos=(.16,.24,.30,.22,.2),abre=.16,esc=.90)]; R.append(grupo('Luvas',G))
    rr=random.Random(9); C1=[];C2=[]
    for s in (-1,1):
        for i in range(11):
            a=lerp(-60,120,i/10); b=V((s*(.132+.018*cos(a)),.006+.034*sen(a)*.9,1.438)); L=(.060,.085,.125,.165,.205,.185,.150,.115,.085,.065,.05)[i]; (C1 if i%3 else C2).append(cristal(b,(s*(.75+.1*rr.random()),.25*math.sin(math.radians(a)),.95-.05*i),L,.0135+.03*L,gelo if i%3 else gelo2,rr.random()))
        for i in range(6): C1.append(cristal((s*(.118+.012*i),-.050+.006*i,1.428-.010*i),(s*.6,-.55,.5),.035+.010*(i%3),.0095,gelo,rr.random()))
    R.append(grupo('CristaisOmbro',C1+C2))
    def capa(u,v): az=lerp(-96,96,u); z=lerp(1.430,.010,v); s=v; rx=.158+.250*s; ry=.118+.390*s+.13*s**3; w=math.sin(u*pi*11)*.6+math.sin(u*pi*5+2)*.4; e=.022*w*s**.7; return V(((rx+e)*sen(az),.015+(ry+e)*cos(az),z))
    R.append(grupo('Cauda',[painel('CaudaM',capa,vest,150,70,.005,borda=prata,rb=.0045,quais='uUV',uvr=(3,1))]))
    O=V(pE)+V((.015,-.085,.150)); F=[]
    for k in range(6):
        a=k*60; u=V((cos(a),.0,sen(a))); F.append(cristal(O+u*.006,u,.082,.0085,gelo2 if k%2 else gelo,0)); 
        for t,l in ((.035,.026),(.055,.019)):
            for g in (-55,55): w=V((cos(a+g),0,sen(a+g))); F.append(cristal(O+u*t,w,l,.0048,gelo,0))
    F+=[bola('Nucleo',O,(.011,.009,.011),luz)]+[cristal(O+V((.115*cos(a),.03*sen(a*2),.115*sen(a))),(cos(a),.2,sen(a)),.026,.006,gelo2) for a in (20,75,140,200,262,318)]; R.append(grupo('FlocoDeGelo',F))
    h=mat_cabelo('Cabelo','#5fb3aa','#eafffb'); L=[touca(h,lambda az:50 if abs(az)<45 else lerp(50,114,smooth(45,98,abs(az))))]
    for i,(a0,a1,p1,f,w) in enumerate(((22,10,70,.020,.016),(20,-4,74,.022,.018),(18,-18,78,.024,.019),(16,-32,86,.025,.020),(12,-46,98,.024,.020),(8,-58,112,.024,.019),(26,24,68,.018,.015),(28,38,76,.020,.017),(32,52,94,.022,.018),(36,62,112,.022,.018))): L.append(mecha(pela_cabeca(a0,18,a1,p1,f,5,.012)+([sup(a1*1.02,p1+10,.022)] if p1>90 else []),w,.0078,h,26,seed=i,ponta=2.0,raiz=.35))
    for k,(of,wd) in enumerate(((.016,.0235),(.026,.021))):
        for i in range(22):
            az=70+i*(220/21)+k*5; lado=smooth(70,290,az); a=az if az<=180 else az-360; comp=lerp(.020,.085,1-abs(a)/180 if False else (1-lado))  # mais longo de um lado
            b=pela_cabeca(18 if abs(a)<130 else a,12+6*k,a,100,of,4,.012); d=direcao(a,90); b+=[CAB+V((d.x*.108,d.y*.118+.012,-.058)),CAB+V((d.x*.098,d.y*.106+.010,-.100-comp*.55)),CAB+V((d.x*.074,d.y*.082+.006,-.112-comp))]; L.append(mecha(b,wd,.0095,h,26,seed=30+i+k*40,ponta=3.0,raiz=.35))
    R.append(grupo('Cabelo',L))
    K=[fio('Diadema',[sup(a,46-6*cos(a),.024) for a in range(-112,113,4)],.0048,prata)]
    for a,l in ((-78,.045),(-62,.062),(-46,.060),(-31,.090),(-15,.082),(0,.135),(15,.082),(31,.090),(46,.060),(62,.062),(78,.045)): p=sup(a,46-6*cos(a),.022); K.append(cristal(p,(p-CAB)*.35+V((0,0,.10)),l,.0068+.045*l,gelo if int(a)%2 else gelo2,a))
    R.append(grupo('Coroa',K+[bola('GemaCoroa',sup(0,40.5,.031),(.009,.007,.011),luz)]))
    R.append(grupo('Joias',[[x for s in (-1,1) for x in (cristal(CAB+V((s*.0875,.014,-.064)),(0,0,-1),.040,.0055,gelo2),)],fio('ColarS',[pele_em(T,a,1.462-.034*max(0,cos(a))**2,.0050) for a in range(-120,121,6)],.0026,prata),[cristal(pele_em(T,a,1.460-.034*cos(a)**2,.0075),(sen(a)*.2,-.30,-1),.036-.0005*abs(a),.0060,gelo2) for a in (-44,-22,0,22,44)]]))
    Z=[]
    for i in range(26): a=i*360/26+rr.uniform(-5,5); Z.append(cristal(V((.335*sen(a),.335*cos(a),-.004)),(sen(a)*rr.uniform(.2,.7),cos(a)*rr.uniform(.2,.7),1),rr.uniform(.030,.085),rr.uniform(.008,.016),gelo if i%2 else gelo2,i))
    R.append(grupo('CristaisBase',Z)); R+=base_redonda(mat('PedestalCor','#16264d',.20,verniz=.8),prata); return R
TODOS={'orven':orven,'dravan':dravan,'kaena':kaena,'lazaro':lazaro,'sivela':sivela}
