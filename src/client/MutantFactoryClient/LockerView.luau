local G=require(game.ReplicatedStorage.MutantFactoryShared.GearCatalog)
local C=require(game.ReplicatedStorage.MutantFactoryShared.Catalog)
local market=game:GetService("MarketplaceService")
local player=game.Players.LocalPlayer
local action=game.ReplicatedStorage.MutantFactoryRemotes.Action
local pos=UDim2.fromScale
local V={}
local prices={}
local names={"Común","Poco común","Raro","Épico","Legendario","Mítico","Secreto"}
-- Flat vector badges remain readable in a scrolling grid on low-end GPUs.
local function badge(parent,k,c,gear)
    local root=Instance.new("Frame")
    root.Name="Badge";root.BackgroundTransparency=1;root.AnchorPoint=Vector2.new(.5,.5)
    root.Position=pos(.25,.43);root.Size=pos(.42,.46);root.Rotation=-10;root.Parent=parent
    Instance.new("UIAspectRatioConstraint",root)
    local ink=Color3.fromRGB(12,21,43)
    local ice=Color3.fromRGB(211,255,255)
    local function tile(x,y,w,h,t,r,a)
        local f=Instance.new("Frame")
        f.Position=pos(x,y);f.Size=pos(w,h);f.BackgroundColor3=t;f.BorderSizePixel=0;f.Rotation=a or 0;f.Parent=root
        Instance.new("UICorner",f).CornerRadius=UDim.new(r or .22,0)
        local s=Instance.new("UIStroke",f);s.Color=ink;s.Thickness=1.4
        local g=Instance.new("UIGradient",f);g.Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.6,.7,.9));g.Rotation=90
    end
    if gear and k>1 then
        local art=Instance.new("ImageLabel",root)
        art.Size=pos(1,1);art.BackgroundTransparency=1;art.Image="rbxthumb://type=GamePass&id="..G.gear[k][2].."&w=150&h=150"
        root.Rotation=0;Instance.new("UICorner",art).CornerRadius=UDim.new(.24,0)
        return
    end
    if not gear and k==5 then
        for _,side in {-1,1} do
            for j=0,2 do
                tile(.5+side*(.24-.04*j)-.21+.04*j,.16+j*.19,.42-.08*j,.23,c,.45,-side*32)
            end
        end
        tile(.39,.41,.22,.22,ice,.1,45)
    elseif gear and k>5 then
        tile(.16,.47,.23,.46,c,.2,14);tile(.03,.21,.81,.43,ink);tile(.09,.28,.54,.21,c)
        for j=1,3 do local h=if k==7 then .28+j*.12 else .65-j*.08
            tile(.51+.115*j,.42-h/2,.12,h,if j==2 then ice else c) end
    elseif gear then
        tile(.23,.64,.58,.26,ink);tile(.27,.76,.5,.13,c)
        tile(.14,.26,.72,.45,c,.32)
        for j=0,3 do tile(.12+j*.19,.09+math.abs(j-1.5)*.045,.2,.33,c,.36) end
        tile(.04,.38,.26,.3,c,.36,-20);tile(.42,.45,.18,.18,ice,.15,45)
    elseif k==1 then
        tile(.27,.02,.11,.29,ice,.4,-24);tile(.62,.02,.11,.29,ice,.4,24)
        tile(.05,.2,.9,.62,c,.35);tile(.15,.34,.7,.32,ink,.5)
        for _,x in {.26,.62} do tile(x,.4,.12,.19,ice,.5) end
    elseif k==2 then
        tile(.17,.15,.66,.72,c);tile(.03,.14,.24,.36,ice);tile(.73,.14,.24,.36,ice)
        tile(.27,.27,.46,.46,ink,.5);tile(.37,.37,.26,.26,c,.5)
    elseif k==3 then
        for _,x in {.03,.53} do tile(x,.17,.32,.6,c);tile(x,.58,.45,.23,ice);tile(x,.17,.32,.13,ink) end
    else
        for j=0,5 do tile(.04+j*.13,.62-.52*(j/5)^3,.24,.24,if j==5 then ice else c,.5) end
    end
end
local function partBadge(r,d,tone)
    badge(r,d.slotIndex,tone,false)
    local root=r.Badge
    root.Rotation=0
    local art=Instance.new("ImageLabel")
    art.Size=pos(1,1);art.BackgroundColor3=Color3.fromRGB(9,14,38)
    art.Image="rbxassetid://75137421732303"
    local x=(d.index-1)%8
    local y=math.floor((d.index-1)/8)
    -- Roblox serves this atlas at 1024 x 655. Keep it visible to request the texture.
    art.ImageRectOffset=Vector2.new(x*128,y*131)
    art.ImageRectSize=Vector2.new(128,131)
    art.BackgroundTransparency=1
    art.Parent=root
    Instance.new("UICorner",art).CornerRadius=UDim.new(.2,0)
end
V.badge=badge
local function price(b,id,product,prefix)
    local function draw()
        if b.Parent then b.Text=if prices[id] then prefix..prices[id].." R$" else "No disponible";b.Active=prices[id]~=nil end
    end
    if prices[id] then draw();return end
    b.Active=false
    task.spawn(function()
        local ok,d=pcall(market.GetProductInfoAsync,market,id,if product then Enum.InfoType.Product else Enum.InfoType.GamePass)
        if ok and d.IsForSale and d.PriceInRobux then prices[id]=d.PriceInRobux end
        draw()
    end)
end
function V.mount(body,frame,label,button,stroke,scaled,centered,partImage,colors,emblem,tab)
    local function btn(p,k,t,x,y,w,h,c,fn)
        return scaled(button(p,k,t,pos(x,y),pos(w,h),c,fn),7,16)
    end
    local function txt(p,k,t,x,y,w,h,c)
        return centered(scaled(label(p,k,t,pos(x,y),pos(w,h),16,c,true),8,16))
    end
    local list=Instance.new("ScrollingFrame")
    list.Name="Cards";list.Position=pos(.01,.302);list.Size=pos(.98,.68);list.ScrollBarThickness=5
    list.BackgroundTransparency=1;list.BorderSizePixel=0;list.CanvasSize=UDim2.new();list.AutomaticCanvasSize=Enum.AutomaticSize.Y;list.Parent=body
    local grid=Instance.new("UIGridLayout",list)
    grid.CellPadding=UDim2.fromOffset(8,8);grid.SortOrder=Enum.SortOrder.LayoutOrder
    local function fit()
        local n=if list.AbsoluteSize.X<480 then 2 elseif list.AbsoluteSize.X<720 then 3 else 4
        grid.CellSize=UDim2.new(1/n,-10,0,math.clamp(list.AbsoluteSize.Y*.64,115,175))
    end
    fit();list:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    local section=tab or 1
    local rarity,slot=0,0
    local previous=""
    local current
    local controls={}
    local function redraw(s)
        current=s
        local keys={section,rarity,slot,s.titleIndex,s.equipped,s.rental,s.rentalEnd,s.titleTickets,s.paidSpins,s.bonusSpins,s.doses,s.luckUntil,s.speedEnd,s.speedTickets,s.coins,tostring(s.customRack)}
        for _,u in s.units do table.insert(keys,u.id..u.status..u.part..tostring(u.pinned)..tostring(u.caseType)) end
        for id in s.licenses do table.insert(keys,id) end
        for id in s.coinGear do table.insert(keys,"M"..id) end
        if section==4 then table.insert(keys,math.floor(os.time()/60)) end
        local sig=table.concat(keys,"|")
        if sig==previous then return end
        previous=sig
        body.Parent.Title.Text="Almacén  /  "..({"Piezas","Combate","Títulos","Premios"})[section]
        for _,child in list:GetChildren() do if child:IsA("Frame") then child:Destroy() end end
        for _,c in controls do c:Destroy() end;table.clear(controls)
        local function control(...) table.insert(controls,btn(body,...)) end
        for i,name in {"Piezas","Combate","Títulos","Premios"} do
            control("Cat"..i,name,.006+(i-1)*.135,.15,.128,.12,if i==section then colors.teal else colors.muted,function()
                section=i;rarity=0;slot=0;list.CanvasPosition=Vector2.zero;redraw(current)
            end)
        end
        if section==4 then
            table.insert(controls,txt(body,"Hint","Las piezas ganadas están en Piezas",.55,.15,.44,.12,colors.teal))
        elseif section~=3 then
            control("Rarity",if rarity==0 then "Rareza +" else names[rarity].." +",.55,.15,.19,.12,if rarity==0 then colors.orange else C.tiers[rarity].color,function()
                local box=frame(body,"Options",pos(.49,.28),pos(.5,.7),colors.bg);box.ZIndex=6
                table.insert(controls,box)
                for n=0,(if section==1 then 7 else 5) do
                    local b=btn(box,"Tier"..n,names[n] or "Todas",.02+n%2*.49,.025+math.floor(n/2)*.245,.46,.205,if n==0 then colors.white else C.tiers[n].color,function()
                        rarity=n;previous="";list.CanvasPosition=Vector2.zero;redraw(current)
                    end)
                    b.ZIndex=7
                end
            end)
            if section==1 then
                control("Slot",C.slots[slot] or "Todo el cuerpo",.74,.15,.24,.12,colors.lime,function() slot=(slot+1)%5;list.CanvasPosition=Vector2.zero;redraw(current) end)
            else
                table.insert(controls,txt(body,"Hint","J · Golpear   G · Soltar",.74,.15,.24,.12,colors.orange))
            end
        else
            local b=btn(body,"Ticket","…",.55,.15,.43,.12,colors.orange,function()
                if prices[G.extras.title] then action:FireServer("wheelAction","title") end
            end)
            table.insert(controls,b)
            if s.titleTickets>0 or s.rentalEnd>os.time() then
                b.Active=false;b.Text=if s.rentalEnd>os.time() then "Activo · "..math.ceil((s.rentalEnd-os.time())/3600).." h restantes" else "Elige un título · 24 h"
            else price(b,G.extras.title,true,"24 h · ") end
        end
        local count=0
        local function card(name,tone)
            count+=1
            local r=frame(list,"Card"..count,UDim2.new(),UDim2.new(),colors.bg:Lerp(tone,.13))
            r.LayoutOrder=count;stroke(r,tone,2)
            txt(r,"Name",name,.03,.025,.94,.16,tone)
            return r
        end
        if section==4 then
            local function reward(name,value,note,color)
                local r=card(name,color)
                txt(r,"Amount",tostring(value),.04,.25,.92,.36,colors.white)
                txt(r,"Note",note,.03,.66,.94,.26,color)
            end
            reward("Mutacoins",s.coins.." M","Saldo total",colors.lime)
            reward("Giros extra",s.bonusSpins,"Ganados en la ruleta",colors.teal)
            reward("Giros comprados",s.paidSpins,"Ruleta y M",colors.orange)
            reward("Suerte x2",s.doses.." dosis","Activa en Ruleta y M",colors.lime)
            reward("Velocidad x2",s.speedTickets.." fichas","10 min por ficha",colors.teal)
            reward("Título temporal",s.titleTickets.." fichas","24 h en Títulos",colors.orange)
            for _,info in {{"Suerte",s.luckUntil},{"Velocidad",s.speedEnd},{"Título",s.rentalEnd}} do
                if info[2]>os.time() then reward(info[1].." activo",math.ceil((info[2]-os.time())/60).." min","Tiempo restante",colors.teal) end
            end
        elseif section==1 then
            for _,u in s.units do
                local d=C.parts[u.part]
                if (rarity>0 and d.tier~=rarity) or (slot>0 and slot~=d.slotIndex) then continue end
                local tone=C.tiers[d.tier].color
                local r=card(d.name,tone)
                partBadge(r,d,tone)
                txt(r,"Tier",names[d.tier].." · +"..d.rate.."/s",.45,.21,.53,.2,tone)
                if u.status=="stored" then
                    local selected=u.caseType or math.clamp(d.tier-1,1,4)
                    local styles={"Cilindro","Pirámide","Hexágono","Flotante","Pared"}
                    btn(r,"Style",styles[selected].." ›",.48,.44,.48,.2,tone,function()
                        action:FireServer("locker","display",u.id,selected%5+1)
                    end)
                end
                local can=u.status=="stored" and tonumber(u.id:match(":(%d+)$"))>4
                if u.status=="stored" then
                    btn(r,"Pin",if u.pinned then "Retirar" else "Exhibir",.03,.7,if can then .55 else .94,.26,if u.pinned then colors.orange else colors.teal,function()
                        action:FireServer("locker","pin",u.id)
                    end)
                else txt(r,"Status",if u.status=="installed" then "Instalada" else "En tránsito",.02,.73,.96,.21,colors.muted) end
                if can then
                    local b;local untilTime=0
                    b=btn(r,"Trash","🗑️",.61,.70,.36,.26,colors.red,function()
                        if time()<untilTime then action:FireServer("locker","delete",u.id,u.part);untilTime=0
                        else
                            untilTime=time()+4;b.Text="¿Seguro?"
                            task.delay(4,function() if b.Parent and time()>=untilTime then b.Text="🗑️" end end)
                        end
                    end)
                end
            end
        else
            local title=section==3
            for i,spec in (if title then G.titles else G.gear) do
                if not title and rarity>0 and spec[3]~=rarity then continue end
                local tone=if title then spec[4] else C.tiers[spec[3]].color
                local r=card(spec[1],tone)
                local id=spec[2]
                local owned=id==0 or s.coinGear[tostring(id)] or s.licenses[tostring(id)] or (title and s.rental==i and s.rentalEnd>os.time())
                local active=if title then s.titleIndex==i else s.equipped==i
                if title then
                    local t=txt(r,"Preview",spec[1],.04,.19,.92,.31,spec[5])
                    t.Font=spec[3];t.TextStrokeTransparency=.3
                    txt(r,"Cmd","/titulo "..spec[1],.02,.48,.96,.17,colors.white)
                else
                    badge(r,i,tone,true)
                    txt(r,"Tier",names[spec[3]],.47,.20,.51,.16,tone)
                    txt(r,"Effect",spec[4],.46,.38,.52,.27,colors.white)
                end
                local rent=title and not owned and s.titleTickets>0 and s.rentalEnd<=os.time()
                local confirming=false
                local b
                b=btn(r,"Equip",if active then (if title then "Ocultar" elseif i==1 then "Básica" else "Desequipar") elseif owned then "Equipar" else "…",.035,.70,if rent then .55 else .93,.25,if owned then colors.lime else tone,function()
                    if owned then action:FireServer("locker",if title then "title" else "equip",if active then (if title then 0 else 1) else i)
                    elseif spec.coins then
                        if s.coins<spec.coins then return end
                        if confirming then action:FireServer("locker","buyGear",i);confirming=false;b.Text=spec.coins.." M"
                        else
                            confirming=true;b.Text="Confirmar "..spec.coins.." M"
                            task.delay(4,function() if b.Parent then confirming=false;b.Text=spec.coins.." M" end end)
                        end
                    elseif prices[id] then market:PromptGamePassPurchase(player,id) end
                end)
                if not owned and spec.coins then
                    b.Text=if s.coins>=spec.coins then spec.coins.." M" else "Faltan "..(spec.coins-s.coins).." M"
                elseif not owned then price(b,id,false,"") end
                if rent then btn(r,"Rent","24 h",.61,.70,.35,.25,colors.orange,function() action:FireServer("locker","rent",i) end) end
            end
        end
        if count==0 then card("Sin coincidencias",colors.muted) end
    end
    return redraw
end
return V
