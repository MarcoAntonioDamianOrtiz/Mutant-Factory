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
    local base=b.BackgroundTransparency
    b.InputBegan:Connect(function(input)
        if b.Active and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then
            b.BackgroundTransparency=.33
            game:GetService("TweenService"):Create(b,TweenInfo.new(.22),{BackgroundTransparency=base}):Play()
        end
    end)
    b.Activated:Connect(function()
        local tap=game.SoundService:FindFirstChild("MFTap")
        if b.Active and tap then tap:Play() end
    end)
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
local sectionColors={assembly=colors.teal,tutorial=colors.orange,finished=colors.lime,contracts=Color3.fromRGB(184,139,255),inventory=colors.teal,themes=colors.orange,upgrades=colors.lime,catalog=Color3.fromRGB(193,159,255),rewards=colors.red,gardenShop=colors.lime,events=Color3.fromRGB(180,159,255)}
local header=frame(panel,"Header",UDim2.new(0,6,0,5),UDim2.new(1,-12,0,39),colors.teal)
header.ZIndex=1;title.ZIndex=2;title.TextColor3=colors.white;title.TextStrokeColor3=colors.bg;title.TextStrokeTransparency=.08
do
    local blur=Instance.new("BlurEffect")
    blur.Name="LabFocus";blur.Size=0;blur.Parent=game:GetService("Lighting")
    local function focus()
        TweenService:Create(blur,TweenInfo.new(.19),{Size=if panel.Visible and player:GetAttribute("MFQuality")~=1 then 12 else 0}):Play()
    end
    panel:GetPropertyChangedSignal("Visible"):Connect(focus)
    player:GetAttributeChangedSignal("MFQuality"):Connect(focus)
    gui.Destroying:Connect(function() blur:Destroy() end)
end
local trade={}
local function close()
    if mode=="trade" and trade.token then action:FireServer("trade","cancel",trade.token) end
    if closing then return end
    closing=true
    animate(.91,.12).Completed:Once(function(status)
        closing=false
        if status==Enum.PlaybackState.Completed then panel.Visible=false;mode=nil;zoom.Scale=1 end
    end)
end
do
    title.Position=UDim2.fromOffset(53,9)
    title.Size=UDim2.new(1,-117,0,32)
    local icon=frame(header,"Mark",UDim2.fromOffset(8,5),UDim2.fromOffset(29,29),colors.bg)
    for i=1,3 do
        local bar=frame(icon,"Bar"..i,UDim2.fromOffset(4+i*5,14),UDim2.fromOffset(3,if i==2 then 19 else 11),colors.teal)
        bar.AnchorPoint=Vector2.new(.5,.5);bar.Rotation=24
    end
    for j=1,3 do
        local rail=frame(header,"Rail"..j,UDim2.new(1,-53-7*j,.5,0),UDim2.fromOffset(4,17),colors.teal)
        rail.AnchorPoint=Vector2.new(.5,.5);rail.Rotation=24;rail.BackgroundTransparency=.17*j
    end
end
local function reveal()
    if not panel.Visible then zoom.Scale=.88 end
    local accent=sectionColors[mode] or colors.teal
    if mode=="gardenConfirm" then accent=colors.lime end
    for j=1,3 do
        header.Mark["Bar"..j].BackgroundColor3=accent
        header["Rail"..j].BackgroundColor3=accent
    end
    header.BackgroundColor3=Color3.new(1,1,1)
    local fade=header:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",header)
    fade.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,accent:Lerp(colors.bg,.54)),
        ColorSequenceKeypoint.new(.64,Color3.fromRGB(28,50,82)),
        ColorSequenceKeypoint.new(1,colors.bg)})
    panel.UIStroke.Thickness=2
    title.TextStrokeTransparency=.45
    panel.Divider.BackgroundColor3=accent
    panel.UIStroke.Color=accent
    panel.Visible=true
    animate(1,.19)
end
button(panel,"Close","X",UDim2.new(1,-46,0,8),UDim2.fromOffset(34,32),colors.red,close).ZIndex=3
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
local function partImage(card,index,unlocked)
    local preview=Instance.new("ViewportFrame");preview.Name="ObjectImage";preview.Position=UDim2.new(.025,0,.07,0);preview.Size=UDim2.new(.43,0,.86,0)
    preview.BackgroundColor3=if unlocked then Color3.fromRGB(45,48,56) else Color3.fromRGB(169,156,135);preview.BorderSizePixel=0;preview.Ambient=if unlocked then Color3.fromRGB(180,196,209) else Color3.new()
    preview.LightColor=if unlocked then Color3.new(1,1,1) else Color3.new();preview.LightDirection=Vector3.new(-1,-2,-1);preview.Parent=card;rounded(preview,6)
    local camera=Instance.new("Camera");camera.FieldOfView=38;camera.Parent=preview;preview.CurrentCamera=camera
    local model=Visual.buildPart(index,Vector3.zero);model.Parent=preview
    local cf,extent=model:GetBoundingBox();local dist=math.max(extent.X,extent.Y,extent.Z)*2.6
    camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.6,.3,-1).Unit*dist,cf.Position)
    return preview,model
end
local function openAssembly()
    if not state then return end
    mode="assembly";reveal();title.Text="Ensamblaje   /   Editor de mutantes";clear();initSelection()
    local pos=UDim2.fromScale
    local view=Instance.new("ViewportFrame")
    view.Name="CreaturePreview";view.Size=pos(.34,.735);view.Position=pos(.005,.02)
    view.BackgroundColor3=Color3.fromRGB(23,58,82);view.BorderSizePixel=0
    view.Ambient=Color3.fromRGB(175,210,232);view.LightColor=Color3.new(1,1,1)
    view.Parent=body;rounded(view);stroke(view,colors.teal,2)
    local cam=Instance.new("Camera");cam.Parent=view;view.CurrentCamera=cam
    local summary=centered(scaled(label(body,"PreviewCost","",pos(.005,.78),pos(.34,.21),18,colors.lime,true),8,19))
    local model,tabs,category=nil,{},1
    local list=Instance.new("ScrollingFrame")
    list.Name="Pieces";list.Position=pos(.36,.20);list.Size=pos(.64,.58);list.BackgroundTransparency=1
    list.BorderSizePixel=0;list.ScrollBarThickness=5;list.ScrollBarImageColor3=colors.teal;list.Parent=body
    local function preview()
        local parts,rate={},0
        for i,id in selected do
            local d=C.parts[selectedUnit(id).part]
            parts[i]=d.index;rate+=d.rate
        end
        summary.Text=Progress.rate(state,rate).." M/s   ·   "..state.assemblyCost.." M de coste"
        if model then model:Destroy() end
        local entry=state.album[state.mutation]
        model=Visual.build(parts,state.mutation,Vector3.zero,entry and entry.level)
        if state.skin>0 then Visual.eventSkin(model,Vector3.zero,state.skin) end
        model.Parent=view
        local cf,sz=model:GetBoundingBox()
        cam.FieldOfView=39
        local dist=math.max(sz.X,sz.Y,sz.Z)*1.9*math.max(1,view.AbsoluteSize.Y/math.max(view.AbsoluteSize.X,1))
        cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.6,.32,-1).Unit*dist,cf.Position)
    end
    local function draw()
        list:ClearAllChildren()
        for i,b in tabs do
            b.BackgroundColor3=if category==i then colors.teal else colors.panel
            b.TextColor3=if category==i then colors.bg else colors.white
        end
        local units=availableFor(category)
        table.sort(units,function(a,b) return C.parts[a.part].rank>C.parts[b.part].rank end)
        local height=math.clamp(math.floor(list.AbsoluteSize.Y*.52),86,156)
        list.CanvasSize=UDim2.new(0,0,0,math.ceil(#units/2)*height)
        if #units==1 then
            local hint=frame(list,"Hint",UDim2.new(.5,4,0,4),UDim2.new(.5,-13,0,height-9),colors.bg)
            stroke(hint,Color3.fromRGB(67,95,128))
            centered(scaled(label(hint,"Title","+ OTRA PIEZA",pos(.05,.09),pos(.9,.26),14,colors.teal,true),7,15))
            centered(scaled(label(hint,"Text","Compra en la banda y deposita en el almacén.",pos(.07,.4),pos(.86,.5),13,colors.muted,true),7,14))
        end
        for i,u in units do
            local d=C.parts[u.part];local tint=C.tiers[d.tier].color
            local chosen=selected[category]==u.id
            local tile=frame(list,"Piece"..i,UDim2.new((i-1)%2*.5,4,0,((i-1)//2)*height+4),UDim2.new(.5,-13,0,height-9),if chosen then Color3.fromRGB(22,77,82) else colors.panel)
            stroke(tile,if chosen then colors.lime else tint,if chosen then 2 else 1)
            local picture=partImage(tile,u.part,true)
            picture.Size=pos(.38,.86);picture.BackgroundColor3=colors.bg
            local function line(y,h,txt,color)
                scaled(label(tile,"Detail",txt,pos(.44,y),pos(.54,h),14,color,true),7,15)
            end
            line(.05,.35,d.name,colors.white)
            line(.41,.27,"+"..d.rate.." M/s",tint)
            line(.7,.24,if chosen then "✓ ELEGIDA" elseif u.status=="installed" then "INSTALADA" else "ELEGIR",if chosen then colors.lime else colors.teal)
            local pick=Instance.new("TextButton");pick.Name="Pick";pick.Size=pos(1,1);pick.BackgroundTransparency=1;pick.Text="";pick.Parent=tile
            pick.Activated:Connect(function() selected[category]=u.id;preview();draw() end)
        end
    end
    for i=1,4 do
        tabs[i]=scaled(button(body,"Slot"..i,C.slots[i].."  ·  "..#availableFor(i),pos(.36+(i-1)*.16,.02),pos(.152,.15),colors.teal,function()
            category=i;list.CanvasPosition=Vector2.zero;draw()
        end),7,14)
    end
    scaled(button(body,"Confirm","CONFIRMAR ENSAMBLAJE",pos(.365,.815),pos(.625,.16),colors.lime,function()
        for i=1,4 do if not selected[i] then message("Faltan piezas");return end end
        action:FireServer("assemble",table.clone(selected));close()
    end),9,18)
    preview();draw()
    view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if model then preview() end end)
end
local function cardView(card,index,unlocked,count)
    for _,child in card:GetChildren() do if not child:IsA("UICorner") and not child:IsA("UIStroke") then child:Destroy() end end
    local d=C.parts[index];local tier=C.tiers[d.tier];card.BackgroundColor3=if unlocked then bookColors.paper2 else Color3.fromRGB(188,174,147)
    local preview,model=partImage(card,index,unlocked)
    if not unlocked then
        for _,part in model:GetDescendants() do
            if part:IsA("BasePart") then part.Color=Color3.new();part.Material=Enum.Material.SmoothPlastic;part.Reflectance=0
                if part:IsA("MeshPart") then part.TextureID="" end
            elseif part:IsA("SurfaceAppearance") or part:IsA("PointLight") then part:Destroy() end
        end
    end
    local x=.48;local width=.49
    scaled(label(card,"Number",string.format("#%02d",d.rank),UDim2.fromScale(x,.03),UDim2.fromScale(width,.18),12,bookColors.ink,true),8,12)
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
    local tierIndex=C.parts[(C.pages[catalogPage]-1)*4+1].tier;local tier=C.tiers[tierIndex];local chance=marketData and marketData.odds[tierIndex] or tier.weight/100
    local remaining=marketData and marketData.remaining[tierIndex] or tier.guarantee
    pageOdds.Text=string.format("Rareza %.3f%%   ·   Por pieza %.5f%%   |   %s",chance*100,chance*100/#C.byTier[tierIndex],if catalogPage==1 then "normal" else string.format("Garantia %02d:%02d",math.floor(remaining/60),remaining%60))
    local counts={};if state then for _,u in state.units do counts[u.part]=(counts[u.part] or 0)+1 end end
    for index,card in catalogCards do
        local unlocked=found(index);local owned=counts[index] or 0
        if card:GetAttribute("Discovered")~=unlocked or card:GetAttribute("OwnedCount")~=(if unlocked then owned else 0) then cardView(card,index,unlocked,owned) end
    end
end
local function openCatalog()
    mode="catalog";reveal();title.Text="Libro de descubrimientos";clear();catalogCards={}
    local tierIndex=C.parts[(C.pages[catalogPage]-1)*4+1].tier;local tier=C.tiers[tierIndex]
    local book=frame(body,"CollectionBook",UDim2.fromScale(0,0),UDim2.fromScale(1,1),bookColors.cover);stroke(book,bookColors.gold,2)
    local top=label(book,"TierTitle",tier.name,UDim2.fromScale(.03,.015),UDim2.fromScale(.53,.08),18,tier.color,true);scaled(top,10,21)
    pageProgress=label(book,"Progress","",UDim2.fromScale(.57,.015),UDim2.fromScale(.40,.08),14,bookColors.gold,true);pageProgress.TextXAlignment=Enum.TextXAlignment.Right;scaled(pageProgress,10,15)
    pageOdds=centered(scaled(label(book,"Odds","",UDim2.fromScale(.03,.10),UDim2.fromScale(.94,.07),12,colors.white,false),8,13))
    for side=1,2 do
        local page=frame(book,if side==1 then "LeftPage" else "RightPage",UDim2.new(if side==1 then .017 else .51,0,.18,0),UDim2.fromScale(.473,.68),bookColors.paper)
        stroke(page,Color3.fromRGB(148,119,75))
        local line=frame(page,"PageEdge",UDim2.new(if side==1 then .965 else .025,0,.05,0),UDim2.fromScale(.009,.90),bookColors.paper2);line.BorderSizePixel=0
        for row=1,2 do
            local i=(C.pages[catalogPage]-1)*4+(side-1)*2+row
            local card=frame(page,"Part"..i,UDim2.fromScale(.045,.045+(row-1)*.46),UDim2.fromScale(.91,.435),bookColors.paper2);stroke(card,Color3.fromRGB(169,143,101));catalogCards[i]=card
        end
        local pageNum=centered(scaled(label(page,"PageNumber",tostring((catalogPage-1)*2+side),UDim2.fromScale(0,.94),UDim2.fromScale(1,.06),10,bookColors.ink,true),7,10))
    end
    local function change(delta)
        local nextPage=math.clamp(catalogPage+delta,1,#C.pages)
        if nextPage~=catalogPage then catalogPage=nextPage;openCatalog() end
    end
    local prev=button(book,"PreviousPage","< Anterior",UDim2.fromScale(.025,.885),UDim2.fromScale(.28,.095),if catalogPage>1 then bookColors.gold else colors.muted,function() change(-1) end)
    local nextBtn=button(book,"NextPage","Siguiente >",UDim2.fromScale(.695,.885),UDim2.fromScale(.28,.095),if catalogPage<#C.pages then bookColors.gold else colors.muted,function() change(1) end)
    scaled(prev,9,15);scaled(nextBtn,9,15)
    centered(scaled(label(book,"Spread",catalogPage.." / "..#C.pages,UDim2.fromScale(.33,.885),UDim2.fromScale(.34,.095),13,bookColors.gold,true),9,14))
    redrawCatalog()
end

local Themes=require(shared:WaitForChild("LabThemes"))
local shopRefresh
local passOffer=nil;local passLoading=false
-- Layered vector emblems stay crisp at phone and desktop sizes.
local function emblem(parent,name,pos,size)
    local f=frame(parent,"Icon",pos,size,colors.bg)
    f.BackgroundTransparency=1;f.AnchorPoint=Vector2.new(.5,.5)
    local ratio=Instance.new("UIAspectRatioConstraint");ratio.Parent=f
    local atlas={Libro=1,Tienda=2,Mejoras=3,Regalos=4,Archivo=5,Portal=6,Reactor=7,Top=8,industrial=9,bioluminescente=10,volcanico=11,crio=12,aurora=13,celestial=14,dorada=15,mascota=16}
    if atlas[name] then
        local index=atlas[name]-1
        f.ClipsDescendants=true
        local image=Instance.new("ImageLabel")
        image.Name="Art";image.BackgroundTransparency=1
        image.Size=UDim2.fromScale(4,4);image.Position=UDim2.fromScale(-(index%4),-(index//4))
        image.Image="rbxassetid://100371667096118";image.Parent=f
        return f
    end
    local rgb=Color3.fromRGB
    local ink,white,gold,rose,blue,mint=rgb(16,12,45),rgb(255,255,242),rgb(255,193,23),rgb(255,66,108),rgb(53,175,255),rgb(76,255,182)
    local function part(x,y,w,h,c,angle,r,outline)
        local o=frame(f,"Layer",UDim2.fromScale(x,y),UDim2.fromScale(w,h),c)
        o.AnchorPoint=Vector2.new(.5,.5);o.Rotation=angle or 0
        o.UICorner.CornerRadius=UDim.new(r or .14,0)
        if outline then stroke(o,ink,outline) end
        if c~=ink and c~=white then
            local g=Instance.new("UIGradient");g.Rotation=82;g.Color=ColorSequence.new(white,rgb(182,170,230));g.Parent=o
        end
    end
    local function dot(x,y,d,c,outline) part(x,y,d,d,c,0,.5,outline) end
    if Themes.themes[name] then
        local t=Themes.themes[name]
        part(.5,.58,.86,.56,t.wall,0,.12,2)
        part(.5,.8,.94,.12,t.floor,0,.14,1)
        part(.5,.57,.41,.47,t.accent,0,.09,2)
        part(.5,.62,.28,.37,ink)
        for _,k in {-1,1} do
            part(.5+k*.335,.48,.18,.6,t.panel,0,.18,1.5)
            part(.5+k*.335,.52,.085,.32,t.accent)
        end
        part(.5,.26,.84,.16,t.accent,0,.12,1.5)
        part(.5,.23,.25,.25,t.accent,45,.14,1.5)
        dot(.5,.23,.11,white)
    elseif name=="chile" then
        f.Rotation=-24
        part(.52,.18,.10,.23,mint,24,.35,1.5)
        part(.6,.11,.16,.08,mint,0,.4)
        local red=rgb(255,54,65)
        for j=0,1 do
            for i=0,8 do
                dot(.44+.005*i*i,.41+i*.055,.43-i*.043+.06*(1-j),if j==0 then ink else red)
            end
        end
        part(.44,.27,.35,.13,colors.lime,-5,.45)
        part(.35,.44,.065,.18,white,9,.45)
    elseif name=="baya" then
        for _,k in {-1,1} do
            part(.5+k*.14,.21,.4,.2,mint,k*-26,.48,1.5)
            dot(.5+k*.185,.51,.46,if k==1 then gold else colors.orange,2)
            dot(.43+k*.185,.43,.095,white)
        end
        dot(.49,.69,.46,rgb(255,135,41),2);dot(.41,.61,.11,white)
    elseif name=="practice" then
        for i,c in {rose,white,rose,white,rose} do dot(.5,.5,1-i*.166,c,if i==1 then 2 else nil) end
    elseif name=="throw" then
        f.Rotation=38
        part(.5,.59,.2,.69,colors.lime,0,.17,2)
        for _,k in {-1,1} do part(.5+k*.15,.34,.56,.23,ink,k*45) end
        for _,k in {-1,1} do part(.5+k*.15,.34,.5,.15,colors.lime,k*45) end
    elseif name=="sol" or name=="luna" then
        local t=Progress.crops[name].color
        part(.58,.23,.48,.22,mint,-30,.5,1)
        part(.5,.6,.56,.56,t,45,if name=="sol" then .5 else .15,2)
        dot(.42,.5,.14,white)
    elseif name=="can" then
        dot(.77,.51,.38,colors.orange,1);dot(.77,.51,.22,ink)
        part(.26,.53,.15,.55,colors.orange,-39,.18,1)
        part(.12,.32,.26,.12,white,-34,.15,1)
        part(.55,.58,.48,.54,colors.orange,0,.19,2)
        part(.55,.36,.56,.13,gold,0,.23,1)
    elseif name=="spray" then
        part(.51,.65,.55,.54,mint,0,.35,2)
        part(.52,.36,.19,.27,blue,0,.18,1)
        part(.33,.22,.57,.16,mint,0,.22,1)
        part(.5,.62,.34,.14,white)
    elseif name=="lamp" then
        dot(.5,.41,.67,rgb(184,112,255),2);dot(.42,.31,.18,white)
        part(.5,.76,.42,.27,blue,0,.22,1.5);part(.5,.73,.43,.07,white)
    elseif name=="drone" then
        for _,k in {-1,1} do
            part(.5+k*.28,.4,.07,.26,white)
            part(.5+k*.28,.31,.42,.12,mint,0,.44,1)
        end
        part(.5,.57,.77,.37,colors.lime,0,.4,2);dot(.5,.57,.24,ink);dot(.5,.57,.13,blue)
    elseif name=="Libro" then
        f.Rotation=-13
        part(.5,.56,.77,.73,rgb(99,55,194),0,.12,2)
        part(.52,.77,.66,.16,white)
        part(.5,.42,.77,.65,rgb(178,101,255),0,.12,2)
        part(.24,.42,.06,.6,ink);part(.57,.37,.27,.27,gold,45,.15,1.5)
        part(.68,.84,.13,.24,rose)
    elseif name=="Tienda" then
        part(.5,.61,.8,.54,rose,0,.22,2)
        for k=-1,1 do part(.5+k*.19,.65,.075,.26,ink) end
        part(.5,.37,.94,.16,rgb(255,128,151),0,.25,2)
        for _,k in {-1,1} do part(.5+k*.2,.23,.10,.42,white,k*34,.45,1.5) end
    elseif name=="Mejoras" or name=="efficiency" then
        f.Rotation=9
        for _,y in {.35,.71} do
            for _,k in {-1,1} do part(.5+k*.17,y,.58,.24,ink,k*38,.13) end
            for _,k in {-1,1} do part(.5+k*.16,y-.02,.5,.15,if y<.5 then mint else colors.lime,k*38,.15) end
        end
    elseif name=="Regalos" then
        for _,k in {-1,1} do part(.5+k*.17,.25,.36,.24,gold,k*-34,.49,2) end
        part(.5,.64,.74,.54,rose,0,.11,2);part(.5,.41,.86,.21,rgb(255,113,153),0,.14,2)
        part(.5,.61,.17,.6,gold);dot(.5,.28,.22,gold,1)
    elseif name=="Archivo" or name=="storage" then
        part(.5,.46,.68,.67,blue,0,.35,2);part(.5,.23,.4,.19,rgb(139,236,255))
        part(.5,.68,.8,.43,rgb(48,119,248),0,.23,2);part(.5,.59,.64,.065,white)
        part(.5,.69,.16,.19,gold,0,.13,1)
    elseif name=="Portal" then
        f.Rotation=19
        for i,c in {ink,rgb(178,88,255),blue,ink,mint,blue} do
            local d=1.08-i*.135;part(.5,.5,d*.76,d,c,0,.5)
        end
        part(.8,.2,.26,.08,gold);part(.8,.2,.08,.31,gold)
    elseif name=="Reactor" then
        part(.5,.5,.65,.65,rgb(49,137,195),45,.15,2)
        dot(.5,.5,.6,ink);dot(.5,.5,.47,mint);dot(.45,.43,.18,white)
    elseif name=="bank" then
        f.Rotation=14
        part(.5,.16,.26,.19,white,0,.1,2);part(.5,.54,.56,.75,blue,0,.14,2)
        for j=0,2 do part(.5,.33+j*.2,.4,.14,mint) end
    elseif name=="coins" then
        dot(.5,.54,.86,rgb(243,129,24),1.5);dot(.5,.46,.85,gold,1.5);dot(.5,.46,.64,rgb(235,134,15))
        part(.5,.46,.33,.33,gold,45,.12);part(.28,.22,.22,.07,white,-40)
    else
        for _,x in {.21,.79} do dot(x,.37,.31,gold,1.5);dot(x,.37,.16,ink) end
        part(.5,.68,.14,.32,gold);part(.5,.86,.57,.14,gold,0,.18,2)
        part(.5,.4,.56,.55,gold,0,.42,2);part(.5,.18,.67,.12,white,0,.2,1)
        part(.5,.4,.21,.21,white,45)
    end
end
local function loadPass()
    if not Progress.goldSalesEnabled or Progress.goldPassId<=0 or passLoading or RunService:IsStudio() then return end
    passLoading=true
    task.spawn(function()
        local ok,info=pcall(function() return Marketplace:GetProductInfo(Progress.goldPassId,Enum.InfoType.GamePass) end)
        if ok and info.IsForSale==true and type(info.PriceInRobux)=="number" then passOffer=info.PriceInRobux else passOffer=nil end
        passLoading=false
    end)
end
local function refreshThemes()
    if mode=="themes" and state and shopRefresh then shopRefresh() end
end
local function openThemes(wheel)
    if not state then return end
    mode="themes";reveal();title.Text="Tienda  /  Mutant Factory"
    local pos=UDim2.fromScale
    local function line(p,n,txt,x,y,w,h,c,m)
        return centered(scaled(label(p,n,txt,pos(x,y),pos(w,h),m,c,true),7,m))
    end
    local function control(p,n,txt,x,y,w,h,c,fn)
        return scaled(button(p,n,txt,pos(x,y),pos(w,h),c,fn),7,16)
    end
    local function status(b,txt,on,c)
        b.Text=txt;b.Active=on;b.AutoButtonColor=on;b.BackgroundColor3=c or (if on then colors.lime else colors.muted)
    end
    local function viewport(p,x,y,w,h,tint)
        local v=Instance.new("ViewportFrame")
        v.Name="Preview";v.Size=pos(w,h);v.Position=pos(x,y)
        v.BackgroundColor3=colors.bg:Lerp(tint,.17);v.Ambient=Color3.fromRGB(190,200,220)
        v.LightColor=Color3.fromRGB(255,246,228);v.LightDirection=Vector3.new(-1,-1,.4)
        v.Parent=p;rounded(v)
        local cam=Instance.new("Camera");cam.Parent=v;v.CurrentCamera=cam;cam.FieldOfView=37
        return v,cam
    end
    local selected=state.theme
    local function draw(tab)
        clear()
        local confirm=nil
        local function buy(key,kind,arg)
            if confirm==key then confirm=nil;action:FireServer(kind,arg) else confirm=key end
            refreshThemes()
        end
        for i,name in {"Bases","Paquetes","Dorado","Ruleta y M"} do
            control(body,"Tab"..i,name,.006+(i-1)*.19,.01,.178,.108,if i==tab then colors.teal elseif i==3 then colors.orange else colors.muted,function() draw(i) end)
        end
        local balance=line(body,"Balance","",.764,.01,.23,.108,colors.lime,20)
        local updates={}
        shopRefresh=function()
            balance.Text=formatNumber(state.coins).." M"
            for _,fn in updates do fn() end
        end
        if tab==4 then
            require(script.Parent.WheelView).draw(body,frame,stroke,emblem,line,control,colors,function() return state end,function() return panel.Visible and mode=="themes" end,partImage)
            return
        end
        if tab==2 then
            for i,k in Progress.kits do
                local card=frame(body,"Kit"..i,pos(.008+(i-1)*.332,.16),pos(.318,.74),colors.bg:Lerp(k.tint,.075))
                stroke(card,k.tint,2)
                line(card,"Title",k.title,0,.015,1,.115,k.tint,21)
                local v,cam=viewport(card,.045,.15,.91,.4,k.tint)
                local model=Visual.drone(i);model.Parent=v
                local cf,size=model:GetBoundingBox()
                cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.38,.22,-1).Unit*math.max(size.X,size.Y,size.Z)*1.85,cf.Position)
                line(card,"Drone","Dron "..k.name,0,.565,1,.1,colors.white,18)
                line(card,"Extra",({" +100 M","+3 bayas","+4 chiles"})[i],0,.67,1,.09,k.tint,16)
                local b=control(card,"Get","",.05,.79,.9,.16,colors.lime,function()
                    if state.kits[i] then confirm=nil;action:FireServer("companion",k.name)
                    elseif k.price==0 then confirm=nil;action:FireServer("kit",i)
                    else buy(i,"kit",i) end
                end)
                table.insert(updates,function()
                    if state.kits[i] then
                        status(b,if state.companion==k.name then "GUARDAR" else "EQUIPAR",true,k.tint)
                    elseif k.food and state.foods[k.food]+k.amount>C.config.foodLimit then
                        status(b,"Libera espacio para "..k.amount,false)
                    elseif k.price==0 then status(b,"RECLAMAR GRATIS",true)
                    elseif state.coins<k.price then status(b,formatNumber(k.price).." M  ·  Saldo insuficiente",false)
                    elseif confirm==i then status(b,"CONFIRMAR  ·  "..formatNumber(k.price).." M",true,colors.orange)
                    else status(b,"COMPRAR  ·  "..formatNumber(k.price).." M",true) end
                end)
            end
            line(body,"Note","Un paquete de cada tipo por cuenta. Los drones son cosméticos.",0,.925,1,.065,colors.muted,15)
            refreshThemes();return
        end
        local gold=tab==3
        local id=if gold then "dorada" elseif selected=="dorada" then "industrial" else selected
        if gold then
            loadPass()
            local c=Themes.themes.dorada.accent
            local card=frame(body,"Premium",pos(.008,.16),pos(.36,.82),Color3.fromRGB(54,40,34))
            stroke(card,c,2)
            emblem(card,"dorada",pos(.5,.23),pos(.84,.39))
            line(card,"Title","Laboratorio dorado",.03,.44,.94,.11,c,22)
            line(card,"Bonus","+15 % de producción",.03,.57,.94,.09,colors.white,17)
            line(card,"Parity","También puedes alcanzar el 15 % con Aurora al completar 15 contratos. Los bonos no se suman.",.075,.7,.85,.25,colors.muted,15)
        else
            for i,key in Themes.order do
                if key=="dorada" then continue end
                local t=Themes.themes[key]
                local card=frame(body,"Lab"..i,pos(.008+((i-1)%2)*.186,.16+math.floor((i-1)/2)*.23),pos(.174,.21),t.wall)
                stroke(card,if key==id then colors.white else t.accent,if key==id then 3 else 1)
                emblem(card,key,pos(.5,.325),pos(.8,.6))
                line(card,"Name",t.name,.02,.63,.96,.32,t.accent,14)
                local pick=Instance.new("TextButton");pick.Name="Pick";pick.Text="";pick.BackgroundTransparency=1;pick.Size=pos(1,1);pick.Parent=card
                pick.Activated:Connect(function() selected=key;draw(1) end)
            end
            control(body,"GardenStore","Visitar a Brote",.008,.857,.36,.12,colors.orange,function()
                action:FireServer("portal","stand");close()
            end)
        end
        local t=Themes.themes[id]
        local view,camera=viewport(body,.39,.16,.6,.405,t.accent)
        stroke(view,t.accent,2)
        local lab={model=view}
        Themes.entrance(lab,-1,Vector3.new(-23,0,0));Themes.finishEntrance(lab,id)
        local base=Instance.new("Part");base.Size=Vector3.new(13,1,49);base.Position=Vector3.new(0,.43,0)
        base.Anchored=true;base.Color=t.floor;base.Parent=view
        local angle=18
        local function orbit(delta)
            angle=math.clamp(angle+delta,-64,64)
            local a=math.rad(angle)
            local target=Vector3.new(0,7,0)
            local ratio=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
            local d=math.max(38,86/math.max(.4,ratio))+9*math.abs(math.sin(a))
            camera.CFrame=CFrame.lookAt(target+Vector3.new(math.cos(a),.18,math.sin(a))*d,target)
        end
        view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() orbit(0) end);orbit(0)
        control(body,"Left","<",.39,.59,.08,.10,t.accent,function() orbit(-22) end)
        control(body,"Right",">",.91,.59,.08,.10,t.accent,function() orbit(22) end)
        line(body,"Name",t.name,.48,.575,.42,.067,t.accent,19)
        line(body,"Info",t.description,.475,.645,.43,.056,colors.white,14)
        local equip=control(body,"Equip","",.39,.728,.6,.123,colors.lime,function()
            if id=="volcanico" and not state.volcano then
                if state.coins>=Themes.price then buy(id,"buyVolcano") end
            elseif id~=state.theme and Themes.canEquip(id,state.contractsDone,state.goldOwned,state.volcano) then
                action:FireServer("equipTheme",id)
            elseif gold and not state.goldOwned and Progress.goldSalesEnabled and passOffer and not RunService:IsStudio() then
                if not pcall(function() Marketplace:PromptGamePassPurchase(player,Progress.goldPassId) end) then message("Compra no disponible") end
            end
        end)
        table.insert(updates,function()
            if id==state.theme then status(equip,"EQUIPADO",false,colors.teal)
            elseif Themes.canEquip(id,state.contractsDone,state.goldOwned,state.volcano) then status(equip,"EQUIPAR",true)
            elseif id=="volcanico" then
                if state.coins<Themes.price then status(equip,"Faltan "..formatNumber(Themes.price-state.coins).." M",false)
                elseif confirm==id then status(equip,"CONFIRMAR  ·  3,500 M",true,colors.orange)
                else status(equip,"COMPRAR  ·  3,500 M",true) end
            elseif gold and passOffer and Progress.goldSalesEnabled then status(equip,tostring(passOffer).." ROBUX",true,colors.orange)
            elseif gold then status(equip,"FUERA DE VENTA",false)
            else status(equip,"BLOQUEADO  ·  "..state.contractsDone.." contratos completados",false) end
        end)
        for i,name in {"Suelo","Pared","Luz"} do
            local b=control(body,"Finish"..i,"",.39+(i-1)*.204,.88,.192,.1,colors.teal,function() action:FireServer("finishLab",i) end)
            table.insert(updates,function()
                local n=state.finishes[i]+1
                b.Text=name.." · "..({"Base","Jade","Lila","Coral"})[n]
                b.BackgroundColor3=({colors.teal,Color3.fromRGB(72,177,187),Color3.fromRGB(175,140,240),Color3.fromRGB(248,137,86)})[n]
            end)
        end
        refreshThemes()
    end
    draw(if wheel==true then 4 elseif selected=="dorada" then 3 else 1)
end

local reactorStatus,reactorOdds,reactorVotes=nil,nil,{}
local function countdown(n) return string.format("%02d:%02d",math.floor(n/60),n%60) end
local function drawEvent()
    local e=marketData and marketData.event
    if not e then return end
    local id=if e.live then e.id else e.nextId
    local spec=Progress.events[id]
    local timer=hud.EventTimer
    timer.Text=(if e.live then "● " else "")..spec.short.."  "..countdown(e.remaining)
    timer.BackgroundColor3=spec.color
    if mode~="events" or not state or not body:FindFirstChild("Clock") then return end
    body.Clock.Text=(if e.live then "EN CURSO" else "PRÓXIMO").."   /   "..spec.name.."   ·   "..countdown(e.remaining)
    body.Clock.TextColor3=spec.color
    body.Rules.Text=string.format("Cosecha +%d    •    Acierto +%d    •    Receta +%d extra",spec.harvest,spec.hit,spec.recipe)
    local mine=0
    for _,r in e.rows do if r.uid==player.UserId then mine=r.score end end
    local score=if e.live then mine else 0
    body.Bar.Fill.Size=UDim2.fromScale(math.min(score/Progress.exclusiveAt,1),1)
    body.Bar.Fill.BackgroundColor3=spec.color
    body.Bar.Fill.Visible=score>0
    body.Prize.Text=(if e.live then score.." pts    /    " else "").."5 pts   +200 M      •      12 pts   +400 M y aspecto      •      20 pts   "..Progress.exclusives[id].name
    body.Board.Title.Text=if e.live then "TU SERVIDOR" else "ÚLTIMA RONDA"
    for i=1,8 do
        local r=e.rows[i]
        local row=body.Board["Rank"..i]
        row.Text=if r then i..".  "..r.name.."  ·  "..r.score elseif i==1 then "Sin participantes" else ""
        row.TextColor3=if r and r.uid==player.UserId then colors.lime else colors.white
    end
    for i,v in Progress.events do
        local card=body["Specimen"..i]
        card.UIStroke.Color=if i==id then v.color else colors.panel
        card.UIStroke.Thickness=if i==id then 3 else 1
        local b=card.Skin
        local owned=state.skins[i]
        b.Text=v.skin..(if state.skin==i then " · Quitar" elseif owned then " · Usar" else " · 12 pts")
        b.Active=owned;b.AutoButtonColor=owned;b.BackgroundColor3=if owned then v.color else colors.muted
        local pet=card.Pet
        local unlocked=state.exclusives[i]
        pet.Text=if not unlocked then "20 pts · Bloqueado" elseif state.companion==Progress.exclusives[i].name then "GUARDAR" else "ACOMPAÑAR"
        pet.Active=unlocked;pet.AutoButtonColor=unlocked;pet.BackgroundColor3=if unlocked then colors.lime else colors.muted
    end
end
local function openEvents()
    mode="events";reveal();title.Text="Eventos globales  /  Colección";clear()
    local pos=UDim2.fromScale
    local function line(parent,name,text,y,h,color)
        return centered(scaled(label(parent,name,text,pos(.015,y),pos(.97,h),16,color,true),7,16))
    end
    line(body,"Clock","Sincronizando...",0,.09,colors.teal)
    line(body,"Rules","",.09,.073,colors.white)
    line(body,"Prize","",.17,.078,colors.lime)
    local bar=frame(body,"Bar",pos(.02,.26),pos(.96,.021),colors.panel)
    frame(bar,"Fill",pos(0,0),pos(0,1),colors.teal)
    local board=frame(body,"Board",pos(.758,.32),pos(.235,.665),colors.panel)
    line(board,"Title","Servidor",.01,.14,colors.teal)
    for i=1,8 do line(board,"Rank"..i,"",.15+(i-1)*.104,.102,colors.white) end
    for i,spec in Progress.events do
        local item=Progress.exclusives[i]
        local card=frame(body,"Specimen"..i,pos(.009+.25*(i-1),.32),pos(.232,.665),colors.bg)
        stroke(card,spec.color,2)
        line(card,"Name",item.name,.02,.10,spec.color)
        line(card,"Event",spec.short,.12,.075,colors.muted)
        local view=Instance.new("ViewportFrame")
        view.Name="Preview";view.Position=pos(.025,.20);view.Size=pos(.95,.45)
        view.BackgroundTransparency=1;view.Ambient=Color3.fromRGB(188,195,215);view.LightDirection=Vector3.new(-1,-1,-1);view.Parent=card
        local model=Visual.exclusive(item);model.Parent=view
        local cf,size=model:GetBoundingBox()
        local camera=Instance.new("Camera");camera.FieldOfView=37;camera.Parent=view;view.CurrentCamera=camera
        local function fit()
            local aspect=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
            local dist=math.max(size.Y,size.X/math.max(.25,aspect))*1.6+size.Z*.32
            camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.44,.23,-1).Unit*dist,cf.Position)
        end
        view:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);fit()
        scaled(button(card,"Skin",spec.skin,pos(.05,.66),pos(.90,.13),colors.muted,function()
            if state and state.skins[i] then action:FireServer("eventSkin",if state.skin==i then 0 else i) end
        end),7,14)
        scaled(button(card,"Pet","20 pts",pos(.05,.82),pos(.90,.15),colors.muted,function()
            if state and state.exclusives[i] then action:FireServer("companion",item.name) end
        end),7,14)
    end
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
        r.buy.Parent.Price.Text=if cost then formatNumber(cost).." M" else "Completada"
        r.buy.Text=if not cost then "MÁXIMO" elseif state.coins>=cost then "COMPRAR" else "Faltan "..formatNumber(cost-state.coins).." M"
        enabled(r.buy,cost~=nil and state.coins>=cost)
    end
end
local function openEvolution()
    if not state then return end
    openPanel("evolution","Renacimiento  /  Carrera científica")
    local level=state.prestige or 0
    local current=Progress.rank(state)
    local nextRank=Progress.ranks[level+1]
    local card=frame(body,"Research",UDim2.fromScale(.01,.015),UDim2.fromScale(.98,.35),colors.panel)
    centered(scaled(label(card,"Rank","RANGO "..level.."   ·   "..current.name.."   +"..current.bonus.."%",UDim2.fromScale(.03,.03),UDim2.fromScale(.94,.3),16,colors.teal,true),10,18))
    centered(scaled(label(card,"Next",if nextRank then nextRank.name.."   +"..nextRank.bonus.."% de producción" else "Rango máximo",UDim2.fromScale(.03,.35),UDim2.fromScale(.94,.55),26,colors.lime,true),12,28))
    local destination=if level==0 then "Desbloquea Jardín Prisma" elseif level==2 then "Desbloquea Observatorio Solar" else "Conservas tus expediciones"
    centered(scaled(label(body,"Access",destination,UDim2.fromScale(.02,.375),UDim2.fromScale(.96,.08),15,colors.orange,true),8,16))
    if not nextRank then
        centered(scaled(label(body,"Master","5 / 5  ·  Explora ambas islas desde Portal.",UDim2.fromScale(.03,.53),UDim2.fromScale(.94,.18),20,colors.white,true),9,20))
        return
    end
    local count=state.contractsDone-state.cycleStart
    local ready=count>=nextRank.contracts and state.coins>=nextRank.cost
    local line=count.."/"..nextRank.contracts.." contratos   ·   "..formatNumber(state.coins).." / "..formatNumber(nextRank.cost).." M"
    centered(scaled(label(body,"Requirements",line,UDim2.fromScale(.02,.46),UDim2.fromScale(.96,.10),17,colors.white,true),9,18))
    local track=frame(body,"Progress",UDim2.fromScale(.06,.57),UDim2.fromScale(.88,.025),colors.panel)
    frame(track,"Fill",UDim2.new(),UDim2.fromScale(math.min(1,count/nextRank.contracts,state.coins/nextRank.cost),1),colors.teal)
    local info=label(body,"Rules","Solo se reinicia el contador del rango. Conservas piezas, mutante, mejoras, estilos, banco y contratos históricos.",UDim2.fromScale(.035,.605),UDim2.fromScale(.93,.16),15,colors.white,true)
    centered(scaled(info,9,16))
    local armed=false
    local confirm
    confirm=button(body,"Confirm",if ready then "RENACER" else "FALTAN REQUISITOS",UDim2.fromScale(.02,.79),UDim2.fromScale(.6,.18),if ready then colors.lime else colors.muted,function()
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
    scaled(button(body,"Evolution","RENACER   ·   "..Progress.rank(state).name.."  +"..Progress.rank(state).bonus.."%   ›",UDim2.fromScale(.02,0),UDim2.fromScale(.96,.12),colors.orange,openEvolution),10,18)
    for i,id in Progress.upgradeOrder do
        local d=Progress.upgrades[id]
        local pos=UDim2.fromScale
        local tint=({colors.lime,colors.teal,Color3.fromRGB(191,155,255)})[i]
        local row=frame(body,"Upgrade_"..id,pos(.016+(i-1)*.33,.16),pos(.308,.816),colors.bg:Lerp(tint,.095))
        stroke(row,tint,2)
        centered(scaled(label(row,"Name",({"Calibración","Batería","Archivo"})[i],pos(.03,.025),pos(.94,.11),20,colors.white,true),9,20))
        local level=centered(scaled(label(row,"Level","",pos(.04,.14),pos(.92,.075),14,tint,true),7,14))
        local disc=frame(row,"Module",pos(.5,.393),pos(.64,.31),colors.bg)
        disc.AnchorPoint=Vector2.new(.5,.5);disc.UICorner.CornerRadius=UDim.new(.5,0)
        Instance.new("UIAspectRatioConstraint",disc);stroke(disc,tint,2)
        emblem(disc,id,pos(.5,.5),pos(.82,.82))
        local bars={}
        for k=1,#d.costs do bars[k]=frame(row,"Level"..k,pos(.14+(k-1)*.25,.58),pos(.22,.022),colors.bg) end
        centered(scaled(label(row,"Effect",({"+10% de producción","+5 min de reserva","+4 espacios"})[i],pos(.025,.627),pos(.95,.09),16,colors.white,true),7,16))
        centered(scaled(label(row,"Price","",pos(.03,.72),pos(.94,.08),16,colors.orange,true),7,16))
        local buy=button(row,"Upgrade","",pos(.065,.827),pos(.87,.135),colors.lime,function()
            local cost=state and Progress.cost(state,id);if cost and state.coins>=cost then action:FireServer("buyUpgrade",id) end
        end);scaled(buy,9,16)
        upgradeCards[id]={level=level,bars=bars,buy=buy}
    end
    refreshUpgrades()
end
local function artwork(parent,page)
    local pos=UDim2.fromScale
    local clip=frame(parent,"Illustration",pos(.5,.5),pos(1,1),colors.bg)
    clip.AnchorPoint=Vector2.new(.5,.5);clip.ClipsDescendants=true
    local aspect=Instance.new("UIAspectRatioConstraint");aspect.AspectRatio=1;aspect.Parent=clip
    local pic=Instance.new("ImageLabel");pic.Name="DrBrote"
    pic.BackgroundTransparency=1;pic.Size=pos(3.11,2.0733)
    pic.Position=pos(-((page-1)%3)*1.03667-.018,-((page-1)//3)*1.03667-.018)
    pic.Image="rbxassetid://85884032739509";pic.Parent=clip
    return pic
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
        r.card.UIStroke.Color=if ready then colors.lime elseif done then colors.teal elseif i==7 then colors.orange else Color3.fromRGB(66,85,114)
        r.status.Text=if done then "✓ RECIBIDA" elseif ready then "DISPONIBLE" else "PENDIENTE"
        r.status.TextColor3=if ready then colors.lime elseif done then colors.teal else colors.muted
        r.card.BackgroundColor3=if ready then Color3.fromRGB(43,76,61) elseif i==7 then Color3.fromRGB(75,56,35) else colors.panel
    end
    rewardStatus.Text=if state.dailyReady then "Tu siguiente recompensa está lista." else "Siguiente recompensa al cambiar el día (UTC)."
    claimDaily.Text=if state.dailyReady then "RECLAMAR +"..formatNumber(Progress.daily[nextDay]).." M" else "RECLAMADA HOY"
    enabled(claimDaily,state.dailyReady)
    communityClaim.Text=if state.communityClaimed then "RECIBIDA" elseif Progress.groupId<=0 then "PRÓXIMAMENTE" else "VERIFICAR Y RECLAMAR"
    enabled(communityClaim,not state.communityClaimed and Progress.groupId>0)
end
local function openRewards()
    if not state then return end
    openPanel("rewards","Suministros diarios");dailyCards={}
    for i,key in {"daily","weekly"} do
        centered(scaled(label(body,key,"",UDim2.fromScale(.01+(i-1)*.5,0),UDim2.fromScale(.48,.085),14,if i==1 then colors.lime else colors.orange,true),7,15))
    end
    for i,amount in Progress.daily do
        local x=if i==7 then .74 else .02+((i-1)%3)*.24
        local y=if i==7 then .10 else .10+math.floor((i-1)/3)*.205
        local card=frame(body,"Day"..i,UDim2.fromScale(x,y),UDim2.fromScale(if i==7 then .24 else .22,if i==7 then .40 else .19),colors.panel)
        stroke(card,if i==7 then colors.orange else Color3.fromRGB(71,95,106),1.5)
        local icon=frame(card,"Art",UDim2.fromScale(.025,.255),UDim2.fromScale(.285,.45),colors.bg)
        if i==7 then
            icon.Position=UDim2.fromScale(.08,.16);icon.Size=UDim2.fromScale(.84,.48)
            artwork(icon,2)
        else
            emblem(icon,if i%3==0 then "Regalos" else "coins",UDim2.fromScale(.5,.5),UDim2.fromScale(.94,.94))
        end
        centered(scaled(label(card,"Day","DÍA "..i,UDim2.fromScale(.04,.03),UDim2.fromScale(.92,.22),14,if i==7 then colors.orange else colors.teal,true),8,15))
        centered(scaled(label(card,"Reward","+"..formatNumber(amount).." M",UDim2.fromScale(.29,.27),UDim2.fromScale(.69,.45),22,colors.white,true),10,24))
        local status=centered(scaled(label(card,"Status","",UDim2.fromScale(.025,.73),UDim2.fromScale(.95,.25),11,colors.muted,true),7,12))
        if i==7 then
            card.Day.Size=UDim2.fromScale(.92,.11);card.Day.Text="DÍA 7  ·  GRAN PREMIO"
            card.Reward.Position=UDim2.fromScale(.04,.66);card.Reward.Size=UDim2.fromScale(.92,.16)
            status.Position=UDim2.fromScale(.025,.84);status.Size=UDim2.fromScale(.95,.12)
        end
        dailyCards[i]={card=card,status=status}
    end
    rewardStatus=scaled(label(body,"DailyStatus","",UDim2.fromScale(.02,.515),UDim2.fromScale(.55,.10),13,colors.muted,true),9,14)
    claimDaily=button(body,"ClaimDaily","",UDim2.fromScale(.59,.52),UDim2.fromScale(.39,.10),colors.lime,function() if state and state.dailyReady then action:FireServer("claimDaily") end end);scaled(claimDaily,9,14)
    local community=frame(body,"Community",UDim2.fromScale(.02,.65),UDim2.fromScale(.96,.33),Color3.fromRGB(36,63,77));stroke(community,colors.teal)
    scaled(label(community,"Name","COMUNIDAD DE LA FÁBRICA",UDim2.fromScale(.03,.03),UDim2.fromScale(.94,.25),17,colors.teal,true),10,17)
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
    end);scaled(communityClaim,8,13)
    if Progress.groupId<=0 then
        join.Visible=false;communityClaim.Visible=false
        local banner=frame(community,"Banner",UDim2.fromScale(.015,.055),UDim2.fromScale(.23,.89),colors.bg)
        artwork(banner,5)
        community:FindFirstChild("Name").Position=UDim2.fromScale(.27,.09)
        community:FindFirstChild("Name").Size=UDim2.fromScale(.71,.25)
        community.Reward.Position=UDim2.fromScale(.27,.38);community.Reward.Size=UDim2.fromScale(.71,.25)
        scaled(label(community,"Hint","Próximamente  ·  Te avisaremos cuando abra la comunidad.",UDim2.fromScale(.27,.68),UDim2.fromScale(.71,.24),13,colors.muted,true),7,14)
    end
    refreshRewards()
end
local function scroller(parent,pos,size)
    local f=Instance.new("ScrollingFrame");f.Position=pos;f.Size=size;f.BackgroundTransparency=1;f.BorderSizePixel=0;f.ScrollBarThickness=5;f.AutomaticCanvasSize=Enum.AutomaticSize.Y;f.CanvasSize=UDim2.new();f.Parent=parent
    local layout=Instance.new("UIListLayout");layout.Padding=UDim.new(0,6);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=f
    return f
end
local inventoryList,rankList,inventoryHeader=nil,nil,nil
local function refreshInventory()
    if mode~="inventory" or not state then return end
    local filter=inventoryList:GetAttribute("Slot") or 0
    local keys={tostring(filter)};for _,u in state.units do keys[#keys+1]=u.id..":"..u.status end;local sig=table.concat(keys,"|")
    inventoryHeader.Text=#state.units.."/"..state.capacity.." piezas  ·  "..state.pending.." en tránsito  ·  Galería "..(if state.deck then "abierta" else formatNumber(Progress.deckPrice).." M")
    if listSignature==sig then return end;listSignature=sig
    for _,child in inventoryList:GetChildren() do if child:IsA("Frame") then child:Destroy() end end
    local sorted=table.clone(state.units)
    table.sort(sorted,function(a,b)
        local x,y=C.parts[a.part],C.parts[b.part]
        if x.slotIndex~=y.slotIndex then return x.slotIndex<y.slotIndex end
        return x.rank>y.rank
    end)
    for i,u in sorted do
        local d=C.parts[u.part];local t=C.tiers[d.tier]
        if filter~=0 and d.slotIndex~=filter then continue end
        local r=frame(inventoryList,"Unit"..i,UDim2.new(),UDim2.new(1,-7,0,62),colors.panel:Lerp(t.color,.09));r.LayoutOrder=i
        stroke(r,t.color,1)
        local preview=partImage(r,u.part,true)
        preview.Size=UDim2.fromScale(.135,.86)
        frame(r,"Rarity",UDim2.fromScale(0,0),UDim2.fromScale(.015,1),t.color)
        scaled(label(r,"Part","#"..d.rank.." "..d.name,UDim2.fromScale(.18,.05),UDim2.fromScale(.46,.48),15,t.color,true),10,16)
        scaled(label(r,"Type",C.slots[d.slotIndex].." · "..t.name.."  |  +"..d.rate.." M/s",UDim2.fromScale(.18,.55),UDim2.fromScale(.46,.42),11,colors.muted),8,12)
        local status=if u.status=="pending" then "SIN DEPOSITAR" elseif u.status=="installed" then "INSTALADA" else "PROTEGIDA"
        centered(scaled(label(r,"Status",status,UDim2.fromScale(.65,.10),UDim2.fromScale(.33,.80),12,if u.status=="pending" then colors.orange else colors.lime,true),8,13))
    end
end
local function genetics(index,cinema)
    if not state then return end
    local spec=Progress.genes[index]
    local saved=state.genes[spec.name]
    local recipe=Progress.splice(state.album,index)
    local pos=UDim2.fromScale
    local tone=spec.color
    openPanel("genetics","Investigación genética")
    local function line(parent,name,txt,x,y,w,h,color,cap)
        return centered(scaled(label(parent,name,txt,pos(x,y),pos(w,h),cap,color,true),7,cap))
    end
    line(body,"Heading","CRUCES   /   "..string.format("%02d",#Progress.genes),.01,.01,.29,.08,colors.muted,14)
    for j,g in Progress.genes do
        local y=.11+(j-1)*.218
        local card=frame(body,"Gene"..j,pos(.012,y),pos(.282,.192),if j==index then colors.panel:Lerp(g.color,.18) else colors.panel)
        if j==index then stroke(card,g.color,2) end
        frame(card,"Line",pos(.025,.16),pos(.018,.68),g.color)
        line(card,"Name",g.name,.07,.08,.9,.46,g.color,20)
        line(card,"Material",if state.genes[g.name] then "✓  "..g.variant else g.variant,.07,.56,.9,.31,colors.white,13)
        local hit=Instance.new("TextButton");hit.Name="Choose";hit.Size=pos(1,1);hit.Text="";hit.BackgroundTransparency=1;hit.Parent=card
        hit.Activated:Connect(function() if not cinema and j~=index then genetics(j,false) end end)
    end
    local balance=line(body,"Balance","",.01,.8,.29,.12,colors.lime,19)
    line(body,"Currency","MUTACOINS",.01,.91,.29,.06,colors.muted,11)
    local lab=frame(body,"Preview",pos(.32,.015),pos(.666,.73),Color3.fromRGB(9,20,42))
    stroke(lab,tone,1.5)
    local view=Instance.new("ViewportFrame");view.Name="Chamber";view.Position=pos(.025,.125);view.Size=pos(.95,.65)
    view.BackgroundTransparency=1;view.Ambient=Color3.fromRGB(198,208,231);view.LightColor=Color3.new(1,1,1)
    local cam=Instance.new("Camera");cam.FieldOfView=35;cam.Parent=view;view.CurrentCamera=cam;view.Parent=lab
    local function specimen(parts,id)
        local m=Visual.build(parts,id,Vector3.zero,1)
        local cf,s=m:GetBoundingBox()
        local scale=4.8/math.max(s.X,s.Y,s.Z)
        m:ScaleTo(scale);cf=m:GetBoundingBox()
        local offset=cf:ToObjectSpace(m:GetPivot())
        m:PivotTo(offset);m.Parent=view
        return function(at) m:PivotTo(at*offset) end,m
    end
    local pose,result=specimen(if saved then saved.parts else recipe or {1,2,3,4},spec.name)
    local heading=line(lab,"Name",spec.name.."   /   "..spec.variant,.025,.01,.95,.11,tone,20)
    for j,id in {spec.a,spec.b} do
        local known=state.album[id]~=nil
        line(lab,"Parent"..j,id..(if known then "  ✓" else "  ·  pendiente"),.02+(j-1)*.50,.78,.46,.095,if known then colors.lime else colors.muted,14)
    end
    line(lab,"Hint",if saved or recipe then "Acompañante visual  ·  Conservas ambos originales" else "Vista de ejemplo  ·  Descubre ambos en el álbum",.02,.89,.96,.08,colors.muted,12)
    local confirm
    local function price()
        if not state or not confirm.Parent then return end
        balance.Text=formatNumber(state.coins).." M"
        local can=not cinema and (saved~=nil or (recipe~=nil and state.coins>=spec.price))
        enabled(confirm,can)
        confirm.Text=if cinema then "FUSIÓN EN CURSO" elseif saved then (if state.companion==spec.name then "GUARDAR ACOMPAÑANTE" else "EQUIPAR GRATIS") else (if not recipe then "BLOQUEADO" elseif can then "FUSIONAR" else "SALDO INSUFICIENTE").."   ·   "..formatNumber(spec.price).." M"
    end
    confirm=scaled(button(body,"Fuse","",pos(.32,.79),pos(.666,.18),tone,function()
        if cinema then return end
        if saved then action:FireServer("companion",spec.name)
        elseif recipe and state.coins>=spec.price then action:FireServer("fuse",index) end
    end),8,17)
    price()
    task.spawn(function()
        local start=time()
        local left,a,right,b
        if cinema and recipe then
            left,a=specimen(state.album[spec.a].parts,spec.a)
            right,b=specimen(state.album[spec.b].parts,spec.b)
            result.Parent=nil
        end
        local nextPrice=0
        while view.Parent and lab.Parent and mode=="genetics" do
            local t=time()-start
            local aspect=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
            local distance=10.8/math.min(1,math.max(.2,aspect))
            if cinema and t<1.55 and left then
                local f=t/1.55
                heading.Text="Entrelazando ADN   ·   "..math.floor(f*100).."%"
                local x=3.1*(1-f*f)
                local y=math.sin(f*math.pi*2)*.64
                left(CFrame.new(-x,y,0)*CFrame.Angles(0,-.45+f*6.28,0))
                right(CFrame.new(x,-y,0)*CFrame.Angles(0,.45-f*6.28,0))
                distance*=1.55-.47*f
            else
                if a then a:Destroy();b:Destroy();a=nil;result.Parent=view end
                local f=if cinema then math.clamp((t-1.55)/1.45,0,1) else 1
                if cinema then
                    heading.Text="¡Fusión completada!   ·   "..spec.name
                    distance*=1+.28*(1-f)^3
                    if f==1 then cinema=false;price() end
                end
                pose(CFrame.new(0,.11*math.sin(t*2),0)*CFrame.Angles(0,.48*math.sin(t*.86)+6.28*(1-f)^3,0))
            end
            cam.CFrame=CFrame.lookAt(Vector3.new(0,1.2,-distance),Vector3.zero)
            if t>=nextPrice then price();nextPrice=t+.25 end
            task.wait(if player:GetAttribute("MFQuality")==1 then .05 else .025)
        end
        if not result.Parent then result:Destroy() end
    end)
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
        if entry then
            b.Size=pos(.52,.18)
            local follow=state.companion==id
            scaled(button(card,"Follow",if follow then "Guardar" else "Seguirme",pos(.59,.79),pos(.37,.18),if follow then colors.orange else colors.lime,function()
                action:FireServer("companion",id);close()
            end),7,14)
        end
    end
    scaled(button(body,"Back","Volver a piezas",pos(.005,.84),pos(.308,.15),colors.teal,openInventory),8,15)
    scaled(button(body,"AlbumPage",if hybrid then "Formas" else "Híbridos",pos(.33,.84),pos(.22,.15),colors.teal,function()
        openAlbum(if hybrid then 1 else 2)
    end),8,15)
    local tip=if state.recipe>0 then "Cambiar receta reinicia el progreso "..state.recipe.."/3." else "Nivel 2 +5%  |  Nivel 3 +10%"
    centered(scaled(label(body,"Tip",count.."/5  •  "..tip,pos(.56,.825),pos(.43,.17),14,colors.white,true),8,14))
end
openInventory=function()
    openPanel("inventory","Almacén · Piezas")
    inventoryHeader=scaled(label(body,"Summary","Cargando",UDim2.fromScale(.02,0),UDim2.fromScale(.47,.12),15,colors.teal,true),8,15)
    scaled(button(body,"Series","Series",UDim2.fromScale(.50,0),UDim2.fromScale(.22,.125),colors.teal,function()
        openPanel("series","Marea y eclipse   /   Series")
        local pos=UDim2.fromScale
        for j,base in {28,32} do
            local d=C.parts[base+1]
            local tier=C.tiers[d.tier]
            local card=frame(body,d.family,pos(.015+(j-1)*.495,.02),pos(.475,.78),colors.panel)
            stroke(card,tier.color,2)
            local count=0
            for k=1,4 do
                local known=found(base+k)
                if known then count+=1 end
                frame(card,"Segment"..k,pos(.05+(k-1)*.23,.92),pos(.21,.025),if known then tier.color else colors.muted)
            end
            centered(scaled(label(card,"Name",d.family,pos(.03,.02),pos(.94,.12),22,tier.color,true),10,24))
            local view=Instance.new("ViewportFrame");view.Size=pos(.92,.56);view.Position=pos(.04,.17)
            view.BackgroundColor3=if j==1 then Color3.fromRGB(14,58,77) else Color3.fromRGB(38,29,75)
            view.Ambient=Color3.fromRGB(205,215,239);view.Parent=card;rounded(view)
            local model=Visual.build({base+1,base+2,base+3,base+4},nil,Vector3.zero,1);model.Parent=view
            local cf,size=model:GetBoundingBox()
            local camera=Instance.new("Camera");camera.FieldOfView=39;camera.Parent=view;view.CurrentCamera=camera
            local function fit()
                local aspect=view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y)
                local distance=math.max(size.Y,(size.X+.3*size.Z)/math.max(.15,aspect))*1.6+size.Z*.42
                camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(if j==1 then .28 else -.28,.16,-1).Unit*distance,cf.Position)
            end
            view:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);fit()
            centered(scaled(label(card,"Progress",tier.name.."   /   "..count.." de 4 descubiertas",pos(.03,.76),pos(.94,.12),15,colors.white,true),8,16))
        end
        button(body,"Back","Volver",pos(.015,.84),pos(.23,.14),colors.teal,openInventory)
        scaled(label(body,"Tip","Combina sus piezas con las de cualquier otro mutante.",pos(.27,.84),pos(.715,.14),15,colors.white,true),8,16)
    end),8,15)
    scaled(button(body,"Mutants","Mutantes  >",UDim2.fromScale(.74,0),UDim2.fromScale(.24,.125),colors.lime,openAlbum),8,15)
    inventoryList=scroller(body,UDim2.fromScale(.02,.275),UDim2.fromScale(.96,.70))
    local tabs={}
    for i,name in {"Todas","Cabeza","Torso","Locomoción","Accesorio"} do
        tabs[i]=scaled(button(body,"Slot"..i,name,UDim2.fromScale(.02+(i-1)*.194,.15),UDim2.fromScale(.18,.095),if i==1 then colors.lime else colors.muted,function()
            for k,b in tabs do b.BackgroundColor3=if i==k then colors.lime else colors.muted end
            inventoryList:SetAttribute("Slot",i-1);inventoryList.CanvasPosition=Vector2.zero
            refreshInventory()
        end),8,14)
    end
    refreshInventory()
end
local podium={}
local function refreshRanks()
    if state then
        local m=Progress.milestones(state)
        local ready=0
        for i,spec in Progress.medals do
            if not state.medals[i] and m[spec.key]>=spec.need then ready+=1 end
        end
        if podium.ready and ready>podium.ready and not mode then
            task.delay(3.7,function()
                if not mode and not notice.Visible and podium.ready>0 then message("¡Logro listo! Abre Top y entra en Medallas.") end
            end)
        end
        podium.ready=ready
        if mode=="ranks" and podium.refresh then podium.refresh(m) end
    end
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
        local vals={i..". "..r.name,tostring(r.rate),formatNumber(r.coins),tostring(r.found).."/"..#C.parts,(C.tiers[r.rarity] and C.tiers[r.rarity].name or "-")}
        local widths={.31,.17,.20,.12,.20};local x=.015
        for k,v in vals do scaled(label(line,"Stat"..k,v,UDim2.fromScale(x,.06),UDim2.fromScale(widths[k]-.015,.88),13,if k==5 and C.tiers[r.rarity] then C.tiers[r.rarity].color else colors.white,true),8,14);x+=widths[k] end
    end
end
local function renderGlobal(data)
    podium.cache=data
    podium.nextRead=time()+60
    for _,board in data do
        if board.message~="" then podium.nextRead=time()+10 end
    end
    if mode=="worldTop" and podium.render then podium.render(data) end
end
do
    local pos=UDim2.fromScale
    local function textAt(parent,name,value,x,y,w,h,color)
        return centered(scaled(label(parent,name,value,pos(x,y),pos(w,h),16,color,true),8,16))
    end
    function trade.list()
        openPanel("partners","Intercambio  /  Este servidor")
        textAt(body,"Info","Cambia una pieza comprada y almacenada por otra. Ambos deben tener base.",.02,.01,.96,.14,colors.teal)
        local list=scroller(body,pos(.02,.18),pos(.96,.8))
        local n=0
        for _,other in Players:GetPlayers() do
            if other==player then continue end
            n+=1
            local row=frame(list,"Partner",pos(0,0),UDim2.new(.98,0,0,54),colors.panel)
            textAt(row,"Username","@"..other.Name,.02,.08,.56,.84,colors.white)
            scaled(button(row,"Invite","INVITAR",pos(.6,.1),pos(.38,.8),colors.teal,function()
                action:FireServer("trade","invite",other.UserId)
            end),8,15)
        end
        if n==0 then textAt(body,"Empty","Cuando entre otra persona, vuelve a abrir esta lista.",.08,.4,.84,.2,colors.muted) end
    end
    local function offer(name,titleText,x,item,accent)
        local card=frame(body,name,pos(x,.02),pos(.47,.34),colors.panel)
        textAt(card,"Title",titleText,.46,.06,.52,.22,accent)
        if item then
            local d=C.parts[item.part]
            partImage(card,item.part,true)
            textAt(card,"Name",d.name,.46,.31,.52,.29,colors.white)
            textAt(card,"Rate",C.tiers[d.tier].name.." · +"..d.rate.." M/s",.46,.64,.52,.25,colors.lime)
        else
            textAt(card,"Empty","Sin oferta",.04,.37,.92,.4,colors.muted)
        end
    end
    function trade.draw(d)
        trade.token=d.token
        openPanel("trade","Intercambio  /  @"..d.other)
        local function send(verb,value) action:FireServer("trade",verb,d.token,d.rev,value) end
        local function control(name,value,x,w,color,verb)
            return scaled(button(body,name,value,pos(x,.84),pos(w,.14),color,function() send(verb) end),8,16)
        end
        if d.phase~="saving" then control("Cancel","CANCELAR",.015,.28,colors.red,"cancel") end
        local clock=textAt(body,"Time","",.80,.38,.18,.09,colors.orange)
        task.spawn(function()
            for n=d.seconds,0,-1 do
                if not clock.Parent or d.phase=="saving" then return end
                clock.Text=n.." s";task.wait(1)
            end
        end)
        if d.phase=="invite" then
            textAt(body,"Request",if d.receiver then "@"..d.other.." quiere intercambiar contigo" else "Esperando a @"..d.other,.04,.12,.92,.17,colors.teal)
            textAt(body,"Terms","Aceptar abre la mesa. Ambos revisarán y confirmarán las dos piezas antes del cambio.",.08,.48,.84,.21,colors.white)
            if d.receiver then control("Accept","VER OFERTAS",.32,.66,colors.lime,"accept") end
            return
        end
        offer("Give","ENTREGAS",.015,d.mine,colors.orange)
        offer("Receive","RECIBES",.515,d.theirs,colors.teal)
        if d.phase=="saving" then
            textAt(body,"Saving","Guardando las dos piezas…",.04,.5,.92,.24,colors.lime)
            return
        end
        local review=d.phase=="review"
        local same=d.mine and d.theirs and d.mine.part==d.theirs.part
        textAt(body,"Stage",if same then "Elijan piezas diferentes" elseif d.accepted then "Tu compañero ya confirmó" elseif review then "2 / 2   Revisa ambas piezas antes de confirmar" else "1 / 2   Elige una pieza del almacén",.01,.38,.78,.09,colors.white)
        local list=scroller(body,pos(.02,.49),pos(.96,.32))
        for _,u in d.items do
            local data=C.parts[u.part]
            local chosen=d.mine and d.mine.id==u.id
            local opt=button(list,"Item",data.name.."   ·   +"..data.rate.." M/s"..(if chosen then "   ✓" else ""),pos(0,0),UDim2.new(.98,0,0,38),if chosen then colors.teal else colors.muted,function()
                if not chosen then send("offer",u.id) end
            end)
            scaled(opt,8,15)
        end
        local confirm=control("Confirm",if d.voted then "ESPERANDO CONFIRMACIÓN" elseif review then "CONFIRMAR INTERCAMBIO" else "REVISAR OFERTAS",.32,.66,colors.lime,"confirm")
        local canConfirm=d.mine~=nil and d.theirs~=nil and not d.voted and not same
        enabled(confirm,canConfirm and not review)
        if canConfirm and review then
            confirm.Text="REVISA LAS DOS PIEZAS"
            task.delay(1.2,function()
                if confirm.Parent then confirm.Text="CONFIRMAR INTERCAMBIO";enabled(confirm,true) end
            end)
        end
    end
end
local function openRanks()
    if not state then return end
    local pos=UDim2.fromScale
    local function line(p,n,s,x,y,w,h,c,m)
        return centered(scaled(label(p,n,s,pos(x,y),pos(w,h),m,c,true),7,m))
    end
    local function btn(p,n,s,x,y,w,h,c,fn)
        return scaled(button(p,n,s,pos(x,y),pos(w,h),c,fn),7,16)
    end
    local function page(tab,category)
        openPanel("ranks","Top   /   "..({"Mi perfil","Medallas y títulos","Este servidor","Mundial"})[tab])
        rankList=nil;podium.refresh=nil
        for i,name in {"Mi perfil","Medallas","Servidor","Mundial"} do
            btn(body,"Tab"..i,name,.01+(i-1)*.248,.012,.234,.11,if tab==i then colors.teal else colors.muted,function() page(i,1) end)
        end
        if tab==1 then
            local card=frame(body,"Identity",pos(.01,.17),pos(.303,.81),Color3.fromRGB(27,45,72))
            stroke(card,colors.teal,2)
            local portrait=Instance.new("ImageLabel")
            portrait.Size=pos(.85,.41);portrait.AnchorPoint=Vector2.new(.5,.5);portrait.Position=pos(.5,.245)
            portrait.Image="rbxthumb://type=AvatarHeadShot&id="..player.UserId.."&w=150&h=150"
            portrait.BackgroundColor3=colors.bg;portrait.Parent=card;rounded(portrait,90)
            Instance.new("UIAspectRatioConstraint",portrait)
            line(card,"User",player.DisplayName,.03,.478,.94,.1,colors.white,20)
            local badge=line(card,"Title","",.025,.59,.95,.1,colors.orange,17)
            local see=btn(card,"OpenMedals","",.055,.77,.89,.174,colors.lime,function() page(2,1) end)
            local stats={}
            for i,name in {"Producción","Mutacoins","Piezas únicas","Contratos","Formas","Híbridos","Renacimientos","Cobros diarios"} do
                local tile=frame(body,"Stat"..i,pos(.337+((i-1)%2)*.334,.17+math.floor((i-1)/2)*.207),pos(.319,.177),colors.panel)
                line(tile,"Label",name,.02,.05,.96,.35,colors.muted,14)
                stats[i]=line(tile,"Amount","",.02,.41,.96,.53,if i<=2 then colors.lime else colors.white,22)
            end
            podium.refresh=function(m)
                local spec=Progress.medals[state.badge]
                badge.Text=if spec then "★  "..spec.title else "Sin título"
                badge.TextColor3=if spec then spec.color else colors.muted
                see.Text="MEDALLAS   "..m.claimed.." / "..#Progress.medals
                for i,v in {state.rate.." M/s",formatNumber(state.coins).." M",m.parts.." / "..#C.parts,m.contracts,m.forms,m.hybrids,m.rebirths,state.dailyCount} do
                    stats[i].Text=tostring(v)
                end
            end
        elseif tab==2 then
            local cards={}
            for i,spec in Progress.medals do
                local card=frame(body,"Medal"..i,pos(.01+((i-1)%3)*.331,.165+math.floor((i-1)/3)*.425),pos(.315,.39),colors.bg:Lerp(spec.color,.115))
                stroke(card,spec.color,1.5)
                emblem(card,spec.icon,pos(.17,.24),pos(.25,.36))
                line(card,"Title",spec.title,.305,.057,.67,.205,spec.color,18)
                line(card,"Task",spec.goal,.30,.27,.68,.16,colors.white,13)
                local track=frame(card,"Track",pos(.065,.51),pos(.61,.055),colors.bg)
                local bar=frame(track,"Progress",pos(0,0),pos(0,1),spec.color)
                local count=line(card,"Count","",.69,.45,.28,.17,colors.white,13)
                local get=btn(card,"Get","",.055,.66,.89,.264,colors.lime,function()
                    action:FireServer("medal",i,state.medals[i])
                end)
                cards[i]=function(m)
                    local n=math.min(spec.need,m[spec.key])
                    count.Text=n.." / "..spec.need
                    bar.Visible=n>0;bar.Size=pos(n/spec.need,1)
                    local owned=state.medals[i]
                    get.Active=owned or n==spec.need;get.AutoButtonColor=get.Active
                    get.Text=if state.badge==i then "OCULTAR TÍTULO" elseif owned then "EQUIPAR TÍTULO" elseif get.Active then "RECLAMAR  +"..spec.reward.." M" else "Premio  ·  "..spec.reward.." M"
                    get.BackgroundColor3=if owned then spec.color elseif get.Active then colors.lime else colors.muted
                end
            end
            podium.refresh=function(m) for _,fn in cards do fn(m) end end
        elseif tab==3 then
            btn(body,"Trade","INTERCAMBIAR",.642,.152,.345,.106,colors.orange,trade.list)
            line(body,"Order","Orden por producción por segundo",.01,.152,.612,.106,colors.white,15)
            local h=frame(body,"Columns",pos(.014,.288),pos(.972,.096),colors.panel)
            local x=.015;local widths={.31,.17,.20,.12,.20}
            for k,v in {"PERSONAS","M/s","MUTACOINS","LIBRO","RAREZA"} do
                scaled(label(h,"Heading"..k,v,pos(x,0),pos(widths[k]-.015,1),12,colors.teal,true),7,13);x+=widths[k]
            end
            rankList=scroller(body,pos(.014,.402),pos(.972,.58))
        else
            mode="worldTop"
            for i,name in {"Contratos","Mutacoins","Medallas"} do
                btn(body,"Board"..i,name,.01+(i-1)*.331,.162,.315,.096,if category==i then colors.orange else colors.muted,function() page(4,i) end)
            end
            local status=line(body,"Status","Consultando los diez primeros…",.015,.27,.97,.095,colors.muted,14)
            local list=scroller(body,pos(.014,.38),pos(.972,.6))
            podium.render=function(result)
                local data=result[category]
                for _,v in list:GetChildren() do if v:IsA("Frame") then v:Destroy() end end
                local unit=({" contratos"," M"," medallas"})[category]
                local personal=({state.contractsDone,state.coins,Progress.milestones(state).claimed})[category]
                status.Text=if data.message~="" then data.message elseif #data.rows==0 then "Aún no hay registros" else "Top 10   ·   Último guardado   /   Tú ahora   "..formatNumber(personal)..unit
                for i,row in data.rows do
                    local tint=({colors.orange,Color3.fromRGB(194,221,255),Color3.fromRGB(246,160,112)})[i] or colors.muted
                    local tile=frame(list,"Rank"..i,UDim2.new(),UDim2.new(1,-8,0,46),if row.uid==player.UserId then Color3.fromRGB(28,88,93) else colors.panel)
                    tile.LayoutOrder=i
                    line(tile,"Place","#"..i,.015,.08,.105,.84,tint,19)
                    scaled(label(tile,"User",row.name,pos(.15,0),pos(.48,1),16,colors.white,true),8,16)
                    line(tile,"Score",formatNumber(row.total)..unit,.64,.08,.35,.84,tint,16)
                end
            end
            if podium.cache then podium.render(podium.cache) end
            if time()>=(podium.nextRead or 0) then
                podium.nextRead=time()+(if podium.cache then 60 else 3);action:FireServer("worldTop")
            end
            task.delay(5,function()
                if status.Parent and not podium.cache then status.Text="Sin respuesta. Pulsa Mundial para volver a consultar." end
            end)
        end
        refreshRanks()
    end
    page(1,1)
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
    local earned=state.coins-state.premium
    local n=state.gardenTool
    local tool=Progress.gardenTools[n]
    body.Current.Text=tool.name.." · x2 "..tool.double.."%  /  x3 "..tool.triple.."%  ·  "..formatNumber(earned).." M de fábrica para semillas y herramientas"
    local boost=body.Fertilizer
    boost.Text=if state.fertilizer>0 then "Abono · "..countdown(state.fertilizer) else "Abono · 120 M"
    enabled(boost,state.fertilizer==0 and state.coins>=120)
    local seeds=body.Seeds
    seeds.Text=if state.seedUses>0 then "Semillas · "..state.seedUses.." usos" else "Semillas · 350 M"
    enabled(seeds,state.seedUses==0 and earned>=Progress.seedPrice)
    body.Help.Text="Variantes: "..(10+(if state.rain then 10 else 0)+(if state.seedUses>0 then 10 else 0)).."% · Semillas +10 puntos (10 usos) · Abono x2 crecimiento (3 min en sesión)"
    for i,b in gardenRows do
        local t=Progress.gardenTools[i]
        local canBuy=i==n+1 and earned>=t.price
        enabled(b,canBuy)
        b.Text=if i==n then "EQUIPADA" elseif i<n then "OBTENIDA" elseif i>n+1 then "NIVEL "..(i-1).." PRIMERO" elseif canBuy then "COMPRAR" else "FALTAN "..formatNumber(t.price-earned).." M"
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
        emblem(card,key,pos(.10,.5),pos(.17,.9))
        scaled(label(card,"Name","Semilla "..crop.name.."  •  "..crop.tier,pos(.21,.05),pos(.77,.47),18,crop.color,true),9,18)
        scaled(label(card,"Time","Nueva jardinera  |  Cosecha cada "..crop.seconds.." s",pos(.21,.52),pos(.77,.39),14,colors.white,true),8,14)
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
        emblem(f,({"can","spray","lamp","drone"})[i],UDim2.fromScale(.10,.5),UDim2.fromScale(.13,.88))
        scaled(label(f,"Tool",t.name.." · "..formatNumber(t.price).." M",UDim2.fromScale(.18,.05),UDim2.fromScale(.49,.46),17,color,true),9,18)
        scaled(label(f,"Odds","x1  "..(100-t.double-t.triple).."%     x2  "..t.double.."%     x3  "..t.triple.."%",UDim2.fromScale(.18,.51),UDim2.fromScale(.49,.4),14,colors.white,true),9,15)
        gardenRows[i]=scaled(button(f,"Buy","",UDim2.fromScale(.69,.18),UDim2.fromScale(.29,.64),colors.lime,function()
            if state.gardenTool+1==i and state.coins>=t.price then action:FireServer("buyTool",i) end
        end),8,14)
    end
    scaled(button(body,"Seeds","Semillas",UDim2.fromScale(.01,.87),UDim2.fromScale(.26,.125),colors.lime,function()
        if state.seedUses==0 and state.coins>=Progress.seedPrice then action:FireServer("buyTool","seeds") end
    end),8,15)
    scaled(button(body,"Fertilizer","",UDim2.fromScale(.28,.87),UDim2.fromScale(.24,.125),colors.lime,function()
        if state.fertilizer==0 and state.coins>=120 then action:FireServer("buyTool","fertilizer") end
    end),8,14)
    scaled(label(body,"Help","",UDim2.fromScale(.54,.863),UDim2.fromScale(.45,.13),13,colors.muted,true),8,14)
    refreshGarden()
end
local function openPortal()
    if not state then return end
    openPanel("portal","Portal  /  Expediciones")
    local pos=UDim2.fromScale
    local function line(parent,name,t,x,y,w,h,color)
        return centered(scaled(label(parent,name,t,pos(x,y),pos(w,h),16,color,true),8,17))
    end
    line(body,"Intro","Analiza las 3 muestras de cada isla para desbloquear su estela.",.01,0,.98,.085,colors.white)
    for i,z in Progress.zones do
        local card=frame(body,"Zone"..i,pos(.015+(i-1)*.49,.105),pos(.475,.515),colors.bg)
        stroke(card,z.color,2)
        local unlocked=Progress.zoneOpen(state,i)
        local mask=state.surveys[i]
        local count=Progress.samples(mask)
        local map=workspace:FindFirstChild("MutantFactoryMap")
        local island=map and map:FindFirstChild(z.key)
        local source=island and island:FindFirstChild(if i==1 then "PrismBloom" else "Helios")
        if source then
            local view=Instance.new("ViewportFrame")
            view.Name="Preview";view.BackgroundTransparency=1;view.Position=pos(.01,.04);view.Size=pos(.38,.60)
            view.Ambient=Color3.fromRGB(187,192,219);view.LightDirection=Vector3.new(-1,-1,1);view.Parent=card
            local model=source:Clone();model.Parent=view
            local cf,size=model:GetBoundingBox()
            local cam=Instance.new("Camera");cam.FieldOfView=38
            cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.34,.38,1).Unit*math.max(size.X,size.Y,size.Z)*1.85,cf.Position)
            cam.Parent=view;view.CurrentCamera=cam
        else
            line(card,"Symbol",if i==1 then "◆" else "☀",.02,.11,.34,.40,z.color)
        end
        line(card,"Title",z.name,.385,.05,.61,.17,z.color)
        line(card,"Reward",if count==3 then "Estela "..z.trail else "+"..formatNumber(z.prize).." M · "..z.trail,.39,.245,.60,.135,colors.white)
        for j=1,3 do
            local scanned=bit32.btest(mask,bit32.lshift(1,j-1))
            local segment=frame(card,"Sample"..j,pos(.4+(j-1)*.193,.45),pos(.17,.14),if scanned then z.color else colors.panel)
            line(segment,"Number",if scanned then "✓" else tostring(j),0,0,1,1,if scanned then colors.bg else colors.muted)
        end
        local travel=scaled(button(card,"Travel",if unlocked then "VIAJAR" else "RENACER  ·  "..z.rank,pos(.035,.69),pos(if count==3 then .43 else .93,.25),z.color,function()
            if unlocked then action:FireServer("portal",z.key);close() else openEvolution() end
        end),8,16)
        if count==3 then
            scaled(button(card,"Trail",if state.trail==i then "QUITAR ESTELA" else "USAR ESTELA",pos(.49,.69),pos(.475,.25),colors.lime,function()
                action:FireServer("trail",i);close()
            end),8,14)
        end
    end
    line(body,"Hint","Viajes gratuitos  ·  Deposita tu carga antes de viajar",0,.64,1,.075,colors.muted)
    for i,d in {{"lab","Mi laboratorio"},{"market","Banda"},{"garden","Mi huerto"},{"stand","Brote"},{"reactor","Reactor"},{"visit","Visitar laboratorio"}} do
        scaled(button(body,"Portal"..i,d[2],pos(.012+((i-1)%3)*.33,.735+math.floor((i-1)/3)*.135),pos(.315,.115),colors.teal,function()
            action:FireServer("portal",d[1]);close()
        end),8,16)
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
local function navTile(parent,item,pos,size)
    local b=button(parent,"Nav"..item[1],"",pos,size,item[3]:Lerp(colors.bg,.72),item[4])
    b.UIStroke.Thickness=2;b.UIStroke.Color=item[3]
    b.UIGradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(144,155,204))
    local shine=frame(b,"Shine",UDim2.fromScale(.06,.05),UDim2.fromScale(.88,.035),colors.white)
    shine.BackgroundTransparency=.68
    frame(b,"Caption",UDim2.fromScale(.025,.65),UDim2.fromScale(.95,.33),colors.bg)
    emblem(b,item[1],UDim2.fromScale(.5,.335),UDim2.fromScale(.74,.62))
    local glyph=centered(scaled(label(b,"Glyph","",UDim2.fromScale(.72,.13),UDim2.fromScale(.25,.24),11,colors.bg,true),8,12))
    centered(scaled(label(b,"Title",item[1],UDim2.fromScale(.02,.67),UDim2.fromScale(.96,.28),14,colors.white,true),9,15))
    glyph.TextColor3=colors.white
    glyph.BackgroundColor3=colors.red
    glyph:GetPropertyChangedSignal("Text"):Connect(function() glyph.BackgroundTransparency=if glyph.Text=="" then 1 else 0 end)
    rounded(glyph,7)
    local shortcut=({Tienda="F",Portal="T"})[item[1]]
    if shortcut and parent==navDock then
        local hotkey=centered(scaled(label(b,"Hotkey",shortcut,UDim2.fromScale(.76,.07),UDim2.fromScale(.2,.24),12,colors.bg,true),8,13))
        hotkey.BackgroundColor3=colors.white;hotkey.BackgroundTransparency=0;rounded(hotkey,4)
    end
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
    local cols=if gui.AbsoluteSize.X>gui.AbsoluteSize.Y then 4 else 2
    local rows=8/cols
    for i,item in navItems do
        navTile(body,item,UDim2.fromScale(.015+((i-1)%cols)/cols,.035+math.floor((i-1)/cols)/rows),UDim2.fromScale(1/cols-.03,1/rows-.07))
    end
end
local mobileNav=button(gui,"OpenConsole","CONSOLA",UDim2.fromOffset(12,166),UDim2.fromOffset(145,40),colors.teal,openNav)
local function refreshExtras()
    refreshGarden();refreshUpgrades();refreshRewards();refreshInventory();refreshRanks()
    local caption=if (podium.ready or 0)>0 then "CONSOLA  ·  "..podium.ready.." ★" else "CONSOLA"
    if mobileNav.Text~=caption then mobileNav.Text=caption end
    local top=navDock:FindFirstChild("NavTop")
    if top then top.Glyph.Text=if (podium.ready or 0)>0 then tostring(podium.ready) else "" end
    local gifts=navDock:FindFirstChild("NavRegalos")
    if gifts and state then gifts.Glyph.Text=if state.dailyReady then "!" else "" end
end
local foodBar=frame(gui,"Foods",UDim2.new(.5,0,1,-25),UDim2.new(.9,0,0,106));foodBar.AnchorPoint=Vector2.new(.5,1);cap(foodBar,500,120)
foodBar.BackgroundTransparency=1;foodBar.UIStroke.Enabled=false
local foodStatus=label(foodBar,"Recipe","Receta Inferno: Chile > Chile > Baya",UDim2.fromOffset(10,5),UDim2.new(1,-20,0,25),14,colors.white,true);foodStatus.TextXAlignment=Enum.TextXAlignment.Center
scaled(foodStatus,9,14)
local cross=label(gui,"Aim","+",UDim2.fromScale(.5,.5),UDim2.fromOffset(34,34),30,colors.lime,true);cross.AnchorPoint=Vector2.new(.5,.5);cross.TextXAlignment=Enum.TextXAlignment.Center;cross.Visible=false;cross.TextStrokeTransparency=.25
local foodButtons={}
local function selectFood(food)
    if state and food~="practice" and state.foods[food]==0 and chosenFood~=food then
        message("Cosecha "..food.." en el huerto");return
    end
    if chosenFood==food then chosenFood=nil else chosenFood=food end
    player:SetAttribute("MFHeld",chosenFood)
    cross.Visible=false
    for k,b in foodButtons do
        b.BackgroundColor3=if chosenFood==k then Color3.fromRGB(45,106,87) else colors.bg
        b.UIStroke.Thickness=if chosenFood==k then 4 else 2
    end
end
foodButtons.chile=button(foodBar,"Chile","Chile 0",UDim2.new(0,8,0,35),UDim2.new(.25,-10,0,40),colors.red,function() selectFood("chile") end)
foodButtons.baya=button(foodBar,"Baya","Baya 0",UDim2.new(.25,2,0,35),UDim2.new(.25,-6,0,40),colors.orange,function() selectFood("baya") end)
for _,key in {"sol","luna"} do
    local crop=Progress.crops[key]
    foodButtons[key]=button(foodBar,crop.name,"",UDim2.new(),UDim2.new(),crop.color,function() selectFood(key) end)
    foodButtons[key].Visible=false
end
foodButtons.practice=button(foodBar,"Practice","Practica",UDim2.new(.5,0,0,35),UDim2.new(.25,-6,0,40),colors.teal,function() if state and state.job==1 then selectFood("practice") else message("Acepta Entrenamiento en el tablero") end end)
button(foodBar,"Throw","LANZAR",UDim2.new(.75,0,0,35),UDim2.new(.25,-8,0,40),colors.lime,function()
    if not chosenFood then message("Selecciona alimento");return end
    if not state or not state.hasCreature then message("Primero ensambla tu mutante");return end
    if chosenFood~="practice" and state.foods[chosenFood]<=0 then message("Cosecha más alimento");return end
    if time()<(player:GetAttribute("MFThrowUntil") or 0) then return end
    player:SetAttribute("MFThrowUntil",time()+.84)
    action:FireServer("throw",chosenFood)
end)
foodStatus.BackgroundTransparency=.08;foodStatus.BackgroundColor3=colors.bg;rounded(foodStatus,7)
local function tileFood(b,key,tint)
    b.TextTransparency=1;b.BackgroundColor3=colors.bg
    centered(scaled(label(b,"Key","",UDim2.fromScale(.02,.03),UDim2.fromScale(.2,.21),11,tint,true),6,12))
    b.UIStroke.Color=tint
    emblem(b,key,UDim2.fromScale(.5,.357),UDim2.fromScale(.8,.62))
    local caption=centered(scaled(label(b,"Caption",b.Text,UDim2.fromScale(.025,.68),UDim2.fromScale(.95,.28),12,colors.white,true),6,13))
    b:GetPropertyChangedSignal("Text"):Connect(function() caption.Text=b.Text end)
end
for key,b in foodButtons do tileFood(b,key,if Progress.crops[key] then Progress.crops[key].color else colors.teal) end
tileFood(foodBar.Throw,"throw",colors.lime)
local function layoutFoods()
    local items={foodButtons.chile,foodButtons.baya}
    for _,key in {"sol","luna"} do if foodButtons[key].Visible then table.insert(items,foodButtons[key]) end end
    table.insert(items,foodButtons.practice);table.insert(items,foodBar.Throw)
    local w=foodBar.AbsoluteSize.X
    local side=math.max(1,math.floor(math.min(foodBar.AbsoluteSize.Y-33,w/#items-8)))
    local width=(side+8)*#items-8
    for i,b in items do
        b.Key.Text=if b==foodBar.Throw then "" else tostring(i)
        b.Position=UDim2.fromOffset(math.floor((w-width)/2)+(i-1)*(side+8),31)
        b.Size=UDim2.fromOffset(side,side)
    end
    foodStatus.Size=UDim2.fromOffset(math.max(width,math.min(310,w)),24)
    foodStatus.AnchorPoint=Vector2.new(.5,0);foodStatus.Position=UDim2.fromScale(.5,0)
end
foodBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutFoods)
layoutFoods()
local tip=label(foodBar,"AimTip","Selecciona alimento y alinea la cruz con tu mutante",UDim2.fromOffset(8,78),UDim2.new(1,-16,0,23),12,colors.muted,false);tip.TextXAlignment=Enum.TextXAlignment.Center
panel:GetPropertyChangedSignal("Visible"):Connect(function()
    local show=not panel.Visible;pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,show) end);local size=workspace.CurrentCamera.ViewportSize;local compact=size.Y<540 or size.X<800
    hud.Visible=show;objective.Visible=show and not compact;foodBar.Visible=show;navDock.Visible=show and not compact;mobileNav.Visible=show and compact;cross.Visible=false
end)
do
    local input=game:GetService("UserInputService")
    local target=nil
    local function move()
        if not panel.Visible and target then action:FireServer("relocate",target) end
    end
    local moveButton=scaled(button(gui,"MoveStation","",UDim2.new(1,-12,0,59),UDim2.fromOffset(168,42),colors.orange,move),8,14)
    moveButton.AnchorPoint=Vector2.new(1,0);moveButton.Visible=false
    input.InputBegan:Connect(function(key,processed)
        if processed then return end
        if not panel.Visible then
            if key.KeyCode==Enum.KeyCode.F then openThemes();return end
            if key.KeyCode==Enum.KeyCode.T then openPortal();return end
            local index=table.find({Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five},key.KeyCode)
            if index then
                for _,k in {"chile","baya","sol","luna","practice"} do
                    if foodButtons[k].Visible then
                        index-=1
                        if index==0 then
                            if k~="practice" or (state and state.job==1) then selectFood(k) else message("Acepta Entrenamiento en el tablero") end
                            return
                        end
                    end
                end
            end
        end
        if key.KeyCode==Enum.KeyCode.R or key.KeyCode==Enum.KeyCode.ButtonY then move() end
        if key.KeyCode==Enum.KeyCode.X and player:GetAttribute("CarryingBay") then action:FireServer("relocate",0) end
    end)
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt;if elapsed<.1 then return end;elapsed=0
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local map=workspace:FindFirstChild("MutantFactoryMap")
        local lab=map and state and map:FindFirstChild("Lab"..state.plot)
        local source=player:GetAttribute("CarryingBay")
        local best=6.85
        target=nil;moveButton.Visible=false
        if not root or not lab or panel.Visible then return end
        for n=1,6 do
            local pad=lab:FindFirstChild("Bay"..n)
            if not pad then continue end
            local distance=(pad.Position-root.Position).Magnitude
            if distance<best then best=distance;target=n end
        end
        local station=target and lab["Bay"..target]:GetAttribute("Station")
        local verb
        if source then
            if not target or source==target then target=0;verb="Cancelar traslado"
            else verb=(if station then "Intercambiar " else "Colocar en ")..target end
        elseif station then
            verb="Mover "..({Assembly="ensamblaje",Deposit="almacén",Collect="cobro",Contract="contratos"})[station]
        else target=nil;return end
        local narrow=gui.AbsoluteSize.X<gui.AbsoluteSize.Y
        moveButton.Position=UDim2.new(1,-12,0,if narrow then 160 else 59)
        moveButton.Size=UDim2.fromOffset(if narrow then math.clamp(gui.AbsoluteSize.X-187,104,160) elseif gui.AbsoluteSize.Y<540 then 128 else 168,42)
        moveButton.Visible=true
        moveButton.Text=(if input.PreferredInput==Enum.PreferredInput.Touch then "" elseif input.PreferredInput==Enum.PreferredInput.Gamepad then "Y  " else "R  ")..verb
    end)
end
local function placeNotice()
    local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
    title.Visible=true
    noticeText.TextScaled=true
    if panel.Visible then
        local pos=panel.AbsolutePosition-gui.AbsolutePosition
        local room=math.max(0,math.floor(pos.Y)-6)
        if room>=24 then
            local height=math.min(38,room)
            notice.Size=UDim2.fromOffset(math.min(420,w-24),height)
            notice.Position=UDim2.fromOffset(w/2,room-height)
        else
            title.Visible=not notice.Visible
            notice.Size=UDim2.fromOffset(math.max(80,math.min(420,panel.AbsoluteSize.X-80)),38)
            notice.Position=UDim2.fromOffset(pos.X+panel.AbsoluteSize.X/2-22,pos.Y+7)
        end
    elseif w<h then
        notice.Position=UDim2.fromOffset(w/2,208)
        notice.Size=UDim2.fromOffset(w-24,40)
    else
        local left=hud.AbsoluteSize.X+24
        local width=math.clamp(w-left-(if h<540 then 152 else 190),80,400)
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
    hud.Brand.Visible=not compact
    hud.EventTimer.Position=UDim2.new(.47,0,0,if compact then 6 else 27)
    coins.Position=UDim2.fromOffset(12,if compact then 6 else 28)
    income.Position=UDim2.fromOffset(12,if compact then 42 else 64)
    local settings=hud:FindFirstChild("Settings")
    if settings then
        settings.Position=if compact then UDim2.new(.515,0,1,7) else UDim2.new(1,-82,0,3)
        settings.Size=if compact then UDim2.new(.485,0,0,39) else UDim2.fromOffset(76,22)
    end
    hud.Position=UDim2.fromOffset(12,62)
    hud.Size=UDim2.new(.51,0,0,112)
    objective.Visible=not panel.Visible and not compact
    navDock.Visible=not panel.Visible and not compact;mobileNav.Visible=not panel.Visible and compact
    mobileNav.Position=UDim2.fromOffset(12,164)
    navDock.Size=UDim2.fromOffset(182,math.clamp(size.Y-280,256,372))
    panel.Position=UDim2.fromScale(.5,if compact then .56 else .52)
    tip.Visible=false
    foodBar.Size=UDim2.new(if compact then .78 else .9,0,0,if compact then 88 else 110)
    if compact then
        hud.Position=UDim2.fromOffset(12,56)
        local walletWidth=math.min(270,math.floor(gui.AbsoluteSize.X*(if size.X<size.Y then .79 else .43)))
        hud.Size=UDim2.fromOffset(walletWidth,70)
        mobileNav.Position=UDim2.fromOffset(12,133)
        mobileNav.Size=UDim2.fromOffset(math.floor(walletWidth*.485),39)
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
    panel.Size=UDim2.new(.94,0,if compact then .84 else .82,0)
    if not player:GetAttribute("MFPlot") then
        hud.Visible=false;objective.Visible=false;foodBar.Visible=false;navDock.Visible=false;mobileNav.Visible=false
    end
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeHUD) end
resizeHUD()
local function setupAssistance()
    local pos=UDim2.fromScale
    local modes={"Auto","Baja","Media","Alta"}
    local first,guiding=true,false
    local shades={}
    for i=1,4 do
        local shade=Instance.new("Frame");shade.Name="Dim";shade.BackgroundColor3=Color3.fromRGB(32,35,42)
        shade.BackgroundTransparency=.26;shade.BorderSizePixel=0;shade.ZIndex=15;shade.Visible=false;shade.Parent=gui
        shades[i]=shade
    end
    local hint=centered(scaled(label(gui,"TapHere","",UDim2.new(),UDim2.fromOffset(184,34),16,colors.bg,true),10,16))
    hint.BackgroundTransparency=0;hint.BackgroundColor3=colors.lime;hint.ZIndex=16;hint.Visible=false;rounded(hint)
    local function focus(b,text)
        for _,s in shades do s.Visible=b~=nil end
        hint.Visible=b~=nil
        if not b then return end
        local p=b.AbsolutePosition-gui.AbsolutePosition;local size=b.AbsoluteSize
        local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
        local x,y=p.X-4,p.Y-4;local right,bottom=p.X+size.X+4,p.Y+size.Y+4
        local function rect(i,l,t,dx,dy)
            shades[i].Position=UDim2.fromOffset(l,t);shades[i].Size=UDim2.fromOffset(dx,dy)
        end
        rect(1,0,0,w,y);rect(2,0,bottom,w,h-bottom)
        rect(3,0,y,x,bottom-y);rect(4,right,y,w-right,bottom-y)
        hint.Text=text.."  ↓"
        hint.Position=UDim2.fromOffset(math.clamp((x+right)/2-92,0,math.max(0,w-184)),y-44+5*math.sin(time()*6))
    end
    local function complete()
        guiding=false;focus(nil)
        action:FireServer("tutorialDone")
        openPanel("finished","¡Tutorial completado!")
        local scene=frame(body,"Inferno",pos(.02,.015),pos(.96,.41),colors.panel)
        for i=1,3 do
            local tile=frame(scene,"Step"..i,pos((i-1)/3+.005,0),pos(.323,1),colors.panel)
            artwork(tile,i)
        end
        centered(scaled(label(body,"Success","3/3  •  ¡Descubriste a Inferno!",pos(.04,.45),pos(.92,.12),22,colors.lime,true),10,22))
        centered(scaled(label(body,"Tip","Cobra la producción y compra mejores piezas en la banda. Guárdalas en tu almacén.",pos(.07,.59),pos(.86,.14),16,colors.white,true),9,16))
        scaled(button(body,"Done","SEGUIR JUGANDO",pos(.16,.79),pos(.68,.18),colors.lime,close),9,18)
    end
    local function finish()
        guiding=false
        action:FireServer("tutorialDone")
        close()
    end
    local function scene(parent,page)
        parent:ClearAllChildren()
        local view=Instance.new("ViewportFrame")
        view.Size=pos(1,1);view.BackgroundColor3=Color3.fromRGB(25,59,89);view.BorderSizePixel=0
        view.Ambient=Color3.fromRGB(179,197,215);view.LightColor=Color3.new(1,1,1)
        view.LightDirection=Vector3.new(-.4,-1,-.6);view.Parent=parent;rounded(view)
        local cam=Instance.new("Camera");cam.Parent=view;view.CurrentCamera=cam
        cam.FieldOfView=35;cam.CFrame=CFrame.lookAt(Vector3.new(1,3,9),Vector3.new(0,1.9,0))
        local function prop(x,y,z,w,h,d,color,angle,round)
            local p=Instance.new("Part")
            p.Size=Vector3.new(w,h,d);p.Color=color;p.Material=Enum.Material.SmoothPlastic
            p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(angle or 0))
            if round then p.Shape=Enum.PartType.Ball end
            p.Anchored=true;p.Parent=view
            return p
        end
        local ink,white,cyan,amber=colors.bg,colors.white,colors.teal,colors.orange
        local blue=Color3.fromRGB(30,95,240)
        prop(0,-.2,0,10,.4,4,colors.panel)
        prop(0,0,-1,9,.12,.2,cyan)
        -- Dr. Brote
        for _,k in {-1,1} do prop(-1.55+.34*k,.44,0,.6,.9,.74,ink) end
        prop(-1.55,1.55,0,1.5,1.65,.85,white)
        prop(-1.55,1.74,.45,.25,1.24,.07,ink)
        prop(-1.95,1.75,.46,.33,.28,.07,cyan)
        prop(-1.55,2.97,0,1.44,1.3,1.2,Color3.fromRGB(255,189,127))
        prop(-1.55,3.63,0,1.68,.51,1.34,blue)
        for i=-1,1 do prop(-1.5+i*.46,3.91,0,.58,.74,1,blue,-32) end
        for _,x in {-1.91,-1.16} do
            prop(x,3.16,.66,.75,.55,.22,ink)
            prop(x,3.16,.8,.58,.38,.09,cyan)
            prop(x+.12,3.2,.86,.08,.25,.03,white,-25)
        end
        prop(-1.46,2.66,.63,.42,.1,.05,ink,7)
        prop(-2.47,1.61,0,.49,1.22,.65,white,-10)
        prop(-2.57,1,0,.54,.45,.68,amber)
        prop(-.45,2.15,.38,1.05,.54,.61,white,if page==3 then 35 else 15)
        prop(.04,if page==3 then 2.52 else 2.27,.4,.54,.57,.65,amber)
        if page==1 or page==3 then
            prop(1.9,.4,0,2.6,.8,2,ink)
            prop(1.9,.83,0,2.7,.14,2,cyan)
            prop(1.9,1.63,0,1.87,1.62,1.56,cyan,0,true)
            for _,k in {-1,1} do
                prop(1.9+k*.41,1.8,.7,.21,.38,.19,ink,0,true)
                prop(1.9+k*.62,2.29,0,.22,.65,.31,colors.lime,-25*k)
            end
            if page==1 then
                prop(1.9,3.87,0,2.6,.52,1.65,amber)
                prop(1.9,3.34,0,1.15,.55,1,ink)
                prop(1.9,2.79,0,.14,.62,.2,cyan)
            else
                prop(.95,2.99,.3,.43,.95,.42,colors.red,54,true)
                prop(.56,3.34,.3,.14,.4,.16,colors.lime,42)
            end
        elseif page==2 then
            prop(2.33,1.5,0,1.68,3,1,colors.lime)
            prop(2.33,2.35,.55,1.36,.43,.15,ink)
            for j=1,3 do prop(.1+j*.5,2.7+math.sin(j)*.6,.7,.55,.55,.19,amber,0,true) end
        elseif page==4 then
            for _,y in {.35,1.97,3.6} do prop(1.85,y,0,3.15,.16,1.5,amber) end
            for j=1,4 do
                local m=Visual.buildPart(j,Vector3.zero)
                local _,sz=m:GetBoundingBox();m:ScaleTo(m:GetScale()*1.28/math.max(sz.X,sz.Y,sz.Z))
                local cf=m:GetBoundingBox()
                m:PivotTo(CFrame.new(1.1+(j%2)*1.5,1.16+((j-1)//2)*1.6,0)*cf:ToObjectSpace(m:GetPivot()));m.Parent=view
            end
        elseif page==5 then
            prop(1.95,1,0,.4,2,1,ink);prop(1.95,2.45,0,3.3,2.45,.4,ink)
            for i,c in {cyan,colors.lime,amber} do
                prop(.05+i*.94,2.48,.25,.8,1.6,.13,c)
                prop(.05+i*.94,3.13,.39,.17,.17,.17,colors.red,0,true)
            end
        else
            prop(1.95,.6,0,3.25,1.2,1.45,ink)
            for i=1,3 do
                prop(i,1.76,0,1.35,1.55,1.4,colors.lime,0,true)
                for j=1,2 do prop(i+j*.42-.64,2.06+j*.25,.54,.6,.6,.6,Progress.berries[i].color,0,true) end
            end
        end
    end
    local function tutorial()
        openPanel("tutorial","Dr. Brote  /  Primer turno")
        local page=1
        local pages={
            {"Ensambla tu primer mutante","Sigue las flechas hasta Ensamblaje. Confirma tus cuatro piezas para empezar a producir. El primer montaje es gratis."},
            {"Cobra la producción","La máquina acumula Mutacoins cada segundo. Usa Cobrar para pasarlas a tu saldo y comprar piezas."},
            {"Alimenta a tu mutante","Pulsa LANZAR dos veces con Chile y una con Baya para descubrir Inferno. Cosecha en la huerta si te falta comida."},
            {"Protege tus piezas","Compra una pieza en la banda. Llévala en la espalda al almacén y deposítala antes de comprar otra. Vuelve a usar el almacén para ver tus piezas."},
            {"Elige un contrato","Tras descubrir Inferno, visita el tablero. Completa un encargo para ganar monedas. El reloj indica cuándo se repone cada oferta."},
            {"Cultiva en las alturas","Compra el piso 2 por 1.200 M en el ascensor. Cosecha bayas para ganar monedas. Compra el piso 3 por 2.500 M para tener dos huertas más y ocho vitrinas."},
        }
        local art=frame(body,"Art",pos(.01,.015),pos(.98,.48),colors.panel)
        stroke(art,colors.teal,1)
        local heading=centered(scaled(label(body,"Heading","",pos(.03,.505),pos(.94,.08),22,colors.lime,true),9,22))
        local copy=centered(scaled(label(body,"Text","",pos(.04,.59),pos(.92,.145),18,colors.white,true),8,18))
        local nextButton
        local function show()
            local data=pages[page]
            art:ClearAllChildren()
            local photo=frame(art,"Photo",pos(.265,0),pos(.47,1),colors.bg)
            local pic=artwork(photo,page)
            local current=page
            local chapters={"Ensamblaje","Cobro","Recetas","Almacén","Contratos","Huertas"}
            local tips={"Primer montaje gratis","El saldo se usa en la banda","Chile + Chile + Baya","Una pieza por viaje","Un encargo a la vez","8 vitrinas en el piso 3"}
            for i,name in chapters do
                local b=scaled(button(art,"Step"..i,"0"..i.."   "..name,pos(.015,.035+(i-1)*.16),pos(.235,.13),if i==page then colors.lime else colors.bg,function()
                    if page~=i then page=i;show() end
                end),6,14)
                b.TextColor3=if page==i then colors.bg else colors.white
            end
            emblem(art,({"Archivo","coins","chile","Tienda","Libro","baya"})[page],pos(.865,.28),pos(.18,.35))
            centered(scaled(label(art,"Key","RECUERDA",pos(.75,.51),pos(.23,.12),14,colors.teal,true),7,14))
            centered(scaled(label(art,"Tip",tips[page],pos(.75,.65),pos(.23,.27),16,colors.white,true),7,17))
            task.delay(4,function()
                if current==page and pic.Parent and not pic.IsLoaded then scene(art,page) end
            end)
            heading.Text=data[1];copy.Text=data[2]
            nextButton.Text=if page==#pages then "SEGUIR FLECHAS" else "SIGUIENTE   "..page.." / "..#pages
        end
        nextButton=scaled(button(body,"Next","",pos(.39,.76),pos(.58,.2),colors.lime,function()
            if page==#pages then guiding=true;close() else page+=1;show() end
        end),9,18)
        scaled(button(body,"Skip","Omitir",pos(.03,.76),pos(.31,.2),colors.muted,finish),9,16)
        show()
    end
    local function refreshSettings()
        if mode~="settings" or not state then return end
        local fps=player:GetAttribute("MFFps")
        body.Performance.Text="Calidad aplicada: "..modes[(player:GetAttribute("MFQuality") or 2)+1].."   /   "..(if fps then fps.." FPS" else "Midiendo…")
        for i,name in modes do
            local b=body["Mode"..i]
            b.BackgroundColor3=if state.quality==i-1 then colors.lime else colors.muted
            b.Text=if state.quality==i-1 then "✓ "..name else name
        end
        body.Particles.Text=if state.particles then "Partículas activadas" else "Partículas desactivadas"
        body.Particles.BackgroundColor3=if state.particles then colors.teal else colors.muted
    end
    local mixRevision=0
    local function settings()
        if not state then return end
        openPanel("settings","Ajustes de imagen y sonido")
        centered(scaled(label(body,"Performance","",pos(.02,0),pos(.96,.09),18,colors.lime,true),9,18))
        for i,name in modes do
            scaled(button(body,"Mode"..i,name,pos(.015+(i-1)*.247,.108),pos(.23,.128),colors.muted,function()
                action:FireServer("preferences",i-1,state.particles)
            end),9,18)
        end
        centered(scaled(label(body,"Hint","Auto ajusta los detalles según los FPS.",pos(.02,.26),pos(.46,.114),15,colors.white,true),8,15))
        scaled(button(body,"Particles","",pos(.51,.26),pos(.47,.114),colors.teal,function()
            action:FireServer("preferences",state.quality,not state.particles)
        end),9,17)
        for i,key in {"Music","Effects"} do
            local tint=if i==1 then colors.teal else colors.orange
            local row=frame(body,key,pos(.02,.407+(i-1)*.207),pos(.96,.178),colors.panel)
            local attr="MF"..key
            local name=if i==1 then "Música" else "Efectos"
            local level=centered(scaled(label(row,"Level","",pos(0,.08),pos(.242,.84),17,tint,true),8,17))
            local bars={}
            local function paint(n)
                level.Text=name.."  "..n.."%"
                for j,bar in bars do bar.BackgroundColor3=if j*10<=n then tint else colors.bg end
            end
            local function change(n)
                n=math.clamp(n,0,100)
                player:SetAttribute(attr,n);paint(n)
                mixRevision+=1
                local rev=mixRevision
                task.delay(.28,function()
                    if rev==mixRevision then action:FireServer("mix",player:GetAttribute("MFMusic"),player:GetAttribute("MFEffects")) end
                end)
            end
            for j=1,10 do
                local bar=Instance.new("TextButton")
                bar.Name="Step"..j;bar.Text="";bar.BorderSizePixel=0
                bar.Size=pos(.037,.56);bar.Position=pos(.332+.042*(j-1),.22);bar.Parent=row;rounded(bar,5)
                bar.Activated:Connect(function() change(j*10) end);bars[j]=bar
            end
            for j,delta in {-10,10} do
                scaled(button(row,if j==1 then "Less" else "More",if j==1 then "−" else "+",pos(if j==1 then .245 else .76,.12),pos(.073,.76),tint,function()
                    change(player:GetAttribute(attr)+delta)
                end),9,22)
            end
            scaled(button(row,"Mute","0 %",pos(.85,.12),pos(.133,.76),colors.muted,function() change(0) end),8,16)
            paint(player:GetAttribute(attr))
        end
        scaled(button(body,"Replay","Ver tutorial",pos(.02,.835),pos(.46,.145),colors.orange,tutorial),9,16)
        scaled(button(body,"End",if guiding then "Terminar guía" else "Volver",pos(.52,.835),pos(.46,.145),colors.muted,function()
            if guiding then finish() else close() end
        end),9,16)
        refreshSettings()
    end
    hud.Brand.Size=UDim2.new(1,-97,0,18);scaled(hud.Brand,7,15)
    scaled(button(hud,"Settings","Ajustes",UDim2.new(1,-82,0,3),UDim2.fromOffset(76,22),colors.teal,settings),9,13)
    resizeHUD()
    local arrows={}
    for i=1,6 do
        local part=Instance.new("Part");part.Name="Guide";part.Material=Enum.Material.Neon
        part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
        part.Color=colors.lime;part.Size=Vector3.new(.32,.13,1.45)
        arrows[i]=part
    end
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt;if elapsed<.065 then return end;elapsed=0
        for _,part in arrows do part.Transparency=1 end
        if not guiding or panel.Visible or not state or time()<(player:GetAttribute("MFThrowUntil") or 0) then focus(nil);return end
        focus(nil)
        local map=workspace:FindFirstChild("MutantFactoryMap")
        local lab=map and map:FindFirstChild("Lab"..state.plot)
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not lab or not root then return end
        local target,text
        if not state.hasCreature then target="Assembly";text="1/3 · Ensambla gratis las cuatro piezas."
        elseif not state.collected then target="Collect";text="2/3 · Cobra las Mutacoins acumuladas."
        elseif not state.discovered then
            local crop=if state.recipe==2 then "baya" else "chile"
            if state.foods[crop]==0 then target=crop;text="3/3 · Cosecha "..crop.." en tu huerto."
            else
                target="Machine"
                local ready=chosenFood==crop
                text=if ready then "3/3 · Pulsa LANZAR para alimentar." else "3/3 · Selecciona "..crop.."."
                if (lab.Machine.Position-root.Position).Magnitude<41 and math.abs(root.Position.Y-lab.Machine.Position.Y)<9 then
                    focus(if ready then foodBar.Throw else foodButtons[crop],if ready then "PULSA LANZAR" else "ELIGE "..string.upper(crop))
                else text="3/3 · Regresa a tu laboratorio." end
            end
        else
            complete();return
        end
        if objective.Visible then goal.Text=text else income.Text=text end
        local obj=lab:FindFirstChild(target);if not obj then return end
        local delta=(obj.Position-root.Position)*Vector3.new(1,0,1)
        if delta.Magnitude<2 or math.abs(root.Position.Y-obj.Position.Y)>8 then return end
        local origin=Vector3.new(root.Position.X,1.46,root.Position.Z)
        local cf=CFrame.lookAt(origin,origin+delta)
        for i,part in arrows do
            local j=math.ceil(i/2)
            local sign=if i%2==0 then 1 else -1
            local distance=1+j*2.4
            if distance<delta.Magnitude-1 then
                part.CFrame=cf*CFrame.new(sign*.43,0,-distance)*CFrame.Angles(0,sign*.77,0)
                part.Transparency=.18+.17*math.sin(time()*6-j*1.6);part.Parent=workspace
            end
        end
    end)
    return function(s)
        if player:GetAttribute("MFMode")~=s.quality then player:SetAttribute("MFMode",s.quality) end
        if player:GetAttribute("MFParticles")~=s.particles then player:SetAttribute("MFParticles",s.particles) end
        if first then
            first=false
            if not s.taught and not panel.Visible then guiding=true;tutorial() end
        end
        refreshSettings()
    end
end
local updateAssistance=setupAssistance()
do
    local lobby=frame(gui,"Arrival",UDim2.new(.5,0,1,-16),UDim2.new(.64,0,0,86),colors.bg)
    lobby.AnchorPoint=Vector2.new(.5,1);cap(lobby,490,86)
    centered(scaled(label(lobby,"Prompt","Pisa el botón rojo de una base libre para reclamarla",UDim2.fromScale(.035,.06),UDim2.fromScale(.93,.35),15,colors.white,true),9,15))
    local find=scaled(button(lobby,"Find","BUSCAR BASE LIBRE",UDim2.fromScale(.09,.47),UDim2.fromScale(.82,.44),colors.lime,function()
        action:FireServer("findLab")
    end),9,16)
    local function arrival()
        local waiting=player:GetAttribute("MFPlot")==nil
        lobby.Visible=waiting
        if waiting then
            find.Text=if not player:GetAttribute("MFReady") then "CARGANDO…" elseif player:GetAttribute("LastPad") then "BUSCAR OTRA BASE" else "BUSCAR BASE LIBRE"
            hud.Visible=false;objective.Visible=false;foodBar.Visible=false;navDock.Visible=false;mobileNav.Visible=false
        else
            hud.Visible=not panel.Visible;foodBar.Visible=not panel.Visible;resizeHUD()
        end
    end
    for _,key in {"MFPlot","MFReady","LastPad"} do player:GetAttributeChangedSignal(key):Connect(arrival) end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(arrival) end)
    arrival()
end
local function drawJobs()
    if mode~="contracts" or not state or not body:FindFirstChild("Summary") then return end
    local active=Progress.jobs[state.job]
    body.Summary.Text=if not state.discovered then "Descubre Inferno para empezar" elseif active then active.name.."   ·   "..(state.contract-1).."/"..active.count.."   ·   "..active.task else "Elige un encargo    •    "..state.contractsDone.." contratos completados"
    for i,job in Progress.jobs do
        local card=body["Job"..i]
        local seconds=math.max(0,math.ceil(state.refreshAt[i]-workspace:GetServerTimeNow()))
        local ready=state.discovered and seconds==0 and not active
        card.Timer.Text=if seconds>0 then string.format("Vuelve en %02d:%02d",seconds//60,seconds%60) else "Disponible"
        local full=i==3 and #state.units>=state.capacity and state.pending==0
        local current=state.job==i
        local confirm=current and (card:GetAttribute("CancelUntil") or 0)>time()
        if current then
            card.Timer.Text=if confirm then "Pierdes el avance" else "En curso  •  "..(state.contract-1).."/"..job.count
        elseif full then card.Timer.Text="Almacén lleno"
        elseif active and seconds==0 then card.Timer.Text="Termina el actual" end
        enabled(card.Take,current or (ready and not full))
        if current then card.Take.BackgroundColor3=if confirm then Color3.fromRGB(255,114,99) else colors.orange end
        card.Take.Text=if confirm then "SÍ, DEJAR" elseif current then "DEJAR" elseif active then "OCUPADO" elseif full then "SIN ESPACIO" elseif seconds>0 then "EN ESPERA" elseif not state.discovered then "BLOQUEADO" else "ACEPTAR"
    end
end
local function jobs()
    local pos=UDim2.fromScale
    openPanel("contracts","Tablero de contratos")
    centered(scaled(label(body,"Summary","",pos(.01,0),pos(.98,.12),17,colors.white,true),8,19))
    for i,job in Progress.jobs do
        local color=({colors.teal,colors.lime,colors.orange})[i]
        local card=frame(body,"Job"..i,pos(.012+(i-1)*.332,.15),pos(.312,.82),colors.panel)
        stroke(card,color,2)
        local function line(key,txt,y,height,tint)
            centered(scaled(label(card,key,txt,pos(.04,y),pos(.92,height),16,tint,true),7,18))
        end
        line("Title",job.name,.035,.11,color)
        emblem(card,job.icon,pos(.5,.3),pos(.65,.26))
        line("Task",job.task,.44,.135,colors.white)
        line("Reward","+"..job.reward.." M",.58,.085,colors.lime)
        line("Timer","",.675,.1,colors.muted)
        scaled(button(card,"Take","",pos(.065,.80),pos(.87,.16),color,function()
            if not card.Take.Active then return end
            if state.job~=i then
                card:SetAttribute("CancelUntil",0)
                action:FireServer("job",i)
            elseif (card:GetAttribute("CancelUntil") or 0)>time() then
                card:SetAttribute("CancelUntil",0)
                action:FireServer("cancelJob",i)
            else
                card:SetAttribute("CancelUntil",time()+4)
                drawJobs()
            end
        end),7,17)
    end
    drawJobs()
    local summary=body.Summary
    task.spawn(function()
        while summary.Parent and panel.Visible and mode=="contracts" do
            task.wait(.5)
            if summary.Parent then drawJobs() end
        end
    end)
end
local function confirmGarden(data,deck)
    local price=if deck then Progress.deckPrice else Progress.loftPrice
    local pos=UDim2.fromScale
    openPanel("gardenConfirm",if data then "Tanque "..data.slot else "Ampliar laboratorio")
    if data then
        emblem(body,"Archivo",pos(.5,.21),pos(.36,.37))
    else
        local level=if deck then 2 else 3
        for i=1,3 do
            local tint=if i==level then colors.lime elseif i<level then colors.teal else colors.muted
            local tile=frame(body,"Floor"..i,pos(.025+(i-1)*.322,.035),pos(.305,.36),colors.bg:Lerp(tint,.12))
            stroke(tile,tint,if i==level then 2 else 1)
            emblem(tile,({"industrial","mascota","baya"})[i],pos(.24,.5),pos(.39,.78))
            centered(scaled(label(tile,"Name","PISO "..i,pos(.45,.15),pos(.51,.31),21,tint,true),9,21))
            local sub=if i<level then "TUYO" elseif i==level then formatNumber(price).." M" else "BLOQUEADO"
            centered(scaled(label(tile,"Cost",sub,pos(.42,.52),pos(.55,.27),16,colors.white,true),7,16))
        end
    end
    local desc=if data then "Guardar "..state.mutation..(if data.old then " en lugar de "..data.old else "")..". Tu máquina seguirá produciendo." elseif deck then "Piso 2 · Galería con cinco tanques y dos huertas." else "Piso 3 · Dos huertas y ocho vitrinas para conservar tus diseños."
    centered(scaled(label(body,"Summary",desc,pos(.05,.43),pos(.9,.21),19,colors.white,true),9,21))
    local b=scaled(button(body,"Confirm",if data then "GUARDAR" else "COMPRAR · "..formatNumber(price).." M",pos(.12,.73),pos(.76,.2),colors.lime,function()
        if not data and state.coins<price then return end
        action:FireServer(if data then "savePod" elseif deck then "buyDeck" else "buyFloor",data and data.slot)
    end),9,19)
    if not data then
        b:SetAttribute("FloorPrice",price)
        if state.coins<price then enabled(b,false);b.Text="Faltan "..formatNumber(price-state.coins).." M" end
    end
end
local function burst()
    if not state or not state.particles then return end
    for i=1,9 do
        task.delay(i*.045,function()
            local gold=frame(gui,"Gold",UDim2.fromScale(.5,.58),UDim2.fromOffset(22,22),colors.orange)
            gold.AnchorPoint=Vector2.new(.5,.5);stroke(gold,Color3.fromRGB(255,236,114),2)
            centered(label(gold,"Mark","M",UDim2.new(),UDim2.fromScale(1,1),13,colors.bg,true))
            local start=gui.AbsoluteSize*Vector2.new(.5,.58)
            local finish=coins.AbsolutePosition-gui.AbsolutePosition+coins.AbsoluteSize*.5
            local t=0
            repeat
                t=math.min(1,t+game:GetService("RunService").RenderStepped:Wait()*1.35)
                local point=start:Lerp(finish,t)+Vector2.new((i-5)*24,-85-i%3*22)*math.sin(math.pi*t)
                gold.Position=UDim2.fromOffset(point.X,point.Y)
            until t>=1
            gold:Destroy()
        end)
    end
end
local function refresh(s)
    if chosenFood and chosenFood~="practice" and s.foods[chosenFood]==0 then selectFood(chosenFood) end
    if mode=="gardenConfirm" and body:FindFirstChild("Confirm") and body.Confirm:GetAttribute("FloorPrice") then
        local price=body.Confirm:GetAttribute("FloorPrice")
        local short=price-s.coins
        enabled(body.Confirm,short<=0)
        body.Confirm.Text=if short>0 then "Faltan "..formatNumber(short).." M" else "COMPRAR · "..formatNumber(price).." M"
    end
    if player:GetAttribute("MFMusic")==nil then
        player:SetAttribute("MFMusic",s.music);player:SetAttribute("MFEffects",s.effects)
    end
    state=s;drawJobs();hud.Brand.Text=if Themes.bonus(s)>0 then "MUTANT FACTORY   +"..Themes.bonus(s).."%" else "MUTANT FACTORY";coins.Text=formatNumber(s.coins).." M";income.Text=s.rate.." M/s  |  "..formatNumber(s.bank).." M acumulados";inventory.Text="LAB "..s.plot.."  |  Piezas "..#s.units.."/"..s.capacity.."  |  Carga "..s.pending
    if s.moving then goal.Text="Trasladando del tanque "..s.moving.." · Elige otro tanque o vuelve para cancelar." elseif s.pending>0 then goal.Text="Lleva tu carga al ALMACÉN de tu laboratorio." elseif not s.hasCreature then goal.Text="Ve a ENSAMBLAJE en tu laboratorio. El primer mutante es gratis." elseif not s.discovered then goal.Text="Pulsa LANZAR con Chile, Chile y Baya. Cosecha en el huerto."
    elseif s.contract>0 then
        local taskText=if s.job==3 then "Compra una pieza en la banda y deposítala" elseif s.job==1 then "Elige Práctica y pulsa LANZAR" else Progress.jobs[s.job].task
        goal.Text=taskText.."  ·  "..(s.contract-1).."/"..Progress.jobs[s.job].count
    elseif not s.deck then goal.Text="Ascensor · Piso 2 por "..formatNumber(Progress.deckPrice).." M. Cobra o completa contratos."
    elseif not s.loft then goal.Text="Piso 3  ·  "..formatNumber(math.min(s.coins,Progress.loftPrice)).." / "..formatNumber(Progress.loftPrice).." M. Sube al piso 2 para ampliarlo."
    elseif not s.album.Flora or not s.album.Volt then goal.Text="Archivo > Mutantes: elige una receta y alimenta al mutante." else goal.Text="Cobra la maquina y compra mejores piezas en el transportador." end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local map=workspace:FindFirstChild("MutantFactoryMap")
    for i,z in Progress.zones do
        local island=map and map:FindFirstChild(z.key)
        local exit=island and island:FindFirstChild("Return")
        if not root or not exit or (root.Position-exit.Position).Magnitude>93 then continue end
        local count=Progress.samples(s.surveys[i])
        goal.Text=z.name.."  ·  "..count.."/3  ·  "..(if count==3 then "Estela disponible en Portal." else "Analiza las muestras luminosas.")
        for j=1,3 do
            local gem=island:FindFirstChild("Sample"..j)
            if gem and gem:FindFirstChild("Sign") and bit32.btest(s.surveys[i],bit32.lshift(1,j-1)) then
                gem.Sign.Frame.Detail.Text="✓ Analizada"
                gem.Color=colors.muted
                gem.Material=Enum.Material.SmoothPlastic
                gem.Interact.Enabled=false
            end
        end
    end
    foodButtons.chile.Text="Chile "..s.foods.chile;foodButtons.baya.Text="Baya "..s.foods.baya;foodButtons.practice.Text=if s.job==1 then "Practica "..(s.contract-1).."/3" else "Practica"
    local form=Progress.forms[s.targetForm]
    local secret=form.parents and not s.album[s.targetForm]
    foodStatus.Text=(if secret then form.clue else s.targetForm.." | "..form.hint).."  ("..s.recipe.."/3)"
    for _,key in {"sol","luna"} do
        local b=foodButtons[key];b.Visible=s.seeds[key]==true
        b.Text=Progress.crops[key].name.." "..s.foods[key]
    end
    layoutFoods()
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
    if chosenFood=="practice" and s.contract==0 then selectFood("practice") end;redrawCatalog();refreshThemes();refreshExtras();drawEvent();updateAssistance(s)
end
local function raidMenu(d)
    openPanel("raid","Incursiones  /  Sala de control")
    local pos=UDim2.fromScale
    local function line(box,name,t,y,h,color,max)
        return centered(scaled(label(box,name,t,pos(.04,y),pos(.92,h),max,color,true),8,max))
    end
    local function tile(name,x,w,accent)
        local box=frame(body,name,pos(x,.02),pos(w,.48),colors.panel)
        frame(box,"Accent",pos(.06,.05),pos(.88,.025),accent)
        return box
    end
    local a=tile("Radar",.01,.56,colors.teal)
    line(a,"Header",if d.open then "RADAR  /  EN JUEGO" else "RADAR  /  PROTEGIDO",.11,.17,colors.teal,18)
    local rivals={}
    for _,entry in d.targets do rivals[tonumber(entry:match("%d+"))]=entry:match("· (.+)") end
    for i=1,8 do
        local mine=player:GetAttribute("MFPlot")==i
        local cell=frame(a,"Lab"..i,pos(.04+((i-1)%4)*.233,.31+math.floor((i-1)/4)*.19),pos(.218,.163),colors.bg)
        local ink=if mine then colors.teal elseif rivals[i] then colors.orange else colors.muted
        if mine or rivals[i] then stroke(cell,ink,1.5) end
        line(cell,"Lab",i.."  "..(if mine then "TÚ" else rivals[i] or "—"),.05,.9,ink,14)
    end
    scaled(button(a,"Refresh",if #d.targets==0 then "SIN RIVALES   /   ACTUALIZAR" else "RIVALES  "..#d.targets.."   /   ACTUALIZAR",pos(.07,.73),pos(.86,.22),colors.teal,function() action:FireServer("raid","refresh") end),8,14)
    local b=tile("Trap",.59,.4,colors.orange)
    line(b,"Tier","TRAMPA   /   NIVEL "..d.level,.11,.18,colors.orange,17)
    line(b,"Stats","Freno inicial  "..(2*d.level).." s   •   Alcance  "..(5+d.level).." studs",.32,.22,colors.white,16)
    for i=1,3 do frame(b,"Cell"..i,pos(.08+(i-1)*.29,.59),pos(.26,.05),if i<=d.level then colors.orange else colors.bg) end
    local upgrade=scaled(button(b,"Upgrade",if not d.price then "NIVEL MÁXIMO" elseif d.open then "MEJORA AL SALIR" else "MEJORAR   •   "..d.price.." M",pos(.07,.73),pos(.86,.22),colors.orange,function() action:FireServer("raid","upgrade") end),8,14)
    enabled(upgrade,d.price~=nil and not d.open)
    line(body,"Record","CAPTURAS   "..d.wins.."      /      ÚLTIMO TROFEO   "..(d.trophy or "—"),.52,.09,colors.lime,16)
    line(body,"Rules",if d.ready or d.open then "Toma una réplica en el pedestal rival y vuelve al tuyo en 50 s. El dueño puede interceptarte. Solo se guarda el último trofeo. Los originales están a salvo." else "Descubre un mutante, completa 3 contratos, deja las manos libres y abre tu base a visitas.",.62,.18,colors.white,16)
    local join=scaled(button(body,"Join",if d.open then "SALIR Y PROTEGER BASE" elseif d.cool>0 then "PROTECCIÓN" else "ACTIVAR   /   10 s de preparación + 2 min",pos(.02,.84),pos(.96,.14),colors.lime,function()
        action:FireServer("raid",if d.open then "close" else "open")
    end),8,17)
    enabled(join,d.open or (d.ready and d.cool<=0))
    if not d.open and d.cool>0 then
        task.spawn(function()
            for n=d.cool,1,-1 do
                if not join.Parent then return end
                join.Text="PROTECCIÓN   /   "..n.." s";task.wait(1)
            end
            if join.Parent then join.Text="ACTIVAR INCURSIONES";enabled(join,d.ready) end
        end)
    end
end

do
    local mark=Instance.new("Highlight")
    mark.Name="RaidTarget";mark.FillTransparency=.65;mark.Parent=gui
    task.spawn(function()
        while gui.Parent do
            task.wait(.2)
            local role=player:GetAttribute("RaidRole")
            local target=player:GetAttribute("RaidTarget")
            local left=math.ceil((player:GetAttribute("RaidEnd") or 0)-workspace:GetServerTimeNow())
            local obj
            local msg
            if role=="guard" and target then
                local thief=Players:GetPlayerByUserId(target)
                obj=thief and thief.Character
                msg="¡ALARMA! Intercepta al portador"
            elseif role=="run" and target then
                local map=workspace:FindFirstChild("MutantFactoryMap")
                local lab=map and map:FindFirstChild("Lab"..target)
                obj=lab and lab:FindFirstChild("Raid")
                msg="Vuelve al pedestal del LAB "..target
            elseif role=="open" then
                msg=if left>120 then "Preparación" else "Busca un pedestal rival activo"
                if left>120 then left-=120 end
            end
            mark.Adornee=obj;mark.Enabled=obj~=nil
            mark.FillColor=if role=="guard" then colors.red else colors.teal
            if msg then
                local t=msg.."  ·  "..math.max(0,left).." s"
                if objective.Visible then goal.Text=t else income.Text=t end
            end
        end
    end)
end
update.OnClientEvent:Connect(function(kind,data)
    if kind=="wheel" then openThemes(true);return end
    if kind=="result" then require(script.Parent.WheelView).result(body,data,message);return end
    if kind=="islandArrival" then
        local camera=workspace.CurrentCamera
        if camera and camera.CameraType==Enum.CameraType.Custom and (camera.Focus.Position-camera.CFrame.Position).Magnitude>1 then
            camera.CFrame=CFrame.lookAt(data+Vector3.new(0,6,11),data+Vector3.new(0,2,-11))
        end
        return
    end
    if kind=="trade" then
        if data.phase=="invite" and data.receiver and panel.Visible and mode~="partners" then
            action:FireServer("trade","cancel",data.token);return
        end
        trade.draw(data);return
    end
    if kind=="tradeEnd" then
        if trade.token==data.token then
            trade.token=nil
            if mode=="trade" then close() end
            message(data.msg)
        end
        return
    end
    if kind=="raidMenu" then raidMenu(data);return end
    if kind=="raidAlarm" then
        if mode then close() end
        message(data)
        local group=game.SoundService:FindFirstChild("MFWorkshop")
        if group then
            local bell=Instance.new("Sound");bell.SoundId="rbxasset://sounds/volume_slider.ogg";bell.SoundGroup=group
            bell.Volume=.45;bell.PlaybackSpeed=1.45;bell.Parent=gui;bell:Play();game.Debris:AddItem(bell,3)
        end
        return
    end
    if kind=="state" then
        local archive=navDock:FindFirstChild("NavArchivo")
        if archive then archive.Glyph.Text=if data.pending>0 then "1" else "" end
    end
    if kind=="contracts" then jobs();return end
    if kind=="coins" then burst();return end
    if kind=="genetics" then genetics(1,false);return end
    if kind=="fused" then genetics(data,true);return end
    if kind=="storage" then openInventory();return end
    if kind=="buyDeck" then confirmGarden(nil,true);return end
    if kind=="upgradeFloor" or kind=="preserve" then confirmGarden(data);return end
    if kind=="accepted" then close();message(data);return end
    if kind=="shopGarden" then openGarden() elseif kind=="worldTop" then renderGlobal(data) elseif kind=="state" then refresh(data) elseif kind=="market" then marketData=data;redrawCatalog();redrawReactor();drawEvent();if data.reactor then local b=navDock:FindFirstChild("NavReactor");if b then b.Glyph.Text=if data.reactor.boost>1 then "x"..data.reactor.boost else "" end end elseif kind=="message" then message(data) elseif kind=="openAssembly" then openAssembly() elseif kind=="openReactor" then openReactor() end
end)
action:FireServer("refresh")
print("MF_PROTOTYPE_CLIENT_READY")
