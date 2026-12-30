local Shared=game.ReplicatedStorage.MutantFactoryShared
local Themes=require(Shared.LabThemes)
local Tween=game:GetService("TweenService")
local P=require(Shared.Progression)
local G={}
function G.unlocked(deck) return deck==true end
local neon=Enum.Material.Neon
function G.build(lab,side,center)
    local function pos(x,y,z) return center+Vector3.new(side*x,y,z) end
    local function part(parent,name,x,y,z,w,h,d,role,solid)
        local p=Instance.new("Part")
        p.Anchored=true;p.Name=name;p.Position=pos(x,y,z);p.Size=Vector3.new(w,h,d)
        p.CanCollide=solid==true;p.CanTouch=false;p.CanQuery=solid==true
        p.Material=if role=="accent" then neon else Enum.Material.Metal
        p:SetAttribute("Finish",role);p.Color=Themes.themes.industrial[role];p.Parent=parent
        return p
    end
    Themes.entrance(lab,side,center)
    local facade=lab.facade
    lab.lift=part(facade,"Lift",-14,1.18,16,6,.42,6,"accent",true)
    local deck=Instance.new("Model");deck.Name="ObservationDeck";lab.deck=deck
    part(deck,"Deck",2,11,17,40,.8,11,"panel",true)
    part(deck,"Edge",2,11,11.4,40,.3,.24,"accent")
    local loft=Instance.new("Model");loft.Name="SkyGarden";lab.loft=loft
    part(deck,"Nursery",2,11,5.5,40,.8,12,"panel",true)
    part(loft,"Deck",2,23,11,40,.8,23,"panel",true)
    for _,floor in {deck,loft} do
        local y=if floor==deck then 11 else 23
        for _,base in floor:GetChildren() do
            if base.Name=="Deck" or base.Name=="Nursery" then base.Transparency=1 end
        end
        for i=0,4 do
            for j=0,2 do
                local tile=part(floor,"BuildTile",-14+i*8,y,3.333+j*23/3,8,.8,23/3,"panel")
                tile:SetAttribute("BuildIndex",j*5+i)
            end
        end
        for _,x in {-11,14} do
            local lamp=part(floor,"FrontLight",x,y-.52,1,6,.16,1,"accent")
            local light=Instance.new("PointLight")
            light.Range=17;light.Brightness=1.15;light.Color=Color3.fromRGB(194,235,255);light.Parent=lamp
        end
        for _,x in {-17.8,21.8} do
            local depth=if floor==deck then 12 else 23
            part(floor,"Guard",x,y+1.8,depth/2-.5,.3,3,depth,"wall",true).Transparency=.45
            part(floor,"Trim",x,y+3.3,depth/2-.5,.35,.15,depth,"accent")
        end
        for _,z in (if floor==deck then {-.35} else {-.35,22.35}) do
            local gap=if floor==deck then 12.65 else -12.65
            local ranges=if z>0 then {{-18,22}} else {{-18,gap-2.8},{gap+2.8,22}}
            for _,span in ranges do
                local x,w=(span[1]+span[2])/2,span[2]-span[1]
                part(floor,"Guard",x,y+1.8,z,w,3,.3,"wall",true).Transparency=.5
                part(floor,"Trim",x,y+3.3,z,w,.15,.35,"accent")
            end
        end
    end
    lab.key2=part(facade,"AmberSwitch",17,2.15,17,1.4,1.1,1.4,"panel")
    lab.key3=part(deck,"VioletSwitch",19,12.25,9,1.3,1.5,1.3,"wall")
    local scene=require(script.Parent.Scene39)
    scene.gate(lab.key2,2);scene.gate(lab.key3,3)
    for _,level in {deck,loft} do
        local h=if level==deck then 11.425 else 23.425
        for _,piece in level:GetChildren() do
            if piece.Name=="BuildTile" then
                piece.Material=if level==deck then Enum.Material.DiamondPlate else Enum.Material.Marble
                piece.Reflectance=if level==deck then .09 else .21
            end
        end
        for _,z in {.35,10.7,22.1} do part(level,"Seam",2,h,z,39,.06,.14,"accent") end
        for _,x in {-17.5,21.45} do part(level,"Seam",x,h,11,.14,.06,22,"accent") end
    end
    for _,x in {-10,5,19} do
        local rod=part(loft,"Aurora",x,29.8,11,.3,.3,18,"accent")
        rod:SetAttribute("Finish",nil);rod.Color=if x==5 then Color3.fromRGB(214,107,255) else Color3.fromRGB(81,242,255)
        local light=Instance.new("PointLight",rod)
        light.Color=rod.Color;light.Range=16;light.Brightness=2.6
        local fx=Instance.new("ParticleEmitter",rod)
        fx.Name="Rarity";fx.EmissionDirection=Enum.NormalId.Bottom;fx.Rate=4;fx.Lifetime=NumberRange.new(2,4);fx.Speed=NumberRange.new(1,1.6)
        fx.Color=ColorSequence.new(rod.Color);fx.LightEmission=1;fx.Size=NumberSequence.new(.11,0);fx.SpreadAngle=Vector2.new(40,40)
    end
    lab.up=part(deck,"Upgrade",-14,11.55,5,6,.3,6,"accent",true)
    lab.return2=part(loft,"Return2",-14,23.55,5,6,.3,6,"accent",true)
    lab.pods={}
    for i=1,8 do
        local x=-5+((i-1)%4)*7.6
        local z=if i<=4 then 3 else 19
        local pad=part(loft,"Pod"..i,x,23.9,z,.9,5,5,"wall",true)
        pad.Shape=Enum.PartType.Cylinder;pad.CFrame*=CFrame.Angles(0,0,math.pi/2)
        local rim=part(loft,"Halo",x,24.4,z,.14,5.2,5.2,"accent")
        rim.Shape=Enum.PartType.Cylinder;rim.CFrame*=CFrame.Angles(0,0,math.pi/2)
        lab["pod"..i]=pad
        lab.pods[i]={center=pos(x,26.45,z),rim=rim,side=if i<=4 then 2 else 0}
    end
    for i,spec in P.berries do
        local floor=if i<=2 then deck else loft
        local y=if i<=2 then 12 else 24
        local x=if i<=2 then (i*14-17) else -14
        local z=if i<=2 then 4 else (i-3)*7+12
        local bed=part(floor,"Berry"..i,x,y,z,6,1,4,"wall",true)
        lab["berry"..i]=bed
        part(floor,"Water",x,y+.52,z,5.6,.1,3.7,"accent")
        for j=-1,1 do
            local a=x+j*1.75
            local leaf=part(floor,"Leaf",a,y+1.4,z,1.9,2,2.3,"panel")
            leaf.Shape=Enum.PartType.Ball;leaf:SetAttribute("Finish",nil);leaf.Color=Color3.fromRGB(38,174,103)
            for k=-1,1 do
                local fruit=part(floor,"Berry",a+.55*k,y+2.3-.35*math.abs(k),z+.56*k,.88,.88,.88,"accent")
                fruit.Shape=Enum.PartType.Ball;fruit:SetAttribute("Finish",nil);fruit.Color=spec.color
            end
        end
    end
    for _,z in {22.35} do
        local rail=part(deck,"Rail",2,12.9,z,40,3,.26,"floor",true)
        rail.Transparency=.6;rail.Material=Enum.Material.Glass
        part(deck,"Rim",2,14.45,z,40,.16,.31,"accent")
    end
    for _,x in {-17.8,21.8} do
        part(deck,"End",x,12.9,17,.4,3,11,"wall",true)
        part(deck,"Column",x,6,21,1,10,1,"wall",true)
    end
    lab.down=part(deck,"Return",-14,11.55,16,5,.3,5,"accent",true)
    for i,pad in lab.pods do
        lab["tank"..(5+i)]=lab["pod"..i]
        local v=pad.center-center
        local lid=part(loft,"Crown",side*v.X,28.65,v.Z,.25,5,5,"panel")
        lid.Shape=Enum.PartType.Cylinder;lid.CFrame*=CFrame.Angles(0,0,math.pi/2)
        local glass=part(loft,"Glass",side*v.X,26.45,v.Z,4.12,4.8,4.8,"floor")
        glass.Shape=Enum.PartType.Cylinder;glass.CFrame*=CFrame.Angles(0,0,math.pi/2)
        glass.Material=Enum.Material.Glass;glass.Transparency=.88
    end
    for _,floor in {deck,loft} do
        local y=if floor==deck then 10.48 else 22.48
        for _,x in {-10,3,16} do
            local lamp=part(floor,"CeilingLight",x,y,9,7,.16,1,"accent")
            local light=Instance.new("SurfaceLight")
            light.Face=Enum.NormalId.Bottom;light.Range=21;light.Angle=150;light.Brightness=1.7
            light.Color=Color3.fromRGB(220,243,255);light.Parent=lamp
        end
    end
    lab.capsules={}
    for j=1,5 do
        local x=-7+(j-1)*6.4
        local function cylinder(name,y,height,width,role,solid)
            local p=part(deck,name,x,y,19.25,height,width,width,role,solid)
            p.Shape=Enum.PartType.Cylinder;p.CFrame*=CFrame.Angles(0,0,math.pi/2)
            return p
        end
        cylinder("Pedestal",11.9,1,5.2,"wall",true)
        local glass=cylinder("SpecimenGlass",14.95,5.1,4.9,"floor",true)
        lab["tank"..j]=glass
        glass.Material=Enum.Material.Glass;glass.Transparency=.82
        cylinder("Seal",17.68,.36,5.2,"panel")
        local rim=cylinder("Indicator",12.45,.14,5.25,"accent")
        rim:SetAttribute("Finish",nil)
        rim.Material=Enum.Material.Metal;rim.Color=Color3.fromRGB(66,88,118)
        lab.capsules[j]={rim=rim,center=glass.Position,side=0}
    end
end
function G.theme(lab,id)
    local t=Themes.themes[id] or Themes.themes.industrial
    Themes.finishEntrance(lab,id)
    for _,p in lab.deck:GetChildren() do
        local role=p:GetAttribute("Finish")
        if role then p.Color=t[role] end
    end
    require(game.ReplicatedStorage.MutantFactoryShared.Showroom)(lab,id,false)
end
function G.progress(lab,count,owned)
    for _,floor in {lab.deck,lab.loft} do
        local visible=G.unlocked(count) and (floor==lab.deck or owned)
        if visible and not floor.Parent and lab.progress~=nil then
            floor:SetAttribute("BuildAt",workspace:GetServerTimeNow())
        end
        if not visible then floor:SetAttribute("BuildAt",nil) end
        floor.Parent=if visible then lab.model else nil
    end
    if lab.up:FindFirstChild("Interact") then
        lab.up.Interact.ActionText=if owned then "Subir" else "Puerta dorada"
        lab.up.Interact.ObjectText=if owned then "Piso 3" else "Piso 3 · "..P.loftPrice.." M"
        lab.up.Sign.Frame.Detail.Text=if owned then "Subir al invernadero" else "Busca la puerta dorada"
    end
    local unlocked=G.unlocked(count)
    require(script.Parent.Scene39).open(lab.key2,unlocked)
    require(script.Parent.Scene39).open(lab.key3,owned==true)
    if lab.key2:FindFirstChild("Interact") then lab.key2.Interact.Enabled=not unlocked end
    if lab.key3:FindFirstChild("Interact") then lab.key3.Interact.Enabled=not owned end
    lab.lift.Interact.ActionText=if unlocked then "Subir" else "Puerta morada"
end
function G.access(lab,private)
    lab.private=private
    lab.model:SetAttribute("Private",private)
    lab.signal.Color=if private then Color3.fromRGB(255,83,70) else Color3.fromRGB(59,245,186)
    lab.console.Interact.ActionText=if private then "Permitir visitas" else "Privatizar"
    lab.console.Interact.ObjectText=if private then "Solo dueño" else "Acceso libre"
end
function G.inside(lab,position)
    local d=position-lab.entry
    local depth=d.X*lab.side
    return depth>1 and depth<47 and math.abs(d.Z)<23.6 and d.Y> -5 and d.Y<31
end
function G.animate(lab,positions)
    local open=false
    for _,p in positions do
        local d=p-lab.entry
        if math.abs(d.X)<(if lab.open then 16 else 13) and math.abs(d.Y)<6 and math.abs(d.Z)<(if lab.open then 11 else 9) then open=true;break end
    end
    if lab.open==open then return end
    lab.open=open
    local info=TweenInfo.new(if open then .32 else .55,Enum.EasingStyle.Quad)
    for _,p in lab.facade.Signature:GetChildren() do
        if p.Name=="Sill" then Tween:Create(p.Welcome,info,{Brightness=if open then 2 else .85}):Play() end
    end
    for _,a in lab.doors do
        Tween:Create(a[1],info,{Position=a[if open then 3 else 2]}):Play()
    end
end
return G
