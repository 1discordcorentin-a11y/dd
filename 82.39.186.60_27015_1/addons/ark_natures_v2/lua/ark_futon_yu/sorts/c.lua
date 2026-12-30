-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/sorts/c.lua
-- Futon C (25/11/2026) « Zone de levitation » (idee de Toshi, mots exacts : « une zone de futon qui se met au sol et qui fait leviter un peu tout le monde … ils ne peuvent
-- pas trop bouger … c'est a haute vitesse … ca leur fait des coupures sur le corps, et c'est super complique a en sortir »). Meme DA que le D (brins blancs doux, reflets).
-- Geste vers le sol -> rafale rasante -> la zone s'ouvre (R 170) et dure 3,2 s : le vent tourne a toute vitesse au ras du sol, tout le monde dedans flotte a ~40 u,
-- deplacements freines, rappel vers le centre pres du bord, une coupure toutes les 0,3 s. Le lanceur n'est pas touche. Fin : le vent retombe, ils redescendent doucement.
local S = ARK_FUTON_YU
local function SonR(e, nom, niv, pitch, vol) local N = ARK_NV2 S.Son(e, nom, (N and N.NiveauSon) and N.NiveauSon("futon/c", niv or 85) or niv, pitch, vol) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang (ark_nv2/sh_portee_sons.lua)
local D = {}
S.SORTS.c = D
local T_G, T_Z, T_D = 0.36, 0.60, 3.2       -- geste, ouverture de la zone, duree
D.duree = T_Z + T_D + 0.9
D.retard = 0.05
D.suivre = T_Z                              -- 09/12 : le depart suit le lanceur pendant le geste (main, rafale)
local R = 150
local VIT = 55                              -- vitesse de deplacement en levitation (marche normale : 200) : on peut sortir, mais lentement
local HL = 40                               -- hauteur de levitation
local Z = Vector(0, 0, 1)
-- 09/12 (FPS des techniques, Slayn : « je peux perdre 30 FPS sur une technique… zone de levitation… 100 FPS… je passe a 70 ») :
-- mesure en direct chez Slayn, la zone coute 3,6 a 3,9 ms de Lua par image (~8 000 quads, 4 appels mesh.* par sommet).
-- ark_futon_lev_cache (convar SERVEUR repliquee, non archivee ; 0 par defaut = comme avant) : a 1, la zone est reconstruite dans
-- des IMesh une image sur N (N = FPS / 30 arrondi en dessous, 4 au plus ; 4 parties decalees : cout regulier), et les IMesh sont
-- redessines a chaque image dans le meme ordre. Ce qui se voit : la zone s'anime a 30-40 Hz au lieu de chaque image ; sous 60 FPS
-- (N = 1) rien ne change (dessin d'avant). Les IMesh recoivent les memes bandes, dans le meme ordre, que le dessin d'avant.
local LEVC = { cv = GetConVar("ark_futon_lev_cache") or CreateConVar("ark_futon_lev_cache", "0", FCVAR_REPLICATED,
    "Futon c (levitation) : 1 = zone et jets reconstruits a ~30 Hz dans des IMesh, redessines a chaque image (0 = comme avant)",
    0, 1), n = 0, c = {} }

-- ================================================================== ANIMATION DE LEVITATION (partagee) : joueurs marques par le serveur (NWFloat ArkFutonLeve)
local function Leve(p) return p.GetNWFloat and p:GetNWFloat("ArkFutonLeve", 0) > CurTime() end
local POIDS = {}                 -- client : joueurs au corps relache, et leur fondu (PreRender ArkFutonYU_Levite)
hook.Add("CalcMainActivity", "ArkFutonYU_Levite", function(p)
    if not Leve(p) then return end
    if CLIENT and not POIDS[p] and p:Alive() then POIDS[p] = 0 end
    local sq = p:LookupSequence("swim_idle_all")
    if not sq or sq <= 0 then sq = p:LookupSequence("swimming_all") end
    if sq and sq > 0 then
        p.CalcIdeal, p.CalcSeqOverride = ACT_MP_SWIM, sq
        return ACT_MP_SWIM, sq
    end
end)
hook.Add("UpdateAnimation", "ArkFutonYU_Levite", function(p)
    if not Leve(p) then return end
    p:SetPlaybackRate(p:GetNWFloat("ArkFutonVide", 0) > CurTime() and 0.05 or 0.32)
    return true
end)

if SERVER then
    -- 26/11 anims de lancer (ark_mudras_local, sh_lancers.lua) : pendant l'anim de lancer du lanceur, pas de geste GMod ;
    -- sans cet addon (ou mudras coupes) : gestes d'avant
    local function GesteLanceur(p, act, d)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.LancerEnCours and ARK_MUDRAS_NV2.LancerEnCours(p) then return end
        S.Geste(p, act, d)
    end
    function D.Preparer(e, p)
        e:SetC1(S.PointVise(p, math.max(S.Valeur(e, "portee", 650), 50)))   -- 08/12 : au viseur ; 09/12 (Toshi) : 300 -> 650 u au plus, panel : portee
        e.Etat = { dans = {}, n = 0 }
        timer.Simple(0.05 + T_G - 0.2, function() if IsValid(p) then GesteLanceur(p, ACT_HL2MP_GESTURE_RANGE_ATTACK_SLAM or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE, 0.6) end end)
        timer.Simple(0.05 + T_G, function() SonR(e, "s_whoosh.wav", 85, 92, 0.9) end)
        timer.Simple(0.05 + T_Z - 0.04, function() SonR(e, "s_senpu.wav", 88, 96, 0.85) end)
        timer.Simple(0.05 + T_Z + 0.1, function() SonR(e, "s_tornade.wav", 82, 112, 0.6) end)
    end

    function D.Penser(e, t)
        local st = e.Etat
        local age = t - T_Z
        if age < 0 then return end
        local c = e:GetC1()
        if age > T_D then
            if not st.fin then
                st.fin = true
                S.LacherTout(e)                                             -- Arkaia : fin de la zone, les prises tombent
                S.Evt("c_fin", e, 1, c, Vector(1, 0, 0), R)
                SonR(e, "s_goheki.wav", 84, 92, 0.7)
            end
            return
        end
        local ouv = math.min(age / 0.3, 1)
        for i, b in ipairs(S.Victimes(e:GetLanceur())) do
            local pos = b:GetPos()
            local dx, dy = pos.x - c.x, pos.y - c.y
            local r = math.sqrt(dx * dx + dy * dy)
            if r < R * ouv + 12 and pos.z - c.z < 160 and pos.z - c.z > -40 then
                local d = st.dans[b]
                if not d then
                    d = { t = t, coupe = t + 0.12 + 0.07 * (i % 3) }
                    st.dans[b] = d
                    SonR(e, "s_dash.wav", 78, 118, 0.5)
                    hook.Run("ArkErm_Debug", "futon_yu c levite " .. b:Nick())
                end
                -- levitation : ressort vers la hauteur, petit balancement ; deplacements freines ; rappel vers le centre pres du bord
                -- Arkaia : la levitation est une prise ARK_CC (« root », duree_levitation du panel, bornee a la fin de la
                -- zone) ; refusee ou ecoulee, la victime n'est plus soulevee (les coupures continuent tant qu'elle est dedans).
                if S.Tenu(e, b, "root", math.min(S.Valeur(e, "duree_levitation", T_D), T_D - age)) then
                    local v = b:GetVelocity()
                    local m = math.min((t - d.t) / 0.45, 1)
                    local zt = c.z + HL * m + 5 * math.sin(t * 2.6 + i * 1.9)
                    local vz = math.Clamp((zt - pos.z) * 6, -110, 170)
                    if b.OnGround and b:OnGround() then vz = 260 end
                    -- direction voulue par le joueur -> derive lente, sans a-coup (aucune poussee, aucun rappel)
                    local wx, wy = 0, 0
                    if b.KeyDown then
                        local y = Angle(0, b:EyeAngles().y, 0)
                        local w = y:Forward() * ((b:KeyDown(IN_FORWARD) and 1 or 0) - (b:KeyDown(IN_BACK) and 1 or 0)) + y:Right() * ((b:KeyDown(IN_MOVERIGHT) and 1 or 0) - (b:KeyDown(IN_MOVELEFT) and 1 or 0))
                        local l = math.sqrt(w.x * w.x + w.y * w.y)
                        if l > 0.01 then wx, wy = w.x / l * VIT, w.y / l * VIT end
                    end
                    if b.ArkFutonVeut then wx, wy = b.ArkFutonVeut.x * VIT, b.ArkFutonVeut.y * VIT end   -- banc de test seulement (bots)
                    b:SetVelocity(Vector((wx - v.x) * 0.35, (wy - v.y) * 0.35, vz - v.z))
                    b.ArkFutonLeve = CurTime() + 0.2
                    if b.SetNWFloat and (b.ArkFutonNW or 0) < CurTime() then b.ArkFutonNW = CurTime() + 0.1 b:SetNWFloat("ArkFutonLeve", CurTime() + 0.3) end
                end
                -- lames qui montent du sol et le traversent ; la coupure tombe quand la lame passe dans le corps (0,12 s apres)
                if t >= d.coupe then
                    d.coupe = t + 0.42
                    d.passe = t + 0.12
                    st.n = st.n + 1
                    S.Evt("c_lame", e, 10 + st.n % 900, b:WorldSpaceCenter(), e:GetCap():Forward(), c.z)
                    SonR(e, "s_whoosh.wav", 74, 128 + (st.n % 3) * 6, 0.4)
                end
                if d.passe and t >= d.passe then
                    d.passe = nil
                    S.Evt("c_coupe", e, 1000 + st.n % 900, b:WorldSpaceCenter(), Vector(1, 0, 0), st.n)
                    S.Coup(e, b, "c_coupe")                                 -- Arkaia : degats (une coupure)
                    SonR(e, "s_kunai_hit.wav", 76, 112 + (st.n % 4) * 6, 0.5)
                    S.Reaction(b, "arkaia_m_beaten_upfront_head", 0.25)
                    hook.Run("ArkErm_Debug", "futon_yu c lame coupe " .. b:Nick())
                end
            elseif st.dans[b] then
                hook.Run("ArkErm_Debug", "futon_yu c sort " .. b:Nick())
                st.dans[b] = nil
                S.Lacher(e, b)                                              -- Arkaia : sorti de la zone, son controle tombe
            end
        end
    end
    return
end

-- ================================================================== CLIENT
local Y, L = S.Y, S.Lisse
local cos, sin, min, max, pi, floor = math.cos, math.sin, math.min, math.max, math.pi, math.floor
local E1, E2 = Vector(1, 0, 0), Vector(0, 1, 0)
-- 08/12 soir (FPS en guerre, relais : C alloue 17 a 43 Ko par dessin chez les joueurs) : options des appels, points des rubans,
-- centres et axes des arcs RECYCLES (lus tout de suite par Y.Arc, Y.Brin, Y.Filet, Y.Lueur, Y.Losange, qui ne les gardent pas) ;
-- axes constants poses une fois ; sommes de Vector ecrites composante par composante, dans le meme ordre. Meme image.
local OPT = {}
local function Op(cle)
    local t = OPT[cle]
    if not t then t = {} OPT[cle] = t end
    return t
end
local VC, VD = Vector(), Vector()
local AX_DISQUE = Vector(0, 0, 0.5) + E1 * 0.5 + E2 * 0.4
local AX_BORD = Z * 0.8 + E1 * 0.3
local AX_TRAIT = Vector(0, 1, 0.06)
local AX_GESTE = { [0] = Vector(0, 1, 0.25 * (0 * 2 - 1)), [1] = Vector(0, 1, 0.25 * (1 * 2 - 1)) }
local BLANC_C, VERT_C = { 255, 255, 252 }, { 235, 255, 246 }

-- os : corps relache qui flotte (tete en arriere, bras ecartes, jambes qui pendent), poids fondu
local OS = {
    { "ValveBiped.Bip01_Spine1", 0, -9, 0 }, { "ValveBiped.Bip01_Spine2", 0, -9, 0 }, { "ValveBiped.Bip01_Head1", 0, -24, 0 },
    { "ValveBiped.Bip01_L_UpperArm", 20, 0, 0 }, { "ValveBiped.Bip01_R_UpperArm", -20, 0, 0 },
    { "ValveBiped.Bip01_L_Thigh", 0, -5, 0 }, { "ValveBiped.Bip01_R_Thigh", 0, 5, 0 }, { "ValveBiped.Bip01_L_Calf", 0, -22, 0 }, { "ValveBiped.Bip01_R_Calf", 0, -22, 0 },
    { "ValveBiped.Bip01_L_Foot", 0, 24, 0 }, { "ValveBiped.Bip01_R_Foot", 0, 28, 0 },
}
-- 16/12 (FPS dans les villages) : l'etat de TOUS les joueurs etait lu a chaque image, meme sans aucune levitation. On les cherche
-- 10 fois par seconde ; ceux qu'on a trouves (POIDS) sont animes a chaque image, comme avant. Un joueur anime est trouve des la
-- premiere image par CalcMainActivity, qui lit deja son etat ; la recherche couvre ceux que le jeu n'anime pas. La fin est lue a
-- chaque image.
local prochaineLev = 0
hook.Add("PreRender", "ArkFutonYU_Levite", function()
    local rt = RealTime()
    if rt >= prochaineLev then
        prochaineLev = rt + 0.1
        for _, p in ipairs(player.GetAll()) do
            if not POIDS[p] and Leve(p) and p:Alive() then POIDS[p] = 0 end
        end
    end
    if next(POIDS) == nil then return end
    local now, ft = CurTime(), FrameTime()
    for p, w in pairs(POIDS) do
        if not IsValid(p) then
            POIDS[p] = nil
        else
            local cible = (Leve(p) and p:Alive()) and 1 or 0
            w = math.Approach(w, cible, ft * (cible > 0 and 3.2 or 4.5))
            POIDS[p] = (w > 0 or cible > 0) and w or nil
            local k = w * w * (3 - 2 * w)
            local ph = p:EntIndex() * 1.7
            for i, o in ipairs(OS) do
                local b = p:LookupBone(o[1])
                if b then
                    local f = k * (1 + 0.30 * sin(now * 1.9 + ph + i * 0.9))
                    p:ManipulateBoneAngles(b, Angle(o[2] * f, o[3] * f, o[4] * f))
                end
            end
            local bp = p:LookupBone("ValveBiped.Bip01_Pelvis")
            if bp then p:ManipulateBoneAngles(bp, Angle(k * 5 * sin(now * 1.3 + ph), k * 4 * sin(now * 1.7 + ph * 2), k * 5 * cos(now * 1.1 + ph))) end
        end
    end
end)

-- la zone (v2, epuree) : disque au sol simple + grands rubans qui MONTENT ; o = ouverture du rayon, a = alpha, lev = montee
local function Zone(c, o, a, t, g, cam, lev, part)  -- part (09/12, cache) : 1 disque et bord, 2 et 3 rubans 1-5 / 6-10, 4 losanges et traits ; nil = tout
    if a <= 0.01 or o <= 0.02 then return end
    local RO = R * o
    local sol = c.z
    -- 1. disque : 6 larges arcs bien separes, plus vite au centre
    for k = 1, (part == nil or part == 1) and 6 or 0 do
        local f = (k - 0.5) / 6
        VC:SetUnpacked(c.x, c.y, sol + 5 + 2 * (k % 2))
        local OP = Op("c:disque") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.encre, OP.vert, OP.tex = a * 0.7, t * 2 + k, 0.9, k % 2 == 0 and 0.6 or 0, 7, k % 2 == 0 and 1, 1, k % 2 == 1 and "yu_ruban" or nil
        Y.Arc(VC, E1, E2, AX_DISQUE, RO * (0.12 + 0.76 * f) * 1.05, RO * (0.12 + 0.76 * f), k * 2.39 + t * 7.5, 1.9 + 0.5 * f, 3 + 2.8 * f, cam,
            OP)
    end
    -- 2. bord net : un seul anneau qui tourne
    for k = 1, (part == nil or part == 1) and 3 or 0 do
        VC:SetUnpacked(c.x, c.y, sol + 7)
        local OP = Op("c:bord") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.encre, OP.vert, OP.tex = a * 0.80, t * 2 + k, 0.8, 0.6, 8, 1, 1, "yu_ruban"
        Y.Arc(VC, E1, E2, AX_BORD, RO, RO, k * 2.094 + t * 5.5, 2.7, 4.2, cam, OP)
    end
    -- 3. le vent qui MONTE : grands rubans verticaux souples, lents a lire, qui s'effacent en haut
    for k = (part == 3) and 6 or 1, (part == nil or part == 3) and 10 or (part == 2 and 5 or 0) do
        local per = 1.05 + 0.35 * S.H(g, k + 80)
        local ph = t / per + S.H(g, k + 90)
        local n = floor(ph)
        ph = ph - n
        local gg = (g + k * 17 + n * 7) % 997
        local an0 = k / 10 * 2 * pi + S.H(gg, 2) * 0.5
        local r0 = RO * (k % 3 == 0 and 0.35 or 0.80) * (0.85 + 0.25 * S.H(gg, 1))
        local HT = 140 * lev
        local z0 = -0.86 + 1.70 * ph
        local pts = S.PtsListe("sorts/c:190")
        for i = 0, 22 do
            local u = i / 22
            local q = min(max(z0 + 0.86 * u, 0), 1)
            local an = an0 + 0.45 * q + 0.10 * sin(q * 7 - t * 5 + k)
            local r = r0 * (1 - 0.18 * q)
            S.Pt(pts, c.x + cos(an) * r, c.y + sin(an) * r, sol + 4 + HT * q, (5 + 3.5 * S.H(gg, 3)) * max(sin(pi * u ^ 1.1), 0) ^ 0.7 + 0.1, L(0, 0.2, u) * L(1, 0.85, u) * L(0, 0.04, q) * L(1, 0.60, q), -sin(an), cos(an), 0)
        end
        local OP = Op("c:monte") OP.a, OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo, OP.encre, OP.vert, OP.tex = a * 0.78, 0.3, 8, -t * 1.5 + k, 1, 0.6, k % 2 == 0 and 1, 1, k % 2 == 0 and "yu_ruban" or nil
        Y.Brin(pts, cam, OP)
    end
    -- losanges verts (eclats Yuno) qui montent en tournant : peu nombreux
    for k = 1, (part == nil or part == 4) and 9 or 0 do
        local per = 1.5 + 0.5 * S.H(g, k + 400)
        local ph = t / per + S.H(g, k + 410)
        local n = floor(ph)
        ph = ph - n
        local gg = (g + k * 23 + n * 11) % 997
        local an = S.H(gg, 1) * 6.283 + ph * 2.2
        local r = RO * (0.25 + 0.65 * S.H(gg, 2))
        local tn = t * 2.4 + k
        local d = VD d:SetUnpacked(sin(tn) * 0.55, cos(tn * 1.2) * 0.55, 0.9)
        d:Normalize()
        Y.Losange(c.x + cos(an) * r, c.y + sin(an) * r, sol + 8 + 130 * ph * lev, d, 9 + 7 * S.H(gg, 3), 2.4 + 1.4 * S.H(gg, 4), a * L(0, 0.12, ph) * L(1, 0.65, ph), cam)
    end
    -- 4. quelques traits de vitesse seulement
    for k = 1, (part == nil or part == 4) and 2 or 0 do
        local r = RO * (0.62 + 0.14 * k)
        VC:SetUnpacked(c.x, c.y, sol + 22 + 26 * k * lev)
        local OP = Op("c:vitesse") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns = a * 0.5, t * 4 + k, 1, 0, 6
        Y.Arc(VC, E1, AX_TRAIT, Z, r, r, k * 2.9 + t * (12 + k), 0.9, 2.6, cam, OP)
    end
end

-- 09/12 (cache, voir LEVC) : une partie (zone 1 a 4, ou la Porte d'un joueur) est reconstruite dans une liste { materiau, IMesh,
-- ... } une image sur N (decalage par partie, par entite et par joueur : cout regulier), sinon sa liste est redessinee ; parties
-- dans l'ordre d'avant. Une partie non dessinee a l'image precedente est refaite tout de suite (jamais d'ancienne pose). Vue de
-- l'ecran seulement (passes d'eau et autres cibles : dessin d'avant, l'oeil y est different).
local function LevVider(C)
    for k, l in pairs(C.l) do for i = 2, #l, 2 do l[i]:Destroy() end C.l[k] = nil end
end
local function Partie(C, k, f, d, n, fn, ...)
    local l = C.l[k]
    if not l or C.vk[k] ~= f - 1 and C.vk[k] ~= f or C.fk[k] ~= f and d % n == 0 then
        C.fk[k] = f
        local old = l
        l = {}
        Y.EnrDebut(l)
        local ok, err = pcall(fn, ...)
        Y.EnrFin()
        C.l[k] = l
        if old then for i = 2, #old, 2 do old[i]:Destroy() end end
        if not ok then error(err, 0) end
    end
    C.vk[k] = f
    for i = 1, #l, 2 do render.SetMaterial(l[i]) l[i + 1]:Draw() end
end
local function Cache(e)
    local C = LEVC.c[e]
    if not C then C = { l = {}, fk = {}, vk = {} } LEVC.c[e] = C end
    C.vu = RealTime()
    return C
end
local OFFS = { [2] = { 0, 1, 1, 0 }, [3] = { 0, 1, 2, 2 } }      -- image de reconstruction de chaque partie (cout par image equilibre)
local function ZoneCache(e, n, c, o, a, t, g, cam, lev)
    local C, f = Cache(e), FrameNumber()
    local d, of = f + e:EntIndex(), OFFS[n]
    for gi = 1, 4 do Partie(C, gi, f, d + (of and of[gi] or gi - 1), n, Zone, c, o, a, t, g, cam, lev, gi) end
end
timer.Create("ArkFutonYU_LevCache", 1, 0, function()    -- N d'apres les FPS de la derniere seconde ; vide les caches inutiles
    local f, now = FrameNumber(), RealTime()
    local fps = LEVC.f0 and (f - LEVC.f0) / max(now - LEVC.t0, 0.05) or 0
    LEVC.f0, LEVC.t0 = f, now
    LEVC.n = LEVC.cv:GetBool() and min(4, floor(fps / 30)) or 0
    for e, C in pairs(LEVC.c) do
        if (LEVC.n <= 1 and not ARK_FUTON_LEVC_N) or not IsValid(e) or now - C.vu > 1 then
            LevVider(C) LEVC.c[e] = nil
        else
            for k, l in pairs(C.l) do                    -- Porte d'un joueur sorti de la zone
                if C.vk[k] < f - 2 then for i = 2, #l, 2 do l[i]:Destroy() end C.l[k], C.vk[k], C.fk[k] = nil, nil, nil end
            end
        end
    end
end)

-- le jet qui PORTE une personne : le vent sort du sol, s'ouvre sous ses pieds, l'enveloppe et file au-dessus de sa tete
local function Porte(b, sol, t, g, cam, a)
    local p = b:GetPos()
    local pied = max(p.z - sol, 4)
    local haut = pied + 92
    local function Prof(z)                         -- rayon du jet a la hauteur z
        if z < pied then return 6 + 12 * (z / pied) ^ 1.4 end
        return 18 + 2 * L(pied, pied + 30, z) - 6 * L(pied + 40, haut, z)
    end
    local col = S.PtsListe("sorts/c:col")           -- colonne douce sous les pieds
    for i = 0, 10 do
        local z = (pied + 14) * i / 10
        S.Pt(col, p.x + 1.5 * sin(z * 0.2 - t * 12), p.y, sol + 3 + z, Prof(z) * 0.7, L(0, 0.15, i / 10) * L(1, 0.7, i / 10))
    end
    local OP = Op("c:colonne") OP.a, OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo, OP.rampe, OP.fond, OP.encre = a * 0.32, 1, 12, -t * 4, 0.9, 0.4, "blanc", 0.8, 1
    Y.Brin(col, cam, OP)
    for k = 1, 6 do
        local per = 0.55 + 0.16 * S.H(g + k, 1)
        local ph = (t / per + S.H(g + k, 2)) % 1
        local z0 = -0.8 + 1.65 * ph
        local an0 = k / 6 * 2 * pi + g
        local pts = S.PtsListe("sorts/c:241")
        for i = 0, 18 do
            local u = i / 18
            local q = min(max(z0 + 0.8 * u, 0), 1)
            local z = 3 + haut * q
            local an = an0 + 2.3 * q + t * 1.6
            local r = Prof(z) + 1.6 * sin(q * 12 - t * 14 + k)
            S.Pt(pts, p.x + cos(an) * r, p.y + sin(an) * r, sol + z, (3.4 + 1.6 * S.H(g + k, 3)) * max(sin(pi * u ^ 1.1), 0) ^ 0.7 + 0.1, L(0, 0.22, u) * L(1, 0.85, u) * L(0, 0.04, q) * L(1, 0.70, q), -sin(an), cos(an), 0)
        end
        local OP = Op("c:porte") OP.a, OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo, OP.encre, OP.vert = a * 0.8, 0.4, 7, -t * 4 + k, 1, k % 3 == 0 and 0.6 or 0, k % 3 == 0 and 1, 1
        Y.Brin(pts, cam, OP)
    end
    VC:SetUnpacked(p.x, p.y, max(p.z - 4, sol + 4))
    local OP = Op("c:porte_a1") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.encre, OP.vert, OP.tex = a * 0.95, t * 2, 1, 0.8, 8, 1, 1, "yu_ruban"
    Y.Arc(VC, E1, E2, Z, 21, 19, g + t * 13, 4.6, 3.4, cam, OP)
    VC:SetUnpacked(p.x, p.y, sol + 5)
    local OP = Op("c:porte_a2") OP.a, OP.ou, OP.reflet, OP.halo, OP.ns, OP.encre = a * 0.8, t * 3, 1, 0.4, 8, 1
    Y.Arc(VC, E1, E2, Z, 14, 24, g + 2 + t * 10, 4.2, 4.5, cam, OP)
end

function D.Dessiner(e, t, cam)
    local dep, cap = e:GetDepart(), e:GetCap()
    local g = e:GetGraine()
    local F, Rr = cap:Forward(), cap:Right()
    local c = e:GetC1()
    -- geste : le vent s'enroule dans la main puis claque vers le sol
    local H = dep + F * 26 + Rr * 8 + Z * 44
    if t < T_G + 0.22 then
        local a = L(0, 0.12, t) * (1 - L(T_G, T_G + 0.2, t))
        for k = 1, 4 do
            local r = (30 - 4 * k) * (1 - 0.45 * L(0, T_G, t)) + 30 * L(T_G, T_G + 0.2, t)
            local s1, s2 = 30 * L(T_G - 0.12, T_G, t), 6 * k - 12
            VC:SetUnpacked(H.x - Z.x * s1 + Z.x * s2, H.y - Z.y * s1 + Z.y * s2, H.z - Z.z * s1 + Z.z * s2)
            local OP = Op("c:geste") OP.a, OP.ou, OP.reflet, OP.halo, OP.encre = a * 0.85, t * 3, 1, 0.5, 1
            Y.Arc(VC, E1, AX_GESTE[k % 2], Z, r * 1.2, r, k * 1.8 + t * 17, 3.4 * L(0, 0.2, t), 5 + (k % 2) * 3, cam, OP)
        end
    end
    -- rafale rasante : du lanceur jusqu'au centre de la zone
    local tr = (t - T_G) / (T_Z - T_G)
    if tr > 0 and tr < 1.7 then
        local dv = c - dep
        local dist = math.sqrt(dv.x * dv.x + dv.y * dv.y + 0 * 0)
        for k = 1, 11 do
            local lat = (S.H(g, k + 200) - 0.5) * 74
            local xh = dist * min(tr * (0.85 + 0.3 * S.H(g, k + 210)), 1)
            local xt = max(xh - 170, 20 + dist * L(0.7, 1.7, tr))
            if xh - xt > 15 then
                local pts = S.PtsListe("sorts/c:280")
                for i = 0, 14 do
                    local u = i / 14
                    local x = xt + (xh - xt) * u
                    local off = lat * (1 - 0.6 * x / dist) + 7 * sin(x * 0.04 + t * 18 + k)
                    S.Pt(pts, dep.x + F.x * x + Rr.x * off, dep.y + F.y * x + Rr.y * off, c.z + 5 + 7 * sin(pi * u) + 4 * (k % 3), (7 + 6 * S.H(g, k + 220)) * max(sin(pi * u ^ 1.3), 0) ^ 0.8, L(0, 0.35, u) * L(1, 0.88, u), Rr.x * 0.9, Rr.y * 0.9, 0.4)
                end
                local OP = Op("c:rafale") OP.a, OP.ns, OP.ou, OP.reflet, OP.halo, OP.encre = 0.85 * (1 - L(1.1, 1.7, tr)), 8, -t * 4 + k, 0.9, 0.4, 1
                Y.Brin(pts, cam, OP)
            end
        end
    end
    local age = t - T_Z
    if age < 0 then return end
    local o = L(0, 0.30, age) ^ 0.8 * (1 + 0.02 * sin(age * 9))
    local fin = L(T_D, T_D + 0.55, age)
    local a = L(0, 0.10, age) * (1 - fin) * S.Pres(cam, c, 60, 180)
    local nC = ARK_FUTON_LEVC_N or (LEVC.n > 1 and LEVC.n)    -- 09/12 (cache, voir LEVC) ; ARK_FUTON_LEVC_N = N force (tests)
    if nC and render.GetRenderTarget() ~= nil then nC = nil end
    if nC then
        ZoneCache(e, nC, c, o + 0.25 * fin, a, age + 2, g, cam, L(0.05, 0.6, age) * (1 - 0.35 * fin))
    else
        Zone(c, o + 0.25 * fin, a, age + 2, g, cam, L(0.05, 0.6, age) * (1 - 0.35 * fin))
    end
    if age < 0.32 then VD:SetUnpacked(c.x + Z.x * 16, c.y + Z.y * 16, c.z + Z.z * 16) Y.Lueur(VD, 60 + 60 * L(0, 0.2, age), VERT_C, 0.55 * (1 - L(0.05, 0.32, age)), cam) end
    -- les gens dedans : coussin + vent serre autour d'eux
    if age < T_D + 0.15 then
        local lan = e:GetLanceur()
        for i, b in ipairs(player.GetAll()) do
            if b ~= lan and b:Alive() then
                local p = b:GetPos()
                local r = math.sqrt((p.x - c.x) ^ 2 + (p.y - c.y) ^ 2)
                if r < R + 14 and p.z - c.z < 170 then
                    local ap = L(0.1, 0.4, age) * (1 - L(T_D, T_D + 0.15, age))
                    if nC then                     -- 09/12 (cache, voir LEVC) : la Porte du joueur b
                        local f = FrameNumber()
                        Partie(Cache(e), b, f, f + e:EntIndex() + b:EntIndex(), nC, Porte, b, c.z, age, i * 1.7, cam, ap)
                    else
                        Porte(b, c.z, age, i * 1.7, cam, ap)
                    end
                end
            end
        end
    end
end

-- LAME QUI MONTE (v2) : coup montant en un trait. Courbe P0 (sol, derriere) -> traverse le corps -> P2 (devant, en haut) ; largeur vers l'interieur de la courbe
S.EVT.c_lame = function(e, i, pos, dir, sol, val)
    local g = (i * 71 + 23) % 997
    local f0 = Vector(dir.x, dir.y, 0)
    if f0:LengthSqr() < 1e-4 then f0 = Vector(1, 0, 0) end
    f0:Normalize()
    local l0 = Vector(f0.y, -f0.x, 0)
    local dev = (S.H(g, 1) - 0.5) * 1.9
    local f = f0 * cos(dev) + l0 * sin(dev)
    local lat = Vector(f.y, -f.x, 0)
    local pen = (S.H(g, 2) < 0.5 and -1 or 1) * (16 + 16 * S.H(g, 3))
    local bas = max(sol + 7 - pos.z, -92)
    local P0 = pos - f * 66 + Z * bas - lat * pen * 0.8
    local P1 = pos + f * 34 + Z * (bas * 0.72) - lat * pen * 0.2
    local P2 = pos + f * 30 + Z * 98 + lat * pen * 1.2
    -- plan de la courbe : normale vers l'interieur (cote concave)
    local corde = P2 - P0
    corde:Normalize()
    local m = P1 - P0
    local inn = corde * m:Dot(corde) - m
    inn:Normalize()
    local function Pt(u)
        local a, b, c = (1 - u) ^ 2, 2 * u * (1 - u), u * u
        local x, y, z = P0.x * a + P1.x * b + P2.x * c, P0.y * a + P1.y * b + P2.y * c, P0.z * a + P1.z * b + P2.z * c
        local tx, ty, tz = (P1.x - P0.x) * (1 - u) + (P2.x - P1.x) * u, (P1.y - P0.y) * (1 - u) + (P2.y - P1.y) * u, (P1.z - P0.z) * (1 - u) + (P2.z - P1.z) * u
        local tl = math.sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        local d = inn.x * tx + inn.y * ty + inn.z * tz
        local nx, ny, nz = inn.x - tx * d, inn.y - ty * d, inn.z - tz * d
        local nl = math.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
        return x, y, z, nx / nl, ny / nl, nz / nl
    end
    local DUR = 0.46
    S.AjouterFX({ dur = DUR, dessin = function(t, cam)
        local pr = S.Pres(cam, pos, 50, 130)
        local uh = L(0, 0.17, t) ^ 0.85                          -- tete
        local ut = 0.92 * L(0.12, 0.44, t)                       -- queue qui rattrape
        local lon = L(0.10, 0.55, uh - ut)                       -- longueur visible : tout s'efface quand le trait raccourcit
        local a = pr * (1 - L(0.22, 0.40, t)) * (t < 0.12 and 1 or lon)
        if uh - ut < 0.04 or a <= 0.01 then return end
        local ep = 1 - 0.55 * L(0.14, 0.44, t)
        local n = 28
        -- corps : croissant fin, fondu vers l'interieur
        local function Trait(dec, w, al, o, onde)
            local pts = S.PtsListe("sorts/c:355")
            for q = 0, n do
                local v = q / n
                local u = ut + (uh - ut) * v
                local x, y, z, nx, ny, nz = Pt(u)
                local pf = max(sin(pi * v ^ 1.55), 0) ^ 1.15
                local d = dec * pf ^ 0.7 * (t < 0.12 and 1 or lon) + (onde or 0) * sin(v * 7 - t * 26 + dec) * pf
                S.Pt(pts, x + nx * d, y + ny * d, z + nz * d, w * ep * pf ^ 0.85 + 0.1, L(0, 0.30, v) * L(1, 0.93, v), nx, ny, nz)
            end
            o.a = a * al
            Y.Brin(pts, cam, o)
        end
        local OP = Op("c:trait1") OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo, OP.rampe, OP.vert, OP.fond, OP.encre = 0.22, 12, t * 3, 1.3, 1, "yuno", 1, 0.25, 1
        Trait(6.5, 6.8, 1.0, OP)
        local OP = Op("c:trait2") OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo, OP.rampe, OP.fond = 0.35, 9, t * 4, 1.0, 0, "blanc", 0.2
        Trait(4.0, 3.6, 0.9, OP)
        local OP = Op("c:trait3") OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo = 0.6, 6, t * 4, 0.8, 0
        Trait(17, 1.5, 0.55, OP, 0.8)
        local OP = Op("c:trait4") OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo = 0.6, 6, -t * 4, 0.8, 0
        Trait(-6, 1.1, 0.5, OP, 0.8)
        -- tranchant : trait blanc net sur le bord exterieur
        local fl = S.PtsListe("sorts/c:fl")
        for q = 0, n do
            local v = q / n
            local x, y, z, nx, ny, nz = Pt(ut + (uh - ut) * v)
            local pf = max(sin(pi * v ^ 1.5), 0)
            S.Pt(fl, x + nx * 1.2, y + ny * 1.2, z + nz * 1.2, 0.25 + 1.9 * ep * pf, pf ^ 0.4)
        end
        Y.Filet(fl, cam, a)
        -- eclat la ou elle traverse le corps, petit tour de vent au sol la ou elle sort
        if t < 0.16 then Y.Lueur(pos, 20, BLANC_C, 0.55 * L(0.05, 0.08, t) * (1 - L(0.09, 0.16, t)) * pr, cam) end
    end })
end

-- une coupure sur le corps : trait blanc net et tres bref qui traverse, petit brin qui part avec
S.EVT.c_coupe = function(e, i, pos, dir, sol, val)
    local g = (i * 61 + 17) % 997
    local an = S.H(g, 1) * 6.283
    local l = Vector(cos(an) * 0.8, sin(an) * 0.8, (S.H(g, 2) - 0.5) * 1.5)
    l:Normalize()
    local b, n = Y.Base(l)
    local c = pos + Z * ((S.H(g, 3) - 0.5) * 44) + b * ((S.H(g, 4) - 0.5) * 14)
    S.Secouer(0.35, 0.06)
    S.AjouterFX({ dur = 0.36, dessin = function(t, cam)
        local pr = S.Pres(cam, pos, 40, 110)
        local tr = max(L(0, 0.05, t), 0.1)
        local a = (1 - L(0.13, 0.36, t)) * pr
        local ep = 1 - L(0.05, 0.28, t)
        local LG = 58 + 16 * S.H(g, 5)
        local pts, f = S.PtsListe("sorts/c:coupe"), S.PtsListe("sorts/c:coupe_f")
        for j = 0, 16 do
            local v = j / 16
            local u = v * tr
            local x = (u - 0.5) * LG
            local cb = 9 * (1 - (2 * u - 1) ^ 2) + 16 * L(0.05, 0.3, t) * (u - 0.3)
            local px, py, pz = c.x + l.x * x + n.x * cb, c.y + l.y * x + n.y * cb, c.z + l.z * x + n.z * cb
            S.Pt(pts, px, py, pz, (4.8 * ep + 0.3) * max(sin(pi * v), 0) ^ 0.8 + 0.1, L(0, 0.1, v) * L(1, 0.9, v))
            S.Pt(f, px, py, pz, 0.25 + 1.3 * ep * max(sin(pi * v), 0), max(sin(pi * v), 0) ^ 0.5)
        end
        local OP = Op("c:coupe") OP.a, OP.ep, OP.ns, OP.ou, OP.reflet, OP.halo, OP.rampe, OP.encre = a, 0.3, 8, t * 5, 1.2, 0.5, "blanc", 1
        Y.Brin(pts, cam, OP)
        Y.Filet(f, cam, a)
        Y.Lueur(c, 17, BLANC_C, 0.55 * (1 - L(0.01, 0.10, t)) * pr, cam)
        -- etoile Yuno : 4 aiguilles blanches + 3 losanges verts qui partent
        if t < 0.16 then
            for q = 1, 4 do
                local aq = q * 1.571 + S.H(g, 9)
                local dq = (b * cos(aq) + n * sin(aq))
                Y.Pointe(c.x + dq.x * 4, c.y + dq.y * 4, c.z + dq.z * 4, dq, (12 + 12 * L(0, 0.06, t)) * (1 - 0.4 * L(0.06, 0.16, t)), 1.3, (1 - L(0.07, 0.16, t)) * pr, cam, "aig", 0.2)
            end
        end
        for q = 1, 3 do
            local aq = q * 2.09 + S.H(g, q + 20) * 1.5
            local s3 = S.H(g, q + 30) - 0.5
            local dq = VD dq:SetUnpacked(b.x * cos(aq) + n.x * sin(aq) + l.x * s3, b.y * cos(aq) + n.y * sin(aq) + l.y * s3, b.z * cos(aq) + n.z * sin(aq) + l.z * s3)
            dq:Normalize()
            local x = 6 + 120 * t * (1 - 0.8 * t)
            Y.Losange(c.x + dq.x * x, c.y + dq.y * x, c.z + dq.z * x + 24 * t, dq, 8 + 4 * S.H(g, q + 40), 2.1, (1 - L(0.14, 0.36, t)) * pr, cam)
        end
    end })
end
S.EVT.c_fin = function(e, i, c, dir, sol, r)
    local g = math.random(1, 997)
    S.AjouterFX({ dur = 0.75, dessin = function(t, cam) Y.Nappe(c.x, c.y, sol, r * 1.15, t, g, cam, 0.7 * S.Pres(cam, c, 60, 170), 4, 0, 8, 1) end })
end

