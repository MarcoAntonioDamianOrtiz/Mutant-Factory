local S=require(script.Parent.GameState)
local Players=game:GetService("Players")
local T={}
local eligible=S.tradable
function T.items(p)
    local list={}
    for _,u in p.units do
        if eligible(p,u.id) then table.insert(list,{id=u.id,part=u.part}) end
    end
    return list
end
function T.new(a,b)
    return {a=a,b=b,token=game:GetService("HttpService"):GenerateGUID(false),rev=0,
        phase="invite",offers={},votes={},expires=time()+30}
end
function T.change(t,p,verb,value,rev)
    if t.a.exchange or t.b.exchange or rev~=t.rev or (p~=t.a and p~=t.b) or t.phase=="saving" or time()>=t.expires then return false end
    if t.phase=="invite" then
        if p~=t.b or verb~="accept" then return false end
        t.phase="offer";t.expires=time()+120
    elseif verb=="offer" then
        local u=eligible(p,value)
        if not u then return false end
        t.offers[p]={id=u.id,part=u.part}
        t.phase="offer";t.votes={}
    elseif verb=="confirm" then
        if t.votes[p] then return false end
        for _,profile in {t.a,t.b} do
            local item=t.offers[profile]
            local u=item and eligible(profile,item.id)
            if not u or u.part~=item.part then return false end
        end
        if t.offers[t.a].part==t.offers[t.b].part then return false end
        t.votes[p]=true
        if not (t.votes[t.a] and t.votes[t.b]) then return true end
        t.phase=if t.phase=="offer" then "review" else "saving"
        t.votes={}
    else return false end
    t.rev+=1
    return true
end

function T.bind(active,plots,store,saving,action,update,notify,publish,allow,raids)
    local sessions={}
    local function ready(player)
        local p=active[player]
        return p and (game.RunService:IsStudio() or player:GetAttribute("MFCanTrade")==true) and not p.exchange and plots:get(player.UserId) and store:valid(player.UserId)
            and not raids.busy(player) and player.Parent==Players
    end
    local function send(t)
        for _,player in {t.sender,t.receiver} do
            local p=active[player]
            local other=if player==t.sender then t.receiver else t.sender
            local q=active[other]
            update:FireClient(player,"trade",{token=t.token,phase=t.phase,rev=t.rev,other=other.Name,
                receiver=player==t.receiver,items=T.items(p),mine=t.offers[p],theirs=t.offers[q],
                voted=t.votes[p],accepted=t.votes[q],seconds=math.ceil(t.expires-time())})
        end
    end
    local function finish(t,msg)
        for _,player in {t.sender,t.receiver} do
            sessions[player]=nil
            if player.Parent==Players then update:FireClient(player,"tradeEnd",{token=t.token,msg=msg}) end
        end
    end
    local function leave(player)
        local t=sessions[player]
        if t and t.phase~="saving" then finish(t,"Intercambio cancelado.") end
    end
    action.OnServerEvent:Connect(function(player,kind,verb,token,rev,value)
        if kind~="trade" or not allow(player,"trade",.18) then return end
        local t=sessions[player]
        if t then
            if t.token~=token or t.phase=="saving" then return end
            if verb=="cancel" then leave(player);return end
            if time()>=t.expires or active[t.sender]~=t.a or active[t.receiver]~=t.b then leave(player);return end
            if not ready(t.sender) or not ready(t.receiver) then leave(player);return end
            if not T.change(t,active[player],verb,value,rev) then send(t);return end
            send(t)
            if t.phase~="saving" then return end
            local a,b=t.a,t.b
            local x,y=a.userId,b.userId
            if saving[x] or saving[y] then finish(t,"Guardado en curso. Inténtalo de nuevo.");return end
            saving[x]=true;saving[y]=true
            local function connected()
                return store:owns(a) and store:owns(b) and active[t.sender]==a and active[t.receiver]==b and t.sender.Parent==Players and t.receiver.Parent==Players
            end
            local ok,status=pcall(store.exchange,store,a,b,t.offers[a].id,t.offers[b].id,connected)
            saving[x]=nil;saving[y]=nil
            if not ok or status=="pending" then
                finish(t,"Verificando intercambio.")
                for _,who in {t.sender,t.receiver} do
                    if who.Parent==Players then who:Kick("Guardado pendiente. Vuelve a entrar para recuperar el intercambio.") end
                end
                return
            end
            finish(t,if status=="swap" then "¡Intercambio completado! Revisa tu almacén." else "Intercambio cancelado. Conservas tu pieza.")
            for _,who in {t.sender,t.receiver} do if active[who] then publish(who) end end
        elseif verb=="invite" and type(token)=="number" and math.isfinite(token) and token%1==0 and math.abs(token)<2^53 and allow(player,"invite",5) then
            local other=Players:GetPlayerByUserId(token)
            if not other or other==player or sessions[other] or not ready(player) or not ready(other) then
                notify(player,"Ambos necesitan base y estar fuera de incursiones.");return
            end
            if #T.items(active[player])==0 or #T.items(active[other])==0 then
                notify(player,"Ambos necesitan una pieza comprada y guardada.");return
            end
            t=T.new(active[player],active[other]);t.sender=player;t.receiver=other
            sessions[player]=t;sessions[other]=t;send(t)
        end
    end)
    task.spawn(function()
        while task.wait(1) do
            for player,t in sessions do
                if t.phase~="saving" and (time()>=t.expires or not ready(player)) then leave(player) end
            end
        end
    end)
    return leave
end
return T
