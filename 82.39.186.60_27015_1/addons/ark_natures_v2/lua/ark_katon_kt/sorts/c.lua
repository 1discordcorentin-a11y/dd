-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/sorts/c.lua
-- c.lua (25/11/2026 ; 27/11 : DA « SOUFFLE PUIS EXPLOSION » (rubans) en test, interrupteur ark_katon_c_rubans, voir en bas) : Katon rang C « Nuage de cendres » (choisi par Toshi) : souffle un nuage de cendres brulantes qui avale la zone, claque des dents, tout s'embrase d'un coup.
-- 26/11 refusees par Toshi : v1 cendre grise realiste, v2 cendre dessinee, v3 nuee de braises, v4 bulles pc8 / rubans Yuno, v5 la reference
-- + comete et chocs Fire Ball (_travail_v/avant_fb_tout/c_fb_v*.lua, c_zk_v5.lua). zk2 = decision finale (« nos 4 techniques, visuel
-- La reference » ; « reprend seulement les couleurs et light ») : TOUS les effets sont ceux de Katon_10 de la reference (ark_natures k3 : nuee,
-- feu de depart + anneau, jet, explosion en flammes peintes + dome, eclats, traits, sol brule bref) recolores avec le degrade du Fire Ball
-- UE5 (cl_kt_zk.lua, outils/fbx/gen_tex_zk.py) ; de l'UE5 : couleurs, halos et lumiere dynamique seulement. Plus de comete ni de choc FB.
-- zk3 (Toshi sur le B : « plat / cheap », « les couleurs ») : tout est dessine DANS le champ HDR de la boule Fire Ball (bloom, tonemapper
-- d'Unreal : coeur creme, orange sature, rouge profond), en COUCHES a plusieurs profondeurs (nuee : coeur rouge sombre, bord plus
-- clair ; explosion : fond rouge profond, milieu orange, coeurs creme devant) + dome maille. (zk2 : _travail_v/avant_fb_tout/c_zk2.lua)
-- Gameplay, minutages, sons, gestes : inchanges (ancien dessin : _travail_v/avant_fb_tout/c.lua).
local S = ARK_KATON_KT
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("katon/c", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = { duree = 6.4, retard = 0.1 }
S.SORTS.c = D
local sin, cos, sqrt, floor, max, min, exp, pi, abs = math.sin, math.cos, math.sqrt, math.floor, math.max, math.min, math.exp, math.pi, math.abs
local Z = Vector(0, 0, 1)
-- 27/11 (Toshi : « en gros sa fait un souffle apres explosion ») : SOUFFLE court (0,55 s) et explosion JUSTE APRES ; zone, degats,
-- cibles, sons inchanges ; D.SOUFFLE = false : minutages d'avant (nuage 1,25 s, etincelle a 2,3 s)
D.SOUFFLE = true
local T_B, D_B, T_E, V_N, V_I = 0.50, 1.25, 2.30, 620, 1500          -- souffle, duree, etincelle, vitesse du nuage, vitesse de l'embrasement
if D.SOUFFLE then T_B, D_B, T_E, V_N, V_I = 0.50, 0.55, 1.20, 1500, 1500 end
local LONG, OUV = 780, 0.50                                            -- longueur du nuage, ouverture
D.MIN = { T_B = T_B, D_B = D_B, T_E = T_E, V_N = V_N, V_I = V_I, LONG = LONG, OUV = OUV }     -- 27/11 : lu par le rendu « storm » (cl_feu_storm.lua)
-- 27/11 C V2 (Toshi : « faut que sa fassse une zone pas un trait » + dessin « comme sa » = bulle de BD) : zone = GROSSE MASSE OVALE de
-- cendre devant le lanceur (col etroit a la bouche) ; D.BULLE = nil : ancien cone. Centre a dc devant, demi-axes a (avant) et b (cotes).
D.BULLE = { dc = 430, a = 330, b = 300 }
D.MIN.BULLE = D.BULLE
local function DansZone(x, y)
    local B = D.BULLE
    if B then return ((x - B.dc) / B.a) ^ 2 + (y / B.b) ^ 2 <= 1 or (x > 20 and x < B.dc - B.a + 40 and y < 90) end
    return x > 20 and x < LONG + 120 and y < 110 + OUV * x
end
local function Base(e)
    local f = e:GetCap():Forward()
    return f, Vector(f.y, -f.x, 0)
end
if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function Geste(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    function D.Preparer(e, p)
        e.Fait = {}
        Geste(p, ACT_GMOD_GESTURE_ITEM_PLACE, 0.5)
        timer.Simple(T_B + 0.1, function() if IsValid(p) then SonR(p, "fireball_1.wav", 88, 62, 0.8) end end)
        timer.Simple(T_E + 0.04, function() if IsValid(p) then SonR(p, "fireball_2.wav", 80, 235, 0.6) end end)
        timer.Simple(T_E + 0.16, function()
            if not IsValid(e) then return end
            SonR(e, "explosion_0.wav", 112, 70, 1)
            SonR(e, "explosion_2.wav", 104, 88, 1)
            SonR(e, "brulure_b.wav", 98, 88, 1)
        end)
    end
    function D.Penser(e, t)
        local f, r = Base(e)
        local o = e:GetDepart()
        -- 06/12 (dechets serveur) : b:GetPos() - o en composantes, produits scalaires a la main.
        local ox, oy, oz = o.x, o.y, o.z
        local fX, fY, fZ, rX, rY, rZ = f.x, f.y, f.z, r.x, r.y, r.z
        -- 09/12 (CPU serveur) : x si b est dans la zone, sinon nil ; aussi passe a S.Victimes, qui n'evalue les regles de cible
        -- que dans la zone (avant : pour chaque joueur du serveur, a chaque tick pendant 6,4 s).
        local function Zone(b)
            local bp = b:GetPos()
            local vx, vy, vz = bp.x - ox, bp.y - oy, bp.z - oz
            local x, y = vx * fX + vy * fY + vz * fZ, abs(vx * rX + vy * rY + vz * rZ)
            if DansZone(x, y) and vz < 260 then return x end           -- 27/11 C V2 : masse ovale (D.BULLE)
        end
        for _, b in ipairs(S.Victimes(e:GetLanceur(), Zone)) do
            local x = Zone(b)
            if x then
                -- Arkaia : NWFloat ArkKatonCendre retire (pose a chaque tick pour chaque victime, lu nulle part).
                if t > T_B + x / V_N and t < T_E then b.ArkKatonLie = nil end
                if t > T_E + x / V_I and not e.Fait[b] then
                    e.Fait[b] = true
                    -- Arkaia : degats de l'arbre a l'embrasement (le kit n'en faisait aucun), puis projection soumise a ARK_CC.
                    S.Degats(e:GetLanceur(), e, b, S.Valeur(e, "damage", 0), e:GetSort(), b:WorldSpaceCenter())
                    S.Lever(e, b, f * 330 + Z * 420)
                end
            end
        end
    end
    return
end
local H, L = S.H, S.L
if not S.ZK then include("ark_katon_kt/cl_kt_zk.lua") end
local function Demi(d) return 24 + OUV * d * 0.70 end                  -- demi-largeur du nuage a la distance d
local function Haut(d) return 50 + 0.15 * d end                         -- hauteur du nuage a la distance d
local T_F = T_E + 0.02                                                 -- le feu part de la bouche (claquement de dents)
local FIN = T_E + 2.2                                                  -- fin du sac (le champ HDR n'est rendu que si un systeme FB vit)

-- ===================== NUEE (Katon_10 : smoke_start / smoke_base) : coeur rouge sombre, bord plus clair et orange
local BF = {}
for k = 1, 50 do
    local u = max(0, min(1, (k - 0.5 + 0.8 * (H(k, 61) - 0.5)) / 50))
    local d = 40 + (LONG - 40) * u ^ 0.8
    local R = (40 + 0.12 * d) * (0.85 + 0.4 * H(k, 62))
    local yy, zz = 2 * H(k, 63) - 1, H(k, 64)
    local rr = sqrt(yy * yy + (2 * zz - 1) ^ 2)                         -- 0 au coeur du nuage, ~1 au bord
    local ext = rr > 0.78 or H(k, 70) > 0.88
    BF[k] = { d = d, y = yy * max(Demi(d) * 0.8 - R * 0.3, 10), z = R * 0.5 + zz * Haut(d) * 0.8, R = R * (ext and 0.85 or 1.1),
        img = floor(H(k, 65) * 3), rot = H(k, 66) * 6.283, spin = (H(k, 67) - 0.5) * 0.5, j = H(k, 68), b = H(k, 69) < 0.5,
        er = ext and 0.022 + 0.025 * H(k, 71) or 0.004 + 0.005 * H(k, 71), a = ext and 0.85 or 0.95 }
end
-- ===================== JET (feu de depart de Katon_10) : 3 tetes de flammes qui courent de la bouche dans la nuee
local JETS = { { 0.00, 650, -0.62, 72 }, { 0.035, 735, 0.06, 96 }, { 0.07, 600, 0.70, 64 } }
-- ===================== EXPLOSION (Katon_10) : flammes en 3 couches (fond rouge profond, milieu orange, coeurs creme devant)
local FL = {}
for k = 1, 34 do
    local d = 60 + (LONG - 90) * ((k - 0.5) / 34) ^ 0.85
    FL[k] = { d = d, y = (2 * H(k, 81) - 1) * Demi(d) * 0.75, z = 30 + Haut(d) * (0.15 + 0.6 * H(k, 82)), T = (170 + 0.18 * d) * (0.8 + 0.45 * H(k, 83)),
        vie = 0.55 + 0.3 * H(k, 84), dt = 0.04 * H(k, 85), rot = (H(k, 86) - 0.5) * 0.8, pl = H(k, 87) < 0.6 and "zk_flamme_a" or "zk_flamme_c" }
end
local CE = { { 150, 0.1 }, { 320, -0.3 }, { 470, 0.35 }, { 640, -0.1 } }   -- centres d'explosion (dome, lueurs, eclats, traits, sol)

local function DessinerZK(e, t, cam)                                  -- DA d'avant (zk3), gardee derriere l'interrupteur
    local f, r = Base(e)
    local p = e:GetDepart()
    local lan = e:GetLanceur()
    local bouche = p + Z * 62 + f * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then bouche = m:GetTranslation() + f * 9 + Z end
    end
    local ZK, X = S.ZK, S.FBXC
    local E = e.FBC
    if not E then E = {} e.FBC = E end
    local ia = t - T_E
    if ia > -0.02 and ia < 2.4 and not E.secoue then E.secoue = true S.Secouer(10, 0.7) end
    if not ZK or t <= T_B - 0.12 then return end
    -- sac invisible : garde le champ HDR de cl_fireball.lua actif pendant tout l'effet
    if X and E.sac == nil and t < FIN - 0.3 then E.sac = X.Sac(p + f * 380, e:GetT0() + T_B - 0.1, FIN - T_B + 0.1, 7) or false end
    if E.sac then X.Entretenir(E.sac) end
    if t <= T_B then return end
    local function P(d, y, z) return p.x + f.x * d + r.x * y, p.y + f.y * d + r.y * y, p.z + z end
    local function Vers(x, y, z, k)                                    -- decale vers la camera (k > 0) ou derriere (k < 0)
        local dx, dy, dz = cam.x - x, cam.y - y, cam.z - z
        local l = k / (sqrt(dx * dx + dy * dy + dz * dz) + 1e-6)
        return x + dx * l, y + dy * l, z + dz * l
    end
    -- ===================== NUEE
    for _, b in ipairs(BF) do
        local te = T_B + 0.5 * b.d / V_N * (0.8 + 0.2 * b.j)
        local tarr = T_B + b.d / V_N + 0.10
        local tc = T_F + b.d / V_I + 0.02 * b.j
        if t > te and t < tc + 0.18 then
            local s = min(1, (t - te) / max(tarr - te, 0.05))
            local ea = 1 - (1 - s) ^ 2.2
            local fx, fy, fz = P(b.d, b.y, b.z + 8 * max(0, t - tarr))
            local x, y, z = bouche.x + (fx - bouche.x) * ea, bouche.y + (fy - bouche.y) * ea, bouche.z + (fz - bouche.z) * ea
            local sz = 2.4 * b.R * (0.3 + 0.7 * ea) * (1 + 0.06 * sin(1.7 * t + b.j * 6))
            local img = b.img + min(2.5, max(0, t - tarr) * 0.6)
            local a = min(1, (t - te) / 0.08) * b.a
            local fe = L(tc - 0.15, tc, t)                              -- le feu qui arrive l'embrase
            local er = b.er + (0.9 - b.er) * fe * fe
            if t > tc then
                local q = (t - tc) / 0.18
                a = a * (1 - q)
                img = img + 6 * q
            end
            ZK.HSprite(b.b and "zk_fumee_bn" or "zk_fumee_n", x, y, z, sz, sz, b.rot + b.spin * t, img, a, er, er * 0.03)
        end
    end
    -- braises dans la nuee : points brulants qui palpitent (bloom du champ)
    for k = 1, 20 do
        local b = BF[1 + (k * 7) % #BF]
        local tarr = T_B + b.d / V_N + 0.1
        local tc = T_F + b.d / V_I
        if t > tarr and t < tc then
            local x, y, z = P(b.d + 20 * sin(k), b.y * 0.8, b.z * 0.9)
            local fl = 0.5 + 0.5 * sin(t * (6 + k % 5) + k)
            ZK.HSprite("zk_boule", x, y, z, 18 + 12 * H(k, 91), 18 + 12 * H(k, 91), 0, 0, 0.6 + 0.4 * fl, 0.8 + 2.2 * fl, 0.02 + 0.06 * fl)
        end
    end
    -- ===================== FEU DE DEPART (claquement de dents) : anneau + flamme a la bouche
    local u0 = ia / 0.32
    if u0 > 0 and u0 < 1 then
        local x, y, z = bouche.x + f.x * 14, bouche.y + f.y * 14, bouche.z
        ZK.HSprite("zk_anneau", x, y, z, 40 + 150 * u0 ^ 0.6, 40 + 150 * u0 ^ 0.6, 0, 0, 1 - u0 * u0, 3, 0.08)
        ZK.HFlipbook("zk_flamme_a", x + f.x * 20, y + f.y * 20, z, 110, -0.4, u0, 1 - L(0.7, 1, u0), 4, 0.12)
    end
    -- ===================== JET : tetes de flammes qui traversent la nuee (le « projectile » de la reference), trainee de langues
    for i, m in ipairs(JETS) do
        local t0 = T_F + m[1]
        local ax, ay, az = P(m[2], m[3] * Demi(m[2]), m[4])
        local dx, dy, dz = ax - bouche.x, ay - bouche.y, az - bouche.z
        local Lj = sqrt(dx * dx + dy * dy + dz * dz)
        local s = (t - t0) * V_I
        if s > 0 and s < Lj + 120 then
            local hs = min(s, Lj)
            local hx, hy, hz = bouche.x + dx * hs / Lj, bouche.y + dy * hs / Lj, bouche.z + dz * hs / Lj
            if s < Lj then
                ZK.HSprite("zk_boule", hx, hy, hz, 100, 100, 0, 0, 1, 6, 0.2)
                ZK.HFlipbook("zk_flamme_b", hx, hy, hz, 120, math.atan2(dz, Lj) - 1.2, (t * 3 + i * 0.3) % 1, 1, 4, 0.1)
            end
            for k = 1, 7 do                                             -- trainee : langues semees derriere la tete, qui vivent 0,25 s
                local sk = hs - k * 55
                local age = (s - max(sk, 0)) / V_I
                local u = age / 0.25
                if sk > 10 and u < 1 then
                    local x, y, z = bouche.x + dx * sk / Lj, bouche.y + dy * sk / Lj, bouche.z + dz * sk / Lj
                    ZK.HFlipbook("zk_langue", x, y, z + 10 * u, 90 + 40 * u, -1.4 + 0.3 * H(k, i), u, 1 - u, 2 * (1 - 0.6 * u), 0.04)
                end
            end
        end
    end
    -- ===================== EXPLOSION au passage du feu
    if t > T_F then
        for _, q in ipairs(FL) do
            local u = (t - (T_F + q.d / V_I + q.dt)) / q.vie
            if u > 0 and u < 1 then
                local x, y, z = P(q.d, q.y, q.z + 70 * u)
                local al = min(1, u * 8) * (1 - L(0.75, 1, u))
                local bx, by, bz = Vers(x, y, z, -70)                   -- fond : rouge profond, plus grand, derriere
                ZK.HFlipbook("zk_flamme_c", bx, by, bz + 20, q.T * 1.35 * (0.85 + 0.3 * u), q.rot + 0.6, u, al * 0.9, 0.12, 0.002)
                ZK.HFlipbook(q.pl, x, y, z, q.T * (0.8 + 0.35 * u), q.rot, u, al, 1.4, 0.04)      -- milieu : orange sature
                if u < 0.65 then                                        -- devant : coeur creme tres lumineux
                    local cx, cy, cz = Vers(x, y, z, 55)
                    ZK.HFlipbook("zk_flamme_a", cx, cy, cz - 10, q.T * 0.55, q.rot - 0.4, u / 0.65, al * (1 - L(0.4, 0.65, u)), 6, 0.25)
                end
            end
        end
        for i, c in ipairs(CE) do
            local d = c[1]
            local tf = T_F + d / V_I
            local ox, oy, oz = P(d, c[2] * Demi(d), 70)
            local o = Vector(ox, oy, oz)
            -- dome de feu (maillage de reference, nappe) qui gonfle et s'efface
            local ud = (t - tf) / 0.42
            if ud > 0 and ud < 1 then
                local gx, gy = P(d, c[2] * Demi(d) * 0.6, 0)
                ZK.HDome("zk_nappe", gx, gy, p.z, (130 + 0.25 * d) * (0.5 + 0.7 * ud ^ 0.5), 0.75, t, 0.45 * (1 - ud) ^ 1.6, 0.5, 0.01)
            end
            -- langues qui jaillissent vers le haut
            local u = (t - tf) / 0.45
            if u > 0 and u < 1 then
                for k = 0, 1 do
                    local x, y, z = P(d + (k - 0.5) * 70, c[2] * Demi(d) + (k - 0.5) * 50, 90 + 90 * u)
                    ZK.HFlipbook("zk_langue", x, y, z, 260 + 60 * k, -1.2 + 0.6 * k + 0.2 * i, u, min(1, u * 10) * (1 - L(0.8, 1, u)), 2.5, 0.06)
                end
            end
            -- coeur du choc + eclats
            local ub = (t - tf) / 0.5
            if ub > 0 and ub < 1 then
                ZK.HSprite("zk_boule", ox, oy, oz, 240 + 100 * ub, 240 + 100 * ub, 0, 0, (1 - ub) ^ 1.5, 4, 0.12)
                ZK.HFlipbook("zk_eclat", ox, oy, oz + 10, 280, i * 1.3, min(1, ub * 1.4), 1 - L(0.6, 1, ub), 3, 0.08)
            end
            -- traits orange qui partent dans tous les sens puis flottent (signature de Katon_10)
            ZK.Gerbe(31 + i * 7, 22, t, { t0 = tf, duree = 0.08, vie = 0.9, vie_var = 0.4, v = 950, v_var = 0.5, frein = 2.0, g = 120,
                pos = o, dir = Z, cone = 1.5 }, function(k, uu, x, y, z, vx, vy, vz)
                local sp = sqrt(vx * vx + vy * vy + vz * vz)
                ZK.HTrait("zk_trait_t", x, y, z, vx + 0.01, vy, vz, 26 + 0.08 * sp, 6, 1 - uu * uu, 2.2, 0.05)
            end)
            -- fumee basse chassee (rouge sombre), qui s'efface vite
            ZK.Gerbe(57 + i * 5, 4, t, { t0 = tf + 0.05, duree = 0.05, vie = 0.85, v = 420, frein = 2.8, pos = Vector(ox, oy, p.z + 45), dir = f, cone = 1.5 },
                function(k, uu, x, y, z)
                    ZK.HSprite("zk_fumee_bn", x, y, z, 220 + 160 * uu, 150 + 100 * uu, k * 1.7, 2 + 10 * uu, 0.75 * (1 - uu) ^ 1.5, 0.02, 0.001)
                end)
            -- sol de l'explosion (brule sombre + fissures de feu), bref
            local us = (t - tf - 0.05) / 1.1
            if us > 0 and us < 1 then
                local x, y = P(d, c[2] * Demi(d) * 0.5, 0)
                local T = (260 + 0.3 * d)
                ZK.Sol("zk_sol", x, y, p.z, T, i * 2.1, 0, 0.8 * min(1, us * 8) * (1 - us) ^ 1.4)
                ZK.HSol("zk_sol_em", x, y, p.z + 0.4, T, i * 2.1, 0.9 * min(1, us * 8) * (1 - us) ^ 2.2, 1.0, 0.02)
            end
        end
    end
    ZK.Dessiner(cam)
    -- lumiere dynamique (UE5) : claquement, puis brasier
    if ia > 0 and ia < 1.6 then
        local I = L(0, 0.08, ia) * (1 - L(0.35, 1.2, ia))
        S.Lumiere(e:EntIndex() * 16 + 1, p + f * 380 + Z * 160, 1100, 3.0 * I)
    end
end

-- ===================== 27/11 V3 « SOUFFLE PUIS EXPLOSION » (Toshi sur la nuee ardente : « nan la smoke j aime pas et en gros sa fait un
-- souffle apres explosion » ; V1 : « l explosion j aime aps du tout ») : 1. SOUFFLE de cendre (0,55 s) : le lanceur expire d'un coup un
-- jet rapide en CONE qui s'elargit vers l'avant : trainees de rubans sombres (gris-brun chaud, rouge tres sombre) qui filent en HELICE
-- (comme les trainees sombres de la tornade ref3), quelques braises ; pas de fumee cotonneuse ; 2. claquement de dents : etincelle qui
-- court dans le cone ; 3. tout le cone S'EMBRASE de l'avant vers le fond en MASSES de flammes pleines (FR.Masse : coeur blanc-jaune,
-- orange vif, peu de noir), souffle au sol, braises, grosse lumiere. Rien de droit. Minutages : D.SOUFFLE (en haut du fichier).
-- Interrupteur client : ark_katon_c_rubans 1 (defaut) / 0 = DA d'avant (DessinerZK). Sauvegardes : _travail_v/avant_c_rubans/.
-- Arkaia (natures V2) : plus de convar ark_katon_c_rubans, sa valeur par defaut (1) est figee. Rendu fige « storm » (D.Dessiner) :
-- les rubans et la DA d'avant ne sont plus atteints (assets des anciens rendus non livres).
local RUBANS_C = true
-- masses de flammes le long du cone (distance, cote x demi-largeur, hauteur, retard, rayon)
local MA = {}
for k = 1, 13 do
    local d = 70 + (LONG - 70) * ((k - 0.5 + 0.6 * (H(k, 171) - 0.5)) / 13)
    MA[k] = { d = d, y = (2 * H(k, 172) - 1) * Demi(d) * 0.6, z = 38 + 0.1 * d + 25 * H(k, 173), dt = 0.05 * H(k, 174),
        R = (46 + 0.1 * d) * (0.9 + 0.35 * H(k, 175)), vie = 0.8 + 0.25 * H(k, 176) }
end
local SO = { 150, 420, 690 }
local function SolSous(x, y, z)
    if not util or not util.TraceLine then return z - 40 end
    local tr = util.TraceLine({ start = Vector(x, y, z + 8), endpos = Vector(x, y, z - 400), mask = MASK_SOLID_BRUSHONLY })
    return tr and tr.Hit and tr.HitPos.z or z - 40
end
local TEINTES = { "cendre_f", "cendre_s", "cendre_r", "cendre_s", "cendre_f", "cendre_r", "cendre" }
local function DessinerRubans(e, t, cam)
    local FR = S.FEUREF
    local f, r = Base(e)
    local p = e:GetDepart()
    local lan = e:GetLanceur()
    local bouche = p + Z * 62 + f * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then bouche = m:GetTranslation() + f * 9 + Z end
    end
    local E = e.FBR
    if not E then E = { sol = {} } e.FBR = E end
    local ia = t - T_E
    if ia > 0.1 and ia < 2.4 and not E.secoue then E.secoue = true S.Secouer(9, 0.8) end
    if t <= T_B - 0.05 then return end
    local g = (e:GetGraine() or 1) % 97
    local id = e:EntIndex() * 16
    local sol = p.z
    local function P(d, y, z) return p.x + f.x * d + r.x * y, p.y + f.y * d + r.y * y, sol + z end
    local GA, GF, GP = FR.Groupe(0, 1), FR.Groupe(0, 1), FR.Groupe(0.4, 1)
    -- 1. SOUFFLE : trainees sombres en helice dans un cone qui s'elargit, emises pendant D_B, consumees par l'embrasement
    local bx, by, bz = bouche.x, bouche.y, bouche.z
    local hz = bz - sol
    for j = 1, 150 do
        local fil = j > 132                                         -- 18 larges rubans de remplissage translucides
        local tb = T_B + D_B * 0.9 * H(j, g + 500)
        local a = t - tb
        local tcons = T_F + 0.3 * H(j, g + 509)                      -- la trainee est avalee par le feu
        if a > 0 and t < tcons + 0.25 then
            local v = 1500 + 600 * H(j, g + 501)
            local head = min(LONG + 40, v * a * (1 - 0.35 * L(0.25, 0.8, a)))
            local tail = max(0, head - (170 + 170 * H(j, g + 502)))
            local sg = H(j, g + 503) < 0.5 and -1 or 1
            local th0 = H(j, g + 504) * 6.2832 + sg * 4 * t
            local spin = sg * (0.010 + 0.012 * H(j, g + 505))
            local rf = (fil and 0.1 or 0.12) + (fil and 0.5 or 0.78) * H(j, g + 506) ^ 0.9
            local w0 = fil and (16 + 10 * H(j, g + 507)) or (7 + 7 * H(j, g + 507))
            local kk = L(0, 0.05, a) * (1 - L(tcons, tcons + 0.25, t))
            if head - tail > 2 and kk > 0.01 then
                local pts = {}
                for i = 0, 12 do
                    local s = tail + (head - tail) * i / 12
                    local rad = (10 + Demi(s) * 0.85) * rf
                    local th = th0 + spin * s
                    local c, sn = cos(th), sin(th)
                    local zz = max(12, hz + (36 - hz) * min(1, s / 400) + sn * rad * 0.55)
                    pts[#pts + 1] = { bx + f.x * s + r.x * c * rad, by + f.y * s + r.y * c * rad, sol + zz, w0 * (1 + s / 220) * sin(pi * i / 12) ^ 0.7 + 0.3, 1 }
                end
                FR.Ruban(GA, pts, (fil and 0.38 or 1.0) * kk, fil and "cendre" or TEINTES[1 + j % #TEINTES], H(j, g + 508))
            end
        end
    end
    -- braises qui rougeoient, emportees par le souffle
    for k2 = 1, 18 do
        local tb = T_B + D_B * H(k2, g + 520)
        local a = t - tb
        if a > 0 and t < T_F + 0.2 then
            local s = min(LONG, (1300 + 500 * H(k2, g + 521)) * a * (1 - 0.4 * L(0.2, 0.8, a)))
            local th = H(k2, g + 522) * 6.2832 + 3 * t
            local rad = (10 + Demi(s) * 0.8) * H(k2, g + 523)
            FR.Braise(GA, bx + f.x * s + r.x * cos(th) * rad, by + f.y * s + r.y * cos(th) * rad, sol + max(12, hz + (36 - hz) * min(1, s / 400) + sin(th) * rad * 0.5),
                1.1 + H(k2, g + 524), 0.4 + 0.4 * sin(t * 9 + k2))
        end
    end
    -- 2. CLAQUEMENT DE DENTS : etincelle a la bouche, qui court dans le cone
    if ia > 0 and ia < 0.2 then FR.Lueur(GF, bx + f.x * 14, by + f.y * 14, bz, 60 + 120 * ia, 1 - ia / 0.2) end
    local sF = (t - T_F) * V_I
    if sF > 0 and sF < LONG + 60 then
        local x, y, z = P(min(sF, LONG), 0, 42 + 10 * sin(t * 30))
        FR.Lueur(GF, x, y, z, 70, 0.9)
        FR.Braise(GF, x, y, z, 3, 1)
    end
    -- 3. EXPLOSION : le cone s'embrase de l'avant vers le fond en masses de flammes pleines qui gonflent et roulent
    for i, m in ipairs(MA) do
        local ti = t - (T_F + m.d / V_I + m.dt)
        if ti > 0 and ti < m.vie then
            local x, y, z = P(m.d, m.y, m.z)
            FR.Masse(GP, { x = x, y = y, z = z, R = m.R, t = ti, vie = m.vie, g = g + 200 + i * 23, n = 13, ax = r.x, ay = r.y, az = 0, om = 6 * (i % 2 == 0 and 1 or -1) })
        end
    end
    -- souffle au sol (anneaux courbes) + braises projetees, sur 3 points ; lumiere forte qui suit l'embrasement
    for i, d in ipairs(SO) do
        local ti = t - (T_F + d / V_I + 0.08)
        if ti > 0 and ti < 2.0 then
            local x, y = P(d, 0, 0)
            local sz = E.sol[i]
            if not sz then sz = SolSous(x, y, sol + 40) E.sol[i] = sz end
            FR.Explosion(GP, { x = x, y = y, z = sz + 50, R = 110 + 0.05 * d, t = ti, g = g + 400 + i * 31, n = 0, nb = 0, nc = 0, W = 8, sol = sz, anneaux = 1 })
            if ti < 1.3 then S.Lumiere(id + 1 + i, Vector(x, y, sz + 90), 1000, 7 * L(0, 0.08, ti) * (1 - L(0.2, 1.3, ti))) end
        end
    end
    FR.Dessiner(GA, cam)
    FR.Dessiner(GF, cam)
    FR.Dessiner(GP, cam)
end
function D.Dessiner(e, t, cam)
    -- 27/11 rendu « storm » (Nuee ardente d'Asuma, effets d'origine de Storm : cl_feu_storm.lua) : convar client ark_katon_c_rendu = storm
    local RENDU_C = "storm"                                       -- Arkaia : plus de convar ark_katon_c_rendu, valeur par defaut figee
    if RENDU_C == "storm" and S.DessinerCStorm then return S.DessinerCStorm(e, t, cam) end      -- 27/11 : C STORM VALIDE, rendu par defaut
    if not S.FEUREF or not RUBANS_C then return DessinerZK(e, t, cam) end
    return DessinerRubans(e, t, cam)
end

