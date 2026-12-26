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
local tracked={}
local function track(model)
    if not model:IsA("Model") then return end
    tracked[model]={modules={},phase=(model:GetAttribute("OwnerUserId") or 0)%7}
end
for _,model in CollectionService:GetTagged("MFAnimatedCreature") do track(model) end
CollectionService:GetInstanceAddedSignal("MFAnimatedCreature"):Connect(track)
CollectionService:GetInstanceRemovedSignal("MFAnimatedCreature"):Connect(function(model) tracked[model]=nil end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    local tier=game.Players.LocalPlayer:GetAttribute("MFQuality") or 2
    elapsed+=dt;if elapsed<1/(if tier==1 then 18 elseif tier==2 then 30 else 60) then return end;elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    local now=workspace:GetServerTimeNow()
    for model,record in tracked do
        if not model:IsDescendantOf(workspace) then tracked[model]=nil;continue end
        local root=model.PrimaryPart
        if root and (camera.CFrame.Position-root.Position).Magnitude<(if tier==1 then 50 elseif tier==2 then 90 else 130) then
            local t=now+record.phase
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
                    local reaction=if slot==1 then CFrame.Angles(.38*nod,0,.09*wave) elseif slot==4 then CFrame.Angles(-.45*hop,0,0) else CFrame.identity
                    module:PivotTo((cached.pivot+Vector3.new(0,.48*hop+lift+bounce*.85,0))*pose*reaction*CFrame.Angles(0,if slot==1 then sway else 0,bounce*.14)*CFrame.Angles(0,if slot==4 then unfurl elseif slot==1 then -unfurl*.45 else 0,0))
                end
            end
        elseif record.modules[1] then
            for _,cached in record.modules do if cached.instance.Parent then cached.instance:PivotTo(cached.pivot) end end
            record.modules={}
        end
    end
end)
