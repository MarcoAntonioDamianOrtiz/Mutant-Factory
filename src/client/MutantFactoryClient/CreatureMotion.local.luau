-- Cosmetic, locally evaluated rigid idle. Server hitboxes never move.
local CollectionService=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local tracked={}
local function track(model)
    if not model:IsA("Model") then return end
    tracked[model]={modules={},phase=(model:GetAttribute("OwnerUserId") or 0)%7}
end
for _,model in CollectionService:GetTagged("MFAnimatedCreature") do track(model) end
CollectionService:GetInstanceAddedSignal("MFAnimatedCreature"):Connect(track)
CollectionService:GetInstanceRemovedSignal("MFAnimatedCreature"):Connect(function(model) tracked[model]=nil end)
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt;if elapsed<1/15 then return end;elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    for model,record in tracked do
        if not model:IsDescendantOf(workspace) then tracked[model]=nil;continue end
        local root=model.PrimaryPart
        if root and (camera.CFrame.Position-root.Position).Magnitude<90 then
            local wave=math.sin(time()*math.pi/2+record.phase)
            for slot=1,4 do
                local module=model:FindFirstChild("Slot"..slot)
                if module and module:IsA("Model") then
                    local cached=record.modules[slot]
                    if not cached or cached.instance~=module then cached={instance=module,pivot=module:GetPivot()};record.modules[slot]=cached end
                    local pose=if slot==1 then CFrame.Angles(0,math.rad(4)*wave,0) elseif slot==2 then CFrame.new(0,.075*wave,0) elseif slot==3 then CFrame.Angles(0,0,math.rad(2)*wave) else CFrame.Angles(0,math.rad(7)*wave,0)
                    module:PivotTo(cached.pivot*pose)
                end
            end
        elseif record.modules[1] then
            for _,cached in record.modules do if cached.instance.Parent then cached.instance:PivotTo(cached.pivot) end end
            record.modules={}
        end
    end
end)
