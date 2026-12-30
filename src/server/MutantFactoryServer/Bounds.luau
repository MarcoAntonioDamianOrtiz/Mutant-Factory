-- 3. Contención, mirador y rescate. Las islas permanecen al otro lado de la cordillera.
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
return B