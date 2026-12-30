-- Mutant Factory 0.40.0 a 0.41.0. Pegar toda esta sección en la barra de comandos de Studio en modo edición.
assert(not game:GetService("RunService"):IsRunning(),"Detén la prueba primero")
local editor=game:GetService("ScriptEditorService")
local server=game.ServerScriptService.MutantFactoryServer
local shared=game.ReplicatedStorage.MutantFactoryShared
local client=game.StarterPlayer.StarterPlayerScripts.MutantFactoryClient
local queue={}
local function check(s)
    local n=0
    for i=1,#s do n=(n*31+s:byte(i))%2147483647 end
    return n
end
local function patch(folder,name,before,after,final,edits)
    local obj=folder:FindFirstChild(name)
    local src=if obj then editor:GetEditorSource(obj):gsub("\r\n","\n") else ""
    local mark=check(src)
    if mark==after or mark==final then return end
    assert(mark==before and (obj or before==0),"Versión distinta en "..name..". Revisa las secciones anteriores.")
    local result=src
    for _,op in edits do
        result=result:sub(1,op[1])..op[3]:sub(2)..result:sub(op[2]+1)
    end
    assert(check(result)==after,"Texto incompleto en "..name)
    table.insert(queue,function()
        if not obj then
            obj=Instance.new("ModuleScript");obj.Name=name;obj.Source=result;obj.Parent=folder
        else
            editor:UpdateSourceAsync(obj,function(now)
                assert(now:gsub("\r\n","\n")==src,"Cambio simultáneo en "..name)
                return result
            end)
        end
    end)
end
patch(client,"AtmosphereFX",0,737176564,737176564,{
{0,0,[====[X-- 2. Emisores en Workspace. Cada cliente cubre su zona y respeta su calidad gráfica.
local players=game:GetService("Players")
local player=players.LocalPlayer
local run=game:GetService("RunService")
local tween=game:GetService("TweenService")
local sound=game:GetService("SoundService")
local v,rgb=Vector3.new,Color3.fromRGB
local function fade(obj,values,seconds)
    tween:Create(obj,TweenInfo.new(seconds or 1.2,Enum.EasingStyle.Sine),values):Play()
end
return function(map)
    local anchor=Instance.new("Part")
    anchor.Name="MFWeather";anchor.Anchored=true;anchor.Size=v(105,.1,105)
    anchor.Transparency=1;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.Parent=workspace
    local flash=Instance.new("PointLight",anchor)
    flash.Color=rgb(255,255,255);flash.Range=60;flash.Brightness=30;flash.Enabled=false
    local grade=Instance.new("ColorCorrectionEffect",game.Lighting)
    grade.Name="EventSky"
    local colors={rgb(255,85,30),rgb(186,143,255),rgb(129,164,200),rgb(76,255,171),rgb(236,231,255)}
    local loops={[1]=111203073589670,[3]=83018883969213,[5]=92417733430350}
    -- Cortinas de luz en degradado. Los extremos siguen el cielo del jugador.
    local bands={}
    for j=1,3 do
        local a=Instance.new("Attachment",anchor)
        local b=Instance.new("Attachment",anchor)
        a.Position=v(-88,49+j*4,-60+j*18);b.Position=v(88,45+j*6,-68+j*16)
        a.Axis=v(1,.7,0);b.Axis=v(1,.55,0)
        local beam=Instance.new("Beam",anchor)
        beam.Enabled=false;beam.Attachment0=a;beam.Attachment1=b
        beam.Color=ColorSequence.new(rgb(75,255,177),rgb(168,74,255))
        beam.Width0=13;beam.Width1=19;beam.Segments=36;beam.FaceCamera=true
        beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.33,.57),NumberSequenceKeypoint.new(.65,.75),NumberSequenceKeypoint.new(1,1)})
        beam.LightEmission=.7;bands[j]=beam
    end
    local active,emitter,noise
    local nextFlash=0
    local function switch(id)
        active=id;flash.Enabled=false
        for _,beam in bands do beam.Enabled=id==4 end
        if emitter then
            local old=emitter;old.Enabled=false
            task.delay(.65,function() old:Clear();old:Destroy() end)
            emitter=nil
        end
        if noise then
            local old=noise;fade(old,{Volume=0});task.delay(1.3,function() old:Destroy() end);noise=nil
        end
        fade(grade,{TintColor=Color3.new(1,1,1):Lerp(colors[id] or Color3.new(1,1,1),.19),
            Brightness=if id==3 then -.09 elseif id==5 then -.14 else 0,Contrast=if id==0 then 0 else .07})
        if loops[id] then
            noise=Instance.new("Sound")
            noise.Name="EventAudio";noise.Volume=0;noise.Looped=id~=3
            noise.SoundId="rbxassetid://"..loops[id];noise.SoundGroup=sound:FindFirstChild("MFWorkshop")
            noise.Parent=sound
            if noise.Looped then noise:Play() end
            fade(noise,{Volume=.42})
        end
        nextFlash=time()+math.random(20,40)/10
        if id==0 or id==2 then return end
        local p=Instance.new("ParticleEmitter")
        p.Name="Climate"..id;p.Enabled=false;p.LightEmission=0
        p.Texture= "rbxasset://textures/particles/sparkles_main.dds"
        p.Color=ColorSequence.new(colors[id],if id==4 then rgb(186,99,255) elseif id==1 then rgb(255,163,42) else colors[id])
        p.Size=NumberSequence.new(({1.65,1,.45,.55,.86})[id])
        p.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.1,.08),NumberSequenceKeypoint.new(.8,.23),NumberSequenceKeypoint.new(1,1)})
        p.EmissionDirection=if id<=3 then Enum.NormalId.Bottom else Enum.NormalId.Top
        p.Speed=NumberRange.new(({6,1,73,3,1.6})[id])
        -- El ciclo dura 180 s. Cada gota o estrella se recicla al salir del área visible.
        p.Lifetime=NumberRange.new(({8,1,.72,12,16})[id])
        if id==3 then
            p.Orientation=Enum.ParticleOrientation.VelocityParallel;p.Squash=NumberSequence.new(-.84)
        elseif id==5 then
            p.RotSpeed=NumberRange.new(-135,135);p.SpreadAngle=Vector2.new(55,55)
        end
        p.Parent=anchor;emitter=p
    end
    local function refresh() switch(map:GetAttribute("Weather") or 0) end
    map:GetAttributeChangedSignal("Weather"):Connect(refresh);refresh()
    run:BindToRenderStep("MFClimate",Enum.RenderPriority.Camera.Value+1,function()
        local cam=workspace.CurrentCamera
        if not cam or active==0 then return end
        local now=time()
        local pos=cam.Focus.Position
        anchor.CFrame=CFrame.new(pos.X,pos.Y+(if active<=3 then 30 else -4),pos.Z)*CFrame.Angles(0,if active==5 then now*.24 else 0,0)
        if emitter then
            local enabled=player:GetAttribute("MFParticles")~=false
            if not enabled and emitter.Enabled then emitter:Clear() end
            emitter.Enabled=enabled
            emitter.Rate=(if active==3 then 350 elseif active==1 then 76 else 46)*(if player:GetAttribute("MFQuality")==1 then .34 else 1)
        end
        if active==4 then
            for j,beam in bands do
                beam.CurveSize0=46+12*math.sin(now*.42+j)
                beam.CurveSize1=39+15*math.cos(now*.35+j)
            end
        end
        if active==1 and not game.GuiService.ReducedMotionEnabled then
            cam.CFrame*=CFrame.new(.055*math.noise(now*16,2),.07*math.noise(4,now*19),0)
        elseif active==3 and now>=nextFlash then
            nextFlash=now+math.random(20,40)/10
            flash.Enabled=not game.GuiService.ReducedMotionEnabled
            task.delay(.1,function() flash.Enabled=false end)
            task.delay(.38,function() if active==3 and noise then noise:Play() end end)
        end
    end)
end
]====]},
})
patch(client,"CreatureMotion",548752242,39835610,1170640109,{
{8363,8486,[====[X            ambient(playing)
]====]},
{7604,7604,[====[X    workspace.MutantFactoryMap:GetAttributeChangedSignal("Weather"):Connect(function() ambient(playing) end)
    ambient(false)
]====]},
{7166,7206,[====[Xsky.SoundGroup=audio;sky.Parent=service
local peak=loop("Cumbre",89578069360195,music,0)
local boreal=loop("Boreal",82500308124430,music,0)
local function ambient(onFloor)
    local aurora=workspace.MutantFactoryMap:GetAttribute("Weather")==4
    for _,pair in {{track,if aurora or onFloor then 0 else .32},{peak,if onFloor and not aurora then .35 else 0},{boreal,if aurora then .32 else 0}} do
        local clip,volume=pair[1],pair[2]
        if clip then
            if volume>0 and not clip.IsPlaying then clip:Play() end
            if volume==0 and clip~=track then
                task.delay(1.2,function() if clip.Volume<.001 then clip:Stop() end end)
            end
            game.TweenService:Create(clip,TweenInfo.new(1.1),{Volume=volume}):Play()
        end
    end
end
]====]},
})
patch(client,"FactoryHUD",1015087796,777285031,2768987,{
{40439,40598,[====[X    body.Clock.Text=(if e.live then "EN CURSO" else "PRÓXIMO").."   /   "..name.."   ·   "..countdown(e.remaining)
    body.Clock.TextColor3=weatherTint
]====]},
{40225,40352,[====[X    timer.Text=(if e.live then "● " else "")..(if climate>3 then name else spec.short).."  "..countdown(e.remaining)
    local weatherTint=if climate==4 then Color3.fromRGB(72,200,160) elseif climate==5 then Color3.fromRGB(113,91,180) else spec.color
    timer.BackgroundColor3=weatherTint
]====]},
{40194,40194,[====[X    local climate=if e.live then e.weather else e.nextWeather
    local name=Progress.weatherNames[climate] or spec.name
]====]},
})
patch(client,"GardenMotion",941115944,1517188062,1045807288,{
{12390,12440,[====[X    rain.Enabled=show and (map:GetAttribute("Weather") or 0)==0 and P.rain(math.floor(now))
]====]},
{10860,11702,[====[X        local at=center+Vector3.new(x+32*t,76-65*t,z)
        obj.CFrame=CFrame.lookAt(at,at+Vector3.new(32,-65,0))
]====]},
{10411,10532,[====[X                obj.Size=Vector3.new(.27,.27,8)
]====]},
{9806,10092,[====[X]====]},
{9390,9491,[====[X    local id=if player:GetAttribute("MFParticles")==false or map:GetAttribute("Weather")~=2 then 0 else 2
]====]},
{9262,9353,[====[Xrequire(script.Parent.AtmosphereFX)(map)
]====]},
})
patch(server,"Factory",1449311082,343183686,1353537161,{
{54628,54628,[====[X            weather(if event.live then event.weather else 0)
]====]},
{1605,1605,[====[Xlocal weather=require(script.Parent.Weather)(world.root)
]====]},
})
patch(server,"Weather",0,413443471,413443471,{
{0,0,[====[X-- 2. La rotación y los premios siguen el mismo reloj de Factory.
local light=game:GetService("Lighting")
local tween=game:GetService("TweenService")
local rgb=Color3.fromRGB
local palette={
    {rgb(146,41,30),rgb(255,72,24),18.65,0},
    {rgb(68,48,115),rgb(180,139,255),21,3700},
    {rgb(55,66,83),rgb(123,146,163),17.8,0},
    {rgb(67,49,133),rgb(69,255,175),20,2900},
    {rgb(16,15,37),rgb(62,59,110),23.8,5000},
}
return function(map)
    local air=light:FindFirstChildOfClass("Atmosphere")
    local sky=light:FindFirstChildOfClass("Sky")
    local cloud=workspace.Terrain:FindFirstChildOfClass("Clouds")
    local original={Ambient=light.Ambient,OutdoorAmbient=light.OutdoorAmbient,ClockTime=light.ClockTime}
    local haze={Color=air.Color,Decay=air.Decay,Density=air.Density,Haze=air.Haze}
    local cover={Color=cloud.Color,Cover=cloud.Cover}
    local stars=sky.StarCount
    local function blend(obj,data)
        tween:Create(obj,TweenInfo.new(2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),data):Play()
    end
    return function(id)
        if map:GetAttribute("Weather")==id then return end
        local spec=palette[id]
        blend(light,if spec then {Ambient=spec[1],OutdoorAmbient=spec[1]:Lerp(spec[2],.26),ClockTime=spec[3]} else original)
        blend(air,if spec then {Color=spec[2],Decay=spec[1],Density=if id==5 then .08 else .36,Haze=if id==3 then 3 else 1.6} else haze)
        blend(cloud,if spec then {Color=spec[1],Cover=if id==3 then .95 elseif id>=4 then .04 else .48} else cover)
        blend(sky,{StarCount=if spec then spec[4] else stars})
        map:SetAttribute("Weather",id)
    end
end
]====]},
})
patch(shared,"Progression",1832295662,1950234658,1950234658,{
{1108,1219,[====[X    return {weather=weather[slot%6+1],nextWeather=weather[(slot+1)%6+1],slot=slot,id=slot%3+1,live=live,nextId=(slot+1)%3+1,remaining=(if live then 180 else 600)-elapsed}
]====]},
{981,981,[====[X-- Aurora y Bucle alternan el ambiente sin mover los índices de los premios.
local weather={1,2,3,4,5,3}
P.weatherNames={"Erupción volcánica","Lluvia de meteoritos","Tormenta eléctrica","Aurora","Bucle"}
]====]},
})
for _,apply in queue do apply() end
print("Sección 2 · Eventos lista",#queue)
