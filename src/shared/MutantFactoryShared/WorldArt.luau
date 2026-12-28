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
local industrial=game:GetService("HttpService"):JSONDecode([==[{"AccessConsole":[{"name":"Plinth","pos":[0,0.18,0],"size":[2.55,0.36,2.1],"color":"ink","shape":"box","rot":[0,0,0],"glow":false},{"name":"Spine","pos":[0,1.7,0],"size":[1.35,2.9,1.15],"color":"steel","shape":"box","rot":[0,0,0],"glow":false},{"name":"Housing","pos":[0,3.1,0],"size":[2.46,2.3,1.35],"color":"ink","shape":"box","rot":[0,0,0],"glow":false},{"name":"Cap","pos":[0,4.34,0],"size":[2.7,0.24,1.64],"color":"amber","shape":"box","rot":[0,0,0],"glow":false},{"name":"ScreenA","pos":[0,3.38,-0.71],"size":[1.84,1.08,0.12],"color":"teal","shape":"box","rot":[0,0,0],"glow":false},{"name":"A0","pos":[-0.0,3.68,-0.79],"size":[1.34,0.085,0.06],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"A1","pos":[-0.15,3.39,-0.79],"size":[1.04,0.085,0.06],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"A2","pos":[-0.3,3.1,-0.79],"size":[0.7400000000000001,0.085,0.06],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"SwitchA","pos":[0,2.48,-0.83],"size":[0.98,0.33,0.4],"color":"amber","shape":"box","rot":[0,0,0],"glow":false},{"name":"RailA","pos":[-1.13,2.96,0],"size":[0.23,1.85,1.51],"color":"cream","shape":"box","rot":[0,0,0],"glow":false},{"name":"ScreenB","pos":[0,3.38,0.71],"size":[1.84,1.08,0.12],"color":"teal","shape":"box","rot":[0,0,0],"glow":false},{"name":"B0","pos":[-0.0,3.68,0.79],"size":[1.34,0.085,0.06],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"B1","pos":[-0.15,3.39,0.79],"size":[1.04,0.085,0.06],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"B2","pos":[-0.3,3.1,0.79],"size":[0.7400000000000001,0.085,0.06],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"SwitchB","pos":[0,2.48,0.83],"size":[0.98,0.33,0.4],"color":"amber","shape":"box","rot":[0,0,0],"glow":false},{"name":"RailB","pos":[1.13,2.96,0],"size":[0.23,1.85,1.51],"color":"cream","shape":"box","rot":[0,0,0],"glow":false}],"ServoPress":[{"name":"Crosshead","pos":[0,0,0],"size":[5.9,0.6,1.15],"color":"ink","shape":"box","rot":[0,0,0],"glow":false},{"name":"Drive","pos":[0,0.44,0],"size":[2.1,0.68,1.3],"color":"amber","shape":"box","rot":[0,0,0],"glow":false},{"name":"Piston","pos":[0,-0.56,0],"size":[0.96,1.3,0.94],"color":"steel","shape":"box","rot":[0,0,0],"glow":false},{"name":"Emitter","pos":[0,-1.25,0],"size":[1.55,0.28,1.42],"color":"teal","shape":"box","rot":[0,0,0],"glow":true},{"name":"SocketL","pos":[-1.91,0,0],"size":[1.02,0.85,1.32],"color":"amber","shape":"box","rot":[0,0,0],"glow":false},{"name":"ArmL","pos":[-1.91,-0.92,0],"size":[0.45,1.3,0.64],"color":"cream","shape":"box","rot":[0,0,0],"glow":false},{"name":"ClawL","pos":[-1.64,-1.68,0],"size":[1,0.32,0.86],"color":"ink","shape":"box","rot":[0,0,0],"glow":false},{"name":"GripL","pos":[-1.22,-1.68,0],"size":[0.19,0.35,0.9],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"L-1","pos":[-1.91,0.01,-0.68],"size":[0.44,0.44,0.1],"color":"steel","shape":"box","rot":[0,0,0],"glow":false},{"name":"L1","pos":[-1.91,0.01,0.68],"size":[0.44,0.44,0.1],"color":"steel","shape":"box","rot":[0,0,0],"glow":false},{"name":"SocketR","pos":[1.91,0,0],"size":[1.02,0.85,1.32],"color":"amber","shape":"box","rot":[0,0,0],"glow":false},{"name":"ArmR","pos":[1.91,-0.92,0],"size":[0.45,1.3,0.64],"color":"cream","shape":"box","rot":[0,0,0],"glow":false},{"name":"ClawR","pos":[1.64,-1.68,0],"size":[1,0.32,0.86],"color":"ink","shape":"box","rot":[0,0,0],"glow":false},{"name":"GripR","pos":[1.22,-1.68,0],"size":[0.19,0.35,0.9],"color":"mint","shape":"box","rot":[0,0,0],"glow":true},{"name":"R-1","pos":[1.91,0.01,-0.68],"size":[0.44,0.44,0.1],"color":"steel","shape":"box","rot":[0,0,0],"glow":false},{"name":"R1","pos":[1.91,0.01,0.68],"size":[0.44,0.44,0.1],"color":"steel","shape":"box","rot":[0,0,0],"glow":false}]}]==])
function W.place(parent,name,origin,custom)
    local shapesForModel=custom or Data.assets[name] or GalleryData.assets[name] or industrial[name]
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
