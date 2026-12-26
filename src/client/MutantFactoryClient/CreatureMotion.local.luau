-- Cosmetic, locally evaluated rigid idle. Server hitboxes never move.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
-- The held item and the flight use the same small model on every rig.
local player=game.Players.LocalPlayer
local crops=require(game.ReplicatedStorage:WaitForChild("MutantFactoryShared").Progression).crops
local function fruit(key)
    local m=Instance.new("Model");m.Name="Food_"..key
    local tint=if crops[key] then crops[key].color else Color3.fromRGB(193,117,255)
    local function bead(x,y,z,d,c)
        local o=Instance.new("Part");o.Shape=Enum.PartType.Ball;o.Size=Vector3.one*d
        o.Color=c;o.Anchored=true;o.CanTouch=false;o.CanQuery=false;o.CanCollide=false;o.CastShadow=false
        o.Position=Vector3.new(x,y,z);o.Material=Enum.Material.SmoothPlastic;o.Parent=m
    end
    if key=="chile" then
        for j=0,5 do bead(j*j*.018-.14,.28-.145*j,0,.53-.069*j,tint) end
    elseif key=="baya" then
        for j=0,2 do bead(.25*math.cos(j*2.1),.05,.25*math.sin(j*2.1),.55,tint) end
        bead(0,-.22,0,.55,tint)
    else bead(0,0,0,.9,tint) end
    if key~="practice" then bead(-.05,.5,0,.26,Color3.fromRGB(119,237,59));bead(.11,.6,0,.16,Color3.fromRGB(70,190,77)) end
    m.WorldPivot=CFrame.identity;m.Parent=workspace
    return m
end
local held,heldKey=nil,nil
local flights={}
local function handOf(char)
    return char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
end
local function grip(hand)
    return hand.CFrame*CFrame.new(0,-hand.Size.Y*.42,-.44)
end
game.ReplicatedStorage:WaitForChild("MutantFactoryRemotes"):WaitForChild("Update").OnClientEvent:Connect(function(kind,data)
    if kind~="throwFX" or not data.player then return end
    local char=data.player.Character;local hand=handOf(char)
    if not hand or (hand.Position-workspace.CurrentCamera.CFrame.Position).Magnitude>125 then return end
    local m=fruit(data.food);m:PivotTo(grip(hand))
    local upper=char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Torso")
    local joint=upper and (upper:FindFirstChild("RightShoulder") or upper:FindFirstChild("Right Shoulder"))
    table.insert(flights,{item=m,hand=hand,to=data.target,start=time(),joint=joint,own=data.player==player,from=grip(hand).Position})
end)
RunService.PreSimulation:Connect(function()
    local throwing=false
    for i=#flights,1,-1 do
        local f=flights[i];local age=time()-f.start
        if f.own then throwing=true end
        if f.joint and f.joint.Parent and age>=.5 then
            f.joint.Transform=CFrame.identity;f.joint=nil
        end
        if f.joint and f.joint.Parent and age<.5 then
            local swing=math.sin(math.pi*age/.5)
            f.joint.Transform=CFrame.Angles(2.25*swing,0,.28*swing)
        end
        if age>=.58 then f.item:Destroy();table.remove(flights,i)
        elseif age<.21 and f.hand.Parent then
            local cf=grip(f.hand);f.from=cf.Position;f.item:PivotTo(cf)
        else
            local t=math.clamp((age-.21)/.37,0,1)
            local point=f.from:Lerp(f.to,t)+Vector3.yAxis*(16*t*(1-t))
            f.item:PivotTo(CFrame.new(point)*CFrame.Angles(t*6,0,0))
        end
    end
    local hand=handOf(player.Character)
    local key=if hand and not throwing then player:GetAttribute("MFHeld") else nil
    if key~=heldKey then
        if held then held:Destroy() end
        heldKey=key;held=if key then fruit(key) else nil
    end
    if held then held:PivotTo(grip(hand)) end
end)
local shared=game.ReplicatedStorage.MutantFactoryShared
local V=require(shared.CreatureVisual)
local catalog=require(shared.Catalog)
local tween=game:GetService("TweenService")
local tracked={}
local pet,signature
game.ReplicatedStorage.MutantFactoryRemotes.Update.OnClientEvent:Connect(function(kind,data)
    if kind=="harvestFX" and player:GetAttribute("MFParticles")~=false then
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        for i=1,math.min(6,data.amount) do
            local orb=Instance.new("Part")
            orb.Name="Harvest";orb.Anchored=true;orb.CanCollide=false;orb.CanTouch=false;orb.CanQuery=false
            orb.Shape=Enum.PartType.Ball;orb.Color=data.color;orb.Material=Enum.Material.Neon
            orb.Size=Vector3.one*(.55+.12*(i%3));orb.Position=data.origin+Vector3.new(math.sin(i*4)*1.5,2,0);orb.Parent=workspace
            tween:Create(orb,TweenInfo.new(.28),{Position=orb.Position+Vector3.yAxis*2}):Play()
            task.delay(.29,function()
                if root.Parent then tween:Create(orb,TweenInfo.new(.38),{Position=root.Position,Size=Vector3.one*.1}):Play() end
                game:GetService("Debris"):AddItem(orb,.4)
            end)
        end
    end
    if kind~="state" then return end
    local id=data.companion
    local entry=id and data.album[id]
    local key=entry and id..":"..entry.level..":"..table.concat(entry.parts,",")
    if signature==key then return end
    signature=key
    if pet then pet:Destroy();pet=nil end
    if not entry then return end
    pet=V.build(entry.parts,id,Vector3.zero,entry.level)
    pet:ScaleTo(.46);pet.Name="LabCompanion"
    for _,o in pet:GetDescendants() do
        if o:IsA("BasePart") then o.CanQuery=false;o.CastShadow=false end
        if o:IsA("Light") then o.Enabled=false end
    end
end)

local function chamber(model)
    local start=model:GetAttribute("BuildStart")
    local origin=model:GetAttribute("BuildOrigin")
    if not start or not origin or model:GetAttribute("OwnerUserId")~=player.UserId or workspace:GetServerTimeNow()-start>4 then return end
    local tier=catalog.tiers[model:GetAttribute("BuildTier")]
    local gui=Instance.new("ScreenGui");gui.Name="Incubation";gui.DisplayOrder=30;gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true
    local view=Instance.new("ViewportFrame");view.Size=UDim2.fromScale(1,1)
    view.BackgroundColor3=Color3.fromRGB(8,16,33);view.BackgroundTransparency=0;view.Active=true
    view.Ambient=Color3.fromRGB(172,196,206);view.LightColor=Color3.new(1,1,1);view.Parent=gui
    local camera=Instance.new("Camera");camera.Parent=view;view.CurrentCamera=camera;camera.FieldOfView=39
    local function textBox(name,y,color)
        local o=Instance.new("TextButton");o.Name=name;o.AnchorPoint=Vector2.new(.5,.5)
        o.Position=UDim2.fromScale(.5,y);o.Size=UDim2.fromScale(.84,.065)
        o.Font=Enum.Font.GothamBlack;o.TextColor3=color;o.TextScaled=true;o.BackgroundTransparency=1;o.Parent=gui
        local cap=Instance.new("UITextSizeConstraint");cap.MaxTextSize=25;cap.Parent=o
        return o
    end
    local title=textBox("Stage",.08,tier.color)
    local skip=textBox("Skip",.92,Color3.new(1,1,1));skip.Text="OMITIR"
    skip.Activated:Connect(function() gui:Destroy() end)
    local parts,positions={},{}
    local rate=0
    for i=1,4 do
        local unit=model:FindFirstChild("Slot"..i)
        if not unit then gui:Destroy();return end
        local copy=unit:Clone();copy.Parent=view
        parts[i]=copy;positions[i]=copy:GetPivot()-origin
        local spec=catalog.parts[unit:GetAttribute("PartIndex")]
        rate+=spec.rate
    end
    local metal=Color3.fromRGB(65,91,128)
    local function shape(size,point,color,disc)
        local p=Instance.new("Part");p.Size=size;p.Anchored=true;p.Color=color;p.Material=Enum.Material.SmoothPlastic
        p.CFrame=CFrame.new(point)
        if disc then p.Shape=Enum.PartType.Cylinder;p.CFrame*=CFrame.Angles(0,0,math.pi/2) end
        p.Parent=view;return p
    end
    local v=Vector3.new
    for _,y in {-.38,6.9} do
        shape(v(.5,7,7),v(0,y,0),metal,true)
        shape(v(.14,7.12,7.12),v(0,y,0),tier.color,true)
    end
    local liquid=shape(v(.1,6.1,6.1),v(0,0,0),tier.color,true);liquid.Transparency=.72
    local arms,doors={},{}
    for _,k in {-1,1} do
        shape(v(.4,7,.42),v(k*3.3,3.25,1.2),metal)
        arms[k]=shape(v(3,.43,.6),v(0,0,0),metal)
        doors[k]=shape(v(3,6.6,.17),v(0,0,0),tier.color);doors[k].Transparency=.83
        for _,y in {-1,1} do
            shape(v(.4,.24,.8),v(0,0,0),tier.color).Name="Claw"..k.."_"..y
        end
    end
    local arc={}
    if player:GetAttribute("MFParticles")~=false then
        for i=1,6 do
            local k=if i%2==0 then 1 else -1
            local bolt=shape(v(.11,.54,.1),v(k*.12,6.5-i*.36,-1.6),Color3.fromRGB(152,247,255))
            bolt.CFrame*=CFrame.Angles(0,0,k*.63);bolt.Transparency=1
            arc[i]=bolt
        end
    end
    local offsets={v(0,2.3,0),v(-3,1,0),v(0,-1,0),v(3,1,0)}
    local stage={"Sellando la cámara","Acoplando las piezas","Inyectando suero","Activando el núcleo","¡Mutante listo!"}
    gui.Parent=player.PlayerGui
    local began=time()
    while gui.Parent and model.Parent do
        local t=time()-began
        if t>4.8 then break end
        local step=if t<.55 then 1 elseif t<2.35 then 2 elseif t<3.15 then 3 elseif t<3.72 then 4 else 5
        title.Text=stage[step].."   ·   "..tier.name
        if step==5 then skip.Text=(model:GetAttribute("Form") or "Prototipo").."   ·   +"..rate.." M/s base" end
        local dist=math.max(15,15/math.max(.4,view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)))
        camera.CFrame=CFrame.lookAt(v(math.sin(t*1.15)*3,5,-dist),v(0,3,0))
        local seal=math.clamp(t*2,0,1)-math.clamp((t-3.65)*2,0,1)
        for i=1,4 do
            local f=math.clamp((t-.4-({3,1,0,2})[i]*.36)/.77,0,1)
            parts[i]:PivotTo((positions[i]+offsets[i]*(1-f)^2)*CFrame.Angles(0,2*(1-f)^2,0))
        end
        for _,k in {-1,1} do
            doors[k].Position=v(k*(4.6-3.08*seal),3.28,-3.12)
            local reach=math.sin(math.pi*math.clamp((t-.45)/2,0,1))
            local point=v(k*(5.7-2.2*reach),3+.65*math.sin(t*4+k),-.3)
            arms[k].Position=point
            for _,y in {-1,1} do view["Claw"..k.."_"..y].Position=point+v(-1.5*k,y*.32,0) end
        end
        for i,bolt in arc do
            bolt.Transparency=if step==4 then .1 else 1
            if step==4 then bolt.Position=v((if i%2==0 then .11 else -.11)+.1*math.sin(t*28),6.5-i*.36,-1.6) end
        end
        local fill=.06+6*math.clamp((t-2.3)*1.28,0,1)*seal
        liquid.Size=v(fill,6.1,6.1);liquid.Position=v(0,fill/2,0)
        view.Ambient=Color3.fromRGB(172,196,206):Lerp(Color3.new(1,1,1),if step==4 then math.sin((t-3.15)*5.5)^2 else 0)
        RunService.RenderStepped:Wait()
    end
    gui:Destroy()
end
local function track(model)
    if not model:IsA("Model") then return end
    task.defer(chamber,model)
    tracked[model]={eyes={},modules={},phase=(model:GetAttribute("OwnerUserId") or 0)%7}
end
for _,model in CollectionService:GetTagged("MFAnimatedCreature") do track(model) end
CollectionService:GetInstanceAddedSignal("MFAnimatedCreature"):Connect(track)
CollectionService:GetInstanceRemovedSignal("MFAnimatedCreature"):Connect(function(model) tracked[model]=nil end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    local tier=game.Players.LocalPlayer:GetAttribute("MFQuality") or 2
    elapsed+=dt;if elapsed<1/(if tier==1 then 18 elseif tier==2 then 30 else 60) then return end;dt=elapsed;elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    local now=workspace:GetServerTimeNow()
    if pet then
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local target=root.CFrame*CFrame.new(2.9,-.6+.24*math.sin(now*3),2)
            local cf=pet:GetPivot()
            pet:PivotTo(if (cf.Position-target.Position).Magnitude>18 then target else cf:Lerp(target,1-math.exp(-9*dt)))
            pet.Parent=workspace
        else pet.Parent=nil end
    end
    for model,record in tracked do
        if not model:IsDescendantOf(workspace) then tracked[model]=nil;continue end
        local root=model.PrimaryPart
        if root and (camera.CFrame.Position-root.Position).Magnitude<(if tier==1 then 50 elseif tier==2 then 90 else 130) then
            local t=now+record.phase
            local head=model:FindFirstChild("Slot1")
            if head and not record.scanned then
                record.scanned=true;record.born=now
                for _,eye in head:GetDescendants() do
                    if eye:IsA("BasePart") and (eye.Name:lower():find("eye") or eye.Name:match("_mesh[345]$")) and eye.Size.Y<1 then
                        record.eyes[eye]=eye.Size
                    end
                end
            end
            local blink=math.clamp(1-math.abs(t%4.1-2)*10,0,1)
            if blink>0 or record.blink then
                for eye,size in record.eyes do eye.Size=size*Vector3.new(1,1-.9*blink,1) end
            end
            record.blink=blink>0
            local hungry=now-(model:GetAttribute("FedAt") or record.born or now)>45
            local form=model:GetAttribute("Form")
            local wave=math.sin(t*math.pi/2)
            local sway,lift=0,0
            if form=="Solara" then
                lift=.22*math.abs(math.sin(t*2));sway=.18*wave
            elseif form=="Nebula" then
                lift=.2+.2*math.sin(t*1.4);sway=.3*math.cos(t*1.4)
            elseif form=="Volt" then
                wave=math.sin(t*7);lift=.19*math.abs(wave);sway=.12*wave
            elseif form=="Flora" then
                wave=math.sin(t*1.22);lift=.13*wave;sway=.22*wave
            elseif form=="Inferno" then
                wave=math.sin(t*3);lift=.25*math.max(0,wave)^3
            end
            local intro=math.clamp((now-(model:GetAttribute("RevealAt") or 0))/1.1,0,1)
            local bounce=math.sin(intro*math.pi)^2
            local unfurl=math.sin(intro*math.pi)*.38
            local age=math.clamp((now-(model:GetAttribute("FedAt") or 0))/.75,0,1)
            local hop=math.sin(age*math.pi)^2
            local nod=math.sin(age*2*math.pi)*hop
            local orbit=model:FindFirstChild("Orbit")
            if orbit then
                if record.orbit~=orbit then record.orbit=orbit;record.base=orbit:GetPivot() end
                orbit:PivotTo(record.base*CFrame.new(0,.26*wave+hop,0)*CFrame.Angles(.25,t*1.4+age*math.pi,.2))
            end
            local flame=model:FindFirstChild("Inferno",true)
            local glow=flame and flame:FindFirstChildOfClass("PointLight")
            if glow then glow.Brightness=.72+.2*math.sin(t*12)+hop end
            for slot=1,4 do
                local module=model:FindFirstChild("Slot"..slot)
                if module and module:IsA("Model") then
                    local cached=record.modules[slot]
                    if not cached or cached.instance~=module then cached={instance=module,pivot=module:GetPivot()};record.modules[slot]=cached end
                    local pose=if slot==1 then CFrame.Angles(0,math.rad(4)*wave,0) elseif slot==2 then CFrame.new(0,.075*wave,0) elseif slot==3 then CFrame.Angles(0,0,math.rad(2)*wave) else CFrame.Angles(0,math.rad(7)*wave,0)
                    local reaction=if slot==1 then CFrame.Angles(.38*nod+(if hungry then -.28 else 0),0,.09*wave) elseif slot==4 then CFrame.Angles(-.45*hop,0,0) else CFrame.identity
                    module:PivotTo((cached.pivot+Vector3.new(0,.48*hop+lift+bounce*.85,0))*pose*reaction*CFrame.Angles(0,if slot==1 then sway else 0,bounce*.14)*CFrame.Angles(0,if slot==4 then unfurl elseif slot==1 then -unfurl*.45 else 0,0))
                end
            end
        elseif record.modules[1] then
            for _,cached in record.modules do if cached.instance.Parent then cached.instance:PivotTo(cached.pivot) end end
            record.modules={}
        end
    end
end)
