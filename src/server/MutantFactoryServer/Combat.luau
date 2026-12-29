local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local Locker=require(script.Parent.Locker)
local Players=game.Players
local Combat={}
function Combat.valid(index,distance,dot,now,nextAttack,immune)
    return G.gear[index]~=nil and distance>0 and distance<(if index<=5 then 5 else 70)
        and dot>=(if index<=5 then .3 else .65) and now>=nextAttack and now>=immune
end
function Combat.bind(active,raids,update,allow,store)
    local hit=Instance.new("RemoteEvent")
    hit.Name="Golpear";hit.Parent=game.ReplicatedStorage.MutantFactoryRemotes
    local function body(p)
        local char=p and p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local h=char and char:FindFirstChildOfClass("Humanoid")
        if root and h and h.Health>0 and not root.Anchored then return root,h end
    end
    local function impact(attacker,victim,index,dir)
        local r,h=body(victim)
        local p=active[victim]
        local now=workspace:GetServerTimeNow()
        if not r or not p or not raids.opponents(attacker,victim,now) or not store:valid(victim.UserId) or now<(p.immune or 0) then return end
        local spec=G.gear[index]
        local stun=spec[7]
        p.immune=now+math.max(2,stun)
        local origin=body(attacker)
        if not origin then return end
        local dist=spec[6]
        if dist<0 then
            local delta=origin.Position-r.Position
            dir=if delta.Magnitude>.1 then delta.Unit else dir
            dist=math.clamp(delta.Magnitude-3,0,-dist)
        end
        local duration=math.max(.24,dist/65)
        if r:CanSetNetworkOwnership() then r:SetNetworkOwner(nil) end
        if dist>0 then
            local attachment=Instance.new("Attachment",r)
            local v=Instance.new("LinearVelocity")
            v.Attachment0=attachment;v.MaxForce=math.max(1,r.AssemblyMass)*2200
            v.VectorVelocity=dir*dist/duration+Vector3.yAxis*3;v.Parent=r
            local slot=raids.slots[victim]
            if slot and slot.match and slot.match.runner==victim then slot.match.pushUntil=now+duration+.25 end
            task.delay(duration,function()
                v:Destroy();attachment:Destroy()
                if r.Parent then r.AssemblyLinearVelocity=Vector3.zero end
            end)
        end
        if stun>0 then
            local walk,jump,height,turn=h.WalkSpeed,h.JumpPower,h.JumpHeight,h.AutoRotate
            victim:SetAttribute("MFStunned",now+stun)
            h.WalkSpeed=0;h.JumpPower=0;h.JumpHeight=0;h.AutoRotate=false
            if index==1 or index==5 then
                h.PlatformStand=true
                r.AssemblyAngularVelocity=r.CFrame.RightVector*9
            end
            task.delay(stun,function()
                if not h.Parent then return end
                h.PlatformStand=false;h.AutoRotate=turn;h.JumpPower=jump;h.JumpHeight=height
                h.WalkSpeed=h:GetAttribute("MFRestoreSpeed") or walk
                h:SetAttribute("MFRestoreSpeed",nil)
                h:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        task.delay(math.max(stun,duration)+.05,function()
            if r.Parent and r:CanSetNetworkOwnership() then r:SetNetworkOwnershipAuto() end
        end)
        update:FireAllClients("impact",{victim=victim,index=index,point=r.Position})
    end
    hit.OnServerEvent:Connect(function(a,uid)
        if not allow(a,"combat",.18) or type(uid)~="number" or uid%1~=0 or math.abs(uid)>=2^53 then return end
        local b=Players:GetPlayerByUserId(uid)
        local now=workspace:GetServerTimeNow()
        if not b or not raids.opponents(a,b,now) then return end
        local r,t=body(a),body(b)
        local p,q=active[a],active[b]
        if not r or not t or not p or not q then return end
        local index=a:GetAttribute("MFGear") or 1
        if not Locker.owns(p,G.gear[index]) then return end
        local delta=t.Position-r.Position
        local forward=r.CFrame.LookVector
        if not Combat.valid(index,delta.Magnitude,forward:Dot(delta.Unit),now,p.attackAt or 0,q.immune or 0) then return end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={a.Character}
        local blocked=workspace:Raycast(r.Position,delta,params)
        if blocked and not blocked.Instance:IsDescendantOf(b.Character) then return end
        p.attackAt=now+G.gear[index][5]
        update:FireAllClients("strike",{attacker=a,index=index})
        if index<=5 then impact(a,b,index,forward);return end
        local orb=Instance.new("Part")
        orb.Name="Pulse";orb.Shape=Enum.PartType.Ball;orb.Size=Vector3.one*(if index==6 then .85 else 1.55)
        orb.Material=Enum.Material.Neon;orb.Color=if index==6 then Color3.fromRGB(99,227,255) else Color3.fromRGB(187,97,255)
        orb.Anchored=true;orb.CanCollide=false;orb.CanTouch=false;orb.CanQuery=false
        orb.Position=r.Position;orb.Parent=workspace
        game.Debris:AddItem(orb,2)
        local direction=delta.Unit
        local left=70
        while left>0 and orb.Parent do
            local step=math.min(left,game.RunService.Heartbeat:Wait()*85)
            local result=workspace:Raycast(orb.Position,direction*step,params)
            if result then
                orb:Destroy()
                if a.Character==r.Parent and b.Character and result.Instance:IsDescendantOf(b.Character) then impact(a,b,index,direction) end
                return
            end
            orb.Position+=direction*step;left-=step
        end
        orb:Destroy()
    end)
end
return Combat
