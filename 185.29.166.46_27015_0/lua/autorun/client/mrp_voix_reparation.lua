-- oink.industries
-- lua source: lua/autorun/client/mrp_voix_reparation.lua
-- Réparation automatique de la voix (bug moteur GMod #5008 / #5178 / #7130), côté joueur, sans action.
-- Cause reproduite (greyliterature, 11/08/2026 ; robotboy655 : « reproduces some issues with other people's
-- speaking state ») : un joueur commence à parler pendant que le client ne le « voit » pas encore (mise à jour
-- complète, hors PVS). Son état de voix reste faux chez l'auditeur : voix hachée, icône bloquée.
-- Remède publié avec ce diagnostic : couper puis rétablir la voix de ce joueur (SetMuted) quand il redevient valide.
-- On l'applique aussi à une voix « bloquée » (parle depuis longtemps mais aucun son). Jamais stopsound ni
-- snd_restart (coupent tous les sons, dont les moteurs de véhicules). Coupure à chaud : mrp_voix_reparation 0.
-- Source enregistre les joueurs coupés (par SteamID, voice_ban.dt) : chaque coupure faite ici est notée dans
-- data/mrp_voix_reparation.txt et défaite au plus tôt, même après une déconnexion ou un plantage.
local enabled = CreateClientConVar("mrp_voix_reparation", "1", true, false, "Réparation automatique de la voix (0 = coupé)")

local RESET_DELAY = 1          -- s de coupure, valeur du remède publié
local STUCK_AFTER = 10         -- s de « parle » sans aucun son avant de considérer la voix bloquée
local PER_PLAYER_COOLDOWN = 60 -- s entre deux réparations du même joueur
local CHECK_TICK = 1
local PENDING_FILE = "mrp_voix_reparation.txt"
local MIN_SCALE = 0.05         -- en dessous, voix volontairement baissée (véhicule, réglage radio) : jamais « bloquée »

MRP_VOIX_REPARATION = MRP_VOIX_REPARATION or {apparitions = 0, bloquees = 0, ignorees = 0, retablies = 0}
local stats = MRP_VOIX_REPARATION
local meta = FindMetaTable("Player")
local rawSetMuted = MRP_VOIX_REPARATION.rawSetMuted or meta.SetMuted
MRP_VOIX_REPARATION.rawSetMuted = rawSetMuted

-- owned[steamID64] = RealTime() de notre coupure, tant qu'elle n'est pas défaite.
local owned, lastReset, silentSince, invalidStart = {}, {}, {}, {}

local function savePending()
    local ids = {}

    for sid in pairs(owned) do ids[#ids + 1] = sid end

    if #ids == 0 then
        if file.Exists(PENDING_FILE, "DATA") then file.Delete(PENDING_FILE) end

        return
    end

    file.Write(PENDING_FILE, table.concat(ids, "\n"))
end

-- Coupures restées d'une session précédente (plantage, déconnexion pendant la seconde de coupure).
do
    local saved = file.Read(PENDING_FILE, "DATA")

    if saved then
        for sid in string.gmatch(saved, "%d+") do owned[sid] = 0 end
    end
end

-- Tout autre appel à SetMuted (tableau des joueurs, radio, autre addon) est un choix de l'utilisateur :
-- on oublie alors notre coupure pour ce joueur et on ne la défera jamais.
function meta:SetMuted(mute)
    if IsValid(self) then
        local sid = self:SteamID64()

        if sid and owned[sid] then
            owned[sid] = nil
            savePending()
        end
    end

    return rawSetMuted(self, mute)
end

local function release(ply)
    local sid = IsValid(ply) and ply:SteamID64()

    if not sid or not owned[sid] then return end

    owned[sid] = nil
    savePending()

    if ply:IsMuted() then
        rawSetMuted(ply, false)
        stats.retablies = stats.retablies + 1
    end
end

local function resetVoice(ply, reason)
    if not enabled:GetBool() or not IsValid(ply) or ply == LocalPlayer() or ply:IsBot() then return end

    local sid = ply:SteamID64()

    if not sid then return end

    local now = RealTime()

    if lastReset[sid] and now - lastReset[sid] < PER_PLAYER_COOLDOWN then return end

    -- Ne jamais toucher à un joueur que le joueur local a lui-même coupé.
    if ply:IsMuted() then
        stats.ignorees = stats.ignorees + 1
        return
    end

    lastReset[sid] = now
    owned[sid] = now
    savePending()
    rawSetMuted(ply, true)
    stats[reason] = (stats[reason] or 0) + 1

    timer.Simple(RESET_DELAY, function() release(ply) end)
end

-- 1) Un joueur redevient valide côté client (arrivée, mise à jour complète) : remise à zéro de son état de voix,
--    seulement s'il parlait ou avait commencé à parler pendant qu'il était invalide.
local function onEntityCreated(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return end

    timer.Simple(0, function()
        if not IsValid(ent) then return end

        local sid = ent:SteamID64()

        -- Une coupure à nous restée en suspens (il était parti pendant la seconde) : on la défait d'abord.
        if sid and owned[sid] then
            release(ent)
            return
        end

        local id = ent:EntIndex()

        if invalidStart[id] or ent:IsSpeaking() then
            invalidStart[id] = nil
            resetVoice(ent, "apparitions")
        end
    end)
end

-- Le moteur appelle PlayerStartVoice même pour un joueur encore invalide (constat du rapport) : on le note.
local function onStartVoice(ply, index)
    if IsValid(ply) then return end

    if isnumber(index) then invalidStart[index] = RealTime() end
end

-- En quittant le jeu ou le serveur : défaire nos coupures encore actives sur les joueurs visibles.
local function onShutDown()
    for _, ply in player.Iterator() do release(ply) end
end

-- Enregistré au chargement puis de nouveau une fois la bibliothèque de hooks du gamemode en place.
local function install()
    hook.Add("NetworkEntityCreated", "MRP.VoixReparation", onEntityCreated)
    hook.Add("PlayerStartVoice", "MRP.VoixReparation", onStartVoice)
    hook.Add("ShutDown", "MRP.VoixReparation", onShutDown)
end

install()
timer.Simple(0, install)
hook.Add("InitPostEntity", "MRP.VoixReparation", install)

-- 2) Voix bloquée : le moteur dit « parle » depuis STUCK_AFTER s mais le niveau reste exactement nul.
--    Et filet de sécurité : toute coupure à nous plus vieille que RESET_DELAY est défaite.
timer.Create("MRP.VoixReparation", CHECK_TICK, 0, function()
    local me = LocalPlayer()

    if not IsValid(me) then return end

    local now = RealTime()
    local on = enabled:GetBool()

    for _, ply in player.Iterator() do
        local sid = ply ~= me and ply:SteamID64()

        if sid and owned[sid] and now - owned[sid] >= RESET_DELAY then release(ply) end

        -- Volume réglé très bas par notre propre code : un niveau nul est normal, ce n'est pas une voix bloquée.
        local scale = ply.GetVoiceVolumeScale and ply:GetVoiceVolumeScale() or 1

        if on and sid and scale >= MIN_SCALE and ply:IsSpeaking() and ply:VoiceVolume() <= 0 then
            silentSince[sid] = silentSince[sid] or now

            if now - silentSince[sid] >= STUCK_AFTER then
                silentSince[sid] = nil
                resetVoice(ply, "bloquees")
            end
        elseif sid then
            silentSince[sid] = nil
        end
    end

    for id, at in pairs(invalidStart) do
        if now - at > 120 then invalidStart[id] = nil end
    end
end)

