-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/netvar/sh_ark_netvar.lua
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

ARK_NV = ARK_NV or {}

ARK_NV_LOCAL     = 0
ARK_NV_PVS       = 1
ARK_NV_BROADCAST = 2
ARK_NV_NONE      = -1

local T_BOOL   = 0
local T_INT    = 1
local T_FLOAT  = 2
local T_STRING = 3
local T_ENTITY = 4
local T_VECTOR = 5
local T_ANGLE  = 6

ARK_NV.T_BOOL   = T_BOOL
ARK_NV.T_INT    = T_INT
ARK_NV.T_FLOAT  = T_FLOAT
ARK_NV.T_STRING = T_STRING
ARK_NV.T_ENTITY = T_ENTITY
ARK_NV.T_VECTOR = T_VECTOR
ARK_NV.T_ANGLE  = T_ANGLE

ARK_NV._reg     = {}
ARK_NV._idToKey = {}
ARK_NV._keyToID = {}
ARK_NV._count   = 0

-- 16/12/2026 : 8 bits ne laissaient que 256 identifiants, et le registre en comptait deja 237. La 257e cle
-- serait partie sous l'identifiant d'une autre (WriteUInt tronque sans erreur). 10 bits = 1 024 cles, et le
-- nombre d'entrees d'un message passe aussi a 10 bits : une resynchro complete peut depasser 255 variables.
-- Serveur et client lisent ce fichier : les deux changent ensemble au redemarrage.
ARK_NV.ID_BITS    = 10
ARK_NV.COUNT_BITS = 10

-- minInterval (optionnel, secondes) : throttle TEMPOREL complementaire du
-- delta en valeur. Une var qui oscille au-dela de son delta (ex: angle en
-- virage continu) ne flushe plus qu'a cette cadence max — la DERNIERE valeur
-- est gardee en attente et part a l'echeance (jamais perdue, jamais figee).
-- Mecanisme seulement : aucune var n'est throttlee tant que le champ n'est
-- pas pose dans le registre (decision gameplay).
function ARK_NV.Reg(key, vtype, scope, delta, minInterval)
    -- Une cle declaree deux fois garde sa premiere declaration : une seconde decalerait les identifiants.
    if ARK_NV._reg[key] then
        ErrorNoHalt("[ARK_NV] cle declaree deux fois, seconde ignoree : " .. tostring(key) .. "\n")
        return
    end
    local id = ARK_NV._count
    if id >= 2 ^ ARK_NV.ID_BITS then
        ErrorNoHalt(string.format("[ARK_NV] registre plein (%d cles) : %s refusee, elle resterait un NW natif\n",
            id, tostring(key)))
        return
    end
    ARK_NV._reg[key]     = { id = id, type = vtype, scope = scope, delta = delta, minInterval = minInterval, key = key }
    ARK_NV._idToKey[id]  = key
    ARK_NV._keyToID[key] = id
    ARK_NV._count        = id + 1
end

-- MIGRATION REVERSIBLE (16/12/2026, refonte apres l'incident du 15/12).
--
-- Une cle qui etait un NW natif et passe dans le registre se declare par RegMigre. Tant que
-- `ark_nv_migres` vaut 1, elle se comporte comme toute cle du registre. A 0, elle redevient un NW
-- natif, lecture et ecriture, des deux cotes, sans redemarrer : le serveur recopie la valeur
-- courante dans le NW natif, et la reprend du NW natif au retour a 1 (sv_ark_netvar.lua).
-- Le reglage est replique : le client lit la meme valeur.
ARK_NV.cvMigres = CreateConVar("ark_nv_migres", "1", FCVAR_REPLICATED,
    "1 = les cles migrees passent par ARK_NV, 0 = elles redeviennent des NW natifs", 0, 1)
ARK_NV.migresActifs = ARK_NV.cvMigres:GetBool()

function ARK_NV.RegMigre(key, vtype, scope, delta, minInterval)
    if ARK_NV._reg[key] then return ARK_NV.Reg(key, vtype, scope, delta, minInterval) end
    ARK_NV.Reg(key, vtype, scope, delta, minInterval)
    local reg = ARK_NV._reg[key]
    if reg then reg.migre = true end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- SCOPE : PVS ou BROADCAST ?
-- ═══════════════════════════════════════════════════════════════════════════
--
-- REGLE : un etat sur lequel le CLIENT VERROUILLE un rendu — animation,
-- particule, materiau, modele affiche ou masque — ne doit JAMAIS etre en PVS.
--
-- En PVS, le passage a false est un evenement PONCTUEL. Le client qui se trouve
-- hors du PVS a cet instant precis ne le recoit jamais et garde `true` A VIE :
-- le joueur reste fige dans son animation, invisible, ou transforme — pour ce
-- client-la et lui seul. C'est la signature « seul moi le vois bloque ».
-- Le rattrapage NotifyShouldTransmit ne couvre pas tout : fenetre morte de 15 s
-- au join, cooldowns de resync, joueur a cheval sur deux clusters PVS.
--
-- Le passage en BROADCAST est GRATUIT pour ces etats : ils sont ecrits A FRONT
-- (activation / desactivation d'une technique, 2 a 4 sites), et ARK_NV
-- deduplique de toute facon les ecritures qui ne changent pas la valeur
-- (sv_ark_netvar.lua:83).
--
-- A L'INVERSE, restent en PVS les etats ecrits EN CONTINU (par tick, par frame)
-- meme si un client verrouille dessus : IsSprinting (~29 maj/s mesurees). Pour
-- ceux-la, la solution n'est pas le scope mais une reconciliation cote client.
-- (Ark_ShtingSeq etait range ici a tort : elle n'est ecrite qu'au lit d'hopital
-- et a la pose de reglage des accessoires. Passee en BROADCAST le 02/10.)
--
-- Restent aussi en PVS ceux que le client ne lit QUE sur LocalPlayer (toujours
-- dans son propre PVS, donc jamais perime) ou pour un HUD recalcule chaque
-- frame : IsStunned, IsMudrasActive, Ark_TaijutsuLocked, Ark_BlockActions...
--
-- ATTENTION : certaines de ces NWVar sont DOUBLEES d'un message reseau maison.
-- Changer le scope sans changer le message laisse le bug atteignable par
-- l'autre chemin — c'est le cas d'ARK_KenjutsuPVS et ARK_CombatModePVS, tous
-- deux passes en Broadcast dans le meme lot.
-- ═══════════════════════════════════════════════════════════════════════════

ARK_NV.Reg("IsSprinting",                    T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("IsSprintingBackward",            T_BOOL, ARK_NV_PVS)
-- BROADCAST : meme famille que Ark_KO et ARK_IsSwimming (voir la note plus bas).
-- Symptome constate : un joueur qui MARCHE joue l'animation de course chakra
-- chez certains clients seulement. Le client verrouille dessus a deux endroits
-- sans pouvoir se reparer — la sequence de course (sh_movement_anims.lua:324) et
-- l'inclinaison du buste (:516-538, qui manipule un os). Le passage a false part
-- une seule fois en PVS : qui le rate garde true a vie.
-- Cadence mesuree en Grafana : 6,4 mises a jour par seconde pour tout le
-- serveur, soit ~0,1 par joueur — le cout du broadcast est nul.
ARK_NV.Reg("IsNarutoRunning",                T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("InCombatMode",                   T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("IsMudrasActive",                 T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("IsStunned",                      T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_Stunned",                    T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_TaijutsuLocked",             T_BOOL, ARK_NV_PVS)
-- BROADCAST et non PVS pour ces deux-la : ce sont des etats RARES et COLLANTS
-- cote client. (Rares au fil : la plupart des ecrivains ont un dirty-guard, et
-- ceux qui n'en ont pas — la prison Hoshigaki ecrit a chaque tick de degats —
-- sont de toute facon absorbes par la deduplication d'ARK_NV, sv_ark_netvar.lua:83,
-- qui n'emet rien quand la valeur ne change pas.) Collants — le rendu s'en sert pour verrouiller une animation ou
-- bloquer un Stop. En PVS le passage a false est un evenement PONCTUEL : un
-- client hors PVS a cet instant precis garde true POUR TOUJOURS, d'ou le
-- symptome "seul moi vois ce joueur bloque dans l'animation de nage". Le
-- rattrapage par NotifyShouldTransmit ne couvre pas tous les cas (fenetre de
-- 15 s au join, rate-limit, joueur a cheval sur deux clusters). Regle :
-- un etat que le client verrouille sans borne de temps ne doit JAMAIS etre PVS.
ARK_NV.Reg("Ark_KO",                         T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_BlockActions",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsAnimChar",                 T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("InKenjutsu",                     T_BOOL, ARK_NV_BROADCAST)
-- garde des armes uniques (roue de jade de la Chastiefol, lames croisees d'Enketsu) : ecrite a l'appui et au
-- relachement, le client y verrouille le dessin de la parade
ARK_NV.Reg("ArkChastiefolParade",            T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkEnketsuParade",               T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("IsChargingChakra",               T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Carried",                    T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_ChakraBlock",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_Jutsu_Silenced",             T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("IsNarutoDodging",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_DoubleJumping",              T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("IsChakraJumping",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_Chakra_Recovering",          T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsFlyingSakin",              T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_SakinTrone",                 T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("MugenFlightActive",              T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_IsDragonForm",               T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("HoshigakiMeta_Active",           T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("ARK_Silenced",                   T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("SharinganActive",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_KamuiActive",                T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_IsKurama",                   T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsSpider",                   T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_IsDemonPoisson",             T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Bakuton_ControllingSpider",  T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Shukaku:Active",                 T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsobuAuraActive",            T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsobuAura_Press",            T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsobuPartialTransform",      T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_PillActive",                 T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_PillBuffType",               T_INT,  ARK_NV_PVS)
ARK_NV.Reg("Ark_ShukakuAuraActive",          T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_ShukakuAura_Press",          T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("SpiritualPressureHaloEffect",    T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("SusanooActive",                  T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("SusanooCompletActive",           T_BOOL,   ARK_NV_PVS)
ARK_NV.Reg("SusanooParfaitActive",           T_BOOL,   ARK_NV_PVS)
ARK_NV.Reg("SusanooParfaitMode",             T_STRING, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsGiantToad",                T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_ToadGiant_PV",               T_INT,  ARK_NV_LOCAL)   -- jauge de la forme, HUD du seul transforme
ARK_NV.Reg("Ark_ToadGiant_PVMax",            T_INT,  ARK_NV_LOCAL)
ARK_NV.Reg("Ark_IsGiantSnake",               T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_IsGiantSlug",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Hyuga_ByakuganActive",           T_BOOL, ARK_NV_PVS)
-- Le Tenseigan est une pupille A PART ENTIERE : sa variable se declare
-- comme celle du Byakugan, parce que le client la lit pour la meme chose
-- (silhouettes, iris, HUD).
ARK_NV.Reg("Ark_TenseiganActive",            T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("InuzukaBeastModeActive",         T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_PalourdeInvisible",          T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Invisible",                  T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("MugenPupilsActive",              T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("KibutsujiPupilleActive",         T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_TaiyoganActive",             T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_TaiyoganNiveau",             T_INT, ARK_NV_PVS)
ARK_NV.Reg("Ark_SuikoYeuxActive",            T_BOOL, ARK_NV_PVS)   -- Yeux du Renouveau (ark_clan_suiko)
ARK_NV.Reg("Hyuga_Hakke64Active",            T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IsBerserker",                T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("DotonArmorFX",                   T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("TaupeDoton_Underground",         T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("CombatMenuOpen",                 T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Meiton_Locked",                  T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Uchiha_AmaterasuActive",         T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_Pression_Crouched",          T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("HoshigakiPrison_InZone",         T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("OST_Paused",                     T_BOOL, ARK_NV_PVS)

ARK_NV.Reg("ARK_InStaffMode",                T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_StaffInvisible",             T_BOOL, ARK_NV_BROADCAST)   -- staff invisible hors noclip
ARK_NV.Reg("IsMasterController",             T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("BuilderMode",                    T_BOOL, ARK_NV_BROADCAST)

-- delta 0.2 (etait 0.5) : lean de course chakra plus fin. Le client
-- Lerp entre les valeurs recues (sh_movement_anims), donc 0.2 suffit
-- pour un tilt fluide sans surcout reseau (client cap deja a 10 envois/s).
ARK_NV.Reg("NarutoRunTurnAngle",             T_FLOAT, ARK_NV_PVS, 0.2)
ARK_NV.Reg("Ark_AttackEnd",                  T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_AerialComboChainEnd",        T_FLOAT, ARK_NV_PVS)
-- LOCAL (etait PVS) : seuls lecteurs = sh_jump_shared en prediction du
-- joueur LUI-MEME (les hooks Move/SetupMove client ne tournent que pour le
-- joueur local). Le broadcast PVS envoyait ~1 MB/session (32k sauts) a des
-- clients qui ne le lisent jamais. A VALIDER EN DEV : tester le double-saut
-- (cooldown respecte, pas de saut bloque) avant prod.
ARK_NV.Reg("Ark_NextJump",                   T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_StunEnd",                    T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_Shika_ControlEnd",           T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_MugenResonanceEnd",          T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_MC_DistRatio",               T_FLOAT, ARK_NV_PVS, 0.02)
ARK_NV.Reg("Ark_Invis_End",                  T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_CastEndTime",                T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_Ability_End",                T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_ChannelEnd",                 T_FLOAT, ARK_NV_PVS)

ARK_NV.Reg("Ark_HP",                         T_INT, ARK_NV_PVS, 10)
ARK_NV.Reg("Ark_MaxHP",                      T_INT, ARK_NV_PVS)
ARK_NV.Reg("Ark_DefenseurArmor",             T_INT, ARK_NV_PVS)
ARK_NV.Reg("Hyuga_ClosedCount",              T_INT, ARK_NV_PVS)
ARK_NV.Reg("Ark_AigleState",                 T_INT, ARK_NV_PVS)
ARK_NV.Reg("SharinganActiveLevel",           T_INT, ARK_NV_PVS)
ARK_NV.Reg("Ark_Puppet_Level",               T_INT, ARK_NV_PVS)

ARK_NV.Reg("Ark_Chakra",                     T_INT, ARK_NV_PVS, 5)
ARK_NV.Reg("Ark_MaxChakra",                  T_INT, ARK_NV_PVS)
ARK_NV.Reg("CharacterSkillPoints",           T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("CharacterXP",                    T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("CharacterXPRequired",            T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("CharacterMoney",                 T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("ark_gems",                       T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("ark_gems_jaunes",                T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_SelectedSlot",               T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_DefenseurMaxArmor",          T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_CloneCurrentHP",             T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_CloneMaxHP",                 T_INT, ARK_NV_LOCAL)

ARK_NV.Reg("CharacterId",                    T_INT, ARK_NV_BROADCAST)
ARK_NV.Reg("CharacterLevel",                 T_INT, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_VIP_Level",                  T_INT, ARK_NV_BROADCAST)

ARK_NV.Reg("Ark_AttackAnim",                 T_STRING, ARK_NV_PVS)
ARK_NV.Reg("Ark_DoubleJumpAnim",             T_STRING, ARK_NV_PVS)
ARK_NV.Reg("ArkCameraMode",                  T_STRING, ARK_NV_PVS)
ARK_NV.Reg("ARK_Emote_Seq",                  T_STRING, ARK_NV_PVS)
ARK_NV.Reg("ARK_Emote_Loop",                 T_STRING, ARK_NV_PVS)
ARK_NV.Reg("Sharingan_Copied_TargetJutsu",   T_STRING, ARK_NV_LOCAL)  -- les pupilles la recoivent par Ark_Sharingan_EnemyState
ARK_NV.Reg("Sharingan_CopiedJutsuID",        T_STRING, ARK_NV_LOCAL)
ARK_NV.Reg("Sharingan_CopiedJutsuID_LastCast", T_STRING, ARK_NV_PVS)
ARK_NV.Reg("Meiton_StolenID",                T_STRING, ARK_NV_LOCAL)

ARK_NV.Reg("CharacterName",                  T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("CharacterGrade",                 T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("CharacterFaction",               T_STRING, ARK_NV_BROADCAST)
-- Le sexe etait stocke en base et lu nulle part : une colonne d'affichage. Il
-- decide maintenant des morphs de visage et des coiffures proposees, donc il
-- doit etre lisible en jeu comme le village ou le grade.
ARK_NV.Reg("CharacterSexe",                  T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("CharacterClan",                  T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("CharacterChakraNature",          T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_PlayerClass",                T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkMaskModel",                   T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkMainItem",                    T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_KatanaSkinModel",            T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_KatanaSkinID",               T_STRING, ARK_NV_BROADCAST)

ARK_NV.Reg("Ark_Puppet_Owner",               T_ENTITY, ARK_NV_PVS)
ARK_NV.Reg("Ark_MountEntity",                T_ENTITY, ARK_NV_PVS)
ARK_NV.Reg("MasterController",               T_ENTITY, ARK_NV_PVS)
ARK_NV.Reg("Ark_Shika_Target",               T_ENTITY, ARK_NV_PVS)
ARK_NV.Reg("Ark_Shika_Controller",           T_ENTITY, ARK_NV_PVS)
ARK_NV.Reg("Ark_Bakuton_Spider",             T_ENTITY, ARK_NV_PVS)

ARK_NV.Reg("Ark_SkinColor",                  T_VECTOR, ARK_NV_BROADCAST)

ARK_NV.Reg("Ark_CharacterNameReal",          T_STRING, ARK_NV_BROADCAST)

ARK_NV.Reg("Ark_DoubleJumpAnimEnd",          T_FLOAT, ARK_NV_PVS)

ARK_NV.Reg("Ark_DoubleJumpReverse",          T_BOOL, ARK_NV_PVS)

ARK_NV.Reg("Ark_LameChakraSurge",            T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_KamiFaucheuseFly",           T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_KamiFaucheuseInCombo",       T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_KamiFaucheuseFlySpeed",      T_FLOAT, ARK_NV_PVS)

ARK_NV.Reg("Ark_Oxygen",                     T_FLOAT, ARK_NV_LOCAL, 0.5)

ARK_NV.Reg("ARK_IsSwimming",                 T_BOOL, ARK_NV_BROADCAST) -- cf. note Ark_KO

ARK_NV.Reg("Ark_Ability_Total",              T_FLOAT, ARK_NV_LOCAL)

ARK_NV.Reg("ArkHatID",                       T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkHatModel",                    T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkBackHatID",                   T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkBackpackID",                  T_STRING, ARK_NV_BROADCAST)

ARK_NV.Reg("Ark_EveilCielActive",            T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_MarqueCielActive",           T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_MarqueTerreActive",          T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("KibutsujiArmureActive",          T_BOOL, ARK_NV_BROADCAST)
-- BROADCAST : la pose couchee du lit d'hopital et la pose de reglage des
-- accessoires FIGENT le squelette chez tous les clients. En PVS, un spectateur
-- parti au moment ou le patient se levait ne recevait jamais le "" et revoyait
-- le joueur couche a son retour, chez lui seul. Deux ecrivains, ecritures a
-- front (se coucher, se lever) : la diffusion ne coute rien.
ARK_NV.Reg("Ark_ShtingSeq",                  T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("KibutsujiArmureSeq",             T_STRING, ARK_NV_PVS)

ARK_NV.Reg("Ark_Bakuton_OnBird",             T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_Bakuton_FlightSpeed",        T_FLOAT, ARK_NV_PVS, 10)
ARK_NV.Reg("Ark_EclaireurInvisible",         T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_EclaireurSilentSteps",       T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_KutonPortalUseYawUntil",     T_FLOAT, ARK_NV_PVS)

ARK_NV.Reg("Ark_InCombat",                   T_BOOL, ARK_NV_PVS)

ARK_NV.Reg("Ark_IzunoPupilleActive",         T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IzunoInvisBlinkHidden",      T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IzunoInvisRoll",             T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IzunoDrunkFX",               T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_IzunoAntiCCActive",          T_BOOL, ARK_NV_PVS)
ARK_NV.Reg("Ark_JashinRitualActive",         T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_JashinRituelRP",             T_BOOL, ARK_NV_BROADCAST)   -- rituel RP : visuel seul
ARK_NV.Reg("Ark_TempCCImmuneUntil",          T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_IzunoVisionTier",            T_INT, ARK_NV_PVS)
ARK_NV.Reg("Izuno_VisionRange",              T_FLOAT, ARK_NV_PVS, 10)
-- Detection senjutsu du mode ermite : seul le porteur dessine ses lueurs.
ARK_NV.Reg("Ark_Ermite_VisionRange",         T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_IzunoZoomChaosUntil",        T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_IzunoNextRollAt",            T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_IzunoInvertKeysUntil",       T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_IzunoRollHUD",               T_STRING, ARK_NV_LOCAL)

-- BROADCAST : la forme du phenix cache le corps et la tete sans borne de temps ;
-- ecrite seulement au debut et a la fin du vol (un client hors PVS doit voir la fin)
ARK_NV.Reg("Ark_Komyoton5_Channeling",       T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Komyoton5_Radius",           T_FLOAT, ARK_NV_PVS, 10)
ARK_NV.Reg("Ark_Komyoton5_Target",           T_ENTITY, ARK_NV_PVS)

ARK_NV.Reg("Nuibari_Stunned",                T_BOOL, ARK_NV_PVS)

-- BROADCAST : le client d'un temoin decide sur elle de poser l'aura de recharge
-- Jugo (cl_mode_combat.lua). Ecrite au chargement du personnage et par la
-- commande staff seulement : un client hors PVS a cet instant ne la recevait
-- plus, et ne voyait jamais l'aura. Cout nul.
ARK_NV.Reg("Ark_JugoChakra",                 T_BOOL, ARK_NV_BROADCAST)

-- ── Contrôle de foule (sh_ark_cc.lua) ───────────────────────────────────────
-- Les dix-sept drapeaux ARK_CC_<type> n'étaient PAS enregistrés : l'intercepteur
-- les renvoyait au SetNWBool natif du moteur, qui réplique chaque bascule à
-- TOUS les clients et la re-diffuse périodiquement. Or leurs seuls lecteurs
-- distants sont… inexistants : le HUD de buffs, le SetupMove partagé et le
-- vertige Yamanaka ne lisent que LocalPlayer, le serveur lit sa propre table.
-- Le hitstun bascule deux fois par coup porté ; en guerre, des milliers de
-- livraisons fiables par seconde vers 59 clients qui n'en font rien. Scope
-- LOCAL : le joueur touché reçoit sa bascule dans le flush par tick, personne
-- d'autre ne reçoit rien. Lignes LITTÉRALES et ORDONNÉES, jamais une boucle
-- sur ARK_CC.Types : les identifiants sont positionnels et doivent être
-- identiques serveur/client (et sh_ark_cc.lua se charge après ce fichier).
-- sh_ark_cc.lua vérifie au chargement que chaque type est bien ici.
ARK_NV.Reg("ARK_CC_stun",                    T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_root",                    T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_silence",                 T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_sleep",                   T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_blind",                   T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_slow",                    T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_vertige",                 T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_airborne",                T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_suppress",                T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_hitstun",                 T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_knockback",               T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_pull",                    T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_fear",                    T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_charm",                   T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_hmz",                     T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_water",                   T_BOOL, ARK_NV_LOCAL)
ARK_NV.Reg("ARK_CC_stuck",                   T_BOOL, ARK_NV_LOCAL)

-- 22/11/2026 : les variables de la garde du classique (ArkClassicGuard*) sont
-- retirees avec cette garde (une seule garde : la parade d'ark_toshi sur F).
ARK_NV.Reg("ArkClassicSwordSwapAt", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkClassicSwordDrawing", T_BOOL, ARK_NV_BROADCAST)
-- Frappe ascendante du katana : le porteur doit savoir qu'il peut demander
-- la poursuite (espace). Personne d'autre n'en a besoin.
ARK_NV.Reg("ArkClassicLauncher", T_BOOL, ARK_NV_LOCAL)
-- L'aureole du Bonten Switch n'est plus une variable repliquee : elle partait
-- forcement a d'autres ecrans que celui du lanceur, et le marque finissait par
-- savoir qu'il etait marque. Elle passe par un message envoye au lanceur seul
-- (`ArkBontenMarque`, sub_marque_transposition.lua).
-- Kurotsuki : etat temporel de la sphere, resynchronise au retour en PVS.
ARK_NV.Reg("ArkKuroStart", T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("ArkKuroPhase", T_INT, ARK_NV_PVS)
ARK_NV.Reg("ArkKuroPhaseAt", T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("ArkKuroEnd", T_FLOAT, ARK_NV_PVS)
-- Petites limaces de soin : « porte une limace ». Le client y accroche un
-- modele sur l'epaule (verrou de rendu) -> BROADCAST. Ecrite a la pose et au
-- retrait seulement.
ARK_NV.Reg("ArkKatsuyuPorte", T_BOOL, ARK_NV_BROADCAST)
-- Geste en boucle (ark_anims/sv_anim.lua) : etat de resynchro pour qui entre
-- dans le PVS apres le debut d'une boucle (cl_anim.lua le reconcilie). C'etait
-- la derniere NW native ecrite en continu : ~12 ecritures/s en guerre, chaque
-- ARK_ANIM:Stop reecrit "". Verrou de rendu -> BROADCAST ; seuls le debut et
-- la fin d'une boucle partent, les reecritures identiques sont ignorees.
ARK_NV.Reg("Ark_GestureAnimCurrent", T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_GestureAnimLoop", T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_GestureAnimPBRate", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_GestureAnimStart", T_FLOAT, ARK_NV_BROADCAST)
-- Convoi : joueur a terre, cache aux autres (ark_convoi/sv_convoi_tombe.lua).
-- Verrou de rendu (noms, Byakugan, ciblage) -> BROADCAST ; pose a la chute,
-- retire a la releve.
ARK_NV.Reg("Ark_ConvoiTombe", T_BOOL, ARK_NV_BROADCAST)
-- Jeu du soir : le camp d'un participant, lu par les marques des allies. Ecrit a l'entree et a la sortie seulement.
ARK_NV.Reg("ArkBattleCamp",                   T_INT,    ARK_NV_BROADCAST)
-- Sur le personnage d'equilibrage (ark_equilibreur) : son HUD (niveaux, kits) et le marqueur
-- que voient les autres -> BROADCAST ; pose a la selection seulement.
ARK_NV.Reg("Ark_PersoEquilibrage", T_BOOL, ARK_NV_BROADCAST)
-- Spheres gravitationnelles de la pupille (sub_ohirume.lua). Ce que tout le
-- monde voit est un verrou de rendu (spheres dans le dos, vol) -> BROADCAST,
-- ecrit a la bascule seulement. Le HUD du porteur (echeance de recharge,
-- position courante, garde de deviation) ne regarde que lui -> LOCAL.
ARK_NV.Reg("ArkOhirumeOuvert", T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeOuvertT", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeSpheres", T_INT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeVol", T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeVolT", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeVolFin", T_FLOAT, ARK_NV_BROADCAST)
-- Nuee papillon (sub_nuee_papillon) : en cours, debut, debut et fin du retour. Quatre ecritures par lancer.
ARK_NV.Reg("ArkNuee", T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkNueeT0", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkNueeR0", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkNueeR1", T_FLOAT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeGen", T_INT, ARK_NV_BROADCAST)
ARK_NV.Reg("ArkOhirumeRecharge", T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("ArkOhirumePos", T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("ArkOhirumeGarde", T_FLOAT, ARK_NV_LOCAL)
-- Maladie (ark_maladie) : le stade et le port du masque ne regardent que le porteur.
ARK_NV.Reg("ArkMaladieStade", T_INT, ARK_NV_LOCAL)
ARK_NV.Reg("ArkMaladieMasque", T_BOOL, ARK_NV_LOCAL)
-- Catalyseur de lame et empreintes de pas portés (ark_catalyseurs) : verrou de
-- rendu chez tous -> BROADCAST ; écrits à l'équipement seulement.
ARK_NV.Reg("Ark_Catalyseur", T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Empreinte", T_STRING, ARK_NV_BROADCAST)
-- Aura de recharge portée, et allumée pendant une recharge (ark_catalyseurs) : verrous de rendu -> BROADCAST.
ARK_NV.Reg("Ark_Aura", T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_AuraRecharge", T_BOOL, ARK_NV_BROADCAST)
-- Combat a une lame / taijutsu expert (ark_toshi). Ce que tout le monde voit est
-- un verrou de rendu (style joue, mode, lame en main ou au dos, parade en cours)
-- -> BROADCAST, ecrit a la bascule seulement. (22/11 : plus de jauge de garde,
-- F est une parade parfaite : ses trois variables sont retirees.) L'endurance (reserve et instant de la derniere
-- depense) se voit aussi dans la jauge des joueurs proches (retours 5) -> PVS,
-- ecrite a la depense seulement : la recuperation se calcule chez le client.
-- La recharge du brise-garde et l'etat « projete » (prediction du deplacement)
-- ne regardent que le joueur -> LOCAL.
ARK_NV.Reg("Ark_Toshi_Style", T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Toshi_Mode", T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Toshi_Lame", T_STRING, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Toshi_Garde", T_BOOL, ARK_NV_BROADCAST)
ARK_NV.Reg("Ark_Toshi_Endu", T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_Toshi_EnduT", T_FLOAT, ARK_NV_PVS)
ARK_NV.Reg("Ark_Toshi_BrisePret", T_FLOAT, ARK_NV_LOCAL)
ARK_NV.Reg("Ark_Toshi_Projete", T_BOOL, ARK_NV_LOCAL)

-- Forces speciales : l'appartenance et le rang ne partent qu'a l'interesse ; le nom de
-- code, a ceux qui le croisent, et seulement masque (sv_fs.lua, ArkFS_NomDeCode).
ARK_NV.Reg("ArkFS_Membre", T_BOOL,   ARK_NV_LOCAL)
ARK_NV.Reg("ArkFS_Rang",   T_STRING, ARK_NV_LOCAL)
ARK_NV.Reg("ArkFS_Code",   T_STRING, ARK_NV_PVS)
-- Vol d'apparence : le personnage dont on porte le visage (0 = aucun). La plaque de nom s'y fie (ark_knowlist).
ARK_NV.Reg("Ark_VolApparence_Cid", T_INT, ARK_NV_BROADCAST)

-- ═══════════════════════════════════════════════════════════════════════════
-- CLES MIGREES DEPUIS LES NW NATIFS (refonte du 16/12/2026)
-- ═══════════════════════════════════════════════════════════════════════════
-- Des NW natifs poses sur TOUS les joueurs, qui pesaient dans le paquet envoye d'un bloc a chaque arrivant
-- (incident du 15/12). Les lecteurs ne changent pas : GetNW*/SetNW* sont intercepte des deux cotes.
-- `ark_nv_migres 0` les rend toutes aux NW natifs, sans redemarrer. Ajouter une cle ici seulement apres avoir
-- relu TOUS ses lecteurs : LOCAL si aucun client ne la lit sur un autre joueur que lui-meme, sinon BROADCAST
-- (le meme public qu'un NW natif).
--
-- Lot 1 (16/12) : lues par le joueur seul (LocalPlayer) et le serveur.
ARK_NV.RegMigre("ArkMedical_Character",       T_INT,    ARK_NV_LOCAL)   -- ark_dependance
ARK_NV.RegMigre("ArkMedical_Active",          T_BOOL,   ARK_NV_LOCAL)
ARK_NV.RegMigre("ArkMedical_Reserve",         T_INT,    ARK_NV_LOCAL)   -- lue avec un repli de 100
ARK_NV.RegMigre("ArkMedical_Restant",         T_INT,    ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_StaffMode",              T_STRING, ARK_NV_LOCAL)   -- roue staff, repli « mains »
ARK_NV.RegMigre("Ark_PoliceTool",             T_STRING, ARK_NV_LOCAL)   -- roue police, repli « mains »
ARK_NV.RegMigre("Ark_EquipeCouleur",          T_INT,    ARK_NV_LOCAL)   -- apercus du brassard (menus)
-- Lues aussi sur d'autres joueurs (diagnostics, duree des signes calculee en partage) : meme public qu'avant.
ARK_NV.RegMigre("Ark_CombatArt",              T_STRING, ARK_NV_BROADCAST)
ARK_NV.RegMigre("Ark_JutsuMudraSpeedMult",    T_FLOAT,  ARK_NV_BROADCAST) -- repli 1
-- Lot 2 (16/12) : clan et faction, posés au PlayerSpawn (ark_jutsu_clans/ui/sv_jutsu_clan.lua). Le 15/12, ces
-- deux NW natifs n'arrivaient plus aux joueurs entres apres le debordement : « aucun clan » dans les menus.
ARK_NV.RegMigre("Ark_Clan",                   T_STRING, ARK_NV_BROADCAST)
ARK_NV.RegMigre("Ark_Faction",                T_STRING, ARK_NV_BROADCAST)
-- Lot 3 (16/12) : lues sur les autres joueurs (apparence, soins, etats des natures), meme public qu'avant.
ARK_NV.RegMigre("CharacterSilhouette",        T_STRING, ARK_NV_BROADCAST) -- sh_ark_silhouette.lua
ARK_NV.RegMigre("Ark_StylesAnim",             T_STRING, ARK_NV_BROADCAST) -- sh_styles_anim.lua
ARK_NV.RegMigre("ARK_AnimalModel",            T_STRING, ARK_NV_BROADCAST) -- ark_animals
ARK_NV.RegMigre("ArkMed_Blood",               T_INT,    ARK_NV_BROADCAST) -- ark_medical, repli 100
ARK_NV.RegMigre("ArkMed_Plaies",              T_INT,    ARK_NV_BROADCAST)
ARK_NV.RegMigre("ArkMiroir_Jauge",            T_FLOAT,  ARK_NV_BROADCAST) -- ark_kenjutsu miroir, repli 1
ARK_NV.RegMigre("ArkKatonLeve",               T_FLOAT,  ARK_NV_BROADCAST) -- natures V2, « jusqu'a »
ARK_NV.RegMigre("ArkFutonLeve",               T_FLOAT,  ARK_NV_BROADCAST)
-- Lues par le joueur lui-meme seulement (cl_buff_hud.lua).
ARK_NV.RegMigre("ArkUzumakiChainsEnd",        T_FLOAT,  ARK_NV_LOCAL)
-- Lues par le serveur seul : aucun client ne les recoit plus.
ARK_NV.RegMigre("IsArkAnimator",              T_BOOL,   ARK_NV_NONE)
ARK_NV.RegMigre("ark_vip",                    T_INT,    ARK_NV_NONE)
-- Lot 4 (16/12) : posees sur tous les joueurs a chaque chargement, apparition ou mort. Une remise a zero n'y est
-- jamais sautee quand un lecteur a un autre repli : 25 octets par cle et par joueur, meme pour qui n'a pas la
-- technique. Meme public qu'avant.
ARK_NV.RegMigre("Ark_StunImmuneFrom",         T_FLOAT,  ARK_NV_BROADCAST) -- sh_ark_stun_resilience.lua
ARK_NV.RegMigre("Ark_StunImmuneUntil",        T_FLOAT,  ARK_NV_BROADCAST)
ARK_NV.RegMigre("Ark_PoliceRank",             T_STRING, ARK_NV_BROADCAST) -- sh_police.lua
ARK_NV.RegMigre("Ark_NewbieUntil",            T_FLOAT,  ARK_NV_BROADCAST) -- cercle des nouveaux, cl_foot_circle.lua
ARK_NV.RegMigre("Ark_StreamerLevel",          T_INT,    ARK_NV_BROADCAST) -- sh_streamer_mode.lua
ARK_NV.RegMigre("Ark_ClanJutsu_kusamaru_cycle", T_INT,  ARK_NV_BROADCAST) -- ecran de mort ; les autres : sv_jutsu_clan.lua
ARK_NV.RegMigre("Kibutsuji_VisionRange",      T_FLOAT,  ARK_NV_BROADCAST) -- repli 8000
ARK_NV.RegMigre("Kirisogan_VisionRange",      T_FLOAT,  ARK_NV_BROADCAST) -- repli 1800
ARK_NV.RegMigre("Ark_Itononome_CoffinMaxHP",  T_INT,    ARK_NV_BROADCAST) -- repli 1
ARK_NV.RegMigre("Ark_SuitonMoveSpeed",        T_FLOAT,  ARK_NV_BROADCAST) -- SetupMove partage, repli 800
ARK_NV.RegMigre("Ark_VM_MaxCharge",           T_FLOAT,  ARK_NV_BROADCAST) -- repli 5
ARK_NV.RegMigre("Ark_KutonLaserRange",        T_FLOAT,  ARK_NV_BROADCAST) -- repli 1300
ARK_NV.RegMigre("Ark_KutonLaserBeamRad",      T_FLOAT,  ARK_NV_BROADCAST) -- repli 48
ARK_NV.RegMigre("Ark_BubulleHoverH",          T_FLOAT,  ARK_NV_BROADCAST) -- repli 132
ARK_NV.RegMigre("Ark_ParadeMugen_MaxStored",  T_FLOAT,  ARK_NV_BROADCAST) -- repli 2000
-- Lues par le joueur lui-meme seulement.
ARK_NV.RegMigre("Ark_TimeFactor",             T_FLOAT,  ARK_NV_LOCAL)     -- ent_jikuton_zone_temporelle
ARK_NV.RegMigre("Ark_KutonSingularityChromaSig", T_INT, ARK_NV_LOCAL)     -- cl_kuton_fragmentation_realite_fx.lua
ARK_NV.RegMigre("Ark_KutonFragmentChromaSig", T_INT,    ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_KutonFragmentChromaDur", T_FLOAT,  ARK_NV_LOCAL)
-- Lues par le serveur seul.
ARK_NV.RegMigre("Ark_Nara_MaxRange",          T_FLOAT,  ARK_NV_NONE)      -- nara_kagemane.lua, repli 1200
ARK_NV.RegMigre("Ark_Nara_MoveSpeed",         T_FLOAT,  ARK_NV_NONE)      -- repli 400
ARK_NV.RegMigre("Ark_Shika_MaxRange",         T_FLOAT,  ARK_NV_NONE)      -- shikamatsu_genin.lua, repli 1000
ARK_NV.RegMigre("Ark_Equipe",                 T_STRING, ARK_NV_NONE)      -- aucun lecteur (sv_academy_teams.lua)
-- Lot 5 (16/12, audit de securite) : des informations de combat ou du staff partaient a tous les clients alors
-- que seul l'interesse les affiche. Aucun affichage ne change.
ARK_NV.RegMigre("Ark_CastingJutsu",           T_STRING, ARK_NV_LOCAL)     -- barre d'incantation, cl_mode_combat.lua
ARK_NV.RegMigre("Ark_HiraishinNextTP",        T_FLOAT,  ARK_NV_LOCAL)     -- e_hiraishin.lua
ARK_NV.RegMigre("Ark_TenseiganPrisonCD",      T_FLOAT,  ARK_NV_LOCAL)     -- barre de combat
ARK_NV.RegMigre("Ark_TenseiganShieldCD",      T_FLOAT,  ARK_NV_LOCAL)
ARK_NV.RegMigre("ArkMiroir_DomePret",         T_FLOAT,  ARK_NV_LOCAL)     -- cl_miroir.lua
ARK_NV.RegMigre("Meiton_StolenSlot",          T_INT,    ARK_NV_LOCAL)     -- barre de combat, comme Meiton_StolenID
ARK_NV.RegMigre("Sharingan_CopyNextAt",       T_FLOAT,  ARK_NV_LOCAL)     -- sub_sharingan.lua
ARK_NV.RegMigre("Ark_Heritage",               T_STRING, ARK_NV_LOCAL)     -- cl_perso_etat.lua
ARK_NV.RegMigre("Ark_Jinchuriki",             T_BOOL,   ARK_NV_LOCAL)     -- lue par le serveur, citee dans un module partage
-- Lues par le serveur seul, ou par personne.
ARK_NV.RegMigre("Ark_ItachiCrowCDUntil",      T_FLOAT,  ARK_NV_NONE)
ARK_NV.RegMigre("Ark_ShisuiNueeCDUntil",      T_FLOAT,  ARK_NV_NONE)
ARK_NV.RegMigre("Ark_SubstPrepaUntil",        T_FLOAT,  ARK_NV_NONE)
ARK_NV.RegMigre("Ark_EclaireurPassiveRecharging", T_BOOL, ARK_NV_NONE)
ARK_NV.RegMigre("IsArkGerantAnim",            T_BOOL,   ARK_NV_NONE)
ARK_NV.RegMigre("ArkMS_Invisible",            T_BOOL,   ARK_NV_NONE)      -- menu du staff : l'etat part dans sa reponse
ARK_NV.RegMigre("ArkMS_Invincible",           T_BOOL,   ARK_NV_NONE)
ARK_NV.RegMigre("ArkMS_ModeStaff",            T_BOOL,   ARK_NV_NONE)
ARK_NV.RegMigre("ark_sec_status",             T_STRING, ARK_NV_NONE)      -- surveillance du staff
-- Lot 6 (16/12, premiere soiree mesuree) : un NW natif ecrit une fois reste dans le paquet des arrivants jusqu'au depart
-- du joueur, meme remis a zero. De 20 h a 23 h le poids par joueur est passe de 138 a 246 octets. Celles-ci en etaient la
-- plus grosse part. Le registre envoie ses valeurs (zeros compris) hors de ce paquet : un petit message par joueur,
-- un toutes les 0,04 s, avec un numero de 10 bits a la place du nom.
-- Aucun lecteur, ni serveur ni client.
ARK_NV.RegMigre("ArkMudras",                   T_BOOL,   ARK_NV_NONE)
ARK_NV.RegMigre("Ark_KenFumaProj",             T_ENTITY, ARK_NV_NONE)
-- Lues par le joueur lui-meme et par le serveur.
ARK_NV.RegMigre("Ark_InClosedTrainingZone",    T_BOOL,   ARK_NV_LOCAL)     -- cl_keybinds.lua
ARK_NV.RegMigre("Ark_Channeling",              T_BOOL,   ARK_NV_LOCAL)     -- barres d'action, sh_channel.lua et cl_rp_bar.lua
ARK_NV.RegMigre("Ark_ChannelSlow",             T_BOOL,   ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_ChannelID",               T_STRING, ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_ChannelLabel",            T_STRING, ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_ChannelStyle",            T_STRING, ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_Cours_MainsLevees",       T_INT,    ARK_NV_LOCAL)     -- cl_academy_parole.lua
ARK_NV.RegMigre("Ark_Cours_Anime",             T_BOOL,   ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_InCours",                 T_BOOL,   ARK_NV_LOCAL)     -- cl_academy_livre.lua
ARK_NV.RegMigre("Ark_SakinTrapBlurEnd",        T_FLOAT,  ARK_NV_LOCAL)     -- flou a l'ecran
ARK_NV.RegMigre("Ark_Sokuton_UltraBWEnd",      T_FLOAT,  ARK_NV_LOCAL)     -- noir et blanc a l'ecran
ARK_NV.RegMigre("Ark_TaitonHemoMarkOwner",     T_ENTITY, ARK_NV_LOCAL)     -- aucun lecteur, ecrite dans un fichier partage
ARK_NV.RegMigre("Ark_MugenResonance",          T_BOOL,   ARK_NV_LOCAL)     -- commandes inversees, mugen_resonance.lua
-- Lues sur les autres joueurs : meme public qu'avant.
ARK_NV.RegMigre("Ark_TaitonHemo",              T_INT,    ARK_NV_BROADCAST) -- cl_player_marks_stack.lua
ARK_NV.RegMigre("ArkMed_Orbites",              T_INT,    ARK_NV_BROADCAST) -- yeux retires, cl_characters_ui.lua
ARK_NV.RegMigre("ARK_HideAnimal",              T_BOOL,   ARK_NV_BROADCAST) -- ark_animals
ARK_NV.RegMigre("ArkFutonVide",                T_FLOAT,  ARK_NV_BROADCAST) -- natures V2, comme ArkFutonLeve
ARK_NV.RegMigre("ArkKatonSouffleDe",           T_FLOAT,  ARK_NV_BROADCAST)
ARK_NV.RegMigre("ArkKatonSouffleA",            T_FLOAT,  ARK_NV_BROADCAST)
ARK_NV.RegMigre("Hyuga_VisionRange",           T_FLOAT,  ARK_NV_BROADCAST) -- comme Kibutsuji_VisionRange
ARK_NV.RegMigre("Mugen_VisionRange",           T_FLOAT,  ARK_NV_BROADCAST)
-- Lot 7 (19/12, lecture des techniques) : le voile d'encre du Bokushippu. Reecrit toutes les 0,2 s sur chaque ennemi de la
-- zone (sub_inkuton_bokushippu.lua), il partait a tous les clients ; seul le joueur aveugle le lit (LocalPlayer,
-- cl_inkuton_bokushippu.lua). Le serveur relit le niveau avant de le reecrire.
ARK_NV.RegMigre("ArkBoku_Voile",               T_FLOAT,  ARK_NV_LOCAL)
ARK_NV.RegMigre("ArkBoku_VoileNiv",            T_INT,    ARK_NV_LOCAL)     -- repli 1
-- Lot 8 (19/12, lecture des techniques) : la jauge du Juken parfait (sub_juken_parfait.lua) est reecrite a CHAQUE coup porte
-- en mode Juken, trois cles a la fois, et partait a tous les clients ; seul le porteur la lit (LocalPlayer, jauge de combat),
-- et le serveur relit les charges. Le flou des pupilles Mugen (sub_soryugan.lua) est pose sur l'attaquant a chaque coup sur
-- un porteur ; seul le joueur local le lit.
ARK_NV.RegMigre("Ark_JukenParfait_DashCharges", T_INT,  ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_JukenParfait_HitSeg",    T_INT,    ARK_NV_LOCAL)
ARK_NV.RegMigre("Ark_JukenParfait_HitsPerDash", T_INT,  ARK_NV_LOCAL)     -- repli 6
ARK_NV.RegMigre("MugenBlurEnd",               T_FLOAT,  ARK_NV_LOCAL)
ARK_NV.Reg("ark_marcheau",                  T_BOOL,   ARK_NV_LOCAL)   -- marche sur l'eau : lu sur LocalPlayer seulement (sh_ark_sons_pas.lua), ajoute en fin de registre
print("[ARKAIA] NetVar registry loaded — " .. ARK_NV._count .. " variables registered")
if ARK_NV._count > 0.9 * 2 ^ ARK_NV.ID_BITS then
    ErrorNoHalt(string.format("[ARK_NV] registre presque plein : %d / %d cles, monter ARK_NV.ID_BITS\n",
        ARK_NV._count, 2 ^ ARK_NV.ID_BITS))
end

