-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-stats.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

command.new("addivtokens")
    :SetPermission("addivtokens", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100000,
        round = true,
    })

    :Help("Ajoute des tokens de reroll IV à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Stats or not Aeris.Stats.AddIVTokens then
            return ply:sam_send_message("Système de stats indisponible.")
        end

        if not Aeris.Stats:AddIVTokens(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter des tokens IV (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} token(s) IV à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("setivtokens")
    :SetPermission("setivtokens", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 0,
        max = 100000,
        round = true,
    })

    :Help("Définit les tokens de reroll IV d'un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Stats or not Aeris.Stats.SetIVTokens then
            return ply:sam_send_message("Système de stats indisponible.")
        end

        if not Aeris.Stats:SetIVTokens(target, iAmount) then
            return ply:sam_send_message("Impossible de définir les tokens IV (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a défini les tokens IV de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("addnaturetokens")
    :SetPermission("addnaturetokens", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100000,
        round = true,
    })

    :Help("Ajoute des tokens de reroll nature à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Stats or not Aeris.Stats.AddNatureTokens then
            return ply:sam_send_message("Système de stats indisponible.")
        end

        if not Aeris.Stats:AddNatureTokens(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter des tokens nature (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} token(s) nature à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("setnaturetokens")
    :SetPermission("setnaturetokens", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 0,
        max = 100000,
        round = true,
    })

    :Help("Définit les tokens de reroll nature d'un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Stats or not Aeris.Stats.SetNatureTokens then
            return ply:sam_send_message("Système de stats indisponible.")
        end

        if not Aeris.Stats:SetNatureTokens(target, iAmount) then
            return ply:sam_send_message("Impossible de définir les tokens nature (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a défini les tokens nature de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("addevpoints")
    :SetPermission("addevpoints", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100000,
        round = true,
    })

    :Help("Ajoute des points EV à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Stats or not Aeris.Stats.AddEVPoints then
            return ply:sam_send_message("Système de stats indisponible.")
        end

        if not Aeris.Stats:AddEVPoints(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter des points EV (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} point(s) EV à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("setevpoints")
    :SetPermission("setevpoints", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 0,
        max = 100000,
        round = true,
    })

    :Help("Définit les points EV d'un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Stats or not Aeris.Stats.SetEVPoints then
            return ply:sam_send_message("Système de stats indisponible.")
        end

        if not Aeris.Stats:SetEVPoints(target, iAmount) then
            return ply:sam_send_message("Impossible de définir les points EV (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a défini les points EV de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

