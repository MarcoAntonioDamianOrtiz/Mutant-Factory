local C=require(script.Parent.Catalog)
local V={}
function V.build(indices,mutation,origin)
    local model=Instance.new("Model"); model.Name="Mutante"
    local function shape(name,offset,size,color,kind,neon)
        local p=Instance.new("Part"); p.Name=name; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.Size=size; p.Color=color; p.Material=if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic; p.Shape=kind or Enum.PartType.Block; p.Position=origin+offset; p.Parent=model; return p
    end
    local common={Color3.fromRGB(101,209,155),Color3.fromRGB(47,155,180),Color3.fromRGB(89,110,151),Color3.fromRGB(255,174,77)}
    local function tone(slot) local id=indices[slot] or slot;local tier=C.parts[id].tier;return if tier==1 then common[slot] else C.tiers[tier].color:Lerp(common[slot],.12) end
    local head=shape("Cabeza",Vector3.new(0,3.2,-0.65),Vector3.new(2.55,2.3,2.55),tone(1),Enum.PartType.Ball)
    shape("Torso",Vector3.new(0,1.8,0.35),Vector3.new(2.85,2.3,3.0),tone(2),Enum.PartType.Ball)
    for _,x in {-0.72,0.72} do
        shape("Ojo",Vector3.new(x,3.45,-1.71),Vector3.new(.63,.7,.37),Color3.fromRGB(24,43,58),Enum.PartType.Ball)
        shape("Brillo",Vector3.new(x-.12,3.58,-1.92),Vector3.new(.2,.2,.12),Color3.new(1,1,1),Enum.PartType.Ball)
        shape("Pata",Vector3.new(x*1.25,.55,.35),Vector3.new(.92,1.1,1.6),tone(3),if (indices[3] or 3)>4 then Enum.PartType.Ball else Enum.PartType.Block)
        if (indices[4] or 4)>4 then
            local wing=shape("Ala",Vector3.new(x*2.3,2.25,.8),Vector3.new(.5,1.9,2),tone(4)); wing.CFrame*=CFrame.Angles(0,0,math.rad(x*28))
        end
    end
    if (indices[4] or 4)<=4 then shape("Cola",Vector3.new(0,1.3,2.0),Vector3.new(.75,.8,2),tone(4),Enum.PartType.Ball) end
    if (indices[1] or 1)>4 then shape("Antena",Vector3.new(0,4.48,-.5),Vector3.new(.36,.95,.36),tone(1),Enum.PartType.Cylinder,true) end
    if mutation=="Inferno" then
        local flame=shape("Inferno",Vector3.new(0,4.65,-.4),Vector3.new(.85,1.35,.85),Color3.fromRGB(255,108,34),Enum.PartType.Ball,true)
        local light=Instance.new("PointLight"); light.Color=flame.Color; light.Range=8; light.Brightness=1.3; light.Parent=flame
    end
    model.PrimaryPart=head; return model
end
return V
