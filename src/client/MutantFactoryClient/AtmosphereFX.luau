-- 2. Emisores en Workspace. Cada cliente cubre su zona y respeta su calidad gráfica.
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
