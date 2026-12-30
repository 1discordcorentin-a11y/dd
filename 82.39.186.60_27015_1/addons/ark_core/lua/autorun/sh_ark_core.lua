-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_core.lua
﻿-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("ark_core/sh_ark_log.lua")
if SERVER then
    AddCSLuaFile("ark_core/sh_ark_log.lua")
    AddCSLuaFile("autorun/client/cl_ark_server_context.lua")
end

local function log(message)
    if ARK_Log then
        ARK_Log(3, "CORE", message)
    else
        print(string.format("[ARK - Core System] %s", message))
    end
end

log("Initialisation...")

-- Pose par autorun/!!_sh_ark_carte.lua (map de prod courante : arkaia_v1_1 ou rp_arkaia_v2).
ARK_MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")

function ARK_GetMapFactions()
    return { ["Konoha"] = true, ["Kiri"] = true, ["Suna"] = true, ["Nukenin"] = true }
end

-- Le joueur est-il rendu invisible par une technique quelconque ?
-- A utiliser pour conditionner TOUT effet qui trahirait sa position (particule
-- attachee, son emis serveur, dust...). Il existe plusieurs invisibilites et chaque
-- site testait un sous-ensemble different : l'aura de charge chakra ne testait que
-- Ark_Invisible et trahissait donc l'Invisibilite Ninja de l'eclaireur.
function ARK_IsPlayerInvisible(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return ply:GetNWBool("Ark_Invisible", false)
        or ply:GetNWBool("Ark_EclaireurInvisible", false)
        or ply:GetNWBool("Ark_PalourdeInvisible", false)
        or ply:GetNWBool("Ark_IzunoInvisBlinkHidden", false)
        or ply:GetNWBool("Ark_ConvoiTombe", false)   -- à terre pendant un convoi
        or ply:GetNW2Bool("ArkFS_Ombre", false)      -- agent des forces spéciales dans l'ombre
        or ply:GetNWBool("Ark_StaffInvisible", false)   -- staff invisible hors noclip (ARK_PoserInvisibleStaff)
        -- Le staff en mode staff : invisible et hors du monde, aucune technique ne
        -- le vise ni ne trahit sa position (une trentaine passent par ici).
        or (ARK_EstModeStaff ~= nil and ARK_EstModeStaff(ply))
        -- Enferme dans un autre monde (Reclusion du Vide) : pour ce client, ou pour celui qui cherche une cible.
        or (ARK_MONDES ~= nil and ARK_MONDES.N ~= 0
            and (CLIENT and ARK_MondeCache(ply) or SERVER and ARK_MONDES.SepareAppelant(ply)))
        -- Duel Mugen NON isole (monde_mugen_isole a 0) : pour ce client, dans l'autre monde que lui (mugen_reclusion.lua)
        or (CLIENT and ARK_MugenCache ~= nil and ARK_MugenCache(ply, LocalPlayer()))
end

-- report-bug #38 (Kanban #1196), 22/12 : une aura de boost (Voie du fer, Armure de cristal Shoton, Paumes agiles Hyuga)
-- trahissait le joueur invisible. LA REGLE COMMUNE : aucune aura ni effet porte (particules accrochees a lui ou a ce
-- qui lui est accroche, halos, lumieres) ne se dessine sur un joueur invisible, forces speciales et mode staff compris,
-- ni pour les autres ni pour lui-meme (son propre corps est cache a ses yeux aussi : son aura ne doit pas faire croire
-- qu'on le voit). Tout ce qui dessine une aura sur un joueur pose cette question.
--   client : invisible (toutes les invisibilites, mondes separes compris) ou endormi pour ce client ;
--   serveur : seulement ce qui vaut pour tous (drapeaux, mode staff), car un geste serveur se voit chez tous.
-- Les particules creees par le Lua du client (autorun/client/cl_ark_auras_invisibles.lua) et les info_particle_system
-- accroches par le serveur (autorun/server/sv_ark_auras_invisibles.lua) passent deja par la : rien a faire pour elles.
function ARK_AuraCachee(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if CLIENT then return ply:IsDormant() or ARK_IsPlayerInvisible(ply) end
    -- les memes drapeaux que ARK_IsPlayerInvisible, sans les mondes (scripts/banc_auras_invisibles.lua compare les deux
    -- listes : un drapeau ajoute la-haut doit l'etre ici)
    return ply:GetNWBool("Ark_Invisible", false)
        or ply:GetNWBool("Ark_EclaireurInvisible", false)
        or ply:GetNWBool("Ark_PalourdeInvisible", false)
        or ply:GetNWBool("Ark_IzunoInvisBlinkHidden", false)
        or ply:GetNWBool("Ark_ConvoiTombe", false)
        or ply:GetNW2Bool("ArkFS_Ombre", false)
        or ply:GetNWBool("Ark_StaffInvisible", false)
        or (ARK_EstModeStaff ~= nil and ARK_EstModeStaff(ply))
end

-- LE STAFF QUE LES JOUEURS NE VOIENT PAS (23/12/2026) : en mode staff (noclip), ou invisible sans noclip (bouton du menu
-- staff, commandes cloak et admin de SAM). A lire partout ou l'on demandait seulement « est-il en mode staff ? » pour
-- savoir s'il faut le MONTRER. L'immunite (degats, controles) reste a ARK_EstModeStaff : etre invisible ne protege pas.
function ARK_StaffCache(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    return ply:GetNWBool("ARK_InStaffMode", false) or ply:GetNWBool("Ark_StaffInvisible", false)
end

if SERVER then
    -- Seul endroit qui pose cet etat ; appele par cloak()/uncloak() de SAM, au moment du geste. Le drapeau le retire des
    -- voisins forces, des auras et des detections ; ARK_FS.Transmission (sv_fs.lua) coupe l'envoi de son entite, de ses
    -- armes et de ce qui lui est accroche aux joueurs, et rend tout quand le drapeau tombe.
    ARK_STAFF_INVISIBLES = ARK_STAFF_INVISIBLES or {}   -- [ply] = true ; lu par les sons (sv_staffmode.lua)
    function ARK_PoserInvisibleStaff(ply, cache)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        cache = cache == true
        ARK_STAFF_INVISIBLES[ply] = cache or nil
        if ply:GetNWBool("Ark_StaffInvisible", false) ~= cache then ply:SetNWBool("Ark_StaffInvisible", cache) end
        local T = ARK_FS and ARK_FS.Transmission
        if T and T.Actualiser then T.Actualiser(ply) end
    end
    hook.Add("PlayerDisconnected", "ARK_StaffInvisible_Oubli", function(ply) ARK_STAFF_INVISIBLES[ply] = nil end)
end

-- Le corps de ce joueur est-il cache ou remplace (invisible, sous terre, liquefie, dans la brume, en essaim, en bete) ?
-- A lire avant de dessiner ce qui le SUIT : animal, familier, empreintes de pas, lueur de lame. Sans ca, un decor
-- trahissait un joueur que personne ne voit (16/12/2026). Fonction a part : une trentaine de techniques se servent de
-- ARK_IsPlayerInvisible pour choisir leurs cibles, l'elargir changerait le jeu.
local CORPS_CACHE = {
    "TaupeDoton_Underground", "Hozuki_Liquefaction_Active", "Ark_KaraBrumeHidden", "Ark_KamuiIntangActive",
    "Ark_AburameEssaim", "Ark_BirdMorph", "Ark_IsCat", "Ark_ItachiCrowForm", "Ark_KamuiActive",
    "ArkNuee",
}
function ARK_CorpsCache(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply.ArkCosmetiquesCaches or ARK_IsPlayerInvisible(ply) then return true end
    for i = 1, #CORPS_CACHE do
        if ply:GetNWBool(CORPS_CACHE[i], false) then return true end
    end
    return false
end

-- Un menu peut-il proposer ce joueur (inviter, faire payer, verbaliser...) ? La regle du menu contextuel (Slayn,
-- 24/11/2026 : un joueur invisible n'est pas ciblable), au meme endroit pour tous les menus. A poser a l'affichage, au
-- clic et dans le receveur, qui repond alors comme pour un joueur trop loin.
-- Une bete pilotee (ArkCosmetiquesCaches) se voit : elle reste proposee. Cote client, un joueur endormi n'a plus que sa
-- derniere position connue.
function ARK_MenuPeutMontrer(p)
    if not IsValid(p) or not p:IsPlayer() or ARK_IsPlayerInvisible(p) then return false end
    for i = 1, #CORPS_CACHE do
        if p:GetNWBool(CORPS_CACHE[i], false) then return false end
    end
    return not (CLIENT and (p:IsDormant() or (ARK_HakkeCache ~= nil and ARK_HakkeCache(p))
        or (ARK_GenjutsuCache ~= nil and ARK_GenjutsuCache(p))))
end

--- Un oeil de la lignee Hyuga est-il OUVERT sur ce joueur ?
---
--- Le Byakugan et le Tenseigan sont deux pupilles distinctes, chacune avec son
--- drapeau. Mais tout ce qui decoule de la LIGNEE — le jûken, la fermeture des
--- tenketsu, les paumes, la rotation, la vision des silhouettes — vaut pour les
--- deux : le Tenseigan est un Byakugan accompli, pas un Byakugan emprunte.
---
--- Avant, le Tenseigan LEVAIT `Hyuga_ByakuganActive` pour heriter de tout ca.
--- Ca marchait, mais ca en faisait un imposteur : impossible de distinguer les
--- deux pupilles, impossible d'interdire leur cumul, et refermer l'une pouvait
--- arracher l'autre. Les verrous de jeu passent donc par cette question-ci, qui
--- se moque de savoir LAQUELLE est ouverte.
function ARK_HyugaVisionActive(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if SERVER then
        if ply.Hyuga_ByakuganActive or ply.Ark_TenseiganActive then return true end
    end
    return ply:GetNWBool("Hyuga_ByakuganActive", false)
        or ply:GetNWBool("Ark_TenseiganActive", false)
end

ARK_NET_ANTISPAM = ARK_NET_ANTISPAM or {}

if SERVER and not ARK_NET_ANTISPAM.Receive then
    ARK_NET_ANTISPAM.Receive = function(messageName, callback)

        net.Receive(messageName, callback)
    end
end

local CoreFiles = {

    {path = "ark_core/netvar/sh_ark_netvar.lua", realm = "shared"},
    {path = "ark_core/netvar/sv_ark_netvar.lua", realm = "server"},
    {path = "ark_core/netvar/sv_ark_nw_budget.lua", realm = "server"},
    {path = "ark_core/netvar/cl_ark_netvar.lua", realm = "client"},
    {path = "ark_core/netvar/sh_ark_retour_pvs.lua", realm = "shared"},   -- une seule demande pour qui revient a l'ecran
    {path = "ark_core/netvar/sh_ark_corps.lua", realm = "shared"},   -- visage des clones et faux corps

    {path = "ark_core/sh_ark_coordinates.lua", realm = "shared"},

    -- Mondes separes (Reclusion du Vide) : qui est a l'ecart de qui. Avant les degats, les controles et la vitesse.
    {path = "ark_core/mondes/sh_mondes.lua", realm = "shared"},
    {path = "ark_core/mondes/sv_mondes.lua", realm = "server"},
    {path = "ark_core/mondes/cl_mondes.lua", realm = "client"},

    -- Compteur de references de Ark_BlockActions.
    -- Charge TOT et volontairement hors du bloc cc/ plus bas : ses consommateurs
    -- (hp/sv_hp.lua, channel/sh_channel.lua, puis tous les addons de techniques)
    -- sont charges apres. Un fichier absent de ce manifeste n'est JAMAIS inclus
    -- et le helper serait nil partout sans le moindre message d'erreur.
    {path = "ark_core/cc/sh_ark_block_actions.lua", realm = "server"},

    {path = "ark_core/grades/sh_grades.lua", realm = "shared"},
    {path = "ark_core/grades/sv_grades.lua", realm = "server"},
    {path = "ark_core/grades/sv_grades_secure.lua", realm = "server"},
    {path = "ark_core/grades/sv_grades_sql.lua", realm = "server"},
    {path = "ark_core/grades/sh_village_management.lua", realm = "shared"},
    -- Avant sv_village_logic et sv_grade_staff_override : tous deux appellent
    -- ARK_GetPromoteCooldown. Ils le font derriere un garde `and`, donc sans
    -- cette ligne le manifeste ne plantait pas — il rendait la fonctionnalite
    -- SILENCIEUSEMENT inerte : le hub reglait des delais que le jeu ignorait.
    {path = "ark_core/grades/sv_grade_cooldown_sync.lua", realm = "server"},
    {path = "ark_core/grades/sv_village_logic.lua", realm = "server"},
    {path = "ark_core/grades/sv_grade_staff_override.lua", realm = "server"},
    {path = "ark_core/grades/cl_village_ui.lua", realm = "client"},

    {path = "ark_core/sh_vip_config.lua", realm = "shared"},
    {path = "ark_core/sv_vip_config_secure.lua", realm = "server"},
    {path = "ark_core/sv_vip_helper.lua", realm = "server"},

    {path = "ark_core/hp/sh_hp.lua", realm = "shared"},
    {path = "ark_core/hp/sv_hp.lua", realm = "server"},
    {path = "ark_core/hp/cl_ko_defeat_overlay.lua", realm = "client"},
    {path = "ark_core/hp/cl_ko_pain_pp_vignette.lua", realm = "client"},

    {path = "ark_core/identity/sh_rp_display.lua", realm = "shared"},
    {path = "ark_core/identity/sv_nom_affiche.lua", realm = "server"},

    {path = "ark_core/chakra/sh_chakra.lua", realm = "shared"},
    {path = "ark_core/chakra/sv_chakra.lua", realm = "server"},

    {path = "ark_core/hud/cl_hide_default.lua", realm = "client"},
    {path = "ark_core/hud/cl_foot_circle.lua", realm = "client"},

    {path = "ark_core/death/sh_death.lua", realm = "shared"},

    {path = "ark_core/revive/sh_revive.lua", realm = "shared"},
    {path = "ark_core/revive/sv_revive.lua", realm = "server"},
    {path = "ark_core/revive/cl_revive.lua", realm = "client"},

    {path = "ark_core/characters/sv_effect_cleanup.lua", realm = "server"},
    {path = "ark_core/characters/sv_character_apply.lua", realm = "server"},
    {path = "ark_core/characters/sv_money_absent.lua", realm = "server"},

    {path = "ark_core/faim/sv_faim.lua", realm = "server"},
   {path = "ark_core/faim/cl_faim.lua", realm = "client"},

    {path = "ark_core/oxygen/sv_underwater_oxygen.lua", realm = "server"},
    {path = "ark_core/oxygen/cl_underwater_fx.lua", realm = "client"},
    {path = "ark_core/oxygen/sv_swim_anim.lua", realm = "server"},

    {path = "ark_core/levels/sv_levels.lua", realm = "server"},
    {path = "ark_core/levels/sv_xp_activite.lua", realm = "server"},
    {path = "ark_core/levels/cl_xp_activite.lua", realm = "client"},
    {path = "ark_core/levels/sv_tokens.lua", realm = "server"},
    {path = "ark_core/levels/sv_skills_reset.lua", realm = "server"},

    {path = "ark_core/afk/sv_afk.lua", realm = "server"},

    {path = "ark_core/cam/sh_ark_camera_bornes.lua", realm = "shared"},
    {path = "ark_core/cam/cl_ark_ecran_vide.lua", realm = "client"},
    {path = "ark_core/cam/cl_ark_camera.lua", realm = "client"},
    {path = "ark_core/cam/cl_ark_camera_menu.lua", realm = "client"},
    {path = "ark_core/cam/cl_ark_corps_pp.lua", realm = "client"},
    {path = "ark_core/cam/cl_ark_cinematic.lua", realm = "client"},

    {path = "ark_core/movement_cd/sv_movement_cd.lua", realm = "server"},
    {path = "ark_core/movement_cd/cl_movement_cd.lua", realm = "client"},

    {path = "ark_core/double_saut/sh_jump_shared.lua", realm = "shared"},
    {path = "ark_core/double_saut/sv_jump_server.lua", realm = "server"},
    {path = "ark_core/double_saut/cl_jump_client.lua", realm = "client"},

    {path = "ark_core/saut_chakra/sv_saut_chakra.lua", realm = "server"},
    {path = "ark_core/saut_chakra/cl_saut_chakra.lua", realm = "client"},

    {path = "ark_core/speed/sv_speed.lua", realm = "server"},


    {path = "ark_core/commandc/sv_chat.lua", realm = "server"},
    {path = "ark_core/commandc/cl_chat.lua", realm = "client"},
    {path = "ark_core/repli/cl_repli.lua", realm = "client"},

    {path = "ark_core/notifications/sv_notifications.lua", realm = "server"},
    {path = "ark_core/notifications/cl_notifications.lua", realm = "client"},

    {path = "ark_core/crosshair/cl_crosshair.lua", realm = "client"},

    {path = "ark_core/naruto_run/sv_naruto_run.lua", realm = "server"},
    {path = "ark_core/naruto_run/cl_naruto_run.lua", realm = "client"},
    {path = "ark_core/naruto_run/cl_motion_blur_chakra_run.lua", realm = "client"},

    -- Joueur ou mannequin d'entrainement : le choix des victimes des
    -- techniques « joueurs seulement » (ARK_EstCibleCombat, ARK_CiblesCombat).
    {path = "ark_core/combat/sh_cibles_combat.lua", realm = "shared"},
    {path = "ark_core/combat/sv_damage.lua", realm = "server"},
    {path = "ark_core/combat/sv_remise_a_neuf.lua", realm = "server"},
    {path = "ark_core/combat/cl_damage.lua", realm = "client"},
    {path = "ark_core/combat/cl_degats_recap.lua", realm = "client"},
    {path = "ark_core/combat/cl_ressenti.lua", realm = "client"},
    {path = "ark_core/combat/cl_combo_hud.lua", realm = "client"},

    {path = "ark_core/deplacement/sv_deplacement.lua", realm = "server"},
    {path = "ark_core/deplacement/cl_deplacement.lua", realm = "client"},
    {path = "ark_core/deplacement/sv_dash.lua", realm = "server"},
    {path = "ark_core/deplacement/cl_dash.lua", realm = "client"},
    {path = "ark_core/deplacement/sv_roulade.lua", realm = "server"},

    {path = "ark_core/teleport/sv_faction_teleport.lua", realm = "server"},

    {path = "ark_core/equilibrage/sh_equilibrage.lua", realm = "shared"},
    -- Ne lit les arbres qu'a la premiere question : l'ordre de chargement
    -- vis-a-vis des addons de jutsu n'a donc aucune importance.
    {path = "ark_core/sh_ark_retirees.lua", realm = "shared"},
    {path = "ark_core/cc/sh_ark_cc.lua", realm = "shared"},
    -- Budget d'etourdissement partage par TOUS les chemins de stun. Charge apres
    -- ARK_CC : les deux se lisent a l'execution, l'ordre n'est qu'une question
    -- de lisibilite.
    {path = "ark_core/cc/sh_ark_stun_resilience.lua", realm = "shared"},
    {path = "ark_core/cc/sh_ark_absolute.lua", realm = "shared"},
    {path = "ark_core/cc/sh_ark_knockback.lua", realm = "server"},

    {path = "ark_core/stun/sh_stun.lua", realm = "shared"},
    {path = "ark_core/stun/cl_stun.lua", realm = "client"},

    {path = "ark_core/combat_styles/sh_combat_styles.lua", realm = "shared"},

    -- Art de combat : Taijutsu OU Kenjutsu. A ne pas confondre avec
    -- combat_styles ci-dessus, qui est un autre concept (bonus passifs) et ne
    -- persiste rien. Les deux partagent seulement la colonne ark_combat_style.
    {path = "ark_core/combat_art/sh_combat_art.lua", realm = "shared"},
    {path = "ark_core/combat_art/sv_combat_art_migration.lua", realm = "server"},

    -- Mode d'une technique a tiroir (soin OU degats), persiste par personnage.
    {path = "ark_core/jutsu_mode/sh_jutsu_mode.lua", realm = "shared"},

    {path = "ark_core/channel/sh_channel.lua", realm = "shared"},
    -- Actions de jeu de role (manger, s'habiller, former une escouade).
    -- Apres la canalisation : elle s'appuie dessus.
    {path = "ark_core/rp_actions/sh_rp_action.lua", realm = "shared"},
    {path = "ark_core/rp_actions/cl_rp_bar.lua", realm = "client"},

    {path = "ark_core/builder/cl_builder.lua", realm = "client"},
    {path = "ark_core/builder/sv_builder.lua", realm = "server"},

    {path = "ark_core/zoneentrainement/sv_tool.lua", realm = "server"},
    {path = "ark_core/zoneentrainement/sh_tool.lua", realm = "shared"},

    {path = "ark_core/money/sv_ryos_income.lua", realm = "server"},
    {path = "ark_core/money/sv_drop_money.lua", realm = "server"},

    {path = "ark_core/sv_flashlight_disable.lua", realm = "server"},

    {path = "ark_core/position_recovery/sv_position_recovery.lua", realm = "server"},

    {path = "ark_core/duration_hud/sv_duration_hud.lua", realm = "server"},
    {path = "ark_core/duration_hud/cl_duration_hud.lua", realm = "client"},

    {path = "ark_core/blackscreen/sv_blackscreen.lua", realm = "server"},
    {path = "ark_core/blackscreen/cl_blackscreen.lua", realm = "client"},
    {path = "ark_core/hud/cl_player_marks_stack.lua", realm = "client"},
    {path = "ark_core/hud/cl_ark_label3d.lua", realm = "client"},

    {path = "ark_core/carry/sh_carry.lua", realm = "shared"},
    {path = "ark_core/carry/sv_carry.lua", realm = "server"},
    {path = "ark_core/carry/cl_carry.lua", realm = "client"},

    {path = "ark_core/hud/cl_orientation_bar.lua", realm = "client"},

    {path = "ark_core/kill_hud/sv_kill_hud.lua", realm = "server"},
    {path = "ark_core/kill_hud/cl_kill_hud.lua", realm = "client"},

    {path = "ark_core/context_menu/cl_context.lua", realm = "client"},

    {path = "ark_core/warn/sv_warn.lua", realm = "server"},
    {path = "ark_core/warn/cl_warn.lua", realm = "client"},

    {path = "ark_core/streamer_mode/sh_streamer_mode.lua", realm = "shared"},
    {path = "ark_core/streamer_mode/sv_streamer_mode.lua", realm = "server"},
    {path = "ark_core/streamer_mode/cl_streamer_mode.lua", realm = "client"},
}

-- Chargement isolé par fichier : un fichier en erreur (syntaxe, runtime au
-- load, ou absent) est journalisé puis IGNORÉ — il ne doit JAMAIS interrompre
-- le chargement des fichiers suivants (sinon tout le core casse et les joueurs
-- restent bloqués au chargement du personnage). L'erreur exacte + le fichier
-- fautif sont imprimés en console pour diagnostic.
local function loadFile(entry)
    local ok, err = pcall(function()
        if entry.realm == "shared" then
            include(entry.path)
            if SERVER then AddCSLuaFile(entry.path) end
        elseif entry.realm == "client" then
            if SERVER then
                AddCSLuaFile(entry.path)
            else
                include(entry.path)
            end
        elseif entry.realm == "server" and SERVER then
            include(entry.path)
        end
    end)

    if ok then
        log(string.format("Chargé : [%s] %s", entry.realm, entry.path))
    else
        log(string.format("ERREUR (ignoree) [%s] %s : %s", entry.realm, entry.path, tostring(err)))
        ErrorNoHaltWithStack(string.format("[ARK Core] Echec chargement de %s -> %s", entry.path, tostring(err)))
    end
end

for _, entry in ipairs(CoreFiles) do
    loadFile(entry)
end

log("Addon Core System initialisé.")

