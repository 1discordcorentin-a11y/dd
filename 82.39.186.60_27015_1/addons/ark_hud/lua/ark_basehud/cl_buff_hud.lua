-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_buff_hud.lua
-- ───────────────────────────────────────────────────────────────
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

-- HUD des ETATS ACTIFS (buffs / passifs / transformations / debuffs subis).
-- Ancre en BAS-DROITE (cote oppose au HUD principal bas-gauche). Une tuile epuree
-- par etat actif, alignees horizontalement, croissance vers la gauche. Seuls les
-- etats reellement actifs s'affichent -> pas de clutter. Icone pour la pupille,
-- sinon un code court dans la couleur d'accent.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

surface.CreateFont("ArkBuffHUD_Code", { font = "Poppins", size = math.max(11, ScrH() / 1080 * 15), weight = 700, antialias = true, extended = true })
surface.CreateFont("ArkBuffHUD_Sub",  { font = "Poppins", size = math.max(9,  ScrH() / 1080 * 11), weight = 500, antialias = true, extended = true })
-- LE COMPTE A REBOURS DES TUILES. Chasse fixe : un chiffre qui change de
-- largeur fait trembler toute la rangee.
surface.CreateFont("ArkBuffHUD_Time", { font = "Chakra Petch", size = math.max(9, ScrH() / 1080 * 13), weight = 600, antialias = true, extended = true })

-- Couleurs d'accent par categorie.
local C_PUPIL   = Color(220, 60, 60)    -- pupilles / dojutsu
local C_INVULN  = Color(90, 210, 235)   -- invulnerabilite / intangible
local C_TRANSFO = Color(180, 110, 235)  -- transformations
local C_BUFF    = Color(90, 220, 120)   -- buffs offensifs / defensifs
local C_HEAL    = Color(120, 235, 150)  -- soin / regen
local C_BLEED   = Color(180, 30, 40)    -- saignement
local C_DEBUFF  = Color(240, 160, 60)   -- CC / debuffs subis
local C_STEALTH = Color(190, 195, 205)  -- invisibilite
local C_RES     = Color(235, 205, 90)   -- charges / ressources
local COL_TIME  = Color(232, 236, 244)  -- le compte a rebours des tuiles

-- Glyphe dessine (procedural) par categorie, utilise quand aucune icone materielle
-- n'est dispo -> plus jamais de code texte brut a l'ecran.
local GLYPH_BY_COLOR = {
    [C_PUPIL]   = "eye",
    [C_INVULN]  = "shield",
    [C_TRANSFO] = "star",
    [C_BUFF]    = "chevron",
    [C_HEAL]    = "cross",
    [C_BLEED]   = "drop",
    [C_DEBUFF]  = "warn",
    [C_STEALTH] = "ghost",
    [C_RES]     = "diamond",
}

-- Cache Material (evite le Material() par frame). Retourne nil si absent/erreur.
-- Les stems d'icone des configs (ex "ark_clan/uchiha/ark_1tomo") sont SANS extension
-- alors que l'asset reel est un .png -> on reessaie donc avec ".png" si le chemin brut
-- echoue (c'est ce qui cassait l'icone de la pupille = repli texte "EYE").
local matCache = {}
local function GetMat(path)
    if not path or path == "" then return nil end
    local m = matCache[path]
    if m == nil then
        m = Material(ARK_JutsuIconPath(path))
        if m:IsError() and not string.find(path, "%.%w+$") then
            m = Material(path .. ".png", "smooth")
        end
        if m:IsError() then m = false end
        matCache[path] = m
    end
    return m or nil
end

--- Le code court d'un etat d'alchimie, pris a sa configuration.
---
--- LE CHIFFRE NE S'ECRIT PAS DEUX FOIS. `-20%` vient de `reduction_soins` ; le
--- second argument n'est qu'un repli au cas ou l'artisanat ne serait pas charge,
--- et il vaut ce que la configuration vaut aujourd'hui.
local function CodeAlch(id, repli)
    local A = ARK_CRAFT and ARK_CRAFT.ALCHIMIE
    return (A and A.CodeHUD and A.CodeHUD(id)) or repli
end

local function nwB(ply, name) return ply:GetNWBool(name, false) end
local function nwFloatActive(ply, name) return ply:GetNWFloat(name, 0) > CurTime() end
local function nwIntPos(ply, name) return ply:GetNWInt(name, 0) > 0 end

-- Liste des etats. active(lp) -> bool. icon = chemin material optionnel. code = texte
-- de repli (2-4 lettres). Ordre = ordre d'affichage (droite -> gauche).
-- Icone manquante -> repli sur le code texte (aucun crash). Flag NW inconnu -> l'etat
-- ne s'affiche juste jamais. Les etats groupent plusieurs flags "famille" en OR pour
-- limiter le nombre de tuiles (une seule tuile par concept).
local STATES = {
    -- Pupille (icone dediee via le helper existant, gere tomoe + MS)
    { id = "pupil", color = C_PUPIL, code = "EYE",
      active = function(lp)
          if ARK_SharinganSlotIcon then
              local _, on = ARK_SharinganSlotIcon(lp)
              if on then return true end
          end
          return nwB(lp, "SharinganActive") or ARK_HyugaVisionActive(lp)
              or nwB(lp, "MugenPupilsActive") or nwB(lp, "KibutsujiPupilleActive")
              or nwB(lp, "KetsuryuganActive") or nwB(lp, "Ark_ItachiMSJ_Active")
              or nwB(lp, "Ark_SasukeMSJ_Active") or nwB(lp, "Ark_IndraMSJ_Active")
              or nwB(lp, "Ark_ObitoMSJ_Active") or nwB(lp, "Ark_SaradaMSJ_Active")
              or nwB(lp, "Ark_ShisuiMSJ_Active") or nwB(lp, "Ark_IzunoPupilleActive")
      end,
      icon = function(lp)
          if ARK_SharinganSlotIcon then
              local path = ARK_SharinganSlotIcon(lp)
              if path then return path end
          end
          -- Repli generique pour les pupilles non-Uchiha (Byakugan, Ketsuryugan, Mugen...)
          return "ark_icons/ark_sharingan.png"
      end },

    -- Invulnerabilite / intangibilite
    { id = "invuln", color = C_INVULN, code = "INV",
      active = function(lp) return nwB(lp, "Ark_JashinRitualActive") or nwB(lp, "Ark_KamuiIntangActive")
          or nwB(lp, "Ark_KamuiIntangModeActive") or nwB(lp, "Hozuki_Liquefaction_Active")
          or nwB(lp, "Ark_FutonBarriereVent") or nwFloatActive(lp, "Ark_TempCCImmuneUntil") end },

    -- Transformations / modes
    { id = "susano",   color = C_TRANSFO, code = "SUS",   icon = "ark_icons/ark_susano.png",   active = function(lp) return nwB(lp, "SusanooActive") or nwB(lp, "SusanooParfaitActive") or nwB(lp, "SusanoParfaitActive") end },
    { id = "golem",    color = C_TRANSFO, code = "GOL",   icon = "ark_nature/doton/ark_doton_dragon_s.png", active = function(lp) return nwB(lp, "Ark_IsGolem") or nwB(lp, "Ark_IsDotonGolemS") or nwB(lp, "Ark_IsDotonGolem") or nwB(lp, "Ark_IsChinoikeGolem") end },
    { id = "kurama",   color = C_TRANSFO, code = "KUR",   icon = "ark_sub/ark_chakra_kurama.png", active = function(lp) return nwB(lp, "Ark_IsKurama") or nwB(lp, "KuramaChakraSup_Active") end },
    { id = "shukaku",  color = C_TRANSFO, code = "SHU",   icon = "ark_sub/sub_shukaku_aura_bestiale.png", active = function(lp) return nwB(lp, "Shukaku:Active") or nwB(lp, "Ark_ShukakuAuraActive") or nwB(lp, "Ark_ShukakuPartialTransform") end },
    { id = "isobu",    color = C_TRANSFO, code = "ISO",   icon = "ark_sub/ark_isobu_transfo.png", active = function(lp) return nwB(lp, "Ark_IsobuPartialTransform") or nwB(lp, "Isobu:Active") end },
    { id = "hoshi",    color = C_TRANSFO, code = "HOS",   icon = "ark_clan/hoshigaki/metamorphose.png", active = function(lp) return nwB(lp, "HoshigakiMeta_Active") or nwB(lp, "HoshigakiInstinct_Active") end },
    { id = "inuzuka",  color = C_TRANSFO, code = "INU",   icon = "ark_clan/inuzuka/ark_e.png", active = function(lp) return nwB(lp, "InuzukaBeastModeActive") or nwB(lp, "InuzukaWolfActive") end },
    { id = "bird",     color = C_TRANSFO, code = "AIL",   icon = "slayn/arkaia/arkaia_autres/oazo.png", active = function(lp) return nwB(lp, "Ark_BirdMorph") or nwB(lp, "MugenFlightActive") end },
    { id = "armor",    color = C_TRANSFO, code = "OSS",   icon = "ark_icons/ark_armureoss.png", active = function(lp) return nwB(lp, "Ark_ShotonArmure") or nwB(lp, "KibutsujiArmureActive") or nwB(lp, "DotonArmorFX") end },
    { id = "metabeast", color = C_TRANSFO, code = "META", icon = "ark_sub/ark_invocation_crapaud.png", active = function(lp) return nwB(lp, "Ark_IsGiantToad") or nwB(lp, "Ark_IsGiantSnake") or nwB(lp, "Ark_IsSpider") or nwB(lp, "Ark_IsCat") or nwB(lp, "Ark_IsDemonPoisson") or nwB(lp, "Ark_IsTaureauTransform") or nwB(lp, "Ark_IsEnmaForm") or nwB(lp, "Ark_IsDragonForm") end },
    { id = "mountfly", color = C_TRANSFO, code = "VOL",   icon = "ark_sub/ark_salamandre.png", active = function(lp) return nwB(lp, "Ark_OnAigle") or nwB(lp, "Ark_IsScorpionMount") or nwB(lp, "Ark_IsSalamandreMount") or nwB(lp, "Ark_OnSuitonMask") or nwB(lp, "Ark_Bakuton_OnBird") or nwB(lp, "Ark_RantonNuage_Mounted") or nwB(lp, "Ark_IsFlyingSakin") or nwB(lp, "Ark_KamiFaucheuseFly") or nwB(lp, "Ark_BububleActive") or nwB(lp, "Ark_VolDestructeurActive") end },
    { id = "amatclone", color = C_TRANSFO, code = "CLN",  icon = "ark_clan/uchiha/clone_amaterasu.png", active = function(lp) return nwB(lp, "Ark_IsAmaterasuClone") end },
    { id = "crow",     color = C_TRANSFO, code = "CROW",  icon = "ark_clan/uchiha/itachi.png", active = function(lp) return nwB(lp, "Ark_ItachiCrowForm") or nwB(lp, "Ark_ShisuiNueeActive") end },
    { id = "waterclone", color = C_TRANSFO, code = "H2O", icon = "ark_clan/hozuki/ark_clone_eau.png", active = function(lp) return nwB(lp, "Ark_IsWaterClone") end },
    { id = "marque",   color = C_TRANSFO, code = "MARK",  icon = "ark_sub/ark_marque_maudite_ciel.png", active = function(lp) return nwB(lp, "Ark_MarqueCielActive") or nwB(lp, "Ark_MarqueTerreActive") or nwB(lp, "Ark_EveilCielActive") or nwB(lp, "Ark_EveilTerreActive") end },
    { id = "disguise", color = C_TRANSFO, code = "DISG",  icon = "ark_sub/ark_vol_apparence.png", active = function(lp) return nwB(lp, "Ark_VolApparence_Active") end },

    -- Buffs de combat / auras / modes
    { id = "berserk",  color = C_BUFF, code = "BSK",   icon = "ark_sub/ark_berserk.png",   active = function(lp) return nwB(lp, "Ark_IsBerserker") end },
    { id = "suiken",   color = C_BUFF, code = "SUI",   icon = "ark_sub/ark_suiken.png",    active = function(lp) return nwB(lp, "Ark_IsSuiken") end },
    { id = "voie",     color = C_BUFF, code = "VOI",   icon = "ark_icons/ark_combat.png", active = function(lp) return nwB(lp, "Ark_VoieActive") end },
    { id = "senju",    color = C_BUFF, code = "SEN",   icon = "ark_clan/senju/ark_senju_force.png", active = function(lp) return nwB(lp, "SenjuForce_Active") end },
    { id = "ermite",   color = C_BUFF, code = "ERM",   icon = "ark_icons/ark_ermite.png",  active = function(lp) return nwB(lp, "SenjuErmiteActive") end },
    { id = "juken",    color = C_BUFF, code = "JUK",   icon = "ark_subjutsu/perfect_juken.png", active = function(lp) return nwB(lp, "Ark_JukenParfaitActive") end },
    { id = "chidori",  color = C_BUFF, code = "CHI",   active = function(lp) return nwB(lp, "Ark_ChidoriActive") end },
    { id = "kamui",    color = C_BUFF, code = "KAM",   icon = "ark_clan/uchiha/ark_genjutsu.png", active = function(lp) return nwB(lp, "Ark_KamuiActive") end },
    { id = "fureur",   color = C_BUFF, code = "RAGE",  icon = "ark_sub/ark_fureur_sanguine.png", active = function(lp) return nwB(lp, "Ark_FureurSanguine") end },
    { id = "aurademo", color = C_BUFF, code = "DEMO",  icon = "ark_subjutsu/aura_demoniaque.png", active = function(lp) return nwB(lp, "Ark_AuraDemoniaque_Active") end },
    { id = "isobuaura",color = C_BUFF, code = "AURA",  icon = "ark_sub/ark_isobu_aura.png", active = function(lp) return nwB(lp, "Ark_IsobuAuraActive") end },
    { id = "jitonarm", color = C_BUFF, code = "FER",   icon = "ark_sub/ark_jiton_armure.png", active = function(lp) return nwB(lp, "Ark_JitonArmureActive") end },
    { id = "suitonarm",color = C_BUFF, code = "AQUA",  icon = "ark_nature/suiton/ark_suiton_armure_b.png", active = function(lp) return nwB(lp, "SuitonArmorFX") end },
    { id = "cocon",    color = C_BUFF, code = "COCO",  icon = "ark_kg/kami/cocontourbillonant.png", active = function(lp) return nwB(lp, "Ark_KamiCoconActive") end },
    { id = "buffmelee",color = C_BUFF, code = "PWR",   icon = "ark_icons/ark_force.png", active = function(lp) return nwB(lp, "Ark_CrocsDoresActive") or nwB(lp, "Ark_LacherPoids_Active") or nwB(lp, "Ark_PoingAbime") or nwB(lp, "Ark_IsHacheActive") or nwB(lp, "Ark_VoieDuFer_Active") or nwB(lp, "DotonPoingsFX") or nwB(lp, "Ark_LameChakraSurge") or nwB(lp, "Ark_EnmaExtension") or nwB(lp, "Ark_KakuzuBrasActive") end },
    { id = "modeactif",color = C_BUFF, code = "MODE",  active = function(lp) return nwB(lp, "Ark_Itononome_CloneMode") or nwB(lp, "Ark_Korameguron_Active") or nwB(lp, "Ark_YagaiActive") or nwB(lp, "Ark_JugementFulgurant_Active") or nwB(lp, "Ark_ParadeMugen_Active") or nwB(lp, "Ark_Kyobana_Active") or nwB(lp, "Ark_LienAme_Active") or nwB(lp, "Ark_JikutonBoostActive") or nwB(lp, "Ark_IzunoAntiCCActive") or nwB(lp, "Hyuga_TourbillonActive") end },
    { id = "perception",color = C_BUFF, code = "PERC", icon = "ark_clan/inuzuka/ark_d.png", active = function(lp) return nwB(lp, "InuzukaScentActive") or nwB(lp, "HoshigakiTraque_Active") or nwB(lp, "HoshigakiPrison_IsOwner") end },
    { id = "elemzone", color = C_BUFF, code = "ZONE",  active = function(lp) return nwB(lp, "Ark_RantonNoir_Active") or nwB(lp, "Ark_RantonCircus_Active") or nwB(lp, "Ark_RantonModeOrage") or nwB(lp, "Ark_RantonNuage_Active") or nwB(lp, "Ark_KutonHorizonActive") or nwB(lp, "Ark_Komyoton2_Active") or nwB(lp, "Ark_Komyoton3_Active") or nwB(lp, "Ark_KatonDragon_Active") or nwB(lp, "Ark_ChuteSunActive") end },

    -- Soin / saignement
    { id = "heal",     color = C_HEAL,  code = "SOIN",  icon = "ark_icons/ark_revit.png", active = function(lp) return nwB(lp, "Ark_AuraSoin_Active") or nwB(lp, "SenjuRevit_Active") end },
    { id = "bleed",    color = C_BLEED, code = "SANG",  active = function(lp) return nwB(lp, "Ark_IsBleeding") or nwIntPos(lp, "Ark_TaitonHemo") or nwIntPos(lp, "Ark_TaitonCoupure") or nwIntPos(lp, "Ark_PoingAbime_Brulure") end },

    -- Furtivite
    { id = "invis",    color = C_STEALTH, code = "INVI", icon = "ark_sub/ark_invisibilite.png", active = function(lp) return nwB(lp, "Ark_Invisible") or nwB(lp, "Ark_EclaireurInvisible") or nwB(lp, "Ark_PalourdeInvisible") or nwB(lp, "Ark_IzunoInvisRoll") end },

    -- Ressources / charges
    { id = "defarmor", color = C_RES, code = "ARM",   active = function(lp) return nwIntPos(lp, "Ark_DefenseurArmor") end },
    { id = "statik",   color = C_RES, code = "STK",   active = function(lp) return nwIntPos(lp, "Ark_StatikCharges") end },
    { id = "fleur",    color = C_RES, code = "FLR",   active = function(lp) return nwIntPos(lp, "Ark_FleurCharges") end },

    -- Alchimie : trois buffs bus, un malus recu. Leurs echeances sont posees
    -- par le serveur en temps de carte ; `reste` les fait afficher avec leur
    -- compte a rebours, comme un joueur s'y attend d'un effet qui dure.
    { id = "celerite", color = C_BUFF, code = CodeAlch("ark_tonique_de_celerite",       "VIT"),  active = function(lp) return nwFloatActive(lp, "ArkAlch_CeleriteEnd") end,     reste = function(lp) return lp:GetNWFloat("ArkAlch_CeleriteEnd", 0) end },
    { id = "fortif",   color = C_BUFF, code = CodeAlch("ark_elixir_de_fortification",   "FORT"), active = function(lp) return nwFloatActive(lp, "ArkAlch_FortificationEnd") end, reste = function(lp) return lp:GetNWFloat("ArkAlch_FortificationEnd", 0) end },
    { id = "vision",   color = C_BUFF, code = CodeAlch("ark_potion_de_vision_nocturne", "NUIT"), active = function(lp) return nwFloatActive(lp, "ArkAlch_VisionEnd") end,        reste = function(lp) return lp:GetNWFloat("ArkAlch_VisionEnd", 0) end },

    { id = "masquegaz", color = C_BUFF, code = "MASQ", active = function(lp) return nwB(lp, "ArkMaladieMasque") end },

    -- Debuffs subis
    { id = "maladie",  color = C_DEBUFF, code = "MAL",  active = function(lp) return nwIntPos(lp, "ArkMaladieStade") end },
    { id = "soinsred", color = C_DEBUFF, code = CodeAlch("ark_poison_nocturne", "-20%"), active = function(lp) return nwFloatActive(lp, "ArkAlch_SoinsReduitsEnd") end, reste = function(lp) return lp:GetNWFloat("ArkAlch_SoinsReduitsEnd", 0) end },
    { id = "stun",     color = C_DEBUFF, code = "STUN", icon = "ark_icons/ark_stun.png", active = function(lp) return nwFloatActive(lp, "Ark_StunEnd") or nwB(lp, "IsStunned") or nwB(lp, "Ark_Stunned") or nwB(lp, "Stunned") or nwB(lp, "Nuibari_Stunned") or nwB(lp, "ARK_CC_stun") end },
    { id = "genjutsu", color = C_DEBUFF, code = "GEN",  active = function(lp) return nwFloatActive(lp, "ArkGenjutsuEnd") end },
    { id = "ko",       color = C_DEBUFF, code = "KO",   active = function(lp) return nwB(lp, "Ark_KO") end },
    { id = "silence",  color = C_DEBUFF, code = "SIL",  active = function(lp) return nwB(lp, "Ark_Jutsu_Silenced") or nwB(lp, "ARK_CC_silence") or nwB(lp, "ARK_Silenced") end },
    { id = "slow",     color = C_DEBUFF, code = "SLOW", icon = "ark_icons/ark_ralentissement.png", active = function(lp) return nwB(lp, "ARK_CC_slow") or nwB(lp, "DotonSlowed") end },
    { id = "prison",   color = C_DEBUFF, code = "PRIS", icon = "ark_icons/ark_prison_aqueuse.png", active = function(lp) return nwB(lp, "HoshigakiPrison_InZone") or nwB(lp, "Ark_HozukiPuddleBlocked") end },
    { id = "lock",     color = C_DEBUFF, code = "LOCK", active = function(lp) return nwB(lp, "Ark_TaijutsuLocked") or nwB(lp, "Ark_BlockActions") or nwB(lp, "Meiton_Locked") or nwB(lp, "Ark_Cuffed") end },
    { id = "cchard",   color = C_DEBUFF, code = "CC",   active = function(lp) return nwB(lp, "ARK_CC_root") or nwB(lp, "ARK_CC_stuck") or nwB(lp, "ARK_CC_water") or nwB(lp, "ARK_CC_suppress") or nwB(lp, "ARK_CC_sleep") or nwB(lp, "ARK_CC_airborne") end },
    { id = "ccmind",   color = C_DEBUFF, code = "MIND", active = function(lp) return nwB(lp, "ARK_CC_fear") or nwB(lp, "ARK_CC_charm") or nwB(lp, "ARK_CC_blind") or nwB(lp, "ARK_CC_vertige") or nwB(lp, "Shinobu_DomaineFear") or nwB(lp, "Shinobu_RegardOniActive") end },
    { id = "tenketsu", color = C_DEBUFF, code = "TENK", active = function(lp) return nwB(lp, "Hyuga_Hakke64Active") or nwB(lp, "Hyuga_Hakke128Active") or nwIntPos(lp, "Hyuga_ClosedCount") end },
    { id = "capture",  color = C_DEBUFF, code = "CAPT", active = function(lp) return nwFloatActive(lp, "ArkUzumakiChainsEnd") or nwB(lp, "Ark_Shika_Controlled") or nwB(lp, "Ark_CapturedByPuppet") or nwB(lp, "InMugenRealm") end },
    { id = "marks",    color = C_DEBUFF, code = "MRK",  active = function(lp) return nwIntPos(lp, "Ark_KutonVoidMarks") or nwIntPos(lp, "Ark_JikutonMarks") or nwIntPos(lp, "Ark_ShakutonSeche") end },
    { id = "confuse",  color = C_DEBUFF, code = "IVRE", active = function(lp) return nwB(lp, "Ark_IzunoDrunkFX") or nwFloatActive(lp, "Ark_IzunoInvertKeysUntil") or nwB(lp, "Ark_MugenResonance") end },
    { id = "pressure", color = C_DEBUFF, code = "PRES", active = function(lp) return nwB(lp, "Ark_IsobuAura_Press") or nwB(lp, "Ark_ShukakuAura_Press") or nwB(lp, "SpiritualPressureHaloEffect") or nwB(lp, "Ark_Pression_Crouched") end },
    { id = "drain",    color = C_DEBUFF, code = "DRAI", active = function(lp) return nwB(lp, "Samehada_Devoured") or nwB(lp, "ChinoikeBloodExp_Show") end },
}

local BG = Color(18, 18, 22, 225)

-- ── Glyphes procéduraux (dessinés, aucun asset requis) ──────────
local function gCircle(cx, cy, r, seg)
    local v = {}
    for i = 0, seg do
        local a = (i / seg) * math.pi * 2
        v[i + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
    end
    return v
end

local function gPoly(col, verts)
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, 255)
    surface.DrawPoly(verts)
end

-- Dessine un pictogramme centré (cx,cy) rayon r dans la couleur col.
local function DrawGlyph(kind, cx, cy, r, col)
    if kind == "eye" then
        gPoly(col, gCircle(cx, cy, r, 22))
        gPoly(BG,  gCircle(cx, cy, r * 0.46, 18))
        gPoly(col, gCircle(cx, cy, r * 0.2, 12))

    elseif kind == "shield" then
        gPoly(col, {
            { x = cx - r, y = cy - r * 0.8 }, { x = cx + r, y = cy - r * 0.8 },
            { x = cx + r, y = cy }, { x = cx, y = cy + r }, { x = cx - r, y = cy },
        })

    elseif kind == "star" then
        local v = {}
        for i = 0, 7 do
            local a = -math.pi / 2 + i * (math.pi / 4)
            local rr = (i % 2 == 0) and r or r * 0.42
            v[#v + 1] = { x = cx + math.cos(a) * rr, y = cy + math.sin(a) * rr }
        end
        gPoly(col, v)

    elseif kind == "chevron" then  -- fleche/triangle vers le haut (buff)
        gPoly(col, {
            { x = cx, y = cy - r }, { x = cx + r, y = cy + r * 0.65 }, { x = cx - r, y = cy + r * 0.65 },
        })

    elseif kind == "cross" then    -- plus (soin)
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        surface.DrawRect(cx - r * 0.28, cy - r, r * 0.56, r * 2)
        surface.DrawRect(cx - r, cy - r * 0.28, r * 2, r * 0.56)

    elseif kind == "drop" then     -- goutte (saignement)
        gPoly(col, {
            { x = cx, y = cy - r }, { x = cx + r * 0.7, y = cy + r * 0.25 }, { x = cx - r * 0.7, y = cy + r * 0.25 },
        })
        gPoly(col, gCircle(cx, cy + r * 0.3, r * 0.62, 16))

    elseif kind == "warn" then     -- triangle + ! (debuff)
        gPoly(col, {
            { x = cx, y = cy - r }, { x = cx + r, y = cy + r * 0.85 }, { x = cx - r, y = cy + r * 0.85 },
        })
        surface.SetDrawColor(BG.r, BG.g, BG.b, 255)
        surface.DrawRect(cx - r * 0.1, cy - r * 0.3, r * 0.2, r * 0.65)
        gPoly(BG, gCircle(cx, cy + r * 0.62, r * 0.13, 8))

    elseif kind == "ghost" then    -- anneau creux (furtivite)
        gPoly(col, gCircle(cx, cy, r, 22))
        gPoly(BG,  gCircle(cx, cy, r * 0.6, 18))

    elseif kind == "diamond" then  -- losange (ressource)
        gPoly(col, {
            { x = cx, y = cy - r }, { x = cx + r, y = cy }, { x = cx, y = cy + r }, { x = cx - r, y = cy },
        })

    else                           -- dot par defaut
        gPoly(col, gCircle(cx, cy, r * 0.8, 18))
    end
end

-- Evaluation des ~55 etats a 10Hz seulement ; le rendu par frame ne fait plus
-- que dessiner depuis ce cache. Avant : ~25 pcalls + 50-60 lectures NW par
-- FRAME, payes en permanence meme avec zero buff actif. Latence d'apparition
-- d'une tuile <=100ms, imperceptible — rendu identique.
local BUFF_PLUS_N, BUFF_PLUS_TXT = 0, ""   -- « +N » de la rangée compacte
local activeCache = {}   -- [i] = { color=, code=, mat=IMaterial|nil }
local activeN = 0
local nextEval = 0

hook.Add("HUDPaint", "ARK_BuffHUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    if lp:GetNWBool("ARK_InStaffMode", false) then return end

    local now = CurTime()
    if now >= nextEval then
        nextEval = now + 0.1
        activeN = 0
        for _, st in ipairs(STATES) do
            -- pcall conserve : st.active peut error (c'est sa raison d'etre)
            local ok, on = pcall(st.active, lp)
            if ok and on then
                local mat
                if st.icon then
                    local path
                    if isstring(st.icon) then
                        path = st.icon
                    else
                        local okp, p = pcall(st.icon, lp)
                        if okp then path = p end
                    end
                    if path then mat = GetMat(path) end
                end
                activeN = activeN + 1
                local e = activeCache[activeN]
                if not e then e = {} activeCache[activeN] = e end
                e.color = st.color
                e.code  = st.code
                e.mat   = mat
                e.glyph = GLYPH_BY_COLOR[st.color] or "dot"
                -- L'ECHEANCE, PAS LE TEMPS RESTANT. On la garde telle quelle et
                -- on soustrait au dessin : re-evaluer toutes les 0,1 s ferait
                -- sauter le compte a rebours d'un dixieme a l'autre.
                e.fin   = st.reste and st.reste(lp) or nil
            end
        end
    end

    if activeN == 0 then return end

    local s     = ScrH() / 1080
    -- 19/12 : en bataille (convoi, grosse mêlée) la rangée se compacte : tuiles de 30, six au plus, le reste en « +N »,
    -- sans le compte à rebours (illisible à cette taille). Hors bataille : strictement comme avant.
    local allege = ArkHUD and ArkHUD.Allege and ArkHUD.Allege()
    local size  = math.floor((allege and 30 or 46) * s)
    local gap   = math.floor((allege and 3 or 7) * s)
    local shown = (allege and activeN > 6) and 6 or activeN
    local marginX = math.floor(24 * s)
    local y     = ScrH() - math.floor(150 * s) - size

    local x = ScrW() - marginX - size  -- premiere tuile a droite, on decroit

    for i = 1, shown do
        local st = activeCache[i]

        -- fond
        draw.RoundedBox(6 * s, x, y, size, size, BG)
        -- barre d'accent en haut
        surface.SetDrawColor(st.color.r, st.color.g, st.color.b, 255)
        surface.DrawRect(x, y, size, math.max(2, math.floor(3 * s)))
        -- contour subtil
        surface.SetDrawColor(st.color.r, st.color.g, st.color.b, 60)
        surface.DrawOutlinedRect(x, y, size, size, 1)

        if st.mat then
            local pad = math.floor((allege and 6 or 9) * s)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(st.mat)
            surface.DrawTexturedRect(x + pad, y + pad, size - pad * 2, size - pad * 2)
        else
            -- Pas d'icone materielle -> glyphe dessine (jamais de texte brut).
            DrawGlyph(st.glyph or "dot", x + size / 2, y + size / 2, size * 0.28, st.color)
        end

        -- LE TEMPS QUI RESTE, POUR LES ETATS QUI EN DECLARENT UN.
        --
        --  Le client soustrait de SON horloge, qui est celle de la carte : le
        --  serveur n'a rien a lui envoyer entre le debut et la fin. Les etats
        --  sans echeance ne changent pas d'un pixel.
        if st.fin and not allege then
            local reste = st.fin - now
            if reste > 0 then
                local txt = reste >= 60
                    and string.format("%d:%02d", math.floor(reste / 60), math.floor(reste % 60))
                    or  tostring(math.ceil(reste))
                draw.SimpleText(txt, "ArkBuffHUD_Time", x + size / 2, y + size - math.floor(3 * s),
                    COL_TIME, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            end
        end

        x = x - size - gap
    end

    if shown < activeN then
        local reste = activeN - shown
        if reste ~= BUFF_PLUS_N then BUFF_PLUS_N, BUFF_PLUS_TXT = reste, "+" .. reste end
        draw.RoundedBox(6 * s, x, y, size, size, BG)
        draw.SimpleText(BUFF_PLUS_TXT, "ArkBuffHUD_Code", x + size / 2, y + size / 2, COL_TIME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

