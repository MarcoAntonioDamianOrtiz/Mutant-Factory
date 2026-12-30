local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local V={}
local tween=game:GetService("TweenService")
local player=game.Players.LocalPlayer
local function shape(index)
    local model=Instance.new("Model")
    local palette,blocks=unpack(require(script.Parent.ForgeData)[index])
    for _,b in blocks do
        local x,y,z,w,h,d,c,k,angle=unpack(b)
        local part=Instance.new("Part")
        part.Material=if c==2 then Enum.Material.Neon else Enum.Material.Metal
        part.Color=Color3.fromHex(string.format("%06x",palette[c+1]))
        part.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(angle))
        part.Size=Vector3.new(w,h,d)
        if k==1 then part.Shape=Enum.PartType.Ball
        elseif k==2 then
            part.Shape=Enum.PartType.Cylinder;part.Size=Vector3.new(h,w,d)
            part.CFrame*=CFrame.Angles(0,0,math.pi/2)
        end
        part.CanQuery=false;part.CanTouch=false;part.CanCollide=false;part.Anchored=true;part.Massless=true
        part.Parent=model
        if not model.PrimaryPart then model.PrimaryPart=part end
    end
    return model
end

local function strike(char,i)
    local joints={}
    for _,j in char:GetDescendants() do
        if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then joints[j.Name:gsub(" ","")]=j end
    end
    local run=game.RunService
    local saved={}
    local function restore()
        for j,cf in saved do if j.Parent then j.Transform=cf end end
        table.clear(saved)
    end
    local before=run.PreAnimation:Connect(restore)
    local function pose(key,x,y,z)
        local j=joints[key]
        if j and j.Parent then
            saved[j]=j.Transform
            j.Transform*=CFrame.Angles(x,y,z)
        end
    end
    local elapsed=0
    local step
    step=run.PreSimulation:Connect(function(dt)
        elapsed+=dt
        local t=math.min(1,elapsed/(if i==5 then .74 else .46))
        if t>=1 or not char.Parent then restore();before:Disconnect();step:Disconnect();return end
        local prep=math.sin(math.pi*math.min(t/.43,1))
        local force=math.sin(math.pi*math.clamp((t-.22)/.78,0,1))^.65
        local twist=.51*prep-.67*force
        local arm=if i<6 then 1.62*force-.54*prep else 1.43*force+.33*prep
        pose("Waist",-.16*prep+.19*force,twist,0)
        pose("RootJoint",.1*prep,0,-twist*.6)
        pose("Neck",-.1*force,-twist*.52,0)
        if char:FindFirstChild("Torso") then
            pose("RightShoulder",0,0,arm);pose("LeftShoulder",0,0,-.52*prep)
        else
            pose("RightShoulder",arm,.15*force,.14*prep)
            pose("RightElbow",1.28*prep,0,0);pose("LeftShoulder",.68*prep-.4*force,0,-.25*force)
            pose("LeftElbow",.69*force,0,0)
            pose("LeftHip",.23*force,0,0);pose("RightHip",-.21*force,0,0)
        end
    end)
end

local function impactAudio(r,i)
    local s=Instance.new("Sound")
    s.SoundId="rbxassetid://83139173575724";s.Volume=.68
    s.SoundGroup=game.SoundService:FindFirstChild("MFWorkshop")
    s.RollOffMaxDistance=65;s.Parent=r
    local function play()
        if not s.Parent then return end
        s.TimePosition=2*(i-1);s:Play()
        game.Debris:AddItem(s,1.78)
    end
    if s.IsLoaded then play() else s.Loaded:Once(play) end
    game.Debris:AddItem(s,6)
end

local function burst(r,i,color)
    local function shard(cf,size,goal,duration,tint)
        local p=Instance.new("Part")
        p.Name="ForgeFX";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
        p.CFrame=cf;p.Size=size;p.Material=Enum.Material.Neon;p.Color=tint;p.Parent=workspace
        tween:Create(p,TweenInfo.new(duration),{CFrame=goal,Transparency=1}):Play()
        game.Debris:AddItem(p,duration+.02)
    end
    if i==3 then
        task.spawn(function()
            for _=1,12 do
                if not r.Parent then break end
                local a=r.Position+Vector3.new(0,2.6,0)
                for step=1,5 do
                    local b=r.Position+Vector3.new(math.random(-14,14)*.1,2.6-step,math.random(-14,14)*.1)
                    local cf=CFrame.lookAt((a+b)/2,b)
                    shard(cf,Vector3.new(.085,.085,(b-a).Magnitude),cf,.17,color);a=b
                end
                task.wait(.15)
            end
        end)
    elseif i==6 then
        for j=1,9 do
            local cf=r.CFrame*CFrame.Angles(0,j*.698,0)*CFrame.new(0,-1.1,1.22)*CFrame.Angles(.23,0,.18)
            shard(cf,Vector3.new(.48,2+j%3,.48),cf*CFrame.new(0,.65,0),4,color)
        end
    elseif i==5 or i==7 then
        for j=1,20 do
            local far=r.CFrame*CFrame.Angles(0,j*math.pi/10,0)*CFrame.new(0,0,if i==5 then 12 else 6)
            local near=far*CFrame.new(0,0,if i==5 then -11 else -5)
            shard(if i==5 then near else far,Vector3.new(.22,.12,1.8),if i==5 then far else near,.48,color)
        end
    end
end

function V.sound(parent,name,pitch,volume)
    local s=Instance.new("Sound",parent);s.SoundId="rbxasset://sounds/"..name
    s.SoundGroup=game.SoundService:FindFirstChild("MFWorkshop");s.Volume=volume;s.PlaybackSpeed=pitch
    s.RollOffMaxDistance=60;s:Play();game.Debris:AddItem(s,4)
end
function V.mount(p)
    local char=p.Character
    if not char then return end
    local old=char:FindFirstChild("MFGlove")
    if old then old:Destroy() end
    local hand=char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    if not hand or not p:GetAttribute("RaidRole") then return end
    local m=shape(p:GetAttribute("MFGear") or 1)
    m.Name="MFGlove";m:ScaleTo(.76)
    m:PivotTo(hand.CFrame*CFrame.new(0,-hand.Size.Y*.36,0))
    for _,part in m:GetChildren() do
        local w=Instance.new("WeldConstraint",part);w.Part0=hand;w.Part1=part;part.Anchored=false
    end
    m.Parent=char
end
-- Pistas propias para R15. En R6 mezclamos las pistas del Animate del avatar.
local clips={84723593036127,93941245924545,72122515972779,130135428381030}
local tracks=setmetatable({},{__mode="k"})
local function playRig(char,index)
    local h=char and char:FindFirstChildOfClass("Humanoid")
    local animator=h and h:FindFirstChildOfClass("Animator")
    if not animator then return false end
    local ok,result=pcall(function()
        local set=tracks[animator] or {};tracks[animator]=set
        if not set[index] then
            local clip=Instance.new("Animation")
            if h.RigType==Enum.HumanoidRigType.R15 then
                clip.AnimationId="rbxassetid://"..clips[index]
            else
                local animate=char:FindFirstChild("Animate")
                local folder=animate and animate:FindFirstChild(({"toolslash","toollunge","toolnone","fall"})[index])
                local original=folder and folder:FindFirstChildOfClass("Animation")
                if not original then return false end
                clip.AnimationId=original.AnimationId
            end
            local track=animator:LoadAnimation(clip);track.Priority=Enum.AnimationPriority.Action2
            track.Looped=false;set[index]=track
        end
        local track=set[index]
        track:Play(.06,.88,math.max(1,track.Length/(if index==2 then .85 else .65)))
        task.delay(if index==2 then .85 else .7,function() if track.IsPlaying then track:Stop(.12) end end)
        return track.Length>0
    end)
    return ok and result
end
local function flash(at)
    local camera=workspace.CurrentCamera
    if not camera or (camera.CFrame.Position-at).Magnitude>50 or player:GetAttribute("MFParticles")==false then return end
    local gui=Instance.new("ScreenGui",player.PlayerGui);gui.IgnoreGuiInset=true;gui.DisplayOrder=40
    local f=Instance.new("Frame",gui);f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=Color3.new(1,1,1)
    tween:Create(f,TweenInfo.new(.3),{BackgroundTransparency=1}):Play();game.Debris:AddItem(gui,.35)
    local timeLeft=1
    local rng=Random.new()
    local key="MFShock"..game.HttpService:GenerateGUID(false)
    game.RunService:BindToRenderStep(key,Enum.RenderPriority.Camera.Value+1,function(dt)
        timeLeft-=dt
        if timeLeft<=0 then game.RunService:UnbindFromRenderStep(key);return end
        camera.CFrame*=CFrame.new(rng:NextUnitVector()*.5*timeLeft)
    end)
end
function V.effect(kind,d)
    if kind=="strike" then
        local char=d.attacker and d.attacker.Character
        if char and not playRig(char,if d.index>5 then 3 elseif d.upper then 2 else 1) then strike(char,d.index) end
        return
    end
    if kind~="impact" then return end
    local char=d.victim and d.victim.Character
    local r=char and char:FindFirstChild("HumanoidRootPart")
    if not r then return end
    local i=d.index
    playRig(char,4)
    if i==5 then flash(d.point) end
    impactAudio(r,i)
    local duration=({.4,.4,2,4,1.2,3,.6})[i]*(d.scale or 1)
    local color=({Color3.new(1,1,1),Color3.fromRGB(205,220,236),Color3.fromRGB(43,147,255),Color3.fromRGB(255,89,21),Color3.fromRGB(175,255,34),Color3.fromRGB(80,221,255),Color3.fromRGB(184,72,255)})[i]
    if i==2 and d.victim==player then
        local h=char:FindFirstChildOfClass("Humanoid")
        if h then
            local before=h.CameraOffset
            task.spawn(function()
                for n=1,9 do h.CameraOffset=before+Vector3.new(.15*(-1)^n,.07,0);task.wait(.04) end
                h.CameraOffset=before
            end)
        end
    end
    local glow=Instance.new("Highlight",char);glow.FillColor=color;glow.OutlineColor=color
    glow.DepthMode=Enum.HighlightDepthMode.Occluded;glow.FillTransparency=if i==6 then .16 else .5
    game.Debris:AddItem(glow,duration)
    if player:GetAttribute("MFParticles")==false then return end
    burst(r,i,color)
    if i==4 then
        local a=Instance.new("Attachment",r);a.Position=Vector3.new(0,1,0)
        local b=Instance.new("Attachment",r);b.Position=Vector3.new(0,-1,0)
        local trail=Instance.new("Trail",r);trail.Attachment0=a;trail.Attachment1=b
        trail.Color=ColorSequence.new(Color3.fromRGB(255,232,60),color)
        trail.Transparency=NumberSequence.new(.1,1);trail.Lifetime=.43;trail.LightEmission=1
        for _,obj in {a,b,trail} do game.Debris:AddItem(obj,4) end
    end
    if i==4 then local fire=Instance.new("Fire",r);fire.Size=5;fire.Heat=4;game.Debris:AddItem(fire,4) end
    local fx=Instance.new("ParticleEmitter",r)
    fx.Texture="rbxasset://textures/particles/"..(if i==4 then "fire_main.dds" elseif i==5 then "smoke_main.dds" else "sparkles_main.dds")
    fx.Color=ColorSequence.new(color);fx.LightEmission=1;fx.Rate=32;fx.Speed=NumberRange.new(2,6)
    fx.Lifetime=NumberRange.new(.2,.6);fx.Size=NumberSequence.new(.4,0);fx.SpreadAngle=Vector2.new(180,180)
    fx:Emit(if i==5 then 65 else 15);game.Debris:AddItem(fx,duration)
end
return V
