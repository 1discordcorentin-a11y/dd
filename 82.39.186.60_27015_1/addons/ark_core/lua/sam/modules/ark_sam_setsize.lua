-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_setsize.lua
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

command.new("setsize")
    :Aliases("arksetsize", "settaille")
    :SetPermission("ark_set_size", "superadmin")
    :Help("Impose une taille au personnage selectionne (0.3 - 3.0), hors plages de grade. Le joueur la remplace en changeant sa taille chez le chirurgien.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("number", { hint = "taille (ex: 1.15)", min = 0.3, max = 3 })
    :OnExecute(function(ply, steamID, charId, scale)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetPermanentSize(ply, charId, scale, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

command.new("resetsize")
    :Aliases("arkresetsize", "resettaille")
    :SetPermission("ark_set_size", "superadmin")
    :Help("Retire la taille imposee du personnage selectionne (retour a sa taille choisie).")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :OnExecute(function(ply, steamID, charId)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage selectionne.") return end
        ARK_SAM_PLAYER.SetPermanentSize(ply, charId, nil, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

