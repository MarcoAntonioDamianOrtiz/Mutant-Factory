local Plots={}; Plots.__index=Plots
function Plots.new(count) return setmetatable({count=count,owners={},byUser={}},Plots) end
function Plots:get(userId) return self.byUser[userId] end
function Plots:assign(userId)
    if self.byUser[userId] then return self.byUser[userId] end
    for i=1,self.count do if not self.owners[i] then self.owners[i]=userId; self.byUser[userId]=i; return i end end
    return nil
end
function Plots:claim(userId,i)
    if self.byUser[userId] or type(i)~="number" or i%1~=0 or i<1 or i>self.count or self.owners[i] then return false end
    self.owners[i]=userId;self.byUser[userId]=i
    return true
end
function Plots:release(userId)
    local i=self.byUser[userId]; if i then self.owners[i]=nil; self.byUser[userId]=nil end
end
return Plots
