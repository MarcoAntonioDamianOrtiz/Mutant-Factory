local G={}
G.privatePrice=100
G.privateEnabled=false -- Roblox requires a public experience.
G.titles={
    {"Rey",2134655302,Enum.Font.GothamBold,Color3.fromRGB(255,164,26),Color3.fromRGB(255,252,167)},
    {"Leyenda",2134904887,Enum.Font.SciFi,Color3.fromRGB(60,208,255),Color3.fromRGB(156,255,227)},
    {"Místico",2134998454,Enum.Font.Fantasy,Color3.fromRGB(161,111,255),Color3.fromRGB(255,173,247)},
    {"Infernal",2134679219,Enum.Font.Bangers,Color3.fromRGB(255,68,42),Color3.fromRGB(255,220,62)},
}
-- name, pass, rarity, effect, cooldown, travel, incapacitation
G.gear={
    {"Mano Básica",0,1,"Derribo · 3 s",3,7,3},
    {"Mano de Hierro",2134320145,2,"Empuje 15 · sacudida",3,15,0},
    {"Mano Eléctrica",2134322102,3,"Parálisis · 2 s",3,9,2},
    {"Mano Infernal",2134655303,4,"Empuje 30 · fuego 4 s",3,30,0},
    {"Mano Nuclear",2134509650,5,"Empuje 40 · derribo 5 s",3,40,5},
    {"Pistola Congeladora",2134910988,4,"Hielo 3 s · recarga 3 s",3,0,3},
    {"Cañón de Gravedad",2134761222,5,"Hasta 10 studs · recarga 10 s",10,-70,0},
}
-- Se mantienen los IDs anteriores para respetar los pases ya comprados.
G.gear[2].coins=500
G.gear[3].coins=1500
G.gear[4].coins=5000
G.keys={"ManoBasica","ManoHierro","ManoElectrica","ManoInfernal","ManoNuclear","PistolaCongeladora","CanonGravedad"}
G.extras={speed=3754993661,title=3754993693}
function G.titleIndex(name)
    local key=string.lower(name):gsub("í","i"):gsub("Í","i")
    for i,t in G.titles do if string.lower(t[1]):gsub("í","i")==key then return i end end
end
return G
