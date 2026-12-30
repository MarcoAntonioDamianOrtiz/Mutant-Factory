-- 1. La tienda y los laboratorios usan la misma arquitectura y paleta.
local themes=require(script.Parent.LabThemes).themes
local v,rgb=Vector3.new,Color3.fromRGB
local neon,metal=Enum.Material.Neon,Enum.Material.Metal
local function piece(parent,name,cf,size,color,mat,solid)
    local p=Instance.new("Part")
    p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=mat
    p.Anchored=true;p.CanCollide=solid==true;p.CanTouch=false;p.CanQuery=p.CanCollide
    p.CastShadow=mat~=neon;p.Parent=parent
    return p
end
local function lamp(p,c,b)
    local l=Instance.new("PointLight",p)
    l.Color=c;l.Range=17;l.Brightness=b;l.Shadows=false
end
local function group(parent)
    local prior=parent:FindFirstChild("Showroom")
    if prior then prior:Destroy() end
    local m=Instance.new("Model");m.Name="Showroom";m.Parent=parent
    return m
end
return function(lab,id,preview)
    local t=themes[id] or themes.industrial
    local function at(x,y,z) return lab.entry+v(lab.side*(23+x),y-4,z) end
    local white=rgb(245,251,255)
    local mid=rgb(156,69,255):Lerp(t.accent,.26)
    local gold=rgb(255,184,47):Lerp(t.accent,.36)
    local fire=rgb(255,53,27):Lerp(t.accent,.32)
    local m=group(lab.model)
    local function block(name,x,y,z,w,h,d,c,mat,solid)
        return piece(m,name,CFrame.new(at(x,y,z)),v(w,h,d),c,mat,solid)
    end
    local function beam(a,b,width,depth,c,mat,solid)
        return piece(m,"Rib",CFrame.lookAt((a+b)/2,b),v(width,depth,(a-b).Magnitude),c,mat,solid)
    end
    if preview then block("Floor",0,.62,0,48,.65,48,t.floor,metal) end
    for _,k in {-1,1} do
        lamp(block("Luz",-9,8.6,k*13,13,.18,.55,white,neon),white,1.25)
        block("Zocalo",-23.9,.95,k*15.3,1,.24,16,t.accent,neon)
    end
    -- Remate visible incluso antes de adquirir las plantas superiores.
    local function crown(x,y,z,scale)
        local function shape(a,b,c,w,h,d,color,material,kind)
            local p=block("Crown",x+a*scale,y+b*scale,z+c*scale,w*scale,h*scale,d*scale,color,material)
            if kind then p.Shape=kind end
            return p
        end
        if id=="industrial" then
            for j=-1,1 do
                local h=6+j*2
                for _,dy in {0,h*.68,h} do
                    local p=shape(0,if dy==0 then h/2 else dy,j*3.2,if dy==0 then h else .5,2.35,2.35,if dy==0 then t.panel else rgb(255,151,55),if dy==0 then metal else neon,Enum.PartType.Cylinder)
                    p.CFrame*=CFrame.Angles(0,0,math.pi/2)
                end
            end
        elseif id=="volcanico" or id=="crio" then
            for j=-2,2 do
                local h=10-math.abs(j)*2.6
                local p=shape(0,h*.38,2*j,4,h,3.3,if id=="crio" then t.accent else t.wall,if id=="crio" then Enum.Material.Ice else Enum.Material.Slate)
                p.CFrame*=CFrame.Angles(-.27*j,.6,0)
                local tip=shape(-2,h*.77,j*2,1.4,2.8,1.4,t.accent,neon)
                tip.CFrame*=CFrame.Angles(.72,0,.65)
            end
        elseif id=="celestial" or id=="dorada" then
            for j=-2,2 do
                shape(0,3,j*2.8,1.1,6,1.1,white,Enum.Material.Marble)
                shape(0,6,j*2.8,2,.7,2,gold,neon)
            end
            for _,k in {-1,1} do
                shape(0,7.7,k*3.6,6,.65,8.4,gold,neon).CFrame*=CFrame.Angles(k*.38,0,0)
            end
            shape(0,11,0,2,2,2,gold,neon,Enum.PartType.Ball)
        else
            local dome=shape(0,1,0,10,11,15,t.accent,Enum.Material.Glass,Enum.PartType.Ball)
            dome.Transparency=.4
            for j=-2,2 do
                local a=j*.54
                local p=shape(0,3.2+3*math.cos(a),6*math.sin(a),10,.36,3.6,if j%2==0 then t.accent else t.panel,if j%2==0 then neon else metal)
                p.CFrame*=CFrame.Angles(a,0,0)
            end
            shape(0,8,0,1,2,1,if id=="aurora" then rgb(56,255,222) else gold,neon)
        end
    end
    crown(-21,12,0,.85)
    -- La insignia usa exactamente la celda del catálogo de la tienda.
    local plaque=block("Insignia",-24.95,6,13,.4,6.5,6.5,t.wall,metal)
    local face=Instance.new("SurfaceGui",plaque)
    face.Face=if lab.side<0 then Enum.NormalId.Right else Enum.NormalId.Left
    face.CanvasSize=Vector2.new(256,256);face.LightInfluence=0
    local crop=Instance.new("Frame",face)
    crop.Size=UDim2.fromScale(1,1);crop.BackgroundColor3=t.wall;crop.ClipsDescendants=true
    local icon=Instance.new("ImageLabel",crop)
    local index=7+table.find(require(script.Parent.LabThemes).order,id)
    icon.Size=UDim2.fromScale(4,4);icon.Position=UDim2.fromScale(-(index%4),-(index//4))
    icon.Image="rbxassetid://100371667096118";icon.BackgroundTransparency=1
    for n,floor in {lab.deck,lab.loft} do
        m=group(floor)
        local top=n==2
        local y=if top then 23 else 11
        local glow=if top then gold else mid
        local slab=if top then t.wall:Lerp(fire,.19) else t.wall:Lerp(rgb(24,21,35),.63)
        local mat=if top then Enum.Material.Marble else Enum.Material.Concrete
        for _,p in floor:GetChildren() do
            if p.Name=="BuildTile" then p.Color=slab;p.Material=mat
            elseif p.Name=="Trim" or p.Name=="Seam" or p.Name=="Edge" then p.Color=glow
            elseif p.Name=="Guard" then p.Color=t.wall
            elseif p.Name=="FrontLight" then p.Color=glow;p.PointLight.Color=if top then fire else rgb(255,208,164)
            elseif p.Name=="Aurora" then
                p.Color=if (p.Position.X-lab.entry.X)*lab.side>25 then fire else gold
                p.PointLight.Color=p.Color;p.Rarity.Color=ColorSequence.new(fire,gold)
            end
        end
        for _,k in {-1,1} do
            block("Borde",2,y+.1,11+k*11.55,40,.38,.27,glow,neon)
            block("Columna",2+k*19,y-5,21.7,1,10,1,t.panel,metal)
            local rail=block("Cornisa",2+k*19,y+5,11,.45,.32,23,glow,neon)
            lamp(rail,if top then fire else rgb(255,178,113),1.85)
        end
        if top then
            for _,k in {-1,1} do
                block("Soporte",1,26.6,11+k*9,.85,6.7,.85,t.panel,metal)
                block("Luz",1.45,26.6,11+k*9,.15,6.7,.4,gold,neon)
            end
            block("Dintel",1,30,11,8,.65,19,t.wall,metal)
            block("Corona",1,30.36,11,8.3,.14,19.3,gold,neon)
            crown(1,30.42,11,1.22)
        end
        -- Rampas alternadas sobre el pasillo exterior de cada planta.
        local sign=if top then -1 else 1
        local z=if top then -11 else -4
        local base=if top then 11.4 else .95
        local a,b=at(-sign*10,base-.17,z),at(sign*10,y+.23,z)
        beam(a,b,5,.38,slab,mat,true)
        for _,side in {-1,1} do
            local off=v(0,.24,side*2.38)
            beam(a+off,b+off,.2,.17,glow,neon)
        end
        local function landing(x,h)
            block("Descanso",x,h-.24,z/2-1,5.5,.48,math.abs(z)+3,t.panel,metal,true)
            block("Guia",x+math.sign(x)*2.6,h+.04,z/2-1,.2,.13,math.abs(z)+3,glow,neon)
        end
        landing(sign*12.65,y+.4)
        if top then landing(12.65,base) end
    end
end
