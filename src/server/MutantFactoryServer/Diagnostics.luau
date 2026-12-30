-- Herramientas de diagnóstico aisladas, solo para el propietario de la experiencia.
local D={}
local market=game:GetService("MarketplaceService")
local function owner(p) return game.CreatorType==Enum.CreatorType.User and p.UserId==game.CreatorId end
local function report(ok,why)
    if ok then print("[TEST] Compra persistida OK") else warn("[TEST] FALLO: "..tostring(why)) end
end
function D.onJoin(player,p)
    if owner(player) and p.auditPass then
        local id=p.auditPass
        local present=p.licenses[tostring(id)]
        task.spawn(function()
            local ok,yes=pcall(market.UserOwnsGamePassAsync,market,player.UserId,id)
            report(ok and yes and present,"No coincide el pase al reingresar: "..id)
        end)
    end
end
-- Dos cuerpos físicos aislados. Se usa el mismo validador y proyectil que en una incursión.
function D.combat()
    local arena=Instance.new("Folder",workspace);arena.Name="MFPrueba"
    local function part(parent,name,size,at,fixed)
        local o=Instance.new("Part");o.Name=name;o.Size=size;o.Anchored=fixed;o.Position=at;o.Parent=parent
        return o
    end
    local ok,err=pcall(function()
        local origin=Vector3.new(0,370,0)
        part(arena,"Suelo",Vector3.new(150,1,35),origin,true)
        local function bot(id)
            local model=Instance.new("Model",arena)
            local root=part(model,"HumanoidRootPart",Vector3.new(2,3,2),origin+Vector3.new(id*4,3,0),false)
            model.PrimaryPart=root
            local hum=Instance.new("Humanoid");hum.RequiresNeck=false;hum.EvaluateStateMachine=false;hum.Parent=model
            root:SetNetworkOwner(nil)
            return {UserId=id,Character=model,GetAttribute=function(self)return self.gear end,SetAttribute=function()end}
        end
        local a,b=bot(1),bot(2)
        local p,q={verified={}},{immune=0}
        local g=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
        local hits=0
        local send={FireAllClients=function(_,key) if key=="impact" then hits+=1 end end}
        local attack=require(script.Parent.Combat).bind({[a]=p,[b]=q},{slots={},opponents=function(x,y)return x==a and y==b end},send,function()return true end,{valid=function()return true end},{a,b})
        local x,y=a.Character.PrimaryPart,b.Character.PrimaryPart
        local function reset(range)
            for _,o in {x,y} do
                o.AssemblyLinearVelocity=Vector3.zero;o.AssemblyAngularVelocity=Vector3.zero
                local point=origin+Vector3.new(if o==x then 0 else range,2.01,0)
                o.CFrame=CFrame.lookAt(point,point+Vector3.xAxis)
            end
        end
        a.gear=2;reset(3);attack(a,2);assert(hits==0,"equipo ajeno")
        a.gear=1;reset(9);attack(a,2);attack(a,1);attack(a,0/0);assert(hits==0,"distancia o destino inválido")
        for step,i in {2,6,3,5} do
            local range=if i==6 then 18 else 3
            reset(range);a.gear=i;p.verified[tostring(g.gear[i][2])]=true
            p.attackAt=0;q.immune=0;q.lastImpact=nil
            attack(a,2)
            assert(hits==step,"impacto "..i)
            local immunity=q.immune;q.immune=0;attack(a,2);q.immune=immunity
            assert(hits==step and p.attackAt>workspace:GetServerTimeNow(),"recarga "..i)
            local duration=g.gear[i][7]
            local h=b.Character.Humanoid
            assert(duration==0 or h.WalkSpeed==0,"inmovilización")
            task.wait(math.max(.95,duration+.2))
            assert(h.WalkSpeed>0,"recuperación")
            local travel=y.Position.X-range
            if i==2 or i==5 then assert(math.abs(travel-g.gear[i][6])<4,"empuje "..travel) end
            print("[TEST] "..g.gear[i][1].." OK · "..math.round(travel).." studs")
        end
        local d,t,scale=require(script.Parent.Combat).power(5,3,100,96)
        assert(d==20 and t==2.5 and scale==.5,"escudo")
    end)
    arena:Destroy()
    if ok then print("[TEST] Combate OK · escudo, alcance, licencia y recarga") else warn("[TEST] FALLO: "..tostring(err)) end
    return ok,tostring(err)
end
function D.bind(active,store,saving,backend,update,notify)
    local armed,running,last=false,false,{}
    local function command(name,callback)
        local c=Instance.new("TextChatCommand")
        c.Name="MF"..name;c.PrimaryAlias="/"..name
        c.Triggered:Connect(function(source)
            local p=game.Players:GetPlayerByUserId(source.UserId)
            if not p or not owner(p) or not active[p] or (last[name] or 0)>time() then return end
            last[name]=time()+2;callback(p)
        end)
        c.Parent=game:GetService("TextChatService")
    end
    command("benchmark",function(p) update:FireClient(p,"benchmark") end)
    command("testcombate",function()
        if running then return end
        running=true;D.combat();running=false
    end)
    command("testcompras",function(p)
        armed=true
        notify(p,"Prueba activa para la próxima compra de un pase.")
        print("[TEST] Esperando compra. En Studio el guardado solo usa memoria.")
    end)
    market.PromptGamePassPurchaseFinished:Connect(function(player,id,bought)
        if not owner(player) or not armed or not bought then return end
        armed=false
        local uid=player.UserId
        local ok,owned=pcall(market.UserOwnsGamePassAsync,market,uid,id)
        local p=active[player]
        if not ok or not owned or not p then report(false,"Roblox no verificó la licencia");return end
        if game.RunService:IsStudio() then report(false,"Studio usa memoria. Verifica al reentrar en Roblox.");return end
        if saving[uid] or p.exchange or not store:valid(uid) then report(false,"Perfil ocupado");return end
        p.auditPass=id;p.licenses[tostring(id)]=true
        saving[uid]=true
        local good,saved=pcall(store.save,store,p,false)
        saving[uid]=nil
        if not good or not saved then report(false,"Error de guardado");return end
        local read,record=pcall(function()
            local options=Instance.new("DataStoreGetOptions");options.UseCache=false
            return backend:GetAsync("u:"..uid,options)
        end)
        report(read and record and record.profile.auditPass==id and record.profile.licenses[tostring(id)],"No se pudo confirmar la escritura")
    end)
end
return D
