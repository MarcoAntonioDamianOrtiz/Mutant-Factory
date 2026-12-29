-- Best lifetime contract total. Only confirmed saves may update this board.
local Board={}
function Board.new(store,resolve,clock)
    local scores={}
    local cached,expires,busy=nil,0,false
    local board={}
    function board.record(uid,total)
        if not store or uid<=0 or total<1 or (scores[uid] or 0)>=total then return end
        local ok=pcall(function()
            store:UpdateAsync(tostring(uid),function(old)
                return math.max(old or 0,total)
            end)
        end)
        if ok then scores[uid]=math.max(scores[uid] or 0,total) end
    end
    function board.read()
        if not store then return {},"Clasificación global disponible en servidores publicados" end
        if busy or clock()<expires then return cached or {},if cached then "" else "Actualizando. Inténtalo más tarde." end
        busy=true
        local ok,rows=pcall(function()
            local page=store:GetSortedAsync(false,10):GetCurrentPage()
            local list={}
            for _,entry in page do
                local success,name=pcall(resolve,tonumber(entry.key))
                table.insert(list,{uid=tonumber(entry.key),name=if success then name else "Jugador "..entry.key,total=entry.value})
            end
            return list
        end)
        busy=false;expires=clock()+(if ok then 60 else 10)
        if ok then cached=rows end
        return cached or {},if ok then "" else "Sin conexión. Vuelve a intentarlo."
    end
    return board
end
-- One ledger per player. A receipt retry never adds the same Robux twice.
function Board.receipt(old,receipt)
    local data=old or {total=0,seen={}}
    if not data.seen[receipt.PurchaseId] then
        data.seen[receipt.PurchaseId]=true
        data.total+=receipt.CurrencySpent
    end
    return data
end
function Board.park(panels,live,active)
    local ds=game:GetService("DataStoreService")
    local cash=live and ds:GetOrderedDataStore("MFWallet_v1")
    local spent=live and ds:GetOrderedDataStore("MFSpent_v1")
    local ledger=live and ds:GetDataStore("MFReceiptLog_v1")
    local function resolve(uid) return game.Players:GetNameFromUserIdAsync(uid) end
    local lists={cash=Board.new(cash,resolve,time),spent=Board.new(spent,resolve,time)}
    local function redraw()
        for key,list in lists do
            local rows,msg=list.read()
            if not live and key=="cash" then
                for player,p in active do table.insert(rows,{name=player.Name,total=p.coins}) end
                table.sort(rows,function(a,b) return a.total>b.total end)
            end
            for i=1,8 do
                local row=rows[i]
                panels[key][i].Text=if row then string.format("%d.  %s     %d %s",i,row.name,row.total,if key=="cash" then "M" else "R$") elseif i==1 then (if live and msg~="" then "Actualizando…" else "Sin registros") else ""
            end
        end
    end
    task.spawn(function() while true do redraw();task.wait(if live then 65 else 4) end end)
    local last={}
    local api={}
    api.readWallet=lists.cash.read
    function api.wallet(uid,value)
        if not cash or uid<=0 or last[uid]==value then return end
        local ok=pcall(function() cash:SetAsync(tostring(uid),value) end)
        if ok then last[uid]=value end
    end
    function api.recordReceipt(receipt)
        if not ledger then return false end
        local ok,data=pcall(function()
            return ledger:UpdateAsync(tostring(receipt.PlayerId),function(old) return Board.receipt(old,receipt) end)
        end)
        if not ok then return false end
        return pcall(function()
            spent:UpdateAsync(tostring(receipt.PlayerId),function(old) return math.max(old or 0,data.total) end)
        end)
    end
    return api
end
return Board
