-- Persist only the validated game schema; no session timestamps or player objects.
local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local Codec={}
local MAX=2^53-1
local function int(v,min,max) return type(v)=="number" and math.isfinite(v) and v%1==0 and v>=min and v<=max end
local function array(t,min,max)
    if type(t)~="table" or #t<min or #t>max then return false end
    for k in t do if not int(k,1,#t) then return false end end
    for i=1,#t do if t[i]==nil then return false end end
    return true
end
function Codec.encode(p,uid)
    if type(p)~="table" or p.schema~=1 or p.userId~=uid or not int(p.serial,4,MAX) or not int(p.coins,0,MAX) or not int(p.bank,0,MAX) or not int(p.recipe,0,2) or not int(p.contract,0,3) or not int(p.contractsDone,0,MAX) or type(p.discovered)~="boolean" or not array(p.units,4,C.config.capacity) then return nil end
    if type(p.foods)~="table" or not int(p.foods.chile,0,C.config.foodLimit) or not int(p.foods.baya,0,C.config.foodLimit) then return nil end
    local copy={schema=1,userId=uid,serial=p.serial,coins=p.coins,bank=p.bank,units={},foods={chile=p.foods.chile,baya=p.foods.baya},recipe=p.recipe,contract=p.contract,contractsDone=p.contractsDone,discovered=p.discovered}
    local seen,installed={},0
    for i,u in p.units do
        if type(u)~="table" or type(u.id)~="string" or #u.id>64 or not int(u.part,1,#C.parts) or (u.status~="stored" and u.status~="pending" and u.status~="installed") then return nil end
        local prefix=tostring(uid)..":";local serial=tonumber(u.id:sub(#prefix+1))
        if u.id:sub(1,#prefix)~=prefix or not int(serial,1,p.serial) or u.id~=prefix..tostring(serial) or seen[u.id] then return nil end
        local unit={id=u.id,part=u.part,status=u.status};copy.units[i]=unit;seen[u.id]=unit
        if u.status=="installed" then installed+=1 end
    end
    if p.creature~=nil then
        local c=p.creature
        if type(c)~="table" or c.id~=tostring(uid)..":mutant:1" or not array(c.units,4,4) or installed~=4 or (c.mutation~=nil and c.mutation~="Inferno") or (c.mutation=="Inferno")~=p.discovered then return nil end
        local ids={};for i,id in c.units do if type(id)~="string" then return nil end;local u=seen[id];if not u or u.status~="installed" or C.parts[u.part].slotIndex~=i then return nil end;ids[i]=id end
        copy.creature={id=c.id,mutation=c.mutation,units=ids}
    elseif installed~=0 or p.discovered or p.recipe~=0 then return nil end
    if not p.discovered and (p.contract~=0 or p.contractsDone~=0) then return nil end
    return copy
end
function Codec.decode(saved,uid,now)
    local p=Codec.encode(saved,uid);if p then p.last=now;p.online=true end;return p
end
return Codec
