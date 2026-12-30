-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/sorts/d.lua
-- d.lua (30/11/2026) : Bukijutsu rang D (Toshi : « faire un coup de parchemin, et 5-6 kunai sortent de l'interieur »).
-- 02/12 (accords de Toshi) : anim du lanceur en haut du corps + fondus ; parchemin net, sceau qui s'active. Copie avant : _travail_v\ADDON_AVANT_ANIMS_PARCHEMINS_20261202\.
-- V4 (01/12, accords de Toshi) : plus d'aide a la visee (trace fine, point touche) ; kunai v3 (materiau + lumiere). Copie avant : _travail_v\ADDON_AVANT_DCB_V4_20261201\.
-- V2 (30/11, Toshi apres la V1 : « fait en sorte qu'il en envoie 3 salves ») : UN coup de rouleau, puis 3 SALVES de 6 kunai
-- (0,27 s d'ecart) pendant que le rouleau reste grand ouvert (pose tenue 0,3 s par le proxy), puis le rouleau se range.
-- Chaque salve : son pof de fumee a la bouche du rouleau, une petite poussee du rouleau, ses sons (fichiers / hauteurs differents).
-- Copie de la V1 : V1_20261130
-- V3 (30/11, Toshi : « y a pas d'animation pour la victime ? ») : la cible touchee joue une reaction de degats du jeu a chaque
-- salve (fonction Reaction) ; copie de la V2 : V2_20261130
-- Forme et timing pris dans le jeu (TenTen adulte, 2ten) :
--   anim 2tenitmg03 (2tenbod1l, coup « objet sorti du rouleau ») : TenTen tire le rouleau, le deroule d'un geste vers l'avant
--   (grand ouvert images 9 a 30), le referme (33-36) ; rouleau = clump 2teneff1_scr1 de 2tenacc1, anime par la meme anim ;
--   2tenprm COMBO3 -> 2tenitmg03_e_begin00 : fumee 1efc_smk02 (1efcmn) au factice 1efc_dmy01 (0,87 m devant, 0,85 m de haut)
--   + projectiles en N_WAY_HORIZONTAL ; projectile = kunai commun wkni_e_blt00 (cw0 : ARROW, Velocity 120, Gravity 0,3,
--   S_kunai_swing ; touche -> S_kunai_hit ; sol -> STICK + S_kunai_hitWall).
-- Choix (notes dans ETAT_BUKIJUTSU.md) : par salve 6 kunai en eventail SERRE vers la visee (4 sur la cible, 2 plantes
-- a cote) ; vitesse et gravite du kunai du jeu ; degats 2 par kunai, 20 au plus par cible et par lancer (total d'un rang D).
-- Sans entrave : rien ne bloque le lanceur ; l'anim est jouee par le proxy en mode AUTO (cl_proxy.lua), le rouleau suit la main
-- droite du corps affiche, chaque salve part d'ou est le lanceur a cet instant, les kunai gardent leur trajet une fois partis.
local B = ARK_BUKIJUTSU
local D = { duree = 5.3, retard = 0, recharge = 2.0 }
B.SORTS.d = D
D.Actif = function() return B.CVAR_D:GetBool() end
local sin, cos, floor, max, min, pi, abs = math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.abs
local Z = Vector(0, 0, 1)
local FPS = 30
local XF = 44 / FPS                 -- fin de l'anim du corps (image 44)
local GA, GD = 20 / FPS, 0.30       -- V2 : pose « rouleau grand ouvert » (image 20) tenue 0,30 s pour les 3 salves
local SALVES = 3
local TS = { 11 / FPS, 11 / FPS + 0.27, 11 / FPS + 0.54 }   -- departs des salves (temps reel depuis T0)
local T_RANGE = 40 / FPS + GD       -- le rouleau referme disparait dans une petite bouffee
local N = 6                         -- kunai par salve
local V0 = 1700                     -- u/s : 120 cm/image x 30 i/s x 0,488 u/cm (echelle de TenTen 48,84 u/m)
local VAR_V = 0.12                  -- VelocityRandomize du jeu (20 %) adouci
local GRAV = 130                    -- u/s^2 : Gravity 0,3 cm/image^2
local VOL_MAX = 1.25                -- s de vol au plus (~2100 u) puis le kunai tombe
local ECH_KUNAI = 0.85              -- le kunai du jeu fait 33 u a l'echelle de TenTen : 28 u ici
D.N, D.TS, D.SALVES, D.GA, D.GD = N, TS, SALVES, GA, GD

-- temps de l'anim (corps et rouleau) a l'instant reel t : pose tenue de GA a GA + GD
local function AnimT(t)
    if t < GA then return t end
    if t < GA + GD then return GA end
    return t - GD
end
D.AnimT = AnimT

-- parametres d'un kunai (deterministes : graine + donnees de la salve SV = { P0, A, dir, hA, TL }) :
-- chaque kunai a son point d'arrivee : les 4 du centre sur la cible (ecarts de 7 u, decales de 3,5 u d'une salve a l'autre), les
-- 2 du bord dans le sol a 60-76 u de part et d'autre, un peu derriere (ils se plantent, STICK du jeu). En vol l'eventail s'ouvre
-- (bombe laterale) puis se resserre sur la visee (Inductivity du kunai du jeu) : « eventail serre vers la visee ».
local BOMBE = 9                     -- u d'ouverture laterale par rang de kunai au milieu du trajet
local function Kunai(e, sv, s, i)
    sv.KC = sv.KC or {}
    local c = sv.KC[i]
    if c then return c end
    local g = (e:GetGraine() or 1) + s * 37
    local P0, A = sv.P0, sv.A
    local f = A - P0
    f.z = 0
    if f:LengthSqr() < 1 then f = Vector(sv.dir) f.z = 0 end
    f:Normalize()
    local r = Vector(f.y, -f.x, 0)
    local k = i - (N + 1) / 2
    local T
    if abs(k) > 2 then                                                  -- bords : plantes dans le sol pres de la cible
        T = A + r * ((k > 0 and 1 or -1) * (60 + 8 * (s - 1))) + f * (45 + 15 * (s - 1)) - Z * max(0, sv.hA - 1)
    else
        T = A + r * (k * 7 + (s - 2) * 3.5) + Z * ((B.H(i + 20, g) - 0.5) * 14)
    end
    local D_ = T - P0
    local dist = max(D_:Length(), 60)
    c = { T = T, u = D_ / dist, dist = dist, r = r, k = k, v = V0 * (1 + (B.H(i + 40, g) - 0.5) * 2 * VAR_V),
          off = r * (k * 3.2) + Z * ((B.H(i + 60, g) - 0.5) * 5), ret = B.H(i + 80, g) * 0.035,
          roulis = (B.H(i + 100, g) - 0.5) * 60 }
    sv.KC[i] = c
    return c
end
D.Kunai = Kunai

local function Brut(sv, c, tt)
    local d = c.v * tt
    local x = min(1, d / c.dist)
    local lisse = x * x * (3 - 2 * x)
    return sv.P0 + c.off * (1 - lisse) + c.u * d + c.r * (c.k * BOMBE * sin(pi * x)) - Z * (0.5 * GRAV * tt * tt)
end
local function PosKunai(e, sv, s, i, tau)
    local c = Kunai(e, sv, s, i)
    local tt = tau - c.ret
    if tt < 0 then return nil end
    local p = Brut(sv, c, tt)
    local v = (Brut(sv, c, tt + 0.01) - p) * 100
    return p, v, tt
end
D.PosKunai = PosKunai

-- point d'emission (factice 1efc_dmy01) dans le repere du lanceur, a l'instant present
local function Emission(p)
    local y = Angle(0, p:EyeAngles().y, 0)
    local E = B.DONNEES_D.EMIS
    return p:GetPos() + y:Forward() * E.x - y:Right() * E.y + Z * E.z
end

if SERVER then
    local SONS_TOUCHE = { "s_kunai_hit.wav", "s_pl_se_hit_kunai_02.wav", "s_kunai_hit2.wav", "s_pl_se_hit_kunai_00.wav", "s_pl_se_hit_kunai_01.wav" }
    local HAUT_TOUCHE = { 101, 106, 97, 103, 109, 95 }
    local SONS_SOL = { "s_kunai_hitwall.wav", "s_kunai_miss.wav", "s_kunai_hitwall.wav" }
    local HAUT_SOL = { 100, 108, 94 }
    -- sons de chaque salve (jamais le meme son a l'identique : fichiers et hauteurs differents, niveau d'un rang D)
    local SONS_SALVE = {
        { pof = { "s_change.wav", 118, 0.30 }, tir = { { 0, "s_kunai_swing.wav", 102, 0.75 }, { 0.04, "s_pl_se_throw_kunai_01.wav", 106, 0.40 } } },
        { pof = { "s_change.wav", 127, 0.24 }, tir = { { 0, "s_pl_se_throw_kunai_01.wav", 96, 0.60 }, { 0.03, "s_kunai_swing.wav", 111, 0.45 } } },
        { pof = { "s_change.wav", 111, 0.28 }, tir = { { 0, "s_kunai_swing.wav", 93, 0.70 }, { 0.04, "s_pl_se_throw_kunai_00.wav", 104, 0.90 } } },
    }
    D.SONS_SALVE = SONS_SALVE

    function D.Preparer(e, p)
        B.Anim(p, B.SEQ_D, XF, 0.15, 0.3, GA, GD, 3)                   -- 02/12 : haut du corps, dos redresse (mode 3), fondus
        local T0 = e:GetT0() - CurTime()
        timer.Simple(T0 + 0.10, function() if IsValid(p) then B.Son(p, "s_makimono_open1.wav", 72, 100, 0.8) end end)
        timer.Simple(T0 + 0.22, function() if IsValid(p) then B.Son(p, "s_pl_se_swing_small_00.wav", 70, 96, 0.55) end end)
        for s = 1, SALVES do
            local P = SONS_SALVE[s].pof
            timer.Simple(T0 + TS[s] - 1 / FPS, function() if IsValid(p) then B.Son(p, P[1], 72, P[2], P[3]) end end)
        end
        timer.Simple(T0 + 31 / FPS + GD, function() if IsValid(p) then B.Son(p, "s_makimono_open2.wav", 66, 112, 0.3) end end)   -- le rouleau se referme
        e.Salves = {}
        e.DegCible = {}
    end

    -- 12/12 : fins d'un meme tick regroupees, un message par tick et par lancer (avant : un par kunai, jusqu'a ~35/s en
    -- combat). Envoyees a la fin de D.Penser (EnvoyerFins).
    local FINS, nf = {}, 0
    local MAX_LOT = 31                               -- 5 bits
    local function EnvoyerFins(e)
        if nf == 0 then return end
        net.Start("ArkBukijutsu_Kunai")
        net.WriteEntity(e)
        net.WriteFloat(CurTime())
        net.WriteUInt(nf, 5)
        for k = 1, nf do
            local f = FINS[k]
            net.WriteUInt(f.s, 2)
            net.WriteUInt(f.i, 4)
            net.WriteUInt(f.genre, 2)                -- 0 tombe, 1 cible touchee, 2 plante (sol, mur, objet)
            net.WriteVector(f.pos)
            net.WriteVector(f.dir)
            net.WriteEntity(f.ent)
            f.ent = nil
        end
        B.Diffuser(e, FINS[1].pos)
        nf = 0
    end
    local function Fin(e, s, i, genre, pos, dir, ent)
        if nf >= MAX_LOT then EnvoyerFins(e) end
        nf = nf + 1
        local f = FINS[nf]
        if not f then f = {} FINS[nf] = f end
        f.s, f.i, f.genre, f.pos, f.dir, f.ent = s, i, genre, Vector(pos), dir, IsValid(ent) and ent or NULL   -- (copie : HitPos de la sortie de trace partagee)
    end
    D.LOT = { Fin = Fin, EnvoyerFins = EnvoyerFins }

    -- V3 : reaction de la victime (anims communes du jeu). Une fois par salve et par cible, a la 1re touche de la salve :
    -- salves 1 et 2 = petite touche du cote d'ou viennent les kunai (face / dos / gauche / droite) ; salve 3 = vacille et recule de
    -- quelques pas (1cmnsta1, jamais au sol : rang D ; touchee dans le dos : petite touche de dos). Gene de deplacement : vitesse
    -- x 0,35 pendant 0,15 s (salves 1 et 2) ou 0,30 s (salve 3), puis libre ; poussee de recul 170 u/s a la salve 3.
    local GENE = { 0.15, 0.15, 0.30 }
    local fin_gene = 0                                                  -- (le hook n'existe que pendant qu'une victime du D ou du C est genee)
    local function Gene(p, mv)
        local now = CurTime()
        if now > fin_gene then hook.Remove("SetupMove", "ArkBukijutsu_Gene") return end
        if (p.ArkBukijutsuGene or 0) > now then
            local m = mv:GetMaxClientSpeed() * 0.35
            mv:SetMaxClientSpeed(m)
            mv:SetMaxSpeed(m)
        end
    end
    function D.Gener(ent, fin)
        ent.ArkBukijutsuGene = fin
        fin_gene = max(fin_gene, fin)
        hook.Add("SetupMove", "ArkBukijutsu_Gene", Gene)
    end
    local function Reaction(e, s, ent, src, p)
        if not B.CVAR_REAC:GetBool() then return end
        e.Reac = e.Reac or {}
        local cle = s .. ":" .. ent:EntIndex()
        if e.Reac[cle] then return end
        e.Reac[cle] = true
        local v = src - ent:GetPos()
        v.z = 0
        local yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
        local rel = math.AngleDifference(math.deg(math.atan2(v.y, v.x)), yaw)     -- 0 = devant, + = a gauche
        local cote = abs(rel) <= 50 and "face" or abs(rel) >= 130 and "dos" or rel > 0 and "gauche" or "droite"
        local sq = B.SEQ_VICTIME[cote]
        if s == SALVES and cote ~= "dos" then sq = B.SEQ_VICTIME.recul end
        local d = B.ANIMS[sq].duree
        B.Anim(ent, sq, d, 0.05, 0.15, 0, 0)
        D.Gener(ent, CurTime() + GENE[s])
        if s == SALVES then
            local fuite = -v
            fuite:Normalize()
            B.Pousser(ent, fuite * 170, p)                                  -- 18/12 : ARK_ApplyKnockback, refusee = sautee
        end
    end

    local FILTRE, TRO = {}, {}
    local TRH = { mins = Vector(-2.5, -2.5, -2.5), maxs = Vector(2.5, 2.5, 2.5), mask = MASK_SHOT, filter = FILTRE, output = TRO }
    local function Tirer(e, s, p)
        local P0 = Emission(p)
        local o, f = p:EyePos(), p:GetAimVector()
        -- V4 (accord de Toshi) : plus d'aide a la visee : trace fine, point touche (V3 : TraceHull 12 u + centre du joueur frole)
        local tr = util.TraceLine({ start = o, endpos = o + f * 3000, filter = p, mask = MASK_SHOT })
        local A = tr.HitPos
        local dir = A - P0
        if dir:Length() < 90 or dir:Dot(f) <= 0 then dir = Vector(f) A = P0 + f * 600 end
        dir:Normalize()
        local ts = util.TraceLine({ start = A + Z * 4, endpos = A - Z * 400, mask = MASK_SOLID_BRUSHONLY })
        local sv = { P0 = P0, A = A, dir = dir, hA = ts.Hit and (A.z - ts.HitPos.z) or 0, TL = CurTime(), Etat = {} }
        for i = 1, N do sv.Etat[i] = {} end
        e.Salves[s] = sv
        net.Start("ArkBukijutsu_Salve")
        net.WriteEntity(e)
        net.WriteUInt(s, 2)
        net.WriteFloat(sv.TL)
        net.WriteVector(P0)
        net.WriteVector(A)
        net.WriteVector(dir)
        net.WriteFloat(sv.hA)
        B.Diffuser(e, A)
        for _, x in ipairs(SONS_SALVE[s].tir) do
            timer.Simple(x[1], function() if IsValid(e) then B.Son(e, x[2], 75, x[3], x[4]) end end)
        end
    end

    function D.Penser(e, t)
        local p = e:GetLanceur()
        e.Salves = e.Salves or {}
        for s = 1, SALVES do
            if t >= TS[s] and not e.Salves[s] then
                if IsValid(p) and p:Alive() then Tirer(e, s, p) else e.Salves[s] = { Etat = {}, mort = true } end
            end
        end
        local now = CurTime()
        nf = 0                                                          -- (un tick interrompu par une erreur ne laisse rien au lancer suivant)
        for s, sv in pairs(e.Salves) do
            if not sv.mort then
                local tau = now - sv.TL
                for i = 1, N do
                    local st = sv.Etat[i]
                    if st and not st.fini then
                        local pb, vb, tt = PosKunai(e, sv, s, i, tau)
                        if pb then
                            local pa = st.pos or (sv.P0 + Kunai(e, sv, s, i).off)
                            FILTRE[1], FILTRE[2] = p, e                       -- 10/12 : memes tables a chaque trace
                            TRH.start, TRH.endpos = pa, pb
                            util.TraceHull(TRH)
                            local tr = TRO
                            local dn = vb:GetNormalized()
                            if tr.Hit then                                   -- (depart dans un mur : plante tout de suite)
                                st.fini = true
                                local ent = tr.Entity
                                if IsValid(ent) and B.PeutToucher(p, ent) then      -- 18/12 : coequipier ou joueur protege = le kunai se plante, sans plus
                                    -- degats : 2 par kunai, 20 au plus par cible et par lancer (3 salves = 18 kunai, total d'un rang D)
                                    local inv = B.Invocation(ent)        -- 18/12 (Audit) : invocation = degats seulement
                                    local deja = e.DegCible[ent] or 0
                                    local dg = min(B.Val(e, "damage", B.CVAR_DEG), max(0, B.Val(e, "damage_max", B.CVAR_DEGMAX) - deja))
                                    if dg > 0 then
                                        e.DegCible[ent] = deja + dg
                                        B.Blesser(e, p, ent, dg)       -- porte du combat (sh_ark_bukijutsu.lua)
                                    end
                                    e.NT = (e.NT or 0) + 1
                                    sv.NHS = sv.NHS or 0
                                    if (sv.SonT or 0) < now - 0.025 and sv.NHS < 2 then     -- 2 sons de touche au plus par salve
                                        sv.SonT = now
                                        sv.NHS = sv.NHS + 1
                                        e.NHT = (e.NHT or 0) + 1
                                        B.Son(ent, SONS_TOUCHE[(e.NHT - 1) % #SONS_TOUCHE + 1], 75, HAUT_TOUCHE[(e.NHT - 1) % #HAUT_TOUCHE + 1], sv.NHS == 1 and 0.85 or 0.55)
                                    end
                                    if not inv then Reaction(e, s, ent, sv.P0, p) end
                                    Fin(e, s, i, 1, tr.HitPos, dn, ent)
                                else
                                    if not sv.SonS then                      -- 1 son de kunai plante par salve
                                        sv.SonS = true
                                        B.SonA(tr.HitPos, SONS_SOL[s], 72, HAUT_SOL[s], s == 2 and 0.35 or 0.6)
                                    end
                                    Fin(e, s, i, 2, tr.HitPos, dn, IsValid(ent) and ent or NULL)
                                end
                            elseif tt > VOL_MAX then
                                st.fini = true
                                Fin(e, s, i, 0, pb, dn, NULL)
                            end
                            st.pos = pb
                        end
                    end
                end
            end
        end
        EnvoyerFins(e)
    end
    return
end

-- ======================================================================================== CLIENT
-- 10/12/2026, OPTIMISE : meme image. Un seul modele de kunai redessine (avant : 18 modeles crees a chaque lancer), rouleau rendu et repris d'un
-- lancer a l'autre, fumees en nombres (cl_dessin.lua), rien hors du champ, rien a plus de 7 500 u ; tout est pret des l'entree en jeu.
local DS = B.DES
if jit and jit.off then jit.off(true, true) end
local Vu, Pof = DS.Vu, DS.Pof
local M_TR = Material("ark_bukijutsu/fx/bk_trainee")
local LOIN = 7500

net.Receive("ArkBukijutsu_Salve", function()
    local e = net.ReadEntity()
    local s, TL, P0, A, dir, hA = net.ReadUInt(2), net.ReadFloat(), net.ReadVector(), net.ReadVector(), net.ReadVector(), net.ReadFloat()
    if not IsValid(e) then return end
    e.Salves = e.Salves or {}
    e.Salves[s] = { TL = TL, P0 = P0, A = A, dir = dir, hA = hA }
end)

local function FinKunai(e, s, i, genre, t, pos, dir, ent)
    e.Fins = e.Fins or {}
    local f = { genre = genre, t = t, pos = pos, dir = dir }
    if genre == 1 and IsValid(ent) then
        f.ent = ent
        f.lp = ent:WorldToLocal(pos)
        f.la = ent:WorldToLocalAngles(dir:Angle())
        -- V3 : accroche a l'os le plus proche du corps affiche (buste ou bassin), pour suivre la victime qui se plie
        local corps = B.CorpsVisible and B.CorpsVisible(ent) or ent
        if not IsValid(corps) then corps = ent end
        local meilleur, dmin
        for _, nom in ipairs({ "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Head1" }) do
            local b = corps:LookupBone(nom)
            local m = b and corps:GetBoneMatrix(b)
            if m and (not dmin or m:GetTranslation():DistToSqr(pos) < dmin) then meilleur, dmin = nom, m:GetTranslation():DistToSqr(pos) end
        end
        if meilleur then
            local b = corps:LookupBone(meilleur)
            local m = corps:GetBoneMatrix(b)
            f.os = meilleur
            f.op, f.oa = WorldToLocal(pos, dir:Angle(), m:GetTranslation(), m:GetAngles())
        end
    end
    e.Fins[(s - 1) * N + i] = f
end
D.FinKunai = FinKunai
-- 12/12 : un message par tick et par lancer, n fins a la suite (serveur : EnvoyerFins)
net.Receive("ArkBukijutsu_Kunai", function()
    local e, t, n = net.ReadEntity(), net.ReadFloat(), net.ReadUInt(5)
    local ok = IsValid(e)
    for _ = 1, n do
        local s, i, genre, pos, dir, ent = net.ReadUInt(2), net.ReadUInt(4), net.ReadUInt(2), net.ReadVector(), net.ReadVector(), net.ReadEntity()
        if ok and s >= 1 and i >= 1 and i <= N then FinKunai(e, s, i, genre, t, pos, dir, ent) end
    end
end)

D.Pof = DS.PofV                                                        -- (Vector : changements d'arme du M1)

-- eclairage des objets cel (rouleau, kunai) : lumiere du jeu remplacee par une lumiere douce fixe (haut clair, bas plus sombre)
-- comme le rendu toon du jeu ; sans cela le dos vert du rouleau sortait presque noir a contre-jour (banc bkd1)
local function Lumiere(oui)
    if oui then
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(0.62, 0.62, 0.64)
        render.SetModelLighting(BOX_TOP, 1.0, 1.0, 0.98)
        render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
        render.SetModelLighting(BOX_BACK, 0.78, 0.78, 0.8)
        render.SetModelLighting(BOX_BOTTOM, 0.45, 0.45, 0.5)
    else
        render.SuppressEngineLighting(false)
    end
end

-- corps affiche du lanceur (proxy du Bukijutsu, sinon le joueur) et sa main droite
local function MainDroite(lan)
    local corps = B.CorpsVisible and B.CorpsVisible(lan) or lan
    if not IsValid(corps) then corps = lan end
    local b = corps:LookupBone("ValveBiped.Bip01_R_Hand")
    local m = b and corps:GetBoneMatrix(b)
    return m and m:GetTranslation() or (lan:GetPos() + Z * 40), corps
end

local function Interp(T, f)
    local n = #T
    local fi = floor(f)
    local a = T[math.Clamp(fi + 1, 1, n)]
    local b = T[math.Clamp(fi + 2, 1, n)]
    return a + (b - a) * (f - fi)
end

local function NouveauRouleau()
    local r = ClientsideModel(B.MODELE_ROULEAU, RENDERGROUP_OPAQUE)
    if not IsValid(r) then return end
    r:SetNoDraw(true)
    r.seq = r:LookupSequence("ouvrir")
    r:ResetSequence(r.seq)
    r:SetPlaybackRate(0)
    r.papier, r.sceau = {}, {}
    for k, nom in ipairs(r:GetMaterials() or {}) do
        if string.find(nom, "papier", 1, true) or string.find(nom, "_dos", 1, true) then r.papier[#r.papier + 1] = k - 1 end
        if string.find(nom, "papier", 1, true) and not string.find(nom, "contour", 1, true) then r.sceau[k - 1] = true end
    end
    r.os = {}
    for nom in pairs(B.DONNEES_D.ECH) do r.os[nom] = r:LookupBone(nom) end
    r.cache = nil
    return r
end
local function Rouleau(e)
    if not IsValid(e.Rouleau) then e.Rouleau = DS.Prendre("d", NouveauRouleau) end
    return e.Rouleau
end

-- petite poussee du rouleau vers l'avant a chaque salve (u, monte en 0,05 s, retombe en 0,15 s)
local function Poussee(t)
    local d = 0
    for s = 1, SALVES do
        local x = t - (TS[s] - 0.02)
        if x > 0 and x < 0.2 then d = d + (x < 0.05 and x / 0.05 or 1 - (x - 0.05) / 0.15) end
    end
    return d
end

local V_ECH = Vector(1, 1, 1)
local function DessinerRouleau(e, t, lan, H)
    if not Vu(H.x, H.y, H.z, 220) then return end
    local r = Rouleau(e)
    if not IsValid(r) then return end
    local DON = B.DONNEES_D
    local f = min(AnimT(t) * FPS, DON.images_corps - 1)
    local y = lan:EyeAngles().y
    local ay = Angle(0, y, 0)
    local Mn = Interp(DON.MAIN, f)
    local pos = H - ay:Forward() * Mn.x + ay:Right() * Mn.y - Z * Mn.z + ay:Forward() * (5 * Poussee(t)) + Z * (1.2 * Poussee(t))
    r:SetPos(pos)
    r:SetAngles(ay)
    if r:GetSequence() ~= r.seq then r:ResetSequence(r.seq) end
    r:SetCycle(min(f, DON.images_rouleau - 1) / (DON.images_rouleau - 1))
    local fi = math.Clamp(floor(f + 0.5) + 1, 1, DON.images_rouleau)
    for nom, k in pairs(DON.ECH) do
        local b = r.os[nom]
        if b then local v = k[fi] V_ECH:SetUnpacked(v, v, v) r:ManipulateBoneScale(b, V_ECH) end
    end
    local ouvert = DON.ECH["t0 bone01"][fi] >= 0.75                   -- ferme : le papier est enroule dans le rouleau (echelle 0,68)
    if r.cache ~= (not ouvert) then
        r.cache = not ouvert
        for _, k in ipairs(r.papier) do r:SetSubMaterial(k, ouvert and "" or "ark_bukijutsu/fx/bk_invisible") end
    end
    r:InvalidateBoneCache()
    r:SetupBones()
    Lumiere(true)
    r:DrawModel()
    Lumiere(false)
    local A3 = B.SORTS.a                                               -- 02/12 : le sceau s'active pendant les salves
    if ouvert and A3 and A3.Sceau then A3.Sceau(r, r.sceau, "scr", A3.SceauK(t, TS[1] - 0.06, T_RANGE - 0.15), t, t - (TS[1] - 0.06)) end
end

local function DessinerKunai(pos, dir, roulis, alpha)
    if not Vu(pos.x, pos.y, pos.z, 45) then return end
    local k = DS.Arme(B.MODELE_KUNAI, ECH_KUNAI)
    if not IsValid(k) then return end
    local a = dir:Angle()
    a:RotateAroundAxis(dir, roulis)
    k:SetPos(pos)
    k:SetAngles(a)
    k:SetupBones()
    if alpha < 1 then render.SetBlend(alpha) end
    local L3 = B.SORTS.a and B.SORTS.a.Lumiere or Lumiere          -- V4 : lumiere des armes v3
    L3(true)
    k:DrawModel()
    L3(false)
    if alpha < 1 then render.SetBlend(1) end
end

local R_POF = { 24, 21, 22 }
local CLE_S = { "salve1", "salve2", "salve3" }
local TRA = {}
local BLANC = Color(255, 255, 255, 210)
function D.Dessiner(e, t, cam)
    local lan = e:GetLanceur()
    local g = e:GetGraine() or 1
    e.Dep = e.Dep or e:GetDepart()
    if e.Dep:DistToSqr(cam) > LOIN * LOIN then return end
    DS.Camera(cam)
    e.Pofs = e.Pofs or {}
    -- 1. rouleau dans la main (sorti dans une petite bouffee, ouvert pendant les 3 salves, range dans une autre)
    if IsValid(lan) and t >= 0 and t < T_RANGE then
        local H = MainDroite(lan)
        DessinerRouleau(e, t, lan, H)
        if not e.Pofs.sortie then e.Pofs.sortie = { t0 = 0, pos = H, R = 13 } end
    end
    if IsValid(lan) and t >= T_RANGE and not e.Pofs.range then e.Pofs.range = { t0 = T_RANGE, pos = (MainDroite(lan)), R = 12 } end
    -- 2. un pof a la bouche du rouleau par salve (factice 1efc_dmy01 suivi avec le lanceur, puis pose)
    for s = 1, SALVES do
        local cle = CLE_S[s]
        local t0 = TS[s] - 1 / FPS
        if IsValid(lan) and t >= t0 and not e.Pofs[cle] then e.Pofs[cle] = { t0 = t0, pos = Emission(lan), R = R_POF[s] } end
    end
    for nom, P in pairs(e.Pofs) do
        local a = t - P.t0
        if a >= 0 and a < 0.4 then local p = P.pos Pof(p.x, p.y, p.z, a, P.R, g + #nom * 3 + (string.byte(nom, -1) or 0)) end
    end
    -- 3. kunai des salves deja tirees (donnees recues du serveur)
    if not e.Salves then return end
    local now = CurTime()
    e.Fins = e.Fins or {}
    local nt = 0
    for s, sv in pairs(e.Salves) do
        local tau = now - sv.TL
        for i = 1, N do
            local j = (s - 1) * N + i
            local c = Kunai(e, sv, s, i)
            local fin = e.Fins[j]
            if fin and now >= fin.t then
                local age = now - fin.t
                if fin.genre == 0 then                                  -- tombe : continue son vol en s'effacant
                    local p, v = PosKunai(e, sv, s, i, tau)
                    local al = 1 - age / 0.25
                    if p and al > 0 then DessinerKunai(p, v:GetNormalized(), c.roulis, al) end
                else
                    -- V3 : kunai qui touche une cible = disparait aussitot dans son eclat (KILL du jeu, wkni_e_hit00) ; plante dans le
                    -- sol / un mur = reste 2,6 s (STICK du jeu). (V1-V2 : restait 0,9 s dans la cible -> « pelote » de 12 kunai en V3)
                    local vie = fin.genre == 1 and 0.04 or 2.6
                    local al = age < vie and 1 or 1 - (age - vie) / (fin.genre == 1 and 0.04 or 0.35)
                    if al > 0 then
                        local pos, dir = fin.pos, fin.dir
                        if fin.genre == 1 and IsValid(fin.ent) then
                            pos = fin.ent:LocalToWorld(fin.lp)
                            dir = fin.ent:LocalToWorldAngles(fin.la):Forward()
                            if fin.os then                              -- V3 : suit l'os du corps affiche
                                local corps = B.CorpsVisible and B.CorpsVisible(fin.ent) or fin.ent
                                if not IsValid(corps) then corps = fin.ent end
                                local b = corps:LookupBone(fin.os)
                                local m = b and corps:GetBoneMatrix(b)
                                if m then
                                    local wp, wa = LocalToWorld(fin.op, fin.oa, m:GetTranslation(), m:GetAngles())
                                    pos, dir = wp, wa:Forward()
                                end
                            end
                        end
                        DessinerKunai(pos - dir * (11.6 * ECH_KUNAI / 0.7 - 5), dir, c.roulis, al)
                    end
                    if age < 0.14 then                                     -- petit eclat a l'impact
                        Pof(fin.pos.x, fin.pos.y, fin.pos.z, 0.03 + age * 0.6, fin.genre == 1 and 10 or 7, g + j * 7)
                    end
                end
            else
                local p, v, tt = PosKunai(e, sv, s, i, tau)
                if p then
                    local dn = v:GetNormalized()
                    DessinerKunai(p, dn, c.roulis, 1)
                    if Vu(p.x, p.y, p.z, 95) then
                        local q = p - dn * 10
                        TRA[nt + 1], TRA[nt + 2] = q, q - dn * min(tt * c.v, 75)
                        nt = nt + 2
                    end
                end
            end
        end
    end
    if nt > 0 then
        render.SetMaterial(M_TR)
        for k = 1, nt, 2 do render.DrawBeam(TRA[k], TRA[k + 1], 3.2, 0, 1, BLANC) end
    end
end

function D.Retirer(e)
    DS.Rendre("d", e.Rouleau)
    e.Rouleau = nil
end

DS.Etape(function() local k = DS.Arme(B.MODELE_KUNAI, ECH_KUNAI) if IsValid(k) then k:SetupBones() end end)
DS.Etape(function() DS.Rendre("d", NouveauRouleau()) end)
DS.Sons({ "s_makimono_open1.wav", "s_pl_se_swing_small_00.wav", "s_change.wav", "s_pl_se_throw_kunai_00.wav", "s_pl_se_throw_kunai_01.wav", "s_kunai_hit.wav", "s_kunai_hit2.wav",
    "s_pl_se_hit_kunai_02.wav", "s_kunai_miss.wav" })

