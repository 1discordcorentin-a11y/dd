-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-pokemoncatch.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

local function unlinkTrainerSlot(ply, pTrainer, iTeamSlot, fnSuccess)
    if not Aeris.PokemonCatch then
        return ply:sam_send_message("Système de capture indisponible.")
    end

    if pTrainer:GetCharacterType() ~= "trainer" then
        return ply:sam_send_message("La cible doit être un dresseur.")
    end

    local iTrainerSlot = pTrainer.AerisActiveSlot
    if not iTrainerSlot then
        return ply:sam_send_message("Aucun personnage actif.")
    end

    Aeris.PokemonCatch:UnlinkTrainerTeamSlot(pTrainer:SteamID(), iTrainerSlot, iTeamSlot, function(bOk, sReason)
        if not bOk then
            if sReason == "empty_slot" then
                return ply:sam_send_message("Ce slot d'équipe est vide.")
            end

            return ply:sam_send_message("Impossible de retirer le Pokémon (" .. tostring(sReason) .. ").")
        end

        fnSuccess()
    end)
end

command.new("resetpokemonslot")
    :SetPermission("resetpokemonslot", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "team_slot",
        min = 1,
        max = 5,
        round = true,
    })

    :Help("Défait la liaison entre un dresseur et le Pokémon de son slot d'équipe.")

    :OnExecute(function(ply, targets, iTeamSlot)
        local target = targets[1]
        if not IsValid(target) then return end

        unlinkTrainerSlot(ply, target, iTeamSlot, function()
            sam.player.send_message(nil, "{A} a reset le slot {V} de l'équipe de {T}.", {
                A = ply,
                T = targets,
                V = iTeamSlot,
            })
        end)
    end)
:End()

command.new("unlinkpokemon")
    :SetPermission("unlinkpokemon", "superadmin")

    :AddArg("player", {single_target = true})

    :Help("Défait la capture d'un Pokémon (retire la liaison avec son dresseur).")

    :OnExecute(function(ply, targets)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.PokemonCatch then
            return ply:sam_send_message("Système de capture indisponible.")
        end

        if target:GetCharacterType() ~= "pokemon" then
            return ply:sam_send_message("La cible doit être un Pokémon.")
        end

        Aeris.PokemonCatch:UnlinkPokemon(target, function(bOk, sReason)
            if not bOk then
                if sReason == "not_owned" then
                    return ply:sam_send_message("Ce Pokémon n'appartient à aucun dresseur.")
                end

                return ply:sam_send_message("Impossible de délier le Pokémon (" .. tostring(sReason) .. ").")
            end

            sam.player.send_message(nil, "{A} a délié {T} de son dresseur.", {
                A = ply,
                T = targets,
            })
        end)
    end)
:End()

command.new("removefromteam")
    :SetPermission("removefromteam", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "team_slot",
        min = 1,
        max = 5,
        round = true,
    })

    :Help("Alias de resetpokemonslot — retire un Pokémon du slot d'équipe du dresseur.")

    :OnExecute(function(ply, targets, iTeamSlot)
        local target = targets[1]
        if not IsValid(target) then return end

        unlinkTrainerSlot(ply, target, iTeamSlot, function()
            sam.player.send_message(nil, "{A} a retiré le slot {V} de l'équipe de {T}.", {
                A = ply,
                T = targets,
                V = iTeamSlot,
            })
        end)
    end)
:End()

