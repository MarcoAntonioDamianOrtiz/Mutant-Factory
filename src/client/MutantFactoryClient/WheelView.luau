local W=require(game.ReplicatedStorage.MutantFactoryShared.ReactorWheel)
local marketplace=game:GetService("MarketplaceService")
local player=game.Players.LocalPlayer
local action=game.ReplicatedStorage.MutantFactoryRemotes.Action
local prices={}
local UI={}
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
            local v=partImage(chip,if i==5 then 9 else 20,true)
            v.BackgroundTransparency=1;v.Position=pos(.025,.025);v.Size=pos(.95,.95)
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
    local function tickUI()
        local s=read()
        local now=math.floor(workspace:GetServerTimeNow())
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
function UI.result(body,i,message)
    local p=body:FindFirstChild("Wheel")
    local prize="Ganaste "..W.items[i][1]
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
        local t=0
        repeat
            t=math.min(1,t+game.RunService.RenderStepped:Wait()/2.35)
            if not p.Parent then return end
            local angle=start+degrees*(1-(1-t)^4)
            for j,chip in chips do
                local a=math.rad(angle+(j-1)*60)
                chip.Position=pos(.5+.336*math.sin(a),.5-.336*math.cos(a))
            end
        until t>=1
    end)
    task.delay(2.4,function()
        if p.Parent then
            p:SetAttribute("Busy",false);p:SetAttribute("Won",prize)
            task.delay(4,function() if p.Parent and p:GetAttribute("Won")==prize then p:SetAttribute("Won",nil) end end)
        end
        message(prize)
    end)
end
return UI
