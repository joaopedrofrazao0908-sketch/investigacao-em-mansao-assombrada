"""Gera um personagem.
  python gerar.py orven                       modela, renderiza em alta e exporta tudo
  python gerar.py orven --rapido corpo,rosto  só um render de conferência
  python gerar.py orven --exportar            só os arquivos 3D
Precisa de: pip install bpy pillow numpy"""
import sys,os,time
AQUI=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,AQUI)
import base as b, personagens as p
from base import *
nome=sys.argv[1]; modo=sys.argv[2] if len(sys.argv)>2 else ''; SAI=os.environ.get('SAIDA',os.path.join(AQUI,nome)); os.makedirs(SAI,exist_ok=True); b.TEX=os.path.join(SAI,'texturas'); os.makedirs(b.TEX,exist_ok=True)
t0=time.time(); limpar(); p.TODOS[nome](); R=[o for o in bpy.data.objects if o.type=='MESH']   # tudo o que foi modelado, cabeça e pescoço inclusive
for o in R: o.name=nome+'_'+o.name
tri=lambda o:sum(len(f.vertices)-2 for f in o.data.polygons)
VISTA={'corpo':((-1.1,-5.6,1.28),(0,0,.92),92),'rosto':((-.55,-1.95,1.66),(0,0,1.56),80),'nuca':((-.55,-1.95,1.85),(0,0,1.62),95),'costas':((-1.1,-5.6,1.45),(0,0,.92),92)}
def tirar(v,arq,tam,am):
    for o in R: o.rotation_euler.z=math.radians(200) if v in('costas','nuca') else 0   # para as costas, gira o boneco e mantém a luz
    foto(arq,*VISTA[v],tam,am)
    for o in R: o.rotation_euler.z=0
def exportar():
    for im in bpy.data.images:
        if im.filepath: im.pack()
    bpy.ops.wm.save_as_mainfile(filepath=f'{SAI}/{nome}.blend',compress=True)
    for im in bpy.data.images:
        if im.packed_file: im.unpack(method='USE_ORIGINAL')
    for o in bpy.data.objects: o.select_set(o in R)
    bpy.ops.export_scene.fbx(filepath=f'{SAI}/{nome}.fbx',use_selection=True,path_mode='COPY',embed_textures=True,mesh_smooth_type='FACE',object_types={'MESH'})
    os.makedirs(SAI+'/obj',exist_ok=True); bpy.ops.wm.obj_export(filepath=f'{SAI}/obj/{nome}.obj',export_selected_objects=True,path_mode='COPY',export_pbr_extensions=True,export_triangulated_mesh=True)
def roblox(limite=19000):
    """uma textura por peça e no máximo 20 mil triângulos em cada uma, como o Roblox Studio pede"""
    for m in bpy.data.materials:
        pb=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None) if m.node_tree else None
        if pb and not pb.inputs['Base Color'].is_linked:
            c=m.diffuse_color; im=Image.new('RGB',(16,16),tuple(int(255*(v*12.92 if v<=.0031308 else 1.055*v**(1/2.4)-.055)) for v in c[:3])); q=os.path.join(b.TEX,m.name.replace('.','_')+'_cor.png'); im.save(q); n=m.node_tree.nodes.new('ShaderNodeTexImage'); n.image=bpy.data.images.load(q); m.node_tree.links.new(n.outputs['Color'],pb.inputs['Base Color'])
    P=[]
    for o in R:
        if len(o.data.materials)>1:
            for x in bpy.data.objects: x.select_set(False)
            o.select_set(True); bpy.context.view_layer.objects.active=o; antes=set(bpy.data.objects); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.separate(type='MATERIAL'); bpy.ops.object.mode_set(mode='OBJECT'); P+=[o]+[x for x in bpy.data.objects if x not in antes]
        else: P.append(o)
    for o in P:
        if not o.data.polygons: continue
        m=o.data.materials[o.data.polygons[0].material_index] if o.data.materials else None; n=tri(o)
        if n>limite: mod(o,'DECIMATE',ratio=limite/n)
        o.name=(o.name.split('.')[0]+'_'+m.name.replace('.','_')) if m else o.name; o.data.materials.clear(); o.data.materials.append(m)
        for f in o.data.polygons: f.material_index=0
    P=[o for o in P if o.data.polygons]; print('roblox:',len(P),'peças, maior',max(map(tri,P)),'total',sum(map(tri,P)))
    for x in bpy.data.objects: x.select_set(x in P)
    bpy.ops.export_scene.fbx(filepath=f'{SAI}/{nome}_roblox.fbx',use_selection=True,path_mode='COPY',embed_textures=True,mesh_smooth_type='FACE',object_types={'MESH'})
    # versão leve para girar no navegador
    for o in P:
        if tri(o)>9000: mod(o,'DECIMATE',ratio=max(.45,9000/tri(o)))
    bpy.ops.export_scene.gltf(filepath=f'{SAI}/{nome}.glb',use_selection=True,export_format='GLB',export_image_format='JPEG',export_jpeg_quality=82)
    return P
def cena(): estudio(); bpy.data.objects['Fundo'].location.z=-.07
if modo=='--rapido':
    cena()
    for v in sys.argv[3].split(','): tirar(v,f'{SAI}/{v}.png',(620,930),16)
else:
    if modo!='--exportar':
        cena()
        for v in ('corpo','rosto','costas'): tirar(v,f'{SAI}/{nome}_{v}.png',(1600,2400),32)
        for o in [o for o in bpy.data.objects if o not in R]: bpy.data.objects.remove(o)
    exportar(); roblox()
print(nome,'pronto em %.0fs'%(time.time()-t0),'triângulos',sum(map(tri,[o for o in R if o.name in bpy.data.objects])))
