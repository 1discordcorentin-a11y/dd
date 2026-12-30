-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/sv_uchiha_susano_core.lua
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

--
-- Noyau partagé des Susano du clan Uchiha.
-- Factorise l'activation / désactivation / attaque M1 / aura des 4
-- variantes (armure & complet, standard & Shisui). Chaque handler
-- déclare une CFG et délègue ici. Les fonctions globales d'attaque
-- (PerformSusanooArmorAttack, ...) restent définies dans les handlers
-- (appelées par le système melee) et redirigent vers ARK_SUSANO.Attack.

if not SERVER then return end

AddCSLuaFile("autorun/client/cl_susano_cast_fx.lua")

ARK_SUSANO = ARK_SUSANO or {}
ARK_SUSANO.Registry = ARK_SUSANO.Registry or {}

-- Flou d'invocation, envoyé au seul lanceur.
util.AddNetworkString("ARK_Susano_CastBlur")

local SND_WALK      = "slayn/arkaia/arkaia_uchiha/susanoo_walk.wav"
local SND_ATK_LOOP  = "slayn/arkaia/arkaia_uchiha/susanoo_lvl2_3_atack.wav"
local SND_START_L3  = "slayn/arkaia/arkaia_uchiha/susanoo_lvl3_start.wav"

-- ── Sons du Susano Complet ──
local SND_WHOOSH = {
    "ark_sound/uchiha/arkaia_whoosh_01.wav",
    "ark_sound/uchiha/arkaia_whoosh_02.wav",
    "ark_sound/uchiha/arkaia_whoosh_03.wav",
}
local SND_SUSANO_IN   = "ark_sound/uchiha/arkaia_susanoo.wav"
local SND_SUSANO_LOOP = "ark_sound/uchiha/arkaia_elemental_onfireloop_03.wav"
local SND_SUSANO_OUT  = "ark_sound/uchiha/arkaia_susano_out.wav"
local SND_KILL = {
    "ark_sound/uchiha/kill/arkaia_kill_01.mp3",
    "ark_sound/uchiha/kill/arkaia_kill_02.mp3",
    "ark_sound/uchiha/kill/arkaia_kill_03.mp3",
}
local SND_HIT = {
    "ark_sound/uchiha/hit/arkaia_impact_01.wav",
    "ark_sound/uchiha/hit/arkaia_impact_02.wav",
    "ark_sound/uchiha/hit/arkaia_impact_03.wav",
}

for i = 1, #SND_WHOOSH do util.PrecacheSound(SND_WHOOSH[i]) end
for i = 1, #SND_KILL   do util.PrecacheSound(SND_KILL[i])   end
for i = 1, #SND_HIT    do util.PrecacheSound(SND_HIT[i])    end
util.PrecacheSound(SND_SUSANO_IN)
util.PrecacheSound(SND_SUSANO_LOOP)
util.PrecacheSound(SND_SUSANO_OUT)

-- Ordre de résolution (MS mutuellement exclusifs en principe).
-- Déclaré AVANT hasSharinganLike : une locale citée plus haut que sa
-- déclaration se lirait comme une globale nil, et la condition d'accès
-- laisserait tout passer.
local MS_ORDER = {
    "Ark_ItachiMSJ_Active", "Ark_SasukeMSJ_Active", "Ark_ShisuiMSJ_Active",
    "Ark_IndraMSJ_Active", "Ark_ObitoMSJ_Active", "Ark_SaradaMSJ_Active",
}
ARK_SUSANO.MS_ORDER = MS_ORDER

-- Condition d'accès : Sharingan de base ou un des Mangekyou.
--
-- La liste était écrite à la main et n'en citait que trois : Obito et Sarada
-- ne pouvaient donc PAS invoquer l'armure, alors qu'ils passaient au Susano
-- Complet (qui, lui, teste HasAnyMS). On parcourt maintenant MS_ORDER, seule
-- énumération des six, pour que l'oubli ne puisse plus se reproduire.
--
-- Les six pupilles sont sur un pied d'égalité, Shisui compris : sa couleur
-- vient de son skin (MS_SKINS), plus d'un jutsu séparé. L'ancien paramètre
-- allowShisui n'a donc plus lieu d'être.
local function hasSharinganLike(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWBool("SharinganActive", false) then return true end

    for i = 1, #MS_ORDER do
        local flag = MS_ORDER[i]
        if ply:GetNWBool(flag, false) or ply[flag] then return true end
    end
    return false
end
ARK_SUSANO.HasSharinganLike = hasSharinganLike

-- Modèle du Susano Complet selon la pupille Mangekyou active.
-- (Madara = flag interne Indra ; skins d'œil non fournis pour l'instant.)
ARK_SUSANO.MS_MODELS = {
    Ark_ItachiMSJ_Active = "models/slayn/arkaia/arkaia_uchiha_susanoo_itachi_evolved/arkaia_uchiha_susanoo_itachi_evolved.mdl",
    Ark_SasukeMSJ_Active = "models/slayn/arkaia/arkaia_uchiha_susanoo_sasuke/arkaia_uchiha_susanoo_sasuke.mdl",
    Ark_ShisuiMSJ_Active = "models/slayn/arkaia/arkaia_uchiha_susanoo_shisui/arkaia_uchiha_susanoo_shisui.mdl",
    Ark_IndraMSJ_Active  = "models/slayn/arkaia/arkaia_uchiha_susanoo_madara/arkaia_uchiha_susanoo_madara.mdl",
    Ark_ObitoMSJ_Active  = "models/slayn/arkaia/arkaia_uchiha_susanoo_obito/arkaia_uchiha_susanoo_obito.mdl",
    Ark_SaradaMSJ_Active = "models/slayn/arkaia/arkaia_uchiha_susanoo_sarada/arkaia_uchiha_susanoo_sarada.mdl",
}

-- Skin de l'armure selon la pupille. Les deux modèles d'armure partagent les
-- mêmes 7 familles de skin, et les couleurs reprennent celles déjà utilisées
-- par le Susano Complet (MS_FX) : la même pupille donne la même énergie d'une
-- forme à l'autre.
--   0 neutre (noir)  1 bleu  2 orange  3 rouge  4 cyan  5 violet clair  6 vert
ARK_SUSANO.MS_SKINS = {
    Ark_ItachiMSJ_Active = 3,
    Ark_SasukeMSJ_Active = 5,
    Ark_ShisuiMSJ_Active = 6,
    Ark_IndraMSJ_Active  = 1,
    Ark_ObitoMSJ_Active  = 4,
    Ark_SaradaMSJ_Active = 3,
}

-- Sans Mangekyou (Sharingan de base) : skin neutre.
ARK_SUSANO.SKIN_DEFAULT = 0

function ARK_SUSANO.GetMSSkin(ply)
    if not IsValid(ply) then return ARK_SUSANO.SKIN_DEFAULT end
    for i = 1, #MS_ORDER do
        local flag = MS_ORDER[i]
        if ply:GetNWBool(flag, false) or ply[flag] then
            return ARK_SUSANO.MS_SKINS[flag] or ARK_SUSANO.SKIN_DEFAULT
        end
    end
    return ARK_SUSANO.SKIN_DEFAULT
end

function ARK_SUSANO.GetMSModel(ply)
    if not IsValid(ply) then return nil end
    for i = 1, #MS_ORDER do
        local flag = MS_ORDER[i]
        if ply:GetNWBool(flag, false) or ply[flag] then
            return ARK_SUSANO.MS_MODELS[flag]
        end
    end
    return nil
end

function ARK_SUSANO.HasAnyMS(ply)
    return ARK_SUSANO.GetMSModel(ply) ~= nil
end

local function getData(cfg, ply)
    local tree = ARK_CLANS_SV and ARK_CLANS_SV.GetJutsu and ARK_CLANS_SV.GetJutsu("Uchiha", cfg.jutsuId)
    if not tree or not tree.levels then return nil end
    local lvl = ARK_GetClanJutsuLevel(ply, cfg.jutsuId) or 1
    return tree.levels[lvl]
end
ARK_SUSANO.GetData = getData

-- Recharge de chakra DANS la forme. Le Susano Complet ferme le mode combat
-- (golem), or la recharge (touche R) exige ce mode : sv_mode_combat la rouvre
-- pour les seules CFG qui declarent rechargeChakra, a la vitesse rendue ici.
-- Relu a chaque tick de recharge, donc une valeur changee au panel agit tout
-- de suite, meme sur un Susano deja ouvert.
-- nil = pas dans une forme qui l'autorise ; 0 = autorisee en principe mais
-- coupee au panel ; 1 = vitesse normale.
function ARK_SUSANO.RechargeMult(ply)
    if not IsValid(ply) then return nil end
    for _, cfg in pairs(ARK_SUSANO.Registry) do
        if cfg.rechargeChakra and ply:GetNWBool(cfg.nwbool, false) then
            local data = getData(cfg, ply)
            -- Repli 1 : la recharge etait deja permise dans la forme, a vitesse
            -- normale, avant que la cle n'existe.
            return tonumber(data and data.recharge_mult) or 1
        end
    end
    return nil
end

function ARK_SUSANO.Register(cfg)
    ARK_SUSANO.Registry[cfg.jutsuId] = cfg
    if cfg.waveNet then util.AddNetworkString(cfg.waveNet) end
end

local function clearResist(ply, resistKey)
    local rt = ply.Ark_Runtime and ply.Ark_Runtime.ResistanceLayers
    if not rt then return end
    if rt.physical then rt.physical[resistKey] = nil end
    if rt.jutsu    then rt.jutsu[resistKey]    = nil end
    if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end
end

-- Résolution résiliente : accepte un nom OU une liste de candidats. Les
-- modèles Susano varient (susanoospawn/susanooidle/susanooatk* selon les
-- nouveaux, start/idle/sword_long/sword_short selon d'autres) : on prend
-- le premier qui existe pour éviter la pose bind (T-pose).
local IDLE_CAND = { "susanooidle", "idle" }

local function firstSeq(ent, cand)
    if type(cand) == "table" then
        for i = 1, #cand do
            local s = ent:LookupSequence(cand[i])
            if s and s >= 0 then return s end
        end
        return -1
    end
    return ent:LookupSequence(cand)
end
ARK_SUSANO.FirstSeq = firstSeq

-- Retour au repos.
--
-- ArkIdleLoop : l'idle des modèles d'armure (« ragdoll ») n'est pas marqué
-- bouclant, il faut donc le relancer à la fin sous peine de le voir se figer
-- sur sa dernière image. Les modèles dont l'idle boucle nativement ne
-- l'activent pas : les relancer produirait un à-coup visible.
--
-- ArkRestSeq : repli quand le modèle n'a aucun idle du tout — on fige alors
-- une image choisie plutôt que de laisser le bras tendu du dernier coup.
local goRest

goRest = function(ent)
    local idle = firstSeq(ent, ent.ArkIdleCand or IDLE_CAND)
    if idle and idle >= 0 then
        ent:ResetSequence(idle)
        ent:SetCycle(0)
        ent:SetPlaybackRate(1)

        if not ent.ArkIdleLoop then
            ent.PlayAnim = false
            return
        end

        -- FrameAdvance ne tourne que si PlayAnim est vrai (voir ENT:Think).
        ent.PlayAnim = true
        ent.AnimBusyUntil = 0   -- l'idle n'empêche jamais une attaque

        -- Même garde de génération que les attaques : un coup lancé entre-temps
        -- périme cette relance au lieu de couper l'attaque pour revenir à l'idle.
        ent.AnimGen = (ent.AnimGen or 0) + 1
        local gen = ent.AnimGen
        local dur = ent:SequenceDuration(idle) or 3.33

        timer.Simple(dur, function()
            if not IsValid(ent) then return end
            if ent.AnimGen ~= gen then return end
            goRest(ent)
        end)
        return
    end

    if not ent.ArkRestSeq then return end
    local rest = firstSeq(ent, ent.ArkRestSeq)
    if not rest or rest < 0 then return end
    ent:ResetSequence(rest)
    ent:SetCycle(ent.ArkRestCycle or 0)
    ent:SetPlaybackRate(0)
    ent.PlayAnim = false
end
ARK_SUSANO.GoRest = goRest

local function playEntSeq(ent, cand, backToIdle)
    if not IsValid(ent) then return end
    local seq = firstSeq(ent, cand)
    if not seq or seq < 0 then return end
    ent:ResetSequence(seq)
    ent:SetCycle(0)
    ent:SetPlaybackRate(1)
    ent.PlayAnim = true

    local dur = ent:SequenceDuration(seq) or 0.5
    ent.AnimBusyUntil = CurTime() + dur

    -- Garde de génération : si une autre anim démarre entre-temps, le timer
    -- de celle-ci est périmé et ne doit PAS couper la nouvelle (sinon retour
    -- idle en plein milieu du coup suivant).
    ent.AnimGen = (ent.AnimGen or 0) + 1
    local gen = ent.AnimGen

    timer.Simple(dur, function()
        if not IsValid(ent) then return end
        if ent.AnimGen ~= gen then return end
        ent.PlayAnim = false
        ent.AnimBusyUntil = 0
        if backToIdle then goRest(ent) end
    end)
end
ARK_SUSANO.PlayEntSeq = playEntSeq

function ARK_SUSANO.Disable(ply, cfg)
    if not IsValid(ply) then return end

    if ARK_StopDuration then ARK_StopDuration(ply, cfg.jutsuId) end
    ply:SetNWBool(cfg.nwbool, false)
    if cfg.golem then
        ply:SetNWBool("Ark_IsGolem", false)
        -- Rouvre le mode combat s'il était actif avant (après avoir retiré
        -- Ark_IsGolem, sinon le watchdog de transformation le recoupe).
        local wasInCombat = ply.Ark_SusanoWasInCombat
        ply.Ark_SusanoWasInCombat = nil
        if wasInCombat and ply:Alive() and ARK_ApplyCombatModeState then
            ARK_ApplyCombatModeState(ply, true)
        end
    end

    clearResist(ply, cfg.resistKey)

    -- Recalc vitesse défensif : nettoie tout layer/vitesse résiduel à la sortie
    -- (évite une vitesse "collée" après le susano).
    if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
    if ARK_ApplySpeed then ARK_ApplySpeed(ply) end

    -- Relâche une saisie en cours : sans ça la victime reste prise jusqu'à
    -- l'expiration du CC alors que le Susano a déjà disparu.
    ARK_SUSANO.ReleaseGrab(ply, ply[cfg.entField])

    if IsValid(ply[cfg.entField]) then
        ply[cfg.entField]:Remove()
    end
    ply[cfg.entField] = nil

    if cfg.camera then ply:SetNWString("ArkCameraMode", "normal") end

    ply:StopSound(SND_WALK)
    ply:StopSound(SND_ATK_LOOP)
    ply:StopSound(SND_START_L3)

    -- Sons du Susano : coupe la boucle de feu, joue le son de sortie.
    if cfg.susanoSounds then
        timer.Remove("ARK_SusanoLoop_" .. ply:EntIndex())
        ply:StopSound(SND_SUSANO_LOOP)
        if ply.Ark_SusanoFireLoop then
            ply.Ark_SusanoFireLoop:Stop()
            ply.Ark_SusanoFireLoop = nil
        end
        ply:EmitSound(SND_SUSANO_OUT, 115, 100)
    end

    ply[cfg.endField] = nil
end

function ARK_SUSANO.Activate(ply, cfg, data)
    if not IsValid(ply) then return end

    -- Mémorise l'état mode combat AVANT la transformation (Ark_IsGolem le
    -- force à off et empêche de le rouvrir tant qu'il est actif).
    if cfg.golem then
        ply.Ark_SusanoWasInCombat = ply:GetNWBool("InCombatMode", false)
    end

    ply:SetNWBool(cfg.nwbool, true)
    if cfg.golem then
        ply:SetNWBool("Ark_IsGolem", true)
        if ply.Ark_SusanoWasInCombat and ARK_ApplyCombatModeState then
            ARK_ApplyCombatModeState(ply, false)
        end
    end
    if cfg.camera    then ply:SetNWString("ArkCameraMode", cfg.camera) end
    if cfg.spawnAnim and ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, cfg.spawnAnim) end

    if ARK_InitResistanceLayers then ARK_InitResistanceLayers(ply) end
    ply.Ark_Runtime.ResistanceLayers.physical[cfg.resistKey] = data.resistance
    ply.Ark_Runtime.ResistanceLayers.jutsu[cfg.resistKey]    = data.resistance
    if ARK_RecalculateFinalResistance then ARK_RecalculateFinalResistance(ply) end

    ply[cfg.endField] = CurTime() + (data.duration or 10)

    if ARK_StartDuration then
        ARK_StartDuration(ply, cfg.jutsuId, cfg.label, data.duration or 10, cfg.color)
    end

    local ent = ents.Create(cfg.entClass)
    if IsValid(ent) then
        ent:SetOwner(ply)
        ent:Spawn()
        ent.LastAtk          = 0
        ent.NextAttackIsLong = true
        ply[cfg.entField]    = ent
    end

    if cfg.startSound then
        ply:EmitSound(cfg.startSound, cfg.startSoundLvl or 90, 100)
    end

    -- Sons du Susano : whoosh (aura) + apparition du modèle, puis boucle.
    if cfg.susanoSounds then
        -- Sons 3D émis depuis le joueur = position du susano. Le "level" élevé
        -- les fait porter loin (75 = normal, 100+ = entendu de loin).
        ply:EmitSound(SND_WHOOSH[math.random(#SND_WHOOSH)], 110, 100)
        ply:EmitSound(SND_SUSANO_IN, 120, 100)

        -- Boucle de feu. CreateSound + :IsPlaying() ne relance PAS de façon
        -- fiable un .wav sans cue points de loop -> on ré-émet le son à
        -- intervalle = sa durée (pattern CLAUDE.md), stoppable via StopSound.
        local loopTimer = "ARK_SusanoLoop_" .. ply:EntIndex()
        local loopLvl   = cfg.loopLevel or 100
        local loopLen   = SoundDuration(SND_SUSANO_LOOP)
        if not loopLen or loopLen <= 0.2 then loopLen = 3.0 end

        local function fireLoopTick()
            if not IsValid(ply) or not ply:GetNWBool(cfg.nwbool, false) then
                timer.Remove(loopTimer)
                if IsValid(ply) then ply:StopSound(SND_SUSANO_LOOP) end
                return
            end
            ply:StopSound(SND_SUSANO_LOOP)
            ply:EmitSound(SND_SUSANO_LOOP, loopLvl, 100)
        end

        timer.Remove(loopTimer)
        timer.Create(loopTimer, cfg.loopDelay or 2.0, 1, function()
            if not IsValid(ply) or not ply:GetNWBool(cfg.nwbool, false) then return end
            fireLoopTick()
            -- Puis ré-émission continue tant que le susano est actif.
            timer.Create(loopTimer, loopLen, 0, fireLoopTick)
        end)
    end

    -- Tremblement léger à l'invocation. Le param "radius" limite l'effet aux
    -- joueurs proches (pas tout le serveur).
    if cfg.shake then
        util.ScreenShake(ply:GetPos(), cfg.shake.amp, cfg.shake.freq,
                         cfg.shake.dur, cfg.shake.radius)
    end

    -- Flou d'invocation : au seul lanceur, c'est sa transformation.
    if cfg.castBlur then
        net.Start("ARK_Susano_CastBlur")
            net.WriteFloat(cfg.castBlur)
        net.Send(ply)
    end

    if cfg.waveNet and IsValid(ent) then
        net.Start(cfg.waveNet)
            net.WriteEntity(ply)
        net.SendPVS(ply:GetPos())
    end

    if cfg.startSeq and IsValid(ent) then
        playEntSeq(ent, cfg.startSeq, true)
    end
end

-- HandleCast : point d'entrée ARK_JUTSU_HANDLER.
function ARK_SUSANO.HandleCast(ply, cfg)
    if not IsValid(ply) then return end
    if ply:GetNWBool(cfg.nwbool, false) then return end -- pas de re-cast tant qu'actif

    local data = getData(cfg, ply)
    if not data then return end

    if cfg.requireMS then
        if not ARK_SUSANO.HasAnyMS(ply) then return end -- Complet réservé aux Mangekyou
    elseif not hasSharinganLike(ply) then
        return
    end
    if ARK_IsOnCooldown(ply, cfg.jutsuId) then return end
    if ARK_GetChakra(ply) < (data.chakra_cost or 0) then return end
    if not ARK_TryConsumeChakra(ply, data.chakra_cost) then return end

    ARK_SetJutsuCooldown(ply, cfg.jutsuId, data.cooldown)
    ARK_SUSANO.Activate(ply, cfg, data)
end

-- ── Saisie (modèle « bras seul » uniquement) ──────────────────────────
--
-- La cible est immobilisée SUR PLACE et encaisse des dégâts périodiques.
-- Volontairement aucun déplacement de la victime : un SetPos de saisie
-- demanderait un snap sol et une garde de hull, et pourrait l'encastrer dans
-- le décor. Le CC passe par ARK_CC, qui expire tout seul — même si tout le
-- reste échoue, personne ne reste bloqué.

local GRAB_CC   = "stuck"
local GRAB_SRC  = "susano_grab"

local function grabTimer(ply) return "ARK_SusanoGrab_" .. ply:EntIndex() end

function ARK_SUSANO.ReleaseGrab(ply, ent)
    if IsValid(ply) then timer.Remove(grabTimer(ply)) end

    local victim = ent and ent.ArkGrabTarget
    if IsValid(victim) and ARK_CC and ARK_CC.Remove then
        ARK_CC.Remove(victim, GRAB_CC, GRAB_SRC)
    end
    if ent then
        ent.ArkGrabTarget = nil
        ent.ArkGrabUntil  = nil
    end
end

-- Retourne true si une saisie a bien démarré (l'appelant ne joue alors pas
-- le coup lourd de repli).
function ARK_SUSANO.TryGrab(ply, cfg, ent, data)
    if not IsValid(ply) or not IsValid(ent) then return false end
    if ent.ArkGrabUntil and CurTime() < ent.ArkGrabUntil then return false end

    local range = tonumber(data.grab_range) or 160
    local hold  = tonumber(data.grab_hold)  or 2.5

    -- Cible la plus proche DEVANT le porteur.
    local origin  = ply:GetPos()
    local forward = ply:GetAngles():Forward()
    local best, bestDist

    for _, tgt in ipairs(ents.FindInSphere(origin, range)) do
        -- Joueur, ou mannequin d'entrainement (tenu par le core, broye a chaque tick).
        if tgt ~= ply and ARK_EstCibleCombat(tgt) and tgt:Alive() then
            local diff = tgt:GetPos() - origin
            if forward:Dot(diff:GetNormalized()) > 0.35 then
                -- L'immunité anti-CC rend insaisissable : on ne veut pas d'une
                -- saisie qui immobilise visuellement sans bloquer réellement.
                if not (ARK_IsCCImmune and ARK_IsCCImmune(tgt)) then
                    local d = diff:LengthSqr()
                    if not bestDist or d < bestDist then best, bestDist = tgt, d end
                end
            end
        end
    end

    if not IsValid(best) then return false end

    if not (ARK_CC and ARK_CC.Add and ARK_CC.Add(best, GRAB_CC, GRAB_SRC, hold, ply)) then
        return false
    end

    ent.ArkGrabTarget = best
    ent.ArkGrabUntil  = CurTime() + hold

    -- Prise, puis maintien en boucle le temps de la saisie.
    playEntSeq(ent, ent.ArkGrabSeq, false)
    if ent.ArkGrabLoopSeq then
        local grabSeq = firstSeq(ent, ent.ArkGrabSeq)
        local dur = (grabSeq and grabSeq >= 0 and ent:SequenceDuration(grabSeq)) or 0.63
        local gen = ent.AnimGen
        timer.Simple(dur, function()
            if not IsValid(ent) or ent.AnimGen ~= gen then return end
            if not ent.ArkGrabUntil or CurTime() >= ent.ArkGrabUntil then return end
            local loop = firstSeq(ent, ent.ArkGrabLoopSeq)
            if loop and loop >= 0 then
                ent:ResetSequence(loop)
                ent:SetCycle(0)
                ent:SetPlaybackRate(1)
                ent.PlayAnim = true
                ent.AnimBusyUntil = ent.ArkGrabUntil
            end
        end)
    end

    if cfg.attackSound then ply:EmitSound(cfg.attackSound, 90, 95) end

    -- Dégâts périodiques pendant la prise.
    local tick    = tonumber(data.grab_tick) or 0.5
    local tickDmg = tonumber(data.grab_damage) or ((data.primaryDamage or 100) * 0.25)
    local tname   = grabTimer(ply)

    timer.Remove(tname)
    timer.Create(tname, tick, 0, function()
        if not IsValid(ply) or not IsValid(ent) or not IsValid(best) or not best:Alive()
            or not ent.ArkGrabUntil or CurTime() >= ent.ArkGrabUntil then
            ARK_SUSANO.ReleaseGrab(ply, ent)
            if IsValid(ent) then
                ent.PlayAnim = false
                ent.AnimBusyUntil = 0
                goRest(ent)
            end
            return
        end

        if CombatDamage and CombatDamage.Apply then
            CombatDamage:Apply(best, tickDmg, "physical", ply)
        end
    end)

    return true
end

-- Attack : attaque M1 (déléguée par les Perform*Attack globales).
-- slot (optionnel) : force la séquence d'attaque #slot (1 = M1, 2 = M2).
-- Sans slot : alterne les deux (comportement melee classique des armures).
function ARK_SUSANO.Attack(ply, cfg, slot)
    if not IsValid(ply) then return end
    local ent = ply[cfg.entField]
    if not IsValid(ent) then return end

    local data = getData(cfg, ply)
    if not data then return end

    -- L'anim en cours doit ALLER AU BOUT : empêche M1 et M2 de se couper
    -- mutuellement (spam M1/M2 ou M1 puis M2).
    if ent.AnimBusyUntil and CurTime() < ent.AnimBusyUntil then return end

    -- Cooldown par coup : M1/M2 lisent m1_cooldown/m2_cooldown en config
    -- (tunable menu équilibrage), suivis indépendamment. Sans slot (armures) =
    -- cooldown partagé via cfg.attackCooldown.
    local slotKey = slot or 0
    local cd
    if slot then
        cd = tonumber(data["m" .. slot .. "_cooldown"]) or cfg.attackCooldown or 2.0
    else
        cd = cfg.attackCooldown or 2.0
    end
    ent.LastAtkSlot = ent.LastAtkSlot or {}
    local last = ent.LastAtkSlot[slotKey]
    if last and CurTime() < last + cd then return end
    ent.LastAtkSlot[slotKey] = CurTime()

    local anims = cfg.attackAnims
    local animName
    local isFinisher = false

    -- Enchaînement M1 : l'entité déclare sa propre suite de coups, car elle
    -- seule connaît son modèle (le bras seul et le buste n'ont pas les mêmes
    -- séquences). La chaîne repart de zéro après combo_reset sans frappe.
    if slot == 1 and type(ent.ArkComboM1) == "table" and #ent.ArkComboM1 > 0 then
        local reset = tonumber(data.combo_reset) or 2.5
        local step  = ent.ArkComboStep or 0
        if not ent.ArkComboLast or CurTime() - ent.ArkComboLast > reset then step = 0 end

        step = step % #ent.ArkComboM1 + 1
        ent.ArkComboStep = step
        ent.ArkComboLast = CurTime()

        animName   = ent.ArkComboM1[step]
        isFinisher = (step == #ent.ArkComboM1)

    elseif slot == 2 and ent.ArkAtkM2 then
        -- Saisie : réservée au modèle qui la possède, et seulement si une
        -- cible saisissable est à portée. Sinon on retombe sur le coup lourd.
        if ent.ArkGrabSeq and ARK_SUSANO.TryGrab(ply, cfg, ent, data) then return end
        animName   = ent.ArkAtkM2
        isFinisher = true

    elseif slot and anims and anims[slot] then
        animName = anims[slot]
    elseif anims and #anims > 1 then
        animName = ent.NextAttackIsLong and anims[1] or anims[2]
        ent.NextAttackIsLong = not ent.NextAttackIsLong
    elseif anims then
        animName = anims[1]
    end
    if not animName then return end

    if cfg.attackMode == "player_anim" then
        if ARK_ANIM and ARK_ANIM.Play then ARK_ANIM:Play(ply, animName) end
    else
        playEntSeq(ent, animName, true)
    end

    local dmgValue  = data.primaryDamage or 100
    if slot then
        -- Multiplicateur de dégâts par coup (m1_dmg_mult/m2_dmg_mult),
        -- tunable menu équilibrage.
        dmgValue = dmgValue * (tonumber(data["m" .. slot .. "_dmg_mult"]) or 1)
    end
    -- Le dernier coup de l'enchaînement (et le coup lourd) frappe plus fort.
    if isFinisher then
        dmgValue = dmgValue * (tonumber(data.finisher_dmg_mult) or 1)
    end
    local hitRadius = data.hit_radius or cfg.defaultRadius or 350
    -- Les FX d'impact (particule + son) ne sont PAS ici : ils sont branchés sur
    -- le hook ARK_OnPlayerDamaged (voir plus bas), pour partir sur TOUS les
    -- dégâts infligés en susano, pas seulement sur ce M1.
    for _, target in ipairs(ents.FindInSphere(ply:GetPos(), hitRadius)) do
        if (target:IsPlayer() or target:IsNPC()) and target ~= ply then
            if CombatDamage and CombatDamage.Apply then
                CombatDamage:Apply(target, dmgValue, "physical", ply)
            else
                local dmg = DamageInfo()
                dmg:SetDamage(dmgValue)
                dmg:SetAttacker(ply)
                dmg:SetInflictor(ent)
                dmg:SetDamageType(DMG_SLASH)
                target:TakeDamageInfo(dmg)
            end
        end
    end

    if cfg.attackSound then ply:EmitSound(cfg.attackSound, 90, 100) end
end

-- Retourne la CFG du susano actif (avec FX) porté par ce joueur, ou nil.
local function activeSusanoCfg(ply)
    for _, cfg in pairs(ARK_SUSANO.Registry) do
        if cfg.susanoSounds and ply:GetNWBool(cfg.nwbool, false) then return cfg end
    end
    return nil
end

-- FX d'impact en Susano : particule colorée sur la victime + son cyclique.
-- Branché sur le système de dégâts d'ark_core (ARK_OnPlayerDamaged) : part sur
-- TOUTE source de dégâts infligée pendant le susano, pas juste le M1.
hook.Add("ARK_OnPlayerDamaged", "ARK_Susano_HitFX", function(target, damage, attacker)
    if not IsValid(target) or not IsValid(attacker) then return end
    if not attacker:IsPlayer() or attacker == target then return end

    local cfg = activeSusanoCfg(attacker)
    if not cfg then return end

    -- Particule colorée selon la pupille, sur la victime (throttle léger :
    -- le hook part une fois par instance de dégât).
    local ent = attacker[cfg.entField]
    if IsValid(ent) and ent.GetMSFX then
        local fx = ent:GetMSFX()
        if fx and fx.hit and CurTime() >= (target.Ark_SusanoHitPfxNext or 0) then
            target.Ark_SusanoHitPfxNext = CurTime() + 0.12
            ParticleEffect(fx.hit, target:GetPos() + Vector(0, 0, 40), Angle(0, 0, 0))
        end
    end

    -- Son d'impact cyclique 01 -> 02 -> 03 -> 01. Throttle par attaquant : un
    -- coup qui touche plusieurs cibles déclenche le hook une fois par cible.
    if CurTime() >= (attacker.Ark_SusanoHitSndNext or 0) then
        attacker.Ark_SusanoHitSndNext = CurTime() + 0.15
        local i = (attacker.Ark_SusanoHitIdx or 0) % #SND_HIT + 1
        attacker.Ark_SusanoHitIdx = i
        attacker:EmitSound(SND_HIT[i], 105, 100)
    end
end)

-- M1 golem : le Susano Complet ferme le mode combat (Ark_IsGolem), donc le
-- M1 ne peut PAS passer par sv_melee (qui exige InCombatMode). On l'écoute
-- directement en KeyPress, comme le golem de bois.
--
-- L'armure, elle, GARDE le mode combat : son M1 arrive déjà par sv_melee
-- (PerformSusanooArmorAttack). L'écouter ici aussi frapperait deux fois pour
-- un seul clic — d'où keyPressM2, qui ne prend que le clic droit.
hook.Add("KeyPress", "ARK_Susano_KeyPressM1", function(ply, key)
    local slot
    if key == IN_ATTACK then slot = 1        -- M1 = coup 1
    elseif key == IN_ATTACK2 then slot = 2   -- M2 = coup 2
    else return end
    if not IsValid(ply) then return end
    for _, cfg in pairs(ARK_SUSANO.Registry) do
        local takes = cfg.keyPressM1 or (cfg.keyPressM2 and slot == 2)
        if takes and ply:GetNWBool(cfg.nwbool, false) then
            ARK_SUSANO.Attack(ply, cfg, slot)
            return
        end
    end
end)

-- Son de kill en Susano Complet : cycle 01 -> 02 -> 03 -> 01.
--
-- ATTENTION : le système de dégâts ARK tue via target:Kill() (sv_damage.lua),
-- donc l'argument "attacker" de PlayerDeath n'est PAS le vrai tueur. ARK
-- stocke le vrai attaquant dans victim.Ark_FatalAttacker / Ark_LastAttackerTime
-- (sv_damage.lua). Même pattern de résolution que sh_stun.lua.
local KILL_CREDIT_WINDOW = 5

hook.Add("PlayerDeath", "ARK_Susano_KillSound", function(victim, _, attacker)
    if not IsValid(victim) then return end

    -- Fallback sur le vrai attaquant si l'argument n'est pas exploitable.
    if not (IsValid(attacker) and attacker:IsPlayer() and attacker ~= victim) then
        if (CurTime() - (victim.Ark_LastAttackerTime or 0)) <= KILL_CREDIT_WINDOW then
            attacker = victim.Ark_FatalAttacker
        end
    end

    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if attacker == victim then return end

    local active = false
    for _, cfg in pairs(ARK_SUSANO.Registry) do
        if cfg.susanoSounds and attacker:GetNWBool(cfg.nwbool, false) then
            active = true
            break
        end
    end
    if not active then return end

    local i = (attacker.Ark_SusanoKillIdx or 0) % #SND_KILL + 1
    attacker.Ark_SusanoKillIdx = i
    attacker:EmitSound(SND_KILL[i], 105, 100)
end)

-- ── Tick central unique : expiration + aura de brûlure de proximité ──
-- Remplace les 4 timers "DurationCheck" par un seul.
-- Purge des anciens timers per-fichier (persistent en hot-reload lua_refresh).
timer.Remove("SusanooArmor_DurationCheck")
timer.Remove("SusanoShisuiArmure_DurationCheck")
timer.Remove("Susano_Complet_Duration")
timer.Remove("SusanoShisuiComplet_Duration")

timer.Create("ARK_Susano_CentralTick", 0.5, 0, function()
    local players = player.GetAll()
    for _, cfg in pairs(ARK_SUSANO.Registry) do
        for i = 1, #players do
            local ply = players[i]
            if IsValid(ply) and ply:GetNWBool(cfg.nwbool, false) then
                local endT = ply[cfg.endField]
                if endT and CurTime() >= endT then
                    ARK_SUSANO.Disable(ply, cfg)
                elseif cfg.aura and ARK_ApplyBurn then
                    local data = getData(cfg, ply)
                    if data and data.burnDamage and data.auraRadius then
                        local burnData = {
                            duration        = data.burnDuration or 3,
                            tick_rate       = data.burnTick or 0.5,
                            damage_per_tick = data.burnDamage,
                            jutsu_id        = "susano_aura_" .. ply:EntIndex(),
                        }
                        local origin = ply:GetPos()
                        local centre = ply:WorldSpaceCenter()
                        -- ligne de vue : l'aura ne brule plus a travers murs et etages (report #41)
                        for _, tgt in ipairs(ents.FindInSphere(origin, data.auraRadius)) do
                            -- Mannequin d'entrainement compris : la brulure du core le prend.
                            if tgt ~= ply and ARK_EstCibleCombat(tgt) and tgt:Alive()
                                and not util.TraceLine({ start = centre, endpos = tgt:WorldSpaceCenter(), mask = MASK_SOLID_BRUSHONLY }).Hit then
                                ARK_ApplyBurn(tgt, ply, burnData)
                            end
                        end
                    end
                end
            end
        end
    end
end)

