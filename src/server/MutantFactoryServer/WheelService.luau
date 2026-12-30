local W=require(game.ReplicatedStorage.MutantFactoryShared.ReactorWheel)
local P=require(game.ReplicatedStorage.MutantFactoryShared.Progression)
local S=require(script.Parent.GameState)
local extras=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog).extras
local Shop={}
function Shop.grant(p,id,key)
    if p.receipts[id] then return true end
    if key=="cash" then
        if not S.credit(p,1000) then return false end
        p.premium=(p.premium or 0)+1000
    elseif key=="spin" then p.paidSpins+=1
    elseif key=="luck" then p.doses+=1
    elseif key=="speed" then p.speedTickets=(p.speedTickets or 0)+1
    elseif key=="title" then p.titleTickets=(p.titleTickets or 0)+1
    else return false end
    p.receipts[id]=true
    return true
end
function Shop.roll(p,wall,paid,roll)
    if #p.units>=P.capacity(p) then return nil,"Libera un espacio en el almacén antes de girar." end
    local source=if wall>=p.nextSpin then "free" elseif p.bonusSpins>0 then "bonus" elseif paid and p.paidSpins>0 then "paid" else nil
    if not source then return nil,"Todavía no tienes giros disponibles." end
    local i=W.index(roll,p.luckUntil>wall)
    if i<=2 then
        if not S.credit(p,if i==1 then 100 else 350) then return nil,"Saldo al límite" end
        p.premium=(p.premium or 0)+(if i==1 then 100 else 350)
    elseif i==3 then p.bonusSpins+=1
    elseif i==4 then p.luckUntil=math.max(wall,p.luckUntil)+W.duration
    else S.prizePart(p,if i==5 then 9 else 20) end
    if source=="free" then p.nextSpin=wall+W.period
    elseif source=="bonus" then p.bonusSpins-=1
    else p.paidSpins-=1 end
    p.wheelLog=p.wheelLog or {}
    table.insert(p.wheelLog,1,i)
    if #p.wheelLog>10 then table.remove(p.wheelLog) end
    return i
end
function Shop.policy(player)
    local ok,data=pcall(function() return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player) end)
    player:SetAttribute("MFCanRoll",ok and data.ArePaidRandomItemsRestricted==false)
    player:SetAttribute("MFCanTrade",ok and data.IsPaidItemTradingAllowed==true)
end
-- Un único rotor por servidor. Todos ven el mismo segmento bajo la aguja.
local function rotor(model,update)
    local origin=model.Core.CFrame*CFrame.Angles(0,-math.pi/2,0)*CFrame.new(0,0,1.22)
    local wheel=Instance.new("Model");wheel.Name="Rotor";wheel.WorldPivot=origin;wheel.Parent=model
    for _,part in model:GetChildren() do
        if part.Name=="Arc" or part.Name=="Crystal" then part.Parent=wheel end
    end
    local angle=0
    local function place(a)
        wheel:PivotTo(origin*CFrame.Angles(0,0,math.rad(a-30)))
    end
    place(0)
    return function(player,i,fast)
        local start=workspace:GetServerTimeNow()+.18
        local duration=if fast then 2 else 4
        local target=(-(i-1)*60)%360
        local data={index=i,resultado=W.items[i][1],inicio=start,desde=angle,giroTotal=1440+(target-angle)%360,duracion=duration,uid=player.UserId}
        model:SetAttribute("Until",start+duration)
        update:FireAllClients("sharedWheel",data)
        task.spawn(function()
            local t=0
            repeat
                game.RunService.Heartbeat:Wait()
                t=math.clamp((workspace:GetServerTimeNow()-start)/duration,0,1)
                place(data.desde+data.giroTotal*game.TweenService:GetValue(t,Enum.EasingStyle.Quart,Enum.EasingDirection.Out))
            until t>=1
            angle=target;place(target)
            model:SetAttribute("WinnerIndex",i)
            model:SetAttribute("Until",0)
        end)
    end
end
local function kiosk(root)
    local model=Instance.new("Model");model.Name="Ruleta";model.Parent=root
    local origin=CFrame.lookAt(Vector3.new(-37,6.8,120),Vector3.new(-51,6.8,120))
    local function part(name,cf,size,color,lit)
        local obj=Instance.new("Part")
        obj.Name=name;obj.Anchored=true;obj.Size=size;obj.CFrame=origin*cf
        obj.Material=if lit then Enum.Material.Neon else Enum.Material.Metal
        obj.CanCollide=not lit;obj.CanTouch=false;obj.Color=color;obj.Parent=model
        return obj
    end
    local navy=Color3.fromRGB(22,27,57)
    local gold=Color3.fromRGB(255,193,64)
    part("Plinth",CFrame.new(0,-5.6,0),Vector3.new(11,1.6,4),navy)
    part("Strip",CFrame.new(0,-5.4,-2),Vector3.new(10,.16,.1),gold,true)
    local disc=part("Reactor",CFrame.Angles(0,math.pi/2,0),Vector3.new(1.8,10.6,10.6),navy)
    disc.Shape=Enum.PartType.Cylinder
    for j=0,35 do
        local cf=CFrame.Angles(0,0,math.rad(j*10))
        part("Arc",cf*CFrame.new(0,4.65,-1),Vector3.new(.73,1,.3),W.items[1+j//6][6],true)
        if j%6==3 then
            local jewel=part("Crystal",cf*CFrame.new(0,2.9,-1.1)*CFrame.Angles(0,0,.785),Vector3.new(1.36,1.36,.35),W.items[1+j//6][6],true)
        end
    end
    local core=part("Core",CFrame.new(0,0,-1.22)*CFrame.Angles(0,math.pi/2,0),Vector3.new(.72,2.7,2.7),gold,true)
    core.Shape=Enum.PartType.Cylinder
    part("Needle",CFrame.new(0,5,-1.6)*CFrame.Angles(0,0,.785),Vector3.new(1.2,1.2,.4),Color3.new(1,1,1),true)
    local sign=Instance.new("BillboardGui")
    sign.Name="Arcade";sign.Size=UDim2.fromOffset(202,49);sign.StudsOffsetWorldSpace=Vector3.new(0,6.9,0)
    sign.MaxDistance=68;sign.Parent=core
    local caption=Instance.new("TextLabel")
    caption.Size=UDim2.fromScale(1,1);caption.BackgroundColor3=navy;caption.TextColor3=gold
    caption.Font=Enum.Font.GothamBlack;caption.TextSize=15;caption.Text="RULETA DEL REACTOR\nGratis cada 3 h";caption.Parent=sign
    Instance.new("UICorner",caption)
    local prompt=Instance.new("ProximityPrompt")
    prompt.ObjectText="Ruleta del reactor";prompt.ActionText="Ver premios";prompt.RequiresLineOfSight=false
    prompt.MaxActivationDistance=12;prompt.Parent=core
    return prompt
end
function Shop.bind(world,active,store,saving,park,action,update,allow,publish,notify)
    local rng=Random.new()
    kiosk(world.root).Triggered:Connect(function(player)
        if not allow(player,"kiosk",.5) then return end
        if not player:GetAttribute("MFPlot") then notify(player,"Reclama una base para guardar tus premios.");return end
        update:FireClient(player,"wheel")
    end)
    local spin=rotor(world.root.Ruleta,update)
    local market=game:GetService("MarketplaceService")
    market.ProcessReceipt=function(receipt)
        local retry=Enum.ProductPurchaseDecision.NotProcessedYet
        local uid=receipt.PlayerId
        local player=game.Players:GetPlayerByUserId(uid)
        local p=player and active[player]
        if not p or p.exchange or saving[uid] or not store:owns(p) or not store:valid(uid) then return retry end
        local key
        for k,id in W.products do if id==receipt.ProductId then key=k end end
        for k,id in extras do if id==receipt.ProductId then key=k end end
        if not key or not Shop.grant(p,receipt.PurchaseId,key) then return retry end
        saving[uid]=true
        local ok,saved=pcall(store.save,store,p,false)
        saving[uid]=nil
        if not ok or not saved then return retry end
        if not game.RunService:IsStudio() and not park.recordReceipt(receipt) then return retry end
        if active[player]==p then
            publish(player)
            notify(player,if key=="title" then "Elige tu título en Archivo" elseif key=="speed" then "Activa tu velocidad en la ruleta" elseif key=="cash" then "+1.000 M" elseif key=="luck" then "Suerte lista. Actívala en la ruleta." else "+1 giro en la ruleta")
        end
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end
    action.OnServerEvent:Connect(function(player,kind,key)
        if kind~="wheelAction" or not allow(player,"wheelAction",.55) then return end
        local p=active[player]
        if not p or not player:GetAttribute("MFPlot") or saving[p.userId] then return end
        local paid=player:GetAttribute("MFCanRoll")==true
        if key=="use" then
            if not paid or p.doses<1 then return end
            p.doses-=1;p.luckUntil=math.max(os.time(),p.luckUntil)+W.duration
            publish(player)
        elseif key=="roll" then
            if (world.root.Ruleta:GetAttribute("Until") or 0)>0 then notify(player,"Ruleta ocupada. Conservas tu giro.");return end
            if not allow(player,"roll",if (p.speedEnd or 0)>os.time() then 1.5 else 3) then return end
            local i,why=Shop.roll(p,os.time(),paid,rng:NextInteger(1,100))
            if not i then notify(player,why);return end
            spin(player,i,(p.speedEnd or 0)>os.time())
            publish(player)
        elseif key=="activateSpeed" and (p.speedTickets or 0)>0 then
            p.speedTickets-=1;p.speedEnd=math.max(os.time(),p.speedEnd or 0)+600
            publish(player)
        elseif extras[key] and allow(player,"product",2) then
            pcall(market.PromptProductPurchase,market,player,extras[key])
        elseif W.products[key] and (key=="cash" or paid) and allow(player,"product",2) then
            pcall(market.PromptProductPurchase,market,player,W.products[key])
        end
    end)
end
return Shop
