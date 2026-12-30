-- Conservar las compras antiguas. Nunca conceder el pase por una respuesta del cliente.
local F={pass2=0,pass3=0}
local market=game:GetService("MarketplaceService")
local function grant(player,p,active,publish,level)
    local id=F["pass"..level]
    if id==0 then return false end
    local ok,owned=pcall(market.UserOwnsGamePassAsync,market,player.UserId,id)
    if not ok or not owned or active[player]~=p then return false end
    p.licenses[tostring(id)]=true
    if level==2 then p.deck=true elseif p.deck then p.loft=true end
    publish(player)
    return true
end
function F.load(player,p,active,publish)
    task.spawn(function()
        if not p.deck then grant(player,p,active,publish,2) end
        if p.deck and not p.loft then grant(player,p,active,publish,3) end
    end)
end
function F.prompt(player,p,active,publish,notify,level)
    local id=F["pass"..level]
    if id<=0 then notify(player,"Pase en preparación · No se cobra.");return end
    if grant(player,p,active,publish,level) then return end
    local ok,info=pcall(market.GetProductInfoAsync,market,id,Enum.InfoType.GamePass)
    if not ok or not info.IsForSale or active[player]~=p then notify(player,"Pase no disponible");return end
    local success=pcall(market.PromptGamePassPurchase,market,player,id)
    if not success then notify(player,"Roblox no abrió la compra") end
end
function F.bind(active,publish)
    market.PromptGamePassPurchaseFinished:Connect(function(player,id,bought)
        if bought and active[player] and (id==F.pass2 or id==F.pass3) then F.load(player,active[player],active,publish) end
    end)
end
return F
