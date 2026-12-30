-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_jugo_chakra.lua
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

-- Commande SAM : jugo_chakra <player> <0|1>
-- Toggle le chakra Jûgo (particule de recharge orange).
-- Stocke dans ark_characters.ark_jugo_chakra (per-character).
-- Sync via NWBool Ark_JugoChakra, lue par GetChargeParticle
-- dans sv_mode_combat.lua.
-- ───────────────────────────────────────────────────────────────
if SAM_LOADED then return end

local sam, command = sam, sam.command

-- Logique serveur uniquement (DB, NW).
local ApplyJugoChakra
if SERVER then
    function ApplyJugoChakra(target, enabled)
        if not IsValid(target) then return false, "invalid_target" end
        local char = target.Ark_CharacterData
        if not char or not char.ark_char_id then return false, "no_character" end

        local val = enabled and 1 or 0
        char.ark_jugo_chakra = val
        target:SetNWBool("Ark_JugoChakra", enabled == true)

        if ArkaiaDB and ArkaiaDB.connection then
            local q = string.format(
                "UPDATE `ark_characters` SET `ark_jugo_chakra` = %d WHERE `ark_char_id` = %d;",
                val, tonumber(char.ark_char_id)
            )
            ArkaiaDB:ArkaiaRunQuery(q)
        end

        return true
    end
    _G.ARK_SetJugoChakra = ApplyJugoChakra
end

command.set_category("Arkaia")

command.new("jugo_chakra")
    :Aliases("jugochakra", "ark_jugo_chakra")
    :SetPermission("ark_jugo_chakra", "admin")
    :Help("Toggle le chakra Jûgo (recharge orange) sur le perso actuel d'un joueur.")
    :AddArg("player", { single_target = true })
    :AddArg("number", { hint = "0 ou 1", min = 0, max = 1 })
    :OnExecute(function(ply, targets, val)
        if not SERVER then return end
        local target = targets[1]
        if not IsValid(target) then return end
        local enabled = (tonumber(val) or 0) == 1
        local ok, err = ApplyJugoChakra(target, enabled)
        if ok then
            sam.player.send_message(nil,
                "{A} a defini le chakra Jugo de {T} : {V}",
                { A = ply, T = { target }, V = enabled and "ACTIF" or "INACTIF" }
            )
        else
            if IsValid(ply) then ply:ChatPrint("[ARK] Echec : " .. tostring(err)) end
        end
    end)
:End()

