local P=require(game.ReplicatedStorage:WaitForChild("MutantFactoryShared"):WaitForChild("Progression"))
local Run=game:GetService("RunService")
local map=workspace:WaitForChild("MutantFactoryMap")
-- Server collisions and lift remain usable while clients assemble the visible kit.
local tween=game:GetService("TweenService")
map.DescendantAdded:Connect(function(floor)
    if not floor:IsA("Model") or (floor.Name~="ObservationDeck" and floor.Name~="SkyGarden") then return end
    task.defer(function()
        local at=floor:GetAttribute("BuildAt")
        if not at or workspace:GetServerTimeNow()-at>3 then return end
        local parts={}
        for _,o in floor:GetDescendants() do
            if o:IsA("BasePart") and o.Name~="Deck" and o.Name~="Nursery" and not o:FindFirstChild("Interact") then
                table.insert(parts,o)
            end
        end
        table.sort(parts,function(a,b)
            local left=a:GetAttribute("BuildIndex") or (100+a.Position.Y)
            local right=b:GetAttribute("BuildIndex") or (100+b.Position.Y)
            return left<right
        end)
        for i,o in parts do
            local cf=o.CFrame
            local step=if i<=15 then i*.06 else .9+2*(i-15)/math.max(1,#parts-15)
            local delay=math.max(0,at+step-workspace:GetServerTimeNow())
            o.LocalTransparencyModifier=1
            if not o.CanCollide then o.CFrame=cf+Vector3.new(0,3,0) end
            tween:Create(o,TweenInfo.new(.42,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,delay),{LocalTransparencyModifier=0,CFrame=cf}):Play()
        end
    end)
end)
local stand=map:WaitForChild("Brote")
local poses,plants,berries={},{},{}
local emitters,lamps={},{}
local function register(o)
    if o.Name=="Rarity" and o:IsA("ParticleEmitter") then
        emitters[o]=o.Rate;o.Enabled=false
    elseif o.Name=="LabFill" and o:IsA("PointLight") then
        lamps[o]=true
    elseif o.Parent==stand and o:IsA("BasePart") and table.find({"Glove","Leaf","Head","Eye","Visor"},o.Name) then
        poses[o]=o.CFrame
    elseif o:IsA("BasePart") and o.Name=="Berry" then
        local closest,dist=nil,6
        for _,bed in o.Parent:GetChildren() do
            if bed.Name:match("^Berry%d$") and (bed.Position-o.Position).Magnitude<dist then
                closest=bed;dist=(bed.Position-o.Position).Magnitude
            end
        end
        if closest then berries[o]={bed=closest,size=o.Size} end
    elseif o:IsA("Model") and o:GetAttribute("Crop") then
        plants[o]={scale=o:GetScale(),progress=1}
    end
end
map.DescendantAdded:Connect(register)
map.DescendantRemoving:Connect(function(o) poses[o]=nil;plants[o]=nil;berries[o]=nil;emitters[o]=nil;lamps[o]=nil end)
for _,o in map:GetDescendants() do register(o) end
local cloud=Instance.new("Part")
cloud.Name="LocalRain";cloud.Anchored=true;cloud.CanCollide=false;cloud.CanQuery=false;cloud.CanTouch=false;cloud.Transparency=1
cloud.Size=Vector3.new(65,1,65);cloud.Parent=workspace
local rain=Instance.new("ParticleEmitter");rain.Enabled=false;rain.EmissionDirection=Enum.NormalId.Bottom
rain.Texture="rbxasset://textures/particles/sparkles_main.dds"
rain.Rate=110;rain.Speed=NumberRange.new(20,28);rain.Lifetime=NumberRange.new(1.4,1.7)
rain.Size=NumberSequence.new(.38);rain.Color=ColorSequence.new(Color3.fromRGB(82,255,218))
rain.LightEmission=.8;rain.Parent=cloud
-- A single prompt must follow the nearest bed or workstation, even when
-- the camera is pointing past the fruit at the collector.
local player=game:GetService("Players").LocalPlayer
-- Per-client budget. Sustained slow frames reduce effects before lowering range.
local light=game:GetService("Lighting")
local bloom=light:FindFirstChildOfClass("BloomEffect")
local rays=light:FindFirstChildOfClass("SunRaysEffect")
local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds")
local automatic,frames,window,stable=2,0,0,0
local function updateDetails()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local eye=camera.CFrame.Position
    local tier=player:GetAttribute("MFQuality") or 2
    local show=player:GetAttribute("MFParticles")~=false
    for emitter,rate in emitters do
        local parent=emitter.Parent
        if parent and parent:IsA("BasePart") then
            local range=if tier==3 then 94 elseif tier==2 then 62 else 36
            local enabled=show and (eye-parent.Position).Magnitude<range
            if emitter.Enabled~=enabled then
                emitter.Enabled=enabled
                if not enabled then emitter:Clear() end
            end
            emitter.Rate=rate*(if tier==3 then 1 elseif tier==2 then .65 else .35)
        end
    end
    for lamp in lamps do
        if lamp.Parent then
            local dist=(eye-lamp.Parent.Position).Magnitude
            local gain=math.clamp(((if tier==3 then 78 else 52)-dist)/16,0,1)
            lamp.Enabled=tier>1 and gain>0
            if lamp.Enabled then lamp.Brightness=gain*(if tier==3 then 1.35 else .8) end
        end
    end
end
local function budget()
    local mode=player:GetAttribute("MFMode") or 0
    local tier=if mode==0 then automatic else mode
    player:SetAttribute("MFQuality",tier)
    light.GlobalShadows=tier>1
    if bloom then bloom.Enabled=tier>1;bloom.Intensity=if tier==3 then .19 else .09;bloom.Threshold=1.65 end
    if rays then rays.Enabled=tier==3 end
    if clouds then clouds.Enabled=tier>1 end
    updateDetails()
    for _,o in map.SporeValley:GetChildren() do
        if o.Name=="Pod" or o.Name=="Route" then o.LocalTransparencyModifier=if tier==1 then 1 else 0 end
        if o:IsA("BasePart") and o.Material~=Enum.Material.Neon then o.CastShadow=o.Name=="Basalt" or o.Name=="Crown" or (tier==3 and o.Size.Magnitude>=4) end
    end
end
player:GetAttributeChangedSignal("MFMode"):Connect(budget)
player:GetAttributeChangedSignal("MFParticles"):Connect(function()
    updateDetails()
    if player:GetAttribute("MFParticles")==false then rain.Enabled=false;rain:Clear() end
end)
budget()
Run.PreRender:Connect(function(dt)
    if dt>.5 then return end
    frames+=1;window+=dt
    if window<3 then return end
    local fps=frames/window
    frames=0;window=0
    player:SetAttribute("MFFps",math.floor(fps+.5))
    if fps<32 then stable=math.min(stable,0)-1
    elseif fps>52 then stable=math.max(stable,0)+1
    else stable=0 end
    if stable<=-2 or stable>=3 then
        local nextTier=math.clamp(automatic+math.sign(stable),1,3)
        stable=0
        if automatic~=nextTier then automatic=nextTier;budget() end
    end
end)
-- Trails are local so each viewer can turn them off, including other players' trails.
task.spawn(function()
    while task.wait(.5) do
        for _,owner in game.Players:GetPlayers() do
            local root=owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
            if not root then continue end
            local id=owner:GetAttribute("MFEstela") or 0
            local zone=P.zones[id]
            local ribbon=root:FindFirstChild("ExpeditionTrail")
            if not zone or player:GetAttribute("MFParticles")==false then
                if ribbon then ribbon.Enabled=false;ribbon:Clear() end
                continue
            end
            if not ribbon then
                ribbon=Instance.new("Trail");ribbon.Name="ExpeditionTrail"
                for j=0,1 do
                    local a=Instance.new("Attachment");a.Name="TrailPoint"..j
                    a.Position=Vector3.new((j-.5)*1.1,-1,.6);a.Parent=root
                    ribbon["Attachment"..j]=a
                end
                ribbon.LightEmission=.8;ribbon.Lifetime=.56
                ribbon.Transparency=NumberSequence.new(.18,1)
                ribbon.WidthScale=NumberSequence.new(1,.05)
                ribbon.Parent=root
            end
            if ribbon:GetAttribute("Zone")~=id then
                ribbon.Color=ColorSequence.new(zone.color,if id==1 then Color3.fromRGB(158,88,255) else Color3.fromRGB(255,76,49))
                ribbon:SetAttribute("Zone",id)
            end
            ribbon.Enabled=true
        end
    end
end)
local function nearestStation()
    local lab=map:FindFirstChild("Lab"..tostring(player:GetAttribute("MFPlot")))
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not lab or not root then return end
    local nearest,best=nil,math.huge
    local ranges={}
    for _,key in {"Collect","Assembly","Deposit","Contract","chile","baya","sol","luna"} do
        local station=lab:FindFirstChild(key)
        local prompt=station and station:FindFirstChild("Interact")
        if not prompt then continue end
        local range=if P.crops[key] then 7 else 10
        ranges[prompt]=range
        local distance=(root.Position-station.Position).Magnitude
        if prompt.Enabled and distance<=range and distance<best then
            nearest=prompt;best=distance
        end
    end
    for prompt,range in ranges do
        local desired=if nearest and nearest~=prompt then 0 else range
        if prompt.MaxActivationDistance~=desired then prompt.MaxActivationDistance=desired end
    end
end
-- Local pool, no replicated physics or interaction targets.
local effects={}
local current,count=0,0
local grade=Instance.new("ColorCorrectionEffect")
grade.Name="EventSky";grade.Parent=light
local function animateEvent(now,cam)
    local id=if player:GetAttribute("MFParticles")==false then 0 else map:GetAttribute("Event") or 0
    local tier=player:GetAttribute("MFQuality") or 2
    local budgetSize=if tier==1 then 8 elseif tier==2 then 16 else 24
    if id~=current or count~=budgetSize then
        for _,obj in effects do obj:Destroy() end
        table.clear(effects)
        current=id;count=budgetSize
        local spec=P.events[id]
        tween:Create(grade,TweenInfo.new(1.5),{
            TintColor=if spec then Color3.new(1,1,1):Lerp(spec.color,.19) else Color3.new(1,1,1),
            Brightness=if id==3 then -.065 elseif id==2 then -.038 else 0,
            Contrast=if spec then .055 else 0,
        }):Play()
        if spec then
            for i=1,count do
                local obj=cloud:Clone()
                obj:ClearAllChildren();obj.CastShadow=false
                obj.Name="FactoryEffect";obj.Material=Enum.Material.Neon
                obj.Color=if i%3==0 then spec.color:Lerp(Color3.new(1,1,1),.65) else spec.color
                obj.Size=if id==1 then Vector3.one*(.3+i%4*.2) elseif id==2 then Vector3.new(.27,.27,8) else Vector3.one
                obj.Parent=workspace
                effects[i]=obj
            end
        end
    end
    local focus=cam.Focus.Position
    local center=Vector3.new(math.round(focus.X/60)*60,0,math.round(focus.Z/60)*60)
    for i,obj in effects do
        local t=(now*.45+i*.618)%1
        local x,z=i*37%120-60,i*71%120-60
        if id==1 then
            obj.CFrame=CFrame.new(center+Vector3.new(38*math.sign(x)+t*x*.46,3+140*t*(1-t),z))*CFrame.Angles(t*7,i,t*5)
        elseif id==2 then
            local at=center+Vector3.new(x+32*t,76-65*t,z)
            obj.CFrame=CFrame.lookAt(at,at+Vector3.new(32,-65,0))
        else
            local cycle=math.floor(now/4)
            local branch=math.floor((i-1)/8)
            local step=(i-1)%8
            local function point(n)
                return center+Vector3.new((cycle*31+branch*43)%90-45+math.sin(n*4+cycle)*4,68-7*n,(cycle*23+branch*61)%104-52+math.cos(n*2)*3)
            end
            local a,b=point(step),point(step+1)
            obj.Size=Vector3.new(.31,.31,(a-b).Magnitude+.15)
            obj.CFrame=CFrame.lookAt((a+b)*.5,b)
            t=math.clamp((now%4-branch*.85)/.77,0,1)
        end
        obj.Transparency=1-.85*math.sin(t*math.pi)
    end
end
local elapsed,details=0,0
Run.Heartbeat:Connect(function(dt)
    details+=dt
    if details>=.25 then details=0;updateDetails() end
    elapsed+=dt;if elapsed<.05 then return end;elapsed%=.05
    local cam=workspace.CurrentCamera;if not cam then return end
    nearestStation()
    local now=workspace:GetServerTimeNow()
    animateEvent(now,cam)
    local tier=player:GetAttribute("MFQuality") or 2
    local show=player:GetAttribute("MFParticles")~=false
    local rate=if tier==1 then 28 elseif tier==2 then 70 else 110
    if rain.Rate~=rate then rain.Rate=rate end
    if not show and rain.Enabled then rain:Clear() end
    rain.Enabled=show and P.rain(math.floor(now))
    if rain.Enabled then cloud.Position=cam.CFrame.Position+Vector3.new(0,21,0) end
    if (cam.CFrame.Position-Vector3.new(-45,4,0)).Magnitude<85 then
        for obj,cf in poses do
            local bob=.13*math.sin(now*2.7)
            if obj.Name=="Glove" and cf.X>-45 then bob+=math.max(0,math.sin(now*1.2))*(1+.42*math.sin(now*8)) end
            obj.CFrame=cf+Vector3.new(0,bob,0)
        end
    end
    for berry,record in berries do
        if (berry.Position-cam.CFrame.Position).Magnitude<85 then
            local left=(record.bed:GetAttribute("ReadyAt") or 0)-now
            if left>(record.left or 0) then record.duration=if left<=15 then 15 else 30 end
            record.left=left
            local scale=math.clamp(1-left/(record.duration or 30),.08,1)
            if scale~=record.scale then
                record.scale=scale;berry.Size=record.size*scale
                berry.Transparency=if left>28 then 1 else 0
            end
        end
    end
    for model,record in plants do
        local bed=model.Parent and model.Parent:FindFirstChild(model:GetAttribute("Crop"))
        if bed and (bed.Position-cam.CFrame.Position).Magnitude<(if tier==1 then 65 else 125) then
            local left=(bed:GetAttribute("ReadyAt") or 0)-now
            local duration=P.crops[bed.Name].seconds or P.growTime
            if left>(record.left or 0) then record.duration=if left<=duration/2 then duration/2 else duration end
            record.left=left
            local progress=math.clamp(1-left/(record.duration or duration),.14,1)
            if progress~=record.progress then
                record.progress=progress;model:ScaleTo(record.scale*progress)
            end
            local prompt=bed:FindFirstChild("Interact")
            if prompt then
                local text=if left>0 then "Crece · "..math.ceil(left).." s" else "Cosechar"
                if prompt.ActionText~=text then prompt.ActionText=text end
            end
        end
    end
end)
