-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_objets_monde.lua














local O = KvnUrssaf.Objets
local B = KvnUrssaf.Bloc
local RG = B.Reglages


RG.monde = RG.monde or { pos = Vector(2.69, -0.77, -5.39), ang = Angle(-44.9, 134.9, -155.8) }

RG.mondeLeve = RG.mondeLeve or { pos = Vector(2.69, -0.77, -5.39), ang = Angle(-44.9, 134.9, -155.8) }
RG.outilMonde = RG.outilMonde or {
    surligneur = { pos = Vector(3.2, -1.1, 0.6), ang = Angle(-20, 200, 90) },
    tampon = { pos = Vector(3.6, -1.6, 0.2), ang = Angle(0, 90, 90) },
}

local DIST_MAX = 1400 * 1400
local DIST_DETAIL = 600 * 600


function B.MatriceMonde(ply)
    local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local h = b and ply:GetBoneMatrix(b)
    if not h then return nil end
    local leve = ply:GetNW2Bool("kvn_urssaf_leve", false)
    local c = leve and RG.mondeLeve or RG.monde
    return h * O.TR(c.pos, c.ang), h
end

function B.DessinerMonde(arme, ply)
    ply = ply or (IsValid(arme) and arme:GetOwner())
    if not IsValid(ply) then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local d2 = EyePos():DistToSqr(ply:GetPos())
    if d2 > DIST_MAX then return end
    local m = B.MatriceMonde(ply)
    if not m then return end
    local detail = d2 < DIST_DETAIL
    O.Mesurer(m:GetTranslation(), 1, 0.05)
    O.Appliquer()
    local grade = ply:GetNW2Int("kvn_urssaf_grade", 1)
    B.DessinerPlanche(m, { variante = B.Variante(math.max(grade, 1)), niveau = O.Niveau, sansPince = not detail })

    local outil = ply:GetNW2String("kvn_urssaf_outil", "")
    local Ou = KvnUrssaf.Outils
    if detail and Ou and (outil == "surligneur" or outil == "tampon") then
        local b = ply:LookupBone("ValveBiped.Bip01_L_Hand")
        local h = b and ply:GetBoneMatrix(b)
        if h then
            local r = RG.outilMonde[outil]
            local mo = h * O.TR(r.pos, r.ang)
            O.Appliquer()
            if outil == "surligneur" then Ou.Surligneur(mo, O.Niveau) else Ou.Tampon(mo, O.Niveau) end
        end
    end
    O.FinEclairage()
end

