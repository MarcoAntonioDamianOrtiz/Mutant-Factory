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
local names={"Cabeza Drac","Nucleo Redondo","Patas Elasticas","Cola Bobina","Cabeza Chispa","Nucleo Mecanico","Ruedas Dobles","Alas de Cristal","Cabeza Gel","Nucleo Reactor","Patas Turbo","Antena Prisma","Cabeza Planti","Nucleo Nova","Patas Titan","Cola Cometa","Cabeza Solar","Nucleo Fenix","Patas Graviton","Alas Doradas","Cabeza Eclipse","Nucleo Pulsar","Patas Quantum","Cola Nebulosa","Cabeza Paradoja","Nucleo Infinito","Patas Dimensionales","Alas del Vacio","Cabeza Ajolux","Corazon de Arrecife","Patas Paleta","Cola de Marea","Cabeza Noctiluz","Nucleo Lunar","Garras de Medianoche","Alas de Eclipse","Cabeza Quetzal","Corazon de Jade","Garras de Aurora","Plumas del Alba"}
local prices={100,160,220,280,500,750,1000,1500,3000,4000,5500,7500,12000,16000,22000,30000,52000,68000,88000,112000,227500,292500,390000,520000,975000,1300000,1950000,2600000,34000,38000,42000,46000,132000,152000,174000,196000,3100000,3700000,4400000,5200000}
local rates={1,2,3,4,5,6,8,10,12,15,18,22,26,32,40,50,65,75,90,100,130,165,205,250,325,400,500,600,53,56,59,62,106,112,118,124,680,760,850,960}
C.parts={}
-- Saved indices never change. Book rank follows production, including inserted series.
C.pages=table.freeze({1,2,3,4,8,5,9,6,7,10})
C.byTier={}
for i in C.tiers do C.byTier[i]={} end
for page,group in C.pages do
    local tier=if group==8 then 4 elseif group==9 then 5 elseif group==10 then 7 else group
    for k=1,4 do
        local i=(group-1)*4+k
        C.parts[i]=table.freeze({index=i,rank=(page-1)*4+k,id=string.format("p%02d",i),name=names[i],
            family=if group==8 then "Ajolux" elseif group==9 then "Noctiluz" elseif group==10 then "Quetzal" else nil,
            slot=C.slots[k],slotIndex=k,tier=tier,price=prices[i],rate=rates[i]})
        table.insert(C.byTier[tier],i)
    end
end
for _,pool in C.byTier do table.freeze(pool) end
table.freeze(C.byTier)
for _,t in C.tiers do table.freeze(t) end
C.config=table.freeze({startCoins=100,capacity=40,assemblyCost=25,exposure=72,beltEnd=216,cadence=4,bankSeconds=600,foodLimit=12,discoveryReward=100,contractReward=60,plots=8})
table.freeze(C.tiers); table.freeze(C.parts); table.freeze(C.slots)
return table.freeze(C)
