-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sorts/b.lua
-- Futon B (25/11/2026) « Javelot » (choix de Toshi : « tu le charges, il embroche une ligne et l'emporte jusqu'au mur. fait sa fait en sorte que si sa touche un mur sa stunt »)
-- 1. charge 1,25 s (visee libre) : le vent s'enroule autour d'un javelot qui grandit ; 2. il part, embroche tout ce qu'il croise et l'emporte ;
-- 3. MUR : il se plante, UN SEUL impact, colle au mur ; les gens restent cloues 1 s, puis le javelot se defait en vent et ils sont libres (pas de stun). Pas de mur : il eclate au bout, les gens sont projetes. DA Yuno.
local S = ARK_FUTON_YU
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("futon/b", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = {}
S.SORTS.b = D
local T_CH = 1.25
local V, MAXD = 1700, 2900
local LG = 600
local SLOT0, SLOTP = 150, 62              -- 1er embroche derriere la pointe, ecart entre deux
local T_PIN, T_DEF = 1.0, 0.5                  -- cloue au mur, puis le javelot se defait
-- 08/12 (Toshi : « vraiment complique de toucher ») : touche = distance de l'axe au CORPS (segment pieds-tete), plus a un
-- seul point a la taille. Avant : boite de +-70 u de cote, +-78 u en hauteur autour de pieds+36 (contenue dans la nouvelle, cible debout).
-- 90 u = l'enveloppe du vent affiche (fer 29 u, collier 38 u, trainees jusqu'a ~85 u de l'axe) et un peu plus ; reglable
-- au panel (rayon_touche, arbre ark_nv2/arbres/sh_futon.lua).
local RAYON_TOUCHE = 90
local RECUL_MAX = 120                          -- retard d'affichage : ecart max entre la cible vue par le lanceur et la vraie
D.duree = T_CH + MAXD / V + T_PIN + T_DEF + 2.6
D.retard = 0.05
local Z = Vector(0, 0, 1)

if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function GesteLanceur(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    function D.Preparer(e, p)
        e.Etat = { pris = {}, n = 0 }
        timer.Simple(0.05, function() SonR(e, "s_souffle_grave.wav", 84, 118, 0.9) end)
        timer.Simple(0.30, function() SonR(e, "s_tornade.wav", 78, 128, 0.5) end)
        timer.Simple(0.05 + T_CH - 0.17, function() SonR(e, "s_kunai_hit.wav", 84, 122, 0.8) end)
        timer.Simple(0.05 + T_CH - 0.24, function() if IsValid(p) then GesteLanceur(p, ACT_GMOD_GESTURE_ITEM_THROW or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, 0.8) end end)
        timer.Simple(0.05 + T_CH, function() SonR(e, "s_dash.wav", 95, 92, 1) SonR(e, "s_whoosh.wav", 92, 84, 1) end)
    end

    local function Marque(b, cle, d)
        if b.SetNWFloat then b:SetNWFloat(cle, d > 0 and CurTime() + d or 0) end
    end

    -- 08/12 : pieds en (vx, vy, vz) depuis la pointe, corps de hauteur h : le point du corps le plus proche de l'axe est-il
    -- a moins de rt de l'axe, dans la tranche ]xmin, 26[ le long du vol ? (composantes, aucun Vector)
    local function Touche(vx, vy, vz, h, Fx, Fy, Fz, rt, xmin)
        local x0 = vx * Fx + vy * Fy + vz * Fz
        local wx, wy, wz = vx - Fx * x0, vy - Fy * x0, vz - Fz * x0
        local ax, ay, az = -Fx * Fz, -Fy * Fz, 1 - Fz * Fz                 -- le haut, hors axe (|a|^2 = 1 - Fz^2 = az)
        local s = math.Clamp(-(wx * ax + wy * ay + wz * az) / math.max(az, 0.01), 0, h)
        local x = x0 + s * Fz
        wx, wy, wz = wx + ax * s, wy + ay * s, wz + az * s
        return x < 26 and x > xmin and wx * wx + wy * wy + wz * wz < rt * rt
    end
    -- le corps maintenant, ou la ou le lanceur le voit (les joueurs ont un leger retard a l'ecran : ping + interpolation,
    -- ret s, ecart borne a RECUL_MAX) : le javelot qui traverse la cible affichee la touche.
    local function Embroche(b, vx, vy, vz, Fx, Fy, Fz, rt, xmin, ret)
        local h = math.max(b:OBBMaxs().z, 24)                               -- 72 debout, 36 accroupi
        if Touche(vx, vy, vz, h, Fx, Fy, Fz, rt, xmin) then return true end
        local bv = b:GetVelocity()
        local ox, oy, oz = bv.x * ret, bv.y * ret, bv.z * ret
        local ol = math.sqrt(ox * ox + oy * oy + oz * oz)
        if ol < 1 then return false end
        if ol > RECUL_MAX then local k = RECUL_MAX / ol ox, oy, oz = ox * k, oy * k, oz * k end
        return Touche(vx - ox, vy - oy, vz - oz, h, Fx, Fy, Fz, rt, xmin)
    end

    function D.Penser(e, t)
        local st = e.Etat
        local lan = e:GetLanceur()
        if t < T_CH or st.fin then return end
        if not st.F then
            if not IsValid(lan) or not lan:Alive() then st.fin = true return end
            local a = lan:EyeAngles()
            st.F = Angle(math.Clamp(a.p or 0, -35, 30), a.y, 0):Forward()
            st.p0 = lan:GetPos() + Z * 66 + st.F * 40
            st.d, st.dz, st.t = 0, 0, t
            st.prec = lan:GetPos() + Z * 60
            e:SetC2(st.p0)
            e:SetC3(st.F)
        end
        local F = st.F
        local dt = math.Clamp(t - st.t, 0, 0.1)
        st.t = t
        local R = Vector(F.y, -F.x, 0)
        R:Normalize()

        -- ------------------------------------------------ plante dans un mur : les gens restent cloues
        if st.mp then
            local k = 0
            for _, b in ipairs(st.file) do
                if IsValid(b) and b:Alive() and S.Tenu(e, b) then           -- Arkaia : seulement ceux que la prise ARK_CC tient
                    k = k + 1
                    local cible = st.mp - F * (24 + 42 * (k - 1)) - Z * 38
                    cible.z = math.max(cible.z, S.Sol(b:GetPos()) + 6)
                    local w = cible - b:GetPos()
                    local l = w:Length()
                    local v = l > 0.5 and w * (math.min(l * 9, 460) / l) or Vector(0, 0, 0)
                    if b.OnGround and b:OnGround() and w.z > 8 then v.z = 260 end
                    b:SetVelocity(v - b:GetVelocity())
                    if (st.nw or 0) < CurTime() then Marque(b, "ArkFutonLeve", 0.3) Marque(b, "ArkFutonVide", 0.3) end
                end
            end
            if (st.nw or 0) < CurTime() then st.nw = CurTime() + 0.1 end
            if t - st.tm >= T_PIN then
                st.fin = true
                S.Evt("b_lache", e, 2, st.mp, F, 0)
                SonR(e, "s_senpu.wav", 82, 118, 0.6)
                for _, b in ipairs(st.file) do
                    local tenu = S.Tenu(e, b)                               -- Arkaia : lache, son controle ARK_CC tombe
                    S.Lacher(e, b, true)
                    if tenu and IsValid(b) and b:Alive() then
                        Marque(b, "ArkFutonLeve", 0)
                        Marque(b, "ArkFutonVide", 0)
                        b:SetVelocity(-F * 40 + Z * 30 - b:GetVelocity())
                        hook.Run("ArkErm_Debug", "futon_yu b javelot lache " .. b:Nick())
                    end
                end
            end
            return
        end

        -- ------------------------------------------------ vol : tout droit ; il suit le relief si on vise a plat
        local prec = st.prec
        st.d = st.d + V * dt
        local pos = st.p0 + F * st.d + Z * st.dz
        local rase = F.z > -0.25
        if rase then
            local sol = S.Sol(pos)
            if pos.z < sol + 50 then st.dz = st.dz + (sol + 50 - pos.z) * math.min(1, dt * 22) end
            pos = st.p0 + F * st.d + Z * st.dz
        end
        st.prec = pos
        e:SetC4(Vector(0, 0, st.dz))
        local choc, mur
        local tr = util.TraceLine({ start = prec, endpos = pos + F * 22, mask = MASK_SOLID, filter = function(x)
            return not (x == e or x:IsPlayer() or (x.IsNPC and x:IsNPC()) or (x.IsNextBot and x:IsNextBot()))
        end })
        if tr.Hit and tr.HitNormal and not tr.StartSolid then
            if math.abs(tr.HitNormal.z) < 0.6 then choc, mur = tr.HitPos, true
            elseif not rase then choc = tr.HitPos end
        end
        -- il embroche tous ceux qu'il croise
        -- 06/12 (dechets serveur) : v et w en composantes (Z = haut), au lieu de 6 Vector par victime.
        local Fx, Fy, Fz = F.x, F.y, F.z
        -- 08/12 : rayon au corps (panel), tranche allongee au tick lent (dt borne a 0,1 s = 170 u : plus de trou entre deux
        -- tests), retard d'affichage du lanceur (ping + ~0,1 s d'interpolation, 0,3 s au plus)
        local rt = S.Valeur(e, "rayon_touche", RAYON_TOUCHE)
        local xmin = -math.max(130, V * dt + 26)
        local ret = IsValid(lan) and math.Clamp(lan:Ping() / 1000 + 0.1, 0, 0.3) or 0
        local loin = (rt - xmin + 150 + RECUL_MAX) ^ 2
        for _, b in ipairs(S.Victimes(lan)) do
            if not st.pris[b] then
                local bp = b:GetPos()
                local vx, vy, vz = bp.x - pos.x, bp.y - pos.y, bp.z - pos.z
                if vx * vx + vy * vy + vz * vz < loin and Embroche(b, vx, vy, vz, Fx, Fy, Fz, rt, xmin, ret) then
                    st.n = st.n + 1
                    st.pris[b] = st.n
                    st.file = st.file or {}
                    st.file[st.n] = b
                    -- Arkaia : degats de la prise, et prise ARK_CC (« stuck » : le kit efface deja ses touches ;
                    -- duree_prise du panel, bornee au vol restant + le clouage). Refusee : embroche mais pas emporte.
                    S.Coup(e, b, "b_prise", true)
                    S.Tenu(e, b, "stuck", math.min(S.Valeur(e, "duree_prise", MAXD / V + T_PIN), (MAXD - st.d) / V + T_PIN))
                    S.Evt("b_prise", e, 10 + st.n, b:GetPos() + Z * 40, F, 0)
                    SonR(e, "s_kunai_hit.wav", 92, 84 + 6 * st.n, 1)
                    SonR(e, "s_impact.wav", 88, 96 + 4 * st.n, 0.7)
                    S.Reaction(b, "arkaia_m_beaten_stagger_belly", 0.4)
                    hook.Run("ArkErm_Debug", "futon_yu b javelot embroche " .. b:Nick())
                end
            end
        end
        -- il les emporte, en file le long de la hampe
        for b, k in pairs(st.pris) do
            if IsValid(b) and b:Alive() and S.Tenu(e, b) then               -- Arkaia : tenu par sa prise ARK_CC
                local p = b:GetPos()
                local v = p + Z * 38 - pos
                local x = v:Dot(F)
                local w = v - F * x
                local vx = V + math.Clamp((-(SLOT0 + SLOTP * (st.n - k)) - x) * 9, -1300, 900)
                local dv = F * vx - R * math.Clamp(w:Dot(R) * 8, -500, 500)
                dv.z = dv.z + math.Clamp(-w.z * 8, -300, 320)
                if b.OnGround and b:OnGround() then dv.z = 262 end
                b:SetVelocity(dv - b:GetVelocity())
                if (b.ArkFutonNW or 0) < CurTime() then
                    b.ArkFutonNW = CurTime() + 0.1
                    Marque(b, "ArkFutonLeve", 0.3)
                    Marque(b, "ArkFutonVide", 0.3)
                end
            end
        end
        if choc and mur then
            st.mp, st.tm, st.file = choc, t, st.file or {}
            local f2 = {}
            for _, b in ipairs(st.file) do if IsValid(b) then f2[#f2 + 1] = b end end
            table.sort(f2, function(a, b) return a:GetPos():Dot(F) > b:GetPos():Dot(F) end)      -- le plus pres du mur d'abord
            st.file = f2
            S.Evt("b_mur", e, 1, choc, tr.HitNormal, (choc - st.p0):Dot(F))
            timer.Simple(0.09, function()
                SonR(e, "s_goheki.wav", 108, 84, 1)
                SonR(e, "s_hit_lourd.wav", 108, 78, 1)
                SonR(e, "s_sol.wav", 104, 80, 1)
            end)
            for _, b in ipairs(st.file) do
                if IsValid(b) and S.Tenu(e, b) then                         -- Arkaia : ceux qui sont arrives au mur
                    S.Coup(e, b, "b_mur", true)                             -- Arkaia : degats de l'impact
                    S.Reaction(b, "arkaia_m_beaten_upfront_head", 0.5)
                    hook.Run("ArkErm_Debug", string.format("futon_yu b javelot cloue %s au mur (a %d u, vitesse %d)", b:Nick(), (st.mp - b:GetPos()):Dot(F), b:GetVelocity():Length()))
                end
            end
        elseif choc or st.d >= MAXD then
            st.fin = true
            S.Evt("b_fin", e, 3, choc or pos, F, st.d)
            timer.Simple(0.09, function() SonR(e, "s_impact.wav", 100, 84, 1) SonR(e, "s_hit_lourd.wav", 98, 90, 1) end)
            for _, b in ipairs(st.file or {}) do
                local tenu = S.Tenu(e, b)                                   -- Arkaia : seulement ceux qu'il emportait encore
                S.Lacher(e, b, true)
                if tenu and IsValid(b) and b:Alive() then
                    S.Coup(e, b, "b_fin", true)                             -- Arkaia : degats de l'eclat
                    Marque(b, "ArkFutonVide", 0)
                    Marque(b, "ArkFutonLeve", 0.7)
                    b:SetVelocity(F * 760 + Z * 320 - b:GetVelocity())
                    hook.Run("ArkErm_Debug", "futon_yu b javelot projette " .. b:Nick())
                end
            end
        end
    end
    return
end

-- ================================================================== CLIENT
local Y, L = S.Y, S.Lisse
local cos, sin, min, max, pi, abs, exp = math.cos, math.sin, math.min, math.max, math.pi, math.abs, math.exp
local E1, E2 = Vector(1, 0, 0), Vector(0, 1, 0)
local SPJ = S.Spine()
-- 08/12 soir (FPS en guerre, relais : le Javelot alloue 14 a 24 Ko par dessin chez les joueurs) : options des appels et points
-- des rubans dans des tables RECYCLEES, une par site d'appel (memes champs a chaque appel, lues tout de suite par Y.Corps,
-- Y.Brin, Y.Arc ou Y.Filet, qui ne les gardent pas) ; axes du javelot et centre du collier dans des Vector recycles ;
-- comparateur de la poussiere pose une fois. Memes valeurs aux memes champs : meme image.
local OPT = {}
local function Op(cle)
    local t = OPT[cle]
    if not t then t = {} OPT[cle] = t end
    return t
end
local O1, O2, VCOL = Vector(), Vector(), Vector()
local function PlusLoin(x, y) return x[8] > y[8] end

-- LE JAVELOT : pointe P, direction F, longueur lg, k = puissance, ph = temps (rotation), vib = tremblement de la hampe
local function Lance(P, F, lg, k, a, ph, cam, g, vib)
    if a <= 0.01 then return end
    local e1, e2 = Y.Base(F)
    vib = vib or 0
    local function Pt(x, r, an)
        local q = vib * (x / lg) ^ 2 * sin(ph * 46 - x * 0.006)
        local ca, sa = cos(an) * r + q, sin(an) * r + q * 0.4
        return P.x - F.x * x + e1.x * ca + e2.x * sa, P.y - F.y * x + e1.y * ca + e2.y * sa, P.z - F.z * x + e1.z * ca + e2.z * sa
    end
    local fer = 200 * (0.45 + 0.55 * k)
    local gr = 0.35 + 0.65 * k
    local tour = ph * 3.2
    local o1 = O1 o1:SetUnpacked(e1.x * cos(tour) + e2.x * sin(tour), e1.y * cos(tour) + e2.y * sin(tour), e1.z * cos(tour) + e2.z * sin(tour))
    local o2 = O2 o2:SetUnpacked(e2.x * cos(tour) - e1.x * sin(tour), e2.y * cos(tour) - e1.y * sin(tour), e2.z * cos(tour) - e1.z * sin(tour))
    -- hampe : cylindre plein, droit, effile a l'arriere
    SPJ.n = 0
    for i = 0, 22 do
        local u = i / 22
        local x = lg - (lg - fer * 0.62) * u
        local px, py, pz = Pt(x, 0, 0)
        local r = (1.8 + 3.8 * L(0, 0.35, u)) * gr
        S.SpineAjouter(SPJ, px, py, pz, o1.x, o1.y, o1.z, o2.x, o2.y, o2.z, r, r, u * lg, L(0, 0.08, u))
    end
    do local O = Op("hampe_v") O.a, O.tex, O.rampe, O.halo, O.kh, O.vert = a * 0.5, "fv_voile", "yuno", 1.0, 0.8, 1 Y.Corps(SPJ, 12, cam, O) end
    do local O = Op("hampe") O.a, O.tex, O.rampe, O.halo, O.vert, O.reflet, O.eu, O.ou, O.fond = a, "yu_brin", "yuno", 0, 1, 1.2, 150, -ph * 3, 0.35 Y.Corps(SPJ, 12, cam, O) end
    -- fer : 2 lames croisees en feuille, barbes a la base
    for q = 1, 2 do
        local w1, w2 = q == 1 and o1 or o2, q == 1 and o2 or o1
        local gros = q == 1 and 1 or 0.62
        SPJ.n = 0
        for i = 0, 30 do
            local u = i / 30                                              -- 0 barbe -> 1 pointe
            local x = fer * (1 - u)
            local pr = u < 0.10 and (0.45 + 0.55 * (u / 0.10)) or ((1 - (u - 0.10) / 0.90) ^ 0.82)
            local creux = u < 0.10 and -26 * gr * (1 - u / 0.10) or 0
            local px, py, pz = Pt(x - creux * 0.4, 0, 0)
            S.SpineAjouter(SPJ, px, py, pz, w1.x, w1.y, w1.z, w2.x, w2.y, w2.z, 29 * gr * gros * pr + 0.2, (2.0 + 4.2 * pr) * gr, u * fer, 1)
        end
        do local O = Op("fer_v") O.a, O.tex, O.rampe, O.halo, O.kh, O.vert = a * 0.42, "fv_voile", "yuno", 1.0, 0.7, 1 Y.Corps(SPJ, 18, cam, O) end
        do local O = Op("fer") O.a, O.tex, O.rampe, O.halo, O.vert, O.reflet, O.eu, O.ou, O.fond = a, "yu_vent", "yuno", 0, 1, 1.4, 170, -ph * 2.5 + q * 0.37, 0.4 Y.Corps(SPJ, 18, cam, O) end
        -- aretes nettes
        for sg = -1, 1, 2 do
            local f = S.PtsListe("sorts/b:arete")
            for i = 0, 16 do
                local u = 0.10 + 0.90 * i / 16
                local x = fer * (1 - u)
                local w = 29 * gr * gros * (1 - (u - 0.10) / 0.90) ^ 0.82 * sg
                local px, py, pz = Pt(x, 0, 0)
                S.Pt(f, px + w1.x * w, py + w1.y * w, pz + w1.z * w, 0.7 * gr, 1)
            end
            Y.Filet(f, cam, a * 0.95)
        end
    end
    -- vent : 2 rubans fins en helice serree + pennes a l'arriere
    for q = 1, 2 do
        local h = S.PtsListe("sorts/b:helice")
        for i = 0, 40 do
            local u = i / 40
            local x = lg * 0.97 - (lg * 0.97 - fer * 0.9) * u
            local sn = max(sin(pi * u), 0)
            local px, py, pz = Pt(x, (7 + 7 * sn) * gr, q * pi + x * 0.034 - ph * 13)
            S.Pt(h, px, py, pz, (1.2 + 2.0 * sn) * gr, L(0, 0.15, u) * L(1, 0.9, u))
        end
        do local O = Op("helice") O.a, O.ep, O.ns, O.ou, O.reflet, O.halo, O.vert = a * 0.9, 0.4, 6, -ph * 3 + q, 0.9, 0.5, 1 Y.Brin(h, cam, O) end
    end
    for q = 1, 4 do
        local h = S.PtsListe("sorts/b:pennes")
        for i = 0, 12 do
            local u = i / 12
            local x = lg * (0.80 + 0.36 * u)
            local px, py, pz = Pt(x, (5 + 26 * u ^ 1.4) * gr + 3 * sin(u * 6 - ph * 18 + q) * u, q * pi / 2 + tour * 0.5 + u * 0.8)
            S.Pt(h, px, py, pz, 6.5 * gr * max(sin(pi * u ^ 0.7), 0) ^ 0.8 + 0.1, L(0, 0.15, u) * L(1, 0.6, u))
        end
        do local O = Op("pennes") O.a, O.ep, O.ns, O.ou, O.reflet, O.halo, O.vert = a * 0.85, 0.25, 7, -ph * 3 + q, 1, 0.6, 1 Y.Brin(h, cam, O) end
    end
    -- collier de vent a la base du fer
    for q = 1, 3 do
        local rr = (20 + 6 * q) * gr
        local px, py, pz = Pt(fer * (0.98 + 0.07 * q), 0, 0)
        VCOL:SetUnpacked(px, py, pz)
        do local O = Op("collier") O.a, O.ou, O.reflet, O.halo, O.ns, O.vert = a * 0.85, ph * 2 + q, 0.9, 0.5, 7, 1 Y.Arc(VCOL, e1, e2, F, rr * 1.04, rr, q * 2.1 - ph * 10, 3.0, 2.8 * gr, cam, O) end
    end
    local px, py, pz = Pt(0, 0, 0)
    Y.Lueur(Vector(Pt(fer * 0.45, 0, 0)), 70 * gr, { 190, 255, 220 }, 0.22 * a, cam)
    Y.Lueur(Vector(px, py, pz), 26 + 22 * k, { 255, 255, 252 }, 0.7 * a, cam)
end

-- trajet : distance reelle, puis recalee sur les gens affiches (les joueurs ont un leger retard a l'ecran)
local function Geo(e, t)
    local p0, F = e:GetC2(), e:GetC3()
    if F:LengthSqr() < 0.1 then
        F = e:GetCap():Forward()
        p0 = e:GetDepart() + Z * 66 + F * 40
    end
    local age = t - T_CH
    local d = min(V * age, MAXD)
    local ft = FrameTime and FrameTime() or 0.016
    local dzc = e:GetC4().z
    e.JZ = (e.JZ or 0) + (dzc - (e.JZ or 0)) * min(1, ft * 20)
    local P = p0 + F * d + Z * e.JZ
    local xm
    if not e.ImpT then
        for _, b in ipairs(player.GetAll()) do
            if b ~= e:GetLanceur() and b.GetNWFloat and b:GetNWFloat("ArkFutonLeve", 0) > CurTime() - 0.1 then
                local v = b:GetPos() + Z * 38 - P
                local x = v:Dot(F)
                local w = v - F * x
                if w:Length() < 130 and x < 60 and x > -760 and (not xm or x > xm) then xm = x end
            end
        end
        local cible = xm and math.Clamp(-xm - SLOT0, 0, 330) or 0
        e.JOff = (e.JOff or 0) + (cible - (e.JOff or 0)) * min(1, ft * 12)
    end
    d = d - (e.JOff or 0)
    return p0, F, d, age
end

-- ================================================================== IMPACT (v2) : briques
local VM = Vector()
-- nappe de vent (feuille en spirale logarithmique) sur un plan quelconque : centre c, axes u1 u2, normale n
-- 05/12 (optimisation) : comme Y.Spirale (cl_yuno_fx.lua) : chaque sommet de la grille calcule une fois (avant : 4 fois), memes
-- expressions, tableaux recycles ; bandes entre deux anneaux d'alpha exactement 0 sautees (yu_spirale et yu_spirale_b :
-- $translucent + $vertexalpha, alpha 0 -> rien ; NappePlan est toujours en mode alpha). Ordre des quads garde, compte exact.
local NP_R, NP_A, NP_Z, NP_X, NP_Y, NP_ZZ, NP_U, NP_V, NP_B = {}, {}, {}, {}, {}, {}, {}, {}, {}
local NUL_NP = { yu_spirale = true }
local NP_O, NP_Q, NP_CO, NP_SI = {}, {}, {}, {}    -- 05/12 (optimisation, passe 2) : codes de pyramide, quads gardes, cos / sin (recycles)
local BLANC = { 255, 255, 255 }
local function NappePlan(c, u1, u2, n, o)
    local nr, ns = o.nr or 34, o.ns or 96
    local q, N, m = o.q or 0.6, o.N or 14, o.m or 3
    local pu = -m / (2 * pi * max(q, 0.35))
    local col = o.col or BLANC
    local Pr, Pa, Pz, tot = NP_R, NP_A, NP_Z, 0
    for i = 0, nr do
        local r = o.r0 + (o.r1 - o.r0) * (i / nr) ^ 1.5
        Pr[i] = r
        Pa[i] = min(max(o.alpha(r / o.R), 0), 1)
        Pz[i] = (o.z or 4) + (o.relief and o.relief(r / o.R) or 0)
        tot = tot + Pa[i]
    end
    if tot < 0.02 then return end
    local mat = o.mat or "yu_spirale"
    render.SetMaterial(S.Mat(mat))
    local saut, nb = NUL_NP[mat], 0
    for i = 0, nr - 1 do
        local garde = not (saut and Pa[i] == 0 and Pa[i + 1] == 0)
        NP_B[i] = garde
        if garde then nb = nb + 1 end
    end
    if nb == 0 then return end
    local W = ns + 1
    local rot, flux, R = o.rot or 0, o.flux or 0, o.R
    -- 05/12 (optimisation, passe 2) : code de pyramide de chaque sommet (S.Code) ; un quad dont les 4 codes ont un bit commun est
    -- entierement hors champ : saute. Ordre des autres garde, compte du mesh.Begin exact.
    local VUE, band, Code = S.VUE, S.band, S.Code
    local cul = VUE.ok
    for kk = 0, ns do                               -- cos / sin de chaque meridien une fois par appel (avant : par sommet), memes expressions
        local an = kk / ns * 2 * pi
        NP_CO[kk], NP_SI[kk] = cos(an), sin(an)
    end
    for ii = 0, nr do
        if (ii < nr and NP_B[ii]) or (ii > 0 and NP_B[ii - 1]) then             -- anneau utilise par une bande dessinee
            local r, z = Pr[ii], Pz[ii]
            local sl = math.log(r / R)
            local b = ii * W + 1
            for kk = 0, ns do
                local an = kk / ns * 2 * pi
                local ca, sa = NP_CO[kk] * r, NP_SI[kk] * r
                local th = an - rot
                local id = b + kk
                NP_X[id], NP_Y[id], NP_ZZ[id] = c.x + u1.x * ca + u2.x * sa + n.x * z, c.y + u1.y * ca + u2.y * sa + n.y * z, c.z + u1.z * ca + u2.z * sa + n.z * z
                NP_U[id], NP_V[id] = m * th / (2 * pi) + pu * sl - flux, N * (th + q * sl) / (2 * pi)
                if cul then NP_O[id] = Code(NP_X[id], NP_Y[id], NP_ZZ[id], 0) end
            end
        end
    end
    local nq = 0
    for i = 0, nr - 1 do
        if NP_B[i] then
            local b = i * W + 1
            for k = 0, ns - 1 do
                local id = b + k
                if not cul or band(band(NP_O[id], NP_O[id + 1]), band(NP_O[id + W + 1], NP_O[id + W])) == 0 then nq = nq + 1 NP_Q[nq] = id end
            end
        end
    end
    if nq == 0 then return end
    mesh.Begin(MATERIAL_QUADS, nq)
    for qq = 1, nq do
        local i1 = NP_Q[qq]
        local ib = math.floor((i1 - 1) / W)              -- anneau i du quad
        for v = 1, 4 do                                  -- (i, k), (i, k + 1), (i + 1, k + 1), (i + 1, k) : meme ordre qu'avant
            local id = (v == 1 and i1) or (v == 2 and i1 + 1) or (v == 3 and i1 + W + 1) or (i1 + W)
            local ii = (v <= 2) and ib or ib + 1
            VM:SetUnpacked(NP_X[id], NP_Y[id], NP_ZZ[id])
            mesh.Position(VM)
            mesh.TexCoord(0, NP_U[id], NP_V[id])
            mesh.Color(col[1], col[2], col[3], 255 * Pa[ii])
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end
-- couronne REGULIERE de lames de vent autour d'un axe : nb lames, angle d'ouverture el (0 = au ras du plan), longueur lg, largeur w
local function Lames(c, u1, u2, n, t, cam, o)
    local av = L(0, o.t1 or 0.13, t) ^ 0.55                    -- pointe
    local ar = L(o.t2 or 0.10, o.t3 or 0.48, t) ^ 0.8          -- queue qui rattrape
    if ar > 0.97 then return end
    local ce, se = cos(o.el), sin(o.el)
    for k = 1, o.nb do
        local an = (k + (o.dec or 0)) / o.nb * 2 * pi + (S.H(o.g, k) - 0.5) * 0.10
        local lg = o.lg * (0.88 + 0.24 * S.H(o.g, k + 30))
        local dx, dy, dz = u1.x * cos(an) + u2.x * sin(an), u1.y * cos(an) + u2.y * sin(an), u1.z * cos(an) + u2.z * sin(an)
        local tx, ty, tz = -u1.x * sin(an) + u2.x * cos(an), -u1.y * sin(an) + u2.y * cos(an), -u1.z * sin(an) + u2.z * cos(an)
        local pts = S.PtsListe("sorts/b:lames")
        for i = 0, 16 do
            local u = i / 16
            local x = (ar + (av - ar) * u)
            local r = (o.r0 or 16) + lg * ce * x
            local h = lg * se * x ^ 1.25
            local tw = (o.tors or 0.10) * lg * x * x
            local pf = max(sin(pi * u ^ 1.35), 0) ^ 0.85
            S.Pt(pts, c.x + dx * r + n.x * h + tx * tw, c.y + dy * r + n.y * h + ty * tw, c.z + dz * r + n.z * h + tz * tw, o.w * pf * (1 - 0.55 * ar) + 0.15, L(0, 0.22, u), tx, ty, tz)
        end
        do local O = Op("lames") O.a, O.ep, O.ns, O.ou, O.reflet, O.halo, O.vert, O.fond = (o.a or 1) * (1 - L(0.75, 0.97, ar)), 0.22, 9, -t * 3 + k * 0.31, 1.2, 0.9, 1, 0.45 Y.Brin(pts, cam, O) end
    end
end
-- poussiere douce (volutes) : liste preparee une fois
local function PoussierePrep(nb, g, o)
    local T = {}
    for k = 1, nb do
        local an = S.H(g, k) * 2 * pi
        T[k] = { an, (o.r0 or 30) + (o.dr or 60) * S.H(g, k + 50), (o.v or 220) * (0.45 + 0.9 * S.H(g, k + 100)), (o.s or 46) * (0.6 + 0.8 * S.H(g, k + 150)), (o.dur or 1.1) * (0.7 + 0.5 * S.H(g, k + 200)), (o.h or 60) * S.H(g, k + 250), S.H(g, k + 300) }
    end
    return T
end
local function Poussiere(T, c, u1, u2, n, t, cam, a, mz)
    local A, R, U = EyeAngles(), nil, nil
    R, U = A:Right(), A:Up()
    local Q = S.PtsListe("sorts/b:poussiere")
    for k = 1, #T do
        local q = T[k]
        local u = t / q[5]
        if u < 1 then
            local r = q[2] + q[3] * (1 - (1 - u) ^ 2.6) * 0.8
            local h = q[6] * (0.3 + 0.9 * u ^ 0.5) + q[4] * (0.35 + 0.55 * u ^ 0.6)
            local x, y, z = c.x + (u1.x * cos(q[1]) + u2.x * sin(q[1])) * r + n.x * h, c.y + (u1.y * cos(q[1]) + u2.y * sin(q[1])) * r + n.y * h, c.z + (u1.z * cos(q[1]) + u2.z * sin(q[1])) * r + n.z * h + (mz or 20) * u
            S.Pt(Q, x, y, z, q[4] * (0.4 + 0.75 * u ^ 0.6), (q[7] - 0.5) * 1.5, u, q[7], (x - cam.x) ^ 2 + (y - cam.y) ^ 2 + (z - cam.z) ^ 2)
        end
    end
    if #Q == 0 then return end
    table.sort(Q, PlusLoin)
    render.SetMaterial(S.Mat("yu_gaz"))
    mesh.Begin(MATERIAL_QUADS, #Q)
    for _, q in ipairs(Q) do
        local ca, sa = cos(q[5]) * q[4], sin(q[5]) * q[4]
        local ax, ay, az, bx, by, bz = R.x * ca + U.x * sa, R.y * ca + U.y * sa, R.z * ca + U.z * sa, U.x * ca - R.x * sa, U.y * ca - R.y * sa, U.z * ca - R.z * sa
        local f = min(1 + math.floor(13 * q[6] ^ 1.2), 15)
        local uu, vv = (f % 4) * 0.25, math.floor(f / 4) * 0.25
        local al = 255 * a * L(0, 0.06, q[6]) * L(1, 0.4, q[6]) * L(q[4] * 0.4, q[4] * 1.4, math.sqrt(q[8]))
        local cr, cv, cb = 226 - 34 * q[7], 228 - 32 * q[7], 224 - 36 * q[7]
        for v = 1, 4 do
            local sx = (v == 1 or v == 4) and -1 or 1
            local sy = (v == 1 or v == 2) and 1 or -1
            VM:SetUnpacked(q[1] + ax * sx + bx * sy, q[2] + ay * sx + by * sy, q[3] + az * sx + bz * sy)
            mesh.Position(VM)
            mesh.TexCoord(0, uu + (sx < 0 and 0.004 or 0.246), vv + (sy > 0 and 0.004 or 0.246))
            mesh.Color(cr, cv, cb, al)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end
-- morceaux de beton : petits blocs qui volent et retombent
local FB = { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } }
local function BlocsPrep(nb, g, o)
    local T = {}
    for k = 1, nb do
        local an = (k + 0.6 * S.H(g, k)) / nb * 2 * pi
        T[k] = { an, (o.v or 420) * (0.45 + 0.8 * S.H(g, k + 40)), (o.vn or 420) * (0.35 + 0.9 * S.H(g, k + 80)), (o.s or 9) * (0.35 + 1.0 * S.H(g, k + 120) ^ 2), S.H(g, k + 160) * 9 - 4.5, S.H(g, k + 200) * 8 - 4, 0.55 + 0.9 * S.H(g, k + 240) }
    end
    return T
end
-- 05/12 (optimisation) : rotation d'un bloc en fonction du fichier (avant : une fermeture par bloc et par image) et axes des faces
-- en constantes (avant : 2 tables neuves par face, 720 par image) ; memes valeurs.
local function TrBloc(px, py, pz, cx, sx, cy, sy)
    local y1, z1 = py * cx - pz * sx, py * sx + pz * cx
    local x2, z2 = px * cy + z1 * sy, -px * sy + z1 * cy
    return x2, y1, z2
end
local FB_P1, FB_P2 = {}, {}
for f = 1, 6 do
    local N = FB[f]
    if N[1] ~= 0 then FB_P1[f], FB_P2[f] = { 0, 1, 0 }, { 0, 0, 1 } elseif N[2] ~= 0 then FB_P1[f], FB_P2[f] = { 1, 0, 0 }, { 0, 0, 1 } else FB_P1[f], FB_P2[f] = { 1, 0, 0 }, { 0, 1, 0 } end
end
local function Blocs(T, c, u1, u2, n, t, sol, a)
    if a <= 0.02 then return end
    render.SetMaterial(S.Mat("fv_voile"))
    mesh.Begin(MATERIAL_QUADS, #T * 6)
    for k = 1, #T do
        local q = T[k]
        local r = 26 + q[2] * t
        local x = c.x + (u1.x * cos(q[1]) + u2.x * sin(q[1])) * r + n.x * q[3] * t
        local y = c.y + (u1.y * cos(q[1]) + u2.y * sin(q[1])) * r + n.y * q[3] * t
        local z = c.z + (u1.z * cos(q[1]) + u2.z * sin(q[1])) * r + n.z * q[3] * t + 130 * t - 420 * t * t
        local tt = t
        if z < sol + q[4] * 0.5 then z = sol + q[4] * 0.5 tt = min(t, 0.9) end
        local ax, ay = q[5] * tt, q[6] * tt
        local cx, sx, cy, sy = cos(ax), sin(ax), cos(ay), sin(ay)
        for f = 1, 6 do
            local N = FB[f]
            local nx, ny, nz = TrBloc(N[1], N[2], N[3], cx, sx, cy, sy)
            local lum = 70 + 70 * max(nz, 0) + 34 * max(nx * 0.6 + ny * 0.5, 0)
            local p1, p2 = FB_P1[f], FB_P2[f]
            for v = 1, 4 do
                local sa, sb = (v == 1 or v == 4) and -1 or 1, (v == 1 or v == 2) and -1 or 1
                local wx, wy, wz = TrBloc((N[1] + p1[1] * sa + p2[1] * sb) * q[4], (N[2] + p1[2] * sa + p2[2] * sb) * q[4] * q[7], (N[3] + p1[3] * sa + p2[3] * sb) * q[4] * 0.8, cx, sx, cy, sy)
                VM:SetUnpacked(x + wx, y + wy, z + wz)
                mesh.Position(VM)
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(lum, lum, lum * 0.98, 255 * a)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end
-- dalles de beton soulevees autour du trou (blocs plats, penches vers l'exterieur), collees au mur
local function DallesPrep(nb, g)
    local T = {}
    for k = 1, nb do
        local cou = k % 2
        local an = (k + 0.5 * S.H(g, k)) / nb * 2 * pi
        T[k] = { an, (cou == 0 and 58 or 118) + 40 * S.H(g, k + 20), (cou == 0 and 10 or 13) * (0.6 + 0.9 * S.H(g, k + 40)), (cou == 0 and 0.75 or 0.40) * (0.7 + 0.6 * S.H(g, k + 60)), 0.7 + 0.7 * S.H(g, k + 80), (S.H(g, k + 100) - 0.5) * 0.9 }
    end
    return T
end
-- 05/12 (optimisation) : face d'une dalle en fonction du fichier (avant : une fermeture par dalle et par image) ; a passe en parametre
local function FaceDalle(p1x, p1y, p1z, p2x, p2y, p2z, nx, ny, nz, cxx, cyy, czz, l1, l2, a)
    local lum = 60 + 64 * max(nz, 0) + 46 * max(nx * 0.5 + ny * 0.4 + 0.3, 0)
    for v = 1, 4 do
        local s1, s2 = (v == 1 or v == 4) and -l1 or l1, (v == 1 or v == 2) and -l2 or l2
        VM:SetUnpacked(cxx + p1x * s1 + p2x * s2, cyy + p1y * s1 + p2y * s2, czz + p1z * s1 + p2z * s2)
        mesh.Position(VM)
        mesh.TexCoord(0, 0.5, 0.5)
        mesh.Color(lum, lum * 1.01, lum, 255 * a)
        mesh.AdvanceVertex()
    end
end
local function Dalles(T, c, u1, u2, n, t, a)
    if a <= 0.02 then return end
    local pop = L(0, 0.07, t) ^ 0.5
    render.SetMaterial(S.Mat("fv_voile"))
    mesh.Begin(MATERIAL_QUADS, #T * 5)
    for k = 1, #T do
        local q = T[k]
        local ca, sa = cos(q[1]), sin(q[1])
        -- repere de la dalle : d (vers l'exterieur), g (de cote), penchee de q[4]
        local dx, dy, dz = u1.x * ca + u2.x * sa, u1.y * ca + u2.y * sa, u1.z * ca + u2.z * sa
        local gx, gy, gz = -u1.x * sa + u2.x * ca, -u1.y * sa + u2.y * ca, -u1.z * sa + u2.z * ca
        local cr, sr = cos(q[6]), sin(q[6])
        local ddx, ddy, ddz = dx * cr + gx * sr, dy * cr + gy * sr, dz * cr + gz * sr
        gx, gy, gz = gx * cr - dx * sr, gy * cr - dy * sr, gz * cr - dz * sr
        local ci, si = cos(q[4] * pop), sin(q[4] * pop)
        local bx, by, bz = ddx * ci - n.x * si, ddy * ci - n.y * si, ddz * ci - n.z * si       -- bord exterieur dans le mur
        local hx, hy, hz = n.x * ci + ddx * si, n.y * ci + ddy * si, n.z * ci + ddz * si         -- epaisseur
        local lo, la, ep = q[3], q[3] * q[5], q[3] * 0.22
        local ox, oy, oz = c.x + dx * q[2] + n.x * (lo * si * 0.9), c.y + dy * q[2] + n.y * (lo * si * 0.9), c.z + dz * q[2] + n.z * (lo * si * 0.9)
        FaceDalle(bx, by, bz, gx, gy, gz, hx, hy, hz, ox + hx * ep, oy + hy * ep, oz + hz * ep, lo, la, a)
        FaceDalle(gx, gy, gz, hx, hy, hz, bx, by, bz, ox + bx * lo, oy + by * lo, oz + bz * lo, la, ep, a)
        FaceDalle(gx, gy, gz, hx, hy, hz, -bx, -by, -bz, ox - bx * lo, oy - by * lo, oz - bz * lo, la, ep, a)
        FaceDalle(bx, by, bz, hx, hy, hz, gx, gy, gz, ox + gx * la, oy + gy * la, oz + gz * la, lo, ep, a)
        FaceDalle(bx, by, bz, hx, hy, hz, -gx, -gy, -gz, ox - gx * la, oy - gy * la, oz - gz * la, lo, ep, a)
    end
    mesh.End()
end
-- etoile nette : 4 grandes branches + 8 petites dans le plan, pointes effilees
local function EtoilePlan(c, u1, u2, n, t, cam, k, g, pr)
    if t > 0.26 then return end
    local av = L(0, 0.05, t)
    local a = (1 - L(0.10, 0.26, t)) * pr
    for q = 1, 12 do
        local gr = q % 3 == 1
        local an = q / 12 * 2 * pi + 0.35
        local d = u1 * cos(an) + u2 * sin(an) + n * 0.16
        d:Normalize()
        local lg = (gr and 430 or 190) * k * (0.55 + 0.45 * av) * (1 - 0.35 * L(0.08, 0.26, t))
        Y.Pointe(c.x + d.x * 6, c.y + d.y * 6, c.z + d.z * 6, d, lg, (gr and 9 or 5) * k, a, cam, "aig", 0.10)
    end
end

-- ================================================================== CHOC contre le mur (v2)
local function Choc(e, pos, n, F)
    local g = math.random(1, 997)
    local u1, u2 = Y.Base(n)
    local sol = e:GetDepart().z
    if S.Sol then local ok, z = pcall(S.Sol, pos + n * 40) if ok and type(z) == "number" then sol = z end end
    S.Secouer(22, 0.75)
    local w = pos + n * 3
    local R = 720
    local BL = BlocsPrep(60, g, { v = 440, vn = 280, s = 5 })
    local DA = DallesPrep(26, g + 11)
    local PO = PoussierePrep(44, g + 3, { r0 = 30, dr = 110, v = 420, s = 46, dur = 1.4, h = 60 })
    local PS = PoussierePrep(16, g + 9, { r0 = 20, dr = 60, v = 300, s = 56, dur = 1.6, h = 24 })
    local fr = S.H(g, 7) * 6.28
    S.AjouterFX({ dur = T_PIN + 3.0, dessin = function(t, cam)
        local pr = S.Pres(cam, pos, 60, 180)
        local pe = 1 - L(R * 1.25, R * 2.5, (cam - pos):Length())      -- 06/12 (Slayn : ecran change seulement pres de l'impact) : 1500-3200 u -> 900-1800 u
        -- image d'impact (2 images) puis flash
        S.PPB = { t = CurTime(), nb = (t < 0.055) and pe > 0.1 and 1 or 0, f = pe * (1 - L(0.055, 0.30, t)) }
        -- 1. le mur casse : fissures + dalles soulevees, restent collees au mur
        local af = 1 - L(T_PIN + 1.9, T_PIN + 3.0, t)
        if af > 0.01 then
            local rr = 330 * (0.55 + 0.45 * L(0, 0.09, t))
            local c1, s1 = cos(fr) * rr, sin(fr) * rr
            render.SetMaterial(S.Mat("yu_fissure"))
            mesh.Begin(MATERIAL_QUADS, 1)
            for v = 1, 4 do
                local a, b = (v == 1 or v == 4) and -1 or 1, (v == 1 or v == 2) and -1 or 1
                local p1, p2 = a * c1 - b * s1, a * s1 + b * c1
                VM:SetUnpacked(w.x + u1.x * p1 + u2.x * p2, w.y + u1.y * p1 + u2.y * p2, w.z + u1.z * p1 + u2.z * p2)
                mesh.Position(VM)
                mesh.TexCoord(0, a * 0.5 + 0.5, b * 0.5 + 0.5)
                mesh.Color(255, 255, 255, 255 * af)
                mesh.AdvanceVertex()
            end
            mesh.End()
            Dalles(DA, w, u1, u2, n, t, af)
        end
        Blocs(BL, w, u1, u2, n, t, sol, 1 - L(T_PIN + 0.8, T_PIN + 1.8, t))
        -- 2. eclair + grande etoile, dans le plan du mur
        Y.Lueur(w + n * 14, 760, { 120, 245, 175 }, 0.55 * (1 - L(0.03, 0.45, t)) * pr, cam, true)
        Y.Lueur(w + n * 14, 400, { 255, 255, 252 }, 1.0 * (1 - L(0.02, 0.18, t)) * pr, cam, true)
        EtoilePlan(w + n * 10, u1, u2, n, t, cam, 1.5, g, pr)
        -- 3. onde de choc : deux anneaux nets qui courent SUR le mur
        for q = 0, 1 do
            local u = L(0.02 + 0.07 * q, 0.42 + 0.10 * q, t) ^ 0.6
            local rr = 60 + (R * 1.15 - 60) * u
            local ww = (20 - 8 * q) * (1 - 0.75 * u)
            if u > 0.01 and u < 0.99 then
                for k = 1, 8 do Y.Arc(w + n * (7 + 4 * q), u1, u2, n, rr, rr, k * 0.7854, 0.84, ww, cam, { a = 1 - L(0.55, 1.0, u), ou = t * 2 + k, reflet = 1, halo = 1, ns = 8, vert = 1 }) end
            end
        end
        -- 4. nappe de vent COLLEE au mur : elle s'ecrase, s'etale, se dissout du centre vers le bord
        if t < 1.2 then
            local fw = 0.05 + 0.95 * L(0, 0.55, t) ^ 0.5
            local h = 34 * (1 - L(0.05, 0.6, t)) + 4
            local function Rel(f) return h * exp(-((f - fw) / 0.09) ^ 2) end
            local cr = L(0.14, 0.95, t)
            local function Al(f) return L(fw + 0.07, fw, f) * L(cr * 1.04 - 0.26, cr * 1.04 + 0.10, f) * (1 - L(0.70, 1.15, t)) end
            local r0, r1 = R * 0.025, R * min(fw + 0.10, 1.10)
            NappePlan(w, u1, u2, n, { R = R, r0 = r0, r1 = r1, N = 11, m = 2, q = 0.45, rot = t * 1.3, flux = -t * 1.4, z = 4, relief = Rel, col = { 176, 240, 206 }, alpha = function(f) return 0.55 * Al(f) end })
            NappePlan(w, u1, u2, n, { R = R, r0 = r0, r1 = r1, N = 21, m = 3, q = 0.45, rot = t * 1.8, flux = -t * 2.0, z = 8, relief = Rel, alpha = function(f) return Al(f) end })
            NappePlan(w, u1, u2, n, { R = R, r0 = r0, r1 = r1 * 0.8, N = 34, m = 4, q = 0.45, rot = t * 2.4, flux = -t * 2.6, z = 12, relief = Rel, alpha = function(f) return 0.8 * Al(f) * (1 - L(0.05, 0.40, t)) end })
        end
        -- 5. lames regulieres AU RAS du mur (deux rangees), longues
        Lames(w + n * 8, u1, u2, n, t, cam, { nb = 16, el = 0.10, lg = 640, w = 24, g = g, t1 = 0.15, t2 = 0.10, t3 = 0.55, tors = 0.18 })
        Lames(w + n * 12, u1, u2, n, t - 0.03, cam, { nb = 16, dec = 0.5, el = 0.24, lg = 400, w = 18, g = g + 5, t1 = 0.13, t2 = 0.10, t3 = 0.46, tors = 0.12 })
        -- 6. poussiere fine
        Poussiere(PO, w, u1, u2, n, t, cam, 0.24, 26)
        if t > 0.04 then Poussiere(PS, Vector(w.x + n.x * 30, w.y + n.y * 30, sol + 12), E1, E2, Z, t - 0.04, cam, 0.24, 34) end
        for k = 1, 18 do
            local an = k * 2.39996
            local d = u1 * cos(an) + u2 * sin(an)
            local x = 40 + 560 * t * (1 - 0.45 * t) * (0.5 + 0.7 * S.H(g, k + 500))
            local p = w + d * x + n * (16 + 120 * t * S.H(g, k + 520)) - Z * (160 * t * t)
            local dl = Vector(d.x + 0.6 * sin(t * 8 + k), d.y + 0.6 * cos(t * 7 + k), d.z + 0.3)
            dl:Normalize()
            if t < 0.9 then Y.Losange(p.x, p.y, max(p.z, sol + 4), dl, 15 + 9 * S.H(g, k + 540), 3.4, L(0, 0.05, t) * (1 - L(0.45, 0.9, t)) * pr, cam) end
        end
    end })
end
hook.Add("RenderScreenspaceEffects", "ArkFutonYU_B", function()
    local p = S.PPB
    if not p or CurTime() - p.t > 0.12 then return end
    if p.f < 0.01 and p.nb < 0.5 then return end
    local nb = p.nb > 0.5
    DrawColorModify({ ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = nb and -0.10 or 0.10 * p.f, ["$pp_colour_contrast"] = nb and 2.3 or (1 + 0.15 * p.f),
        ["$pp_colour_colour"] = nb and 0 or 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 })
end)

function D.Dessiner(e, t, cam)
    local dep, cap = e:GetDepart(), e:GetCap()
    local g = e:GetGraine()
    local lan = e:GetLanceur()
    local base = IsValid(lan) and lan:GetPos() or dep
    -- ------------------------------------------------ 1. CHARGE
    if t < T_CH + 0.02 then
        local va = cap
        if IsValid(lan) then
            local x = lan:EyeAngles()
            va = Angle(math.Clamp(x.p or 0, -35, 30), x.y, 0)
        end
        local F, R = va:Forward(), va:Right()
        local k = L(0.04, T_CH - 0.2, t)
        local plein = L(T_CH - 0.22, T_CH - 0.14, t)
        local lg = 90 + 400 * k ^ 0.8
        local recul = 26 * L(T_CH - 0.35, T_CH - 0.08, t) - 70 * L(T_CH - 0.05, T_CH, t)
        local H = base + Z * 74 + R * 22 - F * recul
        local tip = H + F * (lg * 0.52)
        e.FiletC = H + F * 120
        local a = L(0.02, 0.16, t)
        Lance(tip, F, lg, 0.15 + 0.85 * k, a, t * (0.5 + 1.0 * k), cam, g, 0)
        local e1, e2 = Y.Base(F)
        -- l'air file vers le javelot, en tourbillon autour de lui
        for q = 1, 26 do
            local ph = (t * (0.85 + 0.5 * k) + S.H(g, q)) % 1
            local an, r1 = q * 2.39996, (70 + 110 * S.H(g, q + 30)) * (0.6 + 0.4 * k)
            local x1 = (S.H(g, q + 60) - 0.45) * lg * 1.3
            local pts = S.PtsListe("sorts/b:712")
            for i = 0, 14 do
                local v = i / 14
                local u = min(max(ph * 1.35 - 0.35 * (1 - v), 0), 1)
                local r, aa = r1 * (1 - u) ^ 1.1 + 10, an + 3.0 * u
                local x = x1 + (lg * 0.1 - x1) * 0.4 * u
                S.Pt(pts, H.x + F.x * x + (e1.x * cos(aa) + e2.x * sin(aa)) * r, H.y + F.y * x + (e1.y * cos(aa) + e2.y * sin(aa)) * r, max(H.z + F.z * x + (e1.z * cos(aa) + e2.z * sin(aa)) * r, base.z + 4), (1.6 + 2.4 * S.H(g, q + 90)) * max(sin(pi * v ^ 1.4), 0) ^ 0.8 + 0.1, L(0, 0.3, v) * L(1, 0.9, v) * L(0, 0.08, u) * L(1, 0.85, u))
            end
            do local O = Op("air") O.a, O.ep, O.ns, O.ou, O.reflet, O.halo, O.vert = a * (0.4 + 0.4 * k), 0.3, 7, -t * 3 + q, 0.8, q % 4 == 0 and 0.5 or 0, 1 Y.Brin(pts, cam, O) end
        end
        -- anneaux serres autour de la hampe
        for q = 1, 4 do
            local u = (t * 1.3 + q * 0.25) % 1
            local rr = (44 - 26 * u) * (0.5 + 0.5 * k)
            Y.Arc(H + F * (lg * (-0.40 + 0.75 * u)), e1, e2, F, rr * 1.05, rr, q * 1.7 + t * 9, 2.6, 3.4, cam, { a = a * L(0, 0.2, u) * L(1, 0.75, u) * 0.85, ou = t * 2 + q, reflet = 1, halo = 0.6, ns = 7, vert = 1 })
        end
        -- le sol autour du lanceur : le vent tourne de plus en plus large
        for q = 1, 5 do
            local rr = (46 + 26 * (q % 4)) * (0.6 + 0.9 * k)
            Y.Arc(Vector(base.x, base.y, base.z + 5 + 3 * (q % 3)), E1, E2, Z, rr * 1.06, rr, q * 0.9 - t * (4 + 5 * k), 1.5, 4 + 4 * (q % 3), cam, { a = a * (0.35 + 0.4 * k) * (0.6 + 0.4 * (q % 2)), ou = t * 2 + q, reflet = 0.9, halo = 0.5, ns = 8, vert = 1, encre = q % 3 == 0 and 1, tex = q % 2 == 0 and "yu_ruban" or nil })
        end
        -- plein : eclat
        if plein > 0.01 then
            local b = 1 - L(T_CH - 0.14, T_CH + 0.02, t)
            Y.Lueur(tip, 150, { 120, 245, 175 }, 0.5 * plein * b, cam, true)
            Y.Lueur(tip, 80, { 255, 255, 252 }, 0.95 * plein * b, cam, true)
            Y.Etoile(tip, t - (T_CH - 0.22), g, 0.55, cam, 1, base.z)
        end
    end
    if t < T_CH then return end

    -- ------------------------------------------------ 2. DEPART : souffle derriere
    local p0, F, d, age = Geo(e, t)
    local e1, e2 = Y.Base(F)
    if age < 0.7 then
        for q = 1, 8 do
            local co = q % 4
            local r = (24 + 120 * L(0, 0.5, age) ^ 0.6) * (0.5 + 0.22 * co)
            Y.Arc(p0 + F * (20 + 60 * co), e1, e2, F, r * 1.04, r, q * 0.8 + age * 4, 2.2, (15 - 4 * co) * (1 - 0.6 * L(0, 0.6, age)), cam, { a = 1 - L(0.2, 0.6, age), ou = age * 2 + q, reflet = 1, halo = 0.8, ns = 8, vert = 1, encre = q % 3 == 0 and 1, tex = q % 2 == 0 and "yu_ruban" or nil })
        end
        Y.Lueur(p0, 260, { 255, 255, 252 }, 0.8 * (1 - L(0, 0.16, age)), cam, true)
        Y.Nappe(base.x, base.y, base.z, 190, age, g, cam, 1, 6, 12, 16, 1)
    end
    if e.JFin and t >= e.JFin then return end

    -- ------------------------------------------------ 3. VOL / PLANTE
    local plante = false
    if e.MurD then
        if d >= e.MurD and not e.ImpT then
            e.ImpT = t
            Choc(e, e.MurP, e.MurN, F)
        end
        if e.ImpT then d = e.MurD plante = true end
    end
    if e.ArretD then d = min(d, e.ArretD) end
    local enf = plante and 150 * L(0, 0.07, t - e.ImpT) ^ 0.6 or 0
    local P = p0 + F * (d + enf) + Z * (e.JZ or 0)
    e.FiletC = P - F * 190
    local def = e.EclT and L(0, T_DEF, t - e.EclT) or 0                  -- le javelot se defait
    local eclate = def >= 1
    local a = L(0, 0.04, age) * S.Pres(cam, P - F * 120, 50, 140)
    local ph = plante and (e.ImpT * 1.2 + 0.4 * (1 - exp(-(t - e.ImpT) * 4))) or t * 1.2
    if not eclate then
        local vib = plante and 34 * exp(-(t - e.ImpT) * 3.2) or 0
        Lance(P, F, LG, 1, a * (1 - def), ph + def * 0.5, cam, g, vib)
        if def > 0 then                                                  -- rubans qui se deroulent et montent
            for k = 1, 10 do
                local x0 = 40 + LG * (k / 10) * 0.92
                local an = k * 2.1 + def * 2
                local pts = S.PtsListe("sorts/b:defait")
                for i = 0, 14 do
                    local u = i / 14
                    local r = (10 + 70 * def) * (0.5 + 0.7 * u)
                    local aa = an + u * 3.2
                    S.Pt(pts, P.x - F.x * (x0 + 60 * (u - 0.5)) + (e1.x * cos(aa) + e2.x * sin(aa)) * r, P.y - F.y * (x0 + 60 * (u - 0.5)) + (e1.y * cos(aa) + e2.y * sin(aa)) * r, P.z - F.z * x0 + (e1.z * cos(aa) + e2.z * sin(aa)) * r + 60 * def * def, 5.5 * max(sin(pi * u), 0) ^ 0.8 * (1 - def) + 0.1, L(0, 0.2, u) * L(1, 0.8, u))
                end
                do local O = Op("defait") O.a, O.ep, O.ns, O.ou, O.reflet, O.halo, O.vert = 0.8 * sin(pi * min(def * 1.1, 1)), 0.3, 7, -t * 3 + k, 0.9, 0.5, 1 Y.Brin(pts, cam, O) end
            end
        end
    end
    local ti = plante and (t - e.ImpT) or 0
    local av = plante and (1 - L(0, 0.35, ti)) or 1
    if av > 0.01 and not eclate then
        -- trainees
        for k = 1, 18 do
            local an = k * 2.39996
            local x0 = 60 + 420 * S.H(g, k + 100)
            local lg = min(180 + 560 * S.H(g, k + 120), max(d - x0 + 40, 0))
            if lg > 30 then
                local r0 = 12 + 46 * S.H(g, k + 140)
                local pts = S.PtsListe("sorts/b:802")
                for i = 0, 18 do
                    local u = i / 18
                    local q = 1 - u
                    local x = x0 + lg * q
                    local aa = an - t * 7 + q * 2.4
                    local r = r0 * (0.5 + 0.9 * q) + 6 * sin(q * 7 - t * 20 + k)
                    S.Pt(pts, P.x - F.x * x + (e1.x * cos(aa) + e2.x * sin(aa)) * r, P.y - F.y * x + (e1.y * cos(aa) + e2.y * sin(aa)) * r, P.z - F.z * x + (e1.z * cos(aa) + e2.z * sin(aa)) * r, (5 + 8 * S.H(g, k + 160)) * max(sin(pi * u ^ 1.5), 0) ^ 0.8 + 0.1, L(0, 0.5, u) * L(1, 0.92, u))
                end
                do local O = Op("anneaux") O.a, O.ep, O.ns, O.ou, O.reflet, O.halo, O.vert, O.encre = a * av * (0.55 + 0.35 * S.H(g, k + 180)), 0.3, 7, -t * 4 + k, k % 2 == 0 and 1 or 0.3, k % 3 == 0 and 0.6 or 0, 1, k % 6 == 0 and 1 Y.Brin(pts, cam, O) end
            end
        end
        -- cone de choc devant la pointe + anneaux laisses derriere
        if not plante then
            for q = 1, 5 do
                local r = 20 + 24 * q
                do local O = Op("cone") O.a, O.ou, O.reflet, O.halo, O.ns, O.vert = a * (0.85 - 0.13 * q), t * 3 + q, 0.8, 0.5, 7, 1 Y.Arc(P - F * (6 + 34 * q), e1, e2, F, r * 1.02, r, q * 2.1 - t * 12, 2.0, 4.5 - 0.5 * q, cam, O) end
            end
        end
    end
    local pas = 190
    local n1 = math.floor(d / pas)
    for n = max(1, n1 - 5), n1 do
        local dn = n * pas
        local tn = age - dn / V - (e.JOff or 0) / V
        if tn > 0 and tn < 0.6 then
            local r = 26 + 120 * L(0, 0.6, tn) ^ 0.6
            for q = 1, 2 do do local O = Op("laisses") O.a, O.ou, O.reflet, O.halo, O.ns, O.vert, O.tex = 0.75 * (1 - L(0.12, 0.55, tn)), tn * 2 + n, 0.9, 0.6, 8, 1, q == 1 and "yu_ruban" or nil Y.Arc(p0 + F * dn + Z * (e.JZ or 0), e1, e2, F, r * 1.03, r, n * 1.3 + q * pi + tn * 2, 2.2, 9 * (1 - 0.6 * L(0, 0.6, tn)), cam, O) end end
        end
    end
    -- sillage au sol
    if not plante and not e.ArretD then
        if CurTime() >= (e.JSolT or 0) then
            e.JSolT = CurTime() + 0.03
            local z = dep.z
            if S.Sol then local ok, s = pcall(S.Sol, P) if ok and type(s) == "number" then z = s end end
            e.JSol = z
        end
        local h = P.z - (e.JSol or dep.z)
        local as = L(260, 90, h) * a
        if as > 0.02 then
            for k = 1, 10 do
                local cote = k % 2 == 0 and 1 or -1
                local lg = min(260 + 300 * S.H(g, k + 200), max(d, 0))
                local pts = S.PtsListe("sorts/b:846")
                for i = 0, 14 do
                    local u = i / 14
                    local q = 1 - u
                    local x = 30 + lg * q
                    local y = cote * (14 + 90 * q ^ 1.3 * (0.4 + 0.6 * S.H(g, k + 220)) + 6 * sin(q * 6 - t * 14 + k))
                    local rx, ry = F.y, -F.x
                    S.Pt(pts, P.x - F.x * x + rx * y, P.y - F.y * x + ry * y, (e.JSol or dep.z) + 5 + 26 * sin(pi * u) * S.H(g, k + 240), (6 + 7 * S.H(g, k + 260)) * max(sin(pi * u ^ 1.6), 0) ^ 0.8 + 0.1, L(0, 0.5, u) * L(1, 0.94, u), rx * 0.8, ry * 0.8, 0.6)
                end
                do local O = Op("sillage") O.a, O.ns, O.ou, O.reflet, O.halo, O.vert = as * 0.6, 7, -t * 3 + k, 0.9, k % 3 == 0 and 0.5 or 0, 1 Y.Brin(pts, cam, O) end
            end
        end
    end
    -- ------------------------------------------------ les embroches : vent enroule au torse ; assommes : losanges qui tournent au-dessus de la tete
    for i, p in ipairs(player.GetAll()) do
        if p ~= lan and p.GetNWFloat and p:Alive() then
            local q = p:GetPos()
            if p:GetNWFloat("ArkFutonVide", 0) > CurTime() - 0.05 and abs((q + Z * 38 - P):Dot(e1)) < 140 and (q - P):Length() < 900 and not eclate then
                for k = 1, 3 do Y.Arc(q + Z * (34 + 5 * k) - F * (8 * (k - 2)), e1, e2, F, 24 + 5 * k, 22 + 5 * k, k * 2 + i + t * 14, 3.4, 3.6, cam, { a = 0.85, ou = t * 2, reflet = 0.9, halo = 0.5, ns = 7, vert = 1 }) end
            end
        end
    end
end

S.EVT.b_prise = function(e, i, pos, dir, sol)
    local g = (i * 61 + 17) % 997
    local off = (IsValid(e) and e.JOff or 0)
    local c = pos - dir * 10
    local GB = Y.GerbePrep(g, dir, { n = 12, l = 60, w = 6, dur = 0.5, nf = 8, k = 1.0, encre = 1 })
    local u1, u2 = Y.Base(dir)
    S.Secouer(3, 0.18)
    S.AjouterFX({ dur = 0.6, dessin = function(t0, cam)
        local t = t0 - off / V
        if t < 0 then return end
        local pr = S.Pres(cam, pos, 40, 130)
        Y.Lueur(c, 120, { 120, 245, 175 }, 0.4 * (1 - L(0.02, 0.25, t)) * pr, cam)
        Y.Lueur(c, 60, { 255, 255, 252 }, 0.9 * (1 - L(0.01, 0.14, t)) * pr, cam)
        Y.Gerbe(GB, c, t, cam, pr)
        Y.Etoile(c, t, g, 0.85, cam, pr, sol)
        for k = 1, 4 do local r = 16 + 70 * L(0, 0.4, t) ^ 0.6 Y.Arc(c, u1, u2, dir, r, r, k * 1.571 + t * 3, 1.5, 8 * (1 - L(0, 0.5, t)), cam, { a = (1 - L(0.15, 0.45, t)) * pr, ou = t * 2, reflet = 1, halo = 0.6, ns = 7, vert = 1 }) end
    end })
end

-- le mur est touche (serveur) : le rendu attend que la pointe affichee y arrive (retard d'affichage des gens)
S.EVT.b_mur = function(e, i, pos, n, sol, val)
    if not IsValid(e) then return end
    e.MurD, e.MurP, e.MurN = val, pos, n
end

local function Eclate(e, pos, F, sol, retard, fort)
    local g = math.random(1, 997)
    local u1, u2 = Y.Base(F)
    local c = pos - F * 90
    local PO = PoussierePrep(16, g + 4, { r0 = 20, dr = 60, v = 260, s = 60, dur = 1.3, h = 40 })
    S.AjouterFX({ dur = 1.4 + retard, dessin = function(t0, cam)
        local t = t0 - retard
        if t < 0 then return end
        if not e.SecOk then e.SecOk = true S.Secouer(9, 0.45) end
        local pr = S.Pres(cam, c, 60, 170)
        Y.Lueur(c, 430, { 120, 245, 175 }, 0.42 * (1 - L(0.03, 0.36, t)) * pr, cam, true)
        Y.Lueur(c, 230, { 255, 255, 252 }, 0.95 * (1 - L(0.02, 0.16, t)) * pr, cam, true)
        EtoilePlan(c, u1, u2, -F, t, cam, 0.8, g, pr)
        -- disque de vent net, perpendiculaire au javelot
        if t < 0.9 then
            local fw = 0.06 + 0.94 * L(0, 0.50, t) ^ 0.55
            local h = 70 * (1 - L(0.05, 0.6, t))
            local function Rel(f) return -h * exp(-((f - fw) / 0.12) ^ 2) end
            local cr = L(0.08, 0.65, t)
            local function Al(f) return L(fw + 0.10, fw, f) * L(cr * 1.02 - 0.22, cr * 1.02 + 0.10, f) * (1 - L(0.45, 0.85, t)) end
            local R = fort and 400 or 460
            NappePlan(c, u1, u2, F, { R = R, r0 = R * 0.04, r1 = R * min(fw + 0.12, 1.12), N = 9, m = 2, q = 0.55, rot = -t * 2, flux = -t, z = 0, relief = Rel, col = { 150, 235, 190 }, alpha = function(f) return 0.7 * Al(f) end })
            NappePlan(c, u1, u2, F, { R = R, r0 = R * 0.04, r1 = R * min(fw + 0.12, 1.12), N = 16, m = 3, q = 0.55, rot = -t * 2.6, flux = -t * 1.4, z = -5, relief = Rel, alpha = function(f) return 0.95 * Al(f) end })
        end
        Lames(c, u1, u2, -F, t, cam, { nb = 14, el = 0.55, lg = 340, w = 17, g = g, t1 = 0.13, t2 = 0.10, t3 = 0.46, tors = 0.14 })
        if not fort then Lames(c, u1, u2, F, t, cam, { nb = 14, dec = 0.5, el = 0.55, lg = 360, w = 17, g = g + 2, t1 = 0.13, t2 = 0.10, t3 = 0.46, tors = -0.14 }) end
        -- la hampe part en aiguilles, en helice reguliere
        for k = 1, 30 do
            local x = LG * (k / 30) * 0.95
            local an = k * 0.8
            local av = L(0, 0.55, t) ^ 0.5
            local o = 14 + 250 * av * (0.7 + 0.4 * S.H(g, k))
            local dx, dy, dz = u1.x * cos(an) + u2.x * sin(an), u1.y * cos(an) + u2.y * sin(an), u1.z * cos(an) + u2.z * sin(an)
            local dl = Vector(dx - F.x * 0.25, dy - F.y * 0.25, dz - F.z * 0.25)
            dl:Normalize()
            Y.Pointe(pos.x - F.x * (x - 70) + dx * o, pos.y - F.y * (x - 70) + dy * o, max(pos.z - F.z * (x - 70) + dz * o - 120 * t * t, sol + 4), dl, (54 + 30 * S.H(g, k + 20)) * (1 - 0.6 * L(0.2, 0.6, t)), 4.6, (1 - L(0.25, 0.62, t)) * pr, cam, k % 3 == 0 and "pic" or "aig", 0.25)
        end
        Poussiere(PO, Vector(c.x, c.y, sol + 16), E1, E2, Z, t, cam, 0.20, 30)
    end })
end

S.EVT.b_lache = function(e, i, pos, dir, sol)
    if not IsValid(e) then return end
    e.EclT = CurTime() - e:GetT0() + (e.JOff or 0) / V
end
S.EVT.b_fin = function(e, i, pos, dir, sol, val)
    if not IsValid(e) then return end
    local r = (e.JOff or 0) / V
    e.ArretD = val
    e.JFin = CurTime() - e:GetT0() + r
    Eclate(e, pos, dir, sol, r, false)
end

