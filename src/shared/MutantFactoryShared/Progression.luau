-- Balance values for progression v0.4.0; no paid currency or random purchases.
local Themes=require(script.Parent.LabThemes)
local P={}
P.groupId=0 -- Configure the official community ID before launch.
P.goldPassId=2132904343 -- Created off sale; see docs/phase6-verification.md.
P.communityReward=500
-- Cumulative upgrades. Odds are exclusive percentages of each harvest.
P.gardenTools={
    [0]={name="Sin herramienta",double=10,triple=2},
    {name="Regadera de cobre",price=250,double=20,triple=5},
    {name="Pulverizador de esporas",price=1200,double=32,triple=10},
    {name="Lámpara de plasma",price=5000,double=45,triple=20},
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
function P.rate(p,base) return base*(100+10*P.level(p,"efficiency")+Themes.bonus(p)+P.rank(p).bonus)/100 end
function P.day(wall) return math.floor(wall/86400) end
function P.dailyNext(p) return (p.dailyCount or 0)%#P.daily+1 end
function P.dailyReady(p,wall) return P.day(wall)>(p.lastDailyDay or -1) end
return P
