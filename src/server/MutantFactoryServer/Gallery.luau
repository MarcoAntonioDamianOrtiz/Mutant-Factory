local Shared=game.ReplicatedStorage.MutantFactoryShared
local Themes=require(Shared.LabThemes)
local Tween=game:GetService("TweenService")
local G={required=6}
function G.unlocked(count) return type(count)=="number" and count>=G.required end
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
    for _,z in {11.65,22.35} do
        local rail=part(deck,"Rail",2,12.9,z,40,3,.26,"floor",true)
        rail.Transparency=.6;rail.Material=Enum.Material.Glass
        part(deck,"Rim",2,14.45,z,40,.16,.31,"accent")
    end
    for _,x in {-17.8,21.8} do
        part(deck,"End",x,12.9,17,.4,3,11,"wall",true)
        part(deck,"Column",x,6,21,1,10,1,"wall",true)
    end
    lab.down=part(deck,"Return",-14,11.55,16,5,.3,5,"accent",true)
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
end
function G.progress(lab,count)
    local unlocked=G.unlocked(count)
    lab.deck.Parent=if unlocked then lab.model else nil
    lab.lift.Interact.ActionText=if unlocked then "Subir" else "Contratos "..count.."/"..G.required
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
