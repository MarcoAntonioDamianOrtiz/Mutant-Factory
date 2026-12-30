local Scene={}
local tween=game.TweenService
local debris=game.Debris
local neon=Enum.Material.Neon
local function part(parent,name,cf,size,color,material)
    local p=Instance.new("Part")
    p.Anchored=true;p.CanTouch=false;p.CanQuery=false;p.CanCollide=false
    p.Name=name;p.CFrame=cf;p.Size=size;p.Color=color;p.Material=material or neon;p.Parent=parent
    return p
end
local function lamp(parent,c,range,brightness)
    local l=Instance.new("PointLight",parent);l.Brightness=brightness;l.Color=c;l.Range=range
    return l
end
local function motes(p,c,rate,texture)
    local fx=Instance.new("ParticleEmitter",p)
    fx.Texture="rbxasset://textures/particles/"..(texture or "sparkles_main.dds")
    fx.Color=ColorSequence.new(c,Color3.new(1,1,.6));fx.Rate=rate;fx.LightEmission=.8
    fx.Transparency=NumberSequence.new(.3,1);fx.Lifetime=NumberRange.new(.6,1.2)
    fx.Speed=NumberRange.new(.5,1.8);fx.Size=NumberSequence.new(.22,0)
    fx.SpreadAngle=Vector2.new(20,20)
    return fx
end
local function hum(parent,speed,volume)
    local s=Instance.new("Sound",parent);s.Name="Hum";s.SoundId="rbxassetid://75009428762679"
    s.PlaybackSpeed=speed;s.Looped=true;s.Volume=volume;s.RollOffMinDistance=2;s.RollOffMaxDistance=15
    return s
end
local function sign(o,t,c,y)
    local g=Instance.new("BillboardGui",o);g.Size=UDim2.fromOffset(152,44);g.MaxDistance=19;g.StudsOffsetWorldSpace=Vector3.new(0,y,0)
    local l=Instance.new("TextLabel",g);l.Size=UDim2.fromScale(1,1);l.Text=t;l.TextWrapped=true
    l.TextColor3=c;l.TextSize=14;l.TextStrokeTransparency=.15;l.Font=Enum.Font.GothamBold;l.BackgroundTransparency=1
    return g
end
function Scene.nuclear(at)
    local tint=Color3.fromRGB(255,255,163)
    local anchor=part(workspace,"Radiance",CFrame.new(at),Vector3.one,tint)
    anchor.Transparency=1;debris:AddItem(anchor,2.5)
    local light=lamp(anchor,Color3.new(1,1,1),50,20);debris:AddItem(light,.1)
    local wave=part(anchor,"Shock",anchor.CFrame,Vector3.one*2,tint,Enum.Material.ForceField)
    wave.Shape=Enum.PartType.Ball
    tween:Create(wave,TweenInfo.new(.8),{Size=Vector3.one*40,Transparency=.8}):Play()
    debris:AddItem(wave,.82)
    local fx=motes(anchor,Color3.fromRGB(177,255,48),60,"smoke_main.dds")
    fx.Speed=NumberRange.new(4,11);fx.Size=NumberSequence.new(1,7);fx.Lifetime=NumberRange.new(1.3,2)
    fx.SpreadAngle=Vector2.new(62,62)
    task.delay(.44,function()
        fx.Enabled=false
        local residual=hum(anchor,.45,.55);residual.RollOffMaxDistance=52;residual:Play()
        tween:Create(residual,TweenInfo.new(1),{Volume=0}):Play()
    end)
end
function Scene.gate(key,n)
    local gold=n==3
    local color=if gold then Color3.fromRGB(255,174,40) else Color3.fromRGB(177,81,255)
    key.Transparency=1;key:SetAttribute("Finish",nil)
    local base=key.CFrame*CFrame.new(0,1.82,0)
    for _,x in {-2.45,2.45} do
        local post=part(key,"Post",base*CFrame.new(x,0,0),Vector3.new(.4,6,.52),color)
        lamp(post,color,7,1.1)
    end
    part(key,"Top",base*CFrame.new(0,3,0),Vector3.new(5.3,.38,.55),color)
    local panel=part(key,"Barrier",base,Vector3.new(4.6,5.9,.24),color,Enum.Material.ForceField)
    panel.Transparency=.37
    local fx=motes(panel,color,9,if gold then "fire_main.dds" else "sparkles_main.dds");fx.Name="Energy"
    hum(key,if gold then .55 else .42,.12)
    key:SetAttribute("Tier",n);panel:SetAttribute("Closed",base)
    game.CollectionService:AddTag(key,"MFGate")
end
function Scene.open(key,open)
    local panel=key:FindFirstChild("Barrier")
    if not panel or key:GetAttribute("Open")==open then return end
    local previous=key:GetAttribute("Open")
    key:SetAttribute("Open",open)
    local closed=panel:GetAttribute("Closed")
    local target=if open then closed*CFrame.new(-2.3,0,0)*CFrame.Angles(0,math.pi/2,0)*CFrame.new(2.3,0,0) else closed
    panel.Energy.Enabled=not open
    if open and previous==false and key:IsDescendantOf(workspace) then
        tween:Create(panel,TweenInfo.new(1,Enum.EasingStyle.Quart),{CFrame=target}):Play()
        local light=lamp(key,panel.Color,14,7)
        tween:Create(light,TweenInfo.new(.9),{Brightness=0}):Play();debris:AddItem(light,1)
        panel.Energy:Emit(38)
        debris:AddItem(sign(key,"¡Piso "..key:GetAttribute("Tier").." desbloqueado!",panel.Color,5),4)
        for i,pitch in {.75,1,1.5} do task.delay(i*.115,function()
            local s=Instance.new("Sound",key);s.SoundId="rbxasset://sounds/volume_slider.ogg";s.PlaybackSpeed=pitch;s.RollOffMaxDistance=24;s:Play();debris:AddItem(s,2)
        end) end
    else panel.CFrame=target end
end
-- El soporte no altera la propiedad ni la física de la pieza original.
function Scene.display(parent,cf,kind,info,tier)
    local color=tier.color
    local dark=Color3.fromRGB(24,39,57)
    local function disc(y,r,h,mat,c)
        local p=part(parent,"Plinth",cf*CFrame.new(0,y,0)*CFrame.Angles(0,0,math.pi/2),Vector3.new(h,r,r),c,mat)
        p.Shape=Enum.PartType.Cylinder;return p
    end
    local offset=1
    if kind==1 then
        disc(0,6,.12,neon,color);disc(.08,5.86,.1,Enum.Material.Slate,dark);disc(.38,4,.5,neon,color)
    elseif kind==2 or kind==3 then
        local count=if kind==2 then 3 else 6
        for j=1,count do
            local a=cf*CFrame.Angles(0,j*math.pi*2/count,0)
            local width=4*math.sin(math.pi/count)
            for k=0,3 do
                part(parent,"Edge",a*CFrame.new(0,.12+.17*k,2*math.cos(math.pi/count)*(1-.09*k)),Vector3.new(width*(1-.09*k),.17,.23),if k==3 then color else dark,if k==3 then neon else Enum.Material.Metal)
            end
        end
        if kind==2 then
            local crystal=part(parent,"Prism",cf*CFrame.new(0,1,0)*CFrame.Angles(.77,0,.77),Vector3.one*1.2,color,Enum.Material.Glass)
            crystal.Transparency=.28;offset=1.9
        end
    elseif kind==4 then offset=1.55
    else
        part(parent,"Back",cf*CFrame.new(0,1.7,1.2),Vector3.new(4.6,3.8,.18),dark,Enum.Material.Slate)
        for _,x in {-1,1} do
            part(parent,"Border",cf*CFrame.new(2.25*x,1.7,1),Vector3.new(.1,3.9,.22),color)
            local edge=part(parent,"Border",cf*CFrame.new(0,1.7+1.9*x,1),Vector3.new(4.6,.1,.22),color)
            if x==1 then local l=Instance.new("SurfaceLight",edge);l.Face=Enum.NormalId.Bottom;l.Color=color;l.Range=6;l.Brightness=2 end
        end
    end
    local origin=part(parent,"Glow",cf*CFrame.new(0,offset-.15,0),Vector3.new(2,.1,2),color)
    origin.Transparency=1;lamp(origin,color,6,2)
    motes(origin,color,info.tier+kind,if info.tier>=6 then "fire_main.dds" elseif info.tier<=2 then "smoke_main.dds" else nil)
    local tone=hum(origin,.47+.09*kind,.038);tone:Play()
    sign(origin,info.name.."\n"..tier.name,color,2.9)
    return offset
end
return Scene
