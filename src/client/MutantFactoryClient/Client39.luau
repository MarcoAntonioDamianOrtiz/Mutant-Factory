local C={}
local run=game.RunService
local player=game.Players.LocalPlayer
local busy=false
function C.benchmark(message)
    if busy then return end
    busy=true
    local start=os.clock();local frames=0
    repeat run.RenderStepped:Wait();frames+=1 until os.clock()-start>=10
    local fps=math.round(frames/(os.clock()-start))
    message("Rendimiento · "..fps.." FPS")
    if fps<30 then
        local lights,fx={},{}
        for _,v in workspace:GetDescendants() do
            if v:IsA("ParticleEmitter") and v.Enabled and v.Rate>0 then table.insert(fx,v:GetFullName())
            elseif v:IsA("Light") and v.Enabled then table.insert(lights,v:GetFullName()) end
        end
        warn("[PERF] Bajo rendimiento: "..fps.." FPS. Revisa: "..#fx.." emisores, "..#lights.." luces")
        for _,list in {fx,lights} do for i=1,math.min(6,#list) do print("[PERF]",list[i]) end end
        if #fx>0 then print("[PERF] Desactiva "..math.min(2,#fx).." ParticleEmitters cercanos") end
        if #lights>0 then print("[PERF] Reduce Range de PointLight y apaga luces distantes") end
    else print("[PERF] "..fps.." FPS · 10 s") end
    busy=false
    return fps
end
function C.start(remotes,message)
    remotes.Update.OnClientEvent:Connect(function(kind)
        if kind=="benchmark" and player.UserId==game.CreatorId then task.spawn(C.benchmark,message) end
    end)
    local pulses={}
    task.spawn(function()
        while task.wait(.28) do
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            for _,gate in game.CollectionService:GetTagged("MFGate") do
                local on=root and not gate:GetAttribute("Open") and (gate.Position-root.Position).Magnitude<10
                if on and not pulses[gate] then
                    local list={};pulses[gate]=list
                    for _,v in gate:GetChildren() do
                        if v.Name=="Post" then
                            local t=game.TweenService:Create(v,TweenInfo.new(.64,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Size=v.Size*1.05})
                            list[v]={t,v.Size};t:Play()
                        end
                    end
                    gate.Hum:Play()
                elseif not on and pulses[gate] then
                    for v,pair in pulses[gate] do pair[1]:Cancel();v.Size=pair[2] end
                    pulses[gate]=nil;gate.Hum:Stop()
                end
            end
            for gate in pulses do if not gate:IsDescendantOf(workspace) then pulses[gate]=nil end end
        end
    end)
end
return C
