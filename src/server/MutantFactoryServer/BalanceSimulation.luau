-- Manual, deterministic comparison. One ideal solo buyer, collection every 30s,
-- no movement delay, no contract rewards, no reactor, only profitable rate upgrades.
local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local Market=require(script.Parent.Market)
local S=require(script.Parent.GameState)
local oldPrices={65000,85000,110000,140000,350000,450000,600000,800000,1500000,2000000,3000000,4000000}
local function run(seed,baseline)
    local m=Market.new(0,Random.new(seed));local p=S.new(1,0);local best={1,2,3,4}
    local ids={p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id};S.assemble(p,ids,0)
    local first={0};local offers={};local counts=table.create(7,0);local rates={}
    for t=1,7200 do
        if t%30==0 then S.collect(p,t) end
        for i=#offers,1,-1 do if offers[i].sold or offers[i].expiresAt<=t then table.remove(offers,i) end end
        for _,o in m:step(t) do
            counts[o.part.tier]+=1
            if baseline and o.part.index>16 and o.part.index<=28 then local d=table.clone(o.part);d.price=oldPrices[d.index-16];o.part=d end
            offers[#offers+1]=o
        end
        local chosen=nil
        for _,o in offers do
            local d=o.part;local gain=d.rate-C.parts[best[d.slotIndex]].rate
            if not o.sold and gain>0 and p.coins>=d.price+C.config.assemblyCost and (not chosen or gain>chosen.part.rate-C.parts[best[chosen.part.slotIndex]].rate) then chosen=o end
        end
        if chosen and S.buy(p,chosen,t) then
            S.deposit(p);local d=chosen.part;best[d.slotIndex]=d.index;ids[d.slotIndex]=p.units[#p.units].id;assert(S.assemble(p,ids,t));if not first[d.tier] then first[d.tier]=t end
        end
        if t==1800 or t==3600 or t==7200 then rates[#rates+1]=S.rate(p) end
    end
    return {first=first,rates=rates,counts=counts}
end
return function()
    local out={}
    for _,baseline in {true,false} do
        local times={{},{},{},{},{},{},{}};local rates={0,0,0};local counts=table.create(7,0)
        for seed=1,16 do
            local a=run(seed,baseline)
            for i=2,7 do if a.first[i] then table.insert(times[i],a.first[i]) end end
            for i,x in a.rates do rates[i]+=x/16 end;for i,x in a.counts do counts[i]+=x/16 end
            task.wait() -- yield between simulated sessions
        end
        local metrics={};for i=2,7 do table.sort(times[i]);metrics[tostring(i)]={reached=#times[i],medianSec=times[i][math.ceil(#times[i]/2)]} end
        out[if baseline then "original" else "revised"]={first=metrics,rates=rates,meanOffers=counts}
    end
    return out
end
