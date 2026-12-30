-- Balance values for progression v0.4.0; no paid currency or random purchases.
local Themes=require(script.Parent.LabThemes)
local P={}
P.events={
    {name="Erupción volcánica",short="Erupción",skin="Magma",color=Color3.fromRGB(255,126,60),harvest=2,hit=1,recipe=2},
    {name="Lluvia de meteoritos",short="Meteoritos",skin="Estelar",color=Color3.fromRGB(191,152,255),harvest=1,hit=2,recipe=2},
    {name="Tormenta eléctrica",short="Tormenta",skin="Plasma",color=Color3.fromRGB(69,238,244),harvest=1,hit=1,recipe=5},
}
-- Stable indices match the legacy skin rotation. Never use the local clock for rewards.
P.exclusives={
    {name="Brasa",base="Inferno",parts={17,6,19,12},level=2},
    {name="Órbita",base="Nebula",parts={29,22,27,36},level=2},
    {name="Fulminante",base="Volt",parts={37,14,23,32},level=2},
}
P.exclusiveAt=20
function P.exclusive(owned,name)
    for i,item in P.exclusives do
        if owned[i] and item.name==name then return item,i end
    end
end
-- Aurora y Bucle alternan el ambiente sin mover los índices de los premios.
local weather={1,2,3,4,5,3}
P.weatherNames={"Erupción volcánica","Lluvia de meteoritos","Tormenta eléctrica","Aurora","Bucle"}
function P.eventAt(wall)
    local slot=math.floor(wall/600)
    local elapsed=math.floor(wall)%600
    local live=elapsed<180
    return {weather=weather[slot%6+1],nextWeather=weather[(slot+1)%6+1],slot=slot,id=slot%3+1,live=live,nextId=(slot+1)%3+1,remaining=(if live then 180 else 600)-elapsed}
end
-- Fusions have a separate collection. They don't consume either recipe.
P.genes={
    {name="Prismal",variant="Cristal",a="Flora",b="Volt",price=1200,color=Color3.fromRGB(101,243,239)},
    {name="Caldera",variant="Magma",a="Inferno",b="Flora",price=1800,color=Color3.fromRGB(255,126,65)},
    {name="Centella",variant="Electricidad",a="Volt",b="Inferno",price=2400,color=Color3.fromRGB(250,219,87)},
}
function P.splice(album,index)
    local spec=P.genes[index]
    if not spec then return nil end
    local a,b=album[spec.a],album[spec.b]
    if not a or not b then return nil end
    return {a.parts[1],b.parts[2],a.parts[3],b.parts[4]}
end
P.formOrder={"Inferno","Flora","Volt","Solara","Nebula"}
P.crops={
    chile={name="Chile",tier="Común",color=Color3.fromRGB(255,95,79)},
    baya={name="Baya",tier="Común",color=Color3.fromRGB(255,176,68)},
    sol={name="Sol",tier="Rara",price=600,seconds=8,color=Color3.fromRGB(255,222,75)},
    luna={name="Luna",tier="Épica",price=1400,seconds=12,color=Color3.fromRGB(190,146,255)},
}
P.gardenColors={Color3.fromRGB(66,244,202),Color3.fromRGB(255,136,185),Color3.fromRGB(101,176,255)}
P.missions={daily={goal=5,reward=250},weekly={goal=7,reward=1500}}
function P.period(id,wall)
    local day=math.floor(wall/86400)
    return if id=="daily" then day else math.floor((day+3)/7)
end
P.forms={
    Solara={parents={"Inferno","Flora"},crop="sol",foods={"sol","chile","baya"},hint="Sol > Chile > Baya",clue="Sol, luego picante y dulce",trait="Radiante",color=P.crops.sol.color},
    Nebula={parents={"Flora","Volt"},crop="luna",foods={"luna","baya","chile"},hint="Luna > Baya > Chile",clue="Luna, luego dulce y picante",trait="Soñadora",color=P.crops.luna.color},
    Inferno={foods={"chile","chile","baya"},hint="Chile > Chile > Baya",trait="Impulsivo",color=Color3.fromRGB(255,139,68)},
    Flora={foods={"baya","baya","chile"},hint="Baya > Baya > Chile",trait="Serena",color=Color3.fromRGB(147,243,115)},
    Volt={foods={"chile","baya","chile"},hint="Chile > Baya > Chile",trait="Inquieto",color=Color3.fromRGB(86,218,255)},
}
P.groupId=0 -- Configure the official community ID before launch.
-- Keep the purchase prompt off until the owner approves sales.
P.goldSalesEnabled=true
P.kits={
    {name="Pip",title="Bienvenida",price=0,credit=100,tint=Color3.fromRGB(83,245,203)},
    {name="Nimbo",title="Huerto lunar",price=750,food="baya",amount=3,tint=Color3.fromRGB(188,148,255)},
    {name="Centinela",title="Forja solar",price=2000,food="chile",amount=4,tint=Color3.fromRGB(255,175,71)},
}
function P.drone(owned,name)
    for i,item in P.kits do
        if owned and owned[i] and item.name==name then return item,i end
    end
end
P.goldPassId=2132904343 -- Golden lab pass, verified by the server.
P.communityReward=500
P.strains={
    {name="Dorada",color=Color3.fromRGB(255,190,46)},
    {name="Radiactiva",color=Color3.fromRGB(143,255,48)},
    {name="Cristalina",color=Color3.fromRGB(63,225,255)},
    {name="Secreta",color=Color3.fromRGB(222,110,255)},
}
P.seedPrice=350
P.seedUses=10
P.growTime=4
function P.rain(now) return now%600<90 end
function P.strain(roll,rain,seed)
    local scale=1+(if rain then 1 else 0)+(if seed then 1 else 0)
    if roll<=scale then return 4 elseif roll<=10*scale then return 3 elseif roll<=40*scale then return 2 elseif roll<=100*scale then return 1 end
    return 0
end
-- Cumulative upgrades. Odds are exclusive percentages of each harvest.
P.gardenTools={
    [0]={name="Sin herramienta",double=10,triple=2},
    {name="Regadera de cobre",price=250,double=20,triple=5},
    {name="Pulverizador de esporas",price=1200,double=32,triple=10},
    {name="Lámpara de plasma",price=5000,double=45,triple=20},
    {name="Dron polinizador",price=12000,double=50,triple=30},
}
function P.harvestYield(level,roll)
    local t=P.gardenTools[level]
    if roll<=t.triple then return 3 end
    return if roll<=t.double+t.triple then 2 else 1
end
P.daily={150,250,350,500,700,1000,1500}
P.upgradeOrder={"efficiency","bank","storage"}
P.upgrades={
    efficiency={name="Calibracion",description="+10% de produccion por nivel",costs={400,1800,7000}},
    bank={name="Bateria auxiliar",description="+5 min de acumulacion por nivel",costs={300,1200,4500}},
    storage={name="Archivo ampliado",description="+4 espacios por nivel",costs={350,1500,6000}},
}
P.zones={
    {key="PrismGarden",name="Jardín Prisma",rank=1,prize=1500,trail="Boreal",color=Color3.fromRGB(91,240,207)},
    {key="SolarObservatory",name="Observatorio Solar",rank=3,prize=12000,trail="Corona solar",color=Color3.fromRGB(255,196,73)},
}
function P.zoneOpen(p,index)
    return P.zones[index]~=nil and (p.prestige or 0)>=P.zones[index].rank
end
function P.samples(mask)
    return bit32.band(mask,1)+bit32.band(bit32.rshift(mask,1),1)+bit32.band(bit32.rshift(mask,2),1)
end
P.ranks={
    {name="Investigador",cost=2500,contracts=2,bonus=10},
    {name="Genetista",cost=12000,contracts=3,bonus=20},
    {name="Bioingeniero",cost=45000,contracts=5,bonus=35},
    {name="Director científico",cost=160000,contracts=8,bonus=50},
    {name="Maestro de mutaciones",cost=500000,contracts=12,bonus=75},
}
function P.rank(p)
    return P.ranks[p.prestige or 0] or {name="Aprendiz",bonus=0}
end
function P.level(p,id) return (p.upgrades and p.upgrades[id]) or 0 end
function P.cost(p,id)
    local d=P.upgrades[id];return d and d.costs[P.level(p,id)+1]
end
function P.capacity(p) return 40+4*P.level(p,"storage") end
function P.bankSeconds(p) return 600+300*P.level(p,"bank") end
function P.available(p,id)
    local form=P.forms[id]
    if not form then return false end
    if not form.parents then return id=="Inferno" or p.discovered end
    return p.seeds[form.crop] and p.album[form.parents[1]]~=nil and p.album[form.parents[2]]~=nil
end
function P.evolution(p)
    local id=if p.creature then p.creature.mutation else p.mutation
    local entry=p.album and p.album[id]
    return if entry then (entry.level-1)*5 else 0
end
function P.rate(p,base) return base*(100+P.evolution(p)+10*P.level(p,"efficiency")+Themes.bonus(p)+P.rank(p).bonus)/100 end
function P.day(wall) return math.floor(wall/86400) end
function P.dailyNext(p) return (p.dailyCount or 0)%#P.daily+1 end
function P.dailyReady(p,wall) return P.day(wall)>(p.lastDailyDay or -1) end
P.jobs={
    {name="Entrenamiento",task="Lanza 3 veces con Práctica",count=3,reward=60,wait=60,icon="practice"},
    {name="Botánica",task="Cosecha en 3 macetas",count=3,reward=80,wait=90,icon="baya"},
    {name="Logística",task="Deposita 1 pieza comprada",count=1,reward=90,wait=120,icon="Archivo"},
}
P.deckPrice=1200
P.loftPrice=2500
P.berries={
    {name="Mora neón",value=25,color=Color3.fromRGB(177,91,255)},
    {name="Baya coral",value=35,color=Color3.fromRGB(255,88,129)},
    {name="Uva polar",value=45,color=Color3.fromRGB(80,183,255)},
    {name="Baya ámbar",value=55,color=Color3.fromRGB(255,166,44)},
}
-- Stable indices are stored in profiles. Append only.
P.medals={
    {title="Primer sueldo",goal="Cobra tu producción",key="paid",need=1,reward=100,icon="Regalos",color=Color3.fromRGB(80,241,191)},
    {title="Explorador",goal="Descubre 8 piezas",key="parts",need=8,reward=250,icon="Libro",color=Color3.fromRGB(112,199,255)},
    {title="Contratista",goal="Completa 3 contratos",key="contracts",need=3,reward=400,icon="Archivo",color=Color3.fromRGB(255,191,80)},
    {title="Naturalista",goal="Registra 3 formas",key="forms",need=3,reward=600,icon="mascota",color=Color3.fromRGB(169,245,93)},
    {title="Genetista",goal="Crea un híbrido",key="hybrids",need=1,reward=800,icon="Reactor",color=Color3.fromRGB(223,156,255)},
    {title="Fénix",goal="Renace una vez",key="rebirths",need=1,reward=1000,icon="Portal",color=Color3.fromRGB(255,145,100)},
}
function P.milestones(p)
    local function count(t)
        local n=0
        for _,value in t do if value then n+=1 end end
        return n
    end
    return {paid=if p.collected then 1 else 0,parts=count(p.foundParts),contracts=p.contractsDone,
        forms=count(p.album),hybrids=count(p.genes),rebirths=p.prestige,claimed=count(p.medals)}
end
return P
