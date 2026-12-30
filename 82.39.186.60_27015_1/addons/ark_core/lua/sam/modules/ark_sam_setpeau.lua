-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_setpeau.lua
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

local PEAU_OPTIONS = {
    "Peau 1", "Peau 2", "Peau 3", "Peau 4", "Peau 5",
    "Peau 6", "Peau 7", "Peau 8", "Peau 9", "Peau 10",
    "Peau 11", "Peau 12", "Peau 13", "Peau 14", "Spéciale",
}

local PEAU_PATHS = {
    ["Peau 1"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau1",
    ["Peau 2"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau2",
    ["Peau 3"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau3",
    ["Peau 4"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau4",
    ["Peau 5"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau5",
    ["Peau 6"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau6",
    ["Peau 7"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau7",
    ["Peau 8"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau8",
    ["Peau 9"]   = "models/ark_characters/ark_skincolor/ark_skincolor_peau9",
    ["Peau 10"]  = "models/ark_characters/ark_skincolor/ark_skincolor_peau10",
    ["Peau 11"]  = "models/ark_characters/ark_skincolor/ark_skincolor_peau11",
    ["Peau 12"]  = "models/ark_characters/ark_skincolor/ark_skincolor_peau12",
    ["Peau 13"]  = "models/ark_characters/ark_skincolor/ark_skincolor_peau13",
    ["Peau 14"]  = "models/ark_characters/ark_skincolor/ark_skincolor_peau14",
    ["Spéciale"] = "models/ark_characters/ark_skincolor/ark_skincolor_staff",
}

command.set_category("Arkaia")

command.new("setpeau")
    :Aliases("arksetpeau", "arksetskin")
    :SetPermission("ark_set_peau", "admin")
    :Help("Définit la couleur de peau du personnage sélectionné. 'Spéciale' (#645b58) est exclusive à cette commande.")
    :AddArg("ark_steamid64", { hint = "joueur (annuaire)" })
    :AddArg("ark_id_character", { hint = "personnage" })
    :AddArg("dropdown", { hint = "couleur de peau", options = PEAU_OPTIONS })
    :OnExecute(function(ply, steamID, charId, peauLabel)
        if not checkActions(ply) then return end
        if not charId or charId <= 0 then arkMsg(ply, "[ARK] Aucun personnage sélectionné.") return end
        local skinPath = PEAU_PATHS[peauLabel]
        if not skinPath then arkMsg(ply, "[ARK] Couleur de peau invalide.") return end
        ARK_SAM_PLAYER.SetSkinColor(ply, charId, skinPath, function(ok, msg)
            arkMsg(ply, "[ARK] " .. (msg or (ok and "OK" or "Echec.")))
        end)
    end)
:End()

