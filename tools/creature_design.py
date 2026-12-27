"""Original Mutant Factory art directions. Units: Roblox studs, +Y up, -Z front.

This is the single source of truth for both the editable Blender assets and the
Studio-native local preview. No external mesh, texture, or paid service is used.
"""
from pathlib import Path
import json
import math

ROOT = Path(__file__).resolve().parents[1]
SOCKETS = [(0, 2.75, -.40), (0, 1.75, .24), (0, .8, .25), (0, 1.7, 1.5)]
NAMES = ["Cabeza Drac", "Nucleo Redondo", "Patas Elasticas", "Cola Bobina", "Cabeza Chispa", "Nucleo Mecanico", "Ruedas Dobles", "Alas de Cristal", "Cabeza Gel", "Nucleo Reactor", "Patas Turbo", "Antena Prisma", "Cabeza Planti", "Nucleo Nova", "Patas Titan", "Cola Cometa", "Cabeza Solar", "Nucleo Fenix", "Patas Graviton", "Alas Doradas", "Cabeza Eclipse", "Nucleo Pulsar", "Patas Quantum", "Cola Nebulosa", "Cabeza Paradoja", "Nucleo Infinito", "Patas Dimensionales", "Alas del Vacio"]
PALETTE = {
    "ink": [24, 42, 58], "metal": [76, 107, 128], "cream": [238, 244, 218],
    "white": [250, 254, 246], "mint": [85, 210, 166], "teal": [35, 154, 173],
    "lime": [182, 246, 99], "amber": [255, 171, 62], "orange": [245, 111, 47],
    "blue": [75, 151, 245], "ice": [140, 226, 255], "violet": [156, 110, 238],
    "rose": [251, 101, 160], "leaf": [101, 192, 88], "gold": [251, 192, 80],
    "sun": [255, 225, 126], "deep": [75, 53, 127], "aqua": [81, 247, 224],
    "red": [243, 73, 60], "plum": [95, 67, 130], "lavender": [206, 179, 255],
}

MODULES = []


class Module:
    def __init__(self, index):
        self.index = index
        self.shapes = []
        self.slot = (index - 1) % 4
        self.socket = SOCKETS[self.slot]
        MODULES.append(self)

    def s(self, name, pos, size, color, shape="ball", rot=(0, 0, 0), glow=False):
        self.shapes.append(dict(name=name, pos=pos, size=size, color=color,
                                shape=shape, rot=rot, glow=glow))

    def ball(self, name, pos, size, color, rot=(0, 0, 0), glow=False):
        self.s(name, pos, size, color, "ball", rot, glow)

    def box(self, name, pos, size, color, rot=(0, 0, 0), glow=False):
        self.s(name, pos, size, color, "box", rot, glow)

    def disk(self, name, pos, size, color, rot=(0, 0, 0), glow=False):
        # Cylinder X axis is the thickness; (0,90,0) points along Z.
        self.s(name, pos, size, color, "cylinder", rot, glow)

    def ring(self, name, center, radius, bead, color, plane="xy", n=10, glow=False):
        for j in range(n):
            a = 2 * math.pi * j / n
            v = (math.cos(a)*radius, math.sin(a)*radius)
            d = (v[0], v[1], 0) if plane == "xy" else (0, v[0], v[1]) if plane == "yz" else (v[0], 0, v[1])
            self.ball(f"{name}_{j+1:02}", tuple(center[k]+d[k] for k in range(3)), (bead, bead, bead), color, glow=glow)

    def face(self, center_y=3.65, z=-1.58, spacing=.63, eyes="ice"):
        for sign, side in [(-1, "L"), (1, "R")]:
            x = sign * spacing
            self.ball("Eye_"+side, (x,center_y,z), (.65,.8,.32), "ink")
            self.ball("Iris_"+side, (x,center_y-.015,z-.14), (.32,.43,.12), eyes, glow=True)
            self.ball("Glint_"+side, (x-.085,center_y+.17,z-.20), (.14,.16,.08), "white")

    def core(self, color, center=(0,1.87,-.94), diam=1.05):
        self.disk("CoreFrame", center, (.24,diam+.32,diam+.32), "ink", (0,90,0))
        self.disk("CoreSocket", (center[0],center[1],center[2]-.15), (.16,diam,diam), "metal", (0,90,0))
        self.ball("CoreLens", (center[0],center[1],center[2]-.27), (diam*.76,diam*.76,.28), color, glow=True)
        self.box("CoreShine", (center[0]-.12,center[1]+.13,center[2]-.43), (.12,.28,.05), "white", (0,0,-22), True)


# COMMON — mint amphibious-dragon, charming silhouette and industrial couplers.
m=Module(1); m.ball("DracSkull",(0,3.49,-.73),(2.65,2.02,2.13),"mint");m.ball("Muzzle",(0,3.15,-1.69),(1.47,.71,.84),"cream")
m.face(3.68,-1.66,.62,"lime")
for s in [-1,1]:
    m.ball(f"Horn{s}",(s*.91,4.47,-.50),(.48,1.05,.57),"amber",(0,0,-s*24));m.ball(f"Cheek{s}",(s*1.19,3.36,-1.13),(.37,.36,.49),"teal")
    m.ball(f"Nostril{s}",(s*.27,3.27,-2.02),(.16,.12,.08),"ink")
m.box("BrowPlate",(0,4.17,-1.13),(.74,.22,.19),"teal",(10,0,0));m.ball("LeftBadge",(-1.22,3.63,-.66),(.24,.24,.35),"amber")
m=Module(2);m.ball("Shell",(0,1.85,.26),(2.67,2.38,2.65),"teal");m.ball("Belly",(0,1.72,-.51),(1.9,1.62,1.39),"cream");m.core("lime")
for s in [-1,1]:
    m.disk(f"Shoulder{s}",(s*1.27,2.13,.22),(.47,.86,.86),"metal");m.ball(f"ShoulderCap{s}",(s*1.53,2.13,.22),(.33,.58,.58),"mint")
m.disk("NeckSocket",(0,2.73,-.4),(.37,1.11,1.11),"ink",(0,0,90))
m=Module(3)
for s in [-1,1]:
    x=s*.93;m.ball(f"Hip{s}",(x,1.01,.31),(.93,.82,.89),"ink");m.disk(f"Spring{s}",(x,.70,.31),(.84,.60,.60),"metal",(0,0,90))
    for y in [.46,.70,.94]: m.disk(f"Coil{s}_{y}",(x,y,.31),(.13,.79,.79),"lime",(0,0,90))
    m.ball(f"Boot{s}",(x,.33,-.07),(1.08,.68,1.57),"teal");m.box(f"Toe{s}",(x,.29,-.68),(.83,.20,.44),"cream")
m=Module(4);m.ball("TailSocket",(0,1.64,1.48),(.94,.92,.75),"ink");m.ball("TailBase",(0,1.59,1.99),(.72,.72,1.01),"amber",(-15,0,0));m.ball("TailBend",(0,1.88,2.63),(.64,.68,1.0),"orange",(-33,0,0));m.ball("TailTip",(0,2.25,3.17),(.86,.83,.88),"amber");m.ring("Coil",(0,2.25,3.17),.44,.27,"ink","xy",8);m.ball("TailLight",(0,2.25,3.54),(.48,.48,.25),"lime",glow=True)

# UNCOMMON — playful electricity and workshop mechanics.
m=Module(5);m.ball("ChispHead",(0,3.49,-.70),(2.47,2.14,2.10),"amber");m.ball("Mask",(0,3.57,-1.41),(2.07,1.21,.70),"ink");m.face(3.66,-1.73,.58,"ice")
for s in [-1,1]:
    m.box(f"AntennaStem{s}",(s*.87,4.43,-.51),(.20,.76,.24),"metal",(0,0,-s*26));m.ball(f"Spark{s}",(s*1.06,4.84,-.51),(.48,.48,.48),"ice",glow=True);m.disk(f"Ear{s}",(s*1.24,3.58,-.67),(.32,.63,.63),"teal")
m.ball("Smile",(0,3.07,-1.64),(.57,.21,.22),"cream")
m=Module(6);m.box("MachineChassis",(0,1.85,.24),(2.55,2.17,2.34),"metal");m.box("FrontPlate",(0,1.83,-.87),(2.13,1.65,.37),"ink");m.core("ice",(0,1.96,-1.12),.96)
for s in [-1,1]:
    m.box(f"SideGuard{s}",(s*1.21,1.80,.27),(.37,1.55,1.64),"amber");m.box(f"Vent{s}",(s*.67,1.24,-1.12),(.38,.12,.10),"ice",glow=True)
m.disk("NeckSocket",(0,2.76,-.4),(.34,1.1,1.1),"ink",(0,0,90))
m=Module(7)
for s in [-1,1]:
    x=s*1.02;m.box(f"Axle{s}",(x,.95,.25),(.69,1,.72),"metal");m.disk(f"Tire{s}",(x,.59,.26),(.82,1.18,1.18),"ink");m.disk(f"Rim{s}",(x+s*.43,.59,.26),(.16,.84,.84),"amber");m.disk(f"Hub{s}",(x+s*.53,.59,.26),(.14,.39,.39),"ice",glow=True)
    for z in [-.28,.78]:m.box(f"Mudguard{s}_{z}",(x,.99,z),(.89,.22,.3),"metal")
m=Module(8);m.ball("CrystalHub",(0,1.76,1.51),(.8,.8,.7),"ink")
for s in [-1,1]:
    m.box(f"WingSpar{s}",(s*.89,2.00,1.59),(1.63,.22,.24),"metal",(0,0,s*25));m.box(f"Crystal{s}",(s*1.67,2.44,1.77),(.63,1.73,.39),"ice",(12,0,-s*27));m.box(f"CrystalTip{s}",(s*2.15,2.86,1.86),(.39,1.16,.32),"blue",(12,0,-s*37));m.box(f"CrystalLine{s}",(s*1.67,2.43,1.52),(.15,1.10,.10),"white",(12,0,-s*27),True)

# RARE — gel creature, compact reactor, ion thrusters, prism beacon.
m=Module(9);m.ball("GelDome",(0,3.47,-.71),(2.8,2.22,2.15),"blue");m.ball("GelLower",(0,3.01,-.66),(2.28,.94,2.07),"ice");m.face(3.64,-1.65,.67,"aqua");m.ball("GelCrest",(-.33,4.50,-.45),(.94,.73,.86),"ice");m.ball("Bubble",(.74,4.13,-1.40),(.48,.38,.20),"white");m.ball("Mouth",(0,3.17,-1.64),(.55,.19,.14),"ink")
m=Module(10);m.ball("ReactorChassis",(0,1.86,.27),(2.71,2.28,2.44),"ink");m.disk("ReactorFace",(0,1.87,-.93),(.40,1.96,1.96),"metal",(0,90,0));m.core("aqua",(0,1.87,-1.19),1.2)
for s in [-1,1]:
    m.disk(f"Cooler{s}",(s*1.21,1.87,.38),(.42,1.22,1.22),"blue");m.disk(f"CoolerCap{s}",(s*1.49,1.87,.38),(.17,.7,.7),"ice",glow=True)
m=Module(11)
for s in [-1,1]:
    x=s*.96;m.ball(f"TurboPod{s}",(x,.81,.29),(1.15,1.23,1.50),"blue");m.box(f"TurboShoe{s}",(x,.34,-.21),(1.03,.49,1.49),"ink");m.disk(f"Thruster{s}",(x,.64,1.02),(.42,.83,.83),"metal",(0,90,0));m.disk(f"Ion{s}",(x,.64,1.26),(.13,.56,.56),"aqua",(0,90,0),True);m.box(f"TurboStripe{s}",(x,.42,-.81),(.72,.16,.12),"ice",glow=True)
m=Module(12);m.ball("PrismMount",(0,1.72,1.46),(.82,.86,.75),"ink");m.box("PrismStem",(0,2.40,1.76),(.25,1.48,.25),"metal",(-23,0,0));m.box("Prism",(0,3.12,2.04),(.85,1.02,.68),"ice",(0,0,45),True);m.disk("PrismBase",(0,2.74,1.92),(.2,.89,.89),"blue",(0,0,90));m.ball("PrismSatellite",(.62,3.37,2.05),(.29,.29,.29),"aqua",glow=True)

# EPIC — botanical and cosmic experiment silhouettes.
m=Module(13);m.ball("PlantiHead",(0,3.48,-.68),(2.66,2.05,2.16),"leaf");m.ball("PlantiMask",(0,3.46,-1.40),(2.13,1.18,.71),"cream");m.face(3.60,-1.73,.60,"lime")
for s in [-1,1]:
    m.ball(f"Leaf{s}",(s*.54,4.49,-.47),(.48,1.21,.30),"lime",(0,0,-s*34));m.ball(f"SideLeaf{s}",(s*1.25,3.71,-.42),(.56,1.03,.25),"leaf",(0,0,-s*50))
m.ball("Bud",(0,4.72,-.45),(.42,.48,.43),"rose");m.ball("PlantiMouth",(0,3.05,-1.62),(.42,.16,.14),"ink")
m=Module(14);m.ball("NovaBody",(0,1.85,.27),(2.68,2.32,2.51),"deep");m.core("rose",(0,1.88,-.98),1.22)
for j in range(6):
    a=j*math.pi/3;m.ball(f"NovaPetal{j}",(.94*math.cos(a),1.88+.92*math.sin(a),-.77),(.54,.94,.49),"violet",(0,0,math.degrees(a)-90))
m=Module(15)
for s in [-1,1]:
    x=s*.97;m.box(f"TitanShin{s}",(x,.85,.26),(.93,1.24,1.02),"deep");m.disk(f"TitanKnee{s}",(x,.94,-.31),(.24,.67,.67),"violet",(0,90,0));m.box(f"TitanFoot{s}",(x,.30,-.11),(1.17,.6,1.55),"metal")
    for j in [-.30,0,.30]: m.box(f"Claw{s}_{j}",(x+j,.22,-.88),(.25,.30,.49),"cream",(12,0,0))
m=Module(16);m.ball("CometMount",(0,1.69,1.51),(.8,.87,.74),"deep");m.ball("CometTail",(0,1.92,2.25),(.70,.76,1.53),"violet",(-25,0,0));m.ball("CometOrb",(0,2.31,3.03),(.9,.9,.9),"rose",glow=True)
for s in [-1,1]:m.ball(f"CometFin{s}",(s*.40,2.19,2.85),(.34,.9,.60),"lavender",(0,0,-s*34))

# LEGENDARY — warm gold, sun and phoenix energy.
m=Module(17);m.ball("SolarCrownSkull",(0,3.48,-.67),(2.59,2.04,2.15),"gold");m.ball("SolarMask",(0,3.56,-1.40),(2.11,1.27,.69),"ink");m.face(3.65,-1.71,.63,"sun")
for j in range(5):
    a=math.radians(-60+j*30);m.box(f"SolarRay{j}",(1.20*math.sin(a),3.75+1.09*math.cos(a),-.46),(.31,.84,.39),"sun",(0,0,-math.degrees(a)))
m.ball("SolarMuzzle",(0,3.06,-1.61),(.75,.32,.35),"cream")
m=Module(18);m.ball("FenixShell",(0,1.83,.26),(2.64,2.34,2.56),"orange");m.ball("FenixShield",(0,1.83,-.66),(2.05,1.9,.88),"gold");m.core("sun",(0,1.89,-1.08),1.12)
for s in [-1,1]: m.ball(f"FenixFlare{s}",(s*1.14,2.28,.21),(.65,1.38,.70),"amber",(0,0,-s*37));m.ball(f"FenixTip{s}",(s*1.46,2.79,.25),(.30,.69,.42),"sun",(0,0,-s*33),True)
m=Module(19)
for s in [-1,1]:
    x=s*.96;m.ball(f"GravitonCapsule{s}",(x,.87,.26),(1.05,1.26,1.25),"gold");m.disk(f"GravitonRing{s}",(x,.45,.25),(.19,1.22,1.22),"ink",(0,0,90));m.disk(f"GravityField{s}",(x,.30,.25),(.14,1.04,1.04),"sun",(0,0,90),True);m.ball(f"HoverCore{s}",(x,.20,.25),(.56,.35,.56),"amber",glow=True)
m=Module(20);m.ball("GoldWingMount",(0,1.72,1.53),(.86,.85,.82),"ink")
for s in [-1,1]:
    m.box(f"GoldSpar{s}",(s*.95,2.04,1.62),(1.86,.23,.25),"gold",(0,0,s*25))
    for j in range(3):m.ball(f"GoldFeather{s}_{j}",(s*(1.17+j*.46),2.28+j*.20-j*.12,1.66+j*.14),(.43,1.55-j*.17,.50),"sun" if j%2==0 else "gold",(0,0,-s*(36+j*9)))

# MYTHIC — midnight, rose plasma and pulsar technology.
m=Module(21);m.ball("EclipseSkull",(0,3.51,-.68),(2.72,2.1,2.18),"deep");m.ball("EclipseMask",(0,3.55,-1.44),(2.10,1.29,.64),"ink");m.face(3.66,-1.75,.61,"rose");m.ring("EclipseHalo",(0,3.78,.10),1.26,.42,"rose","xy",10,True);m.ball("EclipseMuzzle",(0,3.04,-1.63),(.63,.29,.27),"lavender")
m=Module(22);m.ball("PulsarShell",(0,1.86,.25),(2.59,2.34,2.47),"deep");m.core("rose",(0,1.9,-1.00),1.23)
for s in [-1,1]:
    m.disk(f"PulseTube{s}",(s*1.12,1.87,.39),(.83,.61,.61),"metal",(0,0,90));m.disk(f"PulseEnd{s}",(s*1.12,2.38,.39),(.22,.73,.73),"rose",(0,0,90),True);m.disk(f"PulseBase{s}",(s*1.12,1.37,.39),(.22,.73,.73),"violet",(0,0,90))
m=Module(23)
for s in [-1,1]:
    x=s*.97;m.box(f"QuantumChassis{s}",(x,.72,.25),(1.03,1.05,1.33),"deep");m.box(f"QuantumRail{s}",(x,.27,.07),(1.16,.32,1.63),"metal");m.box(f"QuantumGlow{s}",(x,.40,-.36),(.97,.14,.96),"rose",glow=True);m.disk(f"QuantumWheel{s}",(x+s*.53,.66,.31),(.17,.72,.72),"violet");m.disk(f"QuantumWheelLight{s}",(x+s*.63,.66,.31),(.12,.39,.39),"rose",glow=True)
m=Module(24);m.ball("NebulaSocket",(0,1.7,1.51),(.86,.91,.84),"deep")
for j in range(4): m.ball(f"NebulaSegment{j}",(.19*math.sin(j*1.3),1.72+j*.22,1.90+j*.42),(.73-j*.04,.72-j*.03,.79),"violet" if j%2==0 else "rose")
m.ball("NebulaStar",(0,2.43,3.41),(.69,.69,.69),"lavender",glow=True);m.ball("NebulaStarShard",(.46,2.65,3.42),(.24,.24,.24),"rose",glow=True)

# SECRET — anomalous turquoise and black, unmistakable silhouettes.
m=Module(25);m.ball("ParadoxSkull",(0,3.48,-.66),(2.69,2.08,2.11),"ink");m.ball("ParadoxFace",(0,3.54,-1.39),(2.12,1.30,.64),"deep");m.face(3.54,-1.72,.61,"aqua");m.ball("ThirdEye",(0,4.07,-1.46),(.55,.67,.34),"metal");m.ball("ThirdIris",(0,4.07,-1.65),(.27,.38,.14),"aqua",glow=True)
for s in [-1,1]:m.box(f"ParadoxFin{s}",(s*1.02,4.41,-.42),(.41,.95,.38),"aqua",(0,0,-s*35),True)
m.ball("ParadoxMuzzle",(0,3.06,-1.62),(.70,.27,.30),"cream")
m=Module(26);m.ball("InfinityShell",(0,1.85,.25),(2.64,2.32,2.55),"ink");m.disk("InfinityFrame",(0,1.90,-.95),(.30,1.78,1.78),"metal",(0,90,0))
for s in [-1,1]:m.ring(f"InfinityLoop{s}",(s*.43,1.90,-1.17),.40,.29,"aqua","xy",8,True)
m.ball("InfinityCore",(0,1.90,-1.31),(.42,.42,.30),"white",glow=True)
m=Module(27)
for s in [-1,1]:
    x=s*.96;m.box(f"DimensionLeg{s}",(x,.85,.25),(1.02,1.04,1.27),"ink");m.disk(f"PortalShell{s}",(x,.46,.25),(.24,1.21,1.21),"deep",(0,0,90));m.disk(f"PortalField{s}",(x,.30,.25),(.13,.91,.91),"aqua",(0,0,90),True);m.ball(f"PortalCore{s}",(x,.22,.25),(.44,.31,.44),"white",glow=True)
m=Module(28);m.ball("VoidMount",(0,1.71,1.51),(.90,.85,.79),"ink")
for s in [-1,1]:
    m.box(f"VoidSpar{s}",(s*.99,2.03,1.62),(1.86,.23,.28),"metal",(0,0,s*22));m.box(f"VoidBlade{s}",(s*1.64,2.35,1.75),(.66,1.95,.41),"ink",(8,0,-s*35));m.box(f"VoidEdge{s}",(s*1.84,2.42,1.51),(.17,1.70,.11),"aqua",(8,0,-s*35),True);m.box(f"VoidTip{s}",(s*2.11,2.72,1.92),(.40,1.18,.31),"deep",(10,0,-s*43));m.ball(f"VoidOrb{s}",(s*2.40,3.05,1.95),(.33,.33,.33),"aqua",glow=True)


# Tide and eclipse. Socket IDs are append-only for saves made before 0.22.
NAMES += ["Cabeza Ajolux","Corazon de Arrecife","Patas Paleta","Cola de Marea",
          "Cabeza Noctiluz","Nucleo Lunar","Garras de Medianoche","Alas de Eclipse"]
m=Module(29)
m.ball("Skull",(0,3.48,-.44),(2.74,1.92,2.04),"rose")
m.ball("Muzzle",(0,3.18,-1.03),(2.32,1,1.12),"cream")
m.ball("Smile",(0,3.12,-1.59),(.43,.085,.07),"plum")
for k in (-1,1):
    m.ball(f"Eye{k}",(k*.69,3.65,-1.275),(.5,.64,.32),"ink")
    m.ball(f"EyeGlint{k}",(k*.65,3.78,-1.42),(.17,.2,.095),"white",glow=True)
    m.ball(f"Blush{k}",(k*.94,3.26,-1.34),(.33,.15,.12),"rose")
    for j in (-1,0,1):
        m.ball(f"Gill{k}_{j}",(k*1.51,3.58+j*.51,-.38),(1.15,.35,.44),"red",(0,0,32*k*j))
        m.ball(f"GillTip{k}_{j}",(k*(2.02-.11*abs(j)),3.58+j*.8,-.38),(.46,.39,.42),"aqua",glow=True)
m=Module(30)
m.ball("Suit",(0,1.86,.14),(2.59,2.17,2.46),"teal")
m.ball("Belly",(0,1.72,-.61),(1.94,1.67,1.13),"cream")
m.disk("Medallion",(0,1.86,-1.15),(.18,1.02,1.02),"gold",(0,90,0))
for k in (-1,1):
    m.ball(f"Heart{k}",(k*.135,1.86,-1.27),(.42,.65,.2),"rose",(0,0,-k*36),True)
    m.ball(f"Arm{k}",(k*1.29,1.98,.1),(.68,1.17,.77),"rose",(0,0,27*k))
    m.disk(f"Bracelet{k}",(k*1.48,1.66,.1),(.19,.81,.81),"aqua",(0,0,90+27*k),True)
m=Module(31)
for k in (-1,1):
    m.ball(f"Thigh{k}",(k*.83,.93,.27),(.99,1.26,1.13),"rose")
    m.ball(f"Flipper{k}",(k*.91,.37,-.16),(1.4,.68,1.74),"teal",(0,-12*k,0))
    for j in (-1,0,1):
        m.ball(f"Toe{k}_{j}",(k*.92+j*.4,.31,-.87+.12*abs(j)),(.48,.34,.66),"aqua",(0,-16*j,0))
m=Module(32)
for j in range(5):
    m.ball(f"Segment{j}",(.32*j,1.65+.065*j*j,1.23+.43*j),(.9-.08*j,.94-.07*j,1.16),"rose" if j%2==0 else "cream")
for k in (-1,1):
    m.ball(f"Fluke{k}",(1.4+k*.52,3.15,3.28),(.77,1.88,.46),"aqua",(25,0,-k*40))
    m.ball(f"Fin{k}",(.78*k,1.83,1.5),(1.33,.27,1.23),"teal",(0,k*20,15*k))
m=Module(33)
m.ball("Mask",(0,3.5,-.39),(2.95,2.17,2.22),"deep")
for k in (-1,1):
    m.ball(f"Plume{k}",(1.08*k,4.12,-.41),(.68,1.85,.71),"violet",(0,0,-k*32))
    m.ball(f"Face{k}",(.64*k,3.55,-1.16),(1.42,1.54,.71),"lavender")
    m.disk(f"Eye{k}",(.64*k,3.54,-1.47),(.25,1.06,1.06),"ink",(0,90,0))
    m.ball(f"Iris{k}",(.64*k,3.52,-1.61),(.54,.66,.15),"sun",glow=True)
    m.ball(f"Pupil{k}",(.64*k,3.52,-1.71),(.17,.48,.08),"ink")
    m.box(f"Brow{k}",(.68*k,4.11,-1.52),(1.54,.19,.26),"gold",(0,0,k*18))
m.box("Beak",(0,3.16,-1.48),(.43,.43,.49),"amber",(24,0,45))
m=Module(34)
m.ball("Mantle",(0,1.89,.24),(2.65,2.32,2.38),"plum")
m.ball("Chest",(0,1.79,-.6),(2.16,1.94,1.25),"lavender")
m.disk("Orrery",(0,1.85,-1.17),(.25,1.34,1.34),"gold",(0,90,0))
m.disk("Moon",(0,1.85,-1.32),(.14,1.08,1.08),"sun",(0,90,0),True)
m.disk("Shadow",(.18,2,-1.42),(.09,.86,.86),"deep",(0,90,0))
for k in (-1,1):
    m.ball(f"Shoulder{k}",(k*1.29,2.05,0),(.77,1.37,1.1),"violet",(0,0,k*25))
    m.box(f"Star{k}",(k*1.37,2.12,-.55),(.34,.34,.17),"sun",(0,0,45),True)
m=Module(35)
for k in (-1,1):
    m.ball(f"Boot{k}",(k*.85,.84,.18),(1.09,1.25,1.22),"deep")
    m.disk(f"Cuff{k}",(k*.85,.69,.17),(.22,1.19,1.19),"gold",(0,0,90))
    for j in (-1,0,1):
        m.ball(f"Talon{k}_{j}",(k*.86+j*.37,.39,-.45),(.36,.56,1.24),"amber",(-19,-12*j,0))
m=Module(36)
m.ball("Cape",(0,2,1.39),(1.68,1.45,.84),"ink")
for k in (-1,1):
    for j in range(4):
        x=k*(1.06+.39*j);y=1.83+j*.38
        m.ball(f"Quill{k}_{j}",(x,y,1.69),(.61,2.15-.15*j,.44),"violet" if j%2 else "deep",(5,0,-k*23))
        m.box(f"Star{k}_{j}",(x,y+.33,1.43),(.23,.23,.13),"sun",(0,0,45),True)
    m.box(f"Ridge{k}",(1.51*k,3.11,1.62),(3.17,.2,.42),"gold",(0,0,k*32))


NAMES += ["Cabeza Quetzal","Corazon de Jade","Garras de Aurora","Plumas del Alba"]
m=Module(37)
m.ball("Crown",(0,3.42,-.38),(2.61,2.07,2.25),"teal")
m.ball("Bib",(0,3.18,-1),(2.4,1.57,1.1),"mint")
for k in (-1,1):
    m.ball(f"Eye{k}",(.65*k,3.48,-1.48),(.78,.93,.34),"ink")
    m.ball(f"Glint{k}",(.62*k,3.56,-1.65),(.34,.46,.15),"sun",glow=True)
    m.ball(f"Crest{k}",(.64*k,4.35,-.11),(.55,1.8,.51),"lime",(21,0,-k*26))
    m.box(f"Frill{k}",(1.22*k,3.29,-.81),(.44,.84,.54),"gold",(12,0,-k*40))
m.ball("Gem",(0,4.15,-1.13),(.48,.58,.4),"aqua",glow=True)
m.box("Beak",(0,3.18,-1.63),(.55,.55,.72),"amber",(18,0,45))
m=Module(38)
m.ball("Hull",(0,1.87,.21),(2.56,2.18,2.29),"teal")
m.ball("Chest",(0,1.7,-.52),(2.04,1.76,1.1),"red")
m.box("Mount",(0,1.92,-1.08),(.95,.95,.27),"gold",(0,0,45))
m.box("Jade",(0,1.92,-1.25),(.62,.62,.27),"aqua",(0,0,45),True)
for k in (-1,1):
    m.ball(f"Mantle{k}",(1.17*k,1.93,.08),(.74,1.64,1.32),"mint",(0,0,k*28))
m=Module(39)
for k in (-1,1):
    m.ball(f"Leg{k}",(.76*k,.88,.14),(1.01,1.18,1.12),"ink")
    m.disk(f"Ring{k}",(.76*k,.69,.14),(.23,1.12,1.12),"aqua",(0,0,90),True)
    for j in (-1,0,1):
        m.ball(f"Claw{k}_{j}",(.76*k+.34*j,.31,-.38),(.4,.53,1.27),"gold",(-10,-j*16,0))
m=Module(40)
for k in (-1,1):
    for j in range(3):
        m.ball(f"Fan{k}_{j}",(k*(.68+.49*j),2.34+.29*j,1.94),(.59,3.5,.48),["teal","mint","lime"][j],(18,0,-k*(18+9*j)))
        m.box(f"Glyph{k}_{j}",(k*(1+.56*j),3.32+.16*j,1.98),(.32,.32,.48),"sun",(0,0,45),True)
    m.ball(f"Train{k}",(k*.44,1.29,2.34),(.55,2.48,.47),"aqua",(-52,0,k*18),True)

def manifest():
    return {"schema": 1, "coordinateSystem": "Roblox studs, Y up, -Z front", "metersPerStud": .28,
            "palette": PALETTE, "modules": [dict(index=m.index, name=NAMES[m.index-1], slot=m.slot+1,
                socket=m.socket, shapes=m.shapes) for m in MODULES]}


def lua(value):
    if isinstance(value, bool): return str(value).lower()
    if isinstance(value, str): return json.dumps(value, ensure_ascii=True)
    if isinstance(value, (list,tuple)): return "{"+",".join(lua(x) for x in value)+"}"
    if isinstance(value, dict): return "{"+",".join(f"[{lua(k)}]={lua(v)}" for k,v in value.items())+"}"
    return str(round(value, 5)) if isinstance(value, float) else str(value)


if __name__ == "__main__":
    data=manifest()
    assert len(data["modules"]) == 40 and [m["index"] for m in data["modules"]] == list(range(1,41))
    (ROOT/"assets/source/mutants/design.json").write_text(json.dumps(data,indent=2)+"\n",encoding="utf8")
    (ROOT/"src/shared/MutantFactoryShared/CreatureArtData.luau").write_text("-- Generated by tools/creature_design.py. Do not edit by hand.\nreturn "+lua(data)+"\n",encoding="utf8")
    print(f"40 original modules; {sum(len(m.shapes) for m in MODULES)} visual elements")
