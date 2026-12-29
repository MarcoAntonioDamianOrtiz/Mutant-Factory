if not game.RunService:IsStudio() then return end
local sts=game:GetService("StudioTestService")
if sts:GetTestArgs()~="MF034" then return end
local stage="init"
local finished=false
local function stop(result)
    if finished then return end
    finished=true
    sts:EndTest(result)
end
task.delay(45,function() stop("timeout: "..stage) end)
local ok,err=pcall(function()
    local modules=game.ServerScriptService.MutantFactoryServer
    local Store=require(modules.ProfileStore)
    local Trade=require(modules.TradeService)
    local R=require(modules.RaidService)
    local S=require(modules.GameState)
    local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
    local db=Store.memory()
    local store=Store.new(db,"multiplayer",os.time)
    local ready,ended,profiles,slots={},{},{},{}
    local channel=Instance.new("RemoteEvent")
    channel.Name="MFCheckChannel"
    channel.OnServerEvent:Connect(function(player,verb)
        if verb=="ready" and not table.find(ready,player) then table.insert(ready,player)
        elseif verb=="ended" then ended[player]=true end
    end)
    channel.Parent=game.ReplicatedStorage
    stage="join"
    repeat task.wait(.1) until #ready==2
    local a,b=ready[1],ready[2]
    for i,player in ready do
        local uid=player.UserId
        local p=assert(store:load(uid,0))
        p.coins=10000
        assert(S.buy(p,{part=C.parts[i+4],expiresAt=60},0))
        assert(S.deposit(p)==1)
        local ids={}
        for j=1,4 do ids[j]=p.units[j].id end
        assert(S.assemble(p,ids,0))
        for _,food in {"chile","chile","baya"} do assert(S.hit(p,food,false)) end
        p.contractsDone=3
        assert(store:save(p,false),"preflight "..uid)
        profiles[player]=p;slots[uid]=i
    end
    local plots={get=function(_,uid) return slots[uid] end}
    local function noop() end
    local last={}
    local function allow(player,key,delay)
        last[player]=last[player] or {}
        if time()-(last[player][key] or -100)<delay then return false end
        last[player][key]=time()
        return store:valid(player.UserId)
    end
    local seen={}
    local updates={}
    function updates:FireClient(player,kind,data)
        seen[player]=data
        channel:FireClient(player,kind,data)
    end
    local tradeLeave=Trade.bind(profiles,plots,store,{},channel,updates,noop,noop,allow,{busy=function() return false end})
    stage="trade"
    channel:FireClient(a,"invite",b.UserId)
    local function act(player,verb,rev)
        stage=verb..rev
        repeat task.wait(.1) until seen[player] and seen[player].rev==rev and (verb~="confirm" or player==a or seen[player].accepted)
        task.wait(.45)
        channel:FireClient(player,"act",{verb=verb,rev=rev})
    end
    act(b,"accept",0);act(a,"offer",1);act(b,"offer",2)
    for rev=3,4 do act(a,"confirm",rev);act(b,"confirm",rev) end
    repeat task.wait(.1) until ended[a] and ended[b]
    local x,y=profiles[a],profiles[b]
    assert(x.units[5].part==6 and y.units[5].part==5 and #x.units==5 and #y.units==5,"items "..x.units[5].part.." "..y.units[5].part)
    stage="guard"
    local arena=R.new()
    assert(arena:open(a,x,0) and arena:open(b,y,0))
    local m=assert(arena:start(a,b,11,Vector3.zero))
    assert(R.step(m,14,Vector3.zero,Vector3.zero,Vector3.zAxis*80)=="recover")
    assert(arena:finish(m,14,nil))
    assert(arena:open(a,x,75) and arena:open(b,y,75))
    m=assert(arena:start(a,b,86,Vector3.zero))
    local left=false
    game.Players.PlayerRemoving:Connect(function(player)
        if player==b then
            tradeLeave(player)
            left=arena:finish(m,87,nil)
        end
    end)
    stage="disconnect"
    channel:FireClient(b,"leave")
    repeat task.wait(.1) until left
    assert(x.captures==0 and y.captures==0 and x.album.Inferno and y.album.Inferno)
    assert(store:save(x,true) and store:save(y,true))
    assert(store:load(a.UserId,1).units[5].part==6 and store:load(b.UserId,1).units[5].part==5)
end)
stop(if ok then "MF034 PASS: 2 clients, double confirmation, defense, disconnect, reload" else stage.." "..tostring(err))
