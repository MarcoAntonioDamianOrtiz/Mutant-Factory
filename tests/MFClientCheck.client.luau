if not game.RunService:IsStudio() then return end
local remote=game.ReplicatedStorage:WaitForChild("MFCheckChannel",40)
if not remote then return end
local sts=game:GetService("StudioTestService")
local trade
remote.OnClientEvent:Connect(function(kind,data)
    if kind=="trade" then trade=data
    elseif kind=="invite" then remote:FireServer("trade","invite",data)
    elseif kind=="tradeEnd" then remote:FireServer("ended")
    elseif kind=="leave" and sts:CanLeaveTest() then sts:LeaveTest()
    elseif kind=="act" then
        if trade and trade.rev==data.rev then
            remote:FireServer("trade",data.verb,trade.token,trade.rev,trade.items[1].id)
        end
    end
end)
remote:FireServer("ready")
