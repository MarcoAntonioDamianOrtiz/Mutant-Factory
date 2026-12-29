if not game.RunService:IsStudio() then return end
local r=game.ReplicatedStorage:WaitForChild("MF38test",40)
if not r then return end
r.OnClientEvent:Connect(function(id) game.ReplicatedStorage.MutantFactoryRemotes:WaitForChild("TestHit"):FireServer(id) end)
r:FireServer()
