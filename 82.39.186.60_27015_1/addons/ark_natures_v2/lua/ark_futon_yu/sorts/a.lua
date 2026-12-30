-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sorts/a.lua
-- Futon A (25/11/2026) « Point de rupture » v4 (Toshi : « vrm encore plus grand la meme taille que la rang A suiton », « 5 seconde d attraction et ensuite sa explose »,
-- « retravaillee la trace au sol », « sa repousse de fou par la suite ») : R 1190 u (= Miroir m15b). 1. nappe de vent en spirale qui creuse le sol et tourne, col qui monte vers la BOULE ;
-- 2. 5 s d'attraction : tous ceux de la zone sont aspires, souleves, emportes autour ; 3. compression ; 4. EXPLOSION geante qui les REPOUSSE. DA Yuno. (v3 : a_rupture2_k7.lua)
local S = ARK_FUTON_YU
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("futon/a", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = {}
S.SORTS.a = D
local T_C, T_B, T_X, T_K = 0.45, 0.80, 5.60, 5.95        -- cercle, boule, compression, explosion (attraction 0,6 -> 5,6 s = 5 s)
D.duree = 10.2
D.retard = 0.05
D.suivre = T_C + 0.6                                     -- 09/12 : le depart suit le lanceur pendant le geste (rubans)
local DIST, RC = 1350, 1190
local KX = RC / 720
local HB, RB = 430, 320                                   -- hauteur et rayon de la boule
local Z = Vector(0, 0, 1)

if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function GesteLanceur(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    function D.Preparer(e, p)
        e:SetC1(S.PointVise(p, DIST))                                    -- 08/12 : au viseur, DIST au plus
        e.Etat = { dans = {} }
        timer.Simple(0.05 + T_C - 0.25, function() if IsValid(p) then GesteLanceur(p, ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM or ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST, 0.7) end end)
        timer.Simple(0.05 + T_C - 0.05, function() SonR(e, "s_souffle_grave.wav", 92, 84, 1) SonR(e, "s_whoosh.wav", 90, 78, 1) end)
        timer.Simple(0.05 + T_B, function() SonR(e, "s_tornade_grave.wav", 90, 90, 0.8) end)
        timer.Simple(0.05 + T_B + 0.9, function() SonR(e, "s_tornade.wav", 88, 104, 0.6) end)
        for k = 1, 3 do timer.Simple(0.05 + T_B + 0.9 + 1.1 * k, function() SonR(e, "s_tornade.wav", 92, 100 + 7 * k, 0.65 + 0.1 * k) end) end
        timer.Simple(0.05 + T_B + 2.0, function() SonR(e, "s_tornade_grave.wav", 94, 98, 0.9) end)
        timer.Simple(0.05 + T_B + 3.6, function() SonR(e, "s_tornade_grave.wav", 96, 108, 1) end)
        timer.Simple(0.05 + T_X - 0.15, function() if IsValid(p) then GesteLanceur(p, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, 0.7) end end)
        timer.Simple(0.05 + T_X, function() SonR(e, "s_dash.wav", 94, 124, 0.9) end)
    end

    function D.Penser(e, t)
        local c, st = e:GetC1(), e.Etat
        if t >= T_C + 0.15 and t < T_K then
            local k = math.min((t - T_C - 0.15) / 0.6, 1)
            local m = math.min(math.max(t - T_B, 0) / 3.2, 1)
            for i, b in ipairs(S.Victimes(e:GetLanceur())) do
                local p = b:GetPos()
                local dx, dy = c.x - p.x, c.y - p.y
                local r = math.sqrt(dx * dx + dy * dy)
                -- Arkaia : l'aspiration est une prise ARK_CC (« root », duree_aspiration du panel, bornee a l'explosion) ;
                -- refusee ou ecoulee, la victime n'est plus aspiree (l'explosion la touche quand meme si elle est dedans).
                local dedans = r < RC and p.z - c.z < 900 and p.z - c.z > -260
                if dedans and S.Tenu(e, b, "root", math.min(S.Valeur(e, "duree_aspiration", T_K - T_C - 0.15), T_K - t)) then
                    local v = b:GetVelocity()
                    local ux, uy = dx / math.max(r, 1), dy / math.max(r, 1)
                    -- 5 s d'attraction : de plus en plus forte, jusqu'a tourner autour de la boule
                    local vit = (r > 400 and k * (120 + 200 * (1 - r / RC) + 170 * m)) or (r < 360 and -90) or 0
                    local tg = k * (60 + 330 * m * m) * math.min(1.5 - r / RC, 1)                 -- meme sens que la spirale
                    local lv = m * math.max(1.15 - r / RC, 0)
                    local zt = c.z + 24 + 400 * lv * lv + 22 * math.sin(t * 2.2 + i * 1.7)
                    local vz = math.Clamp((zt - p.z) * 4, -220, 260)
                    if b.OnGround and b:OnGround() then vz = 270 end
                    b:SetVelocity(Vector(ux * vit + uy * tg - v.x, uy * vit - ux * tg - v.y, vz - v.z))
                    if b.SetNWFloat and (b.ArkFutonNW or 0) < CurTime() then b.ArkFutonNW = CurTime() + 0.1 b:SetNWFloat("ArkFutonLeve", CurTime() + 0.3) end
                    if not st.dans[b] then st.dans[b] = true hook.Run("ArkErm_Debug", "futon_yu a aspire " .. b:Nick()) end
                elseif not dedans and st.dans[b] then                       -- Arkaia : sorti de la zone, son controle tombe
                    st.dans[b] = nil
                    S.Lacher(e, b)
                end
            end
        end
        if t >= T_K and not st.k then
            st.k = true
            S.LacherTout(e)                                                 -- Arkaia : fin de l'aspiration, les prises tombent
            S.Evt("a_claque", e, 1, c, e:GetCap():Forward(), RC)
            SonR(e, "s_goheki.wav", 110, 70, 1)
            SonR(e, "s_impact.wav", 110, 70, 1)
            SonR(e, "s_hit_lourd.wav", 108, 72, 1)
            SonR(e, "s_sol.wav", 105, 68, 1)
            timer.Simple(0.14, function() SonR(e, "s_impact.wav", 108, 60, 1) end)
            timer.Simple(0.36, function() SonR(e, "s_goheki.wav", 106, 62, 0.9) end)
            for i, b in ipairs(S.Victimes(e:GetLanceur())) do
                local v = b:GetPos() - c
                local r = Vector(v.x, v.y, 0):Length()
                if r < RC * 1.12 and math.abs(v.z) < 1000 then
                    -- REPOUSSE tres fort : projete vers l'exterieur et en l'air
                    local dh = Vector(v.x, v.y, 0)
                    if r < 10 then dh = Vector(math.cos(i * 2.4), math.sin(i * 2.4), 0) end
                    dh:Normalize()
                    local f = 1 - 0.35 * math.min(r / RC, 1)
                    S.Coup(e, b, "a_explosion")                             -- Arkaia : degats de l'explosion
                    b:SetVelocity(dh * (1800 * f + 150) + Z * (620 * f + 140) - b:GetVelocity())
                    if b.SetNWFloat then b:SetNWFloat("ArkFutonLeve", CurTime() + 1.6) end
                    S.Evt("a_touche", e, 10 + i, b:GetPos(), dh, 0)
                    S.Projete(b, dh, 0.6, 620 * f + 140)
                    st.suivi = st.suivi or {}
                    st.suivi[b] = b:GetPos()
                    hook.Run("ArkErm_Debug", "futon_yu a explosion " .. b:Nick())
                end
            end
        end
        if st.suivi and t > T_K + 2.6 then
            for b, p0 in pairs(st.suivi) do
                if IsValid(b) then hook.Run("ArkErm_Debug", "futon_yu a repousse " .. b:Nick() .. " de " .. math.floor((b:GetPos() - p0):Length2D()) .. " u") end
            end
            st.suivi = nil
        end
    end
    return
end

-- ================================================================== CLIENT
local Y, L = S.Y, S.Lisse
local cos, sin, min, max, pi, floor, abs = math.cos, math.sin, math.min, math.max, math.pi, math.floor, math.abs
local E1, E2 = Vector(1, 0, 0), Vector(0, 1, 0)

-- TRACE AU SOL (v4) : nappe de vent peinte le long de spirales, sol laboure dessous, bourrelet au bord, col qui remonte vers la boule, bras 3D, traits de vitesse
local QS = 2.6
local function Relief(f, monte, bord)
    local z = 0
    if f < 0.34 then z = z + monte * (1 - L(0.05, 0.34, f)) ^ 1.6 end
    z = z + bord * math.exp(-((f - 0.965) / 0.045) ^ 2)
    return z
end
-- 05/12 (optimisation, passe 4, levier F) : rien de neuf par image dans le cercle. Les fermetures Rel, Al et alpha sont des fonctions du
-- fichier qui lisent les valeurs de l'appel en cours (CE_*, posees en tete de Cercle, jamais reentrant) ; une table d'options par site
-- (champs constants poses une fois, les autres a chaque appel : exactement les champs du constructeur d'avant) ; points recycles.
-- Memes expressions dans le meme ordre : memes valeurs.
local CE_monte, CE_bord, CE_dt, CE_ct, CE_av, CE_k0, CE_a, CE_tx
local function CE_Rel(f) return Relief(f, CE_monte, CE_bord) + 6 * sin(f * 26 - CE_dt * 5) * min(f * 4, 1) end
local function CE_Al(f) local ff = f / max(CE_k0, 0.05) return L(1.06, 0.95, ff) * L(0.02, 0.09, f) end
local O_CE1 = { mat = "yu_sillon", R = RC, r0 = RC * 0.035, r1 = RC * 1.06, nr = 22, ns = 80, N = 3, m = 2, q = QS, z = 1.5,
    alpha = function(f) return CE_ct * 0.92 * L(1.04, 0.74, f) * L(0.0, 0.06, f) end }
local O_CE2 = { mat = "yu_spirale", R = RC, r0 = RC * 0.04, nr = 22, ns = 84, N = 2, m = 1, q = QS, z = 4, relief = CE_Rel, col = { 196, 246, 222 },
    alpha = function(f) return CE_av * 0.55 * CE_Al(f) end }
local O_CE3 = { mat = "yu_spirale", R = RC, r0 = RC * 0.04, nr = 24, ns = 96, N = 5, m = 2, q = QS, z = 9, relief = CE_Rel,
    alpha = function(f) return CE_av * CE_Al(f) * (0.80 + 0.4 * math.exp(-((f / max(CE_k0, 0.05) - 0.955) / 0.05) ^ 2)) end }
local O_CE4 = { mat = "yu_spirale_r", R = RC, r0 = RC * 0.05, nr = 22, ns = 84, N = 4, m = 2, q = QS, z = 12, relief = CE_Rel, add = true,
    alpha = function(f) return CE_av * 0.75 * CE_Al(f) end }
local O_CE5 = { mat = "yu_sillon", R = RC, r0 = RC * 0.03, r1 = RC * 1.1, nr = 18, ns = 80, N = 7, m = 1, q = 0.25, rot = 0.3, z = 2.2,
    alpha = function(f) return CE_a * L(0, 0.15, CE_tx - f * 0.3) * L(1.1, 0.5, f) end }
local O_CEB = { ep = 0.3, ns = 8, reflet = 1.1, vert = 1 }
local O_CEO = { ep = 0.3, ns = 8, vert = 1 }
local L_CEO, L_CET = Y.Liste(), Y.Liste()
local function Cercle(e, c, dt, a, g, cam, ph, vent, imp)
    if not e.SolH then e.SolH = Y.SolGrille(c, RC * 1.15) end
    local H = e.SolH
    local o = L(0, 0.9, dt)
    local rot = ph * 0.42
    local monte = HB * 0.62 * L(0.5, 2.2, dt) * (1 - 0.5 * imp)
    local bord = 86 * L(0.3, 1.3, dt)
    CE_monte, CE_bord, CE_dt, CE_a = monte, bord, dt, a
    local Rel = CE_Rel
    local c_x, c_y = c.x, c.y                       -- passe 4 : lus une fois (memes valeurs ; avant : 2 lectures par point)
    -- 1. sol laboure en spirale (se creuse pendant l'attraction, reste apres)
    local ct = a * L(0.15, 1.8, dt)
    CE_ct = ct
    O_CE1.rot, O_CE1.H = rot * 0.06, H
    Y.Spirale(c, O_CE1)
    if vent > 0.01 then
        local av = a * vent
        local k0 = 1 - 0.75 * imp
        CE_av, CE_k0 = av, k0
        local ro = RC * 1.07 * (0.06 + 0.94 * o)
        -- 2. nappe profonde, lente, menthe
        O_CE2.r1, O_CE2.rot, O_CE2.flux, O_CE2.H = ro, rot * 0.8, dt * 0.10, H
        Y.Spirale(c, O_CE2)
        -- 3. nappe blanche, fine, rapide
        O_CE3.r1, O_CE3.rot, O_CE3.flux, O_CE3.H = ro, rot, dt * 0.22, H
        Y.Spirale(c, O_CE3)
        -- 4. reflets
        O_CE4.r1, O_CE4.rot, O_CE4.flux, O_CE4.H = ro, rot * 1.2, dt * 0.4, H
        Y.Spirale(c, O_CE4)
        -- 5. bras de vent en relief (le dessin de Toshi) : longs, peu nombreux, ils avancent vers le centre
        for k = 1, 11 do
            local avc = dt * (0.16 + 0.05 * S.H(g, k)) * (1 + 0.5 * L(0, 5, dt)) + S.H(g, k + 30)
            local n = floor(avc)
            avc = avc - n
            local gg = (g + k * 17 + n * 7) % 997
            local f1 = (1.0 - 0.86 * avc) * k0
            local f0 = min(f1 * (1.9 + 0.7 * S.H(gg, 1)), 1.04 * k0 + 0.02)
            if f0 > f1 * 1.15 then
                local q = O_CEB
                q.a, q.ou, q.halo, q.encre = av * o * (0.6 + 0.35 * S.H(gg, 4)) * L(0, 0.12, avc) * L(1, 0.8, avc), -dt * 1.4 + k, k % 2 == 0 and 0.8 or 0, k % 3 == 0 and 1
                Y.BrasSpirale(c, RC, f0, f1, k * 0.571 + rot * 1.02 + S.H(gg, 2) * 0.4, QS, 34 + 30 * S.H(gg, 3), cam, q, H, Rel)
            end
        end
        -- 6. bourrelet : rouleau de vent sur le bord (rubans en helice autour de la couronne)
        for k = 1, 20 do
            local an0 = k / 20 * 2 * pi + rot * 1.05
            local pts = Y.Ouvre(L_CEO)
            for q = 0, 16 do
                local u = q / 16
                local an = an0 + 0.62 * u
                local tw = u * 4.2 + dt * 7 + k * 1.9
                local rr = RC * 0.965 + cos(tw) * 52
                Y.Pt(pts, c_x + cos(an) * rr, c_y + sin(an) * rr, H(rr, an) + bord * 0.75 + 12 + sin(tw) * 52, 30 * max(sin(pi * u ^ 1.2), 0) ^ 0.8 + 0.1, L(0, 0.25, u) * L(1, 0.85, u))
            end
            local q = O_CEO
            q.a, q.ou, q.reflet, q.halo = av * o * (0.9 - 0.25 * (k % 2)) * (1 - imp), dt * 1.5 + k, k % 2 == 0 and 1 or 0, k % 3 == 0 and 0.9 or 0
            Y.Brin(pts, cam, q)
        end
        -- 7. traits de vitesse le long de la spirale + losanges
        for k = 1, 26 do
            local f = (0.20 + 0.78 * S.H(g, k + 60)) * k0
            local an0 = k * 1.9 + rot * (1.25 + 0.4 * S.H(g, k + 70))
            local pts = Y.Ouvre(L_CET)
            for q = 0, 10 do
                local u = q / 10
                local ff = f * math.exp(0.16 * (1 - u))
                local an, r = an0 - QS * 0.16 * (1 - u), ff * RC
                Y.Pt(pts, c_x + cos(an) * r, c_y + sin(an) * r, H(r, an) + Rel(ff) + 14 + 46 * S.H(g, k + 80), 0.5 + 2.0 * u, L(0, 0.5, u) * L(1, 0.92, u))
            end
            Y.Filet(pts, cam, av * o * 0.75)
        end
        for k = 1, 18 do
            local avc = (dt * 0.22 + S.H(g, k + 130)) % 1
            local f = (0.98 - 0.76 * avc) * k0
            local an, r = k * 2.1 + rot * 1.1 - QS * math.log(f), f * RC
            local d = Vector(-sin(an), cos(an), 0.35)
            d:Normalize()
            Y.Losange(c_x + cos(an) * r, c_y + sin(an) * r, H(r, an) + Rel(f) + 30 + 190 * avc * avc, d, 44 + 20 * S.H(g, k + 140), 10, av * o * L(0, 0.15, avc) * L(1, 0.8, avc), cam)
        end
    end
    -- cicatrices radiales de l'explosion (terre arrachee vers l'exterieur)
    if e.TX and CurTime() >= e.TX then
        local tx = CurTime() - e.TX
        CE_tx = tx
        O_CE5.H = H
        Y.Spirale(c, O_CE5)
    end
end

-- la boule de vent : r = rayon
-- 05/12 (passe 4, levier F) : tables d'options recyclees (memes champs) ; couleurs constantes creees une fois (lues seulement)
local O_BOU1, O_BOU2 = { reflet = 1.1, ns = 8, vert = 1 }, { reflet = 1, halo = 0, ns = 6, rampe = "blanc" }
local COL_BOU1, COL_BOU2 = { 70, 225, 140 }, { 255, 255, 252 }
-- passe 4 : les 32 axes de la boule ne dependent que de la graine g : calcules une fois par graine (memes appels, memes Vector), relus
-- ensuite (Y.Arc ne fait que lire leurs composantes). Avant : 32 Vector + 32 Y.Base (96 Vector, ~300 passages Lua -> C) par image.
local BOU_G, BOU_AX = nil, {}
local function BouleAxes(g)
    if BOU_G == g then return BOU_AX end
    for k = 1, 32 do
        local an, el
        if k <= 22 then an, el = S.H(g, k + 200) * 6.283, (S.H(g, k + 210) - 0.5) * 2.4
        else an, el = S.H(g, k - 22 + 300) * 6.283, (S.H(g, k - 22 + 310) - 0.5) * 2.4 end
        local ax = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
        local e1, e2 = Y.Base(ax)
        local b = BOU_AX[k]
        if not b then b = {} BOU_AX[k] = b end
        b[1], b[2], b[3] = ax, e1, e2
    end
    BOU_G = g
    return BOU_AX
end
local function Boule(P, r, a, t, g, cam, ph)
    if a <= 0.01 or r < 2 then return end
    Y.Lueur(P, r * 2.7, COL_BOU1, 0.32 * a, cam)
    local AX = BouleAxes(g)
    for k = 1, 22 do
        local b = AX[k]
        local ax, e1, e2 = b[1], b[2], b[3]
        local rr = r * (0.80 + 0.24 * S.H(g, k + 220))
        local q = O_BOU1
        q.a, q.ou, q.halo, q.encre, q.tex = a * (0.65 + 0.35 * S.H(g, k + 260)), t * 2 + k, k % 3 == 0 and 0.8 or 0, k % 4 == 0 and 1, k % 2 == 0 and "yu_ruban" or nil
        Y.Arc(P, e1, e2, ax, rr, rr * 0.97, k * 1.7 + ph * (1.0 + 0.6 * S.H(g, k + 230)), 2.2 + 1.2 * S.H(g, k + 240), r * (0.13 + 0.12 * S.H(g, k + 250)), cam, q)
    end
    for k = 1, 10 do                                            -- coeur
        local b = AX[22 + k]
        local ax, e1, e2 = b[1], b[2], b[3]
        local q = O_BOU2
        q.a, q.ou = a * 0.8, t * 3 + k
        Y.Arc(P, e1, e2, ax, r * 0.5, r * 0.45, k * 2.2 - ph * 1.6, 3.2, r * 0.08, cam, q)
    end
    Y.Lueur(P, r * 1.35, COL_BOU2, 0.55 * a, cam)
    for k = 1, 10 do                                            -- aiguilles qui depassent
        local an, el = k * 0.628 + t * 1.2, 0.8 * sin(k * 2.4 + t * 2.5)
        local d = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
        Y.Pointe(P.x + d.x * r * 0.5, P.y + d.y * r * 0.5, P.z + d.z * r * 0.5, d, r * (0.9 + 0.5 * sin(t * 22 + k * 1.7)), r * 0.05 + 1, a * 0.75, cam, "aig", 0.15)
    end
end

-- 05/12 (passe 4, levier F) : axes constants (memes composantes float que Vector(0, 1, +-0,2) d'avant), tables d'options et listes de
-- points recyclees (memes champs, memes nombres), S.PPA rempli sur place (memes 4 champs).
local GE_E2P, GE_E2M = Vector(0, 1, 0.2), Vector(0, 1, -0.2)
local O_GESTE = { reflet = 1, halo = 0.6, ns = 8, vert = 1 }
local O_COL = { ep = 0.35, ns = 7, reflet = 1, vert = 1 }
local O_RUB = { ep = 0.35, ns = 7, vert = 1 }
local L_COL, L_RUB, L_CROIX = Y.Liste(), Y.Liste(), Y.Liste()
function D.Dessiner(e, t, cam)
    local dep, cap = e:GetDepart(), e:GetCap()
    local g = e:GetGraine()
    local c = e:GetC1()
    local P = c + Z * HB
    -- geste du lanceur : rubans autour de lui
    if t < T_C + 0.6 then
        local a = L(0, 0.15, t) * (1 - L(T_C + 0.1, T_C + 0.6, t))
        for k = 1, 6 do
            local r = 38 + 10 * k + 40 * L(T_C, T_C + 0.6, t)
            local q = O_GESTE
            q.a, q.ou, q.encre, q.tex = a * 0.85, t * 2, k % 2 == 0 and 1, k % 2 == 1 and "yu_ruban" or nil
            Y.Arc(dep + Z * (6 + 13 * k), E1, (k % 2) == 1 and GE_E2P or GE_E2M, Z, r * 1.15, r, k * 1.9 + t * (8 + 9 * t), 3.0 * L(0, 0.25, t), 6 + 3 * (k % 2), cam, q)
        end
    end
    local dt = t - T_C
    -- ecran : assombri pendant la charge, 3 images noir et blanc, puis flash (reference Yuno)
    do
        -- 06/12 (Slayn : post-process seulement pour les joueurs dans la zone ou a portee) : 4200-6500 u -> zone 1190 u (x 1,15 a x 2),
        -- comme le Vide total ; le lanceur (a 1350 u du centre) reste dedans
        local pr = 1 - L(RC * 1.15, RC * 2.0, (cam - c):Length())
        local p = S.PPA or {}
        p.t, p.s, p.nb, p.f = CurTime(), pr * L(T_C, T_B + 2.2, t) * (1 - L(T_K + 0.05, T_K + 1.0, t)), (t >= T_K - 0.05 and t < T_K + 0.02) and pr or 0, (t >= T_K + 0.02 and t < T_K + 0.7) and pr * (1 - L(T_K + 0.02, T_K + 0.6, t)) or 0
        S.PPA = p
    end
    if dt < 0 then return end
    local ph = 1.4 * dt + 0.75 * max(dt, 0) ^ 1.8             -- rotation qui accelere pendant les 5 s
    -- le cercle (reste et s'efface apres l'explosion)
    if t >= T_K and not e.TX then e.TX = CurTime() end
    local ac = L(0, 0.25, dt) * (1 - L(T_K + 2.6, T_K + 4.0, t))
    if ac > 0.01 then Cercle(e, c, dt, ac, g, cam, ph, 1 - L(T_K + 0.02, T_K + 0.45, t), L(T_X - 0.1, T_K, t)) end
    if t < T_B or t >= T_K + 0.02 then return end
    local tb = t - T_B
    local r = (16 + (RB - 16) * L(0, 4.6, tb) ^ 0.8) * (1 + 0.04 * sin(tb * 19)) * (1 - 0.86 * L(T_X, T_K - 0.03, t))
    local ab = L(0, 0.2, tb)
    -- colonnes aspirees du sol vers la boule
    local al = ab * (1 - L(T_X - 0.1, T_X + 0.05, t))
    local c_x, c_y, c_z = c.x, c.y, c.z             -- passe 4 : lus une fois (memes valeurs ; avant : 3 lectures par point)
    if al > 0.01 then
        for k = 1, 16 do
            local av = tb * (0.9 + 0.5 * L(0, 4, tb)) / (0.8 + 0.3 * S.H(g, k + 400)) + S.H(g, k + 410)
            local n = floor(av)
            av = av - n
            local gg = (g + k * 23 + n * 11) % 997
            local a0 = S.H(gg, 1) * 6.283
            local r1 = (230 + 330 * S.H(gg, 2)) * KX
            local pts = Y.Ouvre(L_COL)
            for i = 0, 22 do
                local v = i / 22
                local u = min(max(av * 1.5 - 0.55 * (1 - v), 0), 1)
                local rr = r * 0.8 + (r1 - r * 0.8) * (1 - u) ^ 1.6
                local an = a0 + ph * 0.5 + 2.4 * u
                Y.Pt(pts, c_x + cos(an) * rr, c_y + sin(an) * rr, c_z + 8 + (HB - 8) * u ^ 1.7, (10 + 26 * (1 - u) ^ 0.8) * (0.6 + 0.5 * S.H(gg, 3)) * max(sin(pi * v ^ 1.4), 0) ^ 0.8 + 0.1, L(0, 0.3, v) * L(1, 0.9, v) * L(0, 0.1, u) * L(1, 0.94, u))
            end
            local q = O_COL
            q.a, q.ou, q.halo, q.encre = al * (0.55 + 0.4 * S.H(gg, 4)), -tb * 3 + k, k % 3 == 0 and 0.6 or 0, k % 3 == 0 and 1
            Y.Brin(pts, cam, q)
        end
    end
    -- rubans qui descendent du ciel en tournant vers la boule
    if al > 0.01 then
        for k = 1, 12 do
            local av = tb * 0.75 / (0.9 + 0.3 * S.H(g, k + 450)) + S.H(g, k + 460)
            local n = floor(av)
            av = av - n
            local gg = (g + k * 29 + n * 13) % 997
            local a0 = k * 0.524 + S.H(gg, 1)
            local r1, z1 = (620 + 330 * S.H(gg, 2)) * KX, (760 + 520 * S.H(gg, 3)) * KX
            local pts = Y.Ouvre(L_RUB)
            for i = 0, 24 do
                local v = i / 24
                local u = min(max(av * 1.5 - 0.6 * (1 - v), 0), 1)
                local rr = r * 0.7 + (r1 - r * 0.7) * (1 - u) ^ 1.5
                local an = a0 + ph * 0.35 + 2.2 * u
                Y.Pt(pts, c_x + cos(an) * rr, c_y + sin(an) * rr, c_z + HB + (z1 - HB) * (1 - u) ^ 1.25, (14 + 36 * (1 - u) ^ 0.7) * max(sin(pi * v ^ 1.4), 0) ^ 0.8 + 0.1, L(0, 0.3, v) * L(1, 0.9, v) * L(0, 0.15, u) * L(1, 0.92, u))
            end
            local q = O_RUB
            q.a, q.ou, q.reflet, q.halo, q.tex = al * L(0.5, 1.5, tb) * (0.5 + 0.35 * S.H(gg, 4)), -tb * 2 + k, k % 2 == 0 and 1 or 0, k % 3 == 0 and 0.7 or 0, k % 2 == 0 and "yu_ruban" or nil
            Y.Brin(pts, cam, q)
        end
    end
    Boule(P, r, ab, t, g, cam, ph * 1.2)
    -- compression : croix de lumiere qui s'etire
    if t > T_X - 0.02 then
        local k = L(T_X - 0.02, T_K, t)
        local P_x, P_y, P_z = P.x, P.y, P.z         -- passe 4 : lus une fois (memes valeurs)
        for q = 1, 2 do
            local d = q == 1 and Z or cap:Right()
            local h = (q == 1 and 560 or 900) * k + 10
            local d_x, d_y, d_z = d.x, d.y, d.z
            local f = Y.Ouvre(L_CROIX)
            for i = 0, 18 do
                local u = i / 18
                Y.Pt(f, P_x + d_x * h * (2 * u - 1), P_y + d_y * h * (2 * u - 1), max(P_z + d_z * h * (2 * u - 1), c_z + 2), 0.4 + 8 * max(sin(pi * u), 0) ^ 3, max(sin(pi * u), 0) ^ 0.4)
            end
            Y.Filet(f, cam, 1)
        end
        Y.Lueur(P, 120 + 80 * k, COL_BOU2, 0.9, cam)       -- passe 4 : meme couleur (255, 255, 252), table fixe
    end
end

-- ================================================================== EXPLOSION
-- 05/12 (optimisation, passe 4, levier F) : l'explosion ne cree plus de tables ni de Vector a chaque image (avant : ~1 000 tables,
-- ~25 fermetures et ~120 Vector par image). Les vagues lisent leurs parametres dans des upvalues fixees juste avant chaque Y.Spirale
-- (appel synchrone, rien n'est garde) ; options et points recycles : chaque table d'options recoit a chaque appel exactement les
-- champs du constructeur d'avant ; axes, directions et graines qui ne dependent que de g sont calcules une fois au declenchement
-- (memes expressions, memes Vector). Retires : la liste de points des fissures (calculee, jamais dessinee) et 2 variables mortes.
local AQ_T0, AQ_FW, AQ_HV = { 0.02, 0.42 }, { 1.55, 2.0 }, { 430, 330 }
local CL_hv, CL_fw, CL_f0, CL_f1, CL_av
local function CL_Rel(f) return CL_hv * math.exp(-((f - CL_fw) / 0.085) ^ 2) end
local function CL_Al(f) return L(CL_f0, CL_fw - 0.04, f) * L(CL_f1, CL_fw + 0.02, f) end
local O_CL1 = { mat = "yu_spirale", nr = 12, ns = 96, N = 5, m = 4, q = 0.9, z = 5, relief = CL_Rel, col = { 205, 248, 226 }, alpha = function(f) return CL_av * 0.85 * CL_Al(f) end }
local O_CL2 = { mat = "yu_spirale", nr = 14, ns = 96, N = 12, m = 5, q = 0.9, z = 10, relief = CL_Rel, alpha = function(f) return CL_av * CL_Al(f) end }
local O_CL3 = { mat = "yu_spirale_r", nr = 12, ns = 84, N = 9, m = 4, q = 0.9, z = 14, relief = CL_Rel, add = true, alpha = function(f) return CL_av * 0.9 * CL_Al(f) end }
local O_MUR = { ep = 0.3, ns = 6, halo = 0, vert = 1, fond = 0.4 }
local O_FIS = { ep = 0.28, ns = 7, vert = 1, fond = 0.3 }
local O_COQ = { ns = 7, vert = 1 }
local O_COLN = { ep = 0.35, ns = 8, vert = 1, fond = 0.4 }
local O_GER = { ep = 0.4, ns = 8, vert = 1, fond = 0.45 }
local O_RAS = { ep = 0.28, ns = 6, halo = 0, vert = 1, fond = 0.3 }
local O_RT = { reflet = 0.9, ns = 7, vert = 1 }
local L_MUR, L_FIS, L_COLN, L_GER, L_GERF, L_RAS, L_RASF = Y.Liste(), Y.Liste(), Y.Liste(), Y.Liste(), Y.Liste(), Y.Liste(), Y.Liste()
local COL_FL1, COL_FL2 = { 110, 245, 170 }, { 220, 255, 235 }
local RT_E2P, RT_E2M = Vector(0, 1, 0.08), Vector(0, 1, -0.08)    -- 0,08 x ((k % 2) x 2 - 1) : +0,08 (k impair), -0,08 (k pair)
local RT_C, LOS_DL = Vector(0, 0, 0), Vector(0, 0, 0)           -- recycles par SetUnpacked (Y.Arc et Y.Losange lisent, ne gardent pas)
S.EVT.a_claque = function(e, i, c, dir, sol, rk)
    local g = math.random(1, 997)
    local P = c + Z * 60
    local d0 = Vector(dir.x, dir.y, 0)
    if d0:LengthSqr() < 1e-4 then d0 = Vector(1, 0, 0) end
    local GER, LAM, MUR = {}, {}, {}
    for k = 1, 30 do                                            -- gerbe geante (petales de vent)
        local an = k / 30 * 2 * pi + (S.H(g, k) - 0.5) * 0.3
        local el = 0.45 + 1.05 * S.H(g, k + 40) ^ 0.8
        GER[k] = { an = an, el = el, l = (720 + 620 * S.H(g, k + 80)) * KX, w = (40 + 40 * S.H(g, k + 120)) * KX, c = (S.H(g, k + 160) - 0.5) * 2.2, t0 = 0.03 * S.H(g, k + 200) }
    end
    for k = 1, 24 do
        LAM[k] = { an = k / 24 * 2 * pi + (S.H(g, k + 240) - 0.5) * 0.18, l = (280 + 160 * S.H(g, k + 280)) * KX, z = 14 + 60 * S.H(g, k + 320), v = 2500 + 800 * S.H(g, k + 360), w = (18 + 10 * S.H(g, k + 400)) * KX }
    end
    S.Secouer(30, 1.3)
    local FIS = {}
    for k = 1, 9 do
        local an, r, f = k / 9 * 2 * pi + S.H(g, k + 900) * 0.4, 30, {}
        for q = 0, 12 do
            f[#f + 1] = { cos(an) * r, sin(an) * r, r, an }
            r = r + rk * 0.085
            an = an + (S.H(g, k * 13 + q + 910) - 0.5) * 0.10
        end
        FIS[k] = f
    end
    -- passe 4 : ce qui ne depend que de g (et de c, P) calcule une fois, memes expressions qu'avant dans l'image
    for k, m in ipairs(LAM) do
        local d = Vector(cos(m.an), sin(m.an), 0)
        m.dx, m.dy = d.x, d.y                                   -- n = Vector(-d.y, d.x, 0) : n.x = -d.y, n.y = d.x exactement
    end
    local COQ, ETO, LOS = {}, {}, {}
    for k = 1, 18 do
        local an, el = S.H(g, k + 520) * 6.283, (S.H(g, k + 560) - 0.5) * 2.6
        local ax = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
        local e1, e2 = Y.Base(ax)
        COQ[k] = { ax = ax, e1 = e1, e2 = e2, sp = 1.1 + 0.6 * S.H(g, k + 600) }
    end
    for q = 1, 16 do
        local an, el = q / 16 * 2 * pi + S.H(g, q + 640), -0.05 + 1.2 * S.H(g, q + 680)
        local d = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
        ETO[q] = { d = d, x = P.x + d.x * 40, y = P.y + d.y * 40, z = P.z + d.z * 40, k = 0.6 + 0.4 * S.H(g, q + 720) }
    end
    for q = 1, 26 do
        local an, el = q / 26 * 2 * pi + S.H(g, q + 760) * 1.2, 0.05 + 1.15 * S.H(g, q + 800)
        local d = Vector(cos(an) * cos(el), sin(an) * cos(el), sin(el))
        LOS[q] = { dx = d.x, dy = d.y, dz = d.z, v = 1250 + 520 * S.H(g, q + 840), lg = 60 + 34 * S.H(g, q + 880) }
    end
    local LU220, LU120, LU280 = P + Z * 220, P + Z * 120, P + Z * 280
    local DC = Vector(c.x, c.y, sol)
    local c_x, c_y = c.x, c.y
    local s2 = false
    -- 05/12 (optimisation) : zone de l'explosion pour le crochet des effets (cl_fx.lua) : rien n'est dessine plus loin que 5 400 u de c
    -- (flash de 3 600 u : 280 + 14 + 3 600 x 1,415), ni que 2,14 rk + 1 600 (onde au sol, relief, sol), ni que 5 800 (gerbe geante) ;
    -- rayon pris : 7 000 + 2,5 rk. La secousse (effet de bord) passe dans « toujours » : elle part a la meme image, dessinee ou non.
    S.AjouterFX({ dur = 4.4, zc = Vector(c.x, c.y, c.z), zr = 7000 + 2.5 * rk,
        toujours = function(t) if t > 0.42 and not s2 then s2 = true S.Secouer(22, 1.2) end end,
        dessin = function(t, cam)
        local pr = S.Pres(cam, P, 120, 340)
        -- flash
        Y.Lueur(LU220, 3600 * (0.5 + 0.5 * L(0, 0.05, t)), COL_FL1, 0.45 * (1 - L(0.05, 0.8, t)), cam, true)
        Y.Lueur(LU120, 2000, COL_BOU2, 1.0 * (1 - L(0.04, 0.42, t)), cam, true)
        Y.Lueur(LU220, 760, COL_BOU2, 0.8 * (1 - L(0.06, 0.45, t)), cam, true)
        -- 1. mur d'onde de choc : 3 anneaux + lames verticales qui courent jusqu'au bord
        local SH = IsValid(e) and e.SolH or nil
        for q = 1, 2 do                                         -- 2 vagues de vent qui roulent vers l'exterieur
            local tq = t - AQ_T0[q]
            if tq > 0 and tq < 1.7 then
                local u = L(0, 1.15, tq) ^ 0.8
                local fw = 0.05 + AQ_FW[q] * u
                local hv = AQ_HV[q] * L(0, 0.14, tq) * (1 - 0.45 * u) * (1 - L(0.8, 1.6, tq))
                local av = (1 - L(0.65, 1.6, tq)) * pr
                local f0, f1 = max(fw - 0.34, 0.03), fw + 0.09
                CL_hv, CL_fw, CL_f0, CL_f1, CL_av = hv, fw, f0, f1, av
                local o = O_CL1
                o.R, o.r0, o.r1, o.rot, o.flux, o.H = rk, rk * f0, rk * f1, t * 0.9 + q, -t * 0.5, SH
                Y.Spirale(c, o)
                o = O_CL2
                o.R, o.r0, o.r1, o.rot, o.flux, o.H = rk, rk * f0, rk * f1, t * 1.3 + q, -t * 0.9, SH
                Y.Spirale(c, o)
                o = O_CL3
                o.R, o.r0, o.r1, o.rot, o.flux, o.H = rk, rk * f0, rk * f1, t * 1.6, -t * 1.2, SH
                Y.Spirale(c, o)
            end
        end
        local um = L(0.02, 0.80, t)
        local rm = 60 + (rk * 1.15 - 60) * um
        local am = (1 - L(0.20, 0.55, t)) * pr
        if am > 0.01 then
            for k = 1, 30 do
                local an = k / 30 * 2 * pi + S.H(g, k + 440) * 0.12
                local hh = (300 + 240 * S.H(g, k + 480)) * L(0.02, 0.16, t) * (1 - 0.45 * L(0.3, 0.85, t))
                local pts = Y.Ouvre(L_MUR)
                for q = 0, 12 do
                    local u = q / 12
                    local rr = rm - 90 * u * u + 40 * u
                    local aa = an + 0.06 * u
                    Y.Pt(pts, c_x + cos(aa) * rr, c_y + sin(aa) * rr, sol + 3 + hh * u, 86 * (1 - 0.4 * um) * max(sin(pi * (0.12 + 0.88 * u) ^ 0.9), 0) ^ 0.8 + 0.2, L(0, 0.06, u) * L(1, 0.7, u), -sin(aa), cos(aa), 0)
                end
                local o = O_MUR
                o.a, o.ou, o.reflet = am * 0.8, -t * 4 + k, k % 2 == 0 and 1 or 0
                Y.Brin(pts, cam, o)
            end
        end
        -- sol fendu : lames de vent qui jaillissent des fissures (la ligne de lumiere des fissures etait calculee sans etre dessinee)
        if t < 1.0 then
            for k, f in ipairs(FIS) do
                for q = 3, 12, 3 do
                    local tq = t - 0.02 - 0.24 * (q - 1) / 12
                    if tq > 0 and tq < 0.65 then
                        local h = (620 - 26 * q) * L(0, 0.10, tq)
                        local x, y, an = c_x + f[q][1], c_y + f[q][2], f[q][4]
                        local ca, sa = cos(an), sin(an)
                        local pen = ((q + k) % 2 * 2 - 1) * 110
                        local lam = Y.Ouvre(L_FIS)
                        for w = 0, 12 do
                            local v = w / 12
                            Y.Pt(lam, x + ca * 110 * v * v - sa * pen * v * v, y + sa * 110 * v * v + ca * pen * v * v, sol + 3 + h * v, 36 * max(sin(pi * (0.10 + 0.90 * v) ^ 0.9), 0) ^ 0.85 * (1 - 0.5 * L(0.2, 0.65, tq)) + 0.1, L(0, 0.05, v) * L(1, 0.75, v), -sa, ca, 0)
                        end
                        local o = O_FIS
                        o.a, o.ou, o.reflet, o.halo = (1 - L(0.22, 0.65, tq)) * pr, -tq * 5 + q, q % 2 == 0 and 1.2 or 0, q == 6 and 0.9 or 0
                        Y.Brin(lam, cam, o)
                    end
                end
            end
        end
        -- 2e onde (0,34 s apres)
        local t2 = t - 0.42
        if t2 > 0 and t2 < 1.4 then
            Y.Lueur(LU280, 1700, COL_FL2, 0.55 * (1 - L(0, 0.35, t2)), cam, true)
        end
        -- 2. coquille de rubans qui s'ouvre
        if t < 1.0 then
            local u = L(0, 0.7, t)
            local rs = 200 + 1500 * u
            local a = L(0, 0.04, t) * (1 - L(0.22, 1.0, t)) * pr
            for k = 1, 18 do
                local m, o = COQ[k], O_COQ
                o.a, o.ou, o.reflet, o.halo, o.tex = a * 0.85, t * 2 + k, k % 2 == 0 and 1.1 or 0, k % 3 == 0 and 0.8 or 0, k % 2 == 0 and "yu_ruban" or nil
                Y.Arc(P, m.e1, m.e2, m.ax, rs * 1.02, rs, k * 1.9 + t * 6, m.sp, 70 * (1 - 0.5 * u), cam, o)
            end
        end
        -- colonne geante qui perce le ciel
        if t < 2.3 then
            local mh = 3400 * L(-0.02, 0.26, t)
            local a = (1 - L(0.9, 2.3, t)) * pr
            for k = 1, 12 do
                local ph = k * 0.5236 + t * 5
                local pts = Y.Ouvre(L_COLN)
                for q = 0, 22 do
                    local u = q / 22
                    local r = (190 + 150 * L(0, 1.4, t)) * (0.75 + 0.25 * sin(u * 9 - t * 14 + k)) * (1 + 0.9 * u * u) * (k % 3 == 0 and 0.35 or 1)
                    local an = ph + u * 2.6
                    Y.Pt(pts, c_x + cos(an) * r, c_y + sin(an) * r, sol + 6 + mh * u, (k % 3 == 0 and 72 or 60) * max(sin(pi * (0.1 + 0.9 * u) ^ 1.1), 0) ^ 0.7 * (1 - 0.45 * L(0.6, 2.3, t)) + 0.2, L(0, 0.05, u) * L(1, 0.55, u), -sin(an), cos(an), 0)
                end
                local o = O_COLN
                o.a, o.ou, o.reflet, o.halo, o.rampe, o.tex = a * 0.9, -t * 4 + k, k % 2 == 0 and 1.2 or 0, k % 3 == 0 and 1 or 0, k % 3 == 0 and "blanc" or nil, k % 3 == 1 and "yu_ruban" or nil
                Y.Brin(pts, cam, o)
            end
        end
        -- 3. gerbe geante (filet : seulement k multiple de 6 ; avant, k = 3, 9, 15... appelaient Y.Filet sur une liste vide, sans effet)
        for k, m in ipairs(GER) do
            local tt = t - m.t0
            if tt > 0 and tt < 1.9 then
                local k1, k2 = L(-0.03, 0.15, tt), L(0.14, 1.9, tt)
                local a = (1 - L(0.65, 1.9, tt)) * pr
                local x0 = 20 + m.l * 0.55 * k2
                local lg = m.l * k1 * (1 - 0.30 * k2)
                local ce, se = cos(m.el), sin(m.el)
                local fil = k % 6 == 0
                local pts, f = Y.Ouvre(L_GER), fil and Y.Ouvre(L_GERF)
                for q = 0, 18 do
                    local s = q / 18
                    local r = x0 + lg * s
                    local an = m.an + m.c * (r / 1700) * (0.5 + 0.8 * k2) + 0.5 * k2
                    local rr = r * ce * (1 + 0.35 * s * k2)
                    local zz = r * se - 260 * k2 * s * s
                    local p = Y.Pt(pts, c_x + cos(an) * rr, c_y + sin(an) * rr, max(sol + 20 + zz, sol + 4), m.w * (1 - 0.35 * k2) * max(sin(pi * s ^ 0.85), 0) ^ 0.75 + 0.2, L(0, 0.15, s) * L(1, 0.7, s))
                    if fil then Y.Pt(f, p[1], p[2], p[3] + m.w * 0.4, 0.4 + 4.2 * (1 - k2) * max(sin(pi * s), 0), max(sin(pi * s), 0) ^ 0.5) end
                end
                local o = O_GER
                o.a, o.ou, o.reflet, o.halo, o.tex = a, tt * 2 + m.c, k % 2 == 0 and 1.2 or 0, k % 3 == 0 and 0.9 or 0, k % 3 == 1 and "yu_ruban" or nil
                Y.Brin(pts, cam, o)
                if fil then Y.Filet(f, cam, a) end
            end
        end
        -- 4. lames rasantes (direction d et normale n lues au declenchement : m.dx, m.dy)
        for k, m in ipairs(LAM) do
            local x1 = min(m.v * t, rk * 1.4)
            local x0 = max(x1 - m.l * (1 - 0.4 * L(0.2, 0.6, t)), 30)
            local a = (1 - L(0.40, 0.85, t)) * pr
            if x1 - x0 > 20 and a > 0.01 then
                local dx, dy = m.dx, m.dy
                local nx, ny = -dy, dx
                local fil = k % 2 == 0
                local pts, f = Y.Ouvre(L_RAS), fil and Y.Ouvre(L_RASF)
                for q = 0, 16 do
                    local u = q / 16
                    local x = x0 + (x1 - x0) * u
                    local cb = 54 * sin(pi * u) * ((k % 2) * 2 - 1)
                    local pf = max(sin(pi * u ^ 1.6), 0)
                    local p = Y.Pt(pts, c_x + dx * x + nx * cb, c_y + dy * x + ny * cb, sol + m.z + 18 * sin(pi * u), m.w * pf ^ 0.9 + 0.1, L(0, 0.3, u) * L(1, 0.94, u), 0, 0, 1)
                    if fil then Y.Pt(f, p[1], p[2], p[3] + m.w * 0.6 * pf, 0.4 + 4.4 * pf, max(sin(pi * u), 0) ^ 0.5) end
                end
                local o = O_RAS
                o.a, o.ou, o.reflet = a, t * 4 + k, k % 2 == 0 and 1.2 or 0
                Y.Brin(pts, cam, o)
                if fil then Y.Filet(f, cam, a) end
            end
        end
        -- 5. etoile geante
        if t < 0.5 then
            for q = 1, 16 do
                local m = ETO[q]
                Y.Pointe(m.x, m.y, m.z, m.d, (950 + 1150 * L(0, 0.07, t)) * m.k * (1 - 0.4 * L(0.14, 0.5, t)), 32, (1 - L(0.16, 0.5, t)) * pr, cam, "aig", 0.15)
            end
        end
        for q = 1, 26 do
            local m = LOS[q]
            local x = 60 + m.v * t * (1 - 0.22 * t)
            local dl = LOS_DL
            dl:SetUnpacked(m.dx + 0.5 * sin(t * 7 + q), m.dy + 0.5 * cos(t * 6 + q), m.dz + 0.3)
            dl:Normalize()
            Y.Losange(c_x + m.dx * x, c_y + m.dy * x, max(sol + 40 + m.dz * x - 130 * t * t, sol + 8), dl, m.lg, 14, (1 - L(1.0, 2.2, t)) * L(0, 0.05, t) * pr, cam)
        end
        -- 6. retombee : longs rubans qui tournent encore et s'effacent
        if t > 0.6 then
            local a = L(0.6, 1.1, t) * (1 - L(2.2, 4.2, t)) * 0.7 * pr
            for k = 1, 7 do
                local r = rk * (0.25 + 0.10 * k)
                RT_C:SetUnpacked(c_x, c_y, sol + 110 + 60 * k - 70 * L(0.6, 4.0, t))
                local o = O_RT
                o.a, o.ou, o.halo, o.tex = a, t + k, k % 2 == 0 and 0.5 or 0, k % 2 == 0 and "yu_ruban" or nil
                Y.Arc(RT_C, E1, k % 2 == 1 and RT_E2P or RT_E2M, Z, r * 1.05, r, k * 1.9 + t * (1.5 - 0.08 * k), 1.5, 24, cam, o)
            end
        end
    end, dist = function(t, cam)
        if t < 0.8 and S.DistAnneau then
            local u = L(0, 0.6, t)
            S.DistAnneau(DC, 60 + rk * 1.1 * u, 90 - 30 * u, 0.03 * (1 - L(0.3, 0.8, t)), 30)
        end
    end })
end
S.EVT.a_touche = function(e, i, pos, dir, sol)
    local g = (i * 37 + 11) % 997
    -- 05/12 (optimisation) : zone (cl_fx.lua) : l'enroulement reste a moins de 200 u de pos + 46 z (rayon <= 80 u, hauteur +-40)
    local pc = pos + Z * 46                                     -- passe 4 : calcule une fois (avant : un Vector neuf par image)
    S.AjouterFX({ dur = 0.9, zc = pos + Z * 46, zr = 500, dessin = function(t, cam) Y.Enroule(pc, t, 0.9, g, 5, cam, S.Pres(cam, pos, 40, 110), 46, 1) end })
end

-- ecran (Yuno) : DECOR assombri (avant les effets : le vent reste blanc lumineux), noir et blanc, flash
hook.Add("PostDrawOpaqueRenderables", "ArkFutonYU_A", function(prof, ciel, ciel3d)
    local p = S.PPA
    if ciel3d or (ciel and render.GetRenderTarget()) or prof or not p or CurTime() - p.t > 0.12 or p.s < 0.01 or not surface then return end
    cam.Start2D()
    surface.SetDrawColor(3, 10, 14, 150 * p.s)
    surface.DrawRect(0, 0, ScrW(), ScrH())
    cam.End2D()
end)
-- passe 4 (levier F) : table recyclee (memes 9 cles ; 6 constantes, 3 mises a jour a chaque image avant l'appel)
local CM_A = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkFutonYU_A", function()
    local p = S.PPA
    if not p or CurTime() - p.t > 0.12 then return end
    if p.f < 0.01 and p.nb < 0.01 then return end
    local nb = p.nb > 0.5
    CM_A["$pp_colour_brightness"] = nb and -0.10 or 0.24 * p.f
    CM_A["$pp_colour_contrast"] = nb and 2.1 or (1 + 0.25 * p.f)
    CM_A["$pp_colour_colour"] = nb and 0 or 1
    DrawColorModify(CM_A)
end)

