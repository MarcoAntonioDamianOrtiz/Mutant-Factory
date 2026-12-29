-- A raid stakes an exhibition copy. No cross-profile inventory writes.
local S=require(script.Parent.GameState)
local Visual=require(game.ReplicatedStorage.MutantFactoryShared.CreatureVisual)
local R={}
local prices={500,1250,2500}

function R.sample(p)
    if p.exchange then return end
    local form=p.creature and p.creature.mutation
    local item=form and p.album[form]
    if not item or p.contractsDone<3 or p.moving then return end
    for _,u in p.units do if u.status=="pending" then return end end
    return {form=form,parts=table.clone(item.parts),level=item.level}
end

function R.upgrade(p)
    local price=prices[p.defense+1]
    if price and S.spend(p,price) then p.defense+=1;return true end
    return false
end

function R.new()
    local arena={slots={}}
    function arena:open(id,p,now)
        local old=self.slots[id]
        if old and (old.match or old.untilTime>now) then return false end
        local sample=R.sample(p)
        if not sample then return false end
        self.slots[id]={owner=p,sample=sample,ready=now+10,untilTime=now+130,defense=p.defense}
        return true
    end
    function arena:start(a,b,now,pos)
        if a==b then return end
        for _,id in {a,b} do
            local slot=self.slots[id]
            if not slot or slot.match or not slot.sample or now<slot.ready or now>=slot.untilTime then return end
        end
        local level=self.slots[b].defense
        local m={runner=a,guard=b,last=pos,at=now,budget=6,slow=now+level*2,grace=now+2,deadline=now+50,radius=5+level}
        self.slots[a].match=m;self.slots[b].match=m
        return m
    end
    function arena.opponents(a,b,now)
        if a==b then return false end
        local x,y=arena.slots[a],arena.slots[b]
        if not x or not y or not x.sample or not y.sample then return false end
        if x.match or y.match then return x.match~=nil and x.match==y.match and now<x.match.deadline end
        return now>=math.max(x.ready,y.ready) and now<math.min(x.untilTime,y.untilTime)
    end
    function arena:finish(m,now,winner)
        local a,b=self.slots[m.runner],self.slots[m.guard]
        if not a or not b or a.match~=m or b.match~=m then return false end
        if winner and (winner~=a.owner or m.result~="capture" or now>=m.deadline) then return false end
        if winner then
            winner.trophy=b.sample
            winner.captures=math.min(999999,winner.captures+1)
        end
        for _,id in {m.runner,m.guard} do self.slots[id]={untilTime=now+60} end
        return true
    end
    return arena
end

local function point(v)
    return typeof(v)=="Vector3" and math.isfinite(v.Magnitude)
end
function R.step(m,now,pos,guard,goal)
    if m.result then return m.result end
    if not point(pos) or not point(guard) or not point(goal) or not math.isfinite(now) or now<m.at or now>=m.deadline then
        m.result="return";return m.result
    end
    if m.pushUntil and now<m.pushUntil then m.at=now;m.last=pos;return end
    local dt=now-m.at
    local delta=pos-m.last
    local distance=Vector3.new(delta.X,0,delta.Z).Magnitude
    m.budget=math.min(7,m.budget+dt*(if now<m.slow then 13 else 23)-distance)
    m.at=now;m.last=pos
    if not (m.budget>=0) or math.abs(delta.Y)>18 then m.result="return"
    elseif now>=m.grace and (guard-pos).Magnitude<=m.radius then m.result="recover"
    elseif (goal-pos).Magnitude<=7 then m.result="capture" end
    return m.result
end

local function display(item,base,carried)
    local model=Visual.build(item.parts,item.form,Vector3.zero,item.level)
    model.Name="RaidSpecimen"
    model:ScaleTo(2.7/math.max(.1,model:GetExtentsSize().Magnitude))
    local box=model:GetBoundingBox()
    model:PivotTo(CFrame.new(base.Position+Vector3.yAxis*(if carried then 3.7 else 2.1))*CFrame.Angles(0,math.sign(base.Position.X)*math.pi/2,0)*box:ToObjectSpace(model:GetPivot()))
    for _,part in model:GetDescendants() do
        if part:IsA("BasePart") then
            part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true
            if carried then
                local weld=Instance.new("WeldConstraint");weld.Part0=base;weld.Part1=part;weld.Parent=part
                part.Anchored=false
            end
        end
    end
    model.Parent=base
    return model
end

function R.bind(world,active,plots,store,action,update,notify,rootOf,allow,publish)
    local arena=R.new()
    local function lab(p) return world.labs[plots:get(p.UserId)] end
    local function valid(p)
        return active[p] and not active[p].exchange and store:valid(p.UserId) and lab(p) and rootOf(p)
    end
    local function render(p)
        local base=lab(p).raid
        local old=base:FindFirstChild("RaidSpecimen")
        if old then old:Destroy() end
        local slot=arena.slots[p]
        local item=slot and slot.sample
        if not item then item=active[p].trophy end
        local busy=slot and slot.match
        if item and not busy then display(item,base,false) end
        base.Sign.Frame.Detail.Text=if busy then "En disputa" elseif slot and slot.sample then "En juego · "..item.form elseif item then "Trofeo · "..item.form else "Desafío voluntario"
        p:SetAttribute("RaidTarget",nil)
        p:SetAttribute("RaidEnd",slot and slot.sample and slot.untilTime or nil)
        p:SetAttribute("RaidRole",if slot and slot.sample then "open" else nil)
    end
    local function finish(m,result,now)
        local a,b=m.runner,m.guard
        local win=result=="capture"
        if not arena:finish(m,now,win and active[a]) then return end
        if m.model then m.model:Destroy() end
        if m.human.Parent then
            if (a:GetAttribute("MFStunned") or 0)>now then m.human:SetAttribute("MFRestoreSpeed",m.speed)
            else m.human.WalkSpeed=m.speed end
        end
        a:SetAttribute("MFHauling",nil)
        for _,p in {a,b} do
            render(p)
            notify(p,if win then (if p==a then "¡Trofeo capturado! Mira tu pedestal." else "Se llevaron la réplica. Conservas tu original.") elseif result=="recover" then "¡Defensa exitosa! Réplica recuperada." else "Incursión cancelada. Réplica devuelta.")
        end
    end
    function arena.leave(p)
        local slot=arena.slots[p]
        if slot and slot.match then finish(slot.match,"return",workspace:GetServerTimeNow()) end
        arena.slots[p]=nil
    end
    arena.render=render
    function arena.busy(p) return arena.slots[p] and arena.slots[p].sample end
    local function menu(p,now)
        local profile=active[p]
        local slot=arena.slots[p]
        local targets={}
        for other,s in arena.slots do
            if other~=p and s.sample and not s.match and s.untilTime>now then
                table.insert(targets,"LAB "..plots:get(other.UserId).." · "..s.sample.form)
            end
        end
        table.sort(targets)
        update:FireClient(p,"raidMenu",{level=profile.defense,price=prices[profile.defense+1],wins=profile.captures,
            trophy=profile.trophy and profile.trophy.form,targets=targets,open=arena.busy(p)~=nil,
            ready=R.sample(profile)~=nil and not lab(p).private,cool=slot and math.ceil(slot.untilTime-now) or 0})
    end
    action.OnServerEvent:Connect(function(p,kind,verb)
        if kind~="raid" or not allow(p,"raid",.4) then return end
        local root=valid(p)
        if not root or (root.Position-lab(p).raid.Position).Magnitude>9 then return end
        local now=workspace:GetServerTimeNow()
        local slot=arena.slots[p]
        if slot and slot.match then return end
        if verb=="open" and not lab(p).private then
            if arena:open(p,active[p],now) then render(p);notify(p,"Preparación · 10 s. Busca un laboratorio en juego.") end
        elseif verb=="close" and slot and slot.sample then
            arena.slots[p]={untilTime=now+60};render(p)
        elseif verb=="upgrade" and not arena.busy(p) then
            if R.upgrade(active[p]) then publish(p) else notify(p,"Saldo insuficiente o defensa máxima.") end
        end
        menu(p,now)
    end)
    for i,station in world.labs do
        station.raid.Interact.Triggered:Connect(function(a)
            local root=valid(a)
            if not root or not allow(a,"raidPrompt",.4) or (root.Position-station.raid.Position).Magnitude>9 then return end
            local now=workspace:GetServerTimeNow()
            if arena.slots[a] and arena.slots[a].match then return end
            if station==lab(a) then menu(a,now);return end
            local b
            for owner in active do if plots:get(owner.UserId)==i then b=owner end end
            if not arena.busy(a) then notify(a,"Activa incursiones en tu pedestal primero.");return end
            if not b or not valid(b) or not R.sample(active[b]) or station.private or lab(a).private or not R.sample(active[a]) then
                notify(a,"Base protegida o manos ocupadas.");return
            end
            local m=arena:start(a,b,now,root.Position)
            if not m then notify(a,"Ambas bases deben estar en juego y terminar la preparación.");return end
            m.root=root;m.ownerRoot=rootOf(b)
            m.human=a.Character:FindFirstChildOfClass("Humanoid");m.speed=m.human.WalkSpeed
            m.human.WalkSpeed=if m.slow>now then 8 else 14
            a:SetAttribute("MFHauling",true)
            for _,p in {a,b} do
                render(p)
                p:SetAttribute("RaidTarget",if p==a then plots:get(a.UserId) else a.UserId)
                p:SetAttribute("RaidEnd",m.deadline)
                p:SetAttribute("RaidRole",if p==a then "run" else "guard")
                update:FireClient(p,"raidAlarm",if p==a then "¡Vuelve a tu pedestal sin usar el portal!" else "¡Intruso! Acércate a "..a.DisplayName.." para recuperar tu réplica.")
            end
            m.model=display(arena.slots[b].sample,root,true)
        end)
    end
    task.spawn(function()
        while task.wait(.1) do
            local now=workspace:GetServerTimeNow()
            for p,s in arena.slots do
                local m=s.match
                if m then
                    if m.runner~=p then continue end
                    local root,guard=valid(p),valid(m.guard)
                    if not root or not guard or root~=m.root or guard~=m.ownerRoot then
                        finish(m,"return",now)
                    else
                        m.human.WalkSpeed=if (p:GetAttribute("MFStunned") or 0)>now then 0 elseif now<m.slow then 8 else 14
                        local result=R.step(m,now,root.Position,guard.Position,lab(p).raid.Position)
                        if result then finish(m,result,now) end
                    end
                elseif now>=s.untilTime then
                    arena.slots[p]=nil
                    if s.sample then render(p);notify(p,"Ventana cerrada. Tu base está protegida.") end
                end
            end
        end
    end)
    return arena
end
return R
