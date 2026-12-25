-- oink.industries
-- lua source: lua/entities/glide_goblin_2002.lua
AddCSLuaFile()

if not Glide then
    ENT.Type = "anim"
    ENT.Base = "base_anim"
    ENT.Spawnable = false

    return
end

ENT.GlideCategory = "GoblinGlider"
ENT.PrintName = "Goblin Glider 2002"
ENT.IconOverride = "materials/entities/glide_goblin_2002.png"

include( "greengoblin_v2/glider.lua" )( ENT, {
    model = "models/greengoblin_v2/glider_2002.mdl",
    mass = 250,
    seat = Vector( 4, 0, -2 ),
    legSpread = 30,
    camera = Vector( -230, 0, 75 ),
    flameScale = 0.12,
    exhausts = { Vector( -28, 2.2, 4 ), Vector( -28, -2.2, 4 ) },
    guns = { Vector( 25, 7, 3 ), Vector( 25, -7, 3 ) },
    rockets = { Vector( 0, 30, 1 ), Vector( 0, -30, 1 ) }
} )
