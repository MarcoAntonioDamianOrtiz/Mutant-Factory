local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local G=C.config
local Themes=require(game.ReplicatedStorage.MutantFactoryShared.LabThemes)
local P=require(game.ReplicatedStorage.MutantFactoryShared.Progression)
local S={}
local function validAmount(n) return type(n)=="number" and math.isfinite(n) and n>0 and n%1==0 end
local function addUnit(p,part,status)
    p.serial+=1
    p.foundParts[part]=true
    local u={id=tostring(p.userId)..":"..tostring(p.serial),part=part,status=status}; p.units[#p.units+1]=u; return u
end
function S.new(userId,now)
    local p={schema=1,deck=false,nextSpin=0,bonusSpins=0,paidSpins=0,luckUntil=0,doses=0,receipts={},medals=table.create(#P.medals,false),badge=0,music=40,effects=80,defense=0,captures=0,kits={false,false,false},genes={},volcano=false,job=0,refreshAt={0,0,0},loft=false,archive={},tankOrder={1,2,3,4,5,6,7,8,9,10,11,12,13},quality=0,particles=true,taught=false,collected=false,bays={1,4,3,6},finishes={0,0,0},exclusives={false,false,false},eventSlot=-1,eventScore=0,skins={false,false,false},skin=0,seeds={},gardenColor=1,missions={},album={},targetForm="Inferno",seedUses=0,flavors={chile={},baya={},sol={},luna={}},aura=0,gardenTool=0,prestige=0,cycleStart=0,surveys={0,0},trail=0,userId=userId,serial=0,theme="industrial",foundParts=table.create(#C.parts,false),coins=G.startCoins,units={},creature=nil,bank=0,last=now,online=true,foods={balla=0,chile=2,baya=1,sol=0,luna=0},recipe=0,discovered=false,contract=0,contractsDone=0,upgrades={efficiency=0,bank=0,storage=0},dailyCount=0,lastDailyDay=-1,communityClaimed=false}
    for i=1,4 do addUnit(p,i,"stored") end
    return p
end
function S.medal(p,index,equip)
    if not validAmount(index) or not P.medals[index] or type(equip)~="boolean" then return false end
    local spec=P.medals[index]
    if equip then
        if not p.medals[index] then return false end
        p.badge=if p.badge==index then 0 else index
        return true
    end
    if p.medals[index] or P.milestones(p)[spec.key]<spec.need then return false end
    if not S.credit(p,spec.reward) then return false end
    p.medals[index]=true
    return true
end
function S.setMix(p,music,effects)
    local function level(v)
        return type(v)=="number" and v>=0 and v<=100 and v%10==0
    end
    if not level(music) or not level(effects) then return false end
    p.music=music;p.effects=effects
    return true
end
function S.claimKit(p,index)
    if not validAmount(index) or not P.kits[index] then return false,"Paquete inválido" end
    local spec=P.kits[index]
    if p.kits[index] then return false,"Ya recibiste este paquete" end
    if spec.food and p.foods[spec.food]+spec.amount>G.foodLimit then return false,"Haz espacio para los alimentos" end
    if spec.price>0 and not S.spend(p,spec.price) then return false,"Faltan Mutacoins" end
    if spec.credit and not S.credit(p,spec.credit) then return false,"Saldo al límite" end
    if spec.food then p.foods[spec.food]+=spec.amount end
    p.kits[index]=true
    return true,"¡Paquete recibido! Equipa a "..spec.name.." en Tienda."
end
function S.buyVolcano(p)
    if p.volcano or not S.spend(p,Themes.price) then return false end
    p.volcano=true
    return true
end
function S.equipTheme(p,id,goldOwned,now)
    if type(id)~="string" or not Themes.canEquip(id,p.contractsDone,goldOwned,p.volcano) then return false end
    if now then S.settle(p,now) end
    p.theme=id;return true
end
function S.spend(p,n,earnedOnly)
    if not validAmount(n) or n>p.coins then return false end
    local premium=p.premium or 0
    if earnedOnly and n>p.coins-premium then return false end
    if not earnedOnly then p.premium=math.max(0,premium-n) end
    p.coins-=n
    return true
end
function S.credit(p,n) if not validAmount(n) or p.coins+n>2^53-1 then return false end; p.coins+=n; return true end
function S.fuse(p,index)
    if not validAmount(index) or not P.genes[index] then return false,"Cruce inválido" end
    local spec=P.genes[index]
    if p.genes[spec.name] then return false,"Ya investigaste este cruce" end
    local parts=P.splice(p.album,index)
    if not parts then return false,"Descubre las dos mutaciones primero" end
    if not S.spend(p,spec.price) then return false,"Faltan Mutacoins" end
    p.genes[spec.name]={parts=parts,level=1,gene=index}
    p.companion=spec.name
    return true,spec.name
end
function S.buyUpgrade(p,id,now)
    if type(id)~="string" or not P.upgrades[id] then return false,"Mejora invalida" end
    local cost=P.cost(p,id)
    if not cost then return false,"Nivel maximo" end
    if not S.spend(p,cost) then return false,"Mutacoins insuficientes" end
    S.settle(p,now);p.upgrades[id]+=1
    return true,"Mejora instalada"
end
function S.claimDaily(p,wall)
    if not P.dailyReady(p,wall) then return false,"Ya reclamaste hoy" end
    local reward=P.daily[P.dailyNext(p)]
    if not S.credit(p,reward) then return false,"Saldo al limite" end
    p.lastDailyDay=P.day(wall);p.dailyCount+=1
    return true,"Recompensa diaria +"..reward.." M"
end
function S.claimCommunity(p,verified)
    if verified~=true then return false,"Debes pertenecer a la comunidad" end
    if p.communityClaimed then return false,"Recompensa ya reclamada" end
    if not S.credit(p,P.communityReward) then return false,"Saldo al limite" end
    p.communityClaimed=true
    return true,"Recompensa de comunidad +"..P.communityReward.." M"
end
function S.tradable(p,id)
    if p.exchange then return nil end
    local u=S.unit(p,id)
    if u and not u.bound and u.status=="stored" and (tonumber(id:match(":(%d+)$")) or 0)>4 then return u end
end
function S.buy(p,o,now)
    if p.exchange then return false,"Guardando intercambio" end
    if not o or o.sold or now>=o.expiresAt then return false,"Oferta agotada" end
    for _,u in p.units do
        if u.status=="pending" then return false,"Primero deja la pieza en el almacén" end
    end
    if #p.units>=P.capacity(p) then return false,"Inventario lleno" end
    if not S.spend(p,o.part.price) then return false,"Mutacoins insuficientes" end
    -- No yields between validation, debit and reservation.
    o.sold=true; addUnit(p,o.part.index,"pending"); return true,"Pieza comprada. Llevala al deposito."
end
function S.deposit(p)
    local n=0; for _,u in p.units do if u.status=="pending" then u.status="stored"; n+=1 end end; return n
end
function S.unit(p,id)
    if type(id)~="string" or #id>64 then return nil end
    for _,u in p.units do if u.id==id then return u end end
    return nil
end
function S.rate(p)
    local n=0; if p.creature then for _,id in p.creature.units do local u=S.unit(p,id); if u then n+=C.parts[u.part].rate end end end
    return P.rate(p,n)
end
function S.settle(p,now)
    if not p.online then return end
    local seconds=math.max(0,math.floor(now-p.last))
    -- Keep fractional earnings between collections without rounding each tick.
    local cents=math.round(S.rate(p)*100)
    local current=p.bank*100+(p.carry or 0)
    local total=math.min(current+cents*seconds,math.max(current,cents*P.bankSeconds(p)))
    p.bank=math.floor(total/100)
    p.carry=total%100
    p.last+=seconds
end
function S.assemblyCost(p) return if p.creature then G.assemblyCost else 0 end
function S.assemble(p,ids,now)
    if p.exchange then return false,"Espera a que se guarde el intercambio" end
    if type(ids)~="table" or #ids~=4 then return false,"Selecciona 4 piezas" end
    for key in ids do
        if not validAmount(key) or key>4 then return false,"Selección inválida" end
    end
    local selected,seen={},{}
    for i=1,4 do
        local u=S.unit(p,ids[i]); if not u or seen[u.id] or u.status=="pending" or C.parts[u.part].slotIndex~=i then return false,"Pieza o ranura invalida" end
        seen[u.id]=true; selected[i]=u
    end
    if p.creature then
        local same=true; for i=1,4 do if p.creature.units[i]~=ids[i] then same=false end end
        if same then return false,"Ya instalado" end
    end
    local cost=S.assemblyCost(p); if cost>0 and not S.spend(p,cost) then return false,"Mutacoins insuficientes" end
    S.settle(p,now); p.last=now
    for _,u in p.units do if u.status=="installed" then u.status="stored" end end
    for _,u in selected do u.status="installed" end
    if not p.creature then p.creature={id=tostring(p.userId)..":mutant:1",mutation=nil} end
    -- Copy only server-validated identities; a client table may have extra keys.
    p.creature.units={selected[1].id,selected[2].id,selected[3].id,selected[4].id}; return true,"Mutante instalado"
end
function S.collect(p,now)
    S.settle(p,now); local amount=p.bank
    if amount>0 and S.credit(p,amount) then p.bank=0;p.collected=true; return amount end
    return 0
end
function S.disconnect(p,now) S.settle(p,now); p.online=false end
function S.reconnect(p,now) p.online=true; p.last=now end
function S.harvest(p,name)
    if type(name)~="string" or not P.crops[name] or (P.crops[name].price and not p.seeds[name]) or p.foods[name]>=G.foodLimit then return false end
    p.foods[name]+=1; return true
end
function S.acceptContract(p,slot,wall)
    slot=slot or 1
    wall=wall or os.time()
    local job=P.jobs[slot]
    if not job or not p.creature or not p.discovered or p.contract>0 or wall<p.refreshAt[slot] then return false end
    if slot==3 and #p.units>=P.capacity(p) then
        local carrying=false
        for _,u in p.units do if u.status=="pending" then carrying=true;break end end
        if not carrying then return false end
    end
    local starter=slot==1 and p.contractsDone<6
    p.refreshAt[slot]=wall+(if starter then math.floor(job.wait*2/3) else job.wait)
    p.job=slot
    if slot==1 then p.foods.balla=math.max(p.foods.balla or 0,job.count) end
    p.contract=1
    return true
end
function S.cancelJob(p,slot)
    if p.contract==0 or p.job~=slot or p.exchange then return false end
    p.contract=0
    p.job=0
    return true
end
function S.advance(p,slot)
    if p.contract==0 or p.job~=slot then return end
    local job=P.jobs[slot]
    if p.contract<job.count then
        p.contract+=1
        return job.name.." · "..(p.contract-1).."/"..job.count.." · Siguiente paso "..p.contract
    end
    p.contract=0
    p.job=0
    p.contractsDone+=1
    S.credit(p,job.reward)
    return job.name.." completado  +"..job.reward.." M"..(if not p.deck and p.coins>=P.deckPrice then " · Puedes comprar el piso 2" else "")
end
function S.buyDeck(p)
    if p.deck or not S.spend(p,P.deckPrice) then return false end
    p.deck=true
    return true
end
function S.buyLoft(p)
    if p.loft or not p.deck or not S.spend(p,P.loftPrice) then return false end
    p.loft=true
    return true
end
function S.prizePart(p,index)
    local u=addUnit(p,index,"stored")
    u.bound=true
end
function S.specimen(p,index)
    local key=p.tankOrder[index]
    if not key then return end
    if key<=5 then
        local id=P.formOrder[key]
        return p.album[id],id
    end
    local entry=p.archive[tostring(key-5)]
    return entry,entry and entry.form
end
function S.moveSpecimen(p,from,to)
    local last=if p.loft then 13 else 5
    if not p.deck or type(from)~="number" or type(to)~="number" or from%1~=0 or to%1~=0
        or from<1 or from>last or to<1 or to>last or not S.specimen(p,from) then return false end
    p.tankOrder[from],p.tankOrder[to]=p.tankOrder[to],p.tankOrder[from]
    return true
end
function S.preserve(p,slot)
    if not p.loft or not p.creature or not p.album[p.creature.mutation] or type(slot)~="number" or slot%1~=0 or slot<1 or slot>8 then return false end
    local id=p.creature.mutation
    local parts={}
    for i,uid in p.creature.units do parts[i]=S.unit(p,uid).part end
    p.archive[tostring(slot)]={form=id,parts=parts,level=p.album[id].level}
    return true
end
function S.selectForm(p,id)
    if type(id)~="string" or not p.creature or not P.available(p,id) then return false end
    if p.targetForm~=id then p.recipe=0;p.targetForm=id end
    return true
end
function S.mission(p,id,wall,advance)
    local period=P.period(id,wall)
    local row=p.missions[id]
    if not row or row.period<period then
        row={period=period,count=0};p.missions[id]=row
    end
    local spec=P.missions[id]
    if advance and period==row.period and row.count<spec.goal then
        row.count+=1
        if row.count==spec.goal then S.credit(p,spec.reward);return spec.reward end
    end
    return 0
end
function S.garden(p,key)
    if type(key)=="number" and P.gardenColors[key] then p.gardenColor=key;return true,"Color aplicado" end
    local crop=P.crops[key]
    if not crop or not crop.price or p.seeds[key] then return false,"Semilla no disponible" end
    if not S.spend(p,crop.price) then return false,"Faltan Mutacoins" end
    p.seeds[key]=true
    return true,"Nuevo cultivo: "..crop.name
end
function S.hit(p,name,practice,now)
    if not p.creature then return false,"Ensambla tu mutante" end
    if practice then
        if name~="practice" or (p.foods.balla or 0)<1 then return false,"Recoge un balón" end
        p.foods.balla-=1
        if p.job~=1 or p.contract<=0 then return true,"Lanzamiento libre" end
        return true,S.advance(p,1)
    end
    if not P.crops[name] then return false,"Alimento invalido" end
    if p.foods[name]<=0 then return false,"Cosecha mas alimento" end
    p.foods[name]-=1
    local variant=table.remove(p.flavors[name],1)
    if variant then p.aura=variant end
    local id=p.targetForm
    local foods=P.forms[id].foods
    if name==foods[p.recipe+1] then p.recipe+=1 else p.recipe=if name==foods[1] then 1 else 0 end
    if p.recipe==3 then
        if now then S.settle(p,now) end
        p.recipe=0;p.creature.mutation=id
        local prev=p.album[id]
        local entry={level=math.min(3,if prev then prev.level+1 else 1),parts={}}
        for i,uid in p.creature.units do entry.parts[i]=S.unit(p,uid).part end
        p.album[id]=entry
        if not prev then
            p.discovered=true;S.credit(p,G.discoveryReward)
            return true,id.." descubierta +100 M",true
        end
        return true,id.."  |  Nivel "..entry.level,true
    end
    return true,id.."  |  Receta "..p.recipe.."/3"
end
function S.survey(p,index,sample)
    if not validAmount(index) or not P.zoneOpen(p,index) or not validAmount(sample) or sample>3 then return false,"Zona bloqueada" end
    local mask=p.surveys[index]
    local flag=bit32.lshift(1,sample-1)
    if bit32.band(mask,flag)~=0 then return false,"Muestra ya analizada" end
    local result=mask+flag
    local zone=P.zones[index]
    if result==7 then
        if not S.credit(p,zone.prize) then return false,"Saldo al límite" end
        p.trail=index
    end
    p.surveys[index]=result
    if result==7 then return true,"3/3 · +"..zone.prize.." M y estela "..zone.trail end
    return true,zone.name.." · "..P.samples(result).."/3 muestras"
end
function S.trail(p,index)
    if not validAmount(index) or p.surveys[index]~=7 then return false end
    p.trail=if p.trail==index then 0 else index
    return true
end
function S.evolve(p,target,now)
    local level=p.prestige or 0
    local rank=P.ranks[level+1]
    if not rank or target~=level+1 then return false,"Rango no disponible" end
    if p.contractsDone-(p.cycleStart or 0)<rank.contracts then return false,"Faltan contratos" end
    if not S.spend(p,rank.cost) then return false,"Faltan Mutacoins" end
    S.settle(p,now)
    p.prestige=target;p.cycleStart=p.contractsDone
    return true,rank.name.." · +"..rank.bonus.."% de producción"
end
function S.buyTool(p,level)
    if level~=(p.gardenTool or 0)+1 or not P.gardenTools[level] then return false,"Herramienta no disponible" end
    local tool=P.gardenTools[level]
    if not S.spend(p,tool.price,true) then return false,"Necesitas M ganadas en la fábrica para mejorar la cosecha" end
    p.gardenTool=level
    return true,tool.name.." equipada"
end
function S.buySeeds(p)
    if p.seedUses>0 then return false,"Termina primero tus semillas" end
    if not S.spend(p,P.seedPrice,true) then return false,"Las semillas requieren M ganadas en la fábrica" end
    p.seedUses=P.seedUses
    return true,"Semillas activadas"
end
function S.pick(p,food,owner,roll,variantRoll,rain)
    if owner~=p.userId or not P.crops[food] or (P.crops[food].price and not p.seeds[food]) then return false,"Usa el huerto de tu laboratorio" end
    local room=G.foodLimit-p.foods[food]
    if room<=0 then return false,"Almacén lleno" end
    local need=if food=="chile" then 1 elseif food=="baya" then 3 else 5
    local base=if (p.prestige or 0)>=need then 3 else 1
    local mult=P.harvestYield(p.gardenTool or 0,roll)
    local amount=math.min(room,base*mult)
    p.foods[food]+=amount
    local strain=P.strain(variantRoll or 1000,rain,p.seedUses>0)
    if p.seedUses>0 then p.seedUses-=1 end
    if strain>0 then
        for _=1,amount do table.insert(p.flavors[food],strain) end
    end
    local quality=if strain>0 then P.strains[strain].name else({"Normal","Abundante x2","Extraordinaria x3"})[mult]
    return true,quality.." · +"..amount.." "..food..(if amount<base*mult then " (límite)" else ""),strain,amount
end
-- Only successful server-side activities can reach this function.
function S.eventAction(p,kind,wall)
    local e=P.eventAt(wall)
    if not e.live or p.eventSlot>e.slot or (kind~="harvest" and kind~="hit" and kind~="finish") then return 0 end
    if p.eventSlot~=e.slot then p.eventSlot=e.slot;p.eventScore=0 end
    local spec=P.events[e.id]
    local prior=p.eventScore
    local points=if kind=="finish" then spec.hit+spec.recipe else spec[kind]
    p.eventScore=math.min(9999,prior+points)
    local reward=0
    if prior<5 and p.eventScore>=5 then reward+=200 end
    if prior<12 and p.eventScore>=12 then reward+=400;p.skins[e.id]=true end
    if reward>0 then S.credit(p,reward) end
    if prior<P.exclusiveAt and p.eventScore>=P.exclusiveAt and not p.exclusives[e.id] then
        p.exclusives[e.id]=true
        return reward,P.exclusives[e.id].name
    end
    return reward
end
function S.equipSkin(p,index)
    if type(index)~="number" or (index~=0 and not p.skins[index]) then return false end
    p.skin=index;return true
end
function S.eventBoard(active,e)
    local rows={}
    for player,p in active do
        if p.eventSlot==e.slot and p.eventScore>0 then
            table.insert(rows,{name=player.DisplayName,uid=player.UserId,score=p.eventScore})
        end
    end
    table.sort(rows,function(a,b)
        if a.score==b.score then return a.uid<b.uid end
        return a.score>b.score
    end)
    return rows
end
function S.relocate(p,source,target)
    if type(target)~="number" or target%1~=0 or target<1 or target>6 or source==target then return false end
    local index=table.find(p.bays,source)
    if not index then return false end
    local other=table.find(p.bays,target)
    if other then p.bays[other]=source end
    p.bays[index]=target
    return true
end
return S
