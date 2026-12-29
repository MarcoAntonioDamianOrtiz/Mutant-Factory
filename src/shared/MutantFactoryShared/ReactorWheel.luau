local W={}
W.products={cash=3754976810,luck=3754976855,spin=3754976886}
W.period=10800
W.duration=180
W.items={
    {"100 M","Común",50,40,"coins",Color3.fromRGB(81,218,206)},
    {"350 M","Inusual",20,20,"coins",Color3.fromRGB(172,244,89)},
    {"+1 giro","Especial",12,12,"Portal",Color3.fromRGB(100,189,255)},
    {"Suerte x2 · 3 min","Épico",8,8,"Reactor",Color3.fromRGB(201,148,255)},
    {"Cabeza Gel","Raro",8,16,"mascota",Color3.fromRGB(255,133,169)},
    {"Alas Doradas","Legendario",2,4,"dorada",Color3.fromRGB(255,200,62)},
}
function W.index(roll,lucky)
    for i,row in W.items do
        roll-=row[if lucky then 4 else 3]
        if roll<=0 then return i end
    end
end
return W
