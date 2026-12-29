local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Service=game:GetService("ProximityPromptService")
local Tags=game:GetService("CollectionService")
local player=Players.LocalPlayer
local hud=player.PlayerGui:WaitForChild("MutantFactoryHUD")
local panel=hud:WaitForChild("Panel")
local map=workspace:WaitForChild("MutantFactoryMap")
local card=Instance.new("TextButton")
card.Name="Interaction";card.Text="";card.BackgroundColor3=Color3.fromRGB(10,23,42)
card.Visible=false;card.ZIndex=7;card.Parent=hud
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=card
local border=Instance.new("UIStroke");border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;border.Thickness=2;border.Parent=card
local function line(y,h,max)
    local t=Instance.new("TextLabel");t.Size=UDim2.new(1,-16,h,0);t.Position=UDim2.new(0,8,y,0)
    t.TextColor3=Color3.new(1,1,1);t.BackgroundTransparency=1;t.TextScaled=true;t.Font=Enum.Font.GothamBold
    t.ZIndex=8;t.Parent=card
    local limit=Instance.new("UITextSizeConstraint");limit.MaxTextSize=max;limit.Parent=t
    return t
end
local title=line(.04,.31,17)
local detail=line(.37,.23,14)
local action=line(.63,.31,17)
local current,input
Service.PromptShown:Connect(function(p,device)
    if p:IsDescendantOf(map) and p.Style==Enum.ProximityPromptStyle.Custom then current=p;input=device end
end)
Service.PromptHidden:Connect(function(p) if current==p then current=nil;card.Visible=false end end)
panel:GetPropertyChangedSignal("Visible"):Connect(function()
    Service.Enabled=not panel.Visible
    if panel.Visible then current=nil;card.Visible=false end
end)
local pressed
card.InputBegan:Connect(function(key)
    if key.UserInputType==Enum.UserInputType.Touch or key.UserInputType==Enum.UserInputType.MouseButton1 then pressed=current end
end)
card.Activated:Connect(function()
    local p=current
    if p and p==pressed and p.Parent and not panel.Visible then p:InputHoldBegin();p:InputHoldEnd() end
    pressed=nil
end)
local layer=Instance.new("ScreenGui")
layer.Name="FactorySigns";layer.IgnoreGuiInset=true;layer.ResetOnSpawn=false;layer.DisplayOrder=2;layer.Parent=player.PlayerGui
local signs={}
local boxes,list={},{}
panel:GetPropertyChangedSignal("Visible"):Connect(function() layer.Enabled=not panel.Visible end)
layer.Enabled=not panel.Visible
local function track(g)
    if g:IsA("BillboardGui") and g.Name=="Sign" then signs[g]={};g.Enabled=false end
end
map.DescendantAdded:Connect(track)
map.DescendantRemoving:Connect(function(g)
    local entry=signs[g]
    if entry and entry.view then entry.view:Destroy() end
    signs[g]=nil
end)
for _,g in map:GetDescendants() do track(g) end
local elapsed=0
Run.RenderStepped:Connect(function(dt)
    if panel.Visible then return end
    local interval=1/(if player:GetAttribute("MFQuality")==1 then 15 else 30)
    elapsed+=dt;if elapsed<interval then return end;elapsed%=interval
    local cam=workspace.CurrentCamera;if not cam then return end
    local w,h=hud.AbsoluteSize.X,hud.AbsoluteSize.Y
    local portrait=w<h
    local used=0
    local function reserve(x,y,sx,sy)
        used+=1
        local box=boxes[used]
        if not box then box=table.create(4);boxes[used]=box end
        box[1],box[2],box[3],box[4]=x-6,y-6,x+sx+6,y+sy+6
    end
    local function free(x,y,sx,sy)
        if x<4 or y<4 or (y<55 and x<330) or x+sx>w-4 or y+sy>h-4 then return false end
        for index=1,used do
            local b=boxes[index]
            if x<b[3] and x+sx>b[1] and y<b[4] and y+sy>b[2] then return false end
        end
        return true
    end
    local p=current
    local obj=p and p.Parent
    card.Visible=obj~=nil and not panel.Visible
    if card.Visible then
        local size=math.min(300,math.floor(w*(if portrait then .88 else .41)))
        local height=if h<500 then 66 else 84
        card.Size=UDim2.fromOffset(size,height)
        card.Position=UDim2.fromOffset(if portrait then (w-size)/2 else w-size-14,if portrait then 258 else math.max(105,h*.42-height/2))
        if obj.Name=="Claim" and not portrait then
            card.Position=UDim2.fromOffset(14,math.max(90,h*.42-height/2))
        end
        local sign=obj:FindFirstChild("Sign")
        local f=sign and sign:FindFirstChild("Frame")
        local tint=if f then f.Title.TextColor3 else Color3.fromRGB(87,249,201)
        title.Text=if f then f.Title.Text else p.ObjectText
        detail.Text=if f then f.Detail.Text else "Laboratorio"
        border.Color=tint;title.TextColor3=tint
        local key=if input==Enum.ProximityPromptInputType.Touch then "Tocar" elseif input==Enum.ProximityPromptInputType.Gamepad then "X" else "E"
        local left=math.ceil((obj:GetAttribute("ReadyAt") or 0)-workspace:GetServerTimeNow())
        if obj.Name:match("^Berry%d$") then
            detail.Text=if left>0 then "Madurando" else "Venta automática al cosechar"
        end
        local verb=p.ActionText
        if obj.Name=="Raid" then
            if obj.Parent:GetAttribute("OwnerUserId")==player.UserId then verb="Ver radar"
            elseif player:GetAttribute("RaidRole")=="open" and detail.Text:find("En juego",1,true) then verb="Tomar réplica"
            else verb="Consultar base" end
        end
        action.Text=if left>0 then "Disponible en "..left.." s" else "["..key.."]  "..verb
    end
    for _,v in hud:GetChildren() do
        if v:IsA("GuiObject") and v.Visible then
            local pos=v.AbsolutePosition-hud.AbsolutePosition
            reserve(pos.X,pos.Y,v.AbsoluteSize.X,v.AbsoluteSize.Y)
        end
    end
    table.clear(list)
    local settings=hud.Wallet:FindFirstChild("Settings")
    if hud.Wallet.Visible and settings and settings.Position.Y.Scale==1 then
        local pos=settings.AbsolutePosition-hud.AbsolutePosition
        reserve(pos.X,pos.Y,settings.AbsoluteSize.X,settings.AbsoluteSize.Y)
    end
    for g,entry in signs do
        local a=g.Parent
        local show=false
        if a and a:IsA("BasePart") and not panel.Visible and a~=obj then
            local dist=(a.Position-cam.CFrame.Position).Magnitude
            local offer=dist<=g.MaxDistance and Tags:HasTag(a,"MFMovingOffer")
            if dist<=g.MaxDistance and not (offer and obj) and a:GetAttribute("Vacant")~=false then
                local point,visible=cam:WorldToViewportPoint(a.Position+g.StudsOffsetWorldSpace)
                if visible then
                    entry.g=g;entry.point=point;entry.offer=offer
                    entry.score=dist-(if a.Name=="Header" then 150 elseif offer then 50 else 0)
                    table.insert(list,entry)
                    show=true
                end
            end
        end
        if not show and entry.view then
            entry.view.Visible=false
            if not entry.hiddenAt then entry.hiddenAt=time()
            elseif time()-entry.hiddenAt>8 then entry.view:Destroy();entry.view=nil end
        elseif show then entry.hiddenAt=nil end
    end
    table.sort(list,function(a,b) return a.score<b.score end)
    local offers=0
    for _,item in list do
        local g=item.g;local sx,sy=g.Size.X.Offset,g.Size.Y.Offset
        local x,y=item.point.X-sx/2,item.point.Y-sy/2
        local entry=signs[g]
        local f=g:FindFirstChild("Frame")
        local visible=f and f:FindFirstChild("Title") and f:FindFirstChild("Detail") and (not item.offer or offers<2) and free(x,y,sx,sy)
        if visible then
            if not entry.view then
                entry.view=f:Clone()
                for _,t in {entry.view.Title,entry.view.Detail} do
                    local limit=Instance.new("UITextSizeConstraint");limit.MaxTextSize=t.TextSize;limit.Parent=t
                    t.TextScaled=true
                end
                entry.view.Parent=layer
            end
            local view=entry.view
            view.Position=UDim2.fromOffset(x,y);view.Size=UDim2.fromOffset(sx,sy)
            view.Title.Text=f.Title.Text;view.Title.TextColor3=f.Title.TextColor3
            view.Detail.Text=f.Detail.Text
            if view:FindFirstChild("Portrait") then
                view.Portrait.Image=f.Portrait.Image
                view.Portrait.Position=UDim2.fromOffset(4,10)
                for _,line in {view.Title,view.Detail} do
                    line.Position=UDim2.new(0,49,line.Position.Y.Scale,line.Position.Y.Offset)
                    line.Size=UDim2.new(1,-53,line.Size.Y.Scale,line.Size.Y.Offset)
                end
            end
            reserve(x,y,sx,sy);if item.offer then offers+=1 end
        end
        if entry.view then entry.view.Visible=visible==true end
    end
end)
