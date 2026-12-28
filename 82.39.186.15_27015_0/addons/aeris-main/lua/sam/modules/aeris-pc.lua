-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-pc.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

local function isValidPokemonId(input)
    return Aeris and Aeris.Config and Aeris.Config.Pokemons and Aeris.Config.Pokemons[input] ~= nil
end

command.set_category("Aeris")

command.new("unlockpoke")
    :SetPermission("unlockpoke", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("text", {
        hint = "pokemon_id",
        check = isValidPokemonId,
    })

    :Help("Débloque gratuitement un Pokémon au PC pour un joueur.")

    :OnExecute(function(ply, targets, sPokemonId)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.PC or not Aeris.PC.UnlockPokemon then
            return ply:sam_send_message("Système PC indisponible.")
        end

        local bOk, sErr = Aeris.PC:UnlockPokemon(target, sPokemonId, true)
        if not bOk then
            local tErrors = {
                not_pokemon = "La cible doit être un Pokémon.",
                unknown_pokemon = "Pokémon inconnu.",
                invalid_slot = "Aucun personnage actif.",
            }
            return ply:sam_send_message(tErrors[sErr] or ("Impossible de débloquer (" .. tostring(sErr) .. ")."))
        end

        local tDef = Aeris.Config.Pokemons[sPokemonId]
        local sName = tDef and tDef.name or sPokemonId

        sam.player.send_message(nil, "{A} a débloqué {V} pour {T}.", {
            A = ply,
            T = targets,
            V = sName,
        })
    end)
:End()

command.new("changepoke")
    :SetPermission("changepoke", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("text", {
        hint = "pokemon_id",
        check = isValidPokemonId,
    })

    :Help("Change le Pokémon d'un joueur (débloque automatiquement si besoin).")

    :OnExecute(function(ply, targets, sPokemonId)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.PC or not Aeris.PC.ChangePokemon then
            return ply:sam_send_message("Système PC indisponible.")
        end

        if not Aeris.PC.PlayerHasUnlockedPokemon(target, sPokemonId) then
            local bUnlockOk, sUnlockErr = Aeris.PC:UnlockPokemon(target, sPokemonId, true)
            if not bUnlockOk then
                local tErrors = {
                    not_pokemon = "La cible doit être un Pokémon.",
                    unknown_pokemon = "Pokémon inconnu.",
                    invalid_slot = "Aucun personnage actif.",
                }
                return ply:sam_send_message(tErrors[sUnlockErr] or ("Impossible de débloquer (" .. tostring(sUnlockErr) .. ")."))
            end
        end

        local bOk, sErr = Aeris.PC:ChangePokemon(target, sPokemonId)
        if not bOk then
            local tErrors = {
                not_pokemon = "La cible doit être un Pokémon.",
                unknown_pokemon = "Pokémon inconnu.",
                invalid_slot = "Aucun personnage actif.",
                same_pokemon = "Le joueur est déjà ce Pokémon.",
                locked_pokemon = "Pokémon non débloqué.",
            }
            return ply:sam_send_message(tErrors[sErr] or ("Impossible de changer (" .. tostring(sErr) .. ")."))
        end

        local tDef = Aeris.Config.Pokemons[sPokemonId]
        local sName = tDef and tDef.name or sPokemonId

        sam.player.send_message(nil, "{A} a transformé {T} en {V}.", {
            A = ply,
            T = targets,
            V = sName,
        })
    end)
:End()

