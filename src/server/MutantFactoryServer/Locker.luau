local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local market=game:GetService("MarketplaceService")
local Locker={}
local State=require(script.Parent.GameState)
function Locker.pin(p,id)
    if type(id)~="string" or p.exchange then return false end
    local count=0
    local unit
    for _,u in p.units do
        if u.status~="stored" then u.pinned=nil
        elseif u.id==id then unit=u
        elseif u.pinned then count+=1 end
    end
    if not unit or count>=3 and not unit.pinned then return false end
    unit.pinned=not unit.pinned
    p.customRack=true
    return true
end
function Locker.delete(p,id,part)
    if p.exchange or type(id)~="string" or #id>64 then return false end
    for i,u in p.units do
        if u.id==id and u.part==part and u.status=="stored" and (tonumber(id:match(":(%d+)$")) or 0)>4 then
            table.remove(p.units,i)
            return true
        end
    end
    return false
end
function Locker.owns(p,item)
    return item~=nil and (item[2]==0 or (item.coins and p.coinGear and p.coinGear[tostring(item[2])]) or (p.verified and p.verified[tostring(item[2])]==true))
end
function Locker.buyGear(p,i)
    local item=G.gear[i]
    if not item or not item.coins or p.exchange or Locker.owns(p,item) then return false end
    local key=tostring(item[2])
    if not p.gearChecked or not p.gearChecked[key] then return false end
    if not State.spend(p,item.coins) then return false end
    p.coinGear=p.coinGear or {}
    p.coinGear[key]=true
    return true
end
function Locker.title(p,i,wall)
    return G.titles[i] and (Locker.owns(p,G.titles[i]) or (p.rental==i and p.rentalEnd>wall))
end
function Locker.rent(p,i,wall)
    if not G.titles[i] or p.titleTickets<1 or p.rentalEnd>wall or Locker.owns(p,G.titles[i]) then return false end
    p.titleTickets-=1;p.rental=i;p.rentalEnd=wall+86400;p.titleIndex=i
    return true
end
local function show(player,p)
    local idx=if Locker.title(p,p.titleIndex,os.time()) then p.titleIndex else 0
    player:SetAttribute("MFTitle",idx)
    player:SetAttribute("MFGear",if Locker.owns(p,G.gear[p.equipped]) then p.equipped else 1)
end
local function verify(player,p,id,active)
    local key=tostring(id)
    local ok,owned=pcall(market.UserOwnsGamePassAsync,market,player.UserId,id)
    if active[player]~=p or not ok then return end
    p.gearChecked[key]=true
    p.licenses[key]=owned or nil;p.verified[key]=owned or nil
    show(player,p)
end
function Locker.load(player,p,active,publish)
    p.verified={};p.gearChecked={}
    show(player,p)
    task.spawn(function()
        for _,list in {G.gear,G.titles} do
            for _,spec in list do
                if active[player]~=p then return end
                if spec[2]>0 then verify(player,p,spec[2],active) end
            end
        end
        if active[player]==p then publish(player) end
    end)
end
function Locker.bind(active,action,allow,notify,publish,raids)
    market.PromptGamePassPurchaseFinished:Connect(function(player,id,bought)
        local p=active[player]
        if not p or not bought then return end
        for _,list in {G.gear,G.titles} do
            for _,item in list do
                if item[2]==id then
                    verify(player,p,id,active)
                    if active[player]==p then publish(player) end
                    return
                end
            end
        end
    end)
    action.OnServerEvent:Connect(function(player,kind,verb,id,part)
        if kind~="locker" or not allow(player,"locker",.28) then return end
        local p=active[player]
        if not p then return end
        if verb=="buyGear" then
            if type(id)~="number" or id%1~=0 or not G.gear[id] or not G.gear[id].coins then return end
            if raids.busy(player) or p.exchange then notify(player,"Termina el duelo o intercambio primero");return end
            local item=G.gear[id]
            if not p.gearChecked[tostring(item[2])] then
                verify(player,p,item[2],active)
                if active[player]==p then publish(player);notify(player,"Revisa tu equipo e intenta de nuevo") end
                return
            end
            if not Locker.buyGear(p,id) then notify(player,"Ya tienes esta mano o faltan Mutacoins");return end
            p.equipped=id
            notify(player,item[1].." equipada")
        elseif verb=="display" then
            if type(part)~="number" or part%1~=0 or part<1 or part>5 or p.exchange then return end
            for _,u in p.units do
                if u.id==id and u.status=="stored" then u.caseType=part;publish(player);return end
            end
            return
        elseif verb=="pin" then
            if not Locker.pin(p,id) then notify(player,"Quita una pieza de la vitrina para exhibir otra");return end
        elseif verb=="delete" then
            if not Locker.delete(p,id,part) then notify(player,"Pieza protegida o en uso");return end
            notify(player,"Pieza eliminada")
        elseif type(id)~="number" or id%1~=0 then return
        elseif verb=="equip" and Locker.owns(p,G.gear[id]) then
            if id~=1 and player:GetAttribute("RaidTarget") then notify(player,"Cambia tu equipo al terminar el duelo");return end
            p.equipped=id
        elseif verb=="title" and (id==0 or Locker.title(p,id,os.time())) then p.titleIndex=id
        elseif verb=="rent" and Locker.rent(p,id,os.time()) then notify(player,"Título activo durante 24 horas")
        else return end
        show(player,p);publish(player)
    end)
    local cmd=Instance.new("TextChatCommand")
    cmd.Name="Titulo";cmd.PrimaryAlias="/titulo"
    cmd.Triggered:Connect(function(source,text)
        local player=game.Players:GetPlayerByUserId(source.UserId)
        local p=active[player]
        if not p or not allow(player,"title",.4) then return end
        local name=text:match("^%S+%s+(.+)%s*$") or ""
        local i=if name:lower()=="quitar" then 0 else G.titleIndex(name)
        if i==0 or (i and Locker.title(p,i,os.time())) then
            p.titleIndex=i;show(player,p);publish(player)
        else notify(player,"Archivo → Títulos · Rey, Leyenda, Místico o Infernal") end
    end)
    cmd.Parent=game:GetService("TextChatService")
    task.spawn(function()
        while task.wait(1) do
            for player,p in active do
                if p.rentalEnd>0 and p.rentalEnd<=os.time() then
                    p.rentalEnd=0;p.rental=0;show(player,p);publish(player)
                end
            end
        end
    end)
end
return Locker
