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
    return setmetatable({backend=backend,token=token,clock=clock,deadlines={}},Store)
end
local function validRecord(record)
    return type(record)=="table" and record.version==1 and (record.owner==nil or type(record.owner)=="string") and type(record.untilTime)=="number" and math.isfinite(record.untilTime)
end
function Store:load(uid,now)
    local ok,result=pcall(function()
        return self.backend:UpdateAsync("u:"..uid,function(record)
            local wall=self.clock();local saved
            if record==nil then saved=Codec.encode(S.new(uid,now),uid)
            elseif not validRecord(record) or (record.owner and record.owner~=self.token and record.untilTime>wall) then return nil
            else saved=Codec.encode(record.profile,uid) end
            if not saved then return nil end
            return {version=1,owner=self.token,untilTime=wall+LEASE,profile=saved}
        end)
    end)
    if not ok then return nil,"backend" end
    if not validRecord(result) or result.owner~=self.token or result.untilTime<=self.clock() then return nil,"locked or invalid" end
    local p=Codec.decode(result.profile,uid,now);if not p then return nil,"invalid profile" end
    self.deadlines[uid]=result.untilTime;return p
end
function Store:save(p,release)
    local uid=p.userId;local snapshot=Codec.encode(p,uid)
    if not snapshot then return false,"invalid profile" end
    local ok,result=pcall(function()
        return self.backend:UpdateAsync("u:"..uid,function(record)
            local wall=self.clock()
            if not validRecord(record) or record.owner~=self.token or record.untilTime<=wall then return nil end
            return {version=1,owner=if release then nil else self.token,untilTime=if release then 0 else wall+LEASE,profile=snapshot}
        end)
    end)
    if not ok then return false,"backend" end
    if not validRecord(result) or (release and result.owner~=nil) or (not release and result.owner~=self.token) then self.deadlines[uid]=nil;return false,"lost lease" end
    if release then self.deadlines[uid]=nil else self.deadlines[uid]=result.untilTime end
    return true
end
function Store:valid(uid) return (self.deadlines[uid] or 0)>self.clock()+5 end
return Store
