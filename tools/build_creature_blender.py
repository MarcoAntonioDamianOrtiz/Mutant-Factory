"""Build the original 40-piece art library in a NEW Blender scene.

Run with Blender --background --factory-startup --python this_file.py.
Exports one static GLB per module with origin at its standardized socket.
The editable .blend retains individual shells, materials and keyframed pivots.
"""
import bpy
import bmesh
import json
import math
import sys
from pathlib import Path
from mathutils import Vector, Matrix

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from creature_design import manifest

DATA=manifest(); UNIT=DATA["metersPerStud"]
OUT=ROOT/"assets/export/mutants"; SOURCE=ROOT/"assets/source/mutants"; PREVIEW=ROOT/"assets/preview"
for p in (OUT,SOURCE,PREVIEW):p.mkdir(parents=True,exist_ok=True)
# This script is explicitly intended for a new background factory-startup file.
if bpy.data.filepath: raise RuntimeError("Run in a new factory-startup Blender process; never modify an open .blend")
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene;scene.name="Mutant Factory | Modular Lab"
scene.unit_settings.system='METRIC';scene.unit_settings.scale_length=1
scene.render.fps=30;scene.frame_start=1;scene.frame_end=121
scene.render.engine='CYCLES';scene.cycles.device='CPU';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG'
scene.world.color=(.1,.1,.1);scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.12,.20,.30,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.7
scene.view_settings.view_transform='AgX'

M=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def coord(v): return (M @ Vector(v))*UNIT
def scale(v): return (v[0]*UNIT,v[2]*UNIT,v[1]*UNIT)
def rot(v):
    x,y,z=[math.radians(a) for a in v]
    return M @ Matrix.Rotation(x,3,'X') @ Matrix.Rotation(y,3,'Y') @ Matrix.Rotation(z,3,'Z') @ M.transposed()
def linear(c): return c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4
def rgb(name):return tuple(linear(x/255) for x in DATA['palette'][name])+(1,)

materials={}
def mat(name,glow=False):
    key=(name,glow)
    if key in materials:return materials[key]
    x=bpy.data.materials.new(name+('_Signal' if glow else '_Shell'));x.use_nodes=True;x.diffuse_color=rgb(name)
    bs=x.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=rgb(name);bs.inputs['Roughness'].default_value=.30 if name in ('metal','gold') else .42;bs.inputs['Metallic'].default_value=.35 if name in ('metal','gold') else .07
    if glow:bs.inputs['Emission Color'].default_value=rgb(name);bs.inputs['Emission Strength'].default_value=.8
    materials[key]=x;return x

def collection(name,parent=None):
    c=bpy.data.collections.new(name);(parent or scene.collection).children.link(c);return c

def link(obj,c):
    for old in list(obj.users_collection):old.objects.unlink(obj)
    c.objects.link(obj)

def empty(name,loc,c):
    o=bpy.data.objects.new(name,None);o.empty_display_type='PLAIN_AXES';o.empty_display_size=.12;c.objects.link(o);o.location=loc;return o

def primitive(d, name, c, parent=None, relative=(0,0,0)):
    kind=d['shape'];size=d['size']
    if kind=='ball':
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.5);o=bpy.context.object;o.scale=scale(size)
    elif kind=='box':
        bpy.ops.mesh.primitive_cube_add(size=1);o=bpy.context.object;o.scale=scale(size)
    elif kind=='cylinder':
        bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=.5,depth=1);o=bpy.context.object
        # Cylinder local Z maps to game X; Y/Z dimensions map along the other axes.
        o.scale=(size[1]*UNIT,size[2]*UNIT,size[0]*UNIT);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
        for v in o.data.vertices:v.co=Vector((v.co.z,-v.co.y,v.co.x))
    else:raise ValueError(kind)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if kind in ('box','cylinder'):
        bevel=o.modifiers.new('Soft toy edges','BEVEL');bevel.width=min(size)*UNIT*.12;bevel.segments=2
        bpy.ops.object.modifier_apply(modifier=bevel.name)
    for p in o.data.polygons:p.use_smooth=(kind=='ball')
    o.name=name;o.data.name=name+'_mesh';link(o,c);o.data.materials.append(mat(d['color'],d['glow']))
    o.parent=parent;o.location=coord(tuple(d['pos'][i]-relative[i] for i in range(3)));o.rotation_euler=rot(d['rot']).to_euler();o['source_shape']=kind;o['palette']=d['color']
    return o

art=collection('MF | 36 Modules');stage=collection('MF | Render stage')
tiers=['01 Common','02 Uncommon','03 Rare','04 Epic','05 Legendary','06 Mythic','07 Secret','08 Ajolux','09 Noctiluz','10 Quetzal']
positions=[(-8,0,0),(0,0,0),(8,0,0),(-12,0,9),(-4,0,9),(4,0,9),(12,0,9),(-3.6,0,-10),(3.6,0,-10),(0,0,-19)]
roots=[];meshes={};pivots={};stats=[]
genetics="--genetics" in sys.argv
expansion="--expansion" in sys.argv or genetics
start=36 if genetics else 28 if expansion else 0
end=36 if expansion and not genetics else 40
for tier in range(start//4,end//4):
    tc=collection(tiers[tier],art);root=empty('Creature '+tiers[tier],coord(positions[tier]),tc);roots.append(root)
    for d in DATA['modules'][tier*4:tier*4+4]:
        i=d['index'];tag=f'p{i:02}';mc=collection(tag+' '+d['name'],tc);pivot=empty(tag+'_Socket',coord(d['socket']),mc);pivot.parent=root;pivot['part_index']=i;pivot['slot']=d['slot'];pivots[i]=pivot
        objects=[primitive(s,tag+'_'+s['name'],mc,pivot,d['socket']) for s in d['shapes']];meshes[i]=objects
        total=0;bad=0
        for o in objects:
            o.data.calc_loop_triangles();total+=len(o.data.loop_triangles);bm=bmesh.new();bm.from_mesh(o.data);bad+=sum(not e.is_manifold for e in bm.edges);bm.free()
        if bad or total>20000:raise RuntimeError(f'{tag}: bad edges={bad}, triangles={total}')
        stats.append(dict(index=i,name=d['name'],objects=len(objects),triangles=total,nonManifoldEdges=bad,socketStuds=d['socket']))
        # Rigid modular animation: the shell geometry is not deformed.
        for frame,amount in [(1,0),(31,1),(61,0),(91,-1),(121,0)]:
            pivot.rotation_euler=(0,0,0);pivot.location=coord(d['socket'])
            if d['slot']==1:pivot.rotation_euler.z=math.radians(4*amount)
            elif d['slot']==2:pivot.location.z+=.021*amount
            elif d['slot']==3:pivot.rotation_euler.y=math.radians(2*amount)
            else:pivot.rotation_euler.z=math.radians(7*amount)
            pivot.keyframe_insert('rotation_euler',frame=frame);pivot.keyframe_insert('location',frame=frame)
        pivot.animation_data.action.name=tag+' Idle 4s'
scene.frame_set(1);bpy.context.view_layer.update()

# Stage objects are never selected for module exports.
def stage_shape(name,pos,size,color,kind='box'):
    return primitive(dict(pos=pos,size=size,color=color,shape=kind,rot=(0,0,90) if kind=='cylinder' else (0,0,0),glow=False),name,stage)
stage_shape('DisplayFloor',(0,-.52,3.7),(40,.7,26),'ink')
for i,p in enumerate(positions):
    stage_shape('Podium_'+str(i+1),(p[0],-.15,p[2]),(.32,6.4,6.4),'metal','cylinder')
    # stage cylinder knows X is axial; orientation rotates it to +Y.

def look(obj,target):obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()
def camera(name,loc,target,ortho):
    d=bpy.data.cameras.new(name);o=bpy.data.objects.new(name,d);stage.objects.link(o);o.location=coord(loc);look(o,coord(target));d.type='ORTHO';d.ortho_scale=ortho*UNIT;d.lens=50;return o
def light(name,loc,target,power,color,size):
    d=bpy.data.lights.new(name,'AREA');o=bpy.data.objects.new(name,d);stage.objects.link(o);o.location=coord(loc);look(o,coord(target));d.energy=power;d.color=color;d.shape='DISK';d.size=size*UNIT
hero=camera('Camera | Drac',(-1.7,6.0,-9.5),(-8,2.45,.2),7.5)
roster=camera('Camera | All rarities',(10,19,-22),(0,1.5,4),29)
light('Key warm',(-13,11,-8),(-5,2,3),430,(1,.86,.72),9)
light('Fill cool',(10,9,-5),(0,2,3),510,(.61,.82,1),14)
light('Rim cyan',(0,12,14),(0,2,3),620,(.40,1,.87),12)
scene.camera=hero

# Individual GLBs: duplicate source shells, bake local transforms relative to
# standardized socket, join for one editable mesh with material primitives.
scratch=collection('MF_TEMP_EXPORT')
for d in DATA['modules']:
    if not start<d['index']<=end:continue
    i=d['index'];copies=[];bpy.ops.object.select_all(action='DESELECT')
    for obj in meshes[i]:
        du=obj.copy();du.data=obj.data.copy();du.parent=None;du.matrix_world=obj.matrix_local.copy();scratch.objects.link(du);du.select_set(True);copies.append(du)
    bpy.context.view_layer.objects.active=copies[0];bpy.ops.object.join();joined=bpy.context.object;joined.name=f'p{i:02}_{d["name"].replace(" ","_")}';joined.data.name=joined.name+'_mesh'
    # Apply transforms so the origin is the standardized, shared connector.
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    points=[v.co for v in joined.data.vertices];mn=[min(v[k] for v in points) for k in range(3)];mx=[max(v[k] for v in points) for k in range(3)];stats[i-start-1]['boundsMeters']=[round(mx[k]-mn[k],5) for k in range(3)]
    path=OUT/f'p{i:02}.glb';bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False)
    stats[i-start-1]['bytes']=path.stat().st_size;joined_mesh=joined.data;bpy.data.objects.remove(joined,do_unlink=True)
    if joined_mesh.users==0:bpy.data.meshes.remove(joined_mesh)
bpy.data.collections.remove(scratch)

if expansion:
    if genetics:
        light('Jade key',(5,8,-26),(0,2,-19),190,(1,.87,.73),7)
        light('Sky fill',(-6,4,-24),(0,2,-19),95,(.62,.92,1),6)
    scene.camera=camera('Quetzal',(5,6,-34),(0,2.5,-19),11.7) if genetics else camera('Tide and Eclipse',(3,6,-26),(0,2.25,-10),14)
    scene.render.resolution_x=1080;scene.render.resolution_y=580;scene.cycles.samples=12
    scene.render.filepath=str(PREVIEW/('Quetzal.png' if genetics else 'Tide_Eclipse.png'))
    bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE/('Quetzal.blend' if genetics else 'Tide_Eclipse.blend')))
    previous=json.loads((SOURCE/'mesh_report.json').read_text())['modules']
    merged=previous[:start]+stats+previous[end:]
    (SOURCE/'mesh_report.json').write_text(json.dumps(dict(schema=1,modules=merged,totalTriangles=sum(x['triangles'] for x in merged),maxModuleTriangles=max(x['triangles'] for x in merged)),indent=2)+chr(10))
    scene.render.resolution_percentage=67;scene.render.dither_intensity=0;scene.render.image_settings.color_mode='RGB'
    bpy.ops.render.render(write_still=True)
    print('EXPANSION_OK',len(stats))
    bpy.ops.wm.quit_blender()
    sys.exit(0)
# Export the starter rigid-pivot demo with the same four named socket objects.
bpy.ops.object.select_all(action='DESELECT')
for i in range(1,5):
    pivots[i].select_set(True)
    for obj in meshes[i]:obj.select_set(True)
roots[0].location=Vector((0,0,0));bpy.context.view_layer.update()
bpy.ops.export_scene.gltf(filepath=str(OUT/'Drac_Starter_Idle.glb'),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='SCENE',export_cameras=False,export_lights=False)
roots[0].location=coord(positions[0]);scene.frame_set(1)

# Save reusable Blender source, at rest frame. Keep camera framed on hero.
bpy.ops.object.select_all(action='DESELECT');roots[0].select_set(True);bpy.context.view_layer.objects.active=roots[0];scene.camera=hero
for area in bpy.context.screen.areas if bpy.context.screen else []:
    if area.type=='VIEW_3D':area.spaces.active.region_3d.view_location=coord((-8,2.4,0));area.spaces.active.region_3d.view_distance=3.7;area.spaces.active.region_3d.view_rotation=hero.rotation_euler.to_quaternion()
scene.render.resolution_x=1100;scene.render.resolution_y=1000;scene.render.filepath=str(PREVIEW/'Drac_Starter.png')
bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE/'MutantFactory_Modular.blend'))
(SOURCE/'mesh_report.json').write_text(json.dumps({'schema':1,'modules':stats,'totalTriangles':sum(x['triangles'] for x in stats),'maxModuleTriangles':max(x['triangles'] for x in stats)},indent=2)+"\n",encoding='utf8')
bpy.ops.render.render(write_still=True)
scene.camera=roster;scene.render.resolution_x=1600;scene.render.resolution_y=1000;scene.render.filepath=str(PREVIEW/'Seven_Rarities.png');bpy.ops.render.render(write_still=True)
print('MF_ART_BUILD_OK',len(stats),sum(x['triangles'] for x in stats),flush=True)
