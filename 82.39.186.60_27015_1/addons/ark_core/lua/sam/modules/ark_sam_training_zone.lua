-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_training_zone.lua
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

if SAM_LOADED then return end

local sam, command = sam, sam.command

local ALL_LABEL = "Toutes les zones"

local function getConfiguredZones()
    if ARK_TRAINING_CONFIG and ARK_TRAINING_CONFIG.Zones and #ARK_TRAINING_CONFIG.Zones > 0 then
        return ARK_TRAINING_CONFIG.Zones
    end
    if ARK_COORDS and ARK_COORDS.TrainingZones then
        return ARK_COORDS.TrainingZones[game.GetMap()] or {}
    end
    return {}
end

-- Table PERSISTANTE, remplie EN PLACE.
--
-- AddArg("dropdown", {options = ...}) fige la reference au chargement du module.
-- Or la liste des terrains vient de ARK_TRAINING_CONFIG / ARK_COORDS, charges
-- par un autre addon : au moment ou SAM lit ce fichier elle est souvent encore
-- vide, et la commande se retrouvait avec « Toutes les zones » pour seul choix.
-- On garde donc la MEME table et on la re-remplit une fois la map montee.
local zoneOpts = { ALL_LABEL }

local function RefreshZoneOptions()
    for i = #zoneOpts, 2, -1 do zoneOpts[i] = nil end
    for _, zone in ipairs(getConfiguredZones()) do
        if zone.name then zoneOpts[#zoneOpts + 1] = zone.name end
    end
end

hook.Add("InitPostEntity", "ARK_SAM_TrainingZone_Options", RefreshZoneOptions)
timer.Simple(5, RefreshZoneOptions)

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    end
end

command.set_category("Arkaia")

command.new("training_zone")
    :Aliases("arktrainingzone", "ark_training_zone")
    :SetPermission("ark_training_zone", "admin")
    :Help("Ferme ou ouvre un terrain d'entrainement (choisis la zone, ou « " .. ALL_LABEL .. " »).")
    :AddArg("dropdown", { hint = "zone", options = zoneOpts })
    :AddArg("dropdown", { hint = "etat", options = { "fermer", "ouvrir" } })
    :OnExecute(function(ply, zoneSel, state)
        if not SERVER then return end
        local closed = (state == "fermer")
        local who = IsValid(ply) and ply:Nick() or "console"

        if zoneSel == ALL_LABEL then
            if not ARK_SetAllTrainingZonesClosed then
                arkMsg(ply, "[ARK] Système des terrains d'entrainement indisponible.")
                return
            end
            ARK_SetAllTrainingZonesClosed(closed, who)
            sam.player.send_message(nil, "{A} a " .. (closed and "fermé" or "ouvert")
                .. " TOUS les terrains d'entrainement.", { A = ply })
        else
            if not ARK_SetTrainingZoneClosed then
                arkMsg(ply, "[ARK] Système des terrains d'entrainement indisponible.")
                return
            end
            if not ARK_SetTrainingZoneClosed(zoneSel, closed, who) then
                arkMsg(ply, "[ARK] Zone d'entrainement inconnue : " .. tostring(zoneSel))
                return
            end
            sam.player.send_message(nil, "{A} a " .. (closed and "fermé" or "ouvert")
                .. " le terrain d'entrainement « " .. zoneSel .. " ».", { A = ply })
        end
    end)
:End()

command.new("training_close_all")
    :Aliases("arktrainingcloseall")
    :SetPermission("ark_training_zone", "admin")
    :Help("Ferme TOUS les terrains d'entrainement d'un coup.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not ARK_SetAllTrainingZonesClosed then
            arkMsg(ply, "[ARK] Système des terrains d'entrainement indisponible.")
            return
        end
        ARK_SetAllTrainingZonesClosed(true, IsValid(ply) and ply:Nick() or "console")
        sam.player.send_message(nil, "{A} a fermé TOUS les terrains d'entrainement.", { A = ply })
    end)
:End()

command.new("training_open_all")
    :Aliases("arktrainingopenall")
    :SetPermission("ark_training_zone", "admin")
    :Help("Ouvre TOUS les terrains d'entrainement d'un coup.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not ARK_SetAllTrainingZonesClosed then
            arkMsg(ply, "[ARK] Système des terrains d'entrainement indisponible.")
            return
        end
        ARK_SetAllTrainingZonesClosed(false, IsValid(ply) and ply:Nick() or "console")
        sam.player.send_message(nil, "{A} a ouvert TOUS les terrains d'entrainement.", { A = ply })
    end)
:End()

