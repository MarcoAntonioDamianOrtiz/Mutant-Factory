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
    local tier=game.Players.LocalPlayer:GetAttribute("MFQuality") or 2
    elapsed+=dt;if elapsed<1/(if tier==1 then 18 elseif tier==2 then 30 else 60) then return end;elapsed=0
    local camera=workspace.CurrentCamera;if not camera then return end
    local now=workspace:GetServerTimeNow()
    for model,record in tracked do
        if not model:IsDescendantOf(workspace) then tracked[model]=nil;continue end
        local root=model.PrimaryPart
        if root and (camera.CFrame.Position-root.Position).Magnitude<(if tier==1 then 50 elseif tier==2 then 90 else 130) then
            local t=now+record.phase
            local form=model:GetAttribute("Form")
            local wave=math.sin(t*math.pi/2)
            local sway,lift=0,0
            if form=="Solara" then
                lift=.22*math.abs(math.sin(t*2));sway=.18*wave
            elseif form=="Nebula" then
                lift=.2+.2*math.sin(t*1.4);sway=.3*math.cos(t*1.4)
            elseif form=="Volt" then
                wave=math.sin(t*7);lift=.19*math.abs(wave);sway=.12*wave
            elseif form=="Flora" then
                wave=math.sin(t*1.22);lift=.13*wave;sway=.22*wave
            elseif form=="Inferno" then
                wave=math.sin(t*3);lift=.25*math.max(0,wave)^3
            end
            local intro=math.clamp((now-(model:GetAttribute("RevealAt") or 0))/1.1,0,1)
            local bounce=math.sin(intro*math.pi)^2
            local unfurl=math.sin(intro*math.pi)*.38
            local age=math.clamp((now-(model:GetAttribute("FedAt") or 0))/.75,0,1)
            local hop=math.sin(age*math.pi)^2
            local nod=math.sin(age*2*math.pi)*hop
            local orbit=model:FindFirstChild("Orbit")
            if orbit then
                if record.orbit~=orbit then record.orbit=orbit;record.base=orbit:GetPivot() end
                orbit:PivotTo(record.base*CFrame.new(0,.26*wave+hop,0)*CFrame.Angles(.25,t*1.4+age*math.pi,.2))
            end
            local flame=model:FindFirstChild("Inferno",true)
            local glow=flame and flame:FindFirstChildOfClass("PointLight")
            if glow then glow.Brightness=.72+.2*math.sin(t*12)+hop end
            for slot=1,4 do
                local module=model:FindFirstChild("Slot"..slot)
                if module and module:IsA("Model") then
                    local cached=record.modules[slot]
                    if not cached or cached.instance~=module then cached={instance=module,pivot=module:GetPivot()};record.modules[slot]=cached end
                    local pose=if slot==1 then CFrame.Angles(0,math.rad(4)*wave,0) elseif slot==2 then CFrame.new(0,.075*wave,0) elseif slot==3 then CFrame.Angles(0,0,math.rad(2)*wave) else CFrame.Angles(0,math.rad(7)*wave,0)
                    local reaction=if slot==1 then CFrame.Angles(.38*nod,0,.09*wave) elseif slot==4 then CFrame.Angles(-.45*hop,0,0) else CFrame.identity
                    module:PivotTo((cached.pivot+Vector3.new(0,.48*hop+lift+bounce*.85,0))*pose*reaction*CFrame.Angles(0,if slot==1 then sway else 0,bounce*.14)*CFrame.Angles(0,if slot==4 then unfurl elseif slot==1 then -unfurl*.45 else 0,0))
                end
            end
        elseif record.modules[1] then
            for _,cached in record.modules do if cached.instance.Parent then cached.instance:PivotTo(cached.pivot) end end
            record.modules={}
        end
    end
end)
