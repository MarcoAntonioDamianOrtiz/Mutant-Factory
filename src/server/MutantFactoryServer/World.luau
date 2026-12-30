local W={}
local config=require(game.ReplicatedStorage.MutantFactoryShared.Catalog).config
local Gallery=require(script.Parent.Gallery)
local Art=require(game:GetService("ReplicatedStorage"):WaitForChild("MutantFactoryShared"):WaitForChild("WorldArt"))
local teal=Color3.fromRGB(31,198,181); local dark=Color3.fromRGB(36,53,68); local metal=Color3.fromRGB(84,112,132); local pale=Color3.fromRGB(213,231,225); local orange=Color3.fromRGB(255,173,68); local lime=Color3.fromRGB(174,241,96)
function W.part(parent,name,pos,size,color,material)
    local p=Instance.new("Part"); p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
function W.layout(lab,bays)
    for _,pad in lab.pads do
        pad:SetAttribute("Station",nil)
        pad.Color=Color3.fromRGB(39,118,112)
        pad.Face.Number.Text=string.format("%02d   +",pad:GetAttribute("Bay"))
    end
    for i,key in {"assembly","deposit","collect","contract"} do
        local anchor=lab[key]
        local pad=lab.pads[bays[i]]
        local shift=(pad.Position-anchor.Position)*Vector3.new(1,0,1)
        local shell=lab.shells[anchor.Name]
        shell:PivotTo(shell:GetPivot()+shift)
        anchor.Position+=shift
        pad:SetAttribute("Station",anchor.Name)
        pad.Color=dark;pad.Face.Number.Text=""
    end
end
function W.customize(lab,values)
    local tones={Color3.fromRGB(72,177,187),Color3.fromRGB(161,117,222),Color3.fromRGB(248,137,86)}
    for _,obj in lab.model:GetChildren() do
        local i=if obj.Name=="Floor" then 1 elseif obj.Name=="SideWall" or obj.Name=="BackWall" or obj.Name=="LabWallPanel" then 2 elseif obj.Name=="Trim" or obj.Name=="FloorGuide" or obj.Name=="WallSignal" then 3 else nil
        if i and tones[values[i]] then obj.Color=tones[values[i]]:Lerp(dark,if i==2 then .55 elseif i==1 then .22 else 0) end
    end
end
function W.applyTheme(lab,id)
    local T=require(game.ReplicatedStorage.MutantFactoryShared.LabThemes)
    local t=T.themes[id] or T.themes.industrial
    for _,part in lab.model:GetChildren() do if part:IsA("BasePart") then
        if part.Name=="Floor" then part.Color=t.floor
        elseif part.Name=="BackWall" then part.Color=t.wall
        elseif part.Name=="SideWall" or part.Name=="LabWallPanel" then part.Color=t.panel
        elseif part.Name=="Trim" or part.Name=="FloorGuide" or part.Name=="WallSignal" then part.Color=t.accent end
    end end
    for _,shell in lab.shells do
        for _,part in shell:GetDescendants() do
            if part:IsA("BasePart") and part.Material==Enum.Material.Neon then
                if not part:GetAttribute("FactoryTint") then part:SetAttribute("FactoryTint",part.Color) end
                part.Color=if id=="industrial" then part:GetAttribute("FactoryTint") else t.accent
            end
        end
    end
    for _,level in {lab.deck,lab.loft} do
        for _,lamp in level:GetDescendants() do
            if lamp:IsA("Light") then lamp.Color=t.accent:Lerp(Color3.new(1,1,1),.7) end
        end
    end
    Gallery.theme(lab,id)
    lab.model:SetAttribute("MFTheme",id)
end
function W.label(part,title,detail,color)
    local g=Instance.new("BillboardGui");g.Name="Sign";g.Size=UDim2.fromOffset(220,65);g.StudsOffsetWorldSpace=Vector3.new(0,3,0);g.AlwaysOnTop=true;g.MaxDistance=55;g.Parent=part
    local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=dark;f.BackgroundTransparency=.08;f.BorderSizePixel=0;f.Parent=g
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=f
    local t=Instance.new("TextLabel");t.Name="Title";t.Size=UDim2.new(1,-8,.52,0);t.Position=UDim2.fromOffset(4,2);t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold;t.TextSize=18;t.TextColor3=color or lime;t.Text=title;t.TextWrapped=true;t.Parent=f
    local d=Instance.new("TextLabel");d.Name="Detail";d.Size=UDim2.new(1,-8,.48,-3);d.Position=UDim2.new(0,4,.52,0);d.BackgroundTransparency=1;d.Font=Enum.Font.GothamMedium;d.TextSize=14;d.TextColor3=Color3.new(1,1,1);d.Text=detail or "";d.TextWrapped=true;d.Parent=f
    return t,d
end
function W.prompt(part,action,object)
    local p=Instance.new("ProximityPrompt");p.Name="Interact";p.Style=Enum.ProximityPromptStyle.Custom;p.Exclusivity=Enum.ProximityPromptExclusivity.OneGlobally;p.ActionText=action;p.ObjectText=object;p.MaxActivationDistance=10;p.RequiresLineOfSight=false;p.HoldDuration=0;p.Parent=part;return p
end
function W.build()
    local existing=workspace:FindFirstChild("MutantFactoryMap");if existing and existing:GetAttribute("GeneratedByMF") then existing:Destroy() end
    local root=Instance.new("Folder");root.Name="MutantFactoryMap";root:SetAttribute("GeneratedByMF",true);root.Parent=workspace
    local function part(name,pos,size,color,mat,parent) return W.part(parent or root,name,pos,size,color,mat) end
    local function deco(parent,name,pos,size,color,mat,shape,rotation)
        local p=part(name,pos,size,color,mat,parent);p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
        if shape then p.Shape=shape end;if rotation then p.CFrame*=rotation end;return p
    end
    part("Foundation",Vector3.new(0,.15,0),Vector3.new(184,.3,464),Color3.fromRGB(126,165,167),Enum.Material.Concrete)
    part("Avenue",Vector3.new(0,.36,0),Vector3.new(44,.2,448),metal)
    local lighting=game:GetService("Lighting")
    local sky=lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky",lighting)
    sky.CelestialBodiesShown=true;sky.SunAngularSize=14;sky.StarCount=2200
    local air=lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere",lighting)
    air.Density=.24;air.Haze=1.1;air.Color=Color3.fromRGB(198,230,255);air.Decay=Color3.fromRGB(121,163,213)
    local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds",workspace.Terrain)
    clouds.Cover=.4;clouds.Density=.52;clouds.Color=Color3.fromRGB(253,250,243)
    lighting.ClockTime=15.4
    lighting.Ambient=Color3.fromRGB(91,100,126)
    lighting.OutdoorAmbient=Color3.fromRGB(122,135,155)
    lighting.ShadowSoftness=.42
    lighting.EnvironmentDiffuseScale=.42
    lighting.EnvironmentSpecularScale=.38
    local bloom=lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect",lighting)
    bloom.Size=18;bloom.Threshold=1.65;bloom.Intensity=.12
    local rays=lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect",lighting)
    rays.Intensity=.035;rays.Spread=.68
    local speed=Vector3.zAxis*(2*config.beltEnd/config.exposure)
    local belt=part("Conveyor",Vector3.new(0,.75,0),Vector3.new(35,.7,440),dark)
    for i=1,7 do local x=(i-4)*4.7;part("Lane",Vector3.new(x,1.12,0),Vector3.new(4.15,.12,440),i%2==0 and Color3.fromRGB(72,97,109) or Color3.fromRGB(52,76,89)) end
    for _,obj in root:GetChildren() do
        if obj==belt or obj.Name=="Lane" then
            obj.CustomPhysicalProperties=PhysicalProperties.new(1,.9,0,100,1)
            obj.AssemblyLinearVelocity=speed
        end
    end
    for _,x in {-18.2,18.2} do part("BeltEdge",Vector3.new(x,.95,0),Vector3.new(.65,1.1,440),orange) end
    -- Industrial toy track: inset bands, guide lights and end-cap rollers.
    for _,x in {-17.6,17.6} do
        deco(root,"GuideLight",Vector3.new(x,1.55,0),Vector3.new(.22,.18,440),teal,Enum.Material.Neon)
        for z=-216,216,8 do deco(root,"HazardStripe",Vector3.new(x,1.48,z),Vector3.new(1,.12,1.2),dark,Enum.Material.SmoothPlastic) end
    end
    for _,z in {-219,219} do deco(root,"Roller",Vector3.new(0,.95,z),Vector3.new(34,.8,.8),metal,Enum.Material.Metal,Enum.PartType.Cylinder) end
    for _,dir in {-1,1} do
        local tunnel=Instance.new("Model");tunnel.Name=if dir<0 then "Fabricator" else "Recycler";tunnel.Parent=root
        local tint=if dir<0 then teal else orange
        part("Roof",Vector3.new(0,13,dir*214),Vector3.new(41,2,22),dark,Enum.Material.Metal,tunnel)
        part("Depth",Vector3.new(0,6.5,dir*224),Vector3.new(40,13,1),Color3.fromRGB(7,13,25),nil,tunnel)
        for _,x in {-19,19} do
            part("Liner",Vector3.new(x,6.4,dir*214),Vector3.new(2,12,22),dark,Enum.Material.Metal,tunnel)
        end
        for j=0,3 do
            local z=dir*(203+j*5)
            for _,x in {-17.85,17.85} do
                deco(tunnel,"Light",Vector3.new(x,6.5,z),Vector3.new(.42,11,.54),tint,Enum.Material.Neon)
            end
            deco(tunnel,"Light",Vector3.new(0,11.9,z),Vector3.new(36,.38,.54),tint,Enum.Material.Neon)
        end
        local board=part("Header",Vector3.new(0,13,dir*202),Vector3.new(21,3,.7),dark,nil,tunnel)
        local t=W.label(board,if dir<0 then "FUNDICIÓN" else "RECICLAJE",if dir<0 then "Salida de piezas" else "Fin del recorrido",tint)
        t.Parent.Parent.MaxDistance=95;t.Parent.Parent.StudsOffsetWorldSpace=Vector3.new(0,4,0)
    end
    for z=-192,192,24 do
        for _,dir in {-1,1} do
            deco(root,"Direction",Vector3.new(dir*.85,1.21,z),Vector3.new(2.5,.05,.38),orange,Enum.Material.Neon,nil,CFrame.Angles(0,dir*.65,0))
        end
    end
    -- Two distinct traffic zones: the central belt and private lab walkways.
    for _,x in {-23,23} do
        part("Walkway",Vector3.new(x,.48,0),Vector3.new(6,.16,440),pale)
        for z=-216,216,12 do
            deco(root,"WalkwayMarker",Vector3.new(x,.58,z),Vector3.new(.34,.06,2.7),teal,Enum.Material.Neon)
        end
    end
    local labs={}
    for i=1,config.plots do
        local side=if i<=4 then -1 else 1; local z=((i-1)%4-1.5)*120; local center=Vector3.new(side*60,0,z)
        local path=part("LabAccess",Vector3.new(side*30,.56,z),Vector3.new(12,.22,14),dark)
        for _,edge in {-6,6} do
            deco(root,"AccessGuide",path.Position+Vector3.new(0,.15,edge),Vector3.new(12,.12,.27),teal,Enum.Material.Neon)
        end
        local f=Instance.new("Model");f.Name="Lab"..i;f.Parent=root
        local function lp(n,x,y,zz,s,c,m) return part(n,center+Vector3.new(x*side,y,zz),s,c,m,f) end
        local floor=lp("Floor",0,.62,0,Vector3.new(48,.65,48),Color3.fromRGB(158,199,196))
        lp("BackWall",23.5,4.5,0,Vector3.new(1,8,48),dark)
        lp("Trim",22.95,8,0,Vector3.new(.22,.35,47),teal,Enum.Material.Neon)
        for _,zz in {-23.5,23.5} do lp("SideWall",0,2,zz,Vector3.new(47,3,.9),metal) end
        local sign=lp("LabSign",-24.25,6,-13,Vector3.new(.4,4.2,11),dark)
        sign.CFrame=CFrame.lookAt(sign.Position,sign.Position-Vector3.xAxis*side)
        sign.Size=Vector3.new(11,4.2,.4)
        local face=Instance.new("SurfaceGui");face.Name="Sign";face.CanvasSize=Vector2.new(660,252);face.Parent=sign
        local plate=Instance.new("Frame");plate.Name="Frame";plate.Size=UDim2.fromScale(1,1);plate.BackgroundColor3=dark;plate.Parent=face
        local function line(name,y,color)
            local l=Instance.new("TextLabel");l.Name=name;l.BackgroundTransparency=1;l.Position=UDim2.fromScale(.32,y);l.Size=UDim2.fromScale(.64,.38)
            l.TextScaled=true;l.Font=Enum.Font.GothamBlack;l.TextColor3=color;l.Parent=plate;return l
        end
        local nameLabel=line("Title",.1,lime);nameLabel.Text="LAB "..i
        local detailLabel=line("Owner",.52,pale);detailLabel.Text="Disponible"
        local pad=lp("Claim",-27,1,0,Vector3.new(.54,5.4,5.4),Color3.fromRGB(245,43,62),Enum.Material.Neon)
        pad.Shape=Enum.PartType.Cylinder;pad.CFrame*=CFrame.Angles(0,0,math.pi/2)
        local prompt=W.prompt(pad,"Reclamar","Laboratorio "..i);prompt.MaxActivationDistance=7
        local padTitle=W.label(pad,"RECLAMAR","Laboratorio "..i,lime)
        pad.Sign.MaxDistance=32;pad.Sign.StudsOffsetWorldSpace=Vector3.new(0,3,0)
        local assemble=lp("Assembly",-7,1.95,-10,Vector3.new(6,2,5),teal);W.label(assemble,"ENSAMBLAJE","Selecciona cuatro piezas",lime)
        local deposit=lp("Deposit",-7,1.9,10,Vector3.new(5,1.9,5),orange);W.label(deposit,"ALMACÉN","Protege las compras",orange)
        local machine=lp("Machine",10,1.42,0,Vector3.new(8,1.1,8),dark)
        local collect=lp("Collect",10,1.9,-14,Vector3.new(4,2,4),lime);local _,balance=W.label(collect,"COBRAR","0 M acumulados",lime)
        local contract=lp("Contract",10,1.9,14,Vector3.new(4,2,4),Color3.fromRGB(134,100,220));W.label(contract,"CONTRATOS","Ver encargos",Color3.fromRGB(210,185,255))
        -- Twin specimen tanks, gantries and inset approach stripes.
        local function trim(name,x,y,z0,size,color,mat,round)
            local obj=deco(f,name,center+Vector3.new(side*x,y,z0),size,color,mat,
                round and Enum.PartType.Cylinder or nil,round and CFrame.Angles(0,0,math.pi/2) or nil)
            return obj
        end
        local neon=Enum.Material.Neon
        -- Open-front incubation gantry and two hydroponic grow lamps.
        for _,signZ in {-1,1} do
            local zArm=signZ*4.6
            trim("BackWall",13,4.6,zArm,Vector3.new(1,7.2,1.1),dark,Enum.Material.Metal)
            trim("WallSignal",12.46,5,zArm,Vector3.new(.1,5,.36),teal,neon)
            local arm=trim("SideWall",13,9,zArm*.81,Vector3.new(1,2.9,1),metal)
            arm.CFrame*=CFrame.Angles(-signZ*.78,0,0)
            trim("Clamp",13,10,signZ*2.77,Vector3.new(1.12,.8,.84),orange)
        end
        trim("BackWall",13,10,0,Vector3.new(1,.72,5.4),dark)
        trim("Trim",13,9.58,0,Vector3.new(.7,.14,4.6),teal,neon)
        for _,x in {-7,4} do
            trim("SideWall",x,5.2,-21.9,Vector3.new(.42,8,.5),metal)
            trim("BackWall",x,8.75,-20.4,Vector3.new(8,.42,3.4),dark)
            trim("GrowLamp",x,8.48,-19.4,Vector3.new(7,.12,.65),lime,neon)
        end
        for _,dir in {-1,1} do
            local edge=dir*22.9
            for _,x in {-14,3,20} do
                trim("BackWall",x,4.5,edge,Vector3.new(1.8,7.5,1.8),dark,Enum.Material.Metal)
                trim("WallSignal",x,6,edge-dir,Vector3.new(.7,3,.2),teal,neon)
            end
            trim("SideWall",3,8.4,edge,Vector3.new(36,1,2),metal)
            trim("Trim",3,8.96,edge,Vector3.new(35,.14,.58),teal,neon)
            local z0=dir*8
            for _,y in {1.6,8.6} do
                trim("BackWall",19,y,z0,Vector3.new(1.2,5,5),dark,Enum.Material.Metal,true)
                trim("Trim",19,y+.12,z0,Vector3.new(.28,5.12,5.12),teal,neon,true)
            end
            local tank=trim("Glass",19,5,z0,Vector3.new(6.2,4.4,4.4),teal,Enum.Material.Glass,true)
            tank.Transparency=.58;tank.CanQuery=true;tank.CanCollide=true
            trim("Trim",19,5,z0,Vector3.new(5.9,1.5,1.5),teal,neon,true)
            for k=0,3 do
                trim("Spore",17.65,3+k*1.24,z0+math.sin(k*4),Vector3.one*(.4+.13*k),lime,neon).Shape=Enum.PartType.Ball
            end
            trim("FloorGuide",-9,1,dir*4,Vector3.new(28,.06,.18),teal,neon)
            for k=0,4 do
                local stripe=trim("Chevron",-21+k*1.6,1,dir*5.1,Vector3.new(.69,.08,1.5),dark)
                stripe.CFrame*=CFrame.Angles(0,dir*.45,0)
            end
        end
        trim("BackWall",10,.98,0,Vector3.new(.06,14,14),dark,Enum.Material.Metal,true)
        trim("Trim",10,1.03,0,Vector3.new(.06,13,13),teal,neon,true)
        trim("SideWall",10,1.08,0,Vector3.new(.06,12.4,12.4),metal,Enum.Material.Metal,true)
        local function detail(key,offset,size,color,mat,shape,rotation) return deco(f,key,offset,size,color,mat,shape,rotation) end
        for _,zz in {-22,22} do detail("FloorGuide",center+Vector3.new(0,.99,zz),Vector3.new(45,.08,.36),teal,Enum.Material.Neon) end
        for _,zz in {-14,0,14} do detail("LabWallPanel",center+Vector3.new(side*22.85,4.3,zz),Vector3.new(.19,5.8,11),metal,Enum.Material.SmoothPlastic);detail("WallSignal",center+Vector3.new(side*22.7,6.5,zz),Vector3.new(.1,.25,8),teal,Enum.Material.Neon) end
        -- Recessed light strips and a numbered console on the inner lab wall.
        for _,zOffset in {-14,14} do
            local rail=detail("ServiceRail",center+Vector3.new(side*22.54,4,zOffset),Vector3.new(.38,3.5,8.5),dark,Enum.Material.Metal)
            local lamp=Instance.new("PointLight")
            lamp.Name="LabFill";lamp.Enabled=false;lamp.Shadows=false;lamp.Range=19;lamp.Color=pale;lamp.Parent=rail
            for j=-1,1 do
                detail("WallSignal",center+Vector3.new(side*22.29,4,zOffset+j*1.75),Vector3.new(.12,2.1,.48),teal,neon,nil,CFrame.Angles(.42,0,0))
            end
        end
        local plate=detail("Sector",center+Vector3.new(side*22.54,4,0),Vector3.new(.38,3.7,9.6),dark,Enum.Material.Metal)
        local faceplate=Instance.new("SurfaceGui")
        faceplate.Face=if side==-1 then Enum.NormalId.Right else Enum.NormalId.Left
        faceplate.CanvasSize=Vector2.new(480,185);faceplate.LightInfluence=.1;faceplate.MaxDistance=80
        local sector=Instance.new("TextLabel")
        sector.Size=UDim2.fromScale(1,1);sector.BackgroundTransparency=1;sector.Font=Enum.Font.GothamBlack
        sector.TextColor3=pale;sector.TextSize=92;sector.Text=string.format("LAB  %02d",i)
        sector.Parent=faceplate;faceplate.Parent=plate
        -- Each station keeps its existing server-authoritative anchor/collider;
        -- the world-kit shell is a separate purely visual model.
        for _,station in {assemble,deposit,machine,collect,contract} do
            station.Size*=1.32;station.Transparency=1;station.CastShadow=false
            local label=station:FindFirstChild("Sign")
            if label then label.Size=UDim2.fromOffset(170,48);label.MaxDistance=24;label.StudsOffsetWorldSpace=Vector3.new(0,3.5,0);label.Frame.Title.TextSize=14;label.Frame.Detail.TextSize=11 end
        end
        local shells={}
        for _,spec in {
            {assemble,"AssemblyBench",.95},{deposit,"StorageVault",.95},
            {machine,"IncubatorStage",1.02},{collect,"Collector",.95},{contract,"ContractTerminal",.95}
        } do
            local station=spec[1]
            local shell=Art.place(f,spec[2],CFrame.new(station.Position.X,spec[3],station.Position.Z))
            shell:ScaleTo(shell:GetScale()*1.32)
            shells[station.Name]=shell
            local function extra(name,x,y,z,w,h,d,color,glow)
                return deco(shell,name,station.Position*Vector3.new(1,0,1)+Vector3.new(x,y,z),Vector3.new(w,h,d),color,if glow then neon else Enum.Material.Metal)
            end
            if station==deposit then
                for _,x in {-2.85,2.85} do
                    for _,z in {-1.55,1.55} do extra("Upright",x,3.28,z,.22,4.58,.22,metal) end
                end
                for _,y in {3.3,5.55} do extra("Shelf",0,y,0,6.2,.23,3.6,dark) end
                for j=-1,1 do
                    extra("Tray",j*1.82,3.49,0,1.68,.12,2.9,metal)
                    for _,z in {-1.48,1.48} do extra("BinLight",j*1.82,3.5,z,1.25,.08,.04,teal,true) end
                end
                extra("Beacon",0,5.72,0,5.8,.13,.35,orange,true)
                deposit.Sign.StudsOffsetWorldSpace=Vector3.new(0,5,0)
            elseif station==assemble then
                for _,x in {-2.65,2.65} do extra("Press",x,3.3,0,.42,4.3,.7,metal) end
                Art.place(shell,"ServoPress",CFrame.new(station.Position.X,5.43,station.Position.Z))
                assemble.Sign.StudsOffsetWorldSpace=Vector3.new(0,5,0)
            elseif station==contract then
                extra("Pinboard",0,4,0,6,3.25,.32,dark)
                extra("Canopy",0,5.7,0,6.3,.18,.65,Color3.fromRGB(178,109,255),true)
                for j,tint in {teal,lime,orange} do
                    local x=(j-2)*1.8
                    extra("Brief",x,4,0,1.52,2.35,.42,tint)
                    extra("Pin",x,5,0,.32,.32,.56,pale,true)
                    for row=1,3 do extra("Ink",x,4.6-row*.4,0,1.23-row*.1,.12,.45,dark) end
                end
                station.Sign.StudsOffsetWorldSpace=Vector3.new(0,5,0)
            elseif station==collect then
                extra("Vault",0,3.85,0,4.4,2.1,.8,dark)
                extra("Slot",0,3.5,0,3,.28,.86,lime,true)
                for j=-1,1 do
                    for k=0,2+j do
                        local coin=extra("Coin",j*1.16,3.1+k*.21,1.3,.2,1,1,orange,k==2+j)
                        coin.Shape=Enum.PartType.Cylinder;coin.CFrame*=CFrame.Angles(0,0,math.pi/2)
                    end
                end
                extra("Beacon",0,5,0,4.6,.22,1.1,lime,true)
                station.Sign.StudsOffsetWorldSpace=Vector3.new(0,4.6,0)
            end
        end
        labs[i]={model=f,floor=floor,sign=nameLabel,signDetail=detailLabel,assembly=assemble,deposit=deposit,machine=machine,collect=collect,contract=contract,balance=balance,spawn=center+Vector3.new(-side*11,4,0),creaturePosition=center+Vector3.new(side*10,2.38,0)}
        local lab=labs[i]
        lab.shells=shells;lab.pads={}
        for n=1,6 do
            local x=-8+9*((n-1)%3)
            local z=if n<=3 then -11 else 11
            local pad=trim("Bay"..n,x,1.04,z,Vector3.new(8,.16,8),dark,Enum.Material.Metal)
            pad:SetAttribute("Bay",n)
            local face=Instance.new("SurfaceGui");face.Name="Face";face.Face=Enum.NormalId.Top;face.CanvasSize=Vector2.new(400,400);face.Parent=pad
            local num=Instance.new("TextLabel");num.Name="Number";num.BackgroundTransparency=1;num.Size=UDim2.fromScale(1,1);num.TextSize=88;num.TextColor3=pale;num.Font=Enum.Font.GothamBlack;num.Parent=face
            for _,dir in {-1,1} do
                trim("Trim",x+dir*3.92,1.14,z,Vector3.new(.13,.1,7.9),teal,neon)
                trim("Trim",x,1.14,z+dir*3.92,Vector3.new(8,.1,.13),teal,neon)
            end
            lab.pads[n]=pad
        end
        W.layout(lab,{1,4,3,6})
        local avatar=Instance.new("ImageLabel");avatar.Name="Portrait";avatar.Size=UDim2.fromOffset(42,42);avatar.Position=UDim2.new(.5,-21,0,-44);avatar.BackgroundTransparency=1;avatar.Parent=sign.Sign.Frame
        avatar.Size=UDim2.fromOffset(174,174);avatar.Position=UDim2.fromOffset(18,39)
        lab.avatar=avatar;lab.claim=pad
        lab.crops={}
        for k,food in {"chile","baya"} do
            local x=if k==1 then -7 else 4
            local bed=lp(food,x,1.45,-19,Vector3.new(9,1,5),Color3.fromRGB(98,68,58))
            local tint=if k==1 then orange else lime
            for n=-1,1 do
                local plant=Art.place(f,if k==1 then "ChilePlant" else "BerryPlant",CFrame.new(bed.Position+Vector3.new(n*2.75,.5,0)))
                plant:SetAttribute("Crop",food)
            end
            for _,j in {-1,1} do
                trim("Irrigation",x+j*4.55,2,-19,Vector3.new(.36,.55,5.1),metal)
                trim("Reservoir",x+j*4.55,2.55,-19,Vector3.new(.18,.22,4.7),teal,neon)
                for n=-1,1 do
                    trim("Pot",x+n*2.75,2,-19+j*.96,Vector3.new(2.4,.4,.2),dark)
                end
                trim("BedRim",x,1.95,-19+j*2.43,Vector3.new(9.2,.32,.28),tint,Enum.Material.Neon)
            end
            lab.crops[food]=bed
        end
        lab.extensions={}
        for i,key in {"sol","luna"} do
            local x=if i==1 then -15.7 else 12.5
            local bed=lp(key,x,1.45,-19,Vector3.new(6,1,4.8),Color3.fromRGB(80,60,70))
            bed.CanCollide=false;bed.CanQuery=false;bed.Transparency=1
            lab.crops[key]=bed
            local plants={}
            for _,k in {-1,1} do
                local plant=Instance.new("Model");plant.Name="Sprout";plant:SetAttribute("Crop",key)
                local base=bed.Position+Vector3.new(k*1.35,.5,0)
                local function piece(n,y,size,color,shape,mat)
                    return deco(plant,n,base+Vector3.new(0,y,0),size,color,mat,shape)
                end
                piece("Stem",.86,Vector3.new(.23,1.8,.23),teal)
                for _,d in {-1,1} do
                    local leaf=piece("Leaf",.92,Vector3.new(1.32,.38,.58),lime,Enum.PartType.Ball)
                    leaf.CFrame*=CFrame.new(d*.52,0,0)*CFrame.Angles(0,0,d*.52)
                end
                local fruit=piece("Fruit",2,Vector3.one*1.26,if i==1 then Color3.fromRGB(255,190,37) else Color3.fromRGB(168,99,255),if i==1 then Enum.PartType.Ball else Enum.PartType.Block,neon)
                fruit.CFrame*=CFrame.Angles(.4,.2,.78)
                plant.WorldPivot=CFrame.new(base);table.insert(plants,plant)
            end
            lab.extensions[key]=plants
        end
        lab.garden=center+Vector3.new(0,4,-14)
        Gallery.build(labs[i],side,center)
        if i==1 then
            -- Una plantilla sin dueños ni datos de jugador, tomada de la construcción real.
            local storage=game.ReplicatedStorage
            local old=storage:FindFirstChild("MFShowcaseFloors")
            if old then old:Destroy() end
            local kit=Instance.new("Folder");kit.Name="MFShowcaseFloors"
            for _,floor in {lab.deck,lab.loft} do
                local copy=floor:Clone()
                copy:PivotTo(copy:GetPivot()-center+Vector3.new(-23,0,0))
                copy.Parent=kit
            end
            kit.Parent=storage
        end
        local consolePos=center+Vector3.new(-side*19.8,1,8.5)
        Art.place(lab.facade,"AccessConsole",CFrame.new(consolePos)*CFrame.Angles(0,math.pi/2,0))
        -- Twin strands beside the front aisle, clear of all six movable bays.
        local violet=Color3.fromRGB(153,114,255)
        lab.fusion=lp("Fusion",-17,1.85,-8,Vector3.new(5.4,1.65,5.4),dark,Enum.Material.Metal)
        W.prompt(lab.fusion,"Investigar","Fusión genética").MaxActivationDistance=7
        W.label(lab.fusion,"GENÉTICA","Fusionar mutantes",violet)
        lab.fusion.Sign.StudsOffsetWorldSpace=Vector3.new(0,6.6,0)
        for _,y in {2.78,7.45} do
            trim("GeneticSeal",-17,y,-8,Vector3.new(.38,5.15,5.15),metal,Enum.Material.Metal,true)
            trim("GeneticRim",-17,y+.05,-8,Vector3.new(.13,5.32,5.32),violet,neon,true)
        end
        local tube=trim("GeneTube",-17,5.12,-8,Vector3.new(4.48,4.56,4.56),teal,Enum.Material.Glass,true)
        tube.Transparency=.82
        for j=0,10 do
            local a=j*math.pi/5
            local y=3.25+j*.37
            local rung=trim("BasePair",-17,y,-8,Vector3.new(2.54,.09,.09),pale,neon)
            rung.CFrame*=CFrame.Angles(0,-side*a,0)
            for _,k in {-1,1} do
                local bead=trim("Gene",-17+k*1.28*math.cos(a),y,-8+k*1.28*math.sin(a),Vector3.one*.4,if k==1 then teal else violet,neon)
                bead.Shape=Enum.PartType.Ball
            end
        end
        local coral=Color3.fromRGB(255,86,97)
        lab.raid=lp("Raid",-28,1,14,Vector3.new(5,1.6,5),dark,Enum.Material.Metal)
        trim("Beacon",-28,1.85,14,Vector3.new(.18,4.7,4.7),coral,neon,true)
        trim("Lens",-28,2,14,Vector3.new(.18,4.1,4.1),dark,Enum.Material.Metal,true)
        for _,k in {-1,1} do
            trim("Fin",-27,2.25,14+k*2.2,Vector3.new(.8,3.6,.55),dark,Enum.Material.Metal)
            trim("Signal",-27,4.15,14+k*2.2,Vector3.new(.82,.45,.57),coral,neon)
        end
        W.prompt(lab.raid,"Interactuar","Incursiones").MaxActivationDistance=7
        W.label(lab.raid,"INCURSIONES","Desafío voluntario",coral)
        lab.raid.Sign.StudsOffsetWorldSpace=Vector3.new(0,5.7,0)
        lab.console=lp("Security",-19.8,3.2,8.5,Vector3.new(1.5,4.4,2.5),dark)
        lab.console.Transparency=1
        W.prompt(lab.console,"Privatizar","Acceso").MaxActivationDistance=6
        lab.signal=lp("AccessLight",-24.1,9.45,0,Vector3.new(.28,.32,12),teal,neon)
        for _,k in {-1,1} do
            local z=k*15.5
            trim("Canopy",-24.3,9.5,z,Vector3.new(4,.52,17),dark,Enum.Material.Metal)
            trim("Eave",-26.2,9.3,z,Vector3.new(.2,.18,16),teal,neon)
            for j=1,4 do
                trim("Intake",-23.87,2+j*1.3,k*19.7,Vector3.new(.42,.58,5.4),metal,Enum.Material.Metal)
            end
            trim("Buttress",-24.7,5,k*22.8,Vector3.new(2,9,1.45),dark,Enum.Material.Metal)
            trim("RunningLight",-25.76,5,k*22.8,Vector3.new(.14,6,.4),orange,neon)
        end
        W.applyTheme(labs[i],"industrial")
    end
    local stand=Instance.new("Model");stand.Name="Brote";stand.Parent=root
    local function shop(n,x,y,z,w,h,d,c,mat,shape)
        return deco(stand,n,Vector3.new(-45+x,y,z),Vector3.new(w,h,d),c,mat,shape)
    end
    local counter=part("Counter",Vector3.new(-45,1.7,-3),Vector3.new(13,2.8,2.6),dark,Enum.Material.Metal,stand)
    shop("Edge",0,3.17,-3,13.5,.22,3,lime,Enum.Material.Neon)
    for _,x in {-6,6} do shop("Post",x,4,0,.65,8,.65,metal) end
    for j=-4,4 do
        local color=if j%2==0 then teal else pale
        shop("Canopy",j*1.55,8.65,-1,1.55,.55,9,color)
        shop("Fringe",j*1.55,8.1,-5.25,1.55,.95,.48,color)
    end
    local ball=Enum.PartType.Ball
    shop("Apron",0,3.3,0,3.2,3,2.4,teal,nil,ball)
    shop("Head",0,5.55,-.4,4,3.3,3.2,lime,nil,ball)
    shop("Visor",0,5.55,-1.86,3.1,1.62,.72,dark,nil,ball)
    for _,k in {-1,1} do
        shop("Eye",k*.65,5.58,-2.23,.32,.6,.2,teal,Enum.Material.Neon,ball)
        shop("Leaf",k*.65,7.42,-.4,1.9,.64,.86,teal,nil,ball).CFrame*=CFrame.Angles(0,0,k*.55)
        shop("Glove",k*1.8,3.72,-2,1.12,1.12,1.12,lime,nil,ball)
        Art.place(stand,if k<0 then "ChilePlant" else "BerryPlant",CFrame.new(-45+k*4.6,3.3,-3))
    end
    local tag=W.label(counter,"BROTE","Herramientas de cultivo",lime)
    tag.Parent.Parent.StudsOffsetWorldSpace=Vector3.new(0,9,0)
    local reactor=part("Reactor",Vector3.new(45,1.65,0),Vector3.new(2.6,3.8,3.8),dark,Enum.Material.Metal)
    reactor.Shape=Enum.PartType.Cylinder;reactor.CFrame*=CFrame.Angles(0,0,math.pi/2)
    reactor.Transparency=1;reactor.CastShadow=false
    Art.place(root,"Reactor",CFrame.new(45,0,0))
    local core=deco(root,"ReactorLabelAnchor",Vector3.new(45,3.95,0),Vector3.new(.1,.1,.1),lime,Enum.Material.SmoothPlastic)
    core.Transparency=1
    W.label(core,"REACTOR","Suerte comunitaria",lime)
    local park=Instance.new("Model");park.Name="PlazaBrote";park.Parent=root
    local function plaza(name,x,y,z,w,h,d,color,material)
        return part(name,Vector3.new(x,y,120+z),Vector3.new(w,h,d),color,material,park)
    end
    local spawn=workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation",workspace)
    spawn.Position=Vector3.new(-51,.6,120);spawn.Size=Vector3.new(8,.5,8);spawn.Transparency=1;spawn.CanCollide=false;spawn.Neutral=true
    for _,o in spawn:GetChildren() do if o:IsA("Decal") then o.Transparency=1 end end
    for j,color in {dark,teal,metal} do
        local ring=plaza("Arrival",-51,.43+j*.1,0,.14,13-j,13-j,color,if j==2 then Enum.Material.Neon else Enum.Material.Slate)
        ring.Shape=Enum.PartType.Cylinder;ring.CFrame*=CFrame.Angles(0,0,math.pi/2)
    end
    local boards={}
    for _,k in {-1,1} do
        local accent=if k<0 then lime else orange
        local panel=plaza("Ranking",-74,7,k*8,14,12,.65,dark)
        panel.CFrame=CFrame.lookAt(panel.Position,Vector3.new(-51,7,120))
        local face=Instance.new("SurfaceGui");face.CanvasSize=Vector2.new(700,600);face.Parent=panel
        local rows={}
        for n=0,8 do
            local t=Instance.new("TextLabel");t.Size=UDim2.fromOffset(664,if n==0 then 70 else 53)
            t.Position=UDim2.fromOffset(18,if n==0 then 13 else 36+n*61)
            t.BackgroundColor3=if n==0 then accent elseif n%2==0 then metal else dark
            t.TextColor3=if n==0 then dark elseif n==1 then accent else pale
            t.Font=Enum.Font.GothamBold;t.TextSize=if n==0 then 38 else 31
            t.Text=if n==0 then (if k<0 then "MUTACOINS" else "ROBUX GASTADOS").."  •  GLOBAL" else ""
            t.Parent=face;rows[n]=t
        end
        boards[if k<0 then "cash" else "spent"]=rows
        for _,x in {-59,-42} do
            plaza("Planter",x,1,k*9,6,1.6,2,dark)
            for j=-1,1 do
                local bush=plaza("Hedge",x+j*1.72,2,k*9,2.35,2.35,2.35,if j==0 then lime else teal)
                bush.Shape=Enum.PartType.Ball
            end
        end
        plaza("Seat",-51,1.6,k*9,7,.5,2,orange,Enum.Material.Wood)
        plaza("Back",-51,2.3,k*10,7,2,.45,metal)
        for j=-1,1,2 do plaza("Foot",-51+j*2.6,.94,k*9,.4,1.2,1.6,dark) end
        plaza("Lamp",-64,4,k*11,.45,8,.45,dark)
        local globe=plaza("Lantern",-64,8,k*11,2,2,2,accent,Enum.Material.Neon);globe.Shape=Enum.PartType.Ball
    end
    -- Perimeter planting and alternating light pylons keep the central walkways clear.
    for _,side in {-1,1} do
        for z=-216,216,24 do
            local x=side*89
            part("Border",Vector3.new(x,1.1,z),Vector3.new(4,1.6,24),dark)
            deco(root,"LightStrip",Vector3.new(x,2,z),Vector3.new(.5,.2,22),teal,Enum.Material.Neon)
            for j=1,3 do
                local y=3+((z/24+j*3)%5)
                local shard=deco(root,"Crystal",Vector3.new(x,1.9+y/2,z+j*3-6),Vector3.new(1.6,y,1.6),if j==2 then teal else metal,Enum.Material.Glass)
                shard.CFrame*=CFrame.Angles(.15*j,math.pi/4,0)
            end
        end
    end
    -- Basalt valley. Deterministic scenery, independent from the economy RNG.
    local valley=Instance.new("Folder");valley.Name="SporeValley";valley.Parent=root
    local rng=Random.new(871)
    local rgb=Color3.fromRGB
    local v=Vector3.new
    local grass=rgb(75,167,119)
    local function scenery(name,pos,size,tint,mat,shape,rot)
        local p=deco(valley,name,pos,size,tint,mat or Enum.Material.SmoothPlastic,shape,rot)
        if name=="Basalt" or name=="Moss" or name=="Peak" or name=="Summit" or name=="Bark" or name=="LampPost" or name=="Shrub" or name=="Crown" or name=="Garden" or name=="ServicePath" then
            p.CanQuery=true;p.CanCollide=true
        end
        return p
    end
    local function bluff(x,z,width,h)
        local yaw=CFrame.Angles(0,rng:NextNumber(-.55,.55),0)
        local stone=if h>24 then rgb(48,54,76) else rgb(75,115,133)
        if h>24 then
            local ridge=yaw*CFrame.Angles(.12,0,.16)
            h=math.floor(h*.83)
            scenery("Peak",v(x,h-1,z),v(width*.65,h*.55,width*.64),stone,Enum.Material.Slate,nil,ridge)
            scenery("Summit",v(x,h-1,z)+ridge.UpVector*h*.275,v(width*.66,1.3,width*.65),rgb(125,202,154),Enum.Material.Grass,nil,ridge)
        end
        local rock=scenery("Basalt",v(x,h*.5-3,z),v(width,h+4,width),stone,Enum.Material.Slate,nil,yaw)
        if h>100 then
            -- Frentes de granito inclinados para romper la silueta plana.
            rock.CastShadow=false
            local along=math.abs(x)>145
            local dir=if along then v(math.sign(x),0,0) else v(0,0,math.sign(z))
            for k=1,2 do
                local offset=if along then v(0,0,12*k-20) else v(12*k-20,0,0)
                local ht=h*(.36+.12*math.cos(x+z+k*7)+k*.11)
                local lean=if along then CFrame.Angles(0,.42*k,-dir.X*.19) else CFrame.Angles(dir.Z*.19,.42*k,0)
                local cliff=scenery("Granite",v(x,ht*.43,z)-dir*(18+k*4)+offset,v(25,ht,26),rgb(53+8*k,65+9*k,86+9*k),Enum.Material.Granite,nil,lean)
                cliff.CastShadow=false;cliff.CanCollide=true;cliff.CanQuery=true
            end
        end
        scenery("Moss",v(x,h-1,z),v(width+.35,2.4,width+.35),grass,Enum.Material.Grass,nil,yaw)
    end
    local function tree(x,z,k)
        local foot=v(x,.36,z)
        local ball=Enum.PartType.Ball
        scenery("Bark",foot+v(0,3.7,0)*k,v(1.45,8,1.45)*k,rgb(77,65,71),Enum.Material.Wood)
        local mint=rng:NextInteger(0,1)==1
        for j=-1,1 do
            local tint=if j==0 then (if mint then rgb(87,222,151) else rgb(170,222,83)) else (if mint then rgb(26,152,131) else rgb(83,173,88))
            scenery("Crown",foot+v(j*2.45,9.6-math.abs(j)*2.3,j*1.1)*k,v(6.6,6.9,6.7)*k,tint,nil,ball)
        end
        for _,d in {-1,1} do
            scenery("Pod",foot+v(2.45*d,4.25,-1.35+d*1.1)*k,v(.88,1.4,.88)*k,if mint then teal else orange,Enum.Material.Neon,ball)
        end
    end
    for _,side in {-1,1} do
        for j=-7,7 do
            bluff(side*154,j*37,46,rng:NextInteger(172,199))
            bluff(side*119,j*36,35,rng:NextInteger(7,19))
            tree(side*96,j*32,rng:NextNumber(1.1,1.85))
        end
        for j=-3,3 do
            bluff(j*38,side*293,52,rng:NextInteger(172,199))
            bluff(j*36,side*260,36,rng:NextInteger(8,22))
            tree(j*30,side*232,rng:NextNumber(1,1.6))
        end
        for _,z in {-120,0,120} do
            for _,dir in {-1,1} do
                local row=z+dir*23
                scenery("Garden",v(57*side,.31,row),v(55,.19,19),grass,Enum.Material.Grass)
                for j=0,3 do
                    local x=side*(37+j*13)
                    if row==143 and side==-1 and j==0 then x=-44 end
                    tree(x,row+rng:NextNumber(-3,3),rng:NextNumber(.75,1.38))
                    scenery("Shrub",v(x+4,.8,row+3),v(5,3,4),rgb(132,202,80),nil,Enum.PartType.Ball)
                end
                local mast=v(side*29,0,if row==143 and side==-1 then 134 else row)
                scenery("LampPost",mast+v(0,4,0),v(.65,8,.65),dark,Enum.Material.Metal)
                scenery("Beacon",mast+v(0,8,0),v(1.1,2,1.1),orange,Enum.Material.Neon)
                scenery("Cap",mast+v(0,9.2,0),v(1.6,.45,1.6),dark)
            end
            scenery("ServicePath",v(side*54,.34,z),v(56,.14,21),metal,Enum.Material.Concrete)
            for _,d in {-1,1} do
                scenery("Route",v(side*54,.43,z+d*9.8),v(56,.06,.35),orange)
            end
        end
    end
    -- Walkable grass continues to the cliffs behind the labs.
    for _,side in {-1,1} do
        part("ValleyFloor",v(side*116,-.3,0),v(48,1,470),grass,Enum.Material.Grass)
        part("ValleyFloor",v(0,-.3,side*256),v(282,1,48),grass,Enum.Material.Grass)
        for z=-195,195,30 do
            for k=-1,1 do
                local h=2.5+1.3*math.cos(z+k)
                local crystal=scenery("Geode",v(side*(89+k*1.4),h/2,z+k),v(1.2,h,1.2),if k==0 then teal else rgb(158,137,248),Enum.Material.Neon,nil,CFrame.Angles(0,.8,k*.32))
                crystal.CanQuery=true;crystal.CanCollide=true
            end
        end
    end
    local offers=Instance.new("Folder");offers.Name="Offers";offers.Parent=root
    local zones=require(game.ReplicatedStorage.MutantFactoryShared.Progression).zones
    local islands=require(script.Parent.SkyIsles).build(root,W,Art,zones)
    -- Neon inlays and narrow details never need separate shadow maps.
    for _,obj in root:GetDescendants() do
        if obj:IsA("BasePart") then
            local size=obj.Size
            if obj.Position.Y>100 or obj.Material==Enum.Material.Neon or obj.Transparency>=.95
                or math.max(size.X,size.Y,size.Z)<2 or (not obj.CanCollide and math.min(size.X,size.Y,size.Z)<.35) then
                obj.CastShadow=false
            end
        end
    end
    local arrival=require(script.Parent.Bounds).build(root,spawn)
    return {islands=islands,boards=boards,arrival=arrival,root=root,counter=counter,labs=labs,offers=offers,belt=belt,reactor=reactor,reactorCore=core}
end
return W
