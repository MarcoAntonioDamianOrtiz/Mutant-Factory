local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local Locker=require(script.Parent.Locker)
local Players=game.Players
local Combat={}
function Combat.valid(index,distance,dot,now,nextAttack,immune)
    return G.gear[index]~=nil and distance>0 and distance<(if index<=5 then 5 else 70)
        and dot>=(if index<=5 then .3 else .65) and now>=nextAttack and now>=immune
end
-- El servidor calcula la protección y la distancia real antes de aplicar fuerzas.
function Combat.power(index,range,now,previous)
    local spec=G.gear[index]
    local factor=if previous and now-previous<5 then .5 else 1
    return (if spec[6]<0 then math.max(0,range-10) else spec[6])*factor,spec[7]*factor,factor
end
function Combat.bind(active,raids,update,allow,store,simulated)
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
        local origin=body(attacker)
        if not origin then return end
        local delta=origin.Position-r.Position
        local dist,stun,factor=Combat.power(index,delta.Magnitude,now,p.lastImpact)
        p.lastImpact=now
        p.immune=now+math.max(3,stun)
        victim:SetAttribute("MFShieldUntil",now+5)
        if spec[6]<0 and delta.Magnitude>.1 then dir=delta.Unit end
        local duration=math.max(.24,dist/65)
        if r:CanSetNetworkOwnership() then r:SetNetworkOwner(nil) end
        if dist>0 then
            local attachment=Instance.new("Attachment",r)
            local v=Instance.new("LinearVelocity")
            v.Attachment0=attachment;v.MaxForce=math.max(1,r.AssemblyMass)*2200
            v.VectorVelocity=dir*dist/duration+Vector3.yAxis*3;v.Parent=r
            local slot=raids.slots[victim]
            if slot and slot.match and slot.match.runner==victim then slot.match.pushUntil=now+duration+.25 end
            local start=r.Position
            local elapsed=0
            local pre,post
            local function finish()
                pre:Disconnect();post:Disconnect()
                v:Destroy();attachment:Destroy()
                if r.Parent then r.AssemblyLinearVelocity=Vector3.zero end
            end
            pre=game.RunService.PreSimulation:Connect(function(dt)
                if not r.Parent or not v.Parent then finish();return end
                local remaining=math.max(0,dist-(r.Position-start):Dot(dir))
                v.VectorVelocity=dir*math.min(dist/duration,remaining/math.max(dt,.001))+Vector3.yAxis*2
            end)
            post=game.RunService.PostSimulation:Connect(function(dt)
                elapsed+=dt
                if not r.Parent then finish();return end
                local projected=(r.Position-start):Dot(dir)
                if projected>=dist-.05 or elapsed>=duration+.055 then
                    if projected>dist and projected-dist<5 then r.CFrame-=dir*(projected-dist) end
                    if index==5 and h.PlatformStand then
                        -- Keep a tumbling avatar from rolling past the landing point.
                        r.AssemblyAngularVelocity=Vector3.zero
                        local brake=Instance.new("LinearVelocity")
                        brake.Attachment0=Instance.new("Attachment",r)
                        brake.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
                        brake.PrimaryTangentAxis=Vector3.xAxis; brake.SecondaryTangentAxis=Vector3.zAxis
                        brake.PlaneVelocity=Vector2.zero; brake.MaxForce=r.AssemblyMass*1300
                        brake.Parent=r
                        local remaining=math.max(.05,stun-elapsed)
                        game.Debris:AddItem(brake.Attachment0,remaining)
                        game.Debris:AddItem(brake,remaining)
                    end
                    finish()
                end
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
        task.delay(math.max(stun,duration)+.15,function()
            if r.Parent and r:CanSetNetworkOwnership() then r:SetNetworkOwnershipAuto() end
        end)
        if not simulated and index==5 then require(script.Parent.Scene39).nuclear(r.Position) end
        update:FireAllClients("impact",{victim=victim,index=index,point=r.Position,scale=factor,stun=stun})
    end
    local function attack(a,uid,upper)
        if not allow(a,"combat",.18) or type(uid)~="number" or uid%1~=0 or math.abs(uid)>=2^53 then return end
        local b=if simulated then simulated[uid] else Players:GetPlayerByUserId(uid)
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
        if not simulated then
            a:SetAttribute("MFCooldownLength",G.gear[index][5])
            a:SetAttribute("MFCooldownEnd",p.attackAt)
        end
        upper=upper==true and index<=5
        if upper then
            local h=a.Character:FindFirstChildOfClass("Humanoid")
            if h and h.FloorMaterial~=Enum.Material.Air then h.Jump=true end
        end
        update:FireAllClients("strike",{attacker=a,index=index,upper=upper})
        if index<=5 then impact(a,b,index,forward);return end
        local orb=Instance.new("Part")
        orb.Name="Pulse";orb.Shape=Enum.PartType.Ball;orb.Size=Vector3.one*(if index==6 then .85 else 1.55)
        orb.Material=Enum.Material.Neon;orb.Color=if index==6 then Color3.fromRGB(99,227,255) else Color3.fromRGB(187,97,255)
        orb.Anchored=true;orb.CanCollide=false;orb.CanTouch=false;orb.CanQuery=false
        orb.CFrame=CFrame.lookAt(r.Position,t.Position)
        if index==6 then orb.Shape=Enum.PartType.Block;orb.Size=Vector3.new(.48,.48,1.68) end
        orb.Parent=workspace
        local top=Instance.new("Attachment",orb);top.Position=Vector3.new(0,.4,0)
        local bottom=Instance.new("Attachment",orb);bottom.Position=Vector3.new(0,-.4,0)
        local trail=Instance.new("Trail",orb);trail.Attachment0=top;trail.Attachment1=bottom
        trail.Lifetime=.17;trail.LightEmission=1;trail.Color=ColorSequence.new(orb.Color);trail.Transparency=NumberSequence.new(0,1)
        if index==7 then
            local ring=Instance.new("CylinderHandleAdornment",orb)
            ring.Adornee=orb;ring.Radius=1.8;ring.Height=.12;ring.Color3=orb.Color;ring.Transparency=.56
        end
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
    end
    if simulated then return attack end
    local hit=Instance.new("RemoteEvent")
    hit.Name="Golpear";hit.Parent=game.ReplicatedStorage.MutantFactoryRemotes
    hit.OnServerEvent:Connect(attack)
end
return Combat
