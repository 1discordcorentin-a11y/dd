-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/techniques/tonnerre.lua
-- Raiton : Tonnerre divin - kit Raiton, rang A, PROTOTYPE LOCAL (rien n'est pousse).
-- v14 (11/11/2026, GO de l'user : « pour le Kirin je valide tu peux passez a la Rang A ») : COPIE 1:1 du jeu (
-- Hagoromo 9hgr, N1), plan D:\ss_raiton\_travail\a\PLAN_A_v14.md, donnees D:\ss_raiton\extrait_A\dlc_9hgr\LECTURE_DLC_9HGR.md.
--   - anim du lanceur = 9hgrskl1_s du jeu (baton leve, abattu), reciblee (anims_raiton.py, manifeste D:\ss_raiton\anims\raiton_tonnerre.json) ;
--     pas de mudras (le jeu n'en a pas) ; pas de baton tenu (MANQUANT : arme du perso non portee).
--   - effet = pack 5efb_9hgr1 converti par la chaine Storm (D:\ss_raiton\_travail\a\conv\RAPPORT_CONV.md), pose AUX PIEDS DE LA CIBLE
--     (XML begin00 : SKILL_SHOT_TYPE_ENEMY_FOOT) ; boule a 517 cm au-dessus, eclair a l'image 25 de l'anim (0,83 s).
--   - instants (images de l'anim a 30 i/s) : sons swing_revs + raikiri img 1 ; tir img 10 ; sons awake_fix2 + raikiriHit img 20 ;
--     touches img 24 + 5 k (5 au plus, XML blt00 action 1), hit00 sur chaque victime ; secousse de camera 15 images.
-- ADAPTATIONS : post-process (cl_tonnerre_postfx.lua, un cran sous le Kirin) ; derniere touche = projection + chute (meme reaction que
-- les rangs C/B valides) ; echelle ECH et zone de degats du rang A ; volumes (non lus dans les donnees).
-- *** PROVISOIRE *** : degats, zone, chakra, recharge, niveaux, portee.

local E = ARK_RAITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_storm_hagoromo_tonnerre"
local FX_EFFET, FX_TOUCHE = PCF .. "_effet", PCF .. "_touche"
local SEQ = "arkaia_raiton_tonnerre_lancer"
local IMG = 1 / 30
local T_SONS1 = 1 * IMG        -- swing_revs + raikiri
local T_TIR = 10 * IMG         -- NINJUTSU_BULLET depuis trall -> blt00 aux pieds de la cible
local T_SONS2 = 20 * IMG       -- awake_fix2 + raikiriHit
local T_TOUCHE = 24 * IMG      -- action 1 (image 14 de l'effet)
local T_ECLAIR = 25 * IMG      -- rtn02 apparait (image 15 de l'effet) : post-process
local N_TOUCHES, PAS_TOUCHE = 5, 5 * IMG
local T_FIN = 65 * IMG         -- fin de l'anim du lanceur
local DUREE_EFFET = 82 * IMG    -- v21 (relecteur A21 B5 : tout coupe net a 2,2 s apres le tir ; gerbe v19 de 1,5 s) : 66 -> 82 images, l'effet s'eteint seul. v17 (relecteur A17 : rayons coupes en une image a 2,2 s) : +10 images pour que la gerbe allongee a 1 s (adaptation user) s'eteigne seule. Avant : 56 * IMG  -- l'effet s'arrete a l'image 55 de l'action 2 ; la boule s'eteint a l'image 54 de l'effet
local ECH = 2.0                -- CP1.x (1 = jeu, 0,4985 u/cm) ; v15 : x2, ADAPTATION de l'user (11/11 : « Tout 2 fois plus grand : boule, colonne, gerbe »)
local RECUL, HAUT = 420, 320   -- PROVISOIRE : projection a la derniere touche
local PORTEE = 1800            -- PROVISOIRE (le jeu n'ecrit aucune portee)
local DEVANT = 370             -- repere 1efc_dmy01 du jeu : 742,55 cm devant le lanceur (role non prouve)
local CONE_CIBLE = math.cos(math.rad(20))
local REL = "slayn/arkaia/arkaia_raiton/tonnerre/"
local S_ECL, S_HIT, S_EVEIL, S_SWING = "s_pl_se_raikiri.wav", "s_pl_se_raikirihit.wav", "s_pl_se_awake_fix2.wav", "s_pl_se_swing_revs_00.wav"
local VOL = 0.7                -- volume commun (le jeu donne 1,0 a chaque son ; niveau GMod regle comme les rangs valides)

if SERVER then AddCSLuaFile("ark_raiton/cl_tonnerre_postfx.lua") end
include("ark_raiton/cl_tonnerre_postfx.lua")

-- v14b (banc a14a) : au 1er lancement, le modele d'anims se charge pendant le cast -> lanceur renverse ~0,1 s. Prechargement client.
if CLIENT then
    -- v15 : vraie cause = fondu de transition de sequence du moteur depuis la sequence 0 (pose de repos) du modele d'anims neuf ;
    -- corrige dans le MDL (sequence 0 = image 0 du geste, D:\ss_raiton\outils\compiler_pose0.py). Sonde gardee (sequences connues tot).
    hook.Add("InitPostEntity", "ArkRaitonTonnerrePrechauffe", function()
        timer.Simple(1, function() if E.ProxyInfoSeq then E.ProxyInfoSeq(SEQ) end end)
    end)
end

ARK_RAITON_RANGS = ARK_RAITON_RANGS or {}
ARK_RAITON_RANGS["tonnerre"] = {
    name = "Raiton : Tonnerre divin", kit = "raiton", rank = "A", prereq_grade = "tokubetsu_jonin", max_level = 5, skill_point_cost = 1, category = "Raiton",
    provisoire = true,
    puissance = { degats = 300, zone = 450 },
    levels = {
        [1] = { chakra_cost = 110, cooldown = 60, chakra = 110, recharge = 60, degats = 300 },
        [2] = { chakra_cost = 115, cooldown = 57, chakra = 115, recharge = 57, degats = 320 },
        [3] = { chakra_cost = 120, cooldown = 54, chakra = 120, recharge = 54, degats = 340 },
        [4] = { chakra_cost = 125, cooldown = 51, chakra = 125, recharge = 51, degats = 360 },
        [5] = { chakra_cost = 130, cooldown = 48, chakra = 130, recharge = 48, degats = 380 },
    },
}

local function JouerSon(nom, pos, vol, hauteur)
    local chemin = REL .. nom
    SonNV2("raiton/tonnerre", chemin, pos, 100, hauteur or 100, vol or 1)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- meme chute que les rangs C et B valides (sequences du modele d'anims du C, lues seulement)
local function Reaction(cc, e)
    local P_ = E.PREFIXE
    local seq0, seq1 = "arkaia_raiton_outil_chute", "arkaia_raiton_outil_dxn0"
    local VITE, PHASE, GEL, TENUE = 3.0, 0.75, 0.01, 2.3
    if cc and cc.cfg and tonumber(cc.cfg.chute) then TENUE = cc.cfg.chute - 1.0 end      -- 08/12 : chute reglee au panel (chute_duree)
    E.EtatAnim(e, { seq = seq0, t0 = CurTime() - 0.02, vitesse = VITE, boucle = false, fin = 0.09, fout = 0, haut = false })
    local jeton = (e[P_ .. "_ReacJeton"] or 0) + 1
    e[P_ .. "_ReacJeton"] = jeton
    e[P_ .. "_ReacFin"] = CurTime() + TENUE + 1.0
    E.Immobiliser(e, TENUE + 1.0)
    timer.Simple(PHASE / VITE, function()
        if IsValid(e) and (not e.Alive or e:Alive()) and e[P_ .. "_ReacJeton"] == jeton then
            E.EtatAnim(e, { seq = seq0, t0 = CurTime() - PHASE / GEL, vitesse = GEL, boucle = false, fin = 0, fout = 0, haut = false })
        end
    end)
    timer.Simple(TENUE, function()
        if IsValid(e) and (not e.Alive or e:Alive()) and e[P_ .. "_ReacJeton"] == jeton then
            E.EtatAnim(e, { seq = seq1, t0 = CurTime(), vitesse = 0.5333, boucle = false, fin = 0.35, fout = 0.3, haut = false })
        end
    end)
    timer.Simple(TENUE + 1.0, function()
        if not IsValid(e) then return end
        e[P_ .. "_ReacFin"] = nil
        if e[P_ .. "_ReacJeton"] == jeton then E.EtatAnim(e, nil, 0.3) end
    end)
end

E.Definir("tonnerre", {
    nom = "Raiton : Tonnerre divin",
    pcf = PCF,
    systemes = { FX_EFFET, FX_TOUCHE },
    sons = { S_ECL, S_HIT, S_EVEIL, S_SWING },
    modeles = { "models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_tonnerre.mdl", "models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_outil.mdl" },
    mudras = { "dragon", "coq", "cochon", "tigre", "serpent" },      -- 08/12 (joueurs : « pas de mudras ») : Raiton_08 de la reference, rang A
    gel = false,
    au_sol = true,
    duree_max = 4,
    commun = { chakra = 110, recharge = 60, degats = 300, zone = 450, echelle = 1 },    -- PROVISOIRE
    niveaux = {
        [1] = { degats = 300 }, [2] = { degats = 320, chakra = 115, recharge = 57 }, [3] = { degats = 340, chakra = 120, recharge = 54 },
        [4] = { degats = 360, chakra = 125, recharge = 51 }, [5] = { degats = 380, chakra = 130, recharge = 48 },
    },

    Lancer = function(c)
        local ply = c.ply
        c:Geler(true)
        c:Anim(SEQ, false, 1, { fin = 0.15, fout = 0.3, sans_sons = true })      -- v17 (relecteur A16 : « changement de pose brusque a 0,16 s ») : fondu d'entree 0,05 -> 0,15 s
        c:Apres(T_SONS1, function()
            JouerSon(S_SWING, ply:GetPos(), VOL)
            JouerSon(S_ECL, ply:GetPos(), VOL)
        end)
        c:Apres(T_TIR, function(cc)
            -- cible visee (cone de 20 degres), sinon sol vise, sinon repere du jeu devant le lanceur
            local aim = ply:GetAimVector()
            local oeil = ply:EyePos()
            local meilleure, score = nil, CONE_CIBLE
            for _, e in ipairs(cc:Cibles(oeil, PORTEE)) do
                local s = (e:WorldSpaceCenter() - oeil):GetNormalized():Dot(aim)
                if s > score then meilleure, score = e, s end
            end
            local centre
            if meilleure then
                centre = meilleure:GetPos()
            else
                local tr = util.TraceLine({ start = oeil, endpos = oeil + aim * PORTEE, filter = ply, mask = MASK_SOLID_BRUSHONLY })
                centre = tr.Hit and tr.HitPos or (ply:GetPos() + Angle(0, ply:EyeAngles().y, 0):Forward() * PORTEE)      -- 08/12 : regard dans le vide : au bout de la portee (avant : DEVANT fixe)
            end
            local sol = util.TraceLine({ start = centre + Vector(0, 0, 64), endpos = centre - Vector(0, 0, ply:IsOnGround() and 512 or 4096), mask = MASK_SOLID_BRUSHONLY })      -- 08/12 : lance en l'air, sol cherche plus bas
            if sol.Hit then centre = sol.HitPos end
            local vers = ply:GetPos() - centre
            local ang = Angle(0, Vector(vers.x, vers.y, 0):Angle().y, 0)      -- avant de CP0 = vers le lanceur (comme l'impact du Kirin)
            cc:Fx(FX_EFFET, { pos = centre, ang = ang, cp1 = ECH, duree = DUREE_EFFET, libre = true })
            net.Start("ark_raiton_tonnerre_pfx")
                net.WriteVector(centre)
                net.WriteFloat(T_ECLAIR - T_TIR)
            local rf = RecipientFilter()
            rf:AddPVS(centre)
            rf:AddPVS(ply:GetPos())
            net.Send(rf)
            cc:Apres(T_ECLAIR - T_TIR, function()      -- v16 ADAPTATION (relecteur A15, bloquant : « boum » 0,2 s avant l'eclair) : sons de l'img 20 du jeu cales sur l'eclair (img 25)
                JouerSon(S_HIT, centre, VOL)
            end)
            cc:Apres(T_ECLAIR - T_TIR - 2 * IMG, function()      -- v24e (relecteur A24d : 50 ms de silence avant le boum) : awake_fix2 (3 s, pic +0,08 s) 2 images avant l'eclair : il comble le trou, son pic tombe sur l'eclair
                JouerSon(S_EVEIL, centre, VOL)
            end)
            cc:Apres(T_TOUCHE - T_TIR, function() util.ScreenShake(centre, 22, 45, 1.2, 3500) end)      -- v25 (user : « ajoute du shake ») : 14/40/0,9/3000 -> 22/45/1,2/3500      -- v21 (user : « pas assez puissant ») : 5/30/0,5 s/2500 -> 14/40/0,9 s/3000 (XML du jeu : CameraQuake 5/5, 15 images)
            for k = 1, N_TOUCHES do
                cc:Apres(T_TOUCHE - T_TIR + (k - 1) * PAS_TOUCHE, function(c2)
                    local der = (k == N_TOUCHES)
                    for _, e in ipairs(c2:Cibles(centre, c2.cfg.zone)) do
                        local o = { degats = math.floor(c2.cfg.degats / N_TOUCHES + 0.5), cle = "tonnerre_" .. k }
                        if der then
                            o.recul, o.haut, o.recul_entier = RECUL, HAUT, true
                            o.depuis = centre
                            local v, w = e:GetPos() - centre, ply:GetPos() - centre
                            v.z, w.z = 0, 0
                            if v:Length() < 60 or v:Dot(w) > 0 then o.depuis = ply:GetPos() end      -- toujours en s'eloignant du lanceur
                        end
                        if c2:Toucher(e, o) then
                            c2:Fx(FX_TOUCHE, { pos = e:WorldSpaceCenter(), ang = ang, cp1 = ECH, duree = 11 * IMG, libre = true })      -- hit00 sur chaque victime
                            if der then E.QuandAuSol(c2, e, 2 * HAUT / 600, function() Reaction(c2, e) end) end
                        end
                    end
                end)
            end
        end)
        c:Apres(T_FIN, function(cc) cc:Geler(false) cc:Fin("fin", true) end)
    end,
})

