-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_sakin_0_or.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
-- ───────────────────────────────────────────────────────────────
--
-- SAKIN : LA MATIERE D'OR (client), commune aux techniques du kit.
--
-- Recette du teaser d'octobre : rampe trois tons, grain marbre, lisere, contour brun ;
-- poussiere en relief triee en un seul maillage ; grains, mottes et paillettes.
--   · aucune table creee par image : grilles prises dans une reserve et rendues ;
--   · details alleges avec la distance (jamais en rapetissant), rien au-dela de 2500 u ;
--   · particules et bouffees plafonnees, la poussiere s'efface pres de l'oeil ;
--   · les crochets de rendu n'existent que pendant un effet.
--
-- Le « 0 » du nom : ce fichier se charge avant les techniques (ordre alphabetique).
-- Les textures viennent d'un article Workshop : sans elles, repli sur une texture du jeu.

if SERVER then return end

SAKIN = SAKIN or {}

local CurTime, FrameTime, IsValid, EyePos, EyeAngles, LocalPlayer =
    CurTime, FrameTime, IsValid, EyePos, EyeAngles, LocalPlayer
local sin, cos, min, max, sqrt, abs, floor, exp =
    math.sin, math.cos, math.min, math.max, math.sqrt, math.abs, math.floor, math.exp
local Rand, clamp, random = math.Rand, math.Clamp, math.random
local PI = math.pi
local TAU = PI * 2
local mesh_Begin, mesh_End, mesh_Position, mesh_TexCoord, mesh_Color, mesh_AdvanceVertex =
    mesh.Begin, mesh.End, mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local QUADS = MATERIAL_QUADS
local BANDE = MATERIAL_TRIANGLE_STRIP

local DIST_MAX2 = 2500 * 2500   -- au-dela : rien n'est calcule ni dessine
local DIST_DET2 = 900 * 900     -- en deca : tous les details
local DIST_MOY2 = 1700 * 1700   -- au-dela : la masse seule, sans contour
local PRES2     = 160 * 160     -- une bouffee plus proche de l'oeil s'efface
local PLAF_EM   = 900           -- particules actives par emetteur

local UP = Vector(0, 0, 1)
local V0 = Vector(0, 0, 0)

local function Lisse(k)
    if k <= 0 then return 0 elseif k >= 1 then return 1 end
    return k * k * (3 - 2 * k)
end
local function Sortie(k)
    if k <= 0 then return 0 elseif k >= 1 then return 1 end
    k = 1 - k
    return 1 - k * k * k
end
local function Entree(k)
    if k <= 0 then return 0 elseif k >= 1 then return 1 end
    return k * k
end

-- ════════════════════════════════════════════════════════════════════════
--  MATERIAUX ET SONS (avec repli)
-- ════════════════════════════════════════════════════════════════════════
local DOSSIER = "slayn/arkaia/arkaia_sakin/"

local function Params(additif)
    local p = { ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1" }
    if additif then p["$additive"] = "1" end
    return p
end

-- Rend le materiau si sa texture est arrivee (item Workshop), nil sinon.
local function Tex(nom, shader, fichier, params)
    params["$basetexture"] = DOSSIER .. fichier
    local m = CreateMaterial("ArkSakinOr" .. nom, shader, params)
    local t = m:GetTexture("$basetexture")
    if t and not t:IsError() then return m end
    return nil
end

local matPoudre = CreateMaterial("ArkSakinOrPoudre", "UnlitGeneric", {
    ["$basetexture"] = "particle/smokesprites0001",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1",
})
local matLueur = CreateMaterial("ArkSakinOrLueur", "UnlitGeneric", {
    ["$basetexture"] = "particle/particle_glow_04",
    ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$additive"] = "1", ["$translucent"] = "1",
})
local matPlein = CreateMaterial("ArkSakinOrPlein", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
-- Contour brun en couleur de materiau : pas de mesh.Color par sommet.
local matContour = CreateMaterial("ArkSakinOrContour", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$color"] = "[0.188 0.086 0.024]",
})
-- Un trait a plat : anneaux au sol, reperes.
local matTrait = CreateMaterial("ArkSakinOrTrait", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1",
})
local matAdd = CreateMaterial("ArkSakinOrAdd", "UnlitGeneric", {
    ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$additive"] = "1", ["$translucent"] = "1",
})

local M = {
    rampe    = Tex("RampeTeaser", "UnlitGeneric", "arkaia_sakin_or_rampe2", { ["$color"] = "[1 0.965 0.87]" }) or Tex("Rampe1", "UnlitGeneric", "arkaia_sakin_or_rampe", {}),   -- or pale du teaser : le jeu sature deja
    grain    = Tex("Grain", "Modulate", "arkaia_sakin_or_grain", { ["$mod2x"] = "1" }),
    etoile   = Tex("Etoile", "UnlitGeneric", "arkaia_sakin_or_etoile", Params(true)) or matLueur,
    plaques  = Tex("Plaques", "Modulate", "arkaia_sakin_cercueil_plaques", { ["$mod2x"] = "1" }),
    fissures = Tex("Fissures", "UnlitGeneric", "arkaia_sakin_cercueil_fissures", Params(true)),
    volute   = Tex("VoluteOr", "UnlitGeneric", "arkaia_sakin_volute_or", Params(false)),      -- creux orange, cretes jaunes
    pGrain   = Tex("PGrain", "UnlitGeneric", "arkaia_sakin_grain", Params(true)) or matLueur,
    pGrainM  = Tex("PGrainMat", "UnlitGeneric", "arkaia_sakin_grain", Params(false)) or matLueur,
    pPail    = Tex("PPaillette", "UnlitGeneric", "arkaia_sakin_paillette", Params(true)) or matLueur,
    pNuee    = Tex("PNuee", "UnlitGeneric", "arkaia_sakin_nuee", Params(false)) or matPoudre,
    sable    = Tex("Sable2", "UnlitGeneric", "arkaia_sakin_sable2", Params(false)) or Tex("Sable", "UnlitGeneric", "arkaia_sakin_sable", Params(false)),
    plaques2 = Tex("Plaques2", "Modulate", "arkaia_sakin_fun_plaques2", { ["$mod2x"] = "1" }),
}

-- L'or des formes fixes (nuage, phalange, pyramide, bras) : plus riche que la rampe des maillages mobiles, et poli par un reflet
-- qui glisse sur les aretes quand on tourne autour. Sans la texture du reflet : la teinte seule.
local REFLET = DOSSIER .. "arkaia_sakin_or_reflet"
M.orFixe = M.rampe and Tex("OrFixe", "UnlitGeneric", "arkaia_sakin_or_rampe2", { ["$color"] = "[0.98 0.975 0.66]",
    ["$envmap"] = file.Exists("materials/" .. REFLET .. ".vtf", "GAME") and REFLET or nil, ["$envmaptint"] = "[0.55 0.46 0.26]" }) or M.rampe
-- la meme teinte pour les maillages mobiles (sans normales, donc sans reflet) : option `matiere`
M.sableOr = M.sable and Tex("SableDore", "UnlitGeneric", "arkaia_sakin_sable2", { ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$translucent"] = "1", ["$nocull"] = "1", ["$color"] = "[0.96 0.985 0.66]" }) or M.sable
M.orVif = M.rampe and Tex("OrVif", "UnlitGeneric", "arkaia_sakin_or_rampe2", { ["$color"] = "[0.985 0.985 0.68]" }) or M.rampe
-- La nuit, l'image de la map est delavee et ce qui n'est pas eclaire y brille : le meme or sortait creme. On l'assombrit et on
-- le sature a mesure que la nuit tombe. { matiere, champ, jour, nuit }
local OR = {}
local NUIT, noirceur, noirPose, noirVu = {}, 0, -1, 0
-- LA COULEUR DU KIT, en un seul endroit : { jour, nuit } pour chaque chose. OR.Teinter(t) la change d'un coup.
-- Couleur choisie par Slayn sur planche, en jeu (25/12) : sable clair, l'or dans les reflets et les grains.
local TEINTE = {
    forme  = { Vector(1.02, 1.10, 1.25), Vector(0.755, 0.726, 0.625) },     -- nuage, gardiens, pyramide, main
    reflet = { Vector(0.42, 0.31, 0.11), Vector(0.21, 0.155, 0.055) },
    sable  = { Vector(1.02, 1.10, 1.25), Vector(0.632, 0.605, 0.525) },     -- au sol
    poudre = { Vector(1, 1, 1), Vector(0.68, 0.60, 0.48) },                 -- bouffees
    filet  = { Vector(249, 217, 161), Vector(179, 143, 89) },
}
local poudre, filet = Vector(), Vector()
local function Suivre(m, propre, champ, q)
    if propre then NUIT[#NUIT + 1] = { m, champ, q[1], q[2] } end
end
function OR.Teinter(t)
    TEINTE = t or TEINTE
    NUIT = {}
    Suivre(M.orFixe, M.orFixe ~= M.rampe, "$color", TEINTE.forme)
    Suivre(M.orFixe, M.orFixe ~= M.rampe, "$envmaptint", TEINTE.reflet)
    Suivre(M.orVif, M.orVif ~= M.rampe, "$color", TEINTE.forme)
    Suivre(M.sableOr, M.sableOr ~= M.sable, "$color", TEINTE.sable)
    poudre:Set(TEINTE.poudre[1]) filet:Set(TEINTE.filet[1])
    noirPose, noirVu = -1, 0
end
OR.Teinter()
function OR.CouleurFilet() return filet.x, filet.y, filet.z end
local function Nuit()
    local t = RealTime()
    if t < noirVu then return end
    noirVu = t + 0.25
    local J = ARK_JOUR_NUIT
    local h = J and J.Heure and GetGlobalBool("ark_cycle_ok", false) and J.Heure() or 12
    -- nuit pleine de 20 h 30 a 5 h, jour plein de 7 h a 18 h 30
    noirceur = h >= 12 and math.Clamp((h - 18.5) / 2, 0, 1) or math.Clamp((7 - h) / 2, 0, 1)
    if math.abs(noirceur - noirPose) < 0.01 then return end
    noirPose = noirceur
    for i = 1, #NUIT do
        local q = NUIT[i]
        q[1]:SetVector(q[2], LerpVector(noirceur, q[3], q[4]))
    end
    poudre:Set(LerpVector(noirceur, TEINTE.poudre[1], TEINTE.poudre[2]))
    filet:Set(LerpVector(noirceur, TEINTE.filet[1], TEINTE.filet[2]))
end

-- Trace au sol reutilisee : aucune table par appel.
local TR_RES = {}
local TR = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = TR_RES }
local function Sol(x, y, z)
    TR.start:SetUnpacked(x, y, z + 60)
    TR.endpos:SetUnpacked(x, y, z - 300)
    util.TraceLine(TR)
    if TR_RES.Hit and not TR_RES.StartSolid then return TR_RES.HitPos.z end
    return z
end

local function Acc(o, cle, debit, dt)
    local a = (o.acc[cle] or 0) + debit * dt
    local n = floor(a)
    o.acc[cle] = a - n
    return n
end
local pT, vT = Vector(), Vector()
local vP2, vV2 = Vector(), Vector()

-- Direction aleatoire unitaire en scalaires (VectorRand alloue un vecteur).
local function Dir()
    local x, y, z, l
    repeat
        x, y, z = Rand(-1, 1), Rand(-1, 1), Rand(-1, 1)
        l = x * x + y * y + z * z
    until l > 0.01 and l <= 1
    l = sqrt(l)
    return x / l, y / l, z / l
end

local function Une(o, cle)
    if o.faits[cle] then return false end
    o.faits[cle] = true
    return true
end

-- ════════════════════════════════════════════════════════════════════════
--  GRILLES : reserve, normales, sens des faces, paillettes
-- ════════════════════════════════════════════════════════════════════════
-- Une grille = { ni, nj, P = {Vector}, N = {Vector}, U, V, sens }. Les vecteurs
-- sont alloues une fois puis recycles : un Cercueil en demande des milliers.
local RESERVE = {}
local function Grille(ni, nj)
    local cle = ni * 1000 + nj
    local l = RESERVE[cle]
    local n = l and #l or 0
    if n > 0 then
        local g = l[n]
        l[n] = nil
        g.sensOk = false
        return g
    end
    local g = { ni = ni, nj = nj, P = {}, N = {}, U = {}, V = {}, sens = {}, sensOk = false }
    for k = 1, ni * nj do
        g.P[k] = Vector() g.N[k] = Vector(0, 0, 1) g.U[k] = 0 g.V[k] = 0
    end
    return g
end
local Defiger
local function Rendre(g)
    if not g then return end
    Defiger(g)
    g.solZ = nil
    local cle = g.ni * 1000 + g.nj
    local l = RESERVE[cle]
    if not l then l = {} RESERVE[cle] = l end
    if #l < 64 then l[#l + 1] = g end
end

-- Lire « p.x » sur un Vector est un appel moteur : les points sont depaquetes une seule fois
-- dans ces tableaux, et tout le calcul se fait dessus.
local TX, TY, TZ, QX, QY, QZ = {}, {}, {}, {}, {}, {}

-- Sens de chaque quad (par les diagonales : robuste aux poles et aux pointes).
-- `lus` : les tableaux portent deja les points et les normales de cette grille.
local function Sens(g, lus)
    local ni, nj, P, N, sens = g.ni, g.nj, g.P, g.N, g.sens
    if not lus then
        for k = 1, ni * nj do
            TX[k], TY[k], TZ[k] = P[k]:Unpack()
            QX[k], QY[k], QZ[k] = N[k]:Unpack()
        end
    end
    local q, plus, moins = 0, false, false
    for i = 0, ni - 2 do
        for j = 0, nj - 2 do
            q = q + 1
            local a, b = i * nj + j + 1, (i + 1) * nj + j + 1
            local c, d = b + 1, a + 1
            local ux, uy, uz = TX[c] - TX[a], TY[c] - TY[a], TZ[c] - TZ[a]
            local vx, vy, vz = TX[d] - TX[b], TY[d] - TY[b], TZ[d] - TZ[b]
            local fx, fy, fz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
            local v = fx * (QX[a] + QX[b] + QX[c] + QX[d]) + fy * (QY[a] + QY[b] + QY[c] + QY[d])
                + fz * (QZ[a] + QZ[b] + QZ[c] + QZ[d])
            sens[q] = v > 0
            if v > 1e-3 then plus = true elseif v < -1e-3 then moins = true end      -- quad ecrase : neutre
        end
    end
    -- 1 ou 2 : toutes les faces tournees pareil, la grille part en bandes ; 0 : quad par quad
    g.uni = plus and moins and 0 or (plus and 1 or 2)
    g.sensOk = true
end

-- Un tube construit sur sa tangente a toujours ses faces du meme cote : rien a recalculer.
local function SensTube(g) g.uni, g.sensOk = 1, true end

-- Normales par differences finies, tournees vers le dehors : depuis (cx,cy,cz)
-- si donne, vers le haut sinon ; `brut` : le sens de la grille est deja bon. `boucle` : la derniere colonne repete la premiere.
local function Normales(g, boucle, cx, cy, cz, brut)
    local ni, nj, P, N = g.ni, g.nj, g.P, g.N
    local jm = nj - 1
    for k = 1, ni * nj do TX[k], TY[k], TZ[k] = P[k]:Unpack() end
    for i = 0, ni - 1 do
        local ia, ib = min(i + 1, ni - 1), max(i - 1, 0)
        for j = 0, nj - 1 do
            local ja, jb
            if boucle then ja, jb = (j + 1) % jm, (j - 1 + jm) % jm
            else ja, jb = min(j + 1, nj - 1), max(j - 1, 0) end
            local pa, pb, pc, pd = ia * nj + j + 1, ib * nj + j + 1, i * nj + ja + 1, i * nj + jb + 1
            local ax, ay, az = TX[pa] - TX[pb], TY[pa] - TY[pb], TZ[pa] - TZ[pb]
            local bx, by, bz = TX[pc] - TX[pd], TY[pc] - TY[pd], TZ[pc] - TZ[pd]
            local nx, ny, nz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
            local l = sqrt(nx * nx + ny * ny + nz * nz)
            if l < 1e-4 then nx, ny, nz, l = 0, 0, 1, 1 end
            nx, ny, nz = nx / l, ny / l, nz / l
            local k = i * nj + j + 1
            local rx, ry, rz = 0, 0, 1
            if cx then rx, ry, rz = TX[k] - cx, TY[k] - cy, TZ[k] - cz end
            if not brut and nx * rx + ny * ry + nz * rz < 0 then nx, ny, nz = -nx, -ny, -nz end
            QX[k], QY[k], QZ[k] = nx, ny, nz
            N[k]:SetUnpacked(nx, ny, nz)
        end
    end
    Sens(g, true)
end

-- Une grille qui ne bouge plus garde ses passes fixes (contour, texture) sur la carte graphique.
function Defiger(g)
    if not g.fige then return end
    g.fige.contour:Destroy()
    g.fige.uv:Destroy()
    g.fige = nil
end

-- Paillettes : points fixes d'une grille (meme tirage que le labo), en cache.
local LISTES = {}
local function Paillettes(total, n, graine)
    local cle = (total * 1000 + n) * 1000 + graine
    local l = LISTES[cle]
    if l then return l end
    l = {}
    local rnd = graine
    for i = 1, n do
        rnd = (rnd * 16807) % 2147483647
        local k = rnd % total + 1
        rnd = (rnd * 16807) % 2147483647
        l[i] = { k = k, phase = (rnd % 6283) / 1000, vit = 2.5 + (rnd % 400) / 100, taille = 7 + (rnd % 9) }
    end
    LISTES[cle] = l
    return l
end

-- ════════════════════════════════════════════════════════════════════════
--  MATIERE D'OR (recette : rampe 3 tons, grain marbre, lisere, contour)
-- ════════════════════════════════════════════════════════════════════════
do
    -- Etat du dessin en cours, lu par les fonctions de sommet : aucune
    -- fermeture creee par image.
    local gP, gN, gU, gV
    local lx, ly, lz = 0, 0, 1
    local ex, ey, ez = 0, 0, 0
    local contraste, solZ, aoH = 1.6, nil, 70
    local ef, defil, lis, epais = 1, 0, 0.8, 1.6
    local plR, plG, plB = 255, 255, 255
    local luK, luR, luG, luB = 0, 255, 255, 255
    local vS = Vector()
    local COLP = Color(255, 244, 200, 255)
    local COLE = Color(255, 248, 220, 255)
    local rampe = M.rampe

    -- Bandes de triangles : deux envois par sommet au lieu de quatre. L'ordre
    -- des sommets ne depend que de la taille et du sens : garde en cache.
    local ORDRE = {}
    local function Ordre(ni, nj, uni)
        local cle = (ni * 1000 + nj) * 4 + uni
        local l = ORDRE[cle]
        if l then return l end
        l = {}
        for i = 0, ni - 2 do
            local a, b = i * nj, (i + 1) * nj
            if uni == 1 then a, b = b, a end
            if i > 0 then l[#l + 1] = l[#l] l[#l + 1] = a + 1 end                    -- raccord sans surface
            for j = 1, nj do l[#l + 1] = a + j l[#l + 1] = b + j end
        end
        ORDRE[cle] = l
        return l
    end

    local function Quads(g, sommet)
        local ni, nj, sens, uni = g.ni, g.nj, g.sens, g.uni or 0
        if uni > 0 then
            local l = Ordre(ni, nj, uni)
            mesh_Begin(BANDE, #l - 2)
            for i = 1, #l do sommet(l[i]) end
            mesh_End()
            return
        end
        mesh_Begin(QUADS, (ni - 1) * (nj - 1))
        local q = 0
        for i = 0, ni - 2 do
            local base = i * nj
            for j = 0, nj - 2 do
                q = q + 1
                local a, b = base + j + 1, base + nj + j + 1
                if sens[q] then
                    sommet(a) sommet(a + 1) sommet(b + 1) sommet(b)
                else
                    sommet(a) sommet(b) sommet(b + 1) sommet(a + 1)
                end
            end
        end
        mesh_End()
    end

    -- Valeurs par sommet, calculees UNE fois par passe puis relues a l'envoi.
    local XP, YP, ZP, XN, YN, ZN, VAL, CONT = {}, {}, {}, {}, {}, {}, {}, {}
    local function Lire(g)
        local P, N = g.P, g.N
        for k = 1, g.ni * g.nj do
            XP[k], YP[k], ZP[k] = P[k]:Unpack()
            XN[k], YN[k], ZN[k] = N[k]:Unpack()
        end
    end

    -- Sans la texture de rampe : les tons sont poses au sommet (ocre, ambre,
    -- or, or pale), le degrade entre sommets adoucit les paliers.
    local function Repli(l)
        if l < 0.38 then return 58, 40, 20 end
        if l < 0.62 then return 170, 118, 46 end
        if l < 0.86 then return 224, 178, 92 end
        return 236, 206, 132
    end

    local function CalculRampe(n, de)
        for k = de or 1, n do
            local d = (XN[k] * lx + YN[k] * ly + ZN[k] * lz) * contraste
            if d > 1 then d = 1 elseif d < -1 then d = -1 end
            local l = 0.49 + 0.35 * d
            if solZ then
                local h = (ZP[k] - solZ) / aoH
                if h < 0 then h = 0 elseif h > 1 then h = 1 end
                l = l * (0.62 + 0.38 * h * h * (3 - 2 * h))
            end
            if l < 0.02 then l = 0.02 elseif l > 0.98 then l = 0.98 end
            VAL[k] = l
        end
    end
    local function SRampe(k)
        mesh_Position(gP[k])
        if rampe then
            mesh_TexCoord(0, VAL[k], 0.5)
        else
            local r, g, b = Repli(VAL[k])
            mesh_Color(r, g, b, 255)
        end
        mesh_AdvanceVertex()
    end

    local function SFlux(k)
        mesh_Position(gP[k])
        mesh_TexCoord(0, gU[k] * ef, gV[k] * ef + defil)
        mesh_AdvanceVertex()
    end

    local function CalculLisere(n)
        for k = 1, n do
            local dx, dy, dz = ex - XP[k], ey - YP[k], ez - ZP[k]
            local d = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
            local f = 1 - abs((XN[k] * dx + YN[k] * dy + ZN[k] * dz) / d)
            VAL[k] = f * f * f * lis
        end
    end
    local function SLisere(k)
        local f = VAL[k]
        mesh_Position(gP[k])
        mesh_Color(255 * f, 228 * f, 150 * f, 255)
        mesh_AdvanceVertex()
    end

    local function CalculContour(n, de)
        for k = de or 1, n do
            if not CONT[k] then CONT[k] = Vector() end
            CONT[k]:SetUnpacked(XP[k] + XN[k] * epais, YP[k] + YN[k] * epais, ZP[k] + ZN[k] * epais)
        end
    end
    local function SContour(k)
        mesh_Position(CONT[k])
        mesh_AdvanceVertex()
    end

    local function SPlaques(k)
        mesh_Position(gP[k])
        mesh_TexCoord(0, gU[k] * ef, gV[k] * ef + defil)
        mesh_AdvanceVertex()
    end
    local function SPlaquesC(k)
        mesh_Position(gP[k])
        mesh_TexCoord(0, gU[k] * ef, gV[k] * ef + defil)
        mesh_Color(plR, plG, plB, 255)
        mesh_AdvanceVertex()
    end

    local function SLueur(k)
        local p, n = gP[k], gN[k]
        local dx, dy, dz = ex - p.x, ey - p.y, ez - p.z
        local d = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
        local c = luK * (0.45 + 0.55 * abs((n.x * dx + n.y * dy + n.z * dz) / d))
        mesh_Position(p)
        mesh_Color(min(255, luR * c), min(255, luG * c), min(255, luB * c), 255)
        mesh_AdvanceVertex()
    end

    --- Une fois par image : l'oeil et la lumiere LIEE A LA VUE (cle de cote et
    --- en hauteur) : chaque spectateur voit une face claire et une face ombree.
    function OR.Vue(eye, ang)
        ex, ey, ez = eye.x, eye.y, eye.z
        local f, r, u = ang:Forward(), ang:Right(), ang:Up()
        local x = r.x * 0.72 + u.x * 0.62 - f.x * 0.30
        local y = r.y * 0.72 + u.y * 0.62 - f.y * 0.30
        local z = r.z * 0.72 + u.z * 0.62 - f.z * 0.30
        local l = sqrt(x * x + y * y + z * z) + 1e-6
        lx, ly, lz = x / l, y / l, z / l
    end

    function OR.Paillettes(g, liste, t, echelle)
        local P, N = g.P, g.N
        render.SetMaterial(M.etoile)
        for i = 1, #liste do
            local s = liste[i]
            local p, n = P[s.k], N[s.k]
            if p then
                local b = sin(t * s.vit + s.phase)
                if b > 0.55 then
                    local dx, dy, dz = ex - p.x, ey - p.y, ez - p.z
                    local d = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                    if (n.x * dx + n.y * dy + n.z * dz) / d > 0.05 then
                        local a = ((b - 0.55) / 0.45) ^ 2
                        local taille = s.taille * (0.6 + 0.8 * a) * echelle
                        vS:SetUnpacked(p.x + n.x * 1.5, p.y + n.y * 1.5, p.z + n.z * 1.5)
                        COLP.a = 255 * a
                        render.DrawSprite(vS, taille, taille, COLP)
                    end
                end
            end
        end
    end

    -- Etoiles a 4 branches franches (Funerailles), en plus des paillettes.
    function OR.Etoiles(g, liste, t, echelle)
        local P, N = g.P, g.N
        render.SetMaterial(M.pPail)
        for i = 1, #liste do
            local s = liste[i]
            local p, n = P[s.k], N[s.k]
            if p then
                local b = sin(t * s.vit * 0.8 + s.phase)
                if b > 0.7 then
                    local dx, dy, dz = ex - p.x, ey - p.y, ez - p.z
                    local d = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                    if (n.x * dx + n.y * dy + n.z * dz) / d > 0.1 then
                        local a = (b - 0.7) / 0.3
                        local ta = (s.taille * 3.2 + 6) * echelle * (0.5 + a)
                        vS:SetUnpacked(p.x + n.x * 2, p.y + n.y * 2, p.z + n.z * 2)
                        COLE.a = 255 * a
                        render.DrawSprite(vS, ta, ta, COLE)
                    end
                end
            end
        end
    end

    --- Dessine une grille d'or. `o` : table d'options reutilisee par le site
    --- d'appel. `det` : 1 tous les details, 2 masse et contour, 3 masse seule.
    function OR.Dessiner(g, o, det)
        det = det or 1
        if not g.sensOk then Sens(g) end
        gP, gN, gU, gV = g.P, g.N, g.U, g.V
        local slx, sly, slz = lx, ly, lz
        local L = o.lumiere
        if L then lx, ly, lz = L.x, L.y, L.z end
        contraste = o.contraste or 1.6
        solZ, aoH = o.solZ, o.occlusion or 70
        Lire(g)
        local nk = g.ni * g.nj
        CalculRampe(nk)
        render.SetMaterial(rampe and o.matiere or rampe or matPlein)
        Quads(g, SRampe)
        if det == 1 then
            if o.flux ~= false and M.grain then
                ef, defil = o.echelleFlux or 1, o.defil or 0
                render.SetMaterial(M.grain)
                Quads(g, SFlux)
            end
            lis = o.lisere or 0.8
            if lis > 0 then
                CalculLisere(nk)
                render.SetMaterial(matAdd)
                Quads(g, SLisere)
            end
        end
        if det <= 2 then
            epais = o.contour or 1.6
            if epais > 0 then
                CalculContour(nk)
                render.SetMaterial(matContour)
                render.CullMode(MATERIAL_CULLMODE_CW)
                Quads(g, SContour)
                render.CullMode(MATERIAL_CULLMODE_CCW)
            end
        end
        if det == 1 and o.paillettes then OR.Paillettes(g, o.paillettes, o.t or 0, o.pEchelle or 1) end
        lx, ly, lz = slx, sly, slz
    end

    -- ── PAR LOTS : toutes les pieces d'un meme or partent en un envoi par passe ──────────────
    -- Le rendu est celui de OR.Dessiner ; seul le nombre d'envois au moteur change.
    local LP, LU, LV, DEB = {}, {}, {}, {}
    local function Suite(lot, n, sommet, sauf)
        local total, premier = 0, true
        for q = 1, n do
            local g = lot[q]
            if not (sauf and g.fige) then
                total = total + #Ordre(g.ni, g.nj, g.uni) + (premier and 0 or 2)
                premier = false
            end
        end
        if total < 3 then return end
        mesh_Begin(BANDE, total - 2)
        local dernier
        for q = 1, n do
            local g = lot[q]
            if not (sauf and g.fige) then
                local l, d = Ordre(g.ni, g.nj, g.uni), DEB[q]
                if dernier then sommet(dernier) sommet(d + l[1]) end             -- raccord sans surface
                for i = 1, #l do sommet(d + l[i]) end
                dernier = d + l[#l]
            end
        end
        mesh_End()
    end
    local function SContourL(k) mesh_Position(CONT[k]) mesh_AdvanceVertex() end
    local function SRampeL(k) mesh_Position(LP[k]) mesh_TexCoord(0, VAL[k], 0.5) mesh_AdvanceVertex() end
    local function SFluxL(k) mesh_Position(LP[k]) mesh_TexCoord(0, LU[k] * ef, LV[k] * ef + defil) mesh_AdvanceVertex() end
    local function SLisereL(k)
        local f = VAL[k]
        mesh_Position(LP[k]) mesh_Color(255 * f, 228 * f, 150 * f, 255) mesh_AdvanceVertex()
    end

    --- Fige une grille posee : son contour et sa texture deviennent des maillages fixes.
    function OR.Figer(g, contour, echelle)
        Defiger(g)
        if not g.sensOk then Sens(g) end
        if g.uni == 0 then return end
        local l, tri = Ordre(g.ni, g.nj, g.uni), {}
        for i = 1, #l - 2 do
            local a, b, c = l[i], l[i + 1], l[i + 2]
            if a ~= b and b ~= c and a ~= c then
                if i % 2 == 0 then a, b = b, a end
                tri[#tri + 1], tri[#tri + 2], tri[#tri + 3] = a, b, c
            end
        end
        local P, N, U, V = g.P, g.N, g.U, g.V
        local f = { contour = Mesh(matContour), uv = Mesh(M.grain) }
        mesh_Begin(f.contour, MATERIAL_TRIANGLES, #tri / 3)
        for i = 1, #tri do mesh_Position(P[tri[i]] + N[tri[i]] * contour) mesh_AdvanceVertex() end
        mesh_End()
        mesh_Begin(f.uv, MATERIAL_TRIANGLES, #tri / 3)
        for i = 1, #tri do
            local k = tri[i]
            mesh_Position(P[k]) mesh_TexCoord(0, U[k] * echelle, V[k] * echelle) mesh_Color(255, 255, 255, 255) mesh_AdvanceVertex()
        end
        mesh_End()
        g.fige = f
    end

    --- Dessine les `n` premieres grilles de `lot` avec les memes options. `mat` : texture de la
    --- passe fixe des grilles figees (le grain par defaut).
    function OR.Lot(lot, n, o, det, mat)
        local m = 0
        for q = 1, n do
            local g = lot[q]
            if not g.sensOk then Sens(g) end
            if g.uni == 0 or not rampe then
                -- faces melangees : quad par quad, comme avant
                local z = o.solZ
                o.solZ = g.solZ or z
                OR.Dessiner(g, o, det)
                o.solZ = z
                if mat and det == 1 then OR.Plaques(g, mat, g.U, g.V, o.echelleFlux or 1, 0) end
            else
                m = m + 1
                lot[m] = g
            end
        end
        if m == 0 then return end
        contraste, aoH, epais = o.contraste or 1.6, o.occlusion or 70, o.contour or 1.6
        local d = 0
        for q = 1, m do
            local g = lot[q]
            local P, N, U, V = g.P, g.N, g.U, g.V
            local nk = g.ni * g.nj
            DEB[q], solZ = d, g.solZ or o.solZ
            for k = 1, nk do
                local kk = d + k
                LP[kk], LU[kk], LV[kk] = P[k], U[k], V[k]
                XP[kk], YP[kk], ZP[kk] = P[k]:Unpack()
                XN[kk], YN[kk], ZN[kk] = N[k]:Unpack()
            end
            CalculRampe(d + nk, d + 1)
            if det <= 2 and epais > 0 and not g.fige then CalculContour(d + nk, d + 1) end
            d = d + nk
        end
        render.SetMaterial(o.matiere or rampe)
        Suite(lot, m, SRampeL)
        if det == 1 then
            if (o.flux ~= false or mat) and M.grain then
                ef, defil = o.echelleFlux or 1, o.defil or 0
                render.SetMaterial(mat or M.grain)
                Suite(lot, m, SFluxL, true)
                for q = 1, m do if lot[q].fige then lot[q].fige.uv:Draw() end end
            end
            lis = o.lisere or 0.8
            if lis > 0 then
                CalculLisere(d)
                render.SetMaterial(matAdd)
                Suite(lot, m, SLisereL)
            end
        end
        if det <= 2 and epais > 0 then
            render.SetMaterial(matContour)
            render.CullMode(MATERIAL_CULLMODE_CW)
            Suite(lot, m, SContourL, true)
            for q = 1, m do if lot[q].fige then lot[q].fige.contour:Draw() end end
            render.CullMode(MATERIAL_CULLMODE_CCW)
        end
    end

    --- Plaques fissurees (Modulate) ou leur lueur (additif) par-dessus la masse.
    function OR.Plaques(g, mat, U, V, echelle, dfl, r, gg, b)
        if not mat then return end
        if not g.sensOk then Sens(g) end
        gP, gU, gV = g.P, U, V
        ef, defil = echelle or 1, dfl or 0
        render.SetMaterial(mat)
        if r then
            -- lueur des fissures : teinte additive par sommet
            plR, plG, plB = r, gg, b
            Quads(g, SPlaquesC)
        else
            Quads(g, SPlaques)
        end
    end

    --- Lueur additive : l'or chauffe de l'interieur (compression).
    function OR.Lueur(g, k, r, gg, b)
        if k <= 0.01 then return end
        if not g.sensOk then Sens(g) end
        gP, gN = g.P, g.N
        luK, luR, luG, luB = k, r, gg, b
        render.SetMaterial(matAdd)
        Quads(g, SLueur)
    end
end

-- ════════════════════════════════════════════════════════════════════════
--  PARTICULES (grains, mottes, paillettes) — plafonnees par emetteur
-- ════════════════════════════════════════════════════════════════════════
local G_GRAIN, G_FLOTTE, G_MONTE = Vector(0, 0, -520), Vector(0, 0, 18), Vector(0, 0, 70)
local vG = Vector()
-- L'or du teaser d'octobre, plus chaud que la palette de novembre.
local PAL = { { 88, 56, 12 }, { 166, 110, 26 }, { 232, 168, 46 }, { 252, 212, 88 }, { 255, 243, 190 } }

local function Teinte(t)
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    local x = t * 4
    local i = floor(x) + 1
    if i > 4 then i = 4 end
    local f = x - (i - 1)
    local a, b = PAL[i], PAL[i + 1]
    return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f
end

local function Part(em, mat, pos)
    if not em or em:GetNumActiveParticles() >= PLAF_EM then return nil end
    return em:Add(mat, pos)
end

-- Pas de SetCollide : une trace moteur par grain. Ceux qui tombent sous le sol
-- y disparaissent, comme du sable qui s'enfonce.
local function Grain(em, pos, vel, vie, taille, t, grav)
    local p = Part(em, M.pGrain, pos)
    if not p then return end
    p:SetVelocity(vel) p:SetDieTime(vie)
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(taille * 0.5)
    local r, g, b = Teinte(t)
    p:SetColor(r, g, b)
    p:SetGravity(grav or G_GRAIN) p:SetAirResistance(14)
end

local function GrainMat(em, pos, vel, vie, taille, t, gz)
    local p = Part(em, M.pGrainM, pos)
    if not p then return end
    p:SetVelocity(vel) p:SetDieTime(vie)
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(taille * 0.7)
    local r, g, b = Teinte(t)
    p:SetColor(r, g, b)
    if gz then vG:SetUnpacked(0, 0, gz) p:SetGravity(vG) else p:SetGravity(G_GRAIN) end
    p:SetAirResistance(10)
end

local function Motte(em, pos, vel, vie, taille, t)
    local p = Part(em, M.pNuee, pos)
    if not p then return end
    p:SetVelocity(vel) p:SetDieTime(vie)
    p:SetStartAlpha(235) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(taille * 1.6)
    p:SetRoll(Rand(0, TAU)) p:SetRollDelta(Rand(-1.5, 1.5))
    local r, g, b = Teinte(t)
    p:SetColor(r, g, b)
    p:SetGravity(G_GRAIN) p:SetAirResistance(12)
end

local function Paillette(em, pos, vel, vie, taille)
    local p = Part(em, M.pPail, pos)
    if not p then return end
    p:SetVelocity(vel) p:SetDieTime(vie)
    p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(taille * 0.15) p:SetEndSize(taille)
    p:SetRoll(Rand(0, TAU)) p:SetRollDelta(Rand(-2, 2))
    local r, g, b = Teinte(Rand(0.8, 1))
    p:SetColor(r, g, b)
    p:SetAirResistance(30)
end

local function Etoile(em, pos, vel, vie, taille)
    local p = Part(em, M.pPail, pos)
    if not p then return end
    p:SetVelocity(vel) p:SetAirResistance(60)
    p:SetDieTime(vie) p:SetStartAlpha(255) p:SetEndAlpha(0)
    p:SetStartSize(taille) p:SetEndSize(taille * 0.2)
    p:SetRoll(Rand(-0.3, 0.3))
    p:SetColor(255, 246, 214)
end

-- ════════════════════════════════════════════════════════════════════════
--  BOUFFEES DE POUSSIERE : simulees a la main, triees, un seul maillage
-- ════════════════════════════════════════════════════════════════════════
local function Nuage(mat, atlas, cap, eclaire)
    local N = { n = 0, sol = nil }          -- sol : hauteur du sol sous les bouffees ajoutees ensuite
    local SOL = {}
    local X, Y, Z, VX, VY, VZ, AGE, VIE, S0, S1 = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    local CR, CG, CB, CA, FR, FL, ROT, ROTV, Q = {}, {}, {}, {}, {}, {}, {}, {}, {}
    local D, ORDRE = {}, {}
    local function PlusLoin(a, b) return D[a] > D[b] end
    local vP = Vector()

    function N.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, r, g, b, a, fr, fl)
        local i = N.n + 1
        if i > cap then return end
        N.n = i
        X[i], Y[i], Z[i], VX[i], VY[i], VZ[i] = x, y, z, vx, vy, vz
        AGE[i], VIE[i], S0[i], S1[i], SOL[i] = 0, vie, s0, s1, N.sol or -1e9
        CR[i], CG[i], CB[i], CA[i] = r, g, b, a
        FR[i], FL[i] = fr or 1.2, fl or 0
        ROT[i], ROTV[i], Q[i] = Rand(0, 6.28), Rand(-0.7, 0.7), random(0, 3)
    end

    local function Copier(i, j)
        X[i], Y[i], Z[i], VX[i], VY[i], VZ[i] = X[j], Y[j], Z[j], VX[j], VY[j], VZ[j]
        AGE[i], VIE[i], S0[i], S1[i], SOL[i] = AGE[j], VIE[j], S0[j], S1[j], SOL[j]
        CR[i], CG[i], CB[i], CA[i] = CR[j], CG[j], CB[j], CA[j]
        FR[i], FL[i], ROT[i], ROTV[i], Q[i] = FR[j], FL[j], ROT[j], ROTV[j], Q[j]
    end

    function N.Avancer(dt)
        local n, i = N.n, 1
        while i <= n do
            local age = AGE[i] + dt
            if age >= VIE[i] then
                Copier(i, n)
                n = n - 1
            else
                AGE[i] = age
                local fr = 1 - FR[i] * dt
                if fr < 0 then fr = 0 end
                VX[i], VY[i], VZ[i] = VX[i] * fr, VY[i] * fr, VZ[i] * fr + FL[i] * dt
                X[i], Y[i], Z[i] = X[i] + VX[i] * dt, Y[i] + VY[i] * dt, Z[i] + VZ[i] * dt
                ROT[i] = ROT[i] + ROTV[i] * dt
                i = i + 1
            end
        end
        N.n = n
    end

    --- Coupe franche autour d'un point (nouveau plan de la cinematique).
    function N.ViderPres(x, y, z, r2)
        local n, i = N.n, 1
        while i <= n do
            local dx, dy, dz = X[i] - x, Y[i] - y, Z[i] - z
            if dx * dx + dy * dy + dz * dz < r2 then
                Copier(i, n)
                n = n - 1
            else
                i = i + 1
            end
        end
        N.n = n
    end

    function N.Dessiner(ex, ey, ez, rx, ry, rz, ux, uy, uz)
        local n = N.n
        if n == 0 then return end
        -- ses quatre coins tiennent a s * 1,42 de son centre : derriere le plan de l'oeil au-dela de s * 1,5, elle ne se voit pas
        local fx, fy, fz = uy * rz - uz * ry, uz * rx - ux * rz, ux * ry - uy * rx
        local vus = 0
        for i = 1, n do
            local dx, dy, dz = X[i] - ex, Y[i] - ey, Z[i] - ez
            D[i] = dx * dx + dy * dy + dz * dz
            local s = S0[i] + (S1[i] - S0[i]) * sqrt(AGE[i] / VIE[i])
            if dx * fx + dy * fy + (max(Z[i], SOL[i] + s * 0.55) - ez) * fz > -1.5 * s then
                vus = vus + 1
                ORDRE[vus] = i
            end
        end
        for i = #ORDRE, vus + 1, -1 do ORDRE[i] = nil end
        if vus == 0 then return end
        table.sort(ORDRE, PlusLoin)
        render.SetMaterial(mat)
        mesh_Begin(QUADS, vus)
        for o = 1, vus do
            local i = ORDRE[o]
            local k = AGE[i] / VIE[i]
            local s = S0[i] + (S1[i] - S0[i]) * sqrt(k)
            local a = CA[i] * min(1, AGE[i] * 7) * (1 - k) ^ 1.25
            -- PRES DE L'OEIL, LA POUSSIERE S'EFFACE : la victime au coeur de
            -- l'eclatement et le joueur qui le traverse voient a travers.
            if D[i] < PRES2 then a = a * D[i] / PRES2 end
            local cr, sr = cos(ROT[i]), sin(ROT[i])
            local ax, ay, az = (rx * cr + ux * sr) * s, (ry * cr + uy * sr) * s, (rz * cr + uz * sr) * s
            local bx, by, bz = (-rx * sr + ux * cr) * s, (-ry * sr + uy * cr) * s, (-rz * sr + uz * cr) * s
            local u0, v0, du = 0, 0, 1
            if atlas then
                local q = Q[i]
                u0, v0, du = (q % 2) * 0.5, floor(q / 2) * 0.5, 0.5
            end
            local c1, c2, c3, a8 = CR[i], CG[i], CB[i], min(255, a)
            -- le haut de la bouffee prend la lumiere, le bas reste dans l'ombre
            local lA, lB, lC, lD = 1, 1, 1, 1
            if eclaire then
                local is = 1 / (s + 1e-3)
                local zA, zB = (-az + bz) * is, (az + bz) * is
                lA, lB, lC, lD = 0.8 + 0.3 * zA, 0.8 + 0.3 * zB, 0.8 - 0.3 * zA, 0.8 - 0.3 * zB
            end
            -- posee sur le sol, et ses coins s'effacent au ras de lui : jamais de bord coupe net
            local sol = SOL[i]
            local x, y, z = X[i], Y[i], max(Z[i], sol + s * 0.55)
            local h, fo = z - sol, 1 / (0.75 * s + 1)
            local aA = a8 * max(0, min(1, (h - az + bz) * fo + 0.12))
            local aB = a8 * max(0, min(1, (h + az + bz) * fo + 0.12))
            local aC = a8 * max(0, min(1, (h + az - bz) * fo + 0.12))
            local aD = a8 * max(0, min(1, (h - az - bz) * fo + 0.12))
            vP:SetUnpacked(x - ax + bx, y - ay + by, z - az + bz) mesh_Position(vP) mesh_TexCoord(0, u0, v0)
            mesh_Color(min(255, c1 * lA), min(255, c2 * lA), min(255, c3 * lA), aA) mesh_AdvanceVertex()
            vP:SetUnpacked(x + ax + bx, y + ay + by, z + az + bz) mesh_Position(vP) mesh_TexCoord(0, u0 + du, v0)
            mesh_Color(min(255, c1 * lB), min(255, c2 * lB), min(255, c3 * lB), aB) mesh_AdvanceVertex()
            vP:SetUnpacked(x + ax - bx, y + ay - by, z + az - bz) mesh_Position(vP) mesh_TexCoord(0, u0 + du, v0 + du)
            mesh_Color(min(255, c1 * lC), min(255, c2 * lC), min(255, c3 * lC), aC) mesh_AdvanceVertex()
            vP:SetUnpacked(x - ax - bx, y - ay - by, z - az - bz) mesh_Position(vP) mesh_TexCoord(0, u0, v0 + du)
            mesh_Color(min(255, c1 * lD), min(255, c2 * lD), min(255, c3 * lD), aD) mesh_AdvanceVertex()
        end
        mesh_End()
    end

    return N
end
local VOL = Nuage(M.volute or matPoudre, M.volute ~= nil, 620, false)

--- Une bouffee de poussiere d'or. La couleur est dans la texture : `lum` ne fait que l'assombrir un peu.
local function Bouffee(x, y, z, vx, vy, vz, vie, s0, s1, lum, alpha, fr, fl)
    local l = min(1, 0.45 + 0.55 * lum)
    if M.volute then VOL.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, 255 * l, 255 * l, 255 * l, alpha, fr, fl)
    else VOL.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, 255 * l, 184 * l, 70 * l, alpha, fr, fl) end
end

--- Celle des techniques d'or : la texture tire vers l'orange, on lui rend la teinte du kit.
function OR.BouffeeDoree(x, y, z, vx, vy, vz, vie, s0, s1, lum, alpha, fr, fl)
    local l = min(1, 0.45 + 0.55 * lum)
    l = l * 255
    if M.volute then VOL.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, poudre.x * l, poudre.y * l, poudre.z * l, alpha, fr, fl)
    else VOL.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, 0.98 * l, 0.77 * l, 0.31 * l, alpha, fr, fl) end
end

--- La meme, teintee d'or : la trainee d'un nuage de sable reste doree sur le ciel.
function OR.BouffeeOr(x, y, z, vx, vy, vz, vie, s0, s1, alpha, fr, fl)
    if M.volute then VOL.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, poudre.x * 255, poudre.y * 255, poudre.z * 255, alpha, fr, fl)
    else VOL.Ajouter(x, y, z, vx, vy, vz, vie, s0, s1, 255, 176, 62, alpha, fr, fl) end
end

-- ════════════════════════════════════════════════════════════════════════
--  LES CROCHETS : poses au premier effet, retires au dernier
-- ════════════════════════════════════════════════════════════════════════
-- Une technique s'inscrit par OR.Module(nom, m) et appelle OR.Reveiller() a chaque effet :
--   m.maj(now, dt, ex, ey, ez) -> vrai tant qu'il reste quelque chose a jouer
--   m.opaque(ex, ey, ez) · m.translucide(now, rgt, up) · m.lumiere(now, oeil) · m.ecran(now)     (facultatifs)
local MODULES = {}
local monte = false

-- Reflet et refraction de l'eau : le moteur y redessine la scene. L'or n'y est pas
-- dessine (moitie du cout au bord de l'eau, pour un detail invisible).
local GetRenderTarget = render.GetRenderTarget
local nomsRT = setmetatable({}, { __mode = "k" })
local function VueEau()
    local rt = GetRenderTarget()
    if not rt then return false end
    local n = nomsRT[rt]
    if not n then
        n = string.lower(rt:GetName() or "")
        nomsRT[rt] = n
    end
    return n == "_rt_waterrefraction" or n == "_rt_waterreflection"
end

local function Demonter()
    monte = false
    hook.Remove("Think", "Ark_SakinOr")
    hook.Remove("PostDrawOpaqueRenderables", "Ark_SakinOr")
    hook.Remove("PostDrawTranslucentRenderables", "Ark_SakinOr")
    hook.Remove("RenderScreenspaceEffects", "Ark_SakinOr")
end

local function Penser()
    local now, dt = CurTime(), FrameTime()
    local eye = EyePos()
    local actif = false
    Nuit()
    for i = 1, #MODULES do
        if MODULES[i].maj(now, dt, eye.x, eye.y, eye.z) then actif = true end
    end
    if VOL.n > 0 then
        actif = true
        if dt > 0 then VOL.Avancer(dt) end
    end
    if not actif then Demonter() end
end

-- Le 2e argument vaut VRAI dans la vue principale sur notre map (ciel 2D) : seul le 3e
-- (ciel 3D) est teste.
local function Opaque(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU or VueEau() then return end
    local eye = EyePos()
    OR.Vue(eye, EyeAngles())
    for i = 1, #MODULES do
        local f = MODULES[i].opaque
        if f then f(eye.x, eye.y, eye.z) end
    end
end

local function Translucide(bDepth, _, b3DSky)
    if bDepth or b3DSky or ARK_KIRI_RENDU or VueEau() then return end
    local eye, ang = EyePos(), EyeAngles()
    local rgt, up = ang:Right(), ang:Up()
    local now = CurTime()
    for i = 1, #MODULES do
        local f = MODULES[i].translucide
        if f then f(now, rgt, up) end
    end
    VOL.Dessiner(eye.x, eye.y, eye.z, rgt.x, rgt.y, rgt.z, up.x, up.y, up.z)
    -- la lumiere qui traverse la poussiere : dessinee apres elle
    for i = 1, #MODULES do
        local f = MODULES[i].lumiere
        if f then f(now, eye) end
    end
end

local function Ecran()
    if ARK_KIRI_RENDU then return end
    local now = CurTime()
    for i = 1, #MODULES do
        local f = MODULES[i].ecran
        if f then f(now) end
    end
end

function OR.Module(nom, m)
    m.nom = nom
    for i = 1, #MODULES do
        if MODULES[i].nom == nom then MODULES[i] = m return end
    end
    MODULES[#MODULES + 1] = m
end

-- Les grandes formes fixes (pyramide, sablier) coutent des centaines de ms a construire. Elles se font
-- d'avance, par tranches, des qu'un porteur du Sakin est sur le serveur : jamais d'un bloc au premier lancer.
local FORMES, enCours, limite, budget = {}, nil, 0, 0.0015
local function Avancer(f)
    if not f.co then f.co = coroutine.create(f.fn) end
    enCours = f.co
    local ok, err = coroutine.resume(f.co)
    enCours = nil
    if not ok then ErrorNoHalt("[SAKIN] forme " .. f.nom .. " : " .. tostring(err) .. "\n") end
    if not ok or coroutine.status(f.co) == "dead" then f.fait = true end
end
--- Declare une forme : fn la construit, en appelant OR.Souffler dans ses boucles.
function OR.Forme(nom, fn)
    local f = { nom = nom, fn = fn }
    FORMES[#FORMES + 1] = f
    return f
end
function OR.Souffler()
    if enCours and coroutine.running() == enCours and SysTime() > limite then coroutine.yield() end
end
--- La forme est demandee tout de suite : on finit ce qui reste.
function OR.Finir(f)
    limite = math.huge
    while not f.fait do Avancer(f) end
end
local function Fabriquer()
    limite = SysTime() + budget
    for i = 1, #FORMES do
        while not FORMES[i].fait do
            if SysTime() > limite then return end
            Avancer(FORMES[i])
        end
    end
    hook.Remove("Think", "Ark_SakinFormes")
end
function OR.Fabriquer(b)
    budget = b
    hook.Add("Think", "Ark_SakinFormes", Fabriquer)
end
timer.Create("Ark_SakinFormes", 5, 0, function()
    if not GetGlobalBool("ArkSakinFormes", false) then return end
    timer.Remove("Ark_SakinFormes")
    OR.Fabriquer(0.0015)
end)

function OR.Reveiller()
    if monte then return end
    monte = true
    if #FORMES > 0 and not FORMES[#FORMES].fait then OR.Fabriquer(0.004) end
    hook.Add("Think", "Ark_SakinOr", Penser)
    hook.Add("PostDrawOpaqueRenderables", "Ark_SakinOr", Opaque)
    hook.Add("PostDrawTranslucentRenderables", "Ark_SakinOr", Translucide)
    hook.Add("RenderScreenspaceEffects", "Ark_SakinOr", Ecran)
end

--- Niveau de detail d'un effet a cette distance (au carre).
function OR.Detail(d2)
    return d2 < DIST_DET2 and 1 or (d2 < DIST_MOY2 and 2 or 3)
end

-- ════════════════════════════════════════════════════════════════════════
--  DORURE : l'or couvre un joueur un moment, puis s'egrene
-- ════════════════════════════════════════════════════════════════════════
local DORES = {}        -- [joueur] = { t0, acc, em }
local ORDURE = 4.2

local function ForceDorure(d, now)
    local age = now - d.t0
    return Lisse(age / 0.35) * (1 - Lisse((age - 2.6) / (ORDURE - 2.6)))
end
local function TeinterAvant(ply)
    local d = DORES[ply]
    if not d then return end
    local k = ForceDorure(d, CurTime())
    render.SetColorModulation(1 + 0.55 * k, 1 + 0.08 * k, 1 - 0.62 * k)
end
local function TeinterApres(ply)
    if DORES[ply] then render.SetColorModulation(1, 1, 1) end
end

function OR.Dorer(ent)
    if not IsValid(ent) then return end
    local d = DORES[ent]
    if d then d.t0 = CurTime() return end
    DORES[ent] = { t0 = CurTime(), acc = {}, em = ParticleEmitter(ent:GetPos(), false) }
    hook.Add("PrePlayerDraw", "Ark_SakinDorure", TeinterAvant)
    hook.Add("PostPlayerDraw", "Ark_SakinDorure", TeinterApres)
    OR.Reveiller()
end

OR.Module("dorure", { maj = function(now, dt, ex, ey, ez)
    if not next(DORES) then return false end
    for ent, d in pairs(DORES) do
        if not IsValid(ent) or now - d.t0 > ORDURE or (ent:IsPlayer() and not ent:Alive())
            or (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ent)) then
            if d.em then d.em:Finish() end
            DORES[ent] = nil
        elseif not ent:IsDormant() then
            local p = ent:GetPos()
            local dx, dy, dz = p.x - ex, p.y - ey, p.z - ez
            if dx * dx + dy * dy + dz * dz < DIST_MOY2 then
                for _ = 1, Acc(d, "g", 60 * ForceDorure(d, now), dt) do
                    local a, r = Rand(0, TAU), Rand(6, 13)
                    vP2:SetUnpacked(p.x + cos(a) * r, p.y + sin(a) * r, p.z + Rand(8, 66))
                    vV2:SetUnpacked(Rand(-14, 14), Rand(-14, 14), Rand(-30, 10))
                    GrainMat(d.em, vP2, vV2, Rand(0.6, 1.1), Rand(1.3, 2.8), Rand(0.35, 0.95))
                end
            end
        end
    end
    if next(DORES) then return true end
    hook.Remove("PrePlayerDraw", "Ark_SakinDorure")
    hook.Remove("PostPlayerDraw", "Ark_SakinDorure")
    return false
end })

-- ════════════════════════════════════════════════════════════════════════
--  LE SOL SE COUVRE D'OR : une nappe de sable qui s'etale, epouse le terrain et se fond
-- ════════════════════════════════════════════════════════════════════════
local NA_NI, NA_NJ = 14, 45          -- anneaux, angles du maillage
local NA_H = 9                       -- epaisseur au centre (u) : les bosses du terrain restent dessous
local NA_SA, NA_SR = 20, 5           -- releve du sol : angles, rayons

-- Au bord d'un a-pic, la couche passait droit du haut au bas : l'arete du rocher la percait. Le haut est
-- prolonge jusqu'au releve suivant, sans depasser la hauteur du centre.
local function Aretes(n)
    local sa, sr, sol, haut = n.sa, n.sr, n.sol, nil
    local raide, lim = 1.5 * n.rmax / sr, n.z + 60
    for ia = 0, sa - 1 do
        for ir = 1, sr do
            local z, m = sol[ia * sr + ir], nil
            for da = -1, 1 do
                for dr = -2, da == 0 and -1 or 0 do
                    local r = ir + dr
                    local v = r <= 0 and n.z or r <= sr and sol[(ia + da) % sa * sr + r] or z
                    if v <= lim and v - z > raide and v > (m or -math.huge) then m = v end
                end
            end
            if m then haut = haut or {} haut[ia * sr + ir] = m end
        end
    end
    if haut then for k, v in pairs(haut) do sol[k] = v end end
    -- Puis on mesure : dans les seules cases raides, le vrai sol en neuf points ; s'il depasse la nappe, les
    -- quatre coins montent de ce qui manque.
    local plus = nil
    for ia = 0, sa - 1 do
        local ib = (ia + 1) % sa
        for ir = 1, sr - 1 do
            local k1, k2, k3, k4 = ia * sr + ir, ia * sr + ir + 1, ib * sr + ir, ib * sr + ir + 1
            local z1, z2, z3, z4 = sol[k1], sol[k2], sol[k3], sol[k4]
            local h = max(z1, z2, z3, z4)
            if h - min(z1, z2, z3, z4) > raide * 0.5 then
                local manque = 0
                for q = 0, 8 do
                    local wa, wr = 0.2 + 0.3 * (q % 3), 0.2 + 0.3 * floor(q / 3)
                    local a, r = (ia + wa) / sa * TAU, n.rmax * (ir + wr) / sr
                    local z = Sol(n.x + cos(a) * r, n.y + sin(a) * r, h)
                    local za, zb = z1 + (z2 - z1) * wr, z3 + (z4 - z3) * wr
                    if TR_RES.Hit and not TR_RES.StartSolid and z <= lim then manque = max(manque, z - (za + (zb - za) * wa)) end
                end
                if manque > 4 then
                    plus = plus or {}
                    manque = min(manque, 160)
                    plus[k1], plus[k2] = max(plus[k1] or 0, manque), max(plus[k2] or 0, manque)
                    plus[k3], plus[k4] = max(plus[k3] or 0, manque), max(plus[k4] or 0, manque)
                end
            end
        end
    end
    if plus then for k, v in pairs(plus) do sol[k] = sol[k] + v end end
end

function OR.Nappe(pos, rmax, sa, sr, h)
    sa, sr = sa or NA_SA, sr or NA_SR
    local n = { sa = sa, sr = sr, h = h or NA_H, x = pos.x, y = pos.y, z = pos.z, rmax = rmax, r = 0, a = 0, aPose = -1, sol = {}, L = {}, g = Grille(NA_NI, NA_NJ), ph = Rand(0, TAU) }
    for ia = 0, sa - 1 do
        local a = ia / sa * TAU
        local z = pos.z
        for ir = 1, sr do
            local r = rmax * ir / sr
            z = Sol(pos.x + cos(a) * r, pos.y + sin(a) * r, z)
            n.sol[ia * sr + ir] = z
        end
    end
    Aretes(n)
    return n
end

--- Le meme drap de sable, a la teinte du kit, pour les techniques d'or.
function OR.NappeDoree(...)
    local n = OR.Nappe(...)
    n.dore = true
    return n
end

--- Hauteur du terrain sous un point, lue dans le releve de la nappe (aucune trace).
function OR.SolNappe(n, x, y)
    local dx, dy = x - n.x, y - n.y
    local fr = min(sqrt(dx * dx + dy * dy) / n.rmax * n.sr, n.sr - 0.001)
    local fa = (math.atan2(dy, dx) / TAU * n.sa) % n.sa
    if fa >= n.sa then fa = 0 end             -- un angle a peine negatif rend le tour complet
    local i0, k0 = floor(fa), floor(fr)
    local i1, wa, wr, sol = (i0 + 1) % n.sa, fa - i0, fr - k0, n.sol
    local a0 = k0 == 0 and n.z or sol[i0 * n.sr + k0]
    local b0 = k0 == 0 and n.z or sol[i1 * n.sr + k0]
    local za = a0 + (sol[i0 * n.sr + k0 + 1] - a0) * wr
    return za + (b0 + (sol[i1 * n.sr + k0 + 1] - b0) * wr - za) * wa
end

--- `r` : rayon atteint, `a` : 1 posee, 0 rentree dans le sol. Le maillage n'est refait que si l'un des deux change.
function OR.MajNappe(n, r, a)
    n.a = a
    r = min(r, n.rmax)
    if a <= 0.01 or r < 4 or (abs(r - n.r) < 3 and abs(a - n.aPose) < 0.03) then
        n.calme = (n.calme or 0) + 1
        -- jamais avant sa premiere construction : figer une nappe vide laissait un dessin ouvert (25/12)
        if n.calme == 12 and a > 0.99 and n.r >= 4 then OR.FigerNappe(n) end
        return
    end
    n.calme = 0
    if n.im then n.im:Destroy() n.im = nil end
    n.r, n.aPose = r, a
    local enfonce = (1 - a) * n.h
    local P, U, V, sol = n.g.P, n.g.U, n.g.V, n.sol
    for j = 0, NA_NJ - 1 do
        local th = TAU * j / (NA_NJ - 1)
        local ct, st = cos(th), sin(th)
        -- bord irregulier : la nappe avance par langues
        local rj = r * (0.86 + 0.09 * sin(3 * th + n.ph) + 0.05 * sin(7 * th - n.ph * 2))
        local fa = (j / (NA_NJ - 1) * n.sa) % n.sa
        local i0 = floor(fa)
        local i1, w = (i0 + 1) % n.sa, fa - i0
        for i = 0, NA_NI - 1 do
            local rr = rj * i / (NA_NI - 1)
            local fr = rr / n.rmax * n.sr
            local k0 = min(n.sr - 1, floor(fr))
            local wr = fr - k0
            local a0 = k0 == 0 and n.z or sol[i0 * n.sr + k0]
            local b0 = k0 == 0 and n.z or sol[i1 * n.sr + k0]
            local za = a0 + (sol[i0 * n.sr + k0 + 1] - a0) * wr
            local zb = b0 + (sol[i1 * n.sr + k0 + 1] - b0) * wr
            local x, y = n.x + ct * rr, n.y + st * rr
            local k = i * NA_NJ + j + 1
            -- epaisse au centre, ridee par le vent, elle plonge sous le sol au bord
            local f = i / (NA_NI - 1)
            local ride = sin(x * 0.052 + y * 0.021 + 1.6 * sin(y * 0.017 + n.ph)) + 0.5 * sin(y * 0.071 - x * 0.03)
            local h = (n.h + 1.9 * ride) * (1 - f * f * f) + 1.5 - enfonce
            P[k]:SetUnpacked(x, y, za + (zb - za) * w + h)
            U[k], V[k] = x / 190, y / 190
        end
    end
    Normales(n.g, true)
    -- ombre douce du relief, calculee ici une fois et gardee
    local N, L = n.g.N, n.L
    for k = 1, NA_NI * NA_NJ do
        local v = N[k]
        L[k] = 255 * clamp(0.9 + 0.75 * (v.x * -0.45 + v.y * -0.6) + 0.1 * (v.z - 1), 0.62, 1)
    end
end

-- Posee, elle ne change plus : un seul maillage fixe au lieu de treize bandes par image.
function OR.FigerNappe(n)
    if n.im or not M.sable then return end
    local P, U, V, L = n.g.P, n.g.U, n.g.V, n.L
    local function S(i, j)
        local k = i * NA_NJ + j
        local l = L[k]
        mesh_Position(P[k]) mesh_TexCoord(0, U[k], V[k]) mesh_Color(l, l, l, 255 * min(1, (1 - i / (NA_NI - 1)) * 3.6)) mesh_AdvanceVertex()
    end
    n.im = Mesh(M.sable)
    mesh_Begin(n.im, MATERIAL_TRIANGLES, (NA_NI - 1) * (NA_NJ - 1) * 2)
    for i = 0, NA_NI - 2 do
        for j = 1, NA_NJ - 1 do
            S(i, j) S(i + 1, j) S(i, j + 1)
            S(i + 1, j) S(i + 1, j + 1) S(i, j + 1)
        end
    end
    mesh_End()
end

-- Vrai sable a rides, eclaire par sommet ; le bord se fond dans le sol de la map.
function OR.DessinerNappe(n)
    if not n or n.a <= 0.01 or n.r < 4 or not M.sable then return end
    local P, U, V, L = n.g.P, n.g.U, n.g.V, n.L
    render.SetMaterial(n.dore and M.sableOr or M.sable)
    if n.im and n.a > 0.99 then n.im:Draw() return end
    for i = 0, NA_NI - 2 do
        local a0 = 255 * n.a * min(1, (1 - i / (NA_NI - 1)) * 3.6)
        local a1 = 255 * n.a * min(1, (1 - (i + 1) / (NA_NI - 1)) * 3.6)
        mesh_Begin(MATERIAL_TRIANGLE_STRIP, NA_NJ * 2 - 2)
        for j = 1, NA_NJ do
            local k0, k1 = i * NA_NJ + j, (i + 1) * NA_NJ + j
            local l0, l1 = L[k0], L[k1]
            mesh_Position(P[k0]) mesh_TexCoord(0, U[k0], V[k0]) mesh_Color(l0, l0, l0, a0) mesh_AdvanceVertex()
            mesh_Position(P[k1]) mesh_TexCoord(0, U[k1], V[k1]) mesh_Color(l1, l1, l1, a1) mesh_AdvanceVertex()
        end
        mesh_End()
    end
end

--- Ruban d'or plat autour d'un centre : `n` axe, `e1` `e2` plan, `arc` angle couvert, `mz` montee le long du ruban.
function OR.Ruban(g, NI, NJ, Cx, Cy, Cz, n, e1, e2, rad, arc, a0, larg, epr, tc, mz)
    local P, N, U, V = g.P, g.N, g.U, g.V
    for i = 0, NI - 1 do
        local s = i / (NI - 1)
        local a = a0 + arc * s
        local ca, sa = cos(a), sin(a)
        local ox, oy, oz = e1.x * ca + e2.x * sa, e1.y * ca + e2.y * sa, e1.z * ca + e2.z * sa
        local pointe = min(1, sin(PI * s) * 2.2)
        local bw = larg * pointe * (1 + 0.1 * sin(s * 17 + tc * 6))
        local ep = epr * pointe + 0.3
        local cx, cy, cz = Cx + ox * rad, Cy + oy * rad, Cz + oz * rad + (mz or 0) * s
        for j = 0, NJ - 1 do
            local ph = j / (NJ - 1) * TAU
            local cp, spn = cos(ph), sin(ph)
            local kk = i * NJ + j + 1
            P[kk]:SetUnpacked(cx + n.x * cp * bw + ox * spn * ep, cy + n.y * cp * bw + oy * spn * ep, cz + n.z * cp * bw + oz * spn * ep)
            local qx, qy, qz = n.x * cp * ep + ox * spn * bw, n.y * cp * ep + oy * spn * bw, n.z * cp * ep + oz * spn * bw
            local ql = sqrt(qx * qx + qy * qy + qz * qz) + 1e-6
            N[kk]:SetUnpacked(qx / ql, qy / ql, qz / ql)
            U[kk] = j / (NJ - 1)
            V[kk] = s * 6 - tc * 2
        end
    end
    Sens(g)
end

function OR.RendreNappe(n)
    if not n then return end
    if n.im then n.im:Destroy() n.im = nil end
    Rendre(n.g)
end

-- ════════════════════════════════════════════════════════════════════════
--  CE QUE LES TECHNIQUES REPRENNENT
-- ════════════════════════════════════════════════════════════════════════
OR.M = M
OR.matAdd, OR.matLueur, OR.matContour, OR.matTrait = matAdd, matLueur, matContour, matTrait
OR.DIST_MAX2, OR.DIST_DET2 = DIST_MAX2, DIST_DET2
OR.Lisse, OR.Sortie, OR.Entree = Lisse, Sortie, Entree
OR.Sol, OR.Acc, OR.Dir, OR.Une = Sol, Acc, Dir, Une
OR.Grille, OR.Rendre, OR.Sens, OR.Normales, OR.Points = Grille, Rendre, Sens, Normales, Paillettes
OR.SensTube, OR.Defiger = SensTube, Defiger
OR.SolPoussiere = function(z) VOL.sol = z end
OR.Grain, OR.GrainMat, OR.Motte, OR.Paillette, OR.Bouffee = Grain, GrainMat, Motte, Paillette, Bouffee
SAKIN_OR = OR

