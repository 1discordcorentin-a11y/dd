-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/sh_objets_modeles.lua












KvnUrssaf = KvnUrssaf or {}

KvnUrssaf.Modeles = KvnUrssaf.Modeles or {}
local Mo = KvnUrssaf.Modeles
Mo.Vue = "models/weapons/c_bugbait.mdl"
Mo.Monde = "models/weapons/w_bugbait.mdl"
Mo.VueFOV = 54
Mo.UseHands = false
Mo.HoldType = "passive"
Mo.HoldTypeLeve = "passive"


if CLIENT then
    KvnUrssaf.Bloc = KvnUrssaf.Bloc or {}
    local B = KvnUrssaf.Bloc
    B.Etat = B.Etat or {}
    local E = B.Etat
    if E.leve == nil then E.leve = 0 end
    if E.outil == nil then E.outil = "aucun" end
    if E.u1 == nil then E.u1 = 1 end
    if E.v1 == nil then E.v1 = 1 end
    if E.grade == nil then E.grade = 1 end
    B.Impact = B.Impact or 0
end

