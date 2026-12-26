local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("MutantFactoryShared")
local C=require(shared:WaitForChild("Catalog"));local Visual=require(shared:WaitForChild("CreatureVisual"))
local Progress=require(shared:WaitForChild("Progression"))
local Marketplace=game:GetService("MarketplaceService")
local GroupService=game:GetService("GroupService")
local RunService=game:GetService("RunService")
local StarterGui=game:GetService("StarterGui")
local remotes=ReplicatedStorage:WaitForChild("MutantFactoryRemotes");local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local colors={bg=Color3.fromRGB(14,24,47),panel=Color3.fromRGB(34,53,83),muted=Color3.fromRGB(170,195,204),white=Color3.fromRGB(247,252,250),lime=Color3.fromRGB(176,244,101),teal=Color3.fromRGB(49,232,212),orange=Color3.fromRGB(255,181,72),red=Color3.fromRGB(249,98,86)}
local gui=Instance.new("ScreenGui");gui.Name="MutantFactoryHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=3;gui.Parent=player:WaitForChild("PlayerGui")
local function rounded(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 10);c.Parent=o end
local function finish(o,edge,top,bottom,width)
    local rim=Instance.new("UIStroke")
    rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    rim.Color=edge;rim.Thickness=width or 2;rim.Parent=o
    local g=Instance.new("UIGradient");g.Rotation=80
    g.Color=ColorSequence.new(top,bottom);g.Parent=o
end
local function frame(parent,name,pos,size,color)
    local f=Instance.new("Frame");f.Name=name;f.Position=pos;f.Size=size;f.BackgroundColor3=color or colors.bg;f.BorderSizePixel=0;f.Parent=parent;rounded(f)
    if parent==gui or (parent.Name=="Body" and color==colors.panel) then
        finish(f,Color3.fromRGB(61,91,130),Color3.new(1,1,1),Color3.fromRGB(166,189,223))
    end
    return f
end
local function label(parent,name,text,pos,size,fontSize,color,bold)
    local t=Instance.new("TextLabel");t.Name=name;t.Position=pos;t.Size=size;t.BackgroundTransparency=1;t.Font=if bold then Enum.Font.GothamBlack else Enum.Font.GothamMedium;t.TextSize=fontSize or 15;t.TextColor3=color or colors.white;t.Text=text;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextWrapped=true;t.BorderSizePixel=0;t.Parent=parent;return t
end
local function button(parent,name,text,pos,size,color,fn)
    local b=Instance.new("TextButton");b.Name=name;b.Position=pos;b.Size=size;b.BackgroundColor3=color or colors.teal;b.TextColor3=colors.bg;b.Font=Enum.Font.GothamBlack;b.TextSize=14;b.TextWrapped=true;b.Text=text;b.AutoButtonColor=true;b.BorderSizePixel=0;b.Parent=parent;rounded(b,11)
    finish(b,Color3.fromRGB(8,16,37),Color3.new(1,1,1),Color3.fromRGB(195,209,235))
    b.Activated:Connect(fn);return b
end
local function cap(f,maxX,maxY) local s=Instance.new("UISizeConstraint");s.MaxSize=Vector2.new(maxX,maxY);s.Parent=f end
local hud=frame(gui,"Wallet",UDim2.fromOffset(14,62),UDim2.new(.51,0,0,112));cap(hud,310,112)
label(hud,"Brand","MUTANT FACTORY",UDim2.fromOffset(12,8),UDim2.new(1,-24,0,20),17,colors.teal,true)
local coins=label(hud,"Coins","Cargando...",UDim2.fromOffset(12,28),UDim2.new(1,-24,0,34),27,colors.lime,true)
local income=label(hud,"Income","0 M/s  |  0 M acumulados",UDim2.fromOffset(12,64),UDim2.new(1,-24,0,22),15,colors.white,true)
local inventory=label(hud,"Inventory","LAB --  |  Piezas 0/40",UDim2.fromOffset(12,86),UDim2.new(1,-24,0,20),13,colors.muted)
local objective=frame(gui,"Objective",UDim2.fromOffset(14,182),UDim2.new(.51,0,0,74));cap(objective,310,74)
local goal=label(objective,"Goal","Preparando laboratorio...",UDim2.fromOffset(12,9),UDim2.new(1,-24,1,-18),15,colors.white,true)
local notice=frame(gui,"Notice",UDim2.new(.5,0,.12,0),UDim2.new(.83,0,0,44),colors.panel);notice.AnchorPoint=Vector2.new(.5,0);cap(notice,430,44);notice.Visible=false
local noticeText=label(notice,"Message","",UDim2.fromOffset(10,0),UDim2.new(1,-20,1,0),15,colors.white,true);noticeText.TextXAlignment=Enum.TextXAlignment.Center
notice.ZIndex=10;noticeText.ZIndex=11
local noticeSerial=0;local function message(t) noticeSerial+=1;local id=noticeSerial;noticeText.Text=t;notice.Visible=true;task.delay(3.5,function() if noticeSerial==id then notice.Visible=false end end) end
local panel=frame(gui,"Panel",UDim2.fromScale(.5,.52),UDim2.new(.94,0,.82,0));panel.AnchorPoint=Vector2.new(.5,.5);cap(panel,840,610);panel.Visible=false
local title=label(panel,"Title","",UDim2.fromOffset(16,10),UDim2.new(1,-78,0,32),22,colors.teal,true)
title.TextScaled=true
local titleLimit=Instance.new("UITextSizeConstraint");titleLimit.MaxTextSize=23;titleLimit.Parent=title
frame(panel,"Divider",UDim2.new(0,16,0,46),UDim2.new(1,-32,0,2),colors.teal)
frame(hud,"Rail",UDim2.fromScale(0,.12),UDim2.fromScale(.015,.76),colors.lime)
frame(objective,"Rail",UDim2.fromScale(0,.15),UDim2.fromScale(.015,.7),colors.orange)
local state,marketData=nil,nil;local mode=nil;local selected={};local chosenFood=nil
local TweenService=game:GetService("TweenService")
local zoom=Instance.new("UIScale");zoom.Parent=panel
local motion
local closing=false
local function animate(scale,duration)
    if motion then motion:Cancel() end
    motion=TweenService:Create(zoom,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=scale})
    motion:Play()
    return motion
end
local function close()
    if closing then return end
    closing=true
    animate(.91,.12).Completed:Once(function(status)
        closing=false
        if status==Enum.PlaybackState.Completed then panel.Visible=false;mode=nil;zoom.Scale=1 end
    end)
end
local function reveal()
    if not panel.Visible then zoom.Scale=.88 end
    panel.Visible=true
    animate(1,.19)
end
button(panel,"Close","X",UDim2.new(1,-48,0,10),UDim2.fromOffset(36,34),colors.orange,close)
local body=frame(panel,"Body",UDim2.fromOffset(12,50),UDim2.new(1,-24,1,-62),colors.panel);body.BackgroundTransparency=1
local function clear() for _,child in body:GetChildren() do child:Destroy() end end
local function formatNumber(n) return tostring(math.floor(n or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
local function availableFor(slot)
    local list={};if state then for _,u in state.units do if u.status~="pending" and C.parts[u.part].slotIndex==slot then list[#list+1]=u end end end;return list
end
local function selectedUnit(id) if state then for _,u in state.units do if u.id==id then return u end end end end
local function initSelection()
    selected={};for i=1,4 do local list=availableFor(i);selected[i]=state.installed[i] or (list[1] and list[1].id) end
end
local function openAssembly()
    if not state then return end
    mode="assembly";reveal();title.Text="Ensamblar mutante";clear();initSelection()
    local viewport=Instance.new("ViewportFrame");viewport.Name="CreaturePreview";viewport.Size=UDim2.new(.37,-6,.66,0);viewport.Position=UDim2.new(0,0,0,0);viewport.BackgroundColor3=colors.panel;viewport.BorderSizePixel=0;viewport.Ambient=Color3.fromRGB(185,213,220);viewport.LightColor=Color3.new(1,1,1);viewport.Parent=body;rounded(viewport)
    local cam=Instance.new("Camera");cam.CFrame=CFrame.lookAt(Vector3.new(7,5.5,-8),Vector3.new(0,2,0));cam.Parent=viewport;viewport.CurrentCamera=cam
    local model=nil;local slotLabels={}
    local summary=label(body,"PreviewCost","",UDim2.new(0,0,.68,0),UDim2.new(1,0,.14,0),16,colors.lime,true)
    local function redraw()
        local parts,rate={},0
        for i=1,4 do local u=selectedUnit(selected[i]); local d=u and C.parts[u.part];parts[i]=d and d.index or i;rate+=d and d.rate or 0;slotLabels[i].Text=if d then "#"..d.index.." "..d.name.."  +"..d.rate.."/s" else "Sin pieza disponible" end
        summary.Text="Produccion: "..Progress.rate(state,rate).." M/s   |   Coste exacto: "..state.assemblyCost.." M"
        if model then model:Destroy() end;local entry=state.album[state.mutation];model=Visual.build(parts,state.mutation,Vector3.zero,entry and entry.level);if state.skin>0 then Visual.eventSkin(model,Vector3.zero,state.skin) end;model.Parent=viewport
        local cf,size=model:GetBoundingBox();local center=cf.Position;local extent=math.max(size.X,size.Y,size.Z)
        cam.FieldOfView=43;cam.CFrame=CFrame.lookAt(center+Vector3.new(.66,.35,-.98).Unit*extent*2.05,center)
    end
    for i=1,4 do
        local y=(i-1)*.166
        local slot=frame(body,"Slot"..i,UDim2.new(.38,0,y,0),UDim2.new(.62,0,.15,0),colors.panel)
        label(slot,"Slot",C.slots[i],UDim2.fromOffset(36,1),UDim2.new(1,-72,.4,0),12,colors.muted,true)
        slotLabels[i]=label(slot,"Choice","",UDim2.new(0,36,.4,0),UDim2.new(1,-72,.6,0),13,colors.white,true)
        local function cycle(direction)
            local list=availableFor(i);if #list==0 then return end;local current=1;for k,u in list do if u.id==selected[i] then current=k end end;selected[i]=list[(current-1+direction)%#list+1].id;redraw()
        end
        button(slot,"Previous","<",UDim2.fromOffset(3,3),UDim2.new(0,30,1,-6),colors.teal,function() cycle(-1) end)
        button(slot,"Next",">",UDim2.new(1,-33,0,3),UDim2.new(0,30,1,-6),colors.teal,function() cycle(1) end)
    end
    button(body,"Confirm","CONFIRMAR ENSAMBLAJE",UDim2.new(0,0,.84,0),UDim2.new(1,0,.15,0),colors.lime,function()
        for i=1,4 do if not selected[i] then message("Faltan piezas");return end end
        action:FireServer("assemble",table.clone(selected));close()
    end);redraw()
end
-- A two-page field guide. Four objects per spread; only this spread has
-- live ViewportFrames. Rebuild only if a discovery changes, not every market tick.
local catalogPage=1;local catalogCards={};local pageOdds,pageProgress=nil,nil
local bookColors={cover=Color3.fromRGB(49,35,43),paper=Color3.fromRGB(247,232,197),paper2=Color3.fromRGB(230,211,174),ink=Color3.fromRGB(41,34,40),dark=Color3.fromRGB(13,14,18),gold=Color3.fromRGB(245,193,85)}
local function scaled(t,min,max)
    t.TextScaled=true;local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=min;limit.MaxTextSize=max;limit.Parent=t;return t
end
local function centered(t) t.TextXAlignment=Enum.TextXAlignment.Center;return t end
local function stroke(o,c,w) local a=Instance.new("UIStroke");a.Color=c;a.Thickness=w or 1;a.Parent=o end
local function found(index) return state~=nil and state.foundParts~=nil and state.foundParts[index]==true end
local function cardView(card,index,unlocked,count)
    for _,child in card:GetChildren() do if not child:IsA("UICorner") and not child:IsA("UIStroke") then child:Destroy() end end
    local d=C.parts[index];local tier=C.tiers[d.tier];card.BackgroundColor3=if unlocked then bookColors.paper2 else Color3.fromRGB(188,174,147)
    local preview=Instance.new("ViewportFrame");preview.Name="ObjectImage";preview.Position=UDim2.new(.025,0,.07,0);preview.Size=UDim2.new(.43,0,.86,0)
    preview.BackgroundColor3=if unlocked then Color3.fromRGB(45,48,56) else Color3.fromRGB(169,156,135);preview.BorderSizePixel=0;preview.Ambient=if unlocked then Color3.fromRGB(180,196,209) else Color3.new()
    preview.LightColor=if unlocked then Color3.new(1,1,1) else Color3.new();preview.LightDirection=Vector3.new(-1,-2,-1);preview.Parent=card;rounded(preview,6)
    local camera=Instance.new("Camera");camera.FieldOfView=38;camera.Parent=preview;preview.CurrentCamera=camera
    local model=Visual.buildPart(index,Vector3.zero);model.Parent=preview
    local cf,extent=model:GetBoundingBox();local dist=math.max(extent.X,extent.Y,extent.Z)*2.6
    camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.6,.3,-1).Unit*dist,cf.Position)
    if not unlocked then
        for _,part in model:GetDescendants() do
            if part:IsA("BasePart") then part.Color=Color3.new();part.Material=Enum.Material.SmoothPlastic;part.Reflectance=0
                if part:IsA("MeshPart") then part.TextureID="" end
            elseif part:IsA("SurfaceAppearance") or part:IsA("PointLight") then part:Destroy() end
        end
    end
    local x=.48;local width=.49
    scaled(label(card,"Number",string.format("#%02d",index),UDim2.fromScale(x,.03),UDim2.fromScale(width,.18),12,bookColors.ink,true),8,12)
    local name=if unlocked then d.name else "Objeto no encontrado"
    scaled(label(card,"ObjectName",name,UDim2.fromScale(x,.20),UDim2.fromScale(width,.31),16,bookColors.ink,true),9,16)
    if unlocked then
        local rarity=frame(card,"RarityTag",UDim2.fromScale(x,.54),UDim2.fromScale(width,.18),bookColors.dark)
        centered(scaled(label(rarity,"Rarity",tier.name,UDim2.fromScale(.02,0),UDim2.fromScale(.96,1),12,tier.color,true),8,12))
        scaled(label(card,"Rate","+"..formatNumber(d.rate).." M/s  |  "..formatNumber(d.price).." M",UDim2.fromScale(x,.73),UDim2.fromScale(width,.23),15,Color3.fromRGB(15,89,50),true),8,15)
        card:SetAttribute("Discovered",true);card:SetAttribute("OwnedCount",count)
    else
        local locked=label(card,"HiddenDetails","???  |  ??? M/s",UDim2.fromScale(x,.55),UDim2.fromScale(width,.31),13,bookColors.dark,true);scaled(locked,8,13)
        card:SetAttribute("Discovered",false);card:SetAttribute("OwnedCount",0)
    end
end
local function redrawCatalog()
    if mode~="catalog" or not pageProgress then return end
    local count=0;for i=1,#C.parts do if found(i) then count+=1 end end
    pageProgress.Text=count.." / "..#C.parts.." descubiertos"
    local tier=C.tiers[catalogPage];local chance=marketData and marketData.odds[catalogPage] or tier.weight/100
    local remaining=marketData and marketData.remaining[catalogPage] or tier.guarantee
    pageOdds.Text=string.format("Tirada %.3f%%  |  %s",chance*100,if catalogPage==1 then "normal" else string.format("Garantia %02d:%02d",math.floor(remaining/60),remaining%60))
    local counts={};if state then for _,u in state.units do counts[u.part]=(counts[u.part] or 0)+1 end end
    for index,card in catalogCards do
        local unlocked=found(index);local owned=counts[index] or 0
        if card:GetAttribute("Discovered")~=unlocked or card:GetAttribute("OwnedCount")~=(if unlocked then owned else 0) then cardView(card,index,unlocked,owned) end
    end
end
local function openCatalog()
    mode="catalog";reveal();title.Text="Libro de descubrimientos";clear();catalogCards={}
    local tier=C.tiers[catalogPage]
    local book=frame(body,"CollectionBook",UDim2.fromScale(0,0),UDim2.fromScale(1,1),bookColors.cover);stroke(book,bookColors.gold,2)
    local top=label(book,"TierTitle",tier.name,UDim2.fromScale(.03,.015),UDim2.fromScale(.53,.08),18,tier.color,true);scaled(top,10,21)
    pageProgress=label(book,"Progress","",UDim2.fromScale(.57,.015),UDim2.fromScale(.40,.08),14,bookColors.gold,true);pageProgress.TextXAlignment=Enum.TextXAlignment.Right;scaled(pageProgress,10,15)
    pageOdds=centered(scaled(label(book,"Odds","",UDim2.fromScale(.03,.10),UDim2.fromScale(.94,.07),12,colors.white,false),8,13))
    for side=1,2 do
        local page=frame(book,if side==1 then "LeftPage" else "RightPage",UDim2.new(if side==1 then .017 else .51,0,.18,0),UDim2.fromScale(.473,.68),bookColors.paper)
        stroke(page,Color3.fromRGB(148,119,75))
        local line=frame(page,"PageEdge",UDim2.new(if side==1 then .965 else .025,0,.05,0),UDim2.fromScale(.009,.90),bookColors.paper2);line.BorderSizePixel=0
        for row=1,2 do
            local i=(catalogPage-1)*4+(side-1)*2+row
            local card=frame(page,"Part"..i,UDim2.fromScale(.045,.045+(row-1)*.46),UDim2.fromScale(.91,.435),bookColors.paper2);stroke(card,Color3.fromRGB(169,143,101));catalogCards[i]=card
        end
        local pageNum=centered(scaled(label(page,"PageNumber",tostring((catalogPage-1)*2+side),UDim2.fromScale(0,.94),UDim2.fromScale(1,.06),10,bookColors.ink,true),7,10))
    end
    local function change(delta)
        local nextPage=math.clamp(catalogPage+delta,1,#C.tiers)
        if nextPage~=catalogPage then catalogPage=nextPage;openCatalog() end
    end
    local prev=button(book,"PreviousPage","< Anterior",UDim2.fromScale(.025,.885),UDim2.fromScale(.28,.095),if catalogPage>1 then bookColors.gold else colors.muted,function() change(-1) end)
    local nextBtn=button(book,"NextPage","Siguiente >",UDim2.fromScale(.695,.885),UDim2.fromScale(.28,.095),if catalogPage<#C.tiers then bookColors.gold else colors.muted,function() change(1) end)
    scaled(prev,9,15);scaled(nextBtn,9,15)
    centered(scaled(label(book,"Spread",catalogPage.." / "..#C.tiers,UDim2.fromScale(.33,.885),UDim2.fromScale(.34,.095),13,bookColors.gold,true),9,14))
    redrawCatalog()
end

local Themes=require(shared:WaitForChild("LabThemes"))
local themeButtons={}
local passOffer=nil;local passLoading=false
local function loadPass()
    if Progress.goldPassId<=0 or passLoading or RunService:IsStudio() then return end
    passLoading=true
    task.spawn(function()
        local ok,info=pcall(function() return Marketplace:GetProductInfo(Progress.goldPassId,Enum.InfoType.GamePass) end)
        if ok and info.IsForSale==true and type(info.PriceInRobux)=="number" then passOffer=info.PriceInRobux else passOffer=nil end
        passLoading=false
    end)
end
local function refreshThemes()
    if mode~="themes" or not state then return end
    for id,b in themeButtons do
        local unlocked=Themes.canEquip(id,state.contractsDone,state.goldOwned)
        local eq=state.theme==id;local sale=id=="dorada" and passOffer~=nil and not unlocked
        b.Text=if eq then "EQUIPADO" elseif unlocked then "EQUIPAR" elseif sale then tostring(passOffer).." ROBUX" elseif id=="dorada" then "FUERA DE VENTA" else "BLOQUEADO"
        b.Active=(unlocked and not eq) or sale;b.AutoButtonColor=b.Active;b.BackgroundColor3=if eq then colors.teal elseif sale then colors.orange elseif unlocked then colors.lime else colors.muted
    end
end
local function openThemes()
    if not state then return end
    mode="themes";reveal();title.Text="Tienda de laboratorios";clear();themeButtons={};loadPass()
    local view=Instance.new("ViewportFrame")
    view.Name="LabPreview";view.Size=UDim2.fromScale(.635,.63);view.Position=UDim2.fromScale(.36,0)
    view.BackgroundColor3=Color3.fromRGB(35,48,71);view.Ambient=Color3.fromRGB(185,192,215)
    view.LightColor=Color3.fromRGB(255,246,228);view.LightDirection=Vector3.new(-1,-1,.4)
    view.Parent=body;rounded(view)
    local camera=Instance.new("Camera");camera.Parent=view;view.CurrentCamera=camera
    camera.FieldOfView=34
    local lab={model=view}
    Themes.entrance(lab,-1,Vector3.new(-23,0,0))
    local plinth=Instance.new("Part");plinth.Size=Vector3.new(11,1,33);plinth.Position=Vector3.new(0,.43,0)
    plinth.Anchored=true;plinth.Parent=view
    plinth.TopSurface=Enum.SurfaceType.Smooth
    local angle=18
    local function orbit(delta)
        angle=math.clamp(angle+delta,-66,66)
        local target=Vector3.new(0,8,0)
        local ratio=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
        local distance=math.max(42,64/math.max(.35,ratio))+math.abs(math.sin(math.rad(angle)))*9
        camera.CFrame=CFrame.lookAt(target+Vector3.new(math.cos(math.rad(angle)),.18,math.sin(math.rad(angle)))*distance,target)
    end
    view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() orbit(0) end)
    local pos=UDim2.fromScale
    local function control(name,txt,x,y,w,h,color,fn)
        return scaled(button(body,name,txt,pos(x,y),pos(w,h),color,fn),8,16)
    end
    control("Left","<",.36,.65,.10,.13,colors.teal,function() orbit(-24) end)
    control("Right",">",.895,.65,.10,.13,colors.teal,function() orbit(24) end)
    local heading=centered(scaled(label(body,"Selected","",pos(.465,.65),pos(.425,.13),18,colors.white,true),9,20))
    local info=centered(scaled(label(body,"Requirement","",pos(.36,.80),pos(.32,.19),14,colors.white,true),8,15))
    local selected=state.theme
    local equip=control("Equip","",.7,.82,.295,.16,colors.muted,function()
        local id=selected
        if state and id~=state.theme and Themes.canEquip(id,state.contractsDone,state.goldOwned) then
            action:FireServer("equipTheme",id)
        elseif id=="dorada" and not state.goldOwned and Progress.goldPassId>0 and passOffer and not RunService:IsStudio() then
            local ok=pcall(function() Marketplace:PromptGamePassPurchase(player,Progress.goldPassId) end)
            if not ok then message("Compra no disponible") end
        end
    end)
    local tabs={}
    local function preview(id)
        selected=id
        local t=Themes.themes[id]
        Themes.finishEntrance(lab,id)
        heading.Text=t.name;heading.TextColor3=t.accent;info.Text=t.description
        plinth.Color=t.floor;view.BackgroundColor3=t.wall:Lerp(Color3.fromRGB(40,56,86),.65)
        for key,b in tabs do b.Text=if key==id then ">  "..Themes.themes[key].name else Themes.themes[key].name end
        themeButtons={[id]=equip};refreshThemes();orbit(0)
    end
    for i,id in Themes.order do
        local t=Themes.themes[id]
        tabs[id]=control("Theme_"..id,t.name,.005,(i-1)*.2,.33,.175,t.accent,function() preview(id) end)
    end
    control("GardenStore","Visitar a Brote",.005,.82,.33,.16,colors.orange,function()
        action:FireServer("portal","stand");close()
    end)
    preview(selected)
end

local reactorStatus,reactorOdds,reactorVotes=nil,nil,{}
local function countdown(n) return string.format("%02d:%02d",math.floor(n/60),n%60) end
local function drawEvent()
    local e=marketData and marketData.event
    if not e then return end
    local spec=Progress.events[if e.live then e.id else e.nextId]
    local timer=hud.EventTimer
    timer.Text=(if e.live then "● " else "")..spec.short.."  "..countdown(e.remaining)
    timer.BackgroundColor3=spec.color
    if mode~="events" or not state then return end
    body.Clock.Text=(if e.live then "EN CURSO  •  " else "SIGUIENTE  •  ")..spec.name.."   "..countdown(e.remaining)
    body.Clock.TextColor3=spec.color
    body.Rules.Text=string.format("Cosecha +%d   •   Acierto con alimento +%d   •   Completar receta +%d extra",spec.harvest,spec.hit,spec.recipe)
    local mine=0
    for _,r in e.rows do if r.uid==player.UserId then mine=r.score end end
    body.Prize.Text="5 pts   +200 M     /     12 pts   +400 M y "..spec.skin
    body.Board.Title.Text=(if e.live then "Servidor" else "Último evento").."   •   Tú: "..mine.." pts"
    for i=1,8 do
        local r=e.rows[i]
        local row=body.Board["Rank"..i]
        row.Text=if r then i..".   "..r.name.."    ·    "..r.score.." pts" elseif i==1 then "Aún sin participantes" else ""
        row.TextColor3=if r and r.uid==player.UserId then colors.lime else colors.white
    end
    for i,v in Progress.events do
        local b=body["Skin"..i]
        local owned=state.skins[i]
        b.Text=v.skin..(if state.skin==i then "   •   Quitar" elseif owned then "   •   Equipar" else "   •   12 pts")
        b.Active=owned;b.AutoButtonColor=owned;b.BackgroundColor3=if owned then v.color else colors.muted
    end
end
local function openEvents()
    mode="events";reveal();title.Text="Eventos de fábrica";clear()
    local pos=UDim2.fromScale
    local function line(parent,name,text,y,h,color)
        return centered(scaled(label(parent,name,text,pos(.015,y),pos(.97,h),16,color,true),7,16))
    end
    line(body,"Clock","Sincronizando...",0,.115,colors.teal)
    line(body,"Rules","",.115,.09,colors.white)
    line(body,"Prize","",.21,.095,colors.lime)
    local board=frame(body,"Board",pos(.01,.33),pos(.48,.66),colors.panel)
    line(board,"Title","Servidor",.01,.14,colors.teal)
    for i=1,8 do line(board,"Rank"..i,"",.15+(i-1)*.104,.102,colors.white) end
    local locker=frame(body,"Locker",pos(.51,.33),pos(.48,.66),colors.panel)
    line(locker,"Title","Mutaciones de evento",.005,.15,colors.orange)
    for i,spec in Progress.events do
        scaled(button(body,"Skin"..i,spec.skin,pos(.53,.44+(i-1)*.145),pos(.44,.123),colors.muted,function()
            if state and state.skins[i] then action:FireServer("eventSkin",if state.skin==i then 0 else i) end
        end),8,15)
    end
    line(locker,"Tip","Solo visuales · Premios automáticos",.84,.14,colors.muted)
    drawEvent()
end
coins.Size=UDim2.new(.46,-12,0,34);scaled(coins,9,26)
scaled(button(hud,"EventTimer","Eventos",UDim2.new(.47,0,0,27),UDim2.new(.51,-3,0,34),colors.teal,openEvents),8,14)
local function redrawReactor()
    if mode~="reactor" or not marketData or not marketData.reactor then return end
    local r=marketData.reactor
    reactorStatus.Text=string.format("%d puntos comunitarios  |  %s",r.points,if r.boost>1 then "x"..r.boost.." activo "..countdown(r.remaining) elseif r.cooldown>0 then "Enfriamiento "..countdown(r.cooldown) else "Listo para votar")
    local rare=0;for i=3,7 do rare+=marketData.odds[i] end
    reactorOdds.Text=string.format("Tirada actual: %.2f%% rara o superior. El multiplicador cambia los pesos, no garantiza premios ni altera los relojes.",rare*100)
    for i,cost in {12,24,40} do
        local b=reactorVotes[i];b.Text=string.format("x%d   |   %d puntos   |   %d/%d votos",i+1,cost,r.counts[i],r.majority)
        local ready=r.points>=cost and r.boost==1 and r.cooldown==0;b.BackgroundColor3=if ready then colors.lime else colors.muted;b.Active=ready;b.AutoButtonColor=ready
    end
end
local function openReactor()
    mode="reactor";reveal();title.Text="Reactor comunitario";clear();reactorVotes={}
    reactorStatus=label(body,"ReactorStatus","Esperando al servidor...",UDim2.fromScale(0,0),UDim2.fromScale(1,.17),19,colors.lime,true)
    label(body,"Earn","+1 por contrato completado; +2 por descubrir una receta por primera vez. Gratis para todos.",UDim2.fromScale(0,.17),UDim2.fromScale(1,.16),15,colors.white,true)
    for i=1,3 do local boost=i+1;reactorVotes[i]=button(body,"Vote"..boost,"x"..boost,UDim2.fromScale(0,.34+(i-1)*.15),UDim2.fromScale(1,.13),colors.muted,function()
        if marketData and marketData.reactor then local r=marketData.reactor;if r.boost==1 and r.cooldown==0 and r.points>=({12,24,40})[i] then action:FireServer("reactorVote",boost) end end
    end) end
    reactorOdds=label(body,"ReactorOdds","",UDim2.fromScale(0,.81),UDim2.fromScale(1,.19),13,colors.muted,false)
    redrawReactor()
end
-- Operational console: industrial cards, warm hazard accents and native vector-like glyphs.
local upgradeCards={};local dailyCards={};local rewardStatus,claimDaily,communityClaim=nil,nil,nil
local listSignature=""
local function openPanel(kind,name)
    mode=kind;reveal();title.Text=name;clear();listSignature=""
end
local function enabled(b,on)
    b.Active=on;b.AutoButtonColor=on;b.BackgroundColor3=if on then colors.lime else colors.muted
end
local function refreshUpgrades()
    if mode~="upgrades" or not state then return end
    for id,r in upgradeCards do
        local level=Progress.level(state,id);local cost=Progress.cost(state,id)
        r.level.Text="Nivel "..level.." / "..#Progress.upgrades[id].costs
        for k,f in r.bars do f.BackgroundColor3=if k<=level then colors.teal else colors.bg end
        r.buy.Text=if cost then formatNumber(cost).." M" else "MAXIMO"
        enabled(r.buy,cost~=nil and state.coins>=cost)
    end
end
local function openEvolution()
    if not state then return end
    openPanel("evolution","Evolución científica")
    local level=state.prestige or 0
    local current=Progress.rank(state)
    local nextRank=Progress.ranks[level+1]
    local card=frame(body,"Research",UDim2.fromScale(.01,.015),UDim2.fromScale(.98,.35),colors.panel)
    centered(scaled(label(card,"Rank","RANGO "..level.."   ·   "..current.name.."   +"..current.bonus.."%",UDim2.fromScale(.03,.03),UDim2.fromScale(.94,.3),16,colors.teal,true),10,18))
    centered(scaled(label(card,"Next",if nextRank then nextRank.name.."   +"..nextRank.bonus.."% de producción" else "Rango máximo",UDim2.fromScale(.03,.35),UDim2.fromScale(.94,.55),26,colors.lime,true),12,28))
    if not nextRank then return end
    local count=state.contractsDone-state.cycleStart
    local ready=count>=nextRank.contracts and state.coins>=nextRank.cost
    local line=count.."/"..nextRank.contracts.." contratos   ·   "..formatNumber(state.coins).." / "..formatNumber(nextRank.cost).." M"
    centered(scaled(label(body,"Requirements",line,UDim2.fromScale(.02,.38),UDim2.fromScale(.96,.10),17,colors.white,true),9,18))
    local track=frame(body,"Progress",UDim2.fromScale(.06,.49),UDim2.fromScale(.88,.025),colors.panel)
    frame(track,"Fill",UDim2.new(),UDim2.fromScale(math.min(1,count/nextRank.contracts,state.coins/nextRank.cost),1),colors.teal)
    local info=label(body,"Rules","Solo se reinicia el contador del rango. Conservas piezas, mutante, mejoras, estilos, banco y contratos históricos.",UDim2.fromScale(.035,.54),UDim2.fromScale(.93,.21),15,colors.white,true)
    centered(scaled(info,9,16))
    local armed=false
    local confirm
    confirm=button(body,"Confirm",if ready then "EVOLUCIONAR" else "FALTAN REQUISITOS",UDim2.fromScale(.02,.79),UDim2.fromScale(.6,.18),if ready then colors.lime else colors.muted,function()
        if not ready or state.prestige~=level then return end
        if not armed then
            armed=true;confirm.Text="CONFIRMAR  −"..formatNumber(nextRank.cost).." M";confirm.BackgroundColor3=colors.orange
            info.Text="Te quedarán "..formatNumber(state.coins-nextRank.cost).." M. El contador del rango volverá a cero. El resto se conserva."
        else
            armed=false;action:FireServer("evolve",level+1);close()
        end
    end)
    scaled(confirm,9,17);confirm.Active=ready
    scaled(button(body,"Cancel","CANCELAR",UDim2.fromScale(.65,.79),UDim2.fromScale(.33,.18),colors.teal,close),9,16)
end
local function openUpgrades()
    if not state then return end
    openPanel("upgrades","Taller de mejoras");upgradeCards={}
    scaled(button(body,"Evolution","EVOLUCIÓN   ·   "..Progress.rank(state).name.."  +"..Progress.rank(state).bonus.."%   ›",UDim2.fromScale(.02,0),UDim2.fromScale(.96,.12),colors.orange,openEvolution),10,18)
    for i,id in Progress.upgradeOrder do
        local d=Progress.upgrades[id]
        local row=frame(body,"Upgrade_"..id,UDim2.fromScale(.02,.14+(i-1)*.28),UDim2.fromScale(.96,.25),colors.panel);stroke(row,Color3.fromRGB(66,102,113))
        local edge=frame(row,"Accent",UDim2.fromScale(0,0),UDim2.fromScale(.015,1),colors.teal)
        local glyph=frame(row,"Module",UDim2.fromScale(.035,.17),UDim2.fromScale(.13,.66),colors.bg)
        centered(scaled(label(glyph,"Symbol",({"%","+","[]"})[i],UDim2.fromScale(0,0),UDim2.fromScale(1,1),26,colors.teal,true),15,32))
        scaled(label(row,"Name",d.name,UDim2.fromScale(.19,.04),UDim2.fromScale(.51,.28),20,colors.white,true),12,20)
        scaled(label(row,"Effect",d.description,UDim2.fromScale(.19,.34),UDim2.fromScale(.51,.24),13,colors.muted),9,14)
        local level=scaled(label(row,"Level","",UDim2.fromScale(.19,.61),UDim2.fromScale(.22,.32),12,colors.lime,true),8,12)
        local bars={};for k=1,#d.costs do bars[k]=frame(row,"Level"..k,UDim2.fromScale(.42+(k-1)*.06,.72),UDim2.fromScale(.052,.13),colors.bg) end
        local buy=button(row,"Upgrade","",UDim2.fromScale(.73,.22),UDim2.fromScale(.24,.56),colors.lime,function()
            local cost=state and Progress.cost(state,id);if cost and state.coins>=cost then action:FireServer("buyUpgrade",id) end
        end);scaled(buy,9,16)
        upgradeCards[id]={level=level,bars=bars,buy=buy}
    end
    refreshUpgrades()
end
local function refreshRewards()
    if mode~="rewards" or not state then return end
    for key,spec in Progress.missions do
        local n=state.missions[key].count
        local text=if key=="daily" then "Diaria · cosechas" else "Semanal · recetas"
        body[key].Text=text.."  "..n.."/"..spec.goal.."   +"..spec.reward.." M"..(if n==spec.goal then " ✓" else "")
    end
    local nextDay=state.dailyNext
    for i,r in dailyCards do
        local done=(i<nextDay) or (nextDay==1 and state.dailyCount>0 and not state.dailyReady)
        local ready=i==nextDay and state.dailyReady
        r.status.Text=if done then "RECIBIDA" elseif ready then "DISPONIBLE" else "PENDIENTE"
        r.status.TextColor3=if ready then colors.lime elseif done then colors.teal else colors.muted
        r.card.BackgroundColor3=if ready then Color3.fromRGB(43,76,61) elseif i==7 then Color3.fromRGB(75,56,35) else colors.panel
    end
    rewardStatus.Text=if state.dailyReady then "Tu siguiente recompensa esta lista." else "Siguiente recompensa al cambiar el dia (UTC)."
    claimDaily.Text=if state.dailyReady then "RECLAMAR +"..formatNumber(Progress.daily[nextDay]).." M" else "RECLAMADA HOY"
    enabled(claimDaily,state.dailyReady)
    communityClaim.Text=if state.communityClaimed then "RECIBIDA" elseif Progress.groupId<=0 then "PROXIMAMENTE" else "VERIFICAR Y RECLAMAR"
    enabled(communityClaim,not state.communityClaimed and Progress.groupId>0)
end
local function openRewards()
    if not state then return end
    openPanel("rewards","Registro de suministros");dailyCards={}
    for i,key in {"daily","weekly"} do
        centered(scaled(label(body,key,"",UDim2.fromScale(.01+(i-1)*.5,0),UDim2.fromScale(.48,.085),14,if i==1 then colors.lime else colors.orange,true),7,15))
    end
    for i,amount in Progress.daily do
        local x=if i==7 then .74 else .02+((i-1)%3)*.24
        local y=if i==7 then .10 else .10+math.floor((i-1)/3)*.205
        local card=frame(body,"Day"..i,UDim2.fromScale(x,y),UDim2.fromScale(if i==7 then .24 else .22,if i==7 then .40 else .19),colors.panel)
        stroke(card,if i==7 then colors.orange else Color3.fromRGB(71,95,106),1.5)
        centered(scaled(label(card,"Day","DIA "..i,UDim2.fromScale(.04,.03),UDim2.fromScale(.92,.22),14,if i==7 then colors.orange else colors.teal,true),8,15))
        centered(scaled(label(card,"Reward","+"..formatNumber(amount).." M",UDim2.fromScale(.03,.27),UDim2.fromScale(.94,.45),22,colors.white,true),10,24))
        local status=centered(scaled(label(card,"Status","",UDim2.fromScale(.025,.73),UDim2.fromScale(.95,.25),11,colors.muted,true),7,12))
        dailyCards[i]={card=card,status=status}
    end
    rewardStatus=scaled(label(body,"DailyStatus","",UDim2.fromScale(.02,.515),UDim2.fromScale(.55,.10),13,colors.muted,true),9,14)
    claimDaily=button(body,"ClaimDaily","",UDim2.fromScale(.59,.52),UDim2.fromScale(.39,.10),colors.lime,function() if state and state.dailyReady then action:FireServer("claimDaily") end end);scaled(claimDaily,9,14)
    local community=frame(body,"Community",UDim2.fromScale(.02,.65),UDim2.fromScale(.96,.33),Color3.fromRGB(36,63,77));stroke(community,colors.teal)
    scaled(label(community,"Name","COMUNIDAD DE LA FABRICA",UDim2.fromScale(.03,.03),UDim2.fromScale(.94,.25),17,colors.teal,true),10,17)
    scaled(label(community,"Reward","+"..Progress.communityReward.." M | Una vez por cuenta",UDim2.fromScale(.03,.28),UDim2.fromScale(.55,.31),14,colors.white,true),8,14)
    local join=button(community,"Join",if Progress.groupId>0 then "UNIRME" else "SIN GRUPO",UDim2.fromScale(.03,.63),UDim2.fromScale(.39,.29),colors.orange,function()
        if Progress.groupId<=0 then return end
        task.spawn(function()
            local ok,result=pcall(function() return GroupService:PromptJoinAsync(Progress.groupId) end)
            if ok then message("Verifica tu membresia para reclamar") else message("No se pudo abrir la comunidad") end
        end)
    end);scaled(join,8,13);join.Active=Progress.groupId>0;join.AutoButtonColor=join.Active;if not join.Active then join.BackgroundColor3=colors.muted end
    communityClaim=button(community,"Claim","",UDim2.fromScale(.45,.63),UDim2.fromScale(.52,.29),colors.muted,function()
        if state and not state.communityClaimed and Progress.groupId>0 then action:FireServer("claimCommunity") end
    end);scaled(communityClaim,8,13);refreshRewards()
end
local function scroller(parent,pos,size)
    local f=Instance.new("ScrollingFrame");f.Position=pos;f.Size=size;f.BackgroundTransparency=1;f.BorderSizePixel=0;f.ScrollBarThickness=5;f.AutomaticCanvasSize=Enum.AutomaticSize.Y;f.CanvasSize=UDim2.new();f.Parent=parent
    local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=f
    return f
end
local inventoryList,rankList,inventoryHeader=nil,nil,nil
local function refreshInventory()
    if mode~="inventory" or not state then return end
    local keys={};for _,u in state.units do keys[#keys+1]=u.id..":"..u.status end;local sig=table.concat(keys,"|")
    inventoryHeader.Text=#state.units.."/"..state.capacity.." piezas  ·  "..state.pending.." en tránsito  ·  Galería "..(if state.contractsDone>=6 then "abierta" else state.contractsDone.."/6 contratos")
    if listSignature==sig then return end;listSignature=sig
    for _,child in inventoryList:GetChildren() do if child:IsA("Frame") then child:Destroy() end end
    for i,u in state.units do
        local d=C.parts[u.part];local t=C.tiers[d.tier]
        local r=frame(inventoryList,"Unit"..i,UDim2.new(),UDim2.new(1,-7,0,49),colors.panel);r.LayoutOrder=i
        frame(r,"Rarity",UDim2.fromScale(0,0),UDim2.fromScale(.015,1),t.color)
        scaled(label(r,"Part","#"..d.index.." "..d.name,UDim2.fromScale(.035,.05),UDim2.fromScale(.58,.48),15,t.color,true),10,16)
        scaled(label(r,"Type",t.name.."  |  +"..d.rate.." M/s",UDim2.fromScale(.035,.55),UDim2.fromScale(.60,.42),11,colors.muted),8,12)
        local status=if u.status=="pending" then "SIN DEPOSITAR" elseif u.status=="installed" then "INSTALADA" else "PROTEGIDA"
        centered(scaled(label(r,"Status",status,UDim2.fromScale(.65,.10),UDim2.fromScale(.33,.80),12,if u.status=="pending" then colors.orange else colors.lime,true),8,13))
    end
end
local openInventory
local function openAlbum(page)
    local hybrid=page==2
    if not state then return end
    openPanel("album","Colección de mutantes")
    local pos=UDim2.fromScale
    local count=0
    for _ in state.album do count+=1 end
    for i,id in Progress.formOrder do
        if (i>3)~=hybrid then continue end
        local form=Progress.forms[id]
        local entry=state.album[id]
        local card=frame(body,"Card"..i,pos(if hybrid then .01+(i-4)*.5 else .005+(i-1)*.333,0),pos(if hybrid then .48 else .322,.8),colors.panel)
        local function line(name,txt,y,h,tint)
            centered(scaled(label(card,name,txt,pos(.025,y),pos(.95,h),15,tint,true),7,16))
        end
        line("Name",(if hybrid and not entry then "Híbrido secreto" else id)..(if entry then "  •  Nv. "..entry.level else ""),.02,.11,form.color)
        local view=Instance.new("ViewportFrame");view.Size=pos(.91,.405);view.Position=pos(.045,.15)
        view.BackgroundColor3=Color3.fromRGB(13,25,44);view.Ambient=Color3.fromRGB(199,211,230);view.Parent=card;rounded(view)
        if entry then
            local model=Visual.build(entry.parts,id,Vector3.zero,entry.level);model.Parent=view
            local cf,size=model:GetBoundingBox()
            local camera=Instance.new("Camera");camera.FieldOfView=39;camera.Parent=view;view.CurrentCamera=camera
            local function fit()
                local aspect=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
                local distance=math.max(size.Y,(size.X+.45*size.Z)/math.max(.15,aspect))*1.62+size.Z*.35
                camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.42,.22,-1).Unit*distance,cf.Position)
            end
            view:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);fit()
        else
            centered(scaled(label(view,"Unknown","?",pos(0,0),pos(1,1),60,colors.muted,true),12,60))
        end
        line("Trait",if entry then form.trait..(if state.mutation==id then "  •  Activo" else "") else "Sin descubrir",.56,.095,colors.white)
        local available=state.hasCreature and Progress.available(state,id)
        local hint=if entry or not hybrid then form.hint else form.clue
        if hybrid and not available then
            hint=table.concat(form.parents," + ").." + semilla "..Progress.crops[form.crop].name
        end
        line("Hint",if available or hybrid then hint elseif not state.hasCreature then "Ensambla primero" else "Descubre Inferno",.665,.105,form.color)
        local current=state.targetForm==id
        local b=scaled(button(card,"Track",if not available then "Bloqueada" elseif current then "En curso "..state.recipe.."/3" else "Usar receta",pos(.05,.79),pos(.9,.18),if available then form.color else colors.muted,function()
            if available and not current then action:FireServer("targetForm",id);close() end
        end),7,14)
        b.Active=available and not current
    end
    scaled(button(body,"Back","Volver a piezas",pos(.005,.84),pos(.308,.15),colors.teal,openInventory),8,15)
    scaled(button(body,"AlbumPage",if hybrid then "Formas" else "Híbridos",pos(.33,.84),pos(.22,.15),colors.teal,function()
        openAlbum(if hybrid then 1 else 2)
    end),8,15)
    local tip=if state.recipe>0 then "Cambiar receta reinicia el progreso "..state.recipe.."/3." else "Nivel 2 +5%  |  Nivel 3 +10%"
    centered(scaled(label(body,"Tip",count.."/5  •  "..tip,pos(.56,.825),pos(.43,.17),14,colors.white,true),8,14))
end
openInventory=function()
    openPanel("inventory","Archivo de piezas")
    inventoryHeader=scaled(label(body,"Summary","Cargando",UDim2.fromScale(.02,0),UDim2.fromScale(.62,.12),15,colors.teal,true),8,15)
    scaled(button(body,"Mutants","Mutantes  >",UDim2.fromScale(.66,0),UDim2.fromScale(.32,.125),colors.lime,openAlbum),8,15)
    inventoryList=scroller(body,UDim2.fromScale(.02,.13),UDim2.fromScale(.96,.85));refreshInventory()
end
local function refreshRanks()
    if mode~="ranks" or not rankList then return end
    local rows={};for _,p in Players:GetPlayers() do local st=p:FindFirstChild("leaderstats")
        if st and st:FindFirstChild("Produccion") and st:FindFirstChild("Rareza") then rows[#rows+1]={name=p.Name,uid=p.UserId,rate=st.Produccion.Value,coins=st.Mutacoins.Value,found=st.Hallazgos.Value,rarity=st.Rareza.Value} end
    end
    table.sort(rows,function(a,b) if a.rate==b.rate then return a.uid<b.uid end;return a.rate>b.rate end)
    local keys={};for _,r in rows do keys[#keys+1]=r.uid..":"..r.rate..":"..r.coins..":"..r.found..":"..r.rarity end
    local sig=table.concat(keys,"|");if sig==listSignature then return end;listSignature=sig
    for _,child in rankList:GetChildren() do if child:IsA("Frame") then child:Destroy() end end
    for i,r in rows do
        local line=frame(rankList,"Rank"..i,UDim2.new(),UDim2.new(1,-7,0,49),if r.uid==player.UserId then Color3.fromRGB(37,76,76) else colors.panel);line.LayoutOrder=i
        local vals={i..". "..r.name,tostring(r.rate),formatNumber(r.coins),tostring(r.found).."/28",(C.tiers[r.rarity] and C.tiers[r.rarity].name or "-")}
        local widths={.31,.17,.20,.12,.20};local x=.015
        for k,v in vals do scaled(label(line,"Stat"..k,v,UDim2.fromScale(x,.06),UDim2.fromScale(widths[k]-.015,.88),13,if k==5 and C.tiers[r.rarity] then C.tiers[r.rarity].color else colors.white,true),8,14);x+=widths[k] end
    end
end
local function renderGlobal(data)
    if mode~="worldTop" then return end
    clear()
    local list=scroller(body,UDim2.fromScale(.01,.15),UDim2.fromScale(.98,.83))
    local msg=data.message
    if #data.rows==0 and msg=="" then msg="Aún no hay contratos registrados" end
    if msg~="" then scaled(label(list,"Status",msg,UDim2.new(),UDim2.new(1,-8,0,55),16,colors.muted,true),10,16) end
    for i,row in data.rows do
        local t=label(list,"Player",i..".   "..row.name.."    ·    "..formatNumber(row.total).." contratos",UDim2.new(),UDim2.new(1,-10,0,44),17,if i==1 then colors.orange else colors.white,true)
        t.LayoutOrder=i;scaled(t,10,17)
    end
end
local function openRanks()
    openPanel("ranks","Clasificacion | Este servidor")
    scaled(button(body,"WorldTop","TOP GLOBAL   ·   CONTRATOS",UDim2.fromScale(.02,0),UDim2.fromScale(.96,.14),colors.orange,function()
        openPanel("worldTop","Top global de contratos")
        renderGlobal({rows={},message="Consultando clasificación…"})
        action:FireServer("worldTop")
    end),10,16)
    local h=frame(body,"Columns",UDim2.fromScale(.02,.16),UDim2.fromScale(.96,.11),colors.panel)
    local x=.015;local widths={.31,.17,.20,.12,.20}
    for k,v in {"PERSONAS","M/s","MUTACOINS","LIBRO","RAREZA"} do
        scaled(label(h,"Heading"..k,v,UDim2.fromScale(x,0),UDim2.fromScale(widths[k]-.015,1),12,colors.teal,true),8,13);x+=widths[k]
    end
    rankList=scroller(body,UDim2.fromScale(.02,.29),UDim2.fromScale(.96,.69));refreshRanks()
end
local gardenRows={}
local function refreshGarden()
    if mode=="nursery" and state then
        body.Balance.Text="Semillas permanentes   •   "..formatNumber(state.coins).." M"
        for _,key in {"sol","luna"} do
            local b=body[key];local spec=Progress.crops[key]
            b.Text=if state.seeds[key] then "Plantada" else formatNumber(spec.price).." M"
            enabled(b,not state.seeds[key] and state.coins>=spec.price)
        end
        for i in Progress.gardenColors do
            local b=body["Color"..i]
            b.Text=if state.gardenColor==i then "✓ Activo" else ({"Menta","Rosa","Azul"})[i]
        end
        return
    end
    if mode~="gardenShop" or not state then return end
    local n=state.gardenTool
    local tool=Progress.gardenTools[n]
    body.Current.Text=tool.name.." · x2 "..tool.double.."%  /  x3 "..tool.triple.."%     |     "..formatNumber(state.coins).." M"
    local seeds=body.Seeds
    seeds.Text=if state.seedUses>0 then "Semillas · "..state.seedUses.." usos" else "Semillas · 350 M"
    enabled(seeds,state.seedUses==0 and state.coins>=Progress.seedPrice)
    body.Help.Text="Variantes: "..(10+(if state.rain then 10 else 0)+(if state.seedUses>0 then 10 else 0)).."% · Semillas +10 puntos durante 10 cosechas"
    for i,b in gardenRows do
        local t=Progress.gardenTools[i]
        local canBuy=i==n+1 and state.coins>=t.price
        enabled(b,canBuy)
        b.Text=if i==n then "EQUIPADA" elseif i<n then "OBTENIDA" elseif i>n+1 then "NIVEL "..(i-1).." PRIMERO" elseif canBuy then "COMPRAR" else "FALTAN "..formatNumber(t.price-state.coins).." M"
    end
end
local openGarden
local function openNursery()
    openPanel("nursery","Brote · Ampliar huerto")
    local pos=UDim2.fromScale
    scaled(label(body,"Balance","",pos(.02,0),pos(.66,.14),16,colors.lime,true),8,16)
    scaled(button(body,"Tools","Herramientas",pos(.7,0),pos(.28,.14),colors.teal,openGarden),8,15)
    for i,key in {"sol","luna"} do
        local crop=Progress.crops[key]
        local y=.18+(i-1)*.24
        local card=frame(body,"Seed"..i,pos(.02,y),pos(.64,.215),colors.panel)
        scaled(label(card,"Name","Semilla "..crop.name.."  •  "..crop.tier,pos(.05,.05),pos(.91,.47),18,crop.color,true),9,18)
        scaled(label(card,"Time","Nueva jardinera  |  Cosecha cada "..crop.seconds.." s",pos(.05,.52),pos(.91,.39),14,colors.white,true),8,14)
        scaled(button(body,key,"",pos(.7,y+.02),pos(.28,.17),colors.lime,function()
            if not state.seeds[key] then action:FireServer("buyTool",key) end
        end),8,16)
    end
    centered(scaled(label(body,"Light","Luces del huerto · Gratis",pos(.02,.68),pos(.96,.105),15,colors.white,true),8,15))
    for i,col in Progress.gardenColors do
        scaled(button(body,"Color"..i,"",pos(.02+(i-1)*.325,.81),pos(.31,.16),col,function()
            action:FireServer("buyTool",i,"color")
        end),8,15)
    end
    refreshGarden()
end
openGarden=function()
    if not state then return end
    openPanel("gardenShop","Brote · Cultivo")
    gardenRows={}
    scaled(button(body,"Nursery","Ampliar huerto",UDim2.fromScale(.69,0),UDim2.fromScale(.30,.115),colors.orange,openNursery),8,15)
    centered(scaled(label(body,"Current","",UDim2.fromScale(.01,0),UDim2.fromScale(.66,.12),16,colors.lime,true),9,16))
    for i,t in ipairs(Progress.gardenTools) do
        local f=frame(body,"Tool"..i,UDim2.fromScale(.01,.13+(i-1)*.182),UDim2.fromScale(.98,.167),colors.panel)
        local color=({colors.orange,colors.teal,Color3.fromRGB(208,166,255),colors.lime})[i]
        frame(f,"Stripe",UDim2.fromScale(.01,.1),UDim2.fromScale(.012,.8),color)
        scaled(label(f,"Tool",t.name.." · "..formatNumber(t.price).." M",UDim2.fromScale(.05,.05),UDim2.fromScale(.62,.46),17,color,true),9,18)
        scaled(label(f,"Odds","x1  "..(100-t.double-t.triple).."%     x2  "..t.double.."%     x3  "..t.triple.."%",UDim2.fromScale(.05,.51),UDim2.fromScale(.62,.4),14,colors.white,true),9,15)
        gardenRows[i]=scaled(button(f,"Buy","",UDim2.fromScale(.69,.18),UDim2.fromScale(.29,.64),colors.lime,function()
            if state.gardenTool+1==i and state.coins>=t.price then action:FireServer("buyTool",i) end
        end),8,14)
    end
    scaled(button(body,"Seeds","Semillas",UDim2.fromScale(.01,.87),UDim2.fromScale(.40,.125),colors.lime,function()
        if state.seedUses==0 and state.coins>=Progress.seedPrice then action:FireServer("buyTool","seeds") end
    end),8,15)
    scaled(label(body,"Help","",UDim2.fromScale(.44,.863),UDim2.fromScale(.55,.13),13,colors.muted,true),8,14)
    refreshGarden()
end
local function openPortal()
    openPanel("portal","Red de transporte")
    scaled(label(body,"Hint","Traslado gratuito. Deposita las piezas que transportas antes de viajar.",UDim2.fromScale(.02,0),UDim2.fromScale(.96,.15),14,colors.muted,true),10,15)
    for i,d in {{"lab","Mi laboratorio"},{"market","Banda de mi parcela"},{"garden","Mi huerto"},{"stand","Brote · Herramientas"},{"reactor","Reactor comunitario"}} do
        local b=button(body,"Portal"..i,d[2],UDim2.fromScale(.02,.17+(i-1)*.165),UDim2.fromScale(.96,.145),colors.teal,function() action:FireServer("portal",d[1]);close() end);scaled(b,12,20)
    end
end
local navItems={
    {"Libro","IDX",Color3.fromRGB(174,151,240),openCatalog},
    {"Tienda","LAB",colors.orange,openThemes},
    {"Mejoras","+",colors.lime,openUpgrades},
    {"Regalos","DIA",Color3.fromRGB(250,141,131),openRewards},
    {"Archivo","INV",Color3.fromRGB(113,188,241),openInventory},
    {"Portal",">>",colors.teal,openPortal},
    {"Reactor","x2",Color3.fromRGB(171,245,134),openReactor},
    {"Top","TOP",Color3.fromRGB(244,208,130),openRanks},
}
local navDock=frame(gui,"Navigation",UDim2.fromOffset(12,264),UDim2.fromOffset(310,132),colors.bg)
navDock.BackgroundTransparency=1;navDock.UIStroke.Enabled=false
local function navIcon(parent,name,tint)
    local f=frame(parent,"Icon",UDim2.fromScale(.5,.04),UDim2.fromScale(.73,.62),colors.panel);f.AnchorPoint=Vector2.new(.5,0);f.BackgroundTransparency=1
    local ratio=Instance.new("UIAspectRatioConstraint");ratio.AspectRatio=1;ratio.Parent=f
    local dark=colors.bg;local light=Color3.fromRGB(225,236,236)
    local function shape(x,y,w,h,c,rotation,r)
        local q=frame(f,"Shape",UDim2.fromScale(x,y),UDim2.fromScale(w,h),c);q.Rotation=rotation or 0;q:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(r or .1,0);return q
    end
    if name=="Libro" then
        shape(.12,.19,.76,.65,dark,-8);shape(.16,.12,.69,.64,tint,-8);shape(.21,.19,.10,.52,dark,-8);shape(.35,.24,.38,.07,light,-8);shape(.35,.38,.29,.06,light,-8);shape(.30,.73,.17,.15,colors.orange,-8)
    elseif name=="Tienda" then
        shape(.15,.29,.70,.53,dark);shape(.19,.25,.62,.52,tint);shape(.19,.25,.62,.15,light);shape(.45,.26,.10,.50,dark);shape(.34,.43,.32,.17,dark);shape(.40,.46,.20,.11,tint)
    elseif name=="Mejoras" then
        shape(.38,.39,.25,.45,tint);shape(.23,.20,.22,.42,tint,45);shape(.55,.20,.22,.42,tint,-45);shape(.22,.76,.56,.11,light)
    elseif name=="Regalos" then
        shape(.18,.37,.64,.45,tint);shape(.13,.28,.74,.16,light);shape(.43,.28,.15,.54,colors.orange);shape(.25,.10,.22,.26,tint,35);shape(.54,.10,.22,.26,tint,-35)
    elseif name=="Archivo" then
        shape(.16,.14,.70,.70,dark);shape(.21,.14,.58,.70,tint);shape(.30,.20,.40,.24,dark);shape(.51,.24,.10,.16,light);shape(.31,.56,.37,.24,light)
    elseif name=="Portal" then
        shape(.11,.10,.78,.78,tint,0,.5);shape(.22,.21,.56,.56,dark,0,.5);shape(.31,.30,.38,.38,light,0,.5);shape(.37,.36,.26,.26,tint,0,.5)
    elseif name=="Reactor" then
        shape(.14,.14,.72,.72,dark,45);shape(.25,.25,.50,.50,tint,45);shape(.39,.39,.22,.22,light,45);shape(.42,.07,.16,.12,light);shape(.42,.81,.16,.12,light)
    else
        shape(.12,.54,.21,.29,tint);shape(.40,.31,.21,.52,light);shape(.68,.16,.21,.67,tint);shape(.10,.85,.80,.08,dark)
    end
end
local function navTile(parent,item,pos,size)
    local b=button(parent,"Nav"..item[1],"",pos,size,item[3],item[4])
    b.UIStroke.Thickness=3
    b.UIGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(144,155,204))
    local shine=frame(b,"Shine",UDim2.fromScale(.06,.05),UDim2.fromScale(.88,.035),colors.white)
    shine.BackgroundTransparency=.38
    frame(b,"Caption",UDim2.fromScale(.035,.64),UDim2.fromScale(.93,.32),colors.bg)
    navIcon(b,item[1],item[3]:Lerp(colors.bg,.48))
    local glyph=centered(scaled(label(b,"Glyph","",UDim2.fromScale(.72,.13),UDim2.fromScale(.25,.24),11,colors.bg,true),8,12))
    centered(scaled(label(b,"Title",item[1],UDim2.fromScale(.02,.67),UDim2.fromScale(.96,.28),14,colors.white,true),9,15))
    local pop=Instance.new("UIScale");pop.Parent=b
    local function hover(value)
        TweenService:Create(pop,TweenInfo.new(.12),{Scale=value}):Play()
    end
    b.MouseEnter:Connect(function() hover(1.045) end)
    b.MouseLeave:Connect(function() hover(1) end)
    b.Activated:Connect(function() hover(1) end)
    return b
end
for i,item in navItems do navTile(navDock,item,UDim2.fromScale(.02+((i-1)%2)*.5,.01+math.floor((i-1)/2)*.25),UDim2.fromScale(.45,.224)) end
local function openNav()
    openPanel("nav","Consola de operaciones")
    for i,item in navItems do navTile(body,item,UDim2.fromScale(.018+((i-1)%2)*.49,.02+math.floor((i-1)/2)*.245),UDim2.fromScale(.47,.225)) end
end
local mobileNav=button(gui,"OpenConsole","CONSOLA",UDim2.fromOffset(12,166),UDim2.fromOffset(145,40),colors.teal,openNav)
local function refreshExtras()
    refreshGarden();refreshUpgrades();refreshRewards();refreshInventory();refreshRanks()
    local gifts=navDock:FindFirstChild("NavRegalos")
    if gifts and state then gifts.Glyph.Text=if state.dailyReady then "!" else "" end
end
local foodBar=frame(gui,"Foods",UDim2.new(.5,0,1,-25),UDim2.new(.9,0,0,106));foodBar.AnchorPoint=Vector2.new(.5,1);cap(foodBar,470,106)
local foodStatus=label(foodBar,"Recipe","Receta Inferno: Chile > Chile > Baya",UDim2.fromOffset(10,5),UDim2.new(1,-20,0,25),14,colors.white,true);foodStatus.TextXAlignment=Enum.TextXAlignment.Center
scaled(foodStatus,9,14)
local cross=label(gui,"Aim","+",UDim2.fromScale(.5,.5),UDim2.fromOffset(34,34),30,colors.lime,true);cross.AnchorPoint=Vector2.new(.5,.5);cross.TextXAlignment=Enum.TextXAlignment.Center;cross.Visible=false;cross.TextStrokeTransparency=.25
local foodButtons={}
local function selectFood(food)
    if chosenFood==food then chosenFood=nil else chosenFood=food end;cross.Visible=chosenFood~=nil
    for k,b in foodButtons do b.BackgroundColor3=if chosenFood==k then colors.lime else (if Progress.crops[k] then Progress.crops[k].color else colors.teal) end
end
foodButtons.chile=button(foodBar,"Chile","Chile 0",UDim2.new(0,8,0,35),UDim2.new(.25,-10,0,40),colors.red,function() selectFood("chile") end)
foodButtons.baya=button(foodBar,"Baya","Baya 0",UDim2.new(.25,2,0,35),UDim2.new(.25,-6,0,40),colors.orange,function() selectFood("baya") end)
for _,key in {"sol","luna"} do
    local crop=Progress.crops[key]
    foodButtons[key]=button(foodBar,crop.name,"",UDim2.new(),UDim2.new(),crop.color,function() selectFood(key) end)
    foodButtons[key].Visible=false
end
foodButtons.practice=button(foodBar,"Practice","Practica",UDim2.new(.5,0,0,35),UDim2.new(.25,-6,0,40),colors.teal,function() if state and state.contract>0 then selectFood("practice") else message("Acepta un contrato Inferno") end end)
button(foodBar,"Throw","LANZAR",UDim2.new(.75,0,0,35),UDim2.new(.25,-8,0,40),colors.lime,function()
    if not chosenFood then message("Selecciona alimento");return end
    local camera=workspace.CurrentCamera;if not camera then return end
    local size=camera.ViewportSize;local ray=camera:ViewportPointToRay(size.X/2,size.Y/2);local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={player.Character}
    local hit=workspace:Raycast(ray.Origin,ray.Direction*70,params);local char=player.Character;local head=char and char:FindFirstChild("Head");local point=if hit then hit.Position else ray.Origin+ray.Direction*30
    if not head or (point-head.Position).Magnitude>36 then message("Apunta al mutante cercano con la cruz");return end
    action:FireServer("throw",chosenFood,point)
end)
local tip=label(foodBar,"AimTip","Selecciona alimento y alinea la cruz con tu mutante",UDim2.fromOffset(8,78),UDim2.new(1,-16,0,23),12,colors.muted,false);tip.TextXAlignment=Enum.TextXAlignment.Center
panel:GetPropertyChangedSignal("Visible"):Connect(function()
    local show=not panel.Visible;pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,show) end);local size=workspace.CurrentCamera.ViewportSize;local compact=size.Y<540 or size.X<800
    hud.Visible=show;objective.Visible=show and not compact;foodBar.Visible=show;navDock.Visible=show and not compact;mobileNav.Visible=show and compact;cross.Visible=show and chosenFood~=nil
end)
local function placeNotice()
    local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
    title.Visible=not (panel.Visible and notice.Visible)
    noticeText.TextScaled=true
    if panel.Visible then
        local pos=panel.AbsolutePosition-gui.AbsolutePosition
        notice.Size=UDim2.fromOffset(math.min(420,panel.AbsoluteSize.X-80),38)
        notice.Position=UDim2.fromOffset(pos.X+panel.AbsoluteSize.X/2-22,pos.Y+7)
    elseif w<h then
        notice.Position=UDim2.fromOffset(w/2,208)
        notice.Size=UDim2.fromOffset(w-24,40)
    else
        local left=hud.AbsoluteSize.X+24
        local width=math.min(400,w-left-14)
        notice.Position=UDim2.fromOffset(left+width/2,56)
        notice.Size=UDim2.fromOffset(width,40)
    end
end
for _,pair in {{notice,"Visible"},{panel,"Visible"},{panel,"AbsolutePosition"},{hud,"AbsoluteSize"}} do
    pair[1]:GetPropertyChangedSignal(pair[2]):Connect(placeNotice)
end
local function resizeHUD()
    local camera=workspace.CurrentCamera;if not camera then return end
    local size=camera.ViewportSize;local compact=size.Y<540 or size.X<800
    task.defer(placeNotice)
    hud.Position=UDim2.fromOffset(12,if compact then 46 else 62)
    hud.Size=UDim2.new(.51,0,0,112)
    objective.Visible=not panel.Visible and not compact
    navDock.Visible=not panel.Visible and not compact;mobileNav.Visible=not panel.Visible and compact
    mobileNav.Position=UDim2.fromOffset(12,164)
    navDock.Size=UDim2.fromOffset(182,math.clamp(size.Y-280,256,372))
    panel.Position=UDim2.fromScale(.5,if compact then .555 else .52)
    tip.Visible=not compact
    foodBar.Size=UDim2.new(if compact then .78 else .9,0,0,if compact then 82 else 106)
    if compact then
        hud.Position=UDim2.fromOffset(12,56)
        hud.Size=UDim2.new(.62,0,0,96)
        mobileNav.Position=UDim2.fromOffset(12,160)
    end
    inventory.Visible=not compact
    income.TextScaled=compact
    coins.TextScaled=true
    local portrait=size.X<size.Y
    foodBar.Position=UDim2.new(.5,0,1,if portrait then -160 elseif compact then -9 else -25)
    for _,child in foodBar:GetChildren() do
        if child:IsA("TextButton") then child.TextSize=if portrait then 11 else 14 end
    end
    hud.Brand.TextSize=if compact then 13 else 17
    panel.Size=UDim2.new(.94,0,if compact then .78 else .82,0)
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeHUD) end
resizeHUD()
local function refresh(s)
    state=s;hud.Brand.Text=if Themes.bonus(s)>0 then "MUTANT FACTORY   +"..Themes.bonus(s).."%" else "MUTANT FACTORY";coins.Text=formatNumber(s.coins).." M";income.Text=s.rate.." M/s  |  "..formatNumber(s.bank).." M acumulados";inventory.Text="LAB "..s.plot.."  |  Piezas "..#s.units.."/"..s.capacity.."  |  Carga "..s.pending
    if s.pending>0 then goal.Text="Lleva tu carga al DEPOSITO de tu laboratorio." elseif not s.hasCreature then goal.Text="Ve a ENSAMBLAJE en tu laboratorio. El primer mutante es gratis." elseif not s.discovered then goal.Text="Apunta al mutante: Chile, Chile, Baya. Cosecha en el huerto." elseif s.contract>0 then goal.Text="Contrato: "..(s.contract-1).."/3 aciertos de practica." elseif s.contractsDone==0 then goal.Text="Inferno descubierta. Acepta el CONTRATO de tu laboratorio." elseif not s.album.Flora or not s.album.Volt then goal.Text="Archivo > Mutantes: elige una receta y alimenta al mutante." else goal.Text="Cobra la maquina y compra mejores piezas en el transportador." end
    foodButtons.chile.Text="Chile "..s.foods.chile;foodButtons.baya.Text="Baya "..s.foods.baya;foodButtons.practice.Text=if s.contract>0 then "Practica "..(s.contract-1).."/3" else "Practica"
    local form=Progress.forms[s.targetForm]
    local secret=form.parents and not s.album[s.targetForm]
    foodStatus.Text=(if secret then form.clue else s.targetForm.." | "..form.hint).."  ("..s.recipe.."/3)"
    local items={foodButtons.chile,foodButtons.baya}
    for _,key in {"sol","luna"} do
        local b=foodButtons[key];b.Visible=s.seeds[key]==true
        b.Text=Progress.crops[key].name.." "..s.foods[key]
        if b.Visible then table.insert(items,b) end
    end
    table.insert(items,foodButtons.practice);table.insert(items,foodBar.Throw)
    for i,b in items do
        b.Position=UDim2.new((i-1)/#items,4,0,35);b.Size=UDim2.new(1/#items,-8,0,40)
        if not b:FindFirstChildOfClass("UITextSizeConstraint") then scaled(b,7,14) end
    end
    for key in Progress.crops do
        local variant=Progress.strains[s[key.."Variant"]]
        local b=foodButtons[key]
        if variant then b.Text=b.Text.." · "..variant.name end
        b.TextScaled=true
        if not b:FindFirstChildOfClass("UITextSizeConstraint") then scaled(b,8,14) end
    end
    local evo=Progress.evolution(s)
    if evo>0 then income.Text=income.Text.."  |  Evo +"..evo.."%" end
    local aura=Progress.strains[s.aura]
    if aura then foodStatus.Text=aura.name.." · "..foodStatus.Text end
    if s.rain then foodStatus.Text="Lluvia +10% · "..foodStatus.Text end
    if chosenFood=="practice" and s.contract==0 then selectFood("practice") end;redrawCatalog();refreshThemes();refreshExtras();drawEvent()
end
update.OnClientEvent:Connect(function(kind,data)
    if kind=="shopGarden" then openGarden() elseif kind=="worldTop" then renderGlobal(data) elseif kind=="state" then refresh(data) elseif kind=="market" then marketData=data;redrawCatalog();redrawReactor();drawEvent();if data.reactor then local b=navDock:FindFirstChild("NavReactor");if b then b.Glyph.Text=if data.reactor.boost>1 then "x"..data.reactor.boost else "" end end elseif kind=="message" then message(data) elseif kind=="openAssembly" then openAssembly() elseif kind=="openReactor" then openReactor() end
end)
action:FireServer("refresh")
print("MF_PROTOTYPE_CLIENT_READY")
