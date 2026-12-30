if not game.RunService:IsStudio() then return end
local test=game:GetService("StudioTestService")
if test:GetTestArgs()~="MF39" then return end
local r=Instance.new("RemoteEvent")
r.Name="WheelSpec39"
local ready,seen={},{}
local total=0
r.OnServerEvent:Connect(function(p,k,a,b)
    if k=="ready" then ready[p]=true else seen[p]={a,b};total+=1 end
end)
r.Parent=game.ReplicatedStorage
task.delay(62,function() test:EndTest("Tiempo agotado "..total) end)
repeat task.wait(.25) until #game.Players:GetPlayers()==2
local p,q=unpack(game.Players:GetPlayers())
repeat task.wait(.25) until ready[p] and ready[q] and p.Character and q.Character
local map=workspace.MutantFactoryMap
for i=1,10 do
    p.Character:PivotTo(map.Lab1.Claim.CFrame+Vector3.yAxis*3)
    task.wait(1)
    if p:GetAttribute("MFPlot") then break end
end
if not p:GetAttribute("MFPlot") then test:EndTest("No se pudo reclamar");return end
for i,v in {p,q} do v.Character:PivotTo(map.Ruleta.Core.CFrame+Vector3.new(-4,0,3*i)) end
task.wait(2)
r:FireClient(p)
repeat task.wait(.1) until seen[p] and seen[q]
local ok=seen[p][1]==seen[q][1] and seen[p][2]==seen[q][2] and seen[p][1]==map.Ruleta:GetAttribute("WinnerIndex")
test:EndTest(tostring(ok).." · dos clientes · "..seen[p][1].." / "..seen[q][1].." · "..total.." avisos")
