local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local V={}
local tween=game:GetService("TweenService")
local player=game.Players.LocalPlayer
local function shape(index)
    local m=Instance.new("Model")
    local tone=C.tiers[G.gear[index][3]].color
    local dark=Color3.fromRGB(24,35,57)
    local function block(x,y,z,w,h,d,color,lit)
        local p=Instance.new("Part")
        p.Size=Vector3.new(w,h,d);p.CFrame=CFrame.new(x,y,z);p.Color=color
        p.Material=if lit then Enum.Material.Neon else Enum.Material.Metal
        p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.Parent=m
        return p
    end
    local base=block(0,0,0,1.05,.75,.96,dark)
    m.PrimaryPart=base
    if index<6 then
        block(0,.34,0,1.17,.22,1.1,tone,true)
        block(0,-.45,0,1.25,.83,1.08,tone)
        for i=-1.5,1.5 do
            block(i*.31,-.78,-.46,.27,.51,.39,dark)
            block(i*.31,-.86,-.68,.21,.21,.08,tone,true)
        end
        block(-.65,-.44,-.34,.37,.71,.5,dark)
        local gem=block(0,-.38,.57,.48,.48,.12,dark)
        gem.CFrame*=CFrame.Angles(0,0,.785)
        block(0,-.38,.66,.2,.2,.08,tone,true)
    else
        block(0,.4,-.82,1.17,1.06,2.6,dark)
        block(0,1,-.9,.4,.22,1.62,tone,true)
        for j=1,3 do
            local s=if index==7 then .7+j*.33 else 1.1-j*.08
            local ring=block(0,.4,-1.35-j*.43,.24,s,s,tone,j~=2)
            ring.Shape=Enum.PartType.Cylinder;ring.CFrame*=CFrame.Angles(0,math.pi/2,0)
        end
    end
    return m
end
function V.preview(v,i)
    local m=shape(i);m.Parent=v
    local cam=Instance.new("Camera",v)
    local cf,size=m:GetBoundingBox()
    cam.FieldOfView=35;cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(1,.48,if i<6 then 1.5 else -.52).Unit*size.Magnitude*1.45,cf.Position)
    v.Ambient=Color3.fromRGB(195,200,220);v.CurrentCamera=cam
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
function V.effect(kind,d)
    if kind=="strike" then
        local char=d.attacker and d.attacker.Character
        local joint=char and (char:FindFirstChild("RightShoulder",true) or char:FindFirstChild("Right Shoulder",true))
        if not joint or not joint:IsA("Motor6D") then return end
        local base=joint.C0
        local angle=if d.index<6 then 1.55 else 1.32
        local motion=if joint.Name=="Right Shoulder" then CFrame.Angles(0,0,angle) else CFrame.Angles(angle,0,0)
        tween:Create(joint,TweenInfo.new(.15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,true),{C0=base*motion}):Play()
        V.sound(joint.Part1,"action_falling.ogg",2,.15)
        return
    end
    if kind~="impact" then return end
    local char=d.victim and d.victim.Character
    local r=char and char:FindFirstChild("HumanoidRootPart")
    if not r then return end
    local i=d.index
    local duration=({.4,.4,2,4,1.2,4,.6})[i]
    local color=({Color3.new(1,1,1),Color3.fromRGB(205,220,236),Color3.fromRGB(43,147,255),Color3.fromRGB(255,89,21),Color3.fromRGB(175,255,34),Color3.fromRGB(80,221,255),Color3.fromRGB(184,72,255)})[i]
    V.sound(r,if i==6 then "volume_slider.ogg" else "impact_water.mp3",if i==5 then .32 elseif i==6 then 2.5 else .9,.55)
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
    if i==4 then local fire=Instance.new("Fire",r);fire.Size=5;fire.Heat=4;game.Debris:AddItem(fire,4) end
    local fx=Instance.new("ParticleEmitter",r)
    fx.Color=ColorSequence.new(color);fx.LightEmission=1;fx.Rate=32;fx.Speed=NumberRange.new(2,6)
    fx.Lifetime=NumberRange.new(.2,.6);fx.Size=NumberSequence.new(.4,0);fx.SpreadAngle=Vector2.new(180,180)
    fx:Emit(if i==5 then 65 else 15);game.Debris:AddItem(fx,duration)
    if i==5 then
        local lamp=Instance.new("PointLight",r);lamp.Range=20;lamp.Brightness=4
        tween:Create(lamp,TweenInfo.new(.3),{Brightness=0}):Play();game.Debris:AddItem(lamp,.4)
        local wave=Instance.new("Part",workspace);wave.Shape=Enum.PartType.Ball;wave.Position=d.point
        wave.Anchored=true;wave.CanCollide=false;wave.CanQuery=false;wave.CanTouch=false
        wave.Color=color;wave.Material=Enum.Material.Neon;wave.Transparency=.55
        tween:Create(wave,TweenInfo.new(.65),{Size=Vector3.one*28,Transparency=1}):Play()
        game.Debris:AddItem(wave,.7)
    end
end
return V
