-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/sorts/b.lua
-- b.lua (01/12/2026) : Bukijutsu rang B « Boule de fer geante » (ougi
-- 02/12 (accord de Toshi) : le sceau de la spirale (parchemin ouvert) s'active ; parchemins nets. Copie avant : _travail_v\ADDON_AVANT_ANIMS_PARCHEMINS_20261202\.
-- V4 (01/12, accord de Toshi) : boule geante v3 (materiau). Copie avant : _travail_v\ADDON_AVANT_DCB_V4_20261201\.
-- de TenTen adulte 2ten, fichiers 2tenspl1*). Dans le jeu c'est une cinematique d'ultime (2tenspl1_cut / _atk / _dmg) :
--   2tenspl1_atk (167 images) : TenTen en l'air leve le rouleau 2teneff1_scr1 au-dessus de sa tete (images 24-48), il se deroule en
--   rouleau geant en spirale (2ten_skt01, 2tenspl1_bod1) ; image 47-55 : la boule de fer a pointes 2efb_skt19 jaillit dans une
--   fumee au-dessus d'elle (factice 1efc_dmy01, echelle 0,001 -> 13,08) ; images 72-130 : elle tire les fils (2efb_skt02) ;
--   images 108-138 : la boule tombe en diagonale sur la cible ; image 137 : impact (S_PL_SE_groundHit2 + fireHit + shuriken).
--   Sons de l'anim (2ten_ev_spl / 2tenspl1_atk_snd, image) : 24 S_PL_SE_turn, 33 S_makimono_open2 + S_reppu,
--   49 S_PL_SE_choji_human1, 54 S_dokuBomb, 81 S_PL_SE_wing, 112 S_PL_SE_homing, 137 S_PL_SE_groundHit2 + fireHit + shuriken.
--   Victime : 2tenspl1_dmg (ecrasee, couchee) ; ici les anims communes 1cmnsdg0 / 1cmndwn0 puis 1cmndxn0 (se relever).
-- Chez nous (Toshi, via le coordinateur, 01/12) : technique JOUABLE de rang B, sans cinematique, sur le modele du C :
--   - geste du jeu (images 18-96 de 2tenspl1_atk) joue en HAUT DU CORPS (mode 1 du proxy) : le lanceur n'est jamais bloque, ses
--     jambes restent les siennes ; rouleau 2teneff1_scr1 dans la main droite, spirale 2ten_skt01 au-dessus, boule 2efb_skt19 qui
--     jaillit dans une fumee au-dessus de lui puis, quand il tire les fils, s'abat en diagonale sur le point VISE et roule un peu ;
--   - PAS D'AUTO-LOCK : le point d'impact est le point sous le viseur au moment ou il tire (trace du regard, bornee a PORTEE),
--     jamais une cible choisie par le code ;
--   - AOE : tout ce qui est sous la boule (chute, impact, roulade) est ecrase ; tout ce qui est dans l'onde d'impact (R_ONDE) est
--     renverse ; jamais le lanceur ; une seule touche par cible et par lancer ; plafond de degats par cible et par lancer ;
--   - pas de retombee : la boule disparait dans une fumee apres l'impact, rien ne reste au sol (poussiere et onde se dissipent) ;
--   - victimes : 1cmnsdg0 (ecrasee, plaquee au sol) ou 1cmndwn0 (renversee) puis 1cmndxn0 (se releve) ; gene notee plus bas ;
--   - pas de charge de chakra (regle Arkaia), pas de sang GMod (DMG_GENERIC).
-- V2 (01/12, Toshi sur la V1 : fumee « pas belle », geste et rouleau « pas assez fideles », impact « trop mou ») : copie de la V1 :
-- B_V1_20261201 Mesures du jeu (storm_anm.py sur 2tenspl1_atk, cm, monde) :
--   spirale 2ten_skt01 : fixe, 98 cm au-dessus de la main levee et 72 cm en arriere, inclinee de 20 deg, echelle 0,71 ; se DEROULE
--   par le masque de son 2e calque (decalage V1 -0,5 -> 0,5 des images 28 a 50 : revelee du bas vers le haut) ; image 50-52 elle
--   s'ouvre d'un coup (echelle XY 0,71 -> 2,66 -> 3,34) et disparait ; la boule jaillit au milieu (3,3 m au-dessus de la main,
--   echelle 0 -> 13,08 des images 46 a 56) et monte jusqu'a reposer 0,5 m au-dessus de la main ; images 67-165 : 5 fils
--   (2efb_skt02) ; images 90-108 elle part EN AVANT (2,4 -> 4,7 m devant) puis plonge (108-137), etiree dans le sens du vol
--   (echelle 13 x 17-22) ; impact image 137. Geste joue jusqu'a l'image 140.
-- V3 (01/12, Toshi sur la V2 : « les rouleaux sont vides et de mauvaise qualite », « la boule apparait pas dans le rouleau, il en
-- sort », « quand frappe le sol avec, c'est lent ») : copie de la V2 : B_V2_20261201
--   spirale : kanji du jeu repetes 100 fois le long du ruban (V0_ScaleY = 100, cuit dans le MDL par outils\patch_spirale_mat.py) et
--   qui defilent (V0_LocY 0 -> 40, images 28-50) ; la boule SORT de la bouche du rouleau leve (image 42), petite, poussee vers le
--   haut a travers la spirale en grossissant (echelle du jeu), la spirale s'ouvre autour d'elle ; chute des l'image 90 (jeu : 90),
--   descente qui accelere sans flottement (0,36 s + distance / 3 500 u/s), impact qui claque (S_boss_hit_heavy1 en tete).
local B = ARK_BUKIJUTSU
local Bb = { duree = 6.8, retard = 0, recharge = 5 }
B.SORTS.b = Bb
Bb.Actif = function() return B.CVAR_B:GetBool() end
local sin, cos, floor, max, min, pi, abs, sqrt = math.sin, math.cos, math.floor, math.max, math.min, math.pi, math.abs, math.sqrt
local Z = Vector(0, 0, 1)
local FPS = 30
local IMG0 = 18                       -- 1re image de 2tenspl1_atk jouee
local function TI(f) return (f - IMG0) / FPS end
local XF = TI(140)                    -- 4,07 s : fin du geste (V2 : jusqu'a l'impact du jeu, image 137)
local T_SPIRALE = TI(28)              -- V2 : la spirale commence a se derouler (masque du jeu, images 28-50)
local T_SPIRALE_FIN = TI(50)          -- elle s'ouvre d'un coup (50-52) et disparait
local T_BOULE = TI(46)                -- la boule jaillit (2efb_skt19 : echelle 0 -> 13,08 des images 46 a 56)
local T_ROULEAU_FIN = TI(49)          -- le rouleau quitte la main (jeu : visible jusqu'a l'image 48)
local T_FILS = TI(67)                 -- les fils apparaissent (2efb_skt02, image 67)
local T_CHUTE = TI(90)                -- V3 : elle tire les fils, la boule s'abat (jeu : elan des l'image 90)
local R = 110                         -- rayon de la boule (u) ; le jeu : 245 u (echelle 13,08) -> 45 %
local ECH_BOULE = R / 18.73           -- b_boule.mdl : rayon 18,73 u a l'echelle 1 (2efb_skt19, 48,8 u/m)
local Z_MAIN = 88                     -- hauteur de la main levee au-dessus des pieds
local H_BOULE = R + 25                -- V2 : la boule repose 0,5 m (25 u) au-dessus de la main levee (jeu)
local AV_BOULE = 60                   -- et un peu devant (jeu : 1,3-1,5 m devant la main pendant les images 70-90)
local PORTEE = 1300                   -- portee de la visee (u)
-- 12/12/2026 (Slayn : « fait en sorte qu'elle soit mieux touchable vers la ou on vise exactement [...] on a du mal a rediriger vers
-- la ou elles vont tomber ») : pendant la chute, le point d'impact suit le viseur du lanceur (lu par le serveur), au plus a V_SUIVI u/s
local V_SUIVI = 1800
local LISSE_CLIENT = 20               -- le client rejoint le dernier point recu (1/s, exponentiel)
Bb.V_SUIVI = V_SUIVI
local D_MIN = R + 60                  -- jamais sur le lanceur : impact a au moins D_MIN devant lui
local R_ONDE = 300                    -- rayon de l'onde de choc (renverse)
local ENFONCE = 0.72                  -- centre de la boule a l'impact = sol + R x ENFONCE (cratere)
local ROULE, D_ROULE = 150, 0.5       -- roulade apres l'impact (u, s), freinee
local T_DISPARAIT = 1.0               -- apres l'impact : la boule disparait dans une fumee
local SPIRALE_ECH = 0.71              -- V2 : echelle du jeu (2ten_skt01 a 0,71 : ~250 u de large, 230 de haut)
local SPIRALE_HAUT, SPIRALE_ARR = 26, 20   -- V3 : le bas du ruban touche le rouleau leve, comme a l'image (jeu : origine 98 cm au-dessus de la main, 72 cm en arriere)
Bb.R, Bb.R_ONDE, Bb.PORTEE = R, R_ONDE, PORTEE

-- position de la boule tant qu'elle flotte au-dessus du lanceur (meme formule client / serveur)
local function Flotte(lan)
    local y = Angle(0, lan:EyeAngles().y, 0)
    return lan:GetPos() + Z * (Z_MAIN + H_BOULE) + y:Forward() * AV_BOULE
end
Bb.Flotte = Flotte

-- chute (V2, comme le jeu) : de S (au-dessus du lanceur) elle part d'abord EN AVANT a hauteur constante, puis plonge sur E (point
-- vise, boule enfoncee) : courbe de Bezier S -> S + avant -> E + haut -> E, parcourue en accelerant
local function DureeChute(S, E) return 0.36 + S:Distance(E) / 3500 end   -- V3 : V2 0,7 + d / 2 400 (« lent »)
local function PosChute(Ch, s)
    local u = math.Clamp(s, 0, 1)
    u = u * u                                                          -- V3 : accelere du debut a la fin, sans flottement
    local h = Vector(Ch.E.x - Ch.S.x, Ch.E.y - Ch.S.y, 0)
    local c1 = Ch.S + h * 0.18 + Z * 6                                 -- bkb7 : courbe plus plongeante (elle filait a l'horizontale)
    local c2 = Ch.E + h * -0.1 + Z * ((Ch.S.z - Ch.E.z) * 0.25)
    local a = 1 - u
    return Ch.S * (a * a * a) + c1 * (3 * a * a * u) + c2 * (3 * a * u * u) + Ch.E * (u * u * u)
end
-- roulade : de E a F, freinee
local function PosRoule(Im, s)
    local x = math.Clamp(s, 0, 1)
    local u = 1 - (1 - x) ^ 2
    return Im.E + (Im.F - Im.E) * u, u
end
Bb.PosChute, Bb.PosRoule = PosChute, PosRoule

if SERVER then
    local function Sol(p, h)
        local tr = util.TraceLine({ start = p + Z * (h or 60), endpos = p - Z * 900, mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or nil
    end

    -- point vise : sous le viseur (trace du regard, bornee a PORTEE) puis ramene au sol ; jamais une cible choisie par le code
    local function PointVise(p)
        local o, f = p:EyePos(), p:GetAimVector()
        local tr = util.TraceLine({ start = o, endpos = o + f * PORTEE, filter = p, mask = MASK_SHOT })
        local P = tr.HitPos
        local h = Vector(P.x - p:GetPos().x, P.y - p:GetPos().y, 0)
        local fh = Vector(f.x, f.y, 0)
        if fh:LengthSqr() < 1e-4 then fh = Angle(0, p:EyeAngles().y, 0):Forward() end
        fh:Normalize()
        if h:Length() < D_MIN then P = p:GetPos() + fh * D_MIN + Z * 40 end   -- trop pres (regard a ses pieds) : devant lui
        local T = Sol(P, 60) or Sol(P, 400) or Vector(P.x, P.y, p:GetPos().z)
        return T
    end

    -- 12/12 : pendant la chute, le point d'impact Ch.T va vers le point sous le viseur, au plus a V_SUIVI u/s a plat, pose au sol ;
    -- le point suivi part aux joueurs qui voient la zone (15 fois par seconde au plus, s'il a bouge)
    local function SuivreVisee(e, p, Ch, now)
        local dt = math.Clamp(now - (Ch.tv or now), 0, 0.1)
        Ch.tv = now
        if dt <= 0 then return end
        local C = PointVise(p)
        local T = Ch.T
        local dx, dy = C.x - T.x, C.y - T.y
        local d = sqrt(dx * dx + dy * dy)
        if d < 1 then return end
        local k = min(1, V_SUIVI * dt / d)
        local N = Vector(T.x + dx * k, T.y + dy * k, T.z + (C.z - T.z) * k)
        if k < 1 then
            local s = Sol(N, 60) or Sol(N, 400)
            if s then N.z = s.z end
        end
        Ch.T, Ch.E = N, N + Z * (R * ENFONCE)
        if now - (Ch.te or 0) >= 1 / 15 then
            Ch.te = now
            net.Start("ArkBukijutsu_B_Vise")
            net.WriteEntity(e)
            net.WriteVector(N)
            B.Diffuser(e, N)
        end
    end
    Bb.SuivreVisee = SuivreVisee

    local SONS = {   -- { instant (s apres T0), fichier, hauteur, volume } : images du jeu (2tenspl1_atk_snd)
        { TI(18), "s_makimono_open1.wav", 104, 0.45 },
        { TI(24), "s_pl_se_turn.wav", 100, 0.45 },
        { TI(33), "s_makimono_open2.wav", 96, 0.55 },
        { TI(34), "s_reppu.wav", 100, 0.5 },
        { TI(49), "s_pl_se_choji_human1.wav", 100, 0.6 },
        { TI(54), "s_dokubomb.wav", 100, 0.5 },
        { TI(81), "s_pl_se_wing.wav", 100, 0.55 },
        { TI(97), "s_pl_se_senko.wav", 100, 0.5 },
    }
    function Bb.Preparer(e, p)
        B.Anim(p, B.SEQ_B, XF, 0.1, 0.3, 0, 0, 3)                       -- haut du corps, dos redresse (02/12, mode 3) : le joueur garde ses jambes
        local T0 = e:GetT0() - CurTime()
        for _, s in ipairs(SONS) do
            timer.Simple(T0 + s[1], function() if IsValid(e) and IsValid(p) then B.Son(p, s[2], 78, s[3], s[4]) end end)
        end
        e.Deja, e.DegCible = {}, {}
    end

    -- gene de deplacement (rang B, la victime est au sol) : facteur k1 jusqu'a « lourd », puis k2 jusqu'a « fin » ; jamais figee
    -- (le hook n'existe que pendant qu'une victime est genee)
    local fin_gene = 0
    local function Gene(p, mv)
        local now = CurTime()
        if now > fin_gene then hook.Remove("SetupMove", "ArkBukijutsu_GeneB") return end
        local g = p.ArkBukijutsuGeneB
        if g and g.fin > now then
            local m = mv:GetMaxClientSpeed() * (now < g.lourd and g.k1 or g.k2)
            mv:SetMaxClientSpeed(m)
            mv:SetMaxSpeed(m)
        end
    end

    -- reaction de la victime (anims communes du jeu, corps entier) :
    --   ecrasee : 1cmnsdg0 (plaquee au sol) 1,15 s puis 1cmndxn0 (se releve, 0,53 s) ; gene x 0,10 pendant 1,15 s puis x 0,5
    --             jusqu'a 1,75 s ; petite poussee hors de la boule (120 u/s) ;
    --   onde    : 1cmndwn0 (renversee en arriere) 1,30 s puis 1cmndxn0 ; poussee 300 u/s vers l'exterieur + 170 vers le haut ;
    --             gene x 0,15 pendant 1,30 s puis x 0,5 jusqu'a 1,90 s.
    local function Reaction(ent, genre, centre, p)
        if not B.CVAR_B_REAC:GetBool() then return end
        local ecrase = genre == "ecrase"
        local tenue = ecrase and 1.15 or 1.30
        local sq = ecrase and B.SEQ_VICTIME_B.ecrase or B.SEQ_VICTIME_B.onde
        B.Anim(ent, sq, tenue + 0.1, 0.05, 0.12, 0, 0, 0)
        local id = (ent.ArkBkBId or 0) + 1
        ent.ArkBkBId = id
        timer.Simple(tenue, function()
            if not IsValid(ent) or ent.ArkBkBId ~= id or (ent:IsPlayer() and not ent:Alive()) then return end
            B.Anim(ent, B.SEQ_VICTIME_B.releve, B.ANIMS[B.SEQ_VICTIME_B.releve].duree, 0.12, 0.25, 0, 0, 0)
        end)
        local t = CurTime()
        ent.ArkBukijutsuGeneB = { lourd = t + tenue, fin = t + tenue + 0.6, k1 = ecrase and 0.10 or 0.15, k2 = 0.5 }
        fin_gene = max(fin_gene, t + tenue + 0.6)
        hook.Add("SetupMove", "ArkBukijutsu_GeneB", Gene)
        local v = ent:GetPos() - centre
        v.z = 0
        if v:LengthSqr() < 1 then v = Vector(1, 0, 0) end
        v:Normalize()
        B.Pousser(ent, ecrase and v * 120 or (v * 300 + Z * 170), p)       -- 18/12 : ARK_ApplyKnockback, refusee = sautee
    end

    local function Toucher(e, p, ent, genre, centre)
        if e.Deja[ent] then return end
        e.Deja[ent] = true
        local inv = B.Invocation(ent)                                    -- 18/12 (Audit) : invocation = degats seulement
        local deja = e.DegCible[ent] or 0
        local dg = min(genre == "ecrase" and B.Val(e, "damage", B.CVAR_B_DEG) or B.Val(e, "damage_wave", B.CVAR_B_ONDE),
            max(0, B.Val(e, "damage_max", B.CVAR_B_DEGMAX) - deja))
        if dg > 0 then
            e.DegCible[ent] = deja + dg
            B.Blesser(e, p, ent, dg)                                       -- porte du combat (sh_ark_bukijutsu.lua)
        end
        if inv then return end
        Reaction(ent, genre, centre, p)
        if genre == "ecrase" then
            e.NU = (e.NU or 0) + 1
            if e.NU <= 3 then B.Son(ent, "s_ukemi.wav", 72, ({ 100, 94, 106 })[e.NU], 0.5) end
        end
    end

    local function Vivant(x) return IsValid(x) and (x:IsPlayer() and x:Alive() or x:IsNPC() or B.Invocation(x)) end   -- 18/12 : + invocations

    -- tout ce qui est sous la boule (centre c) : ecrase
    local function Sous(e, p, c)
        for _, ent in ipairs(ents.FindInSphere(c, R + 60)) do
            if ent ~= p and not e.Deja[ent] and B.PeutToucher(p, ent) and Vivant(ent)
                and ent:WorldSpaceCenter():Distance(c) <= R + 24 then
                Toucher(e, p, ent, "ecrase", c)
            end
        end
    end

    local function Chute(e, p)
        local S = Flotte(p)
        local T = PointVise(p)
        local E = T + Z * (R * ENFONCE)
        local Ch = { S = S, T = T, E = E, t0 = CurTime(), D = DureeChute(S, E) }
        e.Ch = Ch
        net.Start("ArkBukijutsu_B_Chute")
        net.WriteEntity(e)
        net.WriteFloat(Ch.t0)
        net.WriteVector(S)
        net.WriteVector(T)
        net.WriteFloat(Ch.D)
        B.Diffuser(e, T)                                                     -- 12/12 : a qui voit la zone (avant : tout le serveur)
        B.Son(p, "s_pl_se_homing.wav", 80, 96, 0.6)
    end

    local function Impact(e, p)
        local Ch = e.Ch
        local dir = Vector(Ch.E.x - Ch.S.x, Ch.E.y - Ch.S.y, 0)
        if dir:LengthSqr() < 1 then dir = Vector(1, 0, 0) end
        dir:Normalize()
        -- roulade : coupee par un mur (boite un peu plus petite que la boule, decor seulement)
        local tr = util.TraceHull({ start = Ch.E, endpos = Ch.E + dir * ROULE, mins = Vector(-R * 0.7, -R * 0.7, -R * 0.3), maxs = Vector(R * 0.7, R * 0.7, R * 0.7), mask = MASK_SOLID_BRUSHONLY })
        local F = tr.HitPos
        local sf = Sol(F, 80)
        if sf then F.z = sf.z + R * ENFONCE end
        local Im = { t0 = CurTime(), E = Ch.E, F = F, T = Ch.T }
        e.Im = Im
        net.Start("ArkBukijutsu_B_Impact")
        net.WriteEntity(e)
        net.WriteFloat(Im.t0)
        net.WriteVector(Im.E)
        net.WriteVector(Im.F)
        B.Diffuser(e, Im.F)
        -- V2 (« trop mou ») : secousse plus forte et plus longue pour les joueurs proches ; son d'impact plus lourd (couches du jeu
        -- groundHit2 + ironBallHitL + fireHit, + S_boss_strikeGround et S_boss_rockCrackDeep_00 pour le poids et les fissures)
        util.ScreenShake(Ch.T, 16, 40, 1.1, 1600)
        util.ScreenShake(Ch.T, 6, 12, 1.6, 2600)
        B.SonA(Ch.T, "s_boss_hit_heavy1.wav", 95, 100, 0.85)                -- V3 : le claquement en tete
        B.SonA(Ch.T, "s_boss_strikeground.wav", 95, 94, 1.0)
        B.SonA(Ch.T, "s_pl_se_groundhit2.wav", 90, 100, 0.8)
        B.SonA(Ch.T, "s_boss_ironballhitl.wav", 88, 92, 0.8)
        timer.Simple(0.04, function() B.SonA(Ch.T, "s_boss_rockcrackdeep_00.wav", 88, 100, 0.85) end)
        timer.Simple(0.06, function() B.SonA(Ch.T, "s_pl_se_firehit.wav", 85, 104, 0.45) end)
        timer.Simple(0.12, function() B.SonA(Ch.T, "s_pl_se_break_rock_01.wav", 82, 98, 0.6) end)
        timer.Simple(0.18, function() if IsValid(e) then B.SonA(Ch.E, "s_ironball.wav", 80, 88, 0.5) end end)   -- elle roule
        -- ecrasees (sous la boule) puis renversees (onde de choc, au sol, a vue de l'impact)
        Sous(e, p, Ch.E)
        for _, ent in ipairs(ents.FindInSphere(Ch.T, R_ONDE + 60)) do
            if ent ~= p and not e.Deja[ent] and B.PeutToucher(p, ent) and Vivant(ent) then
                local q = ent:GetPos()
                local h = Vector(q.x - Ch.T.x, q.y - Ch.T.y, 0):Length()
                if h <= R + 26 and q.z <= Ch.T.z + R and q.z >= Ch.T.z - 60 then
                    Toucher(e, p, ent, "ecrase", Ch.E)
                elseif h <= R_ONDE and abs(q.z - Ch.T.z) <= 110 then
                    local vu = util.TraceLine({ start = Ch.T + Z * 30, endpos = ent:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY })
                    if not vu.Hit then Toucher(e, p, ent, "onde", Ch.T) end
                end
            end
        end
    end

    function Bb.Penser(e, t)
        local p = e:GetLanceur()
        if t >= T_CHUTE and not e.Ch then
            if IsValid(p) and p:Alive() then
                Chute(e, p)
            else
                e.Ch = { mort = true }
                net.Start("ArkBukijutsu_B_Annule")
                net.WriteEntity(e)
                net.WriteFloat(CurTime())
                B.Diffuser(e)
            end
            return
        end
        local Ch = e.Ch
        if not Ch or Ch.mort then return end
        local now = CurTime()
        if not e.Im then
            local s = (now - Ch.t0) / Ch.D
            if s < 1 and IsValid(p) and p:Alive() then SuivreVisee(e, p, Ch, now) end     -- 12/12 : la boule suit le viseur
            Sous(e, p, PosChute(Ch, s))
            if s >= 1 then Impact(e, p) end
            return
        end
        local Im = e.Im
        local a = now - Im.t0
        if a <= D_ROULE then
            Sous(e, p, (PosRoule(Im, a / D_ROULE)))
        elseif a >= T_DISPARAIT and not e.Fini then
            e.Fini = true
            B.SonA(Im.F, "s_change.wav", 82, 86, 0.7)
        end
    end
    return
end

-- ======================================================================================== CLIENT
-- V2 : fumee, poussiere et impact refaits avec les planches d'origine du jeu (1efc_smk19 / 1efc_smk18 : fumee cel 8 x 8 jouee
-- image par image, 1efc_rock00 fissures, 1efc_stn03 sol casse, 2efb_skt05 eclats, 1efc_shock07 gerbes, 1efc_shock12 etoiles,
-- 1efc_light01 eclair) au lieu des blocs blancs de la V1 ; spirale deroulee comme le masque du jeu ; 5 fils courbes.
local M_TR = Material("ark_bukijutsu/fx/bk_trainee")
local M_FUMEE = Material("ark_bukijutsu/fx/bk_b_fumee")
local M_FUMEE2 = Material("ark_bukijutsu/fx/bk_b_fumee2")
local M_ANNEAU = Material("ark_bukijutsu/fx/bk_b_anneau")
local M_TRAITS = Material("ark_bukijutsu/fx/bk_b_traits")
local M_FISSURES = Material("ark_bukijutsu/fx/bk_b_fissures")
local M_CRATERE = Material("ark_bukijutsu/fx/bk_b_cratere")
local M_ROC = Material("ark_bukijutsu/fx/bk_b_roc")
local M_JETS = Material("ark_bukijutsu/fx/bk_b_jets")
local M_ECLAIR = Material("ark_bukijutsu/fx/bk_b_eclair")
local M_ETOILE = Material("ark_bukijutsu/fx/bk_b_etoile")
-- 10/12/2026, OPTIMISE : meme image ; modeles rendus et repris d'un lancer a l'autre, prets des l'entree en jeu
local DS = B.DES
if jit and jit.off then jit.off(true, true) end
local Vu, Axes, Emettre, Coins, Sprite, Fumee, Disque, Couronne, Pof, H_ = DS.Vu, DS.Axes, DS.Emettre, DS.Coins, DS.Sprite, DS.Fumee, DS.Disque, DS.Couronne, DS.Pof, DS.H
local Eclair
local IMPACTS = {}                    -- impacts recents (eclair d'ecran, secousse de la camera du banc)

net.Receive("ArkBukijutsu_B_Chute", function()
    local e = net.ReadEntity()
    local t0, S, T, D = net.ReadFloat(), net.ReadVector(), net.ReadVector(), net.ReadFloat()
    if not IsValid(e) then return end
    e.Ch = { t0 = t0, S = S, T = T, E = T + Z * (R * ENFONCE), D = D }
end)
net.Receive("ArkBukijutsu_B_Vise", function()                             -- 12/12 : point d'impact suivi par le serveur
    local e = net.ReadEntity()
    local T = net.ReadVector()
    if IsValid(e) and e.Ch then e.Ch.Tc = T end
end)
-- le point dessine rejoint le dernier point recu (lissage exponentiel), la boule tombe donc la ou tombent les degats
local function SuivreCible(Ch, now)
    local C = Ch.Tc
    if not C then return end
    local dt = math.Clamp(now - (Ch.tl or now), 0, 0.1)
    Ch.tl = now
    local T = Ch.T
    local dx, dy, dz = C.x - T.x, C.y - T.y, C.z - T.z
    if dx * dx + dy * dy + dz * dz <= 1 then
        if T ~= C then Ch.T, Ch.E = C, C + Z * (R * ENFONCE) end
        return
    end
    local k = 1 - math.exp(-dt * LISSE_CLIENT)
    local N = Vector(T.x + dx * k, T.y + dy * k, T.z + dz * k)
    Ch.T, Ch.E = N, N + Z * (R * ENFONCE)
end
Bb.SuivreCible = SuivreCible
net.Receive("ArkBukijutsu_B_Impact", function()
    local e = net.ReadEntity()
    local t0, E, F = net.ReadFloat(), net.ReadVector(), net.ReadVector()
    if not IsValid(e) then return end
    e.Im = { t0 = t0, E = E, F = F, T = E - Z * (R * ENFONCE) }          -- 12/12 : point final du serveur (le suivi a pu bouger Ch.T)
    IMPACTS[#IMPACTS + 1] = { t0 = t0, pos = e.Im.T }
    hook.Add("RenderScreenspaceEffects", "ArkBukijutsu_B_Eclair", Eclair)
end)
net.Receive("ArkBukijutsu_B_Annule", function()
    local e = net.ReadEntity()
    local t0 = net.ReadFloat()
    if not IsValid(e) then return end
    e.Annule = t0
end)

-- secousse (V2) : pour les joueurs, util.ScreenShake du serveur ; cette fonction donne la meme secousse a une camera scriptee (banc)
function Bb.Secousse(o)
    local now = CurTime()
    local dp, da = Vector(0, 0, 0), Angle(0, 0, 0)
    for _, I in ipairs(IMPACTS) do
        local a = now - I.t0
        if a >= 0 and a < 1.1 then
            local k = (1 - a / 1.1) ^ 2 * math.Clamp(1 - o:Distance(I.pos) / 1800, 0, 1) * 14
            dp = dp + Vector(sin(a * 83), cos(a * 71), sin(a * 97 + 1)) * k * 0.5
            da = da + Angle(sin(a * 67) * k * 0.22, cos(a * 59) * k * 0.18, sin(a * 79) * k * 0.3)
        end
    end
    return dp, da
end
-- eclair blanc a l'ecran pour les joueurs proches (0,2 s)
function Eclair()
    local now = CurTime()
    if #IMPACTS == 0 then hook.Remove("RenderScreenspaceEffects", "ArkBukijutsu_B_Eclair") return end
    local al = 0
    for i = #IMPACTS, 1, -1 do
        local I = IMPACTS[i]
        local a = now - I.t0
        if a > 3 then
            table.remove(IMPACTS, i)
        elseif a >= 0 and a < 0.2 then
            al = max(al, 150 * (1 - a / 0.2) * math.Clamp(1 - EyePos():Distance(I.pos) / 1400, 0, 1))
        end
    end
    if al > 1 then
        cam.Start2D()
        surface.SetDrawColor(255, 252, 240, al)
        surface.DrawRect(0, 0, ScrW(), ScrH())
        cam.End2D()
    end
end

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
local function Main(lan, nom)
    local corps = Corps(lan)
    local b = corps:LookupBone(nom or "ValveBiped.Bip01_R_Hand")
    local m = b and corps:GetBoneMatrix(b)
    return m and m:GetTranslation() or (lan:GetPos() + Z * Z_MAIN)
end

local function Interp(Tb, f)
    local n = #Tb
    local fi = floor(f)
    local a = Tb[math.Clamp(fi + 1, 1, n)]
    local b = Tb[math.Clamp(fi + 2, 1, n)]
    return a + (b - a) * (f - fi)
end

-- rouleau 2teneff1_scr1 dans la main droite (methode du D : le MDL suit l'anim du jeu, cale sur la main du corps affiche)
local function NouveauRouleau()
    local r = ClientsideModel(B.MODELE_ROULEAU_B, RENDERGROUP_OPAQUE)
    if not IsValid(r) then return end
    r:SetNoDraw(true)
    r.seq = r:LookupSequence("spl")
    r:ResetSequence(r.seq)
    r:SetPlaybackRate(0)
    for k, nom in ipairs(r:GetMaterials() or {}) do                  -- rouleau ferme dans le jeu (os du papier a l'echelle 0,45)
        if string.find(nom, "papier", 1, true) or string.find(nom, "_dos", 1, true) then r:SetSubMaterial(k - 1, "ark_bukijutsu/fx/bk_invisible") end
    end
    r.os = {}
    for nom in pairs(B.DONNEES_B.ECH) do r.os[nom] = r:LookupBone(nom) end
    return r
end
local V_ECH = Vector(1, 1, 1)
local function DessinerRouleau(e, t, lan)
    local H = Main(lan)
    if not Vu(H.x, H.y, H.z, 200) then return end
    if not IsValid(e.RouleauB) then e.RouleauB = DS.Prendre("RouleauB", NouveauRouleau) end
    local r = e.RouleauB
    if not IsValid(r) then return end
    local DON = B.DONNEES_B
    local fl = math.Clamp(t * FPS, 0, DON.img1 - DON.img0)
    local ay = Angle(0, lan:EyeAngles().y, 0)
    local Mn = Interp(DON.MAIN, fl)
    r:SetPos(H - ay:Forward() * Mn.x + ay:Right() * Mn.y - Z * Mn.z)
    r:SetAngles(ay)
    if r:GetSequence() ~= r.seq then r:ResetSequence(r.seq) end
    r:SetCycle((DON.img0 + fl) / (DON.images_rouleau - 1))
    local fi = math.Clamp(floor(fl + 0.5) + 1, 1, DON.img1 - DON.img0 + 1)
    for nom, k in pairs(DON.ECH) do
        local b = r.os[nom]
        if b then local v = k[fi] V_ECH:SetUnpacked(v, v, v) r:ManipulateBoneScale(b, V_ECH) end
    end
    r:InvalidateBoneCache()
    r:SetupBones()
    Lumiere(true)
    r:DrawModel()
    Lumiere(false)
end

local function NouveauMdl(chemin)
    local m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    if chemin == B.MODELE_BOULE_B then
        for i, nom in ipairs(m:GetMaterials()) do                     -- V4 : armes v3 (materiaux materials/ark_bukijutsu/v3)
            if not string.find(nom, "contour", 1, true) then
                local v = "ark_bukijutsu/v3/" .. string.GetFileFromFilename(nom)
                if not Material(v):IsError() then m:SetSubMaterial(i - 1, v) end
            end
        end
    else
        m.Sceau = {}
        for k, nom in ipairs(m:GetMaterials() or {}) do if string.find(nom, "spirale", 1, true) and not string.find(nom, "contour", 1, true) then m.Sceau[k - 1] = true end end
    end
    return m
end
local function Mdl(e, cle, chemin)
    if not IsValid(e[cle]) then e[cle] = DS.Prendre(cle, function() return NouveauMdl(chemin) end) end
    return e[cle]
end

-- spirale 2ten_skt01 (V2, mesures du jeu) : fixe au-dessus de la main levee (98 cm au-dessus, 72 cm en arriere, inclinee de 20 deg),
-- echelle 0,71 ; deroulee du bas vers le haut (images 28-50, masque du 2e calque du jeu -> plan de coupe qui monte) ; images 48-52 :
-- elle s'ouvre d'un coup (XY x 3,7 puis x 4,7 ; Z x 1,4 puis x 1,6) et disparait. Le defilement du papier a kanji n'est pas porte.
local Z0_SP, Z1_SP = -30.93, 294.02                -- b_spirale.mdl : hauteur du maillage a l'echelle 1
local M_PAPIER = Material("ark_bukijutsu/ark_bk_b_spirale")
local MT1, MT2 = Matrix(), Matrix()
local function DessinerSpirale(e, t, lan)
    local f = t * FPS + IMG0
    if f < 28 or f >= 52 then return end
    if not e.SpPos or f < 48 then                                      -- suit la main levee, figee quand elle s'ouvre
        local y = Angle(0, lan:EyeAngles().y, 0)
        e.SpPos = Main(lan) + Z * SPIRALE_HAUT - y:Forward() * SPIRALE_ARR
        e.SpAng = Angle(-12, y.y, 0)                                   -- bkb4 : penchee de 12 deg vers l'arriere (jeu : 20)
    end
    local kxy, kz = 1, 1
    if f >= 48 then
        local x = math.Clamp((f - 48) / 2, 0, 1)
        kxy, kz = 1 + 2.74 * x, 1 + 0.42 * x
        if f >= 50 then
            local x2 = math.Clamp((f - 50) / 2, 0, 1)
            kxy, kz = 3.74 + 0.96 * x2, 1.42 + 0.14 * x2
        end
    end
    if not Vu(e.SpPos.x, e.SpPos.y, e.SpPos.z + 100 * kz, 190 * kxy + 170 * kz) then return end
    local m = Mdl(e, "SpiraleB", B.MODELE_SPIRALE_B)
    if not IsValid(m) then return end
    m:SetModelScale(SPIRALE_ECH, 0)
    MT1:SetUnpacked(kxy, 0, 0, 0, 0, kxy, 0, 0, 0, 0, kz, 0, 0, 0, 0, 1)
    m:EnableMatrix("RenderMultiply", MT1)
    m:SetPos(e.SpPos)
    m:SetAngles(e.SpAng)
    m:SetupBones()
    local mt2 = MT2                                                    -- V0_LocY du jeu : 0 -> 40 des images 27 a 50
    mt2:SetUnpacked(1, 0, 0, 0, 0, 1, 0, -math.Clamp((f - 27) * 1.82, 0, 40), 0, 0, 1, 0, 0, 0, 0, 1)
    M_PAPIER:SetMatrix("$basetexturetransform", mt2)
    local p = math.Clamp((f - 28) / 22, 0, 1)
    local up = e.SpAng:Up()
    local hz = (Z0_SP + (Z1_SP - Z0_SP) * p) * SPIRALE_ECH * kz
    local n = -up
    local ancien = render.EnableClipping(true)
    render.PushCustomClipPlane(n, n:Dot(e.SpPos + up * (hz + 2)))
    Lumiere(true)
    m:DrawModel()
    Lumiere(false)
    local A3 = B.SORTS.a                                               -- 02/12 : le sceau de la spirale s'active (la boule en sort)
    if A3 and A3.Sceau then
        A3.Sceau(m, m.Sceau, "skt03", A3.SceauK(f / FPS, 30 / FPS, 49 / FPS), t, (f - 30) / FPS, mt2)
    end
    render.PopCustomClipPlane()
    render.EnableClipping(ancien)
end

-- 10/12/2026, OPTIMISE : fumees, poussiere, anneaux et impact en nombres (cl_dessin.lua) : memes triangles, rien hors du champ
local V1, V2 = Vector(0, 0, 0), Vector(0, 0, 0)
local BLANC, BLANC2, FILC = Color(255, 255, 255, 230), Color(255, 255, 255, 200), Color(236, 242, 255, 225)

-- arcs blancs qui tournent autour d'une fumee (traits courbes du jeu, J07 10,7 s et 14,1 s) : x = 0..1
local function Arcs(cx, cy, cz, x, rayon, g, n)
    if x < 0 or x >= 1 or not Vu(cx, cy, cz, rayon * 1.5 + 8) then return end
    render.SetMaterial(M_TR)
    BLANC.a = 230 * min(1, (1 - x) * 2.5) * min(1, x * 8)
    for k = 1, n do
        local ax, ay, az = H_(k, g) - 0.5, H_(k + 3, g) - 0.5, 0.35 + H_(k + 6, g)
        local l = 1 / sqrt(ax * ax + ay * ay + az * az)
        ax, ay, az = ax * l, ay * l, az * l
        local ex, ey, ez = ay * 0.1 - az * 0.7, az * 0.3 - ax * 0.1, ax * 0.7 - ay * 0.3       -- axe x (0,3 0,7 0,1)
        l = 1 / sqrt(ex * ex + ey * ey + ez * ez)
        ex, ey, ez = ex * l, ey * l, ez * l
        local fx, fy, fz = ay * ez - az * ey, az * ex - ax * ez, ax * ey - ay * ex
        local a0 = H_(k + 9, g) * 6 + x * (2.2 + H_(k + 12, g))
        local r = rayon * (0.85 + 0.4 * H_(k + 15, g)) * (0.8 + 0.35 * x)
        render.StartBeam(12)
        for i = 0, 11 do
            local a = a0 - i / 11 * 1.9
            local c, s = cos(a) * r, sin(a) * r
            V1:SetUnpacked(cx + ex * c + fx * s, cy + ey * c + fy * s, cz + ez * c + fz * s)
            render.AddBeam(V1, 7 * (1 - i / 14), i / 11, BLANC)
        end
        render.EndBeam()
    end
end
-- pointes blanches en etoile (1efc_smk07, comme le pof du D sans sa bouffee)
local M_POINTE = Material("ark_bukijutsu/fx/bk_pointe")
local function Pointes(cx, cy, cz, x, R0, g)
    if x < 0 or x >= 1 or not Vu(cx, cy, cz, R0 * 2) then return end
    local dx, dy, hx, hy, hz = Axes(cx, cy, cz)
    local s = x < 0.26 and (x / 0.26) or (1 - (x - 0.26) / 0.74)
    s = s ^ 0.6
    local al = 255 * min(1, (1 - x) * 2.5)
    for k = 1, 9 do
        local a = (k - 1) / 9 * 2 * pi + (H_(k, g) - 0.5) * 0.55
        local ca, sa = cos(a), sin(a)
        local ex, ey, ez = dx * ca + hx * sa, dy * ca + hy * sa, hz * sa
        local L = R0 * (0.85 + 0.5 * H_(k + 10, g)) * s
        local W = L * 0.45
        local tx, ty, tz = (hx * ca - dx * sa) * W, (hy * ca - dy * sa) * W, hz * ca * W
        local bx, by, bz = cx + ex * R0 * 0.3, cy + ey * R0 * 0.3, cz + ez * R0 * 0.3
        local px, py, pz = bx + ex * L, by + ey * L, bz + ez * L
        Coins(px - tx, py - ty, pz - tz, px + tx, py + ty, pz + tz, bx + tx, by + ty, bz + tz, bx - tx, by - ty, bz - tz, 0, 0, 1, 1, 255, 255, 255, al)
    end
    Emettre(M_POINTE)
end

-- IMPACT (V2, « plus de violence ») : eclair, etoiles et gerbes qui jaillissent du sol, cratere de sol casse + fissures (qui
-- s'effacent), eclats de roche projetes (qui disparaissent en l'air), 2 ondes au sol, traits, poussiere cel du jeu (basse, pour
-- ne pas cacher les victimes). Rien ne reste au sol apres 2,4 s.
local function Impact(e, a, cam, g)
    local Im = e.Im
    if a < 0 or a > 2.6 then return end
    local x0, y0, z0 = Im.T.x, Im.T.y, Im.T.z + 2
    if not Vu(x0, y0, z0 + 60, 700) then return end
    local ex, ey, ez = Im.E.x, Im.E.y, Im.E.z
    -- 1. cratere (sol casse) et fissures : s'ouvrent en 0,06 s, tiennent, s'effacent de 1,5 a 2,4 s
    local ouv = min(1, a / 0.06)
    local fond = a < 1.5 and 1 or max(0, 1 - (a - 1.5) / 0.9)
    if fond > 0 then
        Disque(x0, y0, z0 + 0.5, R * 2.6 * (0.7 + 0.3 * ouv), H_(3, g) * 6, 235 * fond, 70, 55, 45)
        Emettre(M_FISSURES)
        Disque(x0, y0, z0 + 1, R * 1.35 * (0.6 + 0.4 * ouv), H_(5, g) * 6, 255 * fond, 120, 110, 100)
        Emettre(M_CRATERE)
    end
    -- 2. ondes au sol
    if a < 0.32 then
        local x = a / 0.32
        local r = R * 0.8 + (R_ONDE * 1.2 - R * 0.8) * (1 - (1 - x) ^ 2.6)
        Couronne(M_ANNEAU, x0, y0, z0 + 2, r, 0, r - 45 - 50 * x, 0, 40, 0, 1, 255, 255, 255, 255 * (1 - x) ^ 1.1)
    end
    if a > 0.04 and a < 0.8 then
        local x = (a - 0.04) / 0.76
        local r = R * 0.9 + (R_ONDE * 1.45 - R * 0.9) * (1 - (1 - x) ^ 2)
        Couronne(M_ANNEAU, x0, y0, z0 + 3, r, 0, r - 22, 0, 40, 0, 1, 230, 220, 200, 170 * (1 - x))
    end
    -- 3. gerbes de traits qui jaillissent du sol tout autour de la boule (1efc_shock07)
    if a < 0.42 then
        local x = a / 0.42
        local r = R * (1.0 + 0.5 * x)
        Couronne(M_JETS, x0, y0, z0, r * 1.25, R * 1.5 * min(1, x * 3.5), r, 0, 24, H_(7, g) * 6, 2, 255, 255, 255, 220 * (1 - x) ^ 1.4)
    end
    -- 4. etoiles d'impact (1efc_shock12, 4 images) debout au sol, tout autour
    if a < 0.24 then
        local v0 = min(3, floor(a / 0.24 * 4)) * 0.25
        local camx, camy = cam.x, cam.y
        local W, H = R * 0.5, R * 0.55
        for k = 1, 5 do
            local ang = (k + H_(k + 21, g) * 0.7) / 5 * 2 * pi
            local x, y = x0 + cos(ang) * R * 1.05, y0 + sin(ang) * R * 1.05
            local dx, dy = y - camy, camx - x
            local l = W / max(1e-6, sqrt(dx * dx + dy * dy))
            dx, dy = dx * l, dy * l
            Coins(x - dx, y - dy, z0 + H * 2, x + dx, y + dy, z0 + H * 2, x + dx, y + dy, z0, x - dx, y - dy, z0, 0, v0, 0.5, v0 + 0.25, 236, 226, 205, 235)
        end
        Emettre(M_ETOILE)
    end
    -- 5. eclats de roche (2efb_skt05) projetes, qui s'effacent en l'air (pas de retombee)
    if a < 0.9 then
        for k = 1, 18 do
            local vz = 300 + 280 * H_(k + 47, g)
            local vie = (2 * vz / 1000) * 0.9
            local dz = 8 + vz * a - 500 * a * a
            if a < vie and dz > 2 then
                local ang = (k + H_(k + 41, g)) / 18 * 2 * pi
                local r = R * 0.85 + (170 + 260 * H_(k + 43, g)) * a
                Sprite(x0 + cos(ang) * r, y0 + sin(ang) * r, z0 + dz, 7 + 11 * H_(k + 53, g), a * (6 + 8 * H_(k + 59, g)), 0, 0, 1, 1, 150, 138, 122, 255 * min(1, (vie - a) / 0.2))
            end
        end
        Emettre(M_ROC)
    end
    -- 6. traits de poussiere qui filent au ras du sol (1efc_smk04)
    if a < 0.6 then
        local x = a / 0.6
        for k = 1, 16 do
            local ang = (k + H_(k, g) * 0.6) / 16 * 2 * pi
            local dx, dy = cos(ang), sin(ang)
            local r0 = R * 0.9 + (R_ONDE * 1.05) * (1 - (1 - x) ^ 2) * (0.75 + 0.4 * H_(k + 5, g))
            local r1 = r0 + (130 + 90 * H_(k + 9, g)) * (1 - x * 0.5)
            local W = 12 + 10 * H_(k + 13, g)
            local v0 = (k % 8) / 8
            local px, py, qx, qy, z = x0 + dx * r0, y0 + dy * r0, x0 + dx * r1, y0 + dy * r1, z0 + 5 + 8 * H_(k + 17, g)
            local tx, ty = -dy * W, dx * W
            Coins(px - tx, py - ty, z, px + tx, py + ty, z, qx + tx, qy + ty, z, qx - tx, qy - ty, z, 1, v0, 0, v0 + 0.125, 225, 214, 196, 230 * (1 - x))
        end
        Emettre(M_TRAITS)
    end
    -- 7. poussiere cel du jeu (1efc_smk18, teinte terre) : couronne basse qui s'etale, puis se defait en lambeaux
    if a < 1.2 then
        for k = 1, 14 do
            local x = (a - 0.02 * (k % 3)) / 1.15
            if x >= 0 and x < 1 then
                local ang = (k + H_(k + 30, g) * 0.8) / 14 * 2 * pi
                local r = R * 0.95 + (R_ONDE * 0.8 - R * 0.95) * (1 - (1 - x) ^ 2.2) * (0.8 + 0.3 * H_(k + 40, g))
                Fumee(x0 + cos(ang) * r, y0 + sin(ang) * r, z0 + 18 + 30 * x, x, 40 + 46 * x + 12 * H_(k + 50, g), H_(k + 60, g) * 6, true, 214, 198, 170, 215)
            end
        end
        Emettre(M_FUMEE2)
    end
    -- 8. fumee grise au pied de la boule (1efc_smk19)
    if a < 1.6 then
        for k = 1, 8 do
            local x = (a - 0.03 * k) / 1.3
            if x >= 0 and x < 1 then
                local ang = (k + H_(k + 70, g)) / 8 * 2 * pi
                local r = R * (0.95 + 0.45 * x)
                Fumee(ex + cos(ang) * r, ey + sin(ang) * r, ez - R * 0.45 + 40 * x + 15 * H_(k + 80, g), x, 50 + 40 * x, H_(k + 90, g) * 6, false, 222, 206, 180, 225)
            end
        end
        Emettre(M_FUMEE)
    end
    -- traits blancs courbes autour de l'impact (jeu J07 13,4 s)
    Arcs(ex, ey, ez, a / 0.55, R * 1.5, g + 31, 5)
    -- 9. eclair (1efc_light01, additif)
    if a < 0.16 then
        local x = a / 0.16
        local al = 255 * (1 - x)
        Sprite(x0, y0, z0 + R * 0.45, R * (2.2 + 2.5 * x), 0.3, 0, 0, 1, 1, al, al, al, 255)
        Emettre(M_ECLAIR)
    end
end

-- trainees de vitesse derriere la boule qui tombe
local function Traines(c, v, g)
    local L = v:Length()
    if L < 50 or not Vu(c.x, c.y, c.z, R + 420) then return end
    local dx, dy, dz = v.x / L, v.y / L, v.z / L
    local ax, ay = dy, -dx                                                    -- sens du vol x haut
    local l = ax * ax + ay * ay
    if l < 1e-4 then ax, ay = 1, 0 else l = 1 / sqrt(l) ax, ay = ax * l, ay * l end
    local bx, by, bz = -dz * ay, dz * ax, dx * ay - dy * ax
    render.SetMaterial(M_TR)
    local lo = min(320, L * 0.25)
    for k = 1, 8 do
        local ang = k / 8 * 2 * pi + H_(k, g)
        local q = R * (0.6 + 0.3 * H_(k + 3, g))
        local ca, sa = cos(ang) * q, sin(ang) * q
        local x, y, z = c.x + ax * ca + bx * sa, c.y + ay * ca + by * sa, c.z + bz * sa
        local m = lo * (0.7 + 0.5 * H_(k + 7, g))
        V1:SetUnpacked(x, y, z)
        V2:SetUnpacked(x - dx * m, y - dy * m, z - dz * m)
        render.DrawBeam(V1, V2, 4 + 4 * H_(k + 11, g), 0, 1, BLANC2)
    end
end

-- boule : echelle (s), etirement dans le sens du vol (k, jeu : 13 x 17-22) ou ecrasement a l'impact (kz)
local MT_B = Matrix()
local function DessinerBoule(e, pos, ang, s, k, kz)
    if s <= 0.005 or not Vu(pos.x, pos.y, pos.z, R * 2.2 + 20) then return end
    local m = Mdl(e, "BouleB", B.MODELE_BOULE_B)
    if not IsValid(m) then return end
    k = k or 1
    m:SetModelScale(ECH_BOULE * s, 0)
    MT_B:SetUnpacked(k, 0, 0, 0, 0, 1 / sqrt(k) * (kz and 1.06 or 1), 0, 0, 0, 0, (kz or 1) / sqrt(k), 0, 0, 0, 0, 1)
    m:EnableMatrix("RenderMultiply", MT_B)
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetupBones()
    Lumiere(true)
    m:DrawModel()
    Lumiere(false)
end

-- fils (2efb_skt02, 5 fils, image 67 jusqu'a l'impact) : des mains a la boule, courbes qui fouettent puis se tendent quand elle tombe
local function Fils(lan, c, g, t, tendu)
    local hr, hl = Main(lan), Main(lan, "ValveBiped.Bip01_L_Hand")
    local cx, cy, cz = c.x, c.y, c.z
    render.SetColorMaterial()
    for k = 1, 5 do
        local h = (k % 2 == 0) and hl or hr
        local hx, hy, hz = h.x, h.y, h.z
        local ang = (k / 5) * 2 * pi + H_(k, g)
        local qx, qy, qz = cx + cos(ang) * 0.55 * R, cy + sin(ang) * 0.55 * R, cz - 0.75 * R
        local dx, dy, dz = qx - hx, qy - hy, qz - hz
        local L = sqrt(dx * dx + dy * dy + dz * dz)
        if Vu(hx + dx * 0.5, hy + dy * 0.5, hz + dz * 0.5, L * 0.75 + 5) then
            local lx, ly = dy, -dx
            local l = lx * lx + ly * ly
            if l < 1e-4 then lx, ly = 1, 0 else l = 1 / sqrt(l) lx, ly = lx * l, ly * l end
            local amp = L * (0.10 + 0.08 * H_(k + 5, g)) * (1 - 0.75 * tendu) * sin(t * (5 + k) + k * 1.7)
            local mx, my, mz = hx + dx * 0.5 + lx * amp, hy + dy * 0.5 + ly * amp, hz + dz * 0.5 - L * 0.06 * (1 - tendu)
            render.StartBeam(11)
            for i = 0, 10 do
                local u = i / 10
                local a, b, d = (1 - u) * (1 - u), 2 * u * (1 - u), u * u
                V1:SetUnpacked(hx * a + mx * b + qx * d, hy * a + my * b + qy * d, hz * a + mz * b + qz * d)
                render.AddBeam(V1, 0.6, u, FILC)
            end
            render.EndBeam()
        end
    end
end

local LOIN = 15000
function Bb.Dessiner(e, t, cam)
    local lan = e:GetLanceur()
    local g = e:GetGraine() or 1
    local now = CurTime()
    if not IsValid(lan) then return end
    e.Dep = e.Dep or e:GetDepart()
    if e.Dep:DistToSqr(cam) > LOIN * LOIN then return end
    DS.Camera(cam)
    -- 1. rouleau dans la main (tire puis leve ; quitte la main a l'image 48)
    if t >= 0 and t < T_ROULEAU_FIN then DessinerRouleau(e, t, lan) end
    if t >= 0.02 and t < 0.45 then local h = Main(lan) Pof(h.x, h.y, h.z, t - 0.02, 10, g) end
    -- 2. spirale
    DessinerSpirale(e, t, lan)
    -- 3. boule : jaillit au milieu de la spirale dans une grosse fumee, monte au-dessus de la main, part en avant, plonge, roule
    local yaw = lan:EyeAngles().y
    local DON = B.DONNEES_B
    local Ch, Im = e.Ch, e.Im
    local fe = t * FPS + IMG0
    if fe >= 42 and not e.Annule then
        -- V3 : elle sort de la bouche du rouleau leve (images 42-46 : petite, poussee dehors), puis grossit comme le factice du jeu
        local s = math.Clamp(Interp(DON.BOULE_ECH, max(0, fe - 44)) / 13.08, 0, 1.2)
        if fe < 47.5 then s = max(s, 0.07 + 0.06 * (fe - 42) / 5.5) end
        local pos, ang, k, kz = nil, Angle(0, yaw + t * 25, 0), 1, nil
        if Im then
            local a = now - Im.t0
            local p, u = PosRoule(Im, a / D_ROULE)
            pos = p
            local dir = Im.F - Im.E
            local L = dir:Length()
            local axe = L > 1 and Z:Cross(dir / L) or Vector(0, 1, 0)
            ang = Angle(0, yaw, 0)
            ang:RotateAroundAxis(axe, math.deg(L * u / R) + 30)
            if a < 0.14 then kz = 1 - 0.16 * sin(a / 0.14 * pi) end        -- ecrasement a l'impact
            if a > T_DISPARAIT then s = s * max(0, 1 - (a - T_DISPARAIT) / 0.14) end
        elseif Ch then
            SuivreCible(Ch, now)                                            -- 12/12 : la boule suit le point vise
            local sc = (now - Ch.t0) / Ch.D
            pos = PosChute(Ch, sc)
            local pv = PosChute(Ch, sc + 0.02)
            local v = (pv - pos) / (0.02 * Ch.D)
            Traines(pos, v, g)
            if v:LengthSqr() > 100 then ang = v:Angle() end
            k = 1 + 0.6 * math.Clamp(v:Length() / 1600, 0, 1)                -- etiree dans le sens du vol (jeu)
        else
            -- V3 : sort de la bouche du rouleau (main levee) et monte a travers la spirale jusqu'a sa place (images 42-56)
            local x = math.Clamp((fe - 42) / 14, 0, 1)
            local depart = Main(lan) + Z * 12
            local but = Flotte(lan) + Z * (3 * sin(t * 5))
            depart = depart + Z * (R * s * 0.9)                             -- en sortant, le bas de la boule est a la bouche du rouleau
            pos = depart + (but - depart) * (x * x * (3 - 2 * x))           -- bkb6 : sortie lente puis montee (lisible), arrivee douce
        end
        DessinerBoule(e, pos, ang, s, k, kz)
        if fe >= 67 and (not Im or now - Im.t0 < 0.03) then Fils(lan, pos, g, t, Ch and min(1, (now - Ch.t0) / 0.3) or 0) end
        -- grosse fumee quand elle jaillit (pof du jeu + fumee cel 1efc_smk19 autour)
        if fe >= 42 and fe < 46 then local h = Main(lan) Pof(h.x, h.y, h.z + 14, (fe - 42) / FPS, 16, g + 5) end   -- la bouche du rouleau
        if fe >= 49 and fe < 74 then                                      -- la spirale s'ouvre autour d'elle : fumee AUTOUR (pas devant)
            local a = (fe - 49) / FPS
            local c = Flotte(lan)
            local cx, cy, cz = c.x, c.y, c.z
            Pointes(cx, cy, cz, a / 0.35, R * 1.5, g + 7)
            if Vu(cx, cy, cz, R * 3) then
                local dx, dy, hx, hy, hz, fx, fy, fz = Axes(cx, cy, cz)         -- bkb7 : couronne dans le plan de l'ecran, un peu derriere
                for j = 1, 12 do
                    local x = (a - 0.012 * j) / 0.7
                    if x >= 0 and x < 1 then
                        local ang2 = (j + H_(j + 100, g) * 0.6) / 12 * 2 * pi
                        local q = R * (1.15 + 0.45 * x)
                        local ca, sa, f6 = cos(ang2) * q, sin(ang2) * q, R * 0.6
                        Fumee(cx + dx * ca + hx * sa + fx * f6, cy + dy * ca + hy * sa + fy * f6, cz + hz * sa + fz * f6, x, R * (0.4 + 0.2 * x), H_(j + 120, g) * 6, false, 222, 220, 238, 255)
                    end
                end
                Emettre(M_FUMEE)
            end
            Arcs(cx, cy, cz, a / 0.8, R * 1.9, g + 23, 5)
        end
    end
    if e.Annule then local c = Flotte(lan) Pof(c.x, c.y, c.z, now - e.Annule, R * 1.4, g + 13) end
    -- 4. impact ; la boule disparait dans une fumee grise cel (comme le jeu : 1efc_smk19, gris lavande)
    if Im then
        local a = now - Im.t0
        Impact(e, a, cam, g)
        local d = a - T_DISPARAIT + 0.05
        if d >= 0 and d < 1.3 then
            local fx, fy, fz = Im.F.x, Im.F.y, Im.F.z
            Pointes(fx, fy, fz + 20, d / 0.3, R * 1.2, g + 17)
            for j = 1, 12 do
                local x = (d - 0.025 * (j % 4)) / 1.2
                if x >= 0 and x < 1 then
                    local ang2 = (j + H_(j + 130, g)) / 12 * 2 * pi
                    local q = R * (0.45 + 0.6 * x)
                    Fumee(fx + cos(ang2) * q, fy + sin(ang2) * q, fz + (H_(j + 140, g) - 0.35) * 0.9 * q + 25 * x, x, R * (0.5 + 0.25 * x + 0.12 * H_(j + 150, g)), H_(j + 160, g) * 6, false, 218, 216, 236, 255)
                end
            end
            Emettre(M_FUMEE)
            Arcs(fx, fy, fz + 20, d / 0.9, R * 1.6, g + 29, 4)
        end
    end
end

local CLES = { "RouleauB", "SpiraleB", "BouleB" }
function Bb.Retirer(e)
    for _, k in ipairs(CLES) do DS.Rendre(k, e[k]) e[k] = nil end
end

DS.Etape(function() DS.Rendre("RouleauB", NouveauRouleau()) end)
DS.Etape(function() local m = NouveauMdl(B.MODELE_SPIRALE_B) if IsValid(m) then m:SetupBones() end DS.Rendre("SpiraleB", m) end)
DS.Etape(function() local m = NouveauMdl(B.MODELE_BOULE_B) if IsValid(m) then m:SetupBones() end DS.Rendre("BouleB", m) end)
DS.Sons({ "s_pl_se_choji_human1.wav", "s_ukemi.wav", "s_pl_se_firehit.wav", "s_ironball.wav" })

