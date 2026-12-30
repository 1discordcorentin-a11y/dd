-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_1_jarre.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
--  SAKIN : LA JARRE SAKIN (client) - l'aura de poussiere d'or du porteur
--
--  Modele : models/slayn/arkaia/arkaia_hyoutan2/arkaia_hyoutan2.mdl (axe local +Z = goulot ;
--  bouchon de z 18.8 a 21.2 ; ventre bas r 11.2 ; z -19.3 a 21.2), porte au dos par l'objet
--  « ark_jarre_sakin » (os Spine2, backpackPos (0,-10,0), backpackAng (-110,180,0)).
--
--  Couches (dessinees a la main, plafonnees par porteur, DA du Cercueil d'Or : or ocre,
--  poussiere dense eclairee en relief, paillettes, jamais de « lumiere magique ») :
--    1. FUMEROLLES : petites bouffees d'or (atlas de volutes du Sakin) qui sortent du goulot,
--       montent en tournant, enflent et se dissipent ; au repos par « respirations ».
--    2. FILET      : un mince filet de grains qui coule du bord du goulot le long de la jarre.
--    3. AURA       : 2 (repos) a 3 (combat) echarpes de poussiere (un courant granuleux, des
--       grains en orbite, 3 bouffees) qui tournent lentement autour du dos et des epaules.
--    4. PAILLETTES : rares etoiles d'or sur la jarre et dans l'aura.
--    5. HALO       : chaleur doree tres douce derriere la jarre.
--    6. BRAS (intensite > 0.55) : deux brins d'or PLEIN (matiere SAKIN_OR si chargee, sinon
--       rubans) jaillissent du goulot, passent par l'epaule et s'enroulent autour du bras
--       jusqu'a la main ; tourbillon de poussiere a la main.
--
--  API :
--    SAKIN_JARRE.Dessiner(jarre, intensite, t, porteur, opts)
--        UNE fois par image dans PostDrawTranslucentRenderables (hors skybox/profondeur).
--        intensite 0 = repos, 1 = combat/technique ; t = CurTime() ; porteur = entite animee
--        (joueur ou ClientsideModel) ; opts = { bras = 0..1 (force les brins), cote = "R"|"L" }.
--        Un 2e appel dans la meme image redessine sans simuler (ex. apres un flou).
--    SAKIN_JARRE.Emettre(jarre, force)   bouffee franche au goulot (lancer d'une technique)
--    SAKIN_JARRE.Suivre(jarre, porteur, opts) / .Intensite(jarre, k) / .Lacher(jarre)
--        mode automatique : un hook interne dessine les jarres suivies (intensite lissee).
--    SAKIN_JARRE.Oublier(jarre)   SAKIN_JARRE.Stats(jarre) -> bouffees, grains, paillettes
--
--  Le crochet de dessin n'existe que tant qu'une jarre est suivie (le temps d'une technique).
--
--  Cout par porteur : <= 40 bouffees (25 particules + 9 bouffees d'aura), <= 120 grains,
--  <= 14 paillettes, 3 rubans d'aura ; 6 appels de dessin au repos (halo, rubans d'aura, grains,
--  bouffees triees en 2 passes : translucide + additive legere, paillettes) ; + 8 en combat
--  (2 brins x 4 passes SAKIN_OR, ou 1 appel de rubans sans SAKIN_OR) ; rien au-dela de
--  DIST_MAX (1500 u) ; ni aura ni rubans au-dela de DIST_LOD (800 u), debits / 2.
--  Pas d'allocation dans les boucles (scratch hoistes, tableaux par etat) ; par image et par
--  porteur : GetPos/GetAngles de la jarre, 1 a 4 GetBonePosition (os mis en cache).
-- ============================================================================
SAKIN_JARRE = SAKIN_JARRE or {}
local J = SAKIN_JARRE

J.MAX_BOUFFEES = 40
J.MAX_GRAINS = 120
J.MAX_PAIL = 14
J.DIST_MAX = 1500
J.DIST_LOD = 800
J.GOULOT_Z = 19.4           -- local : sortie du goulot (sous le bouchon)
J.BOUCHON_Z = 21.2
J.BAS_Z = -19.3
J.VENT_X, J.VENT_Y = 3, 1.2 -- derive des fumerolles (u/s)
J.LUMIERE = true            -- petite lumiere doree en combat (intensite > 0.6)
J.TUBES = true              -- brins du bras en or plein (SAKIN_OR) quand le module est present
J.TEINTE = { 255, 206, 118 }
J.TEX = {
    volute = "slayn/arkaia/arkaia_sakin/arkaia_sakin_volute",     -- atlas HD 2x2 commun (bouffees lisses, sans grain)
    grain = "slayn/arkaia/arkaia_sakin_jarre/arkaia_sakin_jarre_grain",
    ruban = "slayn/arkaia/arkaia_sakin_jarre/arkaia_sakin_jarre_ruban",    -- courant d'aura HD lisse (1024x256)
    pail = "slayn/arkaia/arkaia_sakin/arkaia_sakin_or_etoile",
    halo = "particle/particle_glow_04",
}

-- profil mesure du modele (z local -> rayon), releve sur le .vvd
local PROFIL = { { -19.3, 0 }, { -18.4, 4.2 }, { -17.4, 6.9 }, { -16.4, 7.7 }, { -15.4, 8.4 }, { -14.4, 9.4 }, { -13.2, 10.5 },
    { -11.2, 11.07 }, { -9.2, 11.23 }, { -7.1, 11.24 }, { -5.1, 10.95 }, { -3.1, 10.25 }, { -1.1, 8.66 }, { 1.0, 8.51 },
    { 3.0, 8.7 }, { 5.0, 9.85 }, { 7.0, 10.35 }, { 9.1, 10.46 }, { 11.1, 10.35 }, { 13.1, 9.77 }, { 14.8, 8.36 },
    { 16.4, 6.99 }, { 17.6, 5.91 }, { 18.4, 4.25 }, { 18.8, 2.12 }, { 20.4, 1.8 }, { 21.2, 0 } }
local PR, PR_Z0, PR_PAS = {}, -20, 0.5
do
    for i = 0, 84 do
        local z = PR_Z0 + i * PR_PAS
        local r = 0
        for k = 2, #PROFIL do
            local a, b = PROFIL[k - 1], PROFIL[k]
            if z >= a[1] and z <= b[1] then r = a[2] + (b[2] - a[2]) * (z - a[1]) / (b[1] - a[1]) break end
        end
        PR[i] = r
    end
end
local function Rayon(z)
    local f = (z - PR_Z0) / PR_PAS
    if f <= 0 or f >= 84 then return 0 end
    local i = f - f % 1
    return PR[i] + (PR[i + 1] - PR[i]) * (f - i)
end
J.Rayon = Rayon

local sin, cos, sqrt, min, max, abs, floor, pi = math.sin, math.cos, math.sqrt, math.min, math.max, math.abs, math.floor, math.pi
local Rand, random = math.Rand, math.random
local TAU = pi * 2
local RAD = pi / 180

-- Une texture du pack absente (item Workshop pas encore republie) : repli sur une texture
-- du jeu, jamais le damier violet.
local function TexOK(tex) return file.Exists("materials/" .. tex .. ".vtf", "GAME") end
J.ATLAS = TexOK(J.TEX.volute)            -- sans l'atlas 2x2, la bouffee prend toute la texture
if not J.ATLAS then J.TEX.volute = "particle/particle_smokegrenade" end
if not TexOK(J.TEX.grain) then J.TEX.grain = "particle/particle_glow_04" end
if not TexOK(J.TEX.ruban) then J.TEX.ruban = "trails/smoke" end
if not TexOK(J.TEX.pail) then J.TEX.pail = "particle/particle_glow_04" end

local function M(nom, tex, add)
    return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = tex, ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
        ["$translucent"] = "1", ["$additive"] = add and "1" or "0", ["$nocull"] = "1" })
end
local MAT = {
    volute = M("ArkJarreVolute4", J.TEX.volute),
    voluteAdd = M("ArkJarreVoluteAdd4", J.TEX.volute, true),
    grain = M("ArkJarreGrain2", J.TEX.grain),
    ruban = M("ArkJarreRuban4", J.TEX.ruban),
    pail = M("ArkJarrePaillette2", J.TEX.pail, true),
    halo = M("ArkJarreHalo2", J.TEX.halo, true),
}
J.Mat = MAT

local OR = { { 78, 54, 18 }, { 146, 106, 40 }, { 204, 160, 72 }, { 238, 204, 124 }, { 255, 243, 208 } }
local function Or(t)
    local x = (t < 0 and 0 or (t > 1 and 1 or t)) * 4
    local i = floor(x) + 1
    local j = min(i + 1, 5)
    local f = x - (i - 1)
    local a, b = OR[i], OR[j]
    return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
end

local mesh_Begin, mesh_End, mesh_Position, mesh_TexCoord, mesh_Color, mesh_AdvanceVertex =
    mesh.Begin, mesh.End, mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local vP, vS = Vector(), Vector()
local COL = Color(255, 255, 255, 255)
local COL_HALO = Color(255, 190, 100, 0)
local COL_CONT = Color(48, 22, 6)

-- ── etat par jarre ──────────────────────────────────────────────────────────
local NB_TUBE, NR_TUBE, NSEG_E = 26, 6, 18          -- echantillons le long d'un brin, cotes de l'anneau
local function Grille(ni, nj)
    local g = { ni = ni, nj = nj, P = {}, N = {}, U = {}, V = {}, sens = {} }
    for k = 1, ni * nj do g.P[k] = Vector() g.N[k] = Vector(0, 0, 1) g.U[k] = 0 g.V[k] = 0 end
    return g
end
local ETATS = setmetatable({}, { __mode = "k" })
local nLum = 0
local function Etat(jarre)
    local e = ETATS[jarre]
    if e then return e end
    nLum = nLum + 1
    e = { t = nil, acc = {}, frame = -1, lumId = 47100 + nLum % 400, lum = 1, lumT = -1,
        nb = 0, BX = {}, BY = {}, BZ = {}, BVX = {}, BVY = {}, BVZ = {}, BAGE = {}, BVIE = {}, BS0 = {}, BS1 = {},
        BA = {}, BROT = {}, BROTV = {}, BQ = {}, BL = {}, BFL = {}, BFR = {},
        ng = 0, GX = {}, GY = {}, GZ = {}, GVX = {}, GVY = {}, GVZ = {}, GAGE = {}, GVIE = {}, GS = {}, GT = {}, GM = {},
        np = 0, KX = {}, KY = {}, KZ = {}, KAGE = {}, KVIE = {}, KS = {},
        -- liste de dessin des bouffees (particules + chapelets d'aura), triee
        nd = 0, DX = {}, DY = {}, DZ = {}, DS = {}, DA = {}, DR = {}, DQ = {}, DL = {}, D = {}, ORD = {},
        os = {}, E = { {}, {}, {} } }
    e.tubes = { Grille(NB_TUBE, NR_TUBE + 1), Grille(NB_TUBE, NR_TUBE + 1) }
    e.optsOr = { contour = 0.35, couleurContour = COL_CONT, lisere = 0.55, echelleFlux = 2.4, defil = 0, contraste = 2.0, sombre = 0.06, t = 0 }
    ETATS[jarre] = e
    return e
end
J.Etat = Etat

local function Acc(e, cle, debit, dt)
    local a = (e.acc[cle] or 0) + debit * dt
    local n = floor(a)
    e.acc[cle] = a - n
    return n
end

local function Bouffee(e, x, y, z, vx, vy, vz, vie, s0, s1, a, lum, flotte, frein)
    if e.nb >= J.MAX_BOUFFEES - 15 then return end         -- 15 places gardees pour l'aura
    local n = e.nb + 1
    e.nb = n
    e.BX[n], e.BY[n], e.BZ[n], e.BVX[n], e.BVY[n], e.BVZ[n] = x, y, z, vx, vy, vz
    e.BAGE[n], e.BVIE[n], e.BS0[n], e.BS1[n], e.BA[n] = 0, vie, s0, s1, a
    e.BROT[n], e.BROTV[n], e.BQ[n], e.BL[n], e.BFL[n], e.BFR[n] = Rand(0, TAU), Rand(-1.1, 1.1), random(0, 3), lum or 1, flotte or 3, frein or 1.3
end

-- mode : 0 = libre (gravite), 1 = glisse sur la jarre, 2 = flotte (aura)
local function Grain(e, x, y, z, vx, vy, vz, vie, taille, teinte, mode)
    if e.ng >= J.MAX_GRAINS then return end
    local n = e.ng + 1
    e.ng = n
    e.GX[n], e.GY[n], e.GZ[n], e.GVX[n], e.GVY[n], e.GVZ[n] = x, y, z, vx, vy, vz
    e.GAGE[n], e.GVIE[n], e.GS[n], e.GT[n], e.GM[n] = 0, vie, taille, teinte, mode
end

local function Paillette(e, x, y, z, vie, taille)
    if e.np >= J.MAX_PAIL then return end
    local n = e.np + 1
    e.np = n
    e.KX[n], e.KY[n], e.KZ[n], e.KAGE[n], e.KVIE[n], e.KS[n] = x, y, z, 0, vie, taille
end

-- repere de la jarre (axes calcules a la main depuis les angles : pas de Vector de plus)
local function Repere(e, jarre)
    local o, a = jarre:GetPos(), jarre:GetAngles()
    local p, y, r = a.p * RAD, a.y * RAD, a.r * RAD
    local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)
    e.ox, e.oy, e.oz = o.x, o.y, o.z
    e.fx, e.fy, e.fz = cp * cy, cp * sy, -sp
    e.lx, e.ly, e.lz = -(-sr * sp * cy + cr * sy), -(-sr * sp * sy - cr * cy), sr * cp    -- axe local Y = -Right
    e.ux, e.uy, e.uz = cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
end
local function Monde(e, a, b, c)
    return e.ox + e.fx * a + e.lx * b + e.ux * c, e.oy + e.fy * a + e.ly * b + e.uy * c, e.oz + e.fz * a + e.lz * b + e.uz * c
end

local function Os(e, porteur, nom)
    local m = porteur:GetModel()
    if e.osModele ~= m then e.osModele = m e.os = {} end
    local id = e.os[nom]
    if id == nil then id = porteur:LookupBone(nom) or false e.os[nom] = id end
    if not id then return nil end
    return porteur:GetBonePosition(id)
end
local OS_R = { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand" }
local OS_L = { "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand" }
local OS_DOS = "ValveBiped.Bip01_Spine2"
local PointBras            -- defini plus bas (dessin) ; utilise aussi pour la poussiere des brins
local function PointBrasMonde(e, s, ph, t) return PointBras(e, s, ph, t) end

-- ── emission + simulation (une fois par image) ─────────────────────────────
local function Simuler(e, k, dt, t, porteur, kBras, cote, loin)
    local deb = loin and 0.5 or 1
    local gx, gy, gz = Monde(e, 0, 0, J.GOULOT_Z)
    local ux, uy, uz = e.ux, e.uy, e.uz
    -- 1. fumerolles : bouffees qui montent en tournant ; respirations au repos
    local souffle = 0.25 + 0.75 * max(0, sin(t * 3.3 + e.lumId)) ^ 2
    local debF = k > 0.5 and (5 + 9 * k) or (7 + 6 * k) * souffle * 1.7
    for _ = 1, Acc(e, "fum", debF * deb, dt) do
        local a = Rand(0, TAU)
        local ca, sa = cos(a), sin(a)
        local rx, ry, rz = e.fx * ca + e.lx * sa, e.fy * ca + e.ly * sa, e.fz * ca + e.lz * sa
        local x, y, z = gx + rx * 1.2 + ux * 1.6, gy + ry * 1.2 + uy * 1.6, gz + rz * 1.2 + uz * 1.6
        local v = Rand(4, 8) + 14 * k
        local tg = Rand(3, 6) * ((random() < 0.5) and -1 or 1)
        local tx, ty, tz = e.lx * ca - e.fx * sa, e.ly * ca - e.fy * sa, e.lz * ca - e.fz * sa
        Bouffee(e, x, y, z, ux * v + tx * tg + rx * 3, uy * v + ty * tg + ry * 3, uz * v + tz * tg + Rand(3, 6),
            Rand(0.6, 1.0) + 0.5 * k, Rand(1.0, 1.5) + 1.0 * k, Rand(3.0, 4.3) + 6.5 * k, Rand(205, 240), Rand(1.0, 1.12), 2, 1.5)
        -- des grains et, parfois, une paillette s'echappent avec la bouffee
        Grain(e, x, y, z, ux * v * 1.4 + Rand(-8, 8), uy * v * 1.4 + Rand(-8, 8), uz * v * 1.4 + Rand(4, 14), Rand(0.5, 0.9), Rand(0.22, 0.38), Rand(0.6, 1), 2)
        if random() < 0.12 then Paillette(e, x + Rand(-2, 2), y + Rand(-2, 2), z + Rand(1, 5), Rand(0.25, 0.45), Rand(2, 3.4)) end
    end
    -- 2. filet : un mince filet coule du bord le plus bas du goulot
    do
        local dx, dy, dz = ux * uz, uy * uz, -1 + uz * uz          -- « bas » projete sur le plan du goulot
        local dl = sqrt(dx * dx + dy * dy + dz * dz)
        if dl < 0.2 then dx, dy, dz, dl = e.fx, e.fy, e.fz, 1 end
        dx, dy, dz = dx / dl, dy / dl, dz / dl
        for _ = 1, Acc(e, "filet", (36 + 40 * k) * deb, dt) do
            local x, y, z = gx + dx * 2.3 - ux * 0.5 + Rand(-0.3, 0.3), gy + dy * 2.3 - uy * 0.5 + Rand(-0.3, 0.3), gz + dz * 2.3 - uz * 0.5
            local v = Rand(5, 12) + 24 * k
            Grain(e, x, y, z, dx * v + Rand(-2, 2), dy * v + Rand(-2, 2), dz * v + Rand(-2, 2),
                Rand(0.8, 1.3) - 0.3 * k, Rand(0.17, 0.28), Rand(0.3, 0.75), 1)
        end
    end
    -- 3. aura : chapelets en orbite autour du porteur (Spine2) ou, sans porteur, de la jarre
    local cx, cy, cz
    local sp = porteur and IsValid(porteur) and Os(e, porteur, OS_DOS)
    if sp then cx, cy, cz = sp.x, sp.y, sp.z + 4 else cx, cy, cz = Monde(e, 0, 0, 0) end
    e.cx, e.cy, e.cz = cx, cy, cz
    local nE = loin and 0 or (k > 0.35 and 3 or 2)
    e.nE = nE
    for i = 1, nE do
        local sens = (i % 2 == 0) and -1 or 1
        local w = (0.5 + 1.7 * k) * sens * (1 + 0.12 * i)
        local E = e.E[i]
        E.th0 = i * 2.1 + w * t
        E.arc = (1.9 + 1.3 * k) * sens
        E.R = 27 + 6 * k + 2 * sin(t * 0.7 + i)
        E.h0 = (i - 2) * 10 + 4 + 3 * sin(t * 0.9 + i * 1.7)
        E.pente = (i == 2 and -6 or 6) * (1 + 0.6 * k)
        E.sens = sens
    end
    if nE > 0 then
        for _ = 1, Acc(e, "aura", (34 + 40 * k) * deb, dt) do
            local E = e.E[random(nE)]
            local s = Rand(0, 1)
            local th = E.th0 + E.arc * s
            local R = E.R + Rand(-4, 4)
            local vt = (16 + 46 * k) * E.sens
            Grain(e, cx + cos(th) * R, cy + sin(th) * R, cz + E.h0 + E.pente * s + Rand(-3, 3), -sin(th) * vt, cos(th) * vt, Rand(-4, 8),
                Rand(0.6, 1.0) - 0.25 * k, Rand(0.3, 0.55), Rand(0.55, 1), 2)
        end
    end
    -- 4. paillettes
    for _ = 1, Acc(e, "pail", (2.2 + 7 * k) * deb, dt) do
        if random() < 0.55 or nE == 0 then
            local z = Rand(-15, 18)
            local a = Rand(0, TAU)
            local r = Rayon(z) + 0.4
            local x, y, zz = Monde(e, cos(a) * r, sin(a) * r, z)
            Paillette(e, x, y, zz, Rand(0.25, 0.5), Rand(2.2, 4))
        else
            local E = e.E[random(nE)]
            local s = Rand(0.1, 0.9)
            local th = E.th0 + E.arc * s
            Paillette(e, cx + cos(th) * E.R, cy + sin(th) * E.R, cz + E.h0 + E.pente * s, Rand(0.2, 0.45), Rand(2.5, 4.5))
        end
    end
    -- 6. le bras
    e.brasOk = false
    if kBras > 0.01 and sp then
        local nm = cote == "L" and OS_L or OS_R
        local pE, pC, pM = Os(e, porteur, nm[1]), Os(e, porteur, nm[2]), Os(e, porteur, nm[3])
        if pE and pC and pM then
            e.brasOk = true
            e.ex, e.ey, e.ez = pE.x, pE.y, pE.z
            e.bx, e.by, e.bz = pC.x, pC.y, pC.z
            e.mx, e.my, e.mz = pM.x, pM.y, pM.z
            e.gx, e.gy, e.gz = gx, gy, gz
            local arrive = kBras > 0.85 and 1 or 0
            for _ = 1, Acc(e, "main", 60 * kBras * deb, dt) do
                local a = Rand(0, TAU)
                local r = Rand(3, 7)
                Grain(e, pM.x + cos(a) * r, pM.y + sin(a) * r, pM.z + Rand(-3, 3), -sin(a) * 60 + Rand(-20, 20), cos(a) * 60 + Rand(-20, 20),
                    Rand(-10, 30), Rand(0.35, 0.7), Rand(0.4, 0.7), Rand(0.4, 1), 0)
            end
            for _ = 1, Acc(e, "mainB", 7 * kBras * arrive * deb, dt) do
                Bouffee(e, pM.x + Rand(-3, 3), pM.y + Rand(-3, 3), pM.z + Rand(-3, 3), Rand(-25, 25), Rand(-25, 25), Rand(0, 20),
                    Rand(0.8, 1.2), Rand(2.5, 4), Rand(9, 14), Rand(180, 220), Rand(0.95, 1.1), 2, 1.6)
            end
            e.tPous = e.tPous or 0
            for _ = 1, Acc(e, "brinB", 24 * kBras * deb, dt) do
                local x, y, z = PointBrasMonde(e, Rand(0.05, min(1, kBras * 1.15)), Rand(0, 1) < 0.5 and 0 or pi, t)
                Bouffee(e, x, y, z, Rand(-12, 12), Rand(-12, 12), Rand(-4, 10), Rand(0.5, 0.9), Rand(1.5, 2.2), Rand(4.2, 6.5),
                    Rand(190, 230), Rand(1.0, 1.12), 2, 1.8)
            end
            for _ = 1, Acc(e, "brin", 40 * kBras * deb, dt) do
                local s = Rand(0, 1)
                Grain(e, pE.x + (pM.x - pE.x) * s + Rand(-5, 5), pE.y + (pM.y - pE.y) * s + Rand(-5, 5), pE.z + (pM.z - pE.z) * s + Rand(-5, 5),
                    Rand(-20, 20), Rand(-20, 20), Rand(-30, 10), Rand(0.4, 0.8), Rand(0.35, 0.6), Rand(0.35, 0.95), 0)
            end
        end
    end
    -- ── bouffees ──
    local i = 1
    while i <= e.nb do
        local age = e.BAGE[i] + dt
        if age >= e.BVIE[i] then
            local n = e.nb
            e.BX[i], e.BY[i], e.BZ[i], e.BVX[i], e.BVY[i], e.BVZ[i] = e.BX[n], e.BY[n], e.BZ[n], e.BVX[n], e.BVY[n], e.BVZ[n]
            e.BAGE[i], e.BVIE[i], e.BS0[i], e.BS1[i], e.BA[i] = e.BAGE[n], e.BVIE[n], e.BS0[n], e.BS1[n], e.BA[n]
            e.BROT[i], e.BROTV[i], e.BQ[i], e.BL[i], e.BFL[i], e.BFR[i] = e.BROT[n], e.BROTV[n], e.BQ[n], e.BL[n], e.BFL[n], e.BFR[n]
            e.nb = n - 1
        else
            e.BAGE[i] = age
            local fr = max(0, 1 - e.BFR[i] * dt)
            e.BVX[i] = e.BVX[i] * fr + J.VENT_X * dt
            e.BVY[i] = e.BVY[i] * fr + J.VENT_Y * dt
            e.BVZ[i] = e.BVZ[i] * fr + e.BFL[i] * dt
            e.BX[i], e.BY[i], e.BZ[i] = e.BX[i] + e.BVX[i] * dt, e.BY[i] + e.BVY[i] * dt, e.BZ[i] + e.BVZ[i] * dt
            e.BROT[i] = e.BROT[i] + e.BROTV[i] * dt
            i = i + 1
        end
    end
    -- ── grains ──
    i = 1
    local G = 260 * dt
    while i <= e.ng do
        local age = e.GAGE[i] + dt
        if age >= e.GVIE[i] then
            local n = e.ng
            e.GX[i], e.GY[i], e.GZ[i], e.GVX[i], e.GVY[i], e.GVZ[i] = e.GX[n], e.GY[n], e.GZ[n], e.GVX[n], e.GVY[n], e.GVZ[n]
            e.GAGE[i], e.GVIE[i], e.GS[i], e.GT[i], e.GM[i] = e.GAGE[n], e.GVIE[n], e.GS[n], e.GT[n], e.GM[n]
            e.ng = n - 1
        else
            e.GAGE[i] = age
            local m = e.GM[i]
            local vx, vy, vz = e.GVX[i], e.GVY[i], e.GVZ[i]
            if m == 2 then
                local dx, dy = e.GX[i] - cx, e.GY[i] - cy
                local d = sqrt(dx * dx + dy * dy) + 1e-3
                local fr = max(0, 1 - 0.6 * dt)
                vx, vy, vz = (vx - dx / d * 30 * dt) * fr, (vy - dy / d * 30 * dt) * fr, vz * fr - 6 * dt
            else
                vz = vz - G
                local fr = max(0, 1 - 0.4 * dt)
                vx, vy = vx * fr, vy * fr
            end
            local x, y, z = e.GX[i] + vx * dt, e.GY[i] + vy * dt, e.GZ[i] + vz * dt
            if m == 1 then
                -- glisse : tenu hors du volume de la jarre (profil mesure)
                local dx, dy, dz = x - e.ox, y - e.oy, z - e.oz
                local lz = dx * e.ux + dy * e.uy + dz * e.uz
                if lz > J.BAS_Z + 0.5 and lz < J.BOUCHON_Z then
                    local la = dx * e.fx + dy * e.fy + dz * e.fz
                    local lb = dx * e.lx + dy * e.ly + dz * e.lz
                    local rr = sqrt(la * la + lb * lb) + 1e-4
                    local rp = Rayon(lz) + 0.35
                    if rr < rp then
                        local nx = (e.fx * la + e.lx * lb) / rr
                        local ny = (e.fy * la + e.ly * lb) / rr
                        local nz = (e.fz * la + e.lz * lb) / rr
                        x, y, z = x + nx * (rp - rr), y + ny * (rp - rr), z + nz * (rp - rr)
                        local vn = vx * nx + vy * ny + vz * nz
                        if vn < 0 then vx, vy, vz = vx - nx * vn, vy - ny * vn, vz - nz * vn end
                        local f = max(0, 1 - 2.2 * dt)
                        vx, vy, vz = vx * f, vy * f, vz * f
                    end
                end
            end
            e.GX[i], e.GY[i], e.GZ[i], e.GVX[i], e.GVY[i], e.GVZ[i] = x, y, z, vx, vy, vz
            i = i + 1
        end
    end
    -- ── paillettes ──
    i = 1
    while i <= e.np do
        local age = e.KAGE[i] + dt
        if age >= e.KVIE[i] then
            local n = e.np
            e.KX[i], e.KY[i], e.KZ[i], e.KAGE[i], e.KVIE[i], e.KS[i] = e.KX[n], e.KY[n], e.KZ[n], e.KAGE[n], e.KVIE[n], e.KS[n]
            e.np = n - 1
        else
            e.KAGE[i] = age
            i = i + 1
        end
    end
end

--- bouffee franche au goulot (lancer d'une technique) ; force 0..1+
function J.Emettre(jarre, force)
    if not IsValid(jarre) then return end
    local e = Etat(jarre)
    force = force or 1
    Repere(e, jarre)
    local gx, gy, gz = Monde(e, 0, 0, J.GOULOT_Z + 1)
    local ux, uy, uz = e.ux, e.uy, e.uz
    for _ = 1, floor(14 * force) do
        local v = Rand(30, 100) * force
        Bouffee(e, gx + Rand(-2, 2), gy + Rand(-2, 2), gz + Rand(-2, 2), ux * v + Rand(-50, 50), uy * v + Rand(-50, 50), uz * v * 0.5 + Rand(-10, 20),
            Rand(0.7, 1.2), Rand(3.5, 5), Rand(11, 16), Rand(200, 235), Rand(0.95, 1.12), -4, 1.8)
    end
    for _ = 1, floor(45 * force) do
        local v = Rand(60, 220) * force
        Grain(e, gx, gy, gz, ux * v + Rand(-70, 70), uy * v + Rand(-70, 70), uz * v * 0.6 + Rand(0, 60),
            Rand(0.5, 1.0), Rand(0.4, 0.7), Rand(0.35, 1), 0)
    end
    for _ = 1, 5 do Paillette(e, gx + Rand(-6, 6), gy + Rand(-6, 6), gz + Rand(0, 10), Rand(0.3, 0.6), Rand(3, 5)) end
end

-- ── dessin ──────────────────────────────────────────────────────────────────
local EX, EY, EZ = 0, 0, 0
local CRX, CRY, CRZ, CUX, CUY, CUZ = 1, 0, 0, 0, 0, 1   -- axes droite/haut de la camera
local camFrame = -1
local function Camera()
    local fn = FrameNumber()
    if fn == camFrame then return end
    camFrame = fn
    local eye, ea = EyePos(), EyeAngles()
    EX, EY, EZ = eye.x, eye.y, eye.z
    local p, y, rr = ea.p * RAD, ea.y * RAD, ea.r * RAD
    local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(rr), cos(rr)
    CRX, CRY, CRZ = -sr * sp * cy + cr * sy, -sr * sp * sy - cr * cy, -sr * cp
    CUX, CUY, CUZ = cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
end
local RX, RY, RZ = {}, {}, {}
local function PlusLoin(D) return function(a, b) return D[a] > D[b] end end

-- chemin d'un brin du bras : s 0..1 (0..0.25 goulot -> au-dessus de l'epaule ; puis helice autour du bras)
function PointBras(e, s, phase, t)
    if s < 0.25 then
        local u = s / 0.25
        local hx, hy, hz = e.ex, e.ey, e.ez + 11
        local mx, my, mz = (e.gx + hx) * 0.5, (e.gy + hy) * 0.5, max(e.gz, hz) + 10
        local a, b, c = (1 - u) * (1 - u), 2 * u * (1 - u), u * u
        local ox = 2.2 * sin(u * 9 + t * 7 + phase)
        return a * e.gx + b * mx + c * hx + ox, a * e.gy + b * my + c * hy, a * e.gz + b * mz + c * hz + ox * 0.5
    end
    local u = (s - 0.25) / 0.75
    local px, py, pz, dx, dy, dz
    if u < 0.5 then
        local v = u / 0.5
        px, py, pz = e.ex + (e.bx - e.ex) * v, e.ey + (e.by - e.ey) * v, e.ez + (e.bz - e.ez) * v
        dx, dy, dz = e.bx - e.ex, e.by - e.ey, e.bz - e.ez
    else
        local v = (u - 0.5) / 0.5
        px, py, pz = e.bx + (e.mx - e.bx) * v, e.by + (e.my - e.by) * v, e.bz + (e.mz - e.bz) * v
        dx, dy, dz = e.mx - e.bx, e.my - e.by, e.mz - e.bz
    end
    local dl = sqrt(dx * dx + dy * dy + dz * dz) + 1e-4
    dx, dy, dz = dx / dl, dy / dl, dz / dl
    local ax, ay = dy, -dx
    local al = sqrt(ax * ax + ay * ay)
    if al < 0.05 then ax, ay, al = 1, 0, 1 end
    ax, ay = ax / al, ay / al
    local bx, by, bz = -dz * ay, dz * ax, dx * ay - dy * ax
    local th = u * TAU * (1.6 + 0.25 * sin(t * 1.3 + phase)) + phase + t * 6 + 0.7 * sin(u * 9 + t * 3)
    local r = (8.5 - 4 * u) * (1 + 0.22 * sin(u * 13 + t * 4 + phase) + 0.1 * sin(u * 31 - t * 6))
    local c, sn = cos(th) * r, sin(th) * r
    return px + ax * c + bx * sn, py + ay * c + by * sn, pz + bz * sn
end

-- sens des quads d'un tube (face avant = cote de la normale)
local function Sens(g)
    local ni, nj, P, N, S = g.ni, g.nj, g.P, g.N, g.sens
    local q = 0
    for i = 0, ni - 2 do
        for j = 0, nj - 2 do
            q = q + 1
            local a, b = i * nj + j + 1, (i + 1) * nj + j + 1
            local pa, pb, pc, pd = P[a], P[b], P[b + 1], P[a + 1]
            local ux, uy, uz = pc.x - pa.x, pc.y - pa.y, pc.z - pa.z
            local vx, vy, vz = pd.x - pb.x, pd.y - pb.y, pd.z - pb.z
            local fx, fy, fz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
            local na, nb, nc, nd = N[a], N[b], N[b + 1], N[a + 1]
            S[q] = fx * (na.x + nb.x + nc.x + nd.x) + fy * (na.y + nb.y + nc.y + nd.y) + fz * (na.z + nb.z + nc.z + nd.z) > 0
        end
    end
end

-- un brin en tube le long de RX/RY/RZ (n = NB_TUBE points), rayon r0, effile aux bouts
local function Tube(g, r0, t, ph)
    local n, nj = NB_TUBE, NR_TUBE + 1
    local P, N, U, V = g.P, g.N, g.U, g.V
    local long = 0
    for m = 1, n do
        local ma, mb = max(1, m - 1), min(n, m + 1)
        local tx, ty, tz = RX[mb] - RX[ma], RY[mb] - RY[ma], RZ[mb] - RZ[ma]
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        if m > 1 then
            local dx, dy, dz = RX[m] - RX[m - 1], RY[m] - RY[m - 1], RZ[m] - RZ[m - 1]
            long = long + sqrt(dx * dx + dy * dy + dz * dz)
        end
        -- repere : la verticale (ou l'axe X si le brin est vertical)
        local bx, by, bz = ty, -tx, 0
        local bl = sqrt(bx * bx + by * by)
        if bl < 0.1 then bx, by, bz, bl = 0, tz, -ty, sqrt(tz * tz + ty * ty) + 1e-6 end
        bx, by, bz = bx / bl, by / bl, bz / bl
        local nx, ny, nz = by * tz - bz * ty, bz * tx - bx * tz, bx * ty - by * tx
        local s = (m - 1) / (n - 1)
        local r = r0 * min(1, s * 7 + 0.15) * min(1, (1 - s) * 5 + 0.2) * (1 + 0.28 * sin(s * 17 + t * 6 + ph) * sin(s * 7 - t * 2 + ph * 2))
        for jj = 0, NR_TUBE do
            local a = jj / NR_TUBE * TAU
            local c, sn = cos(a), sin(a)
            local qx, qy, qz = bx * c + nx * sn, by * c + ny * sn, bz * c + nz * sn
            local k = (m - 1) * nj + jj + 1
            P[k]:SetUnpacked(RX[m] + qx * r, RY[m] + qy * r, RZ[m] + qz * r)
            N[k]:SetUnpacked(qx, qy, qz)
            U[k] = jj / NR_TUBE * 1.2
            V[k] = long / 16
        end
    end
    Sens(g)
end

-- ruban face camera (repli sans SAKIN_OR)
local function Ruban(n, l, r, g, b, a, udec, uech)
    for kk = 1, n do
        local ka, kb = max(1, kk - 1), min(n, kk + 1)
        local tx, ty, tz = RX[kb] - RX[ka], RY[kb] - RY[ka], RZ[kb] - RZ[ka]
        local vx, vy, vz = RX[kk] - EX, RY[kk] - EY, RZ[kk] - EZ
        local wx, wy, wz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
        local wl = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
        local s = (kk - 1) / (n - 1)
        local f = sin(s * pi) ^ 0.6
        local w = l * (0.25 + 0.75 * f) / wl
        local u = s * uech - udec
        local al = a * f
        vP:SetUnpacked(RX[kk] + wx * w, RY[kk] + wy * w, RZ[kk] + wz * w)
        vS:SetUnpacked(RX[kk] - wx * w, RY[kk] - wy * w, RZ[kk] - wz * w)
        if kk > 1 then
            mesh_Position(vS) mesh_TexCoord(0, u, 1) mesh_Color(r, g, b, al) mesh_AdvanceVertex()
            mesh_Position(vP) mesh_TexCoord(0, u, 0) mesh_Color(r, g, b, al) mesh_AdvanceVertex()
        end
        if kk < n then
            mesh_Position(vP) mesh_TexCoord(0, u, 0) mesh_Color(r, g, b, al) mesh_AdvanceVertex()
            mesh_Position(vS) mesh_TexCoord(0, u, 1) mesh_Color(r, g, b, al) mesh_AdvanceVertex()
        end
    end
end

local function Dessin(e, k, t, kBras, loin)
    local lum = e.lum
    local T = J.TEINTE
    -- 5. halo (additif, tres doux)
    render.SetMaterial(MAT.halo)
    local hx, hy, hz = Monde(e, 0, 0, 2)
    vP:SetUnpacked(hx, hy, hz)
    COL_HALO.a = (10 + 30 * k) * lum
    local s = 44 + 46 * k
    render.DrawSprite(vP, s, s * 1.2, COL_HALO)
    -- 3. aura : le courant de chaque echarpe (ruban fin et granuleux)
    local nE0 = loin and 0 or (e.nE or 0)
    if nE0 > 0 then
        render.SetMaterial(MAT.ruban)
        mesh_Begin(MATERIAL_QUADS, nE0 * (NSEG_E - 1))
        local r, g, b = min(255, 255 * lum), min(255, 222 * lum), min(255, 150 * lum)
        for i = 1, nE0 do
            local E = e.E[i]
            for j = 1, NSEG_E do
                local sj = (j - 1) / (NSEG_E - 1)
                local th = E.th0 + E.arc * sj
                local R = E.R * (1 + 0.05 * sin(sj * 7 + t * 2 + i))
                RX[j] = e.cx + cos(th) * R
                RY[j] = e.cy + sin(th) * R
                RZ[j] = e.cz + E.h0 + E.pente * sj + 1.5 * sin(sj * 5 + t * 1.6 + i)
            end
            Ruban(NSEG_E, 2.0 + 1.4 * k, r, g, b, 80 + 40 * k, t * (0.6 + 1.2 * k) * E.sens + i * 0.37, 2.2)
        end
        mesh_End()
    end
    -- 6. brins du bras
    if e.brasOk and kBras > 0.02 then
        local tete = min(1, kBras * 1.15)
        local O = SAKIN_OR
        if J.TUBES and O and O.Dessiner then
            local opts = e.optsOr
            opts.t = t
            opts.defil = -t * 2.2
            for bi = 1, 2 do
                for j = 1, NB_TUBE do
                    RX[j], RY[j], RZ[j] = PointBras(e, (j - 1) / (NB_TUBE - 1) * tete, (bi - 1) * pi, t)
                end
                local g = e.tubes[bi]
                Tube(g, (bi == 1 and 1.75 or 1.35) * (0.4 + 0.6 * kBras), t, bi)
                O.Dessiner(g, opts)
            end
        else
            render.SetMaterial(MAT.ruban)
            mesh_Begin(MATERIAL_QUADS, 2 * (NB_TUBE - 1))
            for bi = 1, 2 do
                for j = 1, NB_TUBE do
                    RX[j], RY[j], RZ[j] = PointBras(e, (j - 1) / (NB_TUBE - 1) * tete, (bi - 1) * pi, t)
                end
                Ruban(NB_TUBE, 3.2 * kBras + 0.6, min(255, 255 * lum), min(255, 220 * lum), min(255, 142 * lum), 245 * min(1, kBras * 1.6), t * 2.8 + bi * 0.5, 4)
            end
            mesh_End()
        end
    end
    -- 1. grains
    local ng = e.ng
    if ng > 0 then
        render.SetMaterial(MAT.grain)
        local rx, ry, rz, ux, uy, uz = CRX, CRY, CRZ, CUX, CUY, CUZ
        mesh_Begin(MATERIAL_QUADS, ng)
        for i = 1, ng do
            local kk = e.GAGE[i] / e.GVIE[i]
            local sz = e.GS[i]
            local a = 255 * min(1, e.GAGE[i] * 10) * (1 - kk) ^ 0.8
            local cr_, cg_, cb_ = Or(e.GT[i])
            cr_, cg_, cb_ = min(255, cr_ * lum), min(255, cg_ * lum), min(255, cb_ * lum)
            local x, y, z = e.GX[i], e.GY[i], e.GZ[i]
            local ax, ay, az, bx, by, bz = rx * sz, ry * sz, rz * sz, ux * sz, uy * sz, uz * sz
            vP:SetUnpacked(x - ax + bx, y - ay + by, z - az + bz) mesh_Position(vP) mesh_TexCoord(0, 0, 0) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
            vP:SetUnpacked(x + ax + bx, y + ay + by, z + az + bz) mesh_Position(vP) mesh_TexCoord(0, 1, 0) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
            vP:SetUnpacked(x + ax - bx, y + ay - by, z + az - bz) mesh_Position(vP) mesh_TexCoord(0, 1, 1) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
            vP:SetUnpacked(x - ax - bx, y - ay - by, z - az - bz) mesh_Position(vP) mesh_TexCoord(0, 0, 1) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
        end
        mesh_End()
    end
    -- 2. bouffees : particules + chapelets d'aura, triees de la plus lointaine a la plus proche
    local DX, DY, DZ, DS, DA, DR, DQ, DL = e.DX, e.DY, e.DZ, e.DS, e.DA, e.DR, e.DQ, e.DL
    local nd = 0
    for i = 1, e.nb do
        local kk = e.BAGE[i] / e.BVIE[i]
        nd = nd + 1
        DX[nd], DY[nd], DZ[nd] = e.BX[i], e.BY[i], e.BZ[i]
        DS[nd] = e.BS0[i] + (e.BS1[i] - e.BS0[i]) * sqrt(kk)
        DA[nd] = e.BA[i] * min(1, e.BAGE[i] * 6) * (1 - kk * kk) ^ 1.2
        DR[nd], DQ[nd], DL[nd] = e.BROT[i], e.BQ[i], e.BL[i]
    end
    local nE = loin and 0 or (e.nE or 0)
    for i = 1, nE do
        local E = e.E[i]
        for j = 1, 3 do
            local sj = (j - 0.5) / 3
            local th = E.th0 + E.arc * sj
            local R = E.R * (1 + 0.05 * sin(sj * 7 + t * 2 + i))
            local f = sin(pi * sj)
            nd = nd + 1
            DX[nd] = e.cx + cos(th) * R
            DY[nd] = e.cy + sin(th) * R
            DZ[nd] = e.cz + E.h0 + E.pente * sj + 1.5 * sin(sj * 5 + t * 1.6 + i)
            DS[nd] = (3.4 + 2.6 * k) * (0.6 + 0.4 * f) * (1 + 0.12 * sin(t * 2.3 + j + i))
            DA[nd] = (60 + 60 * k) * f ^ 0.7
            DR[nd], DQ[nd], DL[nd] = t * 0.4 * E.sens + j * 1.7 + i, (i + j) % 4, 1.0
        end
    end
    if nd > 0 then
        local D, ORD = e.D, e.ORD
        for i = 1, nd do
            local dx, dy, dz = DX[i] - EX, DY[i] - EY, DZ[i] - EZ
            D[i] = dx * dx + dy * dy + dz * dz
            ORD[i] = i
        end
        for i = nd + 1, #ORD do ORD[i] = nil end
        e.tri = e.tri or PlusLoin(D)
        table.sort(ORD, e.tri)
        local rx, ry, rz, ux, uy, uz = CRX, CRY, CRZ, CUX, CUY, CUZ
        local atlas, du = J.ATLAS, J.ATLAS and 0.5 or 1
        for passe = 1, 2 do
            local add = passe == 2
            render.SetMaterial(add and MAT.voluteAdd or MAT.volute)
            local fa = add and 0.13 or 1
            mesh_Begin(MATERIAL_QUADS, nd)
            for o = 1, nd do
                local i = ORD[o]
                local sz = DS[i]
                local c, sn = cos(DR[i]), sin(DR[i])
                local ax, ay, az = (rx * c + ux * sn) * sz, (ry * c + uy * sn) * sz, (rz * c + uz * sn) * sz
                local bx, by, bz = (-rx * sn + ux * c) * sz, (-ry * sn + uy * c) * sz, (-rz * sn + uz * c) * sz
                local q = DQ[i]
                local u0, v0 = (q % 2) * 0.5, floor(q / 2) * 0.5
                if not atlas then u0, v0 = 0, 0 end
                local l = DL[i] * lum
                local cr_, cg_, cb_, a = min(255, T[1] * l), min(255, T[2] * l), min(255, T[3] * l), min(255, DA[i]) * fa
                local x, y, z = DX[i], DY[i], DZ[i]
                vP:SetUnpacked(x - ax + bx, y - ay + by, z - az + bz) mesh_Position(vP) mesh_TexCoord(0, u0, v0) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
                vP:SetUnpacked(x + ax + bx, y + ay + by, z + az + bz) mesh_Position(vP) mesh_TexCoord(0, u0 + du, v0) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
                vP:SetUnpacked(x + ax - bx, y + ay - by, z + az - bz) mesh_Position(vP) mesh_TexCoord(0, u0 + du, v0 + du) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
                vP:SetUnpacked(x - ax - bx, y - ay - by, z - az - bz) mesh_Position(vP) mesh_TexCoord(0, u0, v0 + du) mesh_Color(cr_, cg_, cb_, a) mesh_AdvanceVertex()
            end
            mesh_End()
        end
    end
    e.nd = nd
    -- 4. paillettes (etoiles additives) : montent puis s'eteignent
    local np = e.np
    if np > 0 then
        render.SetMaterial(MAT.pail)
        local rx, ry, rz, ux, uy, uz = CRX, CRY, CRZ, CUX, CUY, CUZ
        mesh_Begin(MATERIAL_QUADS, np)
        for i = 1, np do
            local kk = e.KAGE[i] / e.KVIE[i]
            local f = sin(kk * pi)
            local sz = e.KS[i] * (0.3 + 0.9 * f) * 0.5
            local a = 255 * f
            local x, y, z = e.KX[i], e.KY[i], e.KZ[i]
            local ax, ay, az, bx, by, bz = rx * sz, ry * sz, rz * sz, ux * sz, uy * sz, uz * sz
            vP:SetUnpacked(x - ax + bx, y - ay + by, z - az + bz) mesh_Position(vP) mesh_TexCoord(0, 0, 0) mesh_Color(255, 236, 180, a) mesh_AdvanceVertex()
            vP:SetUnpacked(x + ax + bx, y + ay + by, z + az + bz) mesh_Position(vP) mesh_TexCoord(0, 1, 0) mesh_Color(255, 236, 180, a) mesh_AdvanceVertex()
            vP:SetUnpacked(x + ax - bx, y + ay - by, z + az - bz) mesh_Position(vP) mesh_TexCoord(0, 1, 1) mesh_Color(255, 236, 180, a) mesh_AdvanceVertex()
            vP:SetUnpacked(x - ax - bx, y - ay - by, z - az - bz) mesh_Position(vP) mesh_TexCoord(0, 0, 1) mesh_Color(255, 236, 180, a) mesh_AdvanceVertex()
        end
        mesh_End()
    end
end

--- a appeler une fois par image (PostDrawTranslucentRenderables, hors skybox)
function J.Dessiner(jarre, intensite, t, porteur, opts)
    if not IsValid(jarre) then return end
    local e = Etat(jarre)
    Camera()
    local o = jarre:GetPos()
    local dx, dy, dz = o.x - EX, o.y - EY, o.z - EZ
    local d2 = dx * dx + dy * dy + dz * dz
    if d2 > J.DIST_MAX * J.DIST_MAX then
        e.nb, e.ng, e.np, e.t = 0, 0, 0, nil
        return
    end
    local loin = d2 > J.DIST_LOD * J.DIST_LOD
    t = t or CurTime()
    local k = intensite or 0
    k = k < 0 and 0 or (k > 1 and 1 or k)
    local kBras = opts and opts.bras
    if kBras == nil then
        kBras = (k - 0.55) / 0.35
        kBras = kBras < 0 and 0 or (kBras > 1 and 1 or kBras)
        kBras = kBras * kBras * (3 - 2 * kBras)
    end
    local fn = FrameNumber()
    if e.frame ~= fn then
        e.frame = fn
        local dt = e.t and (t - e.t) or 0
        if dt < 0 then dt = 0 elseif dt > 0.1 then dt = 0.1 end
        e.t = t
        Repere(e, jarre)
        if t - e.lumT > 0.25 or t < e.lumT then
            e.lumT = t
            local lc = render.GetLightColor(o)
            local L = 0.3 * lc.x + 0.59 * lc.y + 0.11 * lc.z
            e.lum = math.Clamp(0.86 + 0.3 * L, 0.9, 1.1)
        end
        Simuler(e, k, dt, t, porteur, kBras, opts and opts.cote, loin)
        if J.LUMIERE and k > 0.6 and not loin then
            local dl = DynamicLight(e.lumId)
            if dl then
                local x, y, z = Monde(e, 0, 0, J.GOULOT_Z + 10)
                vP:SetUnpacked(x, y, z + 6)
                dl.pos = vP
                dl.r, dl.g, dl.b = 255, 196, 110
                dl.brightness = 0.3 * (k - 0.6) / 0.4
                dl.size = 130
                dl.decay = 400
                dl.dietime = CurTime() + 0.1
            end
        end
    end
    Dessin(e, k, t, kBras, loin)
end

function J.Stats(jarre)
    local e = ETATS[jarre]
    if not e then return 0, 0, 0 end
    return e.nd or e.nb, e.ng, e.np
end
function J.Oublier(jarre) ETATS[jarre] = nil end
--- vide la jarre (porteur cache) : rien de fige ne reapparait a son retour
function J.Masquer(jarre)
    local e = ETATS[jarre]
    if e then e.nb, e.ng, e.np, e.t = 0, 0, 0, nil end
end

-- ── mode automatique ───────────────────────────────────────────────────────
J.Suivies = J.Suivies or {}
local SUIV = J.Suivies
function J.Suivre(jarre, porteur, opts)
    for _, s in ipairs(SUIV) do if s.jarre == jarre then s.porteur = porteur s.opts = opts return s end end
    local s = { jarre = jarre, porteur = porteur, cible = 0, k = 0, opts = opts }
    SUIV[#SUIV + 1] = s
    J.Reveiller()
    return s
end
function J.Intensite(jarre, k)
    for _, s in ipairs(SUIV) do if s.jarre == jarre then s.cible = k return end end
end
function J.Lacher(jarre)
    for i = #SUIV, 1, -1 do if SUIV[i].jarre == jarre then table.remove(SUIV, i) end end
    ETATS[jarre] = nil
end
local moi
-- Le modele du dos n'est replace que dans le PostPlayerDraw du porteur : un porteur qui n'a
-- pas ete dessine cette image (hors champ, cull cosmetique, vue a la 1re personne) laisse sa
-- jarre a l'ancienne place. Loin de son porteur = perimee.
local PERIME2 = 120 * 120
local function Visible(s)
    local p = s.porteur
    if not IsValid(p) then return false end
    if p == moi and not p:ShouldDrawLocalPlayer() then return false end
    if ARK_CosmeticCulled and ARK_CosmeticCulled(p) then return false end
    return s.jarre:GetPos():DistToSqr(p:GetPos()) < PERIME2
end
local dernierT
local function Translucide(depth, sky, sky3d)
    if depth or sky3d or ARK_KIRI_RENDU then return end
    if not SUIV[1] then
        hook.Remove("PostDrawTranslucentRenderables", "Ark_Sakin_JarreAura")
        return
    end
    moi = LocalPlayer()
    local t = CurTime()
    local dt = dernierT and math.Clamp(t - dernierT, 0, 0.1) or 0
    dernierT = t
    for i = #SUIV, 1, -1 do
        local s = SUIV[i]
        if not IsValid(s.jarre) then
            table.remove(SUIV, i)
        elseif not Visible(s) then
            if not s.cachee then s.cachee = true J.Masquer(s.jarre) end
        else
            s.cachee = nil
            local v = s.cible > s.k and 2.4 or 1.1
            s.k = s.k + math.Clamp(s.cible - s.k, -v * dt, v * dt)
            J.Dessiner(s.jarre, s.k, t, s.porteur, s.opts)
        end
    end
end

function J.Reveiller()
    dernierT = nil
    hook.Add("PostDrawTranslucentRenderables", "Ark_Sakin_JarreAura", Translucide)
end

