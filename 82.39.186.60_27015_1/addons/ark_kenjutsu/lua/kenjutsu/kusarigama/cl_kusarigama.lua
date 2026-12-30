-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/kusarigama/cl_kusarigama.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LES FAUCILLES DE LA SALAMANDRE, RENDU. Tout se lit sur l'arme (variables reseau) : les deux faucilles en main ou
-- au bout de leur chaine (M1, Gorenougi), la chaine en maillons noirs, les veines violettes et le venin vert qui
-- luisent (passe additive de la texture de lueur), les traînees violettes, les gouttes de venin qui tombent des lames
-- et des cibles empoisonnees. Les effets ponctuels (sang, eclaboussure de venin) arrivent du serveur
-- (ArkKusarigama_Fx). Aucun effet plein ecran : tout est dans le monde. Rien au-dela de 5000 u.
if not CLIENT then return end

local KS = ARK_KUSARIGAMA
local Num = KS.Num
local CurTime, FrameNumber, IsValid = CurTime, FrameNumber, IsValid
local sin, cos, min, max, floor, sqrt = math.sin, math.cos, math.min, math.max, math.floor, math.sqrt
local Clamp, rad, PI = math.Clamp, math.rad, math.pi

-- ── materiaux (textures d'effet livrees sans VMT : CreateMaterial, regle Rita n° 1) ─────────────────────────────
local MAT_LUEUR = CreateMaterial("ArkKusa_Lueur1", "UnlitGeneric", {
    ["$basetexture"] = KS.MAT .. "faucille_lueur", ["$additive"] = "1", ["$model"] = "1" })
local MAT_MAILLON = CreateMaterial("ArkKusa_Maillon1", "UnlitGeneric", {
    ["$basetexture"] = KS.MAT .. "fx_maillon", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$nocull"] = "1" })
local MAT_TRAINEE = CreateMaterial("ArkKusa_Trainee1", "UnlitGeneric", {
    ["$basetexture"] = KS.MAT .. "fx_trainee", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$nocull"] = "1" })
local MAT_GOUTTE = CreateMaterial("ArkKusa_Goutte1", "UnlitGeneric", {
    ["$basetexture"] = KS.MAT .. "fx_goutte", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1" })
local LUEUR_SPRITE = "sprites/light_glow02_add"
local FUMEES = {}
for i = 1, 9 do FUMEES[i] = "particle/smokesprites_000" .. i end
local HAUT = Vector(0, 0, 1)

-- ── la prise en main (os de la main -> faucille), calee au banc ────────────────────────────────────────────────
-- [1] = main droite, [2] = main gauche. Modele : manche +X (tete et lame en +X), lame recourbee vers -Y, origine au
-- milieu de la poignee.
-- Calage du 19/12 (banc) : sur les mains ValveBiped, l'attache d'arme a son avant = haut de l'os et son haut = -droite
-- de l'os. Le manche (+X) suit le haut de l'attache (il traverse le poing), la lame se recourbe vers l'avant, comme un
-- kama ; la main gauche retourne la lame (son attache regarde en arriere dans la garde au kunai). Centre de la prise =
-- origine de l'attache, mesuree a (2,55 ; -1,62 ; 0) dans le repere de l'os, des deux cotes.
KS.PRISE = KS.PRISE or {
    -- main droite : tournee de 30 degres dans le plan de la lame, la tete vers l'exterieur ; sans ce pivot, en garde,
    -- le manche passait devant le nez (Supervision, 19/12)
    { os = "ValveBiped.Bip01_R_Hand", pos = Vector(2.6, -1.6, 0), ang = Angle(0, 90, -90), pivot = Angle(0, -30, 0) },
    { os = "ValveBiped.Bip01_L_Hand", pos = Vector(2.6, -1.6, 0), ang = Angle(0, 90, 90), pivot = Angle(0, 0, 0) },
}
-- faucilles en main reduites (Slayn, 19/12 : « un petit peu grandes […] sur les mains ») : echelle autour de l'origine
-- du modele (milieu de la poignee, donc la prise ne bouge pas). La paire du dos est exportee a la meme echelle
-- (Labo_GMod/kusarigama_lab/modele/kusarigama_blender.py, ECHELLE_MAIN) : garder les deux egales.
-- Mesure au banc (19/12) : avant-bras du perso 10,3 u ; lame de la virole a la pointe 16,6 u a l'echelle 1, 13,3 u a
-- 0,80 (a peine visible), 11,6 u a 0,70 : a l'echelle de la main.
KS.ECHELLE = 0.70
-- la chaine (Lunacid la voulait plus longue, 19/12) : au repos, elle pend vers l'avant et se couche au sol devant
-- les pieds (sous = fleche sous le sol, avance = vers l'avant du porteur) ; lancee, un peu de mou (part de la distance,
-- plafond). Environ 1,5 fois l'ancienne chaine au repos.
KS.CHAINE = { sous = 20, avance = 28, mou_jet = 0.06, mou_jet_max = 21 }
-- points du modele (Labo_GMod/kusarigama_lab/modele/points_jeu.py) : anneau de la chaine (pommeau), milieu du dos de
-- la lame, pointe, et cinq points du fil d'ou tombe le venin
local P_ANNEAU = Vector(-8.92, 0, 0)
local P_MILIEU = Vector(19.2, -6.8, 0)
local P_POINTE = Vector(13.9, -15.8, 0)
-- fil de la lame elargie (revue du 19/12) : modele\points_jeu.py
local P_FIL = { Vector(13.0, -5.1, 0), Vector(14.4, -6.0, 0), Vector(15.4, -7.4, 0), Vector(16.1, -9.2, 0),
    Vector(16.1, -11.4, 0) }
-- pas d'un maillon a l'autre (modele : 1,85 u) ; le sprite (4,4 x 2,2 u) couvre 2,38 pas en long
local PAS_MAILLON = 1.85
local DEMI_LONG_MAILLON, DEMI_LARG_MAILLON = 1.19, 1.1

-- ── les porteurs suivis ────────────────────────────────────────────────────────────────────────────────────────
local rigs = {}
KS.Rigs = rigs

local function NouveauRig()
    local r = { mdl = {}, main = {}, pose = {}, hist = {}, hi = { 0, 0 }, vu = -10, os = {}, modele = "",
        prochaineGoutte = 0 }
    for i = 1, 2 do
        local m = ClientsideModel(KS.MODELE, RENDERGROUP_OPAQUE)
        if IsValid(m) then
            m:SetNoDraw(true)
            local e = KS.ECHELLE
            if e ~= 1 then
                local s = Matrix()
                s:Scale(Vector(e, e, e))
                m:EnableMatrix("RenderMultiply", s)
            end
        end
        r.mdl[i] = m
        r.main[i] = { pos = Vector(), ang = Angle(), ok = false }
        r.pose[i] = { pos = Vector(), ang = Angle(), dir = Vector(1, 0, 0), roll = 0, libre = false, cache = false }
        local h = {}
        for k = 1, 14 do h[k] = { a = Vector(), b = Vector(), t = -10 } end
        r.hist[i] = h
    end
    return r
end

local function Liberer(ply, r)
    for i = 1, 2 do if IsValid(r.mdl[i]) then r.mdl[i]:Remove() end end
    if r.em then r.em:Finish() r.em = nil end
    rigs[ply] = nil
end

-- l'equipage ne se cree qu'a moins de 5500 u de l'oeil (le dessin coupe a 5000 u : marge pour la minuterie)
timer.Create("ArkKusarigama_Rigs", 0.2, 0, function()
    for ply, r in pairs(rigs) do
        if not IsValid(ply) or not KS.Arme(ply) then Liberer(ply, r) end
    end
    local oeil = EyePos()
    for _, ply in ipairs(player.GetAll()) do
        if not rigs[ply] and KS.Arme(ply) and ply:GetPos():DistToSqr(oeil) < 5500 * 5500 then rigs[ply] = NouveauRig() end
    end
end)

-- ── outils ─────────────────────────────────────────────────────────────────────────────────────────────────────
local function Lisse(a, b, x)
    local t = Clamp((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
end

local function Lerp3(out, a, b, t)
    out.x, out.y, out.z = a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t
    return out
end

local function Dir(out, x, y, z)
    local l = sqrt(x * x + y * y + z * z)
    if l < 1e-6 then return end
    out.x, out.y, out.z = x / l, y / l, z / l
end

-- repere du porteur (a plat) : O pieds, C torse, F avant, L gauche
local O, C, F, L = Vector(), Vector(), Vector(), Vector()
local function Repere(ply)
    O:Set(ply:GetPos())
    local y = rad(ply:EyeAngles().y)
    F.x, F.y, F.z = cos(y), sin(y), 0
    L.x, L.y, L.z = -sin(y), cos(y), 0
    C.x, C.y, C.z = O.x, O.y, O.z + 44
end

-- la faucille dans la main i, prise sur l'os (seulement quand le porteur vient d'etre dessine : os a jour)
local function PoseMains(ply, r)
    local mdl = ply:GetModel()
    if r.modele ~= mdl then
        r.modele = mdl
        for i = 1, 2 do r.os[i] = ply:LookupBone(KS.PRISE[i].os) or -1 end
    end
    for i = 1, 2 do
        local m = r.os[i] >= 0 and ply:GetBoneMatrix(r.os[i])
        local M = r.main[i]
        if m then
            local P = KS.PRISE[i]
            local p, a = LocalToWorld(P.pos, P.ang, m:GetTranslation(), m:GetAngles())
            a:RotateAroundAxis(a:Up(), P.pivot.y)
            M.pos:Set(p) M.ang:Set(a) M.ok = true
        else
            M.ok = false
        end
    end
end

-- main de secours (porteur pas encore dessine) : de part et d'autre du torse
local secours = Vector()
local function Main(r, i)
    local M = r.main[i]
    if M.ok then return M.pos end
    local s = (i == 1) and -12 or 12
    secours.x, secours.y, secours.z = C.x + F.x * 10 + L.x * s, C.y + F.y * 10 + L.y * s, C.z
    return secours
end

-- ── poses des faucilles libres (au bout de la chaine) ──────────────────────────────────────────────────────────
local tmp, tmp2, orbite = Vector(), Vector(), Vector()

-- point de projection du coup 3 (et de depart du coup 4) pour la faucille i
local function Cible3(out, i)
    local s = (i == 1) and -16 or 16
    local p = KS.Portee(3) * 0.92
    out.x, out.y, out.z = C.x + F.x * p + L.x * s, C.y + F.y * p + L.y * s, C.z - 6
    return out
end

local function PoseCoup(r, w, now, i, P)
    local k, debut = w:GetCoup(), w:GetCoupDebut()
    if k < 1 or debut <= 0 then return false end
    if k == 3 then r.debut3 = debut end
    local cad = KS.Cadence()
    local coup = KS.COUPS[k]
    if not coup then return false end
    local t = (now - debut) / cad
    if t < 0 then return false end
    local main = Main(r, i)
    if coup.main ~= 0 then
        if i ~= coup.main then return false end
        local s = t / coup.duree
        if s >= 1 then return false end
        -- la faucille part au bout de sa chaine et balaie un grand arc devant le porteur
        local sg = (i == 1) and 1 or -1
        local th = rad(sg * (-100 + 200 * Clamp((s - 0.05) / 0.70, 0, 1)))
        local b = Lisse(0, 0.18, s) * (1 - Lisse(0.80, 1, s))
        local R = KS.Portee(k) * 0.88
        local ct, st = cos(th), sin(th)
        orbite.x = C.x + (F.x * ct + L.x * st) * R
        orbite.y = C.y + (F.y * ct + L.y * st) * R
        orbite.z = C.z + 4 + sin(s * PI) * 8
        Lerp3(P.pos, main, orbite, b)
        -- manche vers l'exterieur (la chaine tire le pommeau vers la main), la lame tourne dans le sens du balayage
        Dir(P.dir, F.x * ct + L.x * st, F.y * ct + L.y * st, 0)
        P.roll = sg > 0 and 90 or -90
        return true
    elseif k == 3 then
        local tgt = Cible3(tmp2, i)
        local e = Lisse(0.10, 0.38, t)
        if t < coup.duree then
            Lerp3(P.pos, main, tgt, e ^ 0.7)
            P.pos.z = P.pos.z + sin(now * 9 + i) * 1.5 * e
            P.dir:Set(F)
            P.roll = now * 1100 * ((i == 1) and 1 or -1)
            return true
        end
        local u = (t - coup.duree) / 0.2
        if u >= 1 then return false end
        Lerp3(P.pos, tgt, main, Lisse(0, 1, u))
        P.dir:Set(F)
        P.roll = 0
        return true
    elseif k == 4 then
        local tgt = Cible3(tmp2, i)
        -- les faucilles etaient-elles encore dehors (coup 3 juste avant) ? sinon elles fouettent d'abord vers l'avant
        local dehors = (debut - (r.debut3 or -10)) / cad <= KS.COUPS[3].duree + 0.2
        if t < 0.32 then
            local e = (t / 0.32) ^ 2
            if dehors then
                Lerp3(P.pos, tgt, main, e)
            else
                local a = Lisse(0, 0.13, t)
                Lerp3(tmp, main, tgt, a)
                Lerp3(P.pos, tmp, main, Clamp((t - 0.13) / 0.19, 0, 1) ^ 2)
            end
            P.dir:Set(F)
            P.roll = -now * 1400
            return true
        end
        return false
    end
    return false
end

-- Gorenougi : la faucille droite balaie l'arc cinq fois (droite -> gauche, puis gauche -> droite...), chaque passage
-- centre sur l'instant du coup serveur ; elle sort de la main avant le 1er et y revient apres le dernier
local function AngleEventail(t, n, demiArc, I)
    for j = 1, n do
        local tj = KS.InstantEventail(j)
        if t <= tj + I * 0.5 or j == n then
            local u = Clamp((t - (tj - I * 0.5)) / I, 0, 1)
            local sg = (j % 2 == 1) and 1 or -1
            return sg * (-demiArc + 2 * demiArc * Lisse(0, 1, u)), sg, j
        end
    end
    return 0, 1, n
end

local function PoseEventail(r, w, now, i, P)
    if i ~= 1 or not w:EventailEnCours(now) then return false end
    local t = now - w:GetEvDebut()
    local ab = KS.Capacite()
    local n = KS.NbEventail()
    local I = max(Num(ab, "intervalle", 0.17), 0.05)
    local demi = rad(Num(ab, "arc", 120) * 0.5)
    local R = Num(ab, "portee", 300) * 0.85
    local th, sg = AngleEventail(t, n, demi, I)
    local ct, st = cos(th), sin(th)
    orbite.x = C.x + (F.x * ct + L.x * st) * R
    orbite.y = C.y + (F.y * ct + L.y * st) * R
    orbite.z = C.z + 2
    local main = Main(r, 1)
    local sortie = Lisse(0, max(KS.InstantEventail(1) - I * 0.5, 0.05), t)
    local retour = Lisse(KS.InstantEventail(n) + I * 0.5, KS.DureeEventail(), t)
    Lerp3(P.pos, main, orbite, sortie * (1 - retour))
    Dir(P.dir, F.x * ct + L.x * st, F.y * ct + L.y * st, 0)
    P.roll = sg > 0 and 90 or -90
    return true
end

-- ── la chaine : maillons noirs alternes sur deux plans ──────────────────────────────────────────────────────────
-- plancher de la chaine (z) : la chaine qui pend entre les mains se couche sur le sol au lieu de le traverser
local chaineSol = nil

local function Sommet(p, u, v, r, g, b, a)
    mesh.Position(p) mesh.Color(r, g, b, a) mesh.TexCoord(0, u, v) mesh.AdvanceVertex()
end

-- Tout le calcul se fait sur des nombres : chaque lecture ou ecriture de .x d'un Vector est un appel C (mesure au banc
-- le 19/12 : 0,70 ms par image pour deux chaines, contre 0,05 ms pour les deux faucilles). Par maillon, il ne reste
-- que quatre SetUnpacked et un mesh.Quad.
-- La courbe est d'abord echantillonnee (NB_ECH points, posee sur le sol, longueur cumulee), puis parcourue a pas
-- constant : chaque maillon garde sa taille, que la chaine soit tendue, pendue ou couchee au sol. Avant le 19/12, la
-- longueur etait estimee par la corde et la fleche : une chaine qui pend profond etait comptee presque deux fois trop
-- longue, et ses maillons dessines a moitie de leur taille (chaine « presque invisible » au repos).
local qA, qB, qC, qD = Vector(), Vector(), Vector(), Vector()
local RAPPORT = DEMI_LONG_MAILLON / PAS_MAILLON
local NB_ECH = 24
local cX, cY, cZ, cL = {}, {}, {}, {}
-- a -> b ; la fleche : mou vers le bas, avance vers l'avant du porteur (au repos, la boucle pend devant les jambes)
local function DessinerChaine(a, b, mou, avance, oeil)
    local ax, ay, az = a:Unpack()
    local bx, by, bz = b:Unpack()
    local dx, dy, dz = bx - ax, by - ay, bz - az
    local sol = chaineSol
    local fx, fy, fz = F:Unpack()
    local avx, avy = fx * avance, fy * avance
    local px, py, pz = ax, ay, az
    if sol and pz < sol then pz = sol end
    cX[0], cY[0], cZ[0], cL[0] = px, py, pz, 0
    local len = 0
    for k = 1, NB_ECH do
        local t = k / NB_ECH
        local env = 4 * t * (1 - t)
        local qx, qy, qz = ax + dx * t + avx * env, ay + dy * t + avy * env, az + dz * t - mou * env
        if sol and qz < sol then qz = sol end
        local ex, ey, ez = qx - px, qy - py, qz - pz
        len = len + sqrt(ex * ex + ey * ey + ez * ez)
        cX[k], cY[k], cZ[k], cL[k] = qx, qy, qz, len
        px, py, pz = qx, qy, qz
    end
    if len < 2 then return end
    KS.DerniereChaine = len   -- lue par le banc (longueur mesuree)
    -- au loin, un sprite couvre deux puis trois maillons (un maillon y fait moins de 2 pixels)
    local d2 = oeil:DistToSqr(a)
    local lod = d2 > 1200 * 1200 and 3 or (d2 > 600 * 600 and 2 or 1)
    local n = Clamp(floor(len / max(PAS_MAILLON * lod, len / 240) + 0.5), 2, 240)
    local pas = len / n
    local lx, ly = L.x, L.y
    local wl = DEMI_LARG_MAILLON
    render.SetMaterial(MAT_MAILLON)
    mesh.Begin(MATERIAL_QUADS, n)
    px, py, pz = cX[0], cY[0], cZ[0]
    local k = 1
    for i = 1, n do
        -- point de la courbe a l'abscisse i * pas (la fin d'un maillon est le debut du suivant)
        local s = i * pas
        while k < NB_ECH and cL[k] < s do k = k + 1 end
        local l0, l1 = cL[k - 1], cL[k]
        local u = l1 > l0 and min((s - l0) / (l1 - l0), 1) or 1
        local qx = cX[k - 1] + (cX[k] - cX[k - 1]) * u
        local qy = cY[k - 1] + (cY[k] - cY[k - 1]) * u
        local qz = cZ[k - 1] + (cZ[k] - cZ[k - 1]) * u
        local ex, ey, ez = qx - px, qy - py, qz - pz
        local l = sqrt(ex * ex + ey * ey + ez * ez)
        if l > 1e-4 then ex, ey, ez = ex / l, ey / l, ez / l else ex, ey, ez = fx, fy, fz end
        -- deux plans : horizontal (D x haut) et vertical (D x horizontal), produits vectoriels faits a la main
        local sx, sy, sz = ey, -ex, 0
        local ls = sqrt(sx * sx + sy * sy)
        if ls < 1e-3 then sx, sy = lx, ly else sx, sy = sx / ls, sy / ls end
        if i % 2 == 1 then
            sx, sy, sz = ey * sz - ez * sy, ez * sx - ex * sz, ex * sy - ey * sx
        end
        local h = l * RAPPORT
        local mx, my, mz = (px + qx) * 0.5, (py + qy) * 0.5, (pz + qz) * 0.5
        local hx, hy, hz = ex * h, ey * h, ez * h
        local wx, wy, wz = sx * wl, sy * wl, sz * wl
        qA:SetUnpacked(mx - hx - wx, my - hy - wy, mz - hz - wz)
        qB:SetUnpacked(mx + hx - wx, my + hy - wy, mz + hz - wz)
        qC:SetUnpacked(mx + hx + wx, my + hy + wy, mz + hz + wz)
        qD:SetUnpacked(mx - hx + wx, my - hy + wy, mz - hz + wz)
        -- un seul appel natif par maillon (sommets blancs, UV 0,0 / 1,0 / 1,1 / 0,1)
        mesh.Quad(qA, qB, qC, qD)
        px, py, pz = qx, qy, qz
    end
    mesh.End()
end

-- ── points du modele dans le monde ──────────────────────────────────────────────────────────────────────────────
local function PointModele(out, P, loc)
    local f, rg, up = P.ang:Forward(), P.ang:Right(), P.ang:Up()
    -- points du modele a l'echelle des faucilles en main ; +Y du modele = -Right
    local e = KS.ECHELLE
    local x, y, z = loc.x * e, loc.y * e, loc.z * e
    out.x = P.pos.x + f.x * x - rg.x * y + up.x * z
    out.y = P.pos.y + f.y * x - rg.y * y + up.y * z
    out.z = P.pos.z + f.z * x - rg.z * y + up.z * z
    return out
end

-- ── traînees violettes de la lame en mouvement ──────────────────────────────────────────────────────────────────
local liste = {}
local function Echantillonner(r, i, P, now)
    local h = r.hist[i]
    local k = r.hi[i] % #h + 1
    r.hi[i] = k
    local e = h[k]
    PointModele(e.a, P, P_MILIEU)
    PointModele(e.b, P, P_POINTE)
    e.t = now
end

local function DessinerTrainee(r, i, now)
    local h = r.hist[i]
    local n, k = 0, r.hi[i]
    for j = 0, #h - 1 do
        local e = h[(k - j - 1) % #h + 1]
        if now - e.t > 0.14 then break end
        n = n + 1 liste[n] = e
    end
    if n < 3 then return end
    local v = liste[1].b:Distance(liste[n].b) / max(now - liste[n].t, 0.01)
    if v < 250 then return end
    local force = Clamp((v - 250) / 600, 0, 1)
    render.SetMaterial(MAT_TRAINEE)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for j = 1, n - 1 do
        local a, b = liste[j], liste[j + 1]
        local fa = (1 - (now - a.t) / 0.14) * force
        local fb = (1 - (now - b.t) / 0.14) * force
        Sommet(a.a, 0, 0, 150, 60, 255, 230 * fa)
        Sommet(a.b, 0, 1, 200, 140, 255, 255 * fa)
        Sommet(b.b, 1, 1, 200, 140, 255, 255 * fb)
        Sommet(b.a, 1, 0, 150, 60, 255, 230 * fb)
    end
    mesh.End()
end

-- ── une faucille dessinee : modele, puis la lueur des veines et du venin (passe additive) ──────────────────────────
local function DessinerFaucille(r, i, P, eclat)
    local m = r.mdl[i]
    if not IsValid(m) then return end
    m:SetPos(P.pos)
    m:SetAngles(P.ang)
    m:InvalidateBoneCache()
    m:DrawModel()
    render.MaterialOverride(MAT_LUEUR)
    render.SetBlend(Clamp(eclat, 0, 1))
    m:DrawModel()
    render.SetBlend(1)
    render.MaterialOverride(nil)
end

-- ── gouttes de venin : des lames (en continu) et des cibles empoisonnees ──────────────────────────────────────────
local function Emetteur(r, pos)
    if not r.em then r.em = ParticleEmitter(pos, false) end
    if r.em then r.em:SetPos(pos) end
    return r.em
end

local GRAVITE = Vector(0, 0, -520)
local function Goutte(em, pos, vel, taille, vie)
    local p = em:Add(MAT_GOUTTE, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie or 0.7)
    p:SetStartAlpha(235)
    p:SetEndAlpha(160)
    p:SetStartSize(taille or 0.9)
    p:SetEndSize((taille or 0.9) * 0.7)
    p:SetGravity(GRAVITE)
    p:SetCollide(true)
    p:SetBounce(0)
    p:SetColor(255, 255, 255)
end

local function Lueur(em, pos, vel, taille, vie, r, g, b)
    local p = em:Add(LUEUR_SPRITE, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(taille)
    p:SetEndSize(taille * 0.4)
    p:SetAirResistance(40)
    p:SetColor(r, g, b)
end

local function Fumee(em, pos, vel, taille, vie, alpha)
    local p = em:Add(FUMEES[math.random(#FUMEES)], pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(alpha or 70)
    p:SetEndAlpha(0)
    p:SetStartSize(taille * 0.5)
    p:SetEndSize(taille)
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-1, 1))
    p:SetAirResistance(60)
    p:SetColor(60, 150, 40)
end

-- les cibles empoisonnees (cumuls > 0), tenues a jour par le changement de leur variable (aucun balayage)
local venimeux = {}
hook.Add("EntityNetworkedVarChanged", "ArkKusarigama_Venin", function(e, nom, _, n)
    if nom ~= "ArkKusa_Venin" then return end
    if (tonumber(n) or 0) > 0 then venimeux[e] = { n = n, prochaine = 0 } else venimeux[e] = nil end
end)

local emVenin
local function EmetteurVenin(pos)
    if not emVenin then emVenin = ParticleEmitter(pos, false) end
    if emVenin then emVenin:SetPos(pos) end
    return emVenin
end

hook.Add("Think", "ArkKusarigama_Venin", function()
    if not next(venimeux) then return end
    local now, oeil = CurTime(), EyePos()
    for e, v in pairs(venimeux) do
        if not IsValid(e) or (e:IsPlayer() and not e:Alive()) then
            venimeux[e] = nil
        elseif now >= v.prochaine then
            -- plus de cumuls, plus de gouttes : 1,5 par seconde a 1 cumul, ~7 a 10 cumuls
            v.prochaine = now + 1 / (0.9 + v.n * 0.62)
            local c = e:WorldSpaceCenter()
            if c:DistToSqr(oeil) < 1500 * 1500 and not e:IsDormant() then
                local em = EmetteurVenin(c)
                if em then
                    local hz = e:OBBMaxs().z
                    tmp.x, tmp.y, tmp.z = c.x + math.Rand(-9, 9), c.y + math.Rand(-9, 9), e:GetPos().z + hz * math.Rand(0.35, 0.8)
                    Goutte(em, tmp, Vector(math.Rand(-8, 8), math.Rand(-8, 8), math.Rand(-10, 15)), math.Rand(0.8, 1.2), 0.9)
                    if v.n >= 4 and math.random() < 0.35 then
                        Fumee(em, tmp, Vector(0, 0, 18) + VectorRand() * 6, 10 + v.n, 0.9, 40 + v.n * 6)
                    end
                end
            end
        end
    end
end)

-- ── effets ponctuels (serveur) : sang, eclaboussure de venin vert, eclats violets ───────────────────────────────
net.Receive("ArkKusarigama_Fx", function()
    local genre = net.ReadUInt(3)
    local pos = net.ReadVector()
    local dir = net.ReadNormal()
    net.ReadEntity()
    if pos:DistToSqr(EyePos()) > 3000 * 3000 then return end
    local ed = EffectData()
    ed:SetOrigin(pos)
    ed:SetNormal(dir)
    ed:SetScale(1)
    util.Effect("BloodImpact", ed, true, true)
    local em = ParticleEmitter(pos, false)
    if not em then return end
    local n = genre == 1 and 9 or 6
    for _ = 1, n do
        Goutte(em, pos + VectorRand() * 3, dir * math.Rand(60, 160) + VectorRand() * 70 + HAUT * math.Rand(20, 90),
            math.Rand(0.9, 1.4), math.Rand(0.5, 0.8))
    end
    for _ = 1, (genre == 1 and 5 or 3) do
        Lueur(em, pos, dir * math.Rand(40, 120) + VectorRand() * 60, math.Rand(3, 6), math.Rand(0.2, 0.35), 90, 255, 60)
    end
    for _ = 1, 3 do
        Lueur(em, pos, VectorRand() * 90, math.Rand(2, 4), math.Rand(0.15, 0.3), 170, 70, 255)
    end
    em:Finish()
end)

-- ── le dessin ──────────────────────────────────────────────────────────────────────────────────────────────────
hook.Add("PostPlayerDraw", "ArkKusarigama_Mains", function(ply)
    local r = rigs[ply]
    if not r then return end
    local f = FrameNumber()
    if r.vu == f then return end
    r.vu = f
    PoseMains(ply, r)
end)

local ringA, ringB = Vector(), Vector()
local fanA = Vector()
local colArc = Color(170, 80, 255, 200)

-- l'eclair de l'eventail : un ruban violet le long de l'arc, a chaque coup, qui s'eteint en 0,3 s
local function DessinerArcs(w, now)
    local t = now - w:GetEvDebut()
    local ab = KS.Capacite()
    local n = KS.NbEventail()
    local demi = rad(Num(ab, "arc", 120) * 0.5)
    local R = Num(ab, "portee", 300) * 0.85
    render.SetMaterial(MAT_TRAINEE)
    for j = 1, n do
        local u = (t - KS.InstantEventail(j)) / 0.3
        if u >= 0 and u < 1 then
            local a = 1 - u
            render.StartBeam(13)
            for s = 0, 12 do
                local th = -demi + 2 * demi * s / 12
                local ct, st = cos(th), sin(th)
                local rr = R * (0.92 + 0.12 * u)
                fanA.x = C.x + (F.x * ct + L.x * st) * rr
                fanA.y = C.y + (F.y * ct + L.y * st) * rr
                fanA.z = C.z + 2
                colArc.a = 230 * a * sin(s / 12 * PI) ^ 0.5
                render.AddBeam(fanA, 7 * a + 2, s / 12, colArc)
            end
            render.EndBeam()
        end
    end
end

local function DessinerPorteur(ply, r, now, oeil)
    local w = KS.Arme(ply)
    if not (w and IsValid(w) and w.GetEvDebut) then return end
    Repere(ply)
    if O:DistToSqr(oeil) > 5000 * 5000 then return end
    local f = FrameNumber()
    local mesure = r.mesure ~= f
    r.mesure = f
    local mainsFraiches = r.vu >= f - 1

    -- poses : faucille 1 = Gorenougi, sinon M1 ; faucille 2 = M1 ; sinon en main
    for i = 1, 2 do
        local P = r.pose[i]
        local libre = (i == 1 and PoseEventail(r, w, now, i, P)) or PoseCoup(r, w, now, i, P)
        P.libre = libre and true or false
        if P.libre then
            P.cache = false
            P.ang:Set(P.dir:Angle())
            if P.roll ~= 0 then P.ang:RotateAroundAxis(P.dir, P.roll % 360) end
        else
            local M = r.main[i]
            P.cache = not (mainsFraiches and M.ok)
            if not P.cache then
                P.pos:Set(M.pos)
                P.ang:Set(M.ang)
            end
        end
    end

    -- lueur des veines et du venin : un souffle lent, plus vive pendant les coups et l'eventail
    local debut = w:GetCoupDebut()
    local sursaut = Clamp(1 - (now - debut) / 0.5, 0, 1) * 0.35
    local tech = w:EventailEnCours(now) and 0.4 or 0
    local eclat = 0.45 + 0.15 * sin(now * 2.2 + ply:EntIndex()) + sursaut + tech

    for i = 1, 2 do
        local P = r.pose[i]
        if not P.cache then
            if mesure and P.libre then Echantillonner(r, i, P, now) end
            DessinerFaucille(r, i, P, eclat)
            if P.libre then DessinerTrainee(r, i, now) end
        end
    end

    -- la chaine
    local P1, P2 = r.pose[1], r.pose[2]
    local CH = KS.CHAINE
    -- en l'air, pas de sol sous la chaine : elle pend
    chaineSol = ply:IsOnGround() and O.z + 1.2 or nil
    if P1.libre and P2.libre then
        DessinerChaine(Main(r, 1), PointModele(ringA, P1, P_ANNEAU), 3, 0, oeil)
        DessinerChaine(Main(r, 2), PointModele(ringB, P2, P_ANNEAU), 3, 0, oeil)
    elseif P1.libre or P2.libre then
        -- la chaine part de la main qui a lance la faucille (regle des dagues : sinon elle traverse le corps)
        local libre = P1.libre and P1 or P2
        local a = Main(r, P1.libre and 1 or 2)
        local b = PointModele(ringB, libre, P_ANNEAU)
        DessinerChaine(a, b, min(a:Distance(b) * CH.mou_jet, CH.mou_jet_max), 0, oeil)
    elseif not P1.cache and not P2.cache then
        -- les deux en main : la longue chaine descend devant les jambes et se couche au sol devant les pieds ; en
        -- course, la boucle remonte et revient sous les mains (sinon le porteur courrait dessus)
        local a, b = PointModele(ringA, P1, P_ANNEAU), PointModele(ringB, P2, P_ANNEAU)
        local v = Clamp(ply:GetVelocity():Length2D() / 250, 0, 1)
        local vit = r.vit or 0
        vit = vit + (v - vit) * min(FrameTime() * 5, 1)
        r.vit = vit
        local haut = (a.z + b.z) * 0.5 - O.z
        DessinerChaine(a, b, max(haut + CH.sous - vit * (CH.sous + 18), 4), CH.avance * (1 - 0.6 * vit), oeil)
    end
    chaineSol = nil

    if w:EventailEnCours(now) then DessinerArcs(w, now) end

    -- le venin qui goutte du fil des deux lames (plus vite en mouvement)
    if mesure and now >= r.prochaineGoutte then
        local actif = sursaut > 0 or tech > 0
        r.prochaineGoutte = now + 1 / (actif and 14 or 4)
        local em = Emetteur(r, C)
        if em then
            for i = 1, 2 do
                local P = r.pose[i]
                if not P.cache and math.random() < 0.6 then
                    PointModele(tmp, P, P_FIL[math.random(#P_FIL)])
                    Goutte(em, tmp, Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(-15, 0)), math.Rand(0.55, 0.85),
                        math.Rand(0.5, 0.8))
                end
            end
        end
    end
end

-- vue principale seulement : les passes de l'eau (_rt_waterreflection, _rt_waterrefraction) rappelaient tout le
-- dessin, trois fois par image pres de l'eau (mesure au banc le 19/12)
hook.Add("PostDrawTranslucentRenderables", "ArkKusarigama_Dessin", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or render.GetRenderTarget() then return end
    if not next(rigs) then return end
    local now, oeil = CurTime(), EyePos()
    for ply, r in pairs(rigs) do
        if IsValid(ply) then DessinerPorteur(ply, r, now, oeil) end
    end
end)

