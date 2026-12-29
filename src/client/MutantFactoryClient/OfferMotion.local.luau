-- The server replicates one invisible offer root with its ID and price prompt.
-- Each client renders the corresponding original module locally. The root is
-- the only moving networked geometry and the only target of buying validation.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local V=require(game:GetService("ReplicatedStorage"):WaitForChild("MutantFactoryShared"):WaitForChild("CreatureVisual"))
local config=require(game.ReplicatedStorage.MutantFactoryShared.Catalog).config
local player=game.Players.LocalPlayer
local offers={}
local function track(root) if root:IsA("BasePart") and not offers[root] then offers[root]={} end end
for _,root in CollectionService:GetTagged("MFMovingOffer") do track(root) end
CollectionService:GetInstanceAddedSignal("MFMovingOffer"):Connect(track)
CollectionService:GetInstanceRemovedSignal("MFMovingOffer"):Connect(function(root)
    local record=offers[root];if record and record.model then record.model:Destroy() end;offers[root]=nil
end)
-- Decorative side rollers only. Conveyor collisions and velocity stay server-side.
local rollers={}
local function drum(z,side)
    local m=Instance.new("Model")
    m.Name="DriveRoller"
    local base=CFrame.new(side*16.93,1.32,z)
    local function piece(size,color,offset,round)
        local p=Instance.new("Part")
        p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
        p.Size=size;p.Color=color;p.Material=Enum.Material.Metal;p.CFrame=base*offset
        if round then p.Shape=Enum.PartType.Cylinder end
        p.Parent=m
    end
    piece(Vector3.new(1.12,1,1),Color3.fromRGB(70,95,113),CFrame.identity,true)
    piece(Vector3.new(.16,1.04,1.04),Color3.fromRGB(255,173,49),CFrame.new(side*.44,0,0),true)
    for k=0,2 do
        piece(Vector3.new(.8,.055,.13),Color3.fromRGB(178,227,237),CFrame.Angles(k*2*math.pi/3,0,0)*CFrame.new(0,.5,0),false)
    end
    m.WorldPivot=base;m.Parent=workspace
    rollers[m]=base
end
local nextScan,nextSpin=0,0
local function drives(pos,tier,now)
    if now>=nextScan then
        nextScan=now+.3
        local radius=if tier==1 then 29 elseif tier==2 then 52 else 78
        local active={}
        for m,base in rollers do
            if (base.Position-pos).Magnitude>radius+6 then m:Destroy();rollers[m]=nil
            else active[base.Position]=true end
        end
        for _,side in {-1,1} do
            for z=-200,200,8 do
                local center=Vector3.new(side*16.93,1.32,z)
                if (center-pos).Magnitude<radius and not active[center] then drum(z,side) end
            end
        end
    end
    local rotation=CFrame.Angles((now*(4*config.beltEnd/config.exposure))%(2*math.pi),0,0)
    local far=now>=nextSpin
    if far then nextSpin=now+1/15 end
    for m,base in rollers do
        if far or (pos-base.Position).Magnitude<32 then m:PivotTo(base*rotation) end
    end
end
local elapsed=0
RunService.PreRender:Connect(function(dt)
    local tier=player:GetAttribute("MFQuality") or 2
    elapsed+=dt;if tier==1 and elapsed<1/32 then return end;elapsed=0
    local now=workspace:GetServerTimeNow()
    local camera=workspace.CurrentCamera;if not camera then return end
    drives(camera.CFrame.Position,tier,now)
    for root,record in offers do
        if not root:IsDescendantOf(workspace) then if record.model then record.model:Destroy() end;offers[root]=nil;continue end
        local distance=(camera.CFrame.Position-root.Position).Magnitude
        local range=if tier==1 then 72 elseif tier==2 then 115 else 165
        if distance<range+(if record.model then 8 else 0) then
            if record.model and distance>75 and now<(record.nextUpdate or 0) then continue end
            record.nextUpdate=now+1/(if tier==3 then 24 else 15)
            if not record.model then
                local index=root:GetAttribute("PartIndex")
                if not index then continue end
                record.model,record.offset=V.attachOffer(index,root)
                -- A local carrier follows the same pivot and disappears with the item.
                local _,size=record.model:GetBoundingBox()
                record.model:PivotTo(record.model:GetPivot()+Vector3.new(0,size.Y*.5-2,0))
                for i=1,2 do
                    local disc=Instance.new("Part")
                    disc.Name=if i==1 then "Carrier" else "TierRim"
                    disc.Shape=Enum.PartType.Cylinder
                    disc.Anchored=true;disc.CanQuery=false;disc.CanTouch=false;disc.CanCollide=false;disc.CastShadow=false
                    disc.Size=if i==1 then Vector3.new(.32,4,4) else Vector3.new(.09,4.06,4.06)
                    disc.Material=if i==1 then Enum.Material.Metal else Enum.Material.Neon
                    disc.Color=if i==1 then Color3.fromRGB(24,42,58) else root.Color
                    disc.CFrame=root.CFrame*CFrame.new(0,-2.2,0)*CFrame.Angles(0,0,math.pi/2)
                    disc.Parent=record.model
                end
                record.offset=root.CFrame:ToObjectSpace(record.model:GetPivot())
            end
            local start=root:GetAttribute("Departure")
            if start then
                local alpha=math.clamp((now-start)/config.exposure,0,1)
                local z=config.beltEnd*(2*alpha-1)
                record.model:PivotTo(CFrame.new(root.Position.X,root.Position.Y,z)*record.offset)
            else
                record.model:PivotTo(root.CFrame*record.offset)
            end
        elseif record.model then record.model:Destroy();record.model=nil;record.offset=nil end
    end
end)
