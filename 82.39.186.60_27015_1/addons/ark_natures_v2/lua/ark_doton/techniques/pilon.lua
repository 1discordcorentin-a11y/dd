-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/techniques/pilon.lua
-- Doton : Pilon de granit - le jeu, Onoki (2tkg), geste isole du combo 2tkgcmb12. Kit Doton, rang C, PROTOTYPE LOCAL (rien n'est pousse).
-- Atlas : « Le geste de pierre isole du combo devient une frappe de zone. »
-- Regles de l'user (05-06/11) : mudras a la place de l'anim du lanceur (serpent, cochon, chien = Doton_03, 3 signes) ; maillage Storm + texture de pierre de la reference ; effets Storm ;
-- le Doton_03 de la reference n'a pas de hit : MANQUANT, rien de remplace.
-- Deroule d'origine : le bloc 2tkgeff1_rock01 (Anm 2tkgcmb12) sort du sol derriere le lanceur, passe au-dessus de lui et retombe devant ; positions fixes relatives a la racine, ancrees au monde au depart du cast.
--   image 1 : poussiere de sortie (cmb12_ge_g01) au repere 1efc_dmy01_04 ;
--   image 44 : le bloc touche le sol (mesure : plus bas sommet a -11 cm des l'image 44 ; clip : dome a 1,10 s, soit 11,5 images de decalage entre le clip et l'Anm) -> cmb12_ge_g02 + emetteurs du chunk 2tkgcmb12.
--   Le XML lance ef02 a l'image 40 : Coord qui tombe (ELEVATOR) jusqu'au sol, d'ou l'effet au contact du sol vers l'image 44.
-- ECART : contact avec un perso pendant la montee (XML) : contact direct, sans zone, mais l'impact reste a l'image 44 (le XML l'avancerait de 2 images apres la touche, poussiere avant que le bloc n'arrive).
-- DECISION DE L'USER (06/11 ~01 h, « mudra + anim ou il l ecrase ») : apres les signes, geste d'ecrasement de l'Anm 2tkgcmb12 (rang C seulement), lanceur bloque le temps du geste ; sequence sur la meme horloge que le bloc (outils\anim_pilon_bake.py).
-- AJOUTS DE L'USER (06/11, exception au 1:1) : « la motte de terre comme l image mais carre qui fait la meme largeur que le projectile » et « a l impacte ya des pierre qui vole alors qu il doivent etre au sol » : PCF (outils\fx_pilon_motte.py).
-- *** PROVISOIRE *** : degats, zone (grille C), chakra, recharge, niveaux. Zone a l'impact, une touche par cible et par cast. Sans recul. Aucun blocage du lanceur (rien ne l'exige).

local E = ARK_DOTON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_doton_pilon_fx"
local IMG_SORTIE, IMG_CONTACT, IMG_IMPACT, IMG_FIN = 1, 40, 42, 62   -- IMG_IMPACT : 42 et non 44, la QA v4 voit les effets 5 a 7 images (60 i/s) apres le bloc au repos
local VOL_SON = { ["s_pl_se_break_rock_00.wav"] = 0.45 }             -- QA v4 : sortie 7 dB au-dessus de l'impact, l'impact doit dominer
local MOTTE = Vector(-100, -1.5, 0)                 -- centre du bloc a sa sortie (Anm, images 12 a 18)
local SEQ_SIGNES = { serpent = "arkaia_doton_pilon_s_serpent", cochon = "arkaia_doton_pilon_s_cochon", chien = "arkaia_doton_pilon_s_chien" }

-- Phase des signes propre au rang C (sv_mudras.lua, fichier du rang D, n'est pas modifie) : meme recette, signes dans le modele du geste, son a la fin du fondu de 0,1 s (retour QA v2 : sons 0,2 s avant les poses)
if SERVER and not E._MudrasJouerD then
    E._MudrasJouerD = E.Mudras.Jouer
    local CLE = E.PREFIXE .. "_Mudra"
    local function Bloque(ply)
        if not ply:Alive() or ply:GetNWBool("Ark_KO", false) then return true end
        if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "jutsu") then return true end
        return ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP
    end
    E.Mudras.Jouer = function(ply, code, niveau, gratuit, signes)
        if code ~= "pilon" then return E._MudrasJouerD(ply, code, niveau, gratuit, signes) end
        -- 06/12 soir : sans corps proxy, ses poses de signes (*_s_<signe>) ne se voient plus : mudras V1 du kit (sv_mudras.lua)
        if ARK_MUDRAS_NV2 and ARK_MUDRAS_NV2.ProxyActifs and not ARK_MUDRAS_NV2.ProxyActifs() then return E._MudrasJouerD(ply, code, niveau, gratuit, signes) end
        local M = E.Mudras
        local st = {}
        ply[CLE] = st
        local function Valide()
            if not IsValid(ply) or ply[CLE] ~= st then return false end
            if Bloque(ply) then M.Annuler(ply) return false end
            return true
        end
        for i, signe in ipairs(signes) do
            timer.Simple(i * M.PAS, function()
                if not Valide() then return end
                st.seq = SEQ_SIGNES[signe]
                E.EtatAnim(ply, { seq = st.seq, t0 = CurTime(), vitesse = 1, boucle = true, fin = M.FONDU, fout = M.SORTIE, haut = false })
            end)
            timer.Simple(i * M.PAS + M.FONDU, function()
                if not Valide() then return end
                ply:EmitSound(M.SON_SIGNE, 80, 100, M.VOL_SIGNE, CHAN_AUTO)
                hook.Run(E.PREFIXE .. "_Son", ply, M.SON_SIGNE, "jouer")
            end)
        end
        timer.Simple((#signes + 1) * M.PAS, function()
            if not Valide() then return end
            ply[CLE] = nil
            ply:EmitSound(M.SON_REUSSI, 80, 100, 1, CHAN_AUTO)
            hook.Run(E.PREFIXE .. "_Son", ply, M.SON_REUSSI, "jouer")
            local ok = E.Lancer(ply, code, niveau, gratuit, true)    -- le geste enchaine sur la pose du dernier signe
            if not ok then E.EtatAnim(ply, nil, M.SORTIE) end
        end)
        return true
    end
end
local FX = { sortie = PCF .. "_sol_sortie", sol = PCF .. "_impact_sol", combo = PCF .. "_impact_combo", motte = PCF .. "_motte" }
-- 27/11 RETOUCHES DISCRETES (ark_doton/cl_retouches.lua, interrupteur ark_doton_retouches, defini dans garde.lua) : motte eclairee (Lua),
-- poussiere de sortie et d'impact dense et nette (au lieu de s_nuage / s_volutes / s_coeur, i_nuage, c_fumee), pierres et eclats qui
-- glissent AU SOL, terre fendue ; dalles et choc du PCF valide gardes (sous-systemes lances seuls). 0 = rendu valide exact du 06/11.
local FX_RT = { dalles_a = PCF .. "_c_dalles_a_g0", dalles_b = PCF .. "_c_dalles_b_g0", choc = PCF .. "_c_choc_g0" }
local function RTA() return E.RT_Actif and E.RT_Actif() or false end
-- 27/11 MOBILE (regle de Toshi : « quand tu sort le pillier du sol tu peux bougee avec le pilier au desus de ta tete et l ecrasee ») :
-- montee 0,55 s, tenue au-dessus de la tete (le bloc suit le lanceur) 2,4 s au plus ou jusqu'au clic gauche, puis geste d'ecrasement
-- (haut du corps) et chute sur le point vise ; interrupteur ark_doton_mobile (sv_moteur.lua), 0 = trajectoire validee.
local MOB = { montee = 0.55, tenue_max = 2.4, tenue_min = 0.25, tete = 120, chute = 0.43, ecrase_t0 = 0.97, portee_min = 140, portee_max = 700, portee_vide = 400 }
E.PILON_MOB = MOB
-- 27/11, retour de Toshi sur doton_C_mobile_V1 (« tu fait n animation mais tu peux bougee en meme temps, pas il reste au dessus de ta tete ») :
-- le bloc garde la trajectoire VALIDEE (calculee au lancement) ; seul le lanceur est libre (ark_doton_mobile, moteur). Le bloc au-dessus
-- de la tete reste derriere un interrupteur ETEINT : ark_doton_pilon_tete 1.
local CV_TETE = CreateConVar("ark_doton_pilon_tete", "0", { FCVAR_REPLICATED }, "Doton C : bloc tenu au-dessus de la tete puis ecrase (1, essai refuse) ou trajectoire validee (0)")
local function MOBA() return CV_TETE:GetBool() and E.MobileActif and E.MobileActif() or false end
-- 27/11 V3 (Toshi : « faut que le pilon te suive quand tu bouges ») : meme mouvement, meme duree que le C valide, relatif au lanceur
local CV_SUIT = CreateConVar("ark_doton_pilon_suit", "1", { FCVAR_REPLICATED }, "Doton C : le bloc suit le lanceur (1) ou trajectoire figee au lancement (0)")
local function SUIT() return CV_SUIT:GetBool() end

local SONS = {}
for _, s in ipairs(E.PILON.sons) do SONS[#SONS + 1] = s.son end

ARK_DOTON_RANGS = ARK_DOTON_RANGS or {}
ARK_DOTON_RANGS["pilon"] = {
    name = "Doton : Pilon de granit", kit = "doton", rank = "C", prereq_grade = "chunin", max_level = 5, skill_point_cost = 1, category = "Doton",
    provisoire = true,                                   -- PROVISOIRE : grille C des autres kits
    puissance = { degats = 150, zone = 250, duree = 2.1 },
    levels = {
        [1] = { chakra_cost = 60, cooldown = 35, chakra = 60, recharge = 35, degats = 150 },
        [2] = { chakra_cost = 64, cooldown = 33, chakra = 64, recharge = 33, degats = 160 },
        [3] = { chakra_cost = 68, cooldown = 31, chakra = 68, recharge = 31, degats = 170 },
        [4] = { chakra_cost = 72, cooldown = 29, chakra = 72, recharge = 29, degats = 180 },
        [5] = { chakra_cost = 75, cooldown = 27, chakra = 75, recharge = 27, degats = 190 },
    },
}

local function SolSous(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 48), endpos = pos - Vector(0, 0, 200), mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit and not tr.StartSolid then return tr.HitPos end
    return pos
end

E.Definir("pilon", {
    nom = "Doton : Pilon de granit",
    pcf = PCF,
    systemes = { FX.sortie, FX.sol, FX.combo, FX.motte, FX_RT.dalles_a, FX_RT.dalles_b, FX_RT.choc },
    sons = SONS,
    modeles = { E.PILON.mdl, "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_doton/anims/arkaia_doton_pilon.mdl" },
    mudras = { "serpent", "cochon", "chien" },           -- SetMudras du Doton_03 de la reference
    gel = false,
    au_sol = true,
    duree_max = 8,
    commun = { chakra = 60, recharge = 35, degats = 150, zone = 250, echelle = 1 },    -- PROVISOIRE
    niveaux = {                                          -- PROVISOIRE : grille C des autres kits
        [1] = { degats = 150 }, [2] = { degats = 160, chakra = 64, recharge = 33 }, [3] = { degats = 170, chakra = 68, recharge = 31 },
        [4] = { degats = 180, chakra = 72, recharge = 29 }, [5] = { degats = 190, chakra = 75, recharge = 27 },
    },

    Lancer = function(c)
        if MOBA() then return c.def.LancerMobile(c) end
        local ply = c.ply
        c.t_cast = CurTime()
        c:Geler(true)
        c:Anim("arkaia_doton_pilon_ecrase", false, 1, { fin = 0.02, fout = 0.25, sans_sons = true })
        local yaw = ply:EyeAngles().y
        local o = ply:GetPos()
        if not ply:IsOnGround() then o = SolSous(o) end      -- 08/12 : lance en l'air, le bloc sort du sol
        local rep = Angle(0, yaw, 0)
        c.yaw = yaw
        c.pt_impact = SolSous(LocalToWorld(E.PILON.impact, angle_zero, o, rep))
        local bloc = E.Pilon({ origine = o, yaw = yaw, lanceur = ply, suit = SUIT(), SurContact = function(_, pos, touche) c.def.Contact(c, pos, touche) end })
        if IsValid(bloc) then c:Posseder(bloc) end
        c.bloc_v = bloc
        -- point d'impact courant (repere du bloc a l'image de l'impact) : suit le lanceur jusqu'a l'impact
        c.PointImpact = function(cc)
            if IsValid(cc.bloc_v) and E.PilonRepere then
                local ro, ry = E.PilonRepere(cc.bloc_v, IMG_IMPACT)
                return SolSous(LocalToWorld(E.PILON.impact, angle_zero, ro, Angle(0, ry, 0)))
            end
            return cc.pt_impact
        end
        if RTA() then
            c:Fx("arkaia_doton_rt_motte", { pos = SolSous(LocalToWorld(MOTTE, angle_zero, o, rep)), ang = rep, cp1 = 1, duree = 1.5, libre = true })
        else
            c:Fx(FX.motte, { pos = SolSous(LocalToWorld(MOTTE, angle_zero, o, rep)), ang = angle_zero, cp1 = 1, duree = 1.5, libre = true })
        end
        c:Apres(IMG_SORTIE / 30, function(cc)
            if RTA() then
                cc:Fx("arkaia_doton_rt_sortie_c", { pos = SolSous(LocalToWorld(E.PILON.sortie, angle_zero, o, rep)), ang = rep, cp1 = 1, duree = 2.0, libre = true })
            else
                cc:Fx(FX.sortie, { pos = SolSous(LocalToWorld(E.PILON.sortie, angle_zero, o, rep)), ang = angle_zero, cp1 = 1, duree = 2.0, libre = true })
            end
        end)
        for _, s in ipairs(E.PILON.sons) do
            -- hit_ground : cale sur le bloc au repos (QA v4 : repos 2,083 s du film, soit l'image 43)
            local t_son = (s.son == "s_pl_se_hit_ground_00.wav") and ((IMG_IMPACT + 1) / 30) or s.t
            c:Apres(math.max(t_son, 0.01), function(cc)
                local chemin = E.CheminSon("pilon", s.son)
                SonNV2("doton/pilon", chemin, cc.PointImpact and cc.PointImpact(cc) or cc.pt_impact, 85, s.hauteur, VOL_SON[s.son] or 1)     -- hauteur du jeu (swing -400 cents)
                hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
            end)
        end
        c:Apres(IMG_IMPACT / 30, function(cc)
            -- 27/11 V3 : repere fige a l'impact (le bloc pose ne glisse plus avec le lanceur) ; l'impact tombe devant lui, la ou il vise
            if SUIT() and IsValid(cc.bloc_v) and E.PilonRepere then
                local ro, ry = E.PilonRepere(cc.bloc_v, IMG_IMPACT)
                cc.bloc_v:SetNWVector("ArkRefPos", ro)
                cc.bloc_v:SetNWFloat("ArkRefYaw", ry)
                cc.bloc_v:SetNWBool("ArkRefFige", true)
                cc.pt_impact = SolSous(LocalToWorld(E.PILON.impact, angle_zero, ro, Angle(0, ry, 0)))
            end
            cc.def.Impact(cc)
        end)
        c:Apres(IMG_FIN / 30, function(cc) cc:Geler(false) cc:Fin("fin", true) end)
    end,

    -- 27/11 MOBILE : sortie (motte, poussiere, son) comme la version validee, puis bloc au-dessus de la tete du lanceur
    LancerMobile = function(c)
        local ply = c.ply
        c.t_cast = CurTime()
        local yaw = ply:EyeAngles().y
        local o = ply:GetPos()
        local rep = Angle(0, yaw, 0)
        c.yaw = yaw
        if RTA() then
            c:Fx("arkaia_doton_rt_motte", { pos = SolSous(LocalToWorld(MOTTE, angle_zero, o, rep)), ang = rep, cp1 = 1, duree = 1.5, libre = true })
            c:Apres(IMG_SORTIE / 30, function(cc)
                cc:Fx("arkaia_doton_rt_sortie_c", { pos = SolSous(LocalToWorld(E.PILON.sortie, angle_zero, o, rep)), ang = rep, cp1 = 1, duree = 2.0, libre = true })
            end)
        else
            c:Fx(FX.motte, { pos = SolSous(LocalToWorld(MOTTE, angle_zero, o, rep)), ang = angle_zero, cp1 = 1, duree = 1.5, libre = true })
            c:Apres(IMG_SORTIE / 30, function(cc)
                cc:Fx(FX.sortie, { pos = SolSous(LocalToWorld(E.PILON.sortie, angle_zero, o, rep)), ang = angle_zero, cp1 = 1, duree = 2.0, libre = true })
            end)
        end
        local function Son(nom, pos, hauteur)
            local chemin = E.CheminSon("pilon", nom)
            SonNV2("doton/pilon", chemin, pos, 85, hauteur or 100, VOL_SON[nom] or 1)
            hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
        end
        c.SonMob = Son
        Son("s_pl_se_break_rock_00.wav", o)
        local bloc = E.Pilon({ origine = o, yaw = yaw, lanceur = ply, mobile = true, sortie = SolSous(LocalToWorld(MOTTE, angle_zero, o, rep)) })
        if not IsValid(bloc) then c:Fin("fin", true) return end
        c:Posseder(bloc)
        c.bloc = bloc
        c:Apres(MOB.montee + MOB.tenue_max, function(cc) cc.def.Lacher(cc) end)
    end,

    -- clic gauche pendant la tenue : ecraser tout de suite
    Action = function(c, quoi)
        if quoi == "primaire" and c.bloc then c.def.Lacher(c) end
    end,

    Lacher = function(c)
        if c.lache or not IsValid(c.bloc) then return end
        local reste = MOB.montee + MOB.tenue_min - (CurTime() - c.t_cast)
        if reste > 0 then c:Apres(reste, function(cc) cc.def.Lacher(cc) end) return end
        c.lache = true
        local ply = c.ply
        -- point vise : trace du regard, borne en distance horizontale ; regard dans le vide : distance par defaut
        local eye, dir = ply:EyePos(), ply:GetAimVector()
        local tr = util.TraceLine({ start = eye, endpos = eye + dir * 3000, filter = { ply, c.bloc }, mask = MASK_SHOT })
        local plat = Angle(0, ply:EyeAngles().y, 0):Forward()
        local dist = tr.Hit and (tr.HitPos - ply:GetPos()):Dot(plat) or MOB.portee_vide
        local cible = SolSous(ply:GetPos() + plat * math.Clamp(dist, MOB.portee_min, MOB.portee_max))
        c.pt_impact = cible
        local depart = ply:GetPos() + Vector(0, 0, MOB.tete)
        c.bloc:SetNWVector("ArkPLache", depart)
        c.bloc:SetNWVector("ArkCible", cible)
        c.bloc:SetNWFloat("ArkTChute", MOB.chute)
        c.bloc:SetNWFloat("ArkTLache", CurTime())
        -- geste d'ecrasement d'Onoki (haut du corps), pris a l'image ou les bras partent vers le bas
        E.EtatAnim(ply, { seq = "arkaia_doton_pilon_ecrase", t0 = CurTime() - MOB.ecrase_t0, vitesse = 1, boucle = false, fin = 0.08, fout = 0.25, haut = true })
        c.SonMob("s_pl_se_swing_midium_00.wav", depart, 79)
        c:Apres(MOB.chute, function(cc)
            cc.SonMob("s_pl_se_hit_ground_00.wav", cible, 100)
            cc.def.Impact(cc)
            if IsValid(cc.bloc) then cc.bloc:SetNWBool("ArkFini", true) end
        end)
        c:Apres(MOB.chute + 0.7, function(cc) E.EtatAnim(cc.ply, nil, 0.25) cc:Fin("fin", true) end)
    end,

    Impact = function(c)
        local p = c.pt_impact
        if RTA() then
            for _, n in ipairs({ FX_RT.dalles_a, FX_RT.dalles_b, FX_RT.choc }) do c:Fx(n, { pos = p, ang = angle_zero, cp1 = 1, duree = 3.0, libre = true }) end
            c:Fx("arkaia_doton_rt_impact_c", { pos = p, ang = Angle(0, c.yaw or 0, 0), cp1 = 1, duree = 4.0, libre = true })
        else
            c:Fx(FX.sol, { pos = p, ang = angle_zero, cp1 = 1, duree = 3.0, libre = true })
            c:Fx(FX.combo, { pos = p, ang = angle_zero, cp1 = 1, duree = 3.0, libre = true })
        end
        for _, e in ipairs(c:Cibles(p + Vector(0, 0, 40), c.cfg.zone)) do
            if c:Toucher(e, { degats = c.cfg.degats, cle = "pilon" }) then E.Reaction(c, e, "chute") end
        end
    end,

    -- contact pendant la montee : direct, sans zone ; l'effet iwa_e_hit00 (debris en l'air) est retire, retour de l'user sur la v2
    -- le repere de touche arrive a portee d'une cible devant le lanceur vers l'image 37, le bloc visible vers l'image 40 (clip : barre de vie a 1,33 s) : reaction recalee sur le bloc, pas la touche derriere le lanceur
    Contact = function(c, pos, touche)
        local function Toucher(cc)
            if not IsValid(touche) then return end
            if cc:Toucher(touche, { degats = cc.cfg.degats, cle = "pilon" }) then E.Reaction(cc, touche, "chute") end
        end
        local reste = IMG_CONTACT / 30 - (CurTime() - c.t_cast)
        if reste > 0 and reste < 0.3 then c:Apres(reste, Toucher) else Toucher(c) end
    end,
})

