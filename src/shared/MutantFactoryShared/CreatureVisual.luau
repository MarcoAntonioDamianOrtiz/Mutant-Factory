-- Local asset-ID-free representation of the original Blender art recipe.
-- GLBs use the same palette, coordinates and sockets; Studio shells are native parts.
local C=require(script.Parent.Catalog)
local Art=require(script.Parent.CreatureArtData)
local V={}
local shapes={ball=Enum.PartType.Ball,box=Enum.PartType.Block,cylinder=Enum.PartType.Cylinder}
local colors={}
for name,rgb in Art.palette do colors[name]=Color3.fromRGB(rgb[1],rgb[2],rgb[3]) end
local function vector(t) return Vector3.new(t[1],t[2],t[3]) end
local function rotation(t) return CFrame.Angles(math.rad(t[1]),math.rad(t[2]),math.rad(t[3])) end

local function part(parent,name,cf,size,color,kind,glow)
    local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=not glow
    p.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic;p.Shape=kind;p.Color=color;p.Size=size;p.CFrame=cf
    p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end

function V.buildPart(index,origin)
    local d=Art.modules[index];if not d then error("Unknown art index "..tostring(index)) end
    local name=string.format("p%02d",index)
    local library=game:GetService("ReplicatedStorage"):FindFirstChild("MFPartModels")
    local template=library and library:FindFirstChild(name)
    if template and template:IsA("Model") and template:GetAttribute("MFArtVerified")==true then
        local model=template:Clone();model:SetAttribute("PartIndex",index);model:SetAttribute("Slot",d.slot)
        model:PivotTo(CFrame.new(origin+vector(d.socket)))
        for _,p in model:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false end end
        return model
    end
    local model=Instance.new("Model");model.Name=name;model:SetAttribute("PartIndex",index);model:SetAttribute("Slot",d.slot)
    for _,s in d.shapes do
        part(model,s.name,CFrame.new(origin+vector(s.pos))*rotation(s.rot),vector(s.size),colors[s.color],shapes[s.shape],s.glow)
    end
    model.WorldPivot=CFrame.new(origin+vector(d.socket));return model
end

function V.build(indices,mutation,origin,level)
    local model=Instance.new("Model");model.Name="Mutante";model:SetAttribute("MFVisualVersion",3)
    local slots={"Cabeza","Torso","Locomocion","Accesorio"}
    for i=1,4 do
        local index=indices[i] or i;assert(C.parts[index] and C.parts[index].slotIndex==i,"Invalid visual slot")
        local module=V.buildPart(index,origin);module.Name="Slot"..i;module.Parent=model
        -- Authoritative stationary query volume. Client idle moves only the
        -- decorative module, not projectile validation or ownership.
        local cf,size=module:GetBoundingBox();local hit=part(model,slots[i],cf,size,Color3.new(),Enum.PartType.Block,false)
        hit.Transparency=1;hit.CanQuery=true;hit.CastShadow=false;hit:SetAttribute("Hitbox",true)
        if i==1 then model.PrimaryPart=hit end
    end
    if mutation=="Inferno" then
        local head=model:FindFirstChild("Slot1")
        local fx=part(head,"Inferno",CFrame.new(origin+Vector3.new(0,4.83,-.63)),Vector3.new(.83,1.24,.78),colors.orange,Enum.PartType.Ball,true)
        part(head,"InfernoCore",CFrame.new(origin+Vector3.new(.03,4.69,-.96)),Vector3.new(.43,.73,.44),colors.sun,Enum.PartType.Ball,true)
        part(head,"InfernoCrest",CFrame.new(origin+Vector3.new(-.39,4.66,-.57))*CFrame.Angles(0,0,-.25),Vector3.new(.46,.81,.50),colors.red,Enum.PartType.Ball,true)
        local light=Instance.new("PointLight");light.Color=colors.orange;light.Range=7;light.Brightness=.65;light.Parent=fx
        local cf,size=head:GetBoundingBox();model.Cabeza.Size=size;model.Cabeza.CFrame=cf
    end
    local progress=require(script.Parent.Progression)
    local form=mutation and progress.forms[mutation]
    for i,g in progress.genes do
        if g.name~=mutation then continue end
        form=g
        model:SetAttribute("Gene",i)
        for _,o in model:GetDescendants() do
            if o:IsA("BasePart") and o.Transparency<1 then
                o.Color=o.Color:Lerp(g.color,if o.Material==Enum.Material.Neon then .86 else .22)
            end
        end
        for _,k in {-1,1} do
            for j=1,3 do
                local cf=CFrame.new(origin+Vector3.new(k*(1.36+.31*j),2.45+j*.48,.44))
                if i==1 then
                    part(model.Slot2,"Crystal",cf*CFrame.Angles(.4,.65,-k*.42),Vector3.new(.48,1.68,.48),g.color,Enum.PartType.Block,true)
                    part(model.Slot2,"Facet",cf*CFrame.new(0,1,0)*CFrame.Angles(0,.5,.78),Vector3.one*.37,colors.white,Enum.PartType.Block,true)
                elseif i==2 then
                    part(model.Slot2,"Basalt",cf*CFrame.Angles(.2,0,k*.5),Vector3.new(.86,.92,.85),colors.ink,Enum.PartType.Block,false)
                    part(model.Slot2,"Lava",cf*CFrame.new(0,0,-.45)*CFrame.Angles(0,0,k*.5),Vector3.new(.22,1.01,.2),g.color,Enum.PartType.Block,true)
                else
                    local bolt=CFrame.new(origin+Vector3.new(k*(2.06+.2*(j%2)),1.82+j*.78,0))
                    part(model.Slot2,"Arc",bolt*CFrame.Angles(0,0,if j==2 then k*.61 else -k*.61),Vector3.new(.25,1.22,.3),g.color,Enum.PartType.Block,true)
                    part(model.Slot2,"Charge",bolt*CFrame.new(0,.47,0),Vector3.one*.24,colors.ice,Enum.PartType.Ball,true)
                end
            end
        end
    end
    local tint=if form then form.color else colors.mint
    model:SetAttribute("Form",mutation)
    model:SetAttribute("Stage",level or 1)
    for _,k in {-1,1} do
        if mutation=="Solara" or mutation=="Nebula" then
            local solar=mutation=="Solara"
            for j=1,3 do
                local angle=k*(.22+j*.34)
                local cf=CFrame.new(origin+Vector3.new(0,3.65,-.32))*CFrame.Angles(0,0,angle)
                part(model.Slot1,"Corona",cf*CFrame.new(0,1.65,0),Vector3.new(.36,1.05,.42),tint,if solar then Enum.PartType.Ball else Enum.PartType.Block,true)
                part(model.Slot1,"Gem",cf*CFrame.new(0,2.22,0),Vector3.one*.34,if solar then colors.orange else Color3.fromRGB(102,231,255),Enum.PartType.Ball,true)
            end
        elseif mutation=="Flora" then
            part(model.Slot1,"Leaf",CFrame.new(origin+Vector3.new(k*.66,4.88,-.56))*CFrame.Angles(0,0,-k*.92),Vector3.new(.65,1.72,.41),tint,Enum.PartType.Ball,false)
            part(model.Slot1,"Bloom",CFrame.new(origin+Vector3.new(k*.25,4.74,-.9)),Vector3.one*.48,Color3.fromRGB(255,123,170),Enum.PartType.Ball,true)
        elseif mutation=="Volt" then
            part(model.Slot1,"Antenna",CFrame.new(origin+Vector3.new(k*.98,4.79,-.43))*CFrame.Angles(0,0,-k*.5),Vector3.new(.17,1.36,.17),colors.ink,Enum.PartType.Block,false)
            part(model.Slot1,"Charge",CFrame.new(origin+Vector3.new(k*1.31,5.39,-.43))*CFrame.Angles(0,0,.78),Vector3.one*.48,tint,Enum.PartType.Block,true)
        end
        if form and (level or 1)>=2 then
            for j=1,level-1 do
                part(model.Slot2,"Wing",CFrame.new(origin+Vector3.new(k*(1.8+j*.2),2.7-j*.6,.65))*CFrame.Angles(0,0,-k*(.75+j*.35)),Vector3.new(.44,2.3-j*.3,.36),tint,if mutation=="Volt" then Enum.PartType.Block else Enum.PartType.Ball,true)
            end
        end
    end
    -- Magnetic shoulders sit outside the four stationary query volumes.
    local body=model.Slot2
    for _,side in {-1,1} do
        local mount=CFrame.new(origin+Vector3.new(side*1.22,2.06,0))
        part(body,"Pauldron",mount,Vector3.new(.66,.91,.91),colors.ink,Enum.PartType.Cylinder,false)
        part(body,"Iris",mount*CFrame.new(side*.34,0,0),Vector3.new(.07,.66,.66),tint,Enum.PartType.Cylinder,true)
        part(body,"Bolt",mount*CFrame.new(side*.4,0,0),Vector3.new(.1,.35,.35),colors.metal,Enum.PartType.Cylinder,false)
    end
    model:SetAttribute("Ignited",mutation=="Inferno")
    return model
end

function V.drone(index)
    local spec=require(script.Parent.Progression).kits[index]
    local model=Instance.new("Model");model.Name=spec.name
    local tint=spec.tint
    local ink=Color3.fromRGB(24,33,62)
    local pearl=Color3.fromRGB(239,248,255)
    local function shell(name,x,y,z,w,h,d,c,ball,glow,angle)
        return part(model,name,CFrame.new(x,y,z)*CFrame.Angles(0,0,angle or 0),Vector3.new(w,h,d),c,
            if ball then Enum.PartType.Ball else Enum.PartType.Block,glow)
    end
    local round=index~=3
    model.PrimaryPart=shell("Body",0,0,0,3.4,2.8,2.65,if round then pearl else ink,round)
    shell("Rim",0,0,-.89,3.24,2.16,1.32,tint,round)
    shell("Visor",0,0,-1.11,3.01,1.92,1.18,ink,round)
    for _,k in {-1,1} do
        shell("Eye",k*.58,.06,-1.68,.32,.64,.2,tint,true,true)
        shell("Thruster",k*1.78,-.3,.14,.82,1.25,1.36,ink,true)
        shell("Jet",k*1.78,-.86,.14,.55,.4,.78,tint,true,true)
        if index==1 then
            shell("Leaf",k*.48,1.63,0,.63,1.55,.55,tint,true,false,-k*.92)
        elseif index==2 then
            for j=1,3 do
                shell("Feather",k*(2.55-j*.17),1.65-j*.57,.26,.62,2.15-j*.23,.44,
                    if j==2 then pearl else tint,true,false,-k*(.9+j*.18))
            end
        else
            shell("Horn",k*1.42,1.61,0,.55,1.7,.63,tint,false,false,-k*.47)
            shell("Brow",k*.81,.79,-1.71,1.66,.32,.18,tint,false,false,k*.22)
            shell("Guard",k*1.89,-.18,-.13,.62,1.44,1.14,tint,false,false,k*.13)
        end
    end
    if index==2 then
        for j=1,12 do
            local a=j*math.pi/6
            local segment=shell("Halo",math.cos(a),1.86,math.sin(a),.55,.13,.13,tint,false,true)
            segment.CFrame*=CFrame.Angles(0,math.pi/2-a,0)
        end
    end
    shell("Heart",0,-1.15,-.95,.58,.58,.25,tint,false,true,math.pi/4)
    return model
end
function V.exclusive(item)
    local progress=require(script.Parent.Progression)
    local index=assert(table.find(progress.exclusives,item))
    local model=V.build(item.parts,item.base,Vector3.zero,item.level)
    V.eventSkin(model,Vector3.zero,index)
    model:SetAttribute("Exclusive",item.name)
    local tint=progress.events[index].color
    for _,o in model:GetDescendants() do
        if o:IsA("BasePart") and o.Transparency<1 and o.Material~=Enum.Material.Neon then
            o.Color=o.Color:Lerp(tint,.34)
        end
    end
    for j=1,8 do
        local angle=j*math.pi/4
        local cf=CFrame.new(0,3,.92)*CFrame.Angles(0,0,angle)
        if index==1 then
            part(model.Slot2,"Cinder",cf*CFrame.new(0,2.52,0),Vector3.new(.32,.72,.36),tint,Enum.PartType.Ball,true)
        elseif index==2 then
            part(model.Slot1,"Orbit",CFrame.new(0,5.55,0)*CFrame.Angles(0,angle,0)*CFrame.new(0,0,1.14),Vector3.new(.88,.13,.16),tint,Enum.PartType.Block,true)
        else
            part(model.Slot2,"Arc",cf*CFrame.new(0,2.65,0)*CFrame.Angles(0,0,.6),Vector3.new(.18,1,.23),tint,Enum.PartType.Block,true)
        end
    end
    return model
end
function V.eventSkin(model,origin,index)
    local spec=require(script.Parent.Progression).events[index]
    model:SetAttribute("EventSkin",spec.skin)
    for _,k in {-1,1} do
        for j=1,3 do
            local cf=CFrame.new(origin+Vector3.new(k*(1.4+j*.37),2.8+.35*j,1))
            if index==1 then
                cf*=CFrame.Angles(0,0,-k*.35)
                part(model.Slot2,"Basalt",cf,Vector3.new(.48,1+j*.39,.6),colors.ink,Enum.PartType.Block,false)
                part(model.Slot2,"Magma",cf*CFrame.new(0,.52+j*.19,0),Vector3.one*.48,spec.color,Enum.PartType.Block,true)
            elseif index==2 then
                part(model.Slot2,"Estelar",cf*CFrame.Angles(.6,0,.78),Vector3.one*(.3+j*.09),spec.color,Enum.PartType.Block,true)
                part(model.Slot2,"Stardust",cf*CFrame.new(0,.6,0),Vector3.one*.19,Color3.new(1,1,1),Enum.PartType.Ball,true)
            else
                part(model.Slot2,"Plasma",cf*CFrame.Angles(0,0,k*(if j==2 then .85 else -.85)),Vector3.new(.22,1.14,.32),spec.color,Enum.PartType.Block,true)
            end
        end
    end
end
function V.orbit(model,origin,tier,tint)
    local ring=Instance.new("Model");ring.Name="Orbit"
    local count=({3,4,5,6})[tier]
    for k=1,count do
        local cf=CFrame.new(origin)*CFrame.Angles(0,k*2*math.pi/count,0)*CFrame.new(2.2,0,0)
        local size=({Vector3.new(.12,.52,.52),Vector3.one*.32,Vector3.new(.26,.8,.26),Vector3.one*.38})[tier]
        local shape=({Enum.PartType.Cylinder,Enum.PartType.Ball,Enum.PartType.Block,Enum.PartType.Block})[tier]
        part(ring,"Spark",cf*CFrame.Angles(.78,0,.25),size,tint,shape,true)
        if tier==4 then part(ring,"Void",cf*CFrame.Angles(.78,0,.25),Vector3.new(.42,.28,.28),colors.ink,shape,false) end
    end
    ring.WorldPivot=CFrame.new(origin);ring.Parent=model
end

-- Scale one catalog module to fit its moving lane. Its anchored local visual
-- follows the replicated authoritative root; no physics welds or extra network
-- replication are needed. The caller updates it using the returned offset.
function V.attachOffer(index,root)
    local model=V.buildPart(index,Vector3.zero)
    local _,bounds=model:GetBoundingBox();local longest=math.max(bounds.X,bounds.Y,bounds.Z)
    -- Blender templates already have a non-unit canonical scale.
    model:ScaleTo(model:GetScale()*4/longest)
    model:PivotTo(CFrame.Angles(0,math.pi,0)*model:GetPivot())
    local cf=model:GetBoundingBox();model:PivotTo(model:GetPivot()+root.Position-cf.Position)
    model.Name="OfferVisual";model.Parent=root
    return model,root.CFrame:ToObjectSpace(model:GetPivot())
end
return V
