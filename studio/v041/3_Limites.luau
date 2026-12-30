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
patch(server,"Bounds",0,633304033,633304033,{
{0,0,[====[X-- 3. Contención, mirador y rescate. Las islas permanecen al otro lado de la cordillera.
local v,rgb=Vector3.new,Color3.fromRGB
local neon=Enum.Material.Neon
local ice=rgb(98,253,232)
local slate=rgb(38,50,76)
local B={}
function B.build(root,spawn)
    local stage=Instance.new("Model");stage.Name="Mirador";stage.Parent=root
    local function part(name,cf,size,color,mat,hidden)
        local p=Instance.new("Part")
        p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=mat
        p.Anchored=true;p.CanTouch=false;p.CanCollide=mat~=neon;p.CastShadow=not hidden and mat~=neon
        if hidden then p.Transparency=1;p.CanQuery=false end
        p.Parent=stage
        return p
    end
    local function barrier(name,x,y,z,w,h,d)
        return part(name,CFrame.new(x,y,z),v(w,h,d),slate,Enum.Material.SmoothPlastic,true)
    end
    barrier("Techo",0,100.5,0,520,1,620)
    for _,k in {-1,1} do
        barrier("Limite",k*143,46,0,2,112,588)
        barrier("Limite",0,46,k*281,290,112,2)
    end
    -- Air pertenece al terreno. Este sensor es invisible y no participa en la física.
    local void=barrier("Void",0,-200,0,1800,2,1800)
    void.CanCollide=false;void.CanQuery=false
    local center=v(-51,24,120)
    local front=v(1,0,1).Unit
    local cf=CFrame.lookAt(center,center+front)
    spawn.CFrame=cf*CFrame.new(0,.26,0)
    part("Plataforma",cf*CFrame.new(0,-.6,0),v(19,1.2,19),slate,Enum.Material.DiamondPlate)
    for _,k in {-1,1} do
        part("Guia",cf*CFrame.new(k*9.25,.08,0),v(.38,.22,19),ice,neon)
        part("Guia",cf*CFrame.new(0,.08,k*9.25),v(19,.22,.38),ice,neon)
        for _,j in {-1,1} do
            local foot=cf*CFrame.new(k*8,-12,j*8)
            part("Pilar",foot,v(1.4,24,1.4),slate,Enum.Material.Metal)
            part("Faro",foot*CFrame.new(0,12.45,0),v(1.5,1,1.5),ice,neon)
        end
    end
    for i=1,3 do
        local p=part("Aro",cf*CFrame.new(0,-1.1+i*.41,0)*CFrame.Angles(0,0,math.pi/2),v(.2,15-i*2,15-i*2),if i==2 then ice else rgb(56,79,99),if i==2 then neon else Enum.Material.Metal)
        p.Shape=Enum.PartType.Cylinder
    end
    local fx=Instance.new("ParticleEmitter",spawn)
    fx.Name="Llegada";fx.Texture="rbxasset://textures/particles/sparkles_main.dds"
    fx.Color=ColorSequence.new(ice);fx.Rate=9;fx.Speed=NumberRange.new(1,2);fx.Lifetime=NumberRange.new(2,3);fx.Size=NumberSequence.new(.38,0)
    local a,b=center+front*9.45,center+front*38-v(0,23.55,0)
    local slope=CFrame.lookAt((a+b)/2,b)
    part("Rampa",slope*CFrame.new(0,-.35,0),v(9,.7,(a-b).Magnitude+.35),slate,Enum.Material.DiamondPlate)
    for _,k in {-1,1} do
        part("Borde",slope*CFrame.new(k*4.4,.14,0),v(.25,.32,(a-b).Magnitude),ice,neon)
    end
    for i=1,12 do part("Paso",slope*CFrame.new(0,.025,(a-b).Magnitude*(i/13-.5)),v(6,.04,.12),ice,neon) end
    return center+v(0,4,0)
end
function B.watch(world,update)
    local pending={}
    game:GetService("RunService").Heartbeat:Connect(function()
        for _,p in game.Players:GetPlayers() do
            local char=p.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if not root or root.Position.Y> -200 or pending[char] then continue end
            pending[char]=true
            local anchored=root.Anchored
            root.Anchored=true
            update:FireClient(p,"rescue")
            task.delay(.57,function()
                pending[char]=nil
                if not root.Parent then return end
                if p.Character==char then
                    char:PivotTo(CFrame.lookAt(world.arrival,world.arrival+v(1,0,1)))
                    root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
                end
                root.Anchored=anchored
            end)
        end
    end)
end
return B]====]},
})
patch(server,"Factory",343183686,1352983159,1353537161,{
{27640,27853,[====[X        char:PivotTo(CFrame.lookAt(world.arrival,world.arrival+Vector3.new(1,0,1)))
]====]},
{4138,4138,[====[Xrequire(script.Parent.Bounds).watch(world,update)
]====]},
})
patch(server,"World",626205694,221273626,221273626,{
{37943,38121,[====[X    local arrival=require(script.Parent.Bounds).build(root,spawn)
    return {islands=islands,boards=boards,arrival=arrival,root=root,counter=counter,labs=labs,offers=offers,belt=belt,reactor=reactor,reactorCore=core}
]====]},
{37677,37750,[====[X            if obj.Position.Y>100 or obj.Material==Enum.Material.Neon or obj.Transparency>=.95
]====]},
{36080,36124,[====[X                local mast=v(side*29,0,if row==143 and side==-1 then 134 else row)
]====]},
{35881,35881,[====[X                    if row==143 and side==-1 and j==0 then x=-44 end
]====]},
{35429,35488,[====[X            bluff(j*38,side*293,52,rng:NextInteger(172,199))
]====]},
{35222,35281,[====[X            bluff(side*154,j*37,46,rng:NextInteger(172,199))
]====]},
{34279,34372,[====[X        local rock=scenery("Basalt",v(x,h*.5-3,z),v(width,h+4,width),stone,Enum.Material.Slate,nil,yaw)
        if h>100 then
            -- Frentes de granito inclinados para romper la silueta plana.
            rock.CastShadow=false
            local along=math.abs(x)>145
            local dir=if along then v(math.sign(x),0,0) else v(0,0,math.sign(z))
            for k=1,2 do
                local offset=if along then v(0,0,12*k-20) else v(12*k-20,0,0)
                local ht=h*(.36+.12*math.cos(x+z+k*7)+k*.11)
                local lean=if along then CFrame.Angles(0,.42*k,-dir.X*.19) else CFrame.Angles(dir.Z*.19,.42*k,0)
                local cliff=scenery("Granite",v(x,ht*.43,z)-dir*(18+k*4)+offset,v(25,ht,26),rgb(53+8*k,65+9*k,86+9*k),Enum.Material.Granite,nil,lean)
                cliff.CastShadow=false;cliff.CanCollide=true;cliff.CanQuery=true
            end
        end
]====]},
{34026,34026,[====[X            h=math.floor(h*.83)
]====]},
{33883,33952,[====[X        local stone=if h>24 then rgb(48,54,76) else rgb(75,115,133)
]====]},
})
for _,apply in queue do apply() end
print("Sección 3 · Limites lista",#queue)
