local P=require(game.ReplicatedStorage:WaitForChild("MutantFactoryShared"):WaitForChild("Progression"))
local Run=game:GetService("RunService")
local map=workspace:WaitForChild("MutantFactoryMap")
local stand=map:WaitForChild("Brote")
local poses,plants={},{}
local function register(o)
    if o.Parent==stand and o:IsA("BasePart") and table.find({"Glove","Leaf","Head","Eye","Visor"},o.Name) then
        poses[o]=o.CFrame
    elseif o:IsA("Model") and o:GetAttribute("Crop") then
        plants[o]={scale=o:GetScale(),progress=1}
    end
end
map.DescendantAdded:Connect(register)
map.DescendantRemoving:Connect(function(o) poses[o]=nil;plants[o]=nil end)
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
local current=0
local function animateEvent(now,cam)
    local id=map:GetAttribute("Event") or 0
    if id~=current then
        for _,obj in effects do obj:Destroy() end
        table.clear(effects)
        current=id
        if P.events[id] then
            for i=1,18 do
                local obj=cloud:Clone()
                obj:ClearAllChildren()
                obj.Name="FactoryEffect"
                obj.Material=Enum.Material.Neon
                obj.Color=P.events[id].color
                obj.Size=if id==1 then Vector3.one*.43 elseif id==2 then Vector3.new(.17,.17,5) else Vector3.new(.2,.2,3)
                obj.Parent=workspace
                effects[i]=obj
            end
        end
    end
    for i,obj in effects do
        local t=(now*.45+i*.618)%1
        local x=math.floor(cam.Focus.X/100+.5)*100+(i*37%100)-50
        local z=if i%2==0 then 18 else -18
        if id==1 then
            obj.CFrame=CFrame.new(x,1+52*t*(1-t),z*(1+t*.35))*CFrame.Angles(t*7,i,t*5)
        elseif id==2 then
            obj.CFrame=CFrame.new(x+20*t,60-52*t,z*1.6)*CFrame.Angles(1.2,1.57,0)
        else
            local phase=(now*.5)%1
            local angle=math.pi*i/9
            obj.CFrame=CFrame.new(45,4+phase*4,0)*CFrame.Angles(0,angle,0)*CFrame.new(6+phase*22,0,0)
            t=phase
        end
        obj.Transparency=1-.85*math.sin(t*math.pi)
    end
end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
    elapsed+=dt;if elapsed<.05 then return end;elapsed=0
    local cam=workspace.CurrentCamera;if not cam then return end
    nearestStation()
    local now=workspace:GetServerTimeNow()
    animateEvent(now,cam)
    rain.Enabled=P.rain(math.floor(now))
    if rain.Enabled then cloud.Position=cam.CFrame.Position+Vector3.new(0,21,0) end
    if (cam.CFrame.Position-Vector3.new(-45,4,0)).Magnitude<85 then
        for obj,cf in poses do
            local bob=.13*math.sin(now*2.7)
            if obj.Name=="Glove" and cf.X>-45 then bob+=math.max(0,math.sin(now*1.2))*(1+.42*math.sin(now*8)) end
            obj.CFrame=cf+Vector3.new(0,bob,0)
        end
    end
    for model,record in plants do
        local bed=model.Parent and model.Parent:FindFirstChild(model:GetAttribute("Crop"))
        if bed then
            local left=(bed:GetAttribute("ReadyAt") or 0)-now
            local progress=math.clamp(1-left/(P.crops[bed.Name].seconds or P.growTime),.14,1)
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
