-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/sh_ark_combo.lua
--[[
    Arkaia — Enchaineur d'animations : lecture partagée

    Deux modes :
      "timeline" — rejoue le combo exactement comme il a été monté (gestes inclus).
                   Ce que tu vois dans le banc de montage, tu l'as en jeu.
      "chain"    — le joueur enchaîne lui-même : chaque coup n'accepte le suivant
                   qu'une fois sa fenêtre de cancel ouverte. C'est le mode combat.

    Le cycle est piloté image par image, exactement comme dans l'éditeur : c'est
    ce qui garantit que le rognage et la vitesse donnent le même rendu ici et là.
]]

ARK_COMBOS = ARK_COMBOS or {}
ARK_COMBO  = ARK_COMBO  or {}

ARK_COMBO.LAYER_BODY    = 1
ARK_COMBO.LAYER_GESTURE = 2

-- Une seule intention pour le coup suivant, conservée jusqu'à la fenêtre du
-- coup actuel. Le maintien du bouton ne remplit pas plusieurs coups d'avance.
ARK_COMBO.DEFAULT_BLEND = 0.14

function ARK_COMBO.CancelTime(clip)
    return clip.dur * math.Clamp(tonumber(clip.cancelAt) or 1, 0, 1)
end

function ARK_COMBO.Cycle(clip, elapsed)
    local cin, cout = clip.cycleIn or 0, clip.cycleOut or 1
    local phaseDuration=clip.playDuration or clip.dur
    if clip.repeatCycle and phaseDuration>0 then elapsed=elapsed%phaseDuration end
    local x = math.Clamp(elapsed / math.max(phaseDuration, 0.001), 0, 1)
    if clip.phaseCurve then
        for i = 2, #clip.phaseCurve do
            local a, b = clip.phaseCurve[i-1], clip.phaseCurve[i]
            if x <= b[1] then
                x = a[2] + (b[2]-a[2]) * (x-a[1]) / (b[1]-a[1])
                break
            end
        end
    end
    return cin + x * (cout - cin)
end

function ARK_COMBO.Elapsed(st, now)
    return now - st.start - (st.pauseTotal or 0) + math.max(0, (st.pauseUntil or 0)-now)
end

function ARK_COMBO.ContactPause(ply, duration)
    local st = IsValid(ply) and ply.ArkCombo
    if not st or st.mode ~= "chain" or st.contactPaused then return false end
    duration = math.Clamp(duration or 0, 0, 0.08)
    if duration <= 0 then return false end
    st.contactPaused, st.pauseTotal = true, duration
    st.pauseUntil = CurTime() + duration
    st.expires = st.expires + duration
    return true
end

--------------------------------------------------------------------------------
-- Accès à la table
--------------------------------------------------------------------------------

function ARK_COMBO.Get(name)
    return ARK_COMBOS[name]
end

-- 19/12 : joueurs dont `ArkCombo` peut etre pose. Tenu par les seuls ecrivains du champ (SetState, Stop) : vrai
-- des qu'un etat est pose, efface quand il est retire. Un joueur absent d'ici n'a pas d'etat, et les crochets
-- d'animation et de commande, qui tournent pour chaque joueur a chaque tick et chaque image, sortent sur cette
-- seule lecture au lieu de lire le champ par la meta du joueur. Garde d'un rechargement a l'autre.
local ACTIFS = ARK_COMBO._actifs or setmetatable({}, { __mode = "k" })
ARK_COMBO._actifs = ACTIFS
if player and player.GetAll then
    for _, p in ipairs(player.GetAll()) do
        if p.ArkCombo ~= nil then ACTIFS[p] = true end
    end
end

-- Le message de réaction existant suffit aussi au client prédit. Aucun état
-- Freeze persistant : passé l'échéance, le contrôle revient même sans Stop.
function ARK_COMBO.IsPracticeStunned(ply)
    local st = IsValid(ply) and ply.ArkCombo
    local combo = st and ARK_COMBOS[st.name]
    return combo and combo.knockdown == true and ply:Alive() and CurTime() < st.expires or false
end

hook.Add("StartCommand", "ArkCombo_KnockdownInput", function(ply, cmd)
    if not ACTIFS[ply] then return end
    if not ARK_COMBO.IsPracticeStunned(ply) then return end
    cmd:ClearMovement()
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_DUCK)
    cmd:RemoveKey(IN_RELOAD)
end)

-- Clips d'une piste, dans l'ordre. Construit une fois puis mémoïsé sur le combo.
function ARK_COMBO.Track(combo, layer)
    combo._tracks = combo._tracks or {}
    local cached = combo._tracks[layer]
    if cached then return cached end

    local out = {}
    for _, c in ipairs(combo.clips or {}) do
        if (c.layer or 1) == layer then out[#out + 1] = c end
    end
    table.sort(out, function(a, b) return a.start < b.start end)

    combo._tracks[layer] = out
    return out
end

--------------------------------------------------------------------------------
-- État du joueur
--------------------------------------------------------------------------------

function ARK_COMBO.IsPlaying(ply)
    return IsValid(ply) and ply.ArkCombo ~= nil
end

function ARK_COMBO.Stop(ply)
    if not IsValid(ply) or not ply.ArkCombo then return end
    local st = ply.ArkCombo
    ply.ArkCombo = nil
    ACTIFS[ply] = nil
    if CLIENT and ARK_COMBO.DetachBlend then
        if not ARK_COMBO.BeginExitBlend or not ARK_COMBO.BeginExitBlend(ply, st) then
            ARK_COMBO.DetachBlend(ply)
        end
    end
    if st.hasGesture then ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM) end
    ply:SetPlaybackRate(st.oldRate or 1)
end

-- Démarre (ou redémarre) le combo. `index` ne sert qu'au mode chain.
function ARK_COMBO.SetState(ply, name, mode, index)
    local combo = ARK_COMBOS[name]
    if not IsValid(ply) or not combo then return false end

    local now = CurTime()
    local old = ply.ArkCombo
    local oldRate = old and old.oldRate or ply:GetPlaybackRate()

    if mode == "chain" then
        local body = ARK_COMBO.Track(combo, ARK_COMBO.LAYER_BODY)
        local clip = body[index]
        if not clip then return false end

        ply.ArkCombo = {
            name    = name,
            mode    = "chain",
            index   = index,
            clip    = clip,
            start   = now,
            expires = now + clip.dur,
            buffer  = nil,
            fired   = {},
            oldRate = oldRate,
            -- Conserver la séquence sortante au changement, pas une pose de repos.
            previous = old and old.mode == "chain" and now <= old.expires
                and { clip = old.clip, start = old.start + (old.pauseTotal or 0) } or nil,
        }
        ACTIFS[ply] = true
        if CLIENT and not ply.ArkCombo.previous and combo.practice and ply.GetSequence then
            ply.ArkCombo.previous = ARK_COMBO.GuardWalkOutgoing and ARK_COMBO.GuardWalkOutgoing(ply)
                or {clip = {seq = ply:GetSequence(), dur = 1}, start = now, frozenCycle = ply:GetCycle()}
        end
    else
        ply.ArkCombo = {
            name       = name,
            mode       = "timeline",
            comboStart = now,
            expires    = now + (combo.duration or 0),
            fired      = {},
            oldRate    = oldRate,
        }
        ACTIFS[ply] = true
    end

    return true
end

--------------------------------------------------------------------------------
-- Lecture
--
-- CalcMainActivity tourne PAR JOUEUR DU PVS ET PAR FRAME : c'est le hook le plus
-- chaud du jeu. Le premier test doit sortir en une lecture de table quand le
-- joueur ne combote pas, avant toute allocation.
--------------------------------------------------------------------------------

-- Clip corps actif à un instant donné du combo. En cas de chevauchement, celui
-- qui a démarré le plus tard gagne : c'est ce qu'est un cancel.
local function BodyClipAt(combo, elapsed)
    local best
    for _, c in ipairs(ARK_COMBO.Track(combo, ARK_COMBO.LAYER_BODY)) do
        if elapsed >= c.start then
            if not best or c.start >= best.start then best = c end
        end
    end
    -- Un clip annulé ne revient pas si son remplaçant est plus court.
    if best and elapsed < best.start + best.dur then return best end
end

local function PlayGestures(ply, st, combo, elapsed)
    for i, c in ipairs(ARK_COMBO.Track(combo, ARK_COMBO.LAYER_GESTURE)) do
        if not st.fired[i] and elapsed >= c.start then
            st.fired[i] = true
            local seqID = ply:LookupSequence(c.seq)
            if seqID and seqID >= 0 then
                st.hasGesture = true
                ply:AddVCDSequenceToGestureSlot(GESTURE_SLOT_CUSTOM, seqID, c.cycleIn or 0, true)
                ply:AnimSetGestureWeight(GESTURE_SLOT_CUSTOM, c.weight or 1)
            end
        end
    end
end

function ARK_COMBO.Pose(ply)
    local st = ply.ArkCombo
    if not st then return end

    local now = CurTime()

    -- L'état se relâche sur une preuve LOCALE : le temps. Même si un message
    -- réseau se perd, personne ne peut rester bloqué en animation.
    if now >= st.expires then return end

    local combo = ARK_COMBOS[st.name]
    if not combo then
        return
    end

    local clip, clipStart

    if st.mode == "chain" then
        clip      = st.clip
        clipStart = st.start
    else
        local elapsed = now - st.comboStart
        clip = BodyClipAt(combo, elapsed)
        if not clip then return end
        clipStart = st.comboStart + clip.start
    end

    return clip, clipStart, st
end

-- Garde vivante seulement à l'arrêt avec le SWEP local. La locomotion normale
-- garde la main en course, saut, accroupissement, véhicule ou sur une autre arme.
--
-- Appelée par les deux hooks d'animation pour CHAQUE joueur du PVS à chaque
-- frame (et par tick côté serveur), presque toujours pour rien : personne ne
-- tient l'arme de pratique en guerre. Les tests sont donc rangés du plus
-- discriminant au plus cher : l'arme d'abord (trois appels C, et c'est fini
-- pour tout le monde), l'état du joueur ensuite. La vitesse est celle que le
-- moteur fournit déjà aux hooks : pas de GetVelocity(), donc aucun Vector
-- alloué par appel. Les conditions sont les mêmes qu'avant, seul l'ordre change.
-- Les armes d'entrainement presentes (sur-ensemble ; GuardPose teste ensuite
-- l'arme en main). Sans aucune, les deux hooks d'animation sortent sur une
-- lecture de table, pour chaque joueur, a chaque tick et chaque image.
local armesTest = {}
hook.Add("OnEntityCreated", "ArkCombo_GuardPoseArmes", function(e)
    if IsValid(e) and e:GetClass() == "weapon_ark_combo_test" then armesTest[e] = true end
end)
hook.Add("EntityRemoved", "ArkCombo_GuardPoseArmes", function(e, fullUpdate)
    if fullUpdate then return end
    armesTest[e] = nil
end)
if ents and ents.FindByClass then
    for _, e in ipairs(ents.FindByClass("weapon_ark_combo_test")) do armesTest[e] = true end
end

function ARK_COMBO.GuardPose(ply, velocity)
    if ply.ArkCombo then return end
    if next(armesTest) == nil then return end
    local w=ply:GetActiveWeapon()
    if not IsValid(w) or w:GetClass()~="weapon_ark_combo_test" then return end
    local combo=ARK_COMBOS[ARK_COMBO.PracticeComboName]
    if not combo or not combo.guardSequence then return end
    if not IsValid(ply) or not ply:Alive() or not ply:OnGround()
        or ply:Crouching() or ply:InVehicle() then return end
    velocity = velocity or ply:GetVelocity()
    if velocity:LengthSqr()>400 then return end
    local seq=ply:LookupSequence(combo.guardSequence)
    if not seq or seq<0 then return end
    return seq, combo.guardDuration or 1
end

hook.Add("CalcMainActivity", "ArkCombo_Play", function(ply, velocity)
    -- sans etat ni arme d'entrainement, Pose et GuardPose ne rendent rien
    if not ACTIFS[ply] and next(armesTest) == nil then return end
    local clip = ARK_COMBO.Pose(ply)
    if not clip then
        local seq=ARK_COMBO.GuardPose(ply, velocity)
        if seq then return ACT_MP_STAND_IDLE, seq end
        return
    end

    -- PAR LE CACHE VERIFIE D'ARK_ANIMS, PAS PAR NOM. Ce hook tourne pour
    -- chaque joueur du PVS a chaque image (et chaque tick serveur) tant qu'il
    -- frappe : un LookupSequence par nom y balayait les ~12 900 sequences du
    -- modele. ARK_ANIM_SeqID rend le meme id (ecriture verifiee, cle modele +
    -- nombre de sequences, killswitch ark_anim_seqcache) ; repli direct si
    -- ark_anims manquait.
    local seqID = ARK_ANIM_SeqID and ARK_ANIM_SeqID(ply, clip.seq) or ply:LookupSequence(clip.seq)
    if not seqID or seqID < 0 then return end

    return ACT_MP_STAND_IDLE, seqID
end)

-- Le moteur calcule l'activité avant UpdateAnimation. Fixer le cycle ici évite
-- qu'un changement de séquence remette ensuite notre cycle à zéro.
hook.Add("UpdateAnimation", "ArkCombo_Play", function(ply, velocity)
    if CLIENT and ARK_COMBO.UpdateMobileGuard then ARK_COMBO.UpdateMobileGuard(ply) end
    if not ACTIFS[ply] and next(armesTest) == nil then
        -- meme fin que le chemin sans clip ni garde
        if CLIENT and ARK_COMBO.UpdateExitBlend then ARK_COMBO.UpdateExitBlend(ply) end
        return
    end
    local clip, started, st = ARK_COMBO.Pose(ply)
    if not clip then
        local seq,duration=ARK_COMBO.GuardPose(ply, velocity)
        if seq then
            ply:SetPlaybackRate(0)
            ply:SetCycle((CurTime()%duration)/duration)
        end
        if CLIENT and ARK_COMBO.UpdateExitBlend then ARK_COMBO.UpdateExitBlend(ply) end
        if seq then return true end
        return
    end
    if st.mode == "timeline" then
        PlayGestures(ply, st, ARK_COMBOS[st.name], CurTime() - st.comboStart)
    end
    ply:SetPlaybackRate(0)
    local elapsed = st.mode == "chain" and ARK_COMBO.Elapsed(st, CurTime()) or CurTime() - started
    ply:SetCycle(ARK_COMBO.Cycle(clip, elapsed))
    if CLIENT and ARK_COMBO.UpdateBlend then
        ARK_COMBO.UpdateBlend(ply, clip, started, st)
        ply:InvalidateBoneCache()
    end
    return true
end)

if CLIENT then
    hook.Add("Think", "ArkCombo_Expire", function()
        -- player.Iterator : la liste mise en cache par le moteur, pas une table
        -- neuve de 60 joueurs a chaque image.
        for _, ply in player.Iterator() do
            local st = ACTIFS[ply] and ply.ArkCombo
            -- enchainement mene par la commande (coup predit du joueur local) : le coup suivant part dans la
            -- prediction, au tick ou il est du ; on le laisse arriver (meme marge que le serveur)
            if st and (not ply:Alive() or CurTime() >= st.expires + (st.parCommande and 0.1 or 0)) then
                ARK_COMBO.Stop(ply)
            end
        end
    end)
end

--------------------------------------------------------------------------------
-- Nettoyage
--------------------------------------------------------------------------------

hook.Add("PlayerDeath", "ArkCombo_Cleanup_Death", function(ply)
    ARK_COMBO.Stop(ply)
end)

hook.Add("PlayerDisconnected", "ArkCombo_Cleanup_Disco", function(ply)
    ARK_COMBO.Stop(ply)
end)

hook.Add("PlayerSpawn", "ArkCombo_Cleanup_Spawn", function(ply)
    ARK_COMBO.Stop(ply)
end)


