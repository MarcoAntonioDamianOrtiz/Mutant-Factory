-- Tests are invoked manually from Studio, never by the game bootstrap.
return function()
    local shared = game:GetService("ReplicatedStorage"):FindFirstChild("MutantFactoryShared")
    local function module(folder, name)
        local object = folder:FindFirstChild(name)
        assert(object, "Missing implementation: " .. name)
        return require(object)
    end
    local tests = {}
    local function test(name, fn) tests[#tests+1] = {name, fn} end
    local function state() return module(script.Parent, "GameState") end
    local function catalog() return module(shared, "Catalog") end
    local function market() return module(script.Parent, "Market") end
    test("01 starter wallet, spend and rejection", function()
        local S = state(); local p = S.new(1, 0)
        assert(p.coins == 100 and #p.units == 4)
        assert(not S.spend(p, -10) and not S.spend(p, 101) and not S.spend(p, 0/0))
        assert(S.spend(p, 100) and p.coins == 0)
        assert(not S.credit(p, -1) and S.credit(p, 60) and p.coins == 60)
    end)
    test("02 unique plot allocation, full and release", function()
        local P = module(script.Parent,"Plots").new(6)
        for i=1,6 do assert(P:assign(i)==i) end
        assert(P:assign(2)==2 and P:assign(7)==nil)
        P:release(3); assert(P:assign(7)==3 and P:get(3)==nil)
    end)
    test("03 index, slots, rarity and percentages", function()
        local C=catalog(); assert(#C.parts==28 and #C.tiers==7)
        local total=0; for _,t in C.tiers do total+=t.weight end
        assert(math.abs(total-100)<0.000001)
        for i,d in C.parts do
            assert(d.index==i and d.slot==C.slots[(i-1)%4+1] and d.tier==math.ceil(i/4))
            if i>1 then assert(d.rate>C.parts[i-1].rate and d.price>C.parts[i-1].price) end
        end
    end)
    test("04 independent guarantee clocks and weighted normalization",function()
        local M=market().new(0, Random.new(7)); local o=M:step(3600)
        local seen={}; for _,offer in o do if offer.guaranteed then seen[offer.part.tier]=true end end
        for i=2,7 do assert(seen[i], "Missing guarantee "..i) end
        local p=M:odds(3601); local sum=0; for _,v in p do sum+=v end
        assert(math.abs(sum-1)<0.000001 and #M:step(3601)==0)
        assert(M:remaining(7,3601)==3599)
    end)
    test("04 single stock purchase, no double debit", function()
        local S=state(); local M=market().new(0,Random.new(5)); local a=S.new(1,0); local b=S.new(2,0)
        local offer=M:offer(1,0,false)
        assert(S.buy(a,offer,1) and a.coins==0 and #a.units==5)
        assert(not S.buy(b,offer,1) and b.coins==100 and #b.units==4)
        local expired=M:offer(1,0,false); assert(not S.buy(b,expired,24) and b.coins==100)
    end)
    test("05 inventory pending ownership and reconnect",function()
        local S=state(); local p=S.new(1,0); local o=market().new(0,Random.new(5)):offer(1,0,false)
        assert(S.buy(p,o,0) and p.units[5].status=="pending")
        assert(S.deposit(p)==1 and S.deposit(p)==0 and p.units[5].status=="stored")
        assert(p.units[1].id~=p.units[5].id)
        for i=6,40 do p.units[i]={id=tostring(i),part=1,status="stored"} end
        p.coins=100; assert(not S.buy(p,market().new(0,Random.new(8)):offer(1,0,false),0) and p.coins==100)
    end)
    test("06 assembly validates four slots; replacement retains identity",function()
        local S=state(); local p=S.new(1,0); local ids={p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id}
        assert(not S.assemble(p,{ids[1],ids[1],ids[3],ids[4]},0))
        assert(S.assemble(p,ids,0) and p.coins==100 and S.rate(p)==10)
        local id=p.creature.id; assert(S.buy(p,market().new(0,Random.new(4)):offer(1,0,false),0)); assert(not S.assemble(p,{p.units[5].id,ids[2],ids[3],ids[4]},1))
        S.deposit(p); S.credit(p,25); assert(S.assemble(p,{p.units[5].id,ids[2],ids[3],ids[4]},1))
        assert(p.creature.id==id and p.units[1].status=="stored" and p.coins==0)
    end)
    test("07 production settles, caps and cannot claim twice", function()
        local S=state(); local p=S.new(1,0); assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        assert(S.collect(p,10)==100 and p.coins==200 and S.collect(p,10)==0)
        assert(S.collect(p,1000)==6000 and S.collect(p,1000)==0)
        S.disconnect(p,1010); S.reconnect(p,2000); assert(S.collect(p,2000)==100)
    end)
    test("07 assembly discards forged extra keys",function()
        local S=state();local p=S.new(1,0);local ids={p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id,extra=p.units[4].id}
        assert(S.assemble(p,ids,0));assert(S.rate(p)==10 and p.creature.units.extra==nil)
    end)
    test("08 first Inferno, incorrect pattern, one discovery reward",function()
        local S=state(); local p=S.new(1,0); assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        assert(S.harvest(p,"chile") and S.harvest(p,"baya"))
        assert(S.hit(p,"baya",false) and p.recipe==0)
        for _,name in {"chile","chile","baya"} do assert(S.hit(p,name,false)) end
        assert(p.creature.mutation=="Inferno" and p.coins==200 and S.rate(p)==10)
        for _,name in {"chile","chile","baya"} do S.harvest(p,name); assert(S.hit(p,name,false)) end
        assert(p.coins==200)
    end)
    test("09 contract accepts discovery, practice hits and one reward",function()
        local S=state(); local p=S.new(1,0); assert(not S.acceptContract(p))
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,name in {"chile","chile","baya"} do assert(S.hit(p,name,false)) end
        assert(S.acceptContract(p) and not S.acceptContract(p))
        for i=1,3 do assert(S.hit(p,"practice",true)) end
        assert(p.coins==260 and not S.hit(p,"practice",true) and p.coins==260)
    end)
    local passed, errors=0,{}
    for _,entry in tests do local ok, err=pcall(entry[2]); if ok then passed+=1 else errors[#errors+1]=entry[1]..": "..tostring(err) end end
    return {passed=passed,total=#tests,errors=errors}
end
