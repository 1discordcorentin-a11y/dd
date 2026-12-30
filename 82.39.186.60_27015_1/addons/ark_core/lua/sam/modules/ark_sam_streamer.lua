-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_streamer.lua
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

local function arkMsg(ply, msg)
    if sam and sam.player and sam.player.send_message then
        sam.player.send_message(ply, msg)
    elseif IsValid(ply) then
        ply:ChatPrint(msg)
    else
        print(msg)
    end
end

local function checkActions(ply)
    if not ARK_SAM_PLAYER then
        arkMsg(ply, "[ARK] Actions staff indisponibles.")
        return false
    end
    return true
end

local LEVEL_BY_LABEL = {
    ["Aucun"]               = 0,
    ["Streamer"]            = 1,
    ["Streamer +"]          = 2,
    ["Streamer Partenaire"] = 3,
}

command.set_category("Arkaia")

command.new("setstreamer")
    :Aliases("arksetstreamer", "streamer")
    :SetPermission("ark_streamer", "admin")
    :Help("Definit le niveau de streamer d'un joueur (visible dans le menu SAM).")
    :AddArg("player", { single_target = true })
    :AddArg("dropdown", { hint = "niveau", options = { "Aucun", "Streamer", "Streamer +", "Streamer Partenaire" } })
    :OnExecute(function(ply, targets, label)
        if not checkActions(ply) then return end
        local target = targets and targets[1]
        if not IsValid(target) then arkMsg(ply, "[ARK] Joueur invalide.") return end

        local level = LEVEL_BY_LABEL[label]
        if not level then arkMsg(ply, "[ARK] Niveau invalide.") return end

        ARK_SAM_PLAYER.SetStreamerLevel(ply, target, level, function(ok, msg)
            arkMsg(ply, "[ARK Streamer] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("idsetstreamer")
    :Aliases("arkidsetstreamer")
    :SetPermission("ark_streamer", "admin")
    :Help("Definit le niveau streamer par SteamID (offline). 0=Aucun 1=Streamer 2=Streamer+ 3=Partenaire.")
    :AddArg("ark_steamid64", { hint = "SteamID64" })
    :AddArg("number", { hint = "niveau (0-3)", round = true, min = 0, max = 3 })
    :OnExecute(function(ply, steamid, level)
        if not checkActions(ply) then return end
        ARK_SAM_PLAYER.SetStreamerLevelBySteamID(ply, steamid, level, function(ok, msg)
            arkMsg(ply, "[ARK Streamer] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

