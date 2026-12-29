local S=require(script.Parent.GameState)
local Codec=require(script.Parent.ProfileCodec)
local Store={};Store.__index=Store
local LEASE=180
function Store.memory()
    local values={}
    local function copy(t)
        if type(t)~="table" then return t end
        local out={};for k,v in t do out[k]=copy(v) end;return out
    end
    return {UpdateAsync=function(_,key,transform)
        local nextValue=transform(copy(values[key]));if nextValue==nil then return nil end
        values[key]=copy(nextValue);return copy(nextValue)
    end}
end
function Store.new(backend,token,clock)
    return setmetatable({backend=backend,token=token,clock=clock,deadlines={},sessions={}},Store)
end
local function validRecord(record)
    return type(record)=="table" and record.version==1 and (record.owner==nil or type(record.owner)=="string") and type(record.untilTime)=="number" and math.isfinite(record.untilTime)
end
-- Each profile retains its original unit until both snapshots are durable.
-- Recovery seals an undecided transaction as cancelled, even if a late writer retries.
function Store:decide(tx,commit)
    local ok,result=pcall(function()
        return self.backend:UpdateAsync("trade:"..tx,function(old)
            if old~=nil then return old end
            return if commit then "swap" else "cancel"
        end)
    end)
    if ok and (result=="swap" or result=="cancel") then return result end
end
local function apply(p,decision)
    local t=p.exchange
    if decision=="swap" then
        S.unit(p,t.id).part=t.take
        p.foundParts[t.take]=true
    end
    p.exchange=nil
end
function Store:exchange(a,b,one,two,connected)
    if a.userId==b.userId or a.exchange or b.exchange or not self:valid(a.userId) or not self:valid(b.userId) then return "cancel" end
    if not self:owns(a) or not self:owns(b) then return "cancel" end
    local x,y=S.tradable(a,one),S.tradable(b,two)
    if not x or not y or x.status~="stored" or y.status~="stored" or x.part==y.part then return "cancel" end
    local tx=game:GetService("HttpService"):GenerateGUID(false)
    a.exchange={tx=tx,id=x.id,give=x.part,take=y.part}
    b.exchange={tx=tx,id=y.id,give=y.part,take=x.part}
    local ready=self:save(a,false) and connected() and self:save(b,false) and connected()
        and self:valid(a.userId) and self:valid(b.userId)
    local decision=self:decide(tx,ready)
    if not decision then return "pending" end
    apply(a,decision);apply(b,decision)
    return decision
end
function Store:owns(p)
    local session=self.sessions[p.userId]
    return session~=nil and session.profile==p
end
function Store:forget(p)
    if not self:owns(p) then return end
    self.sessions[p.userId]=nil
    self.deadlines[p.userId]=nil
end
function Store:load(uid,now)
    -- A new visit must never share a write identity with a previous visit.
    local owner=self.token..":"..game:GetService("HttpService"):GenerateGUID(false)
    local ok,result=pcall(function()
        return self.backend:UpdateAsync("u:"..uid,function(record)
            local wall=self.clock();local saved
            if record==nil then saved=Codec.encode(S.new(uid,now),uid)
            elseif not validRecord(record) or (record.owner and record.untilTime>wall) then return nil
            else saved=Codec.encode(record.profile,uid) end
            if not saved then return nil end
            return {version=1,owner=owner,untilTime=wall+LEASE,profile=saved}
        end)
    end)
    if not ok then return nil,"backend" end
    if not validRecord(result) or result.owner~=owner or result.untilTime<=self.clock() then return nil,"locked or invalid" end
    local p=Codec.decode(result.profile,uid,now);if not p then return nil,"invalid profile" end
    self.sessions[uid]={owner=owner,profile=p}
    self.deadlines[uid]=result.untilTime
    if p.exchange then
        local decision=self:decide(p.exchange.tx,false)
        if not decision then self:forget(p);return nil,"exchange unavailable" end
        apply(p,decision)
        if not self:save(p,false) then self:forget(p);return nil,"exchange recovery" end
    end
    return p
end
function Store:save(p,release)
    if not self:owns(p) then return false,"stale session" end
    local uid=p.userId
    local session=self.sessions[uid]
    if session.writing then return false,"busy" end
    local snapshot=Codec.encode(p,uid)
    if not snapshot then return false,"invalid profile" end
    session.writing=true
    local ok,result=pcall(function()
        return self.backend:UpdateAsync("u:"..uid,function(record)
            local wall=self.clock()
            if not validRecord(record) or record.owner~=session.owner or record.untilTime<=wall then return nil end
            return {version=1,owner=if release then nil else session.owner,untilTime=if release then 0 else wall+LEASE,profile=snapshot}
        end)
    end)
    session.writing=false
    if self.sessions[uid]~=session then return false,"stale session" end
    if not ok then return false,"backend" end
    if not validRecord(result) or (release and result.owner~=nil) or (not release and result.owner~=session.owner) then self.sessions[uid]=nil;self.deadlines[uid]=nil;return false,"lost lease" end
    if release then self.sessions[uid]=nil;self.deadlines[uid]=nil else self.deadlines[uid]=result.untilTime end
    return true
end
function Store:valid(uid) return (self.deadlines[uid] or 0)>self.clock()+5 end
return Store
