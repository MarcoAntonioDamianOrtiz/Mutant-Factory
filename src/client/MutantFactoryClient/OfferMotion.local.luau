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
            end
            record.model:PivotTo(root.CFrame*record.offset)
        elseif record.model then record.model:Destroy();record.model=nil;record.offset=nil end
    end
end)
