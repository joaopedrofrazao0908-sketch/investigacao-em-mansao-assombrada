"""Ferramentas de modelagem: cabeça, cabelo, corpo, roupa, materiais, luz e exportação.
Medidas em metros, Z para cima, frente do personagem = -Y."""
import bpy, math, os, random
import numpy as np
from mathutils import Vector as V, noise
from PIL import Image, ImageDraw, ImageFilter
pi=math.pi; TEX=None
def smooth(a,b,x):
    t=min(1,max(0,(x-a)/(b-a))); return t*t*(3-2*t)
def lerp(a,b,t): return a+(b-a)*t
def hexa(h): return tuple(int(h[i:i+2],16)/255 for i in (1,3,5))
def lin(h): return tuple(((c/12.92) if c<=.04045 else ((c+.055)/1.055)**2.4) for c in hexa(h))

# ---------- materiais ----------
def mat(nome,cor,rug=.5,metal=0,pele=False,img=None,emis=0,verniz=0,alfa=1,brilho_tecido=0,rel=None,trans=0):
    m=bpy.data.materials.new(nome); 
    if not m.node_tree: m.use_nodes=True
    nt=m.node_tree; b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'); I=b.inputs
    I['Base Color'].default_value=(*lin(cor),1); I['Roughness'].default_value=rug; I['Metallic'].default_value=metal
    if pele: I['Subsurface Weight'].default_value=.18; I['Subsurface Radius'].default_value=(.012,.005,.003); I['Subsurface Scale'].default_value=1
    if verniz: I['Coat Weight'].default_value=verniz; I['Coat Roughness'].default_value=.12
    if brilho_tecido: I['Sheen Weight'].default_value=brilho_tecido
    if emis: I['Emission Color'].default_value=(*lin(cor),1); I['Emission Strength'].default_value=emis
    if trans: I['Transmission Weight'].default_value=trans; I['IOR'].default_value=1.31
    if img is not None:
        p=os.path.join(TEX,nome+'.png'); img.save(p); t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(p); nt.links.new(t.outputs['Color'],b.inputs['Base Color'])
    if rel is not None:
        p=os.path.join(TEX,nome+'_normal.png'); rel.save(p); t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(p); t.image.colorspace_settings.name='Non-Color'
        n=nt.nodes.new('ShaderNodeNormalMap'); n.inputs['Strength'].default_value=.6; nt.links.new(t.outputs['Color'],n.inputs['Color']); nt.links.new(n.outputs['Normal'],b.inputs['Normal'])
    m.diffuse_color=(*lin(cor),1); return m
def normal_de(alt,f=2.0):
    """mapa de normais a partir de um relevo (array 0..1) que se repete"""
    dx=(np.roll(alt,-1,1)-np.roll(alt,1,1))*f; dy=(np.roll(alt,-1,0)-np.roll(alt,1,0))*f
    n=np.dstack([-dx,dy,np.ones_like(alt)]); n/=np.linalg.norm(n,axis=2,keepdims=True)
    return Image.fromarray(((n*.5+.5)*255).astype('uint8'))
def trama(px=512,fios=64):
    y,x=np.mgrid[0:px,0:px]/px*fios*2*pi
    return normal_de(.5+.25*np.sin(x)*np.sign(np.sin(y/2))+.25*np.sin(y)*np.sign(np.sin(x/2)),1.2)

# ---------- malhas ----------
def malha(nome,vs,fs,uvs=None,m=None,suave=True):
    me=bpy.data.meshes.new(nome); me.from_pydata([tuple(v) for v in vs],[],fs); me.validate()
    if uvs:
        l=me.uv_layers.new(name='UV')
        for p in me.polygons:
            for li in p.loop_indices: l.data[li].uv=uvs[me.loops[li].vertex_index]
    for p in me.polygons: p.use_smooth=suave
    o=bpy.data.objects.new(nome,me); bpy.context.scene.collection.objects.link(o)
    if m: me.materials.append(m)
    return o
def aplicar(o):
    bpy.context.view_layer.objects.active=o; dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data=me; return o
def mod(o,t,**k):
    m=o.modifiers.new(t,t)
    for a,b in k.items(): setattr(m,a,b)
    return aplicar(o)
def normais(o):
    import bmesh
    b=bmesh.new(); b.from_mesh(o.data); bmesh.ops.recalc_face_normals(b,faces=b.faces); b.to_mesh(o.data); b.free(); return o
def juntar(nome,objs):
    objs=[o for o in objs if o]
    with bpy.context.temp_override(active_object=objs[0],object=objs[0],selected_objects=objs,selected_editable_objects=objs): bpy.ops.object.join()
    objs[0].name=nome; return objs[0]
def cat(P,t):
    """spline Catmull-Rom por pontos (escalares, tuplas ou vetores)"""
    n=len(P)-1; x=min(max(t,0),1)*n; i=min(int(x),n-1); f=x-i
    g=lambda k:np.array(P[min(max(k,0),n)],dtype=float)
    a,b,c,d=g(i-1),g(i),g(i+1),g(i+2)
    return .5*((2*b)+(-a+c)*f+(2*a-5*b+4*c-d)*f*f+(-a+3*b-3*c+d)*f**3)
def tubo(nome,pts,raios,m,nu=20,nv=24,ref=V((0,-1,0)),exp=2,rel=None,tampa=True,uvr=(1,1)):
    """tubo com seção elíptica. raios: lista de r ou (lateral,frente)"""
    R=[(r,r) if not isinstance(r,(tuple,list)) else r for r in raios]; vs=[];uv=[]
    for j in range(nv+1):
        t=j/nv; c=V(cat(pts,t)); tg=(V(cat(pts,min(1,t+.01)))-V(cat(pts,max(0,t-.01)))).normalized()
        s=tg.cross(ref); s=s.normalized() if s.length>1e-4 else V((1,0,0)); f=s.cross(tg).normalized(); rx,ry=cat(R,t)
        for i in range(nu):
            a=2*pi*i/nu; ca,sa=math.cos(a),math.sin(a); e=2/exp; x=math.copysign(abs(ca)**e,ca); y=math.copysign(abs(sa)**e,sa); k=1+(rel(a,t) if rel else 0)
            vs.append(c+s*(x*rx*k)+f*(y*ry*k)); uv.append((i/nu*uvr[0],t*uvr[1]))
    fs=[(j*nu+i,j*nu+(i+1)%nu,(j+1)*nu+(i+1)%nu,(j+1)*nu+i) for j in range(nv) for i in range(nu)]
    if tampa: fs+=[tuple(range(nu))[::-1],tuple(nv*nu+i for i in range(nu))]
    return normais(malha(nome,vs,fs,uv,m))
def painel(nome,fn,m,nu=48,nv=40,esp=.006,fecha=False,uvr=(1,1),borda=None,rb=.004,quais='uvUV',sub=0):
    """superfície fn(u,v)->ponto, com espessura e friso opcional nas bordas"""
    vs=[fn(i/nu,j/nv) for j in range(nv+1) for i in range(nu+1)]; w=nu+1
    fs=[(j*w+i,j*w+i+1,(j+1)*w+i+1,(j+1)*w+i) for j in range(nv) for i in range(nu)]
    o=malha(nome,vs,fs,[(i/nu*uvr[0],j/nv*uvr[1]) for j in range(nv+1) for i in range(nu+1)],m)
    if fecha: o=mod(o,'WELD',merge_threshold=.0004)
    if esp: o=mod(o,'SOLIDIFY',thickness=esp,offset=0)
    for p in o.data.polygons:p.use_smooth=True
    r=[o]
    if borda:
        E={'u':lambda t:fn(0,t),'U':lambda t:fn(1,t),'v':lambda t:fn(t,0),'V':lambda t:fn(t,1)}
        for q in quais:
            n=(nv if q in 'uU' else nu); P=[E[q](k/n) for k in range(n+1)]; r.append(fio(nome+q,P,rb,borda))
    return r
def fio(nome,P,r,m,nu=8,fechado=False):
    """cordão fino que segue os pontos"""
    P=[V(p) for p in P]; vs=[];n=len(P);s=None
    for j,p in enumerate(P):
        a=P[(j-1)%n] if fechado or j else p; b=P[(j+1)%n] if fechado or j<n-1 else p; t=(b-a).normalized()
        if s is None: s=t.orthogonal().normalized()
        s=(s-t*s.dot(t)).normalized(); f=t.cross(s); q=r(j/(n-1)) if callable(r) else r
        vs+=[p+(s*math.cos(2*pi*i/nu)+f*math.sin(2*pi*i/nu))*q for i in range(nu)]
    fs=[(j*nu+i,j*nu+(i+1)%nu,((j+1)%n)*nu+(i+1)%nu,((j+1)%n)*nu+i) for j in range(n if fechado else n-1) for i in range(nu)]
    if not fechado: fs+=[tuple(range(nu))[::-1],tuple((n-1)*nu+i for i in range(nu))]
    return normais(malha(nome,vs,fs,[(0,0)]*len(vs),m))
def bola(nome,c,r,m,nu=24,nv=16,rot=None):
    r=(r,r,r) if not isinstance(r,(tuple,list)) else r; vs=[]
    for j in range(nv+1):
        for i in range(nu):
            p=V((math.sin(pi*j/nv)*math.cos(2*pi*i/nu)*r[0],math.sin(pi*j/nv)*math.sin(2*pi*i/nu)*r[1],math.cos(pi*j/nv)*r[2]))
            if rot: p.rotate(rot)
            vs.append(p+V(c))
    fs=[(j*nu+i,(j+1)*nu+i,(j+1)*nu+(i+1)%nu,j*nu+(i+1)%nu) for j in range(nv) for i in range(nu)]
    o=malha(nome,vs,fs,[(0,0)]*len(vs),m); return mod(o,'WELD',merge_threshold=1e-5)
def placa(nome,pts,esp,m,chanfro=.0015,matriz=None):
    """peça recortada no plano XZ com chanfro (fivelas, lâminas, cristais)"""
    n=len(pts); vs=[V((x,-esp/2,z)) for x,z in pts]+[V((x,esp/2,z)) for x,z in pts]
    fs=[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)]
    o=normais(malha(nome,vs,fs,[(0,0)]*(2*n),m,False))
    if chanfro: o=mod(o,'BEVEL',width=chanfro,segments=2)
    if matriz: o.data.transform(matriz)
    return o

# ---------- cabeça ----------
CAB=V((0,0,1.665))   # centro
def g2(x,z,cx,cz,sx,sz): return math.exp(-((x-cx)/sx)**2-((z-cz)/sz)**2)
def ponto_cabeca(d,extra=0,f=1):
    """ponto da superfície na direção d (unitário). f: 0 rosto masculino, 1 feminino"""
    x,y,z=d; t=max(0,-z); c=max(0,z)
    lx=.0795*(1-(.36+.05*f)*t**2.1); 
    X=math.copysign(abs(x)**.93,x)*lx; Z=z*(.118 if z<0 else .122)
    if y<0: Y=-abs(y)**.88*(.087-.004*t)          # frente do rosto, mais chapada
    else:   Y=y*(.108-.060*smooth(.15,.95,t))      # nuca recua para o pescoço
    if y<0:
        k=smooth(0,.45,-y); D=0
        for s in (-1,1):
            D-=.0062*g2(X,Z,s*.0335,-.018,.021,.0165)     # órbita dos olhos
            D+=.0022*g2(X,Z,s*.041,-.052,.022,.020)       # bochecha
            D+=(.0022-.0012*f)*g2(X,Z,s*.030,.010,.022,.008) # sobrancelha
            D-=.0011*g2(X,Z,s*.0075,-.0485,.004,.004)
        D+=.0125*g2(X,Z,0,-.0455,.0068,.0085)+.0050*g2(X,Z,0,-.030,.0050,.017)   # nariz
        D+=.0026*g2(X,Z,0,-.0685,.013,.0030)+.0030*g2(X,Z,0,-.0765,.011,.0035)-.0016*g2(X,Z,0,-.0725,.015,.0014)-.0022*g2(X,Z,0,-.0865,.014,.005)
        D+=.0065*g2(X,Z,0,-.108,.016,.013)               # queixo
        Y-=D*k
    p=V((X,Y,Z)); return p+V(d)*extra
def direcao(az,pol):
    """az 0 = frente, positivo = esquerda do personagem (+X); pol 0 = topo, graus"""
    a,p=math.radians(az),math.radians(pol); return V((math.sin(p)*math.sin(a),-math.sin(p)*math.cos(a),math.cos(p)))
def sup(az,pol,off=0): return CAB+ponto_cabeca(direcao(az,pol),off)
W,H=2000,2800; ESC=10000
def px(x,z): return (W/2+x*ESC, H/2-z*ESC)
def cabeca(m,f=1,m_orelha=None):
    nu,nv=144,104; vs=[];uv=[]
    for j in range(nv+1):
        for i in range(nu):
            b=2*pi*i/nu; b=b-.42*math.sin(b)   # mais vértices na frente
            p=pi*j/nv; d=V((math.sin(p)*math.sin(b),-math.sin(p)*math.cos(b),math.cos(p))); q=ponto_cabeca(d,0,f); vs.append(q+CAB); a=px(q.x,q.z); uv.append((a[0]/W,1-a[1]/H))
    fs=[(j*nu+i,(j+1)*nu+i,(j+1)*nu+(i+1)%nu,j*nu+(i+1)%nu) for j in range(nv) for i in range(nu)]
    o=normais(mod(malha('Cabeca',vs,fs,uv,m),'WELD',merge_threshold=1e-6)); r=[o]
    for s in (-1,1):
        P=[CAB+V((s*(.0765+.011*math.sin(pi*min(1,t*1.15))),.006+.012*(1-t)+.006*math.sin(pi*t),-.006-.052*t+.006)) for t in np.linspace(0,1,14)]
        r.append(tubo('Orelha',P,[(.004,.006),(.006,.014),(.0065,.015),(.005,.010),(.004,.005)],m_orelha or m,14,16,ref=V((-s,0,0))))
    return r
def pintar_rosto(pele,iris,cab,olho='grande',boca='#c9706a',blush='#ff8a80',humor='calmo',maq=None,sombra=None,pupila='redonda',batom=0,angulo=0,extra=None):
    ss=2; im=Image.new('RGB',(W*ss,H*ss),pele); L=lambda:Image.new('RGBA',(W*ss,H*ss),(0,0,0,0)); S=lambda x,z:tuple(v*ss for v in px(x,z))
    c=lambda h,a=255:tuple(int(v*255) for v in hexa(h))+(a,)
    def cola(l,blur=0):
        if blur:l=l.filter(ImageFilter.GaussianBlur(blur*ss))
        im.paste(l,(0,0),l)
    def el(d,x,z,rx,rz,cor): a=S(x-rx,z+rz);b=S(x+rx,z-rz);d.ellipse([a[0],a[1],b[0],b[1]],fill=cor)
    sb=sombra or '#%02x%02x%02x'%tuple(int(v*255*k) for v,k in zip(hexa(pele),(.84,.66,.62)))
    l=L();d=ImageDraw.Draw(l)
    for s in (-1,1): el(d,s*.045,-.050,.019,.009,c(blush,62))
    el(d,0,-.049,.007,.005,c(blush,60)); cola(l,55)
    l=L();d=ImageDraw.Draw(l)
    for s in (-1,1): el(d,s*.034,-.006,.021,.010,c(maq or sb,150 if maq else 95))
    el(d,0,-.088,.010,.0028,c(sb,90)); cola(l,26)
    hh={'grande':.0155,'medio':.0125,'afiado':.0098}[olho]; ww={'grande':.0180,'medio':.0182,'afiado':.0190}[olho]; zc=-.019
    linha='#%02x%02x%02x'%tuple(int(v*255*.30+k) for v,k in zip(hexa(cab),(22,12,16)))
    def curva(pts,n=40): return [S(*cat(pts,i/n)) for i in range(n+1)]
    for s in (-1,1):
        ex=.0345; A=angulo
        X=lambda u:s*(ex+u*ww)         # u -1 canto interno, 1 externo
        topo=[(X(-1),zc-hh*.35),(X(-.72),zc+hh*.48),(X(-.15),zc+hh*.93),(X(.45),zc+hh*.90+A*.4),(X(1),zc+hh*.18+A)]
        baixo=[(X(1),zc+hh*.18+A),(X(.62),zc-hh*.72+A*.3),(X(0),zc-hh*.95),(X(-.6),zc-hh*.78),(X(-1),zc-hh*.35)]
        olhoP=curva(topo)+curva(baixo); mask=Image.new('L',im.size,0); ImageDraw.Draw(mask).polygon(olhoP,fill=255); mask=mask.filter(ImageFilter.GaussianBlur(1.5*ss))
        e=Image.new('RGB',im.size,'#fbf8f6'); d=ImageDraw.Draw(e); ix=s*(ex-.0012); iz=zc+hh*.02; rx=min(hh*.80,.0112); rz=max(hh*.98,.0118)
        def E(x,z,a,b,cor): p,q=S(x-a,z+b),S(x+a,z-b); d.ellipse([p[0],p[1],q[0],q[1]],fill=cor)
        esc=tuple(int(v*255*.20) for v in hexa(iris)); E(ix,iz,rx,rz,esc)
        for k in range(44):   # degradê da íris
            t=k/43; cc=tuple(int(255*lerp(v*lerp(.42,1.0,t),min(1,v*.75+.38),max(0,t-.45)*1.3)) for v in hexa(iris)); E(ix,iz-rz*.20*t,rx*.90*(1-t*.62),rz*.91*(1-t*.55),cc) if t>0 else E(ix,iz,rx*.90,rz*.91,cc)
        R=random.Random(4)
        for k in range(70):
            a=R.uniform(0,2*pi); q0,q1=R.uniform(.42,.55),R.uniform(.70,.90); v=R.choice((.55,1.25)); cc=tuple(min(255,int(255*w*v)) for w in hexa(iris)); d.line([S(ix+math.cos(a)*rx*q0,iz+math.sin(a)*rz*q0),S(ix+math.cos(a)*rx*q1,iz+math.sin(a)*rz*q1)],fill=cc,width=2*ss)
        if pupila=='fenda': E(ix,iz,rx*.15,rz*.62,(14,6,12))
        elif pupila=='anel': E(ix,iz,rx*.44,rz*.44,tuple(min(255,int(v*255*1.1+70)) for v in hexa(iris))); E(ix,iz,rx*.32,rz*.32,(14,8,16))
        else: E(ix,iz,rx*.36,rz*.42,(14,8,16))
        sh=Image.new('L',im.size,0); ImageDraw.Draw(sh).polygon(curva(topo)+[(p[0],p[1]+hh*.50*ESC*ss) for p in curva(topo)][::-1],fill=130); e=Image.composite(Image.new('RGB',im.size,'#2a1a30'),e,sh.filter(ImageFilter.GaussianBlur(9*ss)))
        d=ImageDraw.Draw(e); E(ix-.0042,iz+rz*.42,rx*.27,rz*.25,(255,255,255)); E(ix+.0044,iz-rz*.42,rx*.13,rz*.12,(255,255,255))
        im.paste(e,(0,0),mask)
        l=L();d=ImageDraw.Draw(l); g=.0026 if olho!='afiado' else .0023
        ct=[cat(topo,i/40) for i in range(41)]; cima=[(p[0],p[1]+g*(.35+1.0*math.sin(pi*min(1,(i/40)*.62+.12)))+ (g*.5 if i>30 else 0)) for i,p in enumerate(ct)]
        ponta=(X(1.20),zc+hh*.50+A*1.5); d.polygon([S(*p) for p in ct]+[S(X(1.03),zc+hh*.10+A)]+[S(*ponta)]+[S(*p) for p in cima[::-1]],fill=c(linha))
        for k,(u,zz) in enumerate(((.78,.0052),(.52,.0050),(1.02,.0044))):   # cílios
            b=cat(topo,.5+u*.45 if u<1 else .97); d.polygon([S(b[0]-s*.0012,b[1]+.0004),S(b[0]+s*.0014,b[1]+.0004),S(b[0]+s*.0034,b[1]+zz)],fill=c(linha))
        bx=[cat(baixo,i/30) for i in range(2,20)]; d.line([S(p[0],p[1]-.0003) for p in bx],fill=c(linha,190),width=7*ss)
        pl=[(p[0],p[1]+.0040+.0012*math.sin(pi*i/40)) for i,p in enumerate(ct)][5:39]; d.line([S(*p) for p in pl],fill=c(sb,230),width=6*ss,joint='curve')
        # sobrancelha
        hu={'calmo':(0,.0015),'serio':(-.0050,.0030),'suave':(.0016,-.0006),'feroz':(-.0068,.0042)}[humor]; zb=zc+hh+.0105
        q=[(s*.0135,zb+hu[0]),(s*.030,zb+.0032+hu[0]*.25),(s*.046,zb+.0026+hu[1]),(s*.0565,zb-.0034+hu[1])]; esp=[.0019,.0024,.0018,.0003]
        up=[];dn=[]
        for i in range(31):
            p=cat(q,i/30);w=float(cat(esp,i/30)); up.append(S(p[0],p[1]+w)); dn.append(S(p[0],p[1]-w))
        d.polygon(up+dn[::-1],fill=c(linha,240)); cola(l,1.2)
    l=L();d=ImageDraw.Draw(l)
    for s in (-1,1): el(d,s*.0042,-.0525,.0019,.0009,c(sb,230))
    cola(l,3)
    l=L();d=ImageDraw.Draw(l); mh={'calmo':.0008,'serio':-.0012,'suave':.0026,'feroz':-.0004}[humor]
    q=[(-.0165,-.0725+mh),(-.008,-.0731),(0,-.0722),(.008,-.0731),(.0165,-.0725+mh)]
    a0=int(70+150*batom)
    d.polygon(curva([(-.0145,-.0726+mh*.6),(-.005,-.0688),(0,-.0696),(.005,-.0688),(.0145,-.0726+mh*.6)])+curva([(.0145,-.0726+mh*.6),(.007,-.0795),(0,-.0810),(-.007,-.0795),(-.0145,-.0726+mh*.6)]),fill=c(boca,a0)); cola(l,7 if batom<.5 else 3)
    l=L();d=ImageDraw.Draw(l); d.line(curva(q),fill=c('#5a2226',235),width=8*ss,joint='curve'); cola(l,1.4)
    l=L();d=ImageDraw.Draw(l); el(d,.0015,-.0768,.0045,.0009,(255,255,255,int(50+90*batom))); cola(l,5)
    if extra: extra(im,S,c,L,cola)
    return im.resize((W,H),Image.LANCZOS)

# ---------- cabelo ----------
def mecha(P,w,esp,m,nv=18,nu=12,vira=None,ponta=1.9,raiz=.55,seed=0):
    """uma mecha: caminho P, largura w, com sulcos e ponta fina; acompanha a curvatura da cabeça"""
    vs=[];uv=[];R=random.Random(seed); f0=R.uniform(0,6)
    for j in range(nv+1):
        t=j/nv; c=V(cat(P,t)); tg=(V(cat(P,min(1,t+.02)))-V(cat(P,max(0,t-.02)))).normalized(); fora=(vira or (c-CAB-V((0,0,min(.0,c.z-CAB.z))))).normalized()
        s=tg.cross(fora); s=s.normalized() if s.length>1e-4 else V((1,0,0)); n=s.cross(tg).normalized(); 
        if n.dot(fora)<0:n=-n
        k=lerp(raiz,1,smooth(0,.3,t))*(1-t**ponta)**.85+.004; 
        for i in range(nu):
            a=2*pi*i/nu; x=math.cos(a); y=math.sin(a); g=1+.20*math.cos(3*a+f0)*(1 if y>0 else 0)
            vs.append(c+s*(x*w*k)+n*((y*esp*g+(-.35*w*x*x if y>0 else -.35*w*x*x))*k)); uv.append((i/nu,t))
    fs=[(j*nu+i,j*nu+(i+1)%nu,(j+1)*nu+(i+1)%nu,(j+1)*nu+i) for j in range(nv) for i in range(nu)]+[tuple(range(nu))[::-1],tuple(nv*nu+i for i in range(nu))]
    return normais(malha('Mecha',vs,fs,uv,m))
def touca(m,linha=lambda az:62 if abs(az)<50 else lerp(62,118,smooth(50,95,abs(az))),off=.0105):
    """base do cabelo colada na cabeça"""
    nu,nv=96,40; vs=[]
    for j in range(nv+1):
        for i in range(nu):
            az=-180+360*i/nu; vs.append(sup(az,linha(az)*j/nv,off*(1-.7*smooth(.85,1,j/nv))))
    fs=[(j*nu+i,(j+1)*nu+i,(j+1)*nu+(i+1)%nu,j*nu+(i+1)%nu) for j in range(nv) for i in range(nu)]
    return normais(malha('Touca',vs,fs,[(i/nu,j/nv) for j in range(nv+1) for i in range(nu)],m))
def pela_cabeca(az0,p0,az1,p1,off=.012,n=4,alto=.01):
    """caminho de mecha que nasce no topo e desce colado na cabeça"""
    return [sup(lerp(az0,az1,t),lerp(p0,p1,t),lerp(off*.35,off,smooth(0,.4,t))+alto*math.sin(pi*t)) for t in np.linspace(0,1,n)]
def mat_cabelo(nome,cor,claro):
    r=np.random.default_rng(3); w,h=512,1024; f=np.zeros((h,w)); x=np.arange(w)/w
    for k in range(70): f+=np.sin(2*pi*(x*r.integers(4,60)+r.random()))*r.random()
    f=(f-f.min())/(f.max()-f.min()); y=np.linspace(0,1,h)[:,None]   # y=0 é a ponta da mecha na imagem
    a,b=np.array(hexa(cor)),np.array(hexa(claro)); k=np.clip(.55*f+.55*np.exp(-((y-.58)/.13)**2)*f+.35*(1-y)**2,0,1)[...,None]
    im=Image.fromarray(((a*(1-k)+b*k)*(.80+.20*f[...,None])*255).clip(0,255).astype('uint8'))
    return mat(nome,cor,.34,img=im,verniz=.25,rel=normal_de(np.repeat(f[:1],h,0),3))

# ---------- corpo ----------
def mao(lado,pulso,dirv,palma,m,curl=.35,abre=.10,esc=1,dedos=None):
    """mão com cinco dedos. dirv: para onde apontam os dedos; palma: para onde a palma olha"""
    d=V(dirv).normalized(); p=V(palma); p=(p-d*p.dot(d)).normalized(); s=d.cross(p)*lado  # s: lado do polegar
    O=V(pulso); e=esc; r=[]
    r.append(tubo('Palma',[O-d*.012*e,O+d*.02*e,O+d*.055*e,O+d*.085*e],[(.020*e,.0155*e),(.027*e,.0145*e),(.036*e,.0135*e),(.034*e,.0105*e)],m,18,14,ref=p,exp=2.5))
    for k,(off,c,rr) in enumerate(((.026,.073,.0080),(.0088,.080,.0084),(-.0088,.075,.0080),(-.0255,.060,.0070))):
        cu=(dedos[k] if dedos else curl); b=O+d*(.083-(.007 if k==3 else 0))*e+s*off*e; a=0; P=[b-d*.014*e,b]; D=d+s*(off/.026)*abre
        for seg,q in ((.44,.9),(.31,1.15),(.25,.7)):
            a+=cu*q; u=(D*math.cos(a)+p*math.sin(a)).normalized(); P.append(P[-1]+u*c*seg*e)
        r.append(tubo('Dedo',P,[rr*e*q for q in (.95,1.08,1.0,.90,.62)],m,12,16,ref=s))
    cu=dedos[4] if dedos else curl*.8; b=O+d*.022*e+s*.022*e; u1=(s*.80+d*.62+p*.28).normalized(); u2=(s*.35+d*.9+p*(.25+cu*.7)).normalized(); u3=(s*.05+d*.9+p*(.3+cu)).normalized()
    r.append(tubo('Polegar',[b-u1*.014*e,b,b+u1*.033*e,b+u1*.033*e+u2*.027*e,b+u1*.033*e+u2*.027*e+u3*.022*e],[q*e for q in (.0125,.0130,.0100,.0094,.0058)],m,12,16,ref=p)); return r
def braco(omb,cot,pul,m,f=1,nome='Braco',k=1,rel=None,nv=36,nu=24,uvr=(1,1)):
    o,c,p=V(omb),V(cot),V(pul); return tubo(nome,[o+(o-c).normalized()*.028,o,lerp(o,c,.45),c,lerp(c,p,.35),lerp(c,p,.75),p],[q*k for q in (.030*f,.050*f,.045*f,.034*f,.037*f,.028*f,.0215*f)],m,nu,nv,ref=V((0,-1,0)),rel=rel,uvr=uvr)
def perna(qua,joe,tor,m,f=1,nome='Perna',k=1,rel=None,nv=44,nu=28,uvr=(1,1)):
    o,c,p=V(qua),V(joe),V(tor); pan=V((0,.014,0)); return tubo(nome,[o+V((0,0,.05)),o,lerp(o,c,.45),c,lerp(c,p,.3)+pan,lerp(c,p,.7)+pan*.4,p],[q*k for q in (.080*f,.088*f,.072*f,.050*f,.054*f,.038*f,.032*f)],m,nu,nv,ref=V((0,-1,0)),rel=rel,uvr=uvr)
def dobras(seed,n=3,amp=.05,onde=None):
    """amassados de tecido para tubos"""
    def f(a,t):
        q=noise.noise(V((math.cos(a)*1.3+seed,math.sin(a)*1.3,t*n*2.2)))*amp+abs(noise.noise(V((math.cos(a)*.8+t*3,math.sin(a)*.8+seed,t*n*4))))*amp
        return q*(onde(t) if onde else 1)
    return f
TORSO_M=[(.90,.130,.098,0),(.97,.150,.106,0),(1.06,.136,.096,.0),(1.15,.139,.098,-.002),(1.26,.165,.113,-.006),(1.36,.178,.112,-.002),(1.425,.150,.088,.006),(1.465,.080,.062,.012),(1.50,.052,.052,.014)]
TORSO_F=[(.90,.140,.102,0),(.97,.157,.108,0),(1.06,.118,.084,0),(1.13,.106,.078,0),(1.22,.126,.100,-.008),(1.28,.138,.112,-.014),(1.36,.142,.092,0),(1.42,.118,.072,.006),(1.465,.062,.052,.012),(1.50,.045,.045,.014)]
def medida(T,z):
    """meia largura, meia profundidade e centro do tronco na altura z"""
    for a,b in zip(T,T[1:]):
        if z<=b[0]:
            t=smooth(a[0],b[0],z)*.35+.65*max(0,(z-a[0])/(b[0]-a[0])); return tuple(lerp(a[i],b[i],t) for i in (1,2,3))
    return T[-1][1:]
def pele_em(T,az,z,off=0,exp=2.25):
    """ponto exato na superfície do tronco: az em graus, 0 = frente"""
    rx,ry,cy=medida(T,z); s,c=math.sin(math.radians(az)),math.cos(math.radians(az)); e=2/exp
    return V((math.copysign(abs(s)**e,s)*(rx+off),cy-math.copysign(abs(c)**e,c)*(ry+off),z))
def tronco(T,m,k=0,z0=.90,z1=1.50,nome='Tronco',rel=None,uvr=(1,1),nu=48,nv=60,exp=2.25):
    zs=np.linspace(z0,z1,30); M=[medida(T,z) for z in zs]
    return tubo(nome,[(0,q[2],z) for z,q in zip(zs,M)],[(q[0]+k,q[1]+k) for q in M],m,nu,nv,ref=V((0,-1,0)),exp=exp,rel=rel,uvr=uvr)
def pescoco(m,f=1): return tubo('Pescoco',[(0,.014,1.435),(0,.014,1.470),(0,.014,1.505),(0,.010,1.55),(0,.010,1.60)],[(.086*f,.064*f),(.062*f,.056*f),(.048*f,.048*f),(.043*f,.045*f),(.046*f,.050*f)],m,28,20)
def bota(tor,lado,m,sola,alt=.30,abre=.16,cano=None,bico=1,salto=.02,k=1):
    """bota com sola e salto; tor: tornozelo"""
    x,y,z=tor; dx=V((lado*abre,-1,0)).normalized(); r=[]; B=V((x,y,0)); 
    P=[B-dx*.058+V((0,0,.040+salto)),B-dx*.030+V((0,0,.046+salto)),B+dx*.03+V((0,0,.046+salto*.8)),B+dx*.085+V((0,0,.034+salto*.3)),B+dx*.135+V((0,0,.026)),B+dx*(.165*bico)+V((0,0,.022))]
    r.append(tubo('Pe',P,[(.022*k,.026),(.034*k,.040),(.036*k,.036),(.042*k,.026),(.036*k,.020),(.012*k,.010)],m,24,26,ref=V((0,0,1)),exp=2.4))
    S=[p+V((0,0,-.036 if i<3 else -.022)) for i,p in enumerate(P)]; r.append(tubo('Sola',S,[(.026*k,.006),(.038*k,.007),(.038*k,.007),(.046*k,.007),(.039*k,.007),(.014*k,.006)],sola,24,26,ref=V((0,0,1)),exp=3))
    if salto>.01: r.append(tubo('Salto',[B-dx*.036+V((0,0,0)),B-dx*.032+V((0,0,.014+salto))],[(.026,.028),(.033,.034)],sola,20,4,exp=3))
    if alt: r.append(tubo('Cano',[B+V((0,0,.05+salto)),B+V((0,0,.11)),B+(V((cano[0],cano[1],0))-V((x,y,0)) if cano else V((0,0,0)))+V((0,0,alt))],[(.040*k,.046),(.040*k,.044),(.058*k,.060)],m,28,22,rel=dobras(x*9,2,.05),uvr=(2,2)))
    return r

# ---------- cena ----------
def limpar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def estudio(cor='#b9bcc4',chave='#fff1e2',contra='#9fc2ff'):
    sc=bpy.context.scene; n=60; vs=[]
    for i in range(n+1):
        t=i/n; 
        if t<.5:y,z=lerp(-7,2.6,t*2),0
        elif t<.75:a=(t-.5)*4*pi/2;y,z=2.6+1.6*math.sin(a),1.6-1.6*math.cos(a)
        else:y,z=4.2,lerp(1.6,9,(t-.75)*4)
        vs+=[V((-9,y,z)),V((9,y,z))]
    o=malha('Fundo',vs,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(n)],None,mat('Fundo',cor,.9)); o['cenario']=1
    def luz(nm,p,alvo,e,tam,c):
        l=bpy.data.lights.new(nm,'AREA'); l.energy=e; l.size=tam; l.color=lin(c); q=bpy.data.objects.new(nm,l); q.location=p; q.rotation_euler=(V(alvo)-V(p)).to_track_quat('-Z','Y').to_euler(); sc.collection.objects.link(q)
    luz('Principal',(-2.1,-3.0,3.1),(0,0,1.2),150,1.3,chave); luz('Preenchimento',(3.0,-2.6,1.7),(0,0,1.0),42,2.4,'#dfe8ff'); luz('Contra1',(2.1,2.2,2.9),(0,0,1.2),190,.9,contra); luz('Contra2',(-2.3,2.0,2.2),(0,0,1.1),95,.9,contra); luz('Fundo',(0,1.2,4.6),(0,4.2,1.6),110,3,'#ffffff')
    w=bpy.data.worlds.new('Mundo'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.55,.60,.70,1); w.node_tree.nodes['Background'].inputs[1].default_value=.28
def foto(arq,pos,alvo,lente,tam,am=48):
    sc=bpy.context.scene; c=bpy.data.cameras.new('Camera'); c.lens=lente; o=bpy.data.objects.new('Camera',c); o.location=pos; o.rotation_euler=(V(alvo)-V(pos)).to_track_quat('-Z','Y').to_euler(); sc.collection.objects.link(o); sc.camera=o
    sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=am; sc.cycles.use_denoising=True; sc.cycles.max_bounces=6; sc.render.threads_mode='AUTO'; sc.render.resolution_x,sc.render.resolution_y=tam; sc.render.resolution_percentage=100
    sc.view_settings.view_transform='AgX'; sc.view_settings.look='AgX - Medium High Contrast'; sc.view_settings.exposure=.35; sc.render.filepath=arq; bpy.ops.render.render(write_still=True)
