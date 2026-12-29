local W=require(game.ReplicatedStorage.MutantFactoryShared.ReactorWheel)
local marketplace=game:GetService("MarketplaceService")
local player=game.Players.LocalPlayer
local action=game.ReplicatedStorage.MutantFactoryRemotes.Action
local prices={}
local UI={}
local function scene()
    local map=workspace:FindFirstChild("MutantFactoryMap")
    local wheel=map and map:FindFirstChild("Ruleta")
    local core=wheel and wheel:FindFirstChild("Core")
    if not core then return end
    local origin=core.CFrame*CFrame.Angles(0,-math.pi/2,0)*CFrame.new(0,0,1.22)
    local parts={}
    for _,piece in wheel:GetChildren() do
        if piece.Name=="Arc" or piece.Name=="Crystal" then
            local cf=piece:GetAttribute("Home") or piece.CFrame
            piece:SetAttribute("Home",cf)
            parts[piece]=origin:ToObjectSpace(cf)
        end
    end
    local fx=core:FindFirstChild("SpinFX") or Instance.new("ParticleEmitter")
    fx.Name="SpinFX";fx.Texture="rbxasset://textures/particles/sparkles_main.dds"
    fx.Rate=0;fx.LightEmission=1;fx.Lifetime=NumberRange.new(.4,.9);fx.Speed=NumberRange.new(6,13)
    fx.SpreadAngle=Vector2.new(180,180);fx.Size=NumberSequence.new(.65,0);fx.Parent=core
    return function(angle,tickAt,finish)
        local cf=origin*CFrame.Angles(0,0,math.rad(angle-30))
        for obj,relative in parts do if obj.Parent then obj.CFrame=cf*relative end end
        if tickAt and fx.Parent and player:GetAttribute("MFParticles")~=false then
            fx.Color=ColorSequence.new(W.items[finish or 1+math.floor(angle/60)%6][6])
            fx:Emit(if finish then 48 else 3)
        end
    end
end
local V=require(script.Parent.GearVisual)
local speedId=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog).extras.speed
local function sprinkle(panel,count)
    if player:GetAttribute("MFParticles")==false then return end
    for i=1,count do
        local flake=Instance.new("Frame",panel)
        flake.Size=UDim2.fromOffset(4,8);flake.Position=UDim2.fromScale(.19,.39)
        flake.BackgroundColor3=W.items[1+i%6][6];flake.BorderSizePixel=0;flake.ZIndex=7
        game.TweenService:Create(flake,TweenInfo.new(.58),{Position=UDim2.fromScale(.02+.35*math.random(),.08+.75*math.random()),Rotation=360*math.random(),BackgroundTransparency=1}):Play()
        game.Debris:AddItem(flake,.65)
    end
end
local pos=UDim2.fromScale
local function clock(n) return string.format("%02d:%02d:%02d",n//3600,n//60%60,n%60) end
function UI.draw(body,frame,stroke,emblem,line,control,colors,read,visible,partImage)
    local panel=frame(body,"Wheel",pos(.006,.147),pos(.988,.844),colors.bg)
    local back=frame(panel,"Orbit",pos(0,0),pos(.39,.78),colors.bg:Lerp(colors.teal,.065))
    local disc=frame(back,"Dial",pos(.5,.5),pos(.96,.96),colors.panel)
    disc.AnchorPoint=Vector2.new(.5,.5)
    Instance.new("UIAspectRatioConstraint",disc)
    disc:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
    stroke(disc,colors.teal,2)
    local pointer=line(back,"Pointer","▼",.43,0,.14,.13,colors.white,22)
    pointer.ZIndex=4
    local odds={}
    for i,item in W.items do
        local angle=math.rad(60*(i-1))
        local chip=frame(disc,"Prize"..i,pos(.5+.336*math.sin(angle),.5-.336*math.cos(angle)),pos(.247,.247),colors.bg:Lerp(item[6],.23))
        chip.AnchorPoint=Vector2.new(.5,.5)
        stroke(chip,item[6],2)
        if i>=5 then
            require(script.Parent.LockerView).badge(chip,if i==5 then 1 else 5,item[6],false)
            chip.Badge.Position=pos(.5,.5);chip.Badge.Size=pos(.86,.86)
        else emblem(chip,item[5],pos(.5,.5),pos(.86,.86)) end
        local row=frame(panel,"Odds"..i,pos(.405,.093+(i-1)*.097),pos(.591,.089),colors.bg:Lerp(item[6],.16))
        line(row,"Rarity",item[2],.008,.07,.24,.86,item[6],15)
        line(row,"Name",item[1],.255,.07,.43,.86,colors.white,16)
        odds[i]=line(row,"Chance","",.69,.07,.30,.86,item[6],17)
    end
    local head=line(panel,"Head","",.405,0,.59,.09,colors.teal,15)
    local hub=line(back,"Hub","",.27,.405,.46,.19,colors.white,18)
    hub.ZIndex=3
    local status=line(panel,"Status","",.002,.785,.39,.085,colors.white,16)
    local buy={}
    local function send(key) action:FireServer("wheelAction",key) end
    local roll=control(panel,"Roll","",.005,.878,.38,.115,colors.lime,function()
        if not panel:GetAttribute("Busy") and panel.Roll.Active then send("roll") end
    end)
    local hint=line(panel,"Hint","",.405,.68,.59,.087,colors.muted,14)
    local allowed=player:GetAttribute("MFCanRoll")==true
    for i,key in {"cash","spin","luck"} do
        if i>1 and not allowed then continue end
        local label=({"1.000 M","+1 giro","x2 · 3 min"})[i]
        local color=({colors.lime,colors.orange,Color3.fromRGB(204,161,255)})[i]
        local b=control(panel,key,label,.405+(i-1)*.2,.784,if allowed then .19 else .59,.21,color,function()
            if prices[key] then send(key) end
        end)
        buy[key]=b
        b.Active=false
        task.spawn(function()
            local ok,info=pcall(function() return marketplace:GetProductInfoAsync(W.products[key],Enum.InfoType.Product) end)
            if ok and info.IsForSale and info.PriceInRobux then prices[key]=info.PriceInRobux end
            if b.Parent then
                b.Text=label.."\n"..(if prices[key] then prices[key].." Robux" else "No disponible")
                b.Active=prices[key]~=nil
                if not b.Active then b.BackgroundColor3=colors.muted end
            end
        end)
    end
    local use=control(panel,"Use","",.405,.784,.19,.21,colors.teal,function() send("use") end)
    local speed=control(panel,"Speed","Velocidad",.405,.681,.59,.09,colors.teal,function()
        if read().speedTickets>0 then send("activateSpeed") elseif prices.speed then send("speed") end
    end)
    hint.Position=pos(.405,.586);hint.Size=pos(.59,.086)
    for i=1,6 do
        local row=panel["Odds"..i];row.Position=pos(.405,.084+(i-1)*.083);row.Size=pos(.591,.077)
    end
    task.spawn(function()
        local ok,info=pcall(marketplace.GetProductInfoAsync,marketplace,speedId,Enum.InfoType.Product)
        if ok and info.IsForSale then prices.speed=info.PriceInRobux end
    end)
    local function tickUI()
        local s=read()
        local now=math.floor(workspace:GetServerTimeNow())
        local fast=s.speedEnd-now
        speed.Active=s.speedTickets>0 or (prices.speed~=nil and fast<=0)
        speed.Text=if s.speedTickets>0 then "ACTIVAR VELOCIDAD x2 · 10 min" elseif fast>0 then "Velocidad x2 · "..clock(fast) elseif prices.speed then "Velocidad x2 · 10 min · "..prices.speed.." R$" else "Velocidad x2 · No disponible"
        local luck=math.max(0,s.luckUntil-now)
        local delay=math.max(0,s.nextSpin-now)
        local count=s.bonusSpins+(if allowed then s.paidSpins else 0)
        local busy=panel:GetAttribute("Busy")
        local full=#s.units>=s.capacity
        head.Text=if allowed then "PREMIOS     •     NORMAL  /  SUERTE x2" else "PREMIOS     •     PROBABILIDAD"
        for i,row in W.items do
            odds[i].Text=if allowed then row[3].."%  /  "..row[4].."%" else row[if luck>0 then 4 else 3].."%"
        end
        hub.Text=if luck>0 then "x2  "..clock(luck):sub(4) else "x1"
        status.Text=if busy then "Procesando giro…" elseif panel:GetAttribute("Won") then panel:GetAttribute("Won") elseif delay==0 then "Gratis cada 3 h" else "Gratis en "..clock(delay)
        roll.Text=if full then "ALMACÉN LLENO" elseif busy then "GIRANDO" elseif delay==0 then "GIRAR GRATIS" else "GIRAR  •  "..count
        roll.Active=not full and not busy and (delay==0 or count>0)
        roll.BackgroundColor3=if roll.Active then colors.lime else colors.muted
        hint.Text=if luck>0 then "x2 activo · Piezas personales, sin intercambio" elseif allowed then "x2: probabilidad de pieza del 10 al 20% · Sin giro incluido" else "Solo giros gratuitos · Piezas personales"
        use.Visible=allowed and s.doses>0
        if buy.luck then
            buy.luck.Visible=not use.Visible
            use.Position=buy.luck.Position
            use.Text="ACTIVAR x2\n"..s.doses.." dosis"
        end
    end
    tickUI()
    task.spawn(function() while panel.Parent and visible() do task.wait(.25);if panel.Parent then tickUI() end end end)
end
function UI.result(body,i,message,fast)
    local duration=if fast then 1.175 else 2.35
    local p=body:FindFirstChild("Wheel")
    local prize="Ganaste "..W.items[i][1]
    local rotate=scene()
    if not p then message(prize);return end
    p:SetAttribute("Busy",true)
    local disc=p.Orbit.Dial
    local start=disc:GetAttribute("Angle") or 0
    local target=(-(i-1)*60)%360
    disc:SetAttribute("Angle",target)
    local degrees=1080+(target-start)%360
    local chips={}
    for j=1,6 do chips[j]=disc["Prize"..j] end
    task.spawn(function()
        local t,last=0,-1
        repeat
            t=math.min(1,t+game.RunService.RenderStepped:Wait()/duration)
            local angle=start+degrees*game.TweenService:GetValue(t,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
            local tickIndex=math.floor(angle/60)
            if rotate then rotate(angle,tickIndex~=last or t>=1,if t>=1 then i else nil) end
            if not p.Parent then continue end
            if tickIndex~=last then
                last=tickIndex;V.sound(game.SoundService,"volume_slider.ogg",1.8,.075);sprinkle(p,2)
            end
            for j,chip in chips do
                local a=math.rad(angle+(j-1)*60)
                chip.Position=pos(.5+.336*math.sin(a),.5-.336*math.cos(a))
            end
        until t>=1
    end)
    task.delay(duration+.04,function()
        V.sound(game.SoundService,"volume_slider.ogg",1.3,.2)
        task.delay(.12,V.sound,game.SoundService,"volume_slider.ogg",1.96,.24)
        if p.Parent then sprinkle(p,34) end
        if p.Parent then
            p:SetAttribute("Busy",false);p:SetAttribute("Won",prize)
            task.delay(4,function() if p.Parent and p:GetAttribute("Won")==prize then p:SetAttribute("Won",nil) end end)
        end
        message(prize)
    end)
end
return UI
