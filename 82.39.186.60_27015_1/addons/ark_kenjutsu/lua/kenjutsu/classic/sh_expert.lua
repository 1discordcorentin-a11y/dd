-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_expert.lua
-- ═══════════════════════════════════════════════════════════════
--  LE KENJUTSU EXPERT DANS LE STYLE CLASSIQUE — le contrat commun
-- ═══════════════════════════════════════════════════════════════
--
-- Un personnage qui a la voie de l'expert (ARK_KEN_EXPERT, colonne
-- ark_ken_expert) et qui tient un katana de forge T1 a T4 se bat a DEUX lames :
-- M1, garde et coup special experts. Avec une arme unique, il garde le style
-- classique de cette arme ; les techniques de l'arbre expert, elles, se lancent
-- avec n'importe quelle lame.
--
-- Ce fichier ne fait rien tout seul. Il fixe ce que les pieces partagent :
--  · le predicat X.Actif (qui se bat en expert, en ce moment) ;
--  · le registre des modules experts (occupation, nettoyage, deplacement) ;
--  · les clips des animations Arkaia_KenExpert_* (emplacement wOS mod12) ;
--  · les noms des assets publies pour le Kenjutsu Expert.
--
-- Charge APRES sh_clips.lua (qui remplace K.Data) et sh_techniques.lua.

local K = ARK_KEN_CLASSIC
if not K then return end
K.Expert = K.Expert or {}
local X = K.Expert

-- ── QUI SE BAT EN EXPERT ──────────────────────────────────────────────────

-- Les quatre katanas de forge. Le « Katana de base » (katana_1) donne la meme
-- arme mais reste a une lame : decision du 28 septembre 2026.
X.Katanas = { ark_katana_t1 = true, ark_katana_t2 = true, ark_katana_t3 = true, ark_katana_t4 = true }

--- L'objet en main est-il un katana de forge ? (lu des deux cotes)
function X.KatanaDeForge(p)
    return IsValid(p) and X.Katanas[p:GetNWString("ArkMainItem", "")] == true
end

--- Le joueur se bat-il a deux lames, maintenant ? Voie ouverte (fiche cote
--- serveur, variable reseau cote client), katana de forge en main et degaine.
--- Ne se pose pas pour les techniques de l'arbre : elles partent avec toute lame.
function X.Actif(p)
    if not K.Selected(p) then return false end
    local w = p:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= K.Weapon then return false end
    if not X.KatanaDeForge(p) then return false end
    return ARK_KEN_EXPERT ~= nil and ARK_KEN_EXPERT.Autorise(p) == true
end

-- ── LE REGISTRE DES MODULES ───────────────────────────────────────────────
--
-- Le moteur classique listait ses techniques en dur (K.Busy, les refus, le
-- nettoyage, SetupMove, StartCommand). Chaque piece experte s'inscrit ici, et
-- sv_techniques.lua consulte le registre : aucune piece n'a besoin de toucher
-- au moteur pour etre connue de lui.
--
-- Un module fournit :
--   Libelle           texte du refus « <Libelle> en cours »
--   Active[p]         vrai tant que p lance la technique
--   Owners[p]         (facultatif) vrai tant que p en est encore l'auteur
--   Stop(p, raison)   arrete tout ce qui concerne p (auteur OU victime)
--   Clear()           (facultatif) arrete tout, rechargement et nettoyage de map
--   Move(p, mv)       (facultatif) SetupMove ; rend vrai s'il a pilote p
--   Input(p, cmd)     (facultatif) StartCommand ; rend vrai s'il a traite p
X.Modules = X.Modules or {}

function X.Enregistrer(nom, module)
    X.Modules[nom] = module
    return module
end

--- Le libelle du module expert qui occupe p, ou nil.
function X.Occupe(p)
    for _, m in pairs(X.Modules) do
        if (m.Active and m.Active[p]) or (m.Owners and m.Owners[p]) then
            return m.Libelle or "technique experte"
        end
    end
end

function X.ToutArreter(p, raison)
    for _, m in pairs(X.Modules) do
        if m.Stop then m.Stop(p, raison) end
    end
end

-- ── LES ANIMATIONS (emplacement wOS mod12) ────────────────────────────────
--
-- Sequences compilees le 28/09 depuis les sources d'animation du style, memes
-- images et memes fps. `frames` = nombre d'images de la sequence (source_frames).
X.Prefixe = "Arkaia_KenExpert_"
local META = {
    idle_idle_combat = { 602, 60, true }, idle_idle_to_idle_combat = { 67, 60 }, idle_idle_combat_to_idle = { 67, 60 },
    hit_block_start = { 27, 60 }, hit_block_loop = { 602, 60, true }, hit_block_hit = { 52, 60 }, hit_block_hit_break = { 62, 60 },
    hit_hit_combat_f = { 52, 60 }, hit_hit_combat_l = { 52, 60 }, hit_hit_combat_r = { 52, 60 }, hit_hit_combat_large_f = { 62, 60 },
    hit_hit_combat_air_f = { 38, 60 }, hit_hit_air_f = { 38, 60 },
    hit_hit_air_large_to_floor_start = { 21, 60 }, hit_hit_air_large_to_floor_loop = { 23, 60, true },
    hit_hit_air_large_to_floor_end = { 103, 60 },
    attack_dash_air_attack_start = { 12, 60 }, attack_dash_air_attack_loop = { 12, 60, true }, attack_dash_air_attack_end = { 17, 60 },
    attack_exeution_01 = { 96, 60 }, attack_buff = { 62, 60 },
    attack_attack_up = { 86, 60 }, dodge_dodge_air_combat_r_90 = { 37, 60 }, dodge_dodge_air_combat_l_90 = { 37, 60 },
    attack_attack_air_to_floor_01_start = { 17, 60 }, attack_attack_air_to_floor_01_loop = { 22, 60, true },
    attack_attack_air_to_floor_01_end = { 67, 60 },
    M1_all = { 240, 60 }, Genin_Combo04 = { 42, 82, true },
}
local DIRS = { "forward", "forwardright", "right", "backright", "back", "backleft", "left", "forwardleft" }
for _, d in ipairs(DIRS) do
    META["walk_combat_" .. d] = { 65, 60, true }
    META["walk_block_" .. d] = { 65, 60, true }
    META["run_combat_" .. d] = { 42, 60, true }
end
X.Sequences = META

--- Declare un clip au format de sh_clips.lua. Rend la table du clip.
function X.Clip(nom, suffixe, opts)
    local m = META[suffixe]
    assert(m, "sequence experte inconnue : " .. tostring(suffixe))
    local frames, fps = m[1], m[2]
    local c = { name = nom, sequence = X.Prefixe .. suffixe, source_frames = frames,
        frame_start = 0, frame_end = frames - 1, frames = frames - 1, fps = fps,
        duration = (frames - 1) / fps, blend = 0.06, loop = m[3] == true or nil }
    for k, v in pairs(opts or {}) do c[k] = v end
    K.Data[nom] = c
    return c
end

--- Tous les clips experts, par role. Les pieces ajoutent leurs variantes
--- (portion d'une sequence, cadence) avec X.Clip et un nom a elles.
function X.DeclarerClips()
    -- Locomotion a deux lames : memes noms de direction que le classique.
    X.Clip("expert_idle", "idle_idle_combat", { locomotion = false, blend = 0.12 })
    for _, d in ipairs(DIRS) do
        X.Clip("expert_walk_" .. d, "walk_combat_" .. d, { locomotion = true, blend = 0.12 })
        X.Clip("expert_run_" .. d, "run_combat_" .. d, { locomotion = true, blend = 0.12 })
    end
    -- 22/11/2026 : plus de clips de garde (expert_block*, expert_guard_*) : la
    -- garde du classique est retiree ; la parade sur F (ark_toshi) joue ses
    -- gestes Arkaia_KenExpert_hit_block_* par leur nom.
    -- Le porteur encaisse
    X.Clip("expert_hit_front", "hit_hit_combat_f", { blend = 0.055 })
    X.Clip("expert_hit_left", "hit_hit_combat_l", { blend = 0.055 })
    X.Clip("expert_hit_right", "hit_hit_combat_r", { blend = 0.055 })
    X.Clip("expert_hit_heavy", "hit_hit_combat_large_f", { blend = 0.055 })
    -- Victimes (M1 coup 3, Perceuse, TKJ)
    X.Clip("expert_victim_air_combat", "hit_hit_combat_air_f", { blend = 0.045 })
    X.Clip("expert_victim_air", "hit_hit_air_f", { blend = 0.045 })
    X.Clip("expert_victim_fall_start", "hit_hit_air_large_to_floor_start", { blend = 0.045 })
    X.Clip("expert_victim_fall_loop", "hit_hit_air_large_to_floor_loop", { blend = 0.045 })
    X.Clip("expert_victim_fall_end", "hit_hit_air_large_to_floor_end", { blend = 0.045 })
    -- Gestes des techniques
    X.Clip("expert_m1_all", "M1_all", { blend = 0.06 })
    X.Clip("expert_rafale", "Genin_Combo04", { blend = 0.045 })
    X.Clip("expert_kakunin", "attack_exeution_01", { blend = 0.045 })
    X.Clip("expert_voie_fer", "attack_buff", { blend = 0.06 })
    X.Clip("expert_perceuse_start", "attack_dash_air_attack_start", { blend = 0.035 })
    X.Clip("expert_perceuse_loop", "attack_dash_air_attack_loop", { blend = 0.035 })
    X.Clip("expert_perceuse_end", "attack_dash_air_attack_end", { blend = 0.035 })
    X.Clip("expert_tkj_up", "attack_attack_up", { blend = 0.045 })
    X.Clip("expert_tkj_dash_r", "dodge_dodge_air_combat_r_90", { blend = 0.035 })
    X.Clip("expert_tkj_dash_l", "dodge_dodge_air_combat_l_90", { blend = 0.035 })
    X.Clip("expert_tkj_slam_start", "attack_attack_air_to_floor_01_start", { blend = 0.035 })
    X.Clip("expert_tkj_slam_loop", "attack_attack_air_to_floor_01_loop", { blend = 0.035 })
    X.Clip("expert_tkj_slam_end", "attack_attack_air_to_floor_01_end", { blend = 0.035 })
end

-- ── LES ASSETS PUBLIES (pack du 28/09) ────────────────────────────────────
--
-- Les sources nommaient leurs fichiers a leur facon ; le serveur ne connait
-- que ces noms-ci. Toute reference a un asset passe par ces tables.
X.Son = {
    -- deja publies par le classique (octet pour octet)
    swing = "slayn/arkaia/arkaia_ken_classic/swing.wav",
    swing_heavy = "slayn/arkaia/arkaia_ken_classic/swing_heavy.wav",
    hit = "slayn/arkaia/arkaia_ken_classic/hit.wav",
    hit2 = "slayn/arkaia/arkaia_ken_classic/hit2.wav",
    guard = "slayn/arkaia/arkaia_ken_classic/guard.wav",
    activate_t = "slayn/arkaia/arkaia_ken_classic/activate_t.wav",
    -- extinction de la Voie du Fer (article son du serveur)
    chakra_end = "ark_sound/chakra_end_reload.wav",
}
local D = "slayn/arkaia/arkaia_ken_expert/"
for _, n in ipairs({ "cut_1", "cut_2", "cut_3", "contact", "departure" }) do X.Son["kakunin_" .. n] = D .. "kakunin_" .. n .. ".wav" end
X.Son.voiefer_activation = D .. "voiefer_activation.wav"
X.Son.voiefer_boucle = D .. "voiefer_boucle.wav"
for _, n in ipairs({ "charge", "launch", "pass_1", "pass_2", "hit_1", "hit_2", "hit_3", "summit", "dive", "impact", "tail" }) do
    X.Son["tkj_" .. n] = D .. "tkj_" .. n .. ".wav"
end
for _, n in ipairs({ "jump", "charge", "swing", "impact", "explosion" }) do X.Son["excalibur_" .. n] = D .. "excalibur_" .. n .. ".wav" end

-- Systemes de particules : nom d'origine -> nom au serveur. Ceux qui
-- existaient deja gardent le nom du serveur (meme structure, memes textures).
X.Particule = {
    ["[15]_gpymousss_hitpack_4"] = "arkaia_15_hitpack_4",
    ["[16]_gpymousss_hitpack_4"] = "arkaia_16_hitpack_4",
    ["[17]_gpymousss_hitpack_4"] = "arkaia_17_hitpack_4",
    ark_t_hit_v2 = "arkaia_classic_ark_t_hit_v2",
    ark_pilot_stun_head_v1 = "arkaia_classic_ark_pilot_stun_head_v1",
    ark_e_aura_v1 = "arkaia_classic_ark_e_aura_v1",
    kak_jump_02 = "arkaia_kak_jump_02",
    Arkaia_VoieFer_body_v1 = "arkaia_mario_chakra_suiton",
    ark_hfix5_h_jump_child_5 = "arkaia_classic_ark_hfix5_h_jump_child_5",
    ark_hfix5_h_ground = "arkaia_classic_ark_hfix5_h_ground",
    ark_hfix5_h_offer = "arkaia_classic_ark_hfix5_h_offer",
    ark_hfix5_h_debris = "arkaia_classic_ark_hfix5_h_debris",
    solve_raiton_punch_first_hit = "arkaia_raiton_punch_first_hit",
    solve_raiton_kirin_bigimpact_floor = "arkaia_raiton_kirin_bigimpact_floor",
    -- livres par le pack du 28/09
    Arkaia_Expert_RearBoost_v1 = "arkaia_kenexpert_expert_rearboost_v1",
    Arkaia_Drill_Edit_v2_2_4_0 = "arkaia_kenexpert_drill_edit_v2_2_4_0",
    Arkaia_Drill_Edit_v2_4_5_0 = "arkaia_kenexpert_drill_edit_v2_4_5_0",
    Arkaia_Genin_Arcs_Trial_v3 = "arkaia_kenexpert_genin_arcs_trial_v3",
    Arkaia_Kakunin_Wall_v6 = "arkaia_kenexpert_kakunin_wall_v6",
    Arkaia_Kakunin_Stars_v2 = "arkaia_kenexpert_kakunin_stars_v2",
    Arkaia_Kakunin_Dash_v1 = "arkaia_kenexpert_kakunin_dash_v1",
    Arkaia_VoieFer_start_v1 = "arkaia_kenexpert_voiefer_start_v1",
    Arkaia_VoieFer_orbit_v1 = "arkaia_kenexpert_voiefer_orbit_v1",
    Arkaia_TKJ_MC_Raiton_Large_v2 = "arkaia_kenexpert_tkj_mc_raiton_large_v2",
    solve_mc_trail_raiton_add = "arkaia_kenexpert_mc_trail_raiton_add",
    ark_excalibur_doton_wall_floor = "arkaia_kenexpert_excalibur_doton_wall_floor",
    ark_excalibur_impact_burst = "arkaia_kenexpert_excalibur_impact_burst",
}
-- Fichiers .pcf livres (racine de particles/, charges par ark_particules).
X.PCF = {
    "arkaia_kenexpert_drill_editor_v2", "arkaia_kenexpert_excalibur_doton", "arkaia_kenexpert_excalibur_impact",
    "arkaia_kenexpert_expert_rearboost_v1", "arkaia_kenexpert_genin_arcs_trial_v3", "arkaia_kenexpert_kakunin_dash_v1",
    "arkaia_kenexpert_kakunin_stars_v2", "arkaia_kenexpert_kakunin_wall_v6", "arkaia_kenexpert_multiclonage",
    "arkaia_kenexpert_tkj_mc_raiton_large_v2", "arkaia_kenexpert_voie_fer_v1",
}
X.Materiau = {
    excalibur_halo = "slayn/arkaia/arkaia_ken_expert/excalibur_halo",
    excalibur_ribbon = "slayn/arkaia/arkaia_ken_expert/excalibur_ribbon",
    excalibur_flame = "slayn/arkaia/arkaia_ken_expert/excalibur_flame",
}
X.Modele = { excalibur_lame = "models/slayn/arkaia/arkaia_ken_expert/excalibur_lame.mdl" }

X.DeclarerClips()
-- LES GESTES QUI LAISSENT MARCHER (18 novembre 2026). Un geste de technique
-- pose le verrou d'actions (K.Start) ; le client en efface ZQSD et le saut.
-- Au sol, sans commande, on s'arrete net ; en sautant, l'elan continue : « au
-- sol tu es bloque, en sautant non ». Ces trois gestes ne deplacent pas le
-- joueur eux-memes, ils le laissent donc marcher (les frappes restent
-- retenues tant que la technique dure) :
--  · la Rafale (sa marche est deja bridee par move_speed, sv_expert_rafale.lua) ;
--  · l'allumage de la Voie du Fer ;
--  · le geste de fin de la Perceuse (la recuperation, apres la ruee).
K.MobileActions = K.MobileActions or {}
K.MobileActions.expert_rafale = true
K.MobileActions.expert_voie_fer = true
K.MobileActions.expert_perceuse_end = true
-- sh_techniques.lua a deja monte les gestes : on remonte, les clips experts
-- deviennent des actions « arkaia_ken_classic_action_<nom> » comme les autres.
if K.RegisterTechniqueClips then K.RegisterTechniqueClips() end

-- ── CONTROLE AU DEMARRAGE ─────────────────────────────────────────────────
--
-- Les sequences viennent du contenu Workshop : si l'article n'est pas monte ou
-- pas a jour, les techniques jouent dans le vide sans la moindre erreur. Le
-- premier personnage choisi apres le demarrage sert de temoin, une seule fois,
-- et la console dit combien de sequences le serveur trouve. Differe pour que le
-- modele du personnage soit pose.
if SERVER then
    local controle = false
    hook.Add("ARK_OnCharacterSelected", "ArkaiaKenExpertControleSequences", function(ply)
        if controle then return end
        timer.Create("ArkaiaKenExpertControleSequences", 3, 1, function()
            if controle or not IsValid(ply) or not ARK_ANIM_SeqID then return end
            controle = true
            local total, trouvees, manquantes = 0, 0, {}
            for suffixe in pairs(META) do
                total = total + 1
                if ARK_ANIM_SeqID(ply, X.Prefixe .. suffixe) >= 0 then
                    trouvees = trouvees + 1
                else
                    manquantes[#manquantes + 1] = suffixe
                end
            end
            if #manquantes > 0 then
                print(string.format("[Kenjutsu expert] animations : %d/%d sequences trouvees.", trouvees, total))
                table.sort(manquantes)
                print("[Kenjutsu expert] manquantes : " .. table.concat(manquantes, ", ", 1, math.min(#manquantes, 8)))
            end
        end)
    end)
end

