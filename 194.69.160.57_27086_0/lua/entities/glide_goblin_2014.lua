-- oink.industries
-- lua source: lua/entities/glide_goblin_2014.lua
AddCSLuaFile()

if not Glide then
    ENT.Type = "anim"
    ENT.Base = "base_anim"
    ENT.Spawnable = false

    return
end

ENT.GlideCategory = "GoblinGlider"
ENT.PrintName = "Goblin Glider 2014"
ENT.IconOverride = "materials/entities/glide_goblin_2014.png"

include( "greengoblin_v2/glider.lua" )( ENT, {
    model = "models/greengoblin_v2/glider_2014.mdl",
    mass = 320,
    seat = Vector( 10, 0, -2.5 ),
    legSpread = 26,
    camera = Vector( -330, 0, 90 ),
    flameScale = 0.3,
    exhausts = { Vector( -79, 38, -3.8 ), Vector( -79, -38, -3.8 ) },
    guns = { Vector( 67.5, 27.5, -3 ), Vector( 67.5, -27.5, -3 ) },
    rockets = { Vector( 35.5, 34.5, -4.5 ), Vector( 35.5, -34.5, -4.5 ) }
} )
