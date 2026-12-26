-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/sh_postes.lua
--[[ LBDH Capture - poste de garde : disposition partagée.

     Le serveur pose les pièces solides (couverture : sacs de sable, hérisson,
     barbelés, table, caisses, tonneau, mât du panneau), le client pose le
     décor (radio, chaise, filet) et dessine le panneau et la lanterne.
     Les deux calculent la même disposition à partir du centre (mât mg_ctf)
     et d'un lacet `yaw` = direction de l'OUVERTURE, tournée vers la base amie
     du camp qui tenait la zone quand le poste a été posé. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local MDL = {
    sacs      = "models/props_trenches/sandbags_curved.mdl",
    herisson  = "models/props_fortifications/hedgehog_large1.mdl",
    barbele   = "models/props_trenches/laplandwire256_01.mdl",
    filet     = "models/props_trenches/r_trenchcamo1.mdl",
    radio     = "models/radio/w_radio_ww2.mdl",
    caisse1   = "models/props_junk/wood_crate001a.mdl",
    caisse2   = "models/props_junk/wood_crate002a.mdl",
    tonneau   = "models/props_c17/oildrum001.mdl",
    table     = "models/props_c17/FurnitureTable001a.mdl",
    chaise    = "models/props_c17/chair02a.mdl",
    poteau    = "models/props_c17/signpole001.mdl",
}
C.ModelesPoste = MDL

-- Traces « monde seulement » : brushes ET displacements (MASK_SOLID_BRUSHONLY
-- ignore les displacements, donc tout le relief des maps), les entités non.
-- Même résultat des deux côtés, les props ne comptent pas.
local function MondeSeul(ent) return ent:IsWorld() end

local function Sol(x, y, zref)
    local tr = util.TraceLine({
        start  = Vector(x, y, zref + 90),
        endpos = Vector(x, y, zref - 300),
        mask   = MASK_SOLID,
        filter = MondeSeul,
    })
    if tr.Hit and not tr.StartSolid then return tr.HitPos.z end
    return nil
end

-- Un mur entre le mât et la pièce ?
local function Bloque(centre, p)
    local tr = util.TraceLine({
        start  = centre + Vector(0, 0, 30),
        endpos = Vector(p.x, p.y, p.z + 30),
        mask   = MASK_SOLID,
        filter = MondeSeul,
    })
    return tr.Hit
end

local function Diff(a, b)
    return math.abs(math.AngleDifference(a, b))
end

--[[ Retourne la liste des pièces : { cle, mdl, pos, ang, solide, scale }.
     `niveau` : "complet" | "leger". ]]
function C.LayoutPoste(centre, yaw, niveau)
    niveau = niveau or "complet"
    local pieces = {}
    local R = C.Config.Postes.rayon or 100
    local base = Angle(0, yaw, 0)
    local f, r = base:Forward(), base:Right()

    local zc = Sol(centre.x, centre.y, centre.z) or centre.z

    local function Ajouter(cle, mdl, pos, ang, solide, opts)
        local z = Sol(pos.x, pos.y, zc)
        if not z or math.abs(z - zc) > 48 then return nil end
        local p = Vector(pos.x, pos.y, z + ((opts and opts.dz) or 0))
        if Bloque(Vector(centre.x, centre.y, zc), p) then return nil end
        local piece = { cle = cle, mdl = mdl, pos = p, ang = ang, solide = solide, scale = opts and opts.scale }
        pieces[#pieces + 1] = piece
        return piece
    end

    -- Rang 1 : arc de sacs, ouvert de ±30° autour de l'entrée.
    local n = 14
    for i = 0, n - 1 do
        local a = yaw + i * 360 / n
        if Diff(a, yaw) > 30 then
            local d = Angle(0, a, 0):Forward()
            Ajouter("sacs" .. i, MDL.sacs, centre + d * R, Angle(0, a + 90, 0), true)
        end
    end

    -- Rang 2 : parapet plus haut face à l'ennemi (côté opposé à l'entrée).
    for i = 0, n - 1 do
        local a = yaw + (i + 0.5) * 360 / n
        if Diff(a, yaw + 180) < 70 then
            local d = Angle(0, a, 0):Forward()
            Ajouter("sacs2_" .. i, MDL.sacs, centre + d * (R - 4), Angle(0, a + 90, 0), true, { dz = 26 })
        end
    end

    -- Panneau du poste, à droite de l'entrée.
    local poteau = Ajouter("poteau", MDL.poteau, centre + f * (R + 8) + r * 46, Angle(0, yaw, 0), true)
    if poteau then
        poteau.panneau = true
        poteau.lanterne = poteau.pos + Vector(0, 0, 118)
    end

    if niveau == "leger" then return pieces end

    -- Couverture intérieure.
    local c1 = Ajouter("caisse1", MDL.caisse1, centre - f * 42 + r * 46, Angle(0, yaw + 20, 0), true)
    if c1 then Ajouter("caisse1b", MDL.caisse1, c1.pos, Angle(0, yaw - 15, 0), true, { dz = 36 }) end
    Ajouter("caisse2", MDL.caisse2, centre - f * 12 + r * 68, Angle(0, yaw + 70, 0), true)
    Ajouter("tonneau", MDL.tonneau, centre - f * 26 - r * 56, Angle(0, yaw, 0), true)
    local t = Ajouter("table", MDL.table, centre - f * 48 - r * 18, Angle(0, yaw + 90, 0), true)
    if t then
        Ajouter("radio", MDL.radio, t.pos, Angle(0, yaw + 180, 0), false, { dz = 30 })
        Ajouter("chaise", MDL.chaise, t.pos + f * 30, Angle(0, yaw + 90, 0), false)
    end
    Ajouter("filet", MDL.filet, centre - f * 84 + r * 18, Angle(0, yaw + 45, 0), false, { dz = 30 })

    -- Obstacles extérieurs, côté ennemi.
    Ajouter("herisson", MDL.herisson, centre - f * 152 - r * 108, Angle(0, yaw + 30, 0), true)
    Ajouter("barbele1", MDL.barbele, centre - f * 168 + r * 60, Angle(0, yaw, 0), true)
    Ajouter("barbele2", MDL.barbele, centre + r * 166 - f * 24, Angle(0, yaw + 90, 0), true)

    return pieces
end

--[[ Variante « en ligne » pour les rues et les cours : un muret de sacs droit
     face à l'ennemi, le panneau et les caisses derrière. Même contrôle du sol
     et des murs que l'arc. ]]
function C.LayoutPosteLigne(centre, yaw)
    local pieces = {}
    local base = Angle(0, yaw, 0)
    local f, r = base:Forward(), base:Right()
    local zc = Sol(centre.x, centre.y, centre.z) or centre.z

    local function Ajouter(cle, mdl, pos, ang, solide, opts)
        local z = Sol(pos.x, pos.y, zc)
        if not z or math.abs(z - zc) > 48 then return nil end
        local p = Vector(pos.x, pos.y, z + ((opts and opts.dz) or 0))
        if Bloque(Vector(centre.x, centre.y, zc), p) then return nil end
        local piece = { cle = cle, mdl = mdl, pos = p, ang = ang, solide = solide, scale = opts and opts.scale }
        pieces[#pieces + 1] = piece
        return piece
    end

    for k = -2, 2 do
        Ajouter("ligne" .. k, MDL.sacs, centre - f * 60 + r * (k * 46), Angle(0, yaw - 90, 0), true)
    end
    for k = -1, 1 do
        Ajouter("ligne2_" .. k, MDL.sacs, centre - f * 56 + r * (k * 46), Angle(0, yaw - 90, 0), true, { dz = 26 })
    end
    local poteau = Ajouter("poteau", MDL.poteau, centre + f * 24 + r * 74, Angle(0, yaw, 0), true)
    if poteau then
        poteau.panneau = true
        poteau.lanterne = poteau.pos + Vector(0, 0, 118)
    end
    local c1 = Ajouter("caisse1", MDL.caisse1, centre + f * 8 - r * 62, Angle(0, yaw + 15, 0), true)
    if c1 then Ajouter("caisse1b", MDL.caisse1, c1.pos, Angle(0, yaw - 10, 0), true, { dz = 36 }) end
    Ajouter("tonneau", MDL.tonneau, centre + f * 30 + r * 22, Angle(0, yaw, 0), true)
    Ajouter("barbele1", MDL.barbele, centre - f * 150, Angle(0, yaw, 0), true)
    return pieces
end

-- Disposition d'un poste selon sa variante (« complet », « leger », « ligne »).
function C.LayoutPosteVariante(centre, yaw, variante)
    if variante == "ligne" then return C.LayoutPosteLigne(centre, yaw) end
    return C.LayoutPoste(centre, yaw, variante)
end

function C.CompterSolides(pieces)
    local n = 0
    for _, p in ipairs(pieces) do if p.solide then n = n + 1 end end
    return n
end

--[[ Le pied du mât est-il sur un toit, une dalle de bunker ou un mur ?
     Surface pentue (toit), ou le sol tombe de plus de 80 u tout autour
     (plateforme). Vrai aussi quand on ne trouve pas de sol. ]]
function C.SurStructure(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 24), endpos = pos - Vector(0, 0, 200), mask = MASK_SOLID, filter = MondeSeul })
    if not tr.Hit or tr.StartSolid then return true end
    if tr.HitNormal.z < 0.82 then return true end
    local gz = tr.HitPos.z
    local chutes, testes = 0, 0
    for k = 0, 7 do
        local d = Angle(0, k * 45, 0):Forward()
        for _, rr in ipairs({ 150, 260 }) do
            local p = pos + d * rr
            local t2 = util.TraceLine({ start = Vector(p.x, p.y, gz + 60), endpos = Vector(p.x, p.y, gz - 800), mask = MASK_SOLID, filter = MondeSeul })
            if not t2.StartSolid then
                testes = testes + 1
                if not t2.Hit or t2.HitPos.z < gz - 80 then chutes = chutes + 1 end
            end
        end
    end
    return testes > 0 and chutes >= math.max(4, testes * 0.4)
end

-- Sol praticable (pente douce) sous un point, cherché depuis `haut` jusqu'à `bas`.
function C.SolPraticable(x, y, haut, bas)
    local tr = util.TraceLine({ start = Vector(x, y, haut), endpos = Vector(x, y, bas), mask = MASK_SOLID, filter = MondeSeul })
    if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.88 then return nil end
    return tr.HitPos
end

