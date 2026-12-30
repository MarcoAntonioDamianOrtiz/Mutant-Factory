local State=require(script.Parent.GameState)
local Progress=require(game.ReplicatedStorage.MutantFactoryShared.Progression)
local Floors={}

function Floors.buy(p,level)
    if p.exchange then return false,"Termina el intercambio primero" end
    if level~=2 and level~=3 then return false,"Piso no disponible" end
    if level==3 and not p.deck then return false,"Desbloquea el piso 2 primero" end
    if (level==2 and p.deck) or (level==3 and p.loft) then return false,"Piso ya disponible" end
    local cost=if level==2 then Progress.deckPrice else Progress.loftPrice
    if p.coins<cost then return false,"Faltan "..(cost-p.coins).." Mutacoins" end
    local buy=if level==2 then State.buyDeck else State.buyLoft
    if not buy(p) then return false,"Compra no disponible" end
    return true,"¡Piso "..level.." abierto!"
end
return Floors
