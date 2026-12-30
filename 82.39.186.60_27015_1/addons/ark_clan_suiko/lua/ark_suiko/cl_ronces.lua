-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_ronces.lua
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

-- SUIKO, rang D : Ronces du Renouveau (client).
--
-- La haie (ent_ark_suiko_ronces) : cinq segments en vrais modeles (Clan_Suiko/modele/ronces.py, trois formes dont deux
-- retournees), chacun pose sur son sol le long de l'arc. Rien n'est mis a l'echelle : tout est dans les sequences
--   pousse    les ronces glissent de sous la terre, du milieu vers les bouts, puis epines et fleurs s'ouvrent ;
--   tenue     elles bougent a peine, en boucle ;
--   ouvre     l'arche d'un allie : le serveur dit quels segments sont ouverts, le client y va en 0,7 s ;
--   effondre  la haie seche (deuxieme jeu de textures) et tombe. Le Katon la seche des qu'il la prend.
-- Le sol casse vient de cl_sol.lua (forme « haie »).
-- La saisie (net RONCES_SAISIE) : un maillage procedural (R.Geometrie, Lua pur : il se joue aussi hors jeu) de tiges
-- qui jaillissent autour des jambes de la proie, la tiennent pendant l'entrave, puis fanent. La proie voit les bords de
-- son ecran virer au violet tant qu'elle est clouee.
--
-- COUT : les modeles ont leurs niveaux de detail ; en plus, au-dela de 90 m du bord pas de particules, au-dela de 300 m
-- rien. Hors champ, l'entite n'est pas dessinee. /fps ULTRA ou ark_suiko_fx 0 : modeles alleges, peu de particules.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local R = S.RONCES or {}
S.RONCES = R

-- ── Geometrie (Lua pur, aucune API du jeu) ─────────────────────────────────────────────────────────────────────────

local TIGE_BAS, TIGE_HAUT = { 44, 58, 32 }, { 86, 70, 98 }
local EPINE = { 58, 40, 46 }
local BOURGEON_PIED, BOURGEON_HAUT = { 112, 84, 140 }, { 206, 166, 244 }
local BOUTON_ANNEAUX, BOUTON_COTES = 6, 8
local function Add(a, b) return { a[1] + b[1], a[2] + b[2], a[3] + b[3] } end
local function Sub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function Mul(a, k) return { a[1] * k, a[2] * k, a[3] * k } end
local function Dot(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function Cross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
local function Norm(a) local l = math.sqrt(Dot(a, a)) if l < 1e-9 then return { 0, 0, 1 } end return Mul(a, 1 / l) end
local LUMIERE = Norm({ 0.35, 0.25, 0.9 })

--- Un chantier de geometrie : c.Tige() ajoute la tige suivante a c.out (sommets { x, y, z, nx, ny, nz, r, g, b }, trois
--- par triangle, lumiere douce cuite dans la couleur) et rend true quand toutes sont faites. `graine` fixe la forme,
--- `nb` le nombre de tiges, `rmax`/`hmax` l'ecart et la hauteur. Tige par tige : la prechauffe en fait une par image.
function R.Chantier(graine, nb, rmax, hmax)
    local etat = math.floor(graine) % 2147483647
    if etat <= 0 then etat = etat + 2147483646 end
    local function Alea() etat = (etat * 16807) % 2147483647 return (etat - 1) / 2147483646 end
    local out = {}
    local ch = { out = out, v = 0 }
    local function Sommet(p, n, c)
        local k = 0.5 + 0.5 * math.max(0, Dot(n, LUMIERE))
        out[#out + 1] = { p[1], p[2], p[3], n[1], n[2], n[3], c[1] * k, c[2] * k, c[3] * k }
    end
    local function Tri(a, b, c, col, dehors)
        local n = Norm(Cross(Sub(b, a), Sub(c, a)))
        if dehors and Dot(n, dehors) < 0 then n = Mul(n, -1) end
        Sommet(a, n, col) Sommet(b, n, col) Sommet(c, n, col)
    end
    local SEG, COTES = 11, 5
    function ch.Tige()
        if ch.v >= nb then return true end
        ch.v = ch.v + 1
        local v = ch.v
        local a0 = 2 * math.pi * (v - 1) / nb + (Alea() - 0.5) * 0.7
        local r = (rmax or 24) * (0.7 + Alea() * 0.45)
        local h = (hmax or 34) * (0.7 + Alea() * 0.5)
        local tw = (0.7 + Alea() * 0.9) * (Alea() < 0.5 and -1 or 1)
        local P = {}
        for i = 0, SEG do
            local t = i / SEG
            local rr = r * math.sin(t * math.pi * 0.8) + 3 * t
            local th = a0 + tw * t
            P[i] = { rr * math.cos(th), rr * math.sin(th), h * t ^ 0.85 }
        end
        local anneaux = {}
        for i = 0, SEG do
            local t = i / SEG
            local T = Norm(Sub(P[math.min(i + 1, SEG)], P[math.max(i - 1, 0)]))
            local ref = math.abs(T[3]) < 0.95 and { 0, 0, 1 } or { 1, 0, 0 }
            local N = Norm(Cross(ref, T))
            local B = Cross(T, N)
            local rad = 2.3 * (1 - t) + 0.35
            local an = {}
            for k = 0, COTES - 1 do
                local ang = 2 * math.pi * k / COTES
                local d = Add(Mul(N, math.cos(ang)), Mul(B, math.sin(ang)))
                an[k] = { Add(P[i], Mul(d, rad)), d }
            end
            anneaux[i] = an
            if i >= 1 and i < SEG and i % 2 == 0 then
                local ang = Alea() * 2 * math.pi
                local d = Add(Mul(N, math.cos(ang)), Mul(B, math.sin(ang)))
                local base = Add(P[i], Mul(d, rad * 0.8))
                local pointe = Add(base, Add(Mul(d, 3 + Alea() * 2.5), Mul(T, 1.5)))
                local c = Cross(T, d)
                local s1, s2, s3 = Add(base, Mul(T, 0.9)), Add(base, Mul(T, -0.9)), Add(base, Mul(c, 0.9))
                Tri(s1, s2, pointe, EPINE, d) Tri(s2, s3, pointe, EPINE, d) Tri(s3, s1, pointe, EPINE, d)
            end
        end
        for i = 0, SEG - 1 do
            local k1 = (i + 0.5) / SEG
            local col = { TIGE_BAS[1] + (TIGE_HAUT[1] - TIGE_BAS[1]) * k1, TIGE_BAS[2] + (TIGE_HAUT[2] - TIGE_BAS[2]) * k1,
                TIGE_BAS[3] + (TIGE_HAUT[3] - TIGE_BAS[3]) * k1 }
            for k = 0, COTES - 1 do
                local k2 = (k + 1) % COTES
                local a, b, c, d = anneaux[i][k], anneaux[i][k2], anneaux[i + 1][k], anneaux[i + 1][k2]
                Sommet(a[1], a[2], col) Sommet(c[1], c[2], col) Sommet(b[1], b[2], col)
                Sommet(b[1], b[2], col) Sommet(c[1], c[2], col) Sommet(d[1], d[2], col)
            end
        end
        -- bourgeon de glycine (supervision B1 : rond et ferme, pas une pierre taillee) : un bouton ovoide, plus large en
        -- bas et effile en haut, couche dans l'axe du bout de la tige ; normales lissees (une par sommet), teinte qui
        -- monte du pied sombre au sommet clair
        local s = 1.7 + Alea() * 1.1
        local Tb = Norm(Sub(P[SEG], P[SEG - 1]))
        local refb = math.abs(Tb[3]) < 0.95 and { 0, 0, 1 } or { 1, 0, 0 }
        local Nb = Norm(Cross(refb, Tb))
        local Bb = Cross(Tb, Nb)
        local hz = s * 1.3
        local c0 = Add(P[SEG], Mul(Tb, hz * 0.8))
        local bouton = {}
        for j = 0, BOUTON_ANNEAUX do
            local th = math.pi * j / BOUTON_ANNEAUX
            local ct, st = math.cos(th), math.sin(th)
            local rho = s * st * (0.78 - 0.24 * ct)
            local z = -ct * hz
            local k = j / BOUTON_ANNEAUX
            local col = { BOURGEON_PIED[1] + (BOURGEON_HAUT[1] - BOURGEON_PIED[1]) * k,
                BOURGEON_PIED[2] + (BOURGEON_HAUT[2] - BOURGEON_PIED[2]) * k,
                BOURGEON_PIED[3] + (BOURGEON_HAUT[3] - BOURGEON_PIED[3]) * k }
            local an = {}
            for m = 0, BOUTON_COTES - 1 do
                local ph = 2 * math.pi * m / BOUTON_COTES
                local d = Add(Mul(Nb, math.cos(ph)), Mul(Bb, math.sin(ph)))
                an[m] = { Add(c0, Add(Mul(d, rho), Mul(Tb, z))), Norm(Add(Mul(d, st), Mul(Tb, -ct * 0.85))), col }
            end
            bouton[j] = an
        end
        for j = 0, BOUTON_ANNEAUX - 1 do
            for m = 0, BOUTON_COTES - 1 do
                local m2 = (m + 1) % BOUTON_COTES
                local a, b, c, d = bouton[j][m], bouton[j][m2], bouton[j + 1][m], bouton[j + 1][m2]
                -- aux deux poles, un des deux triangles du quadrilatere est plat : on ne l'ecrit pas
                if j > 0 then Sommet(a[1], a[2], a[3]) Sommet(c[1], c[2], c[3]) Sommet(b[1], b[2], b[3]) end
                if j < BOUTON_ANNEAUX - 1 then Sommet(b[1], b[2], b[3]) Sommet(c[1], c[2], c[3]) Sommet(d[1], d[2], d[3]) end
            end
        end
        return ch.v >= nb
    end
    return ch
end

--- La geometrie entiere d'un coup (planches hors jeu, premier usage sans prechauffe)
function R.Geometrie(graine, nb, rmax, hmax)
    local ch = R.Chantier(graine, nb, rmax, hmax)
    while not ch.Tige() do end
    return ch.out
end

if not CLIENT then return end

-- ── Maillages ──────────────────────────────────────────────────────────────────────────────────────────────────────

local MAT = CreateMaterial("ark_suiko_ronce_v1", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = "1", ["$nocull"] = "1" })
local VARIANTES = {
    saisie = { 7717, 8, 28, 52 },
}
local maillages, chantiers = {}, {}
local PAS_SOMMETS = 300   -- sommets convertis par image a la prechauffe

--- Avance la construction du maillage `nom` : une tige, ou `pas` sommets convertis, ou le maillage final, par appel
--- (`pas` nil : tout d'un coup). Rend true quand le maillage est fait.
local function MaillagePas(nom, pas)
    if maillages[nom] ~= nil then return true end
    local c = chantiers[nom]
    if not c then
        local v = VARIANTES[nom]
        c = { geo = R.Chantier(v[1], v[2], v[3], v[4]), tris = {}, i = 0 }
        chantiers[nom] = c
    end
    if not c.geoFinie then
        if pas then
            c.geoFinie = c.geo.Tige()
            return false
        end
        while not c.geo.Tige() do end
        c.geoFinie = true
    end
    local g, tris = c.geo.out, c.tris
    local fin = pas and math.min(#g, c.i + pas) or #g
    for i = c.i + 1, fin do
        local s = g[i]
        tris[i] = { pos = Vector(s[1], s[2], s[3]), normal = Vector(s[4], s[5], s[6]), u = 0, v = 0,
            color = Color(math.min(255, s[7]), math.min(255, s[8]), math.min(255, s[9]), 255) }
    end
    c.i = fin
    if fin < #g then return false end
    local m = Mesh()
    m:BuildFromTriangles(tris)
    maillages[nom] = m or false
    chantiers[nom] = nil
    return true
end
local function Maillage(nom)
    if maillages[nom] == nil then MaillagePas(nom) end
    return maillages[nom] or nil
end
-- prechauffe : la saisie construite au chargement, par petites etapes (une tige ou 300 sommets par image), pas a la
-- premiere proie d'un combat
if S.FX and S.FX.Prechauffer then
    S.FX.Prechauffer(function() return MaillagePas("saisie", PAS_SOMMETS) end)
end

local M = Matrix()
local ECH = Vector(1, 1, 1)
local HAUT = Vector(0, 0, 1)
local ANG = Angle()
--- un maillage a `pos`, tourne de `yaw`, a l'echelle (sx en largeur, sz en hauteur), lumiere `lum` (0 a ~1,3)
local function Dessiner(nom, pos, yaw, sx, sz, lum)
    local m = Maillage(nom)
    if not m or sx <= 0.01 or sz <= 0.01 then return end
    M:Identity()
    M:Translate(pos)
    ANG.y = yaw
    M:Rotate(ANG)
    ECH:SetUnpacked(sx, sx, sz)
    M:Scale(ECH)
    render.SetMaterial(MAT)
    render.SetColorModulation(lum, lum, lum)
    cam.PushModelMatrix(M)
    m:Draw()
    cam.PopModelMatrix()
    render.SetColorModulation(1, 1, 1)
end

local LOIN2 = 2500 * 2500
local function Lumiere(cache, pos)
    local now = RealTime()
    if (cache.lumT or 0) > now then return cache.lum end
    cache.lumT = now + 0.25
    local l = render.ComputeLighting(pos, HAUT)
    cache.lum = math.Clamp((l.x + l.y + l.z) / 3 * 2.4 + 0.2, 0.22, 1.3)
    return cache.lum
end

-- ── La haie ────────────────────────────────────────────────────────────────────────────────────────────────────────

local FX, SOL, LOD = S.FX, S.SOL, S.LOD
local min, floor = math.min, math.floor
local Rand, Clamp = math.Rand, math.Clamp
local DOSSIER = "models/slayn/arkaia/arkaia_suiko_ronces/arkaia_suiko_haie"
local QUEL = { 0, 1, 2, 0, 1 }   -- la forme de chaque segment (les deux derniers sont retournes : rien ne se repete)
local BOUCLE_TENUE = 3            -- duree de la sequence « tenue »
local OUVRE = 0.7                 -- une arche s'ouvre ou se ferme en ce temps
local BORNE_A, BORNE_B = Vector(-460, -460, -160), Vector(460, 460, 360)
R.SOL_RAYON = 300                 -- le chantier de sol de la forme « haie » (cl_sol.lua) : arc de 380 u
R.SOL_TEMPS = { annonce = 0.4, montee = 0.9, tenue = 0, retombee = 1.2 } -- (annonce = ENT.ANNONCE)
local TERRE, FLEUR, SECHE, BRAISE = { 96, 74, 56 }, { 206, 160, 246 }, { 128, 102, 72 }, { 255, 136, 54 }
local FUMEE = { 58, 52, 50 }

local jeton = -1
local function Creer(n)
    if jeton == FrameNumber() then return nil end
    jeton = FrameNumber()
    local m = ClientsideModel(DOSSIER .. n .. ".mdl", RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    m:DrawShadow(false)
    -- tout ce que le dessin reglera, regle une fois ici : le premier dessin n'ajoute rien a la table du modele
    m:ResetSequence(m:LookupSequence("pousse"))
    m:SetPlaybackRate(0)
    m:SetCycle(0)
    m:SetSkin(0)
    m:SetLOD(-1)
    m.ArkSeq, m.ArkSkin = "pousse", 0
    return m
end

local function Etat(ent)
    local e = ent.ArkH
    if e then return e end
    if ent:GetDebut() == 0 then return nil end -- les heures ne sont pas encore arrivees
    e = { o = ent:GetPos(), debut = ent:GetDebut(), segs = ent:Segments(), m = {}, ouv = {}, sortie = {}, fait = {}, niv = 0,
        fin = ent:GetFin(), tDessin = CurTime() }
    for k = 1, ent.NB do
        e.ouv[k] = 0
        e.sortie[k] = ent:SortieSegment(k)
    end
    ent.ArkH = e
    ent:SetRenderBounds(BORNE_A, BORNE_B)
    -- le sol : la fissure violette, puis les dalles crevent avec les troncs et se recouchent pendant qu'ils finissent de
    -- monter ; la haie tient ensuite sur ses racines (pas de sol casse a dessiner pendant la tenue)
    local T = R.SOL_TEMPS
    if CurTime() < e.debut + T.annonce + T.montee + T.retombee then
        e.sol = SOL.Ouvrir{ pos = e.o, rayon = R.SOL_RAYON, forme = "haie", lacet = ent:GetLacet(), debut = e.debut,
            secousse = 1.2, teinte = { 176, 110, 255 }, temps = T }
    end
    return e
end
R.Etat = Etat

local PERCE, FLEURS, CHUTE = {}, {}, {}
for k = 1, 5 do PERCE[k], FLEURS[k], CHUTE[k] = "perce" .. k, "fleurs" .. k, "chute" .. k end

--- vrai une seule fois, si l'heure vient de passer (un retardataire ne rejoue pas les temps forts)
local function Passe(e, nom, now, heure)
    if e.fait[nom] or now < heure then return false end
    e.fait[nom] = true
    return now < heure + 0.6
end

local P = Vector()
local function Emetteur(e)
    if not e.em then e.em = ParticleEmitter(e.o, false) end
    return e.em
end

--- la terre que crevent les ronces d'un segment
local function Percee(e, sk, n)
    local em = Emetteur(e)
    for _ = 1, n do
        P:SetUnpacked(sk[1] + Rand(-50, 50), sk[2] + Rand(-50, 50), sk[3] + Rand(2, 20))
        FX.Volute(em, P, TERRE, Rand(40, 70), Rand(1, 1.8), 110)
    end
end

--- les fleurs s'ouvrent au sommet des ronces
local function Floraison(e, sk, n)
    local em = Emetteur(e)
    for i = 1, n do
        P:SetUnpacked(sk[1] + Rand(-55, 55), sk[2] + Rand(-40, 40), sk[3] + Rand(110, 175))
        FX.Petale(em, P, i % 3 == 0 and FX.T.CLAIR or FLEUR, Rand(-40, 40), Rand(-40, 40), Rand(10, 60), -90, Rand(1.2, 2.2), Rand(5, 8))
    end
end

--- la haie seche et tombe : poussiere et petales fanes
local function Chute(e, sk, n)
    local em = Emetteur(e)
    for i = 1, n do
        P:SetUnpacked(sk[1] + Rand(-60, 60), sk[2] + Rand(-40, 40), sk[3] + Rand(10, 150))
        if i % 2 == 0 then FX.Volute(em, P, SECHE, Rand(50, 90), Rand(1.2, 2), 80)
        else FX.Petale(em, P, SECHE, Rand(-30, 30), Rand(-30, 30), Rand(-10, 20), -160, Rand(1, 1.8), Rand(4, 7)) end
    end
end

--- le Katon l'a prise : braises et fumee
local function Brule(e, sk, n)
    local em = Emetteur(e)
    for i = 1, n do
        P:SetUnpacked(sk[1] + Rand(-60, 60), sk[2] + Rand(-40, 40), sk[3] + Rand(20, 170))
        if i % 3 == 0 then FX.Volute(em, P, FUMEE, Rand(60, 110), Rand(1.5, 2.5), 90)
        else FX.Eclat(em, P, BRAISE, Rand(6, 12), Rand(0.6, 1.4)) end
    end
end

function R.Penser(ent)
    local e = Etat(ent)
    if not e then return end
    local now = CurTime()
    local fin = ent:GetFin()
    e.fin = fin
    e.brulee = ent:GetBrulee()
    e.petit = LOD.Petit()
    e.niv = LOD.Niveau(EyePos(), e.o, 300)
    local fini = fin + ent.EFFONDRE
    if now < fini then
        for k = 1, ent.NB do
            if not IsValid(e.m[k]) then
                e.m[k] = Creer(QUEL[k])
                break
            end
        end
    end
    local proche = e.niv >= 2
    local plein = e.niv == 3 and not e.petit
    local segs = e.segs
    for k = 1, ent.NB do
        local t0 = e.sortie[k]
        if Passe(e, PERCE[k], now, t0) and fin > t0 and proche then Percee(e, segs[k], plein and 5 or 2) end
        if Passe(e, FLEURS[k], now, t0 + 0.9) and fin > t0 + 0.9 and proche then Floraison(e, segs[k], plein and 9 or 3) end
        if Passe(e, CHUTE[k], now, fin + 0.25) and proche then Chute(e, segs[k], plein and 8 or 3) end
    end
    if e.brulee and not e.fait.brule then
        e.fait.brule = true
        if proche then for k = 1, ent.NB do Brule(e, segs[k], plein and 10 or 4) end end
    end
    if e.em and now > fini - 0.1 then
        e.em:Finish()
        e.em = nil
    end
end

local POS, ANG = Vector(), Angle()
local function Anime(m, seq, cycle, sk, petit)
    if m.ArkSeq ~= seq then
        m.ArkSeq = seq
        m:ResetSequence(m:LookupSequence(seq))
        m:SetPlaybackRate(0)
    end
    m:SetCycle(cycle)
    POS:SetUnpacked(sk[1], sk[2], sk[3])
    ANG.p, ANG.y, ANG.r = 0, sk[4], 0
    m:SetPos(POS)
    m:SetAngles(ANG)
    m:InvalidateBoneCache()
    m:SetupBones()
    m:SetLOD(petit and 1 or -1)
    m:DrawModel()
end

--- ce que joue le segment k a l'heure `now` (sequence, cycle) ; nil : rien a dessiner. ouv = son ouverture (0 a 1).
function R.Pose(ent, e, k, now, ouv)
    local t0, fin = e.sortie[k], e.fin
    if now < t0 then return nil end
    if now >= fin then
        if now >= fin + ent.EFFONDRE then return nil end
        return "effondre", min(0.999, (now - fin) / ent.EFFONDRE)
    end
    if now < t0 + ent.POUSSE then return "pousse", (now - t0) / ent.POUSSE end
    if ouv > 0 then return "ouvre", min(0.999, ouv) end
    return "tenue", ((now - t0 - ent.POUSSE) / BOUCLE_TENUE) % 1
end

function R.Dessiner(ent)
    local e = ent.ArkH
    if not e or e.niv == 0 then return end
    local now = CurTime()
    local dt = Clamp(now - e.tDessin, 0, 0.1)
    e.tDessin = now
    local bits = ent:GetOuvertes()
    local skin = (e.brulee or now >= e.fin) and 1 or 0
    for k = 1, ent.NB do
        local ouvert = now < e.fin and floor(bits / 2 ^ (k - 1)) % 2 == 1
        e.ouv[k] = Clamp(e.ouv[k] + (ouvert and dt or -dt) / OUVRE, 0, 1)
        local m = e.m[k]
        if IsValid(m) then
            local seq, cycle = R.Pose(ent, e, k, now, e.ouv[k])
            if seq then
                if m.ArkSkin ~= skin then
                    m.ArkSkin = skin
                    m:SetSkin(skin)
                end
                Anime(m, seq, cycle, e.segs[k], e.petit)
            end
        end
    end
end

function R.Finir(ent)
    local e = ent.ArkH
    if not e then return end
    for k = 1, ent.NB do
        if IsValid(e.m[k]) then e.m[k]:Remove() end
    end
    if e.em then e.em:Finish() e.em = nil end
    if e.sol then SOL.Fermer(e.sol) end
    ent.ArkH = nil
end

-- ── La saisie ──────────────────────────────────────────────────────────────────────────────────────────────────────

local saisies = {}
local CROISSANCE, FANAISON = 0.18, 0.35

if ARK_FX and ARK_FX.Presets then
    -- la proie : le monde perd ses couleurs et vire au violet, une courte secousse
    ARK_FX.Presets["suiko_saisie"] = { fadeIn = 0.05, hold = 0.5, fadeOut = 0.6, courbe = ARK_FX.COUP,
        couleur = { brightness = -0.02, contrast = 1.06, colour = 0.7, addr = 0.03, addb = 0.05 },
        secousse = { amplitude = 0.9, frequence = 14 } }
end

-- bords violets de l'ecran de la proie, tant qu'elle est clouee (heures de debut et de fin)
local bords = { t0 = 0, fin = 0 }
R.bords = bords

function R.Saisie(proie, pos, entrave)
    local now = CurTime()
    if proie == LocalPlayer() then
        bords.t0, bords.fin = now, now + math.max(entrave, 0.3)
        if ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal("suiko_saisie", 1) end
    end
    if EyePos():DistToSqr(pos) > LOIN2 then return end
    saisies[#saisies + 1] = { proie = proie, pos = Vector(pos), t0 = now, fin = now + math.max(entrave, CROISSANCE + 0.1),
        yaw = math.random(0, 359) }
    if S.FX and S.FX.EclatRonces then S.FX.EclatRonces(pos) end
end

-- douze bandes par bord, de plus en plus claires vers le centre (aucun materiau, aucune allocation)
local BANDES, FONDU = 12, 0.4
hook.Add("HUDPaint", "ArkSuiko_RoncesBords", function()
    local now = CurTime()
    if now >= bords.fin + FONDU then return end
    local k = now < bords.fin and math.min(1, (now - bords.t0) / 0.08) or 1 - (now - bords.fin) / FONDU
    if k <= 0 then return end
    local w, h = ScrW(), ScrH()
    local e = math.floor(h * 0.16 / BANDES + 0.5)
    for i = 0, BANDES - 1 do
        local a = 150 * k * (1 - i / BANDES) ^ 2
        surface.SetDrawColor(120, 40, 190, a)
        local d = i * e
        surface.DrawRect(d, d, w - 2 * d, e)
        surface.DrawRect(d, h - d - e, w - 2 * d, e)
        surface.DrawRect(d, d + e, e, h - 2 * d - 2 * e)
        surface.DrawRect(w - d - e, d + e, e, h - 2 * d - 2 * e)
    end
end)

local ANCRE = Vector()
hook.Add("PostDrawOpaqueRenderables", "ArkSuiko_Ronces", function(profondeur, ciel, ciel3d)
    if not saisies[1] or profondeur or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local now = CurTime()
    for i = #saisies, 1, -1 do
        local s = saisies[i]
        if now >= s.fin + FANAISON then
            table.remove(saisies, i)
        else
            if IsValid(s.proie) then ANCRE:Set(s.proie:GetPos()) else ANCRE:Set(s.pos) end
            local t = now - s.t0
            local sx, sz
            if t < CROISSANCE then
                local k = t / CROISSANCE
                sz = 1.25 * k * (2 - k)
                sx = 0.6 + 0.5 * k
            elseif now < s.fin then
                local p = math.sin((t - CROISSANCE) * 9) * 0.03
                sz, sx = 1.25 - math.min(0.15, (t - CROISSANCE) * 0.6) + p, 1.1 - p
            else
                local k = 1 - (now - s.fin) / FANAISON
                sz, sx = 1.1 * k * k, 1.1 * (0.6 + 0.4 * k)
                ANCRE.z = ANCRE.z - (1 - k) * 12
            end
            Dessiner("saisie", ANCRE, s.yaw + t * 25, sx, sz, Lumiere(s, ANCRE))
        end
    end
end)

-- ── Prechauffe (cl_fx, une etape par image) : chaque forme de segment creee puis dessinee une fois sous un plan de coupe
-- (donc invisible), puis retiree ; puis la forme du sol. Le premier lancer ne gele pas. ────────────────────────────────
if FX and FX.Prechauffer then
    local n, essai, nes = 0, nil, 0
    FX.Prechauffer(function()
        if n > 2 then return true end
        if not IsValid(essai) then
            nes = nes + 1
            essai = Creer(n)
            -- (modele absent, ou deux creations dans la meme image : trois essais, puis on passe)
            if not IsValid(essai) and nes >= 3 then n, nes = n + 1, 0 end
            return false
        end
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(HAUT, 1e7)
        essai:SetPos(EyePos())
        essai:DrawModel()
        render.PopCustomClipPlane()
        render.EnableClipping(av)
        essai:Remove()
        essai, n, nes = nil, n + 1, 0
        return false
    end)
    FX.Prechauffer(function() return SOL.Preparer("haie") end)
end

