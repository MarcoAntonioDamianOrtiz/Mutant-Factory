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
        local P = module(script.Parent,"Plots").new(catalog().config.plots)
        for i=1,8 do assert(P:assign(i)==i) end
        assert(P:assign(2)==2 and P:assign(9)==nil)
        P:release(3); assert(P:assign(9)==3 and P:get(3)==nil)
    end)
    test("03 index, slots, rarity and percentages", function()
        local C=catalog(); assert(#C.parts==40 and #C.tiers==7)
        local total=0; for _,t in C.tiers do total+=t.weight end
        assert(math.abs(total-100)<0.000001)
        local prev=nil
        for page,group in C.pages do
            for k=1,4 do
                local i=(group-1)*4+k
                local d=C.parts[i]
                assert(d.index==i and d.slot==C.slots[k] and d.rank==(page-1)*4+k)
                assert(table.find(C.byTier[d.tier],i) and (i>28 or d.tier==math.ceil(i/4)))
                if prev then assert(d.rate>prev.rate and d.price>prev.price) end
                prev=d
            end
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
        local expired=M:offer(1,0,false); assert(not S.buy(b,expired,expired.expiresAt) and b.coins==100)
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
    test("07 assembly rejects unexpected fields before accepting four slots",function()
        local S=state();local p=S.new(1,0);local ids={p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id,extra=p.units[4].id}
        assert(not S.assemble(p,ids,0) and not p.creature and p.coins==100)
        ids.extra=nil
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
    test("10 reactor weights normalize without changing guarantees",function()
        local m=market().new(0,Random.new(4));local odds=m:odds(0,4);local total,rare=0,0
        for i,v in odds do total+=v;if i>=3 then rare+=v end end
        assert(math.abs(total-1)<1e-8 and math.abs(rare-40/130)<1e-8)
        assert(m:remaining(7,0)==3600 and m:remaining(5,0)==120)
    end)
    test("11 reactor majority, cost, duration and cooldown",function()
        local R=module(script.Parent,"Reactor").new();local eligible={[1]=true,[2]=true,[3]=true}
        for _=1,22 do R:award("contract") end;R:award("discovery")
        assert(not R:vote(99,3,eligible,0));assert(not R:vote(1,4,eligible,0))
        assert(R:vote(1,3,eligible,0));assert(R:view(0,eligible).boost==1)
        assert(R:vote(2,3,eligible,0));local v=R:view(0,eligible);assert(v.boost==3 and v.points==0 and v.remaining==300)
        assert(not R:vote(3,2,eligible,10));v=R:view(300,eligible);assert(v.boost==1 and v.cooldown==600)
        for _=1,12 do R:award("contract") end
        assert(not R:vote(1,2,eligible,899));assert(R:vote(1,2,{[1]=true},900));assert(R:view(900,{[1]=true}).boost==2)
    end)
    test("12 stored progress, lock and no offline earnings",function()
        local S=state();local Store=module(script.Parent,"ProfileStore");local fake=Store.memory();local clock=100
        local a=Store.new(fake,"A",function() return clock end);local b=Store.new(fake,"B",function() return clock end)
        local p=assert(a:load(8,0));assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        S.settle(p,20);assert(a:save(p,false));assert(not b:load(8,20));assert(a:save(p,true))
        clock=200;local q=assert(b:load(8,1000));assert(q.coins==100 and q.bank==200 and S.rate(q)==10)
        assert(S.collect(q,1000)==200 and not a:save(p,false));assert(b:save(q,true))
    end)
    test("13 expired lease rejects stale writes; corrupt records fail closed",function()
        local Store=module(script.Parent,"ProfileStore");local fake=Store.memory();local clock=0
        local a=Store.new(fake,"A",function() return clock end);local b=Store.new(fake,"B",function() return clock end)
        local p=assert(a:load(9,0));clock=181;assert(b:load(9,181));assert(not a:save(p,false))
        fake:UpdateAsync("u:10",function() return {version=99} end);assert(not a:load(10,0))
    end)
    test("14 failed backend does not create a replacement wallet",function()
        local Store=module(script.Parent,"ProfileStore");local fake={UpdateAsync=function() error("offline") end}
        local a=Store.new(fake,"A",function() return 0 end);assert(not a:load(10,0))
    end)
    test("15 concurrent scheduled purchases compete for real shared offer",function()
        local S=state();local a=S.new(11,0);local b=S.new(12,0);local o=market().new(0):offer(1,0,false)
        local winners,done=0,0
        for _,p in {a,b} do task.defer(function() if S.buy(p,o,1) then winners+=1 end;done+=1 end) end
        for _=1,10 do if done==2 then break end;task.wait() end
        assert(done==2 and winners==1 and a.coins+b.coins==100 and #a.units+#b.units==9)
    end)
    test("16 pending purchase, recipe, discovery and contract restore",function()
        local S=state();local Store=module(script.Parent,"ProfileStore");local fake=Store.memory();local a=Store.new(fake,"A",function() return 1 end)
        local p=assert(a:load(20,0));assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        assert(S.buy(p,market().new(0):offer(1,0,false),0));for _,name in {"chile","chile","baya"} do assert(S.hit(p,name,false)) end
        assert(S.acceptContract(p));assert(S.hit(p,"practice",true));assert(a:save(p,true))
        local q=assert(Store.new(fake,"B",function() return 2 end):load(20,500));assert(q.discovered and q.creature.mutation=="Inferno" and q.units[5].status=="pending" and q.contract==2 and q.coins==100)
        assert(S.deposit(q)==1);assert(S.hit(q,"practice",true));assert(S.hit(q,"practice",true));assert(q.coins==160 and q.contractsDone==1)
    end)
    test("17 reactor vote change and departed voters",function()
        local R=module(script.Parent,"Reactor").new();local all={[1]=true,[2]=true,[3]=true,[4]=true}
        for _=1,40 do R:award("contract") end
        assert(R:vote(1,4,all,0) and R:vote(2,4,all,0));assert(R:view(0,all).boost==1)
        assert(R:vote(2,3,all,0));assert(R:view(1,{[1]=true,[3]=true}).boost==1)
        local solo=R:view(2,{[1]=true});assert(solo.boost==4 and solo.points==0)
    end)
    test("18 original visual catalog: every module fits the named socket",function()
        local C=catalog();local A=module(shared,"CreatureArtData");local V=module(shared,"CreatureVisual")
        assert(#A.modules==40)
        local slots={}
        for i,d in A.modules do
            assert(d.index==i and d.name==C.parts[i].name and d.slot==C.parts[i].slotIndex)
            local model=V.buildPart(i,Vector3.new(10,0,20));local pivot=model:GetPivot().Position
            assert((pivot-Vector3.new(10+d.socket[1],d.socket[2],20+d.socket[3])).Magnitude<.001)
            local _,size=model:GetBoundingBox();assert(size.X>0 and size.Y>0 and size.Z>0 and math.max(size.X,size.Y,size.Z)<6)
            for _,p in model:GetDescendants() do if p:IsA("BasePart") then assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery) end end
            local socket=Vector3.new(d.socket[1],d.socket[2],d.socket[3]);if slots[d.slot] then assert((slots[d.slot]-socket).Magnitude<.0001) else slots[d.slot]=socket end
            model:Destroy()
        end
    end)
    test("19 mixed tiers assemble with separate gameplay hitboxes and Inferno",function()
        local V=module(shared,"CreatureVisual");local model=V.build({25,10,3,20},"Inferno",Vector3.zero)
        for i,index in {25,10,3,20} do assert(model["Slot"..i]:GetAttribute("PartIndex")==index) end
        assert(model.Slot1:FindFirstChild("Inferno") and model.PrimaryPart==model.Cabeza)
        for _,name in {"Cabeza","Torso","Locomocion","Accesorio"} do local h=model[name];assert(h.CanQuery and not h.CanCollide and h.Transparency==1 and h:GetAttribute("Hitbox")) end
        model:Destroy()
    end)
    test("20 conveyor module centered, scaled and follows authoritative root without collision",function()
        local V=module(shared,"CreatureVisual");local root=Instance.new("Part");root.Anchored=true;root.Position=Vector3.new(12,2,30)
        local model,offset=V.attachOffer(28,root);local cf,size=model:GetBoundingBox()
        assert((cf.Position-root.Position).Magnitude<.05 and math.abs(math.max(size.X,size.Y,size.Z)-4)<.01)
        root.CFrame=CFrame.new(12,2,38);model:PivotTo(root.CFrame*offset);assert((model:GetBoundingBox().Position-root.Position).Magnitude<.05)
        for _,p in model:GetDescendants() do if p:IsA("BasePart") then assert(p.Anchored and not p.CanCollide and not p.CanQuery) end end
        root:Destroy()
    end)
    test("21 industrial kit has nine decorative modules; pivot and collision contract",function()
        local Data=module(shared,"WorldArtData");local Art=module(shared,"WorldArt")
        local count=0;local holder=Instance.new("Folder")
        for name in Data.assets do
            count+=1
            local origin=CFrame.new(11,7,-8)*CFrame.Angles(0,math.pi/2,0)
            local model=Art.place(holder,name,origin)
            assert(model:GetAttribute("MFWorldArt")==name)
            assert((model:GetPivot().Position-origin.Position).Magnitude<.001)
            local n=0
            for _,p in model:GetDescendants() do if p:IsA("BasePart") then
                n+=1;assert(p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch)
            end end
            assert(n>0 and n<100)
        end
        assert(count==9);holder:Destroy()
    end)
    test("22 map places eight labs and preserves their independent gameplay anchors",function()
        local root=workspace:FindFirstChild("MutantFactoryMap");assert(root)
        for i=1,8 do
            local lab=root:FindFirstChild("Lab"..i);assert(lab)
            for _,n in {"Assembly","Deposit","Machine","Collect","Contract"} do
                local p=lab:FindFirstChild(n);assert(p and p:IsA("BasePart") and p.CanCollide and p.Transparency==1)
            end
            for _,n in {"AssemblyBench","StorageVault","IncubatorStage","Collector","ContractTerminal"} do
                local art=lab:FindFirstChild(n);assert(art and art:GetAttribute("MFWorldArt")==n)
            end
        end
        assert(root.Fabricator.Depth.Position.Z < -216 and root.Recycler.Depth.Position.Z > 216)
        assert(root.Brote.Counter and root.Reactor and root.Conveyor.Size.Z==440)
        assert(not root:FindFirstChild("chile") and not root:FindFirstChild("baya"))
        for i=1,8 do
            local lab=root["Lab"..i]
            assert(lab.chile and lab.baya and math.abs(lab.Floor.Position.Z)<catalog().config.beltEnd)
            local counts={ChilePlant=0,BerryPlant=0}
            for _,d in lab:GetChildren() do
                local name=d:GetAttribute("MFWorldArt")
                if counts[name] then counts[name]+=1 end
            end
            assert(counts.ChilePlant==3 and counts.BerryPlant==3)
            for j=1,i-1 do
                local delta=lab.Floor.Position-root["Lab"..j].Floor.Position
                assert(math.max(math.abs(delta.X),math.abs(delta.Z))>=120)
            end
        end
    end)
    test("23 discovery book only unlocks after a successful purchase and survives redelivery",function()
        local S=state();local C=catalog();local Codec=module(script.Parent,"ProfileCodec");local p=S.new(31,0)
        for i=1,#C.parts do assert(p.foundParts[i]==(i<=4)) end
        local o={part=C.parts[5],expiresAt=20,sold=false}
        assert(not S.buy(p,o,1) and not p.foundParts[5]);assert(S.credit(p,500))
        assert(S.buy(p,o,1) and p.foundParts[5]);assert(S.deposit(p)==1)
        table.remove(p.units,5) -- simulate future sale/consumption
        local saved=assert(Codec.encode(p,31));local q=assert(Codec.decode(saved,31,100))
        assert(q.foundParts[5] and #q.units==4 and not q.foundParts[6])
        saved.foundParts=nil;local migrated=assert(Codec.decode(saved,31,100))
        assert(migrated.foundParts[1] and not migrated.foundParts[5])
        saved.foundParts={true};assert(Codec.decode(saved,31,100)==nil)
    end)
    test("24 lab bonus requires contracts and never changes wallet immediately",function()
        local S=state();local Codec=module(script.Parent,"ProfileCodec");local p=S.new(41,0)
        assert(not S.equipTheme(p,"bioluminescente") and not S.equipTheme(p,"dorada") and not S.equipTheme(p,{}))
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,n in {"chile","chile","baya"} do assert(S.hit(p,n,false)) end
        for round=1,3 do assert(S.acceptContract(p,1,round*60));for __=1,3 do assert(S.hit(p,"practice",true)) end end
        local coins,rate=p.coins,S.rate(p)
        assert(S.equipTheme(p,"bioluminescente") and p.coins==coins and S.rate(p)==rate*1.05)
        assert(not S.equipTheme(p,"dorada"));local q=assert(Codec.decode(assert(Codec.encode(p,41)),41,0));assert(q.theme=="bioluminescente")
    end)
    test("25 daily rewards: one per UTC day, no missed-day penalty, exact credit",function()
        local S=state();local P=module(shared,"Progression");local p=S.new(50,0)
        local total=p.coins
        for i,amount in P.daily do
            local day=i*86400*2
            assert(S.claimDaily(p,day));total+=amount;assert(p.coins==total)
            assert(not S.claimDaily(p,day+1) and not S.claimDaily(p,day-86400))
        end
        assert(P.dailyNext(p)==1 and p.dailyCount==7)
        assert(S.claimDaily(p,16*86400) and p.coins==total+P.daily[1])
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,50,0))
        assert(q.lastDailyDay==16 and q.dailyCount==8 and not S.claimDaily(q,16*86400))
    end)
    test("26 community reward is verified and one-time, including after reload",function()
        local S=state();local P=module(shared,"Progression");local p=S.new(51,0)
        assert(not S.claimCommunity(p,false) and not S.claimCommunity(p,"true"))
        assert(p.coins==100 and S.claimCommunity(p,true) and p.coins==100+P.communityReward)
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,51,0))
        assert(q.communityClaimed and not S.claimCommunity(q,true) and q.coins==p.coins)
    end)
    test("27 upgrades use exact cost, limit levels and settle prior production",function()
        local S=state();local P=module(shared,"Progression");local p=S.new(52,0)
        assert(not S.buyUpgrade(p,"efficiency",0) and not S.buyUpgrade(p,{},0))
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        assert(S.credit(p,20000))
        local before=p.coins
        assert(S.buyUpgrade(p,"efficiency",5));assert(p.coins==before-400 and p.bank==50 and S.rate(p)==11)
        S.settle(p,6);assert(p.bank==61)
        assert(S.buyUpgrade(p,"efficiency",6) and S.buyUpgrade(p,"efficiency",6) and not S.buyUpgrade(p,"efficiency",6))
        assert(S.rate(p)==13)
        assert(S.buyUpgrade(p,"storage",6) and P.capacity(p)==44)
        assert(S.buyUpgrade(p,"bank",6) and P.bankSeconds(p)==900)
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,52,0));assert(q.upgrades.storage==1 and q.upgrades.efficiency==3)
    end)
    test("28 profile migration and malformed upgrade/reward fields",function()
        local S=state();local Codec=module(script.Parent,"ProfileCodec");local p=S.new(53,0)
        local payload=assert(Codec.encode(p,53));payload.upgrades=nil;payload.lastDailyDay=nil;payload.dailyCount=nil;payload.communityClaimed=nil
        local q=assert(Codec.decode(payload,53,0));assert(q.upgrades.bank==0 and q.dailyCount==0 and q.lastDailyDay==-1 and q.communityClaimed==false)
        payload.upgrades={efficiency=4,bank=0,storage=0};assert(not Codec.decode(payload,53,0))
        payload.upgrades=nil;payload.dailyCount=1;assert(not Codec.decode(payload,53,0))
        payload.dailyCount=nil;payload.communityClaimed="true";assert(not Codec.decode(payload,53,0))
    end)
    test("29 gold theme requires runtime ownership; stored preference is not entitlement",function()
        local S=state();local Codec=module(script.Parent,"ProfileCodec");local p=S.new(54,0)
        assert(not S.equipTheme(p,"dorada",false));assert(S.equipTheme(p,"dorada",true))
        p.goldOwned=true;local saved=assert(Codec.encode(p,54));assert(saved.theme=="dorada" and saved.goldOwned==nil)
        local q=assert(Codec.decode(saved,54,0));assert(not S.equipTheme(q,"dorada",q.goldOwned))
        assert(S.equipTheme(q,"industrial"));assert(q.coins==100)
    end)
    test("32 bonus timing, cents and reload",function()
        local S=state();local p=S.new(61,0);p.contractsDone=3
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,food in {"chile","chile","baya"} do assert(S.hit(p,food,false)) end
        assert(S.equipTheme(p,"bioluminescente",false,5))
        S.settle(p,6);assert(p.bank==60 and p.carry==50)
        local Codec=module(script.Parent,"ProfileCodec")
        local q=assert(Codec.decode(assert(Codec.encode(p,61)),61,6))
        assert(q.carry==50);S.settle(p,7);assert(p.bank==71 and p.carry==0)
    end)
    test("33 earned and verified labs have equal capped bonuses",function()
        local S=state();local p=S.new(62,0);p.contractsDone=14
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        assert(not S.equipTheme(p,"aurora"));p.contractsDone=15
        assert(S.equipTheme(p,"aurora") and S.rate(p)==11.5)
        p.goldOwned=true;assert(S.equipTheme(p,"dorada",true) and S.rate(p)==11.5)
        p.upgrades.efficiency=3;assert(S.rate(p)==14.5)
        p.goldOwned=false;assert(S.rate(p)==13)
    end)
    test("34 gallery requires explicit ownership",function()
        local G=require(script.Parent.Gallery)
        assert(not G.unlocked(nil) and not G.unlocked(false) and not G.unlocked(6) and G.unlocked(true))
    end)
    test("35 rank cost and bonus apply once, old earnings unchanged",function()
        local S=state();local p=S.new(80,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,n in {"chile","chile","baya"} do assert(S.hit(p,n,false)) end
        p.coins=2600;assert(not S.evolve(p,1,0));p.contractsDone=2
        assert(not S.evolve(p,2,0) and S.evolve(p,1,5))
        assert(p.bank==50 and p.coins==100 and S.rate(p)==11 and p.discovered and p.cycleStart==2)
        assert(not S.evolve(p,1,5) and p.coins==100)
        local Codec=module(script.Parent,"ProfileCodec")
        local q=assert(Codec.decode(p,80,6));assert(q.prestige==1 and q.contractsDone==2)
        q.cycleStart=0;assert(not Codec.decode(q,80,6))
        p.prestige=nil;p.cycleStart=nil;assert(Codec.decode(p,80,6).prestige==0)
    end)
    test("36 rank cap, per-cycle contracts and lab access",function()
        local S=state();local p=S.new(81,0);local P=module(shared,"Progression")
        assert(S.pick(p,"chile",81,100) and p.foods.chile==3);p.coins=1000000
        for i,r in P.ranks do
            assert(not S.evolve(p,i,0));p.contractsDone+=r.contracts
            assert(S.evolve(p,i,0) and P.rank(p).bonus==r.bonus)
            if i==1 then assert(S.pick(p,"chile",81,100) and p.foods.chile==6 and S.pick(p,"baya",81,100) and p.foods.baya==2) end
        end
        assert(S.pick(p,"baya",81,100) and p.foods.baya==5 and not S.evolve(p,6,0) and P.rate(p,100)==175)
    end)
    test("37 global board preserves best, caches and handles failures",function()
        local fake={};local t=0;local best=0;local calls=0
        function fake:UpdateAsync(key,fn) best=fn(best) end
        function fake:GetSortedAsync(desc,n)
            calls+=1;assert(desc==false and n==10 and calls==1)
            return {GetCurrentPage=function() return {{key="7",value=best}} end}
        end
        local b=module(script.Parent,"ContractBoard").new(fake,function() return "Ada" end,function() return t end)
        b.record(7,9);b.record(7,3);assert(b.read()[1].total==9 and b.read()[1].uid==7 and b.read()[1].name=="Ada" and calls==1)
        t=70;local rows,msg=b.read();assert(rows[1].total==9 and msg~="")
    end)
    test("38 private beds, boosted yield and capacity",function()
        local S=state();local p=S.new(83,0)
        assert(not S.pick(p,"chile",82,1) and p.foods.chile==2)
        assert(S.pick(p,"chile",83,1) and p.foods.chile==5)
        p.prestige=1;assert(S.pick(p,"chile",83,1) and p.foods.chile==12)
        assert(not S.pick(p,"chile",83,1))
    end)
    test("39 tools charge once, persist and migrate",function()
        local S=state();local p=S.new(84,0);local Codec=module(script.Parent,"ProfileCodec")
        assert(not S.buyTool(p,1) and not S.buyTool(p,3));p.coins=18450
        for i=1,4 do assert(S.buyTool(p,i) and not S.buyTool(p,i)) end
        assert(p.coins==0 and Codec.decode(p,84,0).gardenTool==4)
        p.gardenTool=5;assert(not Codec.decode(p,84,0));p.gardenTool=nil;assert(Codec.decode(p,84,0).gardenTool==0)
    end)
    test("40 exact harvest odds and conveyor coverage",function()
        local P=module(shared,"Progression")
        for i=0,#P.gardenTools do
            local n={0,0,0}
            for r=1,100 do local k=P.harvestYield(i,r);n[k]+=1 end
            assert(n[2]==P.gardenTools[i].double and n[3]==P.gardenTools[i].triple)
        end
        assert(catalog().config.beltEnd>180 and catalog().config.exposure==72)
    end)
    test("41 harvest variants and rain thresholds",function()
        local P=module(shared,"Progression")
        for _,case in {{false,false,100},{true,false,200},{true,true,300}} do
            local n=0
            for r=1,1000 do if P.strain(r,case[1],case[2])>0 then n+=1 end end
            assert(n==case[3])
        end
        assert(P.rain(600) and not P.rain(690))
    end)
    test("42 seed charges, special throw, save and migration",function()
        local S=state();local p=S.new(91,0);local codec=module(script.Parent,"ProfileCodec")
        assert(not S.buySeeds(p));p.coins=700;assert(S.buySeeds(p) and not S.buySeeds(p) and p.coins==350)
        assert(not S.pick(p,"chile",90,100,1,true) and p.seedUses==10)
        assert(S.pick(p,"chile",91,100,1,true) and p.seedUses==9)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        local q=assert(codec.decode(p,91,0));assert(q.flavors.chile[1]==4)
        assert(S.hit(q,"chile",false) and q.aura==4 and q.recipe==1)
        assert(codec.decode(q,91,0).aura==4)
        q.flavors.baya={99};assert(not codec.decode(q,91,0))
        q.flavors=nil;q.aura=nil;q.seedUses=nil;assert(codec.decode(q,91,0).seedUses==0)
    end)
    test("43 unobstructed tunnel signs and single interaction",function()
        local m=workspace.MutantFactoryMap
        assert(m.Fabricator.Header.Sign.AlwaysOnTop and m.Recycler.Header.Sign.AlwaysOnTop)
        if m.Brote.Counter:FindFirstChild("Interact") then
            assert(m.Brote.Counter.Interact.Exclusivity==Enum.ProximityPromptExclusivity.OneGlobally)
        end
    end)
    test("44 cosmetic orbits never intercept food",function()
        local V=module(shared,"CreatureVisual")
        for tier=1,4 do
            local creature=V.build({1,2,3,4},"Inferno",Vector3.zero)
            local size=creature.Cabeza.Size
            V.orbit(creature,Vector3.new(0,2,0),tier,Color3.new(1,1,1))
            assert(#creature.Orbit:GetChildren()==({3,4,5,12})[tier])
            assert(creature.Cabeza.Size==size and creature.Slot2:FindFirstChild("Iris"))
            for _,part in creature:GetDescendants() do
                if part:IsA("BasePart") and not part:GetAttribute("Hitbox") then
                    assert(not part.CanQuery and not part.CanCollide and part.Anchored)
                end
            end
            creature:Destroy()
        end
    end)
    test("45 eight incubators and sixteen lamps",function()
        for i=1,8 do
            local lamps,clamps=0,0
            for _,item in workspace.MutantFactoryMap["Lab"..i]:GetChildren() do
                if item.Name=="GrowLamp" then lamps+=1;assert(not item.CanQuery) end
                if item.Name=="Clamp" then clamps+=1;assert(not item.CanCollide) end
            end
            assert(lamps==2 and clamps==2)
        end
    end)
    test("46 all 40 pieces fit the belt at full display scale",function()
        local V=module(shared,"CreatureVisual")
        local anchor=Instance.new("Part");anchor.Anchored=true
        for i=1,#catalog().parts do
            local model,offset=V.attachOffer(i,anchor)
            anchor.CFrame=CFrame.new(14.1,3.65,200-i*12)
            model:PivotTo(anchor.CFrame*offset)
            local cf,s=model:GetBoundingBox()
            assert((cf.Position-anchor.Position).Magnitude<.01)
            assert(s.X<4.15 and math.abs(math.max(s.X,s.Y,s.Z)-4)<.01,tostring(i))
            model:Destroy()
        end
        anchor:Destroy()
    end)
    test("47 terrain blocks walkers while small decorative lights stay passable",function()
        local scene=workspace.MutantFactoryMap.SporeValley
        assert(scene.Basalt and scene.Beacon and scene.Crown)
        for _,p in scene:GetChildren() do
            assert(p.Anchored and not p.CanTouch)
            if table.find({"Basalt","Peak","Bark","Geode","LampPost","Moss"},p.Name) then assert(p.CanQuery and p.CanCollide) end
            if p.Name=="Pod" or p.Name=="Beacon" then assert(not p.CanQuery and not p.CanCollide) end
        end
    end)
    test("48 shared facade previews replace geometry and preserve doors",function()
        local T=module(shared,"LabThemes")
        local lab={model=Instance.new("Model")}
        T.entrance(lab,-1,Vector3.zero)
        local names={"Vent","Spore","Spire","Spire","Prism","Spire","Crown"}
        for i,id in T.order do
            local old=lab.facade:FindFirstChild("Signature")
            T.finishEntrance(lab,id)
            assert(not old or not old.Parent)
            assert(lab.facade.Signature:FindFirstChild(names[i]))
            assert(lab.facade.Signature.Sill.Welcome.Color==T.themes[id].accent)
            assert(#lab.doors==2 and lab.doors[1][1].CanCollide)
        end
        lab.model:Destroy()
    end)
    test("49 entrance stays open near threshold and closes on departure",function()
        local T=module(shared,"LabThemes");local G=require(script.Parent.Gallery)
        local lab={model=Instance.new("Model")}
        T.entrance(lab,1,Vector3.zero);T.finishEntrance(lab,"industrial")
        G.animate(lab,{lab.entry});assert(lab.open)
        G.animate(lab,{lab.entry+Vector3.new(14,0,0)});assert(lab.open)
        G.animate(lab,{});assert(not lab.open)
        lab.model:Destroy()
    end)
    local function starter()
        local S=state();local p=S.new(114,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        return S,p
    end
    local function feed(S,p,id)
        assert(S.selectForm(p,id))
        for _,food in module(shared,"Progression").forms[id].foods do
            S.harvest(p,food);assert(S.hit(p,food,false))
        end
        assert(p.creature.mutation==id and p.recipe==0)
    end
    test("50 form progression, single rewards and contracts",function()
        local S,p=starter()
        assert(not S.selectForm(p,"Volt") and not S.selectForm(p,"bad"))
        for _,id in {"Inferno","Flora","Volt"} do
            for j=1,4 do feed(S,p,id);assert(p.album[id].level==math.min(j,3)) end
        end
        assert(p.coins==400 and S.rate(p)==11 and S.acceptContract(p))
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,114,50))
        assert(q.album.Flora.level==3 and q.creature.mutation=="Volt" and q.targetForm=="Volt")
    end)
    test("51 migrate old Inferno and validate archived parts",function()
        local S,p=starter();feed(S,p,"Inferno");p.album=nil;p.targetForm=nil
        local codec=module(script.Parent,"ProfileCodec")
        local q=assert(codec.decode(p,114,0));assert(q.album.Inferno.level==1 and q.targetForm=="Inferno")
        feed(S,q,"Inferno");assert(q.coins==200)
        q.album.Inferno.level=4;assert(not codec.decode(q,114,0))
        q.album.Inferno.level=1;q.album.Inferno.parts[1]=2;assert(not codec.decode(q,114,0))
    end)
    test("52 preserve partial recipe unless explicitly switched",function()
        local S,p=starter();feed(S,p,"Inferno");S.harvest(p,"baya")
        assert(S.selectForm(p,"Flora") and S.hit(p,"baya",false))
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,114,0))
        assert(q.recipe==1 and S.selectForm(q,"Flora") and q.recipe==1)
        assert(S.selectForm(q,"Volt") and q.recipe==0)
    end)
    test("53 evolution models and capsule count",function()
        local V=module(shared,"CreatureVisual")
        for _,id in {"Flora","Volt","Inferno"} do
            local model=V.build({1,2,3,4},id,Vector3.zero,3)
            assert(model:GetAttribute("Form")==id and model.Slot2.Wing and not model.Slot2.Wing.CanQuery)
            model:Destroy()
        end
        local G=module(script.Parent,"Gallery")
        local lab={model=Instance.new("Model")}
        G.build(lab,1,Vector3.zero)
        assert(#lab.capsules==5)
        for i,cap in lab.capsules do
            assert(cap.center.Y>12 and cap.rim.Parent==lab.deck)
            if i>1 then assert((cap.center-lab.capsules[i-1].center).Magnitude>6) end
        end
        lab.deck:Destroy();lab.model:Destroy()
    end)
    test("54 garden purchases, locked crops and permanent colors",function()
        local S,p=starter();p.coins=2000
        assert(not S.pick(p,"sol",114,100) and not S.garden(p,"other"))
        assert(S.garden(p,"sol") and not S.garden(p,"sol") and p.coins==1400)
        assert(S.garden(p,"luna") and p.coins==0 and S.garden(p,3))
        assert(not S.pick(p,"luna",115,100) and S.pick(p,"luna",114,100,1))
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,114,0))
        assert(q.seeds.sol and q.seeds.luna and q.gardenColor==3 and q.flavors.luna[1]==4)
    end)
    test("55 hybrid gates and active evolution bonus",function()
        local S,p=starter();p.coins=3000
        feed(S,p,"Inferno");assert(not S.selectForm(p,"Solara"))
        S.garden(p,"sol");assert(not S.selectForm(p,"Solara"))
        feed(S,p,"Flora");feed(S,p,"Solara");feed(S,p,"Solara")
        assert(S.rate(p)==10.5)
        feed(S,p,"Volt");assert(S.rate(p)==10 and not S.selectForm(p,"Nebula"))
        S.garden(p,"luna");feed(S,p,"Nebula")
        assert(module(script.Parent,"ProfileCodec").decode(p,114,0).album.Nebula)
    end)
    test("56 mission payouts survive reload and reset on UTC boundaries",function()
        local S,p=starter();local codec=module(script.Parent,"ProfileCodec")
        for _=1,10 do S.mission(p,"daily",3*86400,true);S.mission(p,"weekly",3*86400,true) end
        assert(p.coins==1850)
        local q=assert(codec.decode(p,114,0))
        assert(S.mission(q,"weekly",3*86400,true)==0 and q.coins==1850)
        for _,id in {"daily","weekly"} do S.mission(q,id,4*86400,true);assert(q.missions[id].count==1) end
        q.missions.daily.count=7;assert(not codec.decode(q,114,0))
    end)
    test("57 legacy food migration and rate change settlement",function()
        local S,p=starter();feed(S,p,"Inferno")
        p.seeds=nil;p.gardenColor=nil;p.foods.luna=nil;p.foods.sol=nil;p.missions=nil;p.flavors.sol=nil;p.flavors.luna=nil
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,114,0))
        assert(q.foods.sol==0 and q.gardenColor==1)
        for _,food in {"chile","chile","baya"} do S.harvest(q,food);assert(S.hit(q,food,false,10)) end
        assert(q.bank==100 and S.rate(q)==10.5)
        S.settle(q,12);assert(q.bank==121)
    end)
    test("58 global UTC rotation and pause",function()
        local at=module(shared,"Progression").eventAt
        assert(at(0).id==1 and at(179).remaining==1 and at(179).live)
        assert(not at(180).live and at(180).remaining==420 and at(599).remaining==1)
        assert(at(600).id==2 and at(1200).id==3 and at(1800).id==1)
    end)
    test("59 event grants survive reload",function()
        local S=state();local p=S.new(114,0)
        assert(not S.equipSkin(p,1))
        for _=1,6 do S.eventAction(p,"harvest",0) end
        assert(p.coins==700 and S.equipSkin(p,1))
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,114,0))
        assert(q.skin==1 and S.eventAction(q,"harvest",10)==0 and q.coins==700)
        S.eventAction(q,"hit",180);S.eventAction(q,"practice",600)
        assert(q.eventScore==14)
        S.eventAction(q,"hit",600);assert(q.eventScore==2)
        S.eventAction(q,"hit",0);assert(q.eventScore==2)
        S.eventAction(q,"finish",1200);S.eventAction(q,"finish",1201)
        assert(q.eventScore==12 and q.skins[3] and q.skins[1] and not S.equipSkin(q,2))
    end)
    test("60 ranking ties and rollover",function()
        local S=state();local active={}
        for i=1,3 do
            local p=S.new(i,0)
            active[{UserId=i,DisplayName="Test"}]=p
            S.eventAction(p,if i==3 then "finish" else "hit",600)
        end
        local rows=S.eventBoard(active,{slot=1})
        assert(rows[1].uid==3 and rows[2].uid==1 and #S.eventBoard(active,{slot=2})==0)
    end)
    test("61 legacy event data and invalid skin",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(114,0)
        p.skins=nil;p.skin=nil;p.eventSlot=nil;p.eventScore=nil
        local q=assert(codec.decode(p,114,0))
        assert(q.skin==0 and q.eventSlot==-1)
        q.skin=2;assert(not codec.decode(q,114,0))
    end)
    test("62 move and exchange bays without losing inventory",function()
        local S=state();local p=S.new(114,0)
        assert(not S.relocate(p,2,1) and not S.relocate(p,1,7))
        assert(S.relocate(p,1,2) and S.relocate(p,2,4))
        local q=assert(module(script.Parent,"ProfileCodec").decode(p,114,0))
        assert(q.bays[1]==4 and q.bays[2]==2 and #q.units==4 and q.coins==100)
    end)
    test("63 reject duplicates and migrate finishes",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(114,0)
        p.bays=nil;p.finishes=nil
        local q=assert(codec.decode(p,114,0));assert(q.bays[3]==3 and q.finishes[1]==0)
        q.finishes[3]=4;assert(not codec.decode(q,114,0))
        q.finishes[3]=2;q.bays[4]=3;assert(not codec.decode(q,114,0))
    end)
    test("64 preferences and tutorial survive profile migration",function()
        local codec=module(script.Parent,"ProfileCodec")
        local S=state();local p=S.new(114,0)
        p.quality=nil;p.particles=nil;p.taught=nil;p.collected=nil
        local q=assert(codec.decode(p,114,0));assert(q.quality==0 and q.particles and not q.taught)
        q.quality=3;q.particles=false;q.taught=true;q.bank=25
        S.collect(q,0)
        local r=assert(codec.decode(q,114,0));assert(r.collected and r.taught and not r.particles and r.quality==3)
        r.quality=4;assert(not codec.decode(r,114,0))
        r.quality=1;r.particles=1;assert(not codec.decode(r,114,0))
    end)
    test("65 conveyor has synchronized contact surfaces",function()
        local map=workspace.MutantFactoryMap
        local config=catalog().config
        local count=0
        for _,part in map:GetChildren() do
            if part.Name=="Lane" or part.Name=="Conveyor" then
                count+=1;assert(part.CanCollide and part.Anchored)
                assert(math.abs(part.AssemblyLinearVelocity.Z*config.exposure-2*config.beltEnd)<.01)
            end
        end
        assert(count==8)
    end)
    test("66 claims reject occupied plots and second claims",function()
        local p=module(script.Parent,"Plots").new(8)
        assert(not p:claim(11,0) and p:claim(11,5))
        assert(not p:claim(11,6) and not p:claim(12,5))
        p:release(11);assert(p:claim(12,5) and p:get(12)==5)
    end)
    test("67 spending ledger ignores receipt retries",function()
        local B=module(script.Parent,"ContractBoard")
        local receipt={PurchaseId="test",CurrencySpent=18}
        local saved=B.receipt(nil,receipt)
        assert(B.receipt(saved,receipt).total==18)
        assert(B.receipt(saved,{PurchaseId="second",CurrencySpent=7}).total==25)
    end)
    test("68 plaza and claim controls",function()
        local map=workspace.MutantFactoryMap
        local count=0
        for _,v in map.PlazaBrote:GetChildren() do if v.Name=="Ranking" then count+=1 end end
        assert(count==2)
        for i=1,8 do
            local lab=map["Lab"..i];assert(lab.Claim.Interact and lab.LabSign.Sign.Frame.Owner)
        end
    end)
    test("69 single delivery with no extra debit",function()
        local S=state();local p=S.new(310,0);p.coins=500
        local m=market().new(0)
        local a,b=m:offer(1,0,false),m:offer(1,0,false)
        assert(S.buy(p,a,0) and not S.buy(p,b,0) and p.coins==400 and not b.sold)
        assert(S.deposit(p)==1 and S.buy(p,b,0) and p.coins==300)
    end)
    test("70 job slots, cooldown and saved exhibits",function()
        local S=state();local p=S.new(311,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,name in {"chile","chile","baya"} do assert(S.hit(p,name,false)) end
        assert(S.acceptContract(p,2,10) and not S.advance(p,1))
        for _=1,3 do assert(S.advance(p,2)) end
        assert(p.coins==280 and not S.advance(p,2) and not S.acceptContract(p,2,99))
        assert(S.acceptContract(p,3,12) and S.advance(p,3) and p.coins==370)
        assert(S.acceptContract(p,2,100) and not S.buyLoft(p))
        p.coins=2500;p.deck=true
        assert(S.buyLoft(p) and not S.buyLoft(p) and p.coins==0)
        for i=1,8 do assert(S.preserve(p,i)) end
        assert(not S.preserve(p,9))
        local codec=module(script.Parent,"ProfileCodec")
        local q=assert(codec.decode(p,311,0))
        assert(q.archive["8"].form=="Inferno" and q.refreshAt[2]==190 and q.job==2 and q.loft)
        q.archive["8"].parts[1]=0;assert(not codec.decode(q,311,0))
    end)
    test("71 gallery transfer, swap and persistence",function()
        local S=state();local p=S.new(320,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,name in {"chile","chile","baya"} do assert(S.hit(p,name,false)) end
        assert(not S.moveSpecimen(p,1,2))
        p.deck=true
        local pos=table.find(require(game.ReplicatedStorage.MutantFactoryShared.Progression).formOrder,"Inferno")
        local other=pos%5+1
        assert(S.moveSpecimen(p,pos,other) and not S.specimen(p,pos))
        assert(not S.moveSpecimen(p,other,6) and not S.moveSpecimen(p,pos,other))
        p.loft=true
        assert(S.preserve(p,8))
        assert(S.moveSpecimen(p,other,13) and S.specimen(p,13)==p.album.Inferno)
        local codec=module(script.Parent,"ProfileCodec")
        local q=assert(codec.decode(p,320,0))
        assert(S.specimen(q,other)==q.archive["8"] and S.specimen(q,13)==q.album.Inferno)
        q.tankOrder[1]=q.tankOrder[2];assert(not codec.decode(q,320,0))
    end)
    test("72 lab ownership, unlock thresholds and companion restore",function()
        local S=state();local p=S.new(321,0)
        assert(not S.buyVolcano(p) and not S.equipTheme(p,"volcanico"))
        p.coins=3600;assert(S.buyVolcano(p) and not S.buyVolcano(p) and p.coins==100)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,name in {"chile","chile","baya"} do assert(S.hit(p,name,false)) end
        assert(S.equipTheme(p,"volcanico") and S.rate(p)==10.8)
        p.companion="Inferno"
        local codec=module(script.Parent,"ProfileCodec")
        local q=assert(codec.decode(p,321,0))
        assert(q.volcano and q.companion=="Inferno" and not S.equipTheme(q,"crio"))
        q.contractsDone=9;assert(S.equipTheme(q,"crio") and S.rate(q)==11 and not S.equipTheme(q,"celestial"))
        q.contractsDone=20;assert(S.equipTheme(q,"celestial") and S.rate(q)==11.5)
        q.companion="notOwned";assert(not codec.decode(q,321,0))
    end)
    test("73 legacy discovery flags expand without shifting IDs",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(321,0)
        p.foundParts=table.create(28,true)
        local q=assert(codec.decode(p,321,0))
        assert(#q.foundParts==40 and q.foundParts[28] and not q.foundParts[29])
        p.foundParts[29]=true
        assert(not codec.decode(p,321,0))
    end)
    test("74 both series can be bought, stored, assembled and saved",function()
        local S=state();local M=market().new(0)
        for _,base in {28,32} do
            local p=S.new(321,0);p.coins=1000000
            local ids={}
            for k=1,4 do
                assert(S.buy(p,M:offer(base+k,0,false),0))
                assert(S.deposit(p)==1)
                ids[k]=p.units[#p.units].id
            end
            assert(S.assemble(p,ids,0))
            local q=assert(module(script.Parent,"ProfileCodec").decode(p,321,0))
            assert(q.foundParts[base+4] and S.rate(q)==S.rate(p))
        end
    end)
    test("75 guarantees include both new series",function()
        local rng={NextInteger=function(_,a,b) return b end,NextNumber=function() return 0 end}
        local seen={}
        for _,o in market().new(0,rng):step(120) do if o.guaranteed then seen[o.part.index]=true end end
        assert(seen[32] and seen[36])
    end)
    test("76 private lab bounds are mirrored and exclude the path",function()
        local G=require(script.Parent.Gallery)
        for _,side in {-1,1} do
            local lab={side=side,entry=Vector3.new(side*37,4,60)}
            assert(G.inside(lab,Vector3.new(side*60,28,60)))
            assert(not G.inside(lab,Vector3.new(side*30,4,60)))
            assert(not G.inside(lab,Vector3.new(side*60,4,90)))
        end
    end)
    test("77 industrial tools have no gameplay collisions",function()
        local A=module(shared,"WorldArt")
        for _,name in {"AccessConsole","ServoPress"} do
            local m=A.place(nil,name,CFrame.identity)
            local count=0
            for _,v in m:GetDescendants() do
                if v:IsA("BasePart") then
                    count+=1;assert(v.Anchored and not v.CanCollide and not v.CanQuery)
                end
            end
            assert(count==16);m:Destroy()
        end
    end)
    test("78 prior 36-piece profiles migrate to 40",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(44,0);p.foundParts=table.create(36,true);p.genes=nil
        local q=assert(codec.decode(p,44,0))
        assert(q.foundParts[36] and not q.foundParts[37] and #q.foundParts==40 and next(q.genes)==nil)
    end)
    test("79 fusion validates funds, parents and duplicate requests",function()
        local S=state();local p=S.new(44,0);p.coins=5000
        assert(not S.fuse(p,1) and not S.fuse(p,0/0) and not S.fuse(p,"1") and p.coins==5000)
        p.album.Flora={parts={1,2,3,4}};p.album.Volt={parts={5,6,7,8}}
        p.coins=1199;assert(not S.fuse(p,1) and p.coins==1199)
        p.coins=5000;assert(S.fuse(p,1) and not S.fuse(p,1) and p.coins==3800)
        assert(p.companion=="Prismal" and table.concat(p.genes.Prismal.parts,",")=="1,6,3,8")
        assert(p.album.Flora and p.album.Volt and #p.units==4)
    end)
    test("80 fusion companion snapshots survive save and reject wrong slots",function()
        local C=module(script.Parent,"ProfileCodec");local S=state();local p=S.new(44,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,f in {"chile","chile","baya"} do assert(S.hit(p,f,false)) end
        p.album.Flora={parts={1,2,3,4},level=1};p.coins=2000;assert(S.fuse(p,2))
        local q=assert(C.decode(p,44,0));assert(q.companion=="Caldera" and q.genes.Caldera)
        q.genes.Caldera.parts[1]=2;assert(not C.decode(q,44,0))
    end)
    test("81 all fusion models and secret parts build",function()
        local V=module(shared,"CreatureVisual")
        for i,name in {"Prismal","Caldera","Centella"} do
            local m=V.build({37,38,39,40},name,Vector3.zero,1)
            assert(m:GetAttribute("Gene")==i and m.Slot4:GetAttribute("PartIndex")==40);m:Destroy()
        end
    end)
    test("82 full harvest to fusion cycle survives autosaves and reconnect",function()
        local S=state();local Store=module(script.Parent,"ProfileStore")
        local backend=Store.memory()
        local first=Store.new(backend,"A",function() return 100 end)
        local p=assert(first:load(41,0))
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,id in {"Inferno","Flora","Volt"} do
            assert(S.selectForm(p,id))
            for _,food in module(shared,"Progression").forms[id].foods do
                if p.foods[food]==0 then assert(S.harvest(p,food)) end
                assert(S.hit(p,food,false))
            end
            assert(first:save(p,false))
        end
        for i=1,3 do
            S.collect(p,i*220)
            assert(S.fuse(p,i));assert(first:save(p,false))
        end
        assert(first:save(p,true))
        local second=Store.new(backend,"B",function() return 101 end)
        local q=assert(second:load(41,700))
        assert(q.coins==p.coins and q.companion=="Centella" and q.genes.Prismal and q.genes.Caldera and q.genes.Centella)
        assert(not S.fuse(q,3) and q.coins==p.coins)
    end)
    local R=module(script.Parent,"RaidService")
    local function veteran(id)
        local S=state();local p=S.new(id,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        for _,food in {"chile","chile","baya"} do assert(S.hit(p,food,false)) end
        p.contractsDone=3
        return p
    end
    local function duel()
        local r=R.new();local a,b=veteran(1),veteran(2)
        assert(r:open(1,a,0) and r:open(2,b,0))
        return r,a,b,assert(r:start(1,2,10,Vector3.zero))
    end
    test("83 new players, solo and preparation protected",function()
        local r=R.new();local a=veteran(1);a.contractsDone=2
        assert(not r:open(1,a,0));a.contractsDone=3
        assert(r:open(1,a,0) and not r:start(1,1,15) and not r:start(1,2,15))
        assert(r:open(2,veteran(2),0) and not r:start(1,2,9) and not r:start(1,2,130))
    end)
    test("84 capture once, immutable original, trophy roundtrip",function()
        local r,a,b,m=duel()
        assert(not r:start(2,1,11) and not r:open(1,a,300))
        local goal=Vector3.xAxis*120
        for i=1,12 do
            local result=R.step(m,10+i,Vector3.xAxis*i*10,Vector3.zAxis*30,goal)
            assert(if i==12 then result=="capture" else result==nil)
        end
        assert(r:finish(m,22,a) and not r:finish(m,23,a))
        assert(a.captures==1 and a.trophy.parts~=b.album.Inferno.parts and b.captures==0)
        local codec=module(script.Parent,"ProfileCodec")
        assert(codec.encode(a,1).trophy.form=="Inferno")
        a.trophy.parts[1]=a.trophy.parts[2];assert(not codec.encode(a,1))
        assert(codec.encode(b,2) and not r:open(2,b,81) and r:open(2,b,82))
    end)
    test("85 interruption, timeout, teleport and recovery",function()
        local r,a,b,m=duel();local v=Vector3.zero;local far=Vector3.zAxis*120
        assert(not R.step(m,11,v,v,far) and R.step(m,12,v,v,far)=="recover")
        assert(R.step(m,13,v,far,v)=="recover")
        local function fresh() local _,_,_,race=duel();return race end
        assert(R.step(fresh(),13,nil,v,far)=="return" and R.step(fresh(),13,v,nil,far)=="return")
        assert(R.step(fresh(),13,far,v,far)=="return" and R.step(fresh(),60,v,v,far)=="return")
        assert(r:finish(m,13,nil) and not r:finish(m,14,a) and not a.trophy and not b.trophy)
    end)
    test("86 trap cost cap and migration",function()
        local p=veteran(1);local codec=module(script.Parent,"ProfileCodec")
        p.captures=nil;p.defense=nil;p=assert(codec.encode(p,1))
        assert(p.captures==0 and not R.upgrade(p));p.coins=4250
        for i=1,3 do assert(R.upgrade(p) and p.defense==i) end
        assert(not R.upgrade(p) and p.coins==0)
        local r=R.new();r:open(1,p,0);r:open(2,veteran(2),0)
        local m=r:start(2,1,10,Vector3.zero)
        assert(m.slow==16 and m.radius==8)
        p.defense=4;assert(not codec.encode(p,1))
    end)
    test("87 global event boundaries and stable rotation",function()
        local P=module(shared,"Progression")
        for i=0,8 do
            local t=1800000000+i*600
            local e=P.eventAt(t)
            assert(e.live and e.remaining==180 and e.id==i%3+1)
            assert(P.eventAt(t+179).live and not P.eventAt(t+180).live)
            assert(P.eventAt(t+599).remaining==1 and P.eventAt(t+600).id==e.nextId)
        end
    end)
    test("88 permanent event companions, no repeat grants on rejoin",function()
        local S=state();local P=module(shared,"Progression");local codec=module(script.Parent,"ProfileCodec")
        local p=S.new(207,0)
        for i,item in P.exclusives do
            local t=(i-1)*600
            local grants=0
            for j=1,25 do
                local _,name=S.eventAction(p,"harvest",t+j)
                if name then assert(name==item.name);grants+=1 end
            end
            assert(grants==1 and p.coins==100+600*i and P.exclusive(p.exclusives,item.name)==item)
            p.companion=item.name
            p=assert(codec.decode(p,207,0))
            assert(p.companion==item.name and select(2,S.eventAction(p,"finish",t+27))==nil)
        end
        for j=1,20 do assert(select(2,S.eventAction(p,"harvest",1800+j))==nil) end
    end)
    test("89 legacy profiles and invalid exclusive claims",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(208,0);p.exclusives=nil
        p=assert(codec.decode(p,208,0));assert(not p.exclusives[1])
        p.companion="Brasa";assert(not codec.encode(p,208))
        p.exclusives[1]=true;assert(not codec.encode(p,208))
        p.skins[1]=true;assert(codec.encode(p,208))
        p.exclusives[2]=1;assert(not codec.encode(p,208))
    end)
    test("90 exclusive models include valid parts and effects",function()
        local V=module(shared,"CreatureVisual");local P=module(shared,"Progression")
        for i,item in P.exclusives do
            for slot,index in item.parts do assert(catalog().parts[index].slotIndex==slot) end
            local m=V.exclusive(item)
            assert(m:GetAttribute("Exclusive")==item.name and m:GetAttribute("EventSkin")==P.events[i].skin)
            m:Destroy()
        end
    end)
    local Trade=module(script.Parent,"TradeService")
    local function pair()
        local Store=module(script.Parent,"ProfileStore")
        local db=Store.memory()
        local first=Store.new(db,"one",function() return 100 end)
        local a,b=assert(first:load(301,0)),assert(first:load(302,0))
        for i,p in {a,b} do
            p.coins=100000
            assert(state().buy(p,{part=catalog().parts[i+4],expiresAt=100},0))
            assert(#Trade.items(p)==0)
            state().deposit(p);assert(#Trade.items(p)==1)
            assert(first:save(p,false))
        end
        return first,a,b,db,Store.new(db,"two",function() return 301 end)
    end
    test("91 invitation, protected items, stale payloads and both confirmations",function()
        local _,a,b=pair();local t=Trade.new(a,b)
        assert(not Trade.change(t,a,"accept",nil,0))
        assert(Trade.change(t,b,"accept",nil,0))
        assert(not Trade.change(t,a,"offer","301:1",1))
        assert(not Trade.change(t,b,"offer","301:5",1))
        assert(Trade.change(t,a,"offer","301:5",1))
        assert(not Trade.change(t,b,"offer","302:5",1))
        assert(Trade.change(t,b,"offer","302:5",2))
        assert(Trade.change(t,a,"confirm",nil,3) and not Trade.change(t,a,"confirm",nil,3))
        assert(Trade.change(t,b,"confirm",nil,3) and t.phase=="review")
        assert(Trade.change(t,a,"confirm",nil,4))
        assert(Trade.change(t,b,"offer","302:5",4) and not t.votes[a] and t.phase=="offer")
        for i=5,6 do
            assert(Trade.change(t,a,"confirm",nil,i) and Trade.change(t,b,"confirm",nil,i))
        end
        assert(t.phase=="saving" and not Trade.change(t,a,"confirm",nil,7))
    end)
    test("92 committed exchange recovers both sides after crash",function()
        local store,a,b,_,second=pair()
        assert(store:exchange(a,b,"301:5","302:5",function() return true end)=="swap")
        assert(a.units[5].part==6 and b.units[5].part==5)
        local x,y=assert(second:load(301,0)),assert(second:load(302,0))
        assert(x.units[5].part==6 and y.units[5].part==5 and x.foundParts[6] and y.foundParts[5])
        assert(not x.exchange and not y.exchange and #x.units==5 and #y.units==5)
    end)
    test("93 disconnect between preparations rolls back",function()
        local store,a,b,_,second=pair()
        assert(store:exchange(a,b,"301:5","302:5",function() return false end)=="cancel")
        assert(second:load(301,0).units[5].part==5 and second:load(302,0).units[5].part==6)
    end)
    test("94 decision outage and retry cannot duplicate",function()
        local store,a,b,db,second=pair()
        local update=db.UpdateAsync
        db.UpdateAsync=function(self,key,fn)
            if key:sub(1,6)=="trade:" then error("offline") end
            return update(self,key,fn)
        end
        assert(store:exchange(a,b,"301:5","302:5",function() return true end)=="pending")
        assert(not state().assemble(a,{},0))
        db.UpdateAsync=update
        assert(second:load(301,0).units[5].part==5)
        assert(store:decide(a.exchange.tx,true)=="cancel")
        assert(second:load(302,0).units[5].part==6)
    end)
    test("95 lost response after commit resolves once",function()
        local store,a,b,db,second=pair()
        local update=db.UpdateAsync
        db.UpdateAsync=function(self,key,fn)
            local value=update(self,key,fn)
            if key:sub(1,6)=="trade:" then error("reply lost") end
            return value
        end
        assert(store:exchange(a,b,"301:5","302:5",function() return true end)=="pending")
        db.UpdateAsync=update
        assert(second:load(301,0).units[5].part==6 and second:load(302,0).units[5].part==5)
    end)
    test("96 rebirth preserves storage and opens only earned islands",function()
        local S=state();local P=module(shared,"Progression")
        local profile=S.new(401,0);local first=profile.units[1].id
        assert(not P.zoneOpen(profile,1) and not S.survey(profile,1,1))
        profile.contractsDone=2;profile.coins=2600
        assert(S.evolve(profile,1,0) and P.zoneOpen(profile,1) and not P.zoneOpen(profile,2))
        assert(profile.units[1].id==first and profile.coins==100 and profile.contractsDone==2)
        assert(not S.evolve(profile,1,0) and not S.survey(profile,2,1))
    end)
    test("97 survey recovery, unique reward and optional trail",function()
        local S=state();local codec=module(script.Parent,"ProfileCodec")
        local p=veteran(402);p.coins=2500;p.contractsDone=2;assert(S.evolve(p,1,0))
        assert(S.survey(p,1,3) and S.survey(p,1,1) and not S.survey(p,1,3))
        assert(not S.trail(p,1) and not S.survey(p,1,4))
        local q=assert(codec.decode(p,402,1))
        assert(q.surveys[1]==5 and S.survey(q,1,2) and q.coins==1500 and q.trail==1)
        q=assert(codec.decode(q,402,2))
        assert(not S.survey(q,1,2) and q.coins==1500 and S.trail(q,1) and q.trail==0)
    end)
    test("98 survey migration and malformed unlocks",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(403,0);p.trail=nil;p.surveys=nil
        p=assert(codec.decode(p,403,0));assert(p.trail==0 and p.surveys[2]==0)
        p.trail=1;assert(not codec.encode(p,403))
        p.surveys[1]=7;assert(not codec.encode(p,403))
        p=veteran(403);p.prestige=1;p.cycleStart=2;p.contractsDone=2;p.surveys={7,0};p.trail=1
        assert(codec.encode(p,403));p.surveys[1]=8;assert(not codec.encode(p,403))
    end)
    test("99 solar expedition and independent rewards",function()
        local p=veteran(404);p.coins=100;p.prestige=3;p.contractsDone=10;p.cycleStart=10
        for j=1,3 do assert(state().survey(p,2,j)) end
        assert(p.coins==12100 and p.trail==2 and p.surveys[1]==0 and not state().trail(p,1))
        assert(module(script.Parent,"ProfileCodec").encode(p,404))
    end)
    test("100 welcome persists once",function()
        local S=state();local p=S.new(500,0);local codec=module(script.Parent,"ProfileCodec")
        p.kits=nil;p=assert(codec.decode(p,500,1))
        assert(not p.kits[1] and S.claimKit(p,1) and p.coins==200)
        p.companion="Pip"
        local saved=assert(codec.encode(p,500));p=assert(codec.decode(saved,500,2))
        assert(p.companion=="Pip" and not S.claimKit(p,1) and p.coins==200)
        p.kits[1]=false;assert(not codec.encode(p,500))
        p.companion=nil;p.kits[1]=1;assert(not codec.encode(p,500))
    end)
    test("101 purchases are atomic",function()
        local S=state();local p=S.new(501,0)
        for _,i in {0,1.5,4,"1",2,3} do assert(not S.claimKit(p,i)) end
        assert(p.coins==100);p.coins=2750;p.foods.baya=12
        assert(not S.claimKit(p,2) and p.coins==2750 and not p.kits[2])
        p.foods.baya=1;assert(S.claimKit(p,2) and p.coins==2000 and p.foods.baya==4)
        assert(not S.claimKit(p,2) and S.claimKit(p,3) and p.coins==0 and p.foods.chile==6)
        assert(module(script.Parent,"ProfileCodec").encode(p,501))
    end)
    test("102 drone previews and ownership",function()
        local P=module(shared,"Progression");local V=module(shared,"CreatureVisual")
        for i,k in P.kits do
            local owned={false,false,false};assert(not P.drone(owned,k.name));owned[i]=true
            assert(P.drone(owned,k.name)==k)
            local model=V.drone(i);assert(model:IsA("Model") and model:FindFirstChildWhichIsA("BasePart",true));model:Destroy()
        end
    end)
    test("103 pass offline and free parity",function()
        local T=module(shared,"LabThemes")
        assert(module(shared,"Progression").goldSalesEnabled and module(shared,"Progression").goldPassId==2132904343)
        assert(T.bonus({theme="dorada",goldOwned=true})==T.bonus({theme="aurora",contractsDone=15}))
    end)
    test("104 mix validates both channels together",function()
        local S=state();local p=S.new(601,0)
        for _,bad in {-10,110,33,.1,0/0,math.huge,false,"10"} do
            assert(not S.setMix(p,bad,10) and not S.setMix(p,20,bad))
        end
        assert(p.music==40 and p.effects==80)
        assert(S.setMix(p,0,100) and p.music==0 and p.effects==100)
    end)
    test("105 legacy profiles and saved mute",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(602,0);p.music=nil;p.effects=nil
        p=assert(codec.decode(p,602,1));assert(p.music==40 and p.effects==80)
        p.effects=0;p.music=70
        p=assert(codec.decode(codec.encode(p,602),602,2));assert(p.effects==0 and p.music==70)
        p.effects=110;assert(not codec.encode(p,602))
    end)
    test("106 first salary, single payout and title",function()
        local S=state();local p=S.new(603,0)
        assert(not S.medal(p,1,false) and not S.medal(p,1,true))
        p.collected=true;assert(S.medal(p,1,false) and p.coins==200)
        assert(not S.medal(p,1,false) and S.medal(p,1,true) and p.badge==1)
        local codec=module(script.Parent,"ProfileCodec")
        local copy=assert(codec.decode(codec.encode(p,603),603,2))
        assert(copy.badge==1 and S.medal(copy,1,true) and copy.badge==0 and copy.coins==200)
        assert(not S.medal(copy,1,false))
    end)
    test("107 legacy progress and invalid requests",function()
        local S=state();local p=S.new(604,0);p.medals=nil;p.badge=nil;p.collected=true
        local codec=module(script.Parent,"ProfileCodec");p=assert(codec.decode(p,604,1))
        for _,v in {0,-1,1.5,7,"1",0/0} do assert(not S.medal(p,v,false)) end
        assert(not S.medal(p,1,0) and S.medal(p,1,false))
        p.badge=2;assert(not codec.encode(p,604))
        p.badge=0;p.medals[3]=123;assert(not codec.encode(p,604))
    end)
    test("108 medal milestones and full wallet",function()
        local S=state();local p=S.new(605,0);local P=module(shared,"Progression")
        p.coins=2^53-1;p.collected=true;assert(not S.medal(p,1,false) and not p.medals[1])
        p.coins=0;p.contractsDone=3;p.prestige=1;p.album={A={},B={},C={}};p.genes={A={}}
        for i=5,8 do p.foundParts[i]=true end
        for i=1,6 do assert(S.medal(p,i,false) and S.medal(p,i,true)) end
        assert(P.milestones(p).claimed==6 and p.coins==3150 and p.badge==6)
    end)
    test("109 lab decor has no gameplay collisions",function()
        local map=workspace.MutantFactoryMap
        for i=1,8 do
            local lab=map["Lab"..i]
            local count=0
            assert(lab.Sector.SurfaceGui.TextLabel.Text==string.format("LAB  %02d",i))
            for _,part in lab:GetChildren() do
                if part.Name=="Sector" or part.Name=="ServiceRail" then
                    assert(not part.CanCollide and not part.CanQuery and not part.CanTouch)
                    if part.Name=="ServiceRail" then count+=1;assert(not part.LabFill.Shadows) end
                end
            end
            assert(count==2 and lab.Floor.CanCollide)
        end
    end)
    test("110 structural shadows with lightweight inlays",function()
        local lab=workspace.MutantFactoryMap.Lab1
        assert(lab.BackWall.CastShadow and not lab.FloorGuide.CastShadow and not lab.WallSignal.CastShadow)
    end)
    test("111 reconnect on same job rejects previous saves",function()
        local Store=module(script.Parent,"ProfileStore")
        local db=Store.memory();local store=Store.new(db,"test",function() return 5 end)
        local p=assert(store:load(700,0));assert(not store:load(700,1))
        assert(store:save(p,true))
        local q=assert(store:load(700,2));q.coins=321
        assert(not store:save(p,false));store:forget(p)
        assert(store:valid(700) and store:save(q,true) and store:load(700,3).coins==321)
    end)
    test("112 overlapping saves serialize by visit",function()
        local store,a,b,db=pair()
        local update=db.UpdateAsync
        local blocked=false
        function db:UpdateAsync(key,transform)
            self.UpdateAsync=update
            local ok,reason=store:save(a,true)
            blocked=not ok and reason=="busy"
            return update(self,key,transform)
        end
        assert(store:save(a,false) and blocked and store:valid(a.userId))
        assert(store:exchange(a,b,"301:1","302:5",function() return true end)=="cancel")
    end)
    test("113 trading reserves inventory while committing",function()
        local store,a,b=pair()
        local price=a.coins
        local offer={part=catalog().parts[8],expiresAt=90}
        local function connected()
            assert(not state().buy(a,offer,0) and not offer.sold and a.coins==price)
            assert(not R.sample(a) and #Trade.items(b)==0)
            return true
        end
        assert(store:exchange(a,b,"301:5","302:5",connected)=="swap")
        assert(state().buy(a,offer,0) and #a.units==6)
    end)
    test("114 terminal raid result and winner binding",function()
        local r,a,b,m=duel()
        assert(not r:finish(m,11,a))
        assert(R.step(m,11,Vector3.zero,Vector3.xAxis*10,Vector3.zero)=="capture")
        assert(not r:finish(m,11,b) and r:finish(m,11,a) and not r:finish(m,11,a))
        assert(a.captures==1 and b.captures==0)
        local arena,x,y,run=duel()
        assert(R.step(run,11,Vector3.zero,Vector3.new(0/0,0,0),Vector3.zero)=="return")
        assert(not arena:finish(run,11,x) and arena:finish(run,11,nil))
    end)
    test("115 mixed ownership rejected without changes",function()
        local p=state().new(701,0)
        assert(not state().assemble(p,{"701:1","701:2","701:3","702:4"},0))
        assert(not p.creature and p.coins==100 and p.units[1].status=="stored")
    end)
    test("116 solo starter milestones and regular cooldown",function()
        local S=state();local p=S.new(710,0)
        assert(S.assemble(p,{"710:1","710:2","710:3","710:4"},10))
        assert(S.collect(p,15)==50)
        for i,food in {"chile","chile","baya"} do assert(S.hit(p,food,false,18+i*2)) end
        assert(p.discovered and p.coins==250)
        for i=0,5 do
            local now=30+i*40
            assert(S.acceptContract(p,1,now))
            for j=1,3 do assert(S.hit(p,"practice",true,now+j*2)) end
            assert(not S.acceptContract(p,1,now+39))
        end
        assert(p.contractsDone==6 and p.coins==610)
        assert(S.acceptContract(p,1,270) and p.refreshAt[1]==330)
    end)
    test("117 abandoning preserves cooldown without paying",function()
        local S=state();local p=S.new(711,0)
        p.discovered=true;p.creature={}
        assert(S.acceptContract(p,2,100) and S.advance(p,2))
        assert(not S.cancelJob(p,3) and p.contract==2)
        assert(S.cancelJob(p,2) and not S.cancelJob(p,2))
        assert(p.coins==100 and p.contractsDone==0 and p.job==0 and p.contract==0)
        assert(not S.acceptContract(p,2,189) and S.acceptContract(p,1,110))
    end)
    test("118 last warehouse slot permits a pending delivery only",function()
        local S=state();local p=S.new(712,0)
        p.discovered=true;p.creature={}
        for i=5,40 do p.units[i]={status="stored"} end
        assert(not S.acceptContract(p,3,100) and p.refreshAt[3]==0)
        p.units[40].status="pending"
        assert(S.acceptContract(p,3,100))
    end)
    test("119 deck purchase and legacy migration",function()
        local S=state();local p=S.new(910,0)
        local codec=require(script.Parent.ProfileCodec)
        assert(not S.buyDeck(p) and not S.buyLoft(p))
        p.coins=3700
        assert(S.buyDeck(p) and not S.buyDeck(p) and S.buyLoft(p) and p.coins==0)
        assert(codec.decode(codec.encode(p,910),910,0).loft)
        assert(S.assemble(p,{"910:1","910:2","910:3","910:4"},0))
        for _,food in {"chile","chile","baya"} do assert(S.hit(p,food,false)) end
        p.loft=false;p.deck=nil;p.contractsDone=6
        assert(codec.encode(p,910).deck)
        p.deck=false;assert(not codec.encode(p,910).deck)
    end)
    test("120 all one hundred outcomes with and without luck",function()
        local W=require(game.ReplicatedStorage.MutantFactoryShared.ReactorWheel)
        for _,lucky in {true,false} do
            local count=table.create(6,0)
            for n=1,100 do local i=W.index(n,lucky);count[i]+=1 end
            for i,row in W.items do assert(count[i]==row[if lucky then 4 else 3]) end
        end
    end)
    test("121 spin timing, restriction, bound prize and retry",function()
        local S=state();local p=S.new(911,0)
        local shop=require(script.Parent.WheelService)
        assert(shop.roll(p,10,false,1)==1 and p.nextSpin==10810)
        assert(shop.grant(p,"a","spin") and shop.grant(p,"a","spin") and p.paidSpins==1)
        assert(not shop.roll(p,10809,false,99) and p.paidSpins==1)
        assert(shop.roll(p,10810,false,71)==3 and p.bonusSpins==1)
        assert(shop.roll(p,10811,false,83)==4 and p.luckUntil==10991)
        assert(shop.roll(p,10812,true,97)==6 and p.paidSpins==0)
        assert(shop.grant(p,"b","cash") and shop.grant(p,"c","luck"))
        local codec=require(script.Parent.ProfileCodec)
        local q=codec.decode(codec.encode(p,911),911,1)
        assert(q.doses==1 and q.units[5].part==20 and not S.tradable(q,q.units[5].id))
        assert(shop.grant(q,"b","cash") and q.coins==1200 and q.nextSpin==21610)
    end)
    test("122 earned-only harvest odds and full warehouse",function()
        local S=state();local p=S.new(912,0);local shop=require(script.Parent.WheelService)
        assert(shop.grant(p,"t","cash") and not S.buySeeds(p))
        assert(S.credit(p,300) and S.buySeeds(p) and p.premium==1000)
        assert(S.spend(p,800) and p.premium==200)
        for i=5,40 do p.units[i]={status="stored"} end
        assert(not shop.roll(p,50,true,100) and p.nextSpin==0)
    end)
    test("123 deletion requires stored non-starter identity and matching part",function()
        local L=require(script.Parent.Locker);local S=state();local p=S.new(810,0)
        assert(not L.delete(p,"810:1",1))
        S.prizePart(p,20);assert(not L.delete(p,"810:5",9))
        p.units[5].status="installed";assert(not L.delete(p,"810:5",20))
        p.units[5].status="stored";assert(L.delete(p,"810:5",20))
        assert(not L.delete(p,"810:5",20) and #p.units==4)
        assert(require(script.Parent.ProfileCodec).encode(p,810))
    end)
    test("124 tickets and temporary title expire exactly once",function()
        local L=require(script.Parent.Locker);local S=state();local p=S.new(811,0)
        local Shop=require(script.Parent.WheelService)
        p.rentalEnd=0
        assert(Shop.grant(p,"x","title") and Shop.grant(p,"x","title") and p.titleTickets==1)
        assert(L.rent(p,3,900) and not L.rent(p,2,901))
        assert(L.title(p,3,87299) and not L.title(p,3,87300))
        assert(Shop.grant(p,"y","speed") and p.speedTickets==1)
        local codec=require(script.Parent.ProfileCodec)
        local q=codec.decode(codec.encode(p,811),811,0)
        assert(q.rental==3 and q.speedTickets==1 and q.titleTickets==0)
    end)
    test("125 combat range, aim, immunity and cooldown",function()
        local V=require(script.Parent.Combat)
        assert(V.valid(1,4.9,1,100,99,100) and not V.valid(1,5,1,100,99,100))
        assert(not V.valid(5,3,1,100,99,101) and not V.valid(6,20,1,100,102,99))
        assert(not V.valid(7,30,-1,100,90,99) and V.valid(7,30,1,100,90,99))
    end)
    test("126 saved passes require server verification and basic is free",function()
        local L=require(script.Parent.Locker);local g=require(shared.GearCatalog)
        local p=state().new(812,0);p.licenses={[tostring(g.gear[5][2])]=true};p.equipped=5
        local codec=require(script.Parent.ProfileCodec)
        local q=codec.decode(codec.encode(p,812),812,0)
        assert(q.equipped==5 and L.owns(q,g.gear[1]) and not L.owns(q,g.gear[5]))
        q.verified=q.licenses;assert(L.owns(q,g.gear[5]))
        assert(g.titleIndex("MISTICO")==3 and g.titleIndex("Rey")==1)
    end)
    test("127 manual displays persist and reject other players' items",function()
        local p=state().new(813,0)
        local L=require(script.Parent.Locker)
        local codec=require(script.Parent.ProfileCodec)
        assert(not L.pin(p,"814:1"))
        for i=1,3 do assert(L.pin(p,p.units[i].id)) end
        assert(not L.pin(p,p.units[4].id))
        local q=codec.decode(codec.encode(p,813),813,1)
        assert(q.customRack and q.units[2].pinned and L.pin(q,q.units[2].id))
        assert(L.pin(q,q.units[4].id))
        q.units[2].status="pending"
        assert(not L.pin(q,q.units[2].id))
    end)
    test("128 escudo y alcance gravitacional",function()
        local c=require(script.Parent.Combat)
        assert(c.power(7,42,0,nil)==32 and c.power(7,6,0,nil)==0)
        local dist,stun=c.power(5,4,55,51)
        assert(dist==20 and stun==2.5 and c.power(5,4,56,51)==40)
        local _,freeze=c.power(6,8,14,9)
        assert(freeze==3)
    end)
    test("129 diez premios y vitrina persistente",function()
        local S=state();local p=S.new(912,0)
        local shop=require(script.Parent.WheelService)
        for j=1,13 do assert(shop.roll(p,j*11000,false,if j==13 then 52 else 1)) end
        p.units[1].caseType=5
        local codec=require(script.Parent.ProfileCodec)
        local q=codec.decode(codec.encode(p,912),912,0)
        assert(#q.wheelLog==10 and q.wheelLog[1]==2 and q.units[1].caseType==5)
    end)
    test("130 compra permanente con Mutacoins y cobro único",function()
        local p=state().new(912,0)
        local L=require(script.Parent.Locker)
        local G=require(shared.GearCatalog)
        local codec=require(script.Parent.ProfileCodec)
        p.gearChecked={}
        p.coins=7000
        for i=2,4 do
            local spec=G.gear[i]
            assert(not L.buyGear(p,i))
            p.gearChecked[tostring(spec[2])]=true
            assert(L.buyGear(p,i) and not L.buyGear(p,i))
        end
        local q=codec.decode(codec.encode(p,912),912,0)
        assert(q.coins==0)
        for i=2,4 do assert(L.owns(q,G.gear[i])) end
    end)
    test("131 saldo, pases antiguos y equipo premium",function()
        local p=state().new(913,0)
        local L=require(script.Parent.Locker)
        local G=require(shared.GearCatalog)
        local key=tostring(G.gear[2][2])
        p.gearChecked={[key]=true}
        assert(not L.buyGear(p,2) and p.coins==100)
        p.coins=100000;p.verified={[key]=true}
        assert(L.owns(p,G.gear[2]) and not L.buyGear(p,2))
        p.coinGear={}
        for i=5,7 do
            p.coinGear[tostring(G.gear[i][2])]=true
            assert(not L.buyGear(p,i) and not L.owns(p,G.gear[i]))
        end
        assert(p.coins==100000)
    end)
    test("132 puertas con Mutacoins y persistencia",function()
        local p=state().new(914,0)
        local floors=require(script.Parent.FloorService)
        local progress=require(shared.Progression)
        local codec=require(script.Parent.ProfileCodec)
        assert(not floors.buy(p,2) and p.coins==100)
        p.coins=progress.deckPrice+progress.loftPrice
        assert(not floors.buy(p,3) and not floors.buy(p,4))
        assert(floors.buy(p,2) and not floors.buy(p,2) and p.coins==progress.loftPrice)
        assert(floors.buy(p,3) and not floors.buy(p,3))
        local q=codec.decode(codec.encode(p,914),914,0)
        assert(q.deck and q.loft and q.coins==0)
    end)
    test("133 plataforma, caída y techo",function()
        local m=workspace.MutantFactoryMap.Mirador
        assert(m.Void.Position.Y==-200 and not m.Void.CanCollide)
        assert(m.Techo.CanCollide and m.Techo.Position.Y==100.5 and m.Plataforma.Position.Y>20)
        for _,p in workspace:GetPartBoundsInBox(m.Rampa.CFrame*CFrame.new(0,2.55,0),Vector3.new(8.5,4.4,m.Rampa.Size.Z-1)) do
            assert(not p.CanCollide or p==m.Rampa or p.Parent:FindFirstChildOfClass("Humanoid"),p.Name)
        end
    end)
    test("134 compatibilidad del equipo",function()
        local codec=module(script.Parent,"ProfileCodec")
        local p=state().new(883,0);p.equipped=4
        local saved=codec.encode(p,883)
        assert(saved.equipped=="ManoInfernal" and codec.decode(saved,883,0).equipped==4)
        saved.equipped=1;assert(codec.encode(saved,883).equipped==nil)
        saved.equipped="Fantasma";assert(not codec.decode(saved,883,0))
    end)
    test("135 rotación ambiental y premios estables",function()
        local P=module(shared,"Progression")
        for i,id in {1,2,3,4,5,3} do
            local e=P.eventAt((i-1)*600)
            assert(e.weather==id and e.id==(i-1)%3+1 and e.nextWeather==P.eventAt(i*600).weather)
        end
    end)
    test("136 práctica y última unidad",function()
        local S=state();local p=S.new(915,0)
        assert(S.assemble(p,{p.units[1].id,p.units[2].id,p.units[3].id,p.units[4].id},0))
        p.foods.balla=1
        local codec=module(script.Parent,"ProfileCodec")
        local q=codec.decode(codec.encode(p,915),915,0)
        assert(S.hit(q,"practice",true) and q.foods.balla==0 and not S.hit(q,"practice",true))
        assert(q.foods.chile==2 and q.foods.baya==1)
    end)
    local passed, errors=0,{}
    for _,entry in tests do local ok, err=pcall(entry[2]); if ok then passed+=1 else errors[#errors+1]=entry[1]..": "..tostring(err) end end
    return {passed=passed,total=#tests,errors=errors}
end
