import bpy,sys,math,numpy as np
from mathutils import Vector
rng=np.random.default_rng(7)
# ---------- ruido
_p=np.random.default_rng(3).permutation(512); _P=np.concatenate([_p,_p])
_g=np.random.default_rng(4).uniform(0,2*np.pi,512); _gx,_gy=np.cos(_g),np.sin(_g)
def perlin(x,y,s=0):
    x=np.asarray(x,float)+s*17.3; y=np.asarray(y,float)+s*9.7
    xi=np.floor(x).astype(int); yi=np.floor(y).astype(int); xf=x-xi; yf=y-yi; u=xf**3*(xf*(xf*6-15)+10); v=yf**3*(yf*(yf*6-15)+10)
    def d(a,b):
        h=_P[(_P[(xi+a)&511]+yi+b)&511]; return _gx[h]*(xf-a)+_gy[h]*(yf-b)
    return ((d(0,0)*(1-u)+d(1,0)*u)*(1-v)+(d(0,1)*(1-u)+d(1,1)*u)*v)*1.5
def fbm(x,y,o=5,s=0,k=.5):
    t=0;a=1;f=1
    for i in range(o): t=t+a*perlin(np.asarray(x)*f,np.asarray(y)*f,s+i);a*=k;f*=2.03
    return t
def ridged(x,y,o=6,s=0):
    t=0;a=.5;f=1;w=1
    for i in range(o):
        r=(1-np.abs(perlin(np.asarray(x)*f,np.asarray(y)*f,s+i)))**2*w; t=t+a*r; w=np.clip(r*1.6,0,1);a*=.5;f*=2.1
    return t
def ss(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def mix(a,b,t): t=np.asarray(t)[...,None]; return np.asarray(a)*(1-t)+np.asarray(b)*t
def lin(h):
    c=np.array([int(h[i:i+2],16)/255 for i in(0,2,4)]); return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
# ---------- cena
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene; sc.render.engine='CYCLES'
FOG=[(.6,.75,.95),0.0]
def nd(nt,t,**k):
    n=nt.nodes.new(t)
    for a,b in k.items(): setattr(n,a,b)
    return n
def math_(nt,op,a,b=None):
    n=nd(nt,'ShaderNodeMath',operation=op)
    for i,v in enumerate((a,b)):
        if v is None: continue
        if isinstance(v,(int,float)): n.inputs[i].default_value=v
        else: nt.links.new(v,n.inputs[i])
    return n.outputs[0]
def mat(cor=None,rough=.8,metal=0,bump=0,bscale=8,var=.25,vscale=3,attr=False,island=0,emit=0,trans=0,sss=0,coat=0,neve=0,alpha=1,spec=.3,fog=True,cor2=None):
    m=bpy.data.materials.new('m'); m.use_nodes=True; nt=m.node_tree; L=nt.links; b=nt.nodes['Principled BSDF']; out=nt.nodes['Material Output']
    b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal; b.inputs['Specular IOR Level'].default_value=spec; b.inputs['Coat Weight'].default_value=coat
    geo=nd(nt,'ShaderNodeNewGeometry')
    if attr: c=nd(nt,'ShaderNodeAttribute',attribute_name='Col').outputs['Color']
    else:
        r=nd(nt,'ShaderNodeRGB'); r.outputs[0].default_value=(*cor,1); c=r.outputs[0]
    ns=nd(nt,'ShaderNodeTexNoise'); ns.inputs['Scale'].default_value=vscale; ns.inputs['Detail'].default_value=8; L.new(geo.outputs['Position'],ns.inputs['Vector'])
    if cor2 is not None:
        x=nd(nt,'ShaderNodeMix',data_type='RGBA'); rr=nd(nt,'ShaderNodeValToRGB'); rr.color_ramp.elements[0].position=.42; rr.color_ramp.elements[1].position=.58; L.new(ns.outputs[0],rr.inputs[0]); L.new(rr.outputs[0],x.inputs[0]); L.new(c,x.inputs[6]); x.inputs[7].default_value=(*cor2,1); c=x.outputs[2]
    f=math_(nt,'ADD',math_(nt,'MULTIPLY',math_(nt,'SUBTRACT',ns.outputs[0],.5),var*4),1.)
    if island: f=math_(nt,'MULTIPLY',f,math_(nt,'ADD',math_(nt,'MULTIPLY',geo.outputs['Random Per Island'],island*2),1-island))
    v=nd(nt,'ShaderNodeVectorMath',operation='SCALE'); L.new(c,v.inputs[0]); L.new(f,v.inputs['Scale']); c=v.outputs[0]
    if neve:
        sp=nd(nt,'ShaderNodeSeparateXYZ'); L.new(geo.outputs['Normal'],sp.inputs[0]); k=math_(nt,'ADD',math_(nt,'MULTIPLY',sp.outputs[2],3.),neve-1.5); cl=nd(nt,'ShaderNodeClamp'); L.new(k,cl.inputs[0])
        x=nd(nt,'ShaderNodeMix',data_type='RGBA'); L.new(cl.outputs[0],x.inputs[0]); L.new(c,x.inputs[6]); x.inputs[7].default_value=(.82,.87,.95,1); c=x.outputs[2]
    L.new(c,b.inputs['Base Color'])
    if bump:
        n2=nd(nt,'ShaderNodeTexNoise'); n2.inputs['Scale'].default_value=bscale; n2.inputs['Detail'].default_value=10; L.new(geo.outputs['Position'],n2.inputs['Vector']); bp=nd(nt,'ShaderNodeBump'); bp.inputs['Strength'].default_value=bump; bp.inputs['Distance'].default_value=1/bscale; L.new(n2.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
    if emit: L.new(c,b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=emit
    if sss: b.inputs['Subsurface Weight'].default_value=sss; b.inputs['Subsurface Radius'].default_value=(.3,.15,.12)
    if alpha<1: b.inputs['Alpha'].default_value=alpha
    s=b.outputs[0]
    if trans:
        t=nd(nt,'ShaderNodeBsdfTranslucent'); L.new(c,t.inputs[0]); mx=nd(nt,'ShaderNodeMixShader'); mx.inputs[0].default_value=trans; L.new(s,mx.inputs[1]); L.new(t.outputs[0],mx.inputs[2]); s=mx.outputs[0]
    if fog and FOG[1]:
        cd=nd(nt,'ShaderNodeCameraData'); e=math_(nt,'SUBTRACT',1.,math_(nt,'EXPONENT',math_(nt,'MULTIPLY',cd.outputs['View Distance'],-FOG[1])))
        em=nd(nt,'ShaderNodeEmission'); em.inputs[0].default_value=(*FOG[0],1); mx=nd(nt,'ShaderNodeMixShader'); L.new(e,mx.inputs[0]); L.new(s,mx.inputs[1]); L.new(em.outputs[0],mx.inputs[2]); s=mx.outputs[0]
    L.new(s,out.inputs[0]); return m
def mesh(v,f,mats,mi=None,col=None,smooth=True,add=True,loc=(0,0,0)):
    v=np.asarray(v,np.float32); f=np.asarray(f,np.int32); k=f.shape[1]; me=bpy.data.meshes.new('x'); me.vertices.add(len(v)); me.vertices.foreach_set('co',v.ravel()); me.loops.add(f.size); me.loops.foreach_set('vertex_index',f.ravel()); me.polygons.add(len(f)); me.polygons.foreach_set('loop_start',np.arange(0,f.size,k,dtype=np.int32))
    for m in (mats if isinstance(mats,list) else [mats]): me.materials.append(m)
    if mi is not None: me.polygons.foreach_set('material_index',np.asarray(mi,np.int32))
    me.polygons.foreach_set('use_smooth',np.full(len(f),smooth))
    if col is not None:
        a=me.attributes.new('Col','FLOAT_COLOR','POINT'); a.data.foreach_set('color',np.concatenate([col,np.ones((len(col),1))],1).astype(np.float32).ravel())
    me.update(calc_edges=True); me.validate()
    return put(me,loc) if add else me
def put(me,loc,rot=(0,0,0),s=1):
    o=bpy.data.objects.new('o',me); o.location=loc; o.rotation_euler=rot; o.scale=(s,)*3 if isinstance(s,(int,float)) else s; sc.collection.objects.link(o); return o
CAM=Vector((0,-13,3.4))
def terreno(H,cor,m,far=900,n=620,larg=.75):
    d=np.geomspace(3,far,n); u=np.linspace(-1,1,n); D,U=np.meshgrid(d,u,indexing='ij'); Y=CAM.y+D; X=U*(D*larg+4); Z=H(X,Y)
    dzx=(H(X+.4,Y)-H(X-.4,Y))/.8; dzy=(H(X,Y+.4)-H(X,Y-.4))/.8; sl=np.sqrt(dzx**2+dzy**2)
    c=np.clip(cor(X,Y,Z,sl),0,1.5); i=np.arange(n*n).reshape(n,n); f=np.stack([i[:-1,:-1],i[:-1,1:],i[1:,1:],i[1:,:-1]],-1).reshape(-1,4)[:,::-1]
    return mesh(np.stack([X,Y,Z],-1).reshape(-1,3),f,m,col=c.reshape(-1,3))
def capim(H,m,N=160000,alto=.22,fora=None,ate=45,larg=.018):
    d=3+(ate)*rng.random(N)**1.5; y=CAM.y+d; x=(rng.random(N)*2-1)*(d*.7+3); 
    if fora is not None: k=~fora(x,y); x,y,d=x[k],y[k],d[k]
    z=H(x,y); n=len(x); a=rng.random(n)*6.28; h=alto*(.5+rng.random(n))*(1+.5*perlin(x/3,y/3,5)); w=larg*(1+d*.07); lx,ly=(rng.normal(0,.35,(2,n))*h)
    v=np.stack([np.stack([x-np.cos(a)*w,y-np.sin(a)*w,z-.02],-1),np.stack([x+np.cos(a)*w,y+np.sin(a)*w,z-.02],-1),np.stack([x+lx,y+ly,z+h],-1)],1).reshape(-1,3)
    mesh(v,np.arange(n*3).reshape(-1,3),m,smooth=False)
def tubo(pts,rs,n=10):
    pts=np.asarray(pts,float); V=[];F=[]
    for i,p in enumerate(pts):
        t=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; t/=np.linalg.norm(t); a=np.cross(t,(0,1,0) if abs(t[1])<.9 else (1,0,0)); a/=np.linalg.norm(a); b=np.cross(t,a)
        for k in range(n): g=k/n*2*np.pi; V.append(p+rs[i]*(np.cos(g)*a+np.sin(g)*b))
    for i in range(len(pts)-1):
        for k in range(n): F.append([i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k])
    c=len(V); 
    return np.array(V),np.array(F)
def junta(partes): # [(v,f,mi)] quads
    V=[];F=[];M=[];o=0
    for v,f,m in partes: V.append(v);F.append(f+o);M.append(np.full(len(f),m));o+=len(v)
    return np.concatenate(V),np.concatenate(F),np.concatenate(M)
def folhas(c,t,r=rng,alongada=1.6,normal=None):
    n=len(c); a=r.normal(size=(n,3)); 
    if normal is not None: a+=normal*1.2
    a/=np.linalg.norm(a,axis=1)[:,None]; b=np.cross(a,r.normal(size=(n,3))); b/=np.linalg.norm(b,axis=1)[:,None]; q=np.cross(a,b); s=(t*(.7+.6*r.random(n)))[:,None]
    v=np.stack([c-b*s*alongada/2,c+q*s*.5,c+b*s*alongada/2,c-q*s*.5],1).reshape(-1,3); return v,np.arange(n*4).reshape(-1,4)
def carvalho(mt,mf,seed=1,alt=7,nf=17000):
    r=np.random.default_rng(seed); P=[(*tubo([(0,0,-.3),(.05,0,alt*.2),(.12,.05,alt*.45),(.1,.1,alt*.8)],[alt*.045,alt*.033,alt*.025,.03]),0)]; C=[]
    for i in range(46):
        a=i*2.4; h=alt*(.38+.58*((i*.7549)%1)); R=alt*.36*np.sqrt(max(.03,1-((h/alt-.64)/.36)**2))*(.45+.55*r.random()); e=np.array([np.cos(a)*R,np.sin(a)*R,h]); P.append((*tubo([(0,0,h*.62),e*[.5,.5,1]*[1,1,.88],e],[alt*.014,alt*.009,.015],5),0)); C.append(e)
    C=np.array(C); k=r.integers(0,len(C),nf); d=r.normal(size=(nf,3)); d/=np.linalg.norm(d,axis=1)[:,None]; p=C[k]+d*(alt*.135*(.5+.5*r.random(nf)))[:,None]*[1,1,.85]
    v,f=folhas(p,alt*.026,r,normal=d); P.append((v,f,1)); V,F,M=junta(P); return mesh(V,F,[mt,mf],M,add=False,smooth=False)
def pinheiro(mt,mf,seed=1,alt=11,nv=26):
    r=np.random.default_rng(seed); P=[(*tubo([(0,0,-.4),(0,0,alt*.5),(0,0,alt)],[alt*.022,alt*.014,.02]),0)]; B=[];
    for i in range(nv):
        h=alt*(.13+.86*i/nv); R=alt*.2*(1-(i/nv))**.85+.12; n=int(6+6*(1-i/nv))
        for k in range(n):
            a=k/n*6.28+i*1.3+r.random()*.4; L=R*(.75+.4*r.random()); m=int(6+L*14); t=np.linspace(.08,1,m); w=.32*L*(1-t)+.05
            for q in range(3):
                off=(r.random(m)*2-1)*w; x=t*L; B.append(np.stack([np.cos(a)*x-np.sin(a)*off,np.sin(a)*x+np.cos(a)*off,h-.45*x-.12*x*x+np.abs(off)*-.3+r.normal(0,.03,m)],-1))
    c=np.concatenate(B); v,f=folhas(c,.2,r,2.4,normal=np.array([0,0,1.])); P.append((v,f,1)); V,F,M=junta(P); return mesh(V,F,[mt,mf],M,add=False,smooth=False)
def palmeira(mt,mf,seed=1,alt=7):
    r=np.random.default_rng(seed); t=np.linspace(0,1,14); pts=np.stack([alt*.22*t**2,0*t,alt*t-.2],-1); rs=alt*.028*(1.25-.5*t)*(1+.12*(np.arange(14)%2)); P=[(*tubo(pts,rs),0)]; topo=pts[-1]
    for k in range(17):
        a=k*2.4; el=.9-1.25*(k/17); L=alt*.46*(.85+.3*r.random()); u=np.linspace(0,1,34); x=L*u*np.cos(el*.6); z=L*(np.sin(el)*u-.75*u**2); sp=np.stack([np.cos(a)*x,np.sin(a)*x,z],-1)+topo; P.append((*tubo(sp[::5],np.linspace(.035,.008,7),4),1))
        lado=np.array([-np.sin(a),np.cos(a),0]); fr=np.array([np.cos(a),np.sin(a),0])
        for l in(-1,1):
            c=sp[2:]; n=len(c); cl=(alt*.12*np.sin(np.pi*np.clip(u[2:]*.9+.12,0,1))**.7)[:,None]; e=c+(lado*l*.85+fr*.5+np.array([0,0,-.45]))*cl; w=fr*.05*alt/7
            v=np.stack([c-w,c+w,e+w*.2,e-w*.2],1).reshape(-1,3); P.append((v,np.arange(n*4).reshape(-1,4),1))
    V,F,M=junta(P); return mesh(V,F,[mt,mf],M,add=False,smooth=False)
def pedra(m,seed=1):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4); o=bpy.context.object; me=o.data; n=len(me.vertices); v=np.empty(n*3,np.float32); me.vertices.foreach_get('co',v); v=v.reshape(-1,3); d=1+.35*fbm(v[:,0]*1.2+v[:,2],v[:,1]*1.2-v[:,2]*.7,5,seed); v=v*d[:,None]*[1,.85,.62]; me.vertices.foreach_set('co',v.astype(np.float32).ravel()); me.materials.append(m); me.polygons.foreach_set('use_smooth',np.full(len(me.polygons),True)); bpy.data.objects.remove(o); return me
def prim(t,m,loc,rot=(0,0,0),s=(1,1,1),smooth=True,bev=0,**k):
    getattr(bpy.ops.mesh,'primitive_'+t+'_add')(location=loc,rotation=rot,**k); o=bpy.context.object; o.scale=s; o.data.materials.append(m)
    if smooth: bpy.ops.object.shade_auto_smooth(angle=.6) if t in('cylinder','cone','cube') else bpy.ops.object.shade_smooth()
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=3
    return o
def bandeira(x,y,z,h=4.2,cor=(.9,.42,.01)):
    prim('cylinder',mat((.9,.9,.9),.3,var=0),(x,y,z+h/2),radius=.05,depth=h)
    n=24; u,v=np.meshgrid(np.linspace(0,1,n),np.linspace(0,1,12),indexing='ij'); X=x+u*2.0; Z=z+h-.05-1.15*(v*(1-u*.55)+u*.27); Y=y+.16*np.sin(u*7+v)*u; i=np.arange(n*12).reshape(n,12); f=np.stack([i[:-1,:-1],i[1:,:-1],i[1:,1:],i[:-1,1:]],-1).reshape(-1,4)
    mesh(np.stack([X,Y,Z],-1).reshape(-1,3),f,mat(cor,.6,var=.03,trans=.35)); prim('uv_sphere',mat((.92,.92,.92),.25,var=0,coat=.5),(x-1.1,y-1.9,z+.17),radius=.19,segments=32,ring_count=16)
    prim('cylinder',mat((.01,.01,.01),1,var=0),(x,y,z+.012),radius=.26,depth=.02)
def ceu(elev=35,rot=140,forca=.14,sol=3.5,cor=(1,.95,.86),dust=1.,chapado=None,nuvens=.0,ncor=(1,1,1)):
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; nt=w.node_tree; L=nt.links; bg=nt.nodes['Background']
    if chapado:
        tc=nd(nt,'ShaderNodeTexCoord'); sp=nd(nt,'ShaderNodeSeparateXYZ'); L.new(tc.outputs['Generated'],sp.inputs[0]); r=nd(nt,'ShaderNodeValToRGB'); el=r.color_ramp.elements
        while len(el)<len(chapado): el.new(.5)
        for e,(p,c) in zip(el,chapado): e.position=p; e.color=(*c,1)
        L.new(sp.outputs[2],r.inputs[0]); c=r.outputs[0]; bg.inputs[1].default_value=forca
    else:
        s=nd(nt,'ShaderNodeTexSky'); s.sky_type=[x for x in ('MULTIPLE_SCATTERING','NISHITA') if x in s.bl_rna.properties['sky_type'].enum_items.keys()][0]; s.sun_disc=False; s.sun_elevation=math.radians(elev); s.sun_rotation=math.radians(rot)
        if hasattr(s,'dust_density'): s.dust_density=dust
        elif hasattr(s,'aerosol_density'): s.aerosol_density=dust
        c=s.outputs[0]; bg.inputs[1].default_value=forca
    if nuvens:
        tc=nd(nt,'ShaderNodeTexCoord'); sp=nd(nt,'ShaderNodeSeparateXYZ'); L.new(tc.outputs['Generated'],sp.inputs[0]); z=math_(nt,'ADD',sp.outputs[2],.12); cb=nd(nt,'ShaderNodeCombineXYZ'); L.new(math_(nt,'DIVIDE',sp.outputs[0],z),cb.inputs[0]); L.new(math_(nt,'DIVIDE',sp.outputs[1],z),cb.inputs[1])
        n=nd(nt,'ShaderNodeTexNoise'); n.inputs['Scale'].default_value=1.1; n.inputs['Detail'].default_value=12; n.inputs['Roughness'].default_value=.56; L.new(cb.outputs[0],n.inputs['Vector']); r=nd(nt,'ShaderNodeValToRGB'); r.color_ramp.elements[0].position=.6-nuvens*.18; r.color_ramp.elements[1].position=.78-nuvens*.12; L.new(n.outputs[0],r.inputs[0])
        x=nd(nt,'ShaderNodeMix',data_type='RGBA'); L.new(r.outputs[0],x.inputs[0]); L.new(c,x.inputs[6]); k=1/ max(forca,1e-3)*.95; x.inputs[7].default_value=(ncor[0]*k,ncor[1]*k,ncor[2]*k,1); c=x.outputs[2]
    L.new(c,bg.inputs[0])
    if sol:
        l=bpy.data.lights.new('s','SUN'); l.energy=sol; l.color=cor; l.angle=.012; o=bpy.data.objects.new('s',l); a,e=math.radians(rot),math.radians(elev); d=Vector((math.sin(a)*math.cos(e),math.cos(a)*math.cos(e),math.sin(e))); o.rotation_euler=d.to_track_quat('Z','Y').to_euler(); sc.collection.objects.link(o)
    return nt,bg
def final(nome,alvo=(0,30,5.2),lente=34,exp=0,w=800,h=400,spp=72,look='AgX - Medium High Contrast'):
    c=bpy.data.cameras.new('c'); c.lens=lente; c.clip_end=5000; o=bpy.data.objects.new('c',c); o.location=CAM; o.rotation_euler=(Vector(alvo)-CAM).to_track_quat('-Z','Y').to_euler(); sc.collection.objects.link(o); sc.camera=o
    sc.render.resolution_x,sc.render.resolution_y=w,h; sc.cycles.samples=spp; sc.cycles.use_denoising=True; sc.cycles.max_bounces=6; sc.cycles.transparent_max_bounces=6; sc.view_settings.view_transform='AgX'; sc.view_settings.look=look; sc.view_settings.exposure=exp; sc.render.filepath=__import__('os').path.abspath(nome); sc.render.use_persistent_data=False; bpy.ops.render.render(write_still=True)
