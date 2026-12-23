-- Cosmetic-only themes. Gold is reserved for a future verified entitlement.
local T={}
T.order={"industrial","bioluminescente","dorada"}
T.themes={
    industrial={name="Industrial",description="Estilo inicial",floor=Color3.fromRGB(158,199,196),wall=Color3.fromRGB(36,53,68),accent=Color3.fromRGB(31,198,181),panel=Color3.fromRGB(84,112,132)},
    bioluminescente={name="Bioluminiscente",description="Completa 3 contratos",floor=Color3.fromRGB(114,174,125),wall=Color3.fromRGB(25,59,47),accent=Color3.fromRGB(174,244,101),panel=Color3.fromRGB(57,110,84)},
    dorada={name="Dorada",description="Exclusiva Robux (proximamente)",floor=Color3.fromRGB(218,177,96),wall=Color3.fromRGB(84,64,38),accent=Color3.fromRGB(255,216,91),panel=Color3.fromRGB(150,113,49)},
}
function T.canEquip(id,contractsDone)
    return id=="industrial" or (id=="bioluminescente" and type(contractsDone)=="number" and contractsDone>=3)
end
return T

