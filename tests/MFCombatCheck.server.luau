if not game.RunService:IsStudio() then return end
local test=game:GetService("StudioTestService")
if test:GetTestArgs()~="Forge38" then return end
local rs=game.ReplicatedStorage
local remote=Instance.new("RemoteEvent")
remote.Name="MF38test"
local ready={}
remote.OnServerEvent:Connect(function(p) ready[p]=true end)
remote.Parent=rs
task.delay(85,function() test:EndTest("timeout") end)
local ok,result=pcall(function()
    repeat task.wait(.25) until #game.Players:GetPlayers()>=2
    local a,b=unpack(game.Players:GetPlayers())
    repeat task.wait(.3) until ready[a] and ready[b] and a.Character and b.Character and a.Character.PrimaryPart and b.Character.PrimaryPart
    local rem=rs:WaitForChild("MutantFactoryRemotes")
    rem:WaitForChild("Golpear")
    local arena={slots={},opponents=function(x,y) return x==a and y==b end}
    local p,q={verified={}},{ }
    local active={[a]=p,[b]=q}
    local hit
    local hook=rem.ChildAdded:Connect(function(o) if o.Name=="Golpear" then o.Name="TestHit";hit=o end end)
    require(game.ServerScriptService.MutantFactoryServer.Combat).bind(active,arena,rem.Update,function()return true end,{valid=function()return true end})
    task.wait(.5)
    hook:Disconnect()
    assert(hit,"no test remote")
    local platform=Instance.new("Part",workspace)
    platform.Size=Vector3.new(160,1,90);platform.Anchored=true;platform.Position=Vector3.new(0,130,0)
    local g=require(rs.MutantFactoryShared.GearCatalog)
    task.wait(3)
    local h=b.Character.Humanoid
    local initial=h.WalkSpeed
    local log={}
    for _,i in {1,2,3,4,5,6,7} do
        local d=if i>5 then 18 else 3.25
        for _,v in {a,b} do local root=v.Character.HumanoidRootPart;root.Anchored=false;root:SetNetworkOwner(nil);root.AssemblyLinearVelocity=Vector3.zero end
        a.Character:PivotTo(CFrame.lookAt(Vector3.new(0,134,0),Vector3.new(d,134,0)))
        b.Character:PivotTo(CFrame.new(d,134,0))
        a:SetAttribute("MFGear",i)
        p.verified[tostring(g.gear[i][2])]=true
        p.attackAt=0;q.immune=0
        task.wait(.58)
        for _,v in {a,b} do
            local root=v.Character.HumanoidRootPart
            root:SetNetworkOwner(nil)
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
            local x=if v==a then 0 else d
            root.CFrame=CFrame.lookAt(Vector3.new(x,133.5,0),Vector3.new(x+1,133.5,0))
        end
        local got=false
        local event=hit.OnServerEvent:Connect(function(who,uid) got=who==a and uid==b.UserId end)
        remote:FireClient(a,b.UserId)
        local deadline=time()+4
        repeat task.wait(.05) until q.immune>0 or time()>deadline
        event:Disconnect()
        local x,y=a.Character.PrimaryPart,b.Character.PrimaryPart
        assert(q.immune>0,table.concat({i,tostring(got),tostring(x.Position),tostring(y.Position),tostring(x.CFrame.LookVector),tostring(p.attackAt),h.Health,tostring(a:GetAttribute("MFGear"))},"/"))
        task.wait(.65)
        local stun=g.gear[i][7]
        if stun>0 then
            assert(h.WalkSpeed==0,"no stun "..i)
            task.wait(stun)
            assert(h.WalkSpeed==initial,"restore "..i)
        end
        local delta=b.Character.PrimaryPart.Position.X-d
        if i==7 then assert(delta<0,"no pull") end
        table.insert(log,i.."="..math.floor(delta+.5))
    end
    return table.concat(log,",")
end)
test:EndTest(tostring(ok).." "..tostring(result))
