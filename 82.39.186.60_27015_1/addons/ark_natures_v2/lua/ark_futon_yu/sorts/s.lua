-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sorts/s.lua
-- Futon S (25/11/2026) « Vide total » (choix de Toshi : « le son se coupe, tout passe en noir et blanc, les gens montent au ralenti sans pouvoir bouger. Puis l'air revient d'un
-- coup et tout explose »). R 1 700 u (plus grand que le A). 1. le lanceur chasse l'air : souffle qui part dans tous les sens ; 2. VIDE (4 s) : silence, noir et blanc, le vent reste
-- FIGE en l'air, les gens montent au ralenti, figes ; un point de lumiere bat au centre ; 3. l'air revient de partout (vague qui se referme) ; 4. TOUT explose, couleurs, poussee. DA Yuno.
local S = ARK_FUTON_YU
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("futon/s", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = {}
S.SORTS.s = D
local T_B, T_V, T_R, T_K = 0.80, 1.12, 5.05, 5.55        -- souffle, vide, l'air revient, explosion
D.duree = 10.4
D.retard = 0.05
D.suivre = T_B + 0.3                                     -- 09/12 : le depart suit le lanceur pendant le geste (rubans)
local DIST, RZ = 1000, 1700
local HC = 190
local Z = Vector(0, 0, 1)

-- personne ne peut bouger dans le vide (partage : serveur + client)
hook.Add("StartCommand", "ArkFutonYU_Vide", function(p, cmd)
    if p.GetNWFloat and p:GetNWFloat("ArkFutonVide", 0) > CurTime() then
        cmd:ClearMovement()
        cmd:ClearButtons()
    end
end)

if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function GesteLanceur(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    local SONS_CHARGE = { "s_souffle_grave.wav", "s_tornade.wav", "s_goheki.wav", "s_whoosh.wav" }
    function D.Preparer(e, p)
        e:SetC1(S.PointVise(p, DIST))                                    -- 08/12 : au viseur, DIST au plus
        e.Etat = { dans = {} }
        timer.Simple(0.05, function() SonR(e, "s_souffle_grave.wav", 95, 96, 1) end)
        timer.Simple(0.30, function() SonR(e, "s_tornade.wav", 92, 112, 0.7) end)
        timer.Simple(0.05 + T_B - 0.25, function() if IsValid(p) then GesteLanceur(p, ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM or ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST, 0.7) end end)
        timer.Simple(0.05 + T_B, function() SonR(e, "s_goheki.wav", 100, 92, 1) SonR(e, "s_whoosh.wav", 95, 80, 1) end)
        -- SILENCE : on coupe nos propres sons
        timer.Simple(0.05 + T_V, function() if IsValid(e) and e.StopSound then for _, n in ipairs(SONS_CHARGE) do e:StopSound(S.SONS .. n) end end end)
        timer.Simple(0.05 + T_R + 0.05, function() SonR(e, "s_souffle_grave.wav", 100, 120, 1) SonR(e, "s_dash.wav", 98, 84, 1) end)
        timer.Simple(0.05 + T_K - 0.25, function() if IsValid(p) then GesteLanceur(p, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, 0.7) end end)
    end

    function D.Penser(e, t)
        local c, st = e:GetC1(), e.Etat
        if t >= T_V - 0.12 and t < T_K then
            for i, b in ipairs(S.Victimes(e:GetLanceur())) do
                local p = b:GetPos()
                local dx, dy = p.x - c.x, p.y - c.y
                local d = st.dans[b]
                local dedans = dx * dx + dy * dy < RZ * RZ and math.abs(p.z - c.z) < 700
                if d or dedans then
                    if not d then
                        d = { z = p.z, t = t }
                        st.dans[b] = d
                        hook.Run("ArkErm_Debug", "futon_yu s vide prend " .. b:Nick())
                    end
                    -- montee au ralenti, aucun mouvement possible
                    -- Arkaia : le vide est une prise ARK_CC (« stuck », duree_vide du panel, bornee a l'explosion). Refusee
                    -- ou ecoulee : la victime n'est plus figee ; si elle sort de la zone, l'explosion ne la suit plus.
                    if S.Tenu(e, b, "stuck", math.min(S.Valeur(e, "duree_vide", T_K - T_V + 0.12), T_K - t)) then
                        -- 06/12 soir : suspendue dans le vide, au ralenti (boucle de l'Atelier, une fois) tant qu'elle y est tenue
                        if d.anim == nil then d.anim = S.Boucle(b, "arkaia_atelier_nv2_futon_vide_suspendu") or false end
                        local v = b:GetVelocity()
                        local vz = 52 + 18 * math.sin(i * 2.3)
                        if t > T_R then vz = 6 end
                        if (b.OnGround and b:OnGround()) or p.z - d.z < 9 then vz = 270 end      -- elan (sinon recolle au sol), puis montee lente
                        b:SetVelocity(Vector(-v.x, -v.y, vz - v.z))
                        if b.SetNWFloat and (d.nw or 0) < CurTime() then
                            d.nw = CurTime() + 0.1
                            b:SetNWFloat("ArkFutonLeve", CurTime() + 0.3)
                            b:SetNWFloat("ArkFutonVide", CurTime() + 0.3)
                        end
                    else
                        S.FinBoucle(b, d.anim)                              -- plus tenue : elle n'est plus suspendue
                        d.anim = false
                        if not dedans then st.dans[b] = nil end
                    end
                end
            end
            -- 06/12 (Slayn : « Couper la communication vocale de tous les joueurs presents a l'interieur de la zone, lanceur compris ») :
            -- tout joueur dans la zone (lanceur et allies compris, pas seulement les victimes) ; ark_voice lit le champ (sv_voice.lua)
            if (st.voix or 0) <= CurTime() then
                st.voix = CurTime() + 0.1
                local fin = CurTime() + math.min(0.3, T_K - t + 0.05)
                for _, pl in ipairs(player.GetAll()) do
                    local p = pl:GetPos()
                    local dx, dy = p.x - c.x, p.y - c.y
                    if dx * dx + dy * dy < RZ * RZ and math.abs(p.z - c.z) < 700 then pl.ArkVoixCoupee = fin end
                end
            end
        end
        if t >= T_K and not st.k then
            st.k = true
            S.LacherTout(e)                                                 -- Arkaia : fin du vide, les prises tombent
            S.Evt("s_boum", e, 1, c, e:GetCap():Forward(), RZ)
            SonR(e, "s_goheki.wav", 115, 66, 1)
            SonR(e, "s_impact.wav", 115, 66, 1)
            SonR(e, "s_hit_lourd.wav", 112, 68, 1)
            SonR(e, "s_sol.wav", 110, 64, 1)
            for k = 1, 6 do timer.Simple(0.06 + 0.11 * k, function() SonR(e, k % 2 == 0 and "s_impact.wav" or "s_hit_lourd.wav", 106, 62 + 5 * k, 0.8) end) end
            timer.Simple(0.42, function() SonR(e, "s_goheki.wav", 110, 58, 1) end)
            local k = 0
            for b, d in pairs(st.dans) do
                S.FinBoucle(b, d.anim)                                      -- fin du vide : plus suspendue
                if S.Vise(e, b) then                                        -- Arkaia : vivant et encore une cible
                    k = k + 1
                    local v = b:GetPos() - c
                    local dh = Vector(v.x, v.y, 0)
                    if dh:Length() < 10 then dh = Vector(math.cos(k * 2.4), math.sin(k * 2.4), 0) end
                    dh:Normalize()
                    S.Coup(e, b, "s_explosion")                             -- Arkaia : degats de l'explosion
                    if b.SetNWFloat then b:SetNWFloat("ArkFutonVide", 0) b:SetNWFloat("ArkFutonLeve", CurTime() + 1.8) end
                    S.Evt("s_corps", e, 20 + k, b:WorldSpaceCenter(), dh, 0)
                    b:SetVelocity(dh * 1500 + Z * 620 - b:GetVelocity())
                    S.Projete(b, dh, 0.6, 620)
                    hook.Run("ArkErm_Debug", string.format("futon_yu s explose %s (monte de %d u)", b:Nick(), b:GetPos().z - d.z))
                end
            end
        end
    end
    return
end

-- ================================================================== CLIENT
local Y, L = S.Y, S.Lisse
local cos, sin, min, max, pi, floor, abs, exp = math.cos, math.sin, math.min, math.max, math.pi, math.floor, math.abs, math.exp
local E1, E2 = Vector(1, 0, 0), Vector(0, 1, 0)

-- temps « vu » : normal, puis presque arrete dans le vide
local function Lent(t)
    if t < T_V then return t end
    local tv = min(t, T_R) - T_V
    return T_V + 0.10 * (1 - exp(-tv * 4)) + 0.035 * tv
end

-- LE VENT FIGE : une explosion de vent arretee en plein vol. Rayons reguliers sur la demi-sphere + coquilles d'arcs + gerbe au sol. gr = ouverture, imp = retour
-- 05/12 (optimisation, passe 4, levier F) : plus de tables, fermetures ni Vector neufs par image (avant : ~1 600 tables et ~75 Vector
-- par image dans le vide). Options et points recycles (chaque table d'options recoit a chaque appel exactement les champs du
-- constructeur d'avant ; Y.Spirale et Y.Brin lisent pendant l'appel et ne gardent rien) ; les alphas des spirales lisent des upvalues
-- fixees juste avant l'appel. Distance camera -> point 12 : Vector recycle (SetUnpacked = meme arrondi que Vector()), puis
-- (point - cam) en place : chaque composante est exactement l'opposee de (cam - point), meme longueur au bit pres.
-- C = c + Z x HC : calcule par D.Dessiner (meme expression, meme c) et passe en argument.
local FG_a, FG_imp, FG_gr
local O_FG1 = { mat = "yu_spirale", R = RZ, r0 = RZ * 0.03, nr = 18, ns = 96, N = 9, m = 2, q = 0.55, z = 5, col = { 225, 250, 236 },
    alpha = function(f) return FG_a * 0.75 * (1 - FG_imp) * L(1.0, 0.45, f / max(FG_gr, 0.05)) end }
local O_FG2 = { mat = "yu_spirale", R = RZ, r0 = RZ * 0.03, nr = 16, ns = 96, N = 16, m = 3, q = 0.55, z = 9,
    alpha = function(f) return FG_a * 0.7 * (1 - FG_imp) * L(0.9, 0.3, f / max(FG_gr, 0.05)) end }
local O_FR = { ep = 0.35, ns = 8, vert = 1, fond = 0.4 }
local O_FC = { ep = 0.25, ns = 8, vert = 1, fond = 0.45 }
local L_FR, L_FC = Y.Liste(), Y.Liste()
local V_PM = Vector(0, 0, 0)
local function Fige(c, t, ts, g, cam, a, gr, imp, H, C)
    local ki = 1 - 0.97 * imp ^ 1.4
    local tw = ts * 0.22 + imp * 2.6
    local C_x, C_y, C_z, c_z = C.x, C.y, C.z, c.z
    -- gerbe au sol
    FG_a, FG_imp, FG_gr = a, imp, gr
    local o = O_FG1
    o.r1, o.rot, o.flux, o.H = RZ * max(gr * 1.02, 0.06), ts * 0.25, -ts * 0.3, H
    Y.Spirale(c, o)
    o = O_FG2
    o.r1, o.rot, o.flux, o.H = RZ * max(gr, 0.06), ts * 0.35, -ts * 0.4, H
    Y.Spirale(c, o)
    -- rayons : demi-sphere, pointe effilee vers l'exterieur, legere courbe toujours du meme cote
    for k = 1, 40 do
        local zz = (k - 0.5) / 40
        local el = math.asin(min(0.02 + 0.97 * zz, 0.99))
        local az = k * 2.39996 + tw
        local r1 = RZ * (0.42 + 0.50 * S.H(g, k)) * gr * ki
        local r0 = r1 * (0.10 + 0.22 * S.H(g, k + 50))
        local w = (16 + 34 * S.H(g, k + 100)) * (1 - 0.5 * imp) * (0.5 + 0.5 * gr)
        local pts = Y.Ouvre(L_FR)
        for i = 0, 20 do
            local u = i / 20
            local r = r0 + (r1 - r0) * u
            local a1, e1 = az + 0.34 * u * u, el * (1 - 0.10 * u * u)
            local ce = cos(e1)
            Y.Pt(pts, C_x + cos(a1) * ce * r, C_y + sin(a1) * ce * r, max(C_z + sin(e1) * r + 5 * sin(u * 7 + ts * 5 + k) - (1 - u) * 60, c_z + 8), w * max(sin(pi * u ^ 0.8), 0) ^ 0.85 + 0.15, L(0, 0.15, u) * L(1, 0.9, u))
        end
        local pm = pts[12]
        V_PM:SetUnpacked(pm[1], pm[2], pm[3])
        V_PM:Sub(cam)
        local pc = L(140, 520, V_PM:Length())
        local q = O_FR
        q.a, q.ou, q.reflet, q.halo = a * pc * (0.6 + 0.35 * S.H(g, k + 150)), -ts * 1.5 + k * 0.3, k % 2 == 0 and 1.2 or 0, k % 4 == 0 and 0.8 or 0
        Y.Brin(pts, cam, q)
    end
    -- coquilles : grands arcs de souffle, 3 rayons
    for k = 1, 30 do
        local co = k % 3
        local az = k * 0.8 + co * 0.5 + tw * (1 + 0.15 * co)
        local el = 0.04 + 0.95 * ((k * 0.618) % 1) ^ 1.6
        local r = RZ * (0.34 + 0.24 * co + 0.06 * S.H(g, k + 200)) * gr * ki
        local sp = 0.55 + 0.45 * S.H(g, k + 250)
        local w = (26 + 40 * S.H(g, k + 300)) * (1 - 0.5 * imp) * (0.55 + 0.25 * co)
        local pts = Y.Ouvre(L_FC)
        for i = 0, 22 do
            local u = i / 22
            local a1 = az + sp * u
            local e1 = el + 0.16 * sin(pi * u) - 0.10 * u
            local rr = r * (1 + 0.07 * sin(u * 5 + k))
            local ce = cos(e1)
            Y.Pt(pts, C_x + cos(a1) * ce * rr, C_y + sin(a1) * ce * rr, max(C_z + sin(e1) * rr, c_z + 8), w * max(sin(pi * u ^ 1.3), 0) ^ 0.8 + 0.15, L(0, 0.25, u) * L(1, 0.9, u))
        end
        local pm = pts[12]
        V_PM:SetUnpacked(pm[1], pm[2], pm[3])
        V_PM:Sub(cam)
        local pc = L(140, 520, V_PM:Length())
        local q = O_FC
        q.a, q.ou, q.reflet, q.halo, q.encre = a * pc * (0.5 + 0.35 * S.H(g, k + 350)), -ts * 1.5 + k, k % 2 == 0 and 1 or 0, k % 3 == 0 and 0.7 or 0, k % 4 == 0 and 1
        Y.Brin(pts, cam, q)
    end
end

-- 05/12 (passe 4, levier F) : options, points et Vector de travail recycles dans le dessin (memes champs, memes valeurs ;
-- Y.Arc, Y.Brin, Y.Filet, Y.Losange et Y.Pointe lisent pendant l'appel et ne gardent rien)
local COL_BL = { 255, 255, 252 }
local E2_20P, E2_20M = Vector(0, 1, 0.2), Vector(0, 1, -0.2)       -- 0,2 x ((k % 2) x 2 - 1) : +0,2 (k impair), -0,2 (k pair)
local E2_35P, E2_35M = Vector(0, 1, 0.35), Vector(0, 1, -0.35)
local AX_BAT = Vector(0, 0, 0.9) + E1 * 0.3                         -- meme expression qu'avant dans la boucle, calculee une fois
local V_W, V_D = Vector(0, 0, 0), Vector(0, 0, 0)
local O_S1 = { reflet = 1, halo = 0.6, ns = 8, vert = 1 }
local O_S2 = { ep = 0.3, ns = 7, reflet = 0.9, vert = 1 }
local O_BV = { reflet = 0.3, halo = 0, ns = 7 }
local O_POU = { ep = 0.5, ns = 6, reflet = 0.4, halo = 0 }
local O_BAT = { reflet = 0.4, halo = 0, ns = 6 }
local O_PF = { reflet = 0.8, halo = 0.4, ns = 7, vert = 1 }
local L_S2, L_BORD, L_POU = Y.Liste(), Y.Liste(), Y.Liste()
local SR_hv, SR_fw, SR_f0, SR_f1
local function SR_Rel(f) return SR_hv * exp(-((f - SR_fw) / 0.10) ^ 2) end
local function SR_Al(f) return L(SR_f0, SR_fw, f) * L(SR_f1, SR_fw + 0.08, f) end
local O_SR1 = { mat = "yu_spirale", R = RZ, nr = 14, ns = 96, N = 6, m = 4, q = 1.2, z = 6, relief = SR_Rel, col = { 205, 248, 226 }, alpha = function(f) return 0.85 * SR_Al(f) end }
local O_SR2 = { mat = "yu_spirale", R = RZ, nr = 16, ns = 96, N = 14, m = 5, q = 1.2, z = 11, relief = SR_Rel, alpha = function(f) return SR_Al(f) end }
function D.Dessiner(e, t, cam)
    local dep, cap = e:GetDepart(), e:GetCap()
    local g = e:GetGraine()
    local c = e:GetC1()
    local C = c + Z * HC
    if not e.SolH then e.SolH = Y.SolGrille(c, RZ * 1.05) end
    local H = e.SolH
    local ts = Lent(t)
    local imp = L(T_R, T_K, t)
    local c_x, c_y, c_z = c.x, c.y, c.z                 -- passe 4 : lus une fois (memes valeurs)
    -- etat de l'ecran
    do
        local pr = 1 - L(RZ * 1.15, RZ * 2.0, (cam - c):Length())
        local k = L(T_B + 0.06, T_V + 0.04, t)
        if t >= T_K then k = 0 end
        local p = S.PPV or {}                           -- passe 4 : table recyclee, memes 5 champs a chaque image
        p.t, p.nb, p.f, p.fr, p.bat = CurTime(), pr * k, (t >= T_K and t < T_K + 0.6) and pr * (1 - L(T_K, T_K + 0.28, t)) or 0, (t >= T_B and t < T_B + 0.1) and pr * 0.5 or 0, pr * k * exp(-(((t - T_V) % 1.0) / 0.12) ^ 2)
        S.PPV = p
    end
    -- le MONDE devient sombre avant de dessiner le vent (le vent reste blanc)
    if S.PPV.nb > 0.01 and surface and _G.cam and _G.cam.Start2D then
        _G.cam.Start2D()
        surface.SetDrawColor(0, 0, 0, 170 * S.PPV.nb)
        surface.DrawRect(0, 0, ScrW(), ScrH())
        _G.cam.End2D()
    end
    -- 1. le lanceur ramasse l'air
    if t < T_B + 0.3 then
        local a = L(0, 0.15, t) * (1 - L(T_B, T_B + 0.28, t))
        for k = 1, 7 do
            local r = (34 + 9 * k) * (1.35 - 0.7 * L(0, T_B, t)) + 60 * L(T_B, T_B + 0.28, t)
            local o = O_S1
            o.a, o.ou, o.encre, o.tex = a * 0.9, t * 2, k % 2 == 0 and 1, k % 2 == 1 and "yu_ruban" or nil
            Y.Arc(dep + Z * (4 + 11 * k), E1, k % 2 == 1 and E2_20P or E2_20M, Z, r * 1.15, r, k * 1.9 + t * (8 + 14 * t), 3.1 * L(0, 0.25, t), 6 + 3 * (k % 2), cam, o)
        end
        -- l'air de toute la zone file vers le centre
        local ac = L(0.05, 0.3, t) * (1 - L(T_B - 0.12, T_B, t))
        if ac > 0.01 then
            for k = 1, 26 do
                local an = k * 2.39996
                local r1 = RZ * (0.35 + 0.6 * S.H(g, k + 400))
                local ph = min(t / T_B * 1.5 - 0.4 * S.H(g, k + 420), 1.3)
                local pts = Y.Ouvre(L_S2)
                for i = 0, 16 do
                    local v = i / 16
                    local u = min(max(ph - 0.35 * (1 - v), 0), 1)
                    local r, aa = r1 * (1 - u) ^ 1.2 + 20, an + 1.1 * u
                    Y.Pt(pts, c_x + cos(aa) * r, c_y + sin(aa) * r, H(r, aa) + 14 + HC * 0.9 * u * u, (16 + 18 * S.H(g, k + 440)) * max(sin(pi * v ^ 1.4), 0) ^ 0.8 + 0.1, L(0, 0.3, v) * L(1, 0.9, v) * L(0, 0.05, u) * L(1, 0.9, u))
                end
                local o = O_S2
                o.a, o.ou, o.halo = ac * 0.7, -t * 3 + k, k % 3 == 0 and 0.6 or 0
                Y.Brin(pts, cam, o)
            end
        end
    end
    if t < T_B or t >= T_K + 0.03 then return end
    -- 2. le souffle part, puis se FIGE
    local gr = L(T_B, T_V + 0.05, t) ^ 0.7
    local a = L(T_B, T_B + 0.08, t)
    Fige(c, t, ts, g, cam, a, gr, imp, H, C)
    if t < T_V + 0.3 then
        Y.Lueur(C, 900, COL_BL, 0.9 * (1 - L(T_B, T_B + 0.3, t)), cam, true)
        Y.Lueur(C, 300, COL_BL, 0.8 * (1 - L(T_B + 0.05, T_V + 0.3, t)), cam, true)
    end
    -- bord du vide : ligne nette qui s'etend puis tient
    local fr = L(T_B, T_V + 0.06, t) ^ 0.8
    if fr > 0.03 and t < T_R then
        for q = 1, 2 do
            local pts = Y.Ouvre(L_BORD)
            for i = 0, 44 do
                local an = (i / 44 + (q - 1) * 0.5) * 2 * pi
                local r = RZ * fr
                Y.Pt(pts, c_x + cos(an) * r, c_y + sin(an) * r, H(r, an) + 6, 2.4, 1)
            end
            Y.Filet(pts, cam, a * 0.9)
        end
        V_W:SetUnpacked(c_x, c_y, c_z + 70)                 -- meme centre pour les 10 arcs (avant : 10 Vector identiques)
        local o = O_BV
        o.a, o.ou = a * 0.16, ts
        for k = 1, 10 do Y.Arc(V_W, E1, E2, Z, RZ * fr, RZ * fr, k * 0.628 + ts * 0.3, 0.58, 60, cam, o) end
    end
    local tv = t - T_V
    if tv > -0.1 then
        -- poussiere d'air qui monte tout doucement du sol
        local am = L(0, 0.6, tv) * (1 - imp)
        for k = 1, 34 do
            local an, r = S.H(g, k + 500) * 6.283, RZ * 0.92 * S.H(g, k + 520) ^ 0.6
            local x, y, z0 = c_x + cos(an) * r, c_y + sin(an) * r, H(r, an)
            local h = (60 + 260 * S.H(g, k + 540)) * L(0, 4, tv)
            local pts = Y.Ouvre(L_POU)
            for i = 0, 12 do
                local u = i / 12
                Y.Pt(pts, x + 14 * sin(u * 4 + k + ts * 3), y + 14 * cos(u * 3.4 + k * 2 + ts * 3), z0 + 4 + h * u, (5 + 8 * S.H(g, k + 560)) * max(sin(pi * u ^ 0.8), 0) ^ 0.8 + 0.1, L(0, 0.1, u) * L(1, 0.5, u))
            end
            local o = O_POU
            o.a, o.ou = am * 0.45, -ts * 2 + k
            Y.Brin(pts, cam, o)
        end
        -- losanges suspendus : montent et tournent au ralenti
        local C_x, C_y, C_z = C.x, C.y, C.z
        local d = V_D
        for k = 1, 46 do
            local an, r = S.H(g, k + 600) * 6.283, RZ * 0.9 * S.H(g, k + 620) ^ 0.6 * (1 - 0.96 * imp ^ 1.5)
            local z = H(r, an) + 12 + (40 + 420 * S.H(g, k + 640)) * L(-0.1, 4.2, tv) ^ 0.8
            z = z + (C_z - z) * imp ^ 1.5
            local q = k * 1.7 + tv * (0.25 + 0.3 * S.H(g, k + 660))
            d:SetUnpacked(sin(q) * 0.8, cos(q * 1.1) * 0.8, 0.7 + 0.3 * sin(q * 0.7))
            d:Normalize()
            Y.Losange(c_x + cos(an) * r, c_y + sin(an) * r, z, d, 20 + 34 * S.H(g, k + 680), 5 + 7 * S.H(g, k + 700), L(-0.1, 0.4, tv), cam)
        end
        -- le point qui bat au centre (1 battement par seconde)
        local b = exp(-((tv % 1.0) / 0.16) ^ 2)
        Y.Lueur(C, 40 + 60 * b + 120 * imp, COL_BL, 0.7 + 0.3 * b, cam)
        for k = 1, 8 do
            local an, el = k * 0.785 + ts * 2, 0.7 * sin(k * 2.4)
            d:SetUnpacked(cos(an) * cos(el), sin(an) * cos(el), sin(el))
            Y.Pointe(C_x, C_y, C_z, d, 50 + 70 * b + 160 * imp, 5, 0.8, cam, "aig", 0.12)
        end
        if tv > 0 and t < T_R then
            local u = (tv % 1.0)
            local rr = RZ * 0.9 * u
            V_W:SetUnpacked(c_x, c_y, c_z + 10)
            local o = O_BAT
            o.a = 0.4 * (1 - u) ^ 1.5
            for k = 1, 6 do Y.Arc(V_W, E1, E2, AX_BAT, rr, rr, k * 1.047, 1.2, 10 * (1 - u), cam, o) end
        end
        -- les gens figes : 3 fils de vent immobiles autour d'eux
        for i, p in ipairs(player.GetAll()) do
            if p.GetNWFloat and p:GetNWFloat("ArkFutonVide", 0) > CurTime() - 0.1 and p:Alive() then
                local q = p:GetPos()
                local q_x, q_y, q_z = q.x, q.y, q.z
                local o = O_PF
                o.a, o.ou = 0.8 * L(0, 0.4, tv), ts
                for k = 1, 3 do
                    V_W:SetUnpacked(q_x, q_y, q_z + 10 + 20 * k)
                    Y.Arc(V_W, E1, k % 2 == 1 and E2_35P or E2_35M, Z, 30 + 4 * k, 27 + 4 * k, k * 2 + i + ts * 2.5, 3.2, 3.4, cam, o)
                end
            end
        end
    end
    -- 3. l'air revient : une vague se referme de partout
    if imp > 0.001 then
        local fw = 1.04 - 0.98 * imp
        local f0, f1 = max(fw - 0.07, 0.03), fw + 0.42
        local hv = 520 * L(T_R, T_R + 0.12, t)
        SR_hv, SR_fw, SR_f0, SR_f1 = hv, fw, f0, f1
        local o = O_SR1
        o.r0, o.r1, o.rot, o.flux, o.H = RZ * f0, RZ * f1, t * 1.4, t * 1.2, H
        Y.Spirale(c, o)
        o = O_SR2
        o.r0, o.r1, o.rot, o.flux, o.H = RZ * f0, RZ * f1, t * 1.9, t * 1.9, H
        Y.Spirale(c, o)
        Y.Lueur(C, 500 * imp, COL_BL, 0.8 * imp, cam, true)
    end
end

-- ================================================================== TOUT EXPLOSE
-- passe 4 (levier F) : couleurs, options et points recycles (memes champs, memes valeurs) ; pos.x, pos.y lus une fois (pos fixe)
local COL_BM1 = { 110, 245, 170 }
local O_BM = { ep = 0.4, ns = 7, vert = 1, fond = 0.4 }
local L_BM = Y.Liste()
local function Boum(e, pos, sol, g, k, d, cor)
    local GB = Y.GerbePrep(g, Vector(1, 0, 0), { n = cor and 12 or 9, l = 70, w = 8, dur = 0.8, nf = cor and 8 or 5, k = k, encre = 1 })
    local p_x, p_y = pos.x, pos.y
    -- 05/12 (optimisation) : zone (cl_fx.lua) : tout reste a moins de 450 k + 100 u de pos (colonne 420 k, gerbe 1,5 x 237 k,
    -- flash 190 k x 1,415) ; rayon pris : 600 + 600 k. Aucun effet de bord dans ce dessin.
    S.AjouterFX({ dur = 1.3 + d, zc = pos, zr = 600 + 600 * k, dessin = function(t0, cam)
        local t = t0 - d
        if t < 0 then return end
        local pr = S.Pres(cam, pos, 60, 180)
        Y.Lueur(pos, 190 * k, COL_BM1, 0.35 * (1 - L(0.04, 0.4, t)) * pr, cam, true)
        Y.Lueur(pos, 100 * k, COL_BL, 1.0 * (1 - L(0.02, 0.24, t)) * pr, cam, true)
        Y.Gerbe(GB, pos, t, cam, pr)
        Y.Etoile(pos, t, g, 1.1 * k, cam, pr, sol)
        if not cor then
            local mh = 420 * k * L(-0.02, 0.2, t)
            local a = (1 - L(0.35, 1.0, t)) * pr
            for q = 1, 5 do
                local ph = q * 1.257 + t * 4
                local pts = Y.Ouvre(L_BM)
                for i = 0, 14 do
                    local u = i / 14
                    local r = (16 + 12 * u) * k * (0.8 + 0.2 * sin(u * 8 - t * 12 + q))
                    Y.Pt(pts, p_x + cos(ph + u * 2) * r, p_y + sin(ph + u * 2) * r, sol + 5 + mh * u, 13 * k * max(sin(pi * (0.1 + 0.9 * u) ^ 1.1), 0) ^ 0.7 * (1 - 0.4 * L(0.3, 1.0, t)), L(0, 0.05, u) * L(1, 0.55, u))
                end
                local o = O_BM
                o.a, o.ou, o.reflet, o.halo = a * 0.9, -t * 4 + q, q % 2 == 0 and 1 or 0, q == 1 and 0.9 or 0
                Y.Brin(pts, cam, o)
            end
        end
    end })
end

S.EVT.s_boum = function(e, i, c, dir, sol, rz)
    local g = math.random(1, 997)
    if S.EVT.a_claque then S.EVT.a_claque(e, i, c, dir, sol, rz) end
    S.Secouer(26, 1.6)
    local H = IsValid(e) and e.SolH or nil
    for k = 1, 14 do                                             -- toute la zone explose, du centre vers le bord
        local an, f = k * 2.39996 + S.H(g, k) * 0.5, 0.22 + 0.72 * (k / 14)
        local r = rz * f
        local z = H and H(r, an) or sol
        Boum(e, Vector(c.x + cos(an) * r, c.y + sin(an) * r, z + 60), z, g + k * 7, 2.0 + 0.9 * S.H(g, k + 30), 0.05 + 0.055 * k, false)
    end
end
S.EVT.s_corps = function(e, i, pos, dir, sol) Boum(e, pos, sol, i * 13 + 5, 1.1, 0.0, true) end

-- ecran : noir et blanc contraste dans le vide, flash et couleurs vives au retour ; son etouffe (DSP) pour ceux qui sont dedans
-- passe 4 (levier F) : table recyclee (memes 9 cles ; 6 constantes, 3 mises a jour a chaque image avant l'appel)
local CM_S = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkFutonYU_S", function()
    local p = S.PPV
    if not p or CurTime() - p.t > 0.12 then return end
    if p.nb < 0.01 and p.f < 0.01 and p.fr < 0.01 then return end
    CM_S["$pp_colour_brightness"] = -0.02 * p.nb + 0.03 * p.bat + 0.20 * p.f + 0.15 * p.fr
    CM_S["$pp_colour_contrast"] = 1 + 0.12 * p.nb + 0.15 * p.f
    CM_S["$pp_colour_colour"] = 1 - p.nb + 0.45 * p.f
    DrawColorModify(CM_S)
end)
hook.Add("Think", "ArkFutonYU_S", function()
    local p = S.PPV
    local muet = p and CurTime() - p.t < 0.2 and p.nb > 0.5
    if muet ~= S.VIDE_MUET then
        S.VIDE_MUET = muet
        local l = LocalPlayer()
        if IsValid(l) and l.SetDSP then l:SetDSP(muet and 14 or 0, true) end
    end
end)

