-- Versioned balance v0.2.2, original visual recipes in CreatureArtData (v0.2.3).
local C={}
C.slots={"Cabeza","Torso","Locomocion","Accesorio"}
C.tiers={
    {name="Comun",weight=70,guarantee=0,color=Color3.fromRGB(180,197,205)},
    {name="Poco comun",weight=20,guarantee=12,color=Color3.fromRGB(108,229,135)},
    {name="Rara",weight=7,guarantee=25,color=Color3.fromRGB(64,165,255)},
    {name="Epica",weight=2.4,guarantee=40,color=Color3.fromRGB(187,104,255)},
    {name="Legendaria",weight=0.55,guarantee=120,color=Color3.fromRGB(255,183,62)},
    {name="Mitica",weight=0.045,guarantee=1200,color=Color3.fromRGB(255,92,137)},
    {name="Secreta",weight=0.005,guarantee=3600,color=Color3.fromRGB(74,255,224)},
}
local names={"Cabeza Drac","Nucleo Redondo","Patas Elasticas","Cola Bobina","Cabeza Chispa","Nucleo Mecanico","Ruedas Dobles","Alas de Cristal","Cabeza Gel","Nucleo Reactor","Patas Turbo","Antena Prisma","Cabeza Planti","Nucleo Nova","Patas Titan","Cola Cometa","Cabeza Solar","Nucleo Fenix","Patas Graviton","Alas Doradas","Cabeza Eclipse","Nucleo Pulsar","Patas Quantum","Cola Nebulosa","Cabeza Paradoja","Nucleo Infinito","Patas Dimensionales","Alas del Vacio"}
local prices={100,160,220,280,500,750,1000,1500,3000,4000,5500,7500,12000,16000,22000,30000,52000,68000,88000,112000,227500,292500,390000,520000,975000,1300000,1950000,2600000}
local rates={1,2,3,4,5,6,8,10,12,15,18,22,26,32,40,50,65,75,90,100,130,165,205,250,325,400,500,600}
C.parts={}
for i,name in names do C.parts[i]=table.freeze({index=i,id=string.format("p%02d",i),name=name,slot=C.slots[(i-1)%4+1],slotIndex=(i-1)%4+1,tier=math.ceil(i/4),price=prices[i],rate=rates[i]}) end
for _,t in C.tiers do table.freeze(t) end
C.config=table.freeze({startCoins=100,capacity=40,assemblyCost=25,exposure=72,beltEnd=216,cadence=4,bankSeconds=600,foodLimit=12,discoveryReward=100,contractReward=60,plots=8})
table.freeze(C.tiers); table.freeze(C.parts); table.freeze(C.slots)
return table.freeze(C)
