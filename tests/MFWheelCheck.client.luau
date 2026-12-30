if not game.RunService:IsStudio() then return end
local rs=game.ReplicatedStorage
local r=rs:WaitForChild("WheelSpec39",30)
if not r then return end
local rem=rs:WaitForChild("MutantFactoryRemotes")
rem:WaitForChild("Update").OnClientEvent:Connect(function(k,d)
    if k~="sharedWheel" then return end
    task.wait(d.duracion+.9)
    local wheel=workspace.MutantFactoryMap.Ruleta
    if wheel:FindFirstChild("Rotor") and wheel:GetAttribute("WinnerIndex")==d.index then
        r:FireServer("seen",d.index,d.inicio)
    else r:FireServer("seen",-1,d.inicio) end
end)
r.OnClientEvent:Connect(function()
    rem.Action:FireServer("wheelAction","roll")
    task.wait(.8)
    rem.Action:FireServer("wheelAction","roll")
end)
r:FireServer("ready")
