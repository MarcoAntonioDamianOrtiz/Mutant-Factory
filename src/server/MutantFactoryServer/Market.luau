local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local Market={}; Market.__index=Market
function Market.new(now,rng)
    local last={}; for i=1,#C.tiers do last[i]=now end
    return setmetatable({last=last,lastOrdinary=now,serial=0,rng=rng or Random.new()},Market)
end
function Market:remaining(tier,now)
    local g=C.tiers[tier].guarantee
    return if g==0 then 0 else math.max(0,g-(now-self.last[tier]))
end
function Market:odds(now,boost)
    boost=if boost==2 or boost==3 or boost==4 then boost else 1
    local weights,total={},0
    for i,t in C.tiers do
        local fraction=if t.guarantee==0 then 0 else math.max(0,now-self.last[i])/t.guarantee
        local w=t.weight*(if fraction>=0.8 then 2 elseif fraction>=0.5 then 1.5 else 1)*(if i>=3 then boost else 1)
        weights[i]=w; total+=w
    end
    for i,w in weights do weights[i]=w/total end
    return weights
end
function Market:offer(index,now,guaranteed)
    local part=C.parts[index]; assert(part,"Unknown part")
    self.serial+=1; self.last[part.tier]=now
    return {id=self.serial,part=part,createdAt=now,expiresAt=now+C.config.exposure,guaranteed=guaranteed,sold=false}
end
function Market:step(now,boost)
    local offers={}
    for tier=2,#C.tiers do
        if self:remaining(tier,now)==0 then offers[#offers+1]=self:offer(C.byTier[tier][self.rng:NextInteger(1,#C.byTier[tier])],now,true) end
    end
    if now-self.lastOrdinary>=C.config.cadence then
        self.lastOrdinary=now
        local roll,chosen=self.rng:NextNumber(),#C.tiers
        for tier,p in self:odds(now,boost) do roll-=p; if roll<=0 then chosen=tier; break end end
        offers[#offers+1]=self:offer(C.byTier[chosen][self.rng:NextInteger(1,#C.byTier[chosen])],now,false)
    end
    return offers
end
return Market
