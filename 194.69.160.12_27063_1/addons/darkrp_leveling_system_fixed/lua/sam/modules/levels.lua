-- oink.industries
-- lua source: addons/darkrp_leveling_system_fixed/lua/sam/modules/levels.lua
sam.command.new( "setlevel" )
    :SetPermission( "superadmin" )
    :SetCategory( "DarkRP" )
    :Help( "Set a player's level" )
    :AddArg("player", {
        optional = false,
        single_target = true,
        cant_target_self = false,
        allow_higher_target = false,
    })
    :AddArg("number", {
        optional = false,
        hint = "amount",
        min = 0,
        round = true,
    })
    :OnExecute(function( calling_ply, target, amount )
        local target_ply = target[1]

        DarkRP.storeXPData( target_ply, amount, 0 )

        target_ply:setDarkRPVar( "level", amount )
        target_ply:setDarkRPVar( "xp", 0 )

        sam.player.send_message(nil, "{A} set {T} level to {V}", {
            A = calling_ply, T = target, V = amount
        })
    end)
:End()

sam.command.new( "addlevel" )
    :SetPermission( "superadmin" )
    :SetCategory( "DarkRP" )
    :Help( "Add levels to a player" )
    :AddArg("player", {
        optional = false,
        single_target = true,
        cant_target_self = false,
        allow_higher_target = false,
    })
    :AddArg("number", {
        optional = false,
        hint = "amount",
        min = 0,
        round = true,
    })
    :OnExecute(function( calling_ply, target, amount )
        local target_ply = target[1]
        local target_level = target_ply:getDarkRPVar('level')

        DarkRP.storeXPData( target_ply, target_level + amount, 0 )

        target_ply:setDarkRPVar( "level", target_level + amount )
        target_ply:setDarkRPVar( "xp", 0 )

        sam.player.send_message(nil, "{A} added {V} levels to {T}", {
            A = calling_ply, T = target, V = amount
        })
    end)
:End()

sam.command.new( "removelevel" )
    :SetPermission( "superadmin" )
    :SetCategory( "DarkRP" )
    :Help( "Remove levels from a player" )
    :AddArg("player", {
        optional = false,
        single_target = true,
        cant_target_self = false,
        allow_higher_target = false,
    })
    :AddArg("number", {
        optional = false,
        hint = "amount",
        min = 0,
        round = true,
    })
    :OnExecute(function( calling_ply, target, amount )
        local target_ply = target[1]
        local target_level = target_ply:getDarkRPVar('level')

        DarkRP.storeXPData( target_ply, target_level - amount, 0 )

        target_ply:setDarkRPVar( "level", target_level - amount )
        target_ply:setDarkRPVar( "xp", 0 )

        sam.player.send_message(nil, "{A} removed {V} levels from {T}", {
            A = calling_ply, T = target, V = amount
        })
    end)
:End()
