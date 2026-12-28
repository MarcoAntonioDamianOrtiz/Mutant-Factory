-- Geometry shared with tools/sky_design.py. Keep the two sample trails independent.
local kit=game:GetService("HttpService"):JSONDecode([==[{"PrismBloom":[{"name":"Tier0","pos":[0,0.25,0],"size":[0.45,6,6],"color":"ink","shape":"cylinder","rot":[0,0,90],"glow":false},{"name":"Tier1","pos":[0,0.65,0],"size":[0.45,5.6,5.6],"color":"mint","shape":"cylinder","rot":[0,0,90],"glow":true},{"name":"Tier2","pos":[0,1.05,0],"size":[0.45,5,5],"color":"steel","shape":"cylinder","rot":[0,0,90],"glow":false},{"name":"Core","pos":[0,4.75,0],"size":[2.1,2.1,2.1],"color":"mint","shape":"box","rot":[30,45,40],"glow":true},{"name":"Petal0","pos":[2.2,2.6,0],"size":[1.3,4.2,1.1],"color":"teal","shape":"ball","rot":[0,0,-42],"glow":false},{"name":"Seed0","pos":[3.5,4,0],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal1","pos":[1.556,2.6,-1.556],"size":[1.3,4.2,1.1],"color":"violet","shape":"ball","rot":[0,45,-42],"glow":false},{"name":"Seed1","pos":[2.475,4,-2.475],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal2","pos":[0,2.6,-2.2],"size":[1.3,4.2,1.1],"color":"teal","shape":"ball","rot":[0,90,-42],"glow":false},{"name":"Seed2","pos":[0,4,-3.5],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal3","pos":[-1.556,2.6,-1.556],"size":[1.3,4.2,1.1],"color":"violet","shape":"ball","rot":[0,135,-42],"glow":false},{"name":"Seed3","pos":[-2.475,4,-2.475],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal4","pos":[-2.2,2.6,0],"size":[1.3,4.2,1.1],"color":"teal","shape":"ball","rot":[0,180,-42],"glow":false},{"name":"Seed4","pos":[-3.5,4,0],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal5","pos":[-1.556,2.6,1.556],"size":[1.3,4.2,1.1],"color":"violet","shape":"ball","rot":[0,225,-42],"glow":false},{"name":"Seed5","pos":[-2.475,4,2.475],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal6","pos":[0,2.6,2.2],"size":[1.3,4.2,1.1],"color":"teal","shape":"ball","rot":[0,270,-42],"glow":false},{"name":"Seed6","pos":[0,4,3.5],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true},{"name":"Petal7","pos":[1.556,2.6,1.556],"size":[1.3,4.2,1.1],"color":"violet","shape":"ball","rot":[0,315,-42],"glow":false},{"name":"Seed7","pos":[2.475,4,2.475],"size":[0.5,0.5,0.5],"color":"mint","shape":"ball","rot":[0,0,0],"glow":true}],"Helios":[{"name":"Tier0","pos":[0,0.25,0],"size":[0.45,6,6],"color":"ink","shape":"cylinder","rot":[0,0,90],"glow":false},{"name":"Tier1","pos":[0,0.65,0],"size":[0.45,5.6,5.6],"color":"sun","shape":"cylinder","rot":[0,0,90],"glow":true},{"name":"Tier2","pos":[0,1.05,0],"size":[0.45,5,5],"color":"steel","shape":"cylinder","rot":[0,0,90],"glow":false},{"name":"Core","pos":[0,4.75,0],"size":[3.3,3.3,3.3],"color":"sun","shape":"ball","rot":[30,45,40],"glow":true},{"name":"Support-1","pos":[-2,2.2,0],"size":[0.65,3,0.8],"color":"ink","shape":"box","rot":[0,0,25],"glow":false},{"name":"Support1","pos":[2,2.2,0],"size":[0.65,3,0.8],"color":"ink","shape":"box","rot":[0,0,-25],"glow":false},{"name":"Orbit0","pos":[0,8.05,0],"size":[1.71,0.32,0.5],"color":"cream","shape":"box","rot":[0,0,0],"glow":false},{"name":"Ray0","pos":[0,7.3,0],"size":[0.28,0.85,0.28],"color":"sun","shape":"box","rot":[0,0,0],"glow":true},{"name":"Orbit1","pos":[-1.65,7.608,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,30],"glow":false},{"name":"Orbit2","pos":[-2.858,6.4,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,60],"glow":false},{"name":"Ray2","pos":[-2.208,6.025,0],"size":[0.28,0.85,0.28],"color":"sun","shape":"box","rot":[0,0,60],"glow":true},{"name":"Orbit3","pos":[-3.3,4.75,0],"size":[1.71,0.32,0.5],"color":"cream","shape":"box","rot":[0,0,90],"glow":false},{"name":"Orbit4","pos":[-2.858,3.1,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,120],"glow":false},{"name":"Ray4","pos":[-2.208,3.475,0],"size":[0.28,0.85,0.28],"color":"sun","shape":"box","rot":[0,0,120],"glow":true},{"name":"Orbit5","pos":[-1.65,1.892,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,150],"glow":false},{"name":"Orbit6","pos":[0,1.45,0],"size":[1.71,0.32,0.5],"color":"cream","shape":"box","rot":[0,0,180],"glow":false},{"name":"Ray6","pos":[0,2.2,0],"size":[0.28,0.85,0.28],"color":"sun","shape":"box","rot":[0,0,180],"glow":true},{"name":"Orbit7","pos":[1.65,1.892,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,210],"glow":false},{"name":"Orbit8","pos":[2.858,3.1,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,240],"glow":false},{"name":"Ray8","pos":[2.208,3.475,0],"size":[0.28,0.85,0.28],"color":"sun","shape":"box","rot":[0,0,240],"glow":true},{"name":"Orbit9","pos":[3.3,4.75,0],"size":[1.71,0.32,0.5],"color":"cream","shape":"box","rot":[0,0,270],"glow":false},{"name":"Orbit10","pos":[2.858,6.4,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,300],"glow":false},{"name":"Ray10","pos":[2.208,6.025,0],"size":[0.28,0.85,0.28],"color":"sun","shape":"box","rot":[0,0,300],"glow":true},{"name":"Orbit11","pos":[1.65,7.608,0],"size":[1.71,0.32,0.5],"color":"amber","shape":"box","rot":[0,0,330],"glow":false}]}]==])
local Sky={}
local v=Vector3.new
local ink=Color3.fromRGB(26,35,60)
local steel=Color3.fromRGB(65,86,119)
local neon=Enum.Material.Neon

function Sky.build(root,W,Art,zones)
    local islands={}
    for i,z in zones do
        local west=i==1
        local center=v(if west then -200 else 200,68,0)
        local folder=Instance.new("Model");folder.Name=z.key;folder.Parent=root
        local accent=z.color
        local stone=if west then Color3.fromRGB(81,61,144) else Color3.fromRGB(147,67,54)
        local grass=if west then Color3.fromRGB(42,149,138) else Color3.fromRGB(220,139,69)
        local function shape(name,at,size,color,material,solid,kind,rot)
            local p=W.part(folder,name,center+at,size,color,material)
            if kind then p.Shape=kind end
            if rot then p.CFrame*=rot end
            p.CanCollide=solid;p.CanTouch=false;p.CanQuery=solid;p.CastShadow=solid
            return p
        end
        local function disc(name,y,r,h,color,material,solid)
            return shape(name,v(0,y,0),v(h,r*2,r*2),color,material,solid,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
        end
        disc("Island",-3,52,5,stone,Enum.Material.Slate,true)
        disc("Biosphere",-.3,52,.6,grass,Enum.Material.Grass,true)
        disc("Flux",-5.65,50,.34,accent,neon,false)
        disc("Hull",-8.8,46,6,ink,Enum.Material.Metal,true)
        disc("Plaza",.08,39,.16,steel,Enum.Material.Concrete,true)
        disc("Inlay",.19,36,.06,accent,neon,false)
        disc("Court",.23,35.6,.12,ink,Enum.Material.Metal,true)
        disc("Stage",.45,11,.6,stone,Enum.Material.Metal,true)
        disc("Ring",.78,9,.08,accent,neon,false)
        disc("Dais",.86,8.5,.17,ink,Enum.Material.Metal,true)
        local asset=if west then "PrismBloom" else "Helios"
        local origin=CFrame.new(center+v(0,.96,0))
        local monument=Art.place(folder,asset,origin,kit[asset])
        monument:ScaleTo(1.75)
        local block=shape("Instrument",v(0,4,0),v(8,8,8),ink,nil,true);block.Transparency=1
        for j=1,24 do
            local yaw=CFrame.Angles(0,j*math.pi/12,0)
            local at=yaw:VectorToWorldSpace(v(0,0,49))
            shape("Barrier",at+v(0,4,0),v(13.2,8,.6),accent,Enum.Material.Glass,true,nil,yaw).Transparency=.8
            shape("Rail",at+v(0,2.5,0),v(13.2,.25,.6),accent,neon,false,nil,yaw)
            local foot=at*.9
            local height=4+j%5
            shape("Root",foot-v(0,7,0),v(8,15+j%6,9),stone,Enum.Material.Rock,true,nil,yaw)
            if west then
                shape("Stem",foot+v(0,height/2,0),v(1.4,height,1.4),ink,Enum.Material.Wood,true)
                shape("Cap",foot+v(0,height,0),v(7,4,7),if j%2==0 then accent else stone,Enum.Material.SmoothPlastic,true,Enum.PartType.Ball)
                shape("Spore",foot+v(0,height+2,0),v(1,1,1),accent,neon,false,Enum.PartType.Ball)
            else
                shape("Pylon",foot+v(0,height/2,0),v(3,height,3),stone,Enum.Material.Sandstone,true,nil,yaw)
                shape("Sunstone",foot+v(0,height+1,0),v(2,2,2),accent,neon,false,nil,yaw*CFrame.Angles(.68,0,.73))
            end
        end
        local samples={}
        for j,at in {v(-26,0,5),v(0,0,-27),v(26,0,5)} do
            shape("Foot",at+v(0,.72,0),v(6,.9,6),stone,Enum.Material.Metal,true)
            shape("Socket",at+v(0,1.26,0),v(5,.2,5),accent,neon,false)
            local gem=shape("Sample"..j,at+v(0,3.1,0),v(2,2,2),accent,neon,false,nil,CFrame.Angles(.73,.5,.73))
            W.label(gem,"MUESTRA  "..j,z.name,accent)
            W.prompt(gem,"Analizar",z.name).MaxActivationDistance=9
            samples[j]=gem
        end
        local exit=shape("Return",v(0,.48,34),v(12,.5,5),accent,neon,true)
        W.label(exit,"REGRESO","Mi laboratorio",accent)
        W.prompt(exit,"Volver","Laboratorio").MaxActivationDistance=6
        islands[i]={arrival=center+v(0,4,24),samples=samples,exit=exit}
    end
    return islands
end
return Sky
