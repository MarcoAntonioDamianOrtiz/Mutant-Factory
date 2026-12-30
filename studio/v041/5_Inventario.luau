-- Mutant Factory 0.40.0 a 0.41.0. Pegar toda esta sección en la barra de comandos de Studio en modo edición.
assert(not game:GetService("RunService"):IsRunning(),"Detén la prueba primero")
local editor=game:GetService("ScriptEditorService")
local server=game.ServerScriptService.MutantFactoryServer
local shared=game.ReplicatedStorage.MutantFactoryShared
local client=game.StarterPlayer.StarterPlayerScripts.MutantFactoryClient
local queue={}
local function check(s)
    local n=0
    for i=1,#s do n=(n*31+s:byte(i))%2147483647 end
    return n
end
local function patch(folder,name,before,after,final,edits)
    local obj=folder:FindFirstChild(name)
    local src=if obj then editor:GetEditorSource(obj):gsub("\r\n","\n") else ""
    local mark=check(src)
    if mark==after or mark==final then return end
    assert(mark==before and (obj or before==0),"Versión distinta en "..name..". Revisa las secciones anteriores.")
    local result=src
    for _,op in edits do
        result=result:sub(1,op[1])..op[3]:sub(2)..result:sub(op[2]+1)
    end
    assert(check(result)==after,"Texto incompleto en "..name)
    table.insert(queue,function()
        if not obj then
            obj=Instance.new("ModuleScript");obj.Name=name;obj.Source=result;obj.Parent=folder
        else
            editor:UpdateSourceAsync(obj,function(now)
                assert(now:gsub("\r\n","\n")==src,"Cambio simultáneo en "..name)
                return result
            end)
        end
    end)
end
patch(client,"CreatureMotion",39835610,1170640109,1170640109,{
{1114,1114,[====[X    elseif key=="practice" then
        bead(0,0,0,1,Color3.new(1,1,1))
        for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis} do
            for _,k in {-1,1} do
                local pos=axis*k*.39
                bead(pos.X,pos.Y,pos.Z,.34,Color3.fromRGB(22,31,48))
            end
        end
]====]},
})
patch(client,"FactoryHUD",777285031,2768987,2768987,{
{138162,138322,[====[X    redrawCatalog();refreshThemes();refreshExtras();drawEvent();updateAssistance(s)
]====]},
{137414,137476,[====[X        local b=foodButtons[key];b.Visible=s.foods[key]>0
]====]},
{136980,137168,[====[X    foodButtons.chile.Text="Chile "..s.foods.chile;foodButtons.baya.Text="Baya "..s.foods.baya;foodButtons.practice.Text="Balón "..s.foods.balla
]====]},
{133744,133848,[====[X    if chosenFood and s.foods[if chosenFood=="practice" then "balla" else chosenFood]==0 then selectFood(chosenFood) end
]====]},
{104621,104768,[====[X                            selectFood(k)
]====]},
{102087,102332,[====[X    local items={}
    for _,key in {"chile","baya","sol","luna","practice"} do
        local b=foodButtons[key]
        local count=if state then state.foods[if key=="practice" then "balla" else key] or 0 else 0
        b.Visible=count>0
        b.Parent=if b.Visible then foodBar else nil
        if b.Visible then table.insert(items,b) end
    end
    foodBar.Throw.Visible=#items>0
    if #items==0 then foodStatus.Text="Cosecha en el huerto o recoge un balón";return end
    table.insert(items,foodBar.Throw)
]====]},
{100495,100734,[====[XfoodButtons.practice=button(foodBar,"Practice","Balón",UDim2.new(),UDim2.new(),colors.teal,function() selectFood("practice") end)
]====]},
{25788,25889,[====[X        dot(.5,.5,.84,white,2);dot(.5,.5,.31,ink)
        for i=1,5 do dot(.5+.31*math.sin(i*1.257),.5+.31*math.cos(i*1.257),.15,ink) end
]====]},
})
patch(client,"GardenMotion",1517188062,1045807288,1045807288,{
{8672,8723,[====[X        local range=if key=="Balon" then 5 elseif P.crops[key] then 7 else 10
]====]},
{8426,8518,[====[X    for _,key in {"Collect","Assembly","Deposit","Contract","Balon","chile","baya","sol","luna"} do
]====]},
})
patch(server,"Factory",1352983159,1353537161,1353537161,{
{50139,50273,[====[X        if (a=="practice" and p.foods.balla<=0) or (a~="practice" and p.foods[a]<=0) then notify(player,"Sin alimento disponible");return end
]====]},
{19884,19884,[====[X    -- 5. Dispensador de práctica de la propia base, con la validación de station.
    local ball=Instance.new("Part")
    ball.Name="Balon";ball.Shape=Enum.PartType.Ball;ball.Size=Vector3.one*1.7
    ball.Position=lab.floor.Position+Vector3.new(0,1.38,3)
    ball.Color=Color3.fromRGB(237,248,255);ball.Anchored=true;ball.CanCollide=false
    ball.Parent=lab.model;lab.ball=ball
    for _,axis in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis} do
        for _,k in {-1,1} do
            local patch=Instance.new("Part")
            patch.Name="Panel";patch.Anchored=true;patch.CanCollide=false;patch.CanQuery=false;patch.CanTouch=false
            patch.Shape=Enum.PartType.Ball;patch.Size=Vector3.one*.59
            patch.Position=ball.Position+axis*k*.66;patch.Color=Color3.fromRGB(24,34,58);patch.Parent=ball
        end
    end
    station(i,"ball","Recoger balón","Práctica",function(player,p)
        if p.foods.balla>=Catalog.config.foodLimit then notify(player,"Inventario lleno");return end
        p.foods.balla+=1
        notify(player,"Balón +1")
    end)
]====]},
})
patch(server,"GameState",1805037851,2100207687,2100207687,{
{12860,12971,[====[X        if name~="practice" or (p.foods.balla or 0)<1 then return false,"Recoge un balón" end
        p.foods.balla-=1
        if p.job~=1 or p.contract<=0 then return true,"Lanzamiento libre" end
]====]},
{9655,9655,[====[X    if slot==1 then p.foods.balla=math.max(p.foods.balla or 0,job.count) end
]====]},
{573,1590,[====[X    local p={schema=1,deck=false,nextSpin=0,bonusSpins=0,paidSpins=0,luckUntil=0,doses=0,receipts={},medals=table.create(#P.medals,false),badge=0,music=40,effects=80,defense=0,captures=0,kits={false,false,false},genes={},volcano=false,job=0,refreshAt={0,0,0},loft=false,archive={},tankOrder={1,2,3,4,5,6,7,8,9,10,11,12,13},quality=0,particles=true,taught=false,collected=false,bays={1,4,3,6},finishes={0,0,0},exclusives={false,false,false},eventSlot=-1,eventScore=0,skins={false,false,false},skin=0,seeds={},gardenColor=1,missions={},album={},targetForm="Inferno",seedUses=0,flavors={chile={},baya={},sol={},luna={}},aura=0,gardenTool=0,prestige=0,cycleStart=0,surveys={0,0},trail=0,userId=userId,serial=0,theme="industrial",foundParts=table.create(#C.parts,false),coins=G.startCoins,units={},creature=nil,bank=0,last=now,online=true,foods={balla=0,chile=2,baya=1,sol=0,luna=0},recipe=0,discovered=false,contract=0,contractsDone=0,upgrades={efficiency=0,bank=0,storage=0},dailyCount=0,lastDailyDay=-1,communityClaimed=false}
]====]},
})
patch(server,"ProfileCodec",1141059091,382960424,382960424,{
{11477,11477,[====[X    local balls=p.foods.balla
    if balls==nil then balls=if copy.job==1 and copy.contract>0 then math.max(0,4-copy.contract) else 0 end
    if not int(balls,0,C.config.foodLimit) then return nil end
    copy.foods.balla=balls
]====]},
})
patch(server,"PrototypeTests",990890460,101285618,101285618,{
{78902,78902,[====[X    test("133 plataforma, caída y techo",function()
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
]====]},
})
for _,apply in queue do apply() end
print("Sección 5 · Inventario lista",#queue)
