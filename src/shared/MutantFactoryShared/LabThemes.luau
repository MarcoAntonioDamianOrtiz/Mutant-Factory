-- Production bonuses are exclusive per equipped lab.
local T={}
T.order={"industrial","bioluminescente","aurora","dorada"}
T.themes={
    industrial={name="Industrial",description="Estilo inicial",floor=Color3.fromRGB(158,199,196),wall=Color3.fromRGB(36,53,68),accent=Color3.fromRGB(31,198,181),panel=Color3.fromRGB(84,112,132)},
    bioluminescente={name="Bioluminiscente",description="3 contratos · +5% de producción",floor=Color3.fromRGB(114,174,125),wall=Color3.fromRGB(25,59,47),accent=Color3.fromRGB(174,244,101),panel=Color3.fromRGB(57,110,84)},
    aurora={name="Aurora",description="15 contratos · +15% de producción",floor=Color3.fromRGB(173,167,225),wall=Color3.fromRGB(44,34,84),accent=Color3.fromRGB(200,150,255),panel=Color3.fromRGB(102,78,158)},
    dorada={name="Dorada",description="Pase exclusivo · +15% de producción",floor=Color3.fromRGB(218,177,96),wall=Color3.fromRGB(84,64,38),accent=Color3.fromRGB(255,216,91),panel=Color3.fromRGB(150,113,49)},
}
function T.canEquip(id,contractsDone,goldOwned)
    return id=="industrial" or (id=="bioluminescente" and type(contractsDone)=="number" and contractsDone>=3) or (id=="aurora" and type(contractsDone)=="number" and contractsDone>=15) or (id=="dorada" and goldOwned==true)
end
function T.bonus(p)
    if not T.canEquip(p.theme,p.contractsDone,p.goldOwned) then return 0 end
    if p.theme=="bioluminescente" then return 5 end
    return if p.theme=="dorada" or p.theme=="aurora" then 15 else 0
end
return T

