-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/cl_anim.lua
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

local ANIM_SLOT = GESTURE_SLOT_ATTACK_AND_RELOAD
local LERP_DURATION = 0.12
local SYNC_RETRY_DELAYS = { 0.5, 1.0, 2.0, 4.0, 8.0 }
local STUDIO_LOOPING_FLAG = 32768

local _AnimState = {}

-- ── FONDUS ENCHAINES (21/11/2026) ──────────────────────────────────────────
--  Les gestes passent par le moteur de fondus (ark_anims/cl_fondu.lua) : deux
--  emplacements alternes, vrai fondu entre deux gestes enchaines, derniere
--  image tenue pendant la sortie. GRENADE et FLINCH : jamais joues ailleurs
--  dans le depot (GRENADE n'etait que remis a zero). ATTACK_AND_RELOAD, le
--  plus bas, porte desormais le fondu de la couche de base (sous les gestes).
--  `ark_anim_fondu 0` (console, session seulement) ramene exactement le
--  comportement d'avant, emplacement d'origine compris.
if CLIENT then include("ark_anims/cl_fondu.lua") end
-- Ce fichier tourne aussi cote SERVEUR (reconciliation des boucles) : la,
-- pas de moteur de fondus, CANAL reste nil et tout passe par l'ancien chemin.
local CANAL = (CLIENT and ARK_FONDU and ARK_FONDU.Canal("anim", GESTURE_SLOT_GRENADE, GESTURE_SLOT_FLINCH)) or nil
local function Fondus()
    return CANAL ~= nil and ARK_FONDU ~= nil and ARK_FONDU.Actif()
end
if CANAL then
    CANAL.surFin = function(ply, seq)
        local s = _AnimState[ply]
        if s and s.seqId == seq and not s.isLoop then _AnimState[ply] = nil end
    end
end

-- La sequence jouee en geste par ce joueur, ou nil. Lue par la posture du
-- kunai Minato, qui s'efface (et range le kunai) devant une autre technique.
ARK_ANIM = ARK_ANIM or {}
function ARK_ANIM.GesteEnCours(ply)
    local s = _AnimState[ply]
    return s and s.seqName
end

-- Vitesse de lecture du geste en cours, s'il joue la sequence `seq` (sinon nil). Lue par la sequence principale du combo
-- du Juken parfait (sh_movement_anims.lua), qui joue la meme sequence sous le geste.
function ARK_ANIM.VitesseGeste(ply, seq)
    local s = _AnimState[ply]
    return s and s.seqName == seq and s.playbackRate or nil
end

-- Emplacement de geste ou joue le geste en cours (avec les fondus, il alterne
-- entre GRENADE et FLINCH ; sans eux, ATTACK_AND_RELOAD). Pour les systemes
-- qui lisent la couche du joueur (miroir de la transformation Enma...).
function ARK_ANIM.SlotGeste(ply)
    if Fondus() then return CANAL:SlotPrincipal(ply) or ANIM_SLOT end
    return ANIM_SLOT
end

-- Meme chose, borne dans le temps : un geste unique n'est plus rendu passe la
-- duree que le serveur a annoncee (+ GESTE_MARGE). Il se relache normalement a
-- 0,98 de son cycle (UpdateAnimation plus bas) ; mais ce hook ne tourne pas si
-- un autre UpdateAnimation rend true avant lui, et l'etat resterait colle
-- jusqu'au geste suivant. Lu par le combat ark_toshi : sa posture s'efface tant
-- qu'une technique joue, et doit revenir ensuite (16/11/2026). Une boucle n'a
-- pas de fin annoncee : rendue tant qu'elle tourne.
local GESTE_MARGE = 0.25
function ARK_ANIM.GesteJoue(ply)
    local s = _AnimState[ply]
    if not s then return end
    if s.fin and CurTime() > s.fin + GESTE_MARGE then return end
    return s.seqName
end

-- ── UNE BOUCLE ARRETEE NE DOIT PAS REVENIR ─────────────────────────────────
--
--  Deux chemins pouvaient relancer chez un observateur une boucle que le
--  serveur venait d'arreter :
--
--  1. Les relances differees de TrySyncGestureAnim (sequence pas encore
--     trouvee sur le model : 0,5 / 1 / 2 / 4 / 8 s) partaient quoi qu'il
--     arrive, meme si un Stop etait recu entre-temps. D'ou un JETON par
--     joueur, incremente a chaque Play ou Stop accepte : une relance dont le
--     jeton a change est perimee et abandonne.
--
--  2. Le message Stop part tout de suite, mais Ark_GestureAnimCurrent = ""
--     (ARK_NV, BROADCAST) ne part qu'au flush du tick suivant. Si la
--     reconciliation (toutes les 2 s) ou la resynchro d'entree dans le PVS
--     tombe entre les deux, elle relit l'ancienne sequence et rejoue la
--     boucle. D'ou une GARDE par joueur : pendant STOP_GUARD_WINDOW apres un
--     Stop recu, la sequence que ce Stop vient d'arreter est ignoree par ces
--     deux chemins, le temps que la variable arrive.
--
--  Table de garde creee UNE fois par joueur puis reutilisee (0 allocation au
--  Stop suivant). Rien de tout ca ne tourne par image.
local STOP_GUARD_WINDOW = 3
local _AnimToken = {}
local _StopGuard = {}

-- Vrai si `seq` est la boucle qu'un Stop recu il y a moins de
-- STOP_GUARD_WINDOW secondes vient d'arreter (valeur encore perimee).
local function IsRecentlyStopped(ply, seq)
    local g = _StopGuard[ply]
    if not g or not g.t then return false end
    if CurTime() - g.t > STOP_GUARD_WINDOW then return false end
    return seq == g.nwSeq or seq == g.loopSeq
end

-- Fondus tunables live via convars repliquees (defaut plus long que l'ancien
-- 0.12 fixe -> transition d'anim plus douce). LERP_DURATION reste le fallback.
local _blendCV, _chainCV
local function BlendTime()
    _blendCV = _blendCV or GetConVar("ark_anim_blend_time")
    return (_blendCV and _blendCV:GetFloat()) or LERP_DURATION
end
local function ChainBlend()
    _chainCV = _chainCV or GetConVar("ark_anim_chain_blend")
    return (_chainCV and _chainCV:GetFloat()) or 0.10
end

local function OutCubic(t)
    t = 1 - t
    return 1 - t * t * t
end

-- QW6 : phase d'un loop a la re-entree PVS. Au lieu de repartir cycle 0
-- (saut visible), on estime le cycle depuis le timestamp de depart NW.
local function LoopStartCycle(ent, seq, pbRate)
    local startT = ent:GetNWFloat("Ark_GestureAnimStart", 0)
    if startT <= 0 then return 0 end
    local sid = ent:LookupSequence(seq)
    if not sid or sid <= 0 then return 0 end
    local full = ent:SequenceDuration(sid)
    if not full or full <= 0 then return 0 end
    local c = ((CurTime() - startT) * (pbRate or 1) / full) % 1
    if c ~= c or c < 0 then return 0 end
    return math.Clamp(c, 0, 0.999)
end

local function TrySyncGestureAnim(ply, seq, bLoop, iRetry, playbackRate, startCycle, animDur, token)
    if not IsValid(ply) then return end
    iRetry = iRetry or 0
    -- Jeton capture a l'appel initial, transmis tel quel aux relances
    token = token or _AnimToken[ply] or 0
    playbackRate = tonumber(playbackRate) or 1
    if playbackRate <= 0 or playbackRate ~= playbackRate then playbackRate = 1 end

    startCycle = tonumber(startCycle) or 0
    if startCycle ~= startCycle or startCycle < 0 then startCycle = 0 end
    startCycle = math.Clamp(startCycle, 0, 0.999)

    -- Deja connu comme absent sur ce model (retries epuises) -> on ne relance pas de cycle
    if ARK_ANIM and ARK_ANIM._clMissing then
        if ARK_ANIM._clMissing[(ply:GetModel() or "") .. "|" .. seq] then return end
    end

    -- Nom tel que le serveur l'ecrit dans Ark_GestureAnimCurrent, avant toute
    -- resolution locale : c'est lui que la garde de Stop doit reconnaitre.
    local netSeq = seq

    -- Resolution robuste : nom exact, sinon variantes/equivalences selon la base wiltOS
    local seqid = ply:LookupSequence(seq)
    if (not seqid or seqid <= 0) and ARK_ANIM and ARK_ANIM.LookupBest then
        local rid, resolved = ARK_ANIM:LookupBest(ply, seq)
        if rid and rid > 0 then seqid, seq = rid, resolved end
    end

    if not seqid or seqid <= 0 then
        iRetry = iRetry + 1
        if iRetry <= #SYNC_RETRY_DELAYS then
            -- retry SILENCIEUX (le model / l'extension wiltOS peut se merger un peu plus tard)
            timer.Simple(SYNC_RETRY_DELAYS[iRetry], function()
                -- Un Play ou un Stop recu entre-temps a change le jeton :
                -- relance perimee, la jouer ressusciterait une anim arretee.
                if (_AnimToken[ply] or 0) ~= token then return end
                TrySyncGestureAnim(ply, seq, bLoop, iRetry, playbackRate, startCycle, animDur, token)
            end)
        else
            -- retries epuises : marque l'anim absente sur ce model (stoppe les cycles suivants) + 1 seul warn
            ARK_ANIM = ARK_ANIM or {}
            ARK_ANIM._clMissing = ARK_ANIM._clMissing or {}
            local mk = (IsValid(ply) and ply:GetModel() or "") .. "|" .. seq
            if not ARK_ANIM._clMissing[mk] then
                ARK_ANIM._clMissing[mk] = true
                print("[ARK ANIM] '" .. seq .. "' introuvable sur la base d'anim du model (ignoree)")
            end
        end
        return
    end

    if Fondus() then
        -- La sequence exacte (AddVCDSequenceToGestureSlot), jamais son activite :
        -- AnimRestartGesture(act) laisse le moteur tirer UNE des sequences qui
        -- portent cette activite, pas forcement celle demandee.
        CANAL:Jouer(ply, seqid, {
            boucle = bLoop, vitesse = playbackRate, cycle = startCycle, duree = animDur,
            immediat = ply:IsDormant() and ply ~= LocalPlayer(),
        })
        _AnimState[ply] = {
            seqName = seq, netSeq = netSeq, seqId = seqid,
            activity = ply:GetSequenceActivity(seqid), autoKill = not bLoop, isLoop = bLoop,
            playbackRate = playbackRate, startCycle = startCycle,
            fin = (not bLoop and animDur and animDur > 0) and (CurTime() + animDur) or nil,
        }
        return
    end

    local isChaining = (_AnimState[ply] ~= nil)

    local act = ply:GetSequenceActivity(seqid)
    local bAutoKill = not bLoop

    if startCycle > 0 then

        ply:AnimResetGestureSlot(ANIM_SLOT)
        ply._arkAnimStartLerp = nil
        ply._arkAnimEndLerp = nil
        ply._arkAnimLerpFrom = nil
        ply._arkAnimLerpTo = nil
        ply:AddVCDSequenceToGestureSlot(ANIM_SLOT, seqid, startCycle, bAutoKill)
    elseif act and act ~= -1 then
        ply:AnimRestartGesture(ANIM_SLOT, act, bAutoKill)
    else
        ply:AddVCDSequenceToGestureSlot(ANIM_SLOT, seqid, 0, bAutoKill)
    end

    if ply.SetLayerPlaybackRate then
        ply:SetLayerPlaybackRate(ANIM_SLOT, playbackRate)
    end

    if ply:IsDormant() and ply ~= LocalPlayer() then
        ply:AnimSetGestureWeight(ANIM_SLOT, 1)
        ply._arkAnimWeight = 1
    elseif isChaining then
        -- Enchainement (combo, mudra->lancer) : au lieu de claquer le poids a 1
        -- (hard-cut), on cross-fade depuis le poids courant du geste sortant
        -- vers 1 sur une courte fenetre -> plus de "pop" entre deux coups.
        ply._arkAnimStartLerp = CurTime()
        ply._arkAnimEndLerp = CurTime() + ChainBlend()
        ply._arkAnimLerpFrom = ply._arkAnimWeight or 1
        ply._arkAnimLerpTo = 1
    else
        -- QW4 : fondu d'entree adaptatif a la duree de l'anim. Un cast tres
        -- court ne se voit pas ecrase par un fondu de 0.22s (et un long garde
        -- le fondu plein). Fallback BlendTime() si la duree est inconnue.
        local bt = BlendTime()
        if animDur and animDur > 0 then
            bt = math.Clamp(animDur * 0.35, 0.06, bt)
        end
        ply._arkAnimStartLerp = CurTime()
        ply._arkAnimEndLerp = CurTime() + bt
        ply._arkAnimLerpFrom = 0
        ply._arkAnimLerpTo = 1
    end

    -- Flag de loop QC calculé une seule fois ici : GetSequenceFlags était
    -- rappelé pour chaque joueur à chaque frame dans UpdateAnimation
    local seqLoopingQC = false
    if ply.GetSequenceFlags then
        local flags = ply:GetSequenceFlags(seqid) or 0
        seqLoopingQC = bit.band(flags, STUDIO_LOOPING_FLAG) ~= 0
    end

    _AnimState[ply] = {
        seqName = seq,
        netSeq = netSeq,
        seqId = seqid,
        activity = act,
        autoKill = bAutoKill,
        isLoop = bLoop,
        wrapLastCycle = nil,
        playbackRate = playbackRate,
        startCycle = startCycle,
        seqLoopingQC = seqLoopingQC,
        -- fin annoncee par le serveur (geste unique), lue par GesteJoue
        fin = (not bLoop and animDur and animDur > 0) and (CurTime() + animDur) or nil,
    }
end

-- GESTE PREDIT DU JOUEUR LOCAL (21/11/2026, poings du nouveau combat d'ark_toshi, cl_ark_toshi_poings.lua) : le coup
-- part a l'image du clic, avec le meme chemin que le geste du serveur ; le message du serveur le confirme ensuite
-- (Ark_Toshi.ConfirmerCoupPoings, plus bas : il n'est alors pas rejoue) ou le coupe (ArreterLocal).
function ARK_ANIM.JouerLocal(ply, seq, bLoop, playbackRate, startCycle, animDur)
    if not IsValid(ply) or not seq then return end
    _AnimToken[ply] = (_AnimToken[ply] or 0) + 1
    TrySyncGestureAnim(ply, seq, bLoop, 0, playbackRate, startCycle, animDur)
    local s = _AnimState[ply]
    return s and s.netSeq == seq and s or nil
end
-- arret du geste local (coup predit que le serveur a refuse) : meme fondu de sortie qu'un Stop recu
function ARK_ANIM.ArreterLocal(ply, etat)
    if not IsValid(ply) then return end
    if etat ~= nil and _AnimState[ply] ~= etat then return end
    _AnimToken[ply] = (_AnimToken[ply] or 0) + 1
    ply._arkAnimStartLerp = CurTime()
    ply._arkAnimEndLerp = CurTime() + BlendTime()
    ply._arkAnimLerpFrom = ply._arkAnimWeight or 1
    ply._arkAnimLerpTo = 0
    _AnimState[ply] = nil
end

net.Receive("ARK_PlayAnimation", function()
    local ply = net.ReadEntity()
    local seq = net.ReadString()
    local bLoop = net.ReadBool()
    local playbackRate = net.ReadFloat()
    local startCycle = net.ReadFloat()
    local animDur = net.ReadFloat()
    if not IsValid(ply) then return end

    if ply:GetNWBool("Ark_KO", false) then
        local painSeq = (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_ko_loop"]) or "arkaia_m_beaten_bellydown_large_loop"
        if seq ~= painSeq then
            return
        end
    end

    -- le coup que le joueur local a deja lance a son clic (poings du nouveau combat) : confirme, pas rejoue
    if ply == LocalPlayer() and Ark_Toshi and Ark_Toshi.ConfirmerCoupPoings
        and Ark_Toshi.ConfirmerCoupPoings(ply, seq, bLoop, playbackRate, animDur) then
        return
    end

    -- Play accepte : toute relance en attente pour ce joueur est perimee.
    _AnimToken[ply] = (_AnimToken[ply] or 0) + 1

    -- La boucle que le dernier Stop avait arretee est REJOUEE : elle redevient
    -- legitime dans Ark_GestureAnimCurrent, la garde ne doit plus masquer CE
    -- nom (l'autre nom memorise, s'il differe, reste garde).
    local g = _StopGuard[ply]
    if bLoop and g then
        if g.nwSeq == seq then g.nwSeq = nil end
        if g.loopSeq == seq then g.loopSeq = nil end
    end

    TrySyncGestureAnim(ply, seq, bLoop, 0, playbackRate, startCycle, animDur)
end)

net.Receive("ARK_StopAnimation", function()
    local ply = net.ReadEntity()
    local bForce = net.ReadBool()
    if not IsValid(ply) then return end

    -- Le garde KO empeche d'interrompre l'animation de KO, mais il doit ceder
    -- devant un NETTOYAGE (mort, sortie de l'eau, fin de technique) : sinon
    -- l'anim en boucle reste jouee pour toujours chez ce client, l'emetteur
    -- ayant deja oublie qu'elle tournait. Meme raison que le bForce serveur.
    if not bForce and ply:GetNWBool("Ark_KO", false) then
        return
    end

    -- Stop accepte : les relances en attente abandonnent (jeton change), et la
    -- boucle arretee est memorisee pour que la reconciliation et la resynchro
    -- PVS ne la relisent pas avant l'arrivee de Ark_GestureAnimCurrent = "".
    -- Deux noms : la valeur de la variable A CET INSTANT (celle, perimee,
    -- qu'elles reliraient — y compris chez un observateur sans etat local) et
    -- la boucle effectivement jouee ici (si la variable n'est pas encore a jour).
    _AnimToken[ply] = (_AnimToken[ply] or 0) + 1
    local state = _AnimState[ply]
    local g = _StopGuard[ply]
    if not g then
        g = {}
        _StopGuard[ply] = g
    end
    g.t = CurTime()
    g.nwSeq = ply:GetNWString("Ark_GestureAnimCurrent", "")
    g.loopSeq = (state and state.isLoop) and state.netSeq or nil

    if Fondus() then
        -- tous les gestes du canal s'effacent ensemble (GRENADE porte la
        -- seconde voix : on ne la remet plus a zero d'un coup ici)
        if ply:IsDormant() and ply ~= LocalPlayer() then
            CANAL:Vider(ply)
        else
            CANAL:Arreter(ply)
        end
        _AnimState[ply] = nil
        ply:AnimResetGestureSlot(GESTURE_SLOT_JUMP)
        return
    end

    if ply:IsDormant() and ply ~= LocalPlayer() then
        ply:AnimSetGestureWeight(ANIM_SLOT, 0)
        ply:AnimResetGestureSlot(ANIM_SLOT)
    else
        ply._arkAnimStartLerp = CurTime()
        ply._arkAnimEndLerp = CurTime() + BlendTime()
        ply._arkAnimLerpFrom = 1
        ply._arkAnimLerpTo = 0
    end

    _AnimState[ply] = nil

    ply:AnimResetGestureSlot(GESTURE_SLOT_GRENADE)
    ply:AnimResetGestureSlot(GESTURE_SLOT_JUMP)
end)

hook.Add("UpdateAnimation", "ARK_Anim_CombatWeight", function(ply)
    local state = _AnimState[ply]
    if not state then return end
    if state.isLoop then return end
    if Fondus() then return end   -- poids et fin geres par le moteur de fondus

    local cycle = ply:GetLayerCycle(ANIM_SLOT) or 0

    local seqLoopingQC = state.seqLoopingQC or false

    if seqLoopingQC then
        local wlast = state.wrapLastCycle
        state.wrapLastCycle = cycle
        if wlast ~= nil and cycle < wlast - 0.02 and wlast > 0.2 then
            _AnimState[ply] = nil
            ply:AnimSetGestureWeight(ANIM_SLOT, 0)
            ply:AnimResetGestureSlot(ANIM_SLOT)
            return
        end
    end

    if cycle > 0.7 then
        local falloff = (cycle - 0.7) / 0.3
        local weight = math.Clamp(1 - OutCubic(falloff), 0.05, 1)
        ply:AnimSetGestureWeight(ANIM_SLOT, weight)
        ply._arkAnimWeight = weight
    else

        ply:AnimSetGestureWeight(ANIM_SLOT, 1)
        ply._arkAnimWeight = 1
    end

    if cycle >= 0.98 and not seqLoopingQC then
        _AnimState[ply] = nil
        ply:AnimSetGestureWeight(ANIM_SLOT, 0)
        ply:AnimResetGestureSlot(ANIM_SLOT)
    end
end)

hook.Add("PostPlayerDraw", "ARK_Anim_GestureWeight", function(ply)
    local endLerp = ply._arkAnimEndLerp
    if not endLerp then return end

    local now = CurTime()

    if now >= endLerp then

        if ply._arkAnimLerpTo == 0 then
            ply:AnimSetGestureWeight(ANIM_SLOT, 0)
            ply:AnimResetGestureSlot(ANIM_SLOT)
        end

        ply._arkAnimWeight = ply._arkAnimLerpTo or 0
        ply._arkAnimStartLerp = nil
        ply._arkAnimEndLerp = nil
        ply._arkAnimLerpFrom = nil
        ply._arkAnimLerpTo = nil
        return
    end

    -- Easing OutCubic au lieu d'une rampe lineaire : le fondu du poids de
    -- geste (entree/sortie d'anim) est visuellement plus doux sur les
    -- epaules/bras. Zero cout supplementaire, meilleure fluidite percue.
    -- Fenetre lue depuis start/end (peut valoir BlendTime OU ChainBlend).
    local startLerp = ply._arkAnimStartLerp or now
    local dur = endLerp - startLerp
    local t = dur > 0 and math.Clamp((now - startLerp) / dur, 0, 1) or 1
    local weight = Lerp(OutCubic(t), ply._arkAnimLerpFrom or 0, ply._arkAnimLerpTo or 0)
    ply:AnimSetGestureWeight(ANIM_SLOT, weight)
    ply._arkAnimWeight = weight
end)

hook.Add("NotifyShouldTransmit", "ARK_Anim_ResyncPVS", function(ent, bShouldTransmit)
    if not IsValid(ent) or not ent:IsPlayer() then return end

    if not bShouldTransmit then
        _AnimState[ent] = nil
        if Fondus() then CANAL:Vider(ent) end
        ent:AnimSetGestureWeight(ANIM_SLOT, 0)
        ent:AnimResetGestureSlot(ANIM_SLOT)
        return
    end

    local currentAnim = ent:GetNWString("Ark_GestureAnimCurrent", "")
    if currentAnim == "" then
        if _AnimState[ent] then
            _AnimState[ent] = nil
            if Fondus() then CANAL:Vider(ent) end
            ent:AnimSetGestureWeight(ANIM_SLOT, 0)
            ent:AnimResetGestureSlot(ANIM_SLOT)
        end
        return
    end

    -- Valeur perimee d'une boucle qu'un Stop vient d'arreter : ne pas la
    -- relancer, Ark_GestureAnimCurrent = "" est en route.
    if IsRecentlyStopped(ent, currentAnim) then return end

    local bLoop = ent:GetNWBool("Ark_GestureAnimLoop", false)
    local pbRate = ent:GetNWFloat("Ark_GestureAnimPBRate", 1)
    local phase = bLoop and LoopStartCycle(ent, currentAnim, pbRate) or 0
    TrySyncGestureAnim(ent, currentAnim, bLoop, 0, pbRate, phase)
end)

hook.Add("EntityRemoved", "ARK_Anim_Cleanup", function(ent)
    _AnimState[ent] = nil
    _AnimToken[ent] = nil
    _StopGuard[ent] = nil
end)

local function ReconcileGestureAnim(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply:IsDormant() then return end

    local desired = ply:GetNWString("Ark_GestureAnimCurrent", "")
    local state = _AnimState[ply]

    if desired ~= "" then
        local needApply = (not state) or (state.isLoop and state.seqName ~= desired)
        if not needApply then return end

        -- Boucle qu'un Stop vient d'arreter, variable pas encore remise a "" :
        -- la rejouer (ou l'imposer a la place d'une nouvelle) serait le bug.
        if IsRecentlyStopped(ply, desired) then return end

        if ply:GetNWBool("Ark_KO", false) then
            local painSeq = (ARK_ANIM and ARK_ANIM.Sequences and ARK_ANIM.Sequences["ark_ko_loop"]) or "arkaia_m_beaten_bellydown_large_loop"
            if desired ~= painSeq then return end
        end

        local pbRate = ply:GetNWFloat("Ark_GestureAnimPBRate", 1)
        TrySyncGestureAnim(ply, desired, true, 0, pbRate, LoopStartCycle(ply, desired, pbRate))
    elseif state and state.isLoop then
        _AnimState[ply] = nil
        if Fondus() then
            CANAL:Arreter(ply)
        else
            ply:AnimSetGestureWeight(ANIM_SLOT, 0)
            ply:AnimResetGestureSlot(ANIM_SLOT)
        end
    end
end

timer.Create("ARK_Anim_Reconcile", 2, 0, function()
    local players = player.GetAll()
    for i = 1, #players do
        ReconcileGestureAnim(players[i])
    end
end)

hook.Add("StartCommand", "ARK_BlockClientInputsWhenKO", function(ply, cmd)
    if ply:GetNWBool("Ark_KO", false) then
        cmd:ClearMovement()
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
        cmd:RemoveKey(IN_JUMP)
    end
end)

