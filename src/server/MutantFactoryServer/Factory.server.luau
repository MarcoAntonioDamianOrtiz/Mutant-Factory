local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local CollectionService=game:GetService("CollectionService")
local Shared=ReplicatedStorage:WaitForChild("MutantFactoryShared")
local Catalog=require(Shared:WaitForChild("Catalog"))
local Progress=require(Shared:WaitForChild("Progression"))
local MarketplaceService=game:GetService("MarketplaceService")
local Visual=require(Shared:WaitForChild("CreatureVisual"))
local S=require(script.Parent:WaitForChild("GameState"))
local Market=require(script.Parent:WaitForChild("Market"))
local Plots=require(script.Parent:WaitForChild("Plots"))
local W=require(script.Parent:WaitForChild("World"))
local Reactor=require(script.Parent:WaitForChild("Reactor"))
local ProfileStore=require(script.Parent:WaitForChild("ProfileStore"))
local Gallery=require(script.Parent.Gallery)
local Floors=require(script.Parent.FloorService)
-- El objeto puede faltar al reconstruir el lugar desde el repositorio.
do
    local folder=ReplicatedStorage:FindFirstChild("Sounds") or Instance.new("Folder",ReplicatedStorage)
    folder.Name="Sounds"
    local track=folder:FindFirstChild("Floor3") or Instance.new("Sound",folder)
    track.Name="Floor3";track.Looped=true;track.Volume=.5
    if track.SoundId=="" then
        local id=tonumber(track:GetAttribute("AssetId")) or 89207215129999
        track:SetAttribute("AssetId",id)
        if tonumber(id) then track.SoundId="rbxassetid://"..id end
    end
end
local world=W.build()
local weather=require(script.Parent.Weather)(world.root)
workspace:SetAttribute("MFPrivateEnabled",require(Shared.GearCatalog).privateEnabled)
if game.PrivateServerOwnerId>0 then
    task.spawn(function()
        local ok,name=pcall(Players.GetNameFromUserIdAsync,Players,game.PrivateServerOwnerId)
        workspace:SetAttribute("MFPrivateOwner",if ok then name else tostring(game.PrivateServerOwnerId))
    end)
end
local plots=Plots.new(Catalog.config.plots)
local market=Market.new(time())
local reactor=Reactor.new()
local function eventTime()
    -- An optional Studio-only clock lets tests exercise all three windows.
    if RunService:IsStudio() then return workspace:GetAttribute("MFEventTestTime") or os.time() end
    return os.time()
end
local function eventMessage(p,kind,msg)
    local wall=eventTime()
    local prize,pet=S.eventAction(p,kind,wall)
    if pet then return msg.."  ·  ¡"..pet.." desbloqueado! Abre Eventos." end
    if prize==0 then return msg end
    local skin=Progress.events[Progress.eventAt(wall).id].skin
    return msg.."  •  +"..prize.." M"..(if prize>=400 then " + "..skin else "")
end
-- Studio and unpublished places never access the cloud, even if API access is enabled.
local backend=if RunService:IsStudio() or game.GameId==0 then ProfileStore.memory() else game:GetService("DataStoreService"):GetDataStore("MutantFactoryProfiles_v1")
local ordered=if RunService:IsStudio() or game.GameId==0 then nil else game:GetService("DataStoreService"):GetOrderedDataStore("MFContracts_v1")
local board=require(script.Parent.ContractBoard).new(ordered,function(uid) return Players:GetNameFromUserIdAsync(uid) end,time)
local medalBoard=require(script.Parent.ContractBoard).new(
    ordered and game:GetService("DataStoreService"):GetOrderedDataStore("MFMedals_v1"),
    function(uid) return Players:GetNameFromUserIdAsync(uid) end,time)
local store=ProfileStore.new(backend,if game.JobId~="" then game.JobId else "local",os.time)
local active,cooldowns,creatures,offerParts={},{},{},{}
local park=require(script.Parent.ContractBoard).park(world.boards,ordered~=nil,active)
local Locker=require(script.Parent.Locker)
local Wheel=require(script.Parent.WheelService)
local loading,saving,leaving={},{},{};local closing=false
local remotes=Instance.new("Folder");remotes.Name="MutantFactoryRemotes";remotes.Parent=ReplicatedStorage
local action=Instance.new("RemoteEvent");action.Name="Action";action.Parent=remotes
local update=Instance.new("RemoteEvent");update.Name="Update";update.Parent=remotes
require(script.Parent.Bounds).watch(world,update)
local function notify(player,message) update:FireClient(player,"message",message) end
local function rootOf(player)
    local char=player.Character;local human=char and char:FindFirstChildOfClass("Humanoid")
    if human and human.Health>0 then return char:FindFirstChild("HumanoidRootPart") end
end
local function near(player,part,distance)
    local root=rootOf(player);return root and part and part:IsDescendantOf(workspace) and (root.Position-part.Position).Magnitude<=distance
end
local function allow(player,key,interval)
    local uid=player.UserId; local limits=cooldowns[uid]; if not limits then return false end
    local profile=active[player]
    if (player:GetAttribute("MFStunned") or 0)>workspace:GetServerTimeNow() or closing or not profile or profile.exchange or not store:valid(uid) then return false end
    local now=time(); if limits[key] and now-limits[key]<interval then return false end;limits[key]=now;return true
end
local function eligible()
    local set={};for player in active do if store:valid(player.UserId) then set[player.UserId]=true end end;return set
end
local function goldOwned(player)
    if Progress.goldPassId<=0 then return false end
    local ok,value=pcall(function() return MarketplaceService:UserOwnsGamePassAsync(player.UserId,Progress.goldPassId) end)
    return ok and value==true
end
local function displayTitle(player,index)
    local head=player.Character and player.Character:FindFirstChild("Head")
    if not head then return end
    local tag=head:FindFirstChild("MFTitle")
    if tag and tag:GetAttribute("Index")==index then return end
    if tag then tag:Destroy() end
    local spec=Progress.medals[index]
    if not spec then return end
    tag=Instance.new("BillboardGui");tag.Name="MFTitle";tag:SetAttribute("Index",index)
    tag.Size=UDim2.fromOffset(136,24);tag.StudsOffsetWorldSpace=Vector3.new(0,3,0);tag.MaxDistance=48
    tag.LightInfluence=0
    local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1)
    text.Text="★  "..spec.title;text.TextColor3=spec.color;text.Font=Enum.Font.GothamBlack;text.TextSize=14
    text.BackgroundColor3=Color3.fromRGB(12,21,44);text.BackgroundTransparency=.15
    text.Parent=tag;Instance.new("UICorner",text)
    local border=Instance.new("UIStroke");border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;border.Color=spec.color;border.Parent=text
    tag.Parent=head
end
local function syncStats(player,p)
    displayTitle(player,p.badge)
    local folder=player:FindFirstChild("leaderstats")
    if not folder then
        folder=Instance.new("Folder");folder.Name="leaderstats"
        for _,name in {"Produccion","Mutacoins","Hallazgos","Rareza"} do local v=Instance.new(if name=="Produccion" then "NumberValue" else "IntValue");v.Name=name;v.Parent=folder end
        folder.Parent=player
    end
    local count,rarity=0,0
    for i,yes in p.foundParts do if yes then count+=1;rarity=math.max(rarity,Catalog.parts[i].tier) end end
    folder.Produccion.Value=S.rate(p);folder.Mutacoins.Value=p.coins;folder.Hallazgos.Value=count;folder.Rareza.Value=rarity
end
local function state(player)
    local p=active[player]; local idx=plots:get(player.UserId); if not p or not idx then return end
    S.settle(p,time());syncStats(player,p);local units={};local pending=0
    for _,u in p.units do if u.status~="stored" then u.pinned=nil end
        units[#units+1]={id=u.id,part=u.part,status=u.status,caseType=u.caseType,pinned=u.pinned==true}; if u.status=="pending" then pending+=1 end end
    local installed=if p.creature then table.clone(p.creature.units) else {}
    for id in Progress.missions do S.mission(p,id,os.time(),false) end
    return {wheelLog=p.wheelLog or {},customRack=p.customRack==true,licenses=p.verified or {},coinGear=p.coinGear or {},equipped=player:GetAttribute("MFGear") or 1,titleIndex=player:GetAttribute("MFTitle") or 0,rental=p.rental,rentalEnd=p.rentalEnd,titleTickets=p.titleTickets,speedTickets=p.speedTickets,speedEnd=p.speedEnd,premium=p.premium or 0,deck=p.deck,nextSpin=p.nextSpin,paidSpins=p.paidSpins,bonusSpins=p.bonusSpins,doses=p.doses,luckUntil=p.luckUntil,medals=p.medals,badge=p.badge,fertilizer=math.max(0,math.ceil((p.fertilized or 0)-time())),music=p.music,effects=p.effects,volcano=p.volcano,kits=p.kits,companion=p.companion,moving=p.moving,job=p.job,refreshAt=p.refreshAt,loft=p.loft,quality=p.quality,particles=p.particles,taught=p.taught,collected=p.collected,finishes=p.finishes,skins=p.skins,skin=p.skin,exclusives=p.exclusives,seeds=p.seeds,gardenColor=p.gardenColor,missions=p.missions,solVariant=p.flavors.sol[1],lunaVariant=p.flavors.luna[1],album=p.album,genes=p.genes,targetForm=p.targetForm,aura=p.aura,seedUses=p.seedUses,rain=Progress.rain(os.time()),chileVariant=p.flavors.chile[1],bayaVariant=p.flavors.baya[1],gardenTool=p.gardenTool,prestige=p.prestige,cycleStart=p.cycleStart,surveys=p.surveys,trail=p.trail,coins=p.coins,bank=p.bank,rate=S.rate(p),plot=idx,units=units,foundParts=table.clone(p.foundParts),theme=p.theme,pending=pending,installed=installed,assemblyCost=S.assemblyCost(p),foods=table.clone(p.foods),recipe=p.recipe,mutation=p.creature and p.creature.mutation,hasCreature=p.creature~=nil,contract=p.contract,contractsDone=p.contractsDone,discovered=p.discovered,capacity=Progress.capacity(p),upgrades=table.clone(p.upgrades),dailyCount=p.dailyCount,dailyReady=Progress.dailyReady(p,os.time()),dailyNext=Progress.dailyNext(p),communityClaimed=p.communityClaimed,goldOwned=p.goldOwned==true}
end
local function stockRack(lab,units,manual)
    local bins,kinds={},{}
    for i=#units,1,-1 do
        if units[i].status=="stored" and (not manual or units[i].pinned) then
            local u=units[i]
            table.insert(bins,u.part)
            table.insert(kinds,u.caseType or math.clamp(Catalog.parts[u.part].tier-1,1,4))
        end
        if #bins==3 then break end
    end
    local sig=table.concat(bins,",").."|"..table.concat(kinds,",")
    if lab.stock==sig then return end
    lab.stock=sig
    local shell=lab.model
    local rack=shell:FindFirstChild("Stock")
    if rack then rack:Destroy() end
    rack=Instance.new("Folder");rack.Name="Stock";rack.Parent=shell
    for i,index in bins do
        local info=Catalog.parts[index]
        local kind=kinds[i]
        local m=Visual.buildPart(index,Vector3.zero)
        local _,size=m:GetBoundingBox()
        m:ScaleTo(m:GetScale()*2/math.max(size.X,size.Y,size.Z))
        local cf,ext=m:GetBoundingBox()
        local base=CFrame.new(lab.floor.Position.X+lab.side*(i-2)*6.25,lab.floor.Position.Y+lab.floor.Size.Y/2+.08,lab.floor.Position.Z-20)
        local h=require(script.Parent.Scene39).display(rack,base,kind,info,Catalog.tiers[info.tier])
        m:PivotTo(base*CFrame.new(0,h+ext.Y/2,0)*cf:ToObjectSpace(m:GetPivot()))
        m:SetAttribute("Floating",kind==4)
        m.Parent=rack;CollectionService:AddTag(m,"MFDisplay")
    end
end
local function publish(player)
    local data=state(player);if data then
        local lab=world.labs[data.plot]
        player:SetAttribute("MFEstela",data.trail)
        stockRack(lab,data.units,data.customRack)
        if lab.progress~=data.deck or lab.owned~=data.loft then
            Gallery.progress(lab,data.deck,data.loft);lab.owned=data.loft;lab.progress=data.deck
        end
        local char=player.Character;local r=rootOf(player);local carry=char and char:FindFirstChild("MFCarry")
        if data.pending==0 then if carry then carry:Destroy() end
        elseif r and not carry then
            for _,unit in data.units do
                if unit.status~="pending" then continue end
                local bag=Visual.buildPart(unit.part,Vector3.zero)
                local _,size=bag:GetBoundingBox()
                bag:ScaleTo(bag:GetScale()*2.35/math.max(size.X,size.Y,size.Z))
                local bounds=bag:GetBoundingBox()
                bag:PivotTo(r.CFrame*CFrame.new(0,.32,1.25)*bounds:ToObjectSpace(bag:GetPivot()))
                for _,piece in bag:GetDescendants() do
                    if piece:IsA("BasePart") then
                        piece.CanTouch=false;piece.CanCollide=false;piece.CanQuery=false
                        piece.Massless=true;piece.Anchored=false
                        local weld=Instance.new("WeldConstraint")
                        weld.Part0=r;weld.Part1=piece;weld.Parent=piece
                    end
                end
                bag.Name="MFCarry";bag.Parent=char
                break
            end
        end
        update:FireClient(player,"state",data)
    end
end
local function exhibit(lab,p)
    for i=1,13 do
        local upper=i>5
        local capsule=if upper then lab.pods[i-5] else lab.capsules[i]
        local entry,id
        if p then entry,id=S.specimen(p,i) end
        local prompt=lab["tank"..i].Interact
        local moving=p and p.moving
        prompt.ObjectText="Tanque "..i.." · "..(if entry then id else "Vacío")
        prompt.ActionText=if moving==i then "Cancelar" elseif moving then (if entry then "Intercambiar" else "Colocar") elseif entry then "Recoger" elseif p and p.tankOrder[i]>5 then "Guardar diseño" else "Ver reserva"
        if moving==i then entry=nil end
        if capsule.entry==entry then continue end
        capsule.entry=entry
        if capsule.model then capsule.model:Destroy();capsule.model=nil end
        capsule.rim.Material=if entry then Enum.Material.Neon else Enum.Material.Metal
        capsule.rim.Color=if entry then Progress.forms[id].color else Color3.fromRGB(84,112,132)
        if not entry then continue end
        local mini=Visual.build(entry.parts,id,Vector3.zero,entry.level)
        mini.Name="Exhibit_"..id
        for _,obj in mini:GetDescendants() do
            if obj:IsA("BasePart") then obj.CanQuery=false;obj.CastShadow=false end
            if obj:IsA("PointLight") then obj.Enabled=false end
        end
        local _,bounds=mini:GetBoundingBox()
        mini:ScaleTo(3.65/math.max(bounds.X,bounds.Y,bounds.Z))
        local center=mini:GetBoundingBox()
        mini:PivotTo(CFrame.new(capsule.center)*CFrame.Angles(0,capsule.side*math.pi/2,0)*center:ToObjectSpace(mini:GetPivot()))
        mini:SetAttribute("TankCenter",capsule.center)
        mini:SetAttribute("SerumColor",Progress.forms[id].color)
        mini.Parent=if upper then lab.loft else lab.deck;capsule.model=mini
        CollectionService:AddTag(mini,"MFSpecimen")
    end
end
local function updateCreature(player,reveal,assembly)
    local p=active[player];local plot=plots:get(player.UserId);if not p or not plot then return end
    if creatures[player] then creatures[player]:Destroy();creatures[player]=nil end
    exhibit(world.labs[plot],p)
    if not p.creature then return end
    local parts={};for i,id in p.creature.units do parts[i]=S.unit(p,id).part end
    local entry=p.album[p.creature.mutation]
    local model=Visual.build(parts,p.creature.mutation,world.labs[plot].creaturePosition,entry and entry.level)
    local tier=1
    for _,index in parts do tier=math.max(tier,Catalog.parts[index].tier) end
    if assembly then
        model:SetAttribute("BuildStart",workspace:GetServerTimeNow())
        model:SetAttribute("BuildTier",tier)
        model:SetAttribute("BuildOrigin",world.labs[plot].creaturePosition)
    end
    if tier>1 then
        local sparks=Instance.new("ParticleEmitter")
        sparks.Name="Rarity";sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"
        sparks.Color=ColorSequence.new(Catalog.tiers[tier].color)
        sparks.LightEmission=.8;sparks.Rate=tier*2;sparks.Speed=NumberRange.new(2,4)
        sparks.SpreadAngle=Vector2.new(60,60);sparks.Lifetime=NumberRange.new(.65,1.25)
        sparks.Size=NumberSequence.new(.12+tier*.046);sparks.Parent=model.PrimaryPart
    end
    if reveal then
        model:SetAttribute("RevealAt",workspace:GetServerTimeNow())
        local light=Instance.new("PointLight");light.Range=14;light.Brightness=3
        light.Color=if entry then Progress.forms[p.creature.mutation].color else Color3.fromRGB(93,240,233)
        light.Parent=model.PrimaryPart
        TweenService:Create(light,TweenInfo.new(1.1),{Brightness=0}):Play()
        game:GetService("Debris"):AddItem(light,1.2)
    end
    local strain=Progress.strains[p.aura]
    if strain then
        local glow=Instance.new("Highlight")
        glow.FillColor=strain.color;glow.OutlineColor=strain.color;glow.FillTransparency=.55
        glow.DepthMode=Enum.HighlightDepthMode.Occluded;glow.Adornee=model;glow.Parent=model
        model:SetAttribute("Variant",strain.name)
        Visual.orbit(model,world.labs[plot].creaturePosition+Vector3.new(0,2,0),p.aura,strain.color)
    end
    if p.skin>0 then Visual.eventSkin(model,world.labs[plot].creaturePosition,p.skin) end
    model.Name="Creature";model:SetAttribute("OwnerUserId",player.UserId);model.Parent=world.labs[plot].model;CollectionService:AddTag(model,"MFAnimatedCreature");creatures[player]=model
end
local function progressJob(p,slot,msg)
    local before=p.contractsDone
    local result=S.advance(p,slot)
    if p.contractsDone>before then reactor:award("contract") end
    return if result then msg.." · "..result else msg
end
local function station(index,key,verb,title,callback)
    local part=world.labs[index][key];local prompt=W.prompt(part,verb,title)
    prompt.Triggered:Connect(function(player)
        if not active[player] or not part:IsDescendantOf(workspace) or not store:valid(player.UserId) or plots:get(player.UserId)~=index or not near(player,part,12) or not allow(player,key,.45) then return end
        if player:GetAttribute("MFHauling") then return end
        callback(player,active[player]);publish(player)
    end)
end
for i=1,#world.labs do
    local lab=world.labs[i]
    station(i,"key2","🔑 Desbloquear Piso 2 — "..Progress.deckPrice.." M","Galería",function(player,p)
        if not p.deck and near(player,lab.key2,6) then
            local _,message=Floors.buy(p,2)
            notify(player,message)
        end
    end)
    station(i,"key3","🔑 Desbloquear Piso 3 — "..Progress.loftPrice.." M","Invernadero",function(player,p)
        if p.deck and not p.loft and near(player,lab.key3,6) then
            local _,message=Floors.buy(p,3)
            notify(player,message)
        end
    end)
    for _,key in {lab.key2,lab.key3} do key.Interact.MaxActivationDistance=5.5;key.Interact.HoldDuration=.65 end
    station(i,"lift","Subir","Galería de incubación",function(player,p)
        if not p.deck then notify(player,"Busca la puerta morada.");return end
        if not store:valid(player.UserId) or not lab.deck.Parent then return end
        local target=lab.down.Position+Vector3.new(0,3.5,0)
        player.Character:PivotTo(CFrame.lookAt(target,target+Vector3.new(math.sign(lab.floor.Position.X),0,0)))
    end)
    station(i,"down","Bajar","Planta baja",function(player,p)
        if p.deck then player.Character:PivotTo(CFrame.new(lab.lift.Position+Vector3.new(0,3.5,0))) end
    end)
    lab.lift.Interact.MaxActivationDistance=5.5
    lab.down.Interact.MaxActivationDistance=5.5
    Gallery.progress(lab,0)
    station(i,"assembly","Abrir","Ensamblaje",function(player) publish(player);update:FireClient(player,"openAssembly") end)
    station(i,"deposit","Depositar / Ver","Almacén",function(player,p)
        local n=S.deposit(p)
        if n>0 then notify(player,progressJob(p,3,"Pieza protegida")) else update:FireClient(player,"storage") end
    end)
    station(i,"collect","Cobrar","Mutacoins",function(player,p)
        local n=S.collect(p,time())
        if n>0 then update:FireClient(player,"coins",n) end
        notify(player,"+"..n.." M cobrados")
    end)
    -- 5. Dispensador de práctica de la propia base, con la validación de station.
    local ball=Instance.new("Part")
    ball.Name="Balon";ball.Shape=Enum.PartType.Ball;ball.Size=Vector3.one*1.7
    ball.Position=lab.floor.Position+Vector3.new(0,1.38,3)
    ball.Color=Color3.fromRGB(237,248,255);ball.Anchored=true;ball.CanCollide=false
    ball.Parent=lab.model;lab.ball=ball
    for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis} do
        for _,k in {-1,1} do
            local patch=Instance.new("Part")
            patch.Name="Panel";patch.Anchored=true;patch.CanCollide=false;patch.CanQuery=false;patch.CanTouch=false
            patch.Shape=Enum.PartType.Ball;patch.Size=Vector3.one*.59
            patch.Position=ball.Position+axis*k*.66;patch.Color=Color3.fromRGB(24,34,58);patch.Parent=ball
        end
    end
    station(i,"ball","Recoger balón","Práctica",function(player,p)
        if p.foods.balla>=Catalog.config.foodLimit then notify(player,"Inventario lleno");return end
        p.foods.balla+=1
        notify(player,"Balón +1")
    end)
    station(i,"contract","Ver tablero","Contratos",function(player) update:FireClient(player,"contracts") end)
    W.label(lab.up,"PISO 3","Comprar · "..Progress.loftPrice.." M")
    station(i,"up","Ampliar","Piso 3",function(player,p)
        if not p.loft then notify(player,"Busca la puerta dorada.");return end
        player.Character:PivotTo(CFrame.new(lab.return2.Position+Vector3.new(0,3,0)))
    end)
    station(i,"return2","Bajar","Piso 2",function(player)
        player.Character:PivotTo(CFrame.new(lab.up.Position+Vector3.new(0,3,0)))
    end)
    for j,spec in Progress.berries do
        local key="berry"..j
        local bed=lab[key]
        station(i,key,"Cosechar +"..spec.value.." M",spec.name,function(player,p)
            local now=workspace:GetServerTimeNow()
            local left=(bed:GetAttribute("ReadyAt") or 0)-now
            if left>0 then notify(player,"Vuelve en "..math.ceil(left).." s");return end
            bed:SetAttribute("ReadyAt",now+(if (p.fertilized or 0)>time() then 15 else 30))
            S.credit(p,spec.value)
            notify(player,progressJob(p,2,spec.name.." +"..spec.value.." M"))
        end)
        bed.Interact.MaxActivationDistance=6
    end
    for j=1,13 do
        local key="tank"..j
        station(i,key,"Recoger","Tanque "..j,function(player,p)
            if not p.deck or (j>5 and not p.loft) then return end
            local entry=S.specimen(p,j)
            if p.moving then
                local from=p.moving
                if not S.moveSpecimen(p,from,j) then return end
                p.moving=nil
                local held=player.Character:FindFirstChild("HeldSpecimen")
                if held then held:Destroy() end
                notify(player,if from==j then "Traslado cancelado" elseif entry then "Creaciones intercambiadas" else "Creación colocada")
                if from==j and p.tankOrder[j]>5 and p.creature and p.album[p.creature.mutation] then
                    update:FireClient(player,"preserve",{slot=j,old=entry.form})
                end
            elseif entry then
                local root=rootOf(player)
                local source=if j<=5 then lab.capsules[j] else lab.pods[j-5]
                if not root or not source.model then return end
                local held=source.model:Clone()
                held.Name="HeldSpecimen"
                held:ScaleTo(held:GetScale()*.62)
                local cf=held:GetBoundingBox()
                held:PivotTo(root.CFrame*CFrame.new(0,.38,-2.1)*cf:ToObjectSpace(held:GetPivot()))
                for _,obj in held:GetDescendants() do
                    if obj:IsA("BasePart") then
                        obj.CanCollide=false;obj.CanTouch=false;obj.Massless=true;obj.Anchored=false
                        local joint=Instance.new("WeldConstraint")
                        joint.Part0=root;joint.Part1=obj;joint.Parent=obj
                    end
                end
                held.Parent=player.Character
                p.moving=j
                held.Destroying:Once(function()
                    if active[player]==p and p.moving==j then
                        p.moving=nil;exhibit(lab,p);publish(player)
                    end
                end)
                notify(player,"Elige otro tanque o vuelve al original para cancelar")
            elseif p.tankOrder[j]>5 then
                if not p.creature or not p.album[p.creature.mutation] then notify(player,"Activa una mutación primero");return end
                update:FireClient(player,"preserve",{slot=j});return
            else
                notify(player,"Reserva para "..Progress.formOrder[p.tankOrder[j]].." · Puedes traer otra creación");return
            end
            exhibit(lab,p)
        end)
        lab[key].Interact.MaxActivationDistance=6.5
    end
end
local function plantGarden(lab,p)
    for key,plants in lab.extensions do
        local owned=p and p.seeds[key]
        local bed=lab.crops[key]
        bed.Transparency=if owned then 0 else 1
        bed.Interact.Enabled=owned==true
        for _,plant in plants do plant.Parent=if owned then lab.model else nil end
    end
    for _,item in lab.model:GetChildren() do
        if item.Name=="BedRim" or item.Name=="GrowLamp" then
            item.Color=Progress.gardenColors[if p then p.gardenColor else 1]
        end
    end
end
local harvestRng=Random.new()
for i,lab in world.labs do
    for food,bed in lab.crops do
        local prompt=W.prompt(bed,"Cosechar",if food=="chile" then "Chile Boom" else "Baya Chispa")
        local crop=Progress.crops[food]
        if crop.price then prompt.Enabled=false;prompt.ObjectText=crop.name.." / "..crop.tier end
        prompt.MaxActivationDistance=7
        prompt.Triggered:Connect(function(player)
            local p=active[player]
            if not p or not store:valid(player.UserId) or not near(player,bed,9) or not allow(player,"pick-"..food,.25) then return end
            if plots:get(player.UserId)~=i then notify(player,"Usa el huerto de tu parcela");return end
            local now=workspace:GetServerTimeNow()
            if (bed:GetAttribute("ReadyAt") or 0)>now then return end
            local ok,msg,strain,amount=S.pick(p,food,lab.model:GetAttribute("OwnerUserId"),harvestRng:NextInteger(1,100),harvestRng:NextInteger(1,1000),Progress.rain(os.time()))
            if ok then
                bed:SetAttribute("ReadyAt",now+(crop.seconds or Progress.growTime)*(if (p.fertilized or 0)>time() then .5 else 1))
                update:FireClient(player,"harvestFX",{origin=bed.Position,color=if strain>0 then Progress.strains[strain].color else crop.color,amount=amount})
                local prize=S.mission(p,"daily",os.time(),true)
                if prize>0 then msg="Misión diaria +"..prize.." M" end
                msg=progressJob(p,2,eventMessage(p,"harvest",msg))
            end
            notify(player,msg);publish(player)
        end)
    end
end
W.prompt(world.counter,"Ver herramientas","Brote").Triggered:Connect(function(player)
    if active[player] and near(player,world.counter,12) and allow(player,"stand",.4) then
        update:FireClient(player,"shopGarden")
    end
end)
W.prompt(world.reactor,"Abrir","Reactor comunitario").Triggered:Connect(function(player)
    if active[player] and near(player,world.reactor,12) and allow(player,"reactorStation",.45) then update:FireClient(player,"openReactor") end
end)
local function join(player)
    local uid=player.UserId
    if closing or player.Parent~=Players or active[player] then return end
    if loading[uid] or leaving[uid] then player:Kick("Tu sesion anterior se esta guardando. Intenta de nuevo.");return end
    loading[uid]=true
    local owned=goldOwned(player)
    local p,reason=store:load(uid,time())
    loading[uid]=nil
    if not p then plots:release(uid);warn("MF profile load refused: "..tostring(reason));if player.Parent==Players then player:Kick("No pudimos recuperar tu progreso. Intenta mas tarde.") end;return end
    if closing or player.Parent~=Players or player.Presence~=Enum.PlayerPresence.Connected then S.disconnect(p,time());store:save(p,true);store:forget(p);plots:release(uid);return end
    S.reconnect(p,time());p.goldOwned=owned
    if p.theme=="dorada" and not p.goldOwned then p.theme="industrial" end
    active[player]=p;cooldowns[player.UserId]={}
    if game.PrivateServerOwnerId==player.UserId then p.vipSeen=true end
    player:SetAttribute("MFVIPSeen",p.vipSeen==true)
    require(script.Parent.Diagnostics).onJoin(player,p)
    Locker.load(player,p,active,publish)
    task.spawn(Wheel.policy,player)
    local function spawnCharacter(char)
        player:SetAttribute("CarryingBay",nil)
        local r=char:WaitForChild("HumanoidRootPart",10)
        if not r or not active[player] then return end
        char:PivotTo(CFrame.lookAt(world.arrival,world.arrival+Vector3.new(1,0,1)))
    end
    player.CharacterAdded:Connect(spawnCharacter);if player.Character then task.spawn(spawnCharacter,player.Character) end
    player:SetAttribute("MFReady",true)
end
local raids=require(script.Parent.RaidService).bind(world,active,plots,store,action,update,notify,rootOf,allow,publish)
Locker.bind(active,action,allow,notify,publish,raids)
require(script.Parent.Combat).bind(active,raids,update,allow,store)
Wheel.bind(world,active,store,saving,park,action,update,allow,publish,notify)
require(script.Parent.Diagnostics).bind(active,store,saving,backend,update,notify)
local leaveTrade=require(script.Parent.TradeService).bind(active,plots,store,saving,action,update,notify,publish,allow,raids)
for i,island in world.islands do
    for j,gem in island.samples do
        gem.Interact.Triggered:Connect(function(player)
            local p=active[player]
            if not p or not plots:get(player.UserId) or raids.busy(player) or not near(player,gem,10) or not allow(player,"survey",.4) then return end
            local ok,msg=S.survey(p,i,j)
            notify(player,msg)
            if ok then publish(player) end
        end)
    end
    island.exit.Interact.Triggered:Connect(function(player)
        local home=plots:get(player.UserId)
        if home and active[player] and not player:GetAttribute("MFHauling") and near(player,island.exit,8) and allow(player,"returnHome",1) then
            player.Character:PivotTo(CFrame.new(world.labs[home].spawn))
        end
    end)
end
local function vacancy(lab,free)
    lab.raid.Interact.Enabled=not free
    if free then
        local old=lab.raid:FindFirstChild("RaidSpecimen")
        if old then old:Destroy() end
        lab.raid.Sign.Frame.Detail.Text="Desafío voluntario"
    end
    Gallery.access(lab,false)
    lab.console.Interact.Enabled=not free
    if free then stockRack(lab,{}) end
    lab.claim.Interact.Enabled=free;lab.claim.Sign.Enabled=free
    lab.claim.Transparency=if free then 0 else 1;lab.claim.CanCollide=free
    lab.claim:SetAttribute("Vacant",free)
end
for index,lab in world.labs do
    vacancy(lab,true)
    local function claim(player)
        local p=active[player]
        if not p or not near(player,lab.claim,8) or not allow(player,"claimLab",.5) then return end
        if not plots:claim(player.UserId,index) then notify(player,"Esta base ya tiene dueño o ya tienes una base.");return end
        vacancy(lab,false);raids.render(player)
        player:SetAttribute("MFPlot",index)
        lab.sign.Text="LAB "..index;lab.signDetail.Text=player.DisplayName
        lab.model:SetAttribute("OwnerUserId",player.UserId)
        W.applyTheme(lab,p.theme);W.layout(lab,p.bays);W.customize(lab,p.finishes)
        lab.avatar.Image="rbxthumb://type=AvatarHeadShot&id="..player.UserId.."&w=150&h=150"
        plantGarden(lab,p);updateCreature(player);publish(player)
        player.Character:PivotTo(CFrame.lookAt(lab.spawn,Vector3.new(lab.machine.Position.X,lab.spawn.Y,lab.spawn.Z)))
    end
    lab.claim.Interact.Triggered:Connect(claim)
    lab.fusion.Interact.Triggered:Connect(function(player)
        if plots:get(player.UserId)~=index or not near(player,lab.fusion,12) or not allow(player,"genetics",.4) then return end
        publish(player);update:FireClient(player,"genetics")
    end)
    lab.console.Interact.Triggered:Connect(function(player)
        if plots:get(player.UserId)~=index or not near(player,lab.console,7) or not allow(player,"privacy",.6) then return end
        if raids.busy(player) then notify(player,"Termina la incursión antes de cerrar.");return end
        Gallery.access(lab,not lab.private)
        notify(player,if lab.private then "Acceso privado. Solo tú puedes entrar." else "Acceso abierto a visitas.")
    end)
    lab.claim.Touched:Connect(function(hit)
        local player=Players:GetPlayerFromCharacter(hit.Parent)
        if player and not plots:get(player.UserId) and not plots.owners[index] then claim(player) end
    end)
end
local function added(player)
    if player.Presence==Enum.PlayerPresence.Connected then join(player) else
        local connection;connection=player:GetPropertyChangedSignal("Presence"):Connect(function()
            if player.Presence==Enum.PlayerPresence.Connected then connection:Disconnect();join(player) end
        end)
    end
end
Players.PlayerAdded:Connect(added);for _,player in Players:GetPlayers() do task.spawn(added,player) end
local function leave(player)
    local uid=player.UserId;if leaving[uid] then return end
    local p=active[player]; local index=plots:get(player.UserId)
    if p then leaving[uid]=true;leaveTrade(player);raids.leave(player);S.disconnect(p,time());active[player]=nil end
    if creatures[player] then creatures[player]:Destroy();creatures[player]=nil end
    if index then local lab=world.labs[index];vacancy(lab,true);W.layout(lab,{1,4,3,6});lab.avatar.Image="";plantGarden(lab,nil);exhibit(lab,nil);lab.sign.Text="LAB "..index;lab.signDetail.Text="Disponible";lab.balance.Text="0 M acumulados";lab.model:SetAttribute("OwnerUserId",nil);W.applyTheme(lab,"industrial");Gallery.progress(lab,0);lab.progress=nil;for j=1,4 do lab["berry"..j]:SetAttribute("ReadyAt",nil) end;for _,bed in lab.crops do bed:SetAttribute("ReadyAt",nil) end end
    plots:release(player.UserId);cooldowns[player.UserId]=nil
    if p then
        local limit=time()+20;while saving[uid] and time()<limit do task.wait(.1) end
        if not saving[uid] then
            for attempt=1,3 do local ok,reason=store:save(p,true);if ok then park.wallet(uid,p.coins);board.record(uid,p.contractsDone);medalBoard.record(uid,Progress.milestones(p).claimed);break end;warn("MF final save: "..tostring(reason));if reason~="backend" then break end;if attempt<3 then task.wait(1) end end
        else
            warn("MF final save skipped: autosave still in progress")
        end
        store:forget(p)
        leaving[uid]=nil
    end
end
Players.PlayerRemoving:Connect(leave)
task.spawn(function()
    while not closing do
        task.wait(30)
        if closing then break end
        for player,p in active do
            local uid=player.UserId
            if not saving[uid] then
                saving[uid]=true;S.settle(p,time())
                task.spawn(function()
                    local score,balance,claimed=p.contractsDone,p.coins,Progress.milestones(p).claimed
                    local ok,reason=store:save(p,false);saving[uid]=nil
                    if ok then park.wallet(uid,balance);board.record(uid,score);medalBoard.record(uid,claimed) end
                    if not ok then warn("MF autosave: "..tostring(reason)) end
                    if active[player] and not store:valid(uid) then player:Kick("Conexion de guardado perdida. Intenta mas tarde.") end
                end)
            end
        end
    end
end)
game:BindToClose(function()
    closing=true;for player in active do task.spawn(leave,player) end
    local deadline=time()+25
    while (next(leaving) or next(loading) or next(saving)) and time()<deadline do task.wait(.1) end
end)
local lastLane={};for i=1,7 do lastLane[i]=-math.huge end
local function spawnOffer(offer)
    local lane=1;for i=2,7 do if lastLane[i]<lastLane[lane] then lane=i end end;lastLane[lane]=time()
    local d=offer.part;local tint=Catalog.tiers[d.tier].color;local pos=Vector3.new((lane-4)*4.7,3.65,-Catalog.config.beltEnd)
    local part=W.part(world.offers,"Offer"..offer.id,pos,Vector3.new(2.6,2.6,2.6),tint);part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Transparency=1;part.CastShadow=false
    part:SetAttribute("OfferId",offer.id);part:SetAttribute("PartIndex",d.index)
    part:SetAttribute("Departure",workspace:GetServerTimeNow())
    CollectionService:AddTag(part,"MFMovingOffer")
    local title,detail=W.label(part,"#"..d.rank.." "..d.name,Catalog.tiers[d.tier].name.." | "..d.price.." M | +"..d.rate.."/s",tint)
    title.Parent.Parent.StudsOffsetWorldSpace=Vector3.new(0,3.65,0)
    title.Parent.Parent.Size=UDim2.fromOffset(180,62);title.Parent.Parent.MaxDistance=26
    local prompt=W.prompt(part,"Comprar "..d.price.." M",d.name);prompt.MaxActivationDistance=9
    offerParts[offer.id]=part
    local tween=TweenService:Create(part,TweenInfo.new(Catalog.config.exposure,Enum.EasingStyle.Linear),{Position=Vector3.new(pos.X,pos.Y,Catalog.config.beltEnd)});tween:Play()
    local function remove() if offerParts[offer.id] then offerParts[offer.id]=nil;tween:Cancel();part:Destroy() end end
    prompt.Triggered:Connect(function(player)
        local p=active[player];if not p or not plots:get(player.UserId) or not offerParts[offer.id] or not near(player,part,11) or not allow(player,"buy",.35) then return end
        if player:GetAttribute("MFHauling") then return end
        local ok,message=S.buy(p,offer,time());if ok then remove();update:FireClient(player,"purchase") end;notify(player,message);publish(player)
    end)
    task.delay(Catalog.config.exposure,remove)
end
action.OnServerEvent:Connect(function(player,kind,a,b)
    if kind=="mix" then
        local profile=active[player]
        if profile and allow(player,"mix",.15) and store:valid(player.UserId) then
            S.setMix(profile,a,b)
        end
        return
    end
    if kind=="trade" or kind=="raid" or player:GetAttribute("MFHauling") then return end
    local p=active[player];if not p or type(kind)~="string" or #kind>24 or not allow(player,"remote",.15) then return end
    local index=plots:get(player.UserId)
    if not index and kind=="findLab" and allow(player,"findLab",.8) and rootOf(player) then
        local start=player:GetAttribute("LastPad") or 0
        for offset=1,#world.labs do
            local n=(start+offset-1)%#world.labs+1
            if not plots.owners[n] then
                local lab=world.labs[n];player:SetAttribute("LastPad",n)
                local point=lab.claim.Position+Vector3.new(-lab.side*5,3.5,0)
                player.Character:PivotTo(CFrame.lookAt(point,lab.claim.Position));return
            end
        end
        notify(player,"No quedan bases libres en este servidor");return
    end
    local lab=index and world.labs[index];if not lab then return end
    if not store:valid(player.UserId) then return end
    if kind=="fuse" then
        if not near(player,lab.fusion,12) then notify(player,"Acércate a la cámara genética");return end
        local ok,message=S.fuse(p,a)
        if not ok then notify(player,message);return end
        publish(player);update:FireClient(player,"fused",a);return
    end
    if kind=="cancelJob" then
        if not near(player,lab.contract,12) or not S.cancelJob(p,a) then return end
        notify(player,"Contrato dejado sin recompensa. Puedes elegir otro.")
        publish(player);return
    end
    if kind=="job" then
        if type(a)~="number" or not Progress.jobs[a] or not near(player,lab.contract,12) then notify(player,"Acércate al tablero");return end
        if not S.acceptContract(p,a,os.time()) then notify(player,"Contrato no disponible");return end
        update:FireClient(player,"accepted","Inicio · "..Progress.jobs[a].task)
        publish(player);return
    elseif kind=="savePod" then
        if type(a)~="number" or a%1~=0 or a<1 or a>13 or p.moving or not lab.loft.Parent or not near(player,lab["tank"..a],7) then return end
        if p.tankOrder[a]>5 and S.preserve(p,p.tankOrder[a]-5) then
            exhibit(lab,p)
            update:FireClient(player,"accepted","Diseño guardado · Vitrina "..a)
        end
        return
    end
    if kind=="preferences" then
        if type(a)~="number" or a%1~=0 or a<0 or a>3 or type(b)~="boolean" then return end
        p.quality=a;p.particles=b;publish(player);return
    elseif kind=="tutorialDone" then
        p.taught=true;publish(player);return
    end
    if kind=="relocate" then
        if not store:valid(player.UserId) or not allow(player,"relocate",.35) then return end
        local root=rootOf(player)
        if not root then return end
        local carried=player:GetAttribute("CarryingBay")
        local function release()
            local crate=player.Character:FindFirstChild("StationCargo")
            if crate then crate:Destroy() end
            player:SetAttribute("CarryingBay",nil)
        end
        if carried and (a==0 or a==carried) then release();notify(player,"Traslado cancelado");return end
        if type(a)~="number" or a%1~=0 or a<1 or a>6 or not near(player,lab.pads[a],7) then return end
        if carried then
            if S.relocate(p,carried,a) then
                W.layout(lab,p.bays);release();publish(player);notify(player,"Máquina instalada en "..a)
            end
        else
            local name=lab.pads[a]:GetAttribute("Station")
            if not name then return end
            local crate=lab.shells[name]:Clone()
            crate.Name="StationCargo";crate:ScaleTo(crate:GetScale()*.43)
            local cf=crate:GetBoundingBox()
            crate:PivotTo(root.CFrame*CFrame.new(0,4.15,0)*cf:ToObjectSpace(crate:GetPivot()))
            for _,part in crate:GetDescendants() do
                if part:IsA("BasePart") then
                    part.Anchored=false;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true
                    local joint=Instance.new("WeldConstraint");joint.Part0=root;joint.Part1=part;joint.Parent=part
                end
            end
            crate.Parent=player.Character;player:SetAttribute("CarryingBay",a)
            notify(player,"Camina a otra plataforma para colocarla")
        end
        return
    elseif kind=="finishLab" then
        if not store:valid(player.UserId) or not allow(player,"finishLab",.25) or type(a)~="number" or a%1~=0 or a<1 or a>3 then return end
        p.finishes[a]=(p.finishes[a]+1)%4
        W.applyTheme(lab,p.theme);W.customize(lab,p.finishes);publish(player)
        return
    end
    if kind=="refresh" then publish(player);return end
    if kind=="eventSkin" then
        if allow(player,"eventSkin",.5) and p.skin~=a and S.equipSkin(p,a) then
            updateCreature(player,false);publish(player)
        end
        return
    end
    if kind=="targetForm" then
        if not allow(player,"targetForm",.3) or not S.selectForm(p,a) then return end
        publish(player);notify(player,"Receta activa: "..a);return
    end
    if kind=="buyTool" then
        if not store:valid(player.UserId) or not allow(player,"tool",.5) then return end
        if not near(player,world.counter,12) then notify(player,"Acércate al puesto de Brote");return end
        if a=="sol" or a=="luna" or b=="color" then
            local ok,msg=S.garden(p,a)
            if ok then plantGarden(lab,p) end
            notify(player,msg);publish(player);return
        end
        if a=="fertilizer" then
            if (p.fertilized or 0)>time() then notify(player,"El abono ya está activo");return end
            if not S.spend(p,120) then notify(player,"Necesitas 120 M");return end
            p.fertilized=time()+180
            notify(player,"Abono activo · Crecimiento doble durante 3 min")
            publish(player);return
        end
        local fn=if a=="seeds" then S.buySeeds else S.buyTool
        local ok,msg=fn(p,a);if ok then update:FireClient(player,"purchase") end;notify(player,msg);publish(player)
    elseif kind=="trail" then
        if S.trail(p,a) then publish(player) end
    elseif kind=="evolve" then
        if not store:valid(player.UserId) or not allow(player,"evolve",1) then return end
        local ok,msg=S.evolve(p,a,time());notify(player,msg);publish(player)
        if ok then update:FireClient(player,"evolved") end
    elseif kind=="medal" then
        if S.medal(p,a,b) then
            local spec=Progress.medals[a]
            if not b then update:FireClient(player,"purchase") end
            notify(player,if not b then spec.title.."  ·  +"..spec.reward.." M" elseif p.badge==0 then "Título oculto" else "Título equipado  ·  "..spec.title)
            publish(player)
        end
    elseif kind=="worldTop" then
        if not allow(player,"worldTop",1) then return end
        local result={}
        for i,read in {board.read,park.readWallet,medalBoard.read} do
            local rows,msg=read()
            result[i]={rows=rows,message=msg}
        end
        if active[player]==p then update:FireClient(player,"worldTop",result) end
    elseif kind=="reactorVote" then
        local _,message=reactor:vote(player.UserId,a,eligible(),time());notify(player,message);return
    elseif kind=="buyUpgrade" then
        if not allow(player,"buyUpgrade",.5) then return end
        local ok,msg=S.buyUpgrade(p,a,time());if ok then update:FireClient(player,"purchase") end;notify(player,msg);publish(player)
    elseif kind=="claimDaily" then
        if not allow(player,"daily",1) then return end
        local ok,msg=S.claimDaily(p,os.time());if ok then update:FireClient(player,"purchase") end;notify(player,msg);publish(player)
    elseif kind=="claimCommunity" then
        if not allow(player,"community",5) then return end
        if Progress.groupId<=0 then notify(player,"Comunidad aun no configurada");return end
        if p.communityClaimed then notify(player,"Recompensa ya reclamada");return end
        local ok,member=pcall(function() return player:IsInGroupAsync(Progress.groupId) end)
        if active[player]~=p or p.exchange or not store:valid(player.UserId) then return end
        if not ok then notify(player,"No pudimos verificar tu membresia");return end
        local ok,msg=S.claimCommunity(p,member);if ok then update:FireClient(player,"purchase") end;notify(player,if member then msg else "Unete y vuelve a entrar al juego para verificar tu membresia");publish(player)
    elseif kind=="portal" then
        if not allow(player,"portal",3) then return end
        if not rootOf(player) then return end
        -- Only fixed positions; no client-supplied coordinates. Keep pending load meaningful.
        for _,u in p.units do if u.status=="pending" then notify(player,"Deposita primero tu carga");return end end
        local target=if a=="lab" then lab.spawn
            elseif a=="market" then Vector3.new(math.sign(lab.floor.Position.X)*15,4,lab.floor.Position.Z)
            elseif a=="garden" then lab.garden
            elseif a=="stand" then world.counter.Position+Vector3.new(0,3,-6)
            elseif a=="reactor" then world.reactor.Position+Vector3.new(0,3,-6) else nil
        for i,z in Progress.zones do
            if a~=z.key then continue end
            if not Progress.zoneOpen(p,i) then notify(player,"Necesitas renacimiento "..z.rank);return end
            if raids.busy(player) or p.moving or player:GetAttribute("CarryingBay") then notify(player,"Termina el traslado o la incursión antes de viajar.");return end
            local at=world.islands[i].arrival
            player.Character:PivotTo(CFrame.lookAt(at,at-Vector3.zAxis))
            update:FireClient(player,"islandArrival",at)
            notify(player,z.name.." · "..Progress.samples(p.surveys[i]).."/3 muestras")
            return
        end
        if a=="visit" then
            local start=player:GetAttribute("Visiting") or index
            for offset=1,#world.labs do
                local n=(start+offset-1)%#world.labs+1
                local other=world.labs[n]
                if n~=index and other.model:GetAttribute("OwnerUserId") then
                    player:SetAttribute("Visiting",n)
                    player.Character:PivotTo(CFrame.lookAt(other.spawn,other.machine.Position))
                    notify(player,"Visita a "..other.signDetail.Text);return
                end
            end
            notify(player,"No hay otros laboratorios ocupados");return
        end
        if target then player.Character:PivotTo(if a=="stand" then CFrame.lookAt(target,target+Vector3.zAxis) else CFrame.new(target));notify(player,"Traslado completado") end
    elseif kind=="companion" then
        if type(a)~="string" or not (p.album[a] or p.genes[a] or Progress.exclusive(p.exclusives,a) or Progress.drone(p.kits,a)) then return end
        p.companion=if p.companion==a then nil else a
        notify(player,if p.companion then a.." te acompaña" else "Acompañante guardado")
        publish(player)
    elseif kind=="kit" then
        if not allow(player,"kit",.55) then return end
        local ok,msg=S.claimKit(p,a);if ok then update:FireClient(player,"purchase") end
        notify(player,msg);publish(player)
    elseif kind=="buyVolcano" then
        if not S.buyVolcano(p) then notify(player,"Ya lo tienes o faltan Mutacoins");return end
        update:FireClient(player,"purchase")
        S.equipTheme(p,"volcanico",false,time())
        p.finishes={0,0,0};W.applyTheme(lab,p.theme)
        notify(player,"Laboratorio volcánico equipado");publish(player)
    elseif kind=="equipTheme" then
        if not allow(player,"equipTheme",.5) then return end
        if a=="dorada" then
            local verified=goldOwned(player)
            if active[player]~=p or p.exchange or not store:valid(player.UserId) then return end
            S.settle(p,time());p.goldOwned=verified
            if active[player]~=p or not store:valid(player.UserId) then return end
        end
        if S.equipTheme(p,a,p.goldOwned,time()) then p.finishes={0,0,0};W.applyTheme(lab,p.theme);notify(player,"Estilo equipado");publish(player) else notify(player,"Estilo no desbloqueado");publish(player) end
    elseif kind=="assemble" then
        if not near(player,lab.assembly,12) or not allow(player,"assemble",.75) then notify(player,"Acercate a tu mesa de ensamblaje");return end
        if type(a)~="table" or #a~=4 then return end
        local ok,message=S.assemble(p,a,time());if ok then updateCreature(player,true,true) end;notify(player,message);publish(player)
    elseif kind=="throw" then
        if not allow(player,"throw",.78) or type(a)~="string" or (not Progress.crops[a] and a~="practice") then return end
        local root=rootOf(player);local target=creatures[player]
        if not root or not target then notify(player,"Primero ensambla tu mutante");return end
        if not near(player,lab.machine,42) or math.abs(root.Position.Y-lab.machine.Position.Y)>9 then
            notify(player,"Vuelve a la planta baja de tu laboratorio");return
        end
        if (a=="practice" and p.foods.balla<=0) or (a~="practice" and p.foods[a]<=0) then notify(player,"Sin alimento disponible");return end
        local destination=target.Cabeza.Position
        update:FireAllClients("throwFX",{player=player,food=a,target=destination})
        task.wait(.58)
        if active[player]~=p or p.exchange or not store:valid(player.UserId) or creatures[player]~=target
            or player:GetAttribute("MFHauling") or not near(player,lab.machine,42) then return end
        local priorAura=p.aura;local prior=p.creature.mutation;local discovered=p.discovered;local completed=p.contractsDone
        local ok,message,completedRecipe=S.hit(p,a,a=="practice",time())
        if ok then
            if completedRecipe then
                update:FireClient(player,"mutation")
                local prize=S.mission(p,"weekly",os.time(),true)
                if prize>0 then message=message.."  |  Semanal +"..prize.." M" end
            end
            if not discovered and p.discovered then reactor:award("discovery") end
            if p.contractsDone>completed then
                reactor:award("contract")
            end
            if completedRecipe or p.creature.mutation~=prior or p.aura~=priorAura then updateCreature(player,completedRecipe) end
            creatures[player]:SetAttribute("FedAt",workspace:GetServerTimeNow())
            if a~="practice" then message=eventMessage(p,if completedRecipe then "finish" else "hit",message) end
            if p.aura~=priorAura then message=Progress.strains[p.aura].name.." · "..message end
        end
        notify(player,message);publish(player)
    end
end)
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player,id,purchased)
    if id~=Progress.goldPassId or not purchased then return end
    local p=active[player];if not p then return end
    local owned=goldOwned(player)
    if active[player]~=p or not store:valid(player.UserId) then return end
    p.goldOwned=owned;publish(player)
end)
-- Runtime entitlement is never saved. Recheck even if a trial/refund expires.
task.spawn(function()
    while not closing do
        task.wait(30)
        for player,p in active do
            if Progress.goldPassId>0 then
                local owned=goldOwned(player)
                if active[player]==p and store:valid(player.UserId) then
                    S.settle(p,time());p.goldOwned=owned
                    if p.theme=="dorada" and not owned then
                        p.theme="industrial";local lab=world.labs[plots:get(player.UserId)]
                        if lab then W.applyTheme(lab,p.theme) end
                    end
                    publish(player)
                end
            end
        end
    end
end)
spawnOffer(market:offer(1,time(),false))
task.spawn(function()
    local nextPublish=0
    while true do
        local positions={}
        for player in active do
            local root=rootOf(player)
            if root and plots:get(player.UserId) then table.insert(positions,root.Position) end
        end
        for _,lab in world.labs do
            local owner=lab.model:GetAttribute("OwnerUserId")
            if owner and lab.private then
                local allowed={}
                for _,guest in Players:GetPlayers() do
                    local root=rootOf(guest)
                    if not root then continue end
                    if guest.UserId==owner then table.insert(allowed,root.Position)
                    elseif Gallery.inside(lab,root.Position) then
                        guest.Character:PivotTo(CFrame.new(lab.entry-Vector3.xAxis*lab.side*7))
                        notify(guest,"Laboratorio privado. Estás en el acceso exterior.")
                    end
                end
                Gallery.animate(lab,allowed)
            else Gallery.animate(lab,if owner then positions else {}) end
        end
        local now=time();local view=reactor:view(now,eligible());for _,o in market:step(now,view.boost) do spawnOffer(o) end
        if now>=nextPublish then
            nextPublish=now+1;local odds,remaining=market:odds(now,view.boost),{};for i=1,#Catalog.tiers do remaining[i]=math.ceil(market:remaining(i,now)) end
            local event=Progress.eventAt(eventTime())
            event.rows=S.eventBoard(active,event)
            update:FireAllClients("market",{odds=odds,remaining=remaining,reactor=view,event=event})
            local effect=if event.live then event.id else 0
            weather(if event.live then event.weather else 0)
            if world.root:GetAttribute("Event")~=effect then world.root:SetAttribute("Event",effect) end
            world.reactorCore.Color=if view.boost>1 then Color3.fromRGB(255,181,72) else Color3.fromRGB(174,241,96)
            for player,p in active do
                if not store:valid(player.UserId) then player:Kick("Conexion de guardado perdida. Intenta mas tarde.")
                elseif plots:get(player.UserId) then publish(player);local lab=world.labs[plots:get(player.UserId)];lab.balance.Text=p.bank.." M | +"..S.rate(p).."/s" end
            end
        end
        task.wait(.25)
    end
end)
print("MF_PROTOTYPE_SERVER_READY")
