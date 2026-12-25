-- The server replicates one invisible offer root with its ID and price prompt.
-- Each client renders the corresponding original module locally. The root is
-- the only moving networked geometry and the only target of buying validation.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local V=require(game:GetService("ReplicatedStorage"):WaitForChild("MutantFactoryShared"):WaitForChild("CreatureVisual"))
local offers={}
local function track(root) if root:IsA("BasePart") and not offers[root] then offers[root]={} end end
for _,root in CollectionService:GetTagged("MFMovingOffer") do track(root) end
CollectionService:GetInstanceAddedSignal("MFMovingOffer"):Connect(track)
CollectionService:GetInstanceRemovedSignal("MFMovingOffer"):Connect(function(root)
    local record=offers[root];if record and record.model then record.model:Destroy() end;offers[root]=nil
end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt;if elapsed<1/24 then return end;elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    for root,record in offers do
        if not root:IsDescendantOf(workspace) then if record.model then record.model:Destroy() end;offers[root]=nil;continue end
        local distance=(camera.CFrame.Position-root.Position).Magnitude
        if distance<130 then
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
            record.model:PivotTo(root.CFrame*record.offset)
        elseif record.model then record.model:Destroy();record.model=nil;record.offset=nil end
    end
end)
