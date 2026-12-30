-- oink.industries
-- lua source: addons/ark_anims/lua/autorun/cl_emote_gesture.lua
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

if not CLIENT then return end

local EMOTE_SLOT = GESTURE_SLOT_CUSTOM
local LERP_DURATION = 0.12
local SYNC_RETRY_DELAYS = { 0.5, 1.0, 2.0, 4.0, 8.0 }

local _EmoteState = {}

-- Fondus enchaines (21/11/2026, ark_anims/cl_fondu.lua) : deux emplacements
-- (CUSTOM + SWIM ; SWIM n'est joue que par le mode ermite, ou l'on ne danse
-- pas), vrai fondu entre deux emotes, sortie d'une emote unique en douceur au
-- lieu de l'extinction seche du moteur. Pas VCD : le jeu de base y rejoue la
-- main a l'oreille A CHAQUE IMAGE tant qu'on ecrit dans le chat.
-- `ark_anim_fondu 0` ramene le comportement d'avant pour la session.
include("ark_anims/cl_fondu.lua")
local CANAL = (ARK_FONDU and ARK_FONDU.Canal("emote", EMOTE_SLOT, GESTURE_SLOT_SWIM)) or nil
local function Fondus()
    return CANAL ~= nil and ARK_FONDU ~= nil and ARK_FONDU.Actif()
end
local EMOTE_FONDU_ARRET = 0.3   -- Solve : 0,3 s a l'arret d'une emote

local function startFadeIn(ply)
    if ply:IsDormant() and ply ~= LocalPlayer() then
        ply:AnimSetGestureWeight(EMOTE_SLOT, 1)
        return
    end
    ply._arkEmoteStartLerp = CurTime()
    ply._arkEmoteEndLerp   = CurTime() + LERP_DURATION
    ply._arkEmoteLerpFrom  = 0
    ply._arkEmoteLerpTo    = 1
end

local function startFadeOut(ply)
    if ply:IsDormant() and ply ~= LocalPlayer() then
        ply:AnimSetGestureWeight(EMOTE_SLOT, 0)
        ply:AnimResetGestureSlot(EMOTE_SLOT)
        return
    end
    ply._arkEmoteStartLerp = CurTime()
    ply._arkEmoteEndLerp   = CurTime() + LERP_DURATION
    ply._arkEmoteLerpFrom  = 1
    ply._arkEmoteLerpTo    = 0
end

-- Jeton par joueur (ply._arkEmoteToken), incrémenté à chaque Play ET chaque
-- Stop reçu. Une relance différée (modèle ou séquence pas encore prêts) qui
-- arrive après un Stop relançait l'émote arrêtée, puis la mémorisait en boucle
-- pour chaque retour dans le PVS. Elle compare son jeton et abandonne s'il a
-- changé entre-temps.
local function bumpEmoteToken(ply)
    local token = (ply._arkEmoteToken or 0) + 1
    ply._arkEmoteToken = token
    return token
end

local function tryPlayEmoteGesture(ply, seq, bLoop, iRetry, token)
    if not IsValid(ply) then return end
    iRetry = iRetry or 0

    local seqid = ply:LookupSequence(seq)
    if (not seqid or seqid <= 0) and ARK_ANIM and ARK_ANIM.LookupBest then
        local rid, resolved = ARK_ANIM:LookupBest(ply, seq)
        if rid and rid > 0 then seqid, seq = rid, resolved end
    end
    if not seqid or seqid <= 0 then
        iRetry = iRetry + 1
        if iRetry <= #SYNC_RETRY_DELAYS then
            local delay = SYNC_RETRY_DELAYS[iRetry]
            timer.Simple(delay, function()
                -- Un Play ou un Stop est arrivé depuis : cette tentative est périmée.
                if not IsValid(ply) or ply._arkEmoteToken ~= token then return end
                tryPlayEmoteGesture(ply, seq, bLoop, iRetry, token)
            end)
        else
            print("[ARK EMOTE] Sequence introuvable apres " .. #SYNC_RETRY_DELAYS .. " retries : " .. seq)
        end
        return
    end

    local act = ply:GetSequenceActivity(seqid)
    local bAutoKill = not bLoop

    if Fondus() then
        CANAL:Jouer(ply, seqid, { boucle = bLoop, immediat = ply:IsDormant() and ply ~= LocalPlayer() })
        _EmoteState[ply] = {
            seqName = seq, seqId = seqid, activity = act, autoKill = bAutoKill, isLoop = bLoop, token = token,
        }
        return
    end

    local isChaining = (_EmoteState[ply] ~= nil)

    if act and act ~= -1 then
        ply:AnimRestartGesture(EMOTE_SLOT, act, bAutoKill)
    else
        ply:AddVCDSequenceToGestureSlot(EMOTE_SLOT, seqid, 0, bAutoKill)
    end

    if isChaining then

        ply:AnimSetGestureWeight(EMOTE_SLOT, 1)
        ply._arkEmoteStartLerp = nil
        ply._arkEmoteEndLerp   = nil
    else
        startFadeIn(ply)
    end

    _EmoteState[ply] = {
        seqName  = seq,
        seqId    = seqid,
        activity = act,
        autoKill = bAutoKill,
        isLoop   = bLoop,
        token    = token,
    }
end

net.Receive("ARK_Emote_Anim_Play", function()
    local ply   = net.ReadEntity()
    local seq   = net.ReadString()
    local bLoop = net.ReadBool()
    if not IsValid(ply) then return end

    tryPlayEmoteGesture(ply, seq, bLoop, 0, bumpEmoteToken(ply))
end)

net.Receive("ARK_Emote_Anim_Stop", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    -- Le Stop périme toute relance en attente et efface l'état mémorisé :
    -- plus rien à réappliquer au prochain retour dans le PVS.
    bumpEmoteToken(ply)
    _EmoteState[ply] = nil
    if Fondus() then
        if ply:IsDormant() and ply ~= LocalPlayer() then CANAL:Vider(ply) else CANAL:Arreter(ply, EMOTE_FONDU_ARRET) end
        return
    end
    startFadeOut(ply)
end)

hook.Add("PostPlayerDraw", "ARK_Emote_Gesture_Weight", function(ply)
    local endLerp = ply._arkEmoteEndLerp
    if not endLerp then return end

    local now = CurTime()

    if now >= endLerp then
        if ply._arkEmoteLerpTo == 0 then
            ply:AnimSetGestureWeight(EMOTE_SLOT, 0)
            ply:AnimResetGestureSlot(EMOTE_SLOT)
        else
            ply:AnimSetGestureWeight(EMOTE_SLOT, 1)
        end
        ply._arkEmoteStartLerp = nil
        ply._arkEmoteEndLerp   = nil
        ply._arkEmoteLerpFrom  = nil
        ply._arkEmoteLerpTo    = nil
        return
    end

    local t = math.Clamp((now - ply._arkEmoteStartLerp) / LERP_DURATION, 0, 1)
    local weight = Lerp(t, ply._arkEmoteLerpFrom or 0, ply._arkEmoteLerpTo or 0)
    ply:AnimSetGestureWeight(EMOTE_SLOT, weight)
end)

hook.Add("NotifyShouldTransmit", "ARK_Emote_Gesture_PVS", function(ent, bShouldTransmit)
    if not bShouldTransmit then return end
    if not IsValid(ent) or not ent:IsPlayer() then return end

    local state = _EmoteState[ent]
    if not state or not state.isLoop then return end

    -- État posé par un Play depuis lequel un autre Play ou un Stop est arrivé :
    -- périmé, on l'efface au lieu de rejouer une émote arrêtée.
    if state.token ~= ent._arkEmoteToken then
        _EmoteState[ent] = nil
        return
    end

    local seqid = ent:LookupSequence(state.seqName or "")
    if not seqid or seqid <= 0 then return end

    if Fondus() then
        CANAL:Jouer(ent, seqid, { boucle = true, immediat = true })
        return
    end

    -- Même choix que tryPlayEmoteGesture : sans activité (-1), seule la
    -- séquence VCD joue ; AnimRestartGesture(-1) ne jouait rien.
    local act = ent:GetSequenceActivity(seqid)
    if act and act ~= -1 then
        ent:AnimRestartGesture(EMOTE_SLOT, act, state.autoKill or false)
    else
        ent:AddVCDSequenceToGestureSlot(EMOTE_SLOT, seqid, 0, state.autoKill or false)
    end
    ent:AnimSetGestureWeight(EMOTE_SLOT, 1)
end)

hook.Add("EntityRemoved", "ARK_Emote_Gesture_Cleanup", function(ent)
    _EmoteState[ent] = nil
end)

