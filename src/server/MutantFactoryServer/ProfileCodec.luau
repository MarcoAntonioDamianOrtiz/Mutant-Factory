-- Persist only the validated game schema; no session timestamps or player objects.
local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local Codec={}
local gearKeys=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog).keys
local Themes=require(game.ReplicatedStorage.MutantFactoryShared.LabThemes)
local P=require(game.ReplicatedStorage.MutantFactoryShared.Progression)
local MAX=2^53-1
local function int(v,min,max) return type(v)=="number" and math.isfinite(v) and v%1==0 and v>=min and v<=max end
local function array(t,min,max)
    if type(t)~="table" or #t<min or #t>max then return false end
    for k in t do if not int(k,1,#t) then return false end end
    for i=1,#t do if t[i]==nil then return false end end
    return true
end
function Codec.encode(p,uid)
    if type(p)~="table" or p.schema~=1 or p.userId~=uid or not int(p.serial,4,MAX) or not int(p.coins,0,MAX) or not int(p.bank,0,MAX) or not int(p.recipe,0,2) or not int(p.contract,0,3) or not int(p.contractsDone,0,MAX) or type(p.discovered)~="boolean" or not array(p.units,4,52) then return nil end
    if type(p.foods)~="table" or not int(p.foods.chile,0,C.config.foodLimit) or not int(p.foods.baya,0,C.config.foodLimit) then return nil end
    local copy={schema=1,userId=uid,serial=p.serial,coins=p.coins,bank=p.bank,units={},foods={chile=p.foods.chile,baya=p.foods.baya},recipe=p.recipe,contract=p.contract,contractsDone=p.contractsDone,discovered=p.discovered}
    -- Optional fields migrate profiles from 0.3.0; reject malformed new data.
    local levels=p.upgrades;if levels==nil then levels={efficiency=0,bank=0,storage=0} end
    if type(levels)~="table" then return nil end
    copy.upgrades={}
    for _,id in P.upgradeOrder do
        if not int(levels[id],0,#P.upgrades[id].costs) then return nil end
        copy.upgrades[id]=levels[id]
    end
    if #p.units>P.capacity(copy) then return nil end
    local dailyCount=p.dailyCount;if dailyCount==nil then dailyCount=0 end
    local lastDay=p.lastDailyDay;if lastDay==nil then lastDay=-1 end
    local community=p.communityClaimed;if community==nil then community=false end
    if not int(dailyCount,0,MAX-1) or not int(lastDay,-1,MAX) or type(community)~="boolean" or (dailyCount==0)~=(lastDay==-1) then return nil end
    copy.dailyCount=dailyCount;copy.lastDailyDay=lastDay;copy.communityClaimed=community
    local found=table.create(#C.parts,false)
    if p.foundParts~=nil then
        if not array(p.foundParts,28,28) and not array(p.foundParts,36,36) and not array(p.foundParts,#C.parts,#C.parts) then return nil end
        for i,v in p.foundParts do if type(v)~="boolean" then return nil end;found[i]=v end
    end
    copy.foundParts=found
    local theme=p.theme or "industrial"
    copy.volcano=p.volcano==true
    if not Themes.canEquip(theme,p.contractsDone,theme=="dorada",copy.volcano) then return nil end -- preference only; server rechecks ownership before applying
    if p.carry~=nil and not int(p.carry,0,99) then return nil end
    copy.carry=p.carry or 0
    if p.gardenTool~=nil and not int(p.gardenTool,0,#P.gardenTools) then return nil end
    copy.gardenTool=p.gardenTool or 0
    copy.theme=theme
    if p.aura~=nil and not int(p.aura,0,#P.strains) then return nil end
    if p.seedUses~=nil and not int(p.seedUses,0,P.seedUses) then return nil end
    copy.aura=p.aura or 0;copy.seedUses=p.seedUses or 0
    copy.seeds={};copy.missions={}
    if p.seeds~=nil and type(p.seeds)~="table" then return nil end
    if p.missions~=nil and type(p.missions)~="table" then return nil end
    copy.gardenColor=if p.gardenColor==nil then 1 else p.gardenColor
    if not int(copy.gardenColor,1,#P.gardenColors) then return nil end
    for _,key in {"sol","luna"} do
        local owned=if p.seeds then p.seeds[key] else nil
        if owned~=nil and type(owned)~="boolean" then return nil end
        copy.seeds[key]=owned==true
        local amount=if p.foods[key]==nil then 0 else p.foods[key]
        if not int(amount,0,if owned then C.config.foodLimit else 0) then return nil end
        copy.foods[key]=amount
    end
    for key,row in (p.missions or {}) do
        if not P.missions[key] or type(row)~="table" or not int(row.period,0,MAX) or not int(row.count,0,P.missions[key].goal) then return nil end
        copy.missions[key]={period=row.period,count=row.count}
    end
    copy.flavors={chile={},baya={},sol={},luna={}}
    if p.flavors~=nil then
        if type(p.flavors)~="table" then return nil end
        for name in P.crops do
            local q=p.flavors[name]
            if q==nil and P.crops[name].price then q={} end
            if not array(q,0,copy.foods[name]) then return nil end
            for i,variant in q do
                if not int(variant,1,#P.strains) then return nil end
                copy.flavors[name][i]=variant
            end
        end
    end
    local rank=p.prestige;if rank==nil then rank=0 end
    local start=p.cycleStart;if start==nil then start=0 end
    if not int(rank,0,#P.ranks) or not int(start,0,p.contractsDone) then return nil end
    local minimum=0
    for i=1,rank do minimum+=P.ranks[i].contracts end
    if start<minimum or (rank==0 and start~=0) then return nil end
    copy.prestige=rank;copy.cycleStart=start
    copy.surveys={0,0}
    if p.surveys~=nil then
        if not array(p.surveys,2,2) then return nil end
        for i,mask in p.surveys do
            if not int(mask,0,7) or (mask>0 and not P.zoneOpen(copy,i)) then return nil end
            copy.surveys[i]=mask
        end
    end
    copy.trail=if p.trail==nil then 0 else p.trail
    if not int(copy.trail,0,2) or (copy.trail~=0 and copy.surveys[copy.trail]~=7) then return nil end
    local seen,installed={},0
    for i,u in p.units do
        if type(u)~="table" or type(u.id)~="string" or #u.id>64 or not int(u.part,1,#C.parts) or (u.status~="stored" and u.status~="pending" and u.status~="installed") then return nil end
        local prefix=tostring(uid)..":";local serial=tonumber(u.id:sub(#prefix+1))
        if u.id:sub(1,#prefix)~=prefix or not int(serial,1,p.serial) or u.id~=prefix..tostring(serial) or seen[u.id] then return nil end
        local unit={id=u.id,part=u.part,status=u.status,bound=u.bound==true,caseType=if int(u.caseType,1,5) then u.caseType else nil,pinned=u.pinned==true and u.status=="stored"};copy.units[i]=unit;seen[u.id]=unit;found[u.part]=true
        if u.status=="installed" then installed+=1 end
    end
    if p.exchange~=nil then
        local t=p.exchange
        if type(t)~="table" or type(t.tx)~="string" or #t.tx~=36 or not t.tx:match("^[%x%-]+$") then return nil end
        local u=seen[t.id]
        if not u or u.bound or u.status~="stored" or tonumber(u.id:match(":(%d+)$"))<=4 or u.part~=t.give or not int(t.take,1,#C.parts) or t.give==t.take then return nil end
        copy.exchange={tx=t.tx,id=u.id,give=t.give,take=t.take}
    end
    if p.creature~=nil then
        local c=p.creature
        if type(c)~="table" or c.id~=tostring(uid)..":mutant:1" or not array(c.units,4,4) or installed~=4 or (c.mutation~=nil and (type(c.mutation)~="string" or not P.forms[c.mutation])) or (c.mutation~=nil)~=p.discovered then return nil end
        local ids={};for i,id in c.units do if type(id)~="string" then return nil end;local u=seen[id];if not u or u.status~="installed" or C.parts[u.part].slotIndex~=i then return nil end;ids[i]=id end
        copy.creature={id=c.id,mutation=c.mutation,units=ids}
    elseif installed~=0 or p.discovered or p.recipe~=0 then return nil end
    if not p.discovered and (p.contract~=0 or p.contractsDone~=0) then return nil end
    copy.album={}
    copy.targetForm=if p.targetForm==nil then "Inferno" else p.targetForm
    if type(copy.targetForm)~="string" or not P.forms[copy.targetForm] or (not p.discovered and copy.targetForm~="Inferno") then return nil end
    if p.album==nil and p.discovered then
        local parts={}
        for i,id in copy.creature.units do parts[i]=seen[id].part end
        copy.album.Inferno={level=1,parts=parts}
    elseif p.album~=nil then
        if type(p.album)~="table" then return nil end
        for id,entry in p.album do
            if not p.discovered or not P.forms[id] or type(entry)~="table" or not int(entry.level,1,3) or not array(entry.parts,4,4) then return nil end
            local parts={}
            for slot,idx in entry.parts do
                if not int(idx,1,#C.parts) or not found[idx] or C.parts[idx].slotIndex~=slot then return nil end
                parts[slot]=idx
            end
            copy.album[id]={level=entry.level,parts=parts}
        end
    end
    if p.discovered and (not copy.album.Inferno or not copy.album[copy.creature.mutation]) then return nil end
    if not P.available(copy,copy.targetForm) then return nil end
    for id in copy.album do if not P.available(copy,id) then return nil end end
    local bays=if p.bays==nil then {1,4,3,6} else p.bays
    local finishes=if p.finishes==nil then {0,0,0} else p.finishes
    if not array(bays,4,4) or not array(finishes,3,3) then return nil end
    local seen={}
    for _,v in bays do
        if not int(v,1,6) or seen[v] then return nil end
        seen[v]=true
    end
    for _,v in finishes do if not int(v,0,3) then return nil end end
    copy.bays=table.clone(bays);copy.finishes=table.clone(finishes)
    copy.kits={false,false,false}
    if p.kits~=nil then
        if not array(p.kits,#P.kits,#P.kits) then return nil end
        for i,owned in p.kits do
            if type(owned)~="boolean" then return nil end
            copy.kits[i]=owned
        end
    end
    copy.exclusives={false,false,false}
    if p.exclusives~=nil then
        if not array(p.exclusives,3,3) then return nil end
        for i,v in p.exclusives do
            if type(v)~="boolean" or (v and (type(p.skins)~="table" or p.skins[i]~=true)) then return nil end
            copy.exclusives[i]=v
        end
    end
    copy.skins={false,false,false}
    if p.skins~=nil then
        if not array(p.skins,3,3) then return nil end
        for i,v in p.skins do
            if type(v)~="boolean" then return nil end
            copy.skins[i]=v
        end
    end
    copy.job=p.job or (if p.contract>0 then 1 else 0)
    if not int(copy.job,0,3) or (copy.job==0)~=(p.contract==0) or (copy.job>0 and p.contract>P.jobs[copy.job].count) then return nil end
    local timers=p.refreshAt or {0,0,0}
    if not array(timers,3,3) then return nil end
    for _,t in timers do if not int(t,0,MAX) then return nil end end
    copy.refreshAt=table.clone(timers)
    copy.loft=p.loft==true
    if p.deck~=nil and type(p.deck)~="boolean" then return nil end
    copy.deck=if p.deck==nil then p.contractsDone>=6 else p.deck
    if copy.loft and not copy.deck then return nil end
    for _,key in {"nextSpin","bonusSpins","paidSpins","luckUntil","doses"} do
        local v=if p[key]==nil then 0 else p[key]
        if not int(v,0,MAX) then return nil end
        copy[key]=v
    end
    copy.premium=p.premium or 0
    if not int(copy.premium,0,p.coins) then return nil end
    copy.customRack=p.customRack==true
    copy.wheelLog={}
    if p.wheelLog~=nil then
        if not array(p.wheelLog,0,10) then return nil end
        for i,item in p.wheelLog do
            if not int(item,1,6) then return nil end
            copy.wheelLog[i]=item
        end
    end
    copy.auditPass=if int(p.auditPass,1,MAX) then p.auditPass else nil
    copy.vipSeen=p.vipSeen==true
    local balls=p.foods.balla
    if balls==nil then balls=if copy.job==1 and copy.contract>0 then math.max(0,4-copy.contract) else 0 end
    if not int(balls,0,C.config.foodLimit) then return nil end
    copy.foods.balla=balls
    copy.coinGear={}
    if p.coinGear~=nil then
        if type(p.coinGear)~="table" then return nil end
        for _,item in require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog).gear do
            local key=tostring(item[2])
            if item.coins and p.coinGear[key]==true then copy.coinGear[key]=true end
        end
    end
    copy.licenses={}
    if p.licenses~=nil then
        if type(p.licenses)~="table" then return nil end
        for k,v in p.licenses do
            if type(k)~="string" or not k:match("^%d+$") or #k>18 or v~=true then return nil end
            copy.licenses[k]=true
        end
    end
    -- Se aceptan índices de versiones anteriores y claves estables en los guardados nuevos.
    local equipped=p.equipped
    if type(equipped)=="string" then
        equipped=table.find(gearKeys,equipped)
        if not equipped then return nil end
    end
    if equipped~=nil and not int(equipped,1,#gearKeys) then return nil end
    copy.equipped=if equipped and equipped>1 then gearKeys[equipped] else nil
    for k,limit in {titleIndex=4,rental=4,rentalEnd=MAX,titleTickets=MAX,speedEnd=MAX,speedTickets=MAX} do
        local value=p[k] or 0
        if not int(value,0,limit) then return nil end
        copy[k]=value
    end
    copy.receipts={}
    if p.receipts~=nil then
        if type(p.receipts)~="table" then return nil end
        for id,v in p.receipts do
            if type(id)~="string" or #id>128 or v~=true then return nil end
            copy.receipts[id]=true
        end
    end
    local order=p.tankOrder or {1,2,3,4,5,6,7,8,9,10,11,12,13}
    if not array(order,13,13) then return nil end
    local used={}
    for i,key in order do
        if not int(key,1,13) or used[key] or (not copy.loft and i>5 and i~=key) then return nil end
        used[key]=true
    end
    copy.tankOrder=table.clone(order)
    copy.archive={}
    if p.archive~=nil then
        if type(p.archive)~="table" then return nil end
        for key,v in p.archive do
            if not copy.loft or type(key)~="string" or not key:match("^[1-8]$") or type(v)~="table" or not copy.album[v.form] or not int(v.level,1,3) or not array(v.parts,4,4) then return nil end
            for i,idx in v.parts do
                if not int(idx,1,#C.parts) or not found[idx] or C.parts[idx].slotIndex~=i then return nil end
            end
            copy.archive[key]={form=v.form,level=v.level,parts=table.clone(v.parts)}
        end
    end
    copy.defense=if p.defense==nil then 0 else p.defense
    copy.captures=if p.captures==nil then 0 else p.captures
    if not int(copy.defense,0,3) or not int(copy.captures,0,999999) then return nil end
    if p.trophy~=nil then
        local t=p.trophy
        if type(t)~="table" or type(t.form)~="string" or not P.forms[t.form] or not int(t.level,1,3) or not array(t.parts,4,4) or copy.captures==0 then return nil end
        for i,idx in t.parts do
            if not int(idx,1,#C.parts) or C.parts[idx].slotIndex~=i then return nil end
        end
        copy.trophy={form=t.form,level=t.level,parts=table.clone(t.parts)}
    end
    copy.genes={}
    if p.genes~=nil then
        if type(p.genes)~="table" then return nil end
        for name,g in p.genes do
            if type(g)~="table" or not int(g.gene,1,#P.genes) or not array(g.parts,4,4) then return nil end
            if P.genes[g.gene].name~=name or not P.splice(copy.album,g.gene) then return nil end
            local parts={}
            for slot,idx in g.parts do
                if not int(idx,1,#C.parts) or C.parts[idx].slotIndex~=slot or not found[idx] then return nil end
                parts[slot]=idx
            end
            copy.genes[name]={level=1,parts=parts,gene=g.gene}
        end
    end
    if p.companion~=nil and (type(p.companion)~="string" or not (copy.album[p.companion] or copy.genes[p.companion] or P.exclusive(copy.exclusives,p.companion) or P.drone(copy.kits,p.companion))) then return nil end
    copy.companion=p.companion
    for key,default in {music=40,effects=80} do
        local value=if p[key]==nil then default else p[key]
        if not int(value,0,100) or value%10~=0 then return nil end
        copy[key]=value
    end
    copy.quality=if p.quality==nil then 0 else p.quality
    if not int(copy.quality,0,3) then return nil end
    for key,default in {particles=true,taught=p.discovered,collected=false} do
        copy[key]=if p[key]==nil then default else p[key]
        if type(copy[key])~="boolean" then return nil end
    end
    copy.skin=if p.skin==nil then 0 else p.skin
    if not int(copy.skin,0,3) or (copy.skin>0 and not copy.skins[copy.skin]) then return nil end
    copy.eventSlot=if p.eventSlot==nil then -1 else p.eventSlot
    copy.eventScore=if p.eventScore==nil then 0 else p.eventScore
    if not int(copy.eventSlot,-1,MAX) or not int(copy.eventScore,0,9999) or (copy.eventSlot<0 and copy.eventScore>0) then return nil end
    copy.medals=table.create(#P.medals,false)
    if p.medals~=nil then
        if not array(p.medals,1,#P.medals) then return nil end
        for i,earned in p.medals do
            if type(earned)~="boolean" then return nil end
            copy.medals[i]=earned
        end
    end
    copy.badge=if p.badge==nil then 0 else p.badge
    if not int(copy.badge,0,#P.medals) or (copy.badge>0 and not copy.medals[copy.badge]) then return nil end
    return copy
end
function Codec.decode(saved,uid,now)
    local p=Codec.encode(saved,uid);if p then p.equipped=table.find(gearKeys,p.equipped) or 1;p.last=now;p.online=true end;return p
end
return Codec
