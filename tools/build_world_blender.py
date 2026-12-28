"""Generate the original Mutant Factory world kit in a fresh Blender scene.
Run with Blender --background --factory-startup --offline-mode --python-exit-code 1 --python this_file.py.
No network requests, renders, external textures, or edits to an existing .blend.
"""
import bpy
import bmesh
import math
import json
import sys
from pathlib import Path
from mathutils import Vector, Matrix

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
gallery='--gallery' in sys.argv
industrial='--industrial' in sys.argv
sky='--sky' in sys.argv
if sky:
    from sky_design import ASSETS, PALETTE
elif industrial:
    from industrial_design import ASSETS, PALETTE
elif gallery:
    from gallery_design import ASSETS, PALETTE
else:
    from world_design import ASSETS, PALETTE

assert not bpy.data.filepath, 'Fresh factory scene required'
SRC=ROOT/'assets/source/world'; OUT=ROOT/'assets/export/world'
if gallery: SRC,OUT=SRC/"gallery",OUT/"gallery"
if sky: SRC,OUT=SRC/"sky",OUT/"sky"
if industrial: SRC=SRC/"industrial"
for p in (SRC,OUT):p.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene; scene.name='Mutant Factory | Industrial Kit'; scene.unit_settings.system='METRIC'
UNIT=.28; M=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def pos(v):return M @ Vector(v)*UNIT
def scale(v):return (v[0]*UNIT,v[2]*UNIT,v[1]*UNIT)
def rotation(v):
    x,y,z=[math.radians(a) for a in v]
    return (M @ Matrix.Rotation(x,3,'X') @ Matrix.Rotation(y,3,'Y') @ Matrix.Rotation(z,3,'Z') @ M.transposed()).to_euler()
def linear(v):return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
materials={}
def mat(c,g):
    k=(c,g)
    if k in materials:return materials[k]
    m=bpy.data.materials.new(c+('_Glow' if g else '_Shell'));m.use_nodes=True
    rgba=tuple(linear(x/255) for x in PALETTE[c])+(1,);m.diffuse_color=rgba
    b=m.node_tree.nodes.get('Principled BSDF');b.inputs['Base Color'].default_value=rgba;b.inputs['Roughness'].default_value=.42
    if g:b.inputs['Emission Color'].default_value=rgba;b.inputs['Emission Strength'].default_value=.8
    materials[k]=m;return m

def shape(d,name,c):
    size=d['size'];kind=d['shape']
    if kind=='ball':bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.5);o=bpy.context.object;o.scale=scale(size)
    elif kind=='box':bpy.ops.mesh.primitive_cube_add(size=1);o=bpy.context.object;o.scale=scale(size)
    else:
        bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=.5,depth=1);o=bpy.context.object
        o.scale=(size[1]*UNIT,size[2]*UNIT,size[0]*UNIT);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
        for v in o.data.vertices:v.co=Vector((v.co.z,-v.co.y,v.co.x))
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if kind!='ball':
        bevel=o.modifiers.new('Rounded industrial edges','BEVEL');bevel.width=min(size)*UNIT*.10;bevel.segments=2
        bpy.ops.object.modifier_apply(modifier=bevel.name)
    for p in o.data.polygons:p.use_smooth=(kind=='ball')
    for old in list(o.users_collection):old.objects.unlink(o)
    c.objects.link(o);o.name=name;o.data.name=name+'_mesh';o.data.materials.append(mat(d['color'],d['glow']))
    o.location=pos(d['pos']);o.rotation_euler=rotation(d['rot']);return o

report=[]; groups=[]
for index,(name,shapes) in enumerate(ASSETS.items()):
    c=bpy.data.collections.new(name);scene.collection.children.link(c)
    objects=[shape(s,name+'_'+s['name'],c) for s in shapes]
    bpy.context.view_layer.update()
    tris=0;bad=0;verts=[]
    for o in objects:
        o.data.calc_loop_triangles();tris+=len(o.data.loop_triangles)
        bm=bmesh.new();bm.from_mesh(o.data);bad+=sum(not e.is_manifold for e in bm.edges);bm.free()
        verts.extend(o.matrix_world@v.co for v in o.data.vertices)
    if bad or tris>20000:raise RuntimeError(f'{name}: {bad} non-manifold, {tris} triangles')
    lo=[min(v[i] for v in verts) for i in range(3)];hi=[max(v[i] for v in verts) for i in range(3)]
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:o.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    # Unique component names retain source material and orientation targets.
    file=OUT/(name+'.glb');bpy.ops.export_scene.gltf(filepath=str(file),export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False)
    report.append(dict(asset=name,meshes=len(objects),triangles=tris,nonManifoldEdges=bad,boundsMeters=[round(hi[i]-lo[i],5) for i in range(3)],bytes=file.stat().st_size))
    groups.append((name,objects))

# Arrange source collections in a browsable gallery after exporting at origin.
positions=[(0,0,0),(-10,0,15),(0,0,15),(11,0,15),(0,0,27),(-10,0,27),(10,0,27),(-5,0,35),(5,0,35)]
if sky: positions=[(-6,0,0),(6,0,0)]
if gallery or industrial: positions=[(-3,0,0),(3,0,0)]
for (name,objects),offset in zip(groups,positions):
    for o in objects:o.location+=pos(offset)
bpy.ops.object.select_all(action='DESELECT')
for area in bpy.context.screen.areas if bpy.context.screen else []:
    if area.type=='VIEW_3D':
        r=area.spaces.active.region_3d;r.view_location=pos((0,3,0) if gallery or industrial or sky else (0,1.5,17));r.view_distance=5 if gallery or industrial or sky else 16
bpy.ops.wm.save_as_mainfile(filepath=str(SRC/('Sky.blend' if sky else 'Industrial.blend' if industrial else 'Gallery.blend' if gallery else 'MutantFactory_WorldKit.blend')),compress=True)
(SRC/'mesh_report.json').write_text(json.dumps({'schema':1,'assets':report,'totalTriangles':sum(r['triangles'] for r in report)},indent=2)+'\n',encoding='utf8')
print('MF_WORLD_KIT_READY',len(report),sum(r['triangles'] for r in report))
