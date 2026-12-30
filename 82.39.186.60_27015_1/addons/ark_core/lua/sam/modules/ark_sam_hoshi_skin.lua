-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_hoshi_skin.lua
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

-- ───────────────────────────────────────────────────────────────

-- Commande SAM : ark_hoshi_white <player> <0|1>
-- Toggle la variante peau blanche pour les persos Hoshigaki.
-- Stocke dans ark_characters.ark_hoshi_white_skin (per-character).
-- Sync via NWBool Ark_HoshiWhiteSkin + reapply visuals immediatement.
-- ───────────────────────────────────────────────────────────────
if SAM_LOADED then return end

local sam, command = sam, sam.command

-- Logique serveur uniquement (DB, NW, broadcast).
local ApplyHoshiWhiteSkin
if SERVER then
    function ApplyHoshiWhiteSkin(target, white)
        if not IsValid(target) then return false, "invalid_target" end
        local char = target.Ark_CharacterData
        if not char or not char.ark_char_id then return false, "no_character" end

        local val = white and 1 or 0
        char.ark_hoshi_white_skin = val
        target:SetNWBool("Ark_HoshiWhiteSkin", white == true)

        if ArkaiaDB and ArkaiaDB.connection then
            local q = string.format(
                "UPDATE `ark_characters` SET `ark_hoshi_white_skin` = %d WHERE `ark_char_id` = %d;",
                val, tonumber(char.ark_char_id)
            )
            ArkaiaDB:ArkaiaRunQuery(q)
        end

        if ARK_SendCharacterUpdate then
            ARK_SendCharacterUpdate(nil, target, char, true, true)
        end

        return true
    end
    _G.ARK_SetHoshiWhiteSkin = ApplyHoshiWhiteSkin
end

command.set_category("Arkaia")

command.new("hoshi_white")
    :Aliases("hoshiwhite", "ark_hoshi_white")
    :SetPermission("ark_hoshi_white", "admin")
    :Help("Toggle la peau blanche Hoshigaki sur le perso actuel d'un joueur.")
    :AddArg("player", { single_target = true })
    :AddArg("number", { hint = "0 ou 1", min = 0, max = 1 })
    :OnExecute(function(ply, targets, val)
        if not SERVER then return end
        local target = targets[1]
        if not IsValid(target) then return end
        local white = (tonumber(val) or 0) == 1
        local ok, err = ApplyHoshiWhiteSkin(target, white)
        if ok then
            sam.player.send_message(nil,
                "{A} a defini la peau Hoshigaki de {T} : {V}",
                { A = ply, T = { target }, V = white and "BLANCHE" or "BLEUE" }
            )
        else
            if IsValid(ply) then ply:ChatPrint("[ARK] Echec : " .. tostring(err)) end
        end
    end)
:End()

