-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/dagues/cl_dagues.lua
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

-- LES DAGUES MAUDITES, RENDU. Tout se lit sur l'arme (variables reseau) : les deux dagues en main ou au bout de leur
-- chaine (Danse des chaines, Capture maudite), la chaine en maillons noirs parcourue d'energie violette, les traînees,
-- les symboles des lames qui s'allument avec la Malediction, l'aura violette et noire, l'etreinte maudite de la cible
-- capturee, le cercle et la fumee de l'Execution spectrale et la disparition du lanceur. Les effets ponctuels (sang,
-- eclats, fumee) arrivent du serveur (ArkDagues_Fx). Aucun effet plein ecran : tout est dans le monde.
-- Les dagues en vol, la chaine et l'etreinte se dessinent aussi quand le porteur est hors champ (regle Chastiefol n° 1).
if not CLIENT then return end

local DG = ARK_DAGUES
local Num = DG.Num
local CurTime, FrameNumber, IsValid = CurTime, FrameNumber, IsValid
local sin, cos, min, max, floor, abs, sqrt = math.sin, math.cos, math.min, math.max, math.floor, math.abs, math.sqrt
local Clamp, rad, PI = math.Clamp, math.rad, math.pi

-- ── materiaux (textures d'effet livrees sans VMT : CreateMaterial, regle Rita n° 1) ─────────────────────────────
local MAT_RUNES = CreateMaterial("ArkDagues_Runes2", "UnlitGeneric", {
    ["$basetexture"] = DG.MAT .. "dague_runes", ["$additive"] = "1", ["$model"] = "1", ["$nocull"] = "1" })
local MAT_MAILLON = CreateMaterial("ArkDagues_Maillon2", "UnlitGeneric", {
    ["$basetexture"] = DG.MAT .. "fx_maillon", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$nocull"] = "1" })
local MAT_TRAINEE = CreateMaterial("ArkDagues_Trainee2", "UnlitGeneric", {
    ["$basetexture"] = DG.MAT .. "fx_trainee", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$nocull"] = "1" })
local MAT_CERCLE = CreateMaterial("ArkDagues_Cercle2", "UnlitGeneric", {
    ["$basetexture"] = DG.MAT .. "fx_cercle", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$nocull"] = "1" })
local MAT_LUEUR = Material("sprites/light_glow02_add")
local FUMEES = {}
for i = 1, 9 do FUMEES[i] = "particle/smokesprites_000" .. i end
local ETINCELLE = "effects/spark"
local ECLATS = { "effects/fleck_cement1", "effects/fleck_cement2" }

local VIOLET = Color(170, 70, 255)
local VIOLET_SOMBRE = Color(70, 20, 110)

-- ── la prise en main (os de la main -> dague), calee au banc ───────────────────────────────────────────────────
-- [1] = main droite (1re dague), [2] = main gauche. Modele : lame = +X, plat dans XY, origine au milieu de la poignee.
DG.PRISE = DG.PRISE or {
    { os = "ValveBiped.Bip01_R_Hand", pos = Vector(3.4, -1.3, -0.3), ang = Angle(0, 0, 90), pivot = Angle(0, -90, 0) },
    { os = "ValveBiped.Bip01_L_Hand", pos = Vector(3.4, -1.3, 0.3), ang = Angle(0, 0, -90), pivot = Angle(0, -90, 0) },
}
local RING_X, TIP_X, MID_X = -4.8, 15.6, 7.0
-- centre du tournoiement de la Capture = le poignet droit du geste `arkaia_atelier_dagues_tournoie_cote` (atelier,
-- 29/11 : (avant 4, droite 14, haut 37,5) dans le repere du corps) ; le cercle de la dague frole le sol. Main au lacher
-- du geste `..._lancer_cote` : (avant 16, droite 11, haut 46).
local SPIN_HAUT, SPIN_DROITE, SPIN_AVANT = 37.5, 14, 4

-- ── les porteurs suivis ────────────────────────────────────────────────────────────────────────────────────────
local rigs = {}
DG.Rigs = rigs

local function NouveauRig(ply)
    local r = { mdl = {}, main = {}, pose = {}, hist = {}, hi = { 0, 0 }, vu = -10, prochainePart = 0, flash = 0,
        capDernier = Vector(), capDir = Vector(1, 0, 0), capVu = false, debut3 = 0, os = {}, modele = "",
        tourD = -1, tour = 0, solT = -10, solPos = Vector() }
    for i = 1, 2 do
        local m = ClientsideModel(DG.MODELE, RENDERGROUP_OPAQUE)
        if IsValid(m) then m:SetNoDraw(true) end
        r.mdl[i] = m
        r.main[i] = { pos = Vector(), ang = Angle(), ok = false }
        r.pose[i] = { pos = Vector(), dir = Vector(1, 0, 0), roll = 0, libre = false, cache = false }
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

timer.Create("ArkDagues_Rigs", 0.2, 0, function()
    for ply, r in pairs(rigs) do
        if not IsValid(ply) or not DG.Arme(ply) then Liberer(ply, r) end
    end
    -- 18/12 (relais, meme regle que le Kirin) : l'equipage ne se cree qu'a moins de 5500 u de l'oeil (le dessin coupe
    -- a 5000 u : marge pour la minuterie a 0,2 s) ou pendant une Capture, dessinee a toute distance. Avant, chaque client
    -- creait les deux modeles et les historiques de tout porteur de la map. De pres : identique.
    local oeil = EyePos()
    for _, ply in ipairs(player.GetAll()) do
        if not rigs[ply] then
            local w = DG.Arme(ply)
            if w and (w:CaptureEnCours() or ply:GetPos():DistToSqr(oeil) < 5500 * 5500) then rigs[ply] = NouveauRig(ply) end
        end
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

-- repere du porteur (a plat) : O pieds, C torse, F avant, L gauche
local O, C, F, L = Vector(), Vector(), Vector(), Vector()
local function Repere(ply)
    O:Set(ply:GetPos())
    local y = rad(ply:EyeAngles().y)
    F.x, F.y, F.z = cos(y), sin(y), 0
    L.x, L.y, L.z = -sin(y), cos(y), 0
    C.x, C.y, C.z = O.x, O.y, O.z + 44
end

-- la dague dans la main i, prise sur l'os (seulement quand le porteur vient d'etre dessine : os a jour)
local function PoseMains(ply, r)
    local mdl = ply:GetModel()
    if r.modele ~= mdl then
        r.modele = mdl
        for i = 1, 2 do r.os[i] = ply:LookupBone(DG.PRISE[i].os) or -1 end
    end
    for i = 1, 2 do
        local m = r.os[i] >= 0 and ply:GetBoneMatrix(r.os[i])
        local M = r.main[i]
        if m then
            local P = DG.PRISE[i]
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

-- ── poses des dagues libres (au bout de la chaine) ────────────────────────────────────────────────────────────────
local tmp, tmp2, orbite = Vector(), Vector(), Vector()
local function Dir(out, x, y, z)
    local l = sqrt(x * x + y * y + z * z)
    if l < 1e-6 then return end
    out.x, out.y, out.z = x / l, y / l, z / l
end

-- point de projection du coup 3 (et de depart du coup 4) pour la dague i
local function Cible3(out, i)
    local s = (i == 1) and -14 or 14
    out.x, out.y, out.z = C.x + F.x * 300 + L.x * s, C.y + F.y * 300 + L.y * s, C.z - 8
    return out
end

local function PoseCoup(r, w, now, i, P)
    local k, debut = w:GetCoup(), w:GetCoupDebut()
    if k < 1 or debut <= 0 then return false end
    if k == 3 then r.debut3 = debut end
    local cad = DG.Cadence()
    local coup = DG.COUPS[k]
    if not coup then return false end
    local t = (now - debut) / cad
    if t < 0 then return false end
    local main = Main(r, i)
    if k <= 2 then
        if i ~= k then return false end
        local s = t / coup.duree
        if s >= 1 then return false end
        local sg = (k == 1) and 1 or -1
        local th = rad(sg * (-110 + 220 * Clamp((s - 0.05) / 0.70, 0, 1)))
        local b = Lisse(0, 0.16, s) * (1 - Lisse(0.80, 1, s))
        local R = coup.portee * 0.88
        local ct, st = cos(th), sin(th)
        orbite.x = C.x + (F.x * ct + L.x * st) * R
        orbite.y = C.y + (F.y * ct + L.y * st) * R
        orbite.z = C.z + 6 + sin(s * PI) * 10
        Lerp3(P.pos, main, orbite, b)
        -- lame vers l'exterieur, un peu inclinee dans le sens du tour
        Dir(P.dir, (F.x * ct + L.x * st) - sg * (F.x * st - L.x * ct) * 0.35,
            (F.y * ct + L.y * st) - sg * (F.y * st - L.y * ct) * 0.35, -0.05)
        P.roll = now * 900 * sg
        return true
    elseif k == 3 then
        local tgt = Cible3(tmp2, i)
        if t < 0.25 then
            local phi = t / 0.25 * PI * 4 * ((i == 1) and 1 or -1)
            local rr = 24 * min(1, t / 0.06)
            P.pos.x = main.x + (F.x * cos(phi)) * rr
            P.pos.y = main.y + (F.y * cos(phi)) * rr
            P.pos.z = main.z + sin(phi) * rr
            Dir(P.dir, F.x * cos(phi), F.y * cos(phi), sin(phi))
            P.roll = 0
            return true
        end
        local e = Lisse(0.25, 0.38, t)
        if t < coup.duree then
            Lerp3(P.pos, main, tgt, e ^ 0.7)
            P.pos.z = P.pos.z + sin(now * 9 + i) * 1.5 * e
            P.dir:Set(F)
            P.roll = now * 1200
            return true
        end
        local u = (t - coup.duree) / 0.18
        if u >= 1 then return false end
        Lerp3(P.pos, tgt, main, Lisse(0, 1, u))
        P.dir:Set(F)
        return true
    elseif k == 4 then
        local tgt = Cible3(tmp2, i)
        -- les dagues etaient-elles encore dehors (coup 3 juste avant) ? sinon elles fouettent d'abord vers l'avant
        local dehors = (debut - r.debut3) / cad <= DG.COUPS[3].duree + 0.18
        if t < 0.30 then
            local e = (t / 0.30) ^ 2
            if dehors then
                Lerp3(P.pos, tgt, main, e)
            else
                local a = Lisse(0, 0.12, t)
                Lerp3(tmp, main, tgt, a)
                Lerp3(P.pos, tmp, main, Clamp((t - 0.12) / 0.18, 0, 1) ^ 2)
            end
            P.dir:Set(F)
            P.roll = -now * 1500
            return true
        end
        return false
    end
    return false
end

local function PoseCapture(r, w, now, P)
    local d = w:GetCapDebut()
    if d <= 0 then return false end
    local main = Main(r, 1)
    local fin = w:GetCapFin()
    if fin >= d then
        -- revenue : un court retour vers la main depuis la derniere place vue
        local u = (now - fin) / 0.18
        if u >= 1 or not r.capVu then r.capVu = false return false end
        Lerp3(P.pos, r.capDernier, main, Lisse(0, 1, u))
        P.dir:Set(r.capDir)
        P.roll = 0
        return true
    end
    local T = DG.Tech(DG.CAP)
    local lance, acc, rate = w:GetCapLance(), w:GetCapAccroche(), w:GetCapRate()
    if acc <= 0 and rate <= 0 and now < lance then
        -- TOURNOIEMENT A COTE DU PORTEUR (retour de Noroi le 29/11 : « pas en l'air mais sur le cote » ; l'ancienne
        -- spirale tournait au-dessus de la main) : cercle vertical a droite du corps, dans le plan avant/haut, un tour
        -- par DG.TOUR, la dague passe en bas en raclant le sol (t = 0 : en bas, puis vers l'avant). Il s'ouvre depuis
        -- la main en 0,15 s ; une fois le lacher connu (CapLance avance par le relacher), les 0,2 dernieres secondes
        -- la ramenent devant la hanche, d'ou elle part (sv_dagues, depart du vol).
        local t = now - d
        local th = t / DG.TOUR * PI * 2
        local st, ct = sin(th), cos(th)
        local R = SPIN_HAUT - 4
        orbite.x = O.x + F.x * (SPIN_AVANT + st * R) - L.x * SPIN_DROITE
        orbite.y = O.y + F.y * (SPIN_AVANT + st * R) - L.y * SPIN_DROITE
        orbite.z = O.z + SPIN_HAUT - ct * R
        Lerp3(P.pos, main, orbite, Lisse(0, 0.15, t))
        local lacheConnu = lance < d + Num(T, "vise_max", 3) - 0.05
        if lacheConnu and now > lance - 0.2 then
            -- un peu devant la main du lancer de cote au lacher (16, 11, 46)
            tmp2.x, tmp2.y, tmp2.z = O.x + F.x * 24 - L.x * 11, O.y + F.y * 24 - L.y * 11, O.z + 46
            Lerp3(P.pos, P.pos, tmp2, Lisse(lance - 0.2, lance, now))
        end
        -- lame dans l'axe du rayon (pointe vers l'exterieur du cercle)
        Dir(P.dir, F.x * st, F.y * st, -ct)
        P.roll = 0
    elseif acc > 0 then
        local e = w:GetCapCible()
        local cd = w:GetCapDir()
        if IsValid(e) then
            local c = e:WorldSpaceCenter()
            P.pos.x, P.pos.y, P.pos.z = c.x - cd.x * 5, c.y - cd.y * 5, c.z - cd.z * 5
        else
            P.pos:Set(w:GetCapBout())
        end
        P.dir:Set(cd)
        P.roll = 0
    elseif rate > 0 then
        local rap = w:GetCapRappel()
        if rap > rate then
            local u = Clamp((now - rap) / Num(T, "rappel_duree", 0.35), 0, 1)
            local b = w:GetCapBout()
            Lerp3(P.pos, b, main, u ^ 1.6)
            Dir(P.dir, b.x - main.x, b.y - main.y, b.z - main.z)
            P.roll = now * 1400
        else
            P.pos:Set(w:GetCapBout())
            P.dir:Set(w:GetCapDir())
            P.roll = 0
        end
    else
        local dep, dir = w:GetCapDepart(), w:GetCapDir()
        local s = min(w:GetCapVitesse() * max(now - lance, 0), Num(T, "portee", 1300) + 40)
        P.pos.x, P.pos.y, P.pos.z = dep.x + dir.x * s, dep.y + dir.y * s, dep.z + dir.z * s
        P.dir:Set(dir)
        P.roll = now * 1440
    end
    r.capDernier:Set(P.pos)
    r.capDir:Set(P.dir)
    r.capVu = true
    return true
end

-- ── l'Execution vue par les clients : concentration, disparition, retour ────────────────────────────────────────
local function EtatExecution(w, now)
    local d = w:GetExeDebut()
    if d <= 0 or w:GetExeEchec() >= d or now >= w:GetExeFin() then return nil end
    local T = DG.Tech(DG.EXE)
    local conc = Num(T, "concentration", 0.75)
    local tp = w:GetExeTp()
    if tp > d then return "apres", now - tp end
    if now < d + conc then return "concentre", (now - d) / conc end
    -- disparu jusqu'a la teleportation (filet : 1,5 s au plus si le serveur tarde)
    if now < d + conc + Num(T, "disparition", 0.2) + 1.5 then return "disparu", 0 end
    return nil
end

-- ── la chaine : maillons noirs alternes sur deux plans + un filet d'energie violette qui la parcourt ─────────────
local cA, cB, cD, cS1, cS2, cP = Vector(), Vector(), Vector(), Vector(), Vector(), Vector()
local HAUT = Vector(0, 0, 1)
-- plancher de la chaine (z) : une chaine molle vers une dague plantee repose sur le sol au lieu de le traverser
-- (au banc le 29/11, son milieu passait sous le sol et disparaissait) ; nil = pas de plancher
local chaineSol = nil
local function PointChaine(out, a, b, t, mou, vib, now)
    local env = 4 * t * (1 - t)
    out.x = a.x + (b.x - a.x) * t
    out.y = a.y + (b.y - a.y) * t
    out.z = a.z + (b.z - a.z) * t - mou * env + vib * sin(t * 37 + now * 60) * env
    if chaineSol and out.z < chaineSol then out.z = chaineSol end
end

local colFil = Color(150, 50, 235, 150)
local colBande = Color(160, 60, 255, 190)
local colLueur = Color(150, 60, 255, 60)
local function Sommet(p, u, v, r, g, b, a)
    mesh.Position(p) mesh.Color(r, g, b, a) mesh.TexCoord(0, u, v) mesh.AdvanceVertex()
end

local function DessinerChaine(a, b, mou, vib, now, alpha, energie)
    local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
    local len = sqrt(dx * dx + dy * dy + dz * dz)
    if len < 2 then return end
    -- maillons plus petits que l'anneau du pommeau (2,5 u) : 1,25 u de pas, plus longs seulement au-dela de 300 u
    local pas = max(1.25, len / 240)
    local n = Clamp(floor(len / pas), 2, 240)
    if n <= 0 then return end
    render.SetMaterial(MAT_MAILLON)
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 0, n - 1 do
        PointChaine(cA, a, b, i / n, mou, vib, now)
        PointChaine(cB, a, b, (i + 1) / n, mou, vib, now)
        cD.x, cD.y, cD.z = cB.x - cA.x, cB.y - cA.y, cB.z - cA.z
        local l = cD:Length()
        if l > 1e-4 then cD:Mul(1 / l) else cD:Set(F) end
        -- deux plans : horizontal (D x haut) et vertical (D x horizontal), produits vectoriels faits a la main
        cS1.x, cS1.y, cS1.z = cD.y, -cD.x, 0
        local ls = sqrt(cS1.x * cS1.x + cS1.y * cS1.y)
        if ls < 1e-3 then cS1:Set(L) else cS1.x, cS1.y = cS1.x / ls, cS1.y / ls end
        if i % 2 == 1 then
            cS2.x = cD.y * cS1.z - cD.z * cS1.y
            cS2.y = cD.z * cS1.x - cD.x * cS1.z
            cS2.z = cD.x * cS1.y - cD.y * cS1.x
            cS1:Set(cS2)
        end
        local h, wl = l * 0.68, 0.5
        cP.x, cP.y, cP.z = (cA.x + cB.x) * 0.5, (cA.y + cB.y) * 0.5, (cA.z + cB.z) * 0.5
        -- energie qui court le long de la chaine : les maillons s'eclairent de violet a son passage
        local pulse = energie and Clamp(sin(i * 0.35 - now * 14) * 1.4 - 0.4, 0, 1) or 0
        local cr, cg, cb = 120 + 110 * pulse, 110 + 20 * pulse, 130 + 120 * pulse
        local al = 255 * alpha
        tmp.x, tmp.y, tmp.z = cP.x - cD.x * h - cS1.x * wl, cP.y - cD.y * h - cS1.y * wl, cP.z - cD.z * h - cS1.z * wl
        Sommet(tmp, 0, 0, cr, cg, cb, al)
        tmp.x, tmp.y, tmp.z = cP.x + cD.x * h - cS1.x * wl, cP.y + cD.y * h - cS1.y * wl, cP.z + cD.z * h - cS1.z * wl
        Sommet(tmp, 1, 0, cr, cg, cb, al)
        tmp.x, tmp.y, tmp.z = cP.x + cD.x * h + cS1.x * wl, cP.y + cD.y * h + cS1.y * wl, cP.z + cD.z * h + cS1.z * wl
        Sommet(tmp, 1, 1, cr, cg, cb, al)
        tmp.x, tmp.y, tmp.z = cP.x - cD.x * h + cS1.x * wl, cP.y - cD.y * h + cS1.y * wl, cP.z - cD.z * h + cS1.z * wl
        Sommet(tmp, 0, 1, cr, cg, cb, al)
    end
    mesh.End()
    -- le filet d'energie maudite (ruban additif tourne vers la camera)
    local seg = Clamp(floor(len / 24), 2, 40)
    if seg <= 0 then return end
    local ia = (energie and 1 or 0.55) * alpha
    render.SetMaterial(MAT_TRAINEE)
    render.StartBeam(seg + 1)
    for i = 0, seg do
        local t = i / seg
        PointChaine(cA, a, b, t, mou, vib, now)
        local f = 0.6 + 0.4 * sin(t * 18 - now * 10)
        colFil.a = 150 * ia * f
        render.AddBeam(cA, 3.2 * f, t * len / 60 - now * 2.5, colFil)
    end
    render.EndBeam()
end

-- ── trainees violettes de la lame en mouvement ──────────────────────────────────────────────────────────────────
local liste = {}
local function Echantillonner(r, i, P, now)
    local h = r.hist[i]
    local k = r.hi[i] % #h + 1
    r.hi[i] = k
    local e = h[k]
    e.a.x, e.a.y, e.a.z = P.pos.x + P.dir.x * MID_X, P.pos.y + P.dir.y * MID_X, P.pos.z + P.dir.z * MID_X
    e.b.x, e.b.y, e.b.z = P.pos.x + P.dir.x * TIP_X, P.pos.y + P.dir.y * TIP_X, P.pos.z + P.dir.z * TIP_X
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
        Sommet(a.a, 0, 0, 160, 60, 255, 230 * fa)
        Sommet(a.b, 0, 1, 210, 150, 255, 255 * fa)
        Sommet(b.b, 1, 1, 210, 150, 255, 255 * fb)
        Sommet(b.a, 1, 0, 160, 60, 255, 230 * fb)
    end
    mesh.End()
end

-- ── une dague dessinee : modele, symboles lumineux (Malediction), lueur ─────────────────────────────────────────
local angDague = Angle()
local oeilDessin = Vector()
local function DessinerDague(r, i, P, eclat)
    local m = r.mdl[i]
    if not IsValid(m) then return end
    if P.libre then
        angDague:Set(P.dir:Angle())
        if P.roll ~= 0 then angDague:RotateAroundAxis(P.dir, P.roll % 360) end
    else
        angDague:Set(r.main[i].ang)
    end
    m:SetPos(P.pos)
    m:SetAngles(angDague)
    m:InvalidateBoneCache()
    m:DrawModel()
    if eclat > 0.02 then
        render.MaterialOverride(MAT_RUNES)
        render.SetColorModulation(0.75, 0.32, 1)
        render.SetBlend(Clamp(eclat, 0, 1))
        m:DrawModel()
        -- Malediction haute (ou technique en cours) : une 2e passe additive, les symboles flamboient (retour de Noroi le
        -- 29/11 : l'ecart 0 % / 100 % ne se voyait pas assez)
        if eclat > 0.6 then
            render.SetColorModulation(0.85, 0.45, 1)
            render.SetBlend(Clamp((eclat - 0.6) * 1.6, 0, 1))
            m:DrawModel()
        end
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
        render.MaterialOverride(nil)
    end
    -- la lueur violette autour de la lame : seulement en usage (coup, technique) ou avec la Malediction. Sur un sprite
    -- ADDITIF l'alpha de la couleur est ignore : on dose par la couleur (au banc le 29/11, la lame restait toute violette
    -- a Malediction 0 %)
    local lu = Clamp((eclat - 0.2) / 0.8, 0, 1) * 0.55
    if lu > 0.01 then
        render.SetMaterial(MAT_LUEUR)
        tmp.x, tmp.y, tmp.z = P.pos.x + P.dir.x * MID_X, P.pos.y + P.dir.y * MID_X, P.pos.z + P.dir.z * MID_X
        -- la lueur avancee vers l'oeil : posee au milieu de la lame, son plan recoupait la lame en profondeur (une
        -- ligne nette a mi-lame, vue au banc le 29/11)
        local ex, ey, ez = oeilDessin.x - tmp.x, oeilDessin.y - tmp.y, oeilDessin.z - tmp.z
        local el = sqrt(ex * ex + ey * ey + ez * ez)
        if el > 1 then tmp.x, tmp.y, tmp.z = tmp.x + ex / el * 9, tmp.y + ey / el * 9, tmp.z + ez / el * 9 end
        colLueur.r, colLueur.g, colLueur.b, colLueur.a = 150 * lu, 60 * lu, 255 * lu, 255
        render.DrawSprite(tmp, 16 + 16 * eclat, 16 + 16 * eclat, colLueur)
    end
end

-- ── l'etreinte maudite autour de la cible capturee ─────────────────────────────────────────────────────────────
local function Disque(centre, nrm, rayon, ang, col)
    local a1 = nrm:Angle():Right()
    local a2 = nrm:Cross(a1)
    local c, s = cos(ang), sin(ang)
    local ux, uy, uz = a1.x * c + a2.x * s, a1.y * c + a2.y * s, a1.z * c + a2.z * s
    local vx, vy, vz = a2.x * c - a1.x * s, a2.y * c - a1.y * s, a2.z * c - a1.z * s
    render.SetMaterial(MAT_CERCLE)
    mesh.Begin(MATERIAL_QUADS, 1)
    tmp.x, tmp.y, tmp.z = centre.x - ux * rayon - vx * rayon, centre.y - uy * rayon - vy * rayon, centre.z - uz * rayon - vz * rayon
    Sommet(tmp, 0, 0, col.r, col.g, col.b, col.a)
    tmp.x, tmp.y, tmp.z = centre.x + ux * rayon - vx * rayon, centre.y + uy * rayon - vy * rayon, centre.z + uz * rayon - vz * rayon
    Sommet(tmp, 1, 0, col.r, col.g, col.b, col.a)
    tmp.x, tmp.y, tmp.z = centre.x + ux * rayon + vx * rayon, centre.y + uy * rayon + vy * rayon, centre.z + uz * rayon + vz * rayon
    Sommet(tmp, 1, 1, col.r, col.g, col.b, col.a)
    tmp.x, tmp.y, tmp.z = centre.x - ux * rayon + vx * rayon, centre.y - uy * rayon + vy * rayon, centre.z - uz * rayon + vz * rayon
    Sommet(tmp, 0, 1, col.r, col.g, col.b, col.a)
    mesh.End()
end

local colDisque = Color(255, 255, 255, 255)
local function DessinerEtreinte(e, now, f)
    if not IsValid(e) then return end
    local p = e:GetPos()
    local hz = e:OBBMaxs().z
    local ray = max(e:OBBMaxs().x - e:OBBMins().x, 24) * 0.75 + 8
    colDisque.r, colDisque.g, colDisque.b, colDisque.a = 170, 70, 255, 200 * f
    tmp2.x, tmp2.y, tmp2.z = p.x, p.y, p.z + 3
    Disque(tmp2, HAUT, ray * 1.5, now * 2.5, colDisque)
    -- trois bandes d'energie qui s'enroulent autour du corps et le serrent
    render.SetMaterial(MAT_TRAINEE)
    for b = 0, 2 do
        render.StartBeam(19)
        for j = 0, 18 do
            local t = j / 18
            local th = t * PI * 3 + now * 7 + b * 2.094
            local rr = ray * (1 - 0.25 * f) * (0.75 + 0.25 * sin(now * 5 + b))
            tmp.x, tmp.y, tmp.z = p.x + cos(th) * rr, p.y + sin(th) * rr, p.z + 6 + t * hz * 0.95
            colBande.a = 190 * f * sin(t * PI)
            render.AddBeam(tmp, 3.5, t * 2 - now * 3, colBande)
        end
        render.EndBeam()
    end
end

-- ── particules : fumee noire et violette autour des lames, et effets ponctuels ──────────────────────────────────
local function Emetteur(r, pos)
    if not r.em then r.em = ParticleEmitter(pos, false) end
    r.em:SetPos(pos)
    return r.em
end

local function Fumee(em, pos, vel, taille, vie, sombre, alpha)
    local p = em:Add(FUMEES[math.random(#FUMEES)], pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(alpha or 120)
    p:SetEndAlpha(0)
    p:SetStartSize(taille * 0.45)
    p:SetEndSize(taille)
    p:SetRoll(math.Rand(0, 360))
    p:SetRollDelta(math.Rand(-1.5, 1.5))
    p:SetAirResistance(60)
    if sombre then p:SetColor(26, 8, 38) else p:SetColor(120, 40, 190) end
end

local function Etincelle(em, pos, vel, vie, taille)
    local p = em:Add(ETINCELLE, pos)
    if not p then return end
    p:SetVelocity(vel)
    p:SetDieTime(vie)
    p:SetStartAlpha(255)
    p:SetEndAlpha(0)
    p:SetStartSize(taille or 1.6)
    p:SetEndSize(0)
    p:SetStartLength(taille and taille * 4 or 6)
    p:SetEndLength(0)
    p:SetGravity(Vector(0, 0, -300))
    p:SetAirResistance(40)
    p:SetColor(190, 110, 255)
end

local function Sang(pos, dir, n)
    local ed = EffectData()
    ed:SetOrigin(pos)
    ed:SetNormal(dir)
    ed:SetScale(n or 1)
    util.Effect("BloodImpact", ed, true, true)
end

-- le chakra bu par les lames (vol de chakra, retour de Noroi le 29/11) : quelques filets violets aspires du point touche
-- vers le porteur (`dir` va toujours du porteur vers la cible)
local function Aspiration(em, pos, dir)
    for _ = 1, 4 do
        local p = em:Add("sprites/light_glow02_add", pos + VectorRand() * 6)
        if p then
            p:SetVelocity(-dir * math.Rand(120, 200) + VectorRand() * 25 + Vector(0, 0, 15))
            p:SetDieTime(math.Rand(0.35, 0.5))
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(5, 8))
            p:SetEndSize(1)
            p:SetAirResistance(30)
            p:SetColor(140, 50, 255)
        end
    end
end

local function VolActif(cle)
    return Num(DG.Cfg() or {}, cle, 0) > 0
end

net.Receive("ArkDagues_Fx", function()
    local genre = net.ReadUInt(4)
    local pos = net.ReadVector()
    local dir = net.ReadNormal()
    local ent = net.ReadEntity()
    local em = ParticleEmitter(pos, false)
    if not em then return end
    if genre == 1 or genre == 4 or genre == 2 then
        -- chair transpercee : sang et eclats violets qui jaillissent du point touche
        Sang(pos, dir, genre == 2 and 2 or 1)
        for _ = 1, (genre == 4 and 12 or 8) do
            Etincelle(em, pos, (dir * math.Rand(80, 220) + VectorRand() * 120), math.Rand(0.2, 0.45), 1.4)
        end
        if genre ~= 1 then
            for _ = 1, 4 do Fumee(em, pos, VectorRand() * 25, 18, 0.7, true, 110) end
        end
        if IsValid(ent) and ent:IsPlayer() and VolActif(genre == 2 and "malediction_vol_technique" or "malediction_vol_coup") then
            Aspiration(em, pos, dir)
        end
    elseif genre == 3 or genre == 10 then
        -- la dague se plante (ou s'arrache au rappel)
        for _ = 1, 10 do Etincelle(em, pos, (-dir * 120 + VectorRand() * 90), math.Rand(0.15, 0.35), 1.1) end
        for _ = 1, 3 do Fumee(em, pos, VectorRand() * 20 + Vector(0, 0, 10), 14, 0.6, false, 70) end
    elseif genre == 5 then
        Sang(pos, dir, 2)
        for _ = 1, 22 do Etincelle(em, pos, (dir * math.Rand(150, 380) + VectorRand() * 160), math.Rand(0.25, 0.55), 1.8) end
        for _ = 1, 12 do Fumee(em, pos, dir * 120 + VectorRand() * 40, 28, 0.9, true, 130) end
        if IsValid(ent) and ent:IsPlayer() and VolActif("malediction_vol_technique") then Aspiration(em, pos, dir) end
    elseif genre == 6 or genre == 8 then
        -- fumee de la disparition (Execution) / dissipation d'un echec : noire, coeur violet. Plus epaisse depuis le
        -- retour de Noroi (29/11 : « un peu plus de fumee lors de la 2e technique ») : 20 -> 44 nuages, plus grands
        -- et plus longs ; elle reste a la place quittee pendant la frappe dans le dos
        local n = (genre == 8) and 8 or 44
        for k = 1, n do
            local v = VectorRand() v.z = math.abs(v.z) * 0.6
            Fumee(em, pos + VectorRand() * 22 - Vector(0, 0, 18), v * math.Rand(40, 130), math.Rand(36, 62),
                genre == 8 and math.Rand(0.8, 1.3) or math.Rand(1.3, 2.2), k % 3 ~= 0, 175)
        end
        for _ = 1, 14 do Etincelle(em, pos, VectorRand() * 170, math.Rand(0.2, 0.5), 1.3) end
    elseif genre == 7 then
        -- reapparition dans le dos : un anneau de fumee qui roule au ras du sol et s'ecarte, plus fourni (11 -> 22)
        -- mais bas : il ne cache pas les trois coups qui suivent (banc 29/11)
        for k = 1, 22 do
            local th = k / 22 * PI * 2 + math.Rand(-0.15, 0.15)
            local v = Vector(cos(th), sin(th), 0)
            Fumee(em, pos - Vector(0, 0, 34) + v * math.Rand(6, 18), v * math.Rand(90, 170) + Vector(0, 0, math.Rand(5, 25)),
                math.Rand(26, 40), math.Rand(0.7, 1.1), k % 3 ~= 0, 150)
        end
        for _ = 1, 6 do
            Fumee(em, pos + VectorRand() * 8 - Vector(0, 0, 10), VectorRand() * 40 + Vector(0, 0, 30), math.Rand(20, 30),
                math.Rand(0.5, 0.7), true, 120)
        end
        for _ = 1, 10 do Etincelle(em, pos, VectorRand() * 160, math.Rand(0.2, 0.5), 1.3) end
    elseif genre == 9 then
        Sang(pos, HAUT, 1)
        for _ = 1, 6 do Fumee(em, pos, VectorRand() * 30, 20, 0.6, true, 120) end
    end
    em:Finish()
end)

-- ── la disparition du lanceur (Execution) ─────────────────────────────────────────────────────────────────────
hook.Add("PrePlayerDraw", "ArkDagues_Disparition", function(ply)
    local r = rigs[ply]
    if r and r.disparu then return true end
end)

-- ── le dessin ──────────────────────────────────────────────────────────────────────────────────────────────────
hook.Add("PostPlayerDraw", "ArkDagues_Mains", function(ply)
    local r = rigs[ply]
    if not r then return end
    local f = FrameNumber()
    if r.vu == f then return end
    r.vu = f
    PoseMains(ply, r)
end)

-- l'etat de chaque porteur, une fois par image (avant les dessins : la disparition se lit dans PrePlayerDraw)
hook.Add("Think", "ArkDagues_Etat", function()
    local now = CurTime()
    for ply, r in pairs(rigs) do
        local w = IsValid(ply) and DG.Arme(ply)
        r.w = w
        r.disparu = false
        r.exe, r.exeT = nil, nil
        if w then
            local e, t = EtatExecution(w, now)
            r.exe, r.exeT = e, t
            r.disparu = e == "disparu"
        end
    end
end)

local ringA, ringB = Vector(), Vector()
local function Anneau(out, P)
    out.x, out.y, out.z = P.pos.x + P.dir.x * RING_X, P.pos.y + P.dir.y * RING_X, P.pos.z + P.dir.z * RING_X
    return out
end

local function DessinerPorteur(ply, r, now, oeil)
    local w = r.w
    -- retiree (rangee) entre le Think et le dessin de la meme image : sa table est deja videe (banc 29/11)
    if not (w and IsValid(w) and w.GetCapDebut) then return end
    Repere(ply)
    if O:DistToSqr(oeil) > 5000 * 5000 and not w:CaptureEnCours() then return end
    local f = FrameNumber()
    local mesure = r.mesure ~= f
    r.mesure = f
    local mainsFraiches = r.vu >= f - 1
    local mal = DG.Malediction(ply)

    -- poses : dague 1 = Capture, sinon Danse ; dague 2 = Danse ; sinon en main
    for i = 1, 2 do
        local P = r.pose[i]
        local libre = (i == 1 and PoseCapture(r, w, now, P)) or PoseCoup(r, w, now, i, P)
        P.libre = libre and true or false
        if not P.libre then
            local M = r.main[i]
            P.cache = not (mainsFraiches and M.ok)
            if not P.cache then
                P.pos:Set(M.pos)
                P.dir:Set(M.ang:Forward())
                P.roll = 0
            end
        else
            P.cache = false
        end
    end

    -- eclat des symboles : la Malediction, un sursaut a chaque coup, plein pendant les techniques
    local k, debut = w:GetCoup(), w:GetCoupDebut()
    local sursaut = Clamp(1 - (now - debut) / 0.5, 0, 1) * 0.5
    local tech = (w:CaptureEnCours() or r.exe ~= nil) and 0.6 or 0
    local eclat = Clamp(0.12 + 0.75 * mal + sursaut + tech, 0, 1.2)

    if r.disparu then return end

    -- les dagues
    for i = 1, 2 do
        local P = r.pose[i]
        if not P.cache then
            if mesure then
                if P.libre then Echantillonner(r, i, P, now) end
            end
            DessinerDague(r, i, P, eclat)
            if P.libre then DessinerTrainee(r, i, now) end
        end
    end

    -- la chaine
    local P1, P2 = r.pose[1], r.pose[2]
    local capture = w:CaptureEnCours()
    local acc, rate = w:GetCapAccroche(), w:GetCapRate()
    if P1.libre and P2.libre then
        DessinerChaine(Main(r, 1), Anneau(ringA, P1), 4, 0, now, 1, true)
        DessinerChaine(Main(r, 2), Anneau(ringB, P2), 4, 0, now, 1, true)
    elseif P1.libre or P2.libre then
        local libre = P1.libre and P1 or P2
        local tenue = P1.libre and P2 or P1
        local a = tenue.cache and Main(r, P1.libre and 2 or 1) or Anneau(ringA, tenue)
        -- la Capture : la chaine part de la main DROITE, celle qui fait tourner, lance et tire la dague (gestes de cote de
        -- l'atelier) ; depuis la 2e dague (main gauche, devant la poitrine) elle traversait le corps (banc 29/11)
        if capture and P1.libre and mainsFraiches and r.main[1].ok then a = r.main[1].pos end
        local b = Anneau(ringB, libre)
        local dist = a:Distance(b)
        local mou, vib = 3, 0
        if capture and P1.libre then
            if acc > 0 then mou, vib = 0, 1.2
            elseif rate > 0 and w:GetCapRappel() < rate then
                -- plantee : la chaine pend et se couche sur le sol, a la hauteur de la dague (plantee a ~6 u du sol)
                mou = min(dist * 0.12, 90)
                chaineSol = w:GetCapBout().z - 3
            elseif now < w:GetCapLance() then mou = 2
            else mou = min(dist * 0.03, 22) end
        end
        DessinerChaine(a, b, mou, vib, now, 1, capture or k >= 3)
        chaineSol = nil
    elseif not P1.cache and not P2.cache then
        -- les deux en main : la chaine pend entre les deux anneaux
        local a, b = Anneau(ringA, P1), Anneau(ringB, P2)
        DessinerChaine(a, b, 4 + a:Distance(b) * 0.25, 0, now, 1, mal > 0.5)
    end

    -- la dague qui tournoie racle le sol a chaque tour (au bas du cercle) : eclats violets et lueur au sol (retour de
    -- Noroi le 29/11 : « des eclats violets au sol avant de lancer la dague »)
    if capture and DG.EnVisee(w, now) then
        local d = w:GetCapDebut()
        if r.tourD ~= d then r.tourD, r.tour = d, 0 end
        local tour = floor((now - d) / DG.TOUR)
        if tour > r.tour and mesure then
            r.tour = tour
            r.solT = now
            local sp = r.solPos
            sp.x, sp.y, sp.z = O.x + F.x * SPIN_AVANT - L.x * SPIN_DROITE, O.y + F.y * SPIN_AVANT - L.y * SPIN_DROITE, O.z + 1.5
            local em = Emetteur(r, sp)
            if em then
                for _ = 1, 12 do
                    Etincelle(em, sp + HAUT * 2, F * math.Rand(60, 200) + VectorRand() * 70 + HAUT * math.Rand(60, 160),
                        math.Rand(0.2, 0.45), 1.3)
                end
                -- les etincelles sont ADDITIVES : invisibles sur la neige en plein jour (banc 29/11). Des eclats
                -- translucides violets (fleck HL2) qui sautent, retombent et rebondissent se voient sur tout sol clair
                for _ = 1, 9 do
                    local p = em:Add(ECLATS[math.random(#ECLATS)], sp + HAUT * 2)
                    if p then
                        p:SetVelocity(F * math.Rand(30, 150) + VectorRand() * 55 + HAUT * math.Rand(90, 190))
                        p:SetDieTime(math.Rand(0.5, 0.9))
                        p:SetStartAlpha(255)
                        p:SetEndAlpha(0)
                        local tl = math.Rand(1.3, 2.6)
                        p:SetStartSize(tl)
                        p:SetEndSize(tl)
                        p:SetRoll(math.Rand(0, 360))
                        p:SetRollDelta(math.Rand(-9, 9))
                        p:SetGravity(Vector(0, 0, -520))
                        p:SetCollide(true)
                        p:SetBounce(0.3)
                        p:SetColor(120, 40, 200)
                    end
                end
                for k = 1, 4 do
                    local v = VectorRand() v.z = 0
                    Fumee(em, sp + HAUT * 3, v * 45 + F * 25 + HAUT * 8, math.Rand(14, 20), 0.55, k % 2 == 0, 130)
                end
            end
        end
    end
    if now - r.solT < 0.35 then
        local u = (now - r.solT) / 0.35
        colDisque.r, colDisque.g, colDisque.b, colDisque.a = 170, 70, 255, 230 * (1 - u)
        Disque(r.solPos, HAUT, 8 + 14 * u, now * 4, colDisque)
    end

    -- l'etreinte de la cible capturee (et un instant apres l'arrivee)
    if capture and acc > 0 then
        DessinerEtreinte(w:GetCapCible(), now, 1)
    elseif acc > 0 and w:GetCapFin() >= acc and now < w:GetCapFin() + 0.4 then
        DessinerEtreinte(w:GetCapCible(), now, 1 - (now - w:GetCapFin()) / 0.4)
    end

    -- la concentration de l'Execution : cercle maudit au sol, fumee qui monte
    if r.exe == "concentre" then
        local t = r.exeT or 0
        colDisque.r, colDisque.g, colDisque.b, colDisque.a = 170, 70, 255, 220 * Lisse(0, 0.3, t)
        tmp2.x, tmp2.y, tmp2.z = O.x, O.y, O.z + 2
        Disque(tmp2, HAUT, 30 + 34 * Lisse(0, 1, t), -now * 3, colDisque)
    end

    -- l'aura : fumee noire et violette, etincelles, plus dense avec la Malediction et pendant les coups
    if mesure and now >= r.prochainePart then
        local actif = sursaut > 0 or tech > 0
        local cadence = 3 + 10 * mal + (actif and 14 or 0)
        if r.exe == "concentre" then cadence = 70 end
        r.prochainePart = now + 1 / cadence
        local em = Emetteur(r, C)
        for i = 1, 2 do
            local P = r.pose[i]
            if not P.cache and em then
                local s = math.Rand(0.15, 1)
                tmp.x, tmp.y, tmp.z = P.pos.x + P.dir.x * TIP_X * s, P.pos.y + P.dir.y * TIP_X * s, P.pos.z + P.dir.z * TIP_X * s
                Fumee(em, tmp, VectorRand() * 8 + Vector(0, 0, 14), 7 + 5 * mal, 0.7, math.random() < 0.6, 70 + 60 * mal)
                if math.random() < 0.35 + 0.5 * mal then Etincelle(em, tmp, VectorRand() * 30, 0.35, 0.9) end
            end
        end
        if r.exe == "concentre" and em then
            -- concentration : la fumee tourne autour du porteur et monte en colonne (plus epaisse depuis le retour de
            -- Noroi, 29/11 : cadence 40 -> 70, nuages plus grands, colonne au centre)
            local th = math.Rand(0, PI * 2)
            local t = r.exeT or 0
            tmp.x, tmp.y, tmp.z = O.x + cos(th) * 30, O.y + sin(th) * 30, O.z + 4
            Fumee(em, tmp, Vector(-sin(th) * 45, cos(th) * 45, 60), math.Rand(26, 40), 1.3, math.random() < 0.65, 160)
            if math.random() < 0.5 then
                tmp.x, tmp.y, tmp.z = O.x + math.Rand(-10, 10), O.y + math.Rand(-10, 10), O.z + 10 + 40 * t
                Fumee(em, tmp, Vector(math.Rand(-15, 15), math.Rand(-15, 15), 70), math.Rand(30, 46), 1.1, true, 120 + 60 * t)
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkDagues_Dessin", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU then return end
    if not next(rigs) then return end
    local now, oeil = CurTime(), EyePos()
    oeilDessin:Set(oeil)
    for ply, r in pairs(rigs) do
        if IsValid(ply) then DessinerPorteur(ply, r, now, oeil) end
    end
end)

-- ── a l'ecran du porteur : la Danse des chaines, la Malediction, la dague plantee ───────────────────────────────
local COL_FOND, COL_VIDE, COL_PLEIN = Color(10, 8, 14, 190), Color(64, 52, 76, 220), Color(196, 120, 255)
local COL_TEXTE, COL_ALERTE = Color(240, 232, 250, 235), Color(205, 150, 255, 245)

-- la cible que l'aide a la visee de la Capture prendrait (meme regle que DG.CibleVisee du serveur : le corps le plus
-- proche du centre du viseur dans le cone, a vue), relue 10 fois par seconde pendant le tournoiement
local viseCible, viseProchaine = nil, 0
local viseTr = { mask = MASK_SOLID_BRUSHONLY }
local function CibleVisee(lp, portee, cone)
    local oeil, dir = lp:EyePos(), lp:GetAimVector()
    local best, bestScore = nil, math.cos(math.rad(cone))
    for _, e in ipairs(ents.FindInSphere(oeil, portee)) do
        -- 18/12 : jamais un joueur invisible, comme DG.CibleVisee du serveur (ARK_IsPlayerInvisible)
        if e ~= lp and ((e:IsPlayer() and e:Alive() and not (ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(e)))
            or (e:IsNPC() and e:Health() > 0)) then
            local c = e:WorldSpaceCenter()
            local d = c - oeil
            local l = d:Length()
            local sc = l > 1 and dir:Dot(d / l) or 0
            if sc > bestScore then
                viseTr.start, viseTr.endpos = oeil, c
                if not util.TraceLine(viseTr).Hit then best, bestScore = e, sc end
            end
        end
    end
    return best
end
hook.Add("HUDPaint", "ArkDagues_Ecran", function()
    local lp = LocalPlayer()
    local w = IsValid(lp) and DG.Arme(lp)
    if not w then return end
    local now = CurTime()
    local k = w:GetCoup()
    local coup = DG.COUPS[k]
    local actif = coup and now <= w:GetCoupDebut() + coup.duree * DG.Cadence() + DG.RESET
    local s = math.max(1, math.floor(ScrH() / 1080 * 14))
    local ecart = math.floor(s * 0.45)
    local larg = 4 * s + 3 * ecart
    local x0, y0 = math.floor(ScrW() / 2 - larg / 2), math.floor(ScrH() * 0.80)
    for j = 1, 4 do
        local x = x0 + (j - 1) * (s + ecart)
        surface.SetDrawColor(COL_FOND) surface.DrawRect(x - 1, y0 - 1, s + 2, s + 2)
        surface.SetDrawColor((actif and j <= k) and COL_PLEIN or COL_VIDE)
        surface.DrawRect(x, y0, s, s)
    end
    -- la Malediction : une fine jauge sous les carres
    local mal = DG.Malediction(lp)
    local jy = y0 + s + 3
    surface.SetDrawColor(COL_FOND) surface.DrawRect(x0 - 1, jy - 1, larg + 2, 4)
    surface.SetDrawColor(COL_PLEIN) surface.DrawRect(x0, jy, math.floor(larg * mal), 2)
    local texte = actif and coup.nom or string.format("Malediction %d %%", math.floor(mal * 100 + 0.5))
    draw.SimpleText(texte, "ArkUI_Small", ScrW() / 2, jy + 6, COL_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    if w:DaguePlantee() then
        draw.SimpleText("Dague plantee : clic droit ou E pour la rappeler", "ArkUI_Small", ScrW() / 2, jy + 6 + s + 4,
            COL_ALERTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    -- la Capture tournoie : le temps de visee qui reste, et la cible que l'aide a la visee accrochera
    if DG.EnVisee(w, now) then
        local T = DG.Tech(DG.CAP)
        local vm = math.max(Num(T, "vise_max", 3), 0.1)
        local reste = math.Clamp(1 - (now - w:GetCapDebut()) / vm, 0, 1)
        local by = jy + 6 + s + 4
        draw.SimpleText("Relachez le clic droit pour lancer", "ArkUI_Small", ScrW() / 2, by, COL_ALERTE, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_TOP)
        local gy = by + s + 6
        surface.SetDrawColor(COL_FOND) surface.DrawRect(x0 - 1, gy - 1, larg + 2, 4)
        surface.SetDrawColor(COL_PLEIN) surface.DrawRect(x0, gy, math.floor(larg * reste), 2)
        if now >= viseProchaine then
            viseProchaine = now + 0.1
            viseCible = CibleVisee(lp, Num(T, "portee", 1300), Num(T, "visee_cone", 8))
        end
        if IsValid(viseCible) then
            local sp = viseCible:WorldSpaceCenter():ToScreen()
            if sp.visible then
                local a, b = math.floor(s * 1.4), math.floor(s * 0.6)
                surface.SetDrawColor(COL_PLEIN)
                for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
                    local cx, cy = sp.x + c[1] * a, sp.y + c[2] * a
                    surface.DrawRect(math.min(cx, cx - c[1] * b), cy - 1, b, 2)
                    surface.DrawRect(cx - 1, math.min(cy, cy - c[2] * b), 2, b)
                end
            end
        end
    end
end)

-- LE RELACHER DU CLIC DE LA CAPTURE. Les techniques partent sur le clic droit lu ici (input.IsMouseDown, comme
-- cl_combat_hud.lua), pas sur IN_ATTACK2 que plusieurs blocages retirent : le relacher se lit pareil et part une fois
-- par Capture. Le serveur decide du reste (tournoiement minimum, au plus tard vise_max).
local lacheD = -1
hook.Add("Think", "ArkDagues_Lacher", function()
    local lp = LocalPlayer()
    local w = IsValid(lp) and DG.Arme(lp)
    if not w then return end
    local d = w:GetCapDebut()
    if d == lacheD or not DG.EnVisee(w) or input.IsMouseDown(MOUSE_RIGHT) then return end
    lacheD = d
    net.Start("ArkDagues_Lacher")
    net.SendToServer()
end)

