-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sorts/d.lua
-- Futon D (24/11/2026) « Balles du vide », DA de YUNO : 3 GROSSES LAMES tout droit (serveur = p6b), corps blanc-creme plein + bord vert.
local S = ARK_FUTON_YU
local D = {}
S.SORTS.d = D
D.duree = 2.9
D.retard = 0.05
D.suivre = 1.0                -- 09/12 : le depart suit le lanceur jusqu'a la 3e lame (TIRS[3].d)
local V = 1450
local RC, TH, WL, HL = 85, 1.2, 50, 16
local R_ZONE = 170
local TIRS = {
    { d = 0.40, ro = -0.5 },     -- revers presque horizontal
    { d = 0.70, ro = 0.85 },     -- diagonale descendante
    { d = 1.00, ro = -1.05 },    -- diagonale montante
}
D.TIRS = TIRS
local Z = Vector(0, 0, 1)
-- 08/12 soir (FPS en guerre, relais : D alloue 21 a 37 Ko par dessin chez les joueurs) : options des appels, centres des arcs et
-- couleurs RECYCLES (lus tout de suite par Arc, Y.Brin, Y.Lame, Y.Lueur, Y.Losange, qui ne les gardent pas) ; main et repere de la
-- lame calcules composante par composante, dans le meme ordre qu'avant (Dir n'est plus calcule deux fois par tir). Meme image.
local OPT = {}
local function Op(cle)
    local t = OPT[cle]
    if not t then t = {} OPT[cle] = t end
    return t
end
local VC, VD = Vector(), Vector()
local REFL_D = { -1, 7, 18, 30 }
local LUEUR_D, ECLAT_D, BLANC_D = { 235, 255, 245 }, { 190, 250, 222 }, { 255, 255, 252 }
local ENR_E1 = Vector(1, 0, 0)
local ENR_E2 = { [0] = Vector(0, 1, 0.22 * (0 * 2 - 1)), [1] = Vector(0, 1, 0.22 * (1 * 2 - 1)) }

local function MainFixe(dep, cap)
    local f, r = cap:Forward(), cap:Right()
    return Vector(dep.x + f.x * 30 + r.x * 10 + Z.x * 58, dep.y + f.y * 30 + r.y * 10 + Z.y * 58, dep.z + f.z * 30 + r.z * 10 + Z.z * 58)
end
D.MainFixe = MainFixe

local function Cible(e, k)
    return k == 1 and e:GetC1() or (k == 2 and e:GetC2() or e:GetC3())
end
-- 09/12 : le depart suit le lanceur (D.suivre) ; une lame partie garde la main d'ou elle est sortie (serveur et client)
local function Dir(e, k, age)
    local H
    if age and age >= 0 then
        local mt = e.ArkMainTir
        if not mt then mt = {} e.ArkMainTir = mt end
        H = mt[k]
        if not H then H = MainFixe(e:GetDepart(), e:GetCap()) mt[k] = H end
    else
        H = MainFixe(e:GetDepart(), e:GetCap())
    end
    local d = Cible(e, k) - H
    d:Normalize()
    return H, d
end

-- ================================================================== SERVEUR
if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function GesteLanceur(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    local ACTS = { ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE }
    -- p6b (Toshi sur p6 : « NAN SA DOIT PARITRE TOUT DROIT C PAS 1 CHAQUN ») : AUCUNE visee. Les 3 lames partent TOUT DROIT devant le
    -- lanceur, dans la direction ou il regarde, l'une apres l'autre sur la meme ligne, en descendant doucement : celle qui ne touche
    -- personne eclate au SOL a ~650 u devant.
    function D.Preparer(e, p)
        local c = S.PointVise(p, 650) + Angle(0, p:EyeAngles().y, 0):Right() * 10   -- 08/12 : au viseur, 650 u au plus
        c = Vector(c.x, c.y, S.Sol(c) + 24)
        e:SetC1(c) e:SetC2(c) e:SetC3(c)
        e.Etat = { {}, {}, {} }
        for k, T in ipairs(TIRS) do
            timer.Simple(0.05 + T.d - 0.12, function() if IsValid(p) then GesteLanceur(p, ACTS[k], 0.5) end end)
            timer.Simple(0.05 + T.d, function() S.Son(e, "s_whoosh.wav", 85, 96 + 8 * k, 0.9) end)
        end
    end

    local function Eclat(e, k, pos, F)
        local st = e.Etat[k]
        st.fini = true
        S.Evt("d_eclat", e, k, pos, F, R_ZONE)
        S.Son(e, "s_impact.wav", 90, 100, 1)
        S.Son(e, "s_kunai_hit.wav", 85, 92 + 6 * k, 0.9)
        for _, b in ipairs(S.Victimes(e:GetLanceur())) do
            local v = b:WorldSpaceCenter() - pos
            local dh = Vector(v.x, v.y, 0)
            if dh:Length() < R_ZONE + 20 and math.abs(v.z) < 140 then
                -- k4 (Toshi : « sa doit pas repoussee » ; « eclate sur la personne ») : AUCUNE vitesse donnee ; le vent s'enroule sur elle
                S.Evt("d_touche", e, 10 + k, b:GetPos(), F, 0)
                S.Coup(e, b, "d_lame")                                      -- Arkaia : degats (une lame = un tiers)
                -- 06/12 soir (Slayn : « jet + impact cote victime ») : coup recu sur le vrai modele (wOS), sinon le sursaut GMod
                local MN = ARK_MUDRAS_NV2
                if not (MN and MN.GesteWos and MN.GesteWos(b, "arkaia_m_beaten_upfront_head")) and ACT_FLINCH_PHYSICS then S.Geste(b, ACT_FLINCH_PHYSICS, 0.35) end
                hook.Run("ArkErm_Debug", string.format("futon_yu d lame %d touche %s", k, b:Nick()))
            end
        end
    end

    function D.Penser(e, t)
        for k, T in ipairs(TIRS) do
            local st = e.Etat[k]
            local age = t - T.d
            if age >= 0 and not st.fini then
                local H, F = Dir(e, k, age)
                local dist = (Cible(e, k) - H):Length()
                local av = 20 + V * age
                local O = H + F * av
                local prev = st.prev or H
                st.prev = O
                -- 1. adversaire sur le trajet (segment prev -> O)
                -- en composantes : aucun Vector par victime (06/12, dechets serveur point G)
                local px, py, pz = prev.x, prev.y, prev.z
                local sx, sy, sz = O.x - px, O.y - py, O.z - pz
                local ls2 = sx * sx + sy * sy + sz * sz
                for _, b in ipairs(S.Victimes(e:GetLanceur())) do
                    local c = b:WorldSpaceCenter()
                    local cx, cy, cz = c.x - px, c.y - py, c.z - pz
                    local u = ls2 > 0 and math.Clamp((cx * sx + cy * sy + cz * sz) / ls2, 0, 1) or 0
                    local dx, dy, dz = sx * u - cx, sy * u - cy, sz * u - cz
                    if dx * dx + dy * dy + dz * dz < 48 * 48 then Eclat(e, k, c - F * 14, F) break end
                end
                -- 2. sol ou point vise atteint
                if not st.fini then
                    local sol = S.Sol(O)
                    if O.z <= sol + 16 or av >= dist or age > 0.9 then
                        Eclat(e, k, Vector(O.x, O.y, math.max(O.z, sol + 30)), F)
                    end
                end
            end
        end
    end
    return
end

-- ================================================================== CLIENT (k4 : vent DOUX, blanc dominant, lame en brins + reflets blancs)
local Y = S.Y
local HLY, PIQ = 18, 0.30
local L = S.Lisse
local cos, sin, min, max, pi = math.cos, math.sin, math.min, math.max, math.pi

local function Geom(e, k, age, H, F)                 -- H, F : Dir(e, k) deja calcule par l'appelant (sinon calcule ici)
    if not H then H, F = Dir(e, k, age) end
    local nai = L(0, 0.09, age)
    local kk = 0.40 + 0.60 * nai
    local Rr = F:Cross(Z)
    if Rr:LengthSqr() < 1e-4 then Rr = Vector(1, 0, 0) end
    Rr:Normalize()
    local U = Rr:Cross(F)
    U:Normalize()
    local cr, sr = cos(TIRS[k].ro), sin(TIRS[k].ro)
    local Rw, Uw = Vector(Rr.x * cr + U.x * sr, Rr.y * cr + U.y * sr, Rr.z * cr + U.z * sr), Vector(U.x * cr - Rr.x * sr, U.y * cr - Rr.y * sr, U.z * cr - Rr.z * sr)
    if Uw.z < 0 then Uw = -Uw Rw = -Rw end
    local cp, sp = cos(PIQ), sin(PIQ)
    local sv = 20 + V * age
    return Vector(H.x + F.x * sv, H.y + F.y * sv, H.z + F.z * sv), F, Rw, Uw, RC * kk, TH * (0.35 + 0.65 * nai), kk, Vector(F.x * cp + Uw.x * sp, F.y * cp + Uw.y * sp, F.z * cp + Uw.z * sp), Vector(Uw.x * cp - F.x * sp, Uw.y * cp - F.y * sp, Uw.z * cp - F.z * sp)
end

-- ruban doux en arc : tete a l'angle h, queue en arriere de « span » ; extremites fondues
local function Arc(c, e1, e2, axe, r0, r1, h, span, w, cam, o)
    if span < 0.05 then return end
    local pts = S.PtsListe("sorts/d:140")
    for i = 0, 24 do
        local u = i / 24
        local an = h - span * (1 - u)
        local r = r0 + (r1 - r0) * u
        local ca, sa = cos(an) * r, sin(an) * r
        S.Pt(pts, c.x + e1.x * ca + e2.x * sa, c.y + e1.y * ca + e2.y * sa, c.z + e1.z * ca + e2.z * sa,
            w * min(1, span / 1.2) * max(sin(pi * u ^ 1.4), 0) ^ 0.7, L(0, 0.35, u) * L(1, 0.88, u), axe.x, axe.y, axe.z)
    end
    Y.Brin(pts, cam, o)
end

local function Charge(e, t, dep, F, R, cam, g)
    if t > 0.64 or t < 0 then return end
    local a = L(0, 0.14, t) * (1 - L(0.40, 0.62, t))
    if a <= 0.01 then return end
    local C = Vector(dep.x + Z.x * 46 + R.x * 4, dep.y + Z.y * 46 + R.y * 4, dep.z + Z.z * 46 + R.z * 4)
    local ser = 1 - 0.28 * L(0.1, 0.38, t) + 1.0 * L(0.4, 0.62, t)
    for k = 1, 5 do
        local inc = (k - 3) * 0.36
        local c1, s1, s2 = cos(inc), sin(inc) * 0.8, sin(inc * 1.7) * 0.4
        local ax = Vector(Z.x * c1 + R.x * s1 + F.x * s2, Z.y * c1 + R.y * s1 + F.y * s2, Z.z * c1 + R.z * s1 + F.z * s2)
        ax:Normalize()
        local e1 = F:Cross(ax)
        e1:Normalize()
        local e2 = ax:Cross(e1)
        local r = (32 + 7 * k) * ser
        VC:SetUnpacked(C.x + Z.x * ((k - 3) * 9), C.y + Z.y * ((k - 3) * 9), C.z + Z.z * ((k - 3) * 9))
        local OP = Op("d:charge") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.vert, OP.encre, OP.tex = a * (k % 2 == 0 and 0.55 or 0.9), t * 2, 0.9, 0.7, 8, 1, k % 2 == 1 and 1, k % 2 == 1 and "yu_ruban" or nil
        Arc(VC, e1, e2, ax, r * 1.2, r * 0.95, 2.1 * k + 4.5 * t + 24 * t * t, 3.0 * L(0, 0.24, t), 6 + 2.5 * (k % 2), cam,
            OP)
    end
end

-- coup de vent qui suit le bras : nappe douce + 2 brins
local function Coup(H, F, Rw, Uw, age, cam)
    if age < -0.05 or age > 0.32 then return end
    local p = L(-0.05, 0.08, age)
    local a = 1 - L(0.08, 0.32, age)
    local ou = L(0.04, 0.32, age)
    local c = VC
    c:SetUnpacked(H.x - F.x * 38, H.y - F.y * 38, H.z - F.z * 38)
    local OP = Op("d:coup1") OP.a, OP.ou, OP.reflet, OP.halo, OP.vert, OP.encre, OP.tex = a * 0.8, age * 2, 1, 0.7, 1, 1, "yu_ruban"
    Arc(c, F, Rw, Uw, 56, 64 + 34 * ou, -1.9 + 3.5 * p, 2.7 * p, 13 * (1 - 0.3 * ou), cam, OP)
    VD:SetUnpacked(c.x + Uw.x * 5, c.y + Uw.y * 5, c.z + Uw.z * 5)
    local OP = Op("d:coup2") OP.a, OP.ou, OP.reflet, OP.vert = a * 0.6, age * 2, 0.8, 1
    Arc(VD, F, Rw, Uw, 44, 52 + 30 * ou, -2.2 + 3.5 * p, 2.3 * p, 7, cam, OP)
    VD:SetUnpacked(c.x - Uw.x * 4, c.y - Uw.y * 4, c.z - Uw.z * 4)
    local OP = Op("d:coup3") OP.a, OP.ou, OP.reflet, OP.vert = a * 0.7, age * 4, 0.8, 1
    Arc(VD, F, Rw, Uw, 70, 78 + 36 * ou, -1.7 + 3.4 * p, 2.0 * p, 4, cam, OP)
end

-- brins qui composent la lame : arcs emboites, ondulants. dis = dispersion (eclat), a0 = alpha
local function BrinsLame(O, Fp, Rw, Up, Rc, th, age, a0, dis, g, cam)
    for i = 1, 7 do
        local d = (i == 1) and -3 or 3 + 8.5 * (i - 1)
        local sens = (i % 2 == 0) and 1 or -1
        local pts = S.PtsListe("sorts/d:188")
        for j = 0, 28 do
            local s = j / 28
            local an = (-1 + 2 * s) * th * (1.12 - 0.05 * i)
            local on = 5.0 * sin(s * 6.6 + age * 20 * sens + i * 1.9 + g) * max(sin(pi * s), 0)
            local r = Rc - d + on
            local le = 5.5 * sin(s * 4.7 - age * 16 + i * 2.3) + sens * dis * (14 + 4 * i) * (0.4 + s)
            local rec = -dis * (10 + 12 * i) * 0.5
            local ca, sa = r * cos(an) - Rc + rec, r * sin(an) * (1 + 0.35 * dis)
            S.Pt(pts, O.x + Fp.x * ca + Rw.x * sa + Up.x * le, O.y + Fp.y * ca + Rw.y * sa + Up.y * le, O.z + Fp.z * ca + Rw.z * sa + Up.z * le,
                (i == 1 and 3.2 or 4 + 3.4 * S.H(g, i)) * max(sin(pi * s), 0) ^ 0.7, L(0, 0.18, s) * L(1, 0.82, s), Fp.x * cos(an) + Rw.x * sin(an), Fp.y * cos(an) + Rw.y * sin(an), Fp.z * cos(an) + Rw.z * sin(an))
        end
        local OP = Op("d:brinslame") OP.a, OP.ou, OP.reflet, OP.ep, OP.halo, OP.ns, OP.vert, OP.encre = a0 * (i == 1 and 1 or 0.82 - 0.07 * i), age * (2 + 0.5 * i) * sens, i <= 3 and 1.2 or 0.5, 0.4, i <= 2 and 0.9 or 0.35, 8, i <= 4 and 1, i == 1 and 1
        Y.Brin(pts, cam, OP)
    end
end

-- filets de lumiere blanche qui courent sur la lame (reflets)
local function Reflets(O, Fp, Rw, Up, Rc, th, age, a, g, cam)
    for i = 1, 4 do
        local d = REFL_D[i]
        local pos = ((age * (3.2 + 0.7 * i) + S.H(g, i + 60)) % 1.3) - 0.15
        local pts = S.PtsListe("sorts/d:209")
        for j = 0, 14 do
            local s = pos + (j / 14 - 0.5) * 0.44
            if s > 0.02 and s < 0.98 then
                local an = (-1 + 2 * s) * th
                local r = Rc - d
                local ca, sa = r * cos(an) - Rc, r * sin(an)
                local w = max(sin(pi * j / 14), 0)
                S.Pt(pts, O.x + Fp.x * ca + Rw.x * sa + Up.x * 5, O.y + Fp.y * ca + Rw.y * sa + Up.y * 5, O.z + Fp.z * ca + Rw.z * sa + Up.z * 5, 0.4 + 1.5 * w, w)
            end
        end
        Y.Filet(pts, cam, a)
    end
end

-- sillage : longues meches douces + vrille + quelques traits fins
local function Sillage(O, F, Rw, Uw, Fp, Up, Rc, th, age, parcouru, a, g, cam)
    for j = 1, 9 do
        local s = 0.06 + 0.11 * (j - 1)
        local x, y, z = S.PointCroissant(O.x, O.y, O.z, Fp, Rw, Up, 0, Rc - 14 - 12 * S.H(g, j), th, s)
        local lg = min(80 + 130 * S.H(g, j + 10), max(parcouru - 25, 0))
        if lg > 10 then
            local pts = S.PtsListe("sorts/d:231")
            for i = 0, 16 do
                local u = i / 16
                local q = 1 - u
                local on = sin(q * 5 - age * 22 + j * 1.9) * 13 * q
                local on2 = cos(q * 4 - age * 18 + j * 2.7) * 8 * q
                S.Pt(pts, x - F.x * lg * q + Rw.x * on + Uw.x * on2, y - F.y * lg * q + Rw.y * on + Uw.y * on2, z - F.z * lg * q + Rw.z * on + Uw.z * on2,
                    (6 + 6 * S.H(g, j + 20)) * max(sin(pi * u ^ 1.5), 0) ^ 0.8, L(0, 0.5, u), Uw.x, Uw.y, Uw.z)
            end
            local OP = Op("d:sillage") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.vert, OP.tex = a * (0.45 + 0.3 * S.H(g, j + 30)), -age * 3 + j, 0.6, j % 2 == 0 and 0.4 or 0, 7, 1, j % 3 == 0 and "yu_ruban" or nil
            Y.Brin(pts, cam, OP)
        end
    end
    local lg = min(240, max(parcouru - 20, 0))
    if lg > 40 then
        local pts = S.PtsListe("sorts/d:245")
        for i = 0, 34 do
            local u = i / 34
            local q = 1 - u
            local an = 1.3 * g + q * (7 + 1.6 * q) - age * 28
            local r = 6 + 28 * q ^ 0.8 + 4 * sin(q * 9 + g)
            local ca, sa = cos(an) * r, sin(an) * r
            local sq = 40 + lg * q
            local Px, Py, Pz = O.x - F.x * sq, O.y - F.y * sq, O.z - F.z * sq
            S.Pt(pts, Px + Rw.x * ca + Uw.x * sa, Py + Rw.y * ca + Uw.y * sa, Pz + Rw.z * ca + Uw.z * sa, 5 * max(sin(pi * u), 0) ^ 0.8, L(0, 0.4, u) * L(1, 0.8, u))
        end
        local OP = Op("d:vrille") OP.a, OP.ep, OP.ou, OP.reflet, OP.halo, OP.vert = a * 0.75, 0.5, age * 2, 0.8, 0.5, 1
        Y.Brin(pts, cam, OP)
        for j = 1, 3 do                                  -- losanges dans le sillage
            local q = 30 + (0.15 + 0.75 * S.H(g, j + 120)) * lg
            local an = 1.7 * j + age * 14
            local rr = 16 + 14 * S.H(g, j + 130)
            local dl = VD dl:SetUnpacked(F.x + Uw.x * sin(an), F.y + Uw.y * sin(an), F.z + Uw.z * sin(an) + 0.3)
            dl:Normalize()
            Y.Losange(O.x - F.x * q + Rw.x * cos(an) * rr + Uw.x * sin(an) * rr, O.y - F.y * q + Rw.y * cos(an) * rr + Uw.y * sin(an) * rr, O.z - F.z * q + Rw.z * cos(an) * rr + Uw.z * sin(an) * rr, dl, 12 + 5 * S.H(g, j + 140), 2.8, a * 0.9, cam)
        end
    end
    local larg = Rc * sin(th)
    for j = 1, 6 do
        local ph = (age * 6 + S.H(g, j + 70)) % 1
        local la = (S.H(g, j + 80) * 2 - 1) * larg * 0.9
        local Lg = min((80 + 60 * S.H(g, j + 90)) * (0.5 + 0.5 * ph), max(parcouru - 30, 0))
        local s1, s2 = 40 + 60 * ph + Lg, (S.H(g, j + 100) - 0.5) * 14
        local Px, Py, Pz = O.x - F.x * s1 + Rw.x * la + Uw.x * s2, O.y - F.y * s1 + Rw.y * la + Uw.y * s2, O.z - F.z * s1 + Rw.z * la + Uw.z * s2
        local pts = S.PtsListe("sorts/d:271")
        for i = 0, 6 do
            local u = i / 6
            S.Pt(pts, Px + F.x * Lg * u, Py + F.y * Lg * u, Pz + F.z * Lg * u, 0.35 + 0.8 * u, L(0, 0.6, u) * L(1, 0.9, u))
        end
        Y.Filet(pts, cam, (1 - ph) * 0.8 * a)
    end
end

function D.Dessiner(e, t, cam)
    local dep, cap = e:GetDepart(), e:GetCap()
    local g = e:GetGraine()
    Charge(e, t + 0.02, dep, cap:Forward(), cap:Right(), cam, g)
    for k, T in ipairs(TIRS) do
        local age = t - T.d
        local H, F = Dir(e, k, age)
        local O, Fd, Rw, Uw, Rc, th, kk, Fp, Up = Geom(e, k, max(age, 0), H, F)
        local fin = e.Fins and e.Fins[k]
        if age >= 0 and age < 0.95 and not fin then
            local a = L(0, 0.05, age) * S.Pres(cam, O, 30, 90)
            local gg = (g + k * 31) % 977
            Sillage(O, Fd, Rw, Uw, Fp, Up, Rc, th, age, V * age, a, gg, cam)
            local OP = Op("d:lame") OP.a, OP.tex, OP.halo, OP.kh, OP.eu, OP.ou, OP.reflet, OP.rampe, OP.vert, OP.sombre, OP.glisse = a * 0.66, "yu_vent", 1, 1, 300, age * 2.6, 1.1, "yuno", 1, 0.4, 150
            Y.Lame(O.x, O.y, O.z, Fp, Rw, Up, 0, Rc, th, WL * 1.25 * kk, HLY * kk, cam, OP)
            BrinsLame(O, Fp, Rw, Up, Rc, th, age, a, 0, gg, cam)
            Reflets(O, Fp, Rw, Up, Rc, th, age, a, gg, cam)
        end
        Coup(H, F, Rw, Uw, age, cam)
        if age >= 0 and age < 0.12 then Y.Lueur(H, 44, LUEUR_D, 0.6 * (1 - L(0, 0.12, age)), cam) end
    end
end

-- tourbillon doux autour d'un corps (personne touchee : pas de poussee, le vent s'enroule et claque sur elle)
local function Enroule(p, t, dur, g, n, cam, k)
    local u = t / dur
    local a = L(0, 0.06, t) * (1 - L(0.45, 1, u)) * k
    for i = 1, n do
        local h = p.z - 30 + 62 * (i - 0.5) / n + 10 * u
        local r = (19 + 5 * S.H(g, i)) + 26 * L(0, 1, u)
        VC:SetUnpacked(p.x, p.y, h)
        local OP = Op("d:enroule") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.vert, OP.tex = a * 0.9, t * 2, 0.9, 0.6, 7, 1, i % 2 == 1 and "yu_ruban" or nil
        Arc(VC, ENR_E1, ENR_E2[i % 2], Z, r * 1.15, r, i * 2.2 + g + 15 * u * (1.2 - 0.4 * u), 3.4 * L(0, 0.15, t), 5.5 * (1 - 0.4 * u) + 1.5, cam,
            OP)
    end
end

S.EVT.d_touche = function(e, i, pos)
    local g = math.random(1, 997)
    S.AjouterFX({ dur = 0.5, dessin = function(t, cam) Enroule(pos + Z * 38, t, 0.5, g, 3, cam, S.Pres(cam, pos, 40, 110)) end })
end

-- ECLAT SUR LA PERSONNE : la lame se defait en brins, gerbe de souffle blanc, reflets, meches qui s'enroulent, nappe au sol (zone)
S.EVT.d_eclat = function(e, k, pos, dir, sol, rz)
    local g = math.random(1, 997)
    local geo
    if IsValid(e) then
        local age = max(CurTime() - e:GetT0() - TIRS[k].d, 0.1)
        local O, F0, Rw, Uw, Rc, th, kk, Fp, Up = Geom(e, k, age)
        geo = { F = F0, Fp = Fp, Rw = Rw, Up = Up, Rc = Rc, th = th, age = age }
    end
    local c = Vector(pos.x, pos.y, max(pos.z, sol + 32))
    local Fh = Vector(dir.x, dir.y, 0)
    if Fh:LengthSqr() < 1e-4 then Fh = Vector(1, 0, 0) end
    Fh:Normalize()
    local Rh = Vector(Fh.y, -Fh.x, 0)
    local MECHES, FILS = {}, {}
    for j = 1, 16 do
        local an = j / 16 * 2 * pi + (S.H(g, j) - 0.5) * 0.6
        local el = -0.25 + 1.25 * S.H(g, j + 20)
        local d = (Fh * cos(an) + Rh * sin(an)) * cos(el) + Z * sin(el)
        d:Normalize()
        local b = d:Cross(Z)
        if b:LengthSqr() < 1e-3 then b = Vector(1, 0, 0) end
        b:Normalize()
        MECHES[j] = { d = d, b = b, n = b:Cross(d), l = 62 + 78 * S.H(g, j + 40), w = 7 + 8 * S.H(g, j + 60), c = (S.H(g, j + 80) - 0.5) * 2.4, c2 = (S.H(g, j + 90) - 0.5) * 1.2 }
    end
    for j = 1, 12 do
        local an = j / 12 * 2 * pi + S.H(g, j + 110)
        local el = -0.1 + 1.0 * S.H(g, j + 130)
        local d = (Fh * cos(an) + Rh * sin(an)) * cos(el) + Z * sin(el)
        d:Normalize()
        FILS[j] = { d = d, l = 36 + 50 * S.H(g, j + 150), v = 180 + 160 * S.H(g, j + 170) }
    end
    S.Secouer(1.6, 0.2)
    S.AjouterFX({ dur = 0.8,
        dessin = function(t, cam)
            local pr = S.Pres(cam, c, 60, 170)
            -- nappe de vent au sol jusqu'au bord de la zone
            local u = L(0.02, 0.5, t)
            local as = (1 - L(0.3, 0.72, t)) * pr * L(0.02, 0.1, t)
            for q = 1, 5 do
                local r = (24 + (rz - 24) * u) * (0.62 + 0.095 * (q - 1))
                local h = q * 1.26 + S.H(g, q) + 3.2 * u
                local pts = S.PtsListe("sorts/d:361")
                for i = 0, 24 do
                    local s = i / 24
                    local an = h - 2.1 * (1 - s)
                    local rr = r * (0.8 + 0.2 * s)
                    local ca, sa = cos(an), sin(an)
                    S.Pt(pts, c.x + ca * rr, c.y + sa * rr, sol + 7 + 4 * (q % 3) + 9 * sin(pi * s) * (1 - u * 0.5), (15 + 4 * (q % 2)) * (1 - 0.3 * u) * max(sin(pi * s ^ 1.3), 0) ^ 0.7,
                        L(0, 0.35, s) * L(1, 0.85, s), ca * 0.8, sa * 0.8, 0.6)
                end
                local OP = Op("d:nappe") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.vert, OP.encre, OP.tex = as * (q % 2 == 0 and 0.5 or 0.8), t * 1.5, 0.8, 0.6, 7, 1, q % 2 == 1 and 1, q % 2 == 1 and "yu_ruban" or nil
                Y.Brin(pts, cam, OP)
            end
            -- la lame se defait en brins
            if geo and t < 0.2 then
                local v = L(0, 0.2, t)
                local O = pos + geo.F * (10 + 70 * v)
                BrinsLame(O, geo.Fp, geo.Rw, geo.Up, geo.Rc * (1 + 0.25 * v), geo.th, geo.age + t, (1 - v) * pr, v, g, cam)
            end
            Y.Lueur(c, 150 * (0.6 + 0.4 * L(0, 0.06, t)), ECLAT_D, 0.40 * (1 - L(0.03, 0.22, t)) * pr, cam)
            -- gerbe de souffle blanc : meches courbes et douces
            if t < 0.46 then
                local k1, k2 = L(-0.02, 0.10, t), L(0.10, 0.46, t)
                local am = (1 - L(0.16, 0.46, t)) * pr
                for jm, m in ipairs(MECHES) do
                    local x0 = 6 + m.l * 0.75 * k2
                    local lg = m.l * k1 * (1 - 0.25 * k2)
                    local pts = S.PtsListe("sorts/d:386")
                    for i = 0, 12 do
                        local s = i / 12
                        local r = x0 + lg * s
                        local cb = m.c * r * r / 160 * (0.6 + 0.6 * k2)
                        local cn = m.c2 * r * r / 160
                        S.Pt(pts, c.x + m.d.x * r + m.b.x * cb + m.n.x * cn, c.y + m.d.y * r + m.b.y * cb + m.n.y * cn, c.z + m.d.z * r + m.b.z * cb + m.n.z * cn,
                            m.w * (1 - 0.35 * k2) * max(sin(pi * s ^ 0.8), 0) ^ 0.7, L(0, 0.2, s) * L(1, 0.6, s))
                    end
                    local OP = Op("d:meche") OP.a, OP.ep, OP.ou, OP.reflet, OP.halo, OP.ns, OP.vert, OP.encre = am, 0.5, t * 2 + m.c, 0.9, jm % 2 == 0 and 0.7 or 0, 7, 1, jm % 4 == 0 and 1
                    Y.Brin(pts, cam, OP)
                end
            end
            Y.Lueur(c, 88, BLANC_D, 0.95 * (1 - L(0.02, 0.15, t)) * pr, cam)
            -- etoile Yuno : aiguilles blanches + losanges verts (peu nombreux, grands)
            if t < 0.18 then
                for q = 1, 6 do
                    local m = MECHES[q * 2]
                    Y.Pointe(c.x + m.d.x * 10, c.y + m.d.y * 10, c.z + m.d.z * 10, m.d, (34 + 34 * L(0, 0.06, t)) * (1 - 0.4 * L(0.06, 0.18, t)), 2.6, (1 - L(0.08, 0.18, t)) * pr, cam, "aig", 0.2)
                end
            end
            for q = 1, 8 do
                local m = MECHES[q * 2 - 1]
                local x = 16 + 250 * t * (1 - 0.62 * t)
                local dl = VD dl:SetUnpacked(m.d.x + 0.5 * sin(t * 9 + q), m.d.y + 0.5 * cos(t * 8 + q), m.d.z + 0.3)
                dl:Normalize()
                Y.Losange(c.x + m.d.x * x, c.y + m.d.y * x, max(c.z + m.d.z * x + 20 * t, sol + 5), dl, 13 + 7 * S.H(g, q + 230), 3.4, (1 - L(0.28, 0.62, t)) * L(0, 0.04, t) * pr, cam)
            end
            -- filets de lumiere blanche
            if t < 0.3 then
                for _, m in ipairs(FILS) do
                    local x0 = 14 + m.v * t
                    local pts = S.PtsListe("sorts/d:417")
                    for i = 0, 6 do
                        local s = i / 6
                        local r = x0 + m.l * L(-0.02, 0.08, t) * s
                        S.Pt(pts, c.x + m.d.x * r, c.y + m.d.y * r, c.z + m.d.z * r, 0.3 + 1.1 * max(sin(pi * s), 0), max(sin(pi * s), 0) ^ 0.5)
                    end
                    Y.Filet(pts, cam, (1 - L(0.12, 0.3, t)) * pr)
                end
            end
            -- herbe couchee : traits fins et doux
            if t < 0.45 then
                for j = 1, 14 do
                    local an = (j + S.H(g, j + 190) * 0.7) / 14 * 2 * pi
                    local r0 = 18 + rz * 0.8 * L(0, 0.34, t)
                    local lg = 24 + 34 * S.H(g, j + 210)
                    local pts = S.PtsListe("sorts/d:432")
                    for i = 0, 5 do
                        local s = i / 5
                        S.Pt(pts, c.x + cos(an) * (r0 + lg * s), c.y + sin(an) * (r0 + lg * s), sol + 3, 0.3 + 0.8 * max(sin(pi * s), 0), max(sin(pi * s), 0) ^ 0.6)
                    end
                    Y.Filet(pts, cam, 0.65 * (1 - L(0.15, 0.45, t)) * pr)
                end
            end
        end })
end

D.fn = { Arc = Arc, BrinsLame = BrinsLame, Reflets = Reflets, Enroule = Enroule, Charge = Charge }

