-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-charactercreator.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

command.new("deletechar")
    :SetPermission("deletechar", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "slot",
        min = 1,
        max = 4,
        round = true,
    })

    :Help("Supprime un slot de personnage d'un joueur (doit être en ligne).")

    :OnExecute(function(ply, targets, iSlot)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.CharacterCreator or not Aeris.CharacterCreator.DeleteCharacterSlot then
            return ply:sam_send_message("Système de personnages indisponible.")
        end

        local tChar = target.AerisCharacters and target.AerisCharacters[iSlot]
        if not tChar then
            return ply:sam_send_message("Ce slot est vide.")
        end

        Aeris.CharacterCreator:DeleteCharacterSlot(target:SteamID(), iSlot, function(bOk, sErr)
            if not bOk then
                return ply:sam_send_message("Impossible de supprimer le personnage (" .. tostring(sErr) .. ").")
            end

            sam.player.send_message(nil, "{A} a supprimé le personnage slot {V} de {T}.", {
                A = ply,
                T = targets,
                V = iSlot,
            })
        end)
    end)
:End()

