exec(open('base.py').read())
N=int(sys.argv[1]); SPP=int(sys.argv[2]) if len(sys.argv)>2 else 72
HX,HY=-2.2,9 # onde fica o buraco
def aparado(x,y): # caminho aparado e green
    x=np.asarray(x,float); y=np.asarray(y,float); cx=HX+1.2+2.2*np.sin((y-HY)/16)*ss(HY,HY+30,y)
    return np.maximum(1-ss(3.9,4.3,np.hypot((x-HX)/1.25,(y-HY))+.25*perlin(x,y,2)),(1-ss(2.3+y*.03,2.7+y*.03,np.abs(x-cx)+.3*perlin(x/2,y/2,3)))*(1-ss(80,120,y)))
def plano(x,y): return 1-ss(4,11,np.hypot(x-HX,y-HY))
def espalha(me,H,n,x0,x1,y0,y1,s0,s1,ok=None,afunda=.1,seed=1):
    r=np.random.default_rng(seed); k=0;t=0
    while k<n and t<n*40:
        t+=1; x=r.uniform(x0,x1); y=r.uniform(y0,y1)
        if ok is not None and not ok(x,y): continue
        put(me[k%len(me)],(x,y,float(H(x,y))-afunda),(0,0,r.random()*6.28),r.uniform(s0,s1)); k+=1
casca=lambda **k:mat((.12,.075,.045),.95,bump=.8,bscale=6,**k)
if N==1:
    FOG[:]=[(.42,.60,.90),.0008]
    def H(x,y):
        b=1.1*fbm(x/28,y/28,3,1)+ss(35,160,y)*(6+13*fbm(x/90,y/90,4,2)); b=b*(1-plano(x,y))+.15*plano(x,y); return b+ss(260,620,y)*(235*ridged(x/330,y/330,7,3)-30)
    def cor(x,y,z,s):
        n=fbm(x/9,y/9,4,8); c=mix(lin('4f7a24'),lin('86a03c'),ss(-.6,.7,n)); a=aparado(x,y); c=mix(c,mix(lin('5fa030'),lin('74b83c'),(np.floor(y/2.6)%2)),a)
        c=mix(c,lin('6b665e'),ss(.55,.95,s)*ss(200,300,y)); c=mix(c,lin('2f4a1e'),ss(230,330,y)*(1-ss(40,75,z+14*n))*.8); return mix(c,(.86,.9,.97),ss(88,118,z+26*fbm(x/40,y/40,4,9))*(1-ss(1.3,2.,s)*.8))
    ceu(38,215,.15,4.2,nuvens=.75); terreno(H,cor,mat(attr=True,rough=.95,bump=.35,bscale=5,var=.12,vscale=2)); g=mat(lin('6f9a34'),.7,island=.35,trans=.35,var=.15)
    capim(H,g,170000,.2,lambda x,y:aparado(x,y)>.3); capim(H,mat(lin('66ac34'),.8,island=.2,trans=.3,var=.05),90000,.035,lambda x,y:aparado(x,y)<.4,30,.012)
    fl=mat((.95,.93,.85),.6,var=0,trans=.3); r=rng; n=1500; x=r.uniform(-16,16,n); y=r.uniform(-9,22,n); k=(aparado(x,y)<.1)&(perlin(x/4,y/4,4)>.05); p=np.stack([x[k],y[k],H(x[k],y[k])+.22],-1); v,f=folhas(p,.085,r,1); mesh(v,f,[fl,mat((.95,.7,.05),.6,var=0)],r.integers(0,2,len(f)),smooth=False)
    mf=mat(lin('55792a'),.65,island=.35,trans=.4,var=.2,vscale=.6); T=[carvalho(casca(),mf,i) for i in(1,2,3)]
    for x,y,s in((-13,17,1.25),(-19,27,1.4),(12.5,30,1.15)): put(T[int(s*100)%3],(x,y,float(H(x,y))-.1),(0,0,x),s)
    espalha(T,H,90,-120,120,60,240,1.,1.7,lambda x,y:aparado(x,y)<.1 and abs(x-24)>9 and perlin(x/30,y/30,6)>-.05)
    b=(20,62); z=float(H(*b)); br=mat((.8,.77,.7),.85,bump=.4,bscale=3); prim('cone',br,(*b,z+6.5),radius1=3.7,radius2=2.4,depth=13.5,vertices=48); prim('cone',mat((.2,.08,.045),.8,bump=.6,bscale=5),(*b,z+14.7),radius1=2.9,radius2=.2,depth=3,vertices=48); md=mat((.35,.24,.15),.8); pn=mat((.85,.82,.74),.8,trans=.2)
    for q in range(4):
        a=.5+q*math.pi/2; R=lambda u,w:(b[0]+u*math.cos(a)-w*math.sin(a),b[1]-3.1,z+13.2+u*math.sin(a)+w*math.cos(a)); prim('cube',md,R(4,0),(0,-a,0),(4,.09,.13),size=2,smooth=False); prim('cube',pn,R(4.7,.75),(0,-a,0),(3.1,.03,.62),size=2,smooth=False)
        for i in range(9): prim('cube',md,R(1.8+i*.75,.75),(0,-a,0),(.05,.05,.68),size=2,smooth=False)
    for h,w in((3,.5),(7,.45)): prim('cube',mat((.03,.03,.04),.2),(b[0]-.4,b[1]-3.3+h*.08,z+h),(0,0,0),(w,.2,w*1.5),size=2)
    bandeira(HX,HY,float(H(HX,HY))); final('b1.png',(0,30,5.4),spp=SPP)
if N==2:
    FOG[:]=[(.50,.56,.30),.0034]
    def H(x,y): return (.55*fbm(x/9,y/9,4,1)+ss(4,22,np.abs(x-HX))*2.2)*(1-plano(x,y))+ss(60,140,y)*10
    def cor(x,y,z,s):
        n=fbm(x/3,y/3,5,8); c=mix(lin('3a4a1c'),lin('5c4a2c'),ss(-.3,.6,n)); return mix(c,lin('6aa038'),aparado(x,y))
    ceu(48,325,.12,6.5,(1,.88,.62)); terreno(H,cor,mat(attr=True,rough=.95,bump=.6,bscale=4,var=.2),300); g=mat(lin('4f7a2a'),.7,island=.4,trans=.45,var=.2)
    capim(H,g,110000,.24,lambda x,y:(aparado(x,y)>.3)|(perlin(x/3,y/3,9)<-.1)); capim(H,mat(lin('70b03a'),.8,island=.2,trans=.3,var=.05),80000,.035,lambda x,y:aparado(x,y)<.4,30,.012)
    # samambaias
    mf=mat(lin('4d8a2c'),.6,island=.25,trans=.45); P=[]
    for k in range(13):
        a=k*2.4; u=np.linspace(.05,1,18); sp=np.stack([np.cos(a)*u*.8,np.sin(a)*u*.8,.75*np.sin(u*2.3)*.8],-1); la=np.array([-np.sin(a),np.cos(a),0])
        for l in(-1,1):
            w=(.2*(1-u)+.02)[:,None]; e=sp+la*l*w; t=np.array([np.cos(a),np.sin(a),0])*.026; P.append((np.stack([sp-t,sp+t,e+t*.3,e-t*.3],1).reshape(-1,3),np.arange(72).reshape(-1,4),0))
    V,F,M=junta(P); sam=mesh(V,F,mf,add=False,smooth=False); espalha([sam],H,260,-17,17,-7,34,.7,1.7,lambda x,y:aparado(x,y)<.05)
    T=[pinheiro(casca(),mat(lin('2f5426'),.7,island=.35,trans=.25),i,17,34) for i in(1,2,3)]; espalha(T,H,130,-60,60,17,120,.8,1.4,lambda x,y:abs(x-HX-1)>7.5+y*.03 and not(3<x<17 and y<27))
    # arvore gigante
    r=np.random.default_rng(5); mu=mat((.10,.065,.04),.95,bump=1,bscale=2.2,var=.4,vscale=1.2,cor2=lin('3c5a1e')); gx,gy=8.6,15; n=72; th=np.linspace(0,2*np.pi,n,endpoint=False); hs=np.concatenate([np.linspace(-1,4,26),np.linspace(4.4,34,24)]); V=[]
    for h in hs:
        R=2.3+2.7*np.exp(-max(h+.3,0)/1.25)*(.55+.45*np.cos(th*7+1))+.18*np.cos(th*17+h*.35)-.02*h; V.append(np.stack([gx+R*np.cos(th),gy+R*np.sin(th),np.full(n,h+float(H(gx,gy)))],-1))
    i=np.arange(n*len(hs)).reshape(len(hs),n); j=np.roll(i,-1,1); mesh(np.concatenate(V),np.stack([i[:-1],j[:-1],j[1:],i[1:]],-1).reshape(-1,4),mu)
    ve=mat((.55,.02,.012),.35,coat=.4,var=.05); br=mat((.85,.78,.64),.7,var=.05)
    for x,y,s in((-6.6,4.5,1.),(-7.7,5.4,.65),(3.3,3.6,.7),(4.2,4.4,.45),(5.2,9,1.1)):
        z=float(H(x,y)); prim('cone',br,(x,y,z+.45*s),radius1=.2*s,radius2=.13*s,depth=.95*s); o=prim('uv_sphere',ve,(x,y,z+.85*s),(.1,.1,0),(.62*s,.62*s,.42*s),segments=40,ring_count=20)
        for k in range(16): a=k*2.4; q=math.sqrt((k+.5)/16)*.95; prim('uv_sphere',br,(x+math.cos(a)*q*.6*s,y+math.sin(a)*q*.6*s,z+(.85+.42*math.sqrt(max(0,1-q*q)))*s),(0,0,0),(.06*s,.06*s,.03*s),segments=10,ring_count=6)
    pd=[pedra(mat((.16,.16,.14),.95,bump=.8,cor2=lin('46601f')),i) for i in(1,2)]; espalha(pd,H,26,-15,15,-4,28,.25,.8,lambda x,y:aparado(x,y)<.02)
    bandeira(HX,HY,float(H(HX,HY))); final('b2.png',(0,30,6.6),exp=.55,spp=SPP)
if N==3:
    FOG[:]=[(.55,.76,.92),.0011]
    def H(x,y):
        c=17+3.5*np.sin(x/22+.6)+x*.12; h=.5+.35*fbm(x/14,y/14,4,1)*(1-plano(x,y))-ss(-6,24,y-c)*5.2; il=9.5*ss(1,.25,np.hypot((x-21)/19,(y-92)/14)); return np.maximum(h,-4.6+il+1.1*fbm(x/6,y/6,4,3)*(il>.2))
    def cor(x,y,z,s):
        n=fbm(x/5,y/5,4,8); c=mix(lin('e2c795'),lin('d3b27c'),ss(-.6,.6,n)); c=mix(c,lin('a58557'),1-ss(-.55,-.05,z)); c=mix(c,lin('7cb544'),(1-ss(3.9,4.2,np.hypot((x-HX)/1.25,y-HY)+.2*n)));  return mix(c,mix(lin('6d6252'),lin('5c7f35'),ss(2.5,4,z+n)),ss(60,70,y))
    ceu(50,205,.14,4.6,nuvens=.6); terreno(H,cor,mat(attr=True,rough=.95,bump=.5,bscale=7,var=.08,vscale=3),500)
    # mar: cor pela profundidade e espuma na beira
    n=700; d=np.geomspace(18,3000,n); u=np.linspace(-1,1,n); D,U=np.meshgrid(d,u,indexing='ij'); Y=CAM.y+D; X=U*(D*.75+4); pr=-.42-H(X,Y); wv=.10*fbm(X/3.2,Y/1.4,4,5)*(1-ss(120,400,D)); c=mix(lin('8fe0d4'),lin('2fb7c4'),ss(.05,1.6,pr)); c=mix(c,lin('0c6fa0'),ss(1.6,4.1,pr)); c=mix(c,lin('0a4f86'),ss(110,500,D)); f=np.clip((1-ss(.05,.28,np.abs(pr-.12+.16*fbm(X/3,Y/3,4,7))))+(1-ss(.0,.13,np.abs(pr-1.3+.35*fbm(X/6,Y/3,4,9)))),0,1); c=mix(c,(.95,.97,.97),f)
    i=np.arange(n*n).reshape(n,n); mesh(np.stack([X,Y,-.42+wv],-1).reshape(-1,3),np.stack([i[:-1,:-1],i[:-1,1:],i[1:,1:],i[1:,:-1]],-1).reshape(-1,4)[:,::-1],mat(attr=True,rough=.12,spec=.5,var=0,bump=.25,bscale=1.6),col=c.reshape(-1,3))
    mf=mat(lin('5c8c2c'),.5,island=.25,trans=.45); T=[palmeira(mat((.28,.2,.13),.9,bump=.6,bscale=9),mf,i,8.5) for i in(1,2,3)]
    for x,y,a,s in((-9.5,9,-.3,1.05),(-12.2,12,.7,1.2),(-7.6,14,2.4,.85),(13,11,3.4,1.0)): put(T[int(abs(x)*10)%3],(x,y,float(H(x,y))-.2),(0,0,a),s)
    espalha(T,H,16,8,34,84,98,.8,1.3); v,z=(21,90),float(H(21,90)); w=mat((.88,.86,.82),.6,bump=.1); rd=mat((.62,.03,.025),.5)
    for k in range(6): r1,r2=2.1-k*.17,2.1-(k+1)*.17; prim('cone',rd if k%2 else w,(*v,z+1.3+k*2.4),radius1=r1,radius2=r2,depth=2.4,vertices=48)
    prim('cylinder',mat((.05,.05,.05),.5),(*v,z+15),radius=1.7,depth=.3); prim('cylinder',mat((1,.85,.5),.1,emit=2,var=0),(*v,z+16),radius=.8,depth=1.7); prim('cone',rd,(*v,z+17.5),radius1=1.4,radius2=.05,depth=1.4)
    pd=[pedra(mat((.24,.21,.17),.9,bump=.8),i) for i in(1,2,3)]; 
    for x,y,s in((9.5,16.5,1.5),(11.8,18,2.1),(8,18.5,.8),(-15,20,1.6)): put(pd[int(s*10)%3],(x,y,float(H(x,y))+.1),(0,0,x),s)
    capim(H,mat(lin('7cb544'),.8,island=.2,trans=.3,var=.05),50000,.04,lambda x,y:np.hypot((x-HX)/1.25,y-HY)>4,30,.013); bandeira(HX,HY,float(H(HX,HY))); final('b3.png',(0,30,4.6),spp=SPP)
if N==4:
    FOG[:]=[(.90,.52,.26),.0011]
    def H(x,y):
        u=x*.8+y*.45+9*fbm(x/60,y/60,3,2); q=(u/34)%1; du=np.where(q<.72,ss(0,.72,q),1-ss(.72,1,q)); return (du*3.4*ss(4,30,np.hypot(x-HX,y-HY))+.5*fbm(x/16,y/16,3,1))*(1-plano(x,y))+ss(60,200,y)*6*du+ss(260,480,y)*60*ss(.35,.55,ridged(x/160,y/160,4,4))-ss(.0,1,0)
    def cor(x,y,z,s):
        n=fbm(x/8,y/8,4,8); c=mix(lin('d99a56'),lin('c07f40'),ss(-.6,.6,n)); c=mix(c,lin('8a4f2c'),ss(240,300,y)*ss(10,20,z)); return mix(c,lin('8fae48'),1-ss(3.9,4.2,np.hypot((x-HX)/1.25,y-HY)+.2*n))
    ceu(15,250,.13,4.6,(1,.72,.42),dust=3)
    m=mat(attr=True,rough=.95,bump=0,var=.06); nt=m.node_tree; wv=nd(nt,'ShaderNodeTexWave'); wv.inputs['Scale'].default_value=1.15; wv.inputs['Distortion'].default_value=5; wv.inputs['Detail'].default_value=3; wv.inputs['Detail Scale'].default_value=.6; g=nd(nt,'ShaderNodeNewGeometry'); nt.links.new(g.outputs['Position'],wv.inputs['Vector']); bp=nd(nt,'ShaderNodeBump'); bp.inputs['Strength'].default_value=.55; bp.inputs['Distance'].default_value=.12; nt.links.new(wv.outputs[1],bp.inputs['Height']); q=nd(nt,'ShaderNodeSeparateColor'); nt.links.new([n for n in nt.nodes if n.type=='ATTRIBUTE'][0].outputs['Color'],q.inputs[0]); kk=nd(nt,'ShaderNodeClamp'); nt.links.new(math_(nt,'MULTIPLY',math_(nt,'SUBTRACT',q.outputs[0],q.outputs[1]),4.),kk.inputs[0]); nt.links.new(math_(nt,'MULTIPLY',kk.outputs[0],.55),bp.inputs['Strength']); nt.links.new(bp.outputs[0],nt.nodes['Principled BSDF'].inputs['Normal']); terreno(H,cor,m,700)
    st=[mat(lin(h),.9,bump=.7,bscale=1.2,var=.2,vscale=.7) for h in('d2a566','c09358','dcb277')]; ou=mat((.95,.62,.16),.25,1,var=.05)
    for x,y,b,a in((15,92,21,.5),(-24,130,19,.35),(44,150,16,.6)):
        z=float(H(x,y))-1.5; n=30; V=[];F=[];M=[]
        for k in range(n):
            r=b*(1-k/n); h0,h1=z+k*b*1.22/n,z+(k+1)*b*1.22/n; o=len(V)
            for h in(h0,h1):
                for q in range(4): t=a+q*math.pi/2+math.pi/4; V.append((x+math.cos(t)*r*1.35,y+math.sin(t)*r*1.35,h))
            F+= [[o+q,o+(q+1)%4,o+4+(q+1)%4,o+4+q] for q in range(4)]+[[o+4,o+5,o+6,o+7]]; M+=[3 if k>=n-5 else (k*7+q*3)%3 for q in range(5)]
        mesh(V,F,st+[ou],M,smooth=False)
    cv=mat(lin('4c6b34'),.8,var=.1); esp=mat((.8,.72,.5),.8)
    def cacto(x,y,s):
        z=float(H(x,y))-.2; r=np.random.default_rng(int(abs(x)*9)); 
        def braco(p,rr):
            p=np.asarray(p,float); m=40; t=np.linspace(0,1,m); idx=t*(len(p)-1); q=np.stack([np.interp(idx,np.arange(len(p)),p[:,i]) for i in range(3)],-1)
            for _ in range(5): q[1:-1]=(q[:-2]+q[1:-1]*2+q[2:])/4
            v,f=tubo(q,rr*np.sqrt(np.clip(1-ss(.9,1.001,t),.0004,1)),36); g=np.tile(np.arange(36),m); c=np.repeat(q,36,0); v=c+(v-c)*(1-.17*(g%3==0))[:,None]; mesh(v*s+np.array([x,y,z]),f,cv); e=(v[::3]-c[::3]); k=r.random(len(e))<.8; pp=(c[::3]+e*1.03)[k]*s+np.array([x,y,z]); vv,ff=folhas(pp,.05*s,r,3); mesh(vv,ff,esp,smooth=False)
        braco([(0,0,0),(0,0,2),(.03,0,4.6)],.36); braco([(0,0,1.7),(.9,0,1.75),(1.1,0,2.3),(1.1,0,3.5)],.24); braco([(0,0,2.2),(-.8,0,2.2),(-1,0,2.8),(-1,0,3.7)],.22)
    cacto(-8.6,11,1.15); cacto(8.8,15,.95); cacto(-17,30,1.2)
    pd=[pedra(mat(lin('8f5a34'),.95,bump=.8,var=.2),i) for i in(1,2,3)]; espalha(pd,H,30,-18,20,-4,40,.15,.7,lambda x,y:np.hypot(x-HX,y-HY)>6)
    capim(H,mat(lin('93b84a'),.8,island=.2,trans=.3,var=.05),50000,.04,lambda x,y:np.hypot((x-HX)/1.25,y-HY)>4,30,.013); bandeira(HX,HY,float(H(HX,HY)),cor=(.75,.05,.03)); final('b4.png',(0,30,5.2),exp=.35,spp=SPP)
if N==5:
    FOG[:]=[(.60,.74,.95),.0010]
    def H(x,y): return (1.2*fbm(x/22,y/22,4,1))*(1-plano(x,y))+ss(25,110,y)*8*(1+fbm(x/50,y/50,3,2))+ss(110,420,y)*(260*ridged(x/240+.35,y/240,8,6)-25)
    def cor(x,y,z,s):
        n=fbm(x/14,y/14,5,8); c=mix((.80,.86,.95),(.90,.93,.98),ss(-.5,.5,n)); return mix(mix(c,lin('4a4d55'),ss(1.,1.45,s+.35*n)*ss(60,130,y)),lin('6cb478'),(1-ss(3.5,4.2,np.hypot((x-HX)/1.25,y-HY)+.3*n))*.75)
    ceu(24,235,.13,4.2,(1,.88,.74),nuvens=.35); terreno(H,cor,mat(attr=True,rough=.7,bump=.25,bscale=2.5,var=.03,sss=.1),900)
    T=[pinheiro(casca(),mat(lin('2c4a34'),.7,island=.3,neve=.75),i,11) for i in(1,2,3)]
    for x,y,s in((-10.5,13,1.),(-14,18,1.3),(-7.5,24,.8),(11.5,14,1.1),(15.5,20,1.35),(8.5,27,.75)): put(T[int(s*10)%3],(x,y,float(H(x,y))-.2),(0,0,x),s)
    espalha(T,H,230,-95,95,38,190,.8,1.5,lambda x,y:abs(x-2)>8+perlin(x/20,y/20,4)*10,.3)
    ma=mat((.17,.1,.06),.85,bump=.6,bscale=4); ne=mat((.86,.9,.97),.7,var=.02,bump=.2,sss=.1); x,y=6.2,33; z=float(H(x,y))-.2 # cabana
    for k in range(9): 
        for l in(-1,1): prim('cylinder',ma,(x,y+l*2.4,z+.25+k*.42),(0,math.pi/2,0),radius=.23,depth=7); prim('cylinder',ma,(x+l*3.2,y,z+.42+k*.42),(math.pi/2,0,0),radius=.23,depth=5.4)
    V=[(x-3.2,y-2.4,z+3.9),(x+3.2,y-2.4,z+3.9),(x+3.2,y,z+6.2),(x-3.2,y,z+6.2),(x-3.2,y+2.4,z+3.9),(x+3.2,y+2.4,z+3.9)]; mesh(V,[[0,3,4,4],[1,2,5,5]],ma,smooth=False)
    for l in(-1,1): prim('cube',ne,(x,y+l*1.55,z+5.15),(l*-.76,0,0),(4.1,2.05,.24),size=2,bev=.15)
    lu=mat((1,.55,.16),.4,emit=5,var=0)
    for q in(-1.8,1.8): prim('cube',lu,(x+q,y-2.62,z+2.1),(0,0,0),(.6,.05,.6),size=2); prim('cube',ma,(x+q,y-2.68,z+2.1),(0,0,0),(.05,.05,.62),size=2); prim('cube',ma,(x+q,y-2.68,z+2.1),(0,0,0),(.62,.05,.05),size=2)
    prim('cube',mat((.09,.05,.03),.8),(x,y-2.62,z+1.4),(0,0,0),(.6,.06,1.15),size=2); prim('cube',mat((.3,.28,.27),.9,bump=.8,bscale=4),(x+2,y+.8,z+6.3),(0,0,0),(.5,.5,1.3),size=2)
    pd=[pedra(mat((.2,.21,.24),.9,bump=.7,neve=1.),i) for i in(1,2,3)]; espalha(pd,H,14,-14,14,-3,26,.3,1.1,lambda x,y:np.hypot(x-HX,y-HY)>6)
    r=rng; n=260; d=r.uniform(3,28,n); p=np.stack([r.uniform(-1,1,n)*d*.6,CAM.y+d,CAM.z+r.uniform(-.25,.42,n)*d],-1); v,f=folhas(p,.03,r,1); mesh(v,f,mat((1,1,1),.8,emit=.5,var=0),smooth=False)
    bandeira(HX,HY,float(H(HX,HY)),cor=(.8,.04,.03)); final('b5.png',(0,30,6),exp=.05,spp=SPP)
if N==6:
    FOG[:]=[(.95,.55,.80),.0012]
    def H(x,y): return (.7*fbm(x/16,y/16,2,1)+ss(3,30,np.hypot(x-HX,y-HY))*1.2)*(1-plano(x,y))+ss(30,120,y)*9*(1+.9*fbm(x/34,y/34,2,2))+ss(120,260,y)*22*(1+fbm(x/60,y/60,2,3))
    def cor(x,y,z,s): 
        n=fbm(x/20,y/20,3,8); c=mix(lin('ee7fb2'),lin('f6a6cb'),ss(-.5,.5,n)); c=mix(c,lin('f6efe0'),ss(.3,.36,fbm(x/26,y/26,2,5))*ss(30,60,y)); return mix(c,mix(lin('5fcf9f'),lin('86e0b8'),np.floor(y/1.6)%2),1-ss(3.9,4.05,np.hypot((x-HX)/1.25,y-HY)))
    ceu(40,215,1.,3.6,(1,.93,.88),chapado=[(0,(.95,.55,.76)),(.22,(.52,.42,.92)),(.7,(.16,.26,.80))],nuvens=.55,ncor=(1,.88,.95)); terreno(H,cor,mat(attr=True,rough=.35,bump=.06,bscale=1.5,var=.02,sss=.35,coat=.3),500)
    r=rng; cs=[mat(lin(h),.2,var=0,coat=1) for h in('f0365a','35b7f0','ffd23c','56cf5e','ff8a2a','a55cf0','ffffff')] # granulado
    n=900; x=r.uniform(-20,20,n); y=r.uniform(-9,40,n); sp=[]
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,radius=.06); o=bpy.context.object; o.data.transform(__import__('mathutils').Matrix.Diagonal((1,1,2.6,1))); o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons)); bs=o.data; bpy.data.objects.remove(o)
    for m in cs: q=bs.copy(); q.materials.append(m); sp.append(q)
    for a,b in zip(x,y):
        if np.hypot((a-HX)/1.25,b-HY)>4.2: put(sp[r.integers(7)],(a,b,float(H(a,b))+.04),(1.57,r.random()*6.3,r.random()*6.3),r.uniform(.9,1.7))
    def pirulito(x,y,s,c1,c2):
        z=float(H(x,y)); prim('cylinder',mat((.93,.92,.9),.4,var=0),(x,y,z+2.2*s),radius=.1*s,depth=4.6*s); m=mat((1,1,1),.12,var=0,coat=1,sss=.2); nt=m.node_tree; L=nt.links; g=nd(nt,'ShaderNodeTexCoord'); sx=nd(nt,'ShaderNodeSeparateXYZ'); L.new(g.outputs['Object'],sx.inputs[0]); an=math_(nt,'ARCTAN2',sx.outputs[1],sx.outputs[0]); ra=math_(nt,'SQRT',math_(nt,'ADD',math_(nt,'POWER',sx.outputs[0],2.),math_(nt,'POWER',sx.outputs[1],2.))); w=math_(nt,'GREATER_THAN',math_(nt,'SINE',math_(nt,'ADD',math_(nt,'MULTIPLY',an,3.),math_(nt,'MULTIPLY',ra,7.))),0.); mx=nd(nt,'ShaderNodeMix',data_type='RGBA'); L.new(w,mx.inputs[0]); mx.inputs[6].default_value=(*lin(c1),1); mx.inputs[7].default_value=(*lin(c2),1); L.new(mx.outputs[2],nt.nodes['Principled BSDF'].inputs['Base Color'])
        prim('uv_sphere',m,(x,y,z+5.4*s),(math.pi/2,0,.15),(1.35*s,1.35*s,.34*s),segments=64,ring_count=32)
    pirulito(-9,12,1.05,'f0305c','fff4f4'); pirulito(-12.6,17,1.25,'7a3cf0','ffe45c'); pirulito(9.2,13,.95,'18a8f0','ffffff'); pirulito(15,30,1.5,'ff7a1a','fff0c8')
    def listra(x,y,s,rot): # bengala
        z=float(H(x,y))-.2; t=np.linspace(0,1,70); q=np.where(t[:,None]<.65,np.stack([0*t,0*t,t/.65*4],-1),np.stack([.75-.75*np.cos((t-.65)/.35*np.pi*1.05),0*t,4+.75*np.sin((t-.65)/.35*np.pi*1.05)],-1)); v,f=tubo(q,np.full(70,.23),28); k=((np.repeat(np.arange(69),28)*1.0+np.tile(np.arange(28),69)*.25)%7<3.5).astype(int); o=mesh(v,f,[mat((.93,.93,.93),.12,var=0,coat=1),mat((.7,.015,.03),.12,var=0,coat=1)],k,loc=(x,y,z)); o.scale=(s,)*3; o.rotation_euler=(0,0,rot)
    listra(6.6,8.5,.8,.4); listra(-6.9,7.6,.62,2.8); listra(11.8,19,1.2,2.9)
    ch=mat(lin('5a2a14'),.25,var=.05,coat=.6); wa=mat(lin('d99a4e'),.7,bump=.5,bscale=6)
    def casquinha(x,y,s):
        z=float(H(x,y))-.4; prim('cone',wa,(x,y,z+2.4*s),radius1=.45*s,radius2=1.75*s,depth=5*s,vertices=48)
        for k,h in enumerate(('fdf0d8','f58ab0','8a4a28')): o=prim('uv_sphere',mat(lin(h),.45,var=.04,bump=.35,bscale=2.5,sss=.3),(x+(.25-k*.2)*s,y,z+(5.3+k*1.5)*s),(0,0,0),(1.95*s-k*.32*s,)*3,segments=64,ring_count=32)
        prim('uv_sphere',mat((.6,.01,.02),.1,var=0,coat=1),(x-.1*s,y,z+9.9*s),radius=.45*s)
    casquinha(17,52,1.35)
    ro=mat(lin('e8a860'),.6,bump=.1); 
    for x,y,s,g,rt in((-20,44,3.2,'f56aa0',(1.25,0,.3)),(4,60,3.6,'6a3418',(1.3,0,-.3)),(-6,85,4.5,'8fd8f0',(1.35,0,.2))):
        z=float(H(x,y))+s*.75; prim('torus',ro,(x,y,z),rt,(1,1,1),major_radius=s,minor_radius=s*.45,major_segments=64,minor_segments=24); gl=mat(lin(g),.15,var=0,coat=1,sss=.2); nrm=Vector((0,0,1)); nrm.rotate(__import__('mathutils').Euler(rt)); prim('torus',gl,Vector((x,y,z))+nrm*s*.1,rt,(1,1,1),major_radius=s,minor_radius=s*.42,major_segments=64,minor_segments=24)
        for k in range(60):
            a=r.random()*6.28; b=r.uniform(.4,2.7); p=Vector(((s+s*.43*math.cos(b))*math.cos(a),(s+s*.43*math.cos(b))*math.sin(a),s*.43*math.sin(b)+s*.1)); p.rotate(__import__('mathutils').Euler(rt)); put(sp[r.integers(7)],Vector((x,y,z))+p,(r.random()*6,r.random()*6,0),s*.55)
    for k in range(26): 
        x,y=r.uniform(-17,17),r.uniform(0,34)
        if np.hypot(x-HX,y-HY)>6: c=lin(('f0365a','56cf5e','ffd23c','ff8a2a','a55cf0')[k%5]); s=r.uniform(.3,.6); prim('uv_sphere',mat(c,.25,var=0,sss=.4,coat=.5),(x,y,float(H(x,y))+s*.35),(0,0,0),(s,s,s*.8),segments=32,ring_count=16)
    bandeira(HX,HY,float(H(HX,HY)),cor=(.95,.5,.02)); final('b6.png',(0,30,5.8),exp=-.35,spp=SPP)
if N==7:
    FOG[:]=[(.20,.055,.035),.0016]; VX,VY=14,215
    def H(x,y):
        r=np.hypot(x-VX,y-VY); a=np.arctan2(x-VX,y-VY); c=56*np.clip(1-r/135,0,1)**1.55; c=np.where(r<9,c-(9-r)*1.2,c); c=c+ss(135,40,r)*ss(6,30,r)*(3*np.abs(fbm(a*5,r/30,4,2))+1.*fbm(x/9,y/9,4,3)); return (1.6*np.abs(fbm(x/7,y/7,5,1))*(1-plano(x,y)))+c+ss(230,400,y)*50*ridged(x/140,y/140,5,4)
    def lava(x,y):
        r=np.hypot(x-VX,y-VY); a=np.arctan2(x-VX,-(y-VY)); w=a+.35*fbm(r/26,2.2,3,5)+.12*fbm(r/7,1.2,3,6); l=np.zeros_like(r)
        for c,k in((-.62,.075),(-.16,.11),(.30,.075),(.8,.07)): l=np.maximum(l,1-ss(k*.55,k*1.1,np.abs(w-c)*(r/40+.45)))
        l=np.maximum(l*(1-ss(115,130,r)),1-ss(6,9,r)); cx=8.2+4.5*np.sin(y/11+.8)+(y-10)*.06; rio=(1-ss(1.3+y*.012,1.9+y*.014,np.abs(x-cx)+.5*fbm(x/2,y/2,4,7)))*ss(-14,-8,y)*(1-ss(70,84,y)); return np.maximum(l,rio)
    def cor(x,y,z,s): n=fbm(x/5,y/5,5,8); c=mix(lin('38322f'),lin('5c504a'),ss(-.5,.6,n)); return mix(c,lin('7fa348'),(1-ss(3.9,4.2,np.hypot((x-HX)/1.25,y-HY)+.2*n)))
    H0=H; H=lambda x,y:H0(x,y)-lava(x,y)*np.where(np.asarray(y)<90,1.1,.8)*(1-plano(x,y))
    ceu(32,215,1.1,2.6,(1,.80,.64),chapado=[(0,(.66,.20,.06)),(.12,(.27,.085,.06)),(.45,(.07,.045,.06))],nuvens=.55,ncor=(.10,.05,.05))
    m=mat(attr=True,rough=.8,bump=.9,bscale=3,var=.25); nt=m.node_tree; L=nt.links; at=nd(nt,'ShaderNodeAttribute',attribute_name='Lava'); n=nd(nt,'ShaderNodeTexNoise'); n.inputs['Scale'].default_value=.9; n.inputs['Detail'].default_value=10; g=nd(nt,'ShaderNodeNewGeometry'); L.new(g.outputs['Position'],n.inputs['Vector']); r=nd(nt,'ShaderNodeValToRGB'); e=r.color_ramp.elements; e[0].position=.36; e[0].color=(.12,.006,0,1); e[1].position=.66; e[1].color=(1,.42,.05,1); q=e.new(.5); q.color=(1,.11,.006,1); L.new(n.outputs[0],r.inputs[0]); b=nt.nodes['Principled BSDF']; L.new(r.outputs[0],b.inputs['Emission Color']); L.new(math_(nt,'MULTIPLY',at.outputs['Fac'],3.),b.inputs['Emission Strength'])
    o=terreno(H,cor,m,600); me=o.data; v=np.empty(len(me.vertices)*3,np.float32); me.vertices.foreach_get('co',v); v=v.reshape(-1,3); a=me.attributes.new('Lava','FLOAT','POINT'); a.data.foreach_set('value',(lava(v[:,0],v[:,1])*(1-plano(v[:,0],v[:,1]))).astype(np.float32))
    # coluna de cinzas
    vm=bpy.data.materials.new('v'); vm.use_nodes=True; nt=vm.node_tree; nt.nodes.clear(); L=nt.links; out=nd(nt,'ShaderNodeOutputMaterial'); pv=nd(nt,'ShaderNodeVolumePrincipled'); tc=nd(nt,'ShaderNodeTexCoord'); nn=nd(nt,'ShaderNodeTexNoise'); nn.inputs['Scale'].default_value=2.6; nn.inputs['Detail'].default_value=7; L.new(tc.outputs['Object'],nn.inputs['Vector']); s=nd(nt,'ShaderNodeSeparateXYZ'); L.new(tc.outputs['Object'],s.inputs[0]); z=s.outputs[2]
    rad=math_(nt,'SQRT',math_(nt,'ADD',math_(nt,'POWER',math_(nt,'ADD',s.outputs[0],math_(nt,'MULTIPLY',math_(nt,'POWER',math_(nt,'ADD',z,1.),2.),.08)),2.),math_(nt,'POWER',s.outputs[1],2.))); lim=math_(nt,'ADD',math_(nt,'MULTIPLY',math_(nt,'ADD',z,1.),.30),.10); den=math_(nt,'SUBTRACT',lim,rad); den=math_(nt,'ADD',den,math_(nt,'MULTIPLY',math_(nt,'SUBTRACT',nn.outputs[0],.55),.95)); den=math_(nt,'MAXIMUM',math_(nt,'MULTIPLY',den,1.6),0.); L.new(den,pv.inputs['Density']); pv.inputs['Color'].default_value=(.30,.24,.23,1); pv.inputs['Emission Color'].default_value=(1,.2,.03,1); L.new(math_(nt,'MULTIPLY',den,math_(nt,'MAXIMUM',math_(nt,'MULTIPLY',math_(nt,'SUBTRACT',-.55,z),1.1),0.)),pv.inputs['Emission Strength']); L.new(pv.outputs[0],out.inputs['Volume'])
    zt=float(np.max(H(np.full(9,VX),np.linspace(VY-14,VY+14,9)))); prim('cube',vm,(VX,VY,zt+21),(0,0,0),(30,24,24),size=2,smooth=False); sc.cycles.volume_step_rate=2; sc.cycles.volume_bounces=1
    pl=bpy.data.lights.new('p','POINT'); pl.energy=300000; pl.color=(1,.3,.06); pl.shadow_soft_size=6; q=bpy.data.objects.new('p',pl); q.location=(VX,VY-6,zt+9); sc.collection.objects.link(q)
    r=rng; n=420; d=r.uniform(4,120,n); p=np.stack([r.uniform(-.5,.6,n)*d,CAM.y+d,CAM.z+r.uniform(-.1,.4,n)*d],-1); s=np.clip(.018+.0028*d,0,.3); vv,f=folhas(p,1.,r,1.8); c=np.repeat(p,4,0); vv=c+(vv-c)*np.repeat(s,4)[:,None]*.5; mesh(vv,f,mat((1,.3,.04),.8,emit=12,var=0,fog=False),smooth=False); n=140; h=r.random(n); a=r.uniform(-1,1,n); p=np.stack([VX+a*(4+h*13),np.full(n,VY-20),zt+1+h*17*(1-a*a*.7)],-1); vv,f=folhas(p,.55,r,2.2); mesh(vv,f,mat((1,.25,.03),.8,emit=14,var=0,fog=False),smooth=False)
    pd=[pedra(mat((.035,.03,.03),.7,bump=.9),i) for i in(1,2,3)]; espalha(pd,H,46,-20,20,-5,44,.3,1.5,lambda x,y:np.hypot(x-HX,y-HY)>6 and lava(np.array(x),np.array(y))<.05)
    bandeira(HX,HY,float(H(HX,HY)),cor=(.95,.6,.05)); final('b7.png',(0,30,5.7),exp=.6,spp=SPP)
if N==8:
    FOG[:]=[(0,0,0),0]
    cr=np.random.default_rng(11); CR=[(cr.uniform(-60,60),cr.uniform(-6,150),cr.uniform(.6,2.6)) for _ in range(95)]+[(8.8,6,2.7),(-10.5,16,3.4),(13,28,5),(-26,50,9),(22,75,13)]; CR=[c for c in CR if math.hypot(c[0]-HX,c[1]-HY)>4.5+c[2]]
    def H(x,y):
        x=np.asarray(x,float); y=np.asarray(y,float); h=1.1*fbm(x/26,y/26,5,1)*(1-plano(x,y))+.10*fbm(x/1.6,y/1.6,4,2)*(1-plano(x,y))+ss(90,260,y)*48*ridged(x/120,y/120,6,4)
        for a,b,r in CR: q=np.hypot(x-a,y-b)/r; h=h+r*np.where(q<1,-.36*(1-q*q)+.10*q**6,.10*np.exp(-(q-1)*4.2))
        return h
    def cor(x,y,z,s): n=fbm(x/6,y/6,5,8); c=mix(lin('7d7690'),lin('a49db4'),ss(-.6,.6,n)); return mix(c,lin('5ec08a'),1-ss(3.9,4.1,np.hypot((x-HX)/1.25,y-HY)))
    nt,bg=ceu(20,238,1.,4.4,(1,.95,.9),chapado=[(0,(.012,.006,.03)),(1,(.002,.002,.012))]); L=nt.links; tc=nd(nt,'ShaderNodeTexCoord')
    vo=nd(nt,'ShaderNodeTexVoronoi'); vo.inputs['Scale'].default_value=62; L.new(tc.outputs['Generated'],vo.inputs['Vector']); st=math_(nt,'LESS_THAN',vo.outputs['Distance'],.07); wn=nd(nt,'ShaderNodeSeparateColor'); L.new(vo.outputs['Color'],wn.inputs[0]); st=math_(nt,'MULTIPLY',st,math_(nt,'MULTIPLY',math_(nt,'POWER',wn.outputs[0],3.),7.)); base=bg.inputs[0].links[0].from_socket
    n1=nd(nt,'ShaderNodeTexNoise'); n1.inputs['Scale'].default_value=2.3; n1.inputs['Detail'].default_value=12; n1.inputs['Distortion'].default_value=.7; L.new(tc.outputs['Generated'],n1.inputs['Vector']); r=nd(nt,'ShaderNodeValToRGB'); e=r.color_ramp.elements; e[0].position=.46; e[0].color=(0,0,0,1); e[1].position=.8; e[1].color=(.75,.35,.95,1); q=e.new(.6); q.color=(.16,.045,.36,1); L.new(n1.outputs[0],r.inputs[0])
    ad=nd(nt,'ShaderNodeVectorMath',operation='ADD'); L.new(base,ad.inputs[0]); L.new(r.outputs[0],ad.inputs[1]); ad2=nd(nt,'ShaderNodeVectorMath',operation='ADD'); cb=nd(nt,'ShaderNodeCombineXYZ'); [L.new(st,cb.inputs[i]) for i in range(3)]; L.new(ad.outputs[0],ad2.inputs[0]); L.new(cb.outputs[0],ad2.inputs[1]); L.new(ad2.outputs[0],bg.inputs[0])
    terreno(H,cor,mat(attr=True,rough=.95,bump=.5,bscale=5,var=.12),400)
    def planeta(loc,R,cores,faixa,rot):
        m=mat((1,1,1),.8,var=0); nt=m.node_tree; L=nt.links; t=nd(nt,'ShaderNodeTexCoord'); mp=nd(nt,'ShaderNodeMapping'); mp.inputs['Scale'].default_value=(.35,.35,3.2) if faixa else (1.6,1.6,1.6); L.new(t.outputs['Object'],mp.inputs[0]); n=nd(nt,'ShaderNodeTexNoise'); n.inputs['Scale'].default_value=1.5; n.inputs['Detail'].default_value=9; n.inputs['Distortion'].default_value=.5; L.new(mp.outputs[0],n.inputs['Vector']); r=nd(nt,'ShaderNodeValToRGB'); e=r.color_ramp.elements
        while len(e)<len(cores): e.new(.5)
        for i,c in enumerate(cores): e[i].position=.3+.4*i/(len(cores)-1); e[i].color=(*lin(c),1)
        L.new(n.outputs[0],r.inputs[0]); L.new(r.outputs[0],nt.nodes['Principled BSDF'].inputs['Base Color']); prim('uv_sphere',m,loc,rot,(1,1,1),radius=R,segments=96,ring_count=48); return m
    P=(-56,215,46); rot=(-.36,.42,0); planeta(P,17,['a8623a','e8bd84','c98a52','f4dcb0','9a5a3c'],True,rot)
    n=160; k=26; rr=np.linspace(23,38,k); th=np.linspace(0,2*np.pi,n,endpoint=False); T_,R_=np.meshgrid(th,rr); V=np.stack([R_*np.cos(T_),R_*np.sin(T_),0*R_],-1).reshape(-1,3); i=np.arange(k*n).reshape(k,n); j=np.roll(i,-1,1); f=np.stack([i[:-1],j[:-1],j[1:],i[1:]],-1).reshape(-1,4); mi=np.repeat(np.array([0,1,0,2,1,0,1,3,2,0,1,1,0,2,0,3,3,0,1,0,2,1,2,3,2]),n); o=mesh(V,f,[mat(lin('d8b98c'),.9,var=0,alpha=.85),mat(lin('b08a68'),.9,var=0,alpha=.7),mat(lin('8a6a58'),.9,var=0,alpha=.4),mat((0,0,0),1,var=0,alpha=.02)],mi,loc=P); o.rotation_euler=rot
    planeta((60,250,52),8,['1d4f9a','2f7fc0','f0f4f8','3c8a4a'],False,(0,0,0))
    # foguete
    x,y=10.5,24; z=float(H(x,y)); w=mat((.86,.87,.9),.28,.15,var=.03,coat=.4); rd=mat((.62,.02,.02),.3,coat=.6,var=0); mt=mat((.45,.46,.5),.3,1,var=.05); t=np.linspace(0,1,40); rad=1.45*np.sin(np.pi*np.clip(.18+t*.82,0,1))**.62; pts=np.stack([0*t,0*t,1.7+t*9.5],-1); v,f=tubo(pts,np.maximum(rad,.02),48); k=np.repeat(np.arange(39),48); mesh(v,f,[w,rd,mt],np.where(k>29,1,np.where((k==12)|(k==27),2,0)),loc=(x,y,z)); prim('cone',mt,(x,y,z+1.35),radius1=.95,radius2=.62,depth=1.)
    for q in range(3): 
        a=q*2.094-.9; d=np.array([math.cos(a),math.sin(a),0]); h=np.array([0,0,1.]); l=np.array([-math.sin(a),math.cos(a),0])*.07; c=np.array([x,y,z]); pf=[(1.1,4.6),(2.5,2.2),(2.75,.05),(2.35,.05),(1.9,1.5),(1.,2.)]; V=[c+d*u+h*g+l*s for s in(-1,1) for u,g in pf]; mesh(V,[[0,1,4,5],[1,2,3,4],[6,7,10,11],[7,8,9,10]]+[[i,(i+1)%6,(i+1)%6+6,i+6] for i in range(6)],rd,smooth=False)
    prim('torus',mt,(x-.55,y-1.32,z+7.1),(math.pi/2,0,-.38),(1,1,1),major_radius=.48,minor_radius=.08); prim('uv_sphere',mat((.05,.35,.6),.05,var=0,coat=1,emit=.5),(x-.53,y-1.27,z+7.1),(0,0,0),(.46,.2,.46))
    pd=[pedra(mat(lin('6a6480'),.95,bump=.8),i) for i in(1,2,3)]; espalha(pd,H,40,-18,20,-5,45,.12,.6,lambda x,y:np.hypot(x-HX,y-HY)>5.5)
    fl=bpy.data.lights.new('f','AREA'); fl.energy=700; fl.color=(.6,.5,1); fl.size=14; q=bpy.data.objects.new('f',fl); q.location=(-6,-10,14); q.rotation_euler=(.5,-.2,0); sc.collection.objects.link(q)
    bandeira(HX,HY,float(H(HX,HY)),cor=(.95,.5,.02)); final('b8.png',(0,30,6.0),exp=.25,spp=SPP)
if N==9:
    FOG[:]=[(.018,.20,.33),.0115]
    def H(x,y):
        h=.9*fbm(x/15,y/15,5,1)*(1-plano(x,y))+.05*np.sin(y*3.4+2*fbm(x/5,y/5,3,2))*(1-plano(x,y)); lado=ss(11,34,np.abs(x-1)); return h+lado*ss(4,60,y)*13*ridged(x/22,y/22,6,4)
    def cor(x,y,z,s):
        n=fbm(x/5,y/5,5,8); c=mix(lin('d9cfa0'),lin('b3b48c'),ss(-.6,.6,n)); c=mix(c,lin('5d7f82'),ss(.5,1.1,s+.3*n)); return mix(c,lin('58b88c'),1-ss(3.9,4.1,np.hypot((x-HX)/1.25,y-HY)))
    ceu(68,170,1.,4.2,(.72,.95,1),chapado=[(0,(.02,.17,.27)),(.35,(.05,.38,.52)),(1,(.35,.85,.95))])
    terreno(H,cor,mat(attr=True,rough=.9,bump=.5,bscale=5,var=.1),220)
    # palácio afundado
    X0,Y0=3,58; z=float(H(X0,Y0)); w=mat(lin('c9d8cc'),.75,bump=.4,bscale=3,cor2=lin('8fb0a4')); ou=mat(lin('e0b050'),.3,1,var=.1); tl=mat(lin('4fa0a8'),.5,bump=.2)
    for k in range(3): prim('cube',w,(X0,Y0,z+.3+k*.6),s=(13-k*.9,7-k*.9,.35),size=2,bev=.05)
    for k in range(-3,4):
        for l,yy in((0,-4.6),(1,4.6)):
            h=3.4 if (k==2 and l==0) else 8; prim('cylinder',w,(X0+k*3.4,Y0+yy,z+1.9+h/2),radius=.62,depth=h,vertices=20); prim('cylinder',w,(X0+k*3.4,Y0+yy,z+2.1),radius=.95,depth=.4)
            if h==8: prim('cylinder',w,(X0+k*3.4,Y0+yy,z+9.8),radius=.95,depth=.45)
    prim('cube',w,(X0,Y0,z+10.6),s=(11.8,6,.7),size=2,bev=.05); prim('cube',ou,(X0,Y0,z+10.6),s=(11,6.1,.18),size=2)
    mesh([(X0-12,Y0-6,z+11.3),(X0+12,Y0-6,z+11.3),(X0,Y0-6,z+15),(X0-12,Y0+6,z+11.3),(X0+12,Y0+6,z+11.3),(X0,Y0+6,z+15)],[[0,1,2],[3,5,4]],w,smooth=False); mesh([(X0-12.4,Y0-6.4,z+11.2),(X0,Y0-6.4,z+15.2),(X0,Y0+6.4,z+15.2),(X0-12.4,Y0+6.4,z+11.2),(X0+12.4,Y0-6.4,z+11.2),(X0+12.4,Y0+6.4,z+11.2)],[[0,1,2,3],[1,4,5,2]],tl,smooth=False)
    for k,(dx,h) in enumerate(((-9.5,15),(-3.3,20),(3.3,22),(9.5,16))):
        prim('cylinder',w,(X0+dx,Y0+11,z+h/2),radius=2.2,depth=h,vertices=32); prim('uv_sphere',tl,(X0+dx,Y0+11,z+h),(0,0,0),(1,1,1.15),radius=2.5); prim('cone',ou,(X0+dx,Y0+11,z+h+3.6),radius1=.25,radius2=.02,depth=2)
    # corais, algas e pedras
    r=np.random.default_rng(5); CO=[lin(c) for c in('ff6f61','ffa24d','e85a9b','b46ae0','f5d060')]; MC=[mat(c,.7,bump=.5,bscale=9,sss=.1) for c in CO]
    def galho(cor,s,seed):
        q=np.random.default_rng(seed); P=[]
        def g(p,d,L,R,n):
            e=p+d*L; P.append((*tubo([p,(p+e)/2+q.normal(0,.05,3)*L,e],[R,R*.86,R*.7],8),0))
            if n:
                for _ in range(3): t=d+q.normal(0,.55,3)+[0,0,.25]; t/=np.linalg.norm(t); g(e,t,L*.74,R*.68,n-1)
        for k in range(4): a=k*1.57+q.random(); d=np.array([math.cos(a)*.5,math.sin(a)*.5,1.]); g(np.zeros(3)-[0,0,.15],d/np.linalg.norm(d),.75*s,.13*s,4)
        V,F,M=junta(P); return mesh(V,F,MC[cor],add=False)
    G=[galho(k%5,1+.15*(k%3),k) for k in range(7)]
    for k,(x,y,s) in enumerate(((-7,5,1.1),(-9.4,8,1.7),(-5.2,10.5,.9),(9.5,7,1.2),(12.2,10,1.9),(15.5,14,2.1),(-13,14,2.3),(-16,20,2.6),(11,17,1.4),(18,24,2.8),(-11,24,1.8),(-22,30,3),(23,34,3.4))): put(G[k%7],(x,y,float(H(x,y))-.05),(0,0,k*1.7),s)
    pd=[pedra(mat(lin('5d7674'),.95,bump=.8,cor2=lin('7a9a80')),i) for i in(1,2,3)]; espalha(pd,H,34,-18,20,2,50,.3,1.2,lambda x,y:np.hypot(x-HX,y-HY)>5.5)
    for k in range(9): x,y=(-1)**k*r.uniform(6,16),r.uniform(5,26); prim('uv_sphere',MC[k%5],(x,y,float(H(x,y))+.2),(0,0,0),(1,1,.75),radius=r.uniform(.4,.9))
    ma=mat(lin('3f8f4a'),.5,island=.25,trans=.5); vs=[];fs=[];o=0
    for k in range(190):
        x=(-1)**k*r.uniform(5.5,24); y=r.uniform(4,40); b=float(H(x,y)); L=r.uniform(2,5.5); u=np.linspace(0,1,14); f=r.random()*6; a=r.random()*3
        cx=x+.35*np.sin(u*5+f)*u*1.4; wd=.11*np.sin(np.pi*np.clip(u*.92+.08,0,1))**.5; V=np.concatenate([np.stack([cx-np.cos(a)*wd,y-np.sin(a)*wd+0*u,b-.1+L*u],-1),np.stack([cx+np.cos(a)*wd,y+np.sin(a)*wd+0*u,b-.1+L*u],-1)]); vs.append(V); fs+=[[o+i,o+14+i,o+15+i,o+i+1] for i in range(13)]; o+=28
    mesh(np.concatenate(vs),fs,ma)
    # cardume, baleia e bolhas
    for k in range(70):
        c=(-9,30,11) if k<40 else (11,22,7.5); p=[c[0]+r.normal(0,3),c[1]+r.normal(0,3),c[2]+r.normal(0,1)]; o=prim('uv_sphere',MC[4] if k<40 else mat(lin('6fd0ff'),.3,var=0),p,(0,0,r.normal(0,.2)),(.42,.09,.2),radius=.8,segments=12,ring_count=8); prim('cone',o.data.materials[0],(p[0]+.42,p[1],p[2]),(0,-math.pi/2,0),(1,.25,1),radius1=.2,radius2=.02,depth=.3,vertices=8)
    bm=mat(lin('2f5575'),.55,bump=.1); P=(-15,52,19); t=np.linspace(0,1,30); pts=np.stack([t*17-8,0*t,.9*np.sin(t*2.6)],-1); rad=2.5*np.sin(np.pi*np.clip(.1+t*.88,0,1))**.75*(1-.55*t); v,f=tubo(pts,np.maximum(rad,.05),28); o=mesh(v,f,bm,loc=P); o.rotation_euler=(0,-.1,-.5)
    for l in(-1,1): q=prim('uv_sphere',bm,(0,0,0),(0,0,l*.5),(1.7,.75,.12),radius=1.); q.parent=o; q.location=(8.6,l*1.3,.5); q=prim('uv_sphere',bm,(0,0,0),(l*.4,0,l*.9),(2.2,.7,.14),radius=1.); q.parent=o; q.location=(-3.4,l*3,-1)
    vb=mat((.7,.95,1),.05,var=0,alpha=.35,spec=1)
    for k in range(60): b=((-6.2,8),(9,12),(3,30))[k%3]; prim('uv_sphere',vb,(b[0]+r.normal(0,.35),b[1]+r.normal(0,.3),1+r.random()*9),radius=r.uniform(.05,.17),segments=16,ring_count=10)
    # raios de luz descendo
    rm=bpy.data.materials.new('r'); rm.use_nodes=True; nt=rm.node_tree; L=nt.links; e=nd(nt,'ShaderNodeEmission'); e.inputs[0].default_value=(.55,.95,1,1); tr=nd(nt,'ShaderNodeBsdfTransparent'); mx=nd(nt,'ShaderNodeMixShader'); tc=nd(nt,'ShaderNodeTexCoord'); sp=nd(nt,'ShaderNodeSeparateXYZ'); L.new(tc.outputs['UV'],sp.inputs[0]); L.new(math_(nt,'MULTIPLY',math_(nt,'POWER',math_(nt,'SINE',math_(nt,'MULTIPLY',sp.outputs[0],math.pi)),2.),math_(nt,'MULTIPLY',sp.outputs[1],.13)),mx.inputs[0]); L.new(tr.outputs[0],mx.inputs[1]); L.new(e.outputs[0],mx.inputs[2]); L.new(mx.outputs[0],nt.nodes['Material Output'].inputs[0])
    for k in range(9): bpy.ops.mesh.primitive_plane_add(size=1,location=(-20+k*5.4,24+k%3*9,14),rotation=(math.pi/2,.3,0)); o=bpy.context.object; o.scale=(1.6+k%3*1.2,34,1); o.data.materials.append(rm); o.visible_shadow=False
    bandeira(HX,HY,float(H(HX,HY)),cor=(.95,.5,.02)); final('b9.png',(0,30,6.2),exp=.35,spp=SPP)
if N==10:
    FOG[:]=[(.075,.035,.16),.0042]
    def H(x,y): return .03*fbm(x/3,y/3,4,2)*(1-plano(x,y))+0*x
    def cor(x,y,z,s):
        n=fbm(x/4,y/4,5,8); c=mix(lin('3c4052'),lin('2a2d3c'),ss(-.6,.6,n)); return mix(c,lin('3fae74'),1-ss(3.9,4.1,np.hypot((x-HX)/1.25,y-HY)))
    ceu(18,215,1.,.7,(.7,.75,1),chapado=[(0,(.24,.07,.26)),(.18,(.075,.03,.17)),(1,(.008,.008,.04))])
    CI=[lin(c) for c in('34d3ff','ff4fbf','8a63ff','4dffb0','ffb347')]; NE=[mat(c,.4,var=0,emit=3.2) for c in CI]
    terreno(H,cor,mat(attr=True,rough=.16,spec=.6,bump=.04,bscale=3,var=.1,coat=.5),320)
    r=np.random.default_rng(21); metal=mat((.12,.13,.17),.35,.8,var=.05)
    def fachada(tom,seed):
        m=mat((.03,.035,.06),.12,.4,var=.05,coat=.6); nt=m.node_tree; L=nt.links; b=nt.nodes['Principled BSDF']; tc=nd(nt,'ShaderNodeTexCoord'); g=nd(nt,'ShaderNodeNewGeometry'); br=nd(nt,'ShaderNodeSeparateXYZ'); L.new(g.outputs['Position'],br.inputs[0])
        u=math_(nt,'MULTIPLY',math_(nt,'ADD',br.outputs[0],br.outputs[1]),.2); v=math_(nt,'MULTIPLY',br.outputs[2],.42); q=nd(nt,'ShaderNodeCombineXYZ'); L.new(math_(nt,'FLOOR',u),q.inputs[0]); L.new(math_(nt,'FLOOR',v),q.inputs[1]); q.inputs[2].default_value=seed; wn=nd(nt,'ShaderNodeTexWhiteNoise'); L.new(q.outputs[0],wn.inputs['Vector'])
        jan=math_(nt,'MULTIPLY',math_(nt,'MULTIPLY',math_(nt,'GREATER_THAN',math_(nt,'FRACT',u),.1),math_(nt,'GREATER_THAN',math_(nt,'FRACT',v),.5)),math_(nt,'GREATER_THAN',wn.outputs[0],.3)); mx=nd(nt,'ShaderNodeMix',data_type='RGBA'); L.new(math_(nt,'GREATER_THAN',wn.outputs[0],.88),mx.inputs[0]); mx.inputs[6].default_value=(1,.72,.38,1); mx.inputs[7].default_value=(*tom,1); L.new(mx.outputs[2],b.inputs['Emission Color']); L.new(math_(nt,'MULTIPLY',jan,.95),b.inputs['Emission Strength']); return m
    FA=[fachada(CI[k%4],k) for k in range(6)]
    def predio(x,y,l,p,h,k):
        prim('cube',FA[k%6],(x,y,h/2),s=(l/2,p/2,h/2),size=2,smooth=False); t=NE[k%4]
        for a,b in((-1,-1),(1,-1)): prim('cube',t,(x+a*l/2,y+b*p/2,h/2),s=(.09,.09,h/2),size=2,smooth=False)
        prim('cube',t,(x,y-p/2-.02,h),s=(l/2+.1,.1,.12),size=2,smooth=False); prim('cube',metal,(x,y,h+.8),s=(l*.32,p*.32,.8),size=2); prim('cylinder',metal,(x,y,h+4),radius=.1,depth=6); prim('uv_sphere',mat((1,.1,.1),.3,var=0,emit=14),(x,y,h+7),radius=.22,segments=12,ring_count=8)
    for k in range(34):
        s=(-1)**k; d=18+k*3.2; predio(s*r.uniform(13+d*.10,19+d*.34),d,r.uniform(5,9),r.uniform(5,9),r.uniform(12,24)+d*.22,k)
    for k in range(16): predio(-60+k*8+r.uniform(-1,1),150+r.uniform(-8,12),8,8,r.uniform(30,62),k+3)
    # torre central com anel
    X0,Y0=3,112; prim('cylinder',FA[1],(X0,Y0,29),radius=5.2,depth=58,vertices=48,smooth=False)
    for k in range(7): prim('torus',NE[k%2],(X0,Y0,6+k*8),major_radius=5.35,minor_radius=.16,major_segments=64)
    prim('cylinder',metal,(X0,Y0,59),radius=8,depth=2.6,vertices=64); prim('torus',NE[2],(X0,Y0,59),major_radius=8.1,minor_radius=.25,major_segments=64); prim('cone',metal,(X0,Y0,68),radius1=2.8,radius2=.1,depth=16); prim('torus',NE[0],(X0,Y0,41),(.18,.1,0),major_radius=11.5,minor_radius=.42,major_segments=96); prim('torus',NE[1],(X0,Y0,41),(.18,.1,0),major_radius=12.6,minor_radius=.16,major_segments=96)
    # letreiros, faixas no chão, carros voadores e árvores de luz
    for x,y,z,w,h,k in((-11.6,20,9,.12,3.2,1),(12.4,24,11,.12,3.8,0),(-13,34,13,.12,4,3),(14.6,40,15,.12,4.6,4)): prim('cube',metal,(x,y,z),s=(1.5,.2,h+.3),size=2); prim('cube',NE[k],(x,y-.3,z),s=(1.15,.06,h),size=2); [prim('cube',mat((.02,.02,.04),.5,var=0),(x,y-.42,z-h*.7+q*h*.47),s=(.7,.05,.16),size=2) for q in range(4)]
    for l in(-1,1):
        for k in range(16): prim('cube',NE[0 if l<0 else 1],(l*(6.4+k*.02),k*6-4,.05),s=(.07,1.9,.03),size=2,smooth=False)
    cw=mat((.75,.78,.85),.2,.7,var=0,coat=1); vd=mat((.02,.03,.05),.05,var=0,coat=1)
    for x,y,z,a,k in((-7,17,7.2,.35,0),(8.5,27,10.5,-.3,1),(-4,44,17,.2,2),(13,58,22,-.4,3),(-15,66,25,.3,1)):
        e=bpy.data.objects.new('e',None); sc.collection.objects.link(e); e.location=(x,y,z); e.rotation_euler=(0,.05,a)
        for t,m,p,s in(('uv_sphere',cw,(0,0,0),(1.9,.85,.36)),('uv_sphere',vd,(-.15,0,.27),(.95,.62,.36)),('cube',NE[k],(0,0,-.32),(1.3,.5,.04)),('cube',mat((1,.95,.8),.2,var=0,emit=16),(-1.72,0,0),(.08,.4,.07)),('cube',mat((1,.05,.05),.2,var=0,emit=12),(1.74,0,.04),(.06,.42,.06))): o=prim(t,m,(0,0,0),(0,0,0),s,**({'radius':1} if t=='uv_sphere' else {'size':2})); o.parent=e; o.location=p
    for x,y in((-8.5,9),(9.5,11),(-9,27),(10,32)):
        prim('cylinder',metal,(x,y,2.4),radius=.09,depth=4.8); prim('torus',NE[(int(y))%4],(x,y-.05,4.9),(math.pi/2,0,0),major_radius=.55,minor_radius=.08)
    for k,(x,y,c) in enumerate(((-7,2,1),(8,3,0),(-12,18,2),(12,20,1),(0,60,0),(3,95,1))):
        l=bpy.data.lights.new('l','AREA'); l.energy=260+y*24; l.color=tuple(CI[c]); l.size=4; q=bpy.data.objects.new('l',l); q.location=(x,y,8+y*.1); q.rotation_euler=(.35,0,0); sc.collection.objects.link(q)
    prim('cylinder',mat(lin('35b56a'),.7,var=.15,bump=.3,bscale=30,emit=.25),(HX,HY,.03),(0,0,0),(1.25,1,1),radius=4,depth=.05,vertices=64); prim('torus',NE[3],(HX,HY,.07),(0,0,0),(1.25,1,1),major_radius=4.05,minor_radius=.07,major_segments=96); l=bpy.data.lights.new('l','SPOT'); l.energy=2600; l.spot_size=.9; q=bpy.data.objects.new('l',l); q.location=(HX,HY-2,13); sc.collection.objects.link(q)
    bandeira(HX,HY,.06,cor=(.95,.5,.02)); final('b10.png',(0,30,6.6),exp=.5,spp=SPP)
