local Shared=game.ReplicatedStorage.MutantFactoryShared
local Art=require(Shared.WorldArt)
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
    local facade=Instance.new("Model");facade.Name="Facade";facade.Parent=lab.model
    lab.facade=facade;lab.doors={};lab.entry=pos(-23,4,0)
    for _,k in {-1,1} do
        part(facade,"Wing",-23,4.6,k*11,1.3,7.4,8,"panel",true)
        part(facade,"Pillar",-23,5.5,k*7,2,9,1.5,"wall",true)
        part(facade,"Guide",-24.05,5.5,k*7,.18,7,.4,"accent")
        local door=part(facade,"Slide",-23,4.9,k*3.2,.55,7.9,6.4,"wall")
        door.Transparency=.22
        table.insert(lab.doors,{door,door.Position,door.Position+Vector3.new(0,0,k*6.25)})
        for j=1,3 do
            local slash=part(facade,"Fin",-23.8,4.6,k*(8+j*1.55),.3,4.2,.6,"accent")
            slash.CFrame*=CFrame.Angles(k*.38,0,0)
        end
    end
    part(facade,"Header",-23,9.9,0,2,2,30,"wall")
    part(facade,"Strip",-24.1,9.6,0,.25,.26,25,"accent")
    local badge=part(facade,"Crest",-24.4,10,0,.64,3.3,3.3,"panel")
    badge.CFrame*=CFrame.Angles(math.pi/4,0,0)
    lab.badge=part(facade,"Core",-24.85,10,0,.45,1.95,1.95,"accent")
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
    for j,x in {-4,6,16} do
        local cf=CFrame.new(pos(x,11.4,18.8))
        local key=if j==2 then "HelixBeacon" else "GenePod"
        Art.place(deck,key,cf)
        if j~=2 then
            local tube=part(deck,"Glass",x,14.6,18.8,5.2,4,4,"floor")
            tube.Shape=Enum.PartType.Cylinder;tube.CFrame*=CFrame.Angles(0,0,math.pi/2)
            tube.Material=Enum.Material.Glass;tube.Transparency=.74
        end
    end
end
function G.theme(lab,id)
    local t=Themes.themes[id] or Themes.themes.industrial
    for _,group in {lab.facade,lab.deck} do
        for _,p in group:GetChildren() do
            local role=p:GetAttribute("Finish")
            if role then p.Color=t[role] end
            if p.Name=="Fin" then
                local tilt=({industrial=.38,bioluminescente=.78,aurora=-.45,dorada=0})[id] or 0
                p.CFrame=CFrame.new(p.Position)*CFrame.Angles(math.sign(p.Position.Z-lab.entry.Z)*tilt,0,0)
            end
        end
    end
    lab.badge.Shape=if id=="bioluminescente" then Enum.PartType.Ball else Enum.PartType.Block
    lab.badge.CFrame=CFrame.new(lab.badge.Position)*CFrame.Angles(if id=="industrial" then 0 else math.pi/4,0,0)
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
        if math.abs(d.X)<12 and math.abs(d.Y)<6 and math.abs(d.Z)<9 then open=true;break end
    end
    if lab.open==open then return end
    lab.open=open
    for _,a in lab.doors do
        Tween:Create(a[1],TweenInfo.new(.36,Enum.EasingStyle.Quad),{Position=a[if open then 3 else 2]}):Play()
    end
end
return G
