-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/sorts/c.lua
-- c.lua (30/11/2026) : Bukijutsu rang C « Lame aux mille coups ».
-- 02/12 (accords de Toshi) : anim du lanceur en haut du corps + fondus ; parchemin net avec ecriture, sceau qui s'active. Copie avant : _travail_v\ADDON_AVANT_ANIMS_PARCHEMINS_20261202\.
-- 02/12 bis : le salto (1tensklchg_s) couchait puis retournait le lanceur meme en haut du corps -> geste DEBOUT de TenTen adulte
-- 2tenskl1_s (PL_ANM_SKL02_ACT_1 : elle tourne sur elle-meme et deroule son rouleau tendu entre ses bras ecartes ; tir du jeu aux
-- images 10-14, le notre a l'image 12) en mode AUTO (a l arret corps entier : le tour passe par le bassin, buste <= 10 deg), avec son rouleau (rouleau_c2.mdl, sequence du meme
-- geste, cale sur la main gauche) et son papier ecrit propre (kanji + formule de scellement rouge) dont le sceau s'active au tir ;
-- les armes, leurs departs, les sons et les degats ne changent pas. Copie avant : _travail\sauvegardes\CD_AVANT_GESTE_C_20261202\.
-- V4 (01/12, accord de Toshi) : armes v3 (materiaux, orientation ORIENT du rang A, lumiere v3). Copie avant : _travail_v\ADDON_AVANT_DCB_V4_20261201\.
-- C'est le Soshoryu de TenTen jeune (1ten), PL_ANM_SKL01_ACT_1 :
--   anim 1tensklchg_s (1tenskl1.xfbin) : accroupie, saut en salto la tete en bas, le rouleau 1teneff1_mkm1 (porte par la main
--   droite, son bout tenu par la main gauche) se deroule en boucle autour d'elle, puis reception (43 images, 1,4 s) ;
--   1tenprm : image 12 = NINJUTSU_BULLET au factice 1efb_ssz_atcdmy01 -> 1efb_ssz_e_begin01 : N_WAY_HORIZONTAL 3 x 20 deg de
--   1efb_ssz_e_begin00, qui lache en 3 images 6 armes (1efb_ssz00..05 : faucille km1, naginata, boule a pointes tq2, grand
--   shuriken skn1, shuriken wskn, kunai wkni) : SINCURVE (vol ondule, Frequency 35 / 30), Velocity 80, Inductivity 0,1-0,2 ;
--   touche -> KILL + 1efb_ssz_e_hit00 (S_kunai_hit) ; sol -> STICK + 1efb_ssz0x_e_hitWorld00 (S_kunai_hitWall) ;
--   son de l'anim : S_PL_SE_kuchiyose_bomb_00 a l'image 10.
-- Choix (notes dans ETAT_BUKIJUTSU.md) : pas de charge de chakra avant (regle Arkaia) ; les 6 armes de la gerbe
-- du milieu visent la cible, les gerbes de gauche et de droite (+-20 deg) se referment et se plantent autour d'elle ; degats 4 par arme,
-- 36 au plus par cible et par lancer ; victime : petite touche puis grand vacillement 1cmnsta0 (reste debout).
-- V2 (30/11, Toshi : « faut pas de retombee » -> « les armes ») : plus aucune arme ne retombe ni ne reste au sol ; les gerbes de cote
-- passent a cote de la cible a sa hauteur, filent tout droit et disparaissent en bout de portee (eclat + fondu) ; une arme ne se
-- plante que dans un mur sur son trajet (jamais dans le sol). Copie de la V1 : C_V1_20261130
-- V2 bis (30/11, Toshi : « et ca touche en AOE ») : zone en cone devant le lanceur (70 deg, portee des armes) ; toutes les cibles
-- (joueurs, PNJ ; jamais le lanceur) du cone recoivent une part des 18 armes (les gerbes se repartissent de droite a gauche sur
-- les cibles) ; zone de touche d'une arme elargie (boite de 20 u) ; chaque cible : petite touche puis grand vacillement ; plafond
-- de degats par cible et par lancer garde.
-- V3 (30/11, Toshi : « nan je veux pas de l'auto lock, je veux juste de l'AOE ») : plus aucune visee ni repartition sur les
-- cibles (V2 bis retiree) ; eventail fixe dans la direction ou regarde le lanceur ; chaque arme traverse et touche tout ce
-- qu'elle croise (zone de touche 36 u). Copie de la V2 : C_V2_20261130
-- Sans entrave : le joueur garde la main (deplacement, saut) ; le geste est joue par le proxy en AUTO (bassin et jambes du joueur en marchant), il ne fige
-- rien ; les armes gardent leur trajet une fois parties.
local B = ARK_BUKIJUTSU
local C = { duree = 4.6, retard = 0, recharge = 2.2 }
B.SORTS.c = C
C.Actif = function() return B.CVAR_C:GetBool() end
local sin, cos, floor, max, min, pi, abs = math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.abs
local Z = Vector(0, 0, 1)
local FPS = 30
local XF = 42 / FPS                 -- fin de l'anim (image 42)
local T_TIR = 12 / FPS              -- NINJUTSU_BULLET (image 12)
local T_BOMBE = 10 / FPS            -- S_PL_SE_kuchiyose_bomb_00 (image 10)
local XF_G = 57 / FPS               -- 02/12 bis : geste debout 2tenskl1_s (images 0..57, 1,9 s)
local GERBES = { -20, 0, 20 }       -- N_WAY_HORIZONTAL 3 x 20 deg du jeu
local NA = 6                        -- armes par gerbe (1efb_ssz00..05)
local DECAL = { 0, 0, 1, 1, 2, 2 }  -- images de depart des armes dans la gerbe (begin00 : 2 armes par image)
local V0 = 1240                     -- u/s : Velocity 80 cm/image x 30 x 0,516 u/cm (echelle de TenTen jeune 51,6 u/m)
local VAR_V = 0.18
local VOL_MAX = 0.85                -- portee ~1 050 u, puis l'arme disparait (eclat + fondu) ; jamais de chute
local OND_X, OND_Z = 16, 12         -- amplitude du vol ondule (u) : SINCURVE du jeu (amplitude non lue : a l'oeil du clip J02 ; V3 : 22/14 -> 16/12)
local FRQ_X, FRQ_Z = 35 * FPS / 360, 30 * FPS / 360   -- Frequency_x / _z du jeu (deg par image) -> Hz
local ECART_GERBE = 3.6             -- V3 : deg entre deux armes d'une gerbe (une gerbe couvre ~18 deg ; les 3 gerbes ~58 deg sans trou)
local TOUCHE_U = 24                 -- V3 : demi-largeur de la zone de touche d'une arme (boite de 48 u)
local PORTEE = 1050
C.GERBES, C.NA, C.PORTEE = GERBES, NA, PORTEE

-- V3 (30/11, Toshi : « nan je veux pas de l'auto lock, je veux juste de l'AOE, genre si je tire en face de moi mes projectiles
-- touchent tout le monde ») : AUCUNE visee de cible. Les 18 armes partent dans la direction ou regarde le lanceur (T.dir, figee au
-- tir), en eventail fixe : gerbe a -20 / 0 / +20 deg, armes d'une gerbe ecartees de ECART_GERBE ; vol droit + ondulation ; chaque
-- arme traverse et touche tout ce qu'elle croise (une fois par cible), se plante dans un mur, disparait en bout de portee.
local function Arme(e, T, j)
    T.AC = T.AC or {}
    local c = T.AC[j]
    if c then return c end
    local g = (e:GetGraine() or 1) + 911
    local gi = floor((j - 1) / NA) + 1
    local k = (j - 1) % NA + 1
    local f = Vector(T.dir.x, T.dir.y, 0)
    if f:LengthSqr() < 1e-4 then f = Vector(1, 0, 0) end
    f:Normalize()
    local r = Vector(f.y, -f.x, 0)
    local SO = B.DONNEES_C.SORTIES
    local o = SO[((k + gi) % #SO) + 1]
    local depart = T.P0 + f * o.x - r * o.y + Z * (o.z + 12)           -- le long du rouleau deroule (+12 u : l'ondulation ne touche pas le sol)
    local a = T.dir:Angle()
    -- visee haut / bas du lanceur : zone morte de 10 deg (un regard un peu vers le bas ne plante pas l'eventail dans le sol), bornee a 25
    local pv = math.NormalizeAngle(a.p)
    a.p = math.Clamp((pv > 0 and 1 or -1) * max(0, abs(pv) - 10), -25, 25)
    a:RotateAroundAxis(Z, GERBES[gi] + (k - 3.5) * ECART_GERBE + (B.H(j, g) - 0.5) * 1.5)
    a.p = a.p + (B.H(j + 20, g) - 0.5) * 2
    local u = a:Forward()
    local ur = Vector(u.y, -u.x, 0)
    if ur:LengthSqr() < 1e-4 then ur = r end
    ur:Normalize()
    c = { gi = gi, k = k, depart = depart, u = u, r = ur, v = V0 * (1 + (B.H(j + 40, g) - 0.5) * 2 * VAR_V),
          ret = DECAL[k] / FPS + B.H(j + 80, g) * 0.02,
          ph1 = B.H(j + 60, g) * 2 * pi, ph2 = B.H(j + 70, g) * 2 * pi, rot0 = B.H(j + 90, g) * 360 }
    T.AC[j] = c
    return c
end
C.Arme = Arme

local function Brut(c, tt)
    local d = c.v * tt
    local env = min(1, d / 180)                                        -- l'ondulation s'installe sur les 180 premiers u
    return c.depart + c.u * d + c.r * (OND_X * env * sin(2 * pi * FRQ_X * tt + c.ph1)) + Z * (OND_Z * env * sin(2 * pi * FRQ_Z * tt + c.ph2))
end
local function PosArme(e, T, j, tau)
    local c = Arme(e, T, j)
    local tt = tau - c.ret
    if tt < 0 then return nil end
    local p = Brut(c, tt)
    return p, (Brut(c, tt + 0.01) - p) * 100, tt
end
C.PosArme = PosArme

if SERVER then
    local SONS_TOUCHE = { "s_kunai_hit.wav", "s_kunai_hit2.wav", "s_pl_se_hit_kunai_02.wav", "s_pl_se_hit_kunai_00.wav" }
    local HAUT_TOUCHE = { 98, 104, 92, 108 }
    local SONS_SOL = { "s_kunai_hitwall.wav", "s_kunai_miss.wav", "s_kunai_hitwall.wav" }
    local HAUT_SOL = { 96, 104, 110 }
    -- depart de chaque gerbe : fichiers et hauteurs differents (jamais le meme son a l'identique)
    local SONS_GERBE = { { "s_kunai_swing.wav", 100, 0.7 }, { "s_pl_se_swing_revs_00.wav", 104, 0.55 }, { "s_pl_se_throw_kunai_01.wav", 95, 0.5 } }

    function C.Preparer(e, p)
        B.Anim(p, B.SEQ_C2, XF_G, 0.12, 0.3, 0, 0, 2)                   -- 02/12 bis : geste debout 2tenskl1_s en AUTO : a l'arret corps entier (le tour sur elle-meme
                                                                           -- passe par le bassin ; buste <= 10 deg dans le jeu), en marchant bassin et jambes du joueur
        local T0 = e:GetT0() - CurTime()
        timer.Simple(T0 + T_BOMBE, function() if IsValid(p) then B.Son(p, "s_pl_se_kuchiyose_bomb_00.wav", 78, 100, 0.55) end end)
        timer.Simple(T0 + 0.05, function() if IsValid(p) then B.Son(p, "s_pl_se_swing_midium_01.wav", 70, 104, 0.4) end end)
        timer.Simple(T0 + 0.30, function() if IsValid(p) then B.Son(p, "s_makimono_open2.wav", 70, 96, 0.45) end end)
        e.DegCible, e.NbTouche = {}, {}
    end

    -- 12/12 : fins et eclats d'un meme tick regroupes, un message de chaque par tick et par lancer (avant : un par arme et par
    -- touche, jusqu'a ~30 messages/s en combat). Envoyes a la fin de C.Penser (EnvoyerTick).
    local FINS, nf = {}, 0
    local ECLATS, ne = {}, 0
    local MAX_LOT = 31                               -- 5 bits
    local function EnvoyerFins(e)
        if nf == 0 then return end
        net.Start("ArkBukijutsu_C_Fin")
        net.WriteEntity(e)
        net.WriteFloat(CurTime())
        net.WriteUInt(nf, 5)
        for k = 1, nf do
            local f = FINS[k]
            net.WriteUInt(f.j, 5)
            net.WriteUInt(f.genre, 2)                -- 0 bout de portee, 2 plantee (mur), 3 sol (disparait)
            net.WriteVector(f.pos)
            net.WriteVector(f.dir)
        end
        B.Diffuser(e, FINS[1].pos)
        nf = 0
    end
    local function EnvoyerEclats(e)
        if ne == 0 then return end
        net.Start("ArkBukijutsu_C_Eclat")
        net.WriteEntity(e)
        net.WriteFloat(CurTime())
        net.WriteUInt(ne, 5)
        for k = 1, ne do net.WriteVector(ECLATS[k]) end
        B.Diffuser(e, ECLATS[1])
        ne = 0
    end
    local function Fin(e, j, genre, pos, dir)
        if nf >= MAX_LOT then EnvoyerFins(e) end
        nf = nf + 1
        local f = FINS[nf]
        if not f then f = {} FINS[nf] = f end
        f.j, f.genre, f.pos, f.dir = j, genre, Vector(pos), dir   -- (copie : HitPos de la sortie de trace partagee)
    end
    local function Eclat(e, pos)                     -- V3 : touche sur une cible : eclat, l'arme continue
        if ne >= MAX_LOT then EnvoyerEclats(e) end
        ne = ne + 1
        ECLATS[ne] = pos
    end
    C.LOT = { Fin = Fin, Eclat = Eclat, EnvoyerFins = EnvoyerFins, EnvoyerEclats = EnvoyerEclats }

    -- reaction de la victime (anims communes du jeu) : a sa 1re arme = petite touche du cote d'ou vient l'arme ; 0,18 s plus tard,
    -- si elle a pris 2 armes ou plus = grand vacillement 1cmnsta0 (reste debout) + poussee 220 u/s.
    -- Gene : vitesse x 0,35 pendant 0,20 s (petite) / 0,45 s (grande).
    local function Jouer(ent, sq, gros, v, p)
        B.Anim(ent, sq, B.ANIMS[sq].duree, 0.05, 0.2, 0, 0)
        B.SORTS.d.Gener(ent, CurTime() + (gros and 0.45 or 0.20))
        if gros then
            local fuite = -v
            fuite:Normalize()
            B.Pousser(ent, fuite * 220, p)                                  -- 18/12 : ARK_ApplyKnockback, refusee = sautee
        end
    end
    local function Reaction(e, ent, src, p)
        if not B.CVAR_C_REAC:GetBool() then return end
        local n = (e.NbTouche[ent] or 0) + 1
        e.NbTouche[ent] = n
        if n ~= 1 then return end
        local v = src - ent:GetPos()
        v.z = 0
        local yaw = ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y
        local rel = math.AngleDifference(math.deg(math.atan2(v.y, v.x)), yaw)
        local cote = abs(rel) <= 50 and "face" or abs(rel) >= 130 and "dos" or rel > 0 and "gauche" or "droite"
        Jouer(ent, B.SEQ_VICTIME[cote], false, v, p)
        timer.Simple(0.18, function()
            if not IsValid(e) or not IsValid(ent) or (ent:IsPlayer() and not ent:Alive()) or (e.NbTouche[ent] or 0) < 2 then return end
            local sq = cote == "dos" and B.SEQ_VICTIME.dos or B.SEQ_VICTIME_C
            Jouer(ent, sq, true, v, p)
        end)
    end

    local function Tirer(e, p)
        local T = { P0 = p:GetPos(), dir = p:GetAimVector(), TL = CurTime(), Etat = {} }
        for j = 1, #GERBES * NA do T.Etat[j] = { deja = {} } end
        e.T = T
        net.Start("ArkBukijutsu_C_Tir")
        net.WriteEntity(e)
        net.WriteFloat(T.TL)
        net.WriteVector(T.P0)
        net.WriteVector(T.dir)
        B.Diffuser(e, T.P0)
        for gi, x in ipairs(SONS_GERBE) do
            timer.Simple((gi - 1) * 0.035, function() if IsValid(e) then B.Son(e, x[1], 75, x[2], x[3]) end end)
        end
        timer.Simple(0.06, function() if IsValid(e) then B.Son(e, "s_pl_se_swing_revs_01.wav", 72, 96, 0.4) end end)   -- armes qui tournent
    end

    local BOITE = Vector(TOUCHE_U, TOUCHE_U, TOUCHE_U)
    local MBOITE = -BOITE
    local BOITE_DECOR = Vector(3, 3, 3)                -- murs / sol : fine trace (l'ondulation reste au-dessus du sol)
    local MDECOR = -BOITE_DECOR
    local TRO = {}
    local TRH = { mins = MDECOR, maxs = BOITE_DECOR, mask = MASK_SHOT, output = TRO }
    function C.Penser(e, t)
        local p = e:GetLanceur()
        if t >= T_TIR and not e.T then
            if IsValid(p) and p:Alive() then Tirer(e, p) else e.T = { mort = true } end
            return
        end
        local T = e.T
        if not T or T.mort then return end
        local now = CurTime()
        local tau = now - T.TL
        local function Decor(x) return x ~= p and x ~= e and not x:IsPlayer() and not x:IsNPC() end
        nf, ne = 0, 0                                -- (un tick interrompu par une erreur ne laisse rien au lancer suivant)
        for j = 1, #GERBES * NA do
            local st = T.Etat[j]
            if not st.fini then
                local pb, vb, tt = PosArme(e, T, j, tau)
                if pb then
                    local pa = st.pos or Arme(e, T, j).depart
                    local dn = vb:GetNormalized()
                    -- V3 (bkc6) : decor et cibles separes. 1) fine trace (boite de 6 u) pour les murs / le sol, qui ignore les
                    -- joueurs et un depart deja dans le solide (sinon la grande boite de 48 u touchait le sol des le depart :
                    -- arme plantee aux pieds du lanceur). 2) grande zone de touche (boite de 48 u) pour les cibles seulement.
                    TRH.start, TRH.endpos, TRH.filter = pa, pb, Decor          -- 10/12 : memes tables a chaque trace
                    util.TraceHull(TRH)
                    local tr = TRO
                    local fin_decor = tr.Hit and not tr.StartSolid
                    local pz = fin_decor and tr.HitPos or pb
                    -- l'arme traverse : toute cible dans le couloir est touchee, une seule fois par arme, dans l'ordre du trajet
                    local cibles = {}
                    for _, ent in ipairs(ents.FindAlongRay(pa, pz, MBOITE, BOITE)) do
                        if IsValid(ent) and ent ~= p and not st.deja[ent] and B.PeutToucher(p, ent)
                            and (not ent:IsPlayer() or ent:Alive()) then
                            cibles[#cibles + 1] = ent
                        end
                    end
                    if #cibles > 1 then table.sort(cibles, function(x, y) return x:WorldSpaceCenter():DistToSqr(pa) < y:WorldSpaceCenter():DistToSqr(pa) end) end
                    for _, ent in ipairs(cibles) do
                        st.deja[ent] = true
                        local inv = B.Invocation(ent)                    -- 18/12 (Audit) : invocation = degats seulement
                        local deja = e.DegCible[ent] or 0
                        local dg = min(B.Val(e, "damage", B.CVAR_C_DEG), max(0, B.Val(e, "damage_max", B.CVAR_C_DEGMAX) - deja))
                        if dg > 0 then
                            e.DegCible[ent] = deja + dg
                            B.Blesser(e, p, ent, dg)                   -- porte du combat (sh_ark_bukijutsu.lua)
                        end
                        e.NHT = (e.NHT or 0) + 1
                        if e.NHT <= #SONS_TOUCHE and (e.SonT or 0) < now - 0.03 then
                            e.SonT = now
                            B.Son(ent, SONS_TOUCHE[e.NHT], 76, HAUT_TOUCHE[e.NHT], e.NHT == 1 and 0.85 or 0.55)
                        end
                        if not inv then Reaction(e, ent, T.P0, p) end
                        -- eclat au point du trajet le plus proche de la cible
                        local cc = ent:WorldSpaceCenter()
                        local seg = pz - pa
                        local l2 = seg:LengthSqr()
                        local u = l2 > 1e-4 and math.Clamp((cc - pa):Dot(seg) / l2, 0, 1) or 0
                        local pe = pa + seg * u
                        Eclat(e, pe + (cc - pe):GetNormalized() * math.min(10, pe:Distance(cc)))
                    end
                    if fin_decor then
                        st.fini = true
                        local ent = tr.Entity
                        if tr.HitNormal.z > 0.6 then                     -- sol / dessus d'un objet : jamais plantee, disparait
                            Fin(e, j, 3, tr.HitPos, dn)
                        else                                             -- mur ou objet sur le trajet : plantee (STICK du jeu)
                            if not (IsValid(ent) and not ent:IsWorld()) then
                                e.NS = (e.NS or 0) + 1
                                if e.NS <= 3 and (e.SonS or 0) < now - 0.05 then
                                    e.SonS = now
                                    B.SonA(tr.HitPos, SONS_SOL[e.NS], 72, HAUT_SOL[e.NS], e.NS == 2 and 0.35 or 0.55)
                                end
                            end
                            Fin(e, j, 2, tr.HitPos, dn)
                        end
                    end
                    if not st.fini and tt > VOL_MAX then
                        st.fini = true
                        Fin(e, j, 0, pb, dn)
                    end
                    st.pos = pb
                end
            end
        end
        EnvoyerEclats(e)
        EnvoyerFins(e)
    end
    return
end

-- ======================================================================================== CLIENT
-- 10/12/2026, OPTIMISE : meme image. Un seul modele par sorte d'arme, redessine (avant : 18 modeles crees a chaque lancer), rouleau rendu et repris,
-- fumees en nombres (cl_dessin.lua), rien hors du champ, rien a plus de 7 500 u ; tout est pret des l'entree en jeu.
local DS = B.DES
if jit and jit.off then jit.off(true, true) end
local Vu, Pof = DS.Vu, DS.Pof
local M_TR = Material("ark_bukijutsu/fx/bk_trainee")
local LOIN = 7500

net.Receive("ArkBukijutsu_C_Tir", function()
    local e = net.ReadEntity()
    local TL, P0, dir = net.ReadFloat(), net.ReadVector(), net.ReadVector()
    if not IsValid(e) then return end
    e.T = { TL = TL, P0 = P0, dir = dir }
end)

-- 12/12 : un message par tick et par lancer, n fins / n eclats a la suite (serveur : EnvoyerFins, EnvoyerEclats)
net.Receive("ArkBukijutsu_C_Fin", function()
    local e, t, n = net.ReadEntity(), net.ReadFloat(), net.ReadUInt(5)
    local ok = IsValid(e)
    if ok then e.Fins = e.Fins or {} end
    for _ = 1, n do
        local j, genre, pos, dir = net.ReadUInt(5), net.ReadUInt(2), net.ReadVector(), net.ReadVector()
        if ok then e.Fins[j] = { genre = genre, t = t, pos = pos, dir = dir } end
    end
end)

net.Receive("ArkBukijutsu_C_Eclat", function()                         -- V3 : arme qui traverse une cible : eclat sur place
    local e, t, n = net.ReadEntity(), net.ReadFloat(), net.ReadUInt(5)
    local ok = IsValid(e)
    if ok then e.Eclats = e.Eclats or {} end
    for _ = 1, n do
        local pos = net.ReadVector()
        if ok then e.Eclats[#e.Eclats + 1] = { t = t, pos = pos } end
    end
end)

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

local function Corps(lan)
    local c = B.CorpsVisible and B.CorpsVisible(lan) or lan
    return IsValid(c) and c or lan
end

-- 02/12 bis : rouleau du C debout = rouleau_c2.mdl (2teneff1_scr1 + sequence « skl » = 2tenskl1_s), dans le repere de l'anim, cale
-- sur la main GAUCHE du corps affiche (le rouleau du jeu la suit ; donnees_c2.lua), papier propre au C, echelle des os rejouee
local function MainGauche(lan)
    local corps = Corps(lan)
    local b = corps:LookupBone("ValveBiped.Bip01_L_Hand")
    local m = b and corps:GetBoneMatrix(b)
    return m and m:GetTranslation() or (lan:GetPos() + Z * 40)
end
local function InterpV(T, f)
    local n = #T
    local fi = floor(f)
    local a = T[math.Clamp(fi + 1, 1, n)]
    local b = T[math.Clamp(fi + 2, 1, n)]
    return a + (b - a) * (f - fi)
end
-- ecart de lacet entre le bassin affiche et celui de l'anim (cuisse gauche -> droite) : 0 a l'arret (corps entier), en marchant le
-- bassin du joueur ne fait pas le tour sur elle-meme : le rouleau tourne alors avec le corps affiche au lieu de tourner seul
local function LacetCuisses(ent)
    local a, b = ent:LookupBone("ValveBiped.Bip01_L_Thigh"), ent:LookupBone("ValveBiped.Bip01_R_Thigh")
    local ma, mb = a and ent:GetBoneMatrix(a), b and ent:GetBoneMatrix(b)
    if not ma or not mb then return end
    local v = mb:GetTranslation() - ma:GetTranslation()
    return math.deg(math.atan2(v.y, v.x))
end
local function EcartBassin(lan)
    local P = B._ProxyActifs and B._ProxyActifs[lan]
    if not P or not P.affiche or not IsValid(P.anim) or not IsValid(P.corps) then return 0 end
    local a, c = LacetCuisses(P.anim), LacetCuisses(P.corps)
    if not a or not c then return 0 end
    return math.NormalizeAngle(c - a)
end
local function NouveauRouleau()
    local r = ClientsideModel(B.MODELE_ROULEAU_C2, RENDERGROUP_OPAQUE)
    if not IsValid(r) then return end
    r:SetNoDraw(true)
    r.seq = r:LookupSequence("skl")
    r:ResetSequence(r.seq)
    r:SetPlaybackRate(0)
    r.papier, r.sceau = {}, {}                                         -- papier propre au C (ark_bk_rouleau_c2_papier) DANS le modele : pas de
    for k, nom in ipairs(r:GetMaterials() or {}) do                    -- SetSubMaterial (il primerait sur la passe du sceau, rendue opaque)
        local pap = string.find(nom, "papier", 1, true)
        if pap or string.find(nom, "_dos", 1, true) then r.papier[#r.papier + 1] = k - 1 end
        if pap and not string.find(nom, "contour", 1, true) then r.sceau[k - 1] = true end
    end
    r.os = {}
    for nom in pairs(B.DONNEES_C2.ECH) do r.os[nom] = r:LookupBone(nom) end
    r.cache = nil
    return r
end
local V_ECH = Vector(1, 1, 1)
local function DessinerRouleau(e, t, lan, H)
    if not Vu(H.x, H.y, H.z, 260) then return end
    if not IsValid(e.RouleauC2) then e.RouleauC2 = DS.Prendre("c2", NouveauRouleau) end
    local r = e.RouleauC2
    if not IsValid(r) then return end
    local DON = B.DONNEES_C2
    local f = min(max(t, 0) * FPS, DON.images_corps - 1)
    local ay = Angle(0, lan:EyeAngles().y + EcartBassin(lan), 0)
    local Mn = InterpV(DON.MAIN_G, f)
    r:SetPos(H - ay:Forward() * Mn.x + ay:Right() * Mn.y - Z * Mn.z)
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
    local A3 = B.SORTS.a                                               -- le sceau du papier s'active au tir et s'eteint avant la fermeture
    if ouvert and A3 and A3.Sceau then A3.Sceau(r, r.sceau, "c2", A3.SceauK(t, T_TIR - 0.08, XF_G - 0.35), t, t - (T_TIR - 0.08)) end
end

local function DessinerArme(k, pos, dir, age, rot0, alpha, plante)
    if not Vu(pos.x, pos.y, pos.z, 90) then return end
    local def = B.ARMES_C[k]
    local a = DS.Arme(def.mdl, def.echelle)
    if not IsValid(a) then return end
    -- V4 : orientation de la table ORIENT du rang A (centre du maillage, pointe devant / a plat dans le plan du vol), lumiere v3
    local A3 = B.SORTS.a
    local m = A3.MatriceArme(def.mdl, pos, dir, plante and 0 or age, rot0, def.echelle or 1)
    a:SetPos(m:GetTranslation())
    a:SetAngles(m:GetAngles())
    a:SetupBones()
    if alpha < 1 then render.SetBlend(alpha) end
    A3.Lumiere(true)
    a:DrawModel()
    A3.Lumiere(false)
    if alpha < 1 then render.SetBlend(1) end
end

local CLE_A = {}
for j = 1, #GERBES * NA do CLE_A[j] = "a" .. j end
local TRA = {}
local BLANC = Color(255, 255, 255, 170)
function C.Dessiner(e, t, cam)
    local lan = e:GetLanceur()
    local g = e:GetGraine() or 1
    e.Dep = e.Dep or e:GetDepart()
    if e.Dep:DistToSqr(cam) > LOIN * LOIN then return end
    DS.Camera(cam)
    e.Pofs = e.Pofs or {}
    -- 1. rouleau du C debout (sorti dans une petite bouffee, deroule et tendu pendant le tour, sceau actif au tir), range dans une autre
    if IsValid(lan) and t >= 0 and t < XF_G then
        local H = MainGauche(lan)
        DessinerRouleau(e, t, lan, H)
        if not e.Pofs.sortie then e.Pofs.sortie = { t0 = 0, pos = H, R = 13 } end
    end
    if IsValid(lan) and t >= XF_G and not e.Pofs.range then e.Pofs.range = { t0 = XF_G, pos = MainGauche(lan), R = 12 } end
    -- 2. armes
    local T = e.T
    if T then
        local now = CurTime()
        local tau = now - T.TL
        e.Fins = e.Fins or {}
        local nt = 0
        for j = 1, #GERBES * NA do
            local c = Arme(e, T, j)
            local fin = e.Fins[j]
            local cle = CLE_A[j]
            if tau >= c.ret and not e.Pofs[cle] then                      -- petit pof de fumee la ou l'arme jaillit du rouleau
                e.Pofs[cle] = { t0 = t, pos = c.depart, R = 9 + (j % 3) * 2 }
            end
            if fin and now >= fin.t then
                local age = now - fin.t
                if fin.genre == 2 then                                    -- plantee dans un mur (STICK du jeu) : 2,6 s puis s'efface
                    local al = age < 2.6 and 1 or 1 - (age - 2.6) / 0.35
                    if al > 0 then DessinerArme(c.k, fin.pos - fin.dir * 6, fin.dir, 0, c.rot0, al, true) end
                elseif fin.genre == 0 or fin.genre == 3 then              -- bout de portee ou sol : petit eclat, fondu sur place
                    local al = 1 - age / 0.12
                    if al > 0 then DessinerArme(c.k, fin.pos, fin.dir, tau, c.rot0, al) end
                end
                if age < 0.14 then Pof(fin.pos.x, fin.pos.y, fin.pos.z, 0.03 + age * 0.6, 8, g + j * 7) end
            else
                local p, v, tt = PosArme(e, T, j, tau)
                if p then
                    local dn = v:GetNormalized()
                    DessinerArme(c.k, p, dn, tt, c.rot0, 1)
                    if Vu(p.x, p.y, p.z, 75) then
                        local q = p - dn * 8
                        TRA[nt + 1], TRA[nt + 2] = q, q - dn * min(tt * c.v, 55)
                        nt = nt + 2
                    end
                end
            end
        end
        if e.Eclats then for i, ec in ipairs(e.Eclats) do                       -- V3 : eclats des touches (l'arme continue)
            local age = now - ec.t
            if age >= 0 and age < 0.14 then Pof(ec.pos.x, ec.pos.y, ec.pos.z, 0.03 + age * 0.6, 11, g + i * 13) end
        end end
        if nt > 0 then
            render.SetMaterial(M_TR)
            for k = 1, nt, 2 do render.DrawBeam(TRA[k], TRA[k + 1], 2.6, 0, 1, BLANC) end
        end
    end
    for nom, P in pairs(e.Pofs) do
        local a = t - P.t0
        if a >= 0 and a < 0.4 then local p = P.pos Pof(p.x, p.y, p.z, a, P.R, g + #nom * 3 + (string.byte(nom, -1) or 0)) end
    end
end

function C.Retirer(e)
    DS.Rendre("c2", e.RouleauC2)
    e.RouleauC2 = nil
end

for _, def in ipairs(B.ARMES_C) do DS.Etape(function() local a = DS.Arme(def.mdl, def.echelle) if IsValid(a) then a:SetupBones() end end) end
DS.Etape(function() DS.Rendre("c2", NouveauRouleau()) end)
DS.Sons({ "s_pl_se_kuchiyose_bomb_00.wav", "s_pl_se_swing_midium_01.wav" })

