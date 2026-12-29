-- Production bonuses are exclusive per equipped lab.
local T={}
T.order={"industrial","bioluminescente","volcanico","crio","aurora","celestial","dorada"}
T.price=3500
T.themes={
    industrial={name="Industrial",description="Estilo inicial",floor=Color3.fromRGB(158,199,196),wall=Color3.fromRGB(36,53,68),accent=Color3.fromRGB(31,198,181),panel=Color3.fromRGB(84,112,132)},
    bioluminescente={name="Bioluminiscente",description="3 contratos · +5% de producción",floor=Color3.fromRGB(114,174,125),wall=Color3.fromRGB(25,59,47),accent=Color3.fromRGB(174,244,101),panel=Color3.fromRGB(57,110,84)},
    volcanico={name="Volcánico",description="3.500 M · +8% de producción",floor=Color3.fromRGB(108,66,61),wall=Color3.fromRGB(51,27,37),accent=Color3.fromRGB(255,113,48),panel=Color3.fromRGB(142,58,42)},
    crio={name="Criogénico",description="9 contratos · +10% de producción",floor=Color3.fromRGB(176,225,254),wall=Color3.fromRGB(28,59,95),accent=Color3.fromRGB(115,239,255),panel=Color3.fromRGB(78,154,211)},
    celestial={name="Celestial",description="20 contratos · +15% de producción",floor=Color3.fromRGB(223,213,255),wall=Color3.fromRGB(53,61,135),accent=Color3.fromRGB(255,230,150),panel=Color3.fromRGB(135,139,224)},
    aurora={name="Aurora",description="15 contratos · +15% de producción",floor=Color3.fromRGB(173,167,225),wall=Color3.fromRGB(44,34,84),accent=Color3.fromRGB(200,150,255),panel=Color3.fromRGB(102,78,158)},
    dorada={name="Dorada",description="Pase exclusivo · +15% de producción",floor=Color3.fromRGB(218,177,96),wall=Color3.fromRGB(84,64,38),accent=Color3.fromRGB(255,216,91),panel=Color3.fromRGB(150,113,49)},
}
function T.canEquip(id,contractsDone,goldOwned,volcano)
    if id=="volcanico" then return volcano==true end
    if id=="crio" or id=="celestial" then return type(contractsDone)=="number" and contractsDone>=(if id=="crio" then 9 else 20) end
    return id=="industrial" or (id=="bioluminescente" and type(contractsDone)=="number" and contractsDone>=3) or (id=="aurora" and type(contractsDone)=="number" and contractsDone>=15) or (id=="dorada" and goldOwned==true)
end
function T.bonus(p)
    if not T.canEquip(p.theme,p.contractsDone,p.goldOwned,p.volcano) then return 0 end
    if p.theme=="volcanico" then return 8 end
    if p.theme=="crio" then return 10 end
    if p.theme=="celestial" then return 15 end
    if p.theme=="bioluminescente" then return 5 end
    return if p.theme=="dorada" or p.theme=="aurora" then 15 else 0
end
function T.entrance(lab,side,center)
    local neon=Enum.Material.Neon
    local function pos(x,y,z) return center+Vector3.new(side*x,y,z) end
    local function part(parent,name,x,y,z,w,h,d,role,solid)
        local p=Instance.new("Part")
        p.Anchored=true;p.Name=name;p.Position=pos(x,y,z);p.Size=Vector3.new(w,h,d)
        p.CanCollide=solid==true;p.CanTouch=false;p.CanQuery=solid==true
        p.Material=if role=="accent" then neon else Enum.Material.Metal
        p:SetAttribute("Finish",role);p.Color=T.themes.industrial[role];p.Parent=parent
        return p
    end
    lab.side=side
    local facade=Instance.new("Model");facade.Name="Facade";facade.Parent=lab.model
    lab.facade=facade;lab.doors={};lab.entry=pos(-23,4,0)
    for _,k in {-1,1} do
        part(facade,"Wing",-23,4.6,k*15.4,1.3,8.8,17.2,"panel",true)
        part(facade,"Pillar",-23,5.5,k*7,2,9,1.5,"wall",true)
        part(facade,"Guide",-24.05,5.5,k*7,.18,7,.4,"accent")
        local door=part(facade,"Slide",-23,4.9,k*3.2,.55,7.9,6.44,"wall",true)
        door.Material=Enum.Material.Metal
        for _,face in {Enum.NormalId.Left,Enum.NormalId.Right} do
            local panel=Instance.new("SurfaceGui");panel.Face=face;panel.CanvasSize=Vector2.new(310,400);panel.Parent=door
            for j=1,5 do
                local bar=Instance.new("Frame");bar.BorderSizePixel=0
                bar.Size=UDim2.fromScale(if j==3 then .88 else .74,if j==3 then .036 else .022)
                bar.Position=UDim2.fromScale(if j==3 then .06 else .13,j/6)
                bar.BackgroundColor3=if j==3 then Color3.fromRGB(97,242,221) else Color3.fromRGB(21,36,53)
                bar.Parent=panel
            end
        end
        table.insert(lab.doors,{door,door.Position,door.Position+Vector3.new(0,0,k*6.25)})
        for j=1,3 do
            local slash=part(facade,"Fin",-23.8,4.6,k*(8+j*1.55),.3,4.2,.6,"accent")
            slash.CFrame*=CFrame.Angles(k*.38,0,0)
        end
    end
    part(facade,"Header",-23,9.9,0,2,2,48,"wall")
    part(facade,"Strip",-24.1,9.6,0,.25,.26,25,"accent")
    local badge=part(facade,"Crest",-24.4,10,0,.64,3.3,3.3,"panel")
    badge.CFrame*=CFrame.Angles(math.pi/4,0,0)
    lab.badge=part(facade,"Core",-24.85,10,0,.45,1.95,1.95,"accent")
end
function T.finishEntrance(lab,id)
    local t=T.themes[id] or T.themes.industrial
    local old=lab.facade:FindFirstChild("Signature")
    if old then old:Destroy() end
    local group=Instance.new("Model");group.Name="Signature"
    local function detail(name,x,y,z,w,h,d,role,angle,shape)
        local p=Instance.new("Part")
        p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
        p.CFrame=CFrame.new(lab.entry+Vector3.new(-lab.side*x,y-4,z))*CFrame.Angles(angle or 0,0,0)
        p.Size=Vector3.new(w,h,d);p.Shape=shape or Enum.PartType.Block
        p.Color=t[role];p.Material=if role=="accent" then Enum.Material.Neon else Enum.Material.Metal
        p.Parent=group;return p
    end
    for _,k in {-1,1} do
        local gold=id=="dorada"
        local x=k*20.5
        detail("Buttress",.4,5.7,x,1.9,10.2,2.6,"wall")
        detail("Spine",1.43,5.7,x,.18,8.4,.42,"accent")
        for _,y in {1.5,9.8} do
            detail("Collar",.5,y,x,2.4,.54,3.1,"panel")
            detail("Inlay",1.76,y,x,.1,.18,2.95,"accent")
        end
        detail("Runway",-5,1.07,k*4.2,10,.08,.18,"accent")
        if gold then
            for j=1,4 do
                local h=3+j*1.14
                local z=k*(12+j*2)
                local blade=detail("AureateFin",.65,10+h/2,z,1.35,h,1.4,"panel",-k*.18)
                blade.Color=Color3.fromRGB(219,151,40);blade.Reflectance=.22
                detail("Filament",1.4,10+h/2,z,.15,h*.92,.22,"accent",-k*.18)
            end
            for j=1,3 do
                local plate=detail("Sunplate",1.5,2.6+j*1.6,x,.4,1.5,1.5,"panel",math.pi/4)
                plate.Color=Color3.fromRGB(255,183,58)
                detail("Sunstone",1.78,2.6+j*1.6,x,.21,.85,.85,"accent",math.pi/4)
            end
        elseif id=="bioluminescente" then
            for j=1,5 do
                detail("Pearl",1.6,1.9+j*1.35,x+.8*math.sin(j*2),.65,.85,.65,"accent",0,Enum.PartType.Ball)
            end
        end
        local lamp=detail("Sill",1.2,1.14,k*6,.8,.24,1.8,"accent")
        local light=Instance.new("PointLight")
        light.Name="Welcome";light.Color=t.accent;light.Range=13;light.Brightness=if lab.open then 2 else .85;light.Parent=lamp
        if id=="bioluminescente" then
            for j=1,3 do
                local z=k*(6+j*2.6)
                local h=2+j*.85
                detail("Stem",.1,10.8+h/2,z,.65,h,.65,"panel")
                detail("Spore",.1,10.7+h,z,2.9,1.7,2.9,"accent",0,Enum.PartType.Ball)
                detail("Cap",.1,11.4+h,z,3.7,1.65,3.9,"floor",k*.2,Enum.PartType.Ball)
            end
        elseif id=="aurora" then
            for j=1,4 do
                local h=2+j*1.12
                local z=k*(4+j*2.4)
                detail("Prism",0,10.6+h/2,z,1.6,h,1.65,"panel",-k*.38)
                detail("Facet",.85,10.6+h/2,z,.16,h,.6,"accent",-k*.38)
            end
        elseif id=="volcanico" or id=="crio" or id=="celestial" then
            for j=1,4 do
                local z=k*(5+j*3.4)
                local h=if id=="volcanico" then 3+j%2*2 elseif id=="crio" then 8-j else 4+math.sin(j)*2
                local angle=if id=="crio" then k*.32 else 0
                detail("Spire",0,10+h/2,z,1.65,h,1.55,"panel",angle)
                detail("Core",1,10+h/2,z,.45,h*.84,.45,"accent",angle)
                detail("Gem",0,10+h,z,1.9,1.9,1.9,"accent",if id=="volcanico" then 0 else math.pi/4)
                if id=="celestial" then detail("Halo",0,11.9+h,z,2,.18,3.3,"floor",0) end
            end
        elseif id=="dorada" then
            detail("Wing",.25,12.4,k*9,1.6,1.4,11,"floor",-k*.22)
            for j=1,3 do
                detail("Crown",.4,12+j*.58,k*(4+j*3),1.9,2,2,"panel",math.pi/4)
                detail("Jewel",1.4,12+j*.58,k*(4+j*3),.25,1.35,1.35,"accent",math.pi/4)
            end
        else
            for j=1,2 do
                local z=k*(7+j*3.5)
                local h=2+j*1.6
                detail("Vent",0,10+h/2,z,2.2,h,2.2,"panel")
                detail("Band",0,9+h,z,2.4,.45,2.4,"accent")
                detail("Rim",0,10+h,z,2.7,.6,2.7,"wall")
            end
        end
    end
    group.Parent=lab.facade
    for _,p in lab.facade:GetChildren() do
        local role=p:GetAttribute("Finish")
        if role then p.Color=t[role] end
        if p.Name=="Fin" then
            local tilt=({industrial=.38,bioluminescente=.78,aurora=-.45,dorada=0})[id] or 0
            p.CFrame=CFrame.new(p.Position)*CFrame.Angles(math.sign(p.Position.Z-lab.entry.Z)*tilt,0,0)
        end
    end
    lab.badge.Shape=if id=="bioluminescente" then Enum.PartType.Ball else Enum.PartType.Block
    lab.badge.CFrame=CFrame.new(lab.badge.Position)*CFrame.Angles(if id=="industrial" then 0 else math.pi/4,0,0)
end
return T

