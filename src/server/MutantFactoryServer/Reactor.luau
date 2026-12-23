local R={};R.__index=R
local costs={[2]=12,[3]=24,[4]=40}
function R.new() return setmetatable({points=0,boost=1,ends=0,readyAt=0,votes={}},R) end
function R:award(source)
    local n=if source=="contract" then 1 elseif source=="discovery" then 2 else 0
    self.points+=n;return n
end
function R:tick(now,eligible)
    if self.boost>1 and now>=self.ends then self.boost=1 end
    local count,counts=0,{[2]=0,[3]=0,[4]=0}
    for _,yes in eligible do if yes then count+=1 end end
    for uid,b in self.votes do if not eligible[uid] then self.votes[uid]=nil else counts[b]+=1 end end
    local majority=math.floor(count/2)+1
    if self.boost==1 and now>=self.readyAt then
        for b=2,4 do
            if counts[b]>=majority and self.points>=costs[b] then
                self.points-=costs[b];self.boost=b;self.ends=now+300;self.readyAt=self.ends+600;self.votes={};counts={[2]=0,[3]=0,[4]=0};break
            end
        end
    end
    return counts,majority,count
end
function R:vote(uid,b,eligible,now)
    self:tick(now,eligible)
    if not eligible[uid] or type(b)~="number" or not costs[b] then return false,"Voto invalido" end
    if self.boost>1 or now<self.readyAt then return false,"Reactor activo o enfriandose" end
    if self.points<costs[b] then return false,"Faltan puntos comunitarios" end
    self.votes[uid]=b;self:tick(now,eligible);return true,"Voto registrado"
end
function R:view(now,eligible)
    local counts,majority,count=self:tick(now,eligible)
    return {points=self.points,boost=self.boost,remaining=math.max(0,math.ceil(self.ends-now)),cooldown=if self.boost==1 then math.max(0,math.ceil(self.readyAt-now)) else 0,counts={counts[2],counts[3],counts[4]},majority=majority,players=count}
end
return R
