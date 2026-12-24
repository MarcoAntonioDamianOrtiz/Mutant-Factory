local W={}
local Gallery=require(script.Parent.Gallery)
local Art=require(game:GetService("ReplicatedStorage"):WaitForChild("MutantFactoryShared"):WaitForChild("WorldArt"))
local teal=Color3.fromRGB(31,198,181); local dark=Color3.fromRGB(36,53,68); local metal=Color3.fromRGB(84,112,132); local pale=Color3.fromRGB(213,231,225); local orange=Color3.fromRGB(255,173,68); local lime=Color3.fromRGB(174,241,96)
function W.part(parent,name,pos,size,color,material)
    local p=Instance.new("Part"); p.Name=name;p.Anchored=true;p.Size=size;p.Position=pos;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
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
    Gallery.theme(lab,id)
    lab.model:SetAttribute("MFTheme",id)
end
function W.label(part,title,detail,color)
    local g=Instance.new("BillboardGui");g.Name="Sign";g.Size=UDim2.fromOffset(220,65);g.StudsOffset=Vector3.new(0,3,0);g.AlwaysOnTop=false;g.MaxDistance=55;g.Parent=part
    local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=dark;f.BackgroundTransparency=.08;f.BorderSizePixel=0;f.Parent=g
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=f
    local t=Instance.new("TextLabel");t.Name="Title";t.Size=UDim2.new(1,-8,.52,0);t.Position=UDim2.fromOffset(4,2);t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold;t.TextSize=18;t.TextColor3=color or lime;t.Text=title;t.TextWrapped=true;t.Parent=f
    local d=Instance.new("TextLabel");d.Name="Detail";d.Size=UDim2.new(1,-8,.48,-3);d.Position=UDim2.new(0,4,.52,0);d.BackgroundTransparency=1;d.Font=Enum.Font.GothamMedium;d.TextSize=14;d.TextColor3=Color3.new(1,1,1);d.Text=detail or "";d.TextWrapped=true;d.Parent=f
    return t,d
end
function W.prompt(part,action,object)
    local p=Instance.new("ProximityPrompt");p.Name="Interact";p.ActionText=action;p.ObjectText=object;p.MaxActivationDistance=10;p.RequiresLineOfSight=false;p.HoldDuration=0;p.Parent=part;return p
end
function W.build()
    local existing=workspace:FindFirstChild("MutantFactoryMap");if existing and existing:GetAttribute("GeneratedByMF") then existing:Destroy() end
    local root=Instance.new("Folder");root.Name="MutantFactoryMap";root:SetAttribute("GeneratedByMF",true);root.Parent=workspace
    local function part(name,pos,size,color,mat,parent) return W.part(parent or root,name,pos,size,color,mat) end
    local function deco(parent,name,pos,size,color,mat,shape,rotation)
        local p=part(name,pos,size,color,mat,parent);p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
        if shape then p.Shape=shape end;if rotation then p.CFrame*=rotation end;return p
    end
    part("Foundation",Vector3.new(0,.15,0),Vector3.new(184,.3,304),pale)
    part("Avenue",Vector3.new(0,.36,0),Vector3.new(44,.2,296),metal)
    local belt=part("Conveyor",Vector3.new(0,.75,0),Vector3.new(35,.7,76),dark)
    for i=1,7 do local x=(i-4)*4.7;part("Lane",Vector3.new(x,1.12,0),Vector3.new(4.15,.12,75),i%2==0 and Color3.fromRGB(72,97,109) or Color3.fromRGB(52,76,89)) end
    for _,x in {-18.2,18.2} do part("BeltEdge",Vector3.new(x,.95,0),Vector3.new(.65,1.1,77),orange) end
    -- Industrial toy track: inset bands, guide lights and end-cap rollers.
    for _,x in {-17.6,17.6} do
        deco(root,"GuideLight",Vector3.new(x,1.55,0),Vector3.new(.22,.18,74),teal,Enum.Material.Neon)
        for z=-32,32,8 do deco(root,"HazardStripe",Vector3.new(x,1.48,z),Vector3.new(1,.12,1.2),dark,Enum.Material.SmoothPlastic) end
    end
    for _,z in {-37.6,37.6} do deco(root,"Roller",Vector3.new(0,.95,z),Vector3.new(34,.8,.8),metal,Enum.Material.Metal,Enum.PartType.Cylinder) end
    local entry=part("Entry",Vector3.new(0,1,-45),Vector3.new(35,1,4),teal);W.label(entry,"MUTANT FACTORY","TRANSPORTADOR // compra visible",lime)
    local exit=part("Exit",Vector3.new(0,1,42),Vector3.new(35,1,4),teal);W.label(exit,"HUERTO","Cosecha y experimenta",lime)
    Art.place(root,"ConveyorGate",CFrame.new(0,0,-39.5))
    -- Two distinct traffic zones: the central belt and private lab walkways.
    for _,x in {-23,23} do
        part("Walkway",Vector3.new(x,.48,0),Vector3.new(6,.16,294),pale)
        for z=-142,142,12 do
            deco(root,"WalkwayMarker",Vector3.new(x,.58,z),Vector3.new(.34,.06,2.7),teal,Enum.Material.Neon)
        end
    end
    local labs={}
    for i=1,6 do
        local side=if i<=3 then -1 else 1; local z=((i-1)%3-1)*120; local center=Vector3.new(side*60,0,z)
        local path=part("LabAccess",Vector3.new(side*30,.56,z),Vector3.new(12,.22,14),dark)
        for _,edge in {-6,6} do
            deco(root,"AccessGuide",path.Position+Vector3.new(0,.15,edge),Vector3.new(12,.12,.27),teal,Enum.Material.Neon)
        end
        local f=Instance.new("Model");f.Name="Lab"..i;f.Parent=root
        local function lp(n,x,y,zz,s,c,m) return part(n,center+Vector3.new(x*side,y,zz),s,c,m,f) end
        local floor=lp("Floor",0,.62,0,Vector3.new(48,.65,48),Color3.fromRGB(158,199,196))
        lp("BackWall",23.5,4.5,0,Vector3.new(1,8,48),dark)
        lp("Trim",22.95,8,0,Vector3.new(.22,.35,47),teal,Enum.Material.Neon)
        for _,zz in {-23.5,23.5} do lp("SideWall",5,2,zz,Vector3.new(37,3,.9),metal) end
        local sign=lp("LabSign",-21,2,-17,Vector3.new(3,3,3),dark); local nameLabel,detailLabel=W.label(sign,"LAB "..i,"Disponible",lime);sign.Sign.MaxDistance=48
        local assemble=lp("Assembly",-7,1.95,-10,Vector3.new(6,2,5),teal);W.label(assemble,"ENSAMBLAJE","Selecciona cuatro piezas",lime)
        local deposit=lp("Deposit",-7,1.9,10,Vector3.new(5,1.9,5),orange);W.label(deposit,"DEPOSITO","Protege las compras",orange)
        local machine=lp("Machine",10,1.42,0,Vector3.new(8,1.1,8),dark)
        local collect=lp("Collect",10,1.9,-14,Vector3.new(4,2,4),lime);local _,balance=W.label(collect,"COBRAR","0 M acumulados",lime)
        local contract=lp("Contract",10,1.9,14,Vector3.new(4,2,4),Color3.fromRGB(134,100,220));W.label(contract,"CONTRATO","Demuestra Inferno",Color3.fromRGB(210,185,255))
        -- Twin specimen tanks, gantries and inset approach stripes.
        local function trim(name,x,y,z0,size,color,mat,round)
            local obj=deco(f,name,center+Vector3.new(side*x,y,z0),size,color,mat,
                round and Enum.PartType.Cylinder or nil,round and CFrame.Angles(0,0,math.pi/2) or nil)
            return obj
        end
        local neon=Enum.Material.Neon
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
            trim("Glass",19,5,z0,Vector3.new(6.2,4.4,4.4),teal,Enum.Material.Glass,true).Transparency=.58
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
        -- Each station keeps its existing server-authoritative anchor/collider;
        -- the world-kit shell is a separate purely visual model.
        for _,station in {assemble,deposit,machine,collect,contract} do
            station.Size*=1.32;station.Transparency=1;station.CastShadow=false
            local label=station:FindFirstChild("Sign")
            if label then label.Size=UDim2.fromOffset(170,48);label.MaxDistance=24;label.StudsOffset=Vector3.new(0,3.5,0);label.Frame.Title.TextSize=14;label.Frame.Detail.TextSize=11 end
        end
        for _,spec in {
            {assemble,"AssemblyBench",.95},{deposit,"StorageVault",.95},
            {machine,"IncubatorStage",1.02},{collect,"Collector",.95},{contract,"ContractTerminal",.95}
        } do
            local station=spec[1]
            local shell=Art.place(f,spec[2],CFrame.new(station.Position.X,spec[3],station.Position.Z))
            shell:ScaleTo(shell:GetScale()*1.32)
        end
        labs[i]={model=f,floor=floor,sign=nameLabel,signDetail=detailLabel,assembly=assemble,deposit=deposit,machine=machine,collect=collect,contract=contract,balance=balance,spawn=center+Vector3.new(-side*11,4,0),creaturePosition=center+Vector3.new(side*10,2.38,0)}
        Gallery.build(labs[i],side,center)
        W.applyTheme(labs[i],"industrial")
    end
    local stations={}
    for i,z in {-60,60} do
        local x=if i==1 then -56 else 56
        local color=if i==1 then lime else Color3.fromRGB(191,145,255)
        local site=Instance.new("Model");site.Name="Research"..i;site.Parent=root
        local function disc(y,d,h,c,mat)
            return deco(site,"Ring",Vector3.new(x,y,z),Vector3.new(h,d,d),c,mat,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
        end
        disc(.36,32,.1,dark,Enum.Material.Metal)
        disc(.43,30,.1,color,Enum.Material.Neon)
        disc(.5,29,.1,metal,Enum.Material.Metal)
        for j=0,7 do
            local angle=j*math.pi/4
            local pos=Vector3.new(x+12*math.cos(angle),0,z+12*math.sin(angle))
            deco(site,"Beacon",pos+Vector3.new(0,2,0),Vector3.new(1,3,1),dark)
            deco(site,"Signal",pos+Vector3.new(0,4,0),Vector3.new(.7,1,.7),color,Enum.Material.Neon)
        end
        Art.place(site,if i==1 then "GenePod" else "HelixBeacon",CFrame.new(x,.56,z))
        local console=part("Terminal",Vector3.new(x,1.65,z-5),Vector3.new(4,2.3,2),dark,Enum.Material.Metal,site)
        deco(site,"Screen",console.Position+Vector3.new(0,1.2,0),Vector3.new(3.7,.2,1.8),color,Enum.Material.Neon)
        W.label(console,if i==1 then "BIOCULTIVO" else "GENÉTICA",if i==1 then "Rango 1 · Chile" else "Rango 3 · Baya",color)
        stations[i]=console
    end
    local crops={}
    for index,name in {"chile","baya"} do
        local x=if index==1 then -10 else 10;local soil=part(name,Vector3.new(x,.8,57),Vector3.new(15,1,14),Color3.fromRGB(107,82,58)); W.label(soil,if name=="chile" then "CHILE BOOM" else "BAYA CHISPA","Cosechar alimento",if name=="chile" then orange else lime)
        for a=1,3 do for b=1,2 do
            local pos=Vector3.new(x+(a-2)*4,1.31,53+b*3)
            Art.place(root,if name=="chile" then "ChilePlant" else "BerryPlant",CFrame.new(pos))
        end end
        for _,dx in {-7.3,7.3} do deco(root,"PlanterRim",Vector3.new(x+dx,1.25,57),Vector3.new(.38,.65,14),metal,Enum.Material.SmoothPlastic) end
        crops[name]=soil
    end
    local reactor=part("Reactor",Vector3.new(0,1.65,49),Vector3.new(2.6,3.8,3.8),dark,Enum.Material.Metal)
    reactor.Shape=Enum.PartType.Cylinder;reactor.CFrame*=CFrame.Angles(0,0,math.pi/2)
    reactor.Transparency=1;reactor.CastShadow=false
    Art.place(root,"Reactor",CFrame.new(0,0,49))
    local core=deco(root,"ReactorLabelAnchor",Vector3.new(0,3.95,49),Vector3.new(.1,.1,.1),lime,Enum.Material.SmoothPlastic)
    core.Transparency=1
    W.label(core,"REACTOR","Suerte comunitaria",lime)
    local spawn=workspace:FindFirstChildOfClass("SpawnLocation"); if spawn then spawn.Position=Vector3.new(0,1,-57);spawn.Size=Vector3.new(9,1,9);spawn.Color=teal;spawn.Material=Enum.Material.SmoothPlastic end
    local offers=Instance.new("Folder");offers.Name="Offers";offers.Parent=root
    return {root=root,research=stations,labs=labs,crops=crops,offers=offers,belt=belt,reactor=reactor,reactorCore=core}
end
return W
