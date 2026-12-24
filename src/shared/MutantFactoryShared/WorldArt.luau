-- Decorative art only. No meshes participate in gameplay raycasts or physics.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Data=require(script.Parent.WorldArtData)
local GalleryData=require(script.Parent.GalleryData)
local W={}
local shapes={box=Enum.PartType.Block,ball=Enum.PartType.Ball,cylinder=Enum.PartType.Cylinder}
local colors={};for n,rgb in Data.palette do colors[n]=Color3.fromRGB(rgb[1],rgb[2],rgb[3]) end
local function v(t) return Vector3.new(t[1],t[2],t[3]) end
local function safe(part)
    part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
end

-- Imported templates are admitted only after a separate scale, pivot, orientation
-- and colour check. If a template is absent/unverified the same design is drawn
-- from native Roblox geometry. Never download arbitrary asset IDs at runtime.
function W.place(parent,name,origin)
    local shapesForModel=Data.assets[name] or GalleryData.assets[name]
    assert(shapesForModel,"Unknown world asset: "..tostring(name))
    local library=ReplicatedStorage:FindFirstChild("MFWorldModels")
    local source=library and library:FindFirstChild(name)
    local model
    if source and source:IsA("Model") and source:GetAttribute("MFArtVerified")==true then
        model=source:Clone();model:PivotTo(origin)
        for _,d in model:GetDescendants() do if d:IsA("BasePart") then safe(d) end end
    else
        model=Instance.new("Model");model.Name=name
        for _,d in shapesForModel do
            local p=Instance.new("Part");p.Name=d.name;p.Shape=shapes[d.shape];p.Size=v(d.size)
            p.CFrame=origin*CFrame.new(v(d.pos))*CFrame.Angles(math.rad(d.rot[1]),math.rad(d.rot[2]),math.rad(d.rot[3]))
            p.Color=colors[d.color];p.Material=if d.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
            p.CastShadow=not d.glow;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
            safe(p);p.Parent=model
        end
        model.WorldPivot=origin
    end
    model:SetAttribute("MFWorldArt",name);model.Parent=parent;return model
end

return W
