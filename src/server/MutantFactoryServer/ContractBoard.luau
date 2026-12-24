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
                table.insert(list,{name=if success then name else "Jugador "..entry.key,total=entry.value})
            end
            return list
        end)
        busy=false;expires=clock()+(if ok then 60 else 10)
        if ok then cached=rows end
        return cached or {},if ok then "" else "Sin conexión. Vuelve a intentarlo."
    end
    return board
end
return Board
