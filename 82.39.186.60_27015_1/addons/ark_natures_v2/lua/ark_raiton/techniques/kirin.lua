-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_raiton/techniques/kirin.lua
-- Raiton : Kirin - kit Raiton, rang S, PROTOTYPE LOCAL (rien n'est pousse).
-- v9 (09/11) : reference de l'user (ref_kirin_user_0926.mp4, rendu autorise) : tete de dragon NOIRE aux yeux rouges qui descend lentement du
-- ciel dans un orage brumeux, puis impact (voir lua/entities/ark_raiton_kirin.lua).
-- v7 (09/11) : le Kirin CLASSIQUE de Sasuke (Hebi), le jeu, 2ssk Secret 1 « Kirin », copie 1:1 du jeu (consignes de l'user :
-- « juste la tete de dragon qui tape du ciel, rien d'autre » ; « il faut qu'il soit 1:1 avec le jeu »).
-- Anm 2sskspl1_atk : dragon 2efb_krn00 qui pique du ciel (images 0-35, 1,2 s) puis impact (colonne 2efb_krn19 + eclairs noirs, images
-- 114-150, 1,23 s), PCF arkaia_raiton_kirin7 (voir lua/entities/ark_raiton_kirin.lua ; rapport D:\ss_raiton\_travail\s\KIRIN_CLASSIQUE.md).
-- Retire (camera / cinematique) : gros plans de Sasuke (images 36-113), voile noir colle a la camera (2efb_krn10 / krn15).
-- Signes : Raiton_10 (6 signes). Point d'impact : cible visee, sinon sol vise. AOE : TOUS les joueurs de la zone touches et projetes.
-- *** PROVISOIRE *** : degats, zone, chakra, recharge, niveaux, portee, cadence des touches, force de projection.

local E = ARK_RAITON
local function SonNV2(id, c, p, n, h, v) local N = ARK_NV2 if N and N.SonPos then return N.SonPos(id, c, p, n, h, v) end sound.Play(c, p, n, h, v) end      -- 06/12 (Slayn : sons adaptes a la taille) : portee du rang, source ramenee dans le monde (ark_nv2/sh_portee_sons.lua)
local PCF = "arkaia_raiton_kirin7"
local T_FRAPPE = 3.1                     -- v9b (reference de l'user) : orage 0,5 s, descente lente de la tete 2,6 s, puis impact
local T_FIN = T_FRAPPE + 37 / 30         -- impact : images 114-150 (1,23 s)
local RECUL, HAUT = 480, 360             -- PROVISOIRE : projection depuis le centre de l'impact
local PORTEE = 2000                      -- PROVISOIRE
local DEVANT = 600                       -- PROVISOIRE : sans cible ni sol vise
local CONE_CIBLE = math.cos(math.rad(20))
local REL = "slayn/arkaia/arkaia_raiton/kirin/"
-- sons : fichiers du jeu deja copies, tous dans la liste d'evenements 2sskspl1_atk_snd (2ssk_ev_spl) ; instants non decodes (a l'oeil)
-- v22 (user : il n'y a aucun sound, reprend les sounds du jeu) : sons de Storm (8ssf_ev_spl, instants DECODES du jeu, image 419 = impact)
-- et de SS (Kirin_Appear / Fall / Hit, tonnerres Env_Thunder), liste D:\ss_raiton\_travail\s\v22\sons_kirin.json : { t, fichier, vol, hauteur, ciel }
local SONS = {
    { 0.000, "k22_ss_kirin_appear.wav", 0.171, 100, true },      -- ORAGE + APPARITION : montee puis coup de tonnerre (coup du fichier a ~
    { 0.067, "k22_orage_senpu.wav", 0.625, 100, true },      -- orage qui se forme (souffle grave)
    { 0.267, "k22_orage_raikiri.wav", 0.486, 100, true },      -- crepitement electrique dans la brume
    { 0.400, "k22_ss_tonnerre_a.wav", 0.356, 100, true },      -- ORAGE : premier grand eclair au sol (0,4 s)
    { 0.500, "k22_apparition_rugissement.wav", 0.993, 100, true },      -- APPARITION : rugissement du dragon
    { 0.533, "k22_apparition_senko.wav", 0.705, 100, true },      -- APPARITION : eclair / flash
    { 1.300, "k22_ss_tonnerre_b.wav", 0.371, 100, true },      -- ORAGE : eclair au sol
    { 1.467, "k22_descente_zanei.wav", 0.345, 100, true },      -- DESCENTE : grondement / souffle
    { 1.467, "k22_descente_rayon.wav", 0.272, 100, true },      -- DESCENTE : bourdonnement electrique
    { 2.000, "k22_plongeon_stagechange.wav", 0.628, 100, true },      -- PLONGEON : souffle grave qui accompagne la chute
    { 2.350, "k22_ss_tonnerre_c.wav", 0.125, 100, true },      -- ORAGE : eclair au sol
    { 3.100, "k22_impact_raikirihit.wav", 0.978, 100, false },      -- IMPACT : claquement de foudre
    { 3.100, "k22_impact_yatai2.wav", 1.000, 100, false },      -- IMPACT : explosion grave
    { 3.100, "k22_impact_awake.wav", 0.815, 100, false },      -- IMPACT : tonnerre / souffle de l'explosion
    { 3.100, "k22_ss_kirin_fall.wav", 0.287, 100, false },      -- IMPACT : frappe de la foudre au sol (SS)
    { 3.450, "k22_impact_raikirihit.wav", 0.490, 94, false },      -- ECLAIRS AU SOL : claquement (repetition)
    { 3.600, "k22_ss_tonnerre_d.wav", 0.365, 100, false },      -- ECLAIRS AU SOL apres l'impact
    { 3.800, "k22_impact_raikirihit.wav", 0.490, 106, false },      -- ECLAIRS AU SOL : claquement (repetition)
    { 4.100, "k22_impact_raikirihit.wav", 0.490, 98, false },      -- ECLAIRS AU SOL : claquement (repetition)
    { 4.200, "k22_ss_tonnerre_e.wav", 0.282, 100, false },      -- ECLAIRS AU SOL, fin
    { 4.450, "k22_impact_raikirihit.wav", 0.490, 110, false },      -- ECLAIRS AU SOL : claquement (repetition)
}
local S_TOUCHE = "k22_ss_kirin_hit.wav"      -- un par victime touchee (SS Kirin_Hit)
local MAITRE = 0.32      -- gain general du mixage verifie (-9,9 dB, mix_kirin_v22.wav : crete -1,6 dBTP) : 4 sons pleins ensemble a l impact, sans lui ils ecretent
local FX = { "dragon", "impact", "orb_orage", "orb_ombre", "orb_nuage_eclair", "orb_flash", "orb_decharge", "are_eclair_arene" }      -- v9 : orage du rang B copie
local MDL7 = "models/slayn/arkaia/arkaia_storm/kirin_classique/arkaia_storm_kirin_classique_"
for i, n in ipairs(FX) do FX[i] = PCF .. "_" .. n end

ARK_RAITON_RANGS = ARK_RAITON_RANGS or {}
ARK_RAITON_RANGS["kirin"] = {
    name = "Raiton : Kirin", kit = "raiton", rank = "S", prereq_grade = "jonin", max_level = 5, skill_point_cost = 1, category = "Raiton",
    provisoire = true,
    puissance = { degats = 450, zone = 1200 },
    levels = {
        [1] = { chakra_cost = 160, cooldown = 90, chakra = 160, recharge = 90, degats = 450 },
        [2] = { chakra_cost = 165, cooldown = 87, chakra = 165, recharge = 87, degats = 475 },
        [3] = { chakra_cost = 170, cooldown = 84, chakra = 170, recharge = 84, degats = 500 },
        [4] = { chakra_cost = 175, cooldown = 81, chakra = 175, recharge = 81, degats = 525 },
        [5] = { chakra_cost = 180, cooldown = 78, chakra = 180, recharge = 78, degats = 550 },
    },
}

local function JouerSon(nom, pos, vol, hauteur)
    local chemin = REL .. nom
    SonNV2("raiton/kirin", chemin, pos, 120, hauteur or 100, vol or 1)      -- v22 : 95 -> 120 dB (rang S, entendu dans toute la zone)
    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
end

-- meme chute que les rangs C, B et A (sequences du modele d'anims du C, lues seulement)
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

local MODELES = { "models/ark_nt/ark_nt_mudras.mdl", "models/slayn/arkaia/arkaia_raiton/anims/arkaia_raiton_outil.mdl",
    "models/slayn/arkaia/arkaia_raiton/kirin_v7/kirin7_corps.mdl", "models/slayn/arkaia/arkaia_raiton/kirin_v7/kirin7_colonne.mdl" }
for _, n in ipairs({ "a_dragon_peau1", "a_dragon_peau2", "a_dragon_peau3", "a_dragon_peau4", "a_dragon_peau5", "a_dragon_g0",
    "a_eclairs_corps_g0", "a_eclairs_tete_g0", "b_noirs_17_g0", "b_noirs_18_g0", "b_arcs_g0" }) do MODELES[#MODELES + 1] = MDL7 .. n .. ".mdl" end

-- v8 : voile de la cinematique (Ambient + 2efb_krn10 / krn15), PCF separe
game.AddParticles("particles/arkaia_raiton_kirin7v.pcf")
for _, n in ipairs({ "scene", "anneau", "degrade" }) do PrecacheParticleSystem("arkaia_raiton_kirin7v_" .. n) end
game.AddParticles("particles/arkaia_raiton_kirind28.pcf")
-- impact du rang S : ultime du Raikage (Storm, 3rkgspl1), arkaia_storm_raikage_impact.pcf
game.AddParticles("particles/arkaia_storm_raikage_impact.pcf")
for _, n in ipairs({ "arkaia_storm_raikage_impact_gerbe", "arkaia_storm_raikage_impact_eclairs_sol" }) do PrecacheParticleSystem(n) end
for _, n in ipairs({ "g8", "g8_glare", "g0_glare", "peau0_glare", "peau1_glare", "peau2_glare", "g2_glare", "g7_glare", "g9_glare", "g10_glare", "g11_glare" }) do PrecacheParticleSystem("arkaia_storm_raikage_impact_a_gerbe_" .. n) end
for _, n in ipairs({ "choc", "feu0", "feu1", "feu2", "braises" }) do PrecacheParticleSystem("arkaia_raiton_kirind28_" .. n) end
-- v22 : eclatement du dragon au contact = explosion du Kirin de Storm (8ssfspl1 atk090), PCF identique a celui d'ark_storm_local
-- Arkaia (natures V2, 04/12/2026) : chargement et precache d'arkaia_storm_kirin RETIRES. Aucun de ses systemes n'est
-- cree (le reseau h_eclairs a ete retire en v28c, HEclairs n'est plus appele) ; il chargeait ~441 Mo de textures pour rien.
-- Rien ne change a l'ecran.
for _, n in ipairs({ "orb_decharge_trait2", "a_eclairs_corps_g0" }) do PrecacheParticleSystem("arkaia_raiton_kirin7_" .. n) end      -- v25 R3 / R6

E.Definir("kirin", {
    nom = "Raiton : Kirin",
    pcf = PCF,      -- v7 : sortie de la chaine (kirin_classique) + post_v7.py (corps du Kirin)
    systemes = FX,
    sons = { "k22_apparition_rugissement.wav", "k22_apparition_senko.wav", "k22_descente_rayon.wav", "k22_descente_zanei.wav", "k22_impact_awake.wav", "k22_impact_raikirihit.wav", "k22_impact_yatai2.wav", "k22_orage_raikiri.wav", "k22_orage_senpu.wav", "k22_plongeon_stagechange.wav", "k22_ss_kirin_appear.wav", "k22_ss_kirin_fall.wav", "k22_ss_kirin_hit.wav", "k22_ss_tonnerre_a.wav", "k22_ss_tonnerre_b.wav", "k22_ss_tonnerre_c.wav", "k22_ss_tonnerre_d.wav", "k22_ss_tonnerre_e.wav" },
    modeles = MODELES,      -- corps v7 + MDL de la chaine (kirin_classique)
    mudras = { "coq", "cochon", "chien", "lievre", "tigre", "serpent" },      -- SetMudras du Raiton_10 de la reference
    gel = false,
    lanceur_libre = true,      -- 06/12 (Slayn) : d'autres techniques pendant que le Kirin tombe (sv_moteur.lua, E.Lancer)
    au_sol = true,
    duree_max = 6,
    commun = { chakra = 160, recharge = 90, degats = 450, zone = 1200, echelle = 1 },    -- PROVISOIRE
    niveaux = {
        [1] = { degats = 450 }, [2] = { degats = 475, chakra = 165, recharge = 87 }, [3] = { degats = 500, chakra = 170, recharge = 84 },
        [4] = { degats = 525, chakra = 175, recharge = 81 }, [5] = { degats = 550, chakra = 180, recharge = 78 },
    },

    Lancer = function(c)
        local ply = c.ply
        -- 06/12 soir : geste du lanceur sur le vrai modele. La sequence dediee de l'Atelier (bras leve vers le ciel, rabattu a la
        -- frappe T_FRAPPE) quand l'article 6 l'aura ; d'ici la, l'appel de la foudre de l'Eclair.
        local MN = ARK_MUDRAS_NV2
        if MN and MN.GesteWos and not MN.GesteWos(ply, "arkaia_atelier_nv2_kirin_lanceur") then
            MN.GesteWos(ply, "arkaia_m_ni_sht_ninjutsu_lightningstrike")
        end
        c:Geler(true)
        local aim = ply:GetAimVector()
        local oeil = ply:EyePos()
        local meilleure, score = nil, CONE_CIBLE
        for _, e in ipairs(c:Cibles(oeil, PORTEE)) do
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
        local avant = centre - ply:GetPos()
        avant.z = 0
        local t = ents.Create("ark_raiton_kirin")
        if not IsValid(t) then return end
        t:SetPos(centre)
        t:Spawn()
        t:Lancer(centre, CurTime(), math.random(1, 2147483646), avant)
        c:Posseder(t)
        -- v22 : sons du jeu sur la timeline de l'entite (timer : continuent apres la fin du cast)
        for _, r in ipairs(SONS) do
            timer.Simple(r[1], function() JouerSon(r[2], r[5] and (centre + Vector(0, 0, 900)) or centre, r[3] * MAITRE, r[4]) end)
        end
        c:Apres(T_FRAPPE, function(cc)      -- LA frappe : la colonne du Kirin tombe sur le point d'impact, tous les joueurs de la zone touches et projetes
            util.ScreenShake(centre, 30, 9, 1.8, 7000)      -- v23 : 40 Hz = image qui tressaute une fois sur deux (film v22) -> 9 Hz, plus fort et plus long (« post-process bien plus puissant »)
            for _, e in ipairs(cc:Cibles(centre, cc.cfg.zone)) do
                local dep = centre
                if IsValid(cc.ply) then      -- lecon du A : toute cible du cote du lanceur (ou au centre) est poussee en s'eloignant de lui
                    local v, w = e:GetPos() - centre, cc.ply:GetPos() - centre
                    v.z, w.z = 0, 0
                    if v:Length() < 60 or v:Dot(w) > 0 then dep = cc.ply:GetPos() end
                end
                if cc:Toucher(e, { degats = cc.cfg.degats, cle = "kirin_1", recul = RECUL, haut = HAUT, depuis = dep, recul_entier = true }) then
                    JouerSon(S_TOUCHE, e:WorldSpaceCenter(), 0.6 * MAITRE)
                    E.QuandAuSol(cc, e, 2 * HAUT / 600, function() Reaction(cc, e) end)
                end
            end
        end)
        for k, dt in ipairs({ 0.4, 0.75 }) do      -- eclairs noirs de l'impact (1,0 s) dans la zone, sans projection
            c:Apres(T_FRAPPE + dt, function(cc)
                for _, e in ipairs(cc:Cibles(centre, cc.cfg.zone)) do cc:Toucher(e, { degats = math.floor(cc.cfg.degats * 0.15 + 0.5), cle = "kirin_r" .. k }) end
            end)
        end
        c:Apres(T_FIN, function(cc) cc:Geler(false) cc:Fin("fin", true) end)
    end,
})

