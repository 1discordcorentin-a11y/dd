-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cam/cl_ark_ecran_vide.lua
-- ─────────────────────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ─────────────────────────────────────────────────────────────────────────────

-- L'ÉCRAN VIDE (10/12/2026) : le quatrième état du mode cinéma (F6). Ni bandes noires, ni HUD, ni
-- chat, ni noms, ni notifications. Ouvert à tous les joueurs. Le cycle de F6 est dans cl_ark_camera.lua.
--
-- PAS D'AVANTAGE EN COMBAT. Couper tout HUDPaint (comme l'outil de tournage du staff) effacerait aussi
-- l'encre, la boue, les flashs, l'œil crevé, les voiles de genjutsu : F6 deviendrait une triche. On cache donc
-- une LISTE de simples affichages. Tout ce qui n'y est pas reste dessiné, un écran ajouté demain compris.
--
-- METTRE UN NOM DANS LA LISTE : seulement une jauge, un texte d'aide, un repère ou une annonce, et seulement si la
-- fonction ne fait QUE dessiner (l'écouteur de la frontière lance aussi la connexion à l'autre serveur).
-- Un écouteur qui mêle un effet et un affichage n'y va pas : il teste lui-même `_G.ARK_ECRAN_VIDE` après l'effet.
-- Ce qui se dessine hors HUDPaint (noms et barres 3D, PostRenderVGUI) teste `ArkCam.Propre` (ark_tournage).

if SERVER then return end

local NOM = "ARK_EcranVide"

local CACHES = {
    -- combat : jauges, charges, recharges, chiffres
    "ARK_Combo_HUD", "ARK_ComboHUD_Draw", "ARK_RenderDamageNumbers", "ARK_DrawKillHUD", "ArkXP_Gains",
    "ttt_dmgdirect_HUDPaint", "ARK_DrawDurationHUD", "ARK_DrawMovementCD", "ARK_BuffHUD", "Ark_CastBar",
    "ARK_Channel_Bar", "ARK_KUNAI_HUD", "ARK_Kenjutsu_AbilityHUD", "ARK_Craft_EnduitCharges", "ARK_BOSS_HealthBar",
    "ArkChastiefol_Combo", "ArkDagues_Ecran", "ArkLamesAilees_Combo", "ArkMiroir_HUD", "ArkRita_Indications",
    "ArkaiaKenClassic_FauconAim", "ArkMin_KDF_HUD", "ARK_Battle_HUD", "ARK_Battle_Annonce",

    -- techniques : état, portée, aide
    "Sharingan_SeeEnemyJutsu", "ARK_Eclaireur_DetectionESP", "ARK_Class_HealingIndicator", "Hyuga_Regard_Aide",
    "SenjuSennin_Arrows", "ARK_Yamanaka_CasterWarn", "ARK_HoshigakiInstinct_Wallhack",
    "ARK_HoshigakiMeta_PredatorHUD", "Ark_KatonSkills_HUD", "Ark_VM_ChargeBar", "Ark_ParadeMugen_AbsorptionBar",
    "Ark_Izuno_RollStatusHUD", "ARK_Tenseigan_HUD", "ARK_MultiClonage_DistanceBar", "ARK_Ohirume_HUD",
    "Ark_Sokuton_Cinetic_ChargeHUD", "ArkHokai_Interface", "ArkEnfants_SceauHUD", "ArkAburame_Mouchard",
    "ArkAburame_ParasitesAide", "ARK_Barriere_IntrusFleches",

    -- formes, montures, invocations : PV et bandeaux
    "ArkSPBar_Draw", "Ark_Spider_FormePV_HUD", "Ark_ToadGiant_FormePV_HUD", "Ark_SerpentGiant_FormePV_HUD",
    "Ark_Taureau_PV_sub_invocation_taureau", "Ark_Kurama_HP_sub_kurama_transformation", "Ark_EnmaForm_Barre",
    "Ark.Isobu.HUD", "Ark.Isobu.InvocText", "Ark.Shukaku.HUD", "Ark.Shukaku.InvocText", "ArkMatForme_Pv",
    "ArkMatForme_Bandeau", "Ark_CloneMedecin_HUD", "Ark_Salamandre_PV", "Ark_Scorpion_PV",
    "ARK_Karatachi_Monture_HUD",

    -- guerre, drapeaux, escouade, missions, zones
    "ARK_Guerre_HUD", "ARK_Guerre_Reperes", "ARK_FlagOps_HUD", "ARK_FlagOuverture", "ARK_Strategy_Objective",
    "ARK_Convoi_Client", "ARK_Escouade_PingDraw", "ARK_Bell_DrawMessages", "ARK_DrawRetreatHUD",
    "ARK_Lawless_Message", "ARK_ZP_Affichage", "ARK_Mission_Terrain_Repere", "ARK_MISSIONS_DrawTracker",
    "ARK_MISSIONS_DrawNotifications", "Ark_Assassin_NukeninProximityHUD",

    -- vie du village : métiers, académie, hôpital, police, enchères
    "ARK_RPAction_Bar", "ARK_Recolte_HUD", "ArkCuisine_Suivi", "ArkPeche_Toasts", "ArkPeche_Reperes",
    "ARK_Academie_ActiviteBandeau", "ARK_Academie_MainsLevees", "ARK_Academie_ParoleHUD", "ARK_Med_BedView",
    "ARK_Medical_PoisonPilule", "ARK_MED_Detresse", "ArkPolice_Cuffs_HUD", "ArkPolice_HUD", "ArkAuction_LookPrompt",
    "ArkAuction_Toasts", "ArkChestV2_Toasts", "ArkPaper_UsePrompt", "ArkChess_MiseVisee", "ARK_Avent_Toast",
    "ARK_Accueil_Suivi", "ARK_Accueil_Guide", "ARK_Accueil_Invite",

    -- voix, diffusion, tickets
    "ARK_VOICE_DrawRangeIndicator", "ARK_VOICE_DrawSelfTalkIcon", "ARK_VOICE_RadioStatusHUD", "ARK_Streamer_HUD",
    "ARK_TICKET_DrawNotifications", "ARK_TICKET_DrawHUDNotifications",
}

-- Éléments du moteur. Jamais `CHudGMod` : c'est lui qui appelle HUDPaint, donc les effets des techniques.
local MOTEUR = {
    CHudChat = true, CHudCrosshair = true, CHudHistoryResource = true, CHudHintDisplay = true, CHudMessage = true,
    CHudDeathNotice = true, CHudWeapon = true, CHudWeaponSelection = true, CHudTrain = true, CHudVehicle = true,
    CHudZoom = true, CHudSuitPower = true, CHudSquadStatus = true, CHudGeiger = true, CHudCloseCaption = true,
    NetGraph = true,
}

_G.ARK_ECRAN_VIDE = _G.ARK_ECRAN_VIDE or false

-- [nom] = enveloppe posée / fonction d'origine. Gardé au rechargement du fichier : sinon on envelopperait l'enveloppe.
local E = _G.ARK_ECRAN_VIDE_ETAT or { poses = {}, origine = {} }
_G.ARK_ECRAN_VIDE_ETAT = E

-- L'enveloppe relit l'état à chaque appel : même restée en place par accident, elle redessine dès la sortie.
local function Envelopper(f)
    return function(...)
        if _G.ARK_ECRAN_VIDE then return end
        return f(...)
    end
end

-- Écriture directe dans la table vivante, jamais hook.Add : la place de l'écouteur ne change pas. Refait à chaque image
-- du mode : plusieurs écouteurs sont posés et retirés en cours de partie (zone paisible, aide du Byakugan…).
local function Cacher()
    local t = hook.GetTable().HUDPaint
    if not t then return end
    for i = 1, #CACHES do
        local nom = CACHES[i]
        local f = t[nom]
        if f ~= nil and f ~= E.poses[nom] then
            local e = Envelopper(f)
            E.origine[nom], E.poses[nom] = f, e
            t[nom] = e
        end
    end
end

-- Un écouteur retiré ou remplacé pendant le mode n'est plus le nôtre : on ne l'écrase pas.
local function Rendre()
    local t = hook.GetTable().HUDPaint
    for nom, e in pairs(E.poses) do
        if t and t[nom] == e then t[nom] = E.origine[nom] end
    end
    E.poses, E.origine = {}, {}
end

--- Un écran de personnage est-il ouvert (sélection, animateur, création, chirurgien) ?
local function EcranDePersonnage()
    return IsValid(_G.ARK_CharacterSelectMenu) or IsValid(_G.ARK_AnimatorMenu)
        or (ArkCreator ~= nil and IsValid(ArkCreator._frame)) or _G.ARK_SurgeonInWorld == true
end

-- Le mode s'arrête seul à la mort, devant un écran de personnage, ou si un autre écran a coupé le cinéma.
-- Au KO il reste : l'écran de KO se dessine par-dessus.
local function Veiller()
    local lp = LocalPlayer()
    local perso = EcranDePersonnage()
    if perso or not _G.ARK_CINEMA_ACTIVE or not IsValid(lp) or not lp:Alive() then
        ARK_CinemaFinVide(perso)
        return
    end
    Cacher()
end

local function MasquerMoteur(nom)
    if MOTEUR[nom] then return false end
end

--- Entre ou sort de l'écran vide. Appelé par le cycle du mode cinéma, jamais directement par une touche.
function ARK_EcranVide(oui)
    oui = oui == true
    if oui == _G.ARK_ECRAN_VIDE then return end
    _G.ARK_ECRAN_VIDE = oui
    if oui then
        hook.Add("Think", NOM, Veiller)
        hook.Add("HUDShouldDraw", NOM, MasquerMoteur)
        Cacher()
    else
        hook.Remove("Think", NOM)
        hook.Remove("HUDShouldDraw", NOM)
        Rendre()
    end
    if ArkCam and ArkCam.MajPropre then ArkCam.MajPropre() end
end

