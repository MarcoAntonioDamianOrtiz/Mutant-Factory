local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local V=require(script.Parent.GearVisual)
local player=game.Players.LocalPlayer
local input=game.UserInputService
local tween=game.TweenService
local function billboard(head,text,font,a,b,offset,wide)
    local old=head:FindFirstChild("MFTitle")
    if old then old:Destroy() end
    if not text then return end
    local badge=Instance.new("BillboardGui")
    badge.Name="MFTitle";badge.Size=UDim2.fromOffset(wide or 177,if wide then 65 else 40)
    badge.StudsOffsetWorldSpace=Vector3.new(0,offset,0);badge.MaxDistance=if wide then 80 else 53
    badge.Adornee=head;badge.Parent=head
    local l=Instance.new("TextLabel",badge);l.AnchorPoint=Vector2.new(.5,.5);l.Position=UDim2.fromScale(.5,.5)
    l.Size=UDim2.fromScale(1,.9);l.Font=font;l.Text=text;l.TextColor3=Color3.new(1,1,1)
    l.BackgroundTransparency=1;l.TextScaled=true;l.TextStrokeColor3=Color3.new();l.TextStrokeTransparency=1;l.TextTransparency=1
    local grad=Instance.new("UIGradient",l);grad.Color=ColorSequence.new(a,b);grad.Rotation=70
    local scale=Instance.new("UIScale",l);scale.Scale=.5
    tween:Create(scale,TweenInfo.new(.5),{Scale=1}):Play()
    tween:Create(l,TweenInfo.new(.5),{TextTransparency=0,TextStrokeTransparency=.3}):Play()
    tween:Create(grad,TweenInfo.new(2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Rotation=290}):Play()
end
local function watch(p)
    local function title()
        local h=p.Character and p.Character:FindFirstChild("Head")
        if not h then return end
        local t=G.titles[p:GetAttribute("MFTitle")]
        if t then billboard(h,t[1],t[3],t[4],t[5],2.85) else billboard(h) end
    end
    local function attach(c)
        c:WaitForChild("Head",8);title()
        c:WaitForChild(if c:FindFirstChild("Torso") then "Right Arm" else "RightHand",8)
        V.mount(p)
    end
    p:GetAttributeChangedSignal("MFTitle"):Connect(title)
    for _,key in {"MFGear","RaidRole"} do p:GetAttributeChangedSignal(key):Connect(function() V.mount(p) end) end
    p.CharacterAdded:Connect(attach)
    if p.Character then task.spawn(attach,p.Character) end
end
local function displays()
    local models={}
    local tags=game.CollectionService
    local function add(m)
        local cf=m:GetBoundingBox()
        models[m]={cf,cf:ToObjectSpace(m:GetPivot())}
    end
    tags:GetInstanceAddedSignal("MFDisplay"):Connect(add)
    tags:GetInstanceRemovedSignal("MFDisplay"):Connect(function(m) models[m]=nil end)
    for _,m in tags:GetTagged("MFDisplay") do add(m) end
    local dt=0
    game.RunService.Heartbeat:Connect(function(step)
        dt+=step
        if dt<.045 then return end
        dt=0
        local camera=workspace.CurrentCamera
        if not camera then return end
        local rotate=CFrame.Angles(0,time()*math.pi/5,0)
        for m,cf in models do
            if m.Parent and (camera.CFrame.Position-cf[1].Position).Magnitude<55 then m:PivotTo(cf[1]*CFrame.new(0,if m:GetAttribute("Floating") then .33*math.sin(time()*2) else 0,0)*rotate*cf[2]) end
        end
    end)
end
local function start(gui,panel,message)
    local remotes=game.ReplicatedStorage.MutantFactoryRemotes
    remotes.Update.OnClientEvent:Connect(V.effect)
    game.Players.PlayerAdded:Connect(watch)
    for _,p in game.Players:GetPlayers() do task.spawn(watch,p) end
    displays()
    require(script.Parent.Client39).start(remotes,message)
    local function chip(name,text,dy)
        local b=Instance.new("TextButton")
        b.Name=name;b.Text=text;b.Font=Enum.Font.GothamBold;b.TextSize=13;b.TextWrapped=true;b.TextColor3=Color3.fromRGB(187,249,255)
        b.AnchorPoint=Vector2.new(1,1);b.Size=UDim2.fromOffset(156,42);b.Position=UDim2.new(1,-13,1,dy)
        b.BackgroundColor3=Color3.fromRGB(20,37,60);b.BackgroundTransparency=.13
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,12)
        local edge=Instance.new("UIStroke",b);edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;edge.Color=Color3.fromRGB(57,226,205)
        b.MouseEnter:Connect(function()
            edge.Thickness=2
            local tap=game.SoundService:FindFirstChild("MFTap");if tap then tap:Play() end
        end)
        b.MouseLeave:Connect(function() edge.Thickness=1 end)
        b.Parent=gui
        return b
    end
    require(script.Parent.EquipmentBar)(gui,remotes)
    local vip=chip("Private","Servidor privado\n"..G.privatePrice.." Robux/mes",-12)
    local fight=chip("Combat","J  •  Golpear",-62)
    local drop=chip("Unequip","G  •  Soltar arma",-112)
    local function layout()
        local visible=not panel.Visible and player:GetAttribute("MFPlot")~=nil
        local active=player:GetAttribute("RaidRole")~=nil
        local weapon=(player:GetAttribute("MFGear") or 1)>5
        local compact=gui.AbsoluteSize.Y<540 or gui.AbsoluteSize.X<700
        vip.Visible=visible and not active and workspace:GetAttribute("MFPrivateEnabled")==true
        fight.Visible=visible and active
        drop.Visible=fight.Visible and weapon
        fight.Text=if weapon then "J  •  Disparar" else "J  •  Golpear"
        for i,b in {vip,fight,drop} do
            b.Size=UDim2.fromOffset(if i==1 then (if compact then 152 else 221) elseif compact then 128 else 156,if compact then 36 else 42)
            b.TextSize=if compact then 11 else 13
            b.Position=UDim2.new(1,-12,1,if compact then (if i==3 then -166 else -123) else (if i==3 then -63 else -12))
        end
    end
    for _,key in {"MFPlot","MFGear","RaidRole"} do player:GetAttributeChangedSignal(key):Connect(layout) end
    panel:GetPropertyChangedSignal("Visible"):Connect(layout);gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout);layout()
    local how="Ve a roblox.com → tu juego → Private Servers → Join"
    local function caption()
        vip.Text=if player:GetAttribute("MFVIPSeen") then "Abrir desde la página del juego" else "Comprar servidor ("..G.privatePrice.." Robux/mes)"
    end
    caption();player:GetAttributeChangedSignal("MFVIPSeen"):Connect(caption)
    vip.MouseEnter:Connect(function() if player:GetAttribute("MFVIPSeen") then message(how) end end)
    vip.Activated:Connect(function()
        if player:GetAttribute("MFVIPSeen") then message(how);return end
        if not workspace:GetAttribute("MFPrivateEnabled") then message("Disponible al abrir el juego al público. Servidores existentes en Roblox → Servidores.");return end
        local ok=pcall(function() game:GetService("MarketplaceService"):PromptVIPServerPurchase(player) end)
        if not ok then message("Abre la pestaña Servidores en Roblox.") end
    end)
    local function welcome()
        local owner=workspace:GetAttribute("MFPrivateOwner")
        local spawn=workspace:FindFirstChildOfClass("SpawnLocation")
        if owner and spawn then
            billboard(spawn,"Servidor Privado de "..owner,Enum.Font.GothamBold,Color3.fromRGB(255,179,36),Color3.new(1,1,.86),7,430)
        end
    end
    welcome();workspace:GetAttributeChangedSignal("MFPrivateOwner"):Connect(welcome)
    workspace.ChildAdded:Connect(function(o) if o:IsA("SpawnLocation") then welcome() end end)
    local function attack(upper)
        local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not fight.Visible or not r then return end
        local best,who=math.huge,nil
        local ranged=(player:GetAttribute("MFGear") or 1)>5
        for _,p in game.Players:GetPlayers() do
            local t=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if t and p~=player and p:GetAttribute("RaidRole") then
                local d=t.Position-r.Position
                local aim=d.Unit:Dot(r.CFrame.LookVector)
                local score=d.Magnitude+(1-aim)*18
                if aim>=(if ranged then .65 else .3) and d.Magnitude<(if ranged then 70 else 5) and score<best then best=score;who=p end
            end
        end
        if who then remotes.Golpear:FireServer(who.UserId,upper==true) else message("Mira hacia un rival en alcance") end
    end
    local function unequip() if drop.Visible then remotes.Action:FireServer("locker","equip",1) end end
    fight.Activated:Connect(attack);drop.Activated:Connect(unequip)
    input.InputBegan:Connect(function(k,used)
        if used or input:GetFocusedTextBox() then return end
        if k.KeyCode==Enum.KeyCode.J or k.UserInputType==Enum.UserInputType.MouseButton1 then attack()
        elseif k.UserInputType==Enum.UserInputType.MouseButton2 then if drop.Visible then unequip() else attack(true) end
        elseif k.KeyCode==Enum.KeyCode.G then unequip() end
    end)
end
return {start=start}
