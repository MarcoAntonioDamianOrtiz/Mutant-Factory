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
patch(client,"EquipmentBar",0,1818624475,1818624475,{
{0,0,[====[X-- 4. La barra se ancla a Foods y se oculta durante los menús.
local player=game.Players.LocalPlayer
local catalog=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local tween=game:GetService("TweenService")
local rgb=Color3.fromRGB
return function(gui,remotes)
    local foods=gui:WaitForChild("Foods")
    local function add(kind,parent,name,x,y,w,h)
        local ui=Instance.new(kind)
        ui.Name=name;ui.Size=UDim2.fromOffset(w,h);ui.Position=UDim2.fromOffset(x,y)
        ui.BackgroundTransparency=1;ui.BorderSizePixel=0;ui.Parent=parent
        if ui:IsA("TextLabel") or ui:IsA("TextButton") then
            ui.Font=Enum.Font.GothamBold;ui.TextColor3=rgb(248,251,255);ui.TextSize=13
        end
        return ui
    end
    local bar=add("Frame",foods,"Equipment",0,0,238,42)
    bar.AnchorPoint=Vector2.new(.5,1);bar.Position=UDim2.new(.5,0,0,-4)
    bar.BackgroundColor3=rgb(18,27,48);bar.BackgroundTransparency=.06
    Instance.new("UICorner",bar).CornerRadius=UDim.new(0,12)
    local edge=Instance.new("UIStroke",bar);edge.Thickness=1.5
    local icon=add("ImageLabel",bar,"Icon",5,3,36,36)
    Instance.new("UICorner",icon).CornerRadius=UDim.new(1,0)
    local title=add("TextLabel",bar,"NameLabel",42,0,155,42)
    local close=add("TextButton",bar,"Unequip",196,1,41,40)
    close.Text="✕";close.TextSize=20;close.TextColor3=rgb(255,132,130)
    close.Activated:Connect(function() remotes.Action:FireServer("locker","equip",1) end)
    local disk=add("Frame",bar,"Cooldown",5,3,36,36)
    local slices={}
    for j=1,36 do
        local a=math.rad(10*j-5)
        local p=add("Frame",disk,"Sector",18+9*math.sin(a),18-9*math.cos(a),3.3,18)
        p.AnchorPoint=Vector2.new(.5,.5);p.Rotation=10*j-5
        p.BackgroundColor3=rgb(6,14,32);p.BackgroundTransparency=.19;slices[j]=p
    end
    local timer=add("TextLabel",disk,"Seconds",0,0,36,36)
    timer.TextStrokeTransparency=.12;timer.ZIndex=3
    local function show()
        local i=player:GetAttribute("MFGear") or 1
        local item=catalog.gear[i]
        local has=i>1
        icon.Visible=has;close.Visible=has
        icon.Image=if has then "rbxthumb://type=GamePass&id="..item[2].."&w=150&h=150" else ""
        title.Text=if has then item[1] else "Sin equipo"
        title.TextColor3=if has then rgb(239,255,254) else rgb(165,177,194)
        edge.Color=if has then rgb(52,237,209) else rgb(91,107,132)
        title.TextTransparency=.7
        tween:Create(title,TweenInfo.new(.2),{TextTransparency=0}):Play()
    end
    player:GetAttributeChangedSignal("MFGear"):Connect(show);show()
    task.spawn(function()
        while bar.Parent do
            local left=(player:GetAttribute("MFCooldownEnd") or 0)-workspace:GetServerTimeNow()
            disk.Visible=left>0
            if disk.Visible then
                timer.Text=string.format("%.1f",left)
                local n=math.ceil(36*left/(player:GetAttribute("MFCooldownLength") or 3))
                for j,p in slices do p.Visible=j<=n end
            end
            task.wait(if disk.Visible then .06 else .16)
        end
    end)
    -- 3. Fundido de rescate independiente de las ventanas abiertas.
    local rescue=Instance.new("ScreenGui",player.PlayerGui)
    rescue.Name="Rescate";rescue.IgnoreGuiInset=true;rescue.ResetOnSpawn=false;rescue.DisplayOrder=999
    local black=add("Frame",rescue,"Fade",0,0,1,1)
    black.Size=UDim2.fromScale(1,1);black.BackgroundColor3=Color3.new()
    remotes.Update.OnClientEvent:Connect(function(kind)
        if kind~="rescue" then return end
        tween:Create(black,TweenInfo.new(.5),{BackgroundTransparency=0}):Play()
        task.wait(.69)
        tween:Create(black,TweenInfo.new(.45),{BackgroundTransparency=1}):Play()
    end)
end]====]},
})
patch(client,"LabExperience",207547388,1194319327,1194319327,{
{4313,4313,[====[X    require(script.Parent.EquipmentBar)(gui,remotes)
]====]},
})
patch(client,"LockerView",2017498714,205745729,205745729,{
{12995,13340,[====[X                b=btn(r,"Equip",if active then (if title then "Ocultar" elseif i==1 then "Básica" else "Desequipar") elseif owned then "Equipar" else "…",.035,.70,if rent then .55 else .93,.25,if owned then colors.lime else tone,function()
                    if owned then action:FireServer("locker",if title then "title" else "equip",if active then (if title then 0 else 1) else i)
]====]},
})
patch(server,"Combat",1512249668,339638026,339638026,{
{6678,6678,[====[X        if not simulated then
            a:SetAttribute("MFCooldownLength",G.gear[index][5])
            a:SetAttribute("MFCooldownEnd",p.attackAt)
        end
]====]},
})
patch(server,"ProfileCodec",1350559558,1141059091,382960424,{
{16480,16564,[====[X    local p=Codec.encode(saved,uid);if p then p.equipped=table.find(gearKeys,p.equipped) or 1;p.last=now;p.online=true end;return p
]====]},
{12028,12290,[====[X    -- Se aceptan índices de versiones anteriores y claves estables en los guardados nuevos.
    local equipped=p.equipped
    if type(equipped)=="string" then
        equipped=table.find(gearKeys,equipped)
        if not equipped then return nil end
    end
    if equipped~=nil and not int(equipped,1,#gearKeys) then return nil end
    copy.equipped=if equipped and equipped>1 then gearKeys[equipped] else nil
    for k,limit in {titleIndex=4,rental=4,rentalEnd=MAX,titleTickets=MAX,speedEnd=MAX,speedTickets=MAX} do
        local value=p[k] or 0
        if not int(value,0,limit) then return nil end
]====]},
{167,167,[====[Xlocal gearKeys=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog).keys
]====]},
})
patch(shared,"GearCatalog",1253407827,735764014,735764014,{
{1195,1195,[====[XG.keys={"ManoBasica","ManoHierro","ManoElectrica","ManoInfernal","ManoNuclear","PistolaCongeladora","CanonGravedad"}
]====]},
})
for _,apply in queue do apply() end
print("Sección 4 · Equipo lista",#queue)
