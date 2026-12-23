"""Original production-line kit shared by Blender and Roblox, in studs.

Y up, -Z front. All assets are decorative shells; gameplay collisions and
interaction anchors remain in World.luau. No paid assets or external textures.
"""
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[1]
PALETTE = {"ink": [25, 42, 54], "steel": [81, 111, 128], "cream": [225, 239, 224],
           "teal": [30, 178, 167], "mint": [90, 233, 190], "lime": [181, 242, 95],
           "amber": [255, 171, 62], "violet": [156, 110, 238], "red": [235, 70, 54],
           "leaf": [65, 160, 84], "soil": [105, 73, 48], "sun": [255, 221, 86],
           "gold": [255, 196, 75], "white": [248, 252, 243]}
ASSETS = {}

def new(name):
    shapes = ASSETS[name] = []
    def s(n, p, z, c, kind="box", rot=(0, 0, 0), glow=False):
        shapes.append(dict(name=n,pos=p,size=z,color=c,shape=kind,rot=rot,glow=glow))
    return s

# Portal fits the 35-stud-wide seven-lane belt; no bar crosses walking height.
s = new("ConveyorGate")
for x in (-17.5, 17.5):
    k = 'L' if x < 0 else 'R'
    s('Foot'+k,(x,.65,0),(2.8,1.3,5),'ink')
    s('Column'+k,(x,5.0,0),(2.2,9,3.2),'steel')
    s('ColumnLamp'+k,(x,5,-1.65),(.46,6.9,.16),'mint',glow=True)
    s('FootBand'+k,(x,1.5,0),(2.55,.27,3.9),'amber')
s('Header',(0,9.8,0),(38,2.1,3.2),'ink')
s('HeaderFront',(0,9.8,-1.65),(33,.87,.18),'teal')
for x in (-13,-10,10,13): s('Bolt'+str(x),(x,10.2,-1.77),(.45,.45,.2),'amber','cylinder',(0,90,0))
s('Emblem',(0,9.8,-1.84),(2.4,1.55,.2),'lime','box',glow=True)

s = new("AssemblyBench")
s('Base',(0,.16,0),(5.8,.32,4.7),'ink')
for x in (-2.15,2.15):
    s('Pedestal'+str(x),(x,.94,0),(1.25,1.7,4.4),'teal')
    s('PedestalLight'+str(x),(x,1.0,-2.24),(.47,1.04,.15),'mint',glow=True)
s('Counter',(0,2.0,0),(6,.45,4.9),'steel')
s('WorkSurface',(0,2.28,.3),(5.6,.18,3.7),'ink')
for x in (-1.8,-.6,.6,1.8): s('Socket'+str(x),(x,2.41,.65),(.1,1.0,1.0),'mint','cylinder',(0,0,90),True)
s('DisplayBack',(0,2.9,-1.7),(2.7,1.2,.45),'ink',rot=(-15,0,0))
s('Display',(0,2.9,-1.42),(2.28,.88,.16),'lime',rot=(-15,0,0),glow=True)

s = new("StorageVault")
s('Vault',(0,.97,0),(4.7,1.94,4.7),'steel')
s('Lid',(0,2,0),(4.94,.32,4.94),'ink')
for x in (-1.6,1.6):
    s('Rib'+str(x),(x,1,0),(.4,1.92,4.86),'ink')
    s('RibGold'+str(x),(x,2.18,0),(.42,.12,4.7),'amber')
s('Latch',(0,1.38,-2.43),(1.4,.78,.18),'amber')
s('KeyLight',(0,1.38,-2.55),(.4,.4,.15),'mint',glow=True)

s = new("IncubatorStage")
s('Platform',(0,.2,0),(.4,7.7,7.7),'ink','cylinder',(0,0,90))
s('Rim',(0,.5,0),(.22,7.4,7.4),'steel','cylinder',(0,0,90))
s('Stage',(0,.65,0),(.13,6.7,6.7),'teal','cylinder',(0,0,90))
for i,(x,z) in enumerate([(-3.1,-1.5),(3.1,-1.5),(-3.1,1.5),(3.1,1.5)]):
    s('Pod'+str(i),(x,.86,z),(.62,.49,.62),'ink')
    s('Light'+str(i),(x,1.15,z),(.31,.18,.31),'lime',glow=True)

s = new("Reactor")
for n,y,r,h,c in [('Base',.28,5.2,.55,'ink'),('Shoulder',.7,4.35,.4,'steel'),('Body',1.85,3.8,2.1,'ink'),('Ring',2.62,4.3,.22,'mint'),('Cap',3.0,4.0,.4,'steel')]:
    s(n,(0,y,0),(h,r,r),c,'cylinder',(0,0,90),n=='Ring')
for i,(x,z) in enumerate([(-1.42,-1.42),(1.42,-1.42),(-1.42,1.42),(1.42,1.42)]):
    s('Coil'+str(i),(x,1.62,z),(.46,1.7,.46),'teal')
    s('CoilLamp'+str(i),(x,2.44,z),(.4,.36,.4),'lime',glow=True)
s('Core',(0,3.95,0),(1.6,1.6,1.6),'lime','ball',glow=True)

for name,col in [('Collector','lime'),('ContractTerminal','violet')]:
    s = new(name)
    s('Foot',(0,.17,0),(3.9,.34,3.9),'ink')
    s('Cabinet',(0,1.06,0),(3.5,1.75,3.5),'steel')
    s('Top',(0,2.08,0),(3.92,.32,3.92),'ink')
    s('Screen',(0,2.28,.3),(2.65,.12,2.0),col,glow=True)
    s('Slot',(0,1.28,-1.83),(1.9,.38,.16),col,glow=True)

for name,col in [('ChilePlant','red'),('BerryPlant','sun')]:
    s = new(name)
    s('Stem',(0,.57,0),(.22,1.14,.22),'leaf')
    for i,(x,z,ang) in enumerate([(-.43,0,25),(.43,0,-25),(0,.44,0)]):
        s('Leaf'+str(i),(x,.65,z),(1.02,.23,.52),'leaf','ball',(0,0,ang))
    if name=='ChilePlant':
        s('Pepper',(0,1.32,-.13),(.73,1.25,.71),col,'ball',(0,0,-20))
        s('PepperTip',(.24,.89,-.14),(.35,.67,.39),col,'ball',(0,0,-24))
        s('Cap',(-.13,1.87,-.13),(.58,.23,.57),'leaf','ball')
    else:
        for i,(x,y,z) in enumerate([(-.37,1.18,-.2),(.36,1.18,-.2),(0,1.65,0)]):
            s('Berry'+str(i),(x,y,z),(.75,.75,.75),col,'ball')

def lua(value):
    if isinstance(value,bool): return 'true' if value else 'false'
    if isinstance(value,str): return json.dumps(value,ensure_ascii=True)
    if isinstance(value,(list,tuple)): return '{'+','.join(lua(v) for v in value)+'}'
    if isinstance(value,dict): return '{'+','.join('['+lua(k)+']='+lua(v) for k,v in value.items())+'}'
    return str(value)

def emit():
    data={'schema':1,'metersPerStud':.28,'palette':PALETTE,'assets':ASSETS}
    folder=ROOT/'assets/source/world';folder.mkdir(parents=True,exist_ok=True)
    (folder/'world_design.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
    (ROOT/'src/shared/MutantFactoryShared/WorldArtData.luau').write_text('-- Generated by tools/world_design.py; no external assets.\nreturn '+lua(data)+'\n',encoding='utf8')

if __name__=='__main__': emit()
