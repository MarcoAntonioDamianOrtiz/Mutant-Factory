-- 2. La rotación y los premios siguen el mismo reloj de Factory.
local light=game:GetService("Lighting")
local tween=game:GetService("TweenService")
local rgb=Color3.fromRGB
local palette={
    {rgb(146,41,30),rgb(255,72,24),18.65,0},
    {rgb(68,48,115),rgb(180,139,255),21,3700},
    {rgb(55,66,83),rgb(123,146,163),17.8,0},
    {rgb(67,49,133),rgb(69,255,175),20,2900},
    {rgb(16,15,37),rgb(62,59,110),23.8,5000},
}
return function(map)
    local air=light:FindFirstChildOfClass("Atmosphere")
    local sky=light:FindFirstChildOfClass("Sky")
    local cloud=workspace.Terrain:FindFirstChildOfClass("Clouds")
    local original={Ambient=light.Ambient,OutdoorAmbient=light.OutdoorAmbient,ClockTime=light.ClockTime}
    local haze={Color=air.Color,Decay=air.Decay,Density=air.Density,Haze=air.Haze}
    local cover={Color=cloud.Color,Cover=cloud.Cover}
    local stars=sky.StarCount
    local function blend(obj,data)
        tween:Create(obj,TweenInfo.new(2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),data):Play()
    end
    return function(id)
        if map:GetAttribute("Weather")==id then return end
        local spec=palette[id]
        blend(light,if spec then {Ambient=spec[1],OutdoorAmbient=spec[1]:Lerp(spec[2],.26),ClockTime=spec[3]} else original)
        blend(air,if spec then {Color=spec[2],Decay=spec[1],Density=if id==5 then .08 else .36,Haze=if id==3 then 3 else 1.6} else haze)
        blend(cloud,if spec then {Color=spec[1],Cover=if id==3 then .95 elseif id>=4 then .04 else .48} else cover)
        blend(sky,{StarCount=if spec then spec[4] else stars})
        map:SetAttribute("Weather",id)
    end
end
