-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-leveling.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Aeris")

command.new("addexp")
    :SetPermission("addexp", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100000000,
        round = true,
    })

    :Help("Ajoute de l'XP globale (slot / unlock) à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.AddXP then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:AddXP(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter de l'XP (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} XP globale à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("addlevel")
    :SetPermission("addlevel", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100,
        round = true,
    })

    :Help("Ajoute des niveaux globaux (slot / unlock) à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.AddLevel then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:AddLevel(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter des niveaux (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} niveau(x) global(aux) à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("addpokemonxp")
    :SetPermission("addpokemonxp", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100000000,
        round = true,
    })

    :Help("Ajoute de l'XP à l'instance Pokémon active (évolution / skill points).")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.AddPokemonXP then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:AddPokemonXP(target, iAmount, "admin") then
            return ply:sam_send_message("Impossible d'ajouter l'XP Pokémon (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} XP Pokémon à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("addpokemonlevel")
    :SetPermission("addpokemonlevel", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100,
        round = true,
    })

    :Help("Ajoute des niveaux à l'instance Pokémon active (évolution / skill points).")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.AddPokemonLevel then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:AddPokemonLevel(target, iAmount, "admin") then
            return ply:sam_send_message("Impossible d'ajouter des niveaux Pokémon (perso Pokémon non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} niveau(x) Pokémon à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("setpokemonlevel")
    :Aliases("setlvlpok")
    :SetPermission("setpokemonlevel", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "level",
        min = 1,
        max = 100,
        round = true,
    })

    :Help("Définit le niveau du Pokémon joué (XP remise à 0, sans points de compétence).")

    :OnExecute(function(ply, targets, iLevel)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling:SetPokemonLevel(target, iLevel) then
            return ply:sam_send_message("Impossible de définir le niveau (pas de Pokémon joué, ou personnage pas encore chargé).")
        end

        sam.player.send_message(nil, "{A} a défini le niveau du Pokémon de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iLevel,
        })
    end)
:End()

command.new("setxp")
    :SetPermission("setxp", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 0,
        max = 100000000,
        round = true,
    })

    :Help("Définit l'XP d'un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.SetXP then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:SetXP(target, iAmount) then
            return ply:sam_send_message("Impossible de définir l'XP (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a défini l'XP de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("setlevel")
    :SetPermission("setlevel", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "level",
        min = 1,
        max = 100,
        round = true,
    })

    :Help("Définit le niveau d'un joueur (XP remis à 0).")

    :OnExecute(function(ply, targets, iLevel)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.SetLevel then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:SetLevel(target, iLevel) then
            return ply:sam_send_message("Impossible de définir le niveau (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a défini le niveau de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iLevel,
        })
    end)
:End()

command.new("addsp")
    :SetPermission("addsp", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 1,
        max = 100000,
        round = true,
    })

    :Help("Ajoute des skill points à un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.AddSkillPoints then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:AddSkillPoints(target, iAmount) then
            return ply:sam_send_message("Impossible d'ajouter des skill points (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a ajouté {V} skill point(s) à {T}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

command.new("setsp")
    :SetPermission("setsp", "superadmin")

    :AddArg("player", {single_target = true})
    :AddArg("number", {
        hint = "amount",
        min = 0,
        max = 100000,
        round = true,
    })

    :Help("Définit les skill points d'un joueur.")

    :OnExecute(function(ply, targets, iAmount)
        local target = targets[1]
        if not IsValid(target) then return end

        if not Aeris.Leveling or not Aeris.Leveling.SetSkillPoints then
            return ply:sam_send_message("Système de niveau indisponible.")
        end

        if not Aeris.Leveling:SetSkillPoints(target, iAmount) then
            return ply:sam_send_message("Impossible de définir les skill points (perso non chargé ?).")
        end

        sam.player.send_message(nil, "{A} a défini les skill points de {T} à {V}.", {
            A = ply,
            T = targets,
            V = iAmount,
        })
    end)
:End()

