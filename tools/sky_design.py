"""Two field instruments shared between Blender and the procedural world."""
from math import sin, cos, radians
from world_design import ASSETS, PALETTE, new
import json
ASSETS.clear()
for solar,name in enumerate(("PrismBloom","Helios")):
    s=new(name)
    accent="sun" if solar else "mint"
    shell="amber" if solar else "violet"
    for i,(diameter,color) in enumerate(((6,"ink"),(5.6,accent),(5,"steel"))):
        s("Tier"+str(i),(0,.25+.4*i,0),(.45,diameter,diameter),color,"cylinder",(0,0,90),i==1)
    s("Core",(0,4.75,0),(3.3,3.3,3.3) if solar else (2.1,2.1,2.1),accent,"ball" if solar else "box",(30,45,40),True)
    if solar:
        for k in (-1,1):
            s("Support"+str(k),(k*2,2.2,0),(.65,3,.8),"ink",rot=(0,0,-k*25))
        for j in range(12):
            a=radians(j*30)
            s("Orbit"+str(j),(round(-3.3*sin(a),3),round(4.75+3.3*cos(a),3),0),(1.71,.32,.5),shell if j%3 else "cream",rot=(0,0,j*30))
            if j%2==0:
                s("Ray"+str(j),(round(-2.55*sin(a),3),round(4.75+2.55*cos(a),3),0),(.28,.85,.28),"sun",rot=(0,0,j*30),glow=True)
    else:
        for j in range(8):
            a=radians(j*45)
            s("Petal"+str(j),(round(2.2*cos(a),3),2.6,round(-2.2*sin(a),3)),(1.3,4.2,1.1),shell if j%2 else "teal","ball",(0,j*45,-42))
            s("Seed"+str(j),(round(3.5*cos(a),3),4,round(-3.5*sin(a),3)),(.5,.5,.5),accent,"ball",glow=True)
if __name__=="__main__":
    print(json.dumps(ASSETS,separators=(",",":")))
