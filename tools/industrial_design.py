"""Compact security station and twin-jaw tooling for Mutant Factory."""
import json
from world_design import PALETTE, ASSETS, new
ASSETS.clear()
s=new("AccessConsole")
s("Plinth",(0,.18,0),(2.55,.36,2.1),"ink")
s("Spine",(0,1.7,0),(1.35,2.9,1.15),"steel")
s("Housing",(0,3.1,0),(2.46,2.3,1.35),"ink")
s("Cap",(0,4.34,0),(2.7,.24,1.64),"amber")
for k,tag in ((-1,"A"),(1,"B")):
    s("Screen"+tag,(0,3.38,k*.71),(1.84,1.08,.12),"teal")
    for j in range(3):
        s(tag+str(j),(-.15*j,3.68-j*.29,k*.79),(1.34-.3*j,.085,.06),"mint",glow=True)
    s("Switch"+tag,(0,2.48,k*.83),(.98,.33,.4),"amber")
    s("Rail"+tag,(k*1.13,2.96,0),(.23,1.85,1.51),"cream")
s=new("ServoPress")
s("Crosshead",(0,0,0),(5.9,.6,1.15),"ink")
s("Drive",(0,.44,0),(2.1,.68,1.3),"amber")
s("Piston",(0,-.56,0),(.96,1.3,.94),"steel")
s("Emitter",(0,-1.25,0),(1.55,.28,1.42),"teal",glow=True)
for k,tag in ((-1,"L"),(1,"R")):
    s("Socket"+tag,(k*1.91,0,0),(1.02,.85,1.32),"amber")
    s("Arm"+tag,(k*1.91,-.92,0),(.45,1.3,.64),"cream")
    s("Claw"+tag,(k*1.64,-1.68,0),(1,.32,.86),"ink")
    s("Grip"+tag,(k*1.22,-1.68,0),(.19,.35,.9),"mint",glow=True)
    for j in (-1,1):
        s(tag+str(j),(k*1.91,.01,j*.68),(.44,.44,.1),"steel")
if __name__=="__main__":
    print(json.dumps(ASSETS,separators=(",",":")))
