-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_extra_cmd.lua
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
    end
end

local function checkActions(ply)
    if not ARK_SAM_PLAYER then
        arkMsg(ply, "[ARK] Actions staff indisponibles.")
        return false
    end
    return true
end

command.set_category("Arkaia")

if SERVER then
    util.AddNetworkString("ARK_SAM_SendPlayerInfoById")
end

command.new("infoid")
    :Aliases("arkinfoid")
    :SetPermission("ark_info", "admin")
    :Help("Affiche les informations d'un joueur par SteamID64 (fonctionne offline).")
    :AddArg("ark_steamid64", { hint = "SteamID64", allow_higher_target = true })
    :OnExecute(function(ply, steamID)
        if not IsValid(ply) or not checkActions(ply) then return end
        ARK_SAM_PLAYER.GetPlayerInfoById(ply, steamID, function(data)
            if not IsValid(ply) then return end
            if not data then
                arkMsg(ply, "[ARK] Joueur introuvable en base.")
                return
            end
            net.Start("ARK_SAM_SendPlayerInfo")
                net.WriteTable(data)
            net.Send(ply)
        end)
    end)
:End()

-- NOTE : addsp / setsex / setoeil etaient AUSSI declarees ici, en version "player"
-- (joueurs connectes uniquement). Elles etaient de toute facon ECRASEES au
-- chargement par les versions annuaire de ark_sam_id_cmd.lua (le loader lit les
-- fichiers par ordre alphabetique et la derniere declaration gagne). Doublons
-- trompeurs supprimes : la seule version qui existe est celle de ark_sam_id_cmd.lua.

command.new("addryos")
    :Aliases("arkaddryos", "arkryos")
    :SetPermission("ark_ryos", "admin")
    :Help("Ajoute ou retire des ryos au personnage selectionne (montant negatif pour retirer) - fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "montant (+/-)", round = true, min = -9999999, max = 9999999 })
    :OnExecute(function(ply, steamID, charId, amount)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage sélectionné.") return end
        ARK_SAM_PLAYER.AddRyos(ply, charId, amount, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

if SERVER then
    util.AddNetworkString("ARK_SAM_SendKGTransferData")
end

command.new("transferkg")
    :Aliases("arktransferkg", "arkkg")
    :SetPermission("ark_transfer_kg", "admin")
    :Help("Ouvre le gestionnaire de KG d'un joueur pour reassigner ses KG entre personnages - fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :OnExecute(function(ply, steamID)
        if not IsValid(ply) or not checkActions(ply) then return end
        if not steamID or steamID == "" then return end
        ARK_SAM_PLAYER.GetKGTransferData(ply, steamID, function(data)
            if not IsValid(ply) or not data then
                arkMsg(ply, "[ARK] Impossible de récupérer les données KG.")
                return
            end
            net.Start("ARK_SAM_SendKGTransferData")
                net.WriteTable(data)
            net.Send(ply)
        end)
    end)
:End()

-- Remise a zero de la recharge du transfert de KG joueur (un par semaine).
command.new("resetcdkg")
    :Aliases("arkresetcdkg", "resetcdtransferkg")
    :SetPermission("ark_transfer_kg", "admin")
    :Help("Remet a zero la recharge du transfert de KG d'un joueur (1 par semaine) - fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :OnExecute(function(ply, steamID)
        if not checkActions(ply) then return end
        if not steamID or steamID == "" then return end
        ARK_SAM_PLAYER.ResetKGTransferCD(ply, steamID, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

