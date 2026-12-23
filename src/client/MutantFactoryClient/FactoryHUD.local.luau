local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local shared=ReplicatedStorage:WaitForChild("MutantFactoryShared")
local C=require(shared:WaitForChild("Catalog"));local Visual=require(shared:WaitForChild("CreatureVisual"))
local remotes=ReplicatedStorage:WaitForChild("MutantFactoryRemotes");local action=remotes:WaitForChild("Action");local update=remotes:WaitForChild("Update")
local colors={bg=Color3.fromRGB(26,40,53),panel=Color3.fromRGB(39,59,72),muted=Color3.fromRGB(170,195,204),white=Color3.fromRGB(247,252,250),lime=Color3.fromRGB(176,244,101),teal=Color3.fromRGB(37,205,184),orange=Color3.fromRGB(255,181,72),red=Color3.fromRGB(249,98,86)}
local gui=Instance.new("ScreenGui");gui.Name="MutantFactoryHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=3;gui.Parent=player:WaitForChild("PlayerGui")
local function rounded(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 10);c.Parent=o end
local function frame(parent,name,pos,size,color)
    local f=Instance.new("Frame");f.Name=name;f.Position=pos;f.Size=size;f.BackgroundColor3=color or colors.bg;f.BorderSizePixel=0;f.Parent=parent;rounded(f);return f
end
local function label(parent,name,text,pos,size,fontSize,color,bold)
    local t=Instance.new("TextLabel");t.Name=name;t.Position=pos;t.Size=size;t.BackgroundTransparency=1;t.Font=if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium;t.TextSize=fontSize or 15;t.TextColor3=color or colors.white;t.Text=text;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextWrapped=true;t.BorderSizePixel=0;t.Parent=parent;return t
end
local function button(parent,name,text,pos,size,color,fn)
    local b=Instance.new("TextButton");b.Name=name;b.Position=pos;b.Size=size;b.BackgroundColor3=color or colors.teal;b.TextColor3=colors.bg;b.Font=Enum.Font.GothamBold;b.TextSize=14;b.TextWrapped=true;b.Text=text;b.AutoButtonColor=true;b.BorderSizePixel=0;b.Parent=parent;rounded(b,8);b.Activated:Connect(fn);return b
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
local noticeSerial=0;local function message(t) noticeSerial+=1;local id=noticeSerial;noticeText.Text=t;notice.Visible=true;task.delay(3.5,function() if noticeSerial==id then notice.Visible=false end end) end
local panel=frame(gui,"Panel",UDim2.fromScale(.5,.52),UDim2.new(.95,0,.8,0));panel.AnchorPoint=Vector2.new(.5,.5);cap(panel,680,550);panel.Visible=false
local title=label(panel,"Title","",UDim2.fromOffset(16,10),UDim2.new(1,-78,0,32),22,colors.teal,true)
local state,marketData=nil,nil;local mode=nil;local selected={};local chosenFood=nil
local function close() panel.Visible=false;mode=nil end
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
    mode="assembly";panel.Visible=true;title.Text="Ensamblar mutante";clear();initSelection()
    local viewport=Instance.new("ViewportFrame");viewport.Name="CreaturePreview";viewport.Size=UDim2.new(.37,-6,.66,0);viewport.Position=UDim2.new(0,0,0,0);viewport.BackgroundColor3=colors.panel;viewport.BorderSizePixel=0;viewport.Ambient=Color3.fromRGB(185,213,220);viewport.LightColor=Color3.new(1,1,1);viewport.Parent=body;rounded(viewport)
    local cam=Instance.new("Camera");cam.CFrame=CFrame.lookAt(Vector3.new(7,5.5,-8),Vector3.new(0,2,0));cam.Parent=viewport;viewport.CurrentCamera=cam
    local model=nil;local slotLabels={}
    local summary=label(body,"PreviewCost","",UDim2.new(0,0,.68,0),UDim2.new(1,0,.14,0),16,colors.lime,true)
    local function redraw()
        local parts,rate={},0
        for i=1,4 do local u=selectedUnit(selected[i]); local d=u and C.parts[u.part];parts[i]=d and d.index or i;rate+=d and d.rate or 0;slotLabels[i].Text=if d then "#"..d.index.." "..d.name.."  +"..d.rate.."/s" else "Sin pieza disponible" end
        summary.Text="Produccion: "..rate.." M/s   |   Coste exacto: "..state.assemblyCost.." M"
        if model then model:Destroy() end;model=Visual.build(parts,state.mutation,Vector3.zero);model.Parent=viewport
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
local oddsLabels={};local catalogRows={}
local function redrawCatalog()
    if mode~="catalog" then return end
    for i,t in C.tiers do if oddsLabels[i] then
        local chance=marketData and marketData.odds[i] or t.weight/100;local timeLeft=marketData and marketData.remaining[i] or t.guarantee
        oddsLabels[i].Text=string.format("%s  %.3f%%  |  %s",t.name,chance*100,if i==1 then "tirada" else string.format("%02d:%02d",math.floor(timeLeft/60),timeLeft%60))
    end end
    local counts={};if state then for _,u in state.units do counts[u.part]=(counts[u.part] or 0)+1 end end
    for i,d in C.parts do if catalogRows[i] then local chance=marketData and marketData.odds[d.tier] or C.tiers[d.tier].weight/100;catalogRows[i].Text=string.format("#%02d  %s | %s M | +%s/s | x%d | %.5f%%",i,d.name,formatNumber(d.price),d.rate,counts[i] or 0,chance*25) end end
end
local function openCatalog()
    mode="catalog";panel.Visible=true;title.Text="Indice de piezas";clear();oddsLabels={};catalogRows={}
    local scroll=Instance.new("ScrollingFrame");scroll.Name="CatalogScroll";scroll.Size=UDim2.fromScale(1,1);scroll.BackgroundTransparency=1;scroll.ScrollBarThickness=6;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new(0,0,0,0);scroll.Parent=body
    local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,4);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=scroll
    local legend=label(scroll,"Legend","Precio (M) | Produccion por segundo | Tus unidades | Prob. de tirada. Relojes = garantias",UDim2.new(),UDim2.new(1,-8,0,42),13,colors.muted,true);legend.LayoutOrder=-1
    for i,t in C.tiers do
        local section=frame(scroll,"Tier"..i,UDim2.new(),UDim2.new(1,-8,0,32),colors.panel);section.LayoutOrder=(i-1)*5
        oddsLabels[i]=label(section,"Odds","",UDim2.fromOffset(10,0),UDim2.new(1,-20,1,0),15,t.color,true)
        for j=1,4 do local index=(i-1)*4+j;local f=frame(scroll,"Part"..index,UDim2.new(),UDim2.new(1,-8,0,34),colors.bg);f.LayoutOrder=(i-1)*5+j;catalogRows[index]=label(f,"Definition","",UDim2.fromOffset(10,0),UDim2.new(1,-20,1,0),13,colors.white,false) end
    end
    redrawCatalog()
end
local catalogButton=button(gui,"CatalogButton","INDICE",UDim2.fromOffset(14,264),UDim2.fromOffset(110,42),colors.teal,openCatalog)
local reactorStatus,reactorOdds,reactorVotes=nil,nil,{}
local function countdown(n) return string.format("%02d:%02d",math.floor(n/60),n%60) end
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
    mode="reactor";panel.Visible=true;title.Text="Reactor comunitario";clear();reactorVotes={}
    reactorStatus=label(body,"ReactorStatus","Esperando al servidor...",UDim2.fromScale(0,0),UDim2.fromScale(1,.17),19,colors.lime,true)
    label(body,"Earn","+1 por contrato completado; +2 por descubrir una receta por primera vez. Gratis para todos.",UDim2.fromScale(0,.17),UDim2.fromScale(1,.16),15,colors.white,true)
    for i=1,3 do local boost=i+1;reactorVotes[i]=button(body,"Vote"..boost,"x"..boost,UDim2.fromScale(0,.34+(i-1)*.15),UDim2.fromScale(1,.13),colors.muted,function()
        if marketData and marketData.reactor then local r=marketData.reactor;if r.boost==1 and r.cooldown==0 and r.points>=({12,24,40})[i] then action:FireServer("reactorVote",boost) end end
    end) end
    reactorOdds=label(body,"ReactorOdds","",UDim2.fromScale(0,.81),UDim2.fromScale(1,.19),13,colors.muted,false)
    redrawReactor()
end
local reactorButton=button(gui,"ReactorButton","REACTOR",UDim2.fromOffset(132,264),UDim2.fromOffset(110,42),colors.lime,openReactor)
local foodBar=frame(gui,"Foods",UDim2.new(.5,0,1,-25),UDim2.new(.9,0,0,106));foodBar.AnchorPoint=Vector2.new(.5,1);cap(foodBar,470,106)
local foodStatus=label(foodBar,"Recipe","Receta Inferno: Chile > Chile > Baya",UDim2.fromOffset(10,5),UDim2.new(1,-20,0,25),14,colors.white,true);foodStatus.TextXAlignment=Enum.TextXAlignment.Center
local cross=label(gui,"Aim","+",UDim2.fromScale(.5,.5),UDim2.fromOffset(34,34),30,colors.lime,true);cross.AnchorPoint=Vector2.new(.5,.5);cross.TextXAlignment=Enum.TextXAlignment.Center;cross.Visible=false;cross.TextStrokeTransparency=.25
local foodButtons={}
local function selectFood(food)
    if chosenFood==food then chosenFood=nil else chosenFood=food end;cross.Visible=chosenFood~=nil
    for k,b in foodButtons do b.BackgroundColor3=if chosenFood==k then colors.lime else (if k=="chile" then colors.red elseif k=="baya" then colors.orange else colors.teal) end
end
foodButtons.chile=button(foodBar,"Chile","Chile 0",UDim2.new(0,8,0,35),UDim2.new(.25,-10,0,40),colors.red,function() selectFood("chile") end)
foodButtons.baya=button(foodBar,"Baya","Baya 0",UDim2.new(.25,2,0,35),UDim2.new(.25,-6,0,40),colors.orange,function() selectFood("baya") end)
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
    local show=not panel.Visible;hud.Visible=show;objective.Visible=show and workspace.CurrentCamera.ViewportSize.Y>=520;foodBar.Visible=show;catalogButton.Visible=show;reactorButton.Visible=show;cross.Visible=show and chosenFood~=nil
end)
local function resizeHUD()
    local camera=workspace.CurrentCamera;if not camera then return end
    local compact=camera.ViewportSize.Y<520
    hud.Position=UDim2.fromOffset(12,if compact then 46 else 62)
    hud.Size=UDim2.new(.51,0,0,112)
    objective.Visible=not panel.Visible and not compact
    catalogButton.Position=UDim2.fromOffset(12,if compact then 166 else 264)
    reactorButton.Position=UDim2.fromOffset(130,if compact then 166 else 264)
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeHUD) end
resizeHUD()
local function refresh(s)
    state=s;coins.Text=formatNumber(s.coins).." M";income.Text=s.rate.." M/s  |  "..formatNumber(s.bank).." M acumulados";inventory.Text="LAB "..s.plot.."  |  Piezas "..#s.units.."/"..s.capacity.."  |  Carga "..s.pending
    if s.pending>0 then goal.Text="Lleva tu carga al DEPOSITO de tu laboratorio." elseif not s.hasCreature then goal.Text="Ve a ENSAMBLAJE en tu laboratorio. El primer mutante es gratis." elseif not s.discovered then goal.Text="Apunta al mutante: Chile, Chile, Baya. Cosecha en el huerto." elseif s.contract>0 then goal.Text="Contrato: "..(s.contract-1).."/3 aciertos de practica." elseif s.contractsDone==0 then goal.Text="Inferno descubierta. Acepta el CONTRATO de tu laboratorio." else goal.Text="Cobra la maquina y compra mejores piezas en el transportador." end
    foodButtons.chile.Text="Chile "..s.foods.chile;foodButtons.baya.Text="Baya "..s.foods.baya;foodButtons.practice.Text=if s.contract>0 then "Practica "..(s.contract-1).."/3" else "Practica"
    foodStatus.Text=if s.mutation then "INFERNO | Receta "..s.recipe.."/3" else "Inferno: Chile > Chile > Baya  ("..s.recipe.."/3)"
    if chosenFood=="practice" and s.contract==0 then selectFood("practice") end;redrawCatalog()
end
update.OnClientEvent:Connect(function(kind,data)
    if kind=="state" then refresh(data) elseif kind=="market" then marketData=data;redrawCatalog();redrawReactor();if data.reactor then reactorButton.Text=if data.reactor.boost>1 then "REACTOR x"..data.reactor.boost else "REACTOR | "..data.reactor.points end elseif kind=="message" then message(data) elseif kind=="openAssembly" then openAssembly() elseif kind=="openReactor" then openReactor() end
end)
action:FireServer("refresh")
print("MF_PROTOTYPE_CLIENT_READY")
