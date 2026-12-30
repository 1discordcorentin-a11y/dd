-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_id_cmd.lua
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

-- Les anciennes commandes "Arkaia ID" (idrpk, idgems, idgiveitem...) ont été
-- fusionnées dans la catégorie Arkaia : les commandes principales utilisent
-- l'annuaire (ark_steamid64) et fonctionnent aussi hors ligne, les noms id*
-- restent disponibles en alias. Ne subsistent ici que les commandes sans
-- équivalent Arkaia, désormais rangées dans la même catégorie.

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

command.new("addsp")
    :Aliases("arkaddsp", "idaddsp", "arkidaddsp")
    :SetPermission("ark_skill_points", "admin")
    :Help("Ajoute/retire des SP au personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "montant (+/-)", round = true, min = -9999, max = 9999 })
    :OnExecute(function(ply, steamID, charId, amount)
        if not checkActions(ply) then return end
        -- Guard present sur toutes les autres commandes a personnage : sans lui,
        -- un charId nul remonte une erreur obscure au lieu d'un message clair.
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage sélectionné.") return end
        ARK_SAM_PLAYER.AddSkillPoints(ply, charId, amount, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("setsex")
    :Aliases("arksetsex", "idsetsex", "arkidsetsex")
    :SetPermission("ark_setsex", "admin")
    :Help("Change le sexe du personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "sexe", options = { "Homme", "Femme" } })
    :OnExecute(function(ply, steamID, charId, sex)
        if not checkActions(ply) then return end
        ARK_SAM_PLAYER.SetSex(ply, charId, sex, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

local SIDE_MAP_ID = { ["les deux"] = "both", ["gauche"] = "left", ["droite"] = "right" }

command.new("setoeil")
    :Aliases("arksetoeil", "idsetoeil", "arkidsetoeil")
    :SetPermission("ark_set_eye", "admin")
    :Help("Change le matériau des yeux du personnage choisi — fonctionne aussi hors ligne.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "côté", options = { "les deux", "gauche", "droite" } })
    :AddArg("ark_eye_material", { hint = "matériau" })
    :OnExecute(function(ply, steamID, charId, side, material)
        if not checkActions(ply) then return end
        local sideKey = SIDE_MAP_ID[side] or "both"
        ARK_SAM_PLAYER.SetEyeMaterial(ply, charId, sideKey, material, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

